import Foundation
import Combine

/// Alle Einstellungen der App. Schlüssel und Standardwerte wie in der Android-App.
final class Prefs: ObservableObject {
    static let shared = Prefs(.standard)

    let ud: UserDefaults
    /// Zählt jede Änderung, damit berechnete Anzeigen wissen, wann sie veraltet sind.
    private(set) var revision = 0
    init(_ ud: UserDefaults) { self.ud = ud }

    private func has(_ k: String) -> Bool { ud.object(forKey: k) != nil }
    private func bool(_ k: String, _ d: Bool) -> Bool { has(k) ? ud.bool(forKey: k) : d }
    private func int(_ k: String, _ d: Int) -> Int { has(k) ? ud.integer(forKey: k) : d }
    private func str(_ k: String, _ d: String) -> String { ud.string(forKey: k) ?? d }
    private func put(_ k: String, _ v: Any?) {
        objectWillChange.send()
        revision += 1
        ud.set(v, forKey: k)
    }
    /// Anzeige neu aufbauen, ohne dass sich eine Einstellung geändert hat (z. B. neuer Moschee-Kalender).
    func touch() { objectWillChange.send(); revision += 1 }

    // MARK: Standort
    var hasLocation: Bool { has("lat") && has("lng") }
    var lat: Double { get { has("lat") ? ud.double(forKey: "lat") : 52.52 } set { put("lat", newValue) } }
    var lng: Double { get { has("lng") ? ud.double(forKey: "lng") : 13.405 } set { put("lng", newValue) } }
    var place: String { get { str("place", "") } set { put("place", newValue) } }
    /// Standort bei jedem Öffnen automatisch aktualisieren.
    var autoLocation: Bool { get { bool("auto_loc", true) } set { put("auto_loc", newValue) } }

    // MARK: Berechnung
    var method: Method { get { Method.byId(str("method", "diyanet")) } set { put("method", newValue.id) } }
    var hanafiAsr: Bool { get { bool("hanafi", false) } set { put("hanafi", newValue) } }
    var highLat: HighLatRule { get { HighLatRule(rawValue: str("highlat", "angle")) ?? .angle } set { put("highlat", newValue.rawValue) } }
    func offset(_ i: Int) -> Int { int("offset_\(i)", 0) }
    func setOffset(_ i: Int, _ v: Int) { put("offset_\(i)", v) }
    /// Zeiten aus dem Kalender einer Moschee statt Berechnung.
    var useMosque: Bool { get { bool("use_mosque", false) } set { put("use_mosque", newValue) } }
    var hijriOffset: Int { get { int("hijri_offset", 0) } set { put("hijri_offset", newValue) } }

    /// Gebetszeiten: Moschee-Kalender (falls gewählt und vorhanden), sonst Berechnung.
    func times(_ day: Day, _ zone: TimeZone = .current) -> [Date] {
        if useMosque, let t = MosqueCalendar.times(day, zone) { return t }
        return PrayTimes.compute(day, lat: lat, lng: lng, zone: zone,
                                 CalcParams(method: method, hanafiAsr: hanafiAsr, highLat: highLat, userOffsets: P.all.map(offset)))
    }

    // MARK: Gebetsruf
    func adhanEnabled(_ i: Int) -> Bool { i != P.sunrise && bool("adhan_\(i)", true) }
    func setAdhanEnabled(_ i: Int, _ v: Bool) { put("adhan_\(i)", v) }
    /// Standard-Gebetsruf für alle Gebete; leer = Weckton der App.
    var adhanUri: String? {
        get { let s = str("adhan_uri", "builtin:adhan_mustafa_oezcan"); return s.isEmpty ? nil : s }
        set { put("adhan_uri", newValue ?? "") }
    }
    func prayerUri(_ i: Int) -> String? { ud.string(forKey: "adhan_uri_\(i)") }
    func setPrayerUri(_ i: Int, _ v: String?) { put("adhan_uri_\(i)", v) }
    func volume(_ i: Int) -> Int { int("volume_\(i)", 80) }
    func setVolume(_ i: Int, _ v: Int) { put("volume_\(i)", min(100, max(0, v))) }
    var adhanRandom: Bool { get { bool("adhan_random", false) } set { put("adhan_random", newValue) } }
    var reminderMinutes: Int { get { int("reminder_min", 0) } set { put("reminder_min", newValue) } }
    var clapToStop: Bool { get { bool("clap_stop", false) } set { put("clap_stop", newValue) } }
    var lastAdhanEnd: String { get { str("last_adhan_end", "") } set { put("last_adhan_end", newValue) } }
    /// Gebetsruf bei geschlossener App als System-Wecker (iOS 26, auch bei Stummschaltung).
    var adhanAsAlarm: Bool { get { bool("adhan_as_alarm", false) } set { put("adhan_as_alarm", newValue) } }

    // MARK: Adhkar
    func adhkarUri(_ k: Int) -> String? { ud.string(forKey: "adhkar_uri_\(k)") }
    func setAdhkarUri(_ k: Int, _ v: String?) { put("adhkar_uri_\(k)", v) }
    /// 0 = aus, 1 = automatisch im Anschluss, 2 = Auswahl-Fenster.
    var adhkarMode: Int { get { int("adhkar_mode", 0) } set { put("adhkar_mode", newValue) } }
    var adhkarAfterStop: Bool { get { bool("adhkar_after_stop", true) } set { put("adhkar_after_stop", newValue) } }
    var adhkarRandom: Bool { get { bool("adhkar_random", false) } set { put("adhkar_random", newValue) } }
    func adhkarVolume(_ k: Int) -> Int { int("adhkar_volume_\(k)", 80) }
    func setAdhkarVolume(_ k: Int, _ v: Int) { put("adhkar_volume_\(k)", min(100, max(0, v))) }
    var adhkarHelp: Bool { get { bool("adhkar_help", true) } set { put("adhkar_help", newValue) } }

    // MARK: Anzeige
    var lang: Lang {
        get {
            if let l = Lang(rawValue: str("lang", "")) { return l }
            // Erststart: Sprache des Geräts, falls die App sie kennt
            let code = String((Locale.preferredLanguages.first ?? "de").prefix(2))
            return Lang(rawValue: code) ?? .en
        }
        set { put("lang", newValue.rawValue) }
    }
    var mainScale: Int { get { min(2, max(0, int("main_scale", 1))) } set { put("main_scale", newValue) } }
    var mainFactor: CGFloat { [1, 1.3, 1.6][mainScale] }
    var skin: String { get { str("skin", "mash_black") } set { put("skin", newValue) } }
    var dayNightOn: Bool { get { bool("day_night", false) } set { put("day_night", newValue) } }
    var daySkin: String { get { str("day_skin", "mash_white") } set { put("day_skin", newValue) } }
    var nightSkin: String { get { str("night_skin", "mash_black") } set { put("night_skin", newValue) } }
    var theme: AppTheme { get { AppTheme.byId(str("theme", "night")) } set { put("theme", newValue.id) } }
    var style: AppStyle { get { AppStyle(rawValue: str("style", "classic")) ?? .classic } set { put("style", newValue.rawValue) } }
    /// Das jetzt gültige Design (berücksichtigt den Tag/Nacht-Wechsel).
    func activeSkin(_ now: Date, _ zone: TimeZone = .current) -> String {
        guard dayNightOn else { return skin }
        let t = times(Day(now, zone), zone)
        return now >= t[P.fajr] && now < t[P.maghrib] ? daySkin : nightSkin
    }
    var hadithSize: Int { get { min(4, max(0, int("hadith_size5", 3))) } set { put("hadith_size5", newValue) } }
    var hadithFactor: CGFloat { [0.7, 0.8, 0.9, 1, 1.15][hadithSize] }
    /// Knöpfe auf der Startseite: 0 immer sichtbar, 1 bei Berührung (10 s).
    var buttonsMode: Int { get { int("buttons_mode", 0) } set { put("buttons_mode", newValue) } }
    /// Groß in der Mitte: 0 Restzeit, 1 Gebetszeit, 2 Uhrzeit.
    var ringBig: Int { get { min(2, max(0, int("ring_big", 0))) } set { put("ring_big", newValue) } }
    /// Arabische Schrift zusätzlich anzeigen – bei Sprache Arabisch immer aus.
    var showArabic: Bool { get { lang != .ar && bool("arabic", true) } set { put("arabic", newValue) } }
    var showTranslit: Bool { get { bool("translit", true) } set { put("translit", newValue) } }
    var keepScreenOn: Bool { get { bool("keep_on", false) } set { put("keep_on", newValue) } }
    /// Nachtmodus: 0 = aus, 1 = nach Uhrzeit.
    var nightMode: Int { get { min(1, max(0, int("night_mode", 0))) } set { put("night_mode", newValue) } }
    var nightFrom: Int { get { int("night_from", 22) } set { put("night_from", newValue) } }
    var nightTo: Int { get { int("night_to", 6) } set { put("night_to", newValue) } }
    var nightLevel: Int { get { min(2, max(0, int("night_level", 1))) } set { put("night_level", newValue) } }
    var setupDone: Bool { get { bool("setup_done", false) } set { put("setup_done", newValue) } }

    // MARK: Quellen
    func sourceDeleted(_ s: Src) -> Bool { bool("src_deleted_\(s.id)", false) }
    func setSourceDeleted(_ s: Src, _ v: Bool) { put("src_deleted_\(s.id)", v) }
    func sourceEnabled(_ s: Src) -> Bool { !sourceDeleted(s) && bool("src_\(s.id)", true) }
    func setSourceEnabled(_ s: Src, _ v: Bool) { put("src_\(s.id)", v) }
    /// Ein Inhalt wird verwendet, wenn mindestens eine seiner Quellen aktiv ist.
    func allowed(_ source: String) -> Bool {
        let list = Src.parse(source)
        return list.isEmpty || list.contains(where: sourceEnabled)
    }

    // MARK: Ramadan
    /// 0 = automatisch nach Hijri-Kalender, 1 = immer an, 2 = aus.
    var ramadanMode: Int { get { int("ramadan_mode", 0) } set { put("ramadan_mode", newValue) } }
    func ramadanShift(_ year: Int) -> Int { int("ramadan_shift_\(year)", 0) }
    func setRamadanShift(_ year: Int, _ v: Int) { put("ramadan_shift_\(year)", min(2, max(-2, v))) }
    var ramadanHeader: Bool { get { bool("ramadan_header", true) } set { put("ramadan_header", newValue) } }
    /// 0 immer, 1 nur die letzten 2 Stunden, 2 aus.
    var ramadanCountdown: Int { get { int("ramadan_countdown", 0) } set { put("ramadan_countdown", newValue) } }
    var ramadanRest: Bool { get { bool("ramadan_rest", true) } set { put("ramadan_rest", newValue) } }
    var imsakMinutes: Int { get { int("imsak_minutes", 0) } set { put("imsak_minutes", newValue) } }
    var sahurOn: Bool { get { bool("sahur_on", true) } set { put("sahur_on", newValue) } }
    var sahurMinutes: Int { get { int("sahur_minutes", 45) } set { put("sahur_minutes", newValue) } }
    var sahurUri: String? { get { ud.string(forKey: "sahur_uri") } set { put("sahur_uri", newValue) } }
    var sahurVolume: Int { get { int("sahur_volume", 60) } set { put("sahur_volume", newValue) } }
    var sahurGradual: Bool { get { bool("sahur_gradual", true) } set { put("sahur_gradual", newValue) } }
    var sahurSnooze: Int { get { int("sahur_snooze", 10) } set { put("sahur_snooze", newValue) } }
    var sahurClap: Bool { get { bool("sahur_clap", clapToStop) } set { put("sahur_clap", newValue) } }
    var iftarOn: Bool { get { bool("iftar_on", true) } set { put("iftar_on", newValue) } }
    var iftarDua: Int { get { min(1, max(0, int("iftar_dua", 0))) } set { put("iftar_dua", newValue) } }
    var iftarMinutes: Int { get { int("iftar_minutes", 10) } set { put("iftar_minutes", newValue) } }
    var tarawihOn: Bool { get { bool("tarawih_on", true) } set { put("tarawih_on", newValue) } }
    var tarawihMinutes: Int { get { int("tarawih_minutes", 15) } set { put("tarawih_minutes", newValue) } }
    var tarawihSound: Bool { get { bool("tarawih_sound", false) } set { put("tarawih_sound", newValue) } }
    var tarawihVolume: Int { get { int("tarawih_volume", 30) } set { put("tarawih_volume", newValue) } }
    /// Abend, für den der Tarawih-Hinweis ausgeblendet wurde.
    var tarawihHidden: Int { get { int("tarawih_hidden", Int.min) } set { put("tarawih_hidden", newValue) } }
    var lastTenOn: Bool { get { bool("last_ten_on", true) } set { put("last_ten_on", newValue) } }
    var lastTenAll: Bool { get { bool("last_ten_all", false) } set { put("last_ten_all", newValue) } }
    var ramadanImpulses: Bool { get { bool("ramadan_impulses", true) } set { put("ramadan_impulses", newValue) } }
    var impulsesMixed: Bool { get { bool("ramadan_impulses_mixed", false) } set { put("ramadan_impulses_mixed", newValue) } }
    /// 0 Mondsichel und Laternen, 1 Mondsichel, 2 Laternen, 3 ohne.
    var decorMode: Int { get { min(3, max(0, int("ramadan_decor", 0))) } set { put("ramadan_decor", newValue) } }
    var decorStars: Bool { get { bool("ramadan_decor_stars", true) } set { put("ramadan_decor_stars", newValue) } }
    var decorEid: Bool { get { bool("ramadan_decor_eid", true) } set { put("ramadan_decor_eid", newValue) } }
    var eidOn: Bool { get { bool("eid_on", true) } set { put("eid_on", newValue) } }
    var eidDays: Int { get { int("eid_days", 3) } set { put("eid_days", newValue) } }

    // MARK: Listen als JSON
    func json<V: Decodable>(_ k: String, _ d: V) -> V {
        guard let data = ud.data(forKey: k), let v = try? JSONDecoder().decode(V.self, from: data) else { return d }
        return v
    }
    func setJson<V: Encodable>(_ k: String, _ v: V) { put(k, try? JSONEncoder().encode(v)) }
}
