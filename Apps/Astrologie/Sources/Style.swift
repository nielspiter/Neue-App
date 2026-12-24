import SwiftUI
import PhotoCore

/// Grundstil nach Projektstandard Design (koordination/DESIGN_STANDARD.md) und Design-Blindprüfung vom 22.12.2026 (D1–D6):
/// kühles, sehr helles Grau #F5F7FB, feine Linien, iOS-Systemschrift, EINE Akzentfarbe Mitternachtsblau #1B2350, Orange #F47B2B
/// nur für Sonne, Mond und Aszendent. Alle Stil-Werte stehen hier zentral.
enum Ink {
    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
        })
    }

    /// Hintergrund aller Bildschirme.
    static let sheet = dynamic(0xF5F7FB, 0x0B0B0F)
    /// Fläche darauf.
    static let card = dynamic(0xFFFFFF, 0x16171C)
    static let ink = dynamic(0x111318, 0xF2F3F5)
    static let mute = dynamic(0x5B6275, 0x9CA3AF)
    static let line = dynamic(0xD9DEE8, 0x2A2C33)
    /// Akzent des gewählten Grundstils (im Dunkelmodus aufgehellt). Name bleibt „midnight“; die Farbe kommt aus `Stil.current`.
    static var midnight: Color { dynamic(Stil.current.accent.light, Stil.current.accent.dark) }
    /// Schrift auf der Akzentfarbe: hell weiß, im Dunkelmodus dunkel (dort ist der Akzent hell).
    static let onMidnight = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Helle Tönung des Akzents.
    static var mist: Color { dynamic(Stil.current.tint.light, Stil.current.tint.dark) }
    /// Zweitfarbe: Sonne und die drei Hauptpunkte im Rad.
    static var sun: Color { Color(hex: Stil.current.dot) }
    /// Fordernde Aspekte: ruhiges Grau-Blau statt Alarmrot (kein Angst-Ton, SOLL X2).
    static let tense = dynamic(0x8A93B5, 0x7A84A8)
    /// Gesperrter Knopf: gut lesbar, aber deutlich nicht aktiv (D6).
    static let disabledFill = dynamic(0xE3E6EE, 0x24262E)
    static let disabledText = dynamic(0x5B6275, 0xA6ACBA)
    /// Mondscheibe: beleuchtete Seite, Schatten, Rand.
    static let moonLight = dynamic(0xFFFFFF, 0xF2F3F5)
    static var moonShade: Color { dynamic(Stil.current.accent.light, 0x2B3358) }
    static var moonEdge: Color { dynamic(Stil.current.accent.light, 0x8E9BD6) }
    static let radius: CGFloat = 20
}

/// Grundstile (entwuerfe/bilder/stile.jpg, Blindprüfung entwuerfe/abstimmung.md). Platz 1 „Mitternacht“ ist Standard; die zwei nächstbesten
/// liegen fertig bereit und lassen sich mit dem Startargument bzw. der Einstellung `stil.variante` (daemmerung | sternkarte) einschalten.
struct Stil {
    let id: String
    let accent: (light: UInt32, dark: UInt32)
    let tint: (light: UInt32, dark: UInt32)
    let dot: UInt32

    static let mitternacht = Stil(id: "mitternacht", accent: (0x1B2350, 0x9DAEFF), tint: (0xEAEDF6, 0x1C2140), dot: 0xF47B2B)
    static let daemmerung = Stil(id: "daemmerung", accent: (0xB23A86, 0xF08CC8), tint: (0xF8EAF3, 0x2E1626), dot: 0x4C5BD4)
    static let sternkarte = Stil(id: "sternkarte", accent: (0x2747D9, 0x8FA6FF), tint: (0xEAEFFF, 0x18213F), dot: 0xF5B400)

    static var current: Stil {
        switch UserDefaults.standard.string(forKey: "stil.variante") {
        case "daemmerung": return .daemmerung
        case "sternkarte": return .sternkarte
        default: return .mitternacht
        }
    }
}

/// Schriften wachsen mit der Schriftgröße des iPhones mit (gerechnet beim Zeichnen; `RootView` zeichnet nach einer Änderung neu).
enum InkFont {
    static func scaled(_ size: CGFloat) -> CGFloat {
        let style: UIFont.TextStyle = size >= 24 ? .title1 : (size >= 18 ? .title3 : (size >= 15 ? .body : .footnote))
        return min(UIFontMetrics(forTextStyle: style).scaledValue(for: size), size * limit(size))
    }
    /// Lesetext wächst bis zum Doppelten. Titel sind schon groß und wachsen weniger, sonst bricht iOS lange Wörter mitten im Wort um.
    static func limit(_ size: CGFloat) -> CGFloat { size >= 24 ? 1.45 : (size >= 18 ? 1.7 : 2) }
    /// Dieselbe Grenze für Listen und Formulare in Systemschrift (17 pt werden höchstens 33 pt).
    static let largest = DynamicTypeSize.accessibility2
    static func title(_ size: CGFloat = 22) -> Font { .system(size: scaled(size), weight: .semibold) }
    /// Tagessatz: groß, regular, nicht fett.
    static func lead(_ size: CGFloat = 28) -> Font { .system(size: scaled(size), weight: .regular) }
    static func text(_ size: CGFloat = 16, weight: Font.Weight = .regular) -> Font { .system(size: scaled(size), weight: weight) }
    static func small(_ size: CGFloat = 13) -> Font { .system(size: scaled(size), weight: .regular) }
    static func mono(_ size: CGFloat = 13) -> Font { .system(size: scaled(size), weight: .regular).monospacedDigit() }
}

/// Feine Karte: weiße Fläche auf hellgrauem Grund, keine Schatten.
struct InkCard<Content: View>: View {
    var padding: CGFloat = 18
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Ink.card, in: RoundedRectangle(cornerRadius: Ink.radius, style: .continuous))
    }
}

/// Seitentitel: 16 pt unter der Statusleiste, auf jedem Bildschirm gleich (D6).
struct PageTitle<Trailing: View>: View {
    let text: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(text)
                .font(InkFont.title(28))
                .foregroundStyle(Ink.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            trailing
        }
        .padding(.top, 16)
    }
}

extension PageTitle where Trailing == EmptyView {
    init(text: String) { self.init(text: text) { EmptyView() } }
}

extension View {
    /// Beim Scrollen bleibt der Bereich hinter Uhr und Akku ruhig: Kein Text läuft darunter durch.
    func coversStatusBar() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Ink.sheet, ignoresSafeAreaEdges: .top).allowsHitTesting(false)
        }
    }
}

/// Kleine graue Überschrift in Satzschreibung (keine Großbuchstaben-Etiketten).
struct InkLabel: View {
    let text: String
    var body: some View {
        Text(text).font(InkFont.small()).foregroundStyle(Ink.mute)
    }
}

/// Hauptknopf: Pille in Mitternachtsblau, 56 pt. Gesperrt bleibt die Schrift mühelos lesbar.
struct InkButton: View {
    let title: String
    var systemImage: String?
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title).multilineTextAlignment(.center)
            }
            .font(InkFont.text(17, weight: .semibold))
            .foregroundStyle(isEnabled ? Ink.onMidnight : Ink.disabledText)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(isEnabled ? Ink.midnight : Ink.disabledFill, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Zweitweg als Textlink, 15 pt, mit voller Tippfläche.
struct InkLink: View {
    let title: String
    var systemImage: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title)
            }
            .font(InkFont.text(15, weight: .medium))
            .foregroundStyle(Ink.midnight)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
