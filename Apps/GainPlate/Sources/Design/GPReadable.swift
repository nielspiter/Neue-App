import SwiftUI
import UIKit

// Paket P7, Nr. 37: iPad und Querformat. Auf dem iPad laufen die eigenen Seiten nicht über die ganze Breite,
// sondern in einer gut lesbaren Spalte in der Mitte (wie bei großen Anbietern). Die Regel steht an EINER Stelle:
// `gpReadableWidth()` an der äußeren Hülle jeder eigenen Seite. Auf dem iPhone ändert sich nichts, weil die Breite
// dort immer unter der Grenze liegt.

/// Lesbare Breite und Spaltenzahl für große Bildschirme (rein rechnend, damit Tests sie prüfen können).
enum GPReadable {
    /// Höchstbreite des Inhalts einer Seite in Punkten (größtes iPhone im Querformat liegt darüber, im Hochformat
    /// weit darunter; auf dem iPad bleibt so eine Zeile kurz genug zum Lesen).
    static let maxWidth: CGFloat = 700

    /// Spalten eines Rasters: auf dem iPhone (kompakte Breite) wie bisher, auf dem iPad (reguläre Breite) doppelt so
    /// viele. Große Schrift bleibt bei einer Spalte, sonst bricht der Text Silbe für Silbe um.
    static func columns(phone: Int, sizeClass: UserInterfaceSizeClass?, largeType: Bool = false) -> Int {
        if largeType { return 1 }
        let base: Int = max(1, phone)
        return sizeClass == .regular ? base * 2 : base
    }

    /// Breite des Inhalts bei einer gegebenen Seitenbreite: nie breiter als `maxWidth`.
    static func contentWidth(available: CGFloat) -> CGFloat {
        min(max(0, available), maxWidth)
    }
}

/// Inhalt in der lesbaren Spalte, mittig. `groupedBackground`: Für Listen im Stil „gruppiert“, damit die Ränder
/// links und rechts denselben Grund haben wie die Liste selbst.
private struct GPReadableWidthModifier: ViewModifier {
    let groupedBackground: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        let column = content
            .frame(maxWidth: GPReadable.maxWidth)
            .frame(maxWidth: .infinity)
        if groupedBackground {
            column.background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
        } else {
            column
        }
    }
}

/// Kleine Blätter (z. B. Gewicht eintragen) auf dem iPad als kompaktes Formular in der Mitte statt als große Seite.
/// Auf dem iPhone zählt nur der deckende Grund; vor iOS 18 bleibt die Größe des Systems.
private struct GPFormSheetModifier: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        // Deckender Grund: halbhohe Blätter sind sonst ab iOS 26 durchscheinend, Teller und Fotoknopf lägen hinter dem Text.
        let ground: Color = NewSurface.isOn ? SurfaceStyle.current.background.color : Color(uiColor: .systemBackground)
        if #available(iOS 18.0, *) {
            content.presentationSizing(.form).presentationBackground(ground)
        } else {
            content.presentationBackground(ground)
        }
    }
}

extension View {
    /// Lesbare Spalte (`GPReadable.maxWidth`) in der Mitte; an der äußeren Hülle jeder eigenen Seite.
    func gpReadableWidth(groupedBackground: Bool = false) -> some View {
        modifier(GPReadableWidthModifier(groupedBackground: groupedBackground))
    }

    /// Kompaktes Formular-Blatt auf dem iPad (ab iOS 18).
    func gpFormSheet() -> some View {
        modifier(GPFormSheetModifier())
    }
}
