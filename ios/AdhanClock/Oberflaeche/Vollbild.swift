import SwiftUI

/// Hinweis „3× klatschen“ mit Zähler.
struct KlatschHinweis: View {
    @Environment(\.look) private var look
    @ObservedObject private var rufer = Rufer.shared
    let text: T, size: CGFloat
    var body: some View {
        if rufer.clapActive {
            let n = rufer.claps
            txt(text[look.lang] + (n > 0 ? "   " + String(repeating: "●", count: n) + String(repeating: "○", count: 3 - n) : ""), size, look.p.muted)
                .multilineTextAlignment(.center)
        }
    }
}

/// Leiste auf der Startseite, solange Gebetsruf, Adhkar oder Sahur-Wecker laufen.
struct StoppLeiste: View {
    @Environment(\.look) private var look
    @ObservedObject private var rufer = Rufer.shared
    var body: some View {
        if rufer.playing || rufer.phase == .sahur {
            let l = look.lang, sahur = rufer.phase == .sahur, adhkar = rufer.phase == .adhkar
            VStack(spacing: 8) {
                txt((sahur ? "☾  " : "🔔  ") + (sahur ? S.sahurRinging : adhkar ? S.adhkarPlaying : S.adhanPlaying)[l], 15, look.cream, .medium)
                Pille("■  " + (sahur ? S.stopSahur : adhkar ? S.stopAdhkar : S.stopAdhan)[l], filled: true, size: 17) { rufer.stop() }
                KlatschHinweis(text: S.clapHint, size: 13)
            }
            .padding(.horizontal, 20).padding(.vertical, 12)
            .background(RoundedRectangle(cornerRadius: 22).fill(look.p.bgTop.c).shadow(color: .black.opacity(0.3), radius: 8, y: 4))
            .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(look.gold.c, lineWidth: 1))
            .padding(.bottom, 28)
        }
    }
}

// MARK: Gebetsruf

/// Vollbild zur Gebetszeit: schwingende Glocke und Stopp-Knopf.
struct GlockenSchirm: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    @ObservedObject private var rufer = Rufer.shared
    private let start = Uhr.shared.now

    var body: some View {
        let l = look.lang, pr = rufer.prayer
        ZStack {
            Hintergrund()
            GeometryReader { g in
                let low = g.size.height < 560
                ScrollView {
                    VStack(spacing: 0) {
                        SchwingendeGlocke(gold: look.gold).frame(width: low ? 130 : 240, height: low ? 130 : 240)
                        if prefs.showArabic { txt(S.prayerArabic[pr], low ? 30 : 40, look.gold).padding(.top, 8) }
                        txt(S.timeFor.f(l, S.prayerNames[pr][l]), 26, look.cream, .light).multilineTextAlignment(.center).padding(.top, 4)
                        txt(hhmm(start), 18, look.p.muted, .light).padding(.top, 2)
                        Pille("■  " + S.stop[l], filled: true, size: 19) { rufer.stop(); rufer.screen = .none }.padding(.top, low ? 16 : 32)
                        KlatschHinweis(text: S.clapHint, size: 14).padding(.top, 16)
                        Button { rufer.screen = .none; Navi.shared.path = [.dhikr(pr)] } label: { txt(S.tapForAdhkar[l], 14, look.p.secondary).padding(10) }.padding(.top, 12)
                        Button { rufer.screen = .none } label: { txt(S.minimize[l], 14, look.p.muted).padding(10) }
                    }
                    .frame(maxWidth: .infinity, minHeight: g.size.height)
                    .padding(.horizontal, 24)
                }
            }
        }
    }
}

struct SchwingendeGlocke: View {
    let gold: RGB
    @State private var start = Date()
    @Environment(\.accessibilityReduceMotion) private var calm
    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: calm)) { tl in
            Canvas { c, size in draw(c, size, calm ? 0 : tl.date.timeIntervalSince(start)) }
        }
        .accessibilityHidden(true)
    }

    private func draw(_ ctx: GraphicsContext, _ size: CGSize, _ sec: Double) {
        var c = ctx
        let s = min(size.width, size.height), cx = size.width / 2, cy = size.height / 2
        Orient.glow(c, cx, cy, s * 0.5, gold.alpha(90))
        for k in 0..<3 {
            let ph = (sec * 0.8 + Double(k) / 3).truncatingRemainder(dividingBy: 1)
            c.stroke(.circle(cx, cy, s * (0.22 + ph * 0.28)), with: .color(gold.alpha(180 * (1 - ph)).c), lineWidth: s * 0.012)
        }
        let angle = sin(sec * 2 * .pi * 1.3) * 20 * (1 - 0.5 * min(1, sec / 40)), blink = 0.75 + 0.25 * sin(sec * 4 * .pi)
        func rotate(_ deg: Double, _ x: CGFloat, _ y: CGFloat) { c.translateBy(x: x, y: y); c.rotate(by: .degrees(deg)); c.translateBy(x: -x, y: -y) }
        rotate(angle, cx, cy - s * 0.22)
        let bw = s * 0.36, top = cy - s * 0.24, bottom = cy + s * 0.14
        let body = Path { p in
            p.move(to: CGPoint(x: cx - bw * 0.12, y: top))
            p.addCurve(to: CGPoint(x: cx - bw * 0.62, y: bottom), control1: CGPoint(x: cx - bw * 0.55, y: top + s * 0.02), control2: CGPoint(x: cx - bw * 0.5, y: bottom - s * 0.12))
            p.addLine(to: CGPoint(x: cx + bw * 0.62, y: bottom))
            p.addCurve(to: CGPoint(x: cx + bw * 0.12, y: top), control1: CGPoint(x: cx + bw * 0.5, y: bottom - s * 0.12), control2: CGPoint(x: cx + bw * 0.55, y: top + s * 0.02))
            p.closeSubpath()
        }
        c.drawLayer { g in
            g.opacity = blink
            g.addFilter(.shadow(color: gold.alpha(200).c, radius: s * 0.03))
            g.fill(body, with: .linearGradient(Gradient(colors: [gold.lighter(0.35).c, gold.darker(0.25).c]), startPoint: CGPoint(x: cx - bw, y: top), endPoint: CGPoint(x: cx + bw, y: bottom)))
        }
        let dark = GraphicsContext.Shading.color(gold.darker(0.15).c)
        c.fill(.round(cx - bw * 0.7, bottom - s * 0.01, bw * 1.4, s * 0.045, s * 0.02), with: dark)
        c.fill(.circle(cx, top - s * 0.02, s * 0.03), with: dark)
        rotate(-angle * 0.6, cx, bottom)
        c.fill(.circle(cx, bottom + s * 0.07, s * 0.035), with: dark)
    }
}

// MARK: Ramadan

/// Großer Spitzbogen mit Mondsichel und Laternen.
private struct Bogen: View {
    let look: Look, k: CGFloat
    var body: some View {
        Canvas { c, s in
            let w = s.width, h = s.height, cx = w / 2, inset = k * 10, top = k * 52, gold = look.gold, lamp = look.skin?.heroBg ?? gold, halo = look.skin?.plain != true
            func arch(_ i: CGFloat) -> Path {
                let l = inset + i, r = w - inset - i, t = top + i, sp = t + w * 0.38
                return Path { p in
                    p.move(to: CGPoint(x: l, y: h)); p.addLine(to: CGPoint(x: l, y: sp))
                    p.addCurve(to: CGPoint(x: cx, y: t), control1: CGPoint(x: l, y: t + (sp - t) * 0.42), control2: CGPoint(x: l + (r - l) * 0.2, y: t + (sp - t) * 0.26))
                    p.addCurve(to: CGPoint(x: r, y: sp), control1: CGPoint(x: r - (r - l) * 0.2, y: t + (sp - t) * 0.26), control2: CGPoint(x: r, y: t + (sp - t) * 0.42))
                    p.addLine(to: CGPoint(x: r, y: h))
                }
            }
            c.stroke(arch(0), with: .color(gold.alpha(120).c), lineWidth: max(1, k * 1.8))
            c.stroke(arch(k * 9), with: .color(gold.alpha(56).c), lineWidth: max(1, k))
            for x in [k * 42, w - k * 42] { Orient.lantern(c, x, k * 98, 0.95 * k, lamp, gold, halo: halo) }
            for x in [k * 92, w - k * 92] { Orient.lantern(c, x, k * 40, 0.55 * k, lamp, gold, halo: halo) }
            c.fill(Orient.crescent(cx, top + k * 52, k * 21), with: .color(gold.c))
        }
        .accessibilityHidden(true)
    }
}

/// Sahur-Wecker (Stopp, Schlummern) bzw. Iftar (Bittgebet zum Fastenbrechen).
struct RamadanSchirm: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    @ObservedObject private var rufer = Rufer.shared
    let sahur: Bool

    var body: some View {
        ZStack {
            Hintergrund(cornerLanterns: false)
            GeometryReader { g in
                let w = g.size.width, h = g.size.height, wide = w >= 600 && w > h
                let k = min(2, max(0.42, wide ? min(w / 1280, h / 800) : min(w / 390, h / 760)))
                if wide {
                    HStack(spacing: 52 * k) {
                        bogen(k, true).padding(.bottom, 60 * k)
                        VStack(spacing: 0) {
                            Spacer(minLength: 0)
                            ViewThatFits(in: .vertical) { karte(k, true); ScrollView { karte(k, true) } }.frame(maxHeight: h * 0.62)
                            knoepfe(k, true).padding(.top, 22 * k)
                            KlatschHinweis(text: S.orClap, size: 16 * k).padding(.top, 16 * k)
                            Spacer(minLength: 0)
                        }
                    }
                    .padding(.leading, 70 * k).padding(.trailing, 56 * k)
                } else {
                    VStack(spacing: 0) {
                        ScrollView(showsIndicators: false) {
                            bogen(k, false).frame(height: 392 * k)
                            karte(k, false).padding(.top, 14 * k)
                        }
                        knoepfe(k, false).padding(.top, 14 * k)
                        KlatschHinweis(text: S.orClap, size: 13 * k).padding(.top, 12 * k)
                    }
                    .padding(.horizontal, 20 * min(k, 1.4)).padding(.bottom, 20 * k)
                }
            }
        }
    }

    private func bogen(_ k: CGFloat, _ wide: Bool) -> some View {
        let l = look.lang
        return ZStack {
            Bogen(look: look, k: k)
            VStack(spacing: 0) {
                Text((sahur ? S.sahur : S.iftar)[l]).font(look.nameBold((wide ? 38 : 28) * k)).foregroundColor(look.gold.c).fit()
                if prefs.showArabic { txt(sahur ? S.sahurArabic : S.iftarArabic, (wide ? 32 : 24) * k, look.p.muted).fit() }
                Sekunde { now in
                    VStack(spacing: 8 * k) {
                        txt(hhmm(now), (wide ? 125 : 82) * k, look.cream, .light).monospacedDigit().fit()
                        txt(unter(now), (wide ? 22 : 17) * k, look.p.muted).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, 4 * k)
            }
            .padding(.horizontal, 30 * k).padding(.top, 142 * k).padding(.bottom, 10 * k)
        }
    }

    private func unter(_ now: Date) -> String {
        let l = look.lang
        if sahur { return Ramadan.imsakText(now, rufer.imsakAt, l) }
        return S.timeForIftar[l] + (rufer.phase == .adhan ? "\n" + S.adhanPlaying[l] : rufer.phase == .adhkar ? "\n" + S.adhkarPlaying[l] : "")
    }

    private func karte(_ k: CGFloat, _ wide: Bool) -> some View {
        let l = look.lang, it = sahur ? RamadanContent.sahur : RamadanContent.iftarDuas[prefs.iftarDua]
        return Karte(pad: (wide ? 28 : 18) * k) {
            txt((sahur ? S.hadithSahur : S.iftarDuaTitle)[l].uppercased(with: Locale(identifier: l.rawValue)), (wide ? 16 : 11.5) * k, look.gold, .bold).tracking(look.rtl ? 0 : 1.6 * k)
            if prefs.showArabic || l == .ar { Arabisch(it.arabic, (wide ? 34 : 26) * k).padding(.top, 8 * k) }
            if prefs.showTranslit, let t = it.translit { txt(t, (wide ? 19 : 14) * k, look.p.secondary).fixedSize(horizontal: false, vertical: true).padding(.top, 8 * k) }
            if l != .ar { Text(it.meaning[l]).font(look.body((wide ? 23 : 16.5) * k)).foregroundColor(look.cream.c).fixedSize(horizontal: false, vertical: true).padding(.top, 8 * k) }
            if !it.source.isEmpty { txt("— " + it.source, (wide ? 16 : 12.5) * k, look.p.muted, .medium).padding(.top, 8 * k) }
        }
    }

    private func knoepfe(_ k: CGFloat, _ wide: Bool) -> some View {
        let l = look.lang
        func knopf(_ label: String, _ primary: Bool, _ f: @escaping () -> Void) -> some View {
            Button(action: f) {
                txt(label, (wide ? 21 : 17) * k, primary ? look.p.onAccent : look.cream, .bold).fit(0.5)
                    .padding(.horizontal, 12 * k).frame(maxWidth: .infinity).frame(height: max(44, (wide ? 64 : 56) * k))
                    .background(Capsule().fill(primary ? look.gold.c : look.p.card.c))
                    .overlay(Capsule().strokeBorder(primary ? look.gold.c : look.p.cardStroke.c, lineWidth: 1)).contentShape(Capsule())
            }
            .buttonStyle(Druck())
        }
        return Sekunde { _ in
            HStack(spacing: 12 * k) {
                if sahur {
                    knopf(S.stop[l], true) { Planer.shared.sahurDone(); rufer.stop() }
                    // nur, solange es noch vor Imsak wieder klingeln kann
                    if rufer.canSnooze { knopf(S.snoozeFor.f(l, prefs.sahurSnooze), false) { Planer.shared.sahurDone(); rufer.snooze() } }
                } else {
                    if rufer.playing { knopf((rufer.phase == .adhkar ? S.stopAdhkar : S.stopAdhan)[l], true) { rufer.stop() } }
                    knopf(S.close[l], false) { rufer.screen = .none }
                }
            }
        }
    }
}

// MARK: Adhkar-Auswahl

/// Nach dem Gebetsruf (Einstellung „Auswahl“): 30 Sekunden lang die passenden Adhkar anbieten.
struct AdhkarWahl: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    @ObservedObject private var rufer = Rufer.shared

    var body: some View {
        let l = look.lang, evening = rufer.prayer == P.maghrib, k = evening ? 1 : 0
        let builtin = Sounds.adhkar[k], own = prefs.adhkarUri(k)
        ZStack {
            Color.black.opacity(0.66).ignoresSafeArea().onTapGesture { close() }
            VStack(alignment: .leading, spacing: 0) {
                if rufer.phase == .adhkar {
                    txt("▶  " + S.nowPlaying[l], 15, look.gold, .medium)
                    txt(rufer.playingTitle, 22, look.cream, .medium).padding(.top, 6)
                    Sekunde { _ in
                        let s = Int(rufer.remaining)
                        txt(S.remainingFmt.f(l, String(format: "%d:%02d", s / 60, s % 60)), 16, look.p.muted).monospacedDigit()
                    }
                    .padding(.top, 6)
                    VStack(spacing: 10) {
                        Pille("■  " + S.stopAdhkar[l], filled: true, size: 20) { rufer.stop(); close() }
                        KlatschHinweis(text: S.clapHint, size: 13)
                        Pille(S.minimize[l]) { close() }
                    }
                    .frame(maxWidth: .infinity).padding(.top, 20)
                } else {
                    txt(S.adhkarPickTitle[l], 22, look.cream, .medium)
                    txt((evening ? S.adhkarPickEvening : S.adhkarPickMorning)[l], 15, look.gold, .medium).padding(.top, 2)
                    ScrollView {
                        VStack(spacing: 8) {
                            if let own, Sounds.url(own) != nil, !builtin.contains(where: { $0.uri == own }) { eintrag(S.adhkarCustom[l] + ": " + (Sounds.name(prefs, own) ?? ""), own) }
                            ForEach(builtin) { eintrag($0.title[l], $0.uri) }
                        }
                    }
                    .frame(maxHeight: 320).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
                    HStack {
                        Sekunde { now in txt(S.closesIn.f(l, max(0, Int(rufer.screenUntil.timeIntervalSince(Date())))), 13, look.p.muted).monospacedDigit() }
                        Spacer()
                        Pille(S.close[l]) { close() }
                    }
                    .padding(.top, 14)
                }
            }
            .padding(20).frame(maxWidth: 560)
            .background(RoundedRectangle(cornerRadius: 22).fill(look.p.bgTop.c))
            .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(look.gold.c, lineWidth: 1))
            .padding(16)
        }
    }

    private func close() { rufer.screen = .none }

    private func eintrag(_ title: String, _ uri: String) -> some View {
        Button { rufer.pick(uri) } label: {
            txt("▶   " + title, 17, look.cream).multilineTextAlignment(.leading).frame(maxWidth: .infinity, alignment: .leading).padding(14)
                .background(RoundedRectangle(cornerRadius: 14).fill(look.p.card.c)).overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(look.p.cardStroke.c, lineWidth: 1))
        }
        .buttonStyle(Druck())
    }
}
