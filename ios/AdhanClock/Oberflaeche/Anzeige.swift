import Foundation

/// Alles, was die Startseite zeigt. Wird je Minute bzw. nach jeder Änderung einmal berechnet.
struct Anzeige {
    struct Impuls { let head: String, item: DailyItem?, special: Bool, hideDay: Int? }

    let now: Date, prev: PrayerEvent, next: PrayerEvent
    /// Laufender Ramadan-Countdown, falls er statt des nächsten Gebets gezeigt wird.
    let ram: Ramadan.Target?
    let times: [Date], listNext: Int?, current: Int?, rest: String?
    let place: String, date: String, hijri: String, hijriDay: Int
    let header: (head: String, rest: String)?, decor: Ramadan.Decor?
    let impuls: Impuls

    private static var cache: (key: String, value: Anzeige)?
    static func of(_ p: Prefs, _ now: Date, wide: Bool) -> Anzeige {
        let key = "\(Int(now.timeIntervalSince1970) / 60)|\(p.revision)|\(wide)|\(TimeZone.current.identifier)"
        if let c = cache, c.key == key { return c.value }
        let v = Anzeige(p, now, wide: wide)
        cache = (key, v)
        return v
    }

    init(_ p: Prefs, _ now: Date, wide: Bool, _ z: TimeZone = .current) {
        let l = p.lang, today = Day(now, z)
        self.now = now
        prev = Schedule.previous(p, now, z)
        next = Schedule.next(p, now, z)
        let target = Ramadan.target(p, now, z), season = Ramadan.season(p, now, z)
        ram = target.flatMap { p.ramadanCountdown == 0 || (p.ramadanCountdown == 1 && now >= $0.to.addingTimeInterval(-7200)) ? $0 : nil }

        var t = p.times(today, z)
        let sunTimes = t
        if Day(next.time, z) == today { listNext = next.prayer }
        else if season && next.prayer == P.fajr { t[P.fajr] = next.time; listNext = P.fajr } // im Ramadan nach Isha schon das nächste Fajr
        else { listNext = nil }
        times = t
        current = Day(prev.time, z) == today ? prev.prayer : nil
        rest = season && p.ramadanRest ? Ramadan.inText(now, next.time, l) : nil

        let loc = wide ? p.place : String(p.place.prefix { $0 != "," })
        let name = (p.useMosque ? MosqueCalendar.load()?.name : nil) ?? (loc.isEmpty ? String(format: "%.2f°, %.2f°", p.lat, p.lng) : loc)
        place = name.uppercased(with: Locale(identifier: l.rawValue))
        date = DateText.gregorian(today, l)
        hijri = DateText.hijri(today, Ramadan.displayOffset(p, today), l)
        hijriDay = HijriDate(today.plus(Ramadan.displayOffset(p, today))).day
        header = Ramadan.header(p, now, l, z)
        decor = Ramadan.decor(p, now, z)

        let daily = DailyContent.current(now, fajr: sunTimes[P.fajr], maghrib: sunTimes[P.maghrib], zone: z,
                                         allowed: { p.allowed($0.source) }, extra: CustomSources.enabledItems(p))
        let normal = daily.evening ? S.eveningImpulse[l] : S.morningImpulse[l]
        if let s = Ramadan.special(p, now, z) { impuls = Impuls(head: s.title(l), item: s.item, special: true, hideDay: s.hideDay) }
        else if let r = Ramadan.impulse(p, now, z) { impuls = Impuls(head: r.head[l], item: r.item, special: false, hideDay: nil) }
        else { impuls = Impuls(head: normal, item: daily.item, special: false, hideDay: nil) }
    }

    // MARK: Werte, die auf drei Plätze verteilt werden (Einstellung „Groß in der Mitte“)

    var goal: Date { ram?.to ?? next.time }
    var start: Date { ram?.from ?? prev.time }
    func progress(_ now: Date) -> Double { min(1, max(0, now.timeIntervalSince(start) / max(1, goal.timeIntervalSince(start)))) }

    static func countdown(_ now: Date, _ to: Date) -> String {
        let s = max(0, Int(ceil(to.timeIntervalSince(now) - 0.05)))
        return s >= 3600 ? String(format: "%d:%02d:%02d", s / 3600, s / 60 % 60, s % 60) : String(format: "%02d:%02d", s / 60, s % 60)
    }

    func name(_ l: Lang, long: Bool) -> String {
        guard let r = ram else { return S.prayerNames[next.prayer][l] }
        return long ? (r.iftar ? S.untilIftarLong : S.untilSahurLong)[l] : (r.iftar ? S.untilIftar : S.untilSahur)[l]
    }
    var arabic: String { ram.map { $0.iftar ? S.iftarArabic : S.sahurArabic } ?? S.prayerArabic[next.prayer] }

    struct Plaetze { let big: String, leftLabel: String, left: String, rightLabel: String, right: String, below: String }
    func places(_ p: Prefs, _ now: Date) -> Plaetze {
        let l = p.lang, loc = Locale(identifier: l.rawValue)
        let hm = hhmm(now), cd = Self.countdown(now, goal), at = hhmm(goal)
        let nowL = S.nowLabel[l].uppercased(with: loc), leftL = S.leftLabel[l].uppercased(with: loc)
        let atL = S.atLabel.f(l, ram.map { ($0.iftar ? S.iftar : S.imsak)[l] } ?? S.prayerNames[next.prayer][l]).uppercased(with: loc)
        switch ram != nil ? 0 : p.ringBig {
        case 1: return Plaetze(big: at, leftLabel: nowL, left: hm, rightLabel: leftL, right: cd, below: S.remainingFmt.f(l, cd))
        case 2: return Plaetze(big: hm, leftLabel: leftL, left: cd, rightLabel: atL, right: at, below: S.at.f(l, at))
        default: return Plaetze(big: cd, leftLabel: nowL, left: hm, rightLabel: atL, right: at, below: S.at.f(l, at))
        }
    }
}
