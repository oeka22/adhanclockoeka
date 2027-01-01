import Foundation

/// Ein konkreter Gebetszeitpunkt.
struct PrayerEvent: Equatable {
    let prayer: Int
    let time: Date
}

enum Schedule {
    /// Alle Zeiten von gestern bis `daysAhead` Tage in die Zukunft, chronologisch.
    static func events(_ p: Prefs, _ now: Date, daysAhead: Int = 2, _ zone: TimeZone = .current) -> [PrayerEvent] {
        let today = Day(now, zone)
        var out: [PrayerEvent] = []
        for d in -1...daysAhead {
            let t = p.times(today.plus(d), zone)
            for i in P.all { out.append(PrayerEvent(prayer: i, time: t[i])) }
        }
        return out.sorted { $0.time < $1.time }
    }

    static func next(_ p: Prefs, _ now: Date, _ zone: TimeZone = .current) -> PrayerEvent {
        events(p, now, zone).first { $0.time > now } ?? PrayerEvent(prayer: P.fajr, time: now.addingTimeInterval(86_400))
    }
    static func previous(_ p: Prefs, _ now: Date, _ zone: TimeZone = .current) -> PrayerEvent {
        events(p, now, zone).last { $0.time <= now } ?? PrayerEvent(prayer: P.isha, time: now.addingTimeInterval(-86_400))
    }
    private static func events(_ p: Prefs, _ now: Date, _ zone: TimeZone) -> [PrayerEvent] { events(p, now, daysAhead: 2, zone) }

    /// Aktuelles Gebet für die Adhkar-Seite (Sonnenaufgang zählt zu Fajr).
    static func currentSalah(_ p: Prefs, _ now: Date) -> Int {
        let i = previous(p, now).prayer
        return i == P.sunrise ? P.fajr : i
    }
}

/// Tägliche Impulse: ab Fajr und ab Maghrib je ein anderer Hadith bzw. eine andere Koranstelle.
enum DailyContent {
    static func current(_ now: Date, fajr: Date, maghrib: Date, zone: TimeZone = .current,
                        allowed: (DailyItem) -> Bool = { _ in true }, extra: [DailyItem] = []) -> (evening: Bool, item: DailyItem?) {
        let today = Day(now, zone)
        let day: Int, evening: Bool
        if now < fajr { day = today.epoch - 1; evening = true }
        else if now < maghrib { day = today.epoch; evening = false }
        else { day = today.epoch; evening = true }

        let hadithFirst = floorMod(day, 2) == 0
        let showHadith = evening ? !hadithFirst : hadithFirst
        let h = Content.hadith.filter(allowed) + extra
        let q = Content.quran.filter(allowed)
        let useHadith = showHadith ? !h.isEmpty : q.isEmpty
        let pool = useHadith ? h : q
        if pool.isEmpty { return (evening, nil) }
        // bei nur einer Sorte morgens und abends unterschiedliche Einträge
        let idx = useHadith != showHadith ? day * 2 + 1 : day
        return (evening, pool[floorMod(idx, pool.count)])
    }
}
