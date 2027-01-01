import SwiftUI

/// Farbe mit Anteilen 0–255, damit sie sich wie in der Android-App mischen lässt.
struct RGB: Equatable {
    var r: Double, g: Double, b: Double, a: Double
    init(_ r: Double, _ g: Double, _ b: Double, _ a: Double = 255) { self.r = r; self.g = g; self.b = b; self.a = a }
    /// „#RRGGBB“ oder „#AARRGGBB“
    init(_ hex: String) {
        let v = UInt64(hex.dropFirst(), radix: 16) ?? 0
        self.init(Double(v >> 16 & 255), Double(v >> 8 & 255), Double(v & 255), hex.count > 7 ? Double(v >> 24 & 255) : 255)
    }
    static let white = RGB(255, 255, 255), black = RGB(0, 0, 0)
    var c: Color { Color(.sRGB, red: r / 255, green: g / 255, blue: b / 255, opacity: a / 255) }
    func alpha(_ v: Double) -> RGB { RGB(r, g, b, v) }
    private func mix(_ o: RGB, _ t: Double) -> RGB { RGB(r + (o.r - r) * t, g + (o.g - g) * t, b + (o.b - b) * t) }
    func darker(_ t: Double) -> RGB { mix(.black, t) }
    func lighter(_ t: Double) -> RGB { mix(.white, t) }
}

/// Farbpalette eines Designs.
struct Palette {
    let bgTop, bgBottom, card, cardStroke, accent, accentSoft, onAccent, text, muted, faint, secondary, pattern: RGB
    let light: Bool
    init(_ bgTop: String, _ bgBottom: String, _ card: String, _ cardStroke: String, _ accent: String, _ accentSoft: String,
         _ onAccent: String, _ text: String, _ muted: String, _ faint: String, _ secondary: String, _ pattern: String, _ light: Bool) {
        self.bgTop = RGB(bgTop); self.bgBottom = RGB(bgBottom); self.card = RGB(card); self.cardStroke = RGB(cardStroke)
        self.accent = RGB(accent); self.accentSoft = RGB(accentSoft); self.onAccent = RGB(onAccent); self.text = RGB(text)
        self.muted = RGB(muted); self.faint = RGB(faint); self.secondary = RGB(secondary); self.pattern = RGB(pattern); self.light = light
    }
}

struct AppTheme: Identifiable {
    let id: String, title: T, p: Palette
    static func byId(_ id: String) -> AppTheme { all.first { $0.id == id } ?? all[0] }
}

enum AppStyle: String, CaseIterable, Identifiable { case classic, glass, soft3d, glow; var id: String { rawValue } }

/// Art der Hauptgrafik, des Hintergrundschmucks und der Gebetszeiten-Liste.
enum Hero { case line, typo, moon, arch, soft }
enum Deco { case fanus, mashrabiya, none, stars, arcades, embers }
enum ListStyle { case rows, tiles, archTiles }

/// Ein komplettes Design.
struct Skin: Identifiable {
    let id: String, title: T, desc: T, p: Palette, hero: Hero, deco: Deco, list: ListStyle
    let heroBg, heroBg2, heroFg, alt: RGB
    let serif: Bool, plain: Bool
    init(id: String, title: T, desc: T, p: Palette, hero: Hero, deco: Deco, list: ListStyle,
         heroBg: String, heroBg2: String, heroFg: String, alt: String, serif: Bool, plain: Bool) {
        self.id = id; self.title = title; self.desc = desc; self.p = p; self.hero = hero; self.deco = deco; self.list = list
        self.heroBg = RGB(heroBg); self.heroBg2 = RGB(heroBg2); self.heroFg = RGB(heroFg); self.alt = RGB(alt)
        self.serif = serif; self.plain = plain
    }
    static func byId(_ id: String) -> Skin? { all.first { $0.id == id } }
}

/// Alles, was eine Ansicht zum Zeichnen braucht: Farben, Design, Stil und Sprache.
struct Look {
    let p: Palette, skin: Skin?, style: AppStyle, lang: Lang
    var gold: RGB { p.accent }
    var cream: RGB { p.text }
    var light: Bool { p.light }
    var lineMode: Bool { skin?.hero == .line }
    var rtl: Bool { lang == .ar }

    init(palette: Palette, skin: Skin?, style: AppStyle, lang: Lang) { p = palette; self.skin = skin; self.style = style; self.lang = lang }
    init(_ prefs: Prefs, _ now: Date) {
        let sk = Skin.byId(prefs.activeSkin(now))
        self.init(palette: sk?.p ?? prefs.theme.p, skin: sk, style: sk == nil ? prefs.style : .classic, lang: prefs.lang)
    }

    // Schriften je Design
    private var design: Font.Design { skin?.serif == true ? .serif : .default }
    func name(_ s: CGFloat) -> Font { .system(size: s, weight: .medium, design: design) }
    func nameBold(_ s: CGFloat) -> Font { .system(size: s, weight: .bold, design: design) }
    func body(_ s: CGFloat) -> Font { skin?.serif == true ? .system(size: s, design: .serif).italic() : .system(size: s) }
    var digitWeight: Font.Weight {
        switch skin?.hero {
        case .line: return skin?.plain == true ? .regular : .bold
        case .typo: return .bold
        case .soft: return .light
        default: return .medium
        }
    }
    func digits(_ s: CGFloat) -> Font { .system(size: s, weight: skin?.hero == .line ? .bold : digitWeight).monospacedDigit() }
}

private struct LookKey: EnvironmentKey {
    static let defaultValue = Look(palette: AppTheme.all[0].p, skin: nil, style: .classic, lang: .de)
}
extension EnvironmentValues { var look: Look { get { self[LookKey.self] } set { self[LookKey.self] = newValue } } }

extension View {
    /// Einzeilig; passt der Text nicht, wird er kleiner statt abgeschnitten.
    func fit(_ min: CGFloat = 0.3) -> some View { lineLimit(1).minimumScaleFactor(min) }
}
