import SwiftUI
import UIKit

/// Platz für die Menüleiste des Kerns (`.dock`) auf den Seiten von FotoSaldo.
///
/// Bildschirmfotos vom 18.12.2026 zeigen: Der Abstand, den der Kern für seine Leiste vorsieht, kommt auf diesen Seiten nicht an;
/// feste Fußleisten („3 löschen · 12 MB“) und das Ende langer Listen lagen hinter der Leiste. `dockPadded()` ergänzt innen nur,
/// was fehlt: Kommt der Abstand doch an (sicherer Bereich unten größer als der des Fensters), wird nichts doppelt gezählt.
private struct DockPadded: ViewModifier {
    /// Höhe der Leiste über dem Home-Balken: rund 66 pt für die Symbole, dazu die Beschriftung, die mit der Schriftgröße wächst. Bei
    /// Bedienhilfen-Schrift lässt der Kern die Beschriftung weg (gemessen 63 pt); mehr Abstand wäre eine leere Fläche
    /// (Nachprüfung 22.12.2026, Gestaltung 4).
    @ScaledMetric(relativeTo: .caption2) private var label: CGFloat = 14
    @Environment(\.dynamicTypeSize) private var typeSize
    private var dock: CGFloat { 66 + (typeSize.isAccessibilitySize ? 0 : label) }

    func body(content: Content) -> some View {
        GeometryReader { inner in
            let alreadyThere = max(0, inner.safeAreaInsets.bottom - Self.windowBottom)
            let missing = max(0, dock - alreadyThere)
            // Erst der Abstand, dann die Größe: so wird die Seite um `missing` kürzer, statt darüber hinauszuragen.
            content
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    Color.clear.frame(height: missing).allowsHitTesting(false)
                }
                .frame(width: inner.size.width, height: inner.size.height)
                // Beim Rollen verschwindet der Inhalt unter der Statusleiste, statt durch Uhrzeit und Kamera hindurch lesbar zu bleiben.
                .overlay(alignment: .top) {
                    LStyle.card.frame(height: inner.safeAreaInsets.top).offset(y: -inner.safeAreaInsets.top).allowsHitTesting(false)
                }
        }
    }

    /// Unterer sicherer Bereich des Fensters (Home-Balken), ohne Zusätze aus SwiftUI.
    @MainActor static var windowBottom: CGFloat {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .sorted { $0.isKeyWindow && !$1.isKeyWindow }
            .first?.safeAreaInsets.bottom ?? 0
    }
}

extension View {
    /// Auf jeder Seite unter der Menüleiste: ergänzt den fehlenden Abstand zur Leiste.
    func dockPadded() -> some View { modifier(DockPadded()) }
}
