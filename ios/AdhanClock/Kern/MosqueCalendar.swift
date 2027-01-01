import Foundation
import CoreLocation

/// Dateiablage der App (Application Support, kein iCloud-Backup nötig).
enum Files {
    static let base: URL = {
        let u = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("AdhanClock", isDirectory: true)
        try? FileManager.default.createDirectory(at: u, withIntermediateDirectories: true)
        return u
    }()
    static func dir(_ name: String) -> URL {
        let u = base.appendingPathComponent(name, isDirectory: true)
        try? FileManager.default.createDirectory(at: u, withIntermediateDirectories: true)
        return u
    }
}

/// Herunterladen nur über https und mit Größengrenze.
enum Web {
    struct Failure: Error {}
    private final class HttpsOnly: NSObject, URLSessionTaskDelegate {
        func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
                        newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) {
            completionHandler(request.url?.scheme == "https" ? request : nil)
        }
    }
    private static let session = URLSession(configuration: .ephemeral, delegate: HttpsOnly(), delegateQueue: nil)

    static func load(_ url: URL, maxBytes: Int) async throws -> Data {
        guard url.scheme == "https" else { throw Failure() }
        var r = URLRequest(url: url, timeoutInterval: 30)
        r.setValue("AdhanClockOeka/1.0 (iOS)", forHTTPHeaderField: "User-Agent")
        let (data, resp) = try await session.data(for: r)
        guard (resp as? HTTPURLResponse)?.statusCode == 200, data.count <= maxBytes else { throw Failure() }
        return data
    }
}

/// Jahreskalender einer Moschee von ihrer öffentlichen Mawaqit-Seite. Wird gespeichert und alle 14 Tage aktualisiert.
enum MosqueCalendar {
    struct Preset: Codable, Identifiable {
        let name: String, url: String
        var id: String { name + url }
    }
    static let haymanaNote = T(
        "Nicht auf Mawaqit. Der IGMG-Kalender für Hamburg stimmt mit dem der Haymana Moschee überein (geprüft: ±1 Minute), daher wird dieser verwendet.",
        "Mawaqit'te yok. IGMG'nin Hamburg takvimi Haymana Camii'ninkiyle aynı (kontrol edildi: ±1 dakika), bu yüzden o kullanılır.",
        "Not on Mawaqit. The IGMG calendar for Hamburg matches the Haymana mosque (checked: ±1 minute), so that one is used.",
        "غير موجود على Mawaqit. تقويم IGMG لهامبورغ يطابق تقويم مسجد هيمانا (تم التحقق: ±1 دقيقة)، لذلك يُستخدم هذا التقويم.")
    static let presets = [
        Preset(name: "Haymana Moschee (Jenfeld)", url: "https://mawaqit.net/de/m/haymana-moschee-jenfeld-hamburg-22043-germany"),
        Preset(name: "Assahaba Moschee", url: "https://mawaqit.net/de/assahaba-hamburg"),
        Preset(name: "Al-Nour Moschee", url: "https://mawaqit.net/de/m/al-nour-hamburg"),
        Preset(name: "Merkez Camii (IGMG)", url: "https://mawaqit.net/de/m/haymana-moschee-jenfeld-hamburg-22043-germany"),
    ]

    struct Cal: Codable {
        let name: String, url: String, fetchedAt: Date
        /// 12 Monate, Schlüssel = Tag, Wert = 6 Zeiten „HH:mm“.
        let months: [[String: [String]]]
        func day(_ d: Day) -> [String]? {
            let c = d.ymd
            guard months.indices.contains(c.month - 1) else { return nil }
            let m = months[c.month - 1]
            let a = m["\(c.day)"] ?? (c.month == 2 && c.day == 29 ? m["28"] : nil)
            return a.flatMap { $0.count >= 6 ? Array($0.prefix(6)) : nil }
        }
    }

    private static let file = Files.base.appendingPathComponent("mosque_calendar.json")
    private static let lock = NSLock()
    private static var cache: Cal?
    private static var loaded = false

    static func load() -> Cal? {
        lock.lock(); defer { lock.unlock() }
        if !loaded {
            loaded = true
            cache = (try? Data(contentsOf: file)).flatMap { try? JSONDecoder().decode(Cal.self, from: $0) }
        }
        return cache
    }

    private static func store(_ c: Cal) throws {
        try JSONEncoder().encode(c).write(to: file, options: .atomic)
        lock.lock(); cache = c; loaded = true; lock.unlock()
    }

    static func minutes(_ s: String) -> Int? {
        let p = s.trimmingCharacters(in: .whitespaces).split(separator: ":").compactMap { Int($0) }
        guard p.count >= 2, (0..<24).contains(p[0]), (0..<60).contains(p[1]) else { return nil }
        return p[0] * 60 + p[1]
    }

    static func times(_ d: Day, _ zone: TimeZone) -> [Date]? {
        guard let t = load()?.day(d) else { return nil }
        let m = t.compactMap(minutes)
        return m.count == 6 ? m.map { d.at(minutes: $0, zone) } : nil
    }

    /// Lädt den Kalender einer Mawaqit-Seite. Rückgabe: Name der Moschee oder nil bei Fehler.
    static func fetch(_ url: String, name: String?) async -> String? {
        do {
            guard isMawaqit(url), let u = URL(string: url) else { return nil }
            let html = String(decoding: try await Web.load(u, maxBytes: 8_000_000), as: UTF8.self)
            guard let conf = extractConf(html), let cal = conf["calendar"] as? [[String: Any]], cal.count == 12 else { return nil }
            let n = name ?? (conf["name"] as? String).flatMap { $0.isEmpty ? nil : $0 } ?? url
            let months = cal.map { $0.compactMapValues { $0 as? [String] } }
            try store(Cal(name: n, url: url, fetchedAt: Date(), months: months))
            return n
        } catch { return nil }
    }

    static func isMawaqit(_ s: String) -> Bool {
        guard let u = URL(string: s), u.scheme == "https", let h = u.host?.lowercased() else { return false }
        return h == "mawaqit.net" || h.hasSuffix(".mawaqit.net")
    }

    /// Sucht „confData = { … }“ im Seitenquelltext (Klammern zählen).
    static func extractConf(_ html: String) -> [String: Any]? {
        guard let r = html.range(of: "confData\\s*=\\s*\\{", options: .regularExpression) else { return nil }
        let bytes = Array(html[html.index(before: r.upperBound)...].utf8)
        var depth = 0, inStr = false, esc = false
        for (i, ch) in bytes.enumerated() {
            if inStr {
                if esc { esc = false } else if ch == 92 { esc = true } else if ch == 34 { inStr = false }
            } else if ch == 34 { inStr = true }
            else if ch == 123 { depth += 1 }
            else if ch == 125 {
                depth -= 1
                if depth == 0 { return (try? JSONSerialization.jsonObject(with: Data(bytes[0...i]))) as? [String: Any] }
            }
        }
        return nil
    }

    // MARK: Meine Moscheen und Suche

    static func saved(_ p: Prefs) -> [Preset] { p.json("mosques_saved", []) }
    static func addSaved(_ p: Prefs, _ m: Preset) { p.setJson("mosques_saved", saved(p).filter { $0.url != m.url } + [m]) }
    static func removeSaved(_ p: Prefs, _ url: String) { p.setJson("mosques_saved", saved(p).filter { $0.url != url }) }

    /// Treffer der Suche; `km` = Entfernung zum Standort (oder nil).
    struct Found: Identifiable { let name: String, place: String, url: String, km: Double?; var id: String { url } }

    private actor Countries {
        private var lists: [String: [[String: Any]]] = [:]
        func list(_ cc: String) async throws -> [[String: Any]] {
            if let l = lists[cc] { return l }
            guard let u = URL(string: "https://mawaqit.net/api/2.0/mosque/map/\(cc)") else { throw Web.Failure() }
            let o = try JSONSerialization.jsonObject(with: try await Web.load(u, maxBytes: 20_000_000))
            let dict = o as? [String: Any]
            let l = (o as? [[String: Any]]) ?? (["data", "mosques", "results"].lazy.compactMap { dict?[$0] as? [[String: Any]] }.first) ?? []
            lists[cc] = l
            return l
        }
    }
    private static let countries = Countries()

    private static func norm(_ s: String) -> String {
        s.lowercased().folding(options: .diacriticInsensitive, locale: nil)
            .replacingOccurrences(of: "ß", with: "ss").replacingOccurrences(of: "ı", with: "i")
    }

    /// Nächste Moscheen (`word` = nil) oder Suche nach Name, Stadt, PLZ, Adresse. nil = keine Verbindung.
    static func search(word: String?, lat: Double?, lng: Double?, max: Int) async -> [Found]? {
        var ccs: [String] = []
        if let lat, let lng, let c = await Standort.country(lat, lng) { ccs.append(c.uppercased()) }
        for c in [Locale.current.region?.identifier, "DE"] {
            if let c, c.count == 2, !ccs.contains(c) { ccs.append(c) }
        }
        var rows: [[String: Any]] = [], anyOk = false
        for cc in word == nil ? Array(ccs.prefix(1)) : ccs {
            if let l = try? await countries.list(cc) { rows += l; anyOk = true }
        }
        guard anyOk else { return nil }
        let tokens = norm(word ?? "").split(whereSeparator: \.isWhitespace).map(String.init)
        var seen = Set<String>()
        var out: [Found] = []
        for o in rows {
            func s(_ k: String) -> String { (o[k] as? String) ?? (o[k] as? NSNumber)?.stringValue ?? "" }
            func num(_ a: String, _ b: String) -> Double? { ((o[a] ?? o[b]) as? NSNumber)?.doubleValue ?? Double(s(a)) }
            let slug = s("slug")
            let link = !slug.isEmpty ? "https://mawaqit.net/de/\(slug)" : s("url")
            guard isMawaqit(link), !seen.contains(link) else { continue }
            let name = [s("name"), s("label"), slug].first { !$0.isEmpty } ?? ""
            let city = s("city"), addr = s("address").isEmpty ? s("localisation") : s("address")
            if !tokens.isEmpty {
                let hay = norm("\(name) \(city) \(addr) \(s("zipcode")) \(slug)")
                if !tokens.allSatisfy({ hay.contains($0) }) { continue }
            }
            seen.insert(link)
            var km: Double?
            if let lat, let lng, let la = num("lat", "latitude"), let lo = num("lng", "longitude") { km = Qibla.distanceKm(lat, lng, la, lo) }
            let town = (s("zipcode") + " " + city).trimmingCharacters(in: .whitespaces)
            let place = (addr == town ? [town] : [addr, town]).filter { !$0.isEmpty }.joined(separator: ", ")
            out.append(Found(name: name, place: place, url: link, km: km))
        }
        return Array(out.sorted { ($0.km ?? .infinity) < ($1.km ?? .infinity) }.prefix(max))
    }
}
