import SwiftUI
import UIKit
import PhotoCore

// Schriften, Formen und wiederkehrende Bausteine. Alles in SF Pro (normale Breite), Mengen groß und leicht.
// Bilder aus Zutaten: Views/ZutatView.swift. Farben: `Palette` in Recipe.swift.

/// Schrift-Rangordnung über die Text-Stile von iOS: alles wächst mit der eingestellten Schriftgröße (Dynamic Type).
enum Typo {
    /// Abschnitt („Zutaten“, „Obst & Gemüse“).
    static func section() -> Font { .system(.title2, design: .default, weight: .semibold) }
    /// Zeilentitel („Einkauf“, Rezeptname in Listen).
    static func rowTitle() -> Font { .system(.headline, design: .default, weight: .semibold) }
    /// Lesetext.
    static func body() -> Font { .system(.body, design: .default, weight: .regular) }
    /// Lesetext hervorgehoben.
    static func bodyBold() -> Font { .system(.body, design: .default, weight: .semibold) }
    /// Mengen in Listen: gleich breite Ziffern, halbfett.
    static func amount() -> Font { .system(.body, design: .default, weight: .semibold).monospacedDigit() }
    /// Nebentext (Farbe `Palette.sub`).
    static func note() -> Font { .system(.callout, design: .default, weight: .regular) }
    /// Kleintext („2 von 4 besorgt“).
    static func small() -> Font { .system(.subheadline, design: .default, weight: .regular) }
    /// Kleine Hervorhebung (Spaltenköpfe).
    static func label() -> Font { .system(.subheadline, design: .default, weight: .medium) }
    /// Knopf.
    static func button() -> Font { .system(.headline, design: .default, weight: .semibold) }
    /// Beschriftung der Menüleiste (aktiver Reiter halbfett).
    static func tab(active: Bool) -> Font { .system(.caption2, design: .default, weight: active ? .semibold : .medium) }

    /// Laufweite der großen Titel (Anteil der Schriftgröße, bei 34 pt −0,7).
    static let titleTracking: CGFloat = -0.02
}

/// Formwerte: weiche Rundungen, feine Linien, Kapseln.
enum Look {
    /// Karten, Kacheln, Fotos.
    static let radius: CGFloat = 20
    /// Rückfrage.
    static let askRadius: CGFloat = 18
    /// Kleine Flächen (Felder).
    static let smallRadius: CGFloat = 14
    /// Feine Linie.
    static let line: CGFloat = 1
    /// Rand von Abhakfeldern und Timer-Knopf.
    static let border: CGFloat = 1.6
    /// Runder Symbol-Knopf.
    static let icon: CGFloat = 44
    /// Abhakfeld (32 × 32, Radius 10).
    static let check: CGFloat = 32
    static let checkRadius: CGFloat = 10
    /// Hauptknopf, großer Knopf für die Küche und den Laden.
    static let buttonHeight: CGFloat = 56
    static let bigButton: CGFloat = 72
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

    /// Bildschirmgrund (Weiß / echtes Dunkel).
    func screenBg() -> some View {
        background(Palette.bg.ignoresSafeArea())
    }

    /// Fester Fuß einer rollenden Seite: deckender Grund, kein Verlauf. Die Oberkante erscheint nur, solange Inhalt darunter
    /// durchrollt; dafür kennzeichnet `rollEnde()` das Ende des Inhalts.
    func festerFuss<Foot: View>(@ViewBuilder _ foot: () -> Foot) -> some View {
        modifier(FesterFuss(foot: foot()))
    }

    /// Kennzeichnet den gerollten Inhalt einer Seite mit festem Fuß, vor seinem unteren Abstand.
    func rollEnde() -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.preference(key: RollEnde.self, value: proxy.frame(in: .global).maxY)
            }
        }
    }

    /// Deckender Grund eines Fußes; `contentEnd` = Unterkante des Inhalts auf dem Bildschirm.
    func softFooter(contentEnd: CGFloat) -> some View {
        overlay {
            GeometryReader { proxy in
                Hairline().opacity(contentEnd > proxy.frame(in: .global).minY + 1 ? 1 : 0)
            }
            .allowsHitTesting(false)
        }
        .background(Palette.bg.ignoresSafeArea(edges: .bottom))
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

    /// Kennzeichnet das große Bild oben auf einer Seite.
    func kopfEnde() -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.preference(key: KopfEnde.self, value: proxy.frame(in: .global).maxY)
            }
        }
    }

    /// Unter der Uhr liegt das Bild; ist es weggerollt (oder gibt es keins), läuft dort nichts mehr durch.
    func uhrUeberBild(_ top: CGFloat) -> some View { modifier(UhrUeberBild(top: top)) }

    /// Überschrift eines Abschnitts oder einer leeren Seite.
    func titleStyle(_ font: Font = Typo.section()) -> some View {
        self
            .font(font)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Unterkante des gerollten Inhalts auf dem Bildschirm.
private struct RollEnde: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

/// Unterkante des Bildes oben auf der Seite; 0, wenn es keins gibt.
private struct KopfEnde: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

private struct UhrUeberBild: ViewModifier {
    let top: CGFloat
    @State private var end: CGFloat = .infinity

    func body(content: Content) -> some View {
        content
            .scrollClipDisabled()
            .onPreferenceChange(KopfEnde.self) { end = $0 }
            .overlay(alignment: .top) {
                Color.clear
                    .frame(height: 1)
                    .background(Palette.bg, ignoresSafeAreaEdges: .top)
                    .opacity(end < top + 4 ? 1 : 0)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
    }
}

private struct FesterFuss<Foot: View>: ViewModifier {
    let foot: Foot
    @State private var end: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) { foot.softFooter(contentEnd: end) }
            .onPreferenceChange(RollEnde.self) { end = $0 }
    }
}

/// Blöcke untereinander über einem festen Fuß: Ein Block, den der Fuß im ersten Ausschnitt anschneiden würde, beginnt erst darunter.
struct GanzeBloecke: Layout {
    /// Höhe des sichtbaren Ausschnitts.
    let hoehe: CGFloat

    /// Obere Kanten der Blöcke und die ganze Höhe.
    static func kanten(_ hoehen: [CGFloat], ausschnitt: CGFloat) -> (oben: [CGFloat], gesamt: CGFloat) {
        var oben: [CGFloat] = []
        var y: CGFloat = 0
        for hoehe in hoehen {
            let angeschnitten = y > 0 && y < ausschnitt && y + hoehe > ausschnitt + 0.5
            if angeschnitten { y = ausschnitt }
            oben.append(y)
            y += hoehe
        }
        return (oben, y)
    }

    private func hoehen(_ subviews: Subviews, breite: CGFloat?) -> [CGFloat] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: breite, height: nil)).height }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let breite: CGFloat = proposal.width ?? ideal
        return CGSize(width: breite, height: Self.kanten(hoehen(subviews, breite: breite), ausschnitt: hoehe).gesamt)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let oben: [CGFloat] = Self.kanten(hoehen(subviews, breite: bounds.width), ausschnitt: hoehe).oben
        for (index, subview) in subviews.enumerated() {
            let punkt = CGPoint(x: bounds.minX, y: bounds.minY + oben[index])
            subview.place(at: punkt, anchor: .topLeading, proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }
}

/// Mengen-Spalte (80 pt) mit Text daneben. Bei sehr großer Schrift steht die Menge darüber, damit nichts gequetscht wird.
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
                    .frame(width: 80, alignment: .leading)
                content()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

/// Zutat in einer Liste: Menge und Name (Rezeptseite, Prüfen, Zutatenliste beim Kochen).
struct ZutatZeile: View {
    let line: IngredientLine
    var faded = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if line.isHeading {
            // „Für den Teig“ gliedert die Liste.
            Text(line.name.hasSuffix(":") ? String(line.name.dropLast()) : line.name)
                .font(Typo.bodyBold())
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
        } else {
            zeile
        }
    }

    private var zeile: some View {
        AmountColumn(amount: IngredientFormat.amount(line)) {
            if typeSize.isAccessibilitySize {
                GrosseZeile(IngredientFormat.name(line), faded: faded)
            } else {
                Text(IngredientFormat.name(line))
                    .font(Typo.body())
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .foregroundStyle(faded ? Palette.sub : Palette.ink)
        .strikethrough(faded, color: Palette.sub)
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

/// Angaben mit Punkt dazwischen („Gekocht · Abend · 12 Port.“). Passen sie nicht in eine Zeile, bricht sie an einem Punkt um und der
/// Punkt entfällt: Er hängt nie allein am Zeilenende.
struct MetaZeile: View {
    let parts: [Text]

    init(_ parts: [Text]) { self.parts = parts }
    init(_ parts: [String]) { self.parts = parts.map { Text(verbatim: $0) } }

    var body: some View {
        if parts.count < 2 {
            parts.first?.fixedSize(horizontal: false, vertical: true)
        } else {
            ViewThatFits(in: .horizontal) {
                line(parts)
                if parts.count > 2 {
                    VStack(alignment: .leading, spacing: 1) {
                        line(Array(parts.dropLast()))
                        line(Array(parts.suffix(1)))
                    }
                }
                VStack(alignment: .leading, spacing: 1) {
                    ForEach(parts.indices, id: \.self) { index in
                        parts[index].fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    private func line(_ list: [Text]) -> some View {
        var text = list[0]
        for part in list.dropFirst() { text = text + Text(verbatim: " · ") + part }
        return text.lineLimit(1)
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

/// Große Zahl („35“, „14“, „42“), leicht gezeichnet; wächst mit der Schriftgröße (an `.largeTitle` gemessen).
struct BigNumber: View {
    let text: String
    var limit: CGFloat
    var weight: Font.Weight
    @ScaledMetric private var scaled: CGFloat

    init(_ text: String, size: CGFloat = 52, limit: CGFloat = .infinity, weight: Font.Weight = .light) {
        self.text = text
        self.limit = limit
        self.weight = weight
        _scaled = ScaledMetric(wrappedValue: size, relativeTo: .largeTitle)
    }

    var body: some View {
        let size = min(scaled, limit)
        Text(text)
            .font(.system(size: size, weight: weight).monospacedDigit())
            .tracking(-size * 0.03)
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
    }
}

/// Großer Titel (Seiten, Rezeptnamen): höchstens drei Zeilen. Ist ein einzelnes
/// Wort zu breit für die Spalte (lange Wörter wie „Zitronenrisotto“), wird die Schrift stufenweise kleiner, statt das Wort
/// mitten zu brechen; zuletzt verkleinert `minimumScaleFactor` noch etwas. Wächst mit der Schriftgröße (`.largeTitle`).
struct FittedTitle: View {
    let text: String
    var lines: Int = 3
    var weight: Font.Weight = .semibold
    /// Obergrenze, über die auch die größte Systemschrift nicht hinausgeht.
    var limit: CGFloat = .infinity
    @ScaledMetric private var scaled: CGFloat

    private var size: CGFloat { min(scaled, limit) }

    init(_ text: String, size: CGFloat = 34, lines: Int = 3, weight: Font.Weight = .semibold, limit: CGFloat = .infinity) {
        self.limit = limit
        self.text = text
        self.lines = lines
        self.weight = weight
        _scaled = ScaledMetric(wrappedValue: size, relativeTo: .largeTitle)
    }

    var body: some View {
        let word = Self.longestWord(text)
        // Die erste Stufe, in der das längste Wort in eine Zeile passt, wird gezeigt.
        ViewThatFits(in: .horizontal) {
            step(1.0, word: word)
            step(0.88, word: word)
            step(0.76, word: word)
            step(0.66, word: word)
            title(0.56)
        }
    }

    private func font(_ scale: CGFloat) -> Font {
        .system(size: size * scale, weight: weight)
    }

    /// Der Titel selbst; meldet als Wunschbreite 0, damit nur das längste Wort über die Stufe entscheidet.
    private func title(_ scale: CGFloat) -> some View {
        Text(text)
            .font(font(scale))
            .tracking(size * scale * Typo.titleTracking)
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
                .tracking(size * scale * Typo.titleTracking)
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

/// Name in einer Liste bei sehr großer Schrift: Lange Wörter („Knoblauchzehen“) werden etwas kleiner, statt mitten zu brechen.
struct GrosseZeile: View {
    let text: String
    var weight: Font.Weight
    var faded: Bool

    init(_ text: String, weight: Font.Weight = .regular, faded: Bool = false) {
        self.text = text
        self.weight = weight
        self.faded = faded
    }

    var body: some View {
        FittedTitle(text, size: 26, lines: 6, weight: weight)
            .multilineTextAlignment(.leading)
            .opacity(faded ? 0.6 : 1)
    }
}

/// Wortmarke „CookTab“.
struct Wordmark: View {
    var body: some View {
        Text(verbatim: "CookTab")
            .font(.system(.title3, design: .default, weight: .semibold))
            .tracking(-0.4)
            .foregroundStyle(Palette.ink)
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

/// Menge wählen, überall gleich: Minus, Wert, Plus. Beide Knöpfe sind graue Kreise und wachsen mit der Schrift.
struct MengenWahl: View {
    let value: String
    let less: String
    let more: String
    let canLess: Bool
    let canMore: Bool
    /// Knöpfe außen, Wert in der Mitte der verfügbaren Breite.
    let stretch: Bool
    /// Mindestbreite des Werts, damit Knöpfe in Zeilen untereinander fluchten.
    let valueWidth: CGFloat?
    let spoken: String?
    let onLess: () -> Void
    let onMore: () -> Void
    @ScaledMetric private var scaled: CGFloat

    init(_ value: String, less: String, more: String, canLess: Bool = true, canMore: Bool = true, stretch: Bool = false,
         valueWidth: CGFloat? = nil, spoken: String? = nil, onLess: @escaping () -> Void, onMore: @escaping () -> Void) {
        self.value = value
        self.less = less
        self.more = more
        self.canLess = canLess
        self.canMore = canMore
        self.stretch = stretch
        self.valueWidth = valueWidth
        self.spoken = spoken
        self.onLess = onLess
        self.onMore = onMore
        _scaled = ScaledMetric(wrappedValue: 38, relativeTo: .title3)
    }

    var body: some View {
        HStack(spacing: 6) {
            knob("minus", edge: .leading, label: less, enabled: canLess, action: onLess)
            Text(value)
                .font(Typo.bodyBold().monospacedDigit())
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(minWidth: valueWidth, maxWidth: stretch ? .infinity : nil)
                .accessibilityLabel(spoken ?? value)
            knob("plus", edge: .trailing, label: more, enabled: canMore, action: onMore)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    /// Der Kreis schließt außen mit dem Rand der Zeile ab, die Tippfläche von 44 pt ragt nur nach innen darüber hinaus.
    private func knob(_ symbol: String, edge: Alignment, label: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        let side = min(max(scaled, 38), 60)
        return Button {
            Haptics.tick()
            action()
        } label: {
            Image(systemName: symbol)
                .font(.system(size: side * 0.42, weight: .semibold))
                .foregroundStyle(Palette.ink)
                .frame(width: side, height: side)
                .background(Circle().fill(Palette.soft))
                .frame(minWidth: 44, minHeight: 44, alignment: edge)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.35)
        .accessibilityLabel(label)
    }
}

/// Zeile einer Rezeptliste: Bild, Titel, Herkunft, Minuten.
struct RecipeRow: View {
    let recipe: SavedRecipe
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(alignment: typeSize.isAccessibilitySize ? .top : .center, spacing: 12) {
            RezeptBild(recipe: recipe, width: 56)
            VStack(alignment: .leading, spacing: 2) {
                if typeSize.isAccessibilitySize {
                    GrosseZeile(recipe.title, weight: .semibold)
                } else {
                    Text(recipe.title)
                        .font(Typo.rowTitle())
                        .foregroundStyle(Palette.ink)
                        .lineLimit(2)
                }
                MetaZeile([recipe.originShort] + (recipe.minutes.map { [T("common.minutes", $0)] } ?? []))
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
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
