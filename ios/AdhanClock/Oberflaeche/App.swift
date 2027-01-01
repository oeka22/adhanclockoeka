import SwiftUI
import UserNotifications
import BackgroundTasks

@main
struct AdhanClockApp: App {
    @UIApplicationDelegateAdaptor(AppStart.self) private var start
    var body: some Scene { WindowGroup { Wurzel() } }
}

/// Mitteilungen antippen, Auffüllen im Hintergrund.
final class AppStart: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    static let refreshId = "com.oeka.adhanclock.refresh"

    func application(_ app: UIApplication, didFinishLaunchingWithOptions o: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        BGTaskScheduler.shared.register(forTaskWithIdentifier: Self.refreshId, using: .main) { task in
            MainActor.assumeIsolated {
                Self.scheduleRefresh()
                let work = Task { @MainActor in
                    await Pflege.refreshSources()
                    await Planer.shared.replanNow()
                    task.setTaskCompleted(success: true)
                }
                task.expirationHandler = { work.cancel() }
            }
        }
        return true
    }

    static func scheduleRefresh() {
        let r = BGAppRefreshTaskRequest(identifier: refreshId)
        r.earliestBeginDate = Date().addingTimeInterval(12 * 3600)
        try? BGTaskScheduler.shared.submit(r)
    }

    /// Bei geöffneter App spielt sie selbst; nur Erinnerung und Tarawih erscheinen als Banner.
    func userNotificationCenter(_ c: UNUserNotificationCenter, willPresent n: UNNotification) async -> UNNotificationPresentationOptions {
        switch n.request.content.userInfo["art"] as? String {
        case "adhan", "sahur", "iftar": return []
        case "tarawih": return [.banner, .list]
        default: return [.banner, .list, .sound]
        }
    }

    func userNotificationCenter(_ c: UNUserNotificationCenter, didReceive r: UNNotificationResponse) async {
        let u = r.notification.request.content.userInfo
        guard let art = u["art"] as? String, let time = u["time"] as? Double else { return }
        let prayer = u["prayer"] as? Int ?? P.fajr, imsak = u["imsak"] as? Double
        await MainActor.run {
            let at = Date(timeIntervalSince1970: time), late = Date().timeIntervalSince(at)
            switch art {
            case "adhan":
                if late < 5 * 60 { Rufer.shared.startAdhan(prayer, at: at, offset: max(0, late)) } else { Navi.shared.path = [.dhikr(prayer)] }
            case "sahur":
                Planer.shared.sahurDone()
                if let i = imsak.map({ Date(timeIntervalSince1970: $0) }), Date() < i { Rufer.shared.ringSahur(imsak: i) }
            case "iftar": if late < Double(Prefs.shared.iftarMinutes * 60) { Rufer.shared.showIftar() }
            default: break
            }
        }
    }
}

/// Regelmäßige Aufgaben: Standort, eigene Quellen, Moschee-Kalender.
@MainActor
enum Pflege {
    static func refreshSources() async {
        let p = Prefs.shared
        await CustomSources.refreshStale(p)
        if p.useMosque, let c = MosqueCalendar.load(), -c.fetchedAt.timeIntervalSinceNow > 14 * 86_400 {
            if await MosqueCalendar.fetch(c.url, name: c.name) != nil { p.touch() }
        }
    }

    /// Standort übernehmen, wenn sich das Gerät deutlich (3 km) bewegt hat.
    static func followLocation(force: Bool = false) async -> Bool {
        let p = Prefs.shared
        if !force, !(p.autoLocation && Standort.shared.allowed) { return false }
        guard let l = await Standort.shared.locate() else { return false }
        let la = l.coordinate.latitude, lo = l.coordinate.longitude
        if !force, p.hasLocation, !p.place.isEmpty, Qibla.distanceKm(p.lat, p.lng, la, lo) < 3 { return true }
        p.lat = la; p.lng = lo
        if force { p.place = "" }
        if let n = await Standort.name(la, lo) { p.place = n }
        Planer.shared.replan()
        return true
    }
}

/// Sekunden- und Minutentakt. Nur Ansichten, die Sekunden zeigen, hören auf `Uhr`.
@MainActor
final class Uhr: ObservableObject {
    static let shared = Uhr()
    @Published private(set) var now = Date()
    let takt = Takt()
    private var timer: Timer?
    /// Nur zum Erstellen der Store-Bilder: feste Uhrzeit (Startargument „-demo_now“).
    private var shift: TimeInterval = 0

    @MainActor final class Takt: ObservableObject { @Published fileprivate(set) var minute = Date() }

    init() {
        #if DEBUG
        if let s = UserDefaults.standard.string(forKey: "demo_now"), let d = ISO8601DateFormatter().date(from: s) { shift = d.timeIntervalSinceNow }
        #endif
        now = Date().addingTimeInterval(shift)
        takt.minute = now
    }

    func start() {
        timer?.invalidate()
        let t = Timer(fire: Date(timeIntervalSince1970: ceil(Date().timeIntervalSince1970) + 0.01), interval: 1, repeats: true) { _ in
            MainActor.assumeIsolated { Uhr.shared.step() }
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
        takt.minute = Date().addingTimeInterval(shift)
        step()
    }
    func stop() { timer?.invalidate(); timer = nil }

    private func step() {
        now = Date().addingTimeInterval(shift)
        if Int(now.timeIntervalSince1970) / 60 != Int(takt.minute.timeIntervalSince1970) / 60 { takt.minute = now }
        if shift == 0 {
            Wecker.silenceBefore(now)
            Rufer.shared.tick(now)
        }
    }
}

enum Route: Hashable { case settings(Int), design(decor: Bool), dhikr(Int), guide(Int), qibla }

@MainActor
final class Navi: ObservableObject {
    static let shared = Navi()
    @Published var path: [Route] = []
    @Published private(set) var toast: String?
    private var clear: Task<Void, Never>?

    func open(_ r: Route) { path.append(r) }
    func back() { if !path.isEmpty { path.removeLast() } }
    /// Kurzer Hinweis unten am Bildschirm.
    func say(_ s: String) {
        toast = s
        clear?.cancel()
        clear = Task { try? await Task.sleep(nanoseconds: 3_500_000_000); if !Task.isCancelled { self.toast = nil } }
    }
}

struct Wurzel: View {
    @ObservedObject private var prefs = Prefs.shared
    @ObservedObject private var navi = Navi.shared
    @ObservedObject private var rufer = Rufer.shared
    @ObservedObject private var takt = Uhr.shared.takt
    @Environment(\.scenePhase) private var phase

    var body: some View {
        let look = Look(prefs, takt.minute)
        ZStack {
            NavigationStack(path: $navi.path) {
                Group { if prefs.setupDone { Startseite() } else { Einrichtung() } }
                    .toolbar(.hidden, for: .navigationBar)
                    .navigationDestination(for: Route.self) { r in
                        Group {
                            switch r {
                            case .settings(let p): Einstellungen(page: p)
                            case .design(let d): DesignSeite(toDecor: d)
                            case .dhikr(let p): DhikrSeite(prayer: p)
                            case .guide(let p): AnleitungSeite(prayer: p)
                            case .qibla: QiblaSeite()
                            }
                        }
                        .toolbar(.hidden, for: .navigationBar)
                    }
            }
            switch rufer.screen {
            case .none: EmptyView()
            case .bell: GlockenSchirm().transition(.opacity)
            case .iftar: RamadanSchirm(sahur: false).transition(.opacity)
            case .sahur: RamadanSchirm(sahur: true).transition(.opacity)
            case .picker: AdhkarWahl().transition(.opacity)
            }
            if let t = navi.toast {
                VStack {
                    Spacer()
                    Text(t).font(.system(size: 15, weight: .medium)).foregroundColor(look.cream.c).multilineTextAlignment(.center)
                        .padding(.horizontal, 20).padding(.vertical, 12)
                        .background(RoundedRectangle(cornerRadius: 18).fill(look.p.bgTop.c))
                        .overlay(RoundedRectangle(cornerRadius: 18).strokeBorder(look.gold.c, lineWidth: 1))
                        .padding(.horizontal, 24).padding(.bottom, 30)
                }
                .transition(.opacity)
                .allowsHitTesting(false)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: rufer.screen)
        .animation(.easeInOut(duration: 0.25), value: navi.toast)
        .environment(\.look, look)
        .environment(\.layoutDirection, look.rtl ? .rightToLeft : .leftToRight)
        .environment(\.locale, Locale(identifier: prefs.lang.rawValue))
        .environmentObject(prefs)
        .tint(look.gold.c)
        .preferredColorScheme(look.light ? .light : .dark)
        .background(look.p.bgTop.c.ignoresSafeArea())
        .onChange(of: phase) { p in if p == .active { activate() } else { leave(p) } }
        .onAppear {
            #if DEBUG
            demoRoute()
            #endif
        }
        .onChange(of: rufer.busy) { _ in keepAwake() }
        .onChange(of: prefs.keepScreenOn) { _ in keepAwake() }
    }

    private func keepAwake() { UIApplication.shared.isIdleTimerDisabled = prefs.keepScreenOn || rufer.busy }

    private func activate() {
        keepAwake()
        Uhr.shared.start()
        Planer.shared.replan()
        AppStart.scheduleRefresh()
        Task {
            _ = await Pflege.followLocation()
            await Pflege.refreshSources()
        }
    }
    private func leave(_ p: ScenePhase) {
        if p == .background { Uhr.shared.stop() }
        Dimmer.shared.reset()
    }

    #if DEBUG
    /// Für automatische Bilder: direkt eine Seite öffnen.
    private func demoRoute() {
        switch UserDefaults.standard.string(forKey: "demo_route") {
        case "settings": navi.path = [.settings(0)]
        case "adhan": navi.path = [.settings(3)]
        case "system": navi.path = [.settings(6)]
        case "ramadan": navi.path = [.settings(7)]
        case "display": navi.path = [.settings(1)]
        case "times": navi.path = [.settings(2)]
        case "adhkar": navi.path = [.settings(4)]
        case "content": navi.path = [.settings(5)]
        case "design": navi.path = [.design(decor: false)]
        case "dhikr": navi.path = [.dhikr(P.fajr)]
        case "guide": navi.path = [.guide(P.maghrib)]
        case "qibla": navi.path = [.qibla]
        case "bell": rufer.startAdhan(P.asr, at: Date())
        case "iftar": rufer.showIftar()
        case "sahur": rufer.ringSahur(imsak: Date().addingTimeInterval(45 * 60))
        case "picker": rufer.demoPicker()
        default: break
        }
    }
    #endif
}

/// Zurück-Wischen auch ohne Navigationsleiste.
extension UINavigationController: @retroactive UIGestureRecognizerDelegate {
    override open func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }
    public func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool { viewControllers.count > 1 }
}

/// Nachtmodus der Startseite: Helligkeit senken, beim Verlassen zurückgeben.
@MainActor
final class Dimmer {
    static let shared = Dimmer()
    static let veil = [0.55, 0.30, 0.0]
    private var before: CGFloat?

    static func inWindow(_ hour: Int, _ from: Int, _ to: Int) -> Bool {
        from == to ? false : from < to ? (from..<to).contains(hour) : hour >= from || hour < to
    }
    /// Stufe 0–2 oder nil (hell).
    static func level(_ p: Prefs, _ now: Date, busy: Bool) -> Int? {
        p.nightMode == 1 && !busy && inWindow(clockParts(now).h, p.nightFrom, p.nightTo) ? p.nightLevel : nil
    }
    func apply(_ level: Int?) {
        guard let level else { reset(); return }
        if before == nil { before = UIScreen.main.brightness }
        UIScreen.main.brightness = [0.01, 0.03, 0.10][level]
    }
    func reset() {
        if let b = before { UIScreen.main.brightness = b }
        before = nil
    }
}
