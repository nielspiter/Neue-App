import SwiftUI
import UIKit
import PhotoCore

/// Grundstil nach dem Projektstandard Design des Inhabers (koordination/DESIGN_STANDARD.md, 14.12.2026 23:25):
/// hell und leicht, kühles Hellgrau mit weißen Karten (Radius 20, sehr leichter Schatten), iOS-Systemschrift,
/// ein schwarzer Hauptknopf in Pillenform. Himmelblau gehört fast nur dem Markenzeichen: dem Kringel um den Fleck (`Outline.swift`).
/// Alle Farben, Schriften und kleinen Bausteine stehen hier, damit ein Stilwechsel nur diese Datei
/// (und das Theme in `Recipe.swift`) betrifft.
enum Style {
    // MARK: Farben (hell / dunkel)

    /// Grund der Bildschirme.
    static let paper = dynamic(light: 0xF4F8FC, dark: 0x0B0B0F)
    /// Karten und Flächen auf dem Grund.
    static let card = dynamic(light: 0xFFFFFF, dark: 0x16171C)
    /// Hellgraue Fläche (z. B. „Auch möglich“, Zweitknöpfe).
    static let soft = dynamic(light: 0xEAF0F6, dark: 0x1F2027)
    static let ink = dynamic(light: 0x0F1217, dark: 0xF2F3F5)
    static let mute = dynamic(light: 0x5B6472, dark: 0x9CA3AF)
    /// Himmelblau des Kringels: in hell und dunkel gleich, weil er auf Fotos liegt.
    static let kringel = Color(uiColor: uiColor(0x0EA5E9))
    /// Himmelblau für kleine Schrift (dunkler, damit gut lesbar).
    static let accentText = dynamic(light: 0x0369A1, dark: 0x7DD3FC)
    /// Feine Linie.
    static let line = dynamic(light: 0xE3E9F0, dark: 0x26272E)
    /// Stufenfarben (Ampel, sachlich nötig).
    static let ok = dynamic(light: 0x15803D, dark: 0x4ADE80)
    static let warn = dynamic(light: 0xC2410C, dark: 0xFB923C)
    static let bad = dynamic(light: 0xB91C1C, dark: 0xF87171)

    // MARK: Maße

    static let corner: CGFloat = 20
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

    var body: some View {
        Text(text)
            .font(.system(.largeTitle, weight: .semibold))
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

/// Weiße Karte mit Radius 20 und sehr leichtem Schatten.
struct SoftCard: ViewModifier {
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Style.card, in: RoundedRectangle(cornerRadius: Style.corner, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
}

/// Hellgraue Fläche (ohne Schatten), z. B. „Auch möglich“.
struct SoftArea: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Style.soft, in: RoundedRectangle(cornerRadius: Style.smallCorner + 4, style: .continuous))
    }
}

/// Hauptknopf: Pille in Schwarz (im Dunkelmodus hell), ein klarer Knopf je Bildschirm.
struct ChalkPrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, weight: .semibold))
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .foregroundStyle(isEnabled ? Style.card : Style.mute)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 56)
            .padding(.horizontal, 20)
            .background(isEnabled ? Style.ink : Style.soft, in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(Capsule())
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
            .frame(maxWidth: .infinity, minHeight: 48)
            .padding(.horizontal, 14)
            .background(Style.soft, in: Capsule())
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

    /// Kühler hellgrauer Grund (im Dunkelmodus echtes Dunkel).
    func wandBackground() -> some View {
        background(Style.paper.ignoresSafeArea())
    }

    /// Weiße Karte, Radius 20, sehr leichter Schatten.
    func softCard(padding: CGFloat = 16) -> some View {
        modifier(SoftCard(padding: padding))
    }

    /// Hellgraue Fläche ohne Schatten.
    func softArea() -> some View {
        modifier(SoftArea())
    }
}
