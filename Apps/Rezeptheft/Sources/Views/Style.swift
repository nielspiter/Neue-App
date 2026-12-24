import SwiftUI
import UIKit
import PhotoCore

// Grundstil „Safranfaden“ (Entwürfe v3, Platz 1, Projektstandard Design): Schriften, Formen und wiederkehrende Bausteine.
// Farben: `Palette` in Recipe.swift. Werte: entwuerfe/v3/theme-werte.md. Nur iOS-Systemschrift (SF Pro), SF Symbols.

/// Schrift-Rangordnung über die Text-Stile von iOS: alles wächst mit der eingestellten Schriftgröße (Dynamic Type).
enum Typo {
    /// Seitentitel („Diese Woche“, „Kochbücher“).
    static func screenTitle() -> Font { .system(.largeTitle, design: .default, weight: .semibold) }
    /// Rezeptname groß („Zitronenrisotto“).
    static func dishTitle() -> Font { .system(.title, design: .default, weight: .semibold) }
    /// Abschnitt („Zutaten“, „Montag, 14. Dezember“).
    static func section() -> Font { .system(.title3, design: .default, weight: .semibold) }
    /// Kochmodus: Anweisung.
    static func stepText() -> Font { .system(.title2, design: .default, weight: .regular) }
    /// Zeilentitel („Einkauf“, Rezeptname in Listen).
    static func rowTitle() -> Font { .system(.headline, design: .default, weight: .semibold) }
    /// Lesetext.
    static func body() -> Font { .system(.body, design: .default, weight: .regular) }
    /// Lesetext hervorgehoben.
    static func bodyBold() -> Font { .system(.body, design: .default, weight: .semibold) }
    /// Mengen in Listen: gleich breite Ziffern, fett.
    static func amount() -> Font { .system(.body, design: .default, weight: .semibold).monospacedDigit() }
    /// Mengen groß und leicht (Einkauf, „Für diesen Schritt“).
    static func quantity() -> Font { .system(.title2, design: .default, weight: .light).monospacedDigit() }
    /// Mittelgroße leichte Zahl (Kochbücher, Portionen).
    static func number() -> Font { .system(.largeTitle, design: .default, weight: .light).monospacedDigit() }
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

    /// Laufweite der Titel (−0,02 em).
    static let titleTracking: CGFloat = -0.5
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
    /// Strichmuster für freie Tage.
    static let dash: [CGFloat] = [5, 4]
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

/// Karte: weiß, Radius 20, sehr leichter Schatten (im Dunkelmodus statt Schatten eine feine Linie).
struct PanelModifier: ViewModifier {
    var padding: CGFloat = 16
    var fill: Color = Palette.card
    var radius: CGFloat = Look.radius
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(fill)
                    .shadow(color: scheme == .dark ? .clear : Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(scheme == .dark ? Palette.line : Color.clear, lineWidth: Look.line)
            )
    }
}

extension View {
    /// Karte im Grundstil.
    func panel(padding: CGFloat = 16, fill: Color = Palette.card, radius: CGFloat = Look.radius) -> some View {
        modifier(PanelModifier(padding: padding, fill: fill, radius: radius))
    }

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

    /// Gestrichelter Rahmen (freie Tage, Hinweise).
    func dashedBox(color: Color = Palette.line2, radius: CGFloat = 16) -> some View {
        overlay(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .strokeBorder(color, style: StrokeStyle(lineWidth: Look.border, dash: Look.dash))
        )
    }

    /// Bildschirmgrund (kühles Hellgrau / echtes Dunkel).
    func screenBg() -> some View {
        background(Palette.bg.ignoresSafeArea())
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
    var font: Font = .system(.headline, design: .default, weight: .semibold).monospacedDigit()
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

/// Pille: Kapsel in Safran-Tönung („aus 2 Rezepten“, „1 Rückfrage“, „Link erkannt“), auf Wunsch neutral.
struct Pill: View {
    enum Kind { case tint, soft, outline }

    let text: String
    var symbol: String?
    var kind: Kind = .tint

    init(_ text: String, symbol: String? = nil, kind: Kind = .tint) {
        self.text = text
        self.symbol = symbol
        self.kind = kind
    }

    var body: some View {
        HStack(spacing: 4) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.system(.caption, design: .default, weight: .semibold))
            }
            Text(text)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .font(Typo.label())
        .foregroundStyle(kind == .tint ? Palette.onTint : Palette.ink)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(kind == .tint ? Palette.tint : (kind == .soft ? Palette.soft : Palette.card)))
        .overlay(Capsule().strokeBorder(kind == .outline ? Palette.line2 : Color.clear, lineWidth: Look.line))
    }
}

/// Große leichte Zahl („35“, „14“, „42“), wächst mit der Schriftgröße (an `.largeTitle` gemessen).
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
            .font(.system(size: size, weight: .light).monospacedDigit())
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
        .system(size: size * scale, weight: .semibold)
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

/// Schild „Plus“.
struct PlusBadge: View {
    var body: some View {
        Pill(T("common.plus"), kind: .soft)
    }
}

/// Wortmarke „CookTab“: Safran-Punkt (9 pt) und Name, halbfett, enge Laufweite.
struct Wordmark: View {
    var body: some View {
        HStack(spacing: 7) {
            Circle()
                .fill(Palette.accent)
                .frame(width: 9, height: 9)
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

/// Herkunft einer Einkaufszeile. Ein Rezept: Safran-Punkt + Name. Mehrere: Verzweigung vom Punkt zu je einem Ast
/// „2 · Zitronenrisotto“ / „1 · Ofengemüse“ (Teilmengen je Rezept), statt gleicher Doppelpunkte.
struct OriginBranch: View {
    let parts: [ShoppingPart]
    let unit: MeasureUnit?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if parts.count == 1 {
                HStack(spacing: 6) {
                    Circle().fill(Palette.accent).frame(width: 7, height: 7)
                    Text(parts[0].recipe)
                        .lineLimit(2)
                }
            } else {
                ForEach(Array(parts.enumerated()), id: \.offset) { index, part in
                    HStack(spacing: 6) {
                        BranchConnector(first: index == 0, last: index == parts.count - 1)
                            .stroke(Palette.accent, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                            .frame(width: 18)
                            .overlay(alignment: .leading) {
                                if index == 0 {
                                    Circle().fill(Palette.accent).frame(width: 7, height: 7)
                                }
                            }
                        Text(label(part))
                            .lineLimit(2)
                            .padding(.vertical, 3)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .font(Typo.small())
        .foregroundStyle(Palette.sub)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(parts.map(label).joined(separator: ", "))
    }

    private func label(_ part: ShoppingPart) -> String {
        guard let q = part.quantity, q > 0 else { return part.recipe }
        let amount = IngredientFormat.amount(q, unit)
        return amount + " · " + part.recipe
    }
}

/// Linien der Verzweigung: Stamm links, je Zeile ein Bogen zum Text.
struct BranchConnector: Shape {
    var first: Bool
    var last: Bool

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let x = rect.minX + 3.5
        let y = rect.midY
        if first {
            p.move(to: CGPoint(x: x, y: y))
            p.addLine(to: CGPoint(x: rect.maxX, y: y))
        } else {
            p.move(to: CGPoint(x: x, y: rect.minY))
            p.addLine(to: CGPoint(x: x, y: max(rect.minY, y - 6)))
            p.addQuadCurve(to: CGPoint(x: rect.maxX, y: y), control: CGPoint(x: x, y: y))
        }
        if !last {
            p.move(to: CGPoint(x: x, y: y))
            p.addLine(to: CGPoint(x: x, y: rect.maxY))
        }
        return p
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

/// Runder Symbol-Knopf (Suche, Einstellungen, Schließen, Woche vor/zurück).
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

/// Inhalt eines runden Symbol-Knopfs (auch für NavigationLink und ShareLink): weißer Kreis mit leichtem Schatten.
struct RoundIcon: View {
    let symbol: String
    var size: CGFloat = Look.icon
    var fill: Color = Palette.card
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(Palette.ink)
            .frame(width: size, height: size)
            .background(
                Circle()
                    .fill(fill)
                    .shadow(color: scheme == .dark || fill != Palette.card ? .clear : Color.black.opacity(0.06), radius: 6, x: 0, y: 2)
            )
            .overlay(Circle().strokeBorder(scheme == .dark ? Palette.line : Color.clear, lineWidth: Look.line))
            .contentShape(Circle())
    }
}

/// Zeile einer Rezeptliste: Gericht-Kachel 44 (Foto oder Zeichnung), Titel, Herkunft, Minuten.
struct RecipeRow: View {
    let recipe: SavedRecipe
    /// Zeichnung aus der Liste (Nachbarn verschieden); ohne Angabe die des Rezepts.
    var style: DishStyle?

    var body: some View {
        HStack(spacing: 12) {
            DishThumb(style: style ?? recipe.dishStyle, photo: recipe.imageData, size: 44, radius: 12)
            VStack(alignment: .leading, spacing: 2) {
                Text(recipe.title)
                    .font(Typo.rowTitle())
                    .foregroundStyle(Palette.ink)
                    .lineLimit(2)
                HStack(spacing: 4) {
                    Text(recipe.originShort)
                    if let m = recipe.minutes {
                        Text("·")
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
