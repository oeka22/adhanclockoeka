import Foundation

/// Eigene Quellen per URL: JSON, Text (Einträge durch Leerzeilen getrennt) oder – als Notlösung – Webseiten.
enum CustomSources {
    struct Source: Codable, Identifiable {
        let id: String, name: String, url: String
        var enabled: Bool, count: Int, fetchedAt: Date
    }
    struct Item: Codable, Equatable {
        var ar = "", de = "", tr = "", en = "", ref = "", translit = ""
    }

    private static func file(_ id: String) -> URL { Files.dir("sources").appendingPathComponent("\(id).json") }
    private static var cache: (revision: Int, items: [DailyItem])?

    static func list(_ p: Prefs) -> [Source] { p.json("custom_sources", []) }
    private static func save(_ p: Prefs, _ l: [Source]) { p.setJson("custom_sources", l) }

    static func setEnabled(_ p: Prefs, _ id: String, _ on: Bool) {
        save(p, list(p).map { var s = $0; if s.id == id { s.enabled = on }; return s })
    }
    static func delete(_ p: Prefs, _ id: String) {
        try? FileManager.default.removeItem(at: file(id))
        save(p, list(p).filter { $0.id != id })
    }

    /// Inhalte aller aktiven eigenen Quellen als Tagesimpulse.
    static func enabledItems(_ p: Prefs) -> [DailyItem] {
        if let c = cache, c.revision == p.revision { return c.items }
        let items = list(p).filter(\.enabled).flatMap { src -> [DailyItem] in
            let raw = (try? Data(contentsOf: file(src.id))).flatMap { try? JSONDecoder().decode([Item].self, from: $0) } ?? []
            return raw.map { i in
                let fallback = [i.de, i.en, i.tr].first { !$0.isEmpty } ?? ""
                func or(_ s: String) -> String { s.isEmpty ? fallback : s }
                return DailyItem(false, T(src.name, src.name, src.name, nil), i.ar, i.translit.isEmpty ? nil : i.translit,
                                 T(or(i.de), or(i.tr), or(i.en), nil), i.ref.isEmpty ? src.name : "\(src.name) · \(i.ref)")
            }
        }
        cache = (p.revision, items)
        return items
    }

    /// Anzahl geladener Einträge (0 = fehlgeschlagen).
    @MainActor static func add(_ p: Prefs, name: String, url: String) async -> Int {
        let items = await fetch(url)
        if items.isEmpty { return 0 }
        let id = "c\(Int(Date().timeIntervalSince1970 * 1000))"
        store(id, items)
        let n = name.isEmpty ? (URL(string: url)?.host ?? url) : name
        save(p, list(p) + [Source(id: id, name: n, url: url, enabled: true, count: items.count, fetchedAt: Date())])
        return items.count
    }

    @MainActor static func refresh(_ p: Prefs, _ id: String) async -> Int {
        guard let src = list(p).first(where: { $0.id == id }) else { return 0 }
        let items = await fetch(src.url)
        if items.isEmpty { return 0 }
        store(id, items)
        save(p, list(p).map { var s = $0; if s.id == id { s.count = items.count; s.fetchedAt = Date() }; return s })
        return items.count
    }

    /// Quellen, die älter als eine Woche sind, still aktualisieren.
    @MainActor static func refreshStale(_ p: Prefs) async {
        for s in list(p) where -s.fetchedAt.timeIntervalSinceNow > 7 * 86_400 { _ = await refresh(p, s.id) }
    }

    private static func store(_ id: String, _ items: [Item]) {
        try? JSONEncoder().encode(items).write(to: file(id), options: .atomic)
    }
    private static func fetch(_ url: String) async -> [Item] {
        guard let u = URL(string: url), let d = try? await Web.load(u, maxBytes: 2 * 1024 * 1024) else { return [] }
        return parse(String(decoding: d, as: UTF8.self))
    }

    // MARK: Einlesen

    private static func isArabic(_ c: Unicode.Scalar) -> Bool { (0x0600...0x06FF).contains(c.value) }
    private static func hasArabic(_ s: String) -> Bool { s.unicodeScalars.contains(where: isArabic) }

    static func parse(_ raw: String) -> [Item] {
        let t = raw.trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: "\u{FEFF}")))
        let l = t.lowercased()
        let items = t.hasPrefix("[") || t.hasPrefix("{") ? parseJson(t) : l.contains("<html") || l.contains("<p") ? parseHtml(t) : parseText(t)
        return Array(items.filter { !($0.ar + $0.de + $0.en + $0.tr).trimmingCharacters(in: .whitespaces).isEmpty }.prefix(500))
    }

    private static func pick(_ o: [String: Any], _ keys: String...) -> String {
        for k in keys {
            let v = (o[k] as? String) ?? (o[k] as? [String: Any])?["text"] as? String
            if let v = v?.trimmingCharacters(in: .whitespacesAndNewlines), !v.isEmpty { return v }
        }
        return ""
    }

    private static func parseJson(_ t: String) -> [Item] {
        guard let root = try? JSONSerialization.jsonObject(with: Data(t.utf8)) else { return [] }
        let dict = root as? [String: Any]
        let arr = (root as? [Any]) ?? dict?.sorted { $0.key < $1.key }.lazy.compactMap { $0.value as? [Any] }.first ?? [root]
        return arr.compactMap { e in
            if let s = e as? String { return textItem(s) }
            guard let o = e as? [String: Any] else { return nil }
            let generic = pick(o, "text", "translation", "body", "content", "hadith", "matn")
            var i = Item()
            i.ar = pick(o, "ar", "arabic", "arab", "text_ar", "arabicText")
            if i.ar.isEmpty && hasArabic(generic) { i.ar = generic }
            i.de = pick(o, "de", "german", "deutsch", "text_de")
            if i.de.isEmpty && generic != i.ar { i.de = generic }
            i.tr = pick(o, "tr", "turkish", "turkce", "text_tr")
            i.en = pick(o, "en", "english", "text_en")
            i.ref = pick(o, "source", "ref", "reference", "quelle", "kaynak", "book")
            i.translit = pick(o, "translit", "transliteration", "umschrift", "okunus", "latin")
            return i
        }
    }

    private static func textItem(_ block: String) -> Item? {
        var body = block.components(separatedBy: .newlines).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        guard let last = body.last else { return nil }
        var i = Item()
        let low = last.lowercased()
        if body.count > 1, ["—", "-", "quelle:", "kaynak:", "source:"].contains(where: { low.hasPrefix($0) }) {
            var r = last.trimmingCharacters(in: CharacterSet(charactersIn: "—- "))
            if let c = r.firstIndex(of: ":"), ["quelle", "kaynak", "source"].contains(r[..<c].lowercased()) { r = String(r[r.index(after: c)...]) }
            i.ref = r.trimmingCharacters(in: .whitespaces)
            body.removeLast()
        }
        func arabicLine(_ s: String) -> Bool { s.unicodeScalars.filter(isArabic).count > s.unicodeScalars.count / 3 && hasArabic(s) }
        i.ar = body.filter(arabicLine).joined(separator: " ")
        i.de = body.filter { !arabicLine($0) }.joined(separator: " ")
        return i
    }

    private static func blocks(_ t: String) -> [String] {
        t.replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\\n\\s*\\n", with: "\u{1}", options: .regularExpression)
            .components(separatedBy: "\u{1}")
    }
    private static func parseText(_ t: String) -> [Item] { blocks(t).compactMap(textItem) }

    private static func parseHtml(_ t: String) -> [Item] {
        var s = t
        for (re, by) in [("(?is)<(script|style|nav|header|footer)[^>]*>.*?</\\1>", " "),
                         ("(?i)<br\\s*/?>|</p>|</div>|</li>|</h\\d>|</blockquote>", "\n\n"), ("<[^>]+>", " ")] {
            s = s.replacingOccurrences(of: re, with: by, options: .regularExpression)
        }
        for (a, b) in [("&nbsp;", " "), ("&quot;", "\""), ("&#39;", "'"), ("&lt;", "<"), ("&gt;", ">"), ("&amp;", "&")] {
            s = s.replacingOccurrences(of: a, with: b)
        }
        return blocks(s)
            .map { $0.replacingOccurrences(of: "[ \\t]+", with: " ", options: .regularExpression).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { (40...700).contains($0.count) }.prefix(200).compactMap(textItem)
    }
}
