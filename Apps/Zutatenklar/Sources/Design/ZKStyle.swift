import SwiftUI
import UIKit

/// Gestaltung „Leuchtstift“ (Meisterentwurf 12/2026): Schwarz auf Weiß wie die Zutatenliste. Farbe trägt nur der Strich über
/// Auffälligem und der Fotografieren-Knopf (Mandarine). Grün trägt nur das große Wort „Nichts Fragliches“ und sein Haken (Design-Runde
/// 28.12.); in der Zutatenliste bleibt Unauffälliges ohne Strich, denn Grün hieße dort „geprüft und gut“.
enum ZKStyle {
    // MARK: Farben (hell / dunkel)
    static let ink = dyn(0x111318, 0xF2F3F5)          // Schrift, Hauptknopf, Auswahl
    static let onInk = dyn(0xFFFFFF, 0x111318)        // Schrift auf dem Hauptknopf
    static let page = dyn(0xFFFFFF, 0x0B0B0F)         // Seiten
    static let soft = dyn(0xF3F4F7, 0x1A1B21)         // runde Kopfknöpfe, Erklärung, Suchfeld
    static let tile = dyn(0xFFFFFF, 0x2A2C34)         // Grund hinter freigestellten Produktbildern
    static let paper = dyn(0xF3F4F7, 0x0B0B0F)        // Grund der Blätter mit Formular
    static let card = dyn(0xFFFFFF, 0x1A1B21)         // Bildkarte zum Teilen
    static let line = dyn(0xE9EBEF, 0x25272E)         // feine Linien
    static let mute = dyn(0x5B6472, 0xA9AFBC)         // Nebentext
    static let quiet = dyn(0xB4B9C4, 0x575C68)        // leere Auswahl, abgeschnittener Text
    static let accent = dyn(0xF2610D, 0xF2610D)       // Mandarine: nur Fotografieren
    static let onMark = dyn(0x111318, 0x111318)       // Schrift auf Strich und Mandarine
    static let danger = dyn(0xB3261E, 0xB3261E)       // Löschen beim Wischen

    // MARK: Leuchtstift: Fläche und dichteres Ende
    static let unclear = dyn(0xFFD05A, 0xF2B93B)      // fraglich
    static let unclearEnd = dyn(0xFFC23A, 0xE3A621)
    static let calm = dyn(0xE6E9EF, 0x2A2D36)         // ohne Farbe: Feld des Grundes hinter einer Zutat
    static let calmEnd = dyn(0xD5D9E2, 0x3A3E49)
    static let conflicts = dyn(0xFFA89E, 0xF28478)    // passt nicht
    static let conflictsEnd = dyn(0xFF9488, 0xE57165)
    static let clear = dyn(0xBDEBCB, 0x7FD69A)        // nichts Fragliches gefunden
    static let clearEnd = dyn(0xA5DFB8, 0x6AC788)
    static let locked = dyn(0xE6E9EF, 0x2A2D36)       // gesperrter Knopf, Schrift darauf: `mute`

    /// Seitenrand.
    static let margin: CGFloat = 20

    // MARK: Linien und Formen (fein, rund)
    static let ruleHeavy: CGFloat = 1
    static let ruleMedium: CGFloat = 1
    static let ruleHair: CGFloat = 0.5
    static let corner: CGFloat = 20
    static let smallCorner: CGFloat = 12

    // MARK: Schriften: iOS-Systemschrift (SF Pro), wächst mit der Schriftgröße des iPhones mit
    /// Titel: semibold.
    static func head(_ size: CGFloat = 34, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        system(size, relativeTo: style, weight: .semibold)
    }
    /// Lesetext.
    static func text(_ size: CGFloat = 16, weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        system(size, relativeTo: style, weight: weight)
    }
    /// Nebentext: wächst nur bis „Bedienungshilfen 2“ mit, damit der Rat darüber Platz behält. Nie für Schutzhinweise.
    static func sideText(_ size: CGFloat = 15) -> Font {
        let current = UITraitCollection.current.preferredContentSizeCategory
        let category: UIContentSizeCategory = current > .accessibilityLarge ? .accessibilityLarge : current
        let traits = UITraitCollection(preferredContentSizeCategory: category)
        return .system(size: UIFontMetrics(forTextStyle: .body).scaledValue(for: size, compatibleWith: traits))
    }
    /// Größe für große Wörter: wächst mit, wird aber kleiner, sobald das längste Wort nicht in eine Zeile passt.
    static func fitting(_ text: String, size: CGFloat, largest: CGFloat, width: CGFloat) -> CGFloat {
        let wanted = min(scaled(size, .largeTitle), largest)
        let font = UIFont.systemFont(ofSize: wanted, weight: .semibold)
        let widest = text.split(whereSeparator: \.isWhitespace)
            .map { (String($0) as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        return widest > width && width > 0 ? wanted * width / widest : wanted
    }

    /// Breite des Inhalts zwischen den Rändern.
    @MainActor static var contentWidth: CGFloat { UIScreen.main.bounds.width - 2 * margin }

    /// Maß, das mit der Schriftgröße mitwächst (Zeilenhöhe, Spaltenbreite). Oberhalb von „Bedienungshilfen 3“ bleibt es
    /// stehen, passend zur Grenze in `ZutatenklarApp`.
    static func scaled(_ size: CGFloat, _ style: UIFont.TextStyle = .body) -> CGFloat {
        let current = UITraitCollection.current.preferredContentSizeCategory
        let category: UIContentSizeCategory = current > .accessibilityExtraLarge ? .accessibilityExtraLarge : current
        return UIFontMetrics(forTextStyle: style).scaledValue(for: size, compatibleWith: UITraitCollection(preferredContentSizeCategory: category))
    }

    private static func system(_ size: CGFloat, relativeTo style: Font.TextStyle, weight: Font.Weight) -> Font {
        .system(size: scaled(size, uiStyle(style)), weight: weight)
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

    private static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }
}

/// Feine Trennlinie.
struct ZKRule: View {
    var weight: CGFloat = ZKStyle.ruleHair
    var body: some View {
        Rectangle().fill(ZKStyle.line).frame(height: max(weight, 0.5)).accessibilityHidden(true)
    }
}

// MARK: Platz über der Menüleiste

private struct ShellBottomKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    /// Unterer Rand des Bereichs samt Menüleiste, außerhalb des `NavigationStack` gemessen.
    fileprivate var shellBottom: CGFloat {
        get { self[ShellBottomKey.self] }
        set { self[ShellBottomKey.self] = newValue }
    }
}

extension View {
    /// Um den `NavigationStack` eines Reiters: merkt, wie viel Platz die Menüleiste unten braucht.
    func measuresShell() -> some View { modifier(MeasuresShell()) }
    /// Auf jeder Seite darin: Der `NavigationStack` reicht den Platz für die Leiste nicht immer weiter; dann verschwanden der
    /// Kamera-Knopf und das Ende der Seite hinter ihr. Ergänzt wird nur, was fehlt.
    func clearsShell() -> some View { modifier(ClearsShell()) }
    /// Weicher Auslauf über einer festen Knopfzeile statt mitten durch die Schrift.
    func fadesAbove() -> some View {
        overlay(alignment: .top) {
            LinearGradient(colors: [ZKStyle.page.opacity(0), ZKStyle.page], startPoint: .top, endPoint: .bottom)
                .frame(height: 24).offset(y: -24).allowsHitTesting(false)
        }
    }
}

/// Reine Rechnung, getestet: So viel fehlt einer Seite unten noch bis über die Menüleiste.
enum ShellSpace {
    static func missing(wanted: CGFloat, given: CGFloat) -> CGFloat { max(0, wanted - given) }
}

/// Beide Maße kommen aus demselben Durchgang, in dem die Seite gezeichnet wird. Vorher wurden sie danach gemeldet: Ein Bild lang stand
/// der Kamera-Knopf rund 50 pt zu hoch, auf langsamen Geräten sichtbar (Design-Runde E1).
private struct MeasuresShell: ViewModifier {
    func body(content: Content) -> some View {
        GeometryReader { proxy in
            content.environment(\.shellBottom, proxy.safeAreaInsets.bottom)
        }
    }
}

private struct ClearsShell: ViewModifier {
    @Environment(\.shellBottom) private var wanted

    func body(content: Content) -> some View {
        GeometryReader { proxy in
            content
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    Color.clear.frame(height: ShellSpace.missing(wanted: wanted, given: proxy.safeAreaInsets.bottom)).allowsHitTesting(false)
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
                // Der Platz steht fest, nichts davon bewegt sich.
                .animation(nil, value: wanted)
        }
    }
}

// MARK: Seiten auf kleinen iPhones

/// Stapelt Blöcke untereinander. Was im ersten Ausschnitt nicht mehr ganz Platz hat, beginnt erst darunter: Keine Zeile steht halb
/// abgeschnitten über einem festen Knopf. Passt alles, ist es ein gewöhnlicher Stapel.
struct WholeBlocks: Layout {
    /// Höhe des sichtbaren Ausschnitts.
    let viewport: CGFloat

    /// Obere Kanten der Blöcke und die ganze Höhe.
    /// - Parameter free: Blöcke, die angeschnitten sein dürfen (langer Text); sie rücken nie weg.
    /// - Parameter fade: So viel über dem unteren Rand ist schon ausgeblendet; ein Block, der dort hineinragt, gilt als angeschnitten.
    static func tops(_ heights: [CGFloat], viewport: CGFloat, free: Set<Int> = [], fade: CGFloat = 0) -> (tops: [CGFloat], total: CGFloat) {
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for (index, height) in heights.enumerated() {
            // Ein Block, der höher ist als der ganze Ausschnitt, ließe sich nirgends ganz zeigen.
            let isCut = y > 0 && y < viewport && y + height > viewport - fade + 0.5
            if isCut && height <= viewport && !free.contains(index) { y = viewport }
            tops.append(y)
            y += height
        }
        return (tops, y)
    }

    struct Free: LayoutValueKey {
        static let defaultValue = false
    }

    private func free(_ subviews: Subviews) -> Set<Int> {
        Set(subviews.indices.filter { subviews[$0][Free.self] })
    }

    private func heights(_ subviews: Subviews, width: CGFloat?) -> [CGFloat] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let width: CGFloat = proposal.width ?? ideal
        return CGSize(width: width, height: Self.tops(heights(subviews, width: width), viewport: viewport, free: free(subviews)).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops = Self.tops(heights(subviews, width: bounds.width), viewport: viewport, free: free(subviews)).tops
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
