import SwiftUI

/// Hauptbildschirm: Uhrzeit, Restzeit, Gebetszeiten, Tagesimpuls.
struct Startseite: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    @ObservedObject private var takt = Uhr.shared.takt
    @ObservedObject private var rufer = Rufer.shared
    @State private var buttonsShown = false
    @State private var hide: Task<Void, Never>?

    var body: some View {
        GeometryReader { g in
            let wide = g.size.width >= 600
            let a = Anzeige.of(prefs, takt.minute, wide: wide)
            let hidden = prefs.buttonsMode == 1 && !buttonsShown
            let dim = Dimmer.level(prefs, takt.minute, busy: rufer.busy)
            ZStack(alignment: .bottom) {
                Hintergrund(cornerLanterns: !(look.lineMode && a.decor?.lanterns == true))
                ScrollView(showsIndicators: false) {
                    Group {
                        if look.lineMode, let sk = look.skin { ZeilenLayout(a: a, sk: sk, size: g.size, wide: wide, hideButtons: hidden) }
                        else { RingLayout(a: a, size: g.size, wide: wide, hideButtons: hidden) }
                    }
                    .frame(maxWidth: .infinity, minHeight: g.size.height, alignment: .top)
                    .contentShape(Rectangle())
                    .allowsHitTesting(!hidden) // erstes Tippen blendet nur die Knöpfe ein
                }
                .contentShape(Rectangle())
                .simultaneousGesture(TapGesture().onEnded { reveal() })
                StoppLeiste()
                Color.black.opacity(dim.map { Dimmer.veil[$0] } ?? 0).ignoresSafeArea().allowsHitTesting(false)
                    .animation(.easeInOut(duration: 1.5), value: dim)
            }
            .onChange(of: dim) { Dimmer.shared.apply($0) }
            .onAppear { Dimmer.shared.apply(dim) }
            .onDisappear { Dimmer.shared.reset() }
        }
        .statusBarHidden(prefs.keepScreenOn)
        .persistentSystemOverlays(prefs.keepScreenOn ? .hidden : .automatic)
    }

    private func reveal() {
        guard prefs.buttonsMode == 1 else { return }
        withAnimation(.easeInOut(duration: 0.25)) { buttonsShown = true }
        hide?.cancel()
        hide = Task {
            try? await Task.sleep(nanoseconds: 10_000_000_000)
            if !Task.isCancelled { withAnimation { buttonsShown = false } }
        }
    }
}

/// Die vier Ziele der Startseite.
private enum Ziel: CaseIterable {
    case adhkar, qibla, guide, settings
    func label(_ l: Lang) -> String { [S.adhkarShort, S.qiblaShort, S.guideShort, S.settings][Self.allCases.firstIndex(of: self)!][l] }
    var symbol: String { ["sparkle", "location.north.circle", "book", "gearshape"][Self.allCases.firstIndex(of: self)!] }
    @MainActor func open(_ a: Anzeige) {
        switch self {
        case .adhkar: Navi.shared.open(.dhikr(a.prev.prayer == P.sunrise ? P.fajr : a.prev.prayer))
        case .qibla: Navi.shared.open(.qibla)
        case .guide: Navi.shared.open(.guide(a.next.prayer == P.sunrise ? P.dhuhr : a.next.prayer))
        case .settings: Navi.shared.open(.settings(0))
        }
    }
}

/// Hinweis, solange kein Standort gesetzt ist.
private struct StandortHinweis: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    var body: some View {
        if !prefs.hasLocation && !prefs.useMosque {
            Button { Navi.shared.open(.settings(2)) } label: {
                txt(S.noLocation[look.lang], 13, look.cream).frame(maxWidth: .infinity, alignment: .leading).multilineTextAlignment(.leading)
                    .padding(.horizontal, 14).padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 14).fill(look.gold.alpha(42).c))
                    .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(look.gold.c, lineWidth: 1))
            }
            .buttonStyle(Druck()).padding(.top, 12)
        }
    }
}

/// Glocke je Gebet: Gebetsruf an/aus.
private struct Glocke: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    let prayer: Int, size: CGFloat
    var body: some View {
        if prayer != P.sunrise {
            let on = prefs.adhanEnabled(prayer)
            Button {
                prefs.setAdhanEnabled(prayer, !on)
                Planer.shared.replan()
            } label: {
                Image(systemName: on ? "bell.fill" : "bell.slash").font(.system(size: size)).foregroundColor((on ? look.gold : look.p.faint).c)
                    .frame(width: max(36, size * 2.2), height: max(32, size * 2)).contentShape(Rectangle())
            }
            .buttonStyle(Druck())
            .accessibilityLabel(S.prayerNames[prayer][look.lang] + ": " + (on ? S.adhanOn : S.adhanOff)[look.lang])
        } else { Color.clear.frame(width: max(36, size * 2.2), height: 1) } // Zeiten bleiben untereinander bündig
    }
}

/// Hintergrund einer Gebetszeit-Kachel je Design.
private struct Kachel: View {
    let look: Look, current: Bool, next: Bool, small: Bool
    var body: some View {
        let fill = (current ? look.p.accentSoft : look.p.card).c, line = (next || current ? look.gold : look.p.cardStroke).c, lw: CGFloat = next ? 2 : 1
        let r: CGFloat = small ? 10 : 14
        if look.skin?.list == .archTiles {
            let s = small ? Ecken(tl: r * 2, tr: r, br: r, bl: r * 2) : Ecken(tl: 60, tr: 60, br: r / 2, bl: r / 2)
            s.fill(fill).overlay(s.inset(by: lw / 2).stroke(line, lineWidth: lw))
        } else {
            let s = RoundedRectangle(cornerRadius: look.skin == nil ? 18 : r)
            s.fill(fill).overlay(s.strokeBorder(line, lineWidth: lw))
        }
    }
}

/// Rechteck mit vier verschiedenen Ecken (Bogenkacheln).
private struct Ecken: InsettableShape {
    var tl: CGFloat, tr: CGFloat, br: CGFloat, bl: CGFloat, by: CGFloat = 0
    func inset(by amount: CGFloat) -> Ecken { var c = self; c.by += amount; return c }
    func path(in full: CGRect) -> Path {
        let r = full.insetBy(dx: by, dy: by), m = min(r.width, r.height) / 2
        let a = min(tl, m), b = min(tr, m), c = min(br, m), d = min(bl, m)
        return Path { p in
            p.move(to: CGPoint(x: r.minX + a, y: r.minY))
            p.addArc(tangent1End: CGPoint(x: r.maxX, y: r.minY), tangent2End: CGPoint(x: r.maxX, y: r.maxY), radius: b)
            p.addArc(tangent1End: CGPoint(x: r.maxX, y: r.maxY), tangent2End: CGPoint(x: r.minX, y: r.maxY), radius: c)
            p.addArc(tangent1End: CGPoint(x: r.minX, y: r.maxY), tangent2End: CGPoint(x: r.minX, y: r.minY), radius: d)
            p.addArc(tangent1End: CGPoint(x: r.minX, y: r.minY), tangent2End: CGPoint(x: r.maxX, y: r.minY), radius: a)
            p.closeSubpath()
        }
    }
}

private func openGuide(_ i: Int) { if i != P.sunrise { MainActor.assumeIsolated { Navi.shared.open(.guide(i)) } } }

// MARK: - Fanus und Mashrabiya: eine Zeile Uhr | Timer | Gebetszeit

private struct ZeilenLayout: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    let a: Anzeige, sk: Skin, size: CGSize, wide: Bool, hideButtons: Bool

    private var mash: Bool { sk.deco == .mashrabiya }
    private var l: Lang { look.lang }
    /// Maßstab der ganzen Seite: Entwurf für 1280×800 (quer) bzw. 390 (hochkant).
    private var k: CGFloat {
        let base = wide ? min(size.width / 1280, size.height / 800) : size.width / 390
        return min(2.2, max(0.55, base * prefs.mainFactor / 1.3))
    }
    private var side: CGFloat { (wide ? 44 : 20) * min(k, 1.2) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            kopf
            if mash && wide { liste.padding(12 * k).background(Gitter(accent: look.gold)).padding(.top, 14 * k) }
            timer.padding(.top, (wide ? 12 : 16) * k)
            Sekunde { Segmente(look: look, stars: !mash, progress: a.progress($0)) }.frame(height: (wide ? 36 : 20) * k).padding(.top, 2 * k)
            impuls.padding(.top, (wide ? 12 : 10) * k)
            StandortHinweis()
            if !(mash && wide) {
                Group { if mash { liste.padding(12 * k).background(Gitter(accent: look.gold)) } else { liste } }.padding(.top, (wide ? 14 : 12) * k)
            }
            knoepfe.padding(.top, 14 * k).opacity(hideButtons ? 0 : 1)
        }
        .padding(.horizontal, side).padding(.top, (wide ? 20 : 12) * k).padding(.bottom, 24 * k)
    }

    // MARK: Kopfzeile

    private var corner: Bool { a.decor?.lanterns != true }

    private func ramadan(_ hs: CGFloat) -> some View {
        (txt("☾  " + (a.header?.head ?? ""), hs, look.gold, .bold) + txt(a.header?.rest ?? "", hs, look.p.muted)).fit()
    }

    @ViewBuilder private var kopf: some View {
        let hs = (wide ? 22 : 13) * k, sep = txt("  ·  ", hs, look.p.muted)
        if wide {
            HStack(spacing: 0) {
                let base = txt(a.place, hs, look.cream, .bold) + sep + txt(a.date, hs, look.p.muted)
                if a.header != nil {
                    // Hijri-Datum nur, wenn daneben die Ramadan-Zeile noch Platz hat
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 20 * k) { (base + sep + txt(a.hijri, hs, look.p.muted)).fixedSize(); Spacer(minLength: 0); ramadan(hs).fixedSize() }
                        HStack(spacing: 20 * k) { base.fixedSize(); Spacer(minLength: 0); ramadan(hs).fixedSize() }
                        HStack(spacing: 20 * k) { base.fit(0.5); Spacer(minLength: 0); ramadan(hs) }
                    }
                } else { (base + sep + txt(a.hijri, hs, look.p.muted)).fit(0.5) }
                Spacer(minLength: 0)
            }
            .padding(look.rtl ? .leading : .trailing, corner ? 170 * k : 0) // dort hängen die Laternen
        } else {
            Group {
                txt(a.place, 20 * k, look.cream, .bold).fit(0.6)
                (txt(a.date, hs, look.p.muted) + sep + txt(a.hijri, hs, look.p.muted)).fit(0.6).padding(.top, 2)
            }
            .padding(look.rtl ? .leading : .trailing, 34 * k)
            if a.header != nil { ramadan(hs).frame(height: hs * 1.6).padding(.top, 4 * k) }
        }
    }

    // MARK: Uhr | Timer | Gebetszeit

    private func platz(_ label: String, _ value: String, _ c: RGB, _ align: HorizontalAlignment) -> some View {
        VStack(alignment: align, spacing: 0) {
            txt(label, (wide ? 18 : 10) * k, look.p.muted, .bold).tracking(look.rtl ? 0 : 1.2 * k).fit()
            txt(value, (wide ? 104 : 26) * k, c, .light).monospacedDigit().fit()
        }
        .frame(width: (wide ? 300 : 66) * k, alignment: Alignment(horizontal: align, vertical: .center))
    }

    private var timer: some View {
        let timerH = (wide ? (mash ? 211 : 187) : (mash ? 60 : 72)) * k * 0.98
        let ns = (wide ? 30 : 17) * k
        let midW = size.width - 2 * side - 2 * (wide ? 300 : 66) * k
        let plain = sk.plain
        return Sekunde { now in
            let v = a.places(prefs, now)
            HStack(alignment: mash ? .center : .bottom, spacing: 0) {
                platz(v.leftLabel, v.left, look.cream, .leading)
                VStack(spacing: 0) {
                    HStack(spacing: 10 * k) {
                        Text(a.name(l, long: wide)).font(look.nameBold(ns)).foregroundColor(look.gold.c)
                        if prefs.showArabic { txt(a.arabic, ns, look.p.muted) }
                    }
                    .fit()
                    txt(v.big, passend(v.big, plain ? .regular : .bold, midW, timerH), look.cream, plain ? .regular : .bold)
                        .monospacedDigit().lineLimit(1).fixedSize()
                        .shadow(color: plain ? .clear : sk.heroBg.alpha(look.light ? 120 : 150).c, radius: plain ? 0 : 10 * k)
                        .frame(width: max(0, midW), height: timerH)
                        .accessibilityElement().accessibilityLabel(v.big)
                }
                platz(v.rightLabel, v.right, look.gold, .trailing)
            }
        }
        .padding(.top, a.decor != nil ? TimerLicht.topSpace(wide) * k : mash ? (wide ? 30 : 22) * k : 0) // Platz für den Stern am Bogen
        .background(TimerLicht(look: look, decor: a.decor, wide: wide, k: k))
    }

    // MARK: Gebetszeiten

    @ViewBuilder private var liste: some View {
        if wide {
            HStack(spacing: 14 * k) { ForEach(P.all, id: \.self) { kachel($0) } }.fixedSize(horizontal: false, vertical: true)
        } else {
            VStack(spacing: 6 * k) { ForEach(P.all, id: \.self) { zeile($0) } }
        }
    }

    private func farbe(_ i: Int) -> RGB { i == a.current ? look.gold : i == P.sunrise ? look.p.muted : look.cream }

    private func kachel(_ i: Int) -> some View {
        let rest = i == a.listNext ? a.rest : nil
        return VStack(spacing: 0) {
            Text(S.prayerNames[i][l]).font(look.nameBold(26 * k)).foregroundColor(farbe(i).c).fit().frame(height: 34 * k)
            if prefs.showArabic || a.rest != nil {
                Group {
                    if let rest {
                        (prefs.showArabic ? txt("\u{2068}\(S.prayerArabic[i])\u{2069}  ·  ", 20 * k, look.p.muted) : Text("")) + txt(rest, 16 * k, look.gold, .medium)
                    } else { txt(prefs.showArabic ? S.prayerArabic[i] : " ", 20 * k, look.p.muted) }
                }
                .fit().frame(height: 27 * k)
            }
            Text(hhmm(a.times[i])).font(look.digits(44 * k)).foregroundColor(farbe(i).c).fit().frame(height: 50 * k).padding(.top, 4 * k)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 10 * k).padding(.top, (mash ? 12 : 16) * k).padding(.bottom, 10 * k)
        .background(Kachel(look: look, current: i == a.current, next: i == a.listNext, small: false))
        .contentShape(Rectangle()).onTapGesture { openGuide(i) }
        .overlay(alignment: .topTrailing) { Glocke(prayer: i, size: 15 * k) }
    }

    private func zeile(_ i: Int) -> some View {
        HStack(spacing: 8 * k) {
            VStack(alignment: .leading, spacing: 0) {
                let name = Text(S.prayerNames[i][l]).font(look.nameBold(20 * k)).foregroundColor(farbe(i).c)
                ViewThatFits(in: .horizontal) { // den arabischen Namen nur, wenn er ganz daneben passt
                    if prefs.showArabic { HStack(spacing: 8 * k) { name.lineLimit(1); txt(S.prayerArabic[i], 16 * k, look.p.muted).lineLimit(1) } }
                    name.fit(0.5)
                }
                if i == a.listNext, let r = a.rest { txt(r, 12.5 * k, look.gold, .medium).fit(0.6) }
            }
            Spacer(minLength: 0)
            Text(hhmm(a.times[i])).font(look.digits(24 * k)).foregroundColor(farbe(i).c).lineLimit(1).fixedSize()
            Glocke(prayer: i, size: 15 * k).frame(width: 36 * k)
        }
        .padding(.leading, 16 * k).padding(.trailing, 4 * k)
        .frame(height: 52 * k)
        .background(Kachel(look: look, current: i == a.current, next: i == a.listNext, small: true))
        .contentShape(Rectangle()).onTapGesture { openGuide(i) }
    }

    // MARK: Hadith / Sure

    private var impuls: some View {
        let s = (wide ? k * langText(a, prefs, l) : k * 0.9) * prefs.hadithFactor, it = a.impuls.item
        return VStack(alignment: .leading, spacing: 0) {
            txt("۞  " + a.impuls.head.uppercased(with: Locale(identifier: l.rawValue)), (wide ? 15 : 10) * s, look.gold, .bold).tracking(look.rtl ? 0 : 1.6 * s)
                .padding(.trailing, 24 * k)
            if let it {
                if l == .ar && !it.arabic.isEmpty { Arabisch(it.arabic, (wide ? 30 : 18) * s).padding(.top, (wide ? 10 : 6) * s) }
                else {
                    Text(it.meaning[l]).font(look.body((wide ? 27 : 15) * s)).foregroundColor(look.cream.c).lineSpacing((wide ? 5 : 3) * s)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, (wide ? 10 : 6) * s)
                }
                if prefs.showArabic && !it.arabic.isEmpty { Arabisch(it.arabic, (wide ? 30 : 18) * s).padding(.top, 8 * s) }
                if prefs.showTranslit, let tr = it.translit {
                    txt(tr, (wide ? 17 : 12) * s, look.p.secondary, .light).italic().fixedSize(horizontal: false, vertical: true).padding(.top, 6 * s)
                }
                if !it.source.isEmpty {
                    txt("— " + it.source, (wide ? 16 : 11) * s, look.p.muted, .medium).multilineTextAlignment(.trailing)
                        .frame(maxWidth: .infinity, alignment: .trailing).padding(.top, 6 * s)
                }
            } else { txt(S.allSourcesOff[l], 14 * s, look.p.muted).padding(.top, 10) }
            Ausblenden(day: a.impuls.hideDay, size: (wide ? 17 : 13) * k)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding((wide ? 28 : 12) * k)
        .background(ImpulsFlaeche(special: a.impuls.special))
        .overlay {
            Canvas { c, sz in
                let r = (wide ? 10 : 7) * k, i = (wide ? 14 : 10) * k
                c.fill(Orient.star8(look.rtl ? i + r : sz.width - i - r, i + r, r), with: .color(look.gold.alpha(205).c))
            }
            .allowsHitTesting(false).accessibilityHidden(true)
        }
    }

    private var knoepfe: some View {
        let h = max(40, (wide ? 54 : 46) * k), gap = (wide ? 14 : 10) * k
        func pill(_ z: Ziel) -> some View {
            Button { z.open(a) } label: {
                txt(z.label(l), (wide ? 19 : 14) * k, look.cream, .medium).fit(0.5).padding(.horizontal, 8).frame(maxWidth: .infinity).frame(height: h)
                    .background(Capsule().fill(look.p.card.c)).overlay(Capsule().strokeBorder(look.p.cardStroke.c, lineWidth: 1)).contentShape(Capsule())
            }
            .buttonStyle(Druck())
        }
        return Group {
            if wide { HStack(spacing: gap) { ForEach(Ziel.allCases, id: \.self) { pill($0) } } }
            else { VStack(spacing: gap) { HStack(spacing: gap) { pill(.adhkar); pill(.qibla) }; HStack(spacing: gap) { pill(.guide); pill(.settings) } } }
        }
    }
}

/// Sehr lange Impulse (z. B. Ayat al-Kursi) werden auf der Wanduhr kleiner gesetzt, damit die ganze Seite sichtbar bleibt.
private func langText(_ a: Anzeige, _ prefs: Prefs, _ l: Lang) -> CGFloat {
    guard let it = a.impuls.item else { return 1 }
    let n = (l == .ar && !it.arabic.isEmpty ? 0 : it.meaning[l].count) + (prefs.showArabic || l == .ar ? it.arabic.count : 0)
        + (prefs.showTranslit ? (it.translit?.count ?? 0) / 2 : 0)
    return min(1, max(0.6, (380 / CGFloat(max(1, n))).squareRoot()))
}

/// Kartenfläche des Impulses; besondere Hinweise (Eid, Tarawih …) sind golden umrandet.
private struct ImpulsFlaeche: View {
    @Environment(\.look) private var look
    let special: Bool
    var body: some View {
        if special { RoundedRectangle(cornerRadius: 20).fill(look.p.accentSoft.c).overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(look.gold.c, lineWidth: 2)) }
        else { Flaeche(look: look) }
    }
}

/// Knopf „Ausblenden“ am Tarawih-Hinweis.
private struct Ausblenden: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    let day: Int?, size: CGFloat
    var body: some View {
        if let day {
            Button { prefs.tarawihHidden = day } label: {
                txt(S.minimize[look.lang], size, look.cream, .medium).lineLimit(1).padding(.horizontal, size * 1.3).padding(.vertical, size * 0.6)
                    .background(Capsule().fill(look.p.card.c)).overlay(Capsule().strokeBorder(look.p.cardStroke.c, lineWidth: 1)).contentShape(Capsule())
            }
            .buttonStyle(Druck()).frame(maxWidth: .infinity, alignment: .trailing).padding(.top, 8)
        }
    }
}

// MARK: - Übrige Designs: große Grafik links, Uhr und Impuls rechts

private struct RingLayout: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    let a: Anzeige, size: CGSize, wide: Bool, hideButtons: Bool

    private var l: Lang { look.lang }
    private var fs: CGFloat { prefs.mainFactor }
    private var ring: CGFloat {
        let avail = size.width - 40
        return wide ? min(size.height * 0.62, avail * 0.46) : avail * 0.54
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: wide ? 20 : 10) {
                grafik.frame(width: ring, height: ring)
                rechts.frame(height: ring)
            }
            if let h = a.header, !wide {
                (txt("☾  " + h.head, 14, look.gold, .bold) + txt(h.rest, 14, look.p.muted)).fit().frame(maxWidth: .infinity).frame(height: 24).padding(.top, 8)
            }
            StandortHinweis()
            liste.padding(.top, 16)
            knoepfe.padding(.top, 14).opacity(hideButtons ? 0 : 1)
            // auf dem iPhone ist neben der Grafik zu wenig Platz: der Impuls steht ganz unter den Gebetszeiten
            if !wide { impuls(1).background(ImpulsFlaeche(special: a.impuls.special)).padding(.top, 14) }
        }
        .padding(.horizontal, 20).padding(.top, 10).padding(.bottom, 32)
    }

    // MARK: Grafik mit Restzeit

    private struct Mass { let pad: [CGFloat], mul: [CGFloat] }
    private var mass: Mass {
        switch look.skin?.hero {
        case .arch: return Mass(pad: [0.14, 0.24, 0.14, 0.2], mul: [0.9, 1.3, 0.85, 0.85])
        case .moon: return Mass(pad: [0.05, 0.1, 0.45, 0.1], mul: [0.9, 0.9, 0.75, 0.85])
        case .typo: return Mass(pad: [0.04, 0.04, 0.02, 0.16], mul: [1.1, 1, 1.3, 0.95])
        case .soft: return Mass(pad: [0.04, 0.04, 0.04, 0.18], mul: [1, 1, 1.1, 0.9])
        default: return Mass(pad: [0.09, 0.09, 0.09, 0.09], mul: [1, 1, 1, 1])
        }
    }

    private var grafik: some View {
        let sk = look.skin, hero = sk?.hero, m = mass, k = ring / 160
        let fg = sk?.heroFg ?? look.cream
        let nameC = sk == nil ? look.gold : hero == .arch || hero == .soft ? sk!.alt : hero == .moon ? look.p.secondary : fg
        let typo = hero == .typo, align: HorizontalAlignment = typo ? .leading : .center
        let w = ring * (1 - m.pad[0] - m.pad[2]), nameW = w * (sk == nil ? 0.66 : hero == .moon ? 0.8 : 0.92)
        let uiW: UIFont.Weight = hero == .typo ? .bold : hero == .soft ? .light : .medium
        return ZStack {
            Sekunde { now in
                if let sk { HeroBild(look: look, skin: sk, progress: a.progress(now), hijriDay: a.hijriDay) } else { RingBild(look: look, progress: a.progress(now)) }
            }
            .environment(\.layoutDirection, .leftToRight)
            if let d = a.decor { EckenSchmuck(look: look, decor: d, textLeft: typo).environment(\.layoutDirection, .leftToRight) }
            VStack(alignment: align, spacing: 0) {
                Text(a.name(l, long: false)).font(look.nameBold(19 * k * m.mul[0])).foregroundColor(nameC.c).fit().frame(maxWidth: nameW, alignment: typo ? .leading : .center)
                if prefs.showArabic && !typo { txt(a.arabic, 14 * k * m.mul[1], hero == .arch ? sk!.alt : fg.alpha(170)).fit() }
                Sekunde { now in
                    let v = a.places(prefs, now), big = passend(v.big, uiW, w * (sk == nil ? 0.8 : 1), 54 * k * m.mul[2])
                    VStack(alignment: align, spacing: 4 * k) {
                        // im Ring ist oben und unten weniger Platz als in der Mitte
                        txt(v.big, big, fg, look.digitWeight).monospacedDigit().lineLimit(1).fixedSize()
                            .shadow(color: hero == .soft ? sk!.alt.alpha(120).c : .clear, radius: hero == .soft ? 8 : 0)
                            .frame(height: big * 1.15)
                        Text(v.below).font(look.name(17 * k * m.mul[3]).monospacedDigit()).foregroundColor((sk == nil ? look.cream : fg.alpha(200)).c).fit()
                            .frame(maxWidth: w * (sk == nil ? 0.62 : 1), alignment: typo ? .leading : .center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, 2 * k)
            }
            .shadow(color: hero == .moon ? look.p.bgTop.c : .clear, radius: 3).shadow(color: hero == .moon ? look.p.bgTop.c : .clear, radius: 5) // lesbar auch auf dem hellen Mond
            .frame(width: w, height: ring * (1 - m.pad[1] - m.pad[3]), alignment: typo ? .leading : .center)
            .offset(x: ring * (m.pad[0] - m.pad[2]) / 2 * (look.rtl ? -1 : 1), y: ring * (m.pad[1] - m.pad[3]) / 2)
        }
    }

    // MARK: Ort, Datum, Uhr, Impuls

    private var rechts: some View {
        let ts = (wide ? 1.25 : 0.85) * fs, clock = (wide ? 56 : 30) * min(fs, 1.3)
        return VStack(alignment: .leading, spacing: 0) {
            if !wide {
                txt(a.place, 15 * ts, look.gold, .bold).lineLimit(2).minimumScaleFactor(0.5)
                Sekunde { now in txt(a.places(prefs, now).left, clock * 1.25, look.cream, .medium).monospacedDigit().lineLimit(1).minimumScaleFactor(0.4) }
                txt(a.date, 15 * ts, look.cream).lineLimit(2).minimumScaleFactor(0.7).padding(.top, 2)
                txt(a.hijri, 14 * ts, look.p.muted).lineLimit(2).minimumScaleFactor(0.7).padding(.top, 2)
            } else {
            HStack(alignment: .top, spacing: 6) {
                txt(a.place, 13 * ts, look.gold, .bold).lineLimit(2).minimumScaleFactor(0.5).frame(maxWidth: .infinity, alignment: .leading)
                // nur bei „Uhrzeit groß in der Mitte“ steht hier die Restzeit
                Sekunde { now in txt(a.places(prefs, now).left, clock, look.cream, .medium).monospacedDigit().lineLimit(1).minimumScaleFactor(0.4) }.layoutPriority(1)
            }
            .padding(.top, 6)
            txt(a.date, 13 * ts, look.cream).fit(0.5).padding(.top, 2)
            txt(a.hijri, 12 * ts, look.p.muted).fit(0.5)
            if let h = a.header, wide {
                txt("☾  " + h.head, 12.5 * ts, look.gold, .bold).fit().padding(.top, 2)
                txt(h.rest.trimmingCharacters(in: CharacterSet(charactersIn: " ·")), 12 * ts, look.cream).fit()
            }
            // größte Schrift, bei der der ganze Impuls in den Kasten passt; nur sehr lange Texte lassen sich scrollen
            ViewThatFits(in: .vertical) {
                impuls(1); impuls(0.85); impuls(0.72); impuls(0.6)
                ScrollView(showsIndicators: true) { impuls(0.6) }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .background(ImpulsFlaeche(special: a.impuls.special))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding(.top, 10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: wide ? .topLeading : .leading)
    }

    private func impuls(_ mass: CGFloat) -> some View {
        let s = (wide ? min(2, max(1.2, ring / 260)) * min(fs, 1.3) : 0.9 * min(fs, 1.2)) * prefs.hadithFactor * mass, it = a.impuls.item
        return VStack(alignment: .leading, spacing: 0) {
            txt(a.impuls.head.uppercased(with: Locale(identifier: l.rawValue)), 10 * s, look.gold, .bold).tracking(look.rtl ? 0 : 1.2 * s)
            if let it {
                if !a.impuls.special { txt(it.title[l], 15 * s, look.cream, .bold).fixedSize(horizontal: false, vertical: true).padding(.top, 6) }
                if prefs.showArabic && !it.arabic.isEmpty { Arabisch(it.arabic, 21 * s).padding(.top, 8) }
                if prefs.showTranslit, let tr = it.translit { txt(tr, 13 * s, look.p.secondary, .light).italic().fixedSize(horizontal: false, vertical: true).padding(.top, 8) }
                if l == .ar && !it.arabic.isEmpty { Arabisch(it.arabic, 21 * s).padding(.top, 8) }
                else { Trenner(); txt(it.meaning[l], 15 * s, look.cream).lineSpacing(2 * s).fixedSize(horizontal: false, vertical: true) }
                if !it.source.isEmpty {
                    txt("— " + it.source, 11 * s, look.p.muted, .medium).multilineTextAlignment(.trailing).frame(maxWidth: .infinity, alignment: .trailing).padding(.top, 8)
                }
            } else { txt(S.allSourcesOff[l], 14 * s, look.p.muted).padding(.top, 10) }
            Ausblenden(day: a.impuls.hideDay, size: 12 * fs)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(wide ? 20 : 16)
    }

    // MARK: Gebetszeiten

    private func farbe(_ i: Int) -> RGB { i == a.current ? look.gold : i == P.sunrise ? look.p.muted : look.cream }
    private func zeit(_ i: Int, _ s: CGFloat) -> Text { Text(hhmm(a.times[i])).font(look.digits(s)).foregroundColor(farbe(i).c) }

    @ViewBuilder private var liste: some View {
        if wide {
            HStack(spacing: 8) { ForEach(P.all, id: \.self) { kachel($0) } }.fixedSize(horizontal: false, vertical: true)
        } else {
            let tiles = look.skin != nil && look.skin!.list != .rows
            VStack(spacing: tiles ? 5 : 0) { ForEach(P.all, id: \.self) { zeile($0, tiles) } }.padding(8).background(Flaeche(look: look))
        }
    }

    private func kachel(_ i: Int) -> some View {
        VStack(spacing: 0) {
            Text(S.prayerNames[i][l]).font(look.nameBold(16 * fs)).foregroundColor(farbe(i).c).fit()
            if prefs.showArabic { txt(S.prayerArabic[i], 14 * fs, look.p.muted).fit() }
            if let r = a.rest { txt(i == a.listNext ? r : " ", 12 * fs, look.gold, .medium).fit().frame(height: 18 * fs) }
            zeit(i, 30 * fs).fit()
            Glocke(prayer: i, size: 17).frame(height: 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .padding(.horizontal, 6).padding(.top, look.skin?.list == .archTiles ? 22 : 12).padding(.bottom, 6)
        .background {
            if look.style == .classic { Kachel(look: look, current: i == a.current, next: i == a.listNext, small: false) }
            else { Flaeche(look: look).overlay { if i == a.current { ZeilenLicht(look: look) } } }
        }
        .contentShape(Rectangle()).onTapGesture { openGuide(i) }
    }

    private func zeile(_ i: Int, _ tiles: Bool) -> some View {
        let cur = i == a.current
        return HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 10) {
                    Text(S.prayerNames[i][l]).font(cur ? look.nameBold(16 * fs) : look.name(16 * fs)).foregroundColor(farbe(i).c).fit(0.6)
                    if prefs.showArabic { txt(S.prayerArabic[i], 14 * fs, look.p.muted).fit(0.6) }
                    if i == a.listNext && a.rest == nil { Circle().fill(look.gold.c).frame(width: 6, height: 6) }
                }
                if i == a.listNext, let r = a.rest { txt(r, 11 * fs, look.gold, .medium).fit() }
            }
            Spacer(minLength: 8)
            zeit(i, 20 * fs).lineLimit(1).fixedSize()
            Glocke(prayer: i, size: 17).frame(width: 40)
        }
        .padding(.leading, 14).padding(.trailing, 6).padding(.vertical, 8).frame(minHeight: 44)
        .background { if tiles { Kachel(look: look, current: cur, next: i == a.listNext, small: true) } else if cur { ZeilenLicht(look: look) } }
        .contentShape(Rectangle()).onTapGesture { openGuide(i) }
    }

    private var knoepfe: some View {
        HStack(spacing: 10) {
            ForEach(Ziel.allCases, id: \.self) { z in
                Button { z.open(a) } label: {
                    VStack(spacing: 6) {
                        Image(systemName: z.symbol).font(.system(size: 20 * min(fs, 1.3))).foregroundColor(look.gold.c).frame(height: 26)
                        txt(z.label(l), 13 * min(fs, 1.3), look.cream, .medium).fit(0.5)
                    }
                    .frame(maxWidth: .infinity).padding(.horizontal, 6).padding(.vertical, 12)
                    .background(Flaeche(look: look)).contentShape(Rectangle())
                }
                .buttonStyle(Druck())
            }
        }
    }
}
