import Foundation

/// Ramadan-Modus: erkennt Ramadan und Eid, berechnet Imsak/Iftar, Countdown, Hinweise und Weckzeiten.
enum Ramadan {
    static let auto = 0, on = 1, off = 2
    private static let searchDays = 400

    /// Laufender Countdown: bis Iftar oder bis zum Ende des Sahur (Imsak).
    struct Target: Equatable { let iftar: Bool, from: Date, to: Date }

    /// Hinweis im Impuls-Bereich (Tarawih, letzte zehn Nächte, Eid).
    struct Special {
        let head: T, arg: Int?, item: DailyItem, hideDay: Int?, key: String
        func title(_ l: Lang) -> String { arg.map { head.f(l, $0) } ?? head[l] }
    }

    /// Schmuck auf der Startseite.
    struct Decor: Equatable {
        let moon: Bool, lanterns: Bool, stars: Bool
        var any: Bool { moon || lanterns || stars }
    }

    // MARK: Kalender

    static func hijri(_ p: Prefs, _ d: Day) -> HijriDate {
        let base = HijriDate(d.plus(p.hijriOffset))
        // Die Verschiebung gilt nur rund um den Ramadan (Scha'ban bis Schawwal) des jeweiligen Jahres.
        let shift = (8...10).contains(base.month) ? p.ramadanShift(base.year) : 0
        return shift == 0 ? base : HijriDate(d.plus(p.hijriOffset - shift))
    }

    /// Korrektur für die Hijri-Anzeige (inkl. Verschiebung des Ramadan-Beginns).
    static func displayOffset(_ p: Prefs, _ d: Day) -> Int {
        let base = HijriDate(d.plus(p.hijriOffset))
        return (8...10).contains(base.month) ? p.hijriOffset - p.ramadanShift(base.year) : p.hijriOffset
    }

    /// Hijri-Jahr des laufenden bzw. nächsten Ramadan.
    static func shiftYear(_ p: Prefs, _ today: Day) -> Int {
        let h = HijriDate(today.plus(p.hijriOffset))
        return h.month <= 10 ? h.year : h.year + 1
    }

    static func day(_ p: Prefs, _ d: Day) -> HijriDate? {
        let h = hijri(p, d)
        return h.month == 9 ? h : nil
    }

    static func eidDay(_ p: Prefs, _ d: Day) -> Int? {
        guard p.ramadanMode != off, p.eidOn else { return nil }
        let h = hijri(p, d)
        return h.month == 10 && h.day <= p.eidDays ? h.day : nil
    }

    static func active(_ p: Prefs, _ d: Day) -> Bool {
        switch p.ramadanMode {
        case off: return false
        case on: let h = hijri(p, d); return !(h.month == 10 && h.day == 1)
        default: return day(p, d) != nil
        }
    }

    static func nextStart(_ p: Prefs, _ today: Day) -> Day? {
        (1...searchDays).lazy.map { today.plus($0) }.first { day(p, $0)?.day == 1 }
    }

    // MARK: Zeiten

    static func imsak(_ p: Prefs, _ d: Day, _ z: TimeZone) -> Date {
        p.times(d, z)[P.fajr].addingTimeInterval(Double(-p.imsakMinutes * 60))
    }

    static func target(_ p: Prefs, _ now: Date, _ z: TimeZone = .current) -> Target? {
        if p.ramadanMode == off { return nil }
        let today = Day(now, z)
        let im = imsak(p, today, z), maghrib = p.times(today, z)[P.maghrib]
        if now < im { return active(p, today) ? Target(iftar: false, from: p.times(today.plus(-1), z)[P.maghrib], to: im) : nil }
        if now < maghrib { return active(p, today) ? Target(iftar: true, from: im, to: maghrib) : nil }
        let tomorrow = today.plus(1)
        return active(p, tomorrow) ? Target(iftar: false, from: maghrib, to: imsak(p, tomorrow, z)) : nil
    }

    /// Gelten Ramadan-Anzeigen (Schmuck, Restzeit)? Fastentag, Nacht davor oder Eid.
    static func season(_ p: Prefs, _ now: Date, _ z: TimeZone = .current) -> Bool {
        if p.ramadanMode == off { return false }
        let today = Day(now, z)
        return active(p, today) || eidDay(p, today) != nil || target(p, now, z) != nil
    }

    /// Kopfzeile: hervorgehobener Teil und Rest.
    static func header(_ p: Prefs, _ now: Date, _ l: Lang, _ z: TimeZone = .current) -> (head: String, rest: String)? {
        guard p.ramadanHeader, p.ramadanMode != off else { return nil }
        let today = Day(now, z), sep = "  ·  "
        if let n = eidDay(p, today) {
            let h = hijri(p, today)
            return (S.eidMubarak[l], sep + S.eidDayN.f(l, n) + sep + DateText.hijriShort(h.day, h.month, h.year, l))
        }
        let tomorrow = today.plus(1)
        let night = now >= p.times(today, z)[P.maghrib]
        func times(_ d: Day) -> String {
            sep + S.imsak[l] + " " + hhmm(imsak(p, d, z), z) + sep + S.iftar[l] + " " + hhmm(p.times(d, z)[P.maghrib], z)
        }
        if active(p, today) {
            let h = day(p, today)
            let head = S.ramadan[l] + (h.map { sep + S.ramadanDayOf.f(l, $0.day, $0.length) } ?? "")
            return (head, !night ? times(today) : active(p, tomorrow) ? times(tomorrow) : sep + S.tomorrowEid[l])
        }
        return active(p, tomorrow) ? (S.ramadanTomorrow[l], times(tomorrow)) : nil
    }

    /// Laufende Ramadan-Nacht (Nummer des folgenden Fastentages) zwischen Maghrib und Imsak.
    static func night(_ p: Prefs, _ now: Date, _ z: TimeZone) -> Int? {
        let today = Day(now, z)
        if now < imsak(p, today, z) { return day(p, today)?.day }
        if now >= p.times(today, z)[P.maghrib] { return day(p, today.plus(1))?.day }
        return nil
    }

    static func decor(_ p: Prefs, _ now: Date, _ z: TimeZone = .current) -> Decor? {
        if p.ramadanMode == off { return nil }
        let eid = eidDay(p, Day(now, z)) != nil
        if eid && !p.decorEid { return nil }
        if !season(p, now, z) { return nil }
        let lastTen = (night(p, now, z) ?? 0) >= 21
        let m = p.decorMode
        let d = Decor(moon: m == 0 || m == 1, lanterns: m == 0 || m == 2, stars: p.decorStars && m != 3 && (lastTen || eid))
        return d.any ? d : nil
    }

    // MARK: Tarawih, letzte zehn Nächte, Eid

    private static func tarawihAt(_ p: Prefs, _ d: Day, _ z: TimeZone) -> Date? {
        active(p, d.plus(1)) ? p.times(d, z)[P.isha].addingTimeInterval(Double(p.tarawihMinutes * 60)) : nil
    }

    /// Hinweis anstelle des Tagesimpulses (Eid > Tarawih > letzte zehn Nächte).
    static func special(_ p: Prefs, _ now: Date, _ z: TimeZone = .current) -> Special? {
        if p.ramadanMode == off { return nil }
        let today = Day(now, z)
        if eidDay(p, today) != nil { return Special(head: S.eidMubarak, arg: nil, item: RamadanContent.eid, hideDay: nil, key: "eid") }
        if p.tarawihOn {
            for d in [today, today.plus(-1)] where p.tarawihHidden != d.epoch {
                if let at = tarawihAt(p, d, z), now >= at, now < at.addingTimeInterval(90 * 60) {
                    return Special(head: S.tarawihTime, arg: nil, item: RamadanContent.tarawih, hideDay: d.epoch, key: "tarawih")
                }
            }
        }
        if p.lastTenOn, let n = night(p, now, z), n >= 21, p.lastTenAll || n % 2 == 1 {
            return Special(head: n % 2 == 1 ? S.nightQadr : S.nightLastTen, arg: n, item: RamadanContent.laylatDua, hideDay: nil, key: "night\(n)")
        }
        return nil
    }

    /// Ramadan-Impuls statt des normalen Tagesimpulses.
    static func impulse(_ p: Prefs, _ now: Date, _ z: TimeZone = .current) -> (head: T, item: DailyItem)? {
        guard p.ramadanImpulses, let t = target(p, now, z) else { return nil }
        if !t.iftar, now > t.to.addingTimeInterval(-3 * 3600), p.allowed(RamadanContent.sahur.source) {
            return (S.hadithSahur, RamadanContent.sahur)
        }
        let day = Day(t.iftar ? now : t.to, z).epoch
        let slot = day * 2 + (t.iftar ? 1 : 0)
        if p.impulsesMixed && floorMod(day + slot, 2) == 0 { return nil }
        let pool = RamadanContent.items.filter { p.allowed($0.source) }
        if pool.isEmpty { return nil }
        let item = pool[floorMod(p.impulsesMixed ? day : slot, pool.count)]
        return (item.isQuran ? S.quranRamadan : S.hadithRamadan, item)
    }

    // MARK: Nächste Weckzeiten

    private static func nextActive(_ p: Prefs, _ after: Date, _ z: TimeZone, from: Int, _ at: (Day) -> Date?) -> Date? {
        if p.ramadanMode == off { return nil }
        let start = Day(after, z)
        for d in from...searchDays {
            if let t = at(start.plus(d)), t > after { return t }
        }
        return nil
    }

    static func nextSahur(_ p: Prefs, _ after: Date, _ z: TimeZone = .current) -> Date? {
        guard p.sahurOn else { return nil }
        return nextActive(p, after, z, from: 0) {
            active(p, $0) ? imsak(p, $0, z).addingTimeInterval(Double(-p.sahurMinutes * 60)) : nil
        }
    }

    /// Eigener Iftar-Hinweis – nur nötig, wenn der Gebetsruf zu Maghrib ausgeschaltet ist.
    static func nextIftar(_ p: Prefs, _ after: Date, _ z: TimeZone = .current) -> Date? {
        guard p.iftarOn, !p.adhanEnabled(P.maghrib) else { return nil }
        return nextActive(p, after, z, from: 0) { active(p, $0) ? p.times($0, z)[P.maghrib] : nil }
    }

    static func nextTarawih(_ p: Prefs, _ after: Date, _ z: TimeZone = .current) -> Date? {
        guard p.tarawihOn else { return nil }
        return nextActive(p, after, z, from: -1) { tarawihAt(p, $0, z) }
    }

    /// „in 36 Min.“ bzw. „in 1 Std. 34“ (auf die nächste Minute aufgerundet).
    static func inText(_ now: Date, _ to: Date, _ l: Lang) -> String {
        let m = (max(0, Int(to.timeIntervalSince(now))) + 59) / 60
        return m < 60 ? S.inMin.f(l, m) : S.inHours.f(l, m / 60, m % 60)
    }

    /// „Noch 45 Min. bis Imsak um 05:32“
    static func imsakText(_ now: Date, _ imsak: Date, _ l: Lang) -> String {
        let m = Int(ceil(imsak.timeIntervalSince(now) / 60))
        return m > 0 ? S.minutesToImsak.f(l, m, hhmm(imsak)) : S.imsakReached.f(l, hhmm(imsak))
    }
}
