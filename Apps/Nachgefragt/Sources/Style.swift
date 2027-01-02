import SwiftUI
import UIKit
import PhotoCore

/// Alle Farben, Schriften, Linien und Maße von Klarilo an einer Stelle.
/// Gestaltung „Die Schnur“ (Meisterentwurf 25.12.2026): weißer Grund, hellgraue Flächen, Systemschrift, Smaragd als einzige
/// Akzentfarbe. Markenzeichen ist die Schnur (`Views/Cord.swift`): verschlungen = Frage, gerade = Antwort, Haken = Betrug.
/// Rot heißt nur Gefahr. Große Schrift für Menschen ab 60 bleibt (Text auf Grund mindestens 7:1).
enum Look {
    // MARK: Farben (jeweils hell / dunkel)

    /// Seitengrund (dunkel: echtes Dunkel).
    static let paper = dynamic(light: 0xFFFFFF, dark: 0x0B0B0F)
    /// Karten, Eingabefelder, ruhige Knöpfe.
    static let card = dynamic(light: 0xF3F5F7, dark: 0x1B1C22)
    /// Haupttext.
    static let ink = dynamic(light: 0x111317, dark: 0xF4F4F6)
    /// Nebentext, gut lesbar.
    static let mute = dynamic(light: 0x4E5462, dark: 0xB9BDC7)
    /// Feine Linien und Rahmen.
    static let rule = dynamic(light: 0xE3E6EB, dark: 0x2A2C33)
    /// Akzent (Smaragd): Sprech-Knopf, Hauptknöpfe, Auswahl. Hell und tief für den Verlauf der Perlen.
    static let accent = dynamic(light: 0x0E7C53, dark: 0x5CCB98)
    static let accentLight = dynamic(light: 0x1C8C62, dark: 0x74D6A9)
    static let accentDeep = dynamic(light: 0x0B6A47, dark: 0x46B684)
    /// Akzent als Schriftfarbe auf dem Grund.
    static let accentText = dynamic(light: 0x0A6343, dark: 0x7ADBAE)
    /// Schrift auf dem Akzent.
    static let onAccent = dynamic(light: 0xFFFFFF, dark: 0x04170F)
    /// Helle Tönung: was gerade vorgelesen wird, Hinweis-Flächen.
    static let highlight = dynamic(light: 0xDDF1E7, dark: 0x123326)
    /// Urteil „Vorsicht“, Notfall. Sonst nirgends.
    static let caution = dynamic(light: 0xC5233B, dark: 0xFF7A8A)
    /// Zeile „Schon geklickt oder bezahlt?“ (Fläche und Schrift).
    static let alarmFill = dynamic(light: 0xFCEBEE, dark: 0x3A1219)
    static let alarmInk = dynamic(light: 0xA8182F, dark: 0xFFA3AE)
    /// Urteil „Unklar“.
    static let unclear = dynamic(light: 0x8A5000, dark: 0xF5B94A)
    /// Urteil „Kein klares Zeichen gefunden“: neutral, nie Grün, denn es ist keine Entwarnung.
    static let harmless = dynamic(light: 0x4E5462, dark: 0xB9BDC7)
    /// Roter Notfall-Knopf (Fläche) und seine Schrift.
    static let emergencyFill = dynamic(light: 0xC5233B, dark: 0xC5233B)
    static let onEmergency = Color.white

    // MARK: Linien, Ecken, Maße

    /// Stärke feiner Linien und Rahmen.
    static let border: CGFloat = 1
    /// Dünne Trennlinie zwischen Listenzeilen.
    static let hairline: CGFloat = 1
    /// Ecken der Karten und Kästen.
    static let radius: CGFloat = 20
    /// Ecken kleiner Elemente (Nummern, Vorschaubilder).
    static let smallRadius: CGFloat = 12
    /// Seitenrand links und rechts.
    static let gutter: CGFloat = 20
    /// Abstand zwischen Blöcken.
    static let gap: CGFloat = 16
    /// Kleiner Abstand innerhalb eines Blocks.
    static let tight: CGFloat = 8
    /// Mindesthöhe jedes Knopfs.
    static let buttonHeight: CGFloat = 60
    /// Höhe des Hauptknopfs einer Seite.
    static let mainButtonHeight: CGFloat = 64
    /// Durchmesser des runden Sprech-Knopfs (die größte Perle).
    static let speakSide: CGFloat = 164

    // MARK: Schriften (iOS-Systemschrift SF Pro)

    // Textstufen des Systems: wachsen mit der Schriftgröße des iPhones und mit der Einstellung im Profil. Ab Werk stellt die App
    // „Groß“ ein (xxxLarge), dann gelten die Größen in Klammern.

    /// Überschrift einer Seite (40).
    static var screenTitle: Font { .system(.largeTitle, design: .default, weight: .semibold) }
    /// Überschrift einer Antwort, lange Überschriften (34).
    static var noteTitle: Font { .system(.title, design: .default, weight: .semibold) }
    /// Zwischenüberschrift (26).
    static var sectionTitle: Font { .system(.title3, design: .default, weight: .semibold) }
    /// Antworttext und Fließtext (23).
    static var lead: Font { .system(.body) }
    static var body: Font { .system(.body) }
    static var bodyStrong: Font { .system(.body, design: .default, weight: .semibold) }
    static var rowTitle: Font { .system(.body, design: .default, weight: .semibold) }
    static var button: Font { .system(.body, design: .default, weight: .semibold) }
    /// Ruhige Knöpfe, Notfallzeile (22).
    static var quietButton: Font { .system(.callout, design: .default, weight: .semibold) }
    /// Kurzer Verweis im Text (21).
    static var linkFont: Font { .system(.subheadline, design: .default, weight: .semibold) }
    /// Leise Zeile unter den Knöpfen: „In Not? 112 anrufen“ in der neuen Gestaltung (19).
    static var quietLink: Font { .system(.footnote, design: .default, weight: .medium) }
    static var capsLabel: Font { .system(.subheadline, design: .default, weight: .semibold) }
    /// Kopfknöpfe „Profil“ und „Zurück“ (19).
    static var pill: Font { .system(.footnote, design: .default, weight: .semibold) }

    // MARK: Aussehen der Kern-Bausteine (Profil, Bezahlseite, Fragebogen)

    static let theme: Theme = {
        var theme = baseTheme
        // Fragebogen und Bezahlseite auf demselben Grund wie die App.
        theme.page = paper
        return theme
    }()

    private static let baseTheme: Theme = Theme.premium(
        accent: accent,
        onAccent: onAccent,
        scanSymbol: "camera",
        layout: LayoutVariants(
            shell: .classic,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .calm,
            discovery: .calm,
            captureFrame: .none,
            roadmap: .stepper,
            consent: .rows,
            privacyLine: .belowTitle,
            profile: .list
        )
    )

    // MARK: Hilfen

    static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { traits in
            uiColor(traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    private static func uiColor(_ hex: UInt32) -> UIColor {
        UIColor(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

/// Kleingedrucktes: wächst mit, ist aber nie kleiner als 18 pt, auch wenn das iPhone klein eingestellt ist.
private struct SmallText: ViewModifier {
    @ScaledMetric(relativeTo: .caption) private var size: CGFloat = 12

    func body(content: Content) -> some View {
        content.font(.system(size: max(18, size)))
    }
}

/// Großer Knopf mit Wort in Pillenform: Smaragd (Hauptsache), hellgrau (Nebensache) oder rot (Notruf). Ohne Rahmen, ohne Schatten.
struct WordButtonStyle: ButtonStyle {
    enum Kind { case filled, outlined, danger }
    var kind: Kind = .filled
    /// Eigene Mindesthöhe, wo jeder Punkt zählt (iPhone SE).
    var minHeight: CGFloat?

    init(kind: Kind = .filled, minHeight: CGFloat? = nil) {
        self.kind = kind
        self.minHeight = minHeight
    }

    func makeBody(configuration: Configuration) -> some View {
        WordButtonBody(kind: kind, minHeight: minHeight, configuration: configuration)
    }
}

struct WordButtonBody: View {
    let kind: WordButtonStyle.Kind
    let minHeight: CGFloat?
    let configuration: ButtonStyleConfiguration
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize

    init(kind: WordButtonStyle.Kind, minHeight: CGFloat? = nil, configuration: ButtonStyleConfiguration) {
        self.kind = kind
        self.minHeight = minHeight
        self.configuration = configuration
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: 32, style: .continuous) }

    var body: some View {
        configuration.label
            .font(kind == .outlined ? Look.quietButton : Look.button)
            // Höchstens so groß wie „am größten“ im Profil: Bei noch größerer Schrift brächen lange Wörter mitten durch.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .multilineTextAlignment(.center)
            .foregroundStyle(foreground)
            // Zweizeilige Knöpfe wachsen, statt oben und unten am Rand zu kleben.
            .padding(.vertical, typeSize.isAccessibilitySize ? 14 : 12)
            .frame(maxWidth: .infinity, minHeight: minHeight ?? (kind == .outlined ? Look.buttonHeight : Look.mainButtonHeight))
            .padding(.horizontal, 14)
            .background(background, in: shape)
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(shape)
    }

    // Gesperrt: ruhige Fläche und Nebentext-Farbe, damit das Wort lesbar bleibt (nicht nur durchscheinend).
    private var foreground: Color {
        guard isEnabled else { return Look.mute }
        switch kind {
        case .filled: return Look.onAccent
        case .outlined: return Look.ink
        case .danger: return Look.onEmergency
        }
    }

    private var background: Color {
        guard isEnabled else { return Look.card }
        switch kind {
        case .filled: return Look.accent
        case .outlined: return Look.card
        case .danger: return Look.emergencyFill
        }
    }
}

extension ButtonStyle where Self == WordButtonStyle {
    static var word: WordButtonStyle { WordButtonStyle(kind: .filled) }
    static var wordOutlined: WordButtonStyle { WordButtonStyle(kind: .outlined) }
}

/// Abgesetzte Fläche: Radius 20, feine Linie, kein Schatten.
struct BoxedModifier: ViewModifier {
    var color: Color = Look.rule
    var fill: Color = Look.card

    func body(content: Content) -> some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: RoundedRectangle(cornerRadius: Look.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Look.radius, style: .continuous).strokeBorder(color, lineWidth: Look.border))
    }
}

/// Runde Ecken + feine Linie für Flächen, die ihren Hintergrund schon gesetzt haben.
struct CardFrameModifier: ViewModifier {
    var radius: CGFloat = Look.radius
    var color: Color = Look.rule

    func body(content: Content) -> some View {
        content
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(color, lineWidth: Look.border))
    }
}

extension View {
    /// Kleingedrucktes, nie unter 18 pt.
    func smallText() -> some View { modifier(SmallText()) }

    func boxed(color: Color = Look.rule, fill: Color = Look.card) -> some View {
        modifier(BoxedModifier(color: color, fill: fill))
    }

    func cardFrame(radius: CGFloat = Look.radius, color: Color = Look.rule) -> some View {
        modifier(CardFrameModifier(radius: radius, color: color))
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
