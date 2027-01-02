import SwiftUI
import UIKit
import PDFKit
import PhotoCore

/// Schrift: Hanken Grotesk (SIL OFL 1.1, Resources/Fonts/OFL-HankenGrotesk.txt). Titel halbfett 32, Abschnitte halbfett 19,
/// die eine Hauptzahl je Bildschirm groß und leicht (`BigText`). Alle Größen wachsen mit der Textgröße
/// des iPhones mit, bis `largest` (rund das Doppelte). Darüber passte kaum noch ein deutsches Wort in eine Zeile.
enum Typo {
    static let largest: DynamicTypeSize = .accessibility2
    private static let largestTraits = UITraitCollection(preferredContentSizeCategory: .accessibilityLarge)

    /// Breite des Inhalts zwischen den Rändern von je 20.
    @MainActor
    static var contentWidth: CGFloat { max(pageWidth - 40, 240) }

    /// Größe der großen leichten Zahlen: wächst mit bis `limit` und passt immer in eine Zeile der angegebenen Breite.
    static func bigSize(_ text: String, _ size: CGFloat, limit: CGFloat, width: CGFloat) -> CGFloat {
        let grown = min(scaled(size, .largeTitle), limit)
        let needed = (text as NSString).size(withAttributes: [.font: uiFont(grown, .light), .kern: -grown * 0.026]).width
        return needed > width ? (grown * width / needed).rounded(.down) : grown
    }

    /// Leerer Raum links in der ersten Ziffer (Anteil der Schriftgröße), damit große Zahlen bündig mit dem Text darüber stehen.
    static func bearing(_ text: String) -> CGFloat {
        let share: [Character: CGFloat] = ["0": 0.062, "1": 0.118, "2": 0.053, "3": 0.032, "4": 0.02, "5": 0.043,
                                           "6": 0.031, "7": 0.029, "8": 0.047, "9": 0.044]
        return text.first.flatMap { share[$0] } ?? 0
    }

    /// Name des Schriftschnitts in Resources/Fonts.
    static func face(_ weight: Font.Weight) -> String {
        switch weight {
        case .ultraLight, .thin, .light: return "HankenGrotesk-Light"
        case .medium: return "HankenGrotesk-Medium"
        case .semibold, .bold, .heavy, .black: return "HankenGrotesk-SemiBold"
        default: return "HankenGrotesk-Regular"
        }
    }

    /// Für UIKit (PDF, Leisten, Messen); ohne Schriftdatei die Systemschrift.
    static func uiFont(_ size: CGFloat, _ weight: Font.Weight = .regular) -> UIFont {
        UIFont(name: face(weight), size: size) ?? .systemFont(ofSize: size)
    }

    private static func scaled(_ size: CGFloat, _ style: Font.TextStyle) -> CGFloat {
        let metrics = UIFontMetrics(forTextStyle: uiStyle(style))
        return min(metrics.scaledValue(for: size), metrics.scaledValue(for: size, compatibleWith: largestTraits))
    }

    private static func uiStyle(_ style: Font.TextStyle) -> UIFont.TextStyle {
        switch style {
        case .largeTitle: return .largeTitle
        case .title: return .title1
        case .title2: return .title2
        case .title3: return .title3
        case .headline: return .headline
        case .subheadline: return .subheadline
        case .callout: return .callout
        case .footnote: return .footnote
        case .caption: return .caption1
        case .caption2: return .caption2
        default: return .body
        }
    }

    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular, _ style: Font.TextStyle = .body) -> Font {
        .custom(face(weight), size: size, relativeTo: style)
    }

    /// Feste Größe für gezeichnete Papiere und Titelblätter.
    static func fixed(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .custom(face(weight), fixedSize: size)
    }

    /// Für feste Leisten: wächst nur bis `limit` mit, damit nichts aus der Leiste ragt.
    static func capped(_ size: CGFloat, limit: CGFloat, _ weight: Font.Weight, _ style: Font.TextStyle) -> Font {
        fixed(min(scaled(size, style), limit), weight)
    }

    /// Wie `text`, aber nur so groß, dass auch das längste Wort in eine Zeile passt („Krankenversicherung“ bricht sonst
    /// mitten im Wort um). `inset`: was links und rechts vom Text zusammen schon belegt ist.
    @MainActor
    static func fitting(_ text: String, _ size: CGFloat, _ weight: Font.Weight = .semibold, _ style: Font.TextStyle = .body,
                        inset: CGFloat) -> Font {
        fixed(fittingSize(text, scaled(size, style), weight, width: max(pageWidth - inset, 80)), weight)
    }

    /// Wie `fitting`, für Text mit eigenen Zeilenumbrüchen: Fehlt einer Zeile nur wenig Platz, wird alles etwas kleiner, statt dass ein Wort
    /// allein in die nächste rutscht.
    @MainActor
    static func fittingLines(_ text: String, _ size: CGFloat, _ weight: Font.Weight, _ style: Font.TextStyle, inset: CGFloat) -> Font {
        let width = max(pageWidth - inset, 80)
        let grown = fittingSize(text, scaled(size, style), weight, width: width)
        let font = uiFont(grown, weight)
        let lines = text.components(separatedBy: "\n").map { ($0 as NSString).size(withAttributes: [.font: font]).width }
        let widest = lines.max() ?? 0
        guard widest > width, width / widest >= 0.85 else { return fixed(grown, weight) }
        return fixed((grown * width / widest).rounded(.down), weight)
    }

    /// Wie `fitting`, für Text in einer von mehreren gleich breiten Spalten.
    @MainActor
    static func inColumn(_ text: String, _ size: CGFloat, _ weight: Font.Weight = .semibold, columns: Int, pad: CGFloat = 0) -> Font {
        let count = CGFloat(max(columns, 1))
        let width = (pageWidth - 40 - (count - 1) * 17) / count - pad
        return fixed(fittingSize(text, scaled(size, .body), weight, width: max(width, 60)), weight)
    }

    /// Passt `text` (15) links neben eine Pille mit `title`, in höchstens zwei Zeilen und ohne ein Wort zu trennen?
    static func fits(_ text: String, beside title: String, width: CGFloat) -> Bool {
        let size = scaled(15, .subheadline)
        func length(_ s: String, _ weight: Font.Weight) -> CGFloat { (s as NSString).size(withAttributes: [.font: uiFont(size, weight)]).width }
        let rest = width - length(title, .semibold) - 36 - 12
        guard rest > 0, fittingSize(text, size, .semibold, width: rest) == size else { return false }
        return length(text, .semibold) <= rest * 1.75
    }

    static func fittingSize(_ text: String, _ size: CGFloat, _ weight: Font.Weight, width: CGFloat) -> CGFloat {
        let font = uiFont(size, weight)
        let words = text.split { $0.isWhitespace }.map { (String($0) as NSString).size(withAttributes: [.font: font]).width }
        guard let widest = words.max(), widest > width else { return size }
        return (size * width / widest).rounded(.down)
    }

    @MainActor
    private static var pageWidth: CGFloat { screen.width }

    /// Größe des Bildschirms, um Papiere auf kleinen iPhones kleiner zu zeichnen.
    @MainActor
    static var screen: CGSize {
        UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first?.screen.bounds.size ?? CGSize(width: 375, height: 667)
    }

    /// Bildschirmtitel (halbfett 32).
    static var title: Font { text(32, .semibold, .largeTitle) }

    /// Bildschirmtitel mit beliebigem Text (Papiere, ganze Sätze).
    @MainActor
    static func title(for text: String) -> Font { fitting(text, 32, .semibold, .largeTitle, inset: 40) }

    /// Abschnittstitel (halbfett 19).
    static var section: Font { text(19, .semibold, .title3) }

    /// Titel in Leisten und Blättern, die iOS selbst zeichnet.
    @MainActor
    static func styleSystemBars() {
        let bar = UINavigationBar.appearance()
        bar.titleTextAttributes = [.font: uiFont(17, .semibold)]
        bar.largeTitleTextAttributes = [.font: uiFont(32, .semibold)]
    }
}

/// Eigene Strich-Symbole (Entwurf „Klammer“: Linien mit runden Enden, keine SF-Symbole in der Leiste).
enum Glyph: String {
    case shelf, deadlines, scan, emergency, person, search, share, back, next, close, importing

    /// Pfade im 24er-Raster (aus den Entwürfen übernommen).
    var path: String {
        switch self {
        case .shelf: return "M3 6.5h6l2 2h10V19H3z"
        case .deadlines: return "M4 6h16v14H4zM4 10h16M8 3v5M16 3v5"
        case .scan: return "M4 8V4h4M16 4h4v4M20 16v4h-4M8 20H4v-4M7 12h10"
        case .emergency: return "M5 4h14v17H5zM12 8v6M9 11h6"
        case .person: return ""
        case .search: return "M15.5 15.5L21 21"
        case .share: return "M12 3v12M7 8l5-5 5 5M5 12v9h14v-9"
        case .back: return "M15 5l-7 7 7 7"
        case .next: return "M9 5l7 7-7 7"
        case .close: return "M5 5l14 14M19 5L5 19"
        case .importing: return "M12 3v11M7.5 9.5l4.5 4.5 4.5-4.5M4 14v6h16v-6"
        }
    }
}

/// Zeichnet ein `Glyph` als Linie.
struct GlyphShape: Shape {
    let glyph: Glyph

    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        let ox = rect.midX - 12 * s, oy = rect.midY - 12 * s
        var p = SVGPath.parse(glyph.path, scale: s, offset: CGPoint(x: ox, y: oy))
        switch glyph {
        case .person:
            p.addEllipse(in: CGRect(x: ox + 8.5 * s, y: oy + 4 * s, width: 7 * s, height: 7 * s))
            p.move(to: CGPoint(x: ox + 5 * s, y: oy + 21 * s))
            p.addCurve(to: CGPoint(x: ox + 19 * s, y: oy + 21 * s),
                       control1: CGPoint(x: ox + 6 * s, y: oy + 16 * s), control2: CGPoint(x: ox + 18 * s, y: oy + 16 * s))
        case .search:
            p.addEllipse(in: CGRect(x: ox + 4 * s, y: oy + 4 * s, width: 13 * s, height: 13 * s))
        default:
            break
        }
        return p
    }
}

struct GlyphView: View {
    let glyph: Glyph
    var size: CGFloat = 22
    var weight: CGFloat = 1.8

    var body: some View {
        GlyphShape(glyph: glyph)
            .stroke(style: StrokeStyle(lineWidth: weight, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// Mini-Leser für die einfachen Pfade oben (M, L, H, V, Z, groß und klein).
enum SVGPath {
    static func parse(_ d: String, scale: CGFloat, offset: CGPoint) -> Path {
        var path = Path()
        var tokens: [String] = []
        var current = ""
        for ch in d {
            if ch.isLetter {
                if !current.isEmpty { tokens.append(current); current = "" }
                tokens.append(String(ch))
            } else if ch == " " || ch == "," {
                if !current.isEmpty { tokens.append(current); current = "" }
            } else if ch == "-" && !current.isEmpty {
                tokens.append(current); current = "-"
            } else {
                current.append(ch)
            }
        }
        if !current.isEmpty { tokens.append(current) }

        var i = 0
        var cmd = "M"
        var pt = CGPoint.zero
        var start = CGPoint.zero
        func num() -> CGFloat {
            defer { i += 1 }
            return i < tokens.count ? CGFloat(Double(tokens[i]) ?? 0) : 0
        }
        func place(_ p: CGPoint) -> CGPoint { CGPoint(x: offset.x + p.x * scale, y: offset.y + p.y * scale) }
        while i < tokens.count {
            if let c = tokens[i].first, c.isLetter {
                cmd = String(c)
                i += 1
                if cmd == "Z" || cmd == "z" {
                    path.closeSubpath()
                    pt = start
                    continue
                }
            }
            switch cmd {
            case "M", "m":
                let x = num(), y = num()
                pt = cmd == "M" ? CGPoint(x: x, y: y) : CGPoint(x: pt.x + x, y: pt.y + y)
                start = pt
                path.move(to: place(pt))
                cmd = cmd == "M" ? "L" : "l"
            case "L", "l":
                let x = num(), y = num()
                pt = cmd == "L" ? CGPoint(x: x, y: y) : CGPoint(x: pt.x + x, y: pt.y + y)
                path.addLine(to: place(pt))
            case "H", "h":
                let x = num()
                pt.x = cmd == "H" ? x : pt.x + x
                path.addLine(to: place(pt))
            case "V", "v":
                let y = num()
                pt.y = cmd == "V" ? y : pt.y + y
                path.addLine(to: place(pt))
            default:
                i += 1
            }
        }
        return path
    }
}

/// Kopf eines Hauptbildschirms: Titel halbfett 32 in einer 44 hohen Zeile, rechts optional ein Knopf, darunter eine Nebenzeile.
struct ScreenHeader<Trailing: View>: View {
    let title: String
    var meta = ""
    @Environment(\.dynamicTypeSize) private var typeSize
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .center, spacing: 8) {
                Text(title).font(Typo.fitting(title, 32, .semibold, .largeTitle, inset: Trailing.self == EmptyView.self ? 40 : typeSize.isAccessibilitySize ? 110 : 200))
                    .tracking(-0.5)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                trailing()
            }
            .frame(minHeight: 44)
            if !meta.isEmpty {
                Text(meta).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 5)
    }
}

extension ScreenHeader where Trailing == EmptyView {
    init(title: String, meta: String = "") {
        self.init(title: title, meta: meta) { EmptyView() }
    }
}

/// Große leichte Zahl (Datum, Anzahl), optisch bündig mit dem linken Rand.
struct BigText: View {
    let text: String
    let size: CGFloat
    /// Größe bei der größten Schrift.
    var limit: CGFloat = 94
    /// Breite, die zur Verfügung steht; ohne Angabe die ganze Zeile.
    var width: CGFloat?
    var color: Color = Palette.ink
    /// Gelesen, damit sich die Zahl beim Ändern der Schriftgröße neu misst.
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let _ = typeSize
        let points = Typo.bigSize(text, size, limit: limit, width: width ?? Typo.contentWidth)
        Text(text).font(Typo.fixed(points, .light))
            .tracking(-points * 0.026)
            .foregroundStyle(color)
            .lineLimit(1).fixedSize()
            .frame(height: points)
            .padding(.leading, -points * Typo.bearing(text))
    }
}

struct Hairline: View {
    var body: some View { Rectangle().fill(Palette.hair).frame(height: 1).accessibilityHidden(true) }
}

struct Chevron: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        GlyphView(glyph: .next, size: typeSize.isAccessibilitySize ? 24 : 14, weight: 2).foregroundStyle(Palette.sub)
    }
}

/// Abschnittstitel (halbfett 19) mit ruhiger Nebenangabe rechts („Mappen“, „3 von 7 vollständig“).
struct SectionLabel: View {
    let title: String
    var detail: String?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
        layout {
            Text(title).font(Typo.fitting(title, 19, .semibold, .title3, inset: 40)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            if let detail {
                Text(detail).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: Knöpfe

/// Hauptknopf: Kapsel in der Textfarbe, 56 hoch, überall gleich, auch zum Scannen. Violett ist nur Scannen in der Leiste. Ausgeschaltet: grau.
struct SlabButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize

    func makeBody(configuration: Configuration) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let ground: Color = !isEnabled ? Palette.off : Palette.ink
        let label: Color = !isEnabled ? Palette.onOff : Palette.onInk
        return configuration.label
            .font(Typo.capped(17, limit: 28, .semibold, .headline))
            .foregroundStyle(label)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: isLarge ? 72 : 56)
            .padding(.horizontal, 20).padding(.vertical, isLarge ? 6 : 0)
            .background(ground, in: RoundedRectangle(cornerRadius: isLarge ? 36 : 28, style: .continuous))
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

/// Helle Pille mit feinem Rand, 44 hoch; `isMain`: dunkel gefüllt wie der Hauptknopf (Scannen in einer Lücke).
struct PillButtonStyle: ButtonStyle {
    var isMain = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(isMain ? Palette.onInk : Palette.ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 18).padding(.vertical, 4)
            .frame(minHeight: 44)
            .background(isMain ? Palette.ink : Palette.card, in: Capsule())
            .overlay(Capsule().strokeBorder(isMain ? Color.clear : Palette.hair, lineWidth: 1))
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Antwortzeile, die beim Antippen gleich weiterführt (Pfeil rechts, kein Kreis); gedrückt hellviolett.
struct ChoiceButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        configuration.label
            .background(configuration.isPressed ? Palette.tint : Palette.card, in: shape)
            .overlay(shape.strokeBorder(Palette.hair, lineWidth: 1))
            .contentShape(shape)
    }
}

/// Nebenaktion neben einem Text („Frist eintragen“, „Erinnerungen einschalten“): violett, ohne Fläche, 44 hoch.
struct TextLinkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.mark)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

extension ButtonStyle where Self == ChoiceButtonStyle {
    static var choice: ChoiceButtonStyle { ChoiceButtonStyle() }
}

extension ButtonStyle where Self == TextLinkButtonStyle {
    static var textLink: TextLinkButtonStyle { TextLinkButtonStyle() }
}

extension ButtonStyle where Self == SlabButtonStyle {
    static var slab: SlabButtonStyle { SlabButtonStyle() }
}

extension ButtonStyle where Self == PillButtonStyle {
    static var pill: PillButtonStyle { PillButtonStyle() }
    static var pillMain: PillButtonStyle { PillButtonStyle(isMain: true) }
}

/// Runder Knopf 44 mit einem Zeichen; bei sehr großer Schrift 56.
struct RoundLabel: View {
    let glyph: Glyph
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let size: CGFloat = typeSize.isAccessibilitySize ? 56 : 44
        GlyphView(glyph: glyph, size: size * 0.48, weight: 2).foregroundStyle(Palette.ink)
            .frame(width: size, height: size)
            .background(Palette.card, in: Circle())
            .overlay(Circle().strokeBorder(Palette.hair, lineWidth: 1))
            .contentShape(Circle())
    }
}

/// „Importieren“: Zeichen und Wort in einer Pille. Das Zeichen allein liest sich wie „Herunterladen“.
struct ImportLabel: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        HStack(spacing: isLarge ? 11 : 7) {
            GlyphView(glyph: .importing, size: isLarge ? 26 : 17, weight: 2)
            Text(T("import.title")).font(Typo.capped(15, limit: isLarge ? 28 : 19, .semibold, .subheadline)).lineLimit(1).fixedSize()
        }
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, isLarge ? 22 : 15)
        .frame(height: isLarge ? 60 : 44)
        .background(Palette.card, in: Capsule())
        .overlay(Capsule().strokeBorder(Palette.hair, lineWidth: 1))
        .contentShape(Capsule())
    }
}

/// Leiser Textknopf über die ganze Breite.
struct QuietLabel: View {
    let title: String
    var body: some View {
        Text(title).font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.quiet)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
    }
}

/// Runde Auswahl: gewählt ein dunkler Ring, sonst ein feiner Kreis.
struct RadioMark: View {
    let on: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let size: CGFloat = typeSize.isAccessibilitySize ? 34 : 24
        Circle().strokeBorder(on ? Palette.ink : Palette.empty, lineWidth: on ? size * 0.31 : 1.75)
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

/// Schalter in der Textfarbe; der Knopf darin bleibt auch im Dunkeln sichtbar.
struct InkToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 12) {
            configuration.label
            Spacer(minLength: 0)
            Button { withAnimation(.easeOut(duration: 0.18)) { configuration.isOn.toggle() } } label: {
                Capsule().fill(configuration.isOn ? Palette.ink : Palette.empty.opacity(0.5))
                    .frame(width: 51, height: 31)
                    .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                        Circle().fill(configuration.isOn ? Palette.onInk : Color.white).padding(2)
                    }
                    .tapArea()
            }
            .buttonStyle(.plain)
        }
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }.toggleStyle(.switch)
        }
    }
}

extension ToggleStyle where Self == InkToggleStyle {
    static var ink: InkToggleStyle { InkToggleStyle() }
}

// MARK: Erinnerungen

/// Glocke und Satz zur Erinnerung. Sind Erinnerungen aus, steht an derselben Stelle der eine Schritt dagegen; gilt für alle Seiten
/// gleich, weil der Stand aus `AppNav.reminders` kommt.
struct ReminderLine: View {
    let text: String
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if let status = nav.reminders, status != .on {
            HStack(spacing: 7) {
                if !typeSize.isAccessibilitySize {
                    Image(systemName: "bell.slash").font(.system(size: 16)).foregroundStyle(Palette.quiet).accessibilityHidden(true)
                }
                ReminderSwitch(status: status)
            }
        } else {
            sentence(text, symbol: "bell").opacity(nav.reminders == nil ? 0 : 1)
        }
    }

    private func sentence(_ text: String, symbol: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            if !typeSize.isAccessibilitySize {
                Image(systemName: symbol).font(.system(size: 16)).accessibilityHidden(true)
            }
            Text(text).font(Typo.text(16)).fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Palette.quiet)
        .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : nil, alignment: .leading)
    }
}

/// „Erinnerungen einschalten“: sagt zugleich, dass sie aus sind, und führt zur Erlaubnis oder in die Einstellungen.
struct ReminderSwitch: View {
    let status: ReminderStatus
    /// Farbiger Link; in der neuen Gestaltung von „Akte“ eine ruhige Zeile unter der Frist oder, wo die Zeile belegt ist, die Glocke im Kopf.
    enum Look { case link, row, bell }
    var look = Look.link
    @Environment(AppNav.self) private var nav
    @Environment(DocStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize

    static func title(_ status: ReminderStatus) -> String { status == .denied ? T("deadlines.allowAll") : T("deadlines.turnOnAll") }

    var body: some View {
        switch look {
        case .row:
            Button(action: turnOn) { row }
                .buttonStyle(.plain)
                .overlay(alignment: .top) { Hairline() }
                .accessibilityIdentifier("turnOnReminders")
        case .bell:
            Button(action: turnOn) { bell }
                .buttonStyle(.plain)
                .accessibilityLabel(Self.title(status))
                .accessibilityIdentifier("turnOnReminders")
        case .link:
            Button(Self.title(status), action: turnOn)
                .buttonStyle(.textLink)
                .accessibilityIdentifier("turnOnReminders")
        }
    }

    private var bell: some View {
        Image(systemName: "bell.slash").font(.system(size: 17)).foregroundStyle(Palette.quiet)
            .frame(width: 44, height: 44)
            .background(Palette.card, in: Circle())
            .overlay(Circle().strokeBorder(Palette.hair, lineWidth: 1))
            .contentShape(Circle())
    }

    private var row: some View {
        HStack(spacing: 8) {
            if !typeSize.isAccessibilitySize {
                Image(systemName: "bell.slash").font(.system(size: 16)).accessibilityHidden(true)
            }
            Text(Self.title(status)).font(Typo.text(16))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Chevron()
        }
        .foregroundStyle(Palette.quiet)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    private func turnOn() {
        Task {
            await nav.enableReminders(store: store) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
        }
    }
}

/// Reiht Wörter und Pillen um, statt sie am Rand abzuschneiden.
struct FlowRow: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let frames = arrange(proposal.width ?? .infinity, subviews)
        return CGSize(width: frames.map(\.maxX).max() ?? 0, height: frames.map(\.maxY).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (view, frame) in zip(subviews, arrange(bounds.width + 0.5, subviews)) {
            view.place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                       proposal: ProposedViewSize(width: frame.width, height: frame.height))
        }
    }

    private func arrange(_ width: CGFloat, _ subviews: Subviews) -> [CGRect] {
        var out: [CGRect] = []
        var x: CGFloat = 0, y: CGFloat = 0, line: CGFloat = 0
        for view in subviews {
            var size = view.sizeThatFits(.unspecified)
            if size.width > width { size = view.sizeThatFits(ProposedViewSize(width: width, height: nil)) }
            if x > 0, x + size.width > width { x = 0; y += line + spacing / 2; line = 0 }
            out.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
            x += size.width + spacing
            line = max(line, size.height)
        }
        return out
    }
}

extension View {
    /// Tippfläche von mindestens 44 pt für kleine Textknöpfe, ohne dass die Zeile höher wird.
    func tapArea() -> some View {
        padding(12).contentShape(Rectangle()).padding(-12)
    }

    /// In einer rollenden Seite: Was am unteren Rand nicht ganz hineinpasst, bleibt unsichtbar, bis man es heranrollt. So steht dort nie eine
    /// halbe Zeile.
    func wholeOnly(_ isOn: Bool) -> some View {
        visualEffect { view, place in
            let end = place.bounds(of: .scrollView)?.maxY ?? place.size.height
            let missing = place.size.height - end
            let shown = min(max((24 - missing) / 12, 0), 1)
            return view.opacity(isOn ? Double(shown) : 1)
        }
    }

    /// Meldet die Höhe dieser Ansicht, auch wenn sie sich ändert.
    func readHeight(_ action: @escaping (CGFloat) -> Void) -> some View {
        background {
            GeometryReader { geo in
                Color.clear.onChange(of: geo.size.height, initial: true) { _, height in action(height) }
            }
        }
    }

    /// Beim Scrollen läuft nichts unter Uhrzeit und Akku hindurch; was dort ankommt, läuft weich aus, statt hart abzubrechen.
    func coversStatusBar(_ color: Color = Palette.paper) -> some View {
        overlay(alignment: .top) {
            VStack(spacing: 0) {
                Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top)
                LinearGradient(colors: [color, color.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: 14)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    /// Hauptknopf unten. Bei sehr großer Schrift (`isPinned: false`) steht er stattdessen am Ende des Inhalts, damit er nichts
    /// verdeckt.
    func bottomButton<Bar: View>(isPinned: Bool, @ViewBuilder _ bar: () -> Bar) -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) {
            if isPinned {
                bar()
                    .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 4)
                    .frame(maxWidth: .infinity)
                    .background(Palette.paper.ignoresSafeArea(edges: .bottom))
                    // Keine Linie, denn die letzte Zeile der Seite steht oft direkt darüber. Was darunter weiterrollt, läuft weich aus.
                    .overlay(alignment: .top) {
                        LinearGradient(colors: [Palette.paper.opacity(0), Palette.paper], startPoint: .top, endPoint: .bottom)
                            .frame(height: 16).offset(y: -16)
                            .allowsHitTesting(false).accessibilityHidden(true)
                    }
            }
        }
    }

    /// Weiße Gruppe mit feinem Rand („Ich“, Felder).
    func surfaceBox(_ radius: CGFloat = Palette.radius) -> some View {
        background(Palette.card, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(Palette.hair, lineWidth: 1))
    }
}

/// Tage von heute bis zum Datum (heute = 0, gestern = -1).
func daysUntil(_ date: Date, from now: Date = AppClock.now) -> Int {
    let cal = Calendar.current
    return cal.dateComponents([.day], from: cal.startOfDay(for: now), to: cal.startOfDay(for: date)).day ?? 0
}

/// „heute“, „noch 1 Tag“, „noch 12 Tage“, „vor 3 Tagen abgelaufen“.
func daysLeftText(_ days: Int) -> String {
    if days < 0 { return T("doc.daysAgo", count: -days) }
    return days == 0 ? T("days.today") : T("days.left", count: days)
}

/// Restzeit in der Einheit, in der man denkt: bis 13 Tage in Tagen, bis 59 in Wochen, dann in Monaten, ab zwei Jahren in Jahren,
/// soweit das nicht zu grob wird („noch gut 2 Jahre“, „noch 30 Monate“, „noch fast 3 Jahre“).
func timeLeftText(_ days: Int) -> String {
    if days < 14 { return daysLeftText(days) }
    let years = days / 365, rest = days % 365
    if years >= 2, rest < 30 { return T("years.left", count: years) }
    if years >= 2, rest < 150 { return T("years.over", count: years) }
    if years >= 2, rest >= 240 { return T("years.almost", count: years + 1) }
    return days < 60 ? T("weeks.left", count: days / 7) : T("months.left", count: days / 30)
}

/// Bis zu sieben Tagen vor dem Ende steht das Datum in Rot.
func isUrgent(_ days: Int) -> Bool { days <= 7 }

// MARK: Seiten auf kleinen iPhones

/// Stapelt Blöcke untereinander. Was im ersten Ausschnitt nicht mehr ganz Platz hat, beginnt erst darunter: Keine Zeile steht halb
/// abgeschnitten über einem festen Knopf. Passt alles, ist es ein gewöhnlicher Stapel.
struct WholeBlocks: Layout {
    /// Höhe des sichtbaren Ausschnitts.
    let viewport: CGFloat

    /// Obere Kanten der Blöcke und die ganze Höhe.
    static func tops(_ heights: [CGFloat], viewport: CGFloat) -> (tops: [CGFloat], total: CGFloat) {
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for height in heights {
            // Ein Block, der höher ist als der ganze Ausschnitt, ließe sich nirgends ganz zeigen.
            let isCut = y > 0 && y < viewport && y + height > viewport + 0.5
            if isCut && height <= viewport { y = viewport }
            tops.append(y)
            y += height
        }
        return (tops, y)
    }

    private func heights(_ subviews: Subviews, width: CGFloat?) -> [CGFloat] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let width: CGFloat = proposal.width ?? ideal
        return CGSize(width: width, height: Self.tops(heights(subviews, width: width), viewport: viewport).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops = Self.tops(heights(subviews, width: bounds.width), viewport: viewport).tops
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + tops[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }
}

/// Rollt nur, wenn nicht alles passt, und zeigt im ersten Ausschnitt nur ganze Blöcke.
struct WholeBlocksScroll<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                WholeBlocks(viewport: geo.size.height) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicatorsFlash(onAppear: true)
        }
    }
}
