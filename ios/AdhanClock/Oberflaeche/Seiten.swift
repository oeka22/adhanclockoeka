import SwiftUI
import CoreLocation

// MARK: Adhkar

struct DhikrSeite: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    @State var prayer: Int
    @State private var counts: [String: Int] = [:]

    var body: some View {
        let l = look.lang
        Seite(title: S.openAdhkar[l]) { Pille(S.reset[l]) { counts = [:] } } content: {
            GebetsChips(prayer: $prayer)
            if prefs.showArabic { txt(S.prayerArabic[prayer], 34, look.gold).frame(maxWidth: .infinity).padding(.top, 12) }
            Trenner()
            hilfe.padding(.top, 10)

            Ueberschrift(S.atAdhan[l])
            Info(S.helpAdhan[l], 13, top: 0)
            karten(Content.atAdhan, "a")

            Ueberschrift(S.sunnahPrayers[l])
            Info(S.helpSunnah[l], 13, top: 0)
            if let s = Content.sunnah[prayer] { Karte { txt(s[l], 15, look.cream).fixedSize(horizontal: false, vertical: true) }.padding(.top, 10) }

            Ueberschrift(S.afterSalah[l])
            Info(S.helpAfter[l], 13, top: 0)
            Info(S.tapToCount[l], 13, color: \.secondary)
            karten(Content.afterSalah[prayer] ?? [], "n\(prayer)")
        }
    }

    private var hilfe: some View {
        let l = look.lang, open = prefs.adhkarHelp
        return Karte(pad: 16) {
            Button { prefs.adhkarHelp.toggle() } label: {
                HStack {
                    txt("ⓘ  " + S.helpTitle[l], 15, look.gold, .medium)
                    Spacer()
                    Image(systemName: open ? "minus" : "plus").foregroundColor(look.gold.c)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(Druck())
            if open {
                Info(S.helpWhat[l], 14, top: 10, color: \.text)
                ForEach(Array([(S.atAdhan, S.helpAdhan), (S.sunnahPrayers, S.helpSunnah), (S.afterSalah, S.helpAfter)].enumerated()), id: \.offset) { _, e in
                    txt(e.0[l], 14, look.gold, .medium).padding(.top, 10)
                    Info(e.1[l], 14, top: 2, color: \.text)
                }
                Info(S.helpUse[l], 14, top: 12, color: \.text)
            }
        }
    }

    private func karten(_ list: [Dhikr], _ key: String) -> some View {
        LazyVStack(spacing: 10) {
            ForEach(Array(list.enumerated()).filter { prefs.allowed($0.element.source) }, id: \.offset) { i, d in
                DhikrKarte(d: d, n: Binding(get: { counts["\(key)\(i)"] ?? 0 }, set: { counts["\(key)\(i)"] = $0 }))
            }
        }
        .padding(.top, 10)
    }
}

/// Karte mit Zähler: Antippen zählt, langes Drücken setzt zurück.
private struct DhikrKarte: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    let d: Dhikr
    @Binding var n: Int
    var body: some View {
        let l = look.lang, done = n >= d.count, s = RoundedRectangle(cornerRadius: 20)
        VStack(alignment: .leading, spacing: 10) {
            if prefs.showArabic || l == .ar { Arabisch(d.arabic, 21) }
            if prefs.showTranslit { txt(d.translit, 14, look.p.secondary, .light).italic().fixedSize(horizontal: false, vertical: true) }
            if l != .ar { txt(d.meaning[l], 15, look.cream).fixedSize(horizontal: false, vertical: true) }
            if let note = d.note { txt(note[l], 13, look.p.muted).italic().fixedSize(horizontal: false, vertical: true) }
            HStack {
                txt(d.source, 12, look.p.muted)
                Spacer(minLength: 8)
                txt(done ? "✓  \(d.count)" : "\(n) / \(d.count)", 14, done ? look.p.onAccent : look.gold, .medium).monospacedDigit()
                    .lineLimit(1).fixedSize().padding(.horizontal, 14).padding(.vertical, 6)
                    .background(Capsule().fill(done ? look.gold.c : .clear)).overlay(Capsule().strokeBorder(look.gold.c, lineWidth: 1))
            }
        }
        .padding(18).frame(maxWidth: .infinity, alignment: .leading)
        .background(s.fill(done ? look.gold.alpha(31).c : look.p.card.c)).overlay(s.strokeBorder(done ? look.gold.c : look.p.cardStroke.c, lineWidth: 1))
        .contentShape(s)
        .onTapGesture {
            guard n < d.count else { return }
            n += 1
            UIImpactFeedbackGenerator(style: n == d.count ? .heavy : .light).impactOccurred()
        }
        .onLongPressGesture { n = 0 }
        .accessibilityElement(children: .combine).accessibilityAddTraits(.isButton)
    }
}

// MARK: Gebetsanleitung

struct AnleitungSeite: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    @State var prayer: Int
    @State private var wudu = false
    @State private var salah = false

    var body: some View {
        let l = look.lang
        Seite(title: S.guide[l]) {
            GebetsChips(prayer: $prayer)
            if prefs.showArabic { txt(S.prayerArabic[prayer], 34, look.gold).frame(maxWidth: .infinity).padding(.top, 12) }
            Trenner()
            Ueberschrift(S.structure.f(l, S.prayerNames[prayer][l])).padding(.top, -10)
            Karte {
                HStack(spacing: 6) {
                    ForEach(Array((Guide.parts[prayer] ?? []).enumerated()), id: \.offset) { _, p in
                        let s = RoundedRectangle(cornerRadius: 14)
                        VStack(spacing: 2) {
                            txt(p.rakat, 26, p.main ? look.gold : look.cream, .light).fit(0.5)
                            txt(S.rakat[l], 11, look.p.muted).fit(0.6)
                            txt(p.label[l], 12, look.cream).multilineTextAlignment(.center).lineLimit(3).minimumScaleFactor(0.6).padding(.top, 2)
                            Spacer(minLength: 0)
                        }
                        .frame(maxWidth: .infinity).padding(.horizontal, 4).padding(.vertical, 10)
                        .background(s.fill(p.main ? look.p.accentSoft.c : .clear)).overlay(s.strokeBorder((p.main ? look.gold : look.p.cardStroke).c, lineWidth: 1))
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                if let n = Guide.notes[prayer] { Info(n[l], 14, top: 12, color: \.text) }
            }
            aufklappen(S.wuduTitle[l], $wudu)
            if wudu { schritte(Guide.wuduIntro, Guide.wudu, Guide.wuduNote, numbered: true) }
            aufklappen(S.salahTitle[l], $salah)
            if salah { schritte(Guide.salahIntro, Guide.salah, Guide.salahNote, numbered: false) }
        }
    }

    private func aufklappen(_ title: String, _ open: Binding<Bool>) -> some View {
        Button { open.wrappedValue.toggle() } label: {
            Karte(pad: 16) {
                HStack {
                    txt(title, 16, look.cream, .medium).multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: open.wrappedValue ? "minus" : "plus").foregroundColor(look.gold.c)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(Druck()).padding(.top, 16)
    }

    private func schritte(_ intro: T, _ list: [GuideStep], _ note: T, numbered: Bool) -> some View {
        let l = look.lang
        return VStack(alignment: .leading, spacing: 10) {
            Info(intro[l], 14, top: 10, color: \.text)
            ForEach(Array(list.enumerated()), id: \.offset) { i, s in
                Karte(pad: 16) {
                    txt((numbered ? "\(i + 1).  " : "") + s.title[l], 15, look.gold, .medium)
                    Info(s.text[l], 14, top: 6, color: \.text)
                    if prefs.showArabic || l == .ar, let a = s.arabic { Arabisch(a, 21).padding(.top, 10) }
                    if prefs.showTranslit, let t = s.translit { txt(t, 13, look.p.secondary, .light).italic().fixedSize(horizontal: false, vertical: true).padding(.top, 8) }
                    if l != .ar || s.arabic == nil, let m = s.meaning { Info(m[l], 13, top: 6) }
                }
            }
            txt(note[l], 13, look.p.muted).italic().fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 14).padding(.vertical, 12).frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 14).fill(look.gold.alpha(20).c)).overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(look.gold.alpha(60).c, lineWidth: 1))
        }
    }
}

// MARK: Qibla

/// Kompass des Geräts, geglättet.
@MainActor
final class Kompass: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published private(set) var heading: Double?
    @Published private(set) var poor = false
    private let lm = CLLocationManager()
    static var available: Bool { CLLocationManager.headingAvailable() }

    func start() {
        guard Self.available else { return }
        lm.delegate = self
        orient()
        lm.startUpdatingHeading()
        if Standort.shared.allowed { lm.desiredAccuracy = kCLLocationAccuracyKilometer; lm.startUpdatingLocation() } // für die wahre Nordrichtung
    }
    func stop() { lm.stopUpdatingHeading(); lm.stopUpdatingLocation() }

    private func orient() {
        let o = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.interfaceOrientation }.first ?? .portrait
        switch o {
        case .landscapeLeft: lm.headingOrientation = .landscapeRight
        case .landscapeRight: lm.headingOrientation = .landscapeLeft
        case .portraitUpsideDown: lm.headingOrientation = .portraitUpsideDown
        default: lm.headingOrientation = .portrait
        }
    }

    nonisolated func locationManager(_ m: CLLocationManager, didUpdateHeading h: CLHeading) {
        let v = h.trueHeading >= 0 ? h.trueHeading : h.magneticHeading, acc = h.headingAccuracy
        Task { @MainActor in
            self.orient()
            self.poor = acc < 0 || acc > 25
            guard let old = self.heading else { self.heading = v; return }
            var d = v - old
            if d > 180 { d -= 360 } else if d < -180 { d += 360 }
            self.heading = (old + d * 0.3 + 360).truncatingRemainder(dividingBy: 360)
        }
    }
    nonisolated func locationManager(_ m: CLLocationManager, didUpdateLocations l: [CLLocation]) {}
    nonisolated func locationManager(_ m: CLLocationManager, didFailWithError e: Error) {}
}

struct QiblaSeite: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    @StateObject private var kompass = Kompass()

    var body: some View {
        let l = look.lang, q = Qibla.bearing(prefs.lat, prefs.lng), km = Int(Qibla.distanceKm(prefs.lat, prefs.lng).rounded())
        let diff = kompass.heading.map { (q - $0 + 540).truncatingRemainder(dividingBy: 360) - 180 }
        let aligned = diff.map { abs($0) < 3 } ?? false
        ZStack {
            Hintergrund()
            VStack(spacing: 0) {
                Kopf(title: S.qibla[l]) { EmptyView() }
                txt((prefs.place.isEmpty ? String(format: "%.3f°, %.3f°", prefs.lat, prefs.lng) : prefs.place).uppercased(with: Locale(identifier: l.rawValue)), 12, look.gold, .medium).fit(0.6).padding(.top, 8)
                Rose(look: look, heading: kompass.heading ?? 0, qibla: q, aligned: aligned).padding(.vertical, 12)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .accessibilityLabel(S.qibla[l]).accessibilityValue("\(Int(q.rounded()))°")
                txt(SI.qiblaInfo.f(l, Int(q.rounded()), km.formatted(.number.locale(Locale(identifier: l == .ar ? "en" : l.rawValue)))), 16, look.cream).multilineTextAlignment(.center)
                if let d = diff {
                    let t = Int(d.rounded())
                    txt(aligned ? "✓  " + S.facingQibla[l] : t > 0 ? S.turnRight.f(l, t) : S.turnLeft.f(l, -t), 22, look.gold, .light).monospacedDigit().fit(0.6).padding(.top, 6)
                }
                txt(hint(l), 13, kompass.poor ? look.gold : look.p.muted).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                txt(SI.qiblaNote[l], 11, look.p.muted).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true).padding(.top, 6)
            }
            .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 20)
        }
        .onAppear { kompass.start(); UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { kompass.stop(); UIApplication.shared.isIdleTimerDisabled = prefs.keepScreenOn || Rufer.shared.busy }
        .onChange(of: aligned) { if $0 { UINotificationFeedbackGenerator().notificationOccurred(.success) } }
    }

    private func hint(_ l: Lang) -> String {
        if !Kompass.available { return S.noCompass[l] }
        return (kompass.poor ? S.calibrate : S.compassHint)[l]
    }
}

/// Kompassrose mit Zeiger zur Kaaba.
private struct Rose: View {
    let look: Look, heading: Double, qibla: Double, aligned: Bool
    var body: some View {
        Canvas { ctx, size in
            var c = ctx
            let cx = size.width / 2, cy = size.height / 2, r = min(size.width, size.height) / 2 - 24, gold = look.gold, cream = look.cream
            if aligned { c.fill(.circle(cx, cy, r + 14), with: .color(gold.alpha(40).c)) }
            let m: CGFloat = 10
            func tri(_ a: CGPoint, _ b: CGPoint, _ d: CGPoint) -> Path { Path { $0.addLines([a, b, d]); $0.closeSubpath() } }
            c.fill(tri(CGPoint(x: cx, y: cy - r - 4), CGPoint(x: cx - m, y: cy - r - m * 2.2), CGPoint(x: cx + m, y: cy - r - m * 2.2)), with: .color((aligned ? gold : look.p.muted).c))
            func rotate(_ d: Double) { c.translateBy(x: cx, y: cy); c.rotate(by: .degrees(d)); c.translateBy(x: -cx, y: -cy) }
            rotate(-heading)
            c.stroke(.circle(cx, cy, r), with: .color(cream.alpha(60).c), lineWidth: 2)
            var ticks = Path()
            for i in 0..<72 {
                let a = Double(i) * 5 * .pi / 180, len = r * (i % 18 == 0 ? 0.10 : i % 6 == 0 ? 0.06 : 0.03)
                ticks.line(cx + r * sin(a), cy - r * cos(a), cx + (r - len) * sin(a), cy - (r - len) * cos(a))
            }
            c.stroke(ticks, with: .color(cream.alpha(90).c), lineWidth: 1.2)
            let east = look.lang == .de ? "O" : "E"
            for (i, s) in ["N", east, "S", "W"].enumerated() {
                let a = Double(i) * .pi / 2, tr = r * 0.78
                c.draw(txt(s, 16, i == 0 ? gold : cream, .medium), at: CGPoint(x: cx + tr * sin(a), y: cy - tr * cos(a)))
            }
            rotate(qibla)
            let w = r * 0.07, ks = r * 0.11, ky = cy - r * 0.62 - ks * 1.4
            c.fill(tri(CGPoint(x: cx, y: cy - r * 0.62), CGPoint(x: cx - w, y: cy), CGPoint(x: cx + w, y: cy)), with: .color(gold.c))
            c.fill(.circle(cx, cy, w * 1.2), with: .color(gold.c))
            let cube = Path(CGRect(x: cx - ks, y: ky - ks, width: 2 * ks, height: 2 * ks))
            c.fill(cube, with: .color(RGB("#141414").c))
            c.fill(Path(CGRect(x: cx - ks, y: ky - ks * 0.45, width: 2 * ks, height: ks * 0.3)), with: .color(gold.c))
            c.stroke(cube, with: .color(cream.c), lineWidth: 1.2)
        }
        .environment(\.layoutDirection, .leftToRight)
    }
}
