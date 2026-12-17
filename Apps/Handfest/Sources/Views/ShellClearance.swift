import SwiftUI

/// Platz für die Menüleiste des Kerns unter dem unteren Hauptknopf von Unterseiten.
/// Befund Bildschirmfotos 16.12. (FREIGABE.md Nr. 6): Auf „Senden“ und „Rechnung schreiben“ lag der Hauptknopf
/// hinter der Menüleiste, weil die eigene untere Leiste einer geschobenen Seite den Platz der Menüleiste nicht kennt.
/// Die Reiter setzen den Wert, Fenster von unten (ohne Menüleiste) setzen ihn auf 0. Kern bleibt unverändert.
enum ShellClearance {
    /// Höhe der Menüleiste „dock“ über dem unteren Rand (gemessen auf den Fotos: ca. 77 pt) plus etwas Luft.
    static let dock: CGFloat = 84
}

private struct ShellClearanceKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    var shellClearance: CGFloat {
        get { self[ShellClearanceKey.self] }
        set { self[ShellClearanceKey.self] = newValue }
    }
}
