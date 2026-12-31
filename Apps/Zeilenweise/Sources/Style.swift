import SwiftUI
import UIKit

/// Grundstil „UV-Licht“ (Projektstandard Design 14.12., Designprüfung 21.12., Meisterentwurf 24.12.): Weiß, darauf
/// gerade geschnittene Streifen aus dem Originalfoto, feine Linien, neben der Handschrift nur eine Schrift (SF Pro) und als einzige
/// Akzentfarbe UV-Orchidee – das Licht der UV-Lampe, unter der Archive verblasste Tinte wieder lesbar machen.
/// Alle Farben und Schriften stehen nur hier, damit ein anderer Grundstil ein Austausch dieser Datei ist.
enum Ink {
    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }

    /// Fläche des Bildschirms (Weiß, im Dunkeln echtes Dunkel ohne Braun).
    static let desk = dynamic(0xFFFFFF, 0x0E0F13)
    /// Schrift und Tinte.
    static let text = dynamic(0x1B2430, 0xF2F3F5)
    /// Zweitschrift (Kontrast 5,9:1 auf Weiß, Zielgruppe 45–75).
    static let muted = dynamic(0x5B6673, 0xA1A7B3)
    /// Haarlinien (unter jeder Zeile, Trennlinien).
    static let rule = dynamic(0xD9E0E8, 0x2C3038)
    /// Ruhige Fläche (zweite Knöpfe, Eingabefelder, Balken-Hintergrund).
    static let hair = dynamic(0xF1F4F7, 0x23262D)
    /// UV-Orchidee: Handlung, Auswahl, Markierung (Weiß darauf 6,4:1; dunkel #B444AF: Weiß darauf 4,8:1, auf Grund 4,0:1).
    static let accent = dynamic(0xA0219B, 0xB444AF)
    /// Akzentfarbe als Schrift (im Dunkeln heller, damit kleiner Text gut lesbar bleibt).
    static let accentText = dynamic(0xA0219B, 0xE08BDC)
    /// Unsicher gelesen (Bernstein nur als Status-Akzent; immer zusammen mit Punktmuster oder „?“, nie nur Farbe).
    static let unsure = dynamic(0xB26A00, 0xE8AE2E)
    /// Unsicher auf dem Foto: Das Papier bleibt auch im Dunkeln hell.
    static let unsureLight = dynamic(0xB26A00, 0xB26A00)
    /// Unsicher als Schrift (dunkler als die Linie, damit kleiner Text gut lesbar bleibt).
    static let unsureText = dynamic(0x8F5500, 0xE8AE2E)
    /// Löschen und andere Schritte, die sich nicht zurücknehmen lassen.
    static let danger = dynamic(0xB8321A, 0xF0806B)
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

/// Systemschrift (SF Pro) in wenigen Stufen; die einzige Schrift neben der Handschrift (keine Schreibmaschine, keine Kursive).
/// Alles wächst mit Dynamic Type (UIFontMetrics je Textstil) bis zum Doppelten, höchstens 36 pt: Darüber bräche iOS lange Wörter
/// mitten im Wort um.
enum Typo {
    static func largest(_ size: CGFloat) -> CGFloat { max(size, min(2 * size, 36)) }

    private static func system(_ size: CGFloat, _ weight: UIFont.Weight, _ style: UIFont.TextStyle) -> Font {
        Font(UIFontMetrics(forTextStyle: style).scaledFont(for: UIFont.systemFont(ofSize: size, weight: weight), maximumPointSize: largest(size)))
    }

    static func sans(_ size: CGFloat, _ style: UIFont.TextStyle = .body) -> Font { system(size, .regular, style) }
    static func medium(_ size: CGFloat, _ style: UIFont.TextStyle = .body) -> Font { system(size, .medium, style) }
    /// Hervorhebung und Titel: semibold (kein schweres Bold).
    static func bold(_ size: CGFloat, _ style: UIFont.TextStyle = .body) -> Font { system(size, .semibold, style) }

    static var screenTitle: Font { bold(32, .largeTitle) }
    /// Der Satz, an dem es weitergeht.
    static var passage: Font { medium(28, .title1) }
    static var body: Font { sans(17) }
    /// Nebenzeilen: 15 pt (Zielgruppe 45–75).
    static var small: Font { sans(15, .subheadline) }
    /// Zeilennummern und kleinste Angaben.
    static var tiny: Font { sans(13, .footnote).monospacedDigit() }
}

/// Formen und Maße. Streifen gehen über die volle Breite, Text und Knöpfe halten 20 pt Rand.
enum StyleMetrics {
    /// Luft am Ende jeder Liste.
    static let endPadding: CGFloat = 28
    /// Seitenrand aller Bildschirme.
    static let margin: CGFloat = 20
    /// Luft über jeder Zeile der Lesung.
    static let rowTop: CGFloat = 10
    /// Höhe der Hauptknöpfe.
    static let pill: CGFloat = 54
    /// Nur iPhone, nur Hochformat: Die Breite ändert sich nie.
    @MainActor static var screenWidth: CGFloat { UIScreen.main.bounds.width }
    @MainActor static var contentWidth: CGFloat { screenWidth - 2 * margin }
}

extension View {
    /// Hintergrund aller eigenen Bildschirme.
    func deskBackground() -> some View {
        background(Ink.desk.ignoresSafeArea())
    }

    /// Bei sehr großer Schrift läuft der Text über einem festen Knopf weich aus, statt mitten in einer Zeile abgeschnitten zu werden.
    /// `always`: auch in normaler Schrift, dann niedriger.
    func fadesContentAbove(always: Bool = false) -> some View { modifier(FadeAbove(always: always)) }

    /// Gerollter Inhalt verschwindet unter Uhr und Kopfleiste, statt dort durchzuscheinen.
    func keepsClockClear() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Ink.desk, ignoresSafeAreaEdges: .top).allowsHitTesting(false).accessibilityHidden(true)
        }
    }
}

private struct FadeAbove: ViewModifier {
    @Environment(\.dynamicTypeSize) private var typeSize
    let always: Bool
    /// Etwas mehr als eine Textzeile.
    private var height: CGFloat { typeSize.isAccessibilitySize ? 60 : 36 }

    func body(content: Content) -> some View {
        content.overlay(alignment: .top) {
            if always || typeSize.isAccessibilitySize {
                LinearGradient(stops: [.init(color: Ink.desk.opacity(0), location: 0), .init(color: Ink.desk.opacity(0.9), location: 0.5), .init(color: Ink.desk, location: 0.75)],
                               startPoint: .top, endPoint: .bottom)
                    .frame(height: height).offset(y: -height)
                    .allowsHitTesting(false).accessibilityHidden(true)
            }
        }
    }
}

/// Kopf eines Abschnitts in normaler Schreibung, z. B. „Namen & Daten“ (semibold, keine Versalien).
struct RuleLabel: View {
    let text: String
    var body: some View {
        Text(text).font(Typo.bold(17, .headline)).foregroundStyle(Ink.text)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Pillen-Knopf: voll in UV-Orchidee (erste Wahl) oder hellgrau ohne Rahmen (zweite Wahl).
struct BlockButtonStyle: ButtonStyle {
    var filled = false
    func makeBody(configuration: Configuration) -> some View { Pill(configuration: configuration, filled: filled) }

    private struct Pill: View {
        @Environment(\.dynamicTypeSize) private var typeSize
        let configuration: Configuration
        let filled: Bool

        var body: some View {
            configuration.label
                .font(Typo.bold(17, .headline))
                .multilineTextAlignment(.center)
                .foregroundStyle(filled ? Color.white : Ink.text)
                .padding(.horizontal, 20)
                .padding(.vertical, 6)
                .frame(minHeight: typeSize.isAccessibilitySize ? 76 : StyleMetrics.pill)
                .background(filled ? Ink.accent : Ink.hair, in: Capsule())
                .opacity(configuration.isPressed ? 0.7 : 1)
                .contentShape(Capsule())
        }
    }
}

/// Haarlinie.
struct Hairline: View {
    var body: some View { Rectangle().fill(Ink.rule).frame(height: 0.5).accessibilityHidden(true) }
}

/// Runder Knopf im Kopf einer Seite (schließen, zurück, teilen).
struct RoundSymbol: View {
    let symbol: String
    var body: some View {
        Image(systemName: symbol).font(.system(size: 16, weight: .semibold)).foregroundStyle(Ink.text)
            .frame(width: 44, height: 44).background(Ink.hair, in: Circle()).contentShape(Circle())
    }
}

/// Verweis als Text in der Akzentfarbe mit Pfeil: „Weiterlesen ›“.
struct ForwardLabel: View {
    let title: String
    var body: some View {
        HStack(spacing: 6) {
            Text(title).font(Typo.bold(17, .headline)).multilineTextAlignment(.leading)
            Image(systemName: "chevron.right").font(Typo.bold(13, .headline)).accessibilityHidden(true)
        }
        .foregroundStyle(Ink.accentText)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }
}

/// Kreis zum Auswählen: leer mit feiner Linie, gewählt gefüllt mit Haken.
struct ChoiceMark: View {
    let isOn: Bool
    var body: some View {
        ZStack {
            if isOn {
                Circle().fill(Ink.accent)
                Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(.white)
            } else {
                Circle().strokeBorder(Ink.muted, lineWidth: 1)
            }
        }
        .frame(width: 26, height: 26)
        .accessibilityHidden(true)
    }
}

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
