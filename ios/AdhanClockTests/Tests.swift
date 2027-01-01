import XCTest
import AVFoundation
@testable import AdhanClock

/// Vergleicht die iOS-App mit Werten, die der Android-Quellcode berechnet hat (referenz.json).
final class VergleichMitAndroid: XCTestCase {
    private static let ref: [String: [[Any]]] = {
        let u = Bundle(for: VergleichMitAndroid.self).url(forResource: "referenz", withExtension: "json")!
        return try! JSONSerialization.jsonObject(with: Data(contentsOf: u)) as! [String: [[Any]]]
    }()
    private func day(_ s: Any) -> Day { let p = (s as! String).split(separator: "-").map { Int($0)! }; return Day(p[0], p[1], p[2]) }
    private func int(_ a: Any) -> Int { (a as! NSNumber).intValue }
    private func date(_ a: Any) -> Date { Date(timeIntervalSince1970: Double(int(a))) }

    func testGebetszeiten() {
        var wrong: [String] = []
        for r in Self.ref["times"]! {
            let c = CalcParams(method: Method.byId(r[3] as! String), hanafiAsr: r[4] as! Bool, highLat: HighLatRule(rawValue: r[5] as! String)!, userOffsets: [1, 0, -2, 0, 3, 0])
            let t = PrayTimes.compute(day(r[6]), lat: (r[0] as! NSNumber).doubleValue, lng: (r[1] as! NSNumber).doubleValue, zone: TimeZone(identifier: r[2] as! String)!, c)
            if t.map({ Int($0.timeIntervalSince1970) }) != (r[7] as! [NSNumber]).map(\.intValue) { wrong.append("\(r) ≠ \(t)") }
        }
        XCTAssertEqual(Self.ref["times"]!.count, 840)
        XCTAssertEqual(wrong.count, 0, wrong.prefix(5).joined(separator: "\n"))
    }

    func testHijri() {
        var wrong: [String] = []
        for r in Self.ref["hijri"]! {
            let h = HijriDate(day(r[0]))
            if [h.year, h.month, h.day, h.length] != r[1...4].map(int) { wrong.append("\(r) ≠ \(h)") }
        }
        XCTAssertEqual(wrong.count, 0, wrong.prefix(5).joined(separator: "\n"))
    }

    func testRamadanUndImpulse() {
        let z = TimeZone(identifier: "Europe/Berlin")!
        let ud = UserDefaults(suiteName: "test.state")!
        ud.removePersistentDomain(forName: "test.state")
        let p = Prefs(ud)
        p.lat = 53.55; p.lng = 10
        var wrong: [String] = [], cfg = -1
        func check<V: Equatable>(_ r: [Any], _ what: String, _ a: V, _ b: V) { if a != b { wrong.append("\(r[0])/\(date(r[1])) \(what): \(a) ≠ \(b)") } }
        for r in Self.ref["state"]! {
            if int(r[0]) != cfg {
                cfg = int(r[0])
                p.ramadanMode = cfg
                p.imsakMinutes = cfg == 0 ? 10 : 0; p.lastTenAll = cfg != 0; p.impulsesMixed = cfg != 0
            }
            let n = date(r[1]), d = Day(n, z), t = p.times(d, z), next = Schedule.next(p, n, z)
            check(r, "Gebet", next.prayer, int(r[2]))
            check(r, "Zeit", next.time, date(r[3]))
            let di = DailyContent.current(n, fajr: t[P.fajr], maghrib: t[P.maghrib], zone: z)
            check(r, "Abend", di.evening, r[4] as! Bool)
            check(r, "Impuls", di.item!.source, String((r[5] as! String).prefix(di.item!.source.count)))
            let g = Ramadan.target(p, n, z)
            if let a = r[6] as? [Any] { check(r, "Ziel", g.map { [$0.iftar ? 1 : 0, Int($0.from.timeIntervalSince1970), Int($0.to.timeIntervalSince1970)] }, a.map(int)) }
            else { check(r, "Ziel", g == nil, true) }
            check(r, "Kopf", Ramadan.header(p, n, .de, z).map { $0.head + $0.rest }, r[7] as? String)
            check(r, "Hinweis", Ramadan.special(p, n, z).map { $0.key + $0.title(.en) }, r[8] as? String)
            check(r, "Ramadan-Impuls", Ramadan.impulse(p, n, z)?.item.source, r[9] as? String)
            check(r, "Schmuck", Ramadan.decor(p, n, z).map { "\($0.moon)\($0.lanterns)\($0.stars)" }, r[10] as? String)
            check(r, "Sahur", Ramadan.nextSahur(p, n, z).map { Int($0.timeIntervalSince1970) }, (r[11] as? NSNumber)?.intValue)
            check(r, "Tarawih", Ramadan.nextTarawih(p, n, z).map { Int($0.timeIntervalSince1970) }, (r[12] as? NSNumber)?.intValue)
            check(r, "Datum", DateText.gregorian(d, .de) + DateText.hijri(d, Ramadan.displayOffset(p, d), .de), r[13] as! String)
        }
        XCTAssertEqual(wrong.count, 0, wrong.prefix(12).joined(separator: "\n"))
    }
}

final class Einzeltests: XCTestCase {
    private func prefs(_ n: String) -> Prefs {
        let ud = UserDefaults(suiteName: "test." + n)!
        ud.removePersistentDomain(forName: "test." + n)
        let p = Prefs(ud)
        p.lat = 53.55; p.lng = 10
        return p
    }

    // MARK: Klatschen

    private func run(_ clapsAt: [Double], level: Double = 300, length: Double = 6) -> [KlatschLogik.Event] {
        var k = KlatschLogik(), out: [KlatschLogik.Event] = [], t = 0.0
        while t < length {
            let c = clapsAt.contains { t >= $0 && t < $0 + 0.032 }
            out += k.feed(peak: c ? 30_000 : level * 3, rms: c ? 12_000 : level, at: t)
            t += 0.032
        }
        return out
    }
    func testDreimalKlatschen() { XCTAssertTrue(run([3, 3.5, 4]).contains(.triple)) }
    func testZweimalReichtNicht() { XCTAssertFalse(run([3, 3.5]).contains(.triple)) }
    func testZuLangsamReichtNicht() { XCTAssertFalse(run([2.5, 4, 5.5], length: 8).contains(.triple)) }
    func testGleichmaessigeMusik() { XCTAssertFalse(run([], level: 9_000).contains(.triple)) }

    // MARK: Planung

    func testPlanung() {
        let z = TimeZone(identifier: "Europe/Berlin")!, p = prefs("plan")
        p.reminderMinutes = 10
        p.setAdhanEnabled(P.asr, false)
        let now = Day(2027, 2, 10).at(minutes: 720, z), list = Planer.compute(p, now, days: 14, zone: z) // mitten im Ramadan 1448
        XCTAssertEqual(list, list.sorted { $0.time < $1.time })
        XCTAssertTrue(list.allSatisfy { $0.time > now })
        XCTAssertFalse(list.contains { $0.prayer == P.asr || $0.prayer == P.sunrise })
        XCTAssertEqual(list.filter { $0.art == .adhan }.count, 14 * 4)
        XCTAssertEqual(list.filter { $0.art == .reminder }.count, list.filter { $0.art == .adhan }.count)
        XCTAssertEqual(list.filter { $0.art == .sahur }.count, 14)
        // eigener Iftar-Hinweis nur, wenn der Gebetsruf zu Maghrib aus ist
        XCTAssertEqual(list.filter { $0.art == .iftar }.count, 0)
        p.setAdhanEnabled(P.maghrib, false)
        XCTAssertEqual(Planer.compute(p, now, days: 14, zone: z).filter { $0.art == .iftar }.count, 14)
        for s in list where s.art == .sahur { XCTAssertEqual(s.imsak!.timeIntervalSince(s.time), 45 * 60) }
        p.ramadanMode = Ramadan.off
        XCTAssertTrue(Planer.compute(p, now, days: 14, zone: z).allSatisfy { $0.art == .adhan || $0.art == .reminder })
    }

    // MARK: Ton

    func testToene() async throws {
        XCTAssertEqual(Sounds.adhan.count, 7)
        XCTAssertEqual(Sounds.adhkar.map(\.count), [2, 2])
        for u in (Sounds.adhan + Sounds.adhkar.flatMap { $0 }).map(\.uri) + [Sounds.alarmTone, Sounds.chime] {
            XCTAssertTrue(Sounds.playable(try XCTUnwrap(Sounds.url(u))), u)
        }
        // Ausschnitt für Mitteilungen: höchstens 30 Sekunden
        let n = try XCTUnwrap(KurzeToene.make(Sounds.adhan[0].uri, volume: 80), String(describing: KurzeToene.lastError))
        let f = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0].appendingPathComponent("Sounds/" + n)
        let a = try AVAudioFile(forReading: f), sec = Double(a.length) / a.processingFormat.sampleRate
        XCTAssertGreaterThan(sec, 15); XCTAssertLessThan(sec, 30)
    }

    // MARK: Einlesen

    func testMawaqit() {
        let html = "<script>let x = 1; var confData = {\"name\":\"Test {Moschee} \\\"A\\\"\",\"calendar\":[{\"1\":[\"06:01\",\"08:00\",\"12:20\",\"14:00\",\"16:10\",\"17:50\"]}]};</script>"
        let c = MosqueCalendar.extractConf(html)
        XCTAssertEqual(c?["name"] as? String, "Test {Moschee} \"A\"")
        XCTAssertEqual((c?["calendar"] as? [[String: Any]])?.count, 1)
        XCTAssertNil(MosqueCalendar.extractConf("<html></html>"))
        XCTAssertTrue(MosqueCalendar.isMawaqit("https://mawaqit.net/de/x"))
        XCTAssertFalse(MosqueCalendar.isMawaqit("https://mawaqit.net.evil.com/x"))
        XCTAssertFalse(MosqueCalendar.isMawaqit("http://mawaqit.net/x"))
    }

    func testEigeneQuellen() {
        let j = CustomSources.parse("[{\"text\":\"Hallo Welt\",\"arabic\":\"سلام\",\"source\":\"X 1\"},\"nur Text\"]")
        XCTAssertEqual(j.count, 2)
        XCTAssertEqual(j[0].de, "Hallo Welt"); XCTAssertEqual(j[0].ar, "سلام"); XCTAssertEqual(j[0].ref, "X 1")
        let t = CustomSources.parse("Erster Eintrag\n— Buch 5\n\nZweiter Eintrag")
        XCTAssertEqual(t.map(\.de), ["Erster Eintrag", "Zweiter Eintrag"]); XCTAssertEqual(t[0].ref, "Buch 5")
    }

    // MARK: Texte

    func testTexteMitWerten() {
        for l in Lang.allCases {
            XCTAssertFalse(SI.qiblaInfo.f(l, 129, "4.200").contains("%"), l.rawValue)
            XCTAssertFalse(S.ramadanDayOf.f(l, 3, 30).contains("%"), l.rawValue)
            XCTAssertFalse(S.lastAdhan.f(l, 30, "x", "y").contains("%"), l.rawValue)
            XCTAssertFalse(S.reminderIn.f(l, "Asr", 10).contains("%"), l.rawValue)
            XCTAssertFalse(S.nextAdhan.f(l, "x").contains("%"), l.rawValue)
        }
    }
    func testErsteSprache() { let p = prefs("lang"); p.lang = .tr; XCTAssertEqual(p.lang, .tr) }
}
