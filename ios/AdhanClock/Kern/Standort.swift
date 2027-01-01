import Foundation
import CoreLocation
import UIKit

/// Standort (grobe Ortung reicht) und Ortsnamen.
@MainActor
final class Standort: NSObject, CLLocationManagerDelegate {
    static let shared = Standort()
    private let lm = CLLocationManager()
    private var waiting: [CheckedContinuation<CLLocation?, Never>] = []

    override init() {
        super.init()
        lm.delegate = self
        lm.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    var allowed: Bool { lm.authorizationStatus == .authorizedWhenInUse || lm.authorizationStatus == .authorizedAlways }
    var denied: Bool { lm.authorizationStatus == .denied || lm.authorizationStatus == .restricted }

    /// Fragt bei Bedarf nach der Erlaubnis und liefert einen Standort oder nil.
    func locate() async -> CLLocation? {
        if denied { return nil }
        if let l = lm.location, allowed, -l.timestamp.timeIntervalSinceNow < 1800 { return l }
        return await withCheckedContinuation { c in
            waiting.append(c)
            guard waiting.count == 1 else { return }
            if allowed { lm.requestLocation() } else { lm.requestWhenInUseAuthorization() }
        }
    }

    private func finish(_ l: CLLocation?) {
        let w = waiting
        waiting = []
        w.forEach { $0.resume(returning: l) }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ m: CLLocationManager) {
        Task { @MainActor in
            guard !self.waiting.isEmpty else { return }
            if self.allowed { self.lm.requestLocation() } else if self.denied { self.finish(nil) }
        }
    }
    nonisolated func locationManager(_ m: CLLocationManager, didUpdateLocations l: [CLLocation]) {
        Task { @MainActor in self.finish(l.last) }
    }
    nonisolated func locationManager(_ m: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in self.finish(self.lm.location) }
    }

    // MARK: Ortsnamen

    struct Place: Identifiable { let id = UUID(); let name: String, lat: Double, lng: Double }

    nonisolated static func label(_ p: CLPlacemark) -> String {
        [p.locality ?? p.subAdministrativeArea ?? p.administrativeArea ?? p.name, p.country]
            .compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: ", ")
    }
    nonisolated static func name(_ lat: Double, _ lng: Double) async -> String? {
        (try? await CLGeocoder().reverseGeocodeLocation(CLLocation(latitude: lat, longitude: lng)))?.first.map(label)
    }
    nonisolated static func country(_ lat: Double, _ lng: Double) async -> String? {
        (try? await CLGeocoder().reverseGeocodeLocation(CLLocation(latitude: lat, longitude: lng)))?.first?.isoCountryCode
    }
    nonisolated static func search(_ q: String) async -> [Place] {
        let list = (try? await CLGeocoder().geocodeAddressString(q)) ?? []
        return list.prefix(5).compactMap { p in
            p.location.map { Place(name: label(p), lat: $0.coordinate.latitude, lng: $0.coordinate.longitude) }
        }
    }
}
