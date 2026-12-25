import SwiftUI
import UIKit

/// Farben der App. Beere steht nur für Treffer, die Allergiekarte, den Schutzplan und den leeren Start. Knöpfe sind schwarz (dunkel: weiß). Kein Grün, nichts soll nach „sicher“ aussehen.
enum Palette {
    /// Fläche hinter enthaltenen Zutaten und ihre Krümel.
    static let berry = dynamic(light: 0x99168D, dark: 0xA8249B)
    /// Derselbe Ton fest gewählt, wo die Umgebung ihr eigenes Hell und Dunkel hat.
    static func berry(dark: Bool) -> Color { Color(uiColor: rgb(dark ? 0xA8249B : 0x99168D)) }
    /// Beere als Schrift auf der Seite; dunkel heller, damit sie lesbar bleibt.
    static let berryText = dynamic(light: 0x99168D, dark: 0xF08BE4)
    static let ink = dynamic(light: 0x14121A, dark: 0xF5F4F8)
    /// Schrift auf dem Hauptknopf.
    static let onInk = dynamic(light: 0xFFFFFF, dark: 0x14121A)
    static let soft = dynamic(light: 0x676472, dark: 0xA6A3B0)
    static let line = dynamic(light: 0xE9E8EE, dark: 0x27252E)
    /// Ruhige Knöpfe.
    static let quiet = dynamic(light: 0xF4F3F7, dark: 0x1D1B23)
    static let page = dynamic(light: 0xFFFFFF, dark: 0x0B0B0F)
    /// Eingeschalteter Schalter: Der weiße Knauf bleibt auch dunkel sichtbar.
    static let toggle = dynamic(light: 0x14121A, dark: 0x7D7989)
    /// Schwarz auf weißen Knöpfen, die auf der Beeren-Fläche liegen (hell wie dunkel gleich).
    static let fixedInk = Color(uiColor: rgb(0x14121A))

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? rgb(dark) : rgb(light) })
    }

    private static func rgb(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}
