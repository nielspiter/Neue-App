import SwiftUI
import PhotoCore

/// Grundstil nach Projektstandard Design (koordination/DESIGN_STANDARD.md, 14.12.2026 23:25): weiß/kühles Hellgrau, feine Linien,
/// iOS-Systemschrift (Zahlen in SF Pro Rounded), EINE Akzentfarbe Mitternachtsblau #1B2550, Sonnenorange #FF7A2F nur als Punkt.
/// Alle Stil-Werte stehen hier zentral, damit ein späterer Wechsel des Grundstils nur diese Datei betrifft.
enum Ink {
    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
        })
    }

    /// Hintergrund: Weiß (Dunkelmodus: echtes Dunkel).
    static let sheet = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Fläche: sehr helles kühles Grau.
    static let card = dynamic(0xF6F7F9, 0x16171C)
    static let ink = dynamic(0x111318, 0xF2F3F5)
    static let mute = dynamic(0x6B7280, 0x9CA3AF)
    static let line = dynamic(0xECEDF0, 0x2A2C33)
    /// Akzent des gewählten Grundstils (Platz 1 Mitternachtsblau, im Dunkelmodus aufgehellt). Name bleibt „midnight“, damit alle Bildschirme
    /// unverändert bleiben; die Farbe kommt aus `Stil.current` (Alternativen vorbereitet, ENTSCHEIDUNGSWEG Nr. 10).
    static var midnight: Color { dynamic(Stil.current.accent.light, Stil.current.accent.dark) }
    /// Helle Tönung des Akzents.
    static var mist: Color { dynamic(Stil.current.tint.light, Stil.current.tint.dark) }
    /// Zweitfarbe nur als Punkt (Sonne, „jetzt“-Markierung): Sonnenorange bei Mitternacht.
    static var sun: Color { Color(hex: Stil.current.dot) }
    /// Fordernde Aspekte: ruhiges Grau-Blau statt Alarmrot (kein Angst-Ton, SOLL X2).
    static let tense = dynamic(0x8A93B5, 0x7A84A8)
    static let radius: CGFloat = 20
}

/// Grundstile (entwuerfe/bilder/stile.jpg, Blindprüfung entwuerfe/abstimmung.md). Platz 1 „Mitternacht“ ist Standard; die zwei nächstbesten
/// liegen fertig bereit und lassen sich mit dem Startargument bzw. der Einstellung `stil.variante` (daemmerung | sternkarte) einschalten.
struct Stil {
    let id: String
    let accent: (light: UInt32, dark: UInt32)
    let tint: (light: UInt32, dark: UInt32)
    let dot: UInt32

    static let mitternacht = Stil(id: "mitternacht", accent: (0x1B2550, 0x9DAEFF), tint: (0xEEF0F8, 0x1C2140), dot: 0xFF7A2F)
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

enum InkFont {
    /// Große, leichte Zahl (Gradangaben, Stimmung).
    static func number(_ size: CGFloat) -> Font { .system(size: size, weight: .light, design: .rounded) }
    static func title(_ size: CGFloat = 22) -> Font { .system(size: size, weight: .semibold) }
    /// Tagessatz: groß, regular, nicht fett.
    static func lead(_ size: CGFloat = 28) -> Font { .system(size: size, weight: .regular) }
    static func text(_ size: CGFloat = 16, weight: Font.Weight = .regular) -> Font { .system(size: size, weight: weight) }
    static func small(_ size: CGFloat = 13) -> Font { .system(size: size, weight: .regular) }
    static func mono(_ size: CGFloat = 12) -> Font { .system(size: size, weight: .regular, design: .rounded).monospacedDigit() }
}

/// Feine Karte: hellgraue Fläche, keine Schatten.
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

/// Kleine graue Überschrift in Satzschreibung (keine Großbuchstaben-Etiketten).
struct InkLabel: View {
    let text: String
    var body: some View {
        Text(text).font(InkFont.small()).foregroundStyle(Ink.mute)
    }
}

/// Hauptknopf: Pille in Mitternachtsblau.
struct InkButton: View {
    let title: String
    var systemImage: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title)
            }
            .font(InkFont.text(17, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(Ink.midnight, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Zweitknopf: feine Linie.
struct InkOutlineButton: View {
    let title: String
    var systemImage: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title)
            }
            .font(InkFont.text(16, weight: .medium))
            .foregroundStyle(Ink.ink)
            .frame(maxWidth: .infinity, minHeight: 48)
            .overlay(Capsule().stroke(Ink.line, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
