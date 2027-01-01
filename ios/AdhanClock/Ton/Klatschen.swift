import Foundation
import AVFoundation

/// Erkennt drei Klatscher: sehr kurze, plötzliche Spitzen, die sofort wieder abklingen.
/// Der laufende Gebetsruf wird in den ersten zwei Sekunden als Grundpegel gelernt.
struct KlatschLogik {
    enum Event: Equatable { case count(Int), triple }
    private var start: Double?
    private var background = 0.0, warm = 0.0, prev = 0.0
    private var cand = 0.0, candAt = 0.0, candFrames = 0, candMin = Double.infinity
    private var claps: [Double] = []

    /// Ein Block von ca. 32 ms: Spitzenwert und Effektivwert (0–32767), Zeit in Sekunden.
    mutating func feed(peak: Double, rms: Double, at now: Double) -> [Event] {
        var out: [Event] = []
        if start == nil { start = now }
        if now - start! < 2 {
            warm += 1
            background += (rms - background) / warm
            prev = rms
            return out
        }
        if cand > 0 {
            candMin = min(candMin, rms)
            candFrames += 1
            if candFrames >= 3 {
                if candMin < cand * 0.5 {
                    if let l = claps.last, candAt - l > 1.3 { claps = [] }
                    if claps.isEmpty || candAt - claps.last! >= 0.2 {
                        claps.append(candAt)
                        out.append(.count(min(claps.count, 3)))
                        if claps.count >= 3 { out.append(.triple); claps = [] }
                    }
                }
                cand = 0
            }
        } else if peak > 12_000, rms > max(background, 200) * 4.5, rms > prev * 3 {
            cand = rms; candAt = now; candFrames = 0; candMin = .infinity
        }
        if let l = claps.last, now - l > 1.3, cand == 0 { claps = []; out.append(.count(0)) }
        background = background * 0.97 + min(rms, background * 2.5 + 50) * 0.03
        prev = rms
        return out
    }
}

/// Hört über das Mikrofon zu, nur solange ein Ton läuft. Nichts wird gespeichert.
final class Klatschen {
    private let engine = AVAudioEngine()
    private var logic = KlatschLogik()
    private var rest: [Float] = []
    private var time = 0.0
    private let onEvent: (KlatschLogik.Event) -> Void
    init(_ onEvent: @escaping (KlatschLogik.Event) -> Void) { self.onEvent = onEvent }

    static var allowed: Bool { AVAudioSession.sharedInstance().recordPermission == .granted }
    static var denied: Bool { AVAudioSession.sharedInstance().recordPermission == .denied }
    static func ask() async -> Bool {
        await withCheckedContinuation { c in AVAudioSession.sharedInstance().requestRecordPermission { c.resume(returning: $0) } }
    }

    func start() -> Bool {
        let input = engine.inputNode, fmt = input.outputFormat(forBus: 0)
        guard fmt.sampleRate > 0, fmt.channelCount > 0 else { return false }
        let frame = Int(fmt.sampleRate * 0.032)
        input.installTap(onBus: 0, bufferSize: 2048, format: fmt) { [weak self] buf, _ in
            guard let self, let d = buf.floatChannelData?[0] else { return }
            self.rest.append(contentsOf: UnsafeBufferPointer(start: d, count: Int(buf.frameLength)))
            var i = 0
            while self.rest.count - i >= frame {
                var peak = 0.0, sum = 0.0
                for j in i..<(i + frame) { let v = Double(abs(self.rest[j])) * 32_767; peak = max(peak, v); sum += v * v }
                i += frame
                self.time += 0.032
                for e in self.logic.feed(peak: peak, rms: (sum / Double(frame)).squareRoot(), at: self.time) {
                    DispatchQueue.main.async { self.onEvent(e) }
                }
            }
            self.rest.removeFirst(i)
        }
        do { engine.prepare(); try engine.start(); return true } catch { input.removeTap(onBus: 0); return false }
    }

    func stop() {
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
    }
}
