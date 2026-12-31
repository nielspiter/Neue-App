import SwiftUI
import UIKit
import PhotoCore

/// Grundstil nach dem Meisterentwurf „Der Kringel“: weißer Grund, keine Karten und keine Schatten, feine Linien, iOS-Systemschrift,
/// ein schwarzer Hauptknopf in Pillenform. Himmelblau gehört nur dem Kringel um den Fleck (`Outline.swift`).
/// Orange heißt „wächst“ oder „bald handeln“, die rote Fläche nur Warnung und Fachleute.
/// Alle Farben, Schriften und kleinen Bausteine stehen hier, damit ein Stilwechsel nur diese Datei
/// (und das Theme in `Recipe.swift`) betrifft.
enum Style {
    // MARK: Farben (hell / dunkel)

    /// Grund der Bildschirme, zugleich die Schrift auf dem Hauptknopf.
    static let paper = dynamic(light: 0xFFFFFF, dark: 0x0B0B0F)
    /// Blassblaue Fläche: Zweitknöpfe, Eingabefelder, ausgewählte Zusatzangaben.
    static let soft = dynamic(light: 0xEFF4F9, dark: 0x1B1C23)
    static let ink = dynamic(light: 0x0F1217, dark: 0xF2F3F5)
    static let mute = dynamic(light: 0x5B6472, dark: 0xA3AAB6)
    /// Himmelblau des Kringels: in hell und dunkel gleich, weil er auf Fotos liegt.
    static let kringel = Color(uiColor: uiColor(0x0EA5E9))
    /// Der Kringel vom letzten Mal, gestrichelt.
    static let kringelOld = Color(uiColor: uiColor(0x0284C7))
    /// Feine Linie.
    static let line = dynamic(light: 0xE3E9F0, dark: 0x26272E)
    /// Bald handeln, wirkt größer.
    static let warn = dynamic(light: 0xC2410C, dark: 0xFB923C)
    /// Sofort handeln.
    static let bad = dynamic(light: 0xB91C1C, dark: 0xF87171)
    /// Fläche für Warnung und Fachleute.
    static let warnArea = dynamic(light: 0xFDEEEE, dark: 0x331719)

    // MARK: Maße

    static let corner: CGFloat = 16
    static let smallCorner: CGFloat = 12
    static let gutter: CGFloat = 20

    // MARK: Schriften (iOS-Systemschrift, wachsen mit der Textgröße des iPhones)
    // `size` beschreibt die Größe im Entwurf; die Schrift folgt dem Textstil `relativeTo`.

    /// Überschriften (halbfett).
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .system(style, design: .default, weight: .semibold)
    }

    /// Zwischenüberschriften, Knöpfe, Namen von Stellen (halbfett).
    static func heading(_ size: CGFloat = 17, relativeTo style: Font.TextStyle = .headline) -> Font {
        .system(style, design: .default, weight: .semibold)
    }

    /// Fließtext.
    static func text(_ size: CGFloat = 16, relativeTo style: Font.TextStyle = .body, bold: Bool = false) -> Font {
        .system(style, design: .default, weight: bold ? .semibold : .regular)
    }

    /// Kleine Beschriftungen (normal geschrieben, grau, regular).
    static func label(_ size: CGFloat = 13, relativeTo style: Font.TextStyle = .footnote) -> Font {
        .system(style, design: .default, weight: .regular)
    }

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            uiColor(traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    private static func uiColor(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

// MARK: - Stufen

extension Urgency {
    /// Eine kurze Zeile: „Bald handeln · nächste Tage“.
    var line: String { T("urg.\(rawValue).line") }

    /// Befund und Dringlichkeit in einer Aussage: „Verdacht auf Schimmel: bald handeln“.
    func statement(_ kind: FindingKind) -> String { T("urg.\(rawValue).statement", kind.suspectedTitle) }
}

// MARK: - Bausteine

/// Kleine Überschrift: normal geschrieben, grau, regular.
struct SmallHeading: View {
    let text: String
    var tint: Color = Style.mute

    var body: some View {
        Text(text)
            .font(Style.label())
            .foregroundStyle(tint)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Feine Trennlinie in Listen.
struct Hairline: View {
    var body: some View {
        Rectangle().fill(Style.line).frame(height: 1).accessibilityHidden(true)
    }
}

/// Seitentitel: 32 pt, halbfett, wächst mit der Textgröße.
struct PageTitle: View {
    let text: String
    /// Kleiner nur, wo auf dem kleinsten iPhone sonst nichts darunter passt.
    var style: Font.TextStyle = .largeTitle

    var body: some View {
        Text(text)
            .font(.system(style, weight: .semibold))
            // Größer bricht iOS lange Wörter mitten im Wort um.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Zeile zum Antippen, mindestens 52 pt hoch, mit Pfeil: Name links, Wert rechts oder darunter.
struct LinkRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    var value: String = ""
    var last = false

    var body: some View {
        HStack(spacing: 10) {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) { name; detail }
                Spacer(minLength: 0)
            } else {
                name
                Spacer(minLength: 12)
                detail.multilineTextAlignment(.trailing)
            }
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Style.mute)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .overlay(alignment: .bottom) { if !last { Hairline() } }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var name: some View {
        Text(title).font(Style.text(17)).foregroundStyle(Style.ink).fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var detail: some View {
        if !value.isEmpty {
            Text(value).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Blassblaue Fläche ohne Schatten: Eingaben, Antworten, Hinweise.
struct SoftCard: ViewModifier {
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Style.soft, in: RoundedRectangle(cornerRadius: Style.corner, style: .continuous))
    }
}

/// Runder Knopf mit einem Zeichen (Schließen), Fläche 44 mal 44.
struct RoundButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .medium)).foregroundStyle(Style.ink)
                .frame(width: 44, height: 44)
                .background(Style.soft, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Textknopf in Tinte, unterstrichen, damit er ohne Farbe als Knopf erkennbar ist.
struct TextLink: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Style.text(15, relativeTo: .subheadline, bold: true)).foregroundStyle(Style.ink)
            .underline(true, color: Style.mute.opacity(0.5))
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
    }
}

/// Knopfzeile am unteren Rand: deckender Grund und feine Linie, damit nichts darunter hervorschaut.
struct BottomBar<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .padding(.horizontal, Style.gutter)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(Style.paper)
            .overlay(alignment: .top) { Hairline() }
    }
}

/// Verlauf vom Grund der Seite ins Durchsichtige.
struct EdgeFade: View {
    let solidEdge: VerticalEdge

    var body: some View {
        let solid = Style.paper, clear = Style.paper.opacity(0)
        LinearGradient(colors: solidEdge == .top ? [solid, clear] : [clear, solid], startPoint: .top, endPoint: .bottom)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Hauptknopf: Pille in Schwarz (im Dunkelmodus hell), ein klarer Knopf je Bildschirm.
struct ChalkPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, weight: .semibold))
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .foregroundStyle(isEnabled ? Style.paper : Style.mute)
            .multilineTextAlignment(.center)
            // Zwei Zeilen (größte Schrift) brauchen Luft oben und unten; einzeilig bleibt der Knopf 54 pt hoch.
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 54)
            .padding(.horizontal, 20)
            // Einzeilig eine Pille; mehrzeilig schnitten halbrunde Seiten in den Text.
            .background(isEnabled ? Style.ink : Style.soft, in: RoundedRectangle(cornerRadius: 27))
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(RoundedRectangle(cornerRadius: 27))
    }
}

/// Zweiter Knopf: hellgraue Pille, dunkle Schrift, kein Rahmen.
struct ChalkOutlineButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, weight: .semibold))
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .foregroundStyle(isEnabled ? Style.ink : Style.mute)
            .multilineTextAlignment(.center)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 50)
            .padding(.horizontal, 14)
            .background(Style.soft, in: RoundedRectangle(cornerRadius: 25))
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(Capsule())
    }
}

extension ButtonStyle where Self == ChalkPrimaryButtonStyle {
    static var chalkPrimary: ChalkPrimaryButtonStyle { ChalkPrimaryButtonStyle() }
}

extension ButtonStyle where Self == ChalkOutlineButtonStyle {
    static var chalkOutline: ChalkOutlineButtonStyle { ChalkOutlineButtonStyle() }
}

/// Nebeneinander; bei sehr großer Schrift untereinander, damit keine Wörter zerbrechen.
struct AdaptiveRow<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var spacing: CGFloat = 8
    @ViewBuilder let content: () -> Content

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: spacing) { content() }
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: .firstTextBaseline, spacing: spacing) { content() }
        }
    }
}

/// Zeichnet neu, sobald ein neuer Tag beginnt oder die App zurückkommt („heute“, „fällig“, Lüftzeiten).
private struct NewDayRefresh: ViewModifier {
    @Environment(\.scenePhase) private var scenePhase
    let action: () -> Void

    func body(content: Content) -> some View {
        content
            .onChange(of: scenePhase) { _, phase in if phase == .active { action() } }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in action() }
    }
}

extension View {
    /// `action` läuft bei Tageswechsel und Rückkehr in die App.
    func onNewDay(_ action: @escaping () -> Void) -> some View { modifier(NewDayRefresh(action: action)) }

    /// Deckt beim Rollen den Bereich unter Uhr und Akku ab, damit kein Text darunter hindurchläuft.
    func statusBarShield() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Style.paper, ignoresSafeAreaEdges: .top).accessibilityHidden(true)
        }
    }

    /// Weiche Kante unten: Die nächste Zeile läuft über der Leiste aus, statt hart angeschnitten zu sein.
    /// Gehört an die ScrollView selbst; deren Inhalt endet mit mindestens so viel Abstand.
    func softBottomEdge(_ height: CGFloat = 24) -> some View {
        overlay(alignment: .bottom) { EdgeFade(solidEdge: .bottom).frame(height: height) }
    }

    /// Weiche Kante unter der Kopfleiste, an den Inhalt der ScrollView `softScroll()`. Sie erscheint erst beim Rollen.
    func softTopEdge(_ height: CGFloat = 24) -> some View {
        overlay(alignment: .top) {
            EdgeFade(solidEdge: .top)
                .frame(height: height)
                .visualEffect { content, geometry in
                    let hidden = max(0, -geometry.frame(in: .named("softScroll")).minY)
                    return content
                        .offset(y: hidden)
                        .opacity(Double(min(1, hidden / 24)))
                }
        }
    }

    func softScroll() -> some View { coordinateSpace(name: "softScroll") }

    /// Weißer Grund (im Dunkelmodus echtes Dunkel).
    func wandBackground() -> some View {
        background(Style.paper.ignoresSafeArea())
    }

    /// Blassblaue Fläche ohne Schatten.
    func softCard(padding: CGFloat = 16) -> some View {
        modifier(SoftCard(padding: padding))
    }
}

/// Knopf, der mitrollt: Solange er nicht ganz über der festen Leiste steht, bleibt er unsichtbar, statt halb verdeckt hervorzuschauen.
/// `limit` = Unterkante des freien Bereichs auf dem Bildschirm, 0 = noch nicht gemessen. Ändert nur die Deckkraft, nie die Lage.
struct WholeAbove: ViewModifier {
    let limit: CGFloat

    nonisolated static func opacity(bottom: CGFloat, limit: CGFloat) -> Double {
        // Knapp über 0,01: darunter überspringt VoiceOver den Knopf.
        limit > 0 && bottom > limit + 1 ? 0.011 : 1
    }

    func body(content: Content) -> some View {
        let limit = self.limit
        content.visualEffect { view, area in
            view.opacity(WholeAbove.opacity(bottom: area.frame(in: .global).maxY, limit: limit))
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
