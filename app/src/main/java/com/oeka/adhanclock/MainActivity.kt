package com.oeka.adhanclock

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.text.SpannableString
import android.text.Spanned
import android.text.style.ForegroundColorSpan
import android.text.style.RelativeSizeSpan
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import java.time.Duration
import java.time.ZoneId
import java.time.ZonedDateTime
import java.time.format.DateTimeFormatter

/**
 * Hauptbildschirm:
 *  Kopfzeile  – Ort & Datum links, Uhrzeit rechts auf gleicher Höhe
 *  Hauptteil  – Ring (nächstes Gebet, Gebetszeit, Countdown) links, Tagesimpuls rechts
 *  darunter   – Gebetszeiten des Tages und Zugang zu den Adhkar
 */
class MainActivity : Activity() {

    private lateinit var prefs: Prefs
    private val handler = Handler(Looper.getMainLooper())
    private val hhmm = DateTimeFormatter.ofPattern("HH:mm")

    private lateinit var placeView: TextView
    private lateinit var dateView: TextView
    private lateinit var hijriView: TextView
    private lateinit var clockView: TextView
    private lateinit var ring: RingView
    private var art: HeroArtView? = null
    private var artTimes = floatArrayOf(5.6f, 7.5f, 12.1f, 14.1f, 16.5f, 18.3f)
    private lateinit var nextName: TextView
    private lateinit var nextArabic: TextView
    private lateinit var bigValue: TextView
    private lateinit var smallValue: TextView
    private lateinit var listBox: LinearLayout
    private lateinit var impulseBox: LinearLayout
    private lateinit var bannerBox: LinearLayout
    // nur Designs Fanus/Mashrabiya (eine Zeile Uhr | Timer | Gebetszeit)
    private var segBar: SegmentBar? = null
    private var atLabel: TextView? = null
    private var nowLabelView: TextView? = null
    private var lineSideSp = 0f   // Schriftgröße der Seitenplätze (Wanduhr-Zeile)
    private var headClockSp = 0f  // Schriftgröße der Uhr oben (klassisch)
    private var lineMode = false
    // Nachtmodus und laufender Gebetsruf (Stopp-Leiste, Klatschen)
    private lateinit var dimmer: Dimmer
    private var adhanBar: View? = null
    private var adhanClapInfo: TextView? = null
    private var adhanBarTitle: TextView? = null
    private var adhanStopButton: TextView? = null
    private var askedPermissions = false
    // Knöpfe (Adhkar, Qibla, Anleitung, Einstellungen) – bei Einstellung „bei Berührung“ ausgeblendet
    private val actionViews = mutableListOf<View>()
    private val hideActions = Runnable { setActionsVisible(false) }

    private var builtKey: String = ""
    private var wide = false
    private var ringDp = 160f
    private var fs = 1.3f
    private var prevEvent: PrayerEvent? = null
    private var nextEvent: PrayerEvent? = null
    private var impulseKey: String = ""

    // Ramadan-Modus: laufender Countdown (Iftar/Sahur), Kopfzeile, Schmuck, Restzeit am nächsten Gebet
    private var ramTarget: Ramadan.Target? = null
    private var ramSeason = false
    private var ramView: TextView? = null        // eine Zeile (Fanus/Mashrabiya)
    private var ramView2: TextView? = null       // zweite Zeile (übrige Designs)
    private var hijriSep: View? = null
    private var restView: TextView? = null
    private var restArabic: String? = null       // steht in der Kachel vor der Restzeit
    private var impulseBg: android.graphics.drawable.Drawable? = null
    private var nameSp = 0f                      // Schriftgröße des Namens über dem großen Wert
    private var nameMaxPx = 0                    // verfügbare Breite für Name (und Arabisch)
    private var labelSp = 0f
    private var sideMaxPx = 0

    private val tick = object : Runnable {
        override fun run() {
            onTick()
            val delay = 1000L - System.currentTimeMillis() % 1000L
            handler.postDelayed(this, delay + 5)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        prefs = Prefs(this)
        dimmer = Dimmer(this)
        Notifications.ensureChannels(this)
        buildUi()
        if (!prefs.setupDone) startActivity(Intent(this, SetupActivity::class.java))
        else { askedPermissions = true; askInitialPermissions() }
    }

    override fun onResume() {
        super.onResume()
        if (builtKey != uiKey()) buildUi()
        if (prefs.keepScreenOn) window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        else window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        refreshAll()
        AlarmScheduler.reschedule(this)
        if (prefs.autoLocation && prefs.hasLocation && LocationHelper.hasPermission(this)) autoLocate()
        CustomSources.refreshStale(this)
        if (prefs.useMosque) MosqueCalendar.refreshIfStale(this)
        dimmer.start(prefs)
        if (prefs.setupDone && !askedPermissions) { askedPermissions = true; askInitialPermissions() }
        val cf = android.content.IntentFilter(AdhanService.ACTION_CLAP_COUNT)
        if (Build.VERSION.SDK_INT >= 33) registerReceiver(clapReceiver, cf, android.content.Context.RECEIVER_NOT_EXPORTED)
        else @Suppress("UnspecifiedRegisterReceiverFlag") registerReceiver(clapReceiver, cf)
        handler.removeCallbacks(tick)
        handler.post(tick)
    }

    override fun onPause() {
        super.onPause()
        handler.removeCallbacks(tick)
        try { unregisterReceiver(clapReceiver) } catch (_: Exception) {}
        dimmer.stop()
        dimmer.reset()
    }

    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        buildUi()
        refreshAll()
    }

    private fun uiKey() = "${prefs.lang.id}|${prefs.theme.id}|${prefs.style.id}|${prefs.activeSkin()}|${prefs.hadithSize}|${prefs.buttonsMode}|${resources.configuration.screenWidthDp}|${prefs.mainScale}|${prefs.ringBig}|${prefs.showArabic}|${resources.configuration.screenHeightDp}|${ramadanUiKey()}"

    /** Alles aus dem Ramadan-Modus, was den Aufbau der Seite ändert. */
    private fun ramadanUiKey(now: ZonedDateTime = ZonedDateTime.now(ZoneId.systemDefault())) =
        "${Ramadan.decor(prefs, now)}|${Ramadan.header(prefs, now, prefs.lang) != null}"

    // ---------------------------------------------------------------- Aufbau

    private fun buildUi() {
        val l = prefs.lang
        C.applyTo(this, prefs.theme)
        builtKey = uiKey()
        impulseKey = ""
        segBar = null; atLabel = null; nowLabelView = null
        ramView = null; ramView2 = null; hijriSep = null; restView = null
        labelSp = 0f; sideMaxPx = 0
        actionViews.clear()
        handler.removeCallbacks(hideActions)
        lineMode = C.skin?.hero == Hero.LINE
        if (lineMode) { buildLineUi(); return }

        val screenDp = resources.configuration.screenWidthDp.toFloat()
        val screenH = resources.configuration.screenHeightDp.toFloat()
        wide = screenDp >= 600f
        fs = prefs.mainFactor
        val avail = screenDp - 40f
        // Ring so groß wie möglich: im Querformat/Tablet nach Bildschirmhöhe, im Hochformat gut die Hälfte der Breite
        ringDp = if (wide) minOf(screenH * 0.62f, avail * 0.46f) else avail * 0.54f

        val root = FrameLayout(this)
        root.addView(PatternBackground(this), FrameLayout.LayoutParams(-1, -1))

        val scroll = ScrollView(this).apply { isVerticalScrollBarEnabled = false; isFillViewport = true; fitsSystemWindows = true }
        val col = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(20), dp(10), dp(20), dp(32))
        }
        scroll.addView(col)
        root.addView(scroll, FrameLayout.LayoutParams(-1, -1))

        // ---- Hauptteil: Ring ganz oben links; rechts Ort/Datum + Uhrzeit, darunter der Impuls
        val main = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.TOP }

        val ringFrame = FrameLayout(this)
        val skin = C.skin
        ring = RingView(this)
        art = null
        if (skin == null) ringFrame.addView(ring, FrameLayout.LayoutParams(-1, -1))
        else art = HeroArtView(this, skin).also { it.times = artTimes; ringFrame.addView(it, FrameLayout.LayoutParams(-1, -1)) }
        val hero = skin?.hero ?: Hero.RING
        // Innenabstände je Grafik (wo der Text sitzen soll), als Anteil der Größe: links, oben, rechts, unten
        val pads = when (hero) {
            Hero.ARCH -> floatArrayOf(0.14f, 0.24f, 0.14f, 0.2f)
            Hero.LANTERN -> floatArrayOf(0.27f, 0.22f, 0.27f, 0.16f)
            Hero.MOON -> floatArrayOf(0.06f, 0.1f, 0.4f, 0.1f)
            Hero.DISC -> floatArrayOf(0.16f, 0.16f, 0.16f, 0.16f)
            Hero.DIAL24 -> floatArrayOf(0.3f, 0.3f, 0.3f, 0.3f)
            Hero.SUNARC -> floatArrayOf(0.03f, 0.62f, 0.03f, 0.02f)
            Hero.FRAME -> floatArrayOf(0.1f, 0.08f, 0.1f, 0.18f)
            Hero.TYPO -> floatArrayOf(0.04f, 0.04f, 0.02f, 0.16f)
            Hero.SOFT -> floatArrayOf(0.04f, 0.04f, 0.04f, 0.18f)
            Hero.FLAP -> floatArrayOf(0.07f, 0.07f, 0.07f, 0.07f)
            else -> floatArrayOf(0.09f, 0.09f, 0.09f, 0.09f)
        }
        // Schriftgrößen-Faktoren je Grafik: Name, Arabisch, großer Wert, kleiner Wert
        val mul = when (hero) {
            Hero.DIAL24 -> floatArrayOf(0.7f, 0.7f, 0.55f, 0.7f)
            Hero.SUNARC -> floatArrayOf(0.8f, 0.8f, 0.85f, 0.8f)
            Hero.MOON -> floatArrayOf(0.9f, 0.9f, 0.75f, 0.85f)
            Hero.LANTERN -> floatArrayOf(0.85f, 0.8f, 0.72f, 0.8f)
            Hero.ARCH -> floatArrayOf(0.9f, 1.3f, 0.85f, 0.85f)
            Hero.TYPO -> floatArrayOf(1.1f, 1f, 1.3f, 0.95f)
            Hero.KISWA -> floatArrayOf(0.75f, 2.1f, 0.95f, 0.85f)
            Hero.SOFT -> floatArrayOf(1f, 1f, 1.1f, 0.9f)
            else -> floatArrayOf(1f, 1f, 1f, 1f)
        }
        val fg = skin?.let { col(it.heroFg) } ?: C.cream
        val nameColor = when {
            skin == null -> C.gold
            hero == Hero.ARCH || hero == Hero.SOFT || hero == Hero.FLAP -> col(skin.alt)
            hero == Hero.MOON || hero == Hero.DIAL24 -> C.teal
            hero == Hero.KISWA -> C.gold
            else -> fg
        }
        val center = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = if (hero == Hero.TYPO) Gravity.START or Gravity.CENTER_VERTICAL else Gravity.CENTER
            setPadding(dp(ringDp * pads[0]), dp(ringDp * pads[1]), dp(ringDp * pads[2]), dp(ringDp * pads[3]))
        }
        Ramadan.decor(prefs, ZonedDateTime.now(ZoneId.systemDefault()))?.let { ringFrame.addView(CornerDecorView(this, it, textLeft = hero == Hero.TYPO), FrameLayout.LayoutParams(-1, -1)) }
        val k = ringDp / 160f // Skalierung der Schrift mit der Ringgröße
        val align = if (hero == Hero.TYPO) Gravity.START else Gravity.CENTER
        nextName = text("", 19f * k * mul[0], nameColor, if (skin == null) Fonts.bold else SkinFonts.nameBold(), align).apply {
            maxLines = 1
            if (hero == Hero.KISWA) letterSpacing = 0.35f
            if (hero == Hero.FLAP) { background = roundRect(col("#222222"), dp(4).toFloat()); setPadding(dp(8), 0, dp(8), 0); letterSpacing = 0.2f }
        }
        nameSp = 19f * k * mul[0]
        nameMaxPx = dp(ringDp * (1f - pads[0] - pads[2]) * (when (hero) { Hero.RING, Hero.DISC -> 0.66f; Hero.MOON -> 0.8f; else -> 0.92f }))
        nextArabic = text("", 14f * k * mul[1], if (hero == Hero.KISWA || hero == Hero.ARCH) col(skin!!.alt) else alpha(fg, 170), Fonts.serif, align).apply {
            maxLines = 1
            if (hero == Hero.TYPO || hero == Hero.FLAP || !prefs.showArabic) visibility = View.GONE
        }
        // großer Wert (Standard: Countdown) – passt sich automatisch der Breite an
        bigValue = text("", 40f * k * mul[2], fg, if (skin == null) Fonts.medium else SkinFonts.digits(), align).apply {
            includeFontPadding = false
            fontFeatureSettings = "tnum"
            maxLines = 1
            setAutoSizeTextTypeUniformWithConfiguration(10, 400, 1, android.util.TypedValue.COMPLEX_UNIT_SP) // so groß wie der Bereich erlaubt
            if (hero == Hero.FLAP) { background = roundRect(col("#222222"), dp(6).toFloat()); letterSpacing = 0.12f }
            if (hero == Hero.SOFT && skin != null) setShadowLayer(dp(14).toFloat(), 0f, 0f, alpha(col(skin.alt), 120))
        }
        smallValue = text("", 17f * k * mul[3], if (skin == null) C.cream else alpha(fg, 200), if (skin == null) Fonts.medium else SkinFonts.name(), align).apply {
            fontFeatureSettings = "tnum"; maxLines = 1
        }
        if (hero == Hero.KISWA) { center.addView(nextArabic); center.addView(nextName) } else { center.addView(nextName); center.addView(nextArabic) }
        center.addView(bigValue, LinearLayout.LayoutParams(-1, dp(54 * k * mul[2])).apply { topMargin = dp(2 * k) })
        center.addView(smallValue, lp(top = dp(4 * k)))
        ringFrame.addView(center, FrameLayout.LayoutParams(-1, -1, Gravity.CENTER))
        main.addView(ringFrame, LinearLayout.LayoutParams(dp(ringDp), dp(ringDp)))

        val right = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }

        // Kopfzeile rechts: Ort/Datum (bündig mit dem Impuls-Rahmen) und daneben die Uhrzeit
        val header = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.TOP }
        val ts = (if (wide) 1.25f else 0.85f) * fs
        placeView = text("", 13f * ts, C.gold, Fonts.bold).apply { letterSpacing = 0.05f; maxLines = 2 }
        dateView = text("", 13f * ts, C.cream, Fonts.regular).apply { maxLines = 1; ellipsize = android.text.TextUtils.TruncateAt.END }
        hijriView = text("", 12f * ts, C.muted, Fonts.regular).apply { maxLines = 1; ellipsize = android.text.TextUtils.TruncateAt.END }
        // Ort links neben der Uhrzeit; Datum und Hijri-Datum darunter über die ganze Breite
        header.addView(placeView, LinearLayout.LayoutParams(0, -2, 1f))

        val clockSizes = if (wide) floatArrayOf(40f, 56f, 76f) else floatArrayOf(24f, 30f, 38f)
        headClockSp = clockSizes[1] * fs.coerceAtMost(1.3f)
        clockView = text("", headClockSp, C.cream, Fonts.medium, Gravity.END).apply {
            includeFontPadding = false
            fontFeatureSettings = "tnum"
            maxLines = 1
        }
        header.addView(clockView, LinearLayout.LayoutParams(-2, -2).apply { leftMargin = dp(6) })
        right.addView(header, lp(top = dp(6)))
        right.addView(dateView, lp(top = dp(2)))
        right.addView(hijriView)
        val ramHeader = Ramadan.header(prefs, ZonedDateTime.now(ZoneId.systemDefault()), l) != null
        if (ramHeader && wide) {
            // Ramadan-Zeilen: Tag, darunter Imsak und Iftar; passen sich der Breite an
            fun line(sp: Float, color: Int, tf: android.graphics.Typeface) = text("", sp, color, tf, Gravity.START or Gravity.CENTER_VERTICAL).apply {
                maxLines = 1
                setAutoSizeTextTypeUniformWithConfiguration(6, sp.toInt().coerceAtLeast(8), 1, android.util.TypedValue.COMPLEX_UNIT_SP)
            }
            ramView = line(12.5f * ts, C.gold, Fonts.bold)
            ramView2 = line(12f * ts, C.cream, Fonts.regular)
            right.addView(ramView, lp(h = dp(18f * ts), top = dp(2)))
            right.addView(ramView2, lp(h = dp(17f * ts)))
        }

        // Hadith/Sure: feste Höhe bis zur Unterkante der Grafik, bei langem Text per Wischen scrollbar
        impulseBox = card(if (wide) 20 else 12)
        impulseBg = impulseBox.background
        val impulseScroll = ScrollView(this).apply {
            isVerticalScrollBarEnabled = true
            isFillViewport = true
            addView(impulseBox)
            // im äußeren Scrollbereich: Wischen hier dem Hadith-Bereich überlassen
            setOnTouchListener { v, _ -> v.parent.requestDisallowInterceptTouchEvent(canScrollVertically(1) || canScrollVertically(-1)); false }
        }
        right.addView(impulseScroll, LinearLayout.LayoutParams(-1, 0, 1f).apply { topMargin = dp(10) })
        main.addView(right, LinearLayout.LayoutParams(0, dp(ringDp), 1f).apply { leftMargin = dp(if (wide) 20 else 10) })
        col.addView(main)
        if (ramHeader && !wide) {
            // Handy: Ramadan-Zeile über die ganze Breite unter der Grafik, damit der Hadith seinen Platz behält
            ramView = ramLine(14f, Gravity.CENTER)
            col.addView(ramView, lp(h = dp(24), top = dp(8)))
        }

        bannerBox = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        col.addView(bannerBox, lp(top = dp(4)))

        // ---- Gebetszeiten
        listBox = if (wide) LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL } else card(8)
        col.addView(listBox, lp(top = dp(16)))

        // ---- Schnellzugriff: Adhkar, Qibla, Anleitung
        val actions = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        fun action(symbol: String, label: String, onClick: () -> Unit) = card(12).apply {
            gravity = Gravity.CENTER_HORIZONTAL
            addView(text(symbol, 20f * fs, C.gold, Fonts.regular, Gravity.CENTER))
            addView(text(label, 13f * fs, C.cream, Fonts.medium, Gravity.CENTER).apply { maxLines = 2 }, lp(top = dp(4)))
            clickableRipple(dp(20).toFloat())
            setOnClickListener { onClick() }
        }
        val nowSalah = { Schedule.currentSalah(prefs, ZonedDateTime.now(ZoneId.systemDefault())) }
        actions.addView(action("✦", S.adhkarShort[l]) {
            startActivity(Intent(this, DhikrActivity::class.java).putExtra(DhikrActivity.EXTRA_PRAYER, nowSalah()))
        }, LinearLayout.LayoutParams(0, -1, 1f))
        actions.addView(action("◈", S.qiblaShort[l]) {
            startActivity(Intent(this, QiblaActivity::class.java))
        }, LinearLayout.LayoutParams(0, -1, 1f).apply { leftMargin = dp(10) })
        actions.addView(action("❖", S.guideShort[l]) {
            val n = nextEvent?.prayer ?: P.FAJR
            startActivity(Intent(this, GuideActivity::class.java).putExtra(GuideActivity.EXTRA_PRAYER, if (n == P.SUNRISE) P.DHUHR else n))
        }, LinearLayout.LayoutParams(0, -1, 1f).apply { leftMargin = dp(10) })
        val settingsTile = card(12).apply {
            gravity = Gravity.CENTER_HORIZONTAL
            addView(ImageView(this@MainActivity).apply {
                setImageResource(R.drawable.ic_settings)
                setColorFilter(C.gold)
            }, LinearLayout.LayoutParams(dp(24), dp(24)).apply { topMargin = dp(2) })
            addView(text(S.settings[l], 13f, C.cream, Fonts.regular, Gravity.CENTER).apply { maxLines = 2 }, lp(top = dp(4)))
            contentDescription = S.settings[l]
            clickableRipple(dp(20).toFloat())
            setOnClickListener { startActivity(Intent(this@MainActivity, SettingsActivity::class.java)) }
        }
        actions.addView(settingsTile, LinearLayout.LayoutParams(0, -1, 1f).apply { leftMargin = dp(10) })
        col.addView(actions, lp(top = dp(14)))
        actionViews.add(actions)

        attachOverlays(root)
        setContentView(root)
        if (prefs.buttonsMode == 1) actionViews.forEach { it.alpha = 0f; it.visibility = View.INVISIBLE }
    }

    // ---------------------------------------------------------------- Designs Fanus / Mashrabiya

    private var lineK = 1f

    /**
     * Aufbau für Fanus („Laternenlicht“) und Mashrabiya („Gitterfenster“):
     * Ort · Datum · Hijri – eine Zeile Uhr | Timer | Gebetszeit – Leiste aus leuchtenden Quadraten – Hadith – Gebetszeiten – Knöpfe.
     * Mashrabiya im Querformat: Gebetszeiten im Gitterband ganz oben.
     */
    private fun buildLineUi() {
        val l = prefs.lang
        val sk = C.skin!!
        val mash = sk.deco == Deco.MASHRABIYA
        val sw = resources.configuration.screenWidthDp.toFloat()
        val sh = resources.configuration.screenHeightDp.toFloat()
        wide = sw >= 600f
        fs = prefs.mainFactor
        val user = fs / 1.3f // Normal / Groß (Standard) / Sehr groß
        val k = ((if (wide) minOf(sw / 1280f, sh / 800f) else sw / 390f) * user).coerceIn(0.55f, 2.2f)
        lineK = k
        ring = RingView(this); art = null
        val lamp = col(sk.heroBg)
        val now0 = ZonedDateTime.now(ZoneId.systemDefault())
        val decor = Ramadan.decor(prefs, now0)
        val ramHeader = Ramadan.header(prefs, now0, l) != null
        val corner = decor?.lanterns != true // die Laternen hängen im Ramadan an der Timer-Zeile

        val root = FrameLayout(this)
        root.addView(PatternBackground(this).apply { cornerLanterns = corner }, FrameLayout.LayoutParams(-1, -1))
        val scroll = ScrollView(this).apply { isVerticalScrollBarEnabled = false; isFillViewport = true; fitsSystemWindows = true }
        val col = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            val side = dp((if (wide) 44f else 20f) * minOf(k, 1.2f))
            setPadding(side, dp((if (wide) 20f else 18f) * k), side, dp(24f * k))
        }
        col.clipChildren = false // Lichtschein der Timer-Zeile und Laternen weich auslaufen lassen
        scroll.addView(col)
        root.addView(scroll, FrameLayout.LayoutParams(-1, -1))

        // ---- Kopfzeile: Ort · Datum · Hijri
        val hs = if (wide) 22f * k else 13f * k
        placeView = text("", if (wide) hs else 20f * k, C.cream, Fonts.bold).apply { maxLines = 1; ellipsize = android.text.TextUtils.TruncateAt.END }
        dateView = text("", hs, C.muted, Fonts.regular).apply { maxLines = 1 }
        hijriView = text("", hs, C.muted, Fonts.regular).apply { maxLines = 1; ellipsize = android.text.TextUtils.TruncateAt.END }
        fun sep() = text("  ·  ", hs, C.muted, Fonts.regular)
        if (wide) {
            val head = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL; setPadding(0, 0, if (corner) dp(170f * k) else 0, 0) }
            head.addView(placeView); head.addView(sep()); head.addView(dateView)
            hijriSep = sep().also { head.addView(it) }
            if (ramHeader) {
                // Ramadan-Zeile rechts daneben; sie wird kleiner, wenn der Platz nicht reicht
                placeView.maxWidth = dp(sw * 0.3f)
                head.addView(hijriView)
                ramView = ramLine(hs, Gravity.END or Gravity.CENTER_VERTICAL)
                head.addView(ramView, LinearLayout.LayoutParams(0, dp(hs * 1.5f), 1f).apply { marginStart = dp(20f * k) })
            } else head.addView(hijriView, LinearLayout.LayoutParams(0, -2, 1f))
            col.addView(head)
        } else {
            col.addView(placeView, lp().apply { rightMargin = dp(34f * k) })
            val r2 = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; setPadding(0, 0, dp(34f * k), 0) }
            r2.addView(dateView); r2.addView(sep()); r2.addView(hijriView, LinearLayout.LayoutParams(0, -2, 1f))
            col.addView(r2, lp(top = dp(2)))
            if (ramHeader) {
                ramView = ramLine(hs, Gravity.START or Gravity.CENTER_VERTICAL)
                col.addView(ramView, lp(h = dp(hs * 1.6f), top = dp(4f * k)))
            }
        }

        // ---- Gebetszeiten (Mashrabiya Querformat: oben im Gitterband)
        listBox = LinearLayout(this).apply { orientation = if (wide) LinearLayout.HORIZONTAL else LinearLayout.VERTICAL }
        val listHolder: View = if (mash) FrameLayout(this).apply {
            background = LatticeDrawable(C.gold, dp(1f).toFloat())
            val pd = dp(12f * k)
            setPadding(pd, pd, pd, pd)
            addView(listBox, FrameLayout.LayoutParams(-1, -2))
        } else listBox
        if (mash && wide) col.addView(listHolder, lp(top = dp(14f * k)))

        // ---- Zeile: Uhr | Timer | Gebetszeit
        val timerSp = when {
            wide && mash -> 211f; wide -> 187f; mash -> 60f; else -> 72f
        } * k
        val sideW = dp((if (wide) 300f else 66f) * k)
        val clockSp = (if (wide) 104f else 26f) * k
        val labelSp = (if (wide) 18f else 10f) * k
        this.labelSp = labelSp
        sideMaxPx = sideW
        val decorTop = if (decor != null) dp(TimerGlowDrawable.topSpace(wide) * k) else 0
        val row = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = if (mash) Gravity.CENTER_VERTICAL else Gravity.BOTTOM
            background = TimerGlowDrawable(lamp, C.gold, mash, dp(1f).toFloat(), glow = !sk.plain, decor = decor, wide = wide, k = k)
            setPadding(0, decorTop, 0, 0)
        }
        fun label(t: String, g: Int) = text(t, labelSp, C.muted, Fonts.bold, g).apply { letterSpacing = 0.14f; maxLines = 1 }
        val left = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; gravity = Gravity.START }
        nowLabelView = label(S.nowLabel[l].uppercase(), Gravity.START)
        left.addView(nowLabelView)
        lineSideSp = clockSp
        clockView = text("", clockSp, C.cream, Fonts.light, Gravity.START).apply { includeFontPadding = false; fontFeatureSettings = "tnum"; maxLines = 1 }
        left.addView(clockView)
        row.addView(left, LinearLayout.LayoutParams(sideW, -2))

        val center = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; gravity = Gravity.CENTER_HORIZONTAL }
        val nameRow = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER }
        nextName = text("", (if (wide) 30f else 17f) * k, C.gold, SkinFonts.nameBold()).apply { maxLines = 1 }
        nameSp = (if (wide) 30f else 17f) * k
        nameMaxPx = dp((sw - 2 * (if (wide) 44f else 20f) * minOf(k, 1.2f) - 10f * k) * 0.97f) - 2 * sideW
        nextArabic = text("", (if (wide) 30f else 17f) * k, C.muted, Fonts.serif).apply {
            maxLines = 1
            if (!prefs.showArabic) visibility = View.GONE
        }
        nameRow.addView(nextName)
        nameRow.addView(nextArabic, LinearLayout.LayoutParams(-2, -2).apply { leftMargin = dp(10f * k) })
        center.addView(nameRow)
        // Timer: Größe wie entworfen bei MM:SS; bei H:MM:SS schrumpft die Schrift automatisch in den vorgesehenen Raum
        bigValue = text("", timerSp, C.cream, if (sk.plain) Fonts.regular else SkinFonts.digits(), Gravity.CENTER).apply {
            includeFontPadding = false
            fontFeatureSettings = "tnum"
            maxLines = 1
            letterSpacing = if (wide) -0.02f else -0.04f
            setAutoSizeTextTypeUniformWithConfiguration(12, 600, 1, android.util.TypedValue.COMPLEX_UNIT_SP) // so groß wie der Bereich erlaubt
            if (!sk.plain) setShadowLayer(dp(18f * k).toFloat(), 0f, 0f, alpha(lamp, if (C.light) 120 else 150))
        }
        center.addView(bigValue, LinearLayout.LayoutParams(-1, dp(timerSp * 0.98f)))
        row.addView(center, LinearLayout.LayoutParams(0, -2, 1f))

        val right = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; gravity = Gravity.END }
        atLabel = label("", Gravity.END)
        right.addView(atLabel)
        smallValue = text("", clockSp, C.gold, Fonts.light, Gravity.END).apply { includeFontPadding = false; fontFeatureSettings = "tnum"; maxLines = 1 }
        right.addView(smallValue)
        row.addView(right, LinearLayout.LayoutParams(sideW, -2))
        col.addView(row, lp(top = dp((if (wide) 12f else 16f) * k)))

        // ---- Leiste aus leuchtenden Quadraten
        val bar = SegmentBar(this, stars = !mash)
        segBar = bar
        col.addView(bar, lp(h = dp((if (wide) 36f else 20f) * k), top = dp(2f * k)))

        // ---- Hadith / Sure
        impulseBox = card(((if (wide) 28f else 12f) * k).toInt()).apply {
            foreground = RosetteDrawable(C.gold, dp((if (wide) 10f else 7f) * k).toFloat(), dp((if (wide) 14f else 10f) * k).toFloat())
        }
        impulseBg = impulseBox.background
        col.addView(impulseBox, lp(top = dp((if (wide) 12f else 10f) * k)))

        bannerBox = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        col.addView(bannerBox, lp(top = dp(4)))

        if (!(mash && wide)) col.addView(listHolder, lp(top = dp((if (wide) 14f else 12f) * k)))

        // ---- Knöpfe
        fun pill(label: String, onClick: () -> Unit) = text(label, (if (wide) 19f else 14f) * k, C.cream, Fonts.medium, Gravity.CENTER).apply {
            maxLines = 1
            background = roundRect(C.card, dp(27f * k).toFloat(), C.cardStroke, dp(1))
            clickableRipple(dp(27f * k).toFloat())
            setOnClickListener { onClick() }
        }
        val nowSalah = { Schedule.currentSalah(prefs, ZonedDateTime.now(ZoneId.systemDefault())) }
        val pills = listOf(
            pill(S.adhkarShort[l]) { startActivity(Intent(this, DhikrActivity::class.java).putExtra(DhikrActivity.EXTRA_PRAYER, nowSalah())) },
            pill(S.qiblaShort[l]) { startActivity(Intent(this, QiblaActivity::class.java)) },
            pill(S.guideShort[l]) {
                val n = nextEvent?.prayer ?: P.FAJR
                startActivity(Intent(this, GuideActivity::class.java).putExtra(GuideActivity.EXTRA_PRAYER, if (n == P.SUNRISE) P.DHUHR else n))
            },
            pill(S.settings[l]) { startActivity(Intent(this, SettingsActivity::class.java)) },
        )
        val ph = dp((if (wide) 54f else 46f) * k)
        val gap = dp((if (wide) 14f else 10f) * k)
        if (wide) {
            val r = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
            pills.forEachIndexed { i, v -> r.addView(v, LinearLayout.LayoutParams(0, ph, 1f).apply { if (i > 0) leftMargin = gap }) }
            col.addView(r, lp(top = dp(14f * k)))
            actionViews.add(r)
        } else {
            for (rr in 0..1) {
                val r = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
                for (cc in 0..1) r.addView(pills[rr * 2 + cc], LinearLayout.LayoutParams(0, ph, 1f).apply { if (cc > 0) leftMargin = gap })
                col.addView(r, lp(top = if (rr == 0) dp(14f * k) else gap))
                actionViews.add(r)
            }
        }
        attachOverlays(root)
        setContentView(root)
        if (prefs.buttonsMode == 1) actionViews.forEach { it.alpha = 0f; it.visibility = View.INVISIBLE }
    }

    /** Kopfzeile des Ramadan-Modus: eine Zeile, die bei wenig Platz kleiner wird. */
    private fun ramLine(sp: Float, g: Int) = text("", sp, C.muted, Fonts.regular, g).apply {
        maxLines = 1
        setAutoSizeTextTypeUniformWithConfiguration(6, sp.toInt().coerceAtLeast(8), 1, android.util.TypedValue.COMPLEX_UNIT_SP)
    }

    /** Text der Ramadan-Kopfzeile setzen; im Querformat das Hijri-Datum nur zeigen, wenn alles nebeneinander passt. */
    private fun updateRamadanHeader(now: ZonedDateTime) {
        val v = ramView ?: return
        val (head, rest) = Ramadan.header(prefs, now, prefs.lang) ?: return
        val moon = "☾  "
        val v2 = ramView2
        if (v2 != null) {
            v.text = moon + head
            v2.text = rest.trimStart(' ', '·')
            return
        }
        v.text = SpannableString(moon + head + rest).apply {
            val end = moon.length + head.length
            setSpan(ForegroundColorSpan(C.gold), 0, end, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
            setSpan(android.text.style.StyleSpan(android.graphics.Typeface.BOLD), 0, end, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
        }
        if (!wide) return
        fun w(t: TextView) = t.paint.measureText(t.text.toString())
        val p = android.text.TextPaint(dateView.paint).apply { typeface = Fonts.bold }
        val avail = dp(resources.configuration.screenWidthDp - 88f * minOf(lineK, 1.2f)) - (v.parent as View).paddingRight - (v.parent as View).paddingLeft
        val left = minOf(w(placeView), placeView.maxWidth.toFloat()) + w(dateView) + p.measureText("  ·  ")
        val fits = left + p.measureText("  ·  ") + w(hijriView) + dp(20f * lineK) + p.measureText(v.text.toString()) <= avail
        hijriView.visibility = if (fits) View.VISIBLE else View.GONE
        hijriSep?.visibility = hijriView.visibility
    }

    /** Restzeit, in den Kacheln mit dem arabischen Namen davor („العصر · in 36 Min.“). */
    private fun restLabel(rest: String): CharSequence {
        val ar = restArabic
        val head = if (ar == null) "" else "\u2068$ar\u2069  ·  " // Richtung des arabischen Wortes abgrenzen
        return SpannableString(head + rest).apply {
            setSpan(ForegroundColorSpan(C.gold), head.length, length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
            setSpan(android.text.style.TypefaceSpan("sans-serif-medium"), head.length, length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
            setSpan(RelativeSizeSpan(0.8f), head.length, length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
        }
    }

    /** „in 36 Min.“ am nächsten Gebet. */
    private fun restText(now: ZonedDateTime): String? {
        val n = nextEvent ?: return null
        return if (ramSeason && prefs.ramadanRest) Ramadan.inText(now, n.time, prefs.lang) else null
    }

    /**
     * Zeiten und nächstes Gebet für die Liste. Im Ramadan zeigt sie nach Isha bereits das Fajr des
     * nächsten Tages als nächstes Gebet – passend zu Countdown und Kopfzeile.
     */
    private fun listTimes(now: ZonedDateTime): Pair<List<ZonedDateTime>, Int?> {
        val times = prefs.timesFor(now.toLocalDate(), now.zone)
        val n = nextEvent ?: return times to null
        if (n.time.toLocalDate() == now.toLocalDate()) return times to n.prayer
        if (!ramSeason || n.prayer != P.FAJR) return times to null
        return times.toMutableList().also { it[P.FAJR] = n.time } to P.FAJR
    }

    /** Text in einer Zeile halten: passt er nicht in [maxPx], wird die Schrift kleiner. */
    private fun fitLine(tv: TextView, value: String, baseSp: Float, maxPx: Float) {
        if (tv.text.toString() == value && tv.tag == baseSp) return
        tv.text = value
        tv.tag = baseSp
        tv.setTextSize(android.util.TypedValue.COMPLEX_UNIT_SP, baseSp)
        val w = tv.paint.measureText(value)
        if (maxPx > 0 && w > maxPx) tv.setTextSize(android.util.TypedValue.COMPLEX_UNIT_SP, baseSp * maxPx / w * 0.98f)
    }

    /** Gebetszeiten für Fanus/Mashrabiya: Kacheln (Querformat) oder Zeilen (Hochformat); Namen passen sich der Breite an. */
    private fun buildLineList(now: ZonedDateTime) {
        val l = prefs.lang
        val sk = C.skin ?: return
        val k = lineK
        val (times, next) = listTimes(now)
        val rest = restText(now)
        val current = prevEvent?.takeIf { it.time.toLocalDate() == now.toLocalDate() }?.prayer
        val mash = sk.deco == Deco.MASHRABIYA
        for (i in P.ALL) {
            val isCurrent = i == current
            val color = when { isCurrent -> C.gold; i == P.SUNRISE -> C.muted; else -> C.cream }
            fun fitName(sp: Float, g: Int) = text(S.prayerNames[i][l], sp, color, SkinFonts.nameBold(), g).apply {
                maxLines = 1
                setAutoSizeTextTypeUniformWithConfiguration(9, sp.toInt().coerceAtLeast(10), 1, android.util.TypedValue.COMPLEX_UNIT_SP)
            }
            if (wide) {
                val tile = FrameLayout(this).apply { background = skinTile(sk, isCurrent, i == next) }
                val colv = LinearLayout(this).apply {
                    orientation = LinearLayout.VERTICAL; gravity = Gravity.CENTER_HORIZONTAL
                    setPadding(dp(10f * k), dp((if (mash) 12f else 16f) * k), dp(10f * k), dp(10f * k))
                }
                colv.addView(fitName(26f * k, Gravity.CENTER), LinearLayout.LayoutParams(-1, dp(34f * k)))
                if (rest != null && i == next) {
                    // Arabischer Name und Restzeit in einer Zeile, damit die Kachel gleich hoch bleibt
                    restArabic = if (prefs.showArabic) S.prayerArabic[i] else null
                    val strut = if (prefs.showArabic) text(S.prayerArabic[i], 20f * k, C.muted, Fonts.serif) else View(this).apply { minimumHeight = dp(24f * k) }
                    strut.visibility = View.INVISIBLE // hält die Zeile so hoch wie in den anderen Kacheln
                    val line = FrameLayout(this)
                    line.addView(strut)
                    restView = text(restLabel(rest), 20f * k, C.muted, Fonts.serif, Gravity.CENTER).apply {
                        maxLines = 1; textDirection = View.TEXT_DIRECTION_LOCALE; includeFontPadding = false; setLineSpacing(0f, 1f)
                        setAutoSizeTextTypeUniformWithConfiguration(7, (20f * k).toInt().coerceAtLeast(8), 1, android.util.TypedValue.COMPLEX_UNIT_SP)
                    }
                    line.addView(restView, FrameLayout.LayoutParams(-1, -1))
                    colv.addView(line, lp())
                } else if (prefs.showArabic) colv.addView(text(S.prayerArabic[i], 20f * k, C.muted, Fonts.serif, Gravity.CENTER).apply { maxLines = 1 })
                else if (rest != null) colv.addView(View(this), lp(h = dp(24f * k)))
                colv.addView(text(times[i].format(hhmm), 44f * k, color, SkinFonts.digits(), Gravity.CENTER).apply {
                    includeFontPadding = false; fontFeatureSettings = "tnum"; maxLines = 1
                    setAutoSizeTextTypeUniformWithConfiguration(10, (44f * k).toInt().coerceAtLeast(11), 1, android.util.TypedValue.COMPLEX_UNIT_SP)
                }, LinearLayout.LayoutParams(-1, dp(48f * k)).apply { topMargin = dp(4f * k) })
                tile.addView(colv, FrameLayout.LayoutParams(-1, -2))
                if (i != P.SUNRISE) {
                    tile.addView(bellView(i), FrameLayout.LayoutParams(dp(30f * k), dp(28f * k), Gravity.TOP or Gravity.END))
                    tile.setOnClickListener { openGuide(i) }
                }
                listBox.addView(tile, LinearLayout.LayoutParams(0, -2, 1f).apply { if (i > 0) leftMargin = dp(14f * k) })
            } else {
                val row = LinearLayout(this).apply {
                    orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL
                    setPadding(dp(16f * k), 0, dp(4f * k), 0)
                    background = skinTile(sk, isCurrent, i == next, small = true)
                }
                row.addView(fitName(20f * k, Gravity.START or Gravity.CENTER_VERTICAL), LinearLayout.LayoutParams(0, dp(30f * k), 1.2f))
                if (prefs.showArabic) row.addView(text(S.prayerArabic[i], 16f * k, C.muted, Fonts.serif).apply { maxLines = 1 },
                    LinearLayout.LayoutParams(0, -2, 0.8f).apply { leftMargin = dp(8f * k) })
                if (rest != null && i == next) {
                    restView = text(rest, 12.5f * k, C.gold, Fonts.medium).apply { maxLines = 1 }
                    row.addView(restView, LinearLayout.LayoutParams(-2, -2).apply { marginStart = dp(8f * k) })
                }
                row.addView(text(times[i].format(hhmm), 24f * k, color, SkinFonts.digits()).apply { fontFeatureSettings = "tnum"; maxLines = 1 },
                    LinearLayout.LayoutParams(-2, -2).apply { marginStart = dp(8f * k) })
                row.addView(bellView(i), LinearLayout.LayoutParams(dp(36f * k), dp(34f * k)))
                if (i != P.SUNRISE) row.setOnClickListener { openGuide(i) }
                listBox.addView(row, LinearLayout.LayoutParams(-1, dp(52f * k)).apply { if (i > 0) topMargin = dp(6f * k) })
            }
        }
    }

    /** Hadith/Sure für Fanus/Mashrabiya: Übersetzung zuerst, darunter Arabisch (abschaltbar), Umschrift, Quelle. */
    private fun buildLineImpulse(evening: Boolean, item: DailyItem?, head: String? = null, onHide: (() -> Unit)? = null) {
        val l = prefs.lang
        val k = lineK
        val s = (if (wide) k else k * 0.9f) * prefs.hadithFactor
        impulseBox.removeAllViews()
        impulseBox.addView(text("۞  " + (head ?: if (evening) S.eveningImpulse[l] else S.morningImpulse[l]).uppercase(),
            (if (wide) 15f else 10f) * s, C.gold, Fonts.bold).apply { letterSpacing = 0.16f })
        if (item == null) {
            impulseBox.addView(text(S.allSourcesOff[l], 14f * s, C.muted, Fonts.light), lp(top = dp(10)))
            return
        }
        if (l == Lang.AR && item.arabic.isNotBlank()) impulseBox.addView(arabic(item.arabic, (if (wide) 30f else 18f) * s), lp(top = dp((if (wide) 10f else 6f) * s)))
        else impulseBox.addView(text(item.meaning[l], (if (wide) 27f else 15f) * s, C.cream, SkinFonts.body()).apply { setLineSpacing(0f, 1.25f) },
            lp(top = dp((if (wide) 10f else 6f) * s)))
        if (item.arabic.isNotBlank() && prefs.showArabic) impulseBox.addView(arabic(item.arabic, (if (wide) 30f else 18f) * s), lp(top = dp(8f * s)))
        if (prefs.showTranslit && item.translit != null) impulseBox.addView(text(item.translit, (if (wide) 17f else 12f) * s, C.teal, Fonts.italic), lp(top = dp(6f * s)))
        if (item.source.isNotBlank()) impulseBox.addView(text("— " + item.source, (if (wide) 16f else 11f) * s, C.muted, Fonts.medium, Gravity.END), lp(top = dp(6f * s)))
        if (onHide != null) impulseBox.addView(hideButton((if (wide) 17f else 13f) * k, onHide), LinearLayout.LayoutParams(-2, -2).apply { gravity = Gravity.END; topMargin = dp(8f * k) })
    }

    private fun hideButton(sp: Float, onHide: () -> Unit) = text(S.minimize[prefs.lang], sp, C.cream, Fonts.medium, Gravity.CENTER).apply {
        maxLines = 1
        val r = dp(sp * 1.4f).toFloat()
        background = roundRect(C.card, r, C.cardStroke, dp(1))
        setPadding(dp(sp * 1.3f), dp(sp * 0.6f), dp(sp * 1.3f), dp(sp * 0.6f))
        clickableRipple(r)
        setOnClickListener { onHide() }
    }

    // ---------------------------------------------------------------- Knöpfe bei Berührung

    private fun setActionsVisible(show: Boolean) {
        val target = if (show) 1f else 0f
        actionViews.forEach { v ->
            if (show) v.visibility = View.VISIBLE
            v.animate().alpha(target).setDuration(250).withEndAction { if (!show) v.visibility = View.INVISIBLE }.start()
        }
    }

    override fun dispatchTouchEvent(ev: android.view.MotionEvent): Boolean {
        if (prefs.buttonsMode == 1 && ev.actionMasked == android.view.MotionEvent.ACTION_DOWN && actionViews.isNotEmpty()) {
            val hidden = actionViews.first().visibility != View.VISIBLE
            handler.removeCallbacks(hideActions)
            handler.postDelayed(hideActions, 10_000)
            if (hidden) { setActionsVisible(true); return true } // erstes Tippen blendet nur ein
        }
        return super.dispatchTouchEvent(ev)
    }

    // ---------------------------------------------------------------- Gebetsruf-Leiste & Nachtmodus

    /** Stopp-Leiste (während der Gebetsruf läuft) und dunkler Schleier für den Nachtmodus. */
    private fun attachOverlays(root: FrameLayout) {
        val l = prefs.lang
        val bar = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            visibility = View.GONE
            background = roundRect(C.bgTop, dp(22).toFloat(), C.gold, dp(1))
            setPadding(dp(20), dp(12), dp(20), dp(12))
            elevation = dp(8).toFloat()
        }
        adhanBarTitle = text("🔔  " + S.adhanPlaying[l], 15f, C.cream, Fonts.medium, Gravity.CENTER)
        bar.addView(adhanBarTitle)
        adhanStopButton = pill("■  " + S.stopAdhan[l], filled = true) { if (SahurService.ringing) SahurService.stop(this) else AdhanService.stop(this, AdhanService.R_BUTTON) }
        bar.addView(adhanStopButton!!.apply {
            textSize = 17f
            setPadding(dp(28), dp(12), dp(28), dp(12))
        }, LinearLayout.LayoutParams(-2, -2).apply { topMargin = dp(8) })
        val info = text("", 13f, C.muted, Fonts.light, Gravity.CENTER)
        bar.addView(info, lp(top = dp(6)))
        root.addView(bar, FrameLayout.LayoutParams(-2, -2, Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL).apply { bottomMargin = dp(28) })
        adhanBar = bar; adhanClapInfo = info

        val veil = View(this).apply { setBackgroundColor(Color.BLACK); alpha = 0f; isClickable = false; isFocusable = false }
        root.addView(veil, FrameLayout.LayoutParams(-1, -1))
        dimmer.overlay = veil
    }

    /** Zeigt die Stopp-Leiste, solange Gebetsruf oder Adhkar laufen; die Klatsch-Erkennung läuft im Dienst. */
    private fun updateAdhanBar() {
        val l = prefs.lang
        if (SahurService.ringing) {
            adhanBar?.visibility = View.VISIBLE
            adhanBarTitle?.text = "☾  " + S.sahurRinging[l]
            adhanStopButton?.text = "■  " + S.stopSahur[l]
            if (SahurService.clapAllowed(this)) {
                SahurService.enableClap(this)
                if (adhanClapInfo?.text.isNullOrEmpty()) adhanClapInfo?.text = S.clapHint[l]
            } else adhanClapInfo?.text = ""
            return
        }
        val playing = AdhanService.playing
        adhanBar?.visibility = if (playing) View.VISIBLE else View.GONE
        adhanBarTitle?.text = "🔔  " + (if (AdhanService.adhkarPhase) S.adhkarPlaying[l] else S.adhanPlaying[l])
        adhanStopButton?.text = "■  " + (if (AdhanService.adhkarPhase) S.stopAdhkar[l] else S.stopAdhan[l])
        val micOk = prefs.clapToStop && checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED
        if (playing && micOk) {
            AdhanService.enableClap(this)
            if (adhanClapInfo?.text.isNullOrEmpty()) adhanClapInfo?.text = S.clapHint[l]
        } else adhanClapInfo?.text = ""
    }

    private val clapReceiver = object : android.content.BroadcastReceiver() {
        override fun onReceive(context: android.content.Context, intent: Intent) {
            val n = intent.getIntExtra("n", 0).coerceIn(0, 3)
            adhanClapInfo?.text = S.clapHint[prefs.lang] + "   " + "●".repeat(n) + "○".repeat(3 - n)
        }
    }

    // ---------------------------------------------------------------- Aktualisieren

    private fun refreshAll() {
        val l = prefs.lang
        val now = ZonedDateTime.now(ZoneId.systemDefault())
        prevEvent = Schedule.previous(prefs, now)
        nextEvent = Schedule.next(prefs, now)
        ramTarget = Ramadan.target(prefs, now)
        ramSeason = Ramadan.season(prefs, now)

        // auf schmalen Bildschirmen nur die Stadt, damit neben der Uhr genug Platz bleibt
        val place = if (wide) prefs.place else prefs.place.substringBefore(",").trim()
        val mosque = if (prefs.useMosque) MosqueCalendar.load(this)?.name else null
        placeView.text = (mosque ?: place.ifBlank { "%.2f°, %.2f°".format(prefs.lat, prefs.lng) }).uppercase()
        dateView.text = S.gregorian(now.toLocalDate(), l)
        hijriView.text = S.hijri(now.toLocalDate(), Ramadan.displayOffset(prefs, now.toLocalDate()), l)

        updateRamadanHeader(now)

        buildBanners()
        buildList(now)
        buildImpulse(now)
        onTick()
    }

    private fun buildBanners() {
        val l = prefs.lang
        bannerBox.removeAllViews()
        if (!prefs.hasLocation) {
            bannerBox.addView(banner(S.noLocation[l]) {
                startActivity(Intent(this, SettingsActivity::class.java))
            }, lp(top = dp(8)))
        }
        if (!AlarmScheduler.canScheduleExact(this) && Build.VERSION.SDK_INT >= 31) {
            bannerBox.addView(banner(S.exactAlarmInfo[l]) {
                startActivity(
                    Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:$packageName"))
                )
            }, lp(top = dp(8)))
        }
    }

    private fun banner(msg: String, onClick: () -> Unit): View =
        text(msg, 13f, C.cream, Fonts.regular).apply {
            background = roundRect(alpha(C.gold, 42), dp(14).toFloat(), C.gold, dp(1))
            setPadding(dp(14), dp(10), dp(14), dp(10))
            clickableRipple(dp(14).toFloat())
            setOnClickListener { onClick() }
        }

    private fun bellView(i: Int): ImageView {
        val l = prefs.lang
        val bell = ImageView(this).apply { setPadding(dp(8), dp(6), dp(8), dp(6)) }
        if (i == P.SUNRISE) {
            bell.visibility = View.INVISIBLE
            return bell
        }
        fun paint() {
            val on = prefs.adhanEnabled(i)
            bell.setImageResource(if (on) R.drawable.ic_bell else R.drawable.ic_bell_off)
            bell.setColorFilter(if (on) C.gold else C.faint)
            bell.contentDescription = if (on) S.adhanOn[l] else S.adhanOff[l]
        }
        paint()
        bell.setOnClickListener {
            prefs.setAdhanEnabled(i, !prefs.adhanEnabled(i))
            paint()
            AlarmScheduler.reschedule(this)
        }
        return bell
    }

    private fun buildList(now: ZonedDateTime) {
        val l = prefs.lang
        listBox.removeAllViews()
        restView = null; restArabic = null
        if (lineMode) { buildLineList(now); return }
        val (times, next) = listTimes(now)
        val rest = restText(now)
        val current = prevEvent?.takeIf { it.time.toLocalDate() == now.toLocalDate() }?.prayer

        for (i in P.ALL) {
            val isCurrent = i == current
            val nameColor = when {
                isCurrent -> C.gold
                i == P.SUNRISE -> C.muted
                else -> C.cream
            }
            if (wide) {
                // Kacheln nebeneinander (Tablet / Querformat)
                val sk = C.skin
                val tile = if (sk != null) LinearLayout(this).apply {
                    orientation = LinearLayout.VERTICAL
                    gravity = Gravity.CENTER_HORIZONTAL
                    setPadding(dp(6), dp(if (sk.list == ListStyle.ARCH_TILES) 22 else 12), dp(6), dp(6))
                    background = skinTile(sk, isCurrent, i == next)
                } else if (C.style == AppStyle.CLASSIC) LinearLayout(this).apply {
                    orientation = LinearLayout.VERTICAL
                    gravity = Gravity.CENTER_HORIZONTAL
                    setPadding(dp(6), dp(12), dp(6), dp(6))
                    background = roundRect(
                        if (isCurrent) C.goldSoft else C.card, dp(18).toFloat(),
                        if (i == next) C.gold else C.cardStroke, dp(1)
                    )
                } else card(6).apply {
                    gravity = Gravity.CENTER_HORIZONTAL
                    if (isCurrent) foreground = rowHighlight().also { it.alpha = 255 }
                }
                tile.addView(text(S.prayerNames[i][l], 16f * fs, nameColor, if (C.skin != null) SkinFonts.nameBold() else Fonts.bold, Gravity.CENTER).apply { maxLines = 1 })
                if (prefs.showArabic) tile.addView(text(S.prayerArabic[i], 14f * fs, C.muted, Fonts.serif, Gravity.CENTER))
                if (rest != null) {
                    val rv = text(if (i == next) rest else "", 12f * fs, C.gold, Fonts.medium, Gravity.CENTER or Gravity.CENTER_VERTICAL).apply {
                        maxLines = 1
                        setAutoSizeTextTypeUniformWithConfiguration(7, (12f * fs).toInt(), 1, android.util.TypedValue.COMPLEX_UNIT_SP)
                    }
                    if (i == next) restView = rv
                    tile.addView(rv, lp(h = dp(18f * fs)))
                }
                tile.addView(text(times[i].format(hhmm), 30f * fs, nameColor, if (C.skin != null) SkinFonts.digits() else Fonts.medium, Gravity.CENTER).apply { fontFeatureSettings = "tnum"; maxLines = 1 })
                tile.addView(bellView(i), LinearLayout.LayoutParams(dp(36), dp(32)))
                if (i != P.SUNRISE) tile.setOnClickListener { openGuide(i) }
                listBox.addView(tile, LinearLayout.LayoutParams(0, -2, 1f).apply { if (i > 0) leftMargin = dp(8) })
            } else {
                val row = LinearLayout(this).apply {
                    orientation = LinearLayout.HORIZONTAL
                    gravity = Gravity.CENTER_VERTICAL
                    setPadding(dp(14), dp(10), dp(6), dp(10))
                    if (isCurrent) background = rowHighlight()
                    C.skin?.let { sk -> if (sk.list != ListStyle.ROWS) { background = skinTile(sk, isCurrent, i == next, small = true) } }
                }
                val names = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL }
                names.addView(text(S.prayerNames[i][l], 16f * fs, nameColor, if (C.skin != null) (if (isCurrent) SkinFonts.nameBold() else SkinFonts.name()) else if (isCurrent) Fonts.bold else Fonts.medium).apply { maxLines = 1 })
                if (prefs.showArabic) names.addView(text(S.prayerArabic[i], 14f * fs, C.muted, Fonts.serif), LinearLayout.LayoutParams(-2, -2).apply { leftMargin = dp(10) })
                if (i == next && rest == null) names.addView(text("•", 18f, C.gold, Fonts.medium), LinearLayout.LayoutParams(-2, -2).apply { leftMargin = dp(8) })
                if (rest != null && i == next) {
                    // Restzeit unter dem Namen, damit neben der Uhrzeit nichts gedrängt wird
                    val both = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
                    both.addView(names)
                    restView = text(rest, 11f * fs, C.gold, Fonts.medium).apply { maxLines = 1 }
                    both.addView(restView)
                    row.addView(both, LinearLayout.LayoutParams(0, -2, 1f))
                } else row.addView(names, LinearLayout.LayoutParams(0, -2, 1f))
                row.addView(text(times[i].format(hhmm), 20f * fs, nameColor, if (C.skin != null) SkinFonts.digits() else Fonts.medium).apply { fontFeatureSettings = "tnum" })
                row.addView(bellView(i), LinearLayout.LayoutParams(dp(40), dp(36)))
                if (i != P.SUNRISE) row.setOnClickListener { openGuide(i) }
                listBox.addView(row, lp().apply { if (C.skin != null && C.skin!!.list != ListStyle.ROWS && i > 0) topMargin = dp(5) })
            }
        }
    }

    /** Kachel-Hintergrund je Design-Skin: Bogen oben, Fallblatt, Kachel mit harter Kante oder ruhige Fläche. */
    private fun skinTile(sk: Skin, current: Boolean, next: Boolean, small: Boolean = false): android.graphics.drawable.Drawable {
        val fill = when {
            sk.list == ListStyle.FLAP -> if (current) col("#2E2A22") else col("#1E1E1E")
            current -> C.goldSoft
            else -> C.card
        }
        val stroke = if (next || current) C.gold else C.cardStroke
        return android.graphics.drawable.GradientDrawable().apply {
            setColor(fill)
            setStroke(dp(if (next) 2 else 1), stroke)
            val r = dp(if (small) 10 else 14).toFloat()
            cornerRadii = when (sk.list) {
                ListStyle.ARCH_TILES -> if (small) floatArrayOf(r * 2, r * 2, r, r, r, r, r * 2, r * 2)
                    else { val a = dp(60).toFloat(); floatArrayOf(a, a, a, a, r / 2, r / 2, r / 2, r / 2) }
                ListStyle.FLAP -> FloatArray(8) { dp(4).toFloat() }
                ListStyle.TILES -> FloatArray(8) { if (sk.id == "zellige") dp(2).toFloat() else r }
                else -> FloatArray(8) { r }
            }
        }
    }

    private fun buildImpulse(now: ZonedDateTime) {
        val l = prefs.lang
        val times = prefs.timesFor(now.toLocalDate(), now.zone)
        val (evening, daily) = DailyContent.current(now, times[P.FAJR], times[P.MAGHRIB], { prefs.allowed(it.source) }, CustomSources.enabledItems(this))
        // Ramadan-Modus: besonderer Hinweis (Eid, Tarawih, letzte zehn Nächte) oder Ramadan-Impuls
        val special = Ramadan.special(prefs, now)
        val ram = if (special == null) Ramadan.impulse(prefs, now) else null
        val item = special?.item ?: ram?.second ?: daily
        val head = special?.title(l) ?: ram?.first?.get(l)
        val hideDay = special?.hideDay
        val onHide: (() -> Unit)? = if (hideDay == null) null else {
            { prefs.tarawihHidden = hideDay; buildImpulse(ZonedDateTime.now(ZoneId.systemDefault())) }
        }
        val key = "${special?.key}|$head|${l.id}|${prefs.showTranslit}|${prefs.showArabic}|${prefs.hadithSize}|$evening|${item?.arabic?.hashCode()}|${item?.meaning?.de?.hashCode()}"
        if (key == impulseKey) return
        impulseKey = key
        impulseBox.background = if (special != null) roundRect(C.goldSoft, dp(20).toFloat(), C.gold, dp(2)) else impulseBg
        if (lineMode) { buildLineImpulse(evening, item, head, onHide); return }

        // Wanduhr/Tablet: Schrift wächst mit dem Platz; Handy hochkant: etwas kompakter (wenig Breite neben dem Ring)
        val s = (if (wide) (ringDp / 260f).coerceIn(1.2f, 2.0f) * fs.coerceAtMost(1.3f) else 0.85f * fs.coerceAtMost(1.2f)) * prefs.hadithFactor
        impulseBox.removeAllViews()
        impulseBox.addView(
            text((head ?: if (evening) S.eveningImpulse[l] else S.morningImpulse[l]).uppercase(), 10f * s, C.gold, Fonts.bold)
                .apply { letterSpacing = 0.14f }
        )
        if (item == null) {
            impulseBox.addView(text(S.allSourcesOff[l], 14f * s, C.muted, Fonts.light), lp(top = dp(10)))
            return
        }
        if (special == null) impulseBox.addView(
            text(item.title[l], 15f * s, C.cream, Fonts.bold),
            lp(top = dp(6))
        )
        if (item.arabic.isNotBlank() && prefs.showArabic) impulseBox.addView(arabic(item.arabic, 21f * s), lp(top = dp(8)))
        if (prefs.showTranslit && item.translit != null) {
            impulseBox.addView(text(item.translit, 13f * s, C.teal, Fonts.italic), lp(top = dp(8)))
        }
        if (l == Lang.AR && item.arabic.isNotBlank()) impulseBox.addView(arabic(item.arabic, 21f * s), lp(top = dp(8)))
        else {
            impulseBox.addView(divider())
            impulseBox.addView(text(item.meaning[l], 15f * s, C.cream, Fonts.regular))
        }
        if (item.source.isNotBlank()) impulseBox.addView(text("— " + item.source, 11f * s, C.muted, Fonts.medium, Gravity.END), lp(top = dp(8)))
        if (onHide != null) impulseBox.addView(hideButton(12f * fs, onHide), LinearLayout.LayoutParams(-2, -2).apply { gravity = Gravity.END; topMargin = dp(8) })
    }

    /** Text in einen Seitenplatz setzen; längere Werte (H:MM:SS) schrumpfen, damit sie in den Platz passen. */
    private fun sideText(tv: TextView, value: String, baseSp: Float = lineSideSp) {
        tv.text = value
        if (baseSp <= 0f) return
        val f = if (value.length > 5) 5.4f / value.length else 1f
        tv.setTextSize(android.util.TypedValue.COMPLEX_UNIT_SP, baseSp * f)
    }

    /** Beschriftung über einem Seitenplatz; lange Wörter werden kleiner, statt abgeschnitten zu werden. */
    private fun fitLabel(tv: TextView?, value: String) {
        if (tv != null) fitLine(tv, value, labelSp, sideMaxPx.toFloat())
    }

    private fun onTick() {
        val now = ZonedDateTime.now(ZoneId.systemDefault())
        updateAdhanBar()
        dimmer.update(prefs, now.toLocalTime(), forceBright = AdhanService.playing || SahurService.ringing)
        val next = nextEvent
        val prev = prevEvent
        if (next == null || prev == null || !now.isBefore(next.time)) {
            refreshAll(); return
        }
        val target = ramTarget
        if (target != null && !now.isBefore(target.to)) { refreshAll(); return } // Imsak erreicht
        // Ramadan: Countdown bis Iftar bzw. Sahur-Ende statt bis zum nächsten Gebet
        val ram = target?.takeIf {
            prefs.ramadanCountdown == 0 || (prefs.ramadanCountdown == 1 && !now.isBefore(it.to.minusHours(2)))
        }
        // Uhr ohne Sekunden
        val hm = now.format(hhmm)
        clockView.text = hm  // kann unten je nach Einstellung „Groß in der Mitte“ durch die Restzeit ersetzt werden

        val l = prefs.lang
        val name = when {
            ram == null -> S.prayerNames[next.prayer][l]
            lineMode && wide -> if (ram.iftar) S.untilIftarLong[l] else S.untilSahurLong[l]
            else -> if (ram.iftar) S.untilIftar[l] else S.untilSahur[l]
        }
        nextArabic.text = if (ram == null) S.prayerArabic[next.prayer] else if (ram.iftar) S.iftarArabic else S.sahurArabic
        val arabicPx = if (lineMode && nextArabic.visibility == View.VISIBLE) nextArabic.paint.measureText(nextArabic.text.toString()) + dp(10f * lineK) else 0f
        fitLine(nextName, name, nameSp, nameMaxPx - arabicPx)
        val s = Duration.between(now, ram?.to ?: next.time).seconds
        val cd = if (s >= 3600) "%d:%02d:%02d".format(s / 3600, (s % 3600) / 60, s % 60)
        else "%02d:%02d".format(s / 60, s % 60)
        val prayerTime = (ram?.to ?: next.time).format(hhmm)
        val atText = S.atLabel[l].format(if (ram == null) S.prayerNames[next.prayer][l] else if (ram.iftar) S.iftar[l] else S.imsak[l]).uppercase()
        val leftText = S.leftLabel[l].uppercase()
        // Was groß in der Mitte steht, ist einstellbar; die Werte tauschen nur den Platz,
        // die Schriftgröße gehört zur Position.
        when (if (ram != null) 0 else prefs.ringBig.coerceIn(0, 2)) { // im Ramadan steht der Countdown in der Mitte
            1 -> { // Mitte: Gebetszeit · links Uhr · rechts Restzeit
                bigValue.text = prayerTime
                if (lineMode) {
                    fitLabel(nowLabelView, S.nowLabel[l].uppercase()); sideText(clockView, hm)
                    fitLabel(atLabel, leftText); sideText(smallValue, cd)
                } else smallValue.text = S.remainingFmt[l].format(cd)
            }
            2 -> { // Mitte: Uhr · links Restzeit · rechts Gebetszeit
                bigValue.text = hm
                if (lineMode) {
                    fitLabel(nowLabelView, leftText); sideText(clockView, cd)
                    fitLabel(atLabel, atText); sideText(smallValue, prayerTime)
                } else {
                    sideText(clockView, cd, headClockSp)
                    smallValue.text = S.at[l].format(prayerTime)
                }
            }
            else -> { // Standard: Mitte Restzeit · links Uhr · rechts Gebetszeit
                bigValue.text = cd
                if (lineMode) {
                    fitLabel(nowLabelView, S.nowLabel[l].uppercase()); sideText(clockView, hm)
                    fitLabel(atLabel, atText); sideText(smallValue, prayerTime)
                } else {
                    if (headClockSp > 0f) clockView.setTextSize(android.util.TypedValue.COMPLEX_UNIT_SP, headClockSp)
                    smallValue.text = S.at[l].format(prayerTime)
                }
            }
        }

        val from = ram?.from ?: prev.time
        val total = Duration.between(from, ram?.to ?: next.time).seconds.coerceAtLeast(1)
        val done = Duration.between(from, now).seconds
        ring.progress = done.toFloat() / total
        segBar?.progress = done.toFloat() / total
        art?.let { a ->
            a.progress = done.toFloat() / total
            a.nowHour = now.hour + now.minute / 60f + now.second / 3600f
            a.nextIndex = next.prayer
            if (now.second == 0 || a.times === artTimes) {
                val t = prefs.timesFor(now.toLocalDate(), now.zone)
                a.times = FloatArray(6) { t[it].hour + t[it].minute / 60f }
            }
        }

        if (now.second == 0 && builtKey != uiKey()) { buildUi(); refreshAll(); return }
        restView?.let { v -> restText(now)?.let(::restLabel)?.let { if (v.text.toString() != it.toString()) v.text = it } }
        if (now.second == 0) {
            dateView.text = S.gregorian(now.toLocalDate(), l)
            hijriView.text = S.hijri(now.toLocalDate(), Ramadan.displayOffset(prefs, now.toLocalDate()), l)
            updateRamadanHeader(now)
            buildImpulse(now)
        }
    }

    private fun openGuide(prayer: Int) {
        startActivity(Intent(this, GuideActivity::class.java).putExtra(GuideActivity.EXTRA_PRAYER, prayer))
    }

    // ---------------------------------------------------------------- Berechtigungen & Standort

    private fun askInitialPermissions() {
        val wanted = mutableListOf<String>()
        if (!prefs.hasLocation && !LocationHelper.hasPermission(this)) wanted.add(Manifest.permission.ACCESS_COARSE_LOCATION)
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) wanted.add(Manifest.permission.POST_NOTIFICATIONS)
        if (wanted.isNotEmpty()) requestPermissions(wanted.toTypedArray(), 1)
        else if (!prefs.hasLocation) autoLocate()
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (LocationHelper.hasPermission(this) && !prefs.hasLocation) autoLocate()
    }

    private fun autoLocate() {
        LocationHelper.locate(this) { loc ->
            if (loc != null && prefs.autoLocation) {
                val old = android.location.Location("old").apply { latitude = prefs.lat; longitude = prefs.lng }
                if (prefs.hasLocation && prefs.place.isNotBlank() && old.distanceTo(loc) < 3000f) return@locate
                prefs.lat = loc.latitude
                prefs.lng = loc.longitude
                refreshAll()
                AlarmScheduler.reschedule(this)
                LocationHelper.placeName(this, loc.latitude, loc.longitude) { name ->
                    if (name != null) { prefs.place = name; refreshAll() }
                }
            }
        }
    }
}
