import SwiftUI

/// Text in Designfarbe.
func txt(_ s: String, _ size: CGFloat, _ c: RGB, _ w: Font.Weight = .regular) -> Text {
    Text(s).font(.system(size: size, weight: w)).foregroundColor(c.c)
}

/// Arabischer Text: größer, von rechts nach links, mit viel Zeilenabstand.
struct Arabisch: View {
    @Environment(\.look) private var look
    let s: String, size: CGFloat
    init(_ s: String, _ size: CGFloat = 22) { self.s = s; self.size = size }
    var body: some View {
        txt(s, size, look.cream).lineSpacing(size * 0.35)
            .frame(maxWidth: .infinity, alignment: .leading)
            .environment(\.layoutDirection, .rightToLeft)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Kartenfläche passend zum Stil (Klassisch, Glas, Soft 3D, Leuchtende Nacht).
struct Flaeche: View {
    let look: Look
    var radius: CGFloat = 20
    var body: some View {
        let s = RoundedRectangle(cornerRadius: radius), b = look.p.bgTop, l = look.light
        switch look.style {
        case .classic:
            s.fill(look.p.card.c).overlay(s.strokeBorder(look.p.cardStroke.c, lineWidth: 1))
        case .glass:
            s.fill(LinearGradient(colors: [RGB.white.alpha(l ? 170 : 38).c, RGB.white.alpha(l ? 110 : 10).c], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(s.strokeBorder(LinearGradient(colors: [RGB.white.alpha(l ? 230 : 90).c, RGB.white.alpha(l ? 60 : 12).c], startPoint: .top, endPoint: .bottom), lineWidth: 1))
        case .soft3d:
            s.fill(b.c)
                .shadow(color: b.darker(l ? 0.18 : 0.45).c, radius: 5, x: 4.5, y: 4.5)
                .shadow(color: b.lighter(l ? 0.7 : 0.10).c, radius: 5, x: -4.5, y: -4.5)
        case .glow:
            s.fill(LinearGradient(colors: [b.lighter(l ? 0.6 : 0.09).c, b.darker(l ? 0 : 0.05).c], startPoint: .top, endPoint: .bottom))
                .shadow(color: RGB(0, 0, 0, l ? 60 : 190).c, radius: 6, y: 6)
                .overlay(s.strokeBorder(LinearGradient(colors: [RGB.white.alpha(l ? 200 : 45).c, RGB.white.alpha(0).c], startPoint: .top, endPoint: .center), lineWidth: 1))
        }
    }
}

/// Hervorhebung der aktuellen Gebetszeile.
struct ZeilenLicht: View {
    let look: Look
    var body: some View {
        let s = RoundedRectangle(cornerRadius: 14), g = look.gold, b = look.p.bgTop, l = look.light
        switch look.style {
        case .classic: s.fill(look.p.accentSoft.c)
        case .glass:
            s.fill(LinearGradient(colors: [g.alpha(80).c, g.alpha(18).c], startPoint: .leading, endPoint: .trailing))
                .overlay(s.strokeBorder(g.alpha(120).c, lineWidth: 1))
        case .soft3d:
            s.fill(b.darker(l ? 0.05 : 0.12).c)
                .overlay(s.strokeBorder(LinearGradient(colors: [b.darker(l ? 0.2 : 0.5).c, b.lighter(l ? 0.8 : 0.12).c], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2))
        case .glow:
            s.fill(LinearGradient(colors: [g.alpha(70).c, g.alpha(0).c], startPoint: .leading, endPoint: .trailing))
                .overlay(alignment: .leading) { Capsule().fill(g.c).frame(width: 3).padding(.vertical, 6).shadow(color: g.c, radius: 5) }
        }
    }
}

struct Karte<C: View>: View {
    @Environment(\.look) private var look
    var pad: CGFloat = 18
    @ViewBuilder let content: () -> C
    var body: some View {
        VStack(alignment: .leading, spacing: 0, content: content)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(pad)
            .background(Flaeche(look: look))
            .padding(look.style == .classic ? 0 : 4)
    }
}

/// Pillen-Knopf.
struct Pille: View {
    @Environment(\.look) private var look
    let label: String
    var filled = false, size: CGFloat = 14
    let action: () -> Void
    init(_ label: String, filled: Bool = false, size: CGFloat = 14, action: @escaping () -> Void) {
        self.label = label; self.filled = filled; self.size = size; self.action = action
    }
    var body: some View {
        Button(action: action) {
            txt(label, size, filled ? look.p.onAccent : look.gold, .medium).multilineTextAlignment(.center)
                .padding(.horizontal, size * 1.25).padding(.vertical, size * 0.72)
                .background(Capsule().fill(filled ? look.gold.c : Color.clear))
                .overlay(Capsule().strokeBorder(look.gold.c, lineWidth: 1))
                .contentShape(Capsule())
        }
        .buttonStyle(Druck())
    }
}

/// Sanfte Rückmeldung beim Antippen.
struct Druck: ButtonStyle {
    func makeBody(configuration c: Configuration) -> some View { c.label.opacity(c.isPressed ? 0.6 : 1) }
}

/// Kopfzeile einer Unterseite mit Zurück-Knopf.
struct Kopf<Trail: View>: View {
    @Environment(\.look) private var look
    let title: String
    @ViewBuilder var trail: () -> Trail
    var body: some View {
        HStack(spacing: 8) {
            Button { Navi.shared.back() } label: {
                Image(systemName: "chevron.backward").font(.system(size: 20, weight: .medium)).foregroundColor(look.gold.c)
                    .frame(width: 44, height: 44, alignment: .leading).contentShape(Rectangle())
            }
            .accessibilityLabel(S.back[look.lang])
            txt(title, 22, look.cream, .light).fit(0.6)
            Spacer(minLength: 0)
            trail()
        }
    }
}

/// Gerüst einer Unterseite: Hintergrund, Kopf, Scrollbereich in lesbarer Breite.
struct Seite<Trail: View, C: View>: View {
    let title: String
    var maxWidth: CGFloat = 820
    @ViewBuilder var trail: () -> Trail
    @ViewBuilder var content: () -> C
    var body: some View {
        ZStack {
            Hintergrund(cornerLanterns: UIDevice.current.userInterfaceIdiom == .pad) // auf dem iPhone läge die Laterne über dem Knopf oben rechts
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Kopf(title: title, trail: trail)
                    content()
                }
                .frame(maxWidth: maxWidth)
                .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 48)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
        }
    }
}
extension Seite where Trail == EmptyView {
    init(title: String, maxWidth: CGFloat = 820, @ViewBuilder content: @escaping () -> C) {
        self.init(title: title, maxWidth: maxWidth, trail: { EmptyView() }, content: content)
    }
}

struct Ueberschrift: View {
    @Environment(\.look) private var look
    let s: String
    init(_ s: String) { self.s = s }
    var body: some View {
        txt(s.uppercased(with: Locale(identifier: look.lang.rawValue)), 12, look.gold, .medium).tracking(look.rtl ? 0 : 1.9)
            .padding(.top, 24).padding(.bottom, 8).accessibilityAddTraits(.isHeader)
    }
}

/// Kleiner Erklärtext.
struct Info: View {
    @Environment(\.look) private var look
    let s: String, size: CGFloat, top: CGFloat, color: KeyPath<Palette, RGB>
    init(_ s: String, _ size: CGFloat = 12, top: CGFloat = 4, color: KeyPath<Palette, RGB> = \.muted) { self.s = s; self.size = size; self.top = top; self.color = color }
    var body: some View { txt(s, size, look.p[keyPath: color]).padding(.top, top).fixedSize(horizontal: false, vertical: true) }
}

struct Beschriftung: View {
    @Environment(\.look) private var look
    let s: String
    init(_ s: String) { self.s = s }
    var body: some View { txt(s, 13, look.p.muted, .medium).padding(.top, 12).padding(.bottom, 6) }
}

/// Auswahl nebeneinander; passt es nicht in eine Zeile, untereinander.
struct Auswahl: View {
    @Environment(\.look) private var look
    let options: [String], selected: Int, onSelect: (Int) -> Void
    init(_ options: [String], _ selected: Int, _ onSelect: @escaping (Int) -> Void) { self.options = options; self.selected = selected; self.onSelect = onSelect }

    private func cell(_ i: Int) -> some View {
        let sel = i == selected, s = RoundedRectangle(cornerRadius: 16)
        return Button { if !sel { onSelect(i) } } label: {
            txt(options[i], 14, sel ? look.p.onAccent : look.cream, .medium).lineLimit(1).fixedSize()
                .padding(.horizontal, 8).padding(.vertical, 11)
                .frame(maxWidth: .infinity)
                .background(s.fill(sel ? look.gold.c : Color.clear))
                .overlay(s.strokeBorder(sel ? look.gold.c : look.p.cardStroke.c, lineWidth: 1))
                .contentShape(s)
        }
        .buttonStyle(Druck())
        .accessibilityAddTraits(sel ? .isSelected : [])
    }
    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { ForEach(options.indices, id: \.self) { cell($0) } }
            VStack(spacing: 6) { ForEach(options.indices, id: \.self) { cell($0) } }
        }
    }
}

struct Schalter: View {
    @Environment(\.look) private var look
    let label: String, on: Bool, change: (Bool) -> Void
    init(_ label: String, _ on: Bool, _ change: @escaping (Bool) -> Void) { self.label = label; self.on = on; self.change = change }
    var body: some View {
        Toggle(isOn: Binding(get: { on }, set: change)) { txt(label, 15, look.cream).fixedSize(horizontal: false, vertical: true) }
            .tint(look.gold.c).padding(.vertical, 6)
    }
}

/// Zahl mit − und +.
struct Schritte: View {
    @Environment(\.look) private var look
    let label: String, value: Int, range: ClosedRange<Int>, step: Int, change: (Int) -> Void
    init(_ label: String, _ value: Int, _ range: ClosedRange<Int>, _ step: Int = 1, _ change: @escaping (Int) -> Void) {
        self.label = label; self.value = value; self.range = range; self.step = step; self.change = change
    }
    private func knob(_ symbol: String, _ d: Int) -> some View {
        Button { change(min(range.upperBound, max(range.lowerBound, value + d))) } label: {
            Image(systemName: symbol).font(.system(size: 15, weight: .medium)).foregroundColor(look.gold.c)
                .frame(width: 38, height: 38).overlay(Circle().strokeBorder(look.p.cardStroke.c, lineWidth: 1)).contentShape(Circle())
        }
        .buttonStyle(Druck())
    }
    private var shown: String { value > 0 && range.lowerBound < 0 ? "+\(value)" : "\(value)" }
    var body: some View {
        HStack(spacing: 0) {
            txt(label, 15, look.cream).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            knob("minus", -step)
            txt(shown, 16, look.gold, .medium).monospacedDigit().frame(width: 48)
            knob("plus", step)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .ignore).accessibilityLabel(label).accessibilityValue(shown)
        .accessibilityAdjustableAction { change(min(range.upperBound, max(range.lowerBound, value + ($0 == .increment ? step : -step)))) }
    }
}

/// Lautstärke 0–100 % als Ziehbalken. Gespeichert wird erst beim Loslassen.
struct Lautstaerke: View {
    @Environment(\.look) private var look
    let value: Int, change: (Int) -> Void
    @State private var v: Double
    init(_ value: Int, _ change: @escaping (Int) -> Void) { self.value = value; self.change = change; _v = State(initialValue: Double(value)) }
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "speaker.wave.2.fill").font(.system(size: 14)).foregroundColor(look.cream.c)
            Slider(value: $v, in: 0...100, step: 5) { editing in if !editing { change(Int(v)) } }
                .accessibilityLabel(S.volume[look.lang])
            txt("\(Int(v)) %", 15, look.gold, .medium).monospacedDigit().frame(width: 58, alignment: .trailing)
        }
        .padding(.top, 6)
        .onChange(of: value) { v = Double($0) }
    }
}

struct Eingabe: View {
    @Environment(\.look) private var look
    let hint: String
    @Binding var text: String
    var url = false
    var submit: () -> Void = {}
    var body: some View {
        TextField("", text: $text, prompt: Text(hint).foregroundColor(look.p.faint.c))
            .font(.system(size: 16)).foregroundColor(look.cream.c)
            .keyboardType(url ? .URL : .default)
            .textInputAutocapitalization(url ? .never : .words)
            .autocorrectionDisabled()
            .submitLabel(.done).onSubmit(submit)
            .padding(.horizontal, 12).padding(.vertical, 10)
            .background(RoundedRectangle(cornerRadius: 12).fill(look.cream.alpha(18).c))
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(look.p.cardStroke.c, lineWidth: 1))
    }
}

/// Trennlinie mit Raute.
struct Trenner: View {
    @Environment(\.look) private var look
    var body: some View {
        Canvas { c, s in
            let cx = s.width / 2, cy = s.height / 2, r: CGFloat = 4
            c.stroke(Path { $0.line(s.width * 0.2, cy, cx - r * 3, cy); $0.line(cx + r * 3, cy, s.width * 0.8, cy) }, with: .color(look.gold.alpha(60).c), lineWidth: 1)
            c.fill(Path { $0.addLines([CGPoint(x: cx, y: cy - r), CGPoint(x: cx + r, y: cy), CGPoint(x: cx, y: cy + r), CGPoint(x: cx - r, y: cy)]); $0.closeSubpath() }, with: .color(look.gold.c))
        }
        .frame(height: 16).padding(.vertical, 4).accessibilityHidden(true)
    }
}

/// Gebetsauswahl als Reihe von Chips.
struct GebetsChips: View {
    @Environment(\.look) private var look
    @Binding var prayer: Int
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(P.salah, id: \.self) { p in
                    let sel = p == prayer
                    Button { prayer = p } label: {
                        txt(S.prayerNames[p][look.lang], 14, sel ? look.p.onAccent : look.cream, .medium)
                            .padding(.horizontal, 16).padding(.vertical, 10)
                            .background(Capsule().fill(sel ? look.gold.c : look.p.card.c))
                            .overlay(Capsule().strokeBorder(sel ? look.gold.c : look.p.cardStroke.c, lineWidth: 1))
                    }
                    .buttonStyle(Druck()).accessibilityAddTraits(sel ? .isSelected : [])
                }
            }
        }
        .padding(.top, 12)
    }
}

/// Baut nur seinen Inhalt jede Sekunde neu auf.
struct Sekunde<C: View>: View {
    @ObservedObject private var uhr = Uhr.shared
    @ViewBuilder let content: (Date) -> C
    var body: some View { content(uhr.now) }
}

/// Größte Schrift, mit der ein Text in die Fläche passt. Ziffern zählen gleich breit, damit nichts springt.
func passend(_ s: String, _ weight: UIFont.Weight, _ w: CGFloat, _ h: CGFloat) -> CGFloat {
    let probe = String(s.map { $0.isNumber ? "0" : $0 }) as NSString
    let f = UIFont.monospacedDigitSystemFont(ofSize: 100, weight: weight)
    let width = probe.size(withAttributes: [.font: f]).width
    return max(8, min(w * 0.985 / max(width, 1), h / f.lineHeight) * 100)
}
