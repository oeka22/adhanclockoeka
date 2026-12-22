package com.oeka.adhanclock

import android.app.Activity
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Path
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import java.time.LocalTime
import java.time.format.DateTimeFormatter

/** Großer Spitzbogen mit Mondsichel und hängenden Laternen (Sahur- und Iftar-Bildschirm). */
class RamadanArchView(context: Context, private val k: Float) : View(context) {
    private val p = Paint(Paint.ANTI_ALIAS_FLAG)
    private val path = Path()
    private val lamp = C.skin?.let { col(it.heroBg) } ?: C.gold

    /** Abstand, ab dem der Text unter der Mondsichel beginnen darf. */
    fun textTop() = (context.dp(1f) * k * 142f).toInt()

    override fun onDraw(c: Canvas) {
        val d = context.dp(1f).toFloat() * k
        val w = width.toFloat(); val h = height.toFloat(); val cx = w / 2
        val inset = d * 10; val top = d * 52
        fun arch(i: Float) {
            val l = inset + i; val r = w - inset - i; val t = top + i
            val sp = t + (w * 0.38f)
            path.reset()
            path.moveTo(l, h); path.lineTo(l, sp)
            path.cubicTo(l, t + (sp - t) * 0.42f, l + (r - l) * 0.2f, t + (sp - t) * 0.26f, cx, t)
            path.cubicTo(r - (r - l) * 0.2f, t + (sp - t) * 0.26f, r, t + (sp - t) * 0.42f, r, sp)
            path.lineTo(r, h)
            c.drawPath(path, p)
        }
        p.style = Paint.Style.STROKE
        p.color = alpha(C.gold, 120); p.strokeWidth = maxOf(1f, d * 1.8f); arch(0f)
        p.color = alpha(C.gold, 56); p.strokeWidth = maxOf(1f, d); arch(d * 9)
        p.style = Paint.Style.FILL
        val halo = C.skin?.plain != true
        for (side in 0..1) {
            fun x(v: Float) = if (side == 0) v else w - v
            Orient.drawLantern(c, x(d * 42), d * 98, 0.95f * k, lamp, C.gold, context.dp(1f).toFloat(), halo)
            Orient.drawLantern(c, x(d * 92), d * 40, 0.55f * k, lamp, C.gold, context.dp(1f).toFloat(), halo)
        }
        p.color = C.gold
        Orient.crescent(path, cx, top + d * 52, d * 21)
        c.drawPath(path, p)
    }
}

/** Gemeinsamer Aufbau von Sahur- und Iftar-Bildschirm: Bogen mit Uhr, Text-Karte, Knöpfe. */
abstract class RamadanScreen : Activity() {
    protected lateinit var prefs: Prefs
    protected lateinit var subView: TextView
    private lateinit var clockView: TextView
    private lateinit var clapInfo: TextView
    protected lateinit var buttons: LinearLayout
    protected var wide = false
    protected var k = 1f
    protected val handler = Handler(Looper.getMainLooper())
    private val hhmm = DateTimeFormatter.ofPattern("HH:mm")

    protected abstract val title: T
    protected abstract val titleArabic: String
    protected abstract val cardTitle: T
    protected abstract val item: DailyItem
    /** Uhrzeit, Untertitel und Knöpfe auffrischen (jede Sekunde und bei Ereignissen). */
    protected abstract fun update()
    /** Broadcast, der das Ende des Tons meldet. */
    protected abstract val finishedAction: String
    protected abstract fun onSoundFinished()
    /** Klatsch-Erkennung anfordern; true = Hinweis anzeigen. */
    protected abstract fun clapReady(): Boolean

    private val tick = object : Runnable {
        override fun run() {
            clockView.text = LocalTime.now().format(hhmm)
            clapInfo.visibility = if (clapReady()) View.VISIBLE else View.GONE
            update()
            handler.postDelayed(this, 1000)
        }
    }

    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (intent.action == finishedAction) { onSoundFinished(); return }
            val n = intent.getIntExtra("n", 0).coerceIn(0, 3)
            clapInfo.text = if (n == 0) S.orClap[prefs.lang] else "●".repeat(n) + "○".repeat(3 - n)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        prefs = Prefs(this)
        C.applyTo(this, prefs.theme)
        if (Build.VERSION.SDK_INT >= 27) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON)
        }
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        build()
        val f = IntentFilter(finishedAction).apply { addAction(AdhanService.ACTION_CLAP_COUNT) }
        if (Build.VERSION.SDK_INT >= 33) registerReceiver(receiver, f, Context.RECEIVER_NOT_EXPORTED)
        else @Suppress("UnspecifiedRegisterReceiverFlag") registerReceiver(receiver, f)
    }

    private fun build() {
        val l = prefs.lang
        val sw = resources.configuration.screenWidthDp.toFloat()
        val sh = resources.configuration.screenHeightDp.toFloat()
        wide = sw >= 600f && sw > sh
        k = (if (wide) minOf(sw / 1280f, sh / 800f) else minOf(sw / 390f, sh / 760f)).coerceIn(0.42f, 2f)

        val root = FrameLayout(this)
        root.addView(PatternBackground(this).apply { cornerLanterns = false }, FrameLayout.LayoutParams(-1, -1))

        // ---- Bogen mit Name, Uhrzeit und Untertitel
        val arch = FrameLayout(this)
        val deco = RamadanArchView(this, k)
        arch.addView(deco, FrameLayout.LayoutParams(-1, -1))
        val mid = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL; gravity = Gravity.CENTER
            setPadding(dp(30f * k), deco.textTop(), dp(30f * k), dp(10f * k))
        }
        mid.addView(text(title[l], (if (wide) 38f else 28f) * k, C.gold, SkinFonts.nameBold(), Gravity.CENTER).apply { maxLines = 1 })
        if (prefs.showArabic) mid.addView(text(titleArabic, (if (wide) 32f else 24f) * k, C.muted, Fonts.serif, Gravity.CENTER).apply { maxLines = 1 })
        clockView = text(LocalTime.now().format(hhmm), 60f, C.cream, Fonts.light, Gravity.CENTER).apply {
            includeFontPadding = false; fontFeatureSettings = "tnum"; maxLines = 1
            setAutoSizeTextTypeUniformWithConfiguration(20, 300, 1, TypedValue.COMPLEX_UNIT_SP)
        }
        mid.addView(clockView, LinearLayout.LayoutParams(-1, dp((if (wide) 150f else 98f) * k)).apply { topMargin = dp(4f * k) })
        subView = text("", (if (wide) 22f else 17f) * k, C.muted, Fonts.regular, Gravity.CENTER).apply { minLines = if (wide) 1 else 2 }
        mid.addView(subView, lp(top = dp(8f * k)))
        arch.addView(mid, FrameLayout.LayoutParams(-1, -1))

        // ---- Karte mit Hadith bzw. Bittgebet
        val item = this.item
        val box = card(((if (wide) 28f else 18f) * k).toInt())
        box.addView(text(cardTitle[l].uppercase(), (if (wide) 16f else 11.5f) * k, C.gold, Fonts.bold).apply { letterSpacing = 0.14f })
        if (prefs.showArabic || l == Lang.AR) box.addView(arabic(item.arabic, (if (wide) 34f else 26f) * k), lp(top = dp(8f * k)))
        val translit = item.translit
        if (prefs.showTranslit && translit != null) box.addView(text(translit, (if (wide) 19f else 14f) * k, C.teal, Fonts.regular), lp(top = dp(8f * k)))
        if (l != Lang.AR) box.addView(text(item.meaning[l], (if (wide) 23f else 16.5f) * k, C.cream, SkinFonts.body()), lp(top = dp(8f * k)))
        if (item.source.isNotBlank()) box.addView(text("— " + item.source, (if (wide) 16f else 12.5f) * k, C.muted, Fonts.medium), lp(top = dp(8f * k)))

        buttons = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL; isBaselineAligned = false }
        clapInfo = text(S.orClap[l], (if (wide) 16f else 13f) * k, C.muted, Fonts.regular, Gravity.CENTER).apply { visibility = View.GONE }

        if (wide) {
            val row = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL; gravity = Gravity.CENTER_VERTICAL; fitsSystemWindows = true
                setPadding(dp(70f * k), 0, dp(56f * k), 0)
            }
            row.addView(arch, LinearLayout.LayoutParams(0, -1, 1f).apply { bottomMargin = dp(60f * k) })
            val right = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL; gravity = Gravity.CENTER_VERTICAL }
            right.addView(MaxHeightScroll(this, dp(sh * 0.62f)).apply { addView(box) }, lp())
            right.addView(buttons, lp(top = dp(22f * k)))
            right.addView(clapInfo, lp(top = dp(16f * k)))
            row.addView(right, LinearLayout.LayoutParams(0, -1, 1f).apply { leftMargin = dp(52f * k) })
            root.addView(row, FrameLayout.LayoutParams(-1, -1))
        } else {
            val col = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL; fitsSystemWindows = true
                setPadding(dp(20f * minOf(k, 1.4f)), 0, dp(20f * minOf(k, 1.4f)), dp(20f * k))
            }
            val inner = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
            inner.addView(arch, lp(h = dp(392f * k)))
            inner.addView(box, lp(top = dp(14f * k)))
            col.addView(ScrollView(this).apply { isVerticalScrollBarEnabled = false; addView(inner) }, LinearLayout.LayoutParams(-1, 0, 1f))
            col.addView(buttons, lp(top = dp(14f * k)))
            col.addView(clapInfo, lp(top = dp(12f * k)))
            root.addView(col, FrameLayout.LayoutParams(-1, -1))
        }
        setContentView(root)
    }

    /** Knöpfe neu setzen: der erste ist hervorgehoben, wenn [primary]. */
    protected fun setButtons(vararg list: Triple<String, Boolean, () -> Unit>) {
        buttons.removeAllViews()
        list.forEachIndexed { i, (label, primary, onClick) ->
            buttons.addView(text(label, 18f * k, if (primary) C.onAccent else C.cream, Fonts.bold, Gravity.CENTER).apply {
                maxLines = 1
                setAutoSizeTextTypeUniformWithConfiguration(8, ((if (wide) 21f else 17f) * k).toInt().coerceAtLeast(9), 1, TypedValue.COMPLEX_UNIT_SP)
                val r = dp(29f * k).toFloat()
                background = if (primary) roundRect(C.gold, r) else roundRect(C.card, r, C.cardStroke, dp(1))
                setPadding(dp(12f * k), 0, dp(12f * k), 0)
                clickableRipple(r)
                setOnClickListener { onClick() }
            }, LinearLayout.LayoutParams(0, maxOf(dp(44), dp((if (wide) 64f else 56f) * k)), 1f).apply { if (i > 0) marginStart = dp(12f * k) })
        }
    }

    override fun onResume() {
        super.onResume()
        handler.removeCallbacks(tick)
        handler.post(tick)
    }

    override fun onPause() {
        super.onPause()
        handler.removeCallbacks(tick)
    }

    override fun onDestroy() {
        try { unregisterReceiver(receiver) } catch (_: Exception) {}
        handler.removeCallbacksAndMessages(null)
        super.onDestroy()
    }
}

/** Scrollbereich, der höchstens [max] Pixel hoch wird. */
class MaxHeightScroll(context: Context, private val max: Int) : ScrollView(context) {
    override fun onMeasure(w: Int, h: Int) {
        val limit = if (MeasureSpec.getMode(h) == MeasureSpec.UNSPECIFIED) max else minOf(max, MeasureSpec.getSize(h))
        super.onMeasure(w, MeasureSpec.makeMeasureSpec(limit, MeasureSpec.AT_MOST))
    }
}

/** Vollbild zum Sahur-Wecker: Uhrzeit, Zeit bis Imsak, Hadith, Stopp und Schlummern. */
class SahurActivity : RamadanScreen() {
    override val title get() = S.sahur
    override val titleArabic get() = S.sahurArabic
    override val cardTitle get() = S.hadithSahur
    override val item get() = RamadanContent.sahur
    override val finishedAction get() = SahurService.ACTION_FINISHED
    private var canSnooze: Boolean? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (!SahurService.ringing) handler.postDelayed({ if (!SahurService.ringing) finish() }, 1500)
    }

    override fun update() {
        val l = prefs.lang
        subView.text = Notifications.imsakText(SahurService.imsakAt, l)
        // Schlummern nur anbieten, solange es noch vor Imsak wieder klingeln kann
        val can = System.currentTimeMillis() + prefs.sahurSnooze * 60_000L < SahurService.imsakAt
        if (can == canSnooze) return
        canSnooze = can
        val stop = Triple(S.stop[l], true) { SahurService.stop(this); finish() }
        if (can) setButtons(stop, Triple(S.snoozeFor[l].format(prefs.sahurSnooze), false) { SahurService.snooze(this); finish() })
        else setButtons(stop)
    }

    override fun clapReady(): Boolean {
        if (!SahurService.ringing || !SahurService.clapAllowed(this)) return false
        SahurService.enableClap(this)
        return true
    }

    override fun onSoundFinished() { if (!isFinishing) finish() }
}

/** Vollbild zu Maghrib im Ramadan: Bittgebet zum Fastenbrechen; bleibt einige Minuten sichtbar. */
class IftarActivity : RamadanScreen() {
    companion object {
        fun intent(ctx: Context): Intent = Intent(ctx, IftarActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
    }

    override val title get() = S.iftar
    override val titleArabic get() = S.iftarArabic
    override val cardTitle get() = S.iftarDuaTitle
    override val item get() = RamadanContent.iftarDuas[prefs.iftarDua]
    override val finishedAction get() = AdhanActivity.ACTION_FINISHED
    private var state = -1

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handler.postDelayed({ if (!isFinishing) finish() }, prefs.iftarMinutes * 60_000L)
    }

    override fun update() {
        val s = if (!AdhanService.playing) 0 else if (AdhanService.adhkarPhase) 2 else 1
        if (s == state) return
        state = s
        val l = prefs.lang
        subView.text = S.timeForIftar[l] + when (s) { 1 -> "\n" + S.adhanPlaying[l]; 2 -> "\n" + S.adhkarPlaying[l]; else -> "" }
        val close = Triple(S.close[l], false) { finish() }
        if (s == 0) setButtons(close)
        else setButtons(Triple(if (s == 1) S.stopAdhan[l] else S.stopAdhkar[l], true) { AdhanService.stop(this, AdhanService.R_BUTTON) }, close)
    }

    override fun clapReady(): Boolean {
        if (!AdhanService.playing || !prefs.clapToStop ||
            checkSelfPermission(android.Manifest.permission.RECORD_AUDIO) != android.content.pm.PackageManager.PERMISSION_GRANTED) return false
        AdhanService.enableClap(this)
        return true
    }

    override fun onSoundFinished() = update()
}
