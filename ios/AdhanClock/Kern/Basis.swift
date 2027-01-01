import Foundation

enum Lang: String, CaseIterable, Identifiable {
    case de, tr, en, ar
    var id: String { rawValue }
    var label: String {
        switch self {
        case .de: return "Deutsch"
        case .tr: return "Türkçe"
        case .en: return "English"
        case .ar: return "العربية"
        }
    }
}

/// Ein Text in vier Sprachen. Fehlt die arabische Fassung, wird Englisch angezeigt.
struct T: Equatable {
    let de: String, tr: String, en: String, ar: String?
    init(_ de: String, _ tr: String, _ en: String, _ ar: String?) {
        self.de = de; self.tr = tr; self.en = en; self.ar = ar
    }
    subscript(l: Lang) -> String {
        switch l {
        case .de: return de
        case .tr: return tr
        case .en: return en
        case .ar: return ar ?? en
        }
    }
    /// Text mit eingesetzten Werten.
    func f(_ l: Lang, _ args: CVarArg...) -> String {
        String(format: self[l], locale: Locale(identifier: "en_US_POSIX"), arguments: args)
    }
}

/// Indizes der sechs Zeiten, wie sie überall in der App verwendet werden.
enum P {
    static let fajr = 0, sunrise = 1, dhuhr = 2, asr = 3, maghrib = 4, isha = 5
    static let all = [0, 1, 2, 3, 4, 5]
    /// Gebete mit Gebetsruf (Sonnenaufgang hat keinen Adhan).
    static let salah = [0, 2, 3, 4, 5]
}

struct DailyItem: Equatable {
    let isQuran: Bool, title: T, arabic: String, translit: String?, meaning: T, source: String
    init(_ isQuran: Bool, _ title: T, _ arabic: String, _ translit: String?, _ meaning: T, _ source: String) {
        self.isQuran = isQuran; self.title = title; self.arabic = arabic
        self.translit = translit; self.meaning = meaning; self.source = source
    }
}

/// Ein Dhikr / Bittgebet mit Zielanzahl für den Zähler.
struct Dhikr {
    let arabic: String, translit: String, meaning: T, count: Int, source: String, note: T?
    init(_ arabic: String, _ translit: String, _ meaning: T, _ count: Int, _ source: String, _ note: T?) {
        self.arabic = arabic; self.translit = translit; self.meaning = meaning
        self.count = count; self.source = source; self.note = note
    }
}

/// Ein Schritt der Anleitung, optional mit arabischem Text zum Sprechen.
struct GuideStep {
    let title: T, text: T, arabic: String?, translit: String?, meaning: T?
    init(_ title: T, _ text: T, _ arabic: String?, _ translit: String?, _ meaning: T?) {
        self.title = title; self.text = text; self.arabic = arabic; self.translit = translit; self.meaning = meaning
    }
}

struct GuidePart {
    let label: T, rakat: String, main: Bool
    init(_ label: T, _ rakat: String, _ main: Bool) { self.label = label; self.rakat = rakat; self.main = main }
}

enum Guide {}
enum RamadanContent {}

/// Eine Quelle, aus der Inhalte der App stammen.
struct Src: Identifiable {
    let id: String, key: String, title: T, info: T
    /// Ermittelt die Quellen aus einer Angabe wie „Bukhari 1, Muslim 1907“.
    static func parse(_ source: String) -> [Src] {
        all.filter { source.range(of: $0.key, options: .caseInsensitive) != nil }
    }
}

func floorMod(_ a: Int, _ b: Int) -> Int { let r = a % b; return r < 0 ? r + b : r }
func floorDiv(_ a: Int, _ b: Int) -> Int { (a - floorMod(a, b)) / b }

/// Ein Kalendertag ohne Uhrzeit und Zeitzone.
struct Day: Hashable, Comparable {
    /// Tage seit dem 1.1.1970.
    let epoch: Int
    init(epoch: Int) { self.epoch = epoch }

    init(_ year: Int, _ month: Int, _ day: Int) {
        let y = month <= 2 ? year - 1 : year
        let era = floorDiv(y, 400)
        let yoe = y - era * 400
        let doy = (153 * (month + (month > 2 ? -3 : 9)) + 2) / 5 + day - 1
        epoch = era * 146_097 + yoe * 365 + yoe / 4 - yoe / 100 + doy - 719_468
    }

    init(_ date: Date, _ zone: TimeZone) {
        let local = date.timeIntervalSince1970 + Double(zone.secondsFromGMT(for: date))
        epoch = Int(floor(local / 86_400))
    }

    var ymd: (year: Int, month: Int, day: Int) {
        let z = epoch + 719_468
        let era = floorDiv(z, 146_097)
        let doe = z - era * 146_097
        let yoe = (doe - doe / 1460 + doe / 36_524 - doe / 146_096) / 365
        let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
        let mp = (5 * doy + 2) / 153
        let m = mp < 10 ? mp + 3 : mp - 9
        return (yoe + era * 400 + (m <= 2 ? 1 : 0), m, doy - (153 * mp + 2) / 5 + 1)
    }

    /// 0 = Montag … 6 = Sonntag
    var weekday: Int { floorMod(epoch + 3, 7) }
    func plus(_ n: Int) -> Day { Day(epoch: epoch + n) }
    static func < (a: Day, b: Day) -> Bool { a.epoch < b.epoch }

    /// Zeitpunkt „Minuten nach Mitternacht“ in der Ortszeit dieses Tages.
    func at(minutes: Int, _ zone: TimeZone) -> Date {
        let d = plus(floorDiv(minutes, 1440))
        let rest = floorMod(minutes, 1440)
        let c = d.ymd
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = zone
        let comps = DateComponents(year: c.year, month: c.month, day: c.day, hour: rest / 60, minute: rest % 60)
        return cal.date(from: comps) ?? Date(timeIntervalSince1970: Double(epoch * 86_400 + minutes * 60 - zone.secondsFromGMT()))
    }
}

/// Uhrzeit-Anteile in einer Zeitzone.
func clockParts(_ d: Date, _ zone: TimeZone = .current) -> (h: Int, m: Int, s: Int) {
    let t = floorMod(Int(floor(d.timeIntervalSince1970)) + zone.secondsFromGMT(for: d), 86_400)
    return (t / 3600, t / 60 % 60, t % 60)
}

/// „HH:mm“
func hhmm(_ d: Date, _ zone: TimeZone = .current) -> String {
    let c = clockParts(d, zone)
    return String(format: "%02d:%02d", c.h, c.m)
}

enum DateText {
    static func gregorian(_ d: Day, _ l: Lang) -> String {
        let wd = S.weekdays[d.weekday][l]
        let c = d.ymd
        let mo = S.months[c.month - 1][l]
        switch l {
        case .en: return "\(wd), \(mo) \(c.day), \(c.year)"
        case .tr: return "\(c.day) \(mo) \(c.year), \(wd)"
        case .de: return "\(wd), \(c.day). \(mo) \(c.year)"
        case .ar: return "\(wd)، \(c.day) \(mo) \(c.year)"
        }
    }

    static func hijri(_ d: Day, _ offset: Int, _ l: Lang) -> String {
        let h = HijriDate(d.plus(offset))
        return "\(h.day) \(S.hijriMonths[h.month - 1][l]) \(h.year)"
    }

    static func hijriShort(_ day: Int, _ month: Int, _ year: Int, _ l: Lang) -> String {
        (l == .de ? "\(day). " : "\(day) ") + S.hijriMonths[month - 1][l] + " \(year)"
    }
}

/// Hijri-Datum nach dem Kalender Umm al-Qura.
struct HijriDate: Equatable {
    let year: Int, month: Int, day: Int, length: Int
    private static let calendar: Calendar = {
        var c = Calendar(identifier: .islamicUmmAlQura)
        c.timeZone = TimeZone(secondsFromGMT: 0)!
        return c
    }()
    init(year: Int, month: Int, day: Int, length: Int) {
        self.year = year; self.month = month; self.day = day; self.length = length
    }
    init(_ d: Day) {
        let date = Date(timeIntervalSince1970: Double(d.epoch) * 86_400 + 43_200)
        let c = Self.calendar.dateComponents([.year, .month, .day], from: date)
        year = c.year ?? 1448; month = c.month ?? 1; day = c.day ?? 1
        length = Self.calendar.range(of: .day, in: .month, for: date)?.count ?? 30
    }
}
