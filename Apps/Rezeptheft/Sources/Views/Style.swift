import SwiftUI
import UIKit
import PhotoCore

// Schriften, Formen und wiederkehrende Bausteine. Überschriften, Mengen und Kochschritte in der schmalen Systemschrift:
// So passen lange Rezeptnamen, und in der Küche ist die Schrift größer. Bildwelt „Schichtglas“: Views/JarView.swift.
// Farben: `Palette` in Recipe.swift. Werte: entwuerfe/v3/theme-werte.md. Nur iOS-Systemschrift (SF Pro), SF Symbols.

/// Schrift-Rangordnung über die Text-Stile von iOS: alles wächst mit der eingestellten Schriftgröße (Dynamic Type).
enum Typo {
    /// Seitentitel („Diese Woche“, „Kochbücher“).
    static func screenTitle() -> Font { .system(.largeTitle, design: .default, weight: .bold).width(.condensed) }
    /// Rezeptname groß („Zitronenrisotto“).
    static func dishTitle() -> Font { .system(.title, design: .default, weight: .bold).width(.condensed) }
    /// Abschnitt („Zutaten“, „Montag, 14. Dezember“).
    static func section() -> Font { .system(.title2, design: .default, weight: .bold).width(.condensed) }
    /// Zeilentitel („Einkauf“, Rezeptname in Listen).
    static func rowTitle() -> Font { .system(.headline, design: .default, weight: .semibold) }
    /// Lesetext.
    static func body() -> Font { .system(.body, design: .default, weight: .regular) }
    /// Lesetext hervorgehoben.
    static func bodyBold() -> Font { .system(.body, design: .default, weight: .semibold) }
    /// Mengen in Listen: gleich breite Ziffern, fett.
    static func amount() -> Font { .system(.title3, design: .default, weight: .semibold).width(.condensed).monospacedDigit() }
    /// Mengen groß und leicht (Einkauf, „Für diesen Schritt“).
    static func quantity() -> Font { .system(.title2, design: .default, weight: .semibold).width(.condensed).monospacedDigit() }
    /// Nebentext (Farbe `Palette.sub`).
    static func note() -> Font { .system(.subheadline, design: .default, weight: .regular) }
    /// Kleintext („Instagram · 25 Min“).
    static func small() -> Font { .system(.footnote, design: .default, weight: .regular) }
    /// Kleine Hervorhebung (Pillen, Spaltenköpfe).
    static func label() -> Font { .system(.footnote, design: .default, weight: .medium) }
    /// Knopf.
    static func button() -> Font { .system(.headline, design: .default, weight: .semibold) }
    /// Beschriftung der Menüleiste (aktiver Reiter halbfett).
    static func tab(active: Bool) -> Font { .system(.caption2, design: .default, weight: active ? .semibold : .medium) }

    /// Laufweite der schmalen Titel.
    static let titleTracking: CGFloat = -0.2
}

/// Formwerte: weiche Rundungen, feine Linien, Kapseln.
enum Look {
    /// Karten.
    static let radius: CGFloat = 20
    /// Kleine Flächen (Aufklapp-Flächen, Felder, Bilder).
    static let smallRadius: CGFloat = 14
    /// Feine Linie.
    static let line: CGFloat = 1
    /// Rand von Abhakfeldern, Zweitknöpfen, Tageringen.
    static let border: CGFloat = 1.6
    /// Runder Symbol-Knopf.
    static let icon: CGFloat = 44
    /// Abhakfeld (34 × 34, Radius 11, Rand 1,8 pt).
    static let check: CGFloat = 34
    static let checkBorder: CGFloat = 1.8
    /// Hauptknopf und kleiner Knopf.
    static let buttonHeight: CGFloat = 56
    static let smallButton: CGFloat = 44
}

/// Feine Trennlinie (1 pt, `Palette.line`).
struct Hairline: View {
    var color: Color = Palette.line

    var body: some View {
        Rectangle()
            .fill(color)
            .frame(height: Look.line)
            .accessibilityHidden(true)
    }
}

extension View {
    /// Fläche ohne Schatten (Aufklappen, Portionen-Leiste, Rückfrage).
    func softFill(_ fill: Color = Palette.soft, radius: CGFloat = Look.smallRadius) -> some View {
        background(RoundedRectangle(cornerRadius: radius, style: .continuous).fill(fill))
    }

    /// Eingabefeld: weiß, feine Linie, Radius 14.
    func inputField(padding: CGFloat = 12) -> some View {
        self
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: Look.smallRadius, style: .continuous).fill(Palette.card))
            .overlay(RoundedRectangle(cornerRadius: Look.smallRadius, style: .continuous)
                .strokeBorder(Palette.line2, lineWidth: Look.line))
    }

    /// Bildschirmgrund (kühles Hellgrau / echtes Dunkel).
    func screenBg() -> some View {
        background(Palette.bg.ignoresSafeArea())
    }

    /// Feste Fußleiste: deckender Grund, darüber läuft die Liste weich aus.
    func softFooter(_ color: Color = Palette.bg) -> some View {
        background(alignment: .top) {
            LinearGradient(colors: [color.opacity(0), color], startPoint: .top, endPoint: .bottom)
                .frame(height: 24)
                .offset(y: -24)
                .allowsHitTesting(false)
        }
        .background(color.ignoresSafeArea(edges: .bottom))
    }

    /// Beim Rollen läuft nichts unter die Uhr (Seiten ohne Navigationsleiste).
    func clearStatusBar(_ color: Color = Palette.bg) -> some View {
        overlay(alignment: .top) {
            Color.clear
                .frame(height: 1)
                .background(color, ignoresSafeAreaEdges: .top)
                .accessibilityHidden(true)
        }
    }

    /// Seiten- und Rezepttitel mit leicht enger Laufweite.
    func titleStyle(_ font: Font = Typo.screenTitle()) -> some View {
        self
            .font(font)
            .tracking(Typo.titleTracking)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Mengen-Spalte (78 pt) mit Text daneben. Bei sehr großer Schrift steht die Menge darüber, damit nichts gequetscht wird.
struct AmountColumn<Content: View>: View {
    let amount: String
    var font: Font = Typo.amount()
    @ViewBuilder let content: () -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 2) {
                if !amount.isEmpty {
                    Text(amount).font(font).lineLimit(1).minimumScaleFactor(0.6)
                }
                content()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(amount)
                    .font(font)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: 78, alignment: .leading)
                content()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

/// Waagerecht, solange es passt; bei sehr großer Schrift untereinander.
struct Adaptive<Content: View>: View {
    var spacing: CGFloat = 10
    var alignment: VerticalAlignment = .center
    @ViewBuilder let content: () -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: spacing))
            : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
        layout { content() }
    }
}

/// Kleine Überschrift in normaler Schreibweise („Für diesen Schritt“, „Aus dem Internet“).
struct Kicker: View {
    let text: String
    var color: Color = Palette.sub

    init(_ text: String, color: Color = Palette.sub) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text)
            .font(Typo.note())
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Große Zahl („35“, „14“, „42“), wächst mit der Schriftgröße (an `.largeTitle` gemessen).
struct BigNumber: View {
    let text: String
    var color: Color = Palette.ink
    @ScaledMetric private var size: CGFloat

    init(_ text: String, size: CGFloat = 52, color: Color = Palette.ink) {
        self.text = text
        self.color = color
        _size = ScaledMetric(wrappedValue: size, relativeTo: .largeTitle)
    }

    var body: some View {
        Text(text)
            .font(.system(size: size, weight: .bold).width(.condensed).monospacedDigit())
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }
}

/// Großer Rezeptname neben einer angeschnittenen Zeichnung (Start, Rezeptkopf): höchstens drei Zeilen. Ist ein einzelnes
/// Wort zu breit für die Spalte (lange Wörter wie „Zitronenrisotto“), wird die Schrift stufenweise kleiner, statt das Wort
/// mitten zu brechen; zuletzt verkleinert `minimumScaleFactor` noch etwas. Wächst mit der Schriftgröße (`.largeTitle`).
struct FittedTitle: View {
    let text: String
    var lines: Int = 3
    @ScaledMetric private var size: CGFloat

    init(_ text: String, size: CGFloat = 34, lines: Int = 3) {
        self.text = text
        self.lines = lines
        _size = ScaledMetric(wrappedValue: size, relativeTo: .largeTitle)
    }

    var body: some View {
        let word = Self.longestWord(text)
        // Die erste Stufe, in der das längste Wort in eine Zeile passt, wird gezeigt.
        ViewThatFits(in: .horizontal) {
            step(1.0, word: word)
            step(0.88, word: word)
            step(0.76, word: word)
            title(0.66)
        }
    }

    private func font(_ scale: CGFloat) -> Font {
        .system(size: size * scale, weight: .bold).width(.condensed)
    }

    /// Der Titel selbst; meldet als Wunschbreite 0, damit nur das längste Wort über die Stufe entscheidet.
    private func title(_ scale: CGFloat) -> some View {
        Text(text)
            .font(font(scale))
            .tracking(Typo.titleTracking)
            .foregroundStyle(Palette.ink)
            .lineLimit(lines)
            .minimumScaleFactor(0.8)
            .allowsTightening(true)
            .fixedSize(horizontal: false, vertical: true)
            .frame(minWidth: 0, idealWidth: 0, maxWidth: .infinity, alignment: .leading)
    }

    private func step(_ scale: CGFloat, word: String) -> some View {
        ZStack(alignment: .topLeading) {
            Text(word)
                .font(font(scale))
                .tracking(Typo.titleTracking)
                .lineLimit(1)
                .fixedSize()
                .hidden()
                .accessibilityHidden(true)
            title(scale)
        }
    }

    /// Längstes Wort (Trennung an Leerzeichen und Bindestrichen, dort darf die Zeile ohnehin umbrechen).
    static func longestWord(_ text: String) -> String {
        let words = text.split(whereSeparator: { $0.isWhitespace || $0 == "-" || $0 == "–" || $0 == "/" })
        return words.max(by: { $0.count < $1.count }).map(String.init) ?? text
    }
}

/// Wortmarke „CookTab“ mit dem kleinen Glas.
struct Wordmark: View {
    /// Drei Schichten wie im App-Zeichen: Tomate, Zitrone, Kräuter.
    private static let mark: [JarLayer] = [
        JarLayer(id: 0, name: "", tone: LayerTone(hex: 0xDB4B34, texture: .smooth), share: 0.36, firstStep: 0),
        JarLayer(id: 1, name: "", tone: LayerTone(hex: 0xF4CB37, texture: .smooth), share: 0.34, firstStep: 0),
        JarLayer(id: 2, name: "", tone: LayerTone(hex: 0x3F8A4A, texture: .smooth), share: 0.3, firstStep: 0)
    ]

    var body: some View {
        HStack(spacing: 7) {
            JarView(layers: Self.mark, width: 20)
            Text(verbatim: "CookTab")
                .font(.system(.title3, design: .default, weight: .bold))
                .tracking(-0.6)
                .foregroundStyle(Palette.ink)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "CookTab"))
        .accessibilityAddTraits(.isHeader)
    }
}

/// Hauptknopf: schwarze Kapsel (im Dunkelmodus hell), keine Verläufe.
struct FilledButtonStyle: ButtonStyle {
    var height: CGFloat
    @Environment(\.isEnabled) private var isEnabled

    init(height: CGFloat = Look.buttonHeight) {
        self.height = height
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.button())
            .foregroundStyle(isEnabled ? Palette.onPrimary : Palette.disabledInk)
            .multilineTextAlignment(.center)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: height)
            .padding(.horizontal, 16)
            .background(Capsule().fill(isEnabled ? Palette.primary : Palette.soft))
            .overlay(Capsule().strokeBorder(isEnabled ? Color.clear : Palette.line2, lineWidth: Look.line))
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(Capsule())
    }
}

/// Zweitknopf: hellgraue Kapsel („Rezept“, „Planen“), auf Wunsch weiß mit feiner Linie.
struct SoftButtonStyle: ButtonStyle {
    var height: CGFloat
    var outlined: Bool
    @Environment(\.isEnabled) private var isEnabled

    init(height: CGFloat = Look.buttonHeight, outlined: Bool = false) {
        self.height = height
        self.outlined = outlined
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.button())
            .foregroundStyle(isEnabled ? Palette.ink : Palette.disabledInk)
            .multilineTextAlignment(.center)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.vertical, 6)
            .frame(minHeight: height)
            .padding(.horizontal, 18)
            .background(Capsule().fill(outlined ? Palette.card : Palette.soft))
            .overlay(Capsule().strokeBorder(outlined ? Palette.line2 : Color.clear, lineWidth: Look.line))
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(Capsule())
    }
}

/// Symbol-Knopf ohne eigene Fläche (Suche, Einstellungen, Schließen, Woche vor/zurück), Tippfläche 44 pt.
struct RoundIconButton: View {
    let symbol: String
    let label: String
    var size: CGFloat = Look.icon
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            RoundIcon(symbol: symbol, size: size)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Inhalt eines Symbol-Knopfs (auch für NavigationLink und ShareLink).
struct RoundIcon: View {
    let symbol: String
    var size: CGFloat = Look.icon

    var body: some View {
        Image(systemName: symbol)
            .font(.system(.title3, design: .default, weight: .medium))
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .foregroundStyle(Palette.ink)
            .frame(minWidth: size, minHeight: size)
            .contentShape(Rectangle())
    }
}

/// Zeile einer Rezeptliste: Glas (oder Foto), Titel, Herkunft, Minuten.
struct RecipeRow: View {
    let recipe: SavedRecipe

    var body: some View {
        HStack(spacing: 12) {
            RecipeJar(recipe: recipe, width: 40)
                .frame(width: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(recipe.title)
                    .font(Typo.rowTitle())
                    .foregroundStyle(Palette.ink)
                    .lineLimit(2)
                HStack(spacing: 4) {
                    Text(recipe.originShort)
                    if let m = recipe.minutes {
                        Text(verbatim: "·")
                        Text(T("common.minutes", m))
                    }
                }
                .font(Typo.small())
                .foregroundStyle(Palette.sub)
                .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

extension SavedRecipe {
    /// Kurze Quelle („Instagram“, „Kochbuch“).
    var originShort: String {
        if !person.isEmpty { return T("detail.from", person) }
        switch origin {
        case "social", "web":
            let raw = (sourceName ?? "").replacingOccurrences(of: "www.", with: "")
            let first = raw.split(separator: ".").first.map(String.init) ?? ""
            guard !first.isEmpty else { return T("stamp.web") }
            return first.prefix(1).uppercased() + first.dropFirst()
        case "photo": return T("stamp.photo")
        case "screenshot": return T("stamp.screenshot")
        case "text": return T("stamp.text")
        default: return T("stamp.manual")
        }
    }
}
