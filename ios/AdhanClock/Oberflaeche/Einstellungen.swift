import SwiftUI
import UserNotifications

/// Einstellungen: 0 Übersicht, 1 Anzeige & Wanduhr, 2 Gebetszeiten, 3 Gebetsruf, 4 Adhkar, 5 Inhalte & Quellen, 6 System, 7 Ramadan.
struct Einstellungen: View {
    @Environment(\.look) private var look
    let page: Int

    var body: some View {
        let l = look.lang
        Group {
            switch page {
            case 1: Seite(title: S.pageTitles[0][l]) { AnzeigeSeite() }
            case 2: Seite(title: S.pageTitles[1][l]) { ZeitenSeite() }
            case 3: Seite(title: S.pageTitles[2][l]) { GebetsrufSeite() }
            case 4: Seite(title: S.pageTitles[3][l]) { AdhkarSeite() }
            case 5: Seite(title: S.pageTitles[4][l]) { QuellenSeite() }
            case 6: Seite(title: S.pageTitles[5][l]) { SystemSeite() }
            case 7: GeometryReader { g in Seite(title: S.pageTitles[6][l], maxWidth: 1300) { RamadanSeite(columns: g.size.width >= 1000 ? 3 : 1) } }
            default: Seite(title: S.settings[l]) { uebersicht }
            }
        }
        .onDisappear { Rufer.shared.preview(nil) }
    }

    private var uebersicht: some View {
        let l = look.lang
        let tiles = [(1, "circle.lefthalf.filled", S.pageDisplay), (2, "clock", S.pageTimes), (3, "bell", S.pageAdhan), (4, "sparkles", S.pageAdhkar),
                     (7, "moon.stars", S.pageRamadan), (5, "books.vertical", S.pageContent), (6, "gearshape", S.pageSystem)]
        return ForEach(tiles, id: \.0) { p, icon, title in
            Button { Navi.shared.open(.settings(p)) } label: {
                Karte(pad: 16) {
                    HStack(spacing: 14) {
                        Image(systemName: icon).font(.system(size: 21)).foregroundColor(look.gold.c).frame(width: 34)
                        VStack(alignment: .leading, spacing: 2) {
                            txt(title[l], 17, look.cream, .medium)
                            txt(SI.pageHint(p)[l], 12, look.p.muted).multilineTextAlignment(.leading)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.forward").foregroundColor(look.gold.c)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(Druck()).padding(.top, 10)
        }
    }
}

/// Umplanen nach einer Änderung, die Zeiten oder Töne betrifft.
@MainActor private func planen() { Planer.shared.replan() }

/// Auswahlliste untereinander mit Punkt.
struct Punkte: View {
    @Environment(\.look) private var look
    let options: [String], selected: Int, onSelect: (Int) -> Void
    init(_ o: [String], _ s: Int, _ f: @escaping (Int) -> Void) { options = o; selected = s; onSelect = f }
    var body: some View {
        ForEach(options.indices, id: \.self) { i in
            Button { if i != selected { onSelect(i) } } label: {
                HStack(spacing: 12) {
                    Image(systemName: i == selected ? "largecircle.fill.circle" : "circle").foregroundColor(i == selected ? look.gold.c : look.p.faint.c)
                    txt(options[i], 15, look.cream).multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 8).contentShape(Rectangle())
            }
            .buttonStyle(Druck()).accessibilityAddTraits(i == selected ? .isSelected : [])
        }
    }
}

/// Zeile mit Rahmen; die aktive ist golden.
struct Wahlzeile<Trail: View>: View {
    @Environment(\.look) private var look
    let title: String, note: String?, on: Bool, action: () -> Void
    @ViewBuilder let trail: () -> Trail
    var body: some View {
        let s = RoundedRectangle(cornerRadius: 14)
        HStack(spacing: 8) {
            Button(action: action) {
                VStack(alignment: .leading, spacing: 2) {
                    txt(title, 15, on ? look.gold : look.cream)
                    if let note { txt(note, 12, look.p.muted) }
                }
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 28, alignment: .leading).contentShape(Rectangle())
            }
            .buttonStyle(Druck()).accessibilityAddTraits(on ? .isSelected : [])
            trail()
        }
        .padding(.horizontal, 14).padding(.vertical, 9)
        .background(s.fill(on ? look.p.accentSoft.c : .clear)).overlay(s.strokeBorder(on ? look.gold.c : look.p.cardStroke.c, lineWidth: 1))
        .padding(.top, 8)
    }
}
extension Wahlzeile where Trail == EmptyView {
    init(title: String, note: String? = nil, on: Bool, action: @escaping () -> Void) { self.init(title: title, note: note, on: on, action: action) { EmptyView() } }
}

/// Kleiner runder Knopf mit Symbol.
struct Symbol: View {
    @Environment(\.look) private var look
    let name: String, label: String, action: () -> Void
    init(_ name: String, _ label: String, _ action: @escaping () -> Void) { self.name = name; self.label = label; self.action = action }
    var body: some View {
        Button(action: action) {
            Image(systemName: name).font(.system(size: 15, weight: .medium)).foregroundColor(look.gold.c).frame(width: 38, height: 38)
                .overlay(Circle().strokeBorder(look.p.cardStroke.c, lineWidth: 1)).contentShape(Circle())
        }
        .buttonStyle(Druck()).accessibilityLabel(label)
    }
}

/// Eingabefeld mit Knopf daneben.
private struct EingabeZeile: View {
    let hint: String, button: String
    var url = false
    let action: (String) -> Void
    @State private var s = ""
    private func go() {
        let t = s.trimmingCharacters(in: .whitespacesAndNewlines)
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        if !t.isEmpty { action(t) }
    }
    var body: some View {
        HStack(spacing: 8) { Eingabe(hint: hint, text: $s, url: url, submit: go); Pille(button, action: go) }
    }
}

// MARK: 1 Anzeige & Wanduhr

private struct AnzeigeSeite: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    private func name(_ id: String) -> String { Skin.byId(id)?.title[look.lang] ?? S.classicDesign[look.lang] }
    var body: some View {
        let l = look.lang
        Ueberschrift(S.language[l])
        Karte {
            Auswahl(Lang.allCases.map(\.label), Lang.allCases.firstIndex(of: l)!) { prefs.lang = Lang.allCases[$0]; planen() }
            if l != .ar { Schalter(S.showArabic[l], prefs.showArabic) { prefs.showArabic = $0 }.padding(.top, 8) }
            Schalter(S.showTranslit[l], prefs.showTranslit) { prefs.showTranslit = $0 }
            Schalter(S.keepScreenOn[l], prefs.keepScreenOn) { prefs.keepScreenOn = $0 }
            Beschriftung(S.hadithSize[l])
            Auswahl(S.hadithSizes.map { $0[l] }, prefs.hadithSize) { prefs.hadithSize = $0 }
            Beschriftung(S.buttonsMode[l])
            Auswahl(S.buttonsModes.map { $0[l] }, prefs.buttonsMode) { prefs.buttonsMode = $0 }
            Info(S.buttonsInfo[l], top: 6)
        }
        Ueberschrift(S.design[l])
        Karte {
            txt(S.currentDesign[l], 13, look.p.muted, .medium)
            txt(prefs.dayNightOn ? "☀ " + name(prefs.daySkin) + "\n☾ " + name(prefs.nightSkin) : name(prefs.skin), 17, look.cream, .bold).padding(.top, 2)
            Pille(S.chooseDesign[l], filled: true, size: 15) { Navi.shared.open(.design(decor: false)) }.padding(.top, 12)
        }
        Ueberschrift(S.nightSection[l])
        Karte {
            Info(SI.nightInfo[l], 13, top: 0)
            Auswahl(S.nightModes.prefix(2).map { $0[l] }, prefs.nightMode) { prefs.nightMode = $0 }.padding(.top, 12)
            if prefs.nightMode == 1 {
                Schritte(S.nightFrom[l], prefs.nightFrom, 0...23) { prefs.nightFrom = $0 }.padding(.top, 8)
                Schritte(S.nightTo[l], prefs.nightTo, 0...23) { prefs.nightTo = $0 }
                Beschriftung(S.nightLevel[l])
                Auswahl(S.nightLevels.map { $0[l] }, prefs.nightLevel) { prefs.nightLevel = $0 }
            }
        }
    }
}

// MARK: 2 Gebetszeiten

/// Kalender laden und als Quelle übernehmen.
@MainActor func moscheeLaden(_ url: String, _ name: String?) async {
    let p = Prefs.shared, l = p.lang
    Navi.shared.say(S.downloading[l])
    if let n = await MosqueCalendar.fetch(url, name: name) {
        p.useMosque = true
        Navi.shared.say(S.mosqueLoaded.f(l, n))
    } else { Navi.shared.say(S.mosqueFailed[l]) }
    planen()
}

/// Standort neu ermitteln, mit Rückmeldung.
@MainActor func ortFinden() async {
    let p = Prefs.shared, l = p.lang
    Navi.shared.say(S.locating[l])
    let ok = await Pflege.followLocation(force: true)
    Navi.shared.say(ok ? S.locationSet.f(l, p.place.isEmpty ? String(format: "%.3f, %.3f", p.lat, p.lng) : p.place) : S.locationFailed[l])
}

/// Stadtsuche mit Trefferliste (auch in der Einrichtung).
struct Stadtsuche: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    @State private var places: [Standort.Place] = []
    @State private var info = ""
    var body: some View {
        let l = look.lang
        Beschriftung(S.searchCity[l])
        EingabeZeile(hint: S.cityHint[l], button: SI.search[l]) { q in
            places = []; info = "…"
            Task { places = await Standort.search(q); info = places.isEmpty ? S.locationFailed[l] : "" }
        }
        if !info.isEmpty { Info(info, 14, top: 8) }
        ForEach(places) { p in
            Wahlzeile(title: p.name, on: false) {
                prefs.lat = p.lat; prefs.lng = p.lng; prefs.place = p.name; prefs.autoLocation = false
                places = []
                planen()
                Navi.shared.say(S.locationSet.f(l, p.name))
            }
        }
    }
}

private struct ZeitenSeite: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    @State private var found: Treffer?
    struct Treffer: Identifiable { let id = UUID(); let list: [MosqueCalendar.Found] }

    var body: some View {
        let l = look.lang
        Ueberschrift(S.location[l])
        Karte {
            txt(prefs.place.isEmpty ? "—" : prefs.place, 17, look.cream)
            Info(String(format: "%.4f°, %.4f°", prefs.lat, prefs.lng), 13, top: 2)
            Schalter(S.useGps[l], prefs.autoLocation) { prefs.autoLocation = $0; if $0 { Task { await ortFinden() } } }.padding(.top, 8)
            Stadtsuche()
            Beschriftung(S.manualCoords[l])
            EingabeZeile(hint: "52.52, 13.405", button: S.save[l]) { s in
                let n = s.split(whereSeparator: { ",; ".contains($0) }).compactMap { Double($0) }
                guard n.count >= 2, abs(n[0]) <= 90, abs(n[1]) <= 180 else { Navi.shared.say(S.locationFailed[l]); return }
                prefs.lat = n[0]; prefs.lng = n[1]; prefs.place = ""; prefs.autoLocation = false
                planen()
                Task { if let name = await Standort.name(n[0], n[1]) { prefs.place = name }; Navi.shared.say(S.locationSet.f(l, prefs.place.isEmpty ? s : prefs.place)) }
            }
        }
        Ueberschrift(S.timeSource[l])
        Karte {
            Auswahl([S.srcCalc[l], S.srcMosque[l]], prefs.useMosque ? 1 : 0) { prefs.useMosque = $0 == 1; planen() }
            if prefs.useMosque { moschee }
        }
        .sheet(item: $found) { MoscheeWahl(list: $0.list) }

        Ueberschrift(S.method[l])
        Karte {
            Punkte(Method.all.map(\.label), Method.all.firstIndex { $0.id == prefs.method.id } ?? 0) { prefs.method = Method.all[$0]; planen() }
            Beschriftung(S.asrMadhhab[l])
            Punkte([S.asrStandard[l], S.asrHanafi[l]], prefs.hanafiAsr ? 1 : 0) { prefs.hanafiAsr = $0 == 1; planen() }
            Beschriftung(S.highLat[l])
            Punkte(S.highLatNames.map { $0[l] }, HighLatRule.allCases.firstIndex(of: prefs.highLat)!) { prefs.highLat = HighLatRule.allCases[$0]; planen() }
            Beschriftung(S.offsets[l])
            ForEach(P.all, id: \.self) { i in Schritte(S.prayerNames[i][l], prefs.offset(i), -30...30) { prefs.setOffset(i, $0); planen() } }
            Schritte(S.hijriOffset[l], prefs.hijriOffset, -2...2) { prefs.hijriOffset = $0 }.padding(.top, 12)
        }
    }

    @ViewBuilder private var moschee: some View {
        let l = look.lang, cal = MosqueCalendar.load(), mine = MosqueCalendar.saved(prefs)
        Info(S.mosqueInfo[l], 13, top: 10)
        if let cal {
            txt(S.mosqueCurrent.f(l, cal.name), 15, look.gold, .medium).padding(.top, 10)
            Info(S.mosqueUpdated.f(l, cal.fetchedAt.formatted(date: .numeric, time: .omitted)), top: 2)
            Button { laden(cal.url, cal.name) } label: { txt("↻ " + S.refresh[l], 13, look.p.secondary).padding(.vertical, 8) }
        } else { txt(S.mosqueNone[l], 15, look.gold, .medium).padding(.top, 10) }

        if !mine.isEmpty { Beschriftung(S.myMosques[l]) }
        ForEach(mine) { m in
            Wahlzeile(title: m.name, note: nil, on: cal?.url == m.url) { laden(m.url, m.name) } trail: {
                Symbol("xmark", S.delete[l]) { MosqueCalendar.removeSaved(prefs, m.url) }
            }
        }
        Pille("📍  " + S.nearbyMosques[l], filled: true) {
            if prefs.hasLocation { suchen(nil, 8) } else { Navi.shared.say(S.mosqueNeedLocation[l]) }
        }
        .padding(.top, 14)
        Beschriftung(S.mosqueSearchWord[l])
        EingabeZeile(hint: S.cityHint[l], button: SI.search[l]) { suchen($0, 10) }
        Beschriftung(S.suggestions[l])
        ForEach(MosqueCalendar.presets) { m in
            Wahlzeile(title: m.name, note: m.name.contains("Haymana") ? MosqueCalendar.haymanaNote[l] : nil, on: cal?.name == m.name) { laden(m.url, m.name) }
        }
        Beschriftung(S.mosqueOther[l])
        Info(S.mosqueLinkHint[l], top: 0)
        EingabeZeile(hint: "https://mawaqit.net/…", button: S.ok[l], url: true) { s in
            let u = s.range(of: "https://\\S+", options: .regularExpression).map { String(s[$0]) } ?? s
            if MosqueCalendar.isMawaqit(u) { laden(u, nil) } else { Navi.shared.say(S.mosqueOnlyMawaqit[l]) }
        }
        .padding(.top, 8)
        txt(S.calcHiddenNote[l], 12, look.p.faint).italic().fixedSize(horizontal: false, vertical: true).padding(.top, 12)
    }

    private func laden(_ url: String, _ name: String?) { Task { await moscheeLaden(url, name) } }
    private func suchen(_ word: String?, _ max: Int) {
        let l = look.lang, has = prefs.hasLocation
        Navi.shared.say(S.downloading[l])
        Task {
            guard let f = await MosqueCalendar.search(word: word, lat: has ? prefs.lat : nil, lng: has ? prefs.lng : nil, max: max) else { Navi.shared.say(S.mosqueSearchFailed[l]); return }
            if f.isEmpty { Navi.shared.say(S.mosqueNoneFound[l]) } else { found = Treffer(list: f) }
        }
    }
}

func moscheeText(_ f: MosqueCalendar.Found) -> (String, String?) {
    let km = f.km.map { String(format: "%.1f km", $0) }
    return (f.name, [f.place, km ?? ""].filter { !$0.isEmpty }.joined(separator: "  ·  "))
}

private struct MoscheeWahl: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    @Environment(\.dismiss) private var dismiss
    let list: [MosqueCalendar.Found]
    @State private var off = Set<String>()
    var body: some View {
        let l = look.lang
        Fenster(title: S.mosquePickTitle[l]) {
            ForEach(list) { f in Haken(f: f, on: !off.contains(f.url)) { if $0 { off.remove(f.url) } else { off.insert(f.url) } } }
            Pille("＋  " + S.mosqueAdd[l], filled: true, size: 15) {
                let chosen = list.filter { !off.contains($0.url) }
                chosen.forEach { MosqueCalendar.addSaved(prefs, .init(name: $0.name, url: $0.url)) }
                dismiss()
                // noch kein Kalender aktiv: den nächstgelegenen gleich übernehmen
                if let c = chosen.first, MosqueCalendar.load() == nil { Task { await moscheeLaden(c.url, c.name) } }
            }
            .padding(.top, 16)
        }
    }
}

/// Moschee mit Häkchen.
struct Haken: View {
    @Environment(\.look) private var look
    let f: MosqueCalendar.Found, on: Bool, change: (Bool) -> Void
    var body: some View {
        let t = moscheeText(f)
        Button { change(!on) } label: {
            HStack(spacing: 12) {
                Image(systemName: on ? "checkmark.square.fill" : "square").font(.system(size: 20)).foregroundColor(on ? look.gold.c : look.p.faint.c)
                VStack(alignment: .leading, spacing: 2) { txt(t.0, 15, look.cream); if let n = t.1, !n.isEmpty { txt(n, 12, look.p.muted) } }.multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 8).contentShape(Rectangle())
        }
        .buttonStyle(Druck()).accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// Rahmen für aufklappende Fenster.
struct Fenster<C: View>: View {
    @Environment(\.look) private var look
    @Environment(\.dismiss) private var dismiss
    let title: String
    @ViewBuilder let content: () -> C
    var body: some View {
        ZStack {
            look.p.bgTop.c.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .top) {
                        txt(title, 20, look.cream, .light).fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        Symbol("xmark", S.cancel[look.lang]) { dismiss() }
                    }
                    .padding(.bottom, 8)
                    content()
                }
                .padding(20).frame(maxWidth: 640).frame(maxWidth: .infinity)
            }
        }
        .environment(\.layoutDirection, look.rtl ? .rightToLeft : .leftToRight)
        .preferredColorScheme(look.light ? .light : .dark)
    }
}

// MARK: 3 Gebetsruf

private struct GebetsrufSeite: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    @State private var recording = false
    @State private var delete: Recordings.Rec?
    var body: some View {
        let l = look.lang, recs = Recordings.list(prefs)
        Ueberschrift(S.adhanSection[l])
        Karte {
            Info(SI.audioHint[l] + " " + S.linkHint[l], top: 0)
            Schalter(S.adhanRandom[l], prefs.adhanRandom) { prefs.adhanRandom = $0; planen() }.padding(.top, 8)
            Info(S.adhanRandomInfo[l], top: 0)
            if !prefs.adhanRandom {
                txt(S.defaultForAll[l], 15, look.gold, .medium).padding(.top, 12)
                TonZeile(slot: .adhan).padding(.top, 4)
            }
            Info(SI.volumeInfo[l], top: 10)
        }
        ForEach(P.salah, id: \.self) { i in
            Karte {
                Schalter(S.prayerNames[i][l] + (prefs.showArabic ? "   " + S.prayerArabic[i] : ""), prefs.adhanEnabled(i)) { prefs.setAdhanEnabled(i, $0); planen() }
                if prefs.adhanEnabled(i) {
                    if !prefs.adhanRandom { TonZeile(slot: .prayer(i)).padding(.top, 2) }
                    Lautstaerke(prefs.volume(i)) { prefs.setVolume(i, $0); planen() }
                }
            }
            .padding(.top, 10)
        }
        Karte {
            Schritte(S.reminderBefore[l], prefs.reminderMinutes, 0...60, 5) { prefs.reminderMinutes = $0; planen() }
            KlatschSchalter(label: S.clapSetting[l], on: prefs.clapToStop) { prefs.clapToStop = $0 }.padding(.top, 8)
            Info(SI.clapInfo[l], top: 0)
        }
        .padding(.top, 10)

        Ueberschrift(SI.howTitle[l])
        Karte {
            Info(SI.howInfo[l], 13, top: 0, color: \.text)
            Schalter(SI.asAlarm[l], prefs.adhanAsAlarm && Wecker.available) { on in
                Task {
                    if on && Wecker.status == .unknown { await Wecker.ask() }
                    prefs.adhanAsAlarm = on && Wecker.ready
                    if on && !Wecker.ready { Navi.shared.say(SI.alarmTitle[l] + ": " + S.allow[l]) }
                    planen()
                }
            }
            .disabled(!Wecker.available).padding(.top, 10)
            Info(Wecker.available ? SI.asAlarmInfo[l] : SI.asAlarmOld[l], top: 0)
        }

        Ueberschrift(S.recordings[l])
        Karte {
            Info(S.recordingsInfo[l], 13, top: 0)
            if recs.isEmpty { Info(S.noRecordings[l], 14, top: 10, color: \.text) }
            ForEach(recs) { r in
                HStack(spacing: 6) {
                    txt("🎙  " + r.name, 15, look.cream).lineLimit(2)
                    Spacer(minLength: 4)
                    Abspielen(uri: r.uri, volume: 80)
                    Symbol("trash", S.delete[l]) { delete = r }
                }
                .padding(.top, 8)
            }
            Pille("●  " + S.newRecording[l], filled: true) { Rufer.shared.preview(nil); recording = true }.padding(.top, 14)
        }
        .sheet(isPresented: $recording) { Aufnahme { _ in } }
        .alert(S.deleteRecording[l], isPresented: Binding(get: { delete != nil }, set: { if !$0 { delete = nil } }), presenting: delete) { r in
            Button(S.cancel[l], role: .cancel) {}
            Button(S.delete[l], role: .destructive) { Rufer.shared.preview(nil); Recordings.delete(prefs, r); planen() }
        } message: { Text($0.name) }
    }
}

/// Schalter für „3× Klatschen“, der bei Bedarf nach dem Mikrofon fragt.
struct KlatschSchalter: View {
    @Environment(\.look) private var look
    let label: String, on: Bool, change: (Bool) -> Void
    var body: some View {
        Schalter(label, on) { v in
            if !v { change(false); return }
            Task {
                let ok = await Klatschen.ask()
                change(ok)
                if !ok { Navi.shared.say(S.permMic[look.lang] + ": " + S.allow[look.lang] + " – " + S.permissions[look.lang]) }
            }
        }
    }
}

// MARK: 4 Adhkar

private struct AdhkarSeite: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    var body: some View {
        let l = look.lang, m = prefs.adhkarMode, random = m == 1 && prefs.adhkarRandom
        Ueberschrift(S.adhkarAudioSection[l])
        Karte {
            Info(SI.adhkarInfo[l], top: 0)
            Auswahl(S.adhkarModes.map { $0[l] }, m) { prefs.adhkarMode = $0 }.padding(.top, 10)
            Info(S.adhkarModeInfo[m][l], top: 6, color: \.secondary)
            if m == 1 {
                Schalter(S.adhkarRandom[l], prefs.adhkarRandom) { prefs.adhkarRandom = $0 }.padding(.top, 8)
                Info(S.adhkarRandomInfo[l], top: 0)
            }
            if m != 0 {
                ForEach(0..<2, id: \.self) { k in
                    txt((k == 0 ? S.adhkarMorning : S.adhkarEvening)[l], 15, look.gold, .medium).padding(.top, 14)
                    if !random { TonZeile(slot: .adhkar(k)).padding(.top, 4) }
                    Lautstaerke(prefs.adhkarVolume(k)) { prefs.setAdhkarVolume(k, $0) }
                }
            }
            if m == 1 {
                Schalter(S.adhkarAfterStop[l], prefs.adhkarAfterStop) { prefs.adhkarAfterStop = $0 }.padding(.top, 8)
                Info(S.adhkarAfterStopInfo[l], top: 0)
            }
        }
    }
}

// MARK: 5 Inhalte & Quellen

private struct QuellenSeite: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    @State private var adding = false
    @State private var delete: Ziel?
    struct Ziel { let name: String, run: () -> Void }

    private func count(_ s: Src) -> Int {
        let adhkar = Set((Content.atAdhan + P.salah.flatMap { Content.afterSalah[$0] ?? [] }).map { $0.arabic + "\u{1}" + $0.source }).map { String($0.split(separator: "\u{1}").last ?? "") }
        return ((Content.quran + Content.hadith + RamadanContent.items).map(\.source) + adhkar).filter { Src.parse($0).contains { $0.id == s.id } }.count
    }

    var body: some View {
        let l = look.lang, deleted = Src.all.filter(prefs.sourceDeleted).count
        Ueberschrift(S.sources[l])
        Karte {
            Info(S.sourcesInfo[l], 13, top: 0)
            ForEach(Src.all.filter { !prefs.sourceDeleted($0) }, id: \.id) { s in
                zeile(s.title[l], s.info[l] + " · " + S.itemsCount.f(l, count(s)), prefs.sourceEnabled(s), { prefs.setSourceEnabled(s, $0) }, { prefs.setSourceDeleted(s, true) })
            }
            ForEach(CustomSources.list(prefs)) { c in
                zeile("🔗 " + c.name, S.ownSource[l] + " · " + S.itemsCount.f(l, c.count), c.enabled, { CustomSources.setEnabled(prefs, c.id, $0) }, { CustomSources.delete(prefs, c.id) })
                txt(c.url, 11, look.p.faint).lineLimit(1).truncationMode(.middle)
                Button {
                    Navi.shared.say(S.downloading[l])
                    Task { let n = await CustomSources.refresh(prefs, c.id); Navi.shared.say(n > 0 ? S.sourceLoaded.f(l, n) : S.sourceFailed[l]) }
                } label: { txt("↻ " + S.refresh[l], 13, look.p.secondary).padding(.vertical, 8) }
            }
            Pille("＋  " + S.addSource[l], filled: true) { adding = true }.padding(.top, 14)
            if deleted > 0 { Pille("↺  " + S.restoreSources[l] + " (\(deleted))") { Src.all.forEach { prefs.setSourceDeleted($0, false) } }.padding(.top, 8) }
        }
        .sheet(isPresented: $adding) { NeueQuelle() }
        .alert(S.deleteSource[l], isPresented: Binding(get: { delete != nil }, set: { if !$0 { delete = nil } }), presenting: delete) { z in
            Button(S.cancel[l], role: .cancel) {}
            Button(S.delete[l], role: .destructive, action: z.run)
        } message: { Text($0.name + "\n\n" + S.deleteSourceInfo[l]) }
    }

    private func zeile(_ title: String, _ info: String, _ on: Bool, _ set: @escaping (Bool) -> Void, _ del: @escaping () -> Void) -> some View {
        HStack(spacing: 10) {
            Toggle(isOn: Binding(get: { on }, set: set)) {
                VStack(alignment: .leading, spacing: 2) { txt(title, 15, look.cream); txt(info, 12, look.p.muted) }.fixedSize(horizontal: false, vertical: true)
            }
            .tint(look.gold.c)
            Symbol("trash", S.delete[look.lang]) { delete = Ziel(name: title, run: del) }
        }
        .padding(.top, 12)
    }
}

private struct NeueQuelle: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var url = ""
    var body: some View {
        let l = look.lang
        Fenster(title: S.addSource[l]) {
            Info(S.sourceUrlHint[l], 13, top: 0)
            Eingabe(hint: S.sourceName[l], text: $name).padding(.top, 12)
            Eingabe(hint: "https://…", text: $url, url: true).padding(.top, 8)
            Pille(S.ok[l], filled: true, size: 15) {
                let u = url.trimmingCharacters(in: .whitespacesAndNewlines)
                dismiss()
                guard u.lowercased().hasPrefix("https://") else { Navi.shared.say(S.httpsOnly[l]); return }
                Navi.shared.say(S.downloading[l])
                Task {
                    let n = await CustomSources.add(prefs, name: name.trimmingCharacters(in: .whitespaces), url: u)
                    Navi.shared.say(n > 0 ? S.sourceLoaded.f(l, n) : S.sourceFailed[l])
                }
            }
            .padding(.top, 16)
        }
    }
}

// MARK: 6 System

/// Liste aller Freigaben mit Status und Knopf (Einstellungen und Einrichtung).
struct Freigaben: View {
    @Environment(\.look) private var look
    @Environment(\.scenePhase) private var phase
    @State private var notif: UNAuthorizationStatus = .notDetermined
    @State private var version = 0

    private struct Punkt: Identifiable { let id: Int, title: T, info: T, ok: Bool, denied: Bool, ask: () async -> Void }
    private var list: [Punkt] {
        let st = Standort.shared
        var a = [Punkt(id: 0, title: S.permNotif, info: SI.notifInfo, ok: notif == .authorized || notif == .provisional, denied: notif == .denied) {
            _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
        }]
        if Wecker.available { a.append(Punkt(id: 1, title: SI.alarmTitle, info: SI.alarmInfo, ok: Wecker.ready, denied: Wecker.status == .denied) { await Wecker.ask() }) }
        a.append(Punkt(id: 2, title: S.permLocation, info: S.permLocationInfo, ok: st.allowed, denied: st.denied) { _ = await Pflege.followLocation(force: !Prefs.shared.hasLocation) ; if !st.allowed { _ = await st.locate() } })
        a.append(Punkt(id: 3, title: S.permMic, info: S.permMicInfo, ok: Klatschen.allowed, denied: Klatschen.denied) { _ = await Klatschen.ask() })
        return a
    }

    var body: some View {
        let l = look.lang
        VStack(alignment: .leading, spacing: 14) {
            ForEach(list) { p in
                VStack(alignment: .leading, spacing: 2) {
                    txt((p.ok ? "✓  " : "•  ") + p.title[l], 15, p.ok ? look.p.secondary : look.cream, .medium)
                    txt(p.info[l], 12, look.p.muted).fixedSize(horizontal: false, vertical: true)
                    if !p.ok {
                        Pille(S.allow[l], filled: true) {
                            if p.denied { if let u = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(u) } } // iOS fragt nur einmal
                            else { Task { await p.ask(); await reload(); Planer.shared.replan() } }
                        }
                        .padding(.top, 6)
                    }
                }
            }
        }
        .id(version)
        .task { await reload() }
        .onChange(of: phase) { if $0 == .active { Task { await reload() } } }
    }
    private func reload() async { notif = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus; version += 1 }
}

private struct SystemSeite: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    var body: some View {
        let l = look.lang
        Ueberschrift(S.permissions[l])
        Karte { Freigaben() }
        Ueberschrift(SI.wallTitle[l])
        Karte { Info(SI.wallInfo[l], 13, top: 0, color: \.text) }
        Ueberschrift(SI.privacy[l])
        Karte {
            Info(SI.privacyInfo[l], 13, top: 0, color: \.text)
            Pille(SI.privacyLink[l]) { UIApplication.shared.open(datenschutzLink) }.padding(.top, 12)
        }
        Ueberschrift(S.diagnosis[l])
        Karte {
            if let t = letzter { Info(t, 13, top: 0).padding(.bottom, 12) }
            Pille("✦  " + S.setupAgain[l]) { prefs.setupDone = false; Navi.shared.path = [] }
        }
        VStack(spacing: 8) {
            if let n = Planer.shared.termine.first(where: { $0.art == .adhan }) {
                txt(S.nextAdhan.f(l, S.prayerNames[n.prayer][l] + " · " + n.time.formatted(.dateTime.weekday(.abbreviated).hour(.twoDigits(amPM: .omitted)).minute(.twoDigits).locale(Locale(identifier: l.rawValue)))), 13, look.p.muted)
            }
            txt("Adhan-Clock-oeka · " + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""), 11, look.p.faint)
        }
        .multilineTextAlignment(.center).frame(maxWidth: .infinity).padding(.top, 20)
    }

    private var letzter: String? {
        let p = prefs.lastAdhanEnd.split(separator: "|").map(String.init), l = look.lang
        guard p.count == 3, let sec = Int(p[1]), let ms = Double(p[2]) else { return nil }
        let when = Date(timeIntervalSince1970: ms / 1000).formatted(date: .numeric, time: .shortened)
        return S.lastAdhan.f(l, sec, S.endReasons[p[0]]?[l] ?? p[0], when)
    }
}

// MARK: 7 Ramadan

private struct RamadanSeite: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    let columns: Int

    var body: some View {
        if prefs.ramadanMode == Ramadan.off { modus.frame(maxWidth: 820) }
        else if columns == 1 { VStack(alignment: .leading, spacing: 0) { modus; anzeige; sahur; iftar; tarawih; zehn; impulse; schmuck; eid } }
        else {
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 0) { modus; anzeige; iftar }.frame(maxWidth: .infinity)
                VStack(alignment: .leading, spacing: 0) { sahur; tarawih }.frame(maxWidth: .infinity)
                VStack(alignment: .leading, spacing: 0) { zehn; impulse; schmuck; eid }.frame(maxWidth: .infinity)
            }
        }
    }

    private func block<C: View>(_ title: T, @ViewBuilder _ c: @escaping () -> C) -> some View {
        VStack(alignment: .leading, spacing: 0) { Ueberschrift(title[look.lang]); Karte(content: c) }
    }

    private var modus: some View {
        let l = look.lang, today = Day(Date(), .current), running = Ramadan.day(prefs, today)
        let state = prefs.ramadanMode == Ramadan.off ? S.ramadanOffInfo[l] : prefs.ramadanMode == Ramadan.on ? S.ramadanOnInfo[l]
            : running.map { S.ramadanRunning.f(l, $0.day, $0.length) } ?? S.ramadanStarts.f(l, Ramadan.nextStart(prefs, today).map { DateText.gregorian($0, l) } ?? "–")
        return block(S.ramadanSection) {
            Auswahl(S.ramadanModes.map { $0[l] }, prefs.ramadanMode) { prefs.ramadanMode = $0; planen() }
            Info(state, 13, top: 10, color: \.secondary)
            if prefs.ramadanMode != Ramadan.off {
                let y = Ramadan.shiftYear(prefs, today)
                Schritte(S.ramadanShift[l], prefs.ramadanShift(y), -2...2) { prefs.setRamadanShift(y, $0); planen() }.padding(.top, 8)
                Info(S.ramadanShiftInfo[l], top: 0)
            }
        }
    }
    private var anzeige: some View {
        let l = look.lang
        return block(S.ramadanDisplay) {
            Schalter(S.ramadanHeader[l], prefs.ramadanHeader) { prefs.ramadanHeader = $0 }
            Beschriftung(S.ramadanCountdown[l])
            Auswahl(S.ramadanCountdowns.map { $0[l] }, prefs.ramadanCountdown) { prefs.ramadanCountdown = $0 }
            Info(S.ramadanCountdownInfo[l], top: 6)
            Schalter(S.ramadanRest[l], prefs.ramadanRest) { prefs.ramadanRest = $0 }.padding(.top, 6)
            Schritte(S.imsakBefore[l], prefs.imsakMinutes, 0...30) { prefs.imsakMinutes = $0; planen() }
            Info(S.imsakInfo[l], top: 0)
        }
    }
    private var sahur: some View {
        let l = look.lang
        return block(S.sahurAlarm) {
            Schalter(S.sahurAlarm[l], prefs.sahurOn) { prefs.sahurOn = $0; planen() }
            if prefs.sahurOn {
                Schritte(S.sahurBefore[l], prefs.sahurMinutes, 10...180, 5) { prefs.sahurMinutes = $0; planen() }
                if let n = Ramadan.nextSahur(prefs, Date()) { Info(S.nextAlarmAt.f(l, DateText.gregorian(Day(n, .current), l) + " · " + hhmm(n)), top: 2) }
                Beschriftung(S.tone[l])
                TonZeile(slot: .sahur)
                Lautstaerke(prefs.sahurVolume) { prefs.sahurVolume = $0; planen() }
                Schalter(S.gradual[l], prefs.sahurGradual) { prefs.sahurGradual = $0 }
                Schritte(S.snoozeMin[l], prefs.sahurSnooze, 5...30, 5) { prefs.sahurSnooze = $0; planen() }
                KlatschSchalter(label: S.clapStops[l], on: prefs.sahurClap) { prefs.sahurClap = $0 }
                Info(SI.sahurInfo[l])
                Pille("▶  " + S.testAlarm[l]) { Rufer.shared.ringSahur(imsak: Date().addingTimeInterval(Double(prefs.sahurMinutes * 60))) }.padding(.top, 12)
            }
        }
    }
    private var iftar: some View {
        let l = look.lang
        return block(S.iftar) {
            Schalter(S.iftarScreen[l], prefs.iftarOn) { prefs.iftarOn = $0; planen() }
            if prefs.iftarOn {
                Beschriftung(S.dua[l])
                Auswahl(S.iftarDuaNames.map { $0[l] }, prefs.iftarDua) { prefs.iftarDua = $0 }
                Schritte(S.staysVisible[l], prefs.iftarMinutes, 5...60, 5) { prefs.iftarMinutes = $0 }.padding(.top, 6)
                Info(S.iftarAdhanInfo[l], top: 0)
                Pille(S.iftarPreview[l]) { Rufer.shared.showIftar() }.padding(.top, 12)
            }
        }
    }
    private var tarawih: some View {
        let l = look.lang
        return block(S.tarawih) {
            Schalter(S.tarawihHint[l], prefs.tarawihOn) { prefs.tarawihOn = $0; planen() }
            if prefs.tarawihOn {
                Schritte(S.tarawihAfter[l], prefs.tarawihMinutes, 0...90, 5) { prefs.tarawihMinutes = $0; planen() }
                Schalter(S.tarawihSound[l], prefs.tarawihSound) { prefs.tarawihSound = $0; planen() }
                if prefs.tarawihSound {
                    Lautstaerke(prefs.tarawihVolume) { prefs.tarawihVolume = $0; planen() }
                    Pille("▶  " + S.test[l]) { Rufer.shared.chime() }.padding(.top, 8)
                }
            }
        }
    }
    private var zehn: some View {
        let l = look.lang
        return block(S.lastTen) {
            Schalter(S.lastTenHint[l], prefs.lastTenOn) { prefs.lastTenOn = $0 }
            if prefs.lastTenOn { Auswahl(S.lastTenModes.map { $0[l] }, prefs.lastTenAll ? 1 : 0) { prefs.lastTenAll = $0 == 1 }.padding(.top, 6) }
        }
    }
    private var impulse: some View {
        let l = look.lang
        return block(S.dailyImpulses) {
            Schalter(S.ramadanImpulses[l], prefs.ramadanImpulses) { prefs.ramadanImpulses = $0 }
            if prefs.ramadanImpulses { Auswahl(S.impulseModes.map { $0[l] }, prefs.impulsesMixed ? 1 : 0) { prefs.impulsesMixed = $0 == 1 }.padding(.top, 6) }
        }
    }
    private var schmuck: some View {
        let l = look.lang
        return block(S.decorTitle) {
            Button { Navi.shared.open(.design(decor: true)) } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 2) { txt(S.decorModesLong[prefs.decorMode][l], 15, look.cream); txt(S.designPage[l], 12, look.p.muted) }.multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: "chevron.forward").foregroundColor(look.gold.c)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(Druck())
        }
    }
    private var eid: some View {
        let l = look.lang
        return block(S.eidSection) {
            Schalter(S.eidGreeting[l], prefs.eidOn) { prefs.eidOn = $0 }
            if prefs.eidOn { Schritte(S.eidDaysLabel[l], prefs.eidDays, 1...4) { prefs.eidDays = $0 } }
        }
    }
}
