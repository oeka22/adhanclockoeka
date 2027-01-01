import Foundation
import UserNotifications
import UIKit

/// Ein geplantes Ereignis.
struct Termin: Equatable {
    enum Art: String { case adhan, reminder, sahur, tarawih, iftar }
    let art: Art, prayer: Int, time: Date
    var imsak: Date? = nil
}

/// Plant alle Mitteilungen und Wecker der nächsten Tage. iOS erlaubt höchstens 64 wartende Mitteilungen;
/// beim Öffnen der App und im Hintergrund wird der Vorrat aufgefüllt.
@MainActor
final class Planer {
    static let shared = Planer()
    nonisolated static let days = 14, maxPending = 62
    private let prefs = Prefs.shared
    private(set) var termine: [Termin] = []
    private var pending: Task<Void, Never>?

    /// Alle Ereignisse ab `now`, chronologisch.
    nonisolated static func compute(_ p: Prefs, _ now: Date, days: Int = days, zone: TimeZone = .current) -> [Termin] {
        var out: [Termin] = []
        let end = now.addingTimeInterval(Double(days) * 86_400)
        for e in Schedule.events(p, now, daysAhead: days, zone) where p.adhanEnabled(e.prayer) {
            out.append(Termin(art: .adhan, prayer: e.prayer, time: e.time))
            if p.reminderMinutes > 0 { out.append(Termin(art: .reminder, prayer: e.prayer, time: e.time.addingTimeInterval(Double(-p.reminderMinutes * 60)))) }
        }
        func chain(_ next: (Date) -> Date?, _ make: (Date) -> Termin) {
            var t = now
            while let n = next(t), n < end { out.append(make(n)); t = n }
        }
        // liegt der nächste Ramadan außerhalb des Zeitraums, gar nicht erst suchen
        let today = Day(now, zone)
        if p.ramadanMode != Ramadan.off, (0...days + 1).contains(where: { Ramadan.active(p, today.plus($0)) }) {
            chain({ Ramadan.nextSahur(p, $0, zone) }) {
                Termin(art: .sahur, prayer: P.fajr, time: $0, imsak: $0.addingTimeInterval(Double(p.sahurMinutes * 60)))
            }
            chain({ Ramadan.nextTarawih(p, $0, zone) }) { Termin(art: .tarawih, prayer: P.isha, time: $0) }
            chain({ Ramadan.nextIftar(p, $0, zone) }) { Termin(art: .iftar, prayer: P.maghrib, time: $0) }
        }
        return out.filter { $0.time > now && $0.time < end }.sorted { $0.time < $1.time }
    }

    // MARK: Schlummern

    func snooze(until: Date, imsak: Date) {
        prefs.ud.set([until.timeIntervalSince1970, imsak.timeIntervalSince1970], forKey: "snooze")
        replan()
    }
    private func snoozed(_ now: Date) -> Termin? {
        guard let a = prefs.ud.array(forKey: "snooze") as? [Double], a.count == 2, a[0] > now.timeIntervalSince1970 else { return nil }
        return Termin(art: .sahur, prayer: P.fajr, time: Date(timeIntervalSince1970: a[0]), imsak: Date(timeIntervalSince1970: a[1]))
    }

    // MARK: Planen

    /// Neu planen; mehrere Änderungen kurz hintereinander werden zusammengefasst.
    func replan() {
        #if DEBUG
        if NSClassFromString("XCTestCase") != nil { return } // Tests planen selbst und teilen sich den Ton-Ordner
        #endif
        refresh()
        let old = pending
        old?.cancel()
        pending = Task {
            _ = await old?.value
            try? await Task.sleep(nanoseconds: 700_000_000)
            if !Task.isCancelled { await self.submit() }
        }
    }
    func replanNow() async { refresh(); await submit() }

    private func refresh() {
        let now = Date()
        termine = (Self.compute(prefs, now) + [snoozed(now)].compactMap { $0 }).sorted { $0.time < $1.time }
    }

    private struct Meldung {
        let id: String, time: Date, title: String, body: String, sound: (uri: String, volume: Int)?, info: [String: Any], urgent: Bool
    }

    private func submit() async {
        let center = UNUserNotificationCenter.current()
        let now = Date()
        var list = termine
        var alarmed: [Termin] = []
        if Wecker.ready {
            // Wecker des Systems klingeln auch bei Stummschaltung; nur für die nächsten Tage, der Rest folgt später
            let soon = now.addingTimeInterval(4 * 86_400)
            alarmed = list.filter { $0.time < soon && ($0.art == .sahur || ($0.art == .adhan && prefs.adhanAsAlarm)) }
        }
        var sounds = Set<String>()
        func short(_ uri: String, _ volume: Int) async -> String? {
            if volume == 0 { return nil }
            let n = await Task.detached(priority: .utility) { KurzeToene.make(uri, volume: volume) }.value
            if let n { sounds.insert(n) }
            return n
        }
        var failed: [Termin] = []
        if Wecker.available { failed = await Wecker.schedule(alarmed, prefs) { await short($0, $1) } }
        list = list.filter { !alarmed.contains($0) || failed.contains($0) }
        if Task.isCancelled { return }

        var all = list.flatMap { messages($0) }.sorted { $0.time < $1.time }
        let cut = all.count > Self.maxPending
        all = Array(all.prefix(Self.maxPending))
        let last = cut ? all.last!.time : now.addingTimeInterval(Double(Self.days) * 86_400)
        let l = prefs.lang
        all.append(Meldung(id: "renew", time: last.addingTimeInterval(60), title: SI.renewTitle[l], body: SI.renewBody[l], sound: nil, info: [:], urgent: false))

        var requests: [UNNotificationRequest] = []
        for m in all {
            let c = UNMutableNotificationContent()
            c.title = m.title
            c.body = m.body
            c.userInfo = m.info
            if m.urgent { c.interruptionLevel = .timeSensitive }
            if let s = m.sound {
                if let f = await short(s.uri, s.volume) { c.sound = UNNotificationSound(named: UNNotificationSoundName(f)) }
                else if s.volume > 0 { c.sound = .default }
            }
            let wait = m.time.timeIntervalSinceNow
            if wait > 0.5 { requests.append(UNNotificationRequest(identifier: m.id, content: c, trigger: UNTimeIntervalNotificationTrigger(timeInterval: wait, repeats: false))) }
        }
        if Task.isCancelled { return }
        center.removeAllPendingNotificationRequests()
        for r in requests { try? await center.add(r) }
        KurzeToene.keepOnly(sounds)
    }

    private func messages(_ t: Termin) -> [Meldung] {
        let l = prefs.lang, stamp = Int(t.time.timeIntervalSince1970)
        var info: [String: Any] = ["art": t.art.rawValue, "prayer": t.prayer, "time": t.time.timeIntervalSince1970]
        if let i = t.imsak { info["imsak"] = i.timeIntervalSince1970 }
        func one(_ title: String, _ body: String, _ sound: (String, Int)?, urgent: Bool = true, shift: Double = 0) -> Meldung {
            Meldung(id: "\(t.art.rawValue)-\(stamp)-\(Int(shift))", time: t.time.addingTimeInterval(shift), title: title, body: body,
                    sound: sound.map { (uri: $0.0, volume: $0.1) }, info: info, urgent: urgent)
        }
        switch t.art {
        case .adhan:
            let uri = Sounds.adhanFor(prefs, t.prayer, Day(t.time, .current))
            return [one(S.timeFor.f(l, S.prayerNames[t.prayer][l]) + (l == .ar ? "" : "  ·  " + S.prayerArabic[t.prayer]), SI.tapForFull[l], (uri, prefs.volume(t.prayer)))]
        case .reminder:
            return [one(S.reminderIn.f(l, S.prayerNames[t.prayer][l], prefs.reminderMinutes), "", (Sounds.chime, 60))]
        case .sahur:
            // ohne System-Wecker: dreimal im Abstand von je einer Minute
            let i = t.imsak ?? t.time
            return [0.0, 60, 120].filter { t.time.addingTimeInterval($0) < i }.map {
                one(S.sahurAlarm[l], Ramadan.imsakText(t.time.addingTimeInterval($0), i, l), (Sounds.sahur(prefs), max(prefs.sahurVolume, 5)), shift: $0)
            }
        case .tarawih:
            let it = RamadanContent.tarawih
            return [one(S.tarawihTime[l], l == .ar ? it.arabic : it.meaning[l], prefs.tarawihSound ? (Sounds.chime, prefs.tarawihVolume) : nil, urgent: false)]
        case .iftar:
            return [one(S.timeForIftar[l], S.iftarDuaTitle[l], (Sounds.chime, 60))]
        }
    }

    /// Wurde der Sahur-Wecker in der App gestoppt, sollen die Wiederholungen nicht mehr kommen.
    func sahurDone() {
        let c = UNUserNotificationCenter.current()
        c.getPendingNotificationRequests { rs in
            let soon = Date().addingTimeInterval(180).timeIntervalSince1970
            let ids = rs.filter { $0.content.userInfo["art"] as? String == "sahur" && ($0.content.userInfo["time"] as? Double ?? .infinity) <= soon }.map(\.identifier)
            c.removePendingNotificationRequests(withIdentifiers: ids)
        }
    }
}
