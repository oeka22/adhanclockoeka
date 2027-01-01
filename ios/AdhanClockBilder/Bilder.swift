import XCTest

/// Nimmt die Bilder für den App Store auf. Zielordner: Umgebungsvariable BILDER.
@MainActor
final class Bilder: XCTestCase {
    private let dir = URL(fileURLWithPath: ProcessInfo.processInfo.environment["BILDER"] ?? NSTemporaryDirectory())
    private var pad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    private func shot(_ name: String, _ route: String, lang: String = "de", landscape: Bool = false, time: String = "2027-01-16T14:20:25+01:00", wait: Double = 3, _ extra: [String: String] = [:]) throws {
        let app = XCUIApplication()
        var a = ["setup_done": "YES", "lat": "53.55", "lng": "10.0", "place": "Hamburg, Deutschland", "auto_loc": "NO", "lang": lang, "demo_route": route, "demo_now": time]
        extra.forEach { a[$0.key] = $0.value }
        app.launchArguments = a.flatMap { ["-" + $0.key, $0.value] } + ["-AppleLanguages", "(\(lang))"]
        XCUIDevice.shared.orientation = landscape ? .landscapeLeft : .portrait
        app.launch()
        Thread.sleep(forTimeInterval: wait)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try XCUIScreen.main.screenshot().pngRepresentation.write(to: dir.appendingPathComponent("\(pad ? "ipad" : "iphone")-\(lang)-\(name).png"))
        app.terminate()
    }

    /// Bilder für den Store in allen vier Sprachen.
    func testStore() throws {
        for l in ["de", "tr", "en", "ar"] {
            try shot("1-start", "", lang: l, landscape: pad)
            try shot("2-ramadan", "", lang: l, landscape: pad, time: "2027-02-15T14:20:12+01:00")
            try shot("3-gebetsruf", "bell", lang: l, landscape: pad)
            try shot("4-design", "design", lang: l, landscape: pad)
            try shot("5-adhkar", "dhikr", lang: l, landscape: pad)
            try shot("6-anleitung", "guide", lang: l, landscape: pad)
        }
    }

    /// Zur Kontrolle: alle übrigen Seiten und beide Ausrichtungen.
    func testKontrolle() throws {
        for r in ["settings", "display", "times", "adhan", "adhkar", "content", "system", "ramadan", "qibla", "iftar", "sahur", "picker"] { try shot("k-" + r, r, landscape: pad) }
        try shot("k-lang", "", landscape: pad, time: "2027-01-15T14:20:25+01:00")
        try shot("k-quer", "", landscape: !pad)
        try shot("k-quer-ramadan", "", landscape: !pad, time: "2027-03-05T20:30:12+01:00")
        try shot("k-ar-settings", "settings", lang: "ar", landscape: pad)
        try shot("k-ar-adhan", "adhan", lang: "ar", landscape: pad)
        for s in ["classic", "mash_white", "fanus_light", "typo", "moon", "andalus", "fire"] {
            try shot("d-" + s, "", landscape: pad, ["skin": s])
        }
        for i in 0..<5 { try shot("e-\(i + 1)", "", landscape: pad, ["setup_done": "NO", "demo_step": "\(i)"]) }
    }
}
