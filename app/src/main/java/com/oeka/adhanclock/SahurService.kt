package com.oeka.adhanclock

import android.Manifest
import android.app.Notification
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager

/**
 * Sahur-Wecker als Vordergrund-Dienst (auch bei gesperrtem Bildschirm): Ton in Schleife, auf Wunsch
 * langsam lauter, Stopp per Knopf oder 3× Klatschen, Schlummern bis höchstens Imsak.
 * Spielt außerdem den kurzen, leisen Hinweis zum Tarawih-Gebet.
 */
class SahurService : Service() {

    companion object {
        const val ACTION_RING = "com.oeka.adhanclock.action.SAHUR_RING"
        const val ACTION_TARAWIH = "com.oeka.adhanclock.action.TARAWIH_TONE"
        const val ACTION_STOP = "com.oeka.adhanclock.action.SAHUR_STOP"
        const val ACTION_SNOOZE = "com.oeka.adhanclock.action.SAHUR_SNOOZE"
        const val ACTION_CLAP_ON = "com.oeka.adhanclock.action.SAHUR_CLAP_ON"
        /** Broadcast an den Sahur-Bildschirm: der Wecker ist aus. */
        const val ACTION_FINISHED = "com.oeka.adhanclock.action.SAHUR_FINISHED"
        const val EXTRA_IMSAK = "imsak"

        /** true, solange der Sahur-Wecker klingelt. */
        @Volatile var ringing = false
        /** Imsak des laufenden Weckers (Millisekunden). */
        @Volatile var imsakAt = 0L
        private var instance: SahurService? = null
        private var clapUnavailable = false

        private const val MAX_RING_MS = 10 * 60_000L
        private const val RAMP_MS = 60_000L
        private const val TARAWIH_MS = 8_000L

        fun ring(ctx: Context, imsak: Long, fromAlarm: Boolean) {
            try {
                ctx.startForegroundService(Intent(ctx, SahurService::class.java).setAction(ACTION_RING).putExtra(EXTRA_IMSAK, imsak))
            } catch (_: Exception) {
                // Dienst darf nicht starten (z. B. ohne Erlaubnis für exakte Wecker): Benachrichtigung mit Ton
                if (fromAlarm) Notifications.showSahur(ctx, imsak)
            }
        }

        fun tarawihTone(ctx: Context) {
            if (ringing || AdhanService.playing) return
            try { ctx.startForegroundService(Intent(ctx, SahurService::class.java).setAction(ACTION_TARAWIH)) } catch (_: Exception) {}
        }

        fun stop(ctx: Context) = send(ctx, ACTION_STOP)
        fun snooze(ctx: Context) = send(ctx, ACTION_SNOOZE)

        private fun send(ctx: Context, action: String) {
            if (instance == null) return
            try { ctx.startService(Intent(ctx, SahurService::class.java).setAction(action)) } catch (_: Exception) {}
        }

        /** Sofort beenden, bevor der Gebetsruf beginnt (gibt auch die Lautstärke zurück). */
        fun stopNow() { instance?.finishAll() }

        /** Von einer sichtbaren Seite aufrufen: startet die Klatsch-Erkennung. */
        fun enableClap(ctx: Context) {
            val s = instance ?: return
            if (!ringing || s.clap != null || clapUnavailable || !clapAllowed(ctx)) return
            send(ctx, ACTION_CLAP_ON)
        }

        fun clapAllowed(ctx: Context) = Prefs(ctx).sahurClap &&
            ctx.checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED

        fun screenIntent(ctx: Context): Intent = Intent(ctx, SahurActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
    }

    private var player: MediaPlayer? = null
    private var clap: ClapDetector? = null
    private var focusRequest: AudioFocusRequest? = null
    private var savedVolume = -1
    private var micGranted = false
    private var finished = true
    private val handler = Handler(Looper.getMainLooper())

    private val attrs: AudioAttributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_ALARM)
        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
        .build()

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        instance = this
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_RING -> startRinging(intent.getLongExtra(EXTRA_IMSAK, 0L))
            ACTION_TARAWIH -> startTarawih()
            ACTION_SNOOZE -> { if (ringing) snoozeNow(); finishAll() }
            ACTION_CLAP_ON -> if (ringing) startClap()
            else -> finishAll()
        }
        return START_NOT_STICKY
    }

    private fun startRinging(imsak: Long) {
        begin()
        ringing = true
        imsakAt = imsak
        clapUnavailable = false
        startFg()
        // Läuft gerade ein Gebetsruf oder Adhkar, bleibt es beim Bildschirm ohne zweiten Ton.
        if (AdhanService.playing) {
            finishAll()
            Notifications.showSahur(this, imsak)
            return
        }
        val prefs = Prefs(this)
        requestFocus()
        applyVolume(prefs.sahurVolume)
        val custom = prefs.sahurUri
        val ok = (custom != null && tryPlay(Uri.parse(custom), loop = true)) || playDefault(loop = true)
        if (!ok) {
            finishAll()
            Notifications.showSahur(this, imsak)
            return
        }
        if (prefs.sahurGradual) ramp(System.currentTimeMillis())
        handler.postDelayed({ finishAll() }, MAX_RING_MS)
        if (App.visibleActivities > 0) {
            try { startActivity(screenIntent(this)) } catch (_: Exception) {}
        }
    }

    /** Ein leiser, kurzer Ton zum Tarawih-Hinweis. */
    private fun startTarawih() {
        if (ringing) return
        begin()
        startFg()
        if (AdhanService.playing) { finishAll(); return }
        requestFocus()
        applyVolume(Prefs(this).tarawihVolume)
        val uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
        if (uri == null || !tryPlay(uri, loop = false)) { finishAll(); return }
        handler.postDelayed({ finishAll() }, TARAWIH_MS)
    }

    private fun begin() {
        handler.removeCallbacksAndMessages(null)
        stopPlayer()
        finished = false
        Notifications.ensureChannels(this)
    }

    /** Lautstärke über eine Minute ansteigen lassen (leise beginnend). */
    private fun ramp(start: Long) {
        val t = ((System.currentTimeMillis() - start).toFloat() / RAMP_MS).coerceIn(0f, 1f)
        val v = 0.08f + 0.92f * t * t
        try { player?.setVolume(v, v) } catch (_: Exception) {}
        if (t < 1f) handler.postDelayed({ ramp(start) }, 500)
    }

    private fun snoozeNow() {
        val prefs = Prefs(this)
        val at = System.currentTimeMillis() + prefs.sahurSnooze * 60_000L
        if (at < imsakAt) {
            AlarmScheduler.scheduleSnooze(this, at, imsakAt)
            Notifications.showSnoozed(this, at)
        }
    }

    private fun startFg(): Boolean {
        val n = buildNotification()
        return try {
            when {
                Build.VERSION.SDK_INT >= 30 && micGranted ->
                    startForeground(Notifications.ID_SAHUR, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK or ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE)
                Build.VERSION.SDK_INT >= 29 -> startForeground(Notifications.ID_SAHUR, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
                else -> startForeground(Notifications.ID_SAHUR, n)
            }
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun buildNotification(): Notification {
        val l = Prefs(this).lang
        if (!ringing) return Notifications.builder(this, Notifications.CH_INFO)
            .setContentTitle(S.tarawihTime[l]).setContentIntent(Notifications.mainIntent(this)).build()
        fun action(action: String, rc: Int) = PendingIntent.getService(
            this, rc, Intent(this, SahurService::class.java).setAction(action),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val screen = PendingIntent.getActivity(this, 6, screenIntent(this), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val stopPi = action(ACTION_STOP, 7)
        return Notifications.builder(this, Notifications.CH_ADHAN)
            .setContentTitle(S.sahurRinging[l])
            .setContentText(Notifications.imsakText(imsakAt, l))
            .setContentIntent(screen)
            .setDeleteIntent(stopPi)
            .setFullScreenIntent(screen, true)
            .addAction(Notification.Action.Builder(null, S.stop[l], stopPi).build())
            .addAction(Notification.Action.Builder(null, S.snoozeFor[l].format(Prefs(this).sahurSnooze), action(ACTION_SNOOZE, 8)).build())
            .setCategory(Notification.CATEGORY_ALARM)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .build()
    }

    /** Klatsch-Erkennung (nur auf Anforderung einer sichtbaren Seite, wie beim Gebetsruf). */
    private fun startClap() {
        if (clap != null || finished || !clapAllowed(this)) return
        micGranted = true
        if (!startFg()) {
            micGranted = false
            clapUnavailable = true
            startFg()
            return
        }
        clap = ClapDetector(
            onClap = { n -> sendBroadcast(Intent(AdhanService.ACTION_CLAP_COUNT).setPackage(packageName).putExtra("n", n)) },
            onTriple = { finishAll() }
        ).also { it.start() }
    }

    private fun playDefault(loop: Boolean): Boolean {
        val def = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
            ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION) ?: return false
        return tryPlay(def, loop)
    }

    private fun tryPlay(uri: Uri, loop: Boolean): Boolean {
        val mp = MediaPlayer()
        return try {
            mp.setAudioAttributes(attrs)
            mp.setWakeMode(applicationContext, PowerManager.PARTIAL_WAKE_LOCK)
            mp.setDataSource(applicationContext, uri)
            mp.isLooping = loop
            mp.setOnCompletionListener { finishAll() }
            mp.setOnErrorListener { _, _, _ -> finishAll(); true }
            mp.prepare()
            if (ringing && Prefs(this).sahurGradual) mp.setVolume(0.08f, 0.08f)
            mp.start()
            player = mp
            true
        } catch (_: Exception) {
            mp.release()
            false
        }
    }

    private fun requestFocus() {
        val req = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT).setAudioAttributes(attrs).build()
        focusRequest = req
        getSystemService(AudioManager::class.java).requestAudioFocus(req)
    }

    private fun applyVolume(percent: Int) {
        try {
            val am = getSystemService(AudioManager::class.java)
            val max = am.getStreamMaxVolume(AudioManager.STREAM_ALARM)
            if (savedVolume < 0) savedVolume = am.getStreamVolume(AudioManager.STREAM_ALARM)
            am.setStreamVolume(AudioManager.STREAM_ALARM, if (percent <= 0) 0 else maxOf(1, Math.round(max * percent / 100f)), 0)
        } catch (_: Exception) {}
    }

    private fun restoreVolume() {
        if (savedVolume < 0) return
        try { getSystemService(AudioManager::class.java).setStreamVolume(AudioManager.STREAM_ALARM, savedVolume, 0) } catch (_: Exception) {}
        savedVolume = -1
    }

    private fun stopPlayer() {
        player?.let {
            it.setOnCompletionListener(null)
            it.setOnErrorListener(null)
            try { it.stop() } catch (_: Exception) {}
            it.release()
        }
        player = null
    }

    private fun cleanUp() {
        ringing = false
        clap?.stop(); clap = null
        micGranted = false
        handler.removeCallbacksAndMessages(null)
        stopPlayer()
        restoreVolume()
        focusRequest?.let { getSystemService(AudioManager::class.java).abandonAudioFocusRequest(it) }
        focusRequest = null
    }

    private fun finishAll() {
        if (!finished) {
            finished = true
            cleanUp()
            sendBroadcast(Intent(ACTION_FINISHED).setPackage(packageName))
            stopForeground(STOP_FOREGROUND_REMOVE)
        }
        stopSelf()
    }

    override fun onDestroy() {
        cleanUp()
        if (instance === this) instance = null
        super.onDestroy()
    }
}
