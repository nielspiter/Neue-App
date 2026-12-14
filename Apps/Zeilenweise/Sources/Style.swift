import SwiftUI
import UIKit

/// Grundstil „Lichttisch“ (Platz 1, entwuerfe/abstimmung.md): kühles Grau wie ein Leuchttisch im Archiv, Zinnober als
/// einzige Akzentfarbe, Alegreya Sans (+ Kapitälchen) für Text, Sometype Mono für Zahlen und Abschriften.
/// Alle Farben und Schriften stehen nur hier, damit ein anderer Grundstil ein Austausch dieser Datei ist.
enum Ink {
    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }

    /// Fläche des Bildschirms (Leuchttisch).
    static let desk = dynamic(0xE3E7E9, 0x101315)
    /// Karteikarte / Blatt.
    static let sheet = dynamic(0xFAFCFC, 0x1A1E21)
    /// Schrift.
    static let text = dynamic(0x14181B, 0xEEF1F2)
    /// Zweitschrift (Kontrast ≥ 5:1 auf `desk`).
    static let muted = dynamic(0x4E5860, 0xA9B3BA)
    /// Linien.
    static let rule = dynamic(0xB9C3C9, 0x3A4248)
    static let hair = dynamic(0xD3DADE, 0x2A3136)
    /// Zinnober: Handlung, Auswahl, Markierung.
    static let accent = dynamic(0xD9401B, 0xF0643F)
    /// Unsicher gelesen (immer zusammen mit Punktmuster oder „?“, nie nur Farbe).
    static let unsure = dynamic(0xB57A00, 0xE8AE2E)
    /// Unlesbar (immer mit Schraffur oder Wort „unlesbar“).
    static let illegible = dynamic(0xB8321A, 0xE0614A)
    /// Übersetzung (warmes Braun, gut lesbar).
    static let translation = dynamic(0x7A4E00, 0xE2B66A)
    /// Unterlage hinter den Bildstreifen.
    static let strip = dynamic(0xDAD6CB, 0x2B2925)
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

/// Drei Schriftstufen: Lesung groß, Abschrift klein in Mono darüber, Zusätze in Kapitälchen. Alles wächst mit Dynamic Type.
enum Typo {
    static func sans(_ size: CGFloat, _ style: Font.TextStyle = .body) -> Font { .custom("AlegreyaSans-Regular", size: size, relativeTo: style) }
    static func medium(_ size: CGFloat, _ style: Font.TextStyle = .body) -> Font { .custom("AlegreyaSans-Medium", size: size, relativeTo: style) }
    static func bold(_ size: CGFloat, _ style: Font.TextStyle = .body) -> Font { .custom("AlegreyaSans-Bold", size: size, relativeTo: style) }
    static func italic(_ size: CGFloat, _ style: Font.TextStyle = .body) -> Font { .custom("AlegreyaSans-Italic", size: size, relativeTo: style) }
    /// Kapitälchen für Marken, Reiter und Abschnitts-Köpfe.
    static func caps(_ size: CGFloat, _ style: Font.TextStyle = .headline) -> Font { .custom("AlegreyaSansSC-Bold", size: size, relativeTo: style) }
    /// Zahlen, Daten und die buchstabengetreue Abschrift.
    static func mono(_ size: CGFloat, _ style: Font.TextStyle = .body) -> Font { .custom("SometypeMono-Regular", size: size, relativeTo: style) }

    static var screenTitle: Font { caps(32, .largeTitle) }
    static var reading: Font { medium(20, .body) }
    static var body: Font { sans(18, .body) }
    /// Nebenzeilen: mindestens 15 pt (Zielgruppe 45–75, Pflicht-Verbesserung 2).
    static var small: Font { sans(15, .subheadline) }
    static var monoSmall: Font { mono(15, .subheadline) }
}

extension View {
    /// Hintergrund aller eigenen Bildschirme.
    func deskBackground() -> some View {
        background(Ink.desk.ignoresSafeArea())
    }

    /// Kasten mit Haarlinie, ohne Schatten und ohne runde Ecken (kein KI-Look).
    func sheetBox() -> some View {
        background(Ink.sheet).overlay(Rectangle().stroke(Ink.rule, lineWidth: 1))
    }
}

/// Kopf eines Abschnitts in Mono-Versalien, z. B. „NAMEN & DATEN“.
struct RuleLabel: View {
    let text: String
    var trailing: String? = nil
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(text.uppercased(with: AppLang.locale)).font(Typo.mono(14, .caption)).foregroundStyle(Ink.muted)
            Spacer()
            if let trailing { Text(trailing).font(Typo.mono(14, .caption)).foregroundStyle(Ink.muted) }
        }
        .accessibilityAddTraits(.isHeader)
    }
}

/// Eckiger Knopf mit Rahmen (zweite Wahl) oder voll in Zinnober (erste Wahl).
struct BlockButtonStyle: ButtonStyle {
    var filled = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.bold(18, .headline))
            .foregroundStyle(filled ? Color.white : Ink.text)
            .padding(.horizontal, 16)
            .frame(minHeight: 50)
            .background(filled ? Ink.accent : Ink.sheet.opacity(0.001))
            .overlay(Rectangle().stroke(filled ? Ink.accent : Ink.text, lineWidth: 1.5))
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(Rectangle())
    }
}
