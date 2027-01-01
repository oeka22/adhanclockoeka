import Foundation
import AVFoundation
import MediaPlayer
import UIKit

/// Spielt Gebetsruf, Adhkar, Sahur-Wecker und Hinweistöne ab und bestimmt, welcher Vollbild-Schirm gezeigt wird.
@MainActor
final class Rufer: NSObject, ObservableObject {
    static let shared = Rufer()

    enum Phase { case none, adhan, adhkar, sahur, chime, preview }
    enum Screen { case none, bell, iftar, sahur, picker }

    @Published private(set) var phase = Phase.none
    @Published var screen = Screen.none
    @Published private(set) var claps = 0
    @Published private(set) var clapActive = false
    @Published private(set) var previewUri: String?
    private(set) var prayer = P.dhuhr
    private(set) var imsakAt = Date()
    private(set) var screenUntil = Date.distantFuture
    private(set) var playingTitle = ""

    private let prefs = Prefs.shared
    private var player: AVAudioPlayer?
    private var startedAt = Date()
    private var day = Day(epoch: 0)
    private var timers: [Timer] = []
    private var clap: Klatschen?

    /// Läuft ein Gebetsruf oder Adhkar?
    var playing: Bool { phase == .adhan || phase == .adhkar }
    /// Muss der Bildschirm anbleiben?
    var busy: Bool { playing || phase == .sahur || screen != .none }
    var remaining: TimeInterval { player.map { max(0, $0.duration - $0.currentTime) } ?? 0 }

    private override init() {
        super.init()
        let rc = MPRemoteCommandCenter.shared()
        for c in [rc.stopCommand, rc.pauseCommand, rc.togglePlayPauseCommand] {
            c.addTarget { [weak self] _ in Task { @MainActor in self?.stop("notification") }; return .success }
        }
        NotificationCenter.default.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) { n in
            let raw = n.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt ?? 0
            guard AVAudioSession.InterruptionType(rawValue: raw) == .ended else { return }
            MainActor.assumeIsolated { _ = Rufer.shared.player?.play() } // nach einem Anruf weiter
        }
    }

    // MARK: Gebetsruf

    /// `at` = Gebetszeit. Wer die Mitteilung antippt, hört ab der passenden Stelle weiter.
    func startAdhan(_ prayer: Int, at: Date, offset: TimeInterval = 0) {
        begin()
        self.prayer = prayer
        day = Day(at, .current)
        phase = .adhan
        let uri = Sounds.adhanFor(prefs, prayer, day), tone = uri == Sounds.alarmTone
        guard play(uri, gain: Sounds.gain(prefs.volume(prayer)), loop: tone, offset: offset) else { end("error"); return }
        after(tone ? 30 : 7 * 60) { $0.end(tone ? "tone" : "max") }
        let iftar = prayer == P.maghrib && prefs.iftarOn && Ramadan.active(prefs, day)
        show(iftar ? .iftar : .bell)
        nowPlaying(S.timeFor.f(prefs.lang, S.prayerNames[prayer][prefs.lang]))
        startClap(prefs.clapToStop)
    }

    private func show(_ s: Screen) {
        screen = s
        screenUntil = Date().addingTimeInterval(s == .iftar ? Double(prefs.iftarMinutes * 60) : s == .picker ? 30 : 40)
    }
    func showIftar() { show(.iftar) }
    #if DEBUG
    func demoPicker() { prayer = P.fajr; show(.picker) }
    #endif

    /// Knopf, Klatschen oder Sperrbildschirm.
    func stop(_ reason: String = "button") {
        switch phase {
        case .adhan, .adhkar: end(reason)
        case .none: break
        default: finish()
        }
    }

    /// Ende eines Abschnitts. Nach Fajr und Maghrib folgt – falls eingestellt – das Adhkar.
    private func end(_ reason: String) {
        guard phase == .adhan else { finish(); return }
        prefs.lastAdhanEnd = "\(reason)|\(Int(Date().timeIntervalSince(startedAt)))|\(Int(Date().timeIntervalSince1970 * 1000))"
        let byUser = ["button", "clap", "notification"].contains(reason)
        if prefs.adhkarMode == 1, reason != "error", !byUser || prefs.adhkarAfterStop, let uri = Sounds.adhkarFor(prefs, prayer, day) {
            startAdhkar(uri, prayer: prayer)
            return
        }
        let pick = prefs.adhkarMode == 2 && (prayer == P.fajr || prayer == P.maghrib)
        finish()
        if pick { show(.picker) }
    }

    func startAdhkar(_ uri: String, prayer: Int) {
        begin()
        self.prayer = prayer
        phase = .adhkar
        playingTitle = Sounds.name(prefs, uri) ?? ""
        guard play(uri, gain: Sounds.gain(prefs.adhkarVolume(prayer == P.fajr ? 0 : 1)), loop: false) else { finish(); return }
        nowPlaying(S.adhkarPlaying[prefs.lang])
        startClap(prefs.clapToStop)
    }

    /// Im Auswahl-Fenster angetippt: Es bleibt als Wiedergabe-Ansicht stehen.
    func pick(_ uri: String) {
        startAdhkar(uri, prayer: prayer)
        if phase == .adhkar { screen = .picker; screenUntil = .distantFuture }
    }

    // MARK: Sahur und Hinweise

    func ringSahur(imsak: Date) {
        if playing { return }
        begin()
        imsakAt = imsak
        phase = .sahur
        guard play(Sounds.sahur(prefs), gain: Sounds.gain(prefs.sahurVolume), loop: true, quiet: prefs.sahurGradual) else { finish(); return }
        if prefs.sahurGradual { player?.setVolume(Sounds.gain(prefs.sahurVolume), fadeDuration: 60) }
        after(10 * 60) { $0.finish() }
        screen = .sahur
        screenUntil = .distantFuture
        nowPlaying(S.sahurRinging[prefs.lang])
        startClap(prefs.sahurClap)
    }

    var canSnooze: Bool { Date().addingTimeInterval(Double(prefs.sahurSnooze * 60)) < imsakAt }
    func snooze() {
        if canSnooze { Planer.shared.snooze(until: Date().addingTimeInterval(Double(prefs.sahurSnooze * 60)), imsak: imsakAt) }
        finish()
    }

    func chime() {
        if phase != .none && phase != .preview { return }
        begin()
        phase = .chime
        if !play(Sounds.chime, gain: Sounds.gain(prefs.tarawihVolume), loop: false) { finish() }
    }

    func preview(_ uri: String?, volume: Int = 80) {
        if phase != .none && phase != .preview { return }
        begin()
        guard let uri else { finish(); return }
        phase = .preview
        previewUri = uri
        if !play(uri, gain: Sounds.gain(volume), loop: false) { finish() }
    }

    // MARK: Technik

    /// Räumt den vorherigen Ton auf, bevor ein neuer beginnt.
    private func begin() {
        timers.forEach { $0.invalidate() }
        timers = []
        player?.delegate = nil
        player?.stop()
        player = nil
        clap?.stop()
        clap = nil
        clapActive = false
        claps = 0
        previewUri = nil
        startedAt = Date()
        if screen != .iftar && screen != .picker { screen = .none }
    }

    private func finish() {
        begin()
        phase = .none
        if screen == .picker { screen = .none }
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private func after(_ s: TimeInterval, _ f: @escaping (Rufer) -> Void) {
        timers.append(Timer.scheduledTimer(withTimeInterval: s, repeats: false) { [weak self] _ in
            MainActor.assumeIsolated { if let self { f(self) } }
        })
    }

    private func play(_ uri: String, gain: Float, loop: Bool, offset: TimeInterval = 0, quiet: Bool = false) -> Bool {
        let s = AVAudioSession.sharedInstance()
        let wantsClap = phase == .sahur ? prefs.sahurClap : playing && prefs.clapToStop
        do {
            if wantsClap && Klatschen.allowed {
                try s.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetoothA2DP, .allowAirPlay])
            } else { try s.setCategory(.playback, mode: .default) }
            try s.setActive(true)
            guard let url = Sounds.url(uri) else { return false }
            let p = try AVAudioPlayer(contentsOf: url)
            p.numberOfLoops = loop ? -1 : 0
            p.volume = quiet ? gain * 0.08 : gain
            p.delegate = self
            if offset > 1, offset < p.duration { p.currentTime = offset }
            player = p
            return p.play()
        } catch { return false }
    }

    private func startClap(_ wanted: Bool) {
        guard wanted, Klatschen.allowed else { return }
        let c = Klatschen { [weak self] e in
            MainActor.assumeIsolated {
                guard let self, self.clapActive else { return }
                switch e {
                case .count(let n): self.claps = n
                case .triple: self.stop("clap")
                }
            }
        }
        clapActive = c.start()
        clap = clapActive ? c : nil
    }

    private func nowPlaying(_ title: String) {
        MPNowPlayingInfoCenter.default().nowPlayingInfo = [
            MPMediaItemPropertyTitle: title, MPMediaItemPropertyArtist: "Adhan-Clock-oeka",
            MPMediaItemPropertyPlaybackDuration: player?.numberOfLoops == 0 ? player?.duration ?? 0 : 0,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: player?.currentTime ?? 0, MPNowPlayingInfoPropertyPlaybackRate: 1,
        ]
    }

    // MARK: Uhr

    private var lastTick = Date()

    /// Jede Sekunde, solange die App sichtbar ist.
    func tick(_ now: Date) {
        if screen != .none && now >= screenUntil { screen = .none }
        // nach einer Pause (App war im Hintergrund) nur ganz frische Ereignisse nachholen
        let from = max(lastTick, now.addingTimeInterval(-20))
        lastTick = now
        for t in Planer.shared.termine where t.time > from && t.time <= now { fire(t) }
    }

    private func fire(_ t: Termin) {
        switch t.art {
        case .adhan: startAdhan(t.prayer, at: t.time)
        case .sahur: if let i = t.imsak, Date() < i { ringSahur(imsak: i) }
        case .iftar: showIftar()
        case .tarawih: if prefs.tarawihSound { chime() }
        case .reminder: break // die Mitteilung genügt
        }
    }
}

extension Rufer: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        let id = ObjectIdentifier(player)
        Task { @MainActor in
            guard let p = self.player, ObjectIdentifier(p) == id else { return }
            self.end(flag ? "end" : "error")
        }
    }
}
