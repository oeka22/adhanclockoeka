import Foundation
import AVFoundation

/// Alle Töne. Gespeichert wird ein Kürzel: „builtin:<Name>“ (in der App) oder „file:<Pfad>“ (eigener Ordner),
/// damit die Auswahl App-Updates übersteht.
enum Sounds {
    struct Builtin: Identifiable {
        let title: T, raw: String
        init(_ t: T, _ raw: String) { title = t; self.raw = raw }
        init(_ s: String, _ raw: String) { self.init(T(s, s, s, nil), raw) }
        var id: String { raw }
        var uri: String { "builtin:" + raw }
    }
    /// Wird eine Datei aus dem Ordner „Klang“ gelöscht, verschwindet sie hier von selbst.
    static let adhan = [
        Builtin("Mishary Rashid Alafasy (1)", "adhan_alafasy_1"),
        Builtin("Mishary Rashid Alafasy (2)", "adhan_alafasy_2"),
        Builtin("Mishary Rashid Alafasy (3)", "adhan_alafasy_3"),
        Builtin("Hafiz Mustafa Özcan", "adhan_mustafa_oezcan"),
        Builtin("Ahmad al-Nafees", "adhan_ahmad_al_nafees"),
        Builtin("Mansour al-Zahrani", "adhan_mansour_al_zahrani"),
        Builtin("Karl Jenkins – Call to Prayers", "adhan_karl_jenkins"),
    ].filter { bundled($0.raw) != nil }
    /// [0] = Morgen (nach Fajr), [1] = Abend (nach Maghrib)
    static let adhkar = [
        [Builtin("Mishary Rashid Alafasy · 2 min", "adhkar_morning_1_alafasy"),
         Builtin(T("Morgen-Adhkar · 4 Min.", "Sabah ezkârı · 4 dk", "Morning adhkar · 4 min", "أذكار الصباح · ٤ دقائق"), "adhkar_morning_5")],
        [Builtin("Nasser Al-Qatami · 6 min", "adhkar_evening_1_qatami"),
         Builtin(T("Abend-Adhkar · 4 Min.", "Akşam ezkârı · 4 dk", "Evening adhkar · 4 min", "أذكار المساء · ٤ دقائق"), "adhkar_evening_2")],
    ].map { $0.filter { bundled($0.raw) != nil } }

    static let alarmTone = "builtin:weckton", chime = "builtin:hinweis"

    private static func bundled(_ raw: String) -> URL? {
        Bundle.main.url(forResource: raw, withExtension: "mp3") ?? Bundle.main.url(forResource: raw, withExtension: "wav")
    }

    static func url(_ uri: String?) -> URL? {
        guard let uri else { return nil }
        if uri.hasPrefix("builtin:") { return bundled(String(uri.dropFirst(8))) }
        if uri.hasPrefix("file:") {
            let u = Files.base.appendingPathComponent(String(uri.dropFirst(5)))
            return FileManager.default.fileExists(atPath: u.path) ? u : nil
        }
        return nil
    }

    // MARK: Namen

    static func setName(_ p: Prefs, _ uri: String, _ name: String) {
        var n: [String: String] = p.json("sound_names", [:])
        n[uri] = name
        p.setJson("sound_names", n)
    }
    static func name(_ p: Prefs, _ uri: String?) -> String? {
        guard let uri, url(uri) != nil else { return nil }
        if let b = (adhan + adhkar.flatMap { $0 }).first(where: { $0.uri == uri }) { return b.title[p.lang] }
        if let r = Recordings.list(p).first(where: { $0.uri == uri }) { return "🎙 " + r.name }
        return (p.json("sound_names", [:]) as [String: String])[uri] ?? "Audio"
    }

    // MARK: Welcher Ton gilt?

    /// Zufällige Aufnahme, abhängig vom Tag: Mitteilung und geöffnete App verwenden dadurch dieselbe.
    static func random(_ list: [Builtin], day: Int, prayer: Int) -> String? {
        list.isEmpty ? nil : list[floorMod(day * 5 + prayer * 3 + day / 7, list.count)].uri
    }
    static func adhanFor(_ p: Prefs, _ prayer: Int, _ day: Day) -> String {
        if p.adhanRandom, let r = random(adhan, day: day.epoch, prayer: prayer) { return r }
        for u in [p.prayerUri(prayer), p.adhanUri] where url(u) != nil { return u! }
        return alarmTone
    }
    static func adhkarFor(_ p: Prefs, _ prayer: Int, _ day: Day) -> String? {
        guard prayer == P.fajr || prayer == P.maghrib else { return nil }
        let k = prayer == P.fajr ? 0 : 1
        if p.adhkarRandom { return random(adhkar[k], day: day.epoch, prayer: prayer) }
        let u = p.adhkarUri(k)
        return url(u) != nil ? u : nil
    }
    static func sahur(_ p: Prefs) -> String { url(p.sahurUri) != nil ? p.sahurUri! : alarmTone }

    /// Regler 0–100 % als Verstärkung; gehörrichtig leicht gekrümmt.
    static func gain(_ percent: Int) -> Float { Float(pow(Double(min(100, max(0, percent))) / 100, 1.5)) }

    /// Ist das wirklich eine abspielbare Audiodatei?
    static func playable(_ u: URL) -> Bool { ((try? AVAudioPlayer(contentsOf: u))?.duration ?? 0) > 1 }

    // MARK: Datei und Link

    /// Übernimmt eine gewählte Datei in den App-Ordner. Rückgabe: Kürzel oder nil.
    static func importFile(_ src: URL, _ p: Prefs) -> String? {
        let scoped = src.startAccessingSecurityScopedResource()
        defer { if scoped { src.stopAccessingSecurityScopedResource() } }
        return keep(p, ext: src.pathExtension, name: src.lastPathComponent) { try FileManager.default.copyItem(at: src, to: $0) }
    }

    private static func keep(_ p: Prefs, ext: String, name: String, _ write: (URL) throws -> Void) -> String? {
        let file = "s\(Int(Date().timeIntervalSince1970 * 1000))." + (ext.isEmpty ? "mp3" : ext)
        let target = Files.dir("adhan").appendingPathComponent(file)
        do { try write(target) } catch { return nil }
        guard playable(target) else { try? FileManager.default.removeItem(at: target); return nil }
        let uri = "file:adhan/" + file
        setName(p, uri, name)
        return uri
    }

    static func isYouTube(_ s: String) -> Bool {
        let h = URL(string: s)?.host?.lowercased() ?? ""
        return ["youtube.com", "youtu.be", "youtube-nocookie.com"].contains { h == $0 || h.hasSuffix("." + $0) }
    }

    @MainActor static func download(_ s: String, _ p: Prefs) async -> String? {
        guard let u = URL(string: s), let d = try? await Web.load(u, maxBytes: 25 * 1024 * 1024), d.count > 10_000 else { return nil }
        let name = u.lastPathComponent.count > 1 ? u.lastPathComponent : (u.host ?? "Link")
        return keep(p, ext: u.pathExtension, name: name + " (Link)") { try d.write(to: $0) }
    }

    /// Löscht übernommene Dateien, die nirgends mehr eingestellt sind.
    static func cleanUp(_ p: Prefs) {
        let used = Set(([p.adhanUri, p.sahurUri, p.adhkarUri(0), p.adhkarUri(1)] + P.all.map(p.prayerUri)).compactMap { $0 })
        let dir = Files.dir("adhan")
        for f in (try? FileManager.default.contentsOfDirectory(atPath: dir.path)) ?? [] where !used.contains("file:adhan/" + f) {
            try? FileManager.default.removeItem(at: dir.appendingPathComponent(f))
        }
    }
}

/// Eigene Aufnahmen über das Mikrofon (höchstens 3 Minuten).
enum Recordings {
    static let maxSeconds: TimeInterval = 180
    struct Rec: Codable, Identifiable {
        let id: String, name: String
        var uri: String { "file:recordings/\(id).m4a" }
    }
    static func file(_ id: String) -> URL { Files.dir("recordings").appendingPathComponent(id + ".m4a") }
    static func list(_ p: Prefs) -> [Rec] {
        (p.json("recordings", []) as [Rec]).filter { FileManager.default.fileExists(atPath: file($0.id).path) }
    }
    static func add(_ p: Prefs, _ id: String, _ name: String) -> Rec {
        let n = name.trimmingCharacters(in: .whitespaces)
        let r = Rec(id: id, name: n.isEmpty ? id : n)
        p.setJson("recordings", list(p) + [r])
        return r
    }
    /// Löscht die Aufnahme und entfernt sie überall, wo sie eingestellt war.
    static func delete(_ p: Prefs, _ r: Rec) {
        if p.adhanUri == r.uri { p.adhanUri = nil }
        if p.sahurUri == r.uri { p.sahurUri = nil }
        for i in P.all where p.prayerUri(i) == r.uri { p.setPrayerUri(i, nil) }
        for k in 0...1 where p.adhkarUri(k) == r.uri { p.setAdhkarUri(k, nil) }
        try? FileManager.default.removeItem(at: file(r.id))
        p.setJson("recordings", list(p).filter { $0.id != r.id })
    }
    static func recorder(_ id: String) throws -> AVAudioRecorder {
        try AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
        try AVAudioSession.sharedInstance().setActive(true)
        return try AVAudioRecorder(url: file(id), settings: [
            AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 44_100, AVNumberOfChannelsKey: 1, AVEncoderBitRateKey: 128_000,
        ])
    }
}
