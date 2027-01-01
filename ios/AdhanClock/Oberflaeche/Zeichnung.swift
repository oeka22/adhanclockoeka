import SwiftUI

/// Orientalische Schmuckelemente: achtzackige Sterne, Girih-Muster, Laternen, Mondsichel, Lichtschein.
enum Orient {
    static func star8(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat, _ inner: CGFloat? = nil) -> Path {
        Path { p in
            for i in 0..<16 {
                let a = Double.pi / 8 * Double(i) - .pi / 2
                let rr = i % 2 == 0 ? r : inner ?? r * 0.62
                let pt = CGPoint(x: cx + rr * cos(a), y: cy + rr * sin(a))
                if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
            }
            p.closeSubpath()
        }
    }

    static func girih(_ c: GraphicsContext, _ s: CGSize, tile: CGFloat, _ color: RGB, _ stroke: CGFloat) {
        let r = tile * 0.26
        var path = Path()
        for y in Swift.stride(from: CGFloat(0), to: s.height + tile, by: tile) {
            for x in Swift.stride(from: CGFloat(0), to: s.width + tile, by: tile) {
                let cx = x + tile / 2, cy = y + tile / 2
                path.addPath(star8(cx, cy, r))
                path.line(x, cy, cx - r, cy); path.line(cx + r, cy, x + tile, cy)
                path.line(cx, y, cx, cy - r); path.line(cx, cy + r, cx, y + tile)
            }
        }
        c.stroke(path, with: .color(color.c), lineWidth: stroke)
    }

    static func glow(_ c: GraphicsContext, _ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat, _ color: RGB) {
        c.fill(.circle(cx, cy, r), with: .radialGradient(Gradient(colors: [color.c, color.alpha(0).c]), center: CGPoint(x: cx, y: cy), startRadius: 0, endRadius: max(r, 1)))
    }

    static func crescent(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat) -> Path {
        Path(Path.circle(cx, cy, r).cgPath.subtracting(Path.circle(cx + r * 0.46, cy - r * 0.1, r * 0.84).cgPath))
    }

    /// Hängende Laterne. `top` = Oberkante des Laternenkörpers.
    static func lantern(_ c: GraphicsContext, _ cx: CGFloat, _ top: CGFloat, _ scale: CGFloat, _ lamp: RGB, _ accent: RGB, halo: Bool = true, from: CGFloat = 0) {
        let w = 26 * scale, h = 44 * scale
        if halo { glow(c, cx, top + h * 0.55, 70 * scale, lamp.alpha(120)) }
        let acc = GraphicsContext.Shading.color(accent.c)
        c.stroke(Path { $0.line(cx, from, cx, top) }, with: acc, lineWidth: 1.5)
        let body = Path { p in
            p.addLines([CGPoint(x: cx - w * 0.5, y: top + h * 0.22), CGPoint(x: cx - w * 0.32, y: top + h * 0.92),
                        CGPoint(x: cx + w * 0.32, y: top + h * 0.92), CGPoint(x: cx + w * 0.5, y: top + h * 0.22)])
            p.closeSubpath()
        }
        c.fill(body, with: .color(lamp.alpha(220).c))
        c.stroke(body, with: acc, lineWidth: 1.6)
        c.stroke(Path { $0.line(cx, top + h * 0.22, cx, top + h * 0.92) }, with: acc, lineWidth: 1.6)
        c.fill(Path { p in
            p.move(to: CGPoint(x: cx - w * 0.42, y: top + h * 0.22))
            p.addQuadCurve(to: CGPoint(x: cx + w * 0.42, y: top + h * 0.22), control: CGPoint(x: cx, y: top - h * 0.08))
            p.closeSubpath()
            p.addLines([CGPoint(x: cx - w * 0.18, y: top + h * 0.92), CGPoint(x: cx, y: top + h * 1.08), CGPoint(x: cx + w * 0.18, y: top + h * 0.92)])
            p.closeSubpath()
        }, with: acc)
        c.fill(star8(cx, top + h * 0.56, w * 0.2), with: .color(RGB("#FFF3D6").c))
    }
}

extension Path {
    static func circle(_ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat) -> Path { Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: 2 * r, height: 2 * r)) }
    static func round(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) -> Path {
        Path(roundedRect: CGRect(x: x, y: y, width: max(0, w), height: max(0, h)), cornerRadius: r)
    }
    mutating func line(_ x1: CGFloat, _ y1: CGFloat, _ x2: CGFloat, _ y2: CGFloat) {
        move(to: CGPoint(x: x1, y: y1)); addLine(to: CGPoint(x: x2, y: y2))
    }
}

/// Kleiner, immer gleicher Zufall (Sterne und Funken sollen nicht springen).
struct Zufall {
    private var s: UInt64
    init(_ seed: UInt64) { s = seed &* 0x9E37_79B9_7F4A_7C15 }
    mutating func next() -> Double {
        s ^= s << 13; s ^= s >> 7; s ^= s << 17
        return Double(s % 1_000_003) / 1_000_003
    }
}

/// Hintergrund der ganzen App: Verlauf plus Muster oder Schmuck des Designs.
struct Hintergrund: View {
    @Environment(\.look) private var look
    var cornerLanterns = true

    var body: some View {
        Canvas { c, s in draw(c, s) }
            .background(look.p.bgTop.c)
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }

    private func draw(_ c: GraphicsContext, _ s: CGSize) {
        let w = s.width, h = s.height, all = Path(CGRect(origin: .zero, size: s)), p = look.p
        if look.skin == nil && look.style == .soft3d { return }
        c.fill(all, with: .linearGradient(Gradient(colors: [p.bgTop.c, p.bgBottom.c]), startPoint: .zero, endPoint: CGPoint(x: w * 0.3, y: h)))
        func radial(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ from: RGB, _ to: RGB) {
            c.fill(all, with: .radialGradient(Gradient(colors: [from.c, to.c]), center: CGPoint(x: x, y: y), startRadius: 0, endRadius: max(r, 1)))
        }
        guard let sk = look.skin else {
            if look.style == .glow {
                radial(w * 0.5, -h * 0.05, w * 1.1, p.accent.alpha(p.light ? 70 : 55), p.accent.alpha(0))
                radial(w / 2, h * 0.45, max(w, h) * 0.8, RGB(0, 0, 0, 0), RGB(0, 0, 0, p.light ? 30 : 140))
                return
            }
            if look.style == .glass {
                let t = p.secondary.lighter(0.3)
                radial(w * 0.2, h * 0.08, w * 0.9, t.alpha(p.light ? 90 : 70), t.alpha(0))
            }
            // zwei überlagerte Quadrate = achtzackiger Stern (Rub el Hizb)
            let cell: CGFloat = 84, r = cell * 0.36
            var path = Path(), y: CGFloat = 0, row = 0
            while y < h + cell {
                for x in stride(from: row % 2 == 0 ? 0 : cell / 2, to: w + cell, by: cell) {
                    for k in 0...1 {
                        path.addLines((0...3).map { i in
                            let a = (45.0 * Double(k) + 90 * Double(i) + 45) * .pi / 180
                            return CGPoint(x: x + r * cos(a), y: y + r * sin(a))
                        })
                        path.closeSubpath()
                    }
                }
                y += cell * 0.866
                row += 1
            }
            c.stroke(path, with: .color(p.pattern.c), lineWidth: 1)
            return
        }
        var rnd = Zufall(7)
        switch sk.deco {
        case .stars:
            for _ in 0..<90 {
                c.fill(.circle(rnd.next() * w, rnd.next() * h, 0.5 + rnd.next() * 1.1), with: .color(RGB(255, 255, 255, 60 + rnd.next() * 160).c))
            }
        case .embers:
            radial(w / 2, h * 1.1, max(w, h) * 0.7, RGB(120, 50, 18, 150), RGB(120, 50, 18, 0))
            for _ in 0..<40 {
                c.fill(.circle(rnd.next() * w, h - rnd.next() * h * 0.45, 1 + rnd.next() * 1.5), with: .color(RGB(255, 170, 100, 60 + rnd.next() * 120).c))
            }
        case .arcades:
            let n = max(4, Int(w / 72)), aw = w / CGFloat(n), ah = min(h * 0.16, 110)
            var path = Path()
            for i in 0..<n {
                let l = CGFloat(i) * aw + 4, r = CGFloat(i + 1) * aw - 4, rad = (r - l) / 2
                path.move(to: CGPoint(x: l, y: ah)); path.addLine(to: CGPoint(x: l, y: rad))
                path.addArc(center: CGPoint(x: l + rad, y: rad), radius: rad, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
                path.addLine(to: CGPoint(x: r, y: ah))
            }
            c.stroke(path, with: .color(p.accent.alpha(50).c), lineWidth: 2)
        case .fanus, .mashrabiya:
            let wide = w > 600, lamp = sk.heroBg
            Orient.girih(c, s, tile: wide ? 64 : 44, p.pattern, 1.1)
            if !sk.plain { Orient.glow(c, w * 0.5, h * 0.3, max(w, h) * 0.45, lamp.alpha(p.light ? 60 : 40)) }
            guard cornerLanterns else { break }
            // auf dem iPhone unterhalb der Statusleiste
            let y: CGFloat = wide ? 14 : 50
            func hang(_ x: CGFloat, _ top: CGFloat, _ k: CGFloat) { Orient.lantern(c, w - x, top + y, k, lamp, p.accent, halo: !sk.plain) }
            if sk.deco == .fanus {
                if wide { hang(66, 22, 1.25); hang(130, 8, 0.9) } else { hang(20, 10, 0.75) }
            } else if wide { hang(54, 20, 0.8) } else { hang(18, 4, 0.6) }
        case .none: break
        }
    }
}

/// Lichtschein hinter der Timer-Zeile, bei Mashrabiya mit Spitzbogen; im Ramadan mit Mond, Laternen und Sternen.
struct TimerLicht: View {
    let look: Look, decor: Ramadan.Decor?, wide: Bool, k: CGFloat
    /// So weit darf der Schein über die Zeile hinausragen.
    private let bleed: CGFloat = 400
    static func topSpace(_ wide: Bool) -> CGFloat { wide ? 30 : 40 }

    var body: some View {
        GeometryReader { g in
            Canvas { c, s in
                c.translateBy(x: bleed, y: bleed)
                draw(c, g.size)
            }
            .frame(width: g.size.width + 2 * bleed, height: g.size.height + 2 * bleed)
            .offset(x: -bleed, y: -bleed)
        }
        .environment(\.layoutDirection, .leftToRight)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func draw(_ c: GraphicsContext, _ s: CGSize) {
        guard let sk = look.skin else { return }
        let w = s.width, h = s.height, cx = w / 2, lamp = sk.heroBg, accent = look.gold, halo = !sk.plain, arch = sk.deco == .mashrabiya
        if halo { Orient.glow(c, cx, h / 2, min(w * 0.32, h * 1.4), lamp.alpha(95)) }
        if let d = decor {
            if d.moon { c.fill(Orient.crescent(cx, k * (wide ? 11 : arch ? 24 : 16), k * (wide ? 10 : 7.5)), with: .color(accent.c)) }
            for side in 0...1 {
                func x(_ v: CGFloat) -> CGFloat { side == 0 ? v * k : w - v * k }
                if d.lanterns {
                    for (lx, top, sc) in wide ? [(32, 20, 0.8), (82, 8, 0.52)] : [(16, 14, 0.56), (46, 6, 0.38)] as [(CGFloat, CGFloat, CGFloat)] {
                        Orient.lantern(c, x(lx), k * top, sc * k, lamp, accent, halo: halo, from: -12 * k)
                    }
                }
                if d.stars {
                    let pts: [(CGFloat, CGFloat, CGFloat)] = wide ? [(58, 48, 3), (116, 26, 4), (150, 52, 2.6), (8, 12, 2.6), (196, 14, 3)]
                        : [(31, 36, 2.2), (60, 30, 2.4), (4, 48, 2), (64, 6, 1.8)]
                    for (px, py, r) in pts { c.fill(Orient.star8(x(px), k * py, k * r, k * r * 0.45), with: .color(accent.alpha(210).c)) }
                }
            }
        }
        guard arch else { return }
        let aw = min(w * (decor == nil ? 0.42 : wide ? 0.49 : 0.62), h * 2.3)
        let top = decor == nil ? h * 0.06 : k * (wide ? 25 : 8)
        let bottom = h + 6, flat = decor != nil && wide
        func arc(_ inset: CGFloat) -> Path {
            let l = cx - aw / 2 + inset, r = cx + aw / 2 - inset, t = top + inset
            let sp = t + (flat ? k * 56 : (bottom - t) * 0.45), bend: CGFloat = flat ? 0.05 : 0.35
            return Path { p in
                p.move(to: CGPoint(x: l, y: bottom)); p.addLine(to: CGPoint(x: l, y: sp))
                p.addQuadCurve(to: CGPoint(x: cx, y: t), control: CGPoint(x: l, y: t + (sp - t) * bend))
                p.addQuadCurve(to: CGPoint(x: r, y: sp), control: CGPoint(x: r, y: t + (sp - t) * bend))
                p.addLine(to: CGPoint(x: r, y: bottom))
            }
        }
        c.stroke(arc(0), with: .color(accent.alpha(90).c), lineWidth: 2)
        c.stroke(arc(10), with: .color(accent.alpha(46).c), lineWidth: 1)
        if decor?.moon != true { c.fill(Orient.star8(cx, top - 2, 8), with: .color(accent.alpha(180).c)) }
    }
}

/// Fortschrittsleiste aus leuchtenden Quadraten.
struct Segmente: View {
    let look: Look, stars: Bool, progress: Double
    var body: some View {
        Canvas { c, s in
            let w = s.width, h = s.height, pad = h * 0.25, sq = h - pad * 2, gap = sq * 0.4, ends = stars ? sq * 1.8 : 0
            let gold = look.gold
            if stars {
                for x in [ends * 0.45, w - ends * 0.45] { c.fill(Orient.star8(x, h / 2, sq * 0.62), with: .color(gold.alpha(220).c)) }
            }
            let x0 = pad + ends, avail = w - 2 * x0
            guard avail > 0 else { return }
            let n = max(8, Int((avail + gap) / (sq + gap))), step = (avail + gap) / CGFloat(n)
            let lit = Int((min(1, max(0, progress)) * Double(n)).rounded())
            func seg(_ i: Int) -> Path { .round(x0 + CGFloat(i) * step, pad, step - gap, sq, sq * 0.18) }
            var rest = Path()
            for i in lit..<max(n, lit) { rest.addPath(seg(i)) }
            c.fill(rest, with: .color(look.cream.alpha(look.light ? 40 : 36).c))
            c.drawLayer { g in
                g.addFilter(.shadow(color: gold.alpha(120).c, radius: pad * 0.5))
                for i in 0..<lit { g.fill(seg(i), with: .color(gold.alpha(min(1, 0.45 + 0.55 * Double(i + 1) / Double(max(lit, 1))) * 255).c)) }
            }
            if lit > 0 {
                c.drawLayer { g in
                    g.addFilter(.shadow(color: gold.alpha(230).c, radius: pad))
                    g.fill(seg(lit - 1), with: .color(gold.c))
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// Gitterband (Mashrabiya): Rauten mit kleinen Sternen.
struct Gitter: View {
    let accent: RGB
    var body: some View {
        Canvas { c, s in
            let t: CGFloat = 28
            var lines = Path(), stars = Path()
            for y in stride(from: CGFloat(0), to: s.height, by: t) {
                for x in stride(from: CGFloat(0), to: s.width, by: t) {
                    lines.addLines([CGPoint(x: x + t / 2, y: y), CGPoint(x: x + t, y: y + t / 2), CGPoint(x: x + t / 2, y: y + t), CGPoint(x: x, y: y + t / 2)])
                    lines.closeSubpath()
                    stars.addPath(Orient.star8(x + t / 2, y + t / 2, 5))
                }
            }
            c.stroke(lines, with: .color(accent.alpha(56).c), lineWidth: 1)
            c.fill(stars, with: .color(accent.alpha(46).c))
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(accent.alpha(76).c, lineWidth: 1.5))
        .accessibilityHidden(true)
    }
}

/// Ramadan-Schmuck in den Ecken der großen Grafik (alle Designs außer Fanus/Mashrabiya).
struct EckenSchmuck: View {
    let look: Look, decor: Ramadan.Decor, textLeft: Bool
    var body: some View {
        Canvas { c, size in
            let s = min(size.width, size.height), w = size.width, k = s / 300, gold = look.gold
            if decor.lanterns {
                Orient.lantern(c, textLeft ? w - s * 0.2 : s * 0.055, s * 0.035, 0.95 * k, gold, gold, halo: false)
                if !decor.moon { Orient.lantern(c, w - s * 0.055, s * 0.035, 0.95 * k, gold, gold, halo: false) }
            }
            if decor.moon { c.fill(Orient.crescent(w - s * 0.07, s * 0.075, s * 0.05), with: .color(gold.c)) }
            if decor.stars {
                for (x, y) in [(0.03, 0.9), (0.1, 0.96), (0.97, 0.9), (0.9, 0.97), (0.14, 0.05), (0.86, 0.03)] {
                    c.fill(Orient.star8(w * x, size.height * y, s * 0.014, s * 0.006), with: .color(gold.alpha(210).c))
                }
            }
        }
        .accessibilityHidden(true)
    }
}

/// Ring mit dem Fortschritt zwischen letztem und nächstem Gebet.
struct RingBild: View {
    let look: Look, progress: Double
    var body: some View {
        Canvas { c, size in
            let s = min(size.width, size.height), cx = size.width / 2, cy = size.height / 2
            let stroke = max(6, s * 0.035), r = s / 2 - stroke * 2.2, p = look.p
            base(c, cx, cy, r, stroke)
            if look.style == .classic || look.style == .glass {
                var ticks = Path()
                for i in 0..<60 {
                    let a = Double(i) * 6 * .pi / 180, r1 = r - stroke * (i % 5 == 0 ? 2.6 : 1.8), r2 = r - stroke * 1.2
                    ticks.line(cx + r1 * cos(a), cy + r1 * sin(a), cx + r2 * cos(a), cy + r2 * sin(a))
                }
                c.stroke(ticks, with: .color(p.text.alpha(40).c), lineWidth: max(1, stroke * 0.2))
            }
            c.stroke(.circle(cx, cy, r), with: .color(p.text.alpha(30).c), lineWidth: stroke)
            let end = 360 * min(1, max(0, progress)) - 90
            let arc = Path { $0.addArc(center: CGPoint(x: cx, y: cy), radius: r, startAngle: .degrees(-90), endAngle: .degrees(end), clockwise: false) }
            let shade: GraphicsContext.Shading = look.style == .soft3d ? .color(p.accent.c)
                : .conicGradient(Gradient(colors: [p.secondary.c, p.accent.c, p.secondary.c]), center: CGPoint(x: cx, y: cy), angle: .degrees(-90))
            c.drawLayer { g in
                if look.style == .glass || look.style == .glow { g.addFilter(.shadow(color: p.accent.c, radius: stroke * (look.style == .glow ? 1.5 : 0.8))) }
                g.stroke(arc, with: shade, style: StrokeStyle(lineWidth: stroke, lineCap: .round))
            }
            let a = end * .pi / 180, px = cx + r * cos(a), py = cy + r * sin(a)
            c.fill(.circle(px, py, stroke * 1.6), with: .color(p.accent.alpha(60).c))
            c.fill(.circle(px, py, stroke * 0.9), with: .color(p.accent.c))
        }
        .accessibilityHidden(true)
    }

    private func base(_ c: GraphicsContext, _ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat, _ st: CGFloat) {
        let b = look.p.bgTop, l = look.light
        switch look.style {
        case .classic: break
        case .glass:
            c.fill(.circle(cx, cy, r - st), with: .radialGradient(Gradient(colors: [RGB.white.alpha(l ? 150 : 34).c, RGB.white.alpha(l ? 40 : 4).c]),
                                                                 center: CGPoint(x: cx - r * 0.3, y: cy - r * 0.4), startRadius: 0, endRadius: r * 1.3))
        case .soft3d:
            let off = st * 1.3
            c.drawLayer { g in
                g.addFilter(.blur(radius: st))
                g.fill(.circle(cx + off, cy + off, r + st), with: .color(b.darker(l ? 0.2 : 0.5).c))
                g.fill(.circle(cx - off, cy - off, r + st), with: .color(b.lighter(l ? 0.8 : 0.12).c))
            }
            c.fill(.circle(cx, cy, r + st), with: .color(b.c))
            c.stroke(.circle(cx, cy, r - st * 2.2), with: .linearGradient(Gradient(colors: [b.darker(l ? 0.15 : 0.45).c, b.lighter(l ? 0.7 : 0.1).c]),
                                                                         startPoint: CGPoint(x: cx - r, y: cy - r), endPoint: CGPoint(x: cx + r, y: cy + r)), lineWidth: st * 0.8)
        case .glow:
            c.fill(.circle(cx, cy, r), with: .radialGradient(Gradient(colors: [b.lighter(l ? 0.5 : 0.12).c, b.c]), center: CGPoint(x: cx, y: cy - r * 0.3), startRadius: 0, endRadius: r * 1.2))
            c.drawLayer { g in
                g.addFilter(.blur(radius: st * 2))
                g.stroke(.circle(cx, cy, r), with: .color(look.gold.alpha(45).c), lineWidth: st * 3)
            }
        }
    }
}

/// Hauptgrafik der Designs Andalus, Mondnacht, Typografie und Kaminabend.
struct HeroBild: View {
    let look: Look, skin: Skin, progress: Double, hijriDay: Int
    var body: some View {
        Canvas { c, size in
            let w = size.width, h = size.height, s = min(w, h), cx = w / 2, cy = h / 2
            let fg = skin.heroFg, alt = skin.alt, prog = min(1, max(0, progress))
            func grad(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> GraphicsContext.Shading {
                .radialGradient(Gradient(colors: [skin.heroBg.c, skin.heroBg2.c]), center: CGPoint(x: x, y: y), startRadius: 0, endRadius: r)
            }
            switch skin.hero {
            case .arch:
                let l = w * 0.06, r = w * 0.94, top = h * 0.03, bottom = h * 0.97, rad = (r - l) / 2
                let path = Path { p in
                    p.move(to: CGPoint(x: l, y: bottom - 16)); p.addLine(to: CGPoint(x: l, y: top + rad))
                    p.addArc(center: CGPoint(x: cx, y: top + rad), radius: rad, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
                    p.addLine(to: CGPoint(x: r, y: bottom - 16)); p.addQuadCurve(to: CGPoint(x: r - 16, y: bottom), control: CGPoint(x: r, y: bottom))
                    p.addLine(to: CGPoint(x: l + 16, y: bottom)); p.addQuadCurve(to: CGPoint(x: l, y: bottom - 16), control: CGPoint(x: l, y: bottom))
                    p.closeSubpath()
                }
                c.drawLayer { g in
                    g.addFilter(.shadow(color: RGB(0, 0, 0, 70).c, radius: 6, y: 4))
                    g.fill(path, with: grad(cx, top + rad * 0.8, s * 0.8))
                }
                c.stroke(path, with: .color(look.gold.alpha(170).c), lineWidth: 2)
                c.stroke(Path { $0.line(cx, top + 6, cx, top + s * 0.1) }, with: .color(alt.c), lineWidth: 1.5)
                c.drawLayer { g in
                    g.addFilter(.shadow(color: alt.c, radius: 9))
                    g.fill(.round(cx - s * 0.035, top + s * 0.1, s * 0.07, s * 0.07, 4), with: .color(alt.c))
                }
                let bw = s * 0.42, by = bottom - s * 0.1
                c.fill(.round(cx - bw / 2, by, bw, 5, 2.5), with: .color(fg.alpha(50).c))
                c.fill(.round(cx - bw / 2, by, bw * prog, 5, 2.5), with: .color(alt.c))
            case .moon:
                // Mondphase aus dem Hijri-Tag (1 = schmale Sichel, 15 = voll)
                let phase = min(1, Double(hijriDay) / 29.5), mr = s * 0.4
                c.fill(.circle(cx, cy, mr * 1.25), with: .color(RGB(255, 246, 210, 40).c))
                c.fill(.circle(cx, cy, mr), with: grad(cx + mr * 0.2, cy - mr * 0.3, mr * 1.3))
                let waxing = phase < 0.5, off = mr * 2 * (waxing ? phase * 2 : (1 - phase) * 2)
                var g = c
                g.clip(to: .circle(cx, cy, mr))
                g.fill(.circle(waxing ? cx - off : cx + off, cy, mr * 1.02), with: .color(look.p.bgTop.c))
            case .typo, .soft:
                let typo = skin.hero == .typo, bw = w * (typo ? 0.9 : 0.6), by = h * 0.86, x0 = typo ? w * 0.05 : cx - bw / 2, th: CGFloat = typo ? 6 : 3
                c.fill(.round(x0, by, bw, th, th / 2), with: .color(fg.alpha(35).c))
                c.drawLayer { g in
                    if !typo { g.addFilter(.shadow(color: alt.c, radius: 5)) }
                    g.fill(.round(x0, by, bw * prog, th, th / 2), with: .color((typo ? fg : alt).c))
                }
            case .line: break
            }
        }
        .accessibilityHidden(true)
    }
}
