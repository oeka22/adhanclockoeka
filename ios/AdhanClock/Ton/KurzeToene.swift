import Foundation
import AVFoundation
import CryptoKit

/// iOS spielt in Mitteilungen und Weckern nur Töne bis 30 Sekunden. Diese Auszüge (29 s, sanft ausgeblendet,
/// mit der eingestellten Lautstärke) erzeugt die App selbst und legt sie in „Library/Sounds“ ab.
enum KurzeToene {
    static let maxSeconds = 29.0
    private(set) static var lastError: Error?
    static let dir: URL = {
        let u = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0].appendingPathComponent("Sounds", isDirectory: true)
        try? FileManager.default.createDirectory(at: u, withIntermediateDirectories: true)
        return u
    }()

    static func fileName(_ uri: String, _ volume: Int) -> String {
        let h = SHA256.hash(data: Data("\(uri)|\(volume)|1".utf8)).prefix(8).map { String(format: "%02x", $0) }.joined()
        return "k_\(h).caf"
    }

    /// Dateiname des Auszugs; wird bei Bedarf erzeugt. nil = nicht möglich.
    static func make(_ uri: String, volume: Int) -> String? {
        let name = fileName(uri, volume), out = dir.appendingPathComponent(name)
        if FileManager.default.fileExists(atPath: out.path) { return name }
        guard let src = Sounds.url(uri) else { return nil }
        let tmp = dir.appendingPathComponent("tmp_" + name)
        do {
            try render(src, tmp, gain: Sounds.gain(volume))
            try? FileManager.default.removeItem(at: out)
            try FileManager.default.moveItem(at: tmp, to: out)
            return name
        } catch {
            lastError = error
            try? FileManager.default.removeItem(at: tmp)
            return nil
        }
    }

    static func keepOnly(_ names: Set<String>) {
        for f in (try? FileManager.default.contentsOfDirectory(atPath: dir.path)) ?? [] where !names.contains(f) {
            try? FileManager.default.removeItem(at: dir.appendingPathComponent(f))
        }
    }

    private struct Failed: Error {}

    private static func render(_ src: URL, _ dst: URL, gain: Float) throws {
        let input = try AVAudioFile(forReading: src)
        guard let fmt = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: 22_050, channels: 1, interleaved: false),
              let conv = AVAudioConverter(from: input.processingFormat, to: fmt),
              let out = AVAudioPCMBuffer(pcmFormat: fmt, frameCapacity: 8192),
              let inBuf = AVAudioPCMBuffer(pcmFormat: input.processingFormat, frameCapacity: 8192) else { throw Failed() }
        conv.downmix = true
        let file = try AVAudioFile(forWriting: dst, settings: [
            AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: 22_050, AVNumberOfChannelsKey: 1,
            AVLinearPCMBitDepthKey: 16, AVLinearPCMIsFloatKey: false, AVLinearPCMIsBigEndianKey: false,
        ], commonFormat: .pcmFormatFloat32, interleaved: false)
        let total = Int(min(maxSeconds, Double(input.length) / input.processingFormat.sampleRate) * 22_050), fade = 2 * 22_050
        var done = 0
        while done < total {
            var err: NSError?
            out.frameLength = 0
            let st = conv.convert(to: out, error: &err) { _, status in
                inBuf.frameLength = 0
                if (try? input.read(into: inBuf)) == nil || inBuf.frameLength == 0 { status.pointee = .endOfStream; return nil }
                status.pointee = .haveData
                return inBuf
            }
            if let err { throw err }
            let n = min(Int(out.frameLength), total - done)
            if n == 0 { break }
            let d = out.floatChannelData![0]
            for i in 0..<n {
                let left = total - done - i
                d[i] *= gain * (left < fade ? Float(left) / Float(fade) : 1)
            }
            out.frameLength = AVAudioFrameCount(n)
            try file.write(from: out)
            done += n
            if st == .endOfStream { break }
        }
        if done == 0 { throw Failed() }
    }
}
