import SwiftUI
import UserNotifications

/// Einrichtungs-Assistent: Sprache, Standort und Moscheen, Gebetsruf, Freigaben, Design. Jederzeit überspringbar.
struct Einrichtung: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    @State private var step = 0
    @State private var nearby: [MosqueCalendar.Found]?
    @State private var off = Set<String>()
    private let last = 4

    var body: some View {
        let l = look.lang
        ZStack {
            Hintergrund()
            VStack(spacing: 0) {
                ScrollViewReader { sv in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            txt(S.setupTitle[l], 28, look.cream, .light).id("top")
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 14) { ForEach(0...last, id: \.self) { i in txt("\(i + 1)  " + S.setupSteps[i][l], 13, i == step ? look.gold : look.p.muted, i == step ? .bold : .regular) } }
                            }
                            .padding(.top, 10)
                            Karte {
                                switch step {
                                case 0: sprache
                                case 1: ort
                                case 2: gebetsruf
                                case 3: freigaben
                                default: design
                                }
                            }
                            .padding(.top, 16)
                        }
                        .frame(maxWidth: 720).padding(24).frame(maxWidth: .infinity)
                    }
                    .onChange(of: step) { _ in sv.scrollTo("top", anchor: .top) }
                }
                HStack(spacing: 8) {
                    Button(action: fertig) { txt(S.skip[l], 15, look.p.muted, .medium).padding(8) }
                    Spacer(minLength: 0)
                    if step > 0 { Pille(S.back[l], size: 15) { wechsel(-1) } }
                    Pille((step < last ? S.next : S.finish)[l], filled: true, size: 15) { step < last ? wechsel(1) : fertig() }
                }
                .frame(maxWidth: 720).padding(.horizontal, 24).padding(.vertical, 12)
            }
        }
        #if DEBUG
        .onAppear { step = UserDefaults.standard.integer(forKey: "demo_step") }
        #endif
    }

    private func wechsel(_ d: Int) { Rufer.shared.preview(nil); step += d }
    private func fertig() {
        Rufer.shared.preview(nil)
        prefs.setupDone = true
        // ohne Mitteilungen kein Gebetsruf bei geschlossener App: einmal fragen (iOS zeigt das Fenster nur beim ersten Mal)
        Task { _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]); Planer.shared.replan() }
    }

    private var sprache: some View {
        VStack(spacing: 10) {
            ForEach(Lang.allCases, id: \.self) { x in
                let sel = x == prefs.lang, s = RoundedRectangle(cornerRadius: 16)
                Button { prefs.lang = x } label: {
                    txt(x.label, 18, sel ? look.p.onAccent : look.cream, .medium).frame(maxWidth: .infinity).padding(.vertical, 16)
                        .background(s.fill(sel ? look.gold.c : look.p.card.c)).overlay(s.strokeBorder(look.gold.c, lineWidth: 1)).contentShape(s)
                }
                .buttonStyle(Druck()).accessibilityAddTraits(sel ? .isSelected : [])
            }
        }
    }

    @ViewBuilder private var ort: some View {
        let l = look.lang
        Info(S.setupLocInfo[l], 15, top: 0, color: \.text)
        if prefs.hasLocation { txt("📍  " + (prefs.place.isEmpty ? String(format: "%.3f°, %.3f°", prefs.lat, prefs.lng) : prefs.place), 16, look.gold, .medium).padding(.top, 12) }
        Pille("📍  " + S.setupLocate[l], filled: true) { prefs.autoLocation = true; Task { await ortFinden() } }.padding(.top, 12)
        Schalter(S.useGps[l], prefs.autoLocation) { prefs.autoLocation = $0; if $0 { Task { await ortFinden() } } }.padding(.top, 8)
        Stadtsuche()
        if prefs.hasLocation { moscheen }
        Pille("⚙  " + S.setupMosque[l]) { Navi.shared.open(.settings(2)) }.padding(.top, 16)
    }

    @ViewBuilder private var moscheen: some View {
        let l = look.lang
        txt("🕌  " + S.nearbyMosques[l], 15, look.gold, .medium).padding(.top, 18)
        Info(S.mosqueInfo[l])
        Group {
            if let list = nearby {
                if list.isEmpty { Info(S.mosqueNoneFound[l], 13, top: 8) }
                else {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(list) { f in Haken(f: f, on: !off.contains(f.url)) { if $0 { off.remove(f.url) } else { off.insert(f.url) } } }
                        Pille("＋  " + S.mosqueAdd[l], filled: true) {
                            let chosen = list.filter { !off.contains($0.url) }
                            chosen.forEach { MosqueCalendar.addSaved(prefs, .init(name: $0.name, url: $0.url)) }
                            if let c = chosen.first { Task { await moscheeLaden(c.url, c.name) } }
                        }
                        .padding(.top, 8)
                    }
                }
            } else { Info("…", 15, top: 8) }
        }
        .task(id: String(format: "%.3f,%.3f", prefs.lat, prefs.lng)) {
            nearby = nil; off = []
            let f = await MosqueCalendar.search(word: nil, lat: prefs.lat, lng: prefs.lng, max: 4)
            if Task.isCancelled { return }
            if f == nil { Navi.shared.say(S.mosqueSearchFailed[l]) }
            nearby = f ?? []
        }
        if prefs.useMosque, let c = MosqueCalendar.load() { Info("✓  " + S.mosqueCurrent.f(l, c.name), 13, top: 10, color: \.secondary) }
    }

    @ViewBuilder private var gebetsruf: some View {
        let l = look.lang, vol = prefs.volume(P.fajr)
        Info(S.setupAdhanInfo[l], 15, top: 0, color: \.text)
        ForEach(Sounds.adhan) { b in
            Wahlzeile(title: b.title[l], note: nil, on: prefs.adhanUri == b.uri) { waehlen(b.uri) } trail: { Abspielen(uri: b.uri, volume: vol) }
        }
        Wahlzeile(title: SI.defaultSound[l], note: nil, on: prefs.adhanUri == nil) { waehlen(nil) } trail: { Abspielen(uri: Sounds.alarmTone, volume: vol) }
        txt(S.volume[l], 15, look.gold, .medium).padding(.top, 16)
        Lautstaerke(vol) { v in P.salah.forEach { prefs.setVolume($0, v) } }
        Info(SI.howInfo[l], 12, top: 12)
    }
    private func waehlen(_ uri: String?) { prefs.adhanUri = uri; P.salah.forEach { prefs.setPrayerUri($0, nil) } } // alle Gebete nutzen den Standard

    @ViewBuilder private var freigaben: some View {
        let l = look.lang
        Info(S.setupPermsInfo[l], 15, top: 0, color: \.text).padding(.bottom, 14)
        Freigaben()
        KlatschSchalter(label: S.clapSetting[l], on: prefs.clapToStop) { prefs.clapToStop = $0 }.padding(.top, 14)
        Info(SI.clapInfo[l], top: 0)
    }

    @ViewBuilder private var design: some View {
        let l = look.lang
        Info(S.setupDesignInfo[l], 15, top: 0, color: \.text)
        txt(Skin.byId(prefs.skin)?.title[l] ?? S.classicDesign[l], 18, look.gold, .bold).padding(.top, 12)
        Pille(S.chooseDesign[l], filled: true, size: 15) { Navi.shared.open(.design(decor: false)) }.padding(.top, 12)
    }
}
