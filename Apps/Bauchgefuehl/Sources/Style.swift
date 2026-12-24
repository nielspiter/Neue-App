import SwiftUI
import PhotoCore

/// Grundstil „Trinota leicht“ (koordination/DESIGN_STANDARD.md): Weiß/kühles Hellgrau, SF Pro, eine Akzentfarbe „Malve“.
/// Alle Farben, Schriften und Formen der App-eigenen Bildschirme kommen nur von hier.
enum Pass {
    static let ink = Color.dynamic(light: 0x111827, dark: 0xF3F4F6)
    static let mute = Color.dynamic(light: 0x5F6673, dark: 0x9CA3AF)
    static let rule = Color.dynamic(light: 0xE6E8EC, dark: 0x2A2B31)
    /// Akzentfarbe Malve für Schrift, Symbole und Linien (auf Weiß ca. 5,6:1).
    static let stamp = Color.dynamic(light: 0xB23A7A, dark: 0xE37DB0)
    /// Akzentfarbe als Fläche unter weißer Schrift, hell und dunkel gleich.
    static let fill = Color.dynamic(light: 0xB23A7A, dark: 0xB23A7A)
    /// Fläche der Frucht-Zeichnung.
    static let fruit = Color.dynamic(light: 0xF9E3EE, dark: 0x3A1F2E)
    /// Helle Tönung für Hinweise.
    static let tint = Color.dynamic(light: 0xF9EEF4, dark: 0x2B1A24)
    static let paper = Color.dynamic(light: 0xFFFFFF, dark: 0x16171C)
    static let background = Color.dynamic(light: 0xF6F8FB, dark: 0x0B0B0F)

    // MARK: Schriften: SF Pro, Titel halbfett, große Zahlen leicht; wachsen mit der Systemschrift
    static func head(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        // Große Titel wachsen höchstens bis 40, sonst bricht „Schwangerschaft“ in der größten Schrift mitten im Wort um.
        .system(size: size >= 24 ? min(scaled(size, style), max(size, 40)) : scaled(size, style), weight: .semibold)
    }
    static func number(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .system(size: min(scaled(size, style), max(size, 96)), weight: .light)
    }
    static func body(_ size: CGFloat = 16, bold: Bool = false, relativeTo style: Font.TextStyle = .body) -> Font {
        .system(size: scaled(size, style), weight: bold ? .semibold : .regular)
    }
    static var caption: Font { .system(size: scaled(13, .footnote), weight: .regular) }

    private static func scaled(_ size: CGFloat, _ style: Font.TextStyle) -> CGFloat {
        UIFontMetrics(forTextStyle: style.uiStyle).scaledValue(for: size)
    }

    static let corner: CGFloat = 20
}

extension Font.TextStyle {
    var uiStyle: UIFont.TextStyle {
        switch self {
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
}

extension Color {
    static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { trait in
            let hex = trait.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}

/// Kleine graue Beschriftung über einem Inhalt.
struct PassCaption: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(Pass.caption)
            .foregroundStyle(Pass.mute)
    }
}

/// Haarlinie.
struct PassRule: View {
    var body: some View {
        Rectangle().fill(Pass.rule).frame(height: 1)
    }
}

/// Der eine gefüllte Knopf je Seite.
struct PassButtonStyle: ButtonStyle {
    var height: CGFloat = 56
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Pass.head(17, relativeTo: .headline))
            .multilineTextAlignment(.center)
            // Gesperrt: graue Fläche mit gut lesbarer Schrift statt blassem Weiß auf Rosa.
            .foregroundStyle(isEnabled ? Color.white : Pass.mute)
            .padding(.horizontal, 18).padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(isEnabled ? Pass.fill.opacity(configuration.isPressed ? 0.85 : 1) : Pass.rule, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .contentShape(Rectangle())
    }
}

/// Verweis als Text in der Akzentfarbe, mindestens 44 pt hoch.
struct PassLinkStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Pass.body(16, bold: true))
            .foregroundStyle(Pass.stamp.opacity(configuration.isPressed ? 0.6 : 1))
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}

/// Zeile einer Liste, 60 pt: Symbol, Titel, Stand rechts, Pfeil.
struct PassRow: View {
    let symbol: String
    let title: String
    var value: String = ""
    var locked = false

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .regular))
                .foregroundStyle(Pass.stamp)
                .frame(width: 28)
                .accessibilityHidden(true)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    name.lineLimit(1)
                    Spacer(minLength: 8)
                    status.lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 2) { name; status }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Image(systemName: locked ? "lock" : "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Pass.mute)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 8)
        .frame(minHeight: 60)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var name: some View { Text(title).font(Pass.body(17)).foregroundStyle(Pass.ink) }
    private var status: some View { Text(value).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute).monospacedDigit() }
}

/// Weiße Gruppe mit Haarlinien zwischen den Zeilen (statt Karte an Karte).
struct PassGroup<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Pass.paper, in: RoundedRectangle(cornerRadius: Pass.corner, style: .continuous))
    }
}

extension View {
    /// Einheitlicher Grund für alle Listen und Seiten der App, auch hinter der Titelleiste.
    func passBackground() -> some View {
        scrollContentBackground(.hidden)
            .background(Pass.background.ignoresSafeArea())
            .toolbarBackground(Pass.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }

    /// Für Seiten ohne Titelleiste: Beim Rollen läuft nichts unter Uhr und Akku durch.
    func coversStatusBar() -> some View {
        overlay(alignment: .top) { Color.clear.frame(height: 1).background(Pass.background, ignoresSafeAreaEdges: .top) }
    }
}
