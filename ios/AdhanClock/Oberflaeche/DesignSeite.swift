import SwiftUI

/// Alle Designs mit Vorschau, Schriftgröße, Tag/Nacht-Wechsel und Ramadan-Schmuck.
struct DesignSeite: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    let toDecor: Bool

    private func name(_ id: String) -> String { Skin.byId(id)?.title[look.lang] ?? S.classicDesign[look.lang] }

    var body: some View {
        GeometryReader { g in
            let cols = g.size.width >= 1000 ? 4 : g.size.width >= 600 ? 3 : 2
            ScrollViewReader { sv in
                inhalt(cols).onAppear { if toDecor { DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { withAnimation { sv.scrollTo("decor", anchor: .top) } } } }
            }
        }
    }

    private func inhalt(_ cols: Int) -> some View {
        let l = look.lang
        return Seite(title: S.designPage[l], maxWidth: 1200) {
            Info(S.designIntro[l], 14, top: 8)
            Ueberschrift(S.mainScale[l])
            Karte(pad: 14) { Auswahl(S.mainScales.map { $0[l] }, prefs.mainScale) { prefs.mainScale = $0 } }

            Ueberschrift(S.centerBig[l])
            Karte(pad: 14) {
                Auswahl(S.centerOptions.map { $0[l] }, prefs.ringBig) { prefs.ringBig = $0 }
                Info(S.centerInfo[l], top: 8)
            }

            Ueberschrift(S.dayNight[l])
            Karte(pad: 14) {
                Info(S.dayNightInfo[l], 13, top: 0)
                Auswahl([S.nightModes[0][l], S.dayNight[l]], prefs.dayNightOn ? 1 : 0) { prefs.dayNightOn = $0 == 1 }.padding(.top, 8)
                if prefs.dayNightOn {
                    waehler("☀  " + S.dayDesign[l], prefs.daySkin) { prefs.daySkin = $0 }.padding(.top, 10)
                    waehler("☾  " + S.nightDesign[l], prefs.nightSkin) { prefs.nightSkin = $0 }.padding(.top, 8)
                }
            }

            Ueberschrift(S.decorTitle[l]).id("decor")
            schmuck(cols)

            Ueberschrift(S.classicDesign[l])
            klassisch(cols)

            Ueberschrift(S.newDesigns[l])
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12, alignment: .top), count: cols), spacing: 14) {
                ForEach(Skin.all) { sk in
                    let sel = prefs.skin == sk.id
                    Button { prefs.skin = sk.id } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Vorschau(look: Look(palette: sk.p, skin: sk, style: .classic, lang: l), selected: sel).frame(height: 118)
                            txt((sel ? "✓ " : "") + sk.title[l], 15, sel ? look.gold : look.cream, .bold).multilineTextAlignment(.leading).padding(.top, 4)
                            txt(sk.desc[l], 12, look.p.muted).multilineTextAlignment(.leading)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(Druck()).accessibilityAddTraits(sel ? .isSelected : [])
                }
            }
        }
    }

    private func waehler(_ label: String, _ current: String, _ set: @escaping (String) -> Void) -> some View {
        Menu {
            Picker(label, selection: Binding(get: { Skin.byId(current)?.id ?? "classic" }, set: set)) {
                ForEach(["classic"] + Skin.all.map(\.id), id: \.self) { Text(name($0)).tag($0) }
            }
        } label: {
            HStack {
                txt(label + ":  " + name(current), 15, look.cream, .medium).multilineTextAlignment(.leading)
                Spacer()
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 13)).foregroundColor(look.gold.c)
            }
            .padding(12).background(Flaeche(look: look, radius: 14))
        }
    }

    private func schmuck(_ cols: Int) -> some View {
        let l = look.lang
        return Karte(pad: 14) {
            Info(S.decorInfo[l], 13, top: 0)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: cols >= 3 ? 4 : 2), spacing: 10) {
                ForEach(0..<4, id: \.self) { i in
                    let sel = prefs.decorMode == i, s = RoundedRectangle(cornerRadius: 14)
                    Button { prefs.decorMode = i } label: {
                        VStack(spacing: 6) {
                            ZStack {
                                let sk = Skin(id: "", title: T("", "", "", nil), desc: T("", "", "", nil), p: look.p, hero: .line, deco: .mashrabiya, list: .tiles,
                                              lamp: look.gold)
                                TimerLicht(look: Look(palette: look.p, skin: sk, style: .classic, lang: l),
                                           decor: Ramadan.Decor(moon: i == 0 || i == 1, lanterns: i == 0 || i == 2, stars: false), wide: false, k: 1)
                                txt("3:12", 28, look.cream, .light).padding(.top, 40)
                            }
                            .frame(height: 98).clipped()
                            txt((sel ? "✓ " : "") + S.decorModes[i][l], 14, sel ? look.gold : look.cream, .medium).fit(0.5)
                        }
                        .padding(.horizontal, 8).padding(.top, 4).padding(.bottom, 10)
                        .background(s.fill(look.p.card.c)).overlay(s.strokeBorder(sel ? look.gold.c : look.p.cardStroke.c, lineWidth: sel ? 2 : 1)).contentShape(s)
                    }
                    .buttonStyle(Druck())
                }
            }
            .padding(.top, 10)
            if prefs.decorMode != 3 {
                Schalter(S.decorStars[l], prefs.decorStars) { prefs.decorStars = $0 }.padding(.top, 8)
                Schalter(S.decorEid[l], prefs.decorEid) { prefs.decorEid = $0 }
            }
        }
    }

    private func klassisch(_ cols: Int) -> some View {
        let l = look.lang, sel = Skin.byId(prefs.skin) == nil
        return Karte(pad: 14) {
            HStack(spacing: 14) {
                Button { prefs.skin = "classic" } label: {
                    Vorschau(look: Look(palette: prefs.theme.p, skin: nil, style: prefs.style, lang: l), selected: sel)
                }
                .buttonStyle(Druck()).frame(maxWidth: cols >= 3 ? 260 : .infinity).frame(height: cols >= 3 ? 150 : 110)
                .accessibilityLabel(S.classicDesign[l])
                VStack(alignment: .leading, spacing: 4) {
                    txt(S.classicDesign[l], 17, sel ? look.gold : look.cream, .bold)
                    txt(S.classicDesc[l], 13, look.p.muted).fixedSize(horizontal: false, vertical: true)
                    if sel { txt("✓ " + S.active[l], 13, look.gold, .medium) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Beschriftung(S.colors[l])
            HStack(spacing: 8) {
                ForEach(AppTheme.all) { t in
                    Button { prefs.theme = t; prefs.skin = "classic" } label: {
                        Vorschau(look: Look(palette: t.p, skin: nil, style: prefs.style, lang: l), selected: sel && t.id == prefs.theme.id, mini: true).frame(height: 58)
                    }
                    .buttonStyle(Druck()).accessibilityLabel(t.title[l])
                }
            }
            txt(prefs.theme.title[l], 13, look.gold, .medium).frame(maxWidth: .infinity).padding(.top, 6)
            Beschriftung(S.styleLabel[l])
            let st = AppStyle.allCases
            ForEach(0..<2, id: \.self) { r in
                Auswahl(st[(r * 2)..<(r * 2 + 2)].map { $0.title[l] }, sel ? st.firstIndex(of: prefs.style)! - r * 2 : -1) { prefs.style = st[r * 2 + $0]; prefs.skin = "classic" }
                    .padding(.top, r == 0 ? 0 : 6)
            }
        }
    }
}

private extension Skin {
    /// Nur für die Schmuck-Vorschau: ohne Lichtschein, in den Farben des aktuellen Designs.
    init(id: String, title: T, desc: T, p: Palette, hero: Hero, deco: Deco, list: ListStyle, lamp: RGB) {
        self.id = id; self.title = title; self.desc = desc; self.p = p; self.hero = hero; self.deco = deco; self.list = list
        heroBg = lamp; heroBg2 = lamp; heroFg = p.text; alt = lamp; serif = false; plain = true
    }
}

/// Miniatur der Startseite im Querformat.
private struct Vorschau: View {
    let look: Look, selected: Bool
    var mini = false
    var body: some View {
        let s = RoundedRectangle(cornerRadius: 12)
        ZStack {
            Color(look.p.bgTop.c)
            Canvas { c, size in
                c.fill(Path(CGRect(origin: .zero, size: size)), with: .linearGradient(Gradient(colors: [look.p.bgTop.c, look.p.bgBottom.c]), startPoint: .zero, endPoint: CGPoint(x: size.width * 0.3, y: size.height)))
                if let sk = look.skin, sk.deco == .fanus || sk.deco == .mashrabiya { Orient.girih(c, size, tile: 22, look.p.pattern, 0.6) }
                if mini { klein(c, size) } else if look.lineMode { zeile(c, size) } else { gross(c, size) }
            }
            if !mini, !look.lineMode, let sk = look.skin {
                GeometryReader { g in
                    let pad = g.size.height * 0.07, h = g.size.height - pad * 3 - g.size.height * 0.24
                    HeroBild(look: look, skin: sk, progress: 0.62, hijriDay: 9).frame(width: 150, height: 150).scaleEffect(h / 150, anchor: .topLeading).offset(x: pad, y: pad)
                }
                Canvas { c, size in heroText(c, size) }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .clipShape(s).overlay(s.strokeBorder(selected ? look.gold.c : look.p.cardStroke.c, lineWidth: selected ? 2.5 : 1))
        .contentShape(s)
    }

    private func ring(_ c: GraphicsContext, _ cx: CGFloat, _ cy: CGFloat, _ r: CGFloat) {
        c.stroke(.circle(cx, cy, r), with: .color(look.cream.alpha(40).c), lineWidth: r * 0.12)
        c.stroke(Path { $0.addArc(center: CGPoint(x: cx, y: cy), radius: r, startAngle: .degrees(-90), endAngle: .degrees(140), clockwise: false) }, with: .color(look.gold.c), style: StrokeStyle(lineWidth: r * 0.12, lineCap: .round))
    }
    private func klein(_ c: GraphicsContext, _ s: CGSize) {
        ring(c, s.width * 0.32, s.height * 0.5, s.height * 0.24)
        c.fill(.round(s.width * 0.58, s.height * 0.36, s.width * 0.28, s.height * 0.08, 2), with: .color(look.cream.c))
        c.fill(.round(s.width * 0.58, s.height * 0.54, s.width * 0.22, s.height * 0.06, 2), with: .color(look.p.muted.c))
    }
    private func zahl(_ c: GraphicsContext, _ s: String, _ size: CGFloat, _ col: RGB, _ x: CGFloat, _ y: CGFloat, _ a: UnitPoint = .center) {
        c.draw(Text(s).font(look.digits(size)).foregroundColor(col.c), at: CGPoint(x: x, y: y), anchor: a)
    }
    private func kacheln(_ c: GraphicsContext, _ s: CGSize, _ pad: CGFloat, _ top: CGFloat, _ h: CGFloat, _ cur: Int, _ t: [String]) {
        let gap = s.width * 0.012, tw = (s.width - pad * 2 - gap * 5) / 6
        for i in 0..<6 {
            let x = pad + CGFloat(i) * (tw + gap)
            let shape: Path = look.skin?.list == .archTiles ? Path { p in
                p.move(to: CGPoint(x: x, y: top + h)); p.addLine(to: CGPoint(x: x, y: top + tw * 0.45))
                p.addQuadCurve(to: CGPoint(x: x + tw / 2, y: top), control: CGPoint(x: x, y: top)); p.addQuadCurve(to: CGPoint(x: x + tw, y: top + tw * 0.45), control: CGPoint(x: x + tw, y: top))
                p.addLine(to: CGPoint(x: x + tw, y: top + h)); p.closeSubpath()
            } : .round(x, top, tw, h, 4)
            c.fill(shape, with: .color((i == cur ? look.p.accentSoft : look.p.card).c))
            zahl(c, t[i], min(h * 0.34, tw * 0.34), i == cur ? look.gold : i == 1 ? look.p.muted : look.cream, x + tw / 2, top + h * 0.58)
        }
    }

    private func zeile(_ c: GraphicsContext, _ s: CGSize) {
        guard let sk = look.skin else { return }
        let w = s.width, h = s.height, pad = w * 0.035, th = h * 0.2, mash = sk.deco == .mashrabiya, t = ["6:01", "7:47", "12:09", "14:02", "16:22", "18:02"]
        var y = pad
        c.fill(.round(pad, y, w * 0.4, h * 0.035, 1.5), with: .color(look.p.muted.c))
        y += h * 0.07
        if mash {
            let g = w * 0.012
            c.stroke(.round(pad - g, y - g, w - 2 * pad + 2 * g, th + 2 * g, 6), with: .color(look.gold.alpha(90).c), lineWidth: 1)
            kacheln(c, s, pad, y, th, 2, t)
            y += th + h * 0.05
        }
        let rh = h * 0.26
        if !sk.plain { Orient.glow(c, w / 2, y + rh / 2, rh * 1.1, sk.heroBg.alpha(90)) }
        zahl(c, "13:03", rh * 0.42, look.cream, pad, y + rh * 0.68, .leading)
        zahl(c, "14:02", rh * 0.42, look.gold, w - pad, y + rh * 0.68, .trailing)
        zahl(c, "58:41", min(rh * 0.95, w * 0.17), look.cream, w / 2, y + rh * 0.55)
        y += rh + h * 0.03
        let step = (w - pad * 2) / 24, sq = step * 0.7
        for i in 0..<24 { c.fill(.round(pad + CGFloat(i) * step, y, sq, sq, 1), with: .color((i < 17 ? look.gold.alpha(140 + Double(i) * 6) : look.cream.alpha(40)).c)) }
        y += sq + h * 0.04
        let hh = mash ? h - y - pad : h * 0.18
        c.fill(.round(pad, y, w - 2 * pad, hh, 5), with: .color(look.p.card.c))
        c.fill(.round(pad * 2, y + hh * 0.35, w - pad * 5, max(2, hh * 0.15), 1), with: .color(look.cream.alpha(150).c))
        y += hh + h * 0.04
        if !mash { kacheln(c, s, pad, y, th, 2, t) }
    }

    private func gross(_ c: GraphicsContext, _ s: CGSize) {
        let w = s.width, h = s.height, pad = h * 0.07, lh = h * 0.24, hs = h - pad * 3 - lh
        if look.skin == nil {
            ring(c, pad + hs / 2, pad + hs / 2, hs * 0.42)
            zahl(c, "1:24", hs * 0.22, look.cream, pad + hs / 2, pad + hs / 2)
        }
        let rx = pad + hs + pad * 1.4, rw = w - rx - pad
        zahl(c, "14:01", hs * 0.18, look.cream, rx, pad + hs * 0.1, .leading)
        c.fill(.round(rx, pad + hs * 0.24, rw * 0.45, hs * 0.05, 1.5), with: .color(look.p.muted.c))
        c.fill(.round(rx, pad + hs * 0.38, rw, hs * 0.62, 7), with: .color(look.p.card.c))
        for k in 0..<3 { c.fill(.round(rx + rw * 0.08, pad + hs * (0.5 + 0.14 * CGFloat(k)), rw * (0.82 - 0.18 * CGFloat(k)), hs * 0.045, 1.5), with: .color(look.cream.alpha(150).c)) }
        kacheln(c, s, pad, h - pad - lh, lh, 3, ["5:48", "7:31", "12:47", "15:21", "17:52", "19:24"])
    }

    private func heroText(_ c: GraphicsContext, _ s: CGSize) {
        guard let sk = look.skin else { return }
        let pad = s.height * 0.07, hs = s.height - pad * 3 - s.height * 0.24, arch = sk.hero == .arch, typo = sk.hero == .typo
        let x = typo ? pad + hs * 0.06 : sk.hero == .moon ? pad + hs * 0.3 : pad + hs / 2
        c.draw(Text("Asr").font(look.nameBold(hs * 0.11)).foregroundColor((arch || sk.hero == .soft ? sk.alt : sk.heroFg).c), at: CGPoint(x: x, y: pad + hs * (arch ? 0.46 : 0.38)), anchor: typo ? .leading : .center)
        zahl(c, "1:24", hs * (typo ? 0.26 : 0.19), sk.heroFg, x, pad + hs * (arch ? 0.62 : 0.58), typo ? .leading : .center)
    }
}
