import SwiftUI
import UIKit
import PhotoCore

/// Grundstil von Valtago: Die Karte liegt frei auf Weiß und ist das einzig Bunte. Systemschrift, große Zahlen sehr leicht,
/// fast schwarze Knöpfe, ein Blau nur für Randmaß, Auswahl, Links und die Verlaufslinie. Keine Kästen, keine Farbverläufe auf Flächen.
/// Alle Farben, Schriften und Maße stehen nur hier und in `AppRecipe.theme`.
enum KWStyle {
    // MARK: Farben (hell / dunkel)

    /// Bildschirmgrund.
    static let bg = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Zeile auf Fläche, Umschalter, leere Tasche, zweiter Knopf.
    static let soft = dynamic(0xF5F6F9, 0x17181D)
    /// Gewählter Teil eines Umschalters.
    static let lift = dynamic(0xFFFFFF, 0x2B2D36)
    /// Schrift und Hauptknöpfe.
    static let fg = dynamic(0x111317, 0xF3F4F7)
    /// Schrift auf `fg`.
    static let onFg = dynamic(0xFFFFFF, 0x111317)
    /// Nebentext: Quelle, Abrufzeit, Kleinschrift.
    static let mute = dynamic(0x5F6673, 0xA0A6B2)
    /// Trennlinien.
    static let line = dynamic(0xE9EAEE, 0x26282F)
    /// Akzent: Randmaß, Auswahl, Links, Verlaufslinie.
    static let ac = dynamic(0x4F5BFF, 0x8F98FF)
    /// Helle Tönung des Akzents (gewählte Zeilen).
    static let acTint = dynamic(0xEEF0FF, 0x1D2040)
    /// Schrift auf `ac`.
    static let onAc = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Getönter Kartenrand beim Messen, auf jedem Foto gleich.
    static let margin = Color(uiColor: uiColor(0x7C86FF)).opacity(0.62)
    /// Zuwachs (nur die Zahl); Verluste bleiben grau.
    static let gain = dynamic(0x0B7A3B, 0x45CF86)
    /// Löschen.
    static let red = dynamic(0xC8303A, 0xFF7A80)
    /// Gesperrter Knopf: deutlich blasser, die Schrift bleibt lesbar.
    static let off = dynamic(0xE3E5EB, 0x2B2D36)
    static let onOff = dynamic(0x4A5160, 0xB4BAC4)
    /// Rand eines leeren Auswahlkreises.
    static let ring = dynamic(0x8A909C, 0x7A808C)
    /// Weicher Schatten unter der Hauptkarte.
    static let shade = dynamic(0x111328, 0x000000)

    // MARK: Maße

    static let side: CGFloat = 20
    static let radius: CGFloat = 20
    static let hairline: CGFloat = 1

    // MARK: Schriften (Systemschrift SF Pro)

    /// Titel: halbfett.
    static func head(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        .system(size: scaled(size, style), weight: .semibold)
    }

    /// Große, sehr leichte Zahl. Sie ist schon groß und wächst darum nur um höchstens 27 % (52 → 66).
    static func number(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        Font.system(size: min(scaled(size, style), size * 1.27), weight: .light).monospacedDigit()
    }

    /// Messwerte und Noten.
    static func figure(_ size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        Font.system(size: scaled(size, style), weight: .regular).monospacedDigit()
    }

    /// Preise in Listen und Zeilen.
    static func price(_ size: CGFloat, relativeTo style: Font.TextStyle = .subheadline) -> Font {
        Font.system(size: scaled(size, style), weight: .medium).monospacedDigit()
    }

    static func body(_ size: CGFloat, weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        .system(size: scaled(size, style), weight: weight)
    }

    /// Größte Schrift der App. Darüber brächen Wörter wie „Zentrierung“ mitten im Wort.
    static let largestText: DynamicTypeSize = .accessibility3
    private static let largestTraits = UITraitCollection(preferredContentSizeCategory: .accessibilityExtraLarge)

    /// Wächst mit der eingestellten Schriftgröße (wie `relativeTo` bei eigenen Schriften), höchstens bis `largestText`.
    static func scaled(_ size: CGFloat, _ style: Font.TextStyle) -> CGFloat {
        let metrics = UIFontMetrics(forTextStyle: uiTextStyle(style))
        return min(metrics.scaledValue(for: size), metrics.scaledValue(for: size, compatibleWith: largestTraits))
    }

    static func uiTextStyle(_ style: Font.TextStyle) -> UIFont.TextStyle {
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

    // MARK: Hilfen

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            uiColor(traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    static func uiColor(_ hex: UInt32) -> UIColor {
        UIColor(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }

    /// Sprach-Kürzel für das Etikett („Deutsch“ → „DE“). Leer, wenn keine Sprache bekannt ist.
    static func languageCode(_ language: String) -> String {
        let text = language.trimmingCharacters(in: .whitespaces).lowercased()
        guard !text.isEmpty else { return "" }
        let table: [(String, String)] = [
            ("deutsch", "DE"), ("german", "DE"), ("allemand", "DE"), ("alemán", "DE"), ("tedesco", "DE"), ("niemiecki", "DE"),
            ("englisch", "EN"), ("english", "EN"), ("anglais", "EN"), ("inglés", "EN"), ("inglese", "EN"), ("inglês", "EN"), ("angielski", "EN"),
            ("franz", "FR"), ("french", "FR"), ("fran", "FR"),
            ("japan", "JP"), ("japon", "JP"), ("giappon", "JP"), ("japo", "JP"),
            ("ital", "IT"), ("spani", "ES"), ("spanish", "ES"), ("espa", "ES"), ("portu", "PT"),
            ("nieder", "NL"), ("dutch", "NL"), ("neerl", "NL"), ("pol", "PL"),
            ("korea", "KO"), ("corea", "KO"), ("chin", "ZH"), ("cinese", "ZH")
        ]
        if let hit = table.first(where: { text.hasPrefix($0.0) || text.contains($0.0) }) { return hit.1 }
        if text.count == 2 { return text.uppercased() }
        return String(text.prefix(2)).uppercased()
    }
}

// MARK: - Grund, Etikett, Abschnittstitel

extension View {
    /// Bildschirmgrund.
    func kwScreen() -> some View {
        background(KWStyle.bg.ignoresSafeArea())
            .toolbarBackground(KWStyle.bg, for: .navigationBar)
    }

    /// Für Bildschirme ohne Titelleiste: Beim Rollen verschwindet der Inhalt unter der Uhr, statt sich mit ihr zu mischen.
    func kwClockStrip() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(KWStyle.bg, ignoresSafeAreaEdges: .top)
        }
    }

    /// Ruhige Fläche für Texte zum Kopieren.
    func kwSurface(_ radius: CGFloat = 18) -> some View {
        background(KWStyle.soft, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
    }

    /// Weicher Schatten der Hauptkarte.
    func kwShade(_ strength: Double = 1) -> some View {
        shadow(color: KWStyle.shade.opacity(0.3 * strength), radius: 20 * strength, y: 16 * strength)
    }

    /// Fester Knopf am unteren Rand: Grund deckend, darüber läuft der Inhalt weich aus. Bei großer Schrift rollt der Knopf
    /// stattdessen mit (`KWPage`).
    func kwBottomBar() -> some View {
        padding(.horizontal, KWStyle.side)
            .padding(.top, 12)
            .padding(.bottom, 4)
            .frame(maxWidth: .infinity)
            .background(KWStyle.bg.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) {
                LinearGradient(colors: [KWStyle.bg.opacity(0), KWStyle.bg], startPoint: .top, endPoint: .bottom)
                    .frame(height: 28)
                    .offset(y: -28)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
    }
}

/// Rollende Seite mit einem festen Knopf unten. Bei großer Schrift steht der Knopf am Ende des Inhalts und rollt mit,
/// damit er nicht den halben Bildschirm verdeckt.
struct KWPage<Content: View, Dock: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var top: CGFloat = 8
    @ViewBuilder var content: Content
    @ViewBuilder var dock: Dock

    var body: some View {
        let rolls = typeSize.isAccessibilitySize
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                content
                if rolls { dock.padding(.top, 28) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, KWStyle.side)
            .padding(.top, top)
            .padding(.bottom, 32)
        }
        .defaultScrollAnchor(ScreenshotSupport.showsEnd ? .bottom : nil)
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !rolls { dock.kwBottomBar() }
        }
        .kwScreen()
    }
}

/// Abschnittstitel, rechts auf Wunsch ein Betrag.
struct KWSectionTitle: View {
    let text: String
    var trailing: String?

    init(_ text: String, trailing: String? = nil) {
        self.text = text
        self.trailing = trailing
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                title.fixedSize()
                Spacer(minLength: 12)
                amount.fixedSize()
            }
            VStack(alignment: .leading, spacing: 2) {
                title.fixedSize(horizontal: false, vertical: true)
                amount
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var title: some View {
        Text(text).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline)).foregroundStyle(KWStyle.fg)
    }

    @ViewBuilder
    private var amount: some View {
        if let trailing {
            Text(trailing).font(KWStyle.price(17, relativeTo: .headline)).foregroundStyle(KWStyle.fg)
        }
    }
}

/// Feine Trennlinie.
struct KWHairline: View {
    var body: some View {
        Rectangle()
            .fill(KWStyle.line)
            .frame(height: KWStyle.hairline)
            .accessibilityHidden(true)
    }
}

/// Runder Knopf ohne Fläche für Zurück, Schließen und Ähnliches, 44 groß.
struct KWIconButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(KWStyle.fg)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Umschalter mit zwei bis drei Wörtern: Pille 36 hoch, Tippfläche 44.
struct KWSwitch<Value: Hashable>: View {
    let label: String
    let options: [(value: Value, title: String)]
    @Binding var selection: Value

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.value) { option in
                let isOn = option.value == selection
                Button {
                    guard !isOn else { return }
                    Haptics.tick()
                    selection = option.value
                } label: {
                    Text(option.title)
                        .font(KWStyle.body(15, weight: isOn ? .semibold : .medium, relativeTo: .subheadline))
                        .foregroundStyle(isOn ? KWStyle.fg : KWStyle.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .padding(.horizontal, 6)
                        .frame(maxWidth: .infinity, minHeight: 30)
                        .background {
                            if isOn { Capsule().fill(KWStyle.lift).shadow(color: KWStyle.shade.opacity(0.14), radius: 2, y: 1) }
                        }
                        .padding(.vertical, 7)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .padding(.horizontal, 3)
        .background { Capsule().fill(KWStyle.soft).padding(.vertical, 4) }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label)
    }
}

// MARK: - Knöpfe

/// Hauptknopf: fast schwarze Pille, 54 hoch.
struct KWFilledButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
            .foregroundStyle(isEnabled ? KWStyle.onFg : KWStyle.onOff)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(isEnabled ? KWStyle.fg : KWStyle.off, in: RoundedRectangle(cornerRadius: 27, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Zweiter Knopf: ruhige Fläche ohne Kontur.
struct KWSoftButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
            .foregroundStyle(isEnabled ? KWStyle.fg : KWStyle.onOff)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(KWStyle.soft, in: RoundedRectangle(cornerRadius: 27, style: .continuous))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Textlink im Akzent, 44 hoch.
struct KWLinkButtonStyle: ButtonStyle {
    var size: CGFloat = 15
    var isCentered = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(KWStyle.body(size, weight: .semibold, relativeTo: .subheadline))
            .foregroundStyle(KWStyle.ac)
            .multilineTextAlignment(isCentered ? .center : .leading)
            .frame(maxWidth: isCentered ? .infinity : nil, minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

extension ButtonStyle where Self == KWFilledButtonStyle {
    static var kwFilled: KWFilledButtonStyle { KWFilledButtonStyle() }
}

extension ButtonStyle where Self == KWSoftButtonStyle {
    static var kwSoft: KWSoftButtonStyle { KWSoftButtonStyle() }
}

extension ButtonStyle where Self == KWLinkButtonStyle {
    static var kwLink: KWLinkButtonStyle { KWLinkButtonStyle() }
    static var kwCenteredLink: KWLinkButtonStyle { KWLinkButtonStyle(isCentered: true) }
}

/// Zwei gleich breite Knöpfe nebeneinander; bei großer Schrift untereinander.
struct KWButtonPair<First: View, Second: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @ViewBuilder var first: First
    @ViewBuilder var second: Second

    var body: some View {
        let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        layout {
            first
            second
        }
    }
}
