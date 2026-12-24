import SwiftUI
import UIKit

/// Grundstil „UV-Licht“ (Projektstandard Design 14.12., Designprüfung 21.12.): Weiß, freigestellte Tinte, feine Linien,
/// neben der Handschrift nur eine Schrift (SF Pro) und als einzige Akzentfarbe UV-Orchidee – das Licht der UV-Lampe, unter
/// der Archive verblasste Tinte wieder lesbar machen.
/// Alle Farben und Schriften stehen nur hier, damit ein anderer Grundstil ein Austausch dieser Datei ist.
enum Ink {
    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }

    /// Fläche des Bildschirms (Weiß, im Dunkeln echtes Dunkel ohne Braun).
    static let desk = dynamic(0xFFFFFF, 0x0E0F13)
    /// Karte / Blatt.
    static let sheet = dynamic(0xFFFFFF, 0x17181D)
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
    /// Helle Tönung der Akzentfarbe (Flächen hinter Auswahl und zweiten Knöpfen).
    static let tint = dynamic(0xFBEFFA, 0x2A1A2A)
    /// Unsicher gelesen (Bernstein nur als Status-Akzent; immer zusammen mit Punktmuster oder „?“, nie nur Farbe).
    static let unsure = dynamic(0xB26A00, 0xE8AE2E)
    /// Unlesbar (Status-Akzent; immer mit Schraffur oder Wort „unlesbar“).
    static let illegible = dynamic(0xB8321A, 0xE0614A)
    /// Unsicher als Schrift (dunkler als die Linie, damit kleiner Text gut lesbar bleibt).
    static let unsureText = dynamic(0x8F5500, 0xE8AE2E)
    /// Sicher gelesen im Lesbarkeits-Band.
    static let sure = dynamic(0xC3CEDA, 0x47505D)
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
    static var reading: Font { sans(20) }
    static var body: Font { sans(17) }
    /// Nebenzeilen: 15 pt (Zielgruppe 45–75).
    static var small: Font { sans(15, .subheadline) }
    /// Zeilennummern und kleinste Angaben.
    static var tiny: Font { sans(13, .footnote).monospacedDigit() }
}

/// Formen: Karten Radius 18 mit feiner Linie, Knöpfe als Pille.
enum StyleMetrics {
    /// Luft am Ende jeder Liste (der Foto-Knopf sitzt in der Leiste und verdeckt nichts).
    static let endPadding: CGFloat = 28
    static let cardRadius: CGFloat = 18
    /// Seitenrand aller Bildschirme.
    static let margin: CGFloat = 20
    /// Höhe und Rundung der Hauptknöpfe.
    static let pill: CGFloat = 54
    /// Höhe einer Handschrift-Zeile.
    static let line: CGFloat = 44
    /// Spalte der Zeilennummern samt Abstand.
    static let numberColumn: CGFloat = 26
    /// Nutzbare Breite (nur iPhone, nur Hochformat).
    @MainActor static var contentWidth: CGFloat { UIScreen.main.bounds.width - 2 * margin }
}

extension View {
    /// Hintergrund aller eigenen Bildschirme.
    func deskBackground() -> some View {
        background(Ink.desk.ignoresSafeArea())
    }

    /// Gerollter Inhalt verschwindet unter Uhr und Kopfleiste, statt dort durchzuscheinen.
    func keepsClockClear() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Ink.desk, ignoresSafeAreaEdges: .top).allowsHitTesting(false).accessibilityHidden(true)
        }
    }

    /// Weiße Karte mit Radius 18 und feiner Linie, ohne Schatten.
    func sheetBox() -> some View {
        background(Ink.sheet, in: RoundedRectangle(cornerRadius: StyleMetrics.cardRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: StyleMetrics.cardRadius, style: .continuous).stroke(Ink.rule, lineWidth: 1))
    }
}

/// Kopf eines Abschnitts in normaler Schreibung, z. B. „Namen & Daten“ (semibold, keine Versalien).
struct RuleLabel: View {
    let text: String
    var trailing: String? = nil
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(text).font(Typo.bold(17, .headline)).foregroundStyle(Ink.text)
            Spacer()
            if let trailing { Text(trailing).font(Typo.sans(15, .subheadline)).foregroundStyle(Ink.muted) }
        }
        .accessibilityAddTraits(.isHeader)
    }
}

/// Pillen-Knopf: voll in UV-Orchidee (erste Wahl) oder hellgrau ohne Rahmen (zweite Wahl).
struct BlockButtonStyle: ButtonStyle {
    var filled = false
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.bold(17, .headline))
            .foregroundStyle(filled ? Color.white : Ink.text)
            .padding(.horizontal, 20)
            .padding(.vertical, 6)
            .frame(minHeight: StyleMetrics.pill)
            .background(filled ? Ink.accent : Ink.hair, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(Capsule())
    }
}
