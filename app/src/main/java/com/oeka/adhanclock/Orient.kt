package com.oeka.adhanclock

import android.content.Context
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.ColorFilter
import android.graphics.Paint
import android.graphics.Path
import android.graphics.PixelFormat
import android.graphics.RadialGradient
import android.graphics.RectF
import android.graphics.Shader
import android.graphics.drawable.Drawable
import android.view.View
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt
import kotlin.math.sin

/**
 * Orientalische Schmuckelemente für die Designs „Fanus“ und „Mashrabiya“:
 * achtzackige Sterne (Girih-Muster), hängende Laternen, Gitterband, Spitzbogen, warmes Licht.
 */
object Orient {

    /** Achtzackiger Stern als Pfad (abwechselnd äußerer/innerer Radius). */
    fun star8(path: Path, cx: Float, cy: Float, r: Float, inner: Float = r * 0.62f) {
        path.reset()
        for (i in 0 until 16) {
            val a = Math.PI / 8 * i - Math.PI / 2
            val rr = if (i % 2 == 0) r else inner
            val x = cx + (rr * cos(a)).toFloat()
            val y = cy + (rr * sin(a)).toFloat()
            if (i == 0) path.moveTo(x, y) else path.lineTo(x, y)
        }
        path.close()
    }

    /** Feines Girih-Muster: Sternumrisse mit Verbindungslinien, über die ganze Fläche. */
    fun drawGirih(c: Canvas, w: Float, h: Float, tile: Float, color: Int, stroke: Float) {
        val p = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.STROKE; strokeWidth = stroke; this.color = color }
        val path = Path()
        val r = tile * 0.26f
        var y = 0f
        while (y < h + tile) {
            var x = 0f
            while (x < w + tile) {
                val cx = x + tile / 2; val cy = y + tile / 2
                star8(path, cx, cy, r)
                c.drawPath(path, p)
                c.drawLine(x, cy, cx - r, cy, p); c.drawLine(cx + r, cy, x + tile, cy, p)
                c.drawLine(cx, y, cx, cy - r, p); c.drawLine(cx, cy + r, cx, y + tile, p)
                x += tile
            }
            y += tile
        }
    }

    /** Warmer Lichtschein (radial). */
    fun glow(c: Canvas, cx: Float, cy: Float, r: Float, color: Int) {
        val p = Paint(Paint.ANTI_ALIAS_FLAG)
        p.shader = RadialGradient(cx, cy, max(r, 1f), color, Color.TRANSPARENT, Shader.TileMode.CLAMP)
        c.drawCircle(cx, cy, r, p)
    }

    /** Liegende Mondsichel (offen nach rechts) als Pfad. */
    fun crescent(path: Path, cx: Float, cy: Float, r: Float) {
        path.reset()
        path.addCircle(cx, cy, r, Path.Direction.CW)
        val cut = Path().apply { addCircle(cx + r * 0.46f, cy - r * 0.1f, r * 0.84f, Path.Direction.CW) }
        path.op(cut, Path.Op.DIFFERENCE)
    }

    /** Hängende Laterne (Fanus) mit Kette und Lichtschein. [top] = Oberkante des Laternenkörpers. */
    fun drawLantern(c: Canvas, cx: Float, top: Float, scale: Float, lamp: Int, accent: Int, dp1: Float, halo: Boolean = true) {
        val w = 26f * scale * dp1
        val h = 44f * scale * dp1
        if (halo) glow(c, cx, top + h * 0.55f, 70f * scale * dp1, alpha(lamp, 120))
        val p = Paint(Paint.ANTI_ALIAS_FLAG)
        p.color = accent; p.strokeWidth = 1.5f * dp1
        c.drawLine(cx, 0f, cx, top, p)
        val body = Path().apply {
            moveTo(cx - w * 0.5f, top + h * 0.22f)
            lineTo(cx - w * 0.32f, top + h * 0.92f)
            lineTo(cx + w * 0.32f, top + h * 0.92f)
            lineTo(cx + w * 0.5f, top + h * 0.22f)
            close()
        }
        p.style = Paint.Style.FILL; p.color = alpha(lamp, 220)
        c.drawPath(body, p)
        p.style = Paint.Style.STROKE; p.color = accent; p.strokeWidth = 1.6f * dp1
        c.drawPath(body, p)
        c.drawLine(cx, top + h * 0.22f, cx, top + h * 0.92f, p)
        p.style = Paint.Style.FILL
        val cap = Path().apply {
            moveTo(cx - w * 0.42f, top + h * 0.22f)
            quadTo(cx, top - h * 0.08f, cx + w * 0.42f, top + h * 0.22f)
            close()
        }
        c.drawPath(cap, p)
        val foot = Path().apply {
            moveTo(cx - w * 0.18f, top + h * 0.92f); lineTo(cx, top + h * 1.08f); lineTo(cx + w * 0.18f, top + h * 0.92f); close()
        }
        c.drawPath(foot, p)
        val star = Path(); star8(star, cx, top + h * 0.56f, w * 0.2f)
        p.color = Color.parseColor("#FFF3D6")
        c.drawPath(star, p)
    }
}

/** Fortschrittsleiste aus kleinen Quadraten: füllt sich von links nach rechts und leuchtet, das vorderste am hellsten. */
class SegmentBar(context: Context, private val stars: Boolean) : View(context) {
    var progress = 0f
        set(v) { val n = v.coerceIn(0f, 1f); if (n != field) { field = n; invalidate() } }
    private val p = Paint(Paint.ANTI_ALIAS_FLAG)
    private val r = RectF()

    init { setLayerType(LAYER_TYPE_SOFTWARE, null) } // schmale Leiste: Leuchten per Schatten

    private val star = Path()

    override fun onDraw(c: Canvas) {
        val w = width.toFloat(); val h = height.toFloat()
        if (w <= 0f) return
        val pad = h * 0.25f // Platz fürs Leuchten
        val sq = h - pad * 2
        val gap = sq * 0.4f
        val ends = if (stars) sq * 1.8f else 0f
        if (stars) {
            p.clearShadowLayer(); p.color = alpha(C.gold, 220)
            Orient.star8(star, ends * 0.45f, h / 2, sq * 0.62f); c.drawPath(star, p)
            Orient.star8(star, w - ends * 0.45f, h / 2, sq * 0.62f); c.drawPath(star, p)
        }
        val x0 = pad + ends
        val avail = w - 2 * x0
        val n = max(8, ((avail + gap) / (sq + gap)).toInt())
        val step = (avail + gap) / n
        val lit = (progress * n).roundToInt()
        for (i in 0 until n) {
            val x = x0 + i * step
            r.set(x, pad, x + step - gap, pad + sq)
            val on = i < lit
            if (on) {
                val a = (0.45f + 0.55f * (i + 1f) / max(lit, 1)).coerceAtMost(1f)
                p.color = alpha(C.gold, (a * 255).toInt())
                p.setShadowLayer(if (i == lit - 1) pad * 1.6f else pad * 0.7f, 0f, 0f, alpha(C.gold, if (i == lit - 1) 230 else 120))
            } else {
                p.color = alpha(C.cream, if (C.light) 40 else 36)
                p.clearShadowLayer()
            }
            c.drawRoundRect(r, sq * 0.18f, sq * 0.18f, p)
        }
        p.clearShadowLayer()
    }
}

/** Hintergrund der Timer-Zeile: warmer Lichtschein in der Mitte, optional Spitzbogen mit Stern (Mashrabiya). */
class TimerGlowDrawable(
    private val lamp: Int, private val accent: Int, private val arch: Boolean, private val dp1: Float, private val glow: Boolean = true,
    /** Ramadan-Schmuck (Mondsichel, Laternen, Sterne) – null = wie immer. */
    private val decor: Ramadan.Decor? = null, private val wide: Boolean = true, private val k: Float = 1f,
) : Drawable() {
    companion object {
        /** Platz über der Timer-Zeile für den Schmuck (dp, vor Skalierung). */
        fun topSpace(wide: Boolean) = if (wide) 30f else 40f
    }

    private fun drawDecor(c: Canvas, left: Float, right: Float, top: Float, d: Ramadan.Decor) {
        val u = dp1 * k
        val cx = (left + right) / 2
        if (d.moon) {
            p.style = Paint.Style.FILL; p.color = accent
            val path = Path()
            Orient.crescent(path, cx, top + u * (if (wide) 11f else if (arch) 24f else 16f), u * (if (wide) 10f else 7.5f))
            c.drawPath(path, p)
        }
        for (side in 0..1) {
            fun x(v: Float) = if (side == 0) left + v * u else right - v * u
            if (d.lanterns) {
                if (wide) {
                    Orient.drawLantern(c, x(32f), top + u * 20f, 0.8f * k, lamp, accent, dp1, halo = glow)
                    Orient.drawLantern(c, x(82f), top + u * 8f, 0.52f * k, lamp, accent, dp1, halo = glow)
                } else {
                    Orient.drawLantern(c, x(16f), top + u * 14f, 0.56f * k, lamp, accent, dp1, halo = glow)
                    Orient.drawLantern(c, x(46f), top + u * 6f, 0.38f * k, lamp, accent, dp1, halo = glow)
                }
            }
            if (d.stars) {
                val star = Path()
                val pts = if (wide) floatArrayOf(58f, 48f, 3f, 116f, 26f, 4f, 150f, 52f, 2.6f, 8f, 12f, 2.6f, 196f, 14f, 3f)
                else floatArrayOf(31f, 36f, 2.2f, 60f, 30f, 2.4f, 4f, 48f, 2f, 64f, 6f, 1.8f)
                for (i in pts.indices step 3) {
                    p.style = Paint.Style.FILL; p.color = alpha(accent, 210)
                    Orient.star8(star, x(pts[i]), top + u * pts[i + 1], u * pts[i + 2], u * pts[i + 2] * 0.45f)
                    c.drawPath(star, p)
                }
            }
        }
    }

    private val p = Paint(Paint.ANTI_ALIAS_FLAG)
    override fun draw(c: Canvas) {
        val b = bounds
        val cx = b.exactCenterX(); val cy = b.exactCenterY()
        if (glow) Orient.glow(c, cx, cy, min(b.width() * 0.32f, b.height() * 1.4f), alpha(lamp, 95))
        decor?.let { drawDecor(c, b.left.toFloat(), b.right.toFloat(), b.top.toFloat(), it) }
        if (!arch) return
        val aw = min(b.width() * (if (decor == null) 0.42f else if (wide) 0.49f else 0.62f), b.height() * 2.3f)
        val l = cx - aw / 2; val r = cx + aw / 2
        val top = when {
            decor == null -> b.top + b.height() * 0.06f
            wide -> b.top + dp1 * k * 25f
            else -> b.top + dp1 * k * 8f
        }
        val bottom = b.bottom.toFloat() + dp1 * 6
        fun arc(inset: Float): Path {
            val ll = l + inset; val rr = r - inset; val tt = top + inset
            // mit Schmuck im Querformat flacher, damit der längere Text („Noch bis Sahur-Ende“) darunter passt
            val flat = decor != null && wide
            val sp = tt + if (flat) dp1 * k * 56f else (bottom - tt) * 0.45f
            val bend = if (flat) 0.05f else 0.35f
            return Path().apply {
                moveTo(ll, bottom); lineTo(ll, sp)
                quadTo(ll, tt + (sp - tt) * bend, cx, tt)
                quadTo(rr, tt + (sp - tt) * bend, rr, sp)
                lineTo(rr, bottom)
            }
        }
        p.style = Paint.Style.STROKE
        p.color = alpha(accent, 90); p.strokeWidth = 2f * dp1
        c.drawPath(arc(0f), p)
        p.color = alpha(accent, 46); p.strokeWidth = 1f * dp1
        c.drawPath(arc(10f * dp1), p)
        if (decor?.moon == true) return // die Mondsichel ersetzt den Stern
        p.style = Paint.Style.FILL; p.color = alpha(accent, 180)
        val s = Path(); Orient.star8(s, cx, top - 2f * dp1, 8f * dp1)
        c.drawPath(s, p)
    }
    override fun setAlpha(alpha: Int) {}
    override fun setColorFilter(colorFilter: ColorFilter?) {}
    @Deprecated("Deprecated in Java")
    override fun getOpacity() = PixelFormat.TRANSLUCENT
}

/** Ramadan-Schmuck in den Ecken der großen Grafik (alle Designs außer Fanus/Mashrabiya). */
class CornerDecorView(context: Context, private val decor: Ramadan.Decor, private val textLeft: Boolean = false) : View(context) {
    private val p = Paint(Paint.ANTI_ALIAS_FLAG)
    private val path = Path()
    private val lamp = C.skin?.let { col(it.p.accent) } ?: C.gold

    override fun onDraw(c: Canvas) {
        val s = min(width, height).toFloat()
        val dp1 = resources.displayMetrics.density
        val k = s / (dp1 * 300f)
        val w = width.toFloat()
        if (decor.lanterns) {
            // steht der Text links oben, hängt die Laterne rechts neben der Mondsichel
            Orient.drawLantern(c, if (textLeft) w - s * 0.2f else s * 0.055f, s * 0.035f, 0.95f * k, lamp, C.gold, dp1, halo = false)
            if (!decor.moon) Orient.drawLantern(c, w - s * 0.055f, s * 0.035f, 0.95f * k, lamp, C.gold, dp1, halo = false)
        }
        p.color = C.gold
        if (decor.moon) {
            Orient.crescent(path, w - s * 0.07f, s * 0.075f, s * 0.05f)
            c.drawPath(path, p)
        }
        if (decor.stars) {
            p.color = alpha(C.gold, 210)
            for ((x, y) in listOf(0.03f to 0.9f, 0.1f to 0.96f, 0.97f to 0.9f, 0.9f to 0.97f, 0.14f to 0.05f, 0.86f to 0.03f)) {
                Orient.star8(path, w * x, height * y, s * 0.014f, s * 0.006f)
                c.drawPath(path, p)
            }
        }
    }
}

/** Gitterband (Mashrabiya): Rauten mit kleinen Sternen, abgerundeter Rahmen. */
class LatticeDrawable(private val accent: Int, private val dp1: Float) : Drawable() {
    private val p = Paint(Paint.ANTI_ALIAS_FLAG)
    override fun draw(c: Canvas) {
        val b = bounds
        val rad = 20f * dp1
        val rect = RectF(b)
        val save = c.save()
        val clip = Path().apply { addRoundRect(rect, rad, rad, Path.Direction.CW) }
        c.clipPath(clip)
        val t = 28f * dp1
        val star = Path()
        var y = b.top.toFloat()
        while (y < b.bottom) {
            var x = b.left.toFloat()
            while (x < b.right) {
                p.style = Paint.Style.STROKE; p.strokeWidth = dp1; p.color = alpha(accent, 56)
                val d = Path().apply { moveTo(x + t / 2, y); lineTo(x + t, y + t / 2); lineTo(x + t / 2, y + t); lineTo(x, y + t / 2); close() }
                c.drawPath(d, p)
                p.style = Paint.Style.FILL; p.color = alpha(accent, 46)
                Orient.star8(star, x + t / 2, y + t / 2, 5f * dp1)
                c.drawPath(star, p)
                x += t
            }
            y += t
        }
        c.restoreToCount(save)
        p.style = Paint.Style.STROKE; p.strokeWidth = 1.5f * dp1; p.color = alpha(accent, 76)
        c.drawRoundRect(rect.apply { inset(dp1, dp1) }, rad, rad, p)
    }
    override fun setAlpha(alpha: Int) {}
    override fun setColorFilter(colorFilter: ColorFilter?) {}
    @Deprecated("Deprecated in Java")
    override fun getOpacity() = PixelFormat.TRANSLUCENT
}

/** Kleine Sternrosette oben rechts (z. B. in der Hadith-Box). */
class RosetteDrawable(private val accent: Int, private val size: Float, private val inset: Float) : Drawable() {
    private val p = Paint(Paint.ANTI_ALIAS_FLAG)
    private val path = Path()
    override fun draw(c: Canvas) {
        val b = bounds
        p.color = alpha(accent, 205)
        val x = if (layoutDirection == View.LAYOUT_DIRECTION_RTL) b.left + inset + size else b.right - inset - size // Arabisch: links
        Orient.star8(path, x, b.top + inset + size, size)
        c.drawPath(path, p)
    }
    override fun setAlpha(alpha: Int) {}
    override fun setColorFilter(colorFilter: ColorFilter?) {}
    @Deprecated("Deprecated in Java")
    override fun getOpacity() = PixelFormat.TRANSLUCENT
}
