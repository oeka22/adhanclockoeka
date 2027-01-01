import SwiftUI
import AVFoundation
import UniformTypeIdentifiers

/// Wofür ein Ton gewählt wird.
enum TonPlatz: Hashable, Identifiable {
    case adhan, prayer(Int), adhkar(Int), sahur
    var id: Self { self }
    var isAdhkar: Bool { if case .adhkar = self { return true }; return false }

    func uri(_ p: Prefs) -> String? {
        switch self {
        case .adhan: return p.adhanUri
        case .prayer(let i): return p.prayerUri(i)
        case .adhkar(let k): return p.adhkarUri(k)
        case .sahur: return p.sahurUri
        }
    }
    @MainActor func set(_ p: Prefs, _ uri: String?) {
        Rufer.shared.preview(nil)
        switch self {
        case .adhan: p.adhanUri = uri
        case .prayer(let i): p.setPrayerUri(i, uri)
        case .adhkar(let k): p.setAdhkarUri(k, uri)
        case .sahur: p.sahurUri = uri
        }
        Sounds.cleanUp(p)
        Planer.shared.replan()
    }
    func volume(_ p: Prefs) -> Int {
        switch self {
        case .adhan: return p.volume(P.dhuhr)
        case .prayer(let i): return p.volume(i)
        case .adhkar(let k): return p.adhkarVolume(k)
        case .sahur: return p.sahurVolume
        }
    }
    /// Was wirklich erklingt (mit Rückfall auf Standard und Weckton).
    func effective(_ p: Prefs) -> String? {
        if isAdhkar { return Sounds.url(uri(p)) != nil ? uri(p) : nil }
        if case .sahur = self { return Sounds.sahur(p) }
        for u in [uri(p), p.adhanUri] where Sounds.url(u) != nil { return u }
        return Sounds.alarmTone
    }
    func name(_ p: Prefs) -> String {
        let l = p.lang
        if let n = Sounds.name(p, uri(p)) { return n }
        switch self {
        case .prayer: return S.useDefault[l]
        case .adhkar: return S.adhkarNone[l]
        default: return SI.defaultSound[l]
        }
    }
}

/// Probehören an/aus.
struct Abspielen: View {
    @ObservedObject private var rufer = Rufer.shared
    @Environment(\.look) private var look
    let uri: String, volume: Int
    var body: some View {
        let on = rufer.previewUri == uri
        Symbol(on ? "stop.fill" : "play.fill", (on ? S.stop : S.test)[look.lang]) { rufer.preview(on ? nil : uri, volume: volume) }
    }
}

struct TonZeile: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    let slot: TonPlatz
    @State private var open = false
    var body: some View {
        let l = look.lang
        VStack(alignment: .leading, spacing: 8) {
            txt("♪  " + slot.name(prefs), 14, look.cream).lineLimit(2).fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 8) {
                Pille(S.choose[l], filled: true) { Rufer.shared.preview(nil); open = true }
                if let u = slot.effective(prefs) { Abspielen(uri: u, volume: slot.volume(prefs)) }
                if slot.uri(prefs) != nil { Symbol("xmark", S.delete[l]) { slot.set(prefs, nil) } }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .sheet(isPresented: $open) { TonWahl(slot: slot) }
    }
}

/// Auswahl: eigene Aufnahmen, mitgelieferte Töne, Datei, Link oder Weckton.
private struct TonWahl: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    @Environment(\.dismiss) private var dismiss
    let slot: TonPlatz
    @State private var file = false
    @State private var recording = false
    @State private var link = ""
    @State private var linkOpen = false
    @State private var info = ""
    @State private var busy = false

    var body: some View {
        let l = look.lang, recs = Recordings.list(prefs), cur = slot.uri(prefs)
        Fenster(title: S.choose[l]) {
            Ueberschrift(S.recordings[l])
            if recs.isEmpty { Info(S.noRecordings[l], 13, top: 0) }
            ForEach(recs) { r in zeile("🎙  " + r.name, r.uri, cur) }
            Wahlzeile(title: "●  " + S.newRecording[l], on: false) { Rufer.shared.preview(nil); recording = true }

            Ueberschrift(S.builtinAdhan[l])
            ForEach(eingebaut) { b in zeile("♪  " + b.title[l], b.uri, cur) }

            Ueberschrift(S.more[l])
            Wahlzeile(title: "📁  " + SI.fileFromDevice[l], on: false) { file = true }
            Wahlzeile(title: "🔗  " + S.enterLink[l], on: linkOpen) { linkOpen.toggle() }
            if linkOpen {
                Info(S.linkHint[l], top: 8)
                HStack(spacing: 8) {
                    Eingabe(hint: "https://…/adhan.mp3", text: $link, url: true, submit: laden)
                    Pille(S.ok[l], action: laden).disabled(busy)
                }
                .padding(.top, 8)
            }
            Wahlzeile(title: slot.isAdhkar ? "✕  " + S.adhkarNone[l] : "⏰  " + leer[l], on: cur == nil) { waehlen(nil) }
            if !info.isEmpty { Info(info, 14, top: 12, color: \.accent) }
        }
        .fileImporter(isPresented: $file, allowedContentTypes: [.audio]) { r in
            guard case .success(let u) = r else { return }
            if let uri = Sounds.importFile(u, prefs) { waehlen(uri) } else { info = S.downloadFailed[l] }
        }
        .sheet(isPresented: $recording) { Aufnahme { waehlen($0.uri) } }
        .onDisappear { Rufer.shared.preview(nil) }
    }

    private var leer: T { if case .prayer = slot { return S.useDefault }; return SI.defaultSound }
    private var eingebaut: [Sounds.Builtin] { if case .adhkar(let k) = slot { return Sounds.adhkar[k] }; return Sounds.adhan }

    private func zeile(_ title: String, _ uri: String, _ cur: String?) -> some View {
        Wahlzeile(title: title, note: nil, on: uri == cur) { waehlen(uri) } trail: { Abspielen(uri: uri, volume: slot.volume(prefs)) }
    }
    private func waehlen(_ uri: String?) { slot.set(prefs, uri); dismiss() }

    private func laden() {
        let l = look.lang, u = link.trimmingCharacters(in: .whitespacesAndNewlines)
        if u.isEmpty || busy { return }
        if Sounds.isYouTube(u) { info = S.youtubeNotSupported[l]; return }
        if !u.lowercased().hasPrefix("https://") { info = S.httpsOnly[l]; return }
        info = S.downloading[l]
        busy = true
        Task {
            let uri = await Sounds.download(u, prefs)
            busy = false
            if let uri { waehlen(uri); Navi.shared.say(S.downloadOk[l]) } else { info = S.downloadFailed[l] }
        }
    }
}

/// Aufnahme über das Mikrofon, höchstens 3 Minuten.
struct Aufnahme: View {
    @EnvironmentObject private var prefs: Prefs
    @Environment(\.look) private var look
    @Environment(\.dismiss) private var dismiss
    let done: (Recordings.Rec) -> Void
    @State private var id = "r\(Int(Date().timeIntervalSince1970 * 1000))"
    @State private var rec: AVAudioRecorder?
    @State private var seconds = 0
    @State private var ready = false
    @State private var saved = false
    @State private var status = ""
    @State private var name = ""
    private let tick = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()

    var body: some View {
        let l = look.lang
        Fenster(title: S.newRecording[l]) {
            VStack(spacing: 14) {
                txt(String(format: "%d:%02d / 3:00", seconds / 60, seconds % 60), 34, look.cream, .light).monospacedDigit()
                txt(status.isEmpty ? S.recordHint[l] : status, 14, look.p.muted).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                Pille(rec != nil ? "■  " + S.stopRecording[l] : "●  " + (ready ? S.recordAgain : S.startRecording)[l], filled: true, size: 15) { rec != nil ? stop() : start() }
                if ready {
                    Eingabe(hint: S.recordingName[l], text: $name)
                    Pille(S.save[l], filled: true, size: 15) {
                        saved = true
                        let r = Recordings.add(prefs, id, name)
                        dismiss()
                        done(r)
                    }
                }
            }
            .frame(maxWidth: .infinity).padding(.top, 16)
        }
        .onReceive(tick) { _ in
            guard let r = rec else { return }
            if r.isRecording { seconds = Int(r.currentTime) } else { stop() } // Höchstdauer erreicht oder unterbrochen
        }
        .onDisappear {
            rec?.stop()
            rec = nil
            if !saved { try? FileManager.default.removeItem(at: Recordings.file(id)) }
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
    }

    private func start() {
        let l = look.lang
        Task {
            guard await Klatschen.ask() else { status = S.permMic[l] + ": " + S.allow[l] + " – " + S.permissions[l]; return }
            guard let r = try? Recordings.recorder(id), r.record(forDuration: Recordings.maxSeconds) else { status = S.recordFailed[l]; return }
            rec = r; ready = false; seconds = 0; status = S.recording[l]
        }
    }
    private func stop() {
        rec?.stop()
        rec = nil
        ready = Sounds.playable(Recordings.file(id))
        status = (ready ? S.recordDone : S.recordFailed)[look.lang]
    }
}
