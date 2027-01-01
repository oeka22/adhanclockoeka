import Foundation

/// Berechnungsmethode. `adjust` = feste Korrekturen in Minuten je Zeit.
struct Method: Identifiable, Equatable {
    let id: String, label: String, fajr: Double, isha: Double
    var ishaMinutes = 0
    var adjust = [0, 0, 0, 0, 0, 0]

    static let all: [Method] = [
        Method(id: "diyanet", label: "Diyanet (Türkiye)", fajr: 18, isha: 17, adjust: [0, -7, 5, 4, 7, 0]),
        Method(id: "mwl", label: "Muslim World League", fajr: 18, isha: 17),
        Method(id: "isna", label: "ISNA (Nordamerika)", fajr: 15, isha: 15),
        Method(id: "egypt", label: "Egyptian General Authority", fajr: 19.5, isha: 17.5),
        Method(id: "makkah", label: "Umm al-Qura (Makkah)", fajr: 18.5, isha: 0, ishaMinutes: 90),
        Method(id: "karachi", label: "University of Karachi", fajr: 18, isha: 18),
        Method(id: "uoif", label: "UOIF (Frankreich, 12°)", fajr: 12, isha: 12),
    ]
    static func byId(_ id: String) -> Method { all.first { $0.id == id } ?? all[0] }
}

/// Regel für hohe Breiten (in Deutschland im Sommer wichtig).
enum HighLatRule: String, CaseIterable {
    case angle, middle, seventh, none
}

struct CalcParams {
    var method: Method
    var hanafiAsr: Bool
    var highLat: HighLatRule
    /// Zusätzliche Benutzer-Korrektur in Minuten für jede der 6 Zeiten.
    var userOffsets: [Int]
}

/// Astronomische Berechnung der Gebetszeiten (PrayTimes.org-Algorithmus, rein offline) – identisch zur Android-App.
enum PrayTimes {
    private static func dsin(_ d: Double) -> Double { sin(d * .pi / 180) }
    private static func dcos(_ d: Double) -> Double { cos(d * .pi / 180) }
    private static func dtan(_ d: Double) -> Double { tan(d * .pi / 180) }
    private static func deg(_ r: Double) -> Double { r * 180 / .pi }
    private static func fix(_ a: Double, _ b: Double) -> Double {
        let r = a - b * floor(a / b)
        return r < 0 ? r + b : r
    }
    private static func timeDiff(_ a: Double, _ b: Double) -> Double { fix(b - a, 24) }

    private static func julian(_ year: Int, _ month: Int, _ day: Int) -> Double {
        var y = Double(year), m = Double(month)
        if m <= 2 { y -= 1; m += 12 }
        let a = floor(y / 100)
        let b = 2 - a + floor(a / 4)
        return floor(365.25 * (y + 4716)) + floor(30.6001 * (m + 1)) + Double(day) + b - 1524.5
    }

    private static func sunPosition(_ jd: Double) -> (decl: Double, eqt: Double) {
        let d = jd - 2_451_545.0
        let g = fix(357.529 + 0.98560028 * d, 360)
        let q = fix(280.459 + 0.98564736 * d, 360)
        let l = fix(q + 1.915 * dsin(g) + 0.020 * dsin(2 * g), 360)
        let e = 23.439 - 0.00000036 * d
        let ra = fix(deg(atan2(dcos(e) * dsin(l), dcos(l))) / 15, 24)
        return (deg(asin(dsin(e) * dsin(l))), q / 15 - ra)
    }

    /// Die sechs Zeiten für einen Tag, auf volle Minuten gerundet.
    static func compute(_ day: Day, lat: Double, lng: Double, zone: TimeZone, _ p: CalcParams) -> [Date] {
        let tzHours = Double(zone.secondsFromGMT(for: day.at(minutes: 720, zone))) / 3600
        let c = day.ymd
        let jDate = julian(c.year, c.month, c.day) - lng / (15 * 24)

        func midDay(_ time: Double) -> Double { fix(12 - sunPosition(jDate + time).eqt, 24) }
        func sunAngleTime(_ angle: Double, _ time: Double, ccw: Bool = false) -> Double {
            let decl = sunPosition(jDate + time).decl
            let t = deg(acos((-dsin(angle) - dsin(decl) * dsin(lat)) / (dcos(decl) * dcos(lat)))) / 15
            return midDay(time) + (ccw ? -t : t)
        }
        func asrTime(_ factor: Double, _ time: Double) -> Double {
            let decl = sunPosition(jDate + time).decl
            return sunAngleTime(-deg(atan(1 / (factor + dtan(abs(lat - decl))))), time)
        }

        let m = p.method
        let shift = tzHours - lng / 15
        var fajr = sunAngleTime(m.fajr, 5.0 / 24, ccw: true) + shift
        let sunrise = sunAngleTime(0.833, 6.0 / 24, ccw: true) + shift
        let dhuhr = midDay(12.0 / 24) + shift
        let asr = asrTime(p.hanafiAsr ? 2 : 1, 13.0 / 24) + shift
        let sunset = sunAngleTime(0.833, 18.0 / 24) + shift
        var isha = m.ishaMinutes > 0 ? Double.nan : sunAngleTime(m.isha, 18.0 / 24) + shift

        if p.highLat != .none {
            let night = timeDiff(sunset, sunrise)
            func portion(_ angle: Double) -> Double {
                switch p.highLat {
                case .angle: return night * angle / 60
                case .seventh: return night / 7
                default: return night * 0.5
                }
            }
            let fp = portion(m.fajr)
            if fajr.isNaN || timeDiff(fajr, sunrise) > fp { fajr = sunrise - fp }
            if m.ishaMinutes == 0 {
                let ip = portion(m.isha)
                if isha.isNaN || timeDiff(sunset, isha) > ip { isha = sunset + ip }
            }
        }
        if m.ishaMinutes > 0 { isha = sunset + Double(m.ishaMinutes) / 60 }

        let hours = [fajr, sunrise, dhuhr, asr, sunset, isha]
        return P.all.map { i in
            let total = hours[i] * 60 + Double(m.adjust[i] + p.userOffsets[i])
            return day.at(minutes: total.isNaN ? 0 : Int(floor(total + 0.5)), zone)
        }
    }
}

/// Gebetsrichtung zur Kaaba.
enum Qibla {
    static let kaabaLat = 21.422487, kaabaLng = 39.826206
    private static func rad(_ d: Double) -> Double { d * .pi / 180 }

    /// Grad ab geografisch Nord, im Uhrzeigersinn.
    static func bearing(_ lat: Double, _ lng: Double) -> Double {
        let p1 = rad(lat), p2 = rad(kaabaLat), dl = rad(kaabaLng - lng)
        let b = atan2(sin(dl), cos(p1) * tan(p2) - sin(p1) * cos(dl)) * 180 / .pi
        return (b + 360).truncatingRemainder(dividingBy: 360)
    }

    static func distanceKm(_ lat: Double, _ lng: Double, _ lat2: Double = kaabaLat, _ lng2: Double = kaabaLng) -> Double {
        let a = pow(sin(rad(lat2 - lat) / 2), 2) + cos(rad(lat)) * cos(rad(lat2)) * pow(sin(rad(lng2 - lng) / 2), 2)
        return 2 * 6371 * asin(min(1, sqrt(a)))
    }
}
