import Foundation
import SwiftUI
import AppIntents
#if canImport(AlarmKit)
import AlarmKit
import ActivityKit
#endif

/// Wecker des Systems (AlarmKit, ab iOS 26): klingeln auch bei Stummschaltung und im Fokus, bis man sie stoppt.
/// Auf älteren Geräten übernimmt eine Mitteilung mit Ton.
@MainActor
enum Wecker {
    enum Status { case unavailable, unknown, allowed, denied }

    static var available: Bool {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) { return true }
        #endif
        return false
    }

    static var status: Status {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            switch AlarmManager.shared.authorizationState {
            case .authorized: return .allowed
            case .denied: return .denied
            default: return .unknown
            }
        }
        #endif
        return .unavailable
    }
    static var ready: Bool { status == .allowed }

    static func ask() async {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) { _ = try? await AlarmManager.shared.requestAuthorization() }
        #endif
    }

    /// Geplante Wecker: Kennung und Zeitpunkt.
    private static var planned: [(id: UUID, time: Date)] = []

    /// Ersetzt alle Wecker. Rückgabe: Termine, die nicht gestellt werden konnten.
    static func schedule(_ list: [Termin], _ p: Prefs, sound: (String, Int) async -> String?) async -> [Termin] {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            for a in (try? AlarmManager.shared.alarms) ?? [] where a.state != .alerting { try? AlarmManager.shared.cancel(id: a.id) }
            planned = []
            var failed: [Termin] = []
            for t in list {
                let sahur = t.art == .sahur
                let uri = sahur ? Sounds.sahur(p) : Sounds.adhanFor(p, t.prayer, Day(t.time, .current))
                let file = await sound(uri, sahur ? max(p.sahurVolume, 5) : p.volume(t.prayer))
                if !sahur && file == nil { failed.append(t); continue } // Lautstärke 0: stille Mitteilung statt Wecker
                let id = UUID()
                let title = sahur ? S.sahurAlarm[p.lang] : S.timeFor.f(p.lang, S.prayerNames[t.prayer][p.lang])
                if await set(id, t.time, title, file, stop: S.stop[p.lang],
                             snooze: sahur ? (S.snoozeFor.f(p.lang, p.sahurSnooze), p.sahurSnooze, t.imsak ?? t.time) : nil) {
                    planned.append((id, t.time))
                } else { failed.append(t) }
            }
            return failed
        }
        #endif
        return list
    }

    /// Ist die App gerade offen, spielt sie selbst – der System-Wecker wird kurz vorher abgestellt.
    static func silenceBefore(_ now: Date) {
        #if canImport(AlarmKit)
        if #available(iOS 26.0, *) {
            for a in planned where a.time > now && a.time.timeIntervalSince(now) <= 3 { try? AlarmManager.shared.cancel(id: a.id) }
            planned.removeAll { $0.time.timeIntervalSince(now) <= 3 }
        }
        #endif
    }

    #if canImport(AlarmKit)
    @available(iOS 26.0, *)
    struct Meta: AlarmMetadata {}

    @available(iOS 26.0, *)
    static func set(_ id: UUID, _ at: Date, _ title: String, _ file: String?, stop: String, snooze: (label: String, minutes: Int, imsak: Date)?) async -> Bool {
        let stopButton = AlarmButton(text: LocalizedStringResource(stringLiteral: stop), textColor: .white, systemImageName: "stop.fill")
        var second: AlarmButton?, intent: SchlummernIntent?
        if let s = snooze, at.addingTimeInterval(Double(s.minutes * 60)) < s.imsak {
            second = AlarmButton(text: LocalizedStringResource(stringLiteral: s.label), textColor: .white, systemImageName: "zzz")
            intent = SchlummernIntent(id: id, title: title, file: file, stop: stop, label: s.label, minutes: s.minutes, imsak: s.imsak)
        }
        let alert = AlarmPresentation.Alert(title: LocalizedStringResource(stringLiteral: title), stopButton: stopButton,
                                            secondaryButton: second, secondaryButtonBehavior: second == nil ? nil : .custom)
        let attributes = AlarmAttributes<Meta>(presentation: AlarmPresentation(alert: alert), tintColor: RGB("#D9B77C").c)
        let config = AlarmManager.AlarmConfiguration<Meta>.alarm(schedule: .fixed(at), attributes: attributes, secondaryIntent: intent,
                                                                sound: file.map { .named($0) } ?? .default)
        return (try? await AlarmManager.shared.schedule(id: id, configuration: config)) != nil
    }
    #endif
}

#if canImport(AlarmKit)
/// Schlummern-Knopf am Sahur-Wecker: klingelt nach den eingestellten Minuten erneut, höchstens bis Imsak.
@available(iOS 26.0, *)
struct SchlummernIntent: LiveActivityIntent {
    static let title: LocalizedStringResource = "Snooze"
    static let isDiscoverable = false
    @Parameter(title: "id") var id: String
    @Parameter(title: "title") var name: String
    @Parameter(title: "file") var file: String?
    @Parameter(title: "stop") var stop: String
    @Parameter(title: "label") var label: String
    @Parameter(title: "minutes") var minutes: Int
    @Parameter(title: "imsak") var imsak: Date

    init() {}
    init(id: UUID, title: String, file: String?, stop: String, label: String, minutes: Int, imsak: Date) {
        self.init()
        self.id = id.uuidString; name = title; self.file = file; self.stop = stop; self.label = label; self.minutes = minutes; self.imsak = imsak
    }

    func perform() async throws -> some IntentResult {
        if let old = UUID(uuidString: id) { try? AlarmManager.shared.stop(id: old) }
        let at = Date().addingTimeInterval(Double(minutes * 60))
        // auch für die geöffnete App merken, damit ein neues Planen das Schlummern nicht löscht
        if at < imsak { UserDefaults.standard.set([at.timeIntervalSince1970, imsak.timeIntervalSince1970], forKey: "snooze") }
        if at < imsak { _ = await Wecker.set(UUID(), at, name, file, stop: stop, snooze: (label, minutes, imsak)) }
        return .result()
    }
}
#endif
