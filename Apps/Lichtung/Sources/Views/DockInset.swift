import SwiftUI

/// Platz für die Menüleiste des Kerns in Navigations-Stapeln.
///
/// Der Kern reserviert unter jedem Bereich Platz für seine Leiste (`safeAreaInset`). Ein `NavigationStack` gibt diesen
/// Abstand nicht zuverlässig an seine Seiten weiter; feste Fußleisten („3 löschen · 12 MB“) lagen deshalb hinter der Leiste
/// (Bildschirmfoto 18.12.2026). `dockMeasured()` misst den Abstand außerhalb des Stapels, `dockPadded()` ergänzt innen nur,
/// was fehlt – gibt der Stapel den Abstand doch weiter, wird nichts doppelt gezählt.
private struct DockInsetKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    /// Unterer Abstand außerhalb des Navigations-Stapels (Leiste des Kerns + Home-Balken).
    var dockInset: CGFloat {
        get { self[DockInsetKey.self] }
        set { self[DockInsetKey.self] = newValue }
    }
}

private struct DockPadded: ViewModifier {
    @Environment(\.dockInset) private var outer

    func body(content: Content) -> some View {
        GeometryReader { inner in
            content
                .frame(width: inner.size.width, height: inner.size.height)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    Color.clear.frame(height: max(0, outer - inner.safeAreaInsets.bottom)).allowsHitTesting(false)
                }
        }
    }
}

extension View {
    /// Außen um einen `NavigationStack`: misst den unteren Abstand, den der Kern für seine Leiste vorsieht.
    func dockMeasured() -> some View {
        GeometryReader { outer in
            self.environment(\.dockInset, outer.safeAreaInsets.bottom)
        }
    }

    /// Innen auf jeder Seite eines Stapels: ergänzt den fehlenden Abstand zur Menüleiste.
    func dockPadded() -> some View { modifier(DockPadded()) }
}
