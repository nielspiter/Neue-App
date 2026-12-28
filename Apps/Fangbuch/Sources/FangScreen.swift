import SwiftUI

/// Größe des Bildschirms, nach der sich Foto und Lineal richten.
@MainActor
enum FangScreen {
    /// iPhone SE: das kleinste iPhone mit iOS 17.
    nonisolated static let small = CGSize(width: 375, height: 667)

    static var bounds: CGRect {
        #if DEBUG
        if isSmall { return CGRect(origin: .zero, size: small) }
        #endif
        return UIScreen.main.bounds
    }

    #if DEBUG
    /// `-shotSmall YES`: Die CI hat nur ein großes iPhone. Für Bildschirmfotos wird das Fenster so klein wie auf dem kleinsten iPhone.
    static var isSmall: Bool { UserDefaults.standard.bool(forKey: "shotSmall") }

    /// Das kleine Fenster in der Mitte des Bildschirms. Oben ragt genau die Statusleiste des kleinen iPhones (20 Punkte) in den
    /// geschützten Rand, unten nichts (reine Logik, getestet).
    nonisolated static func smallFrame(in screen: CGSize, safeTop: CGFloat) -> CGRect {
        CGRect(x: ((screen.width - small.width) / 2).rounded(), y: max(safeTop - 20, 0), width: small.width, height: small.height)
    }

    static func shrinkIfRequested() {
        guard isSmall else { return }
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            for window in scene.windows where window.bounds.width > small.width {
                window.frame = smallFrame(in: UIScreen.main.bounds.size, safeTop: window.safeAreaInsets.top)
                window.clipsToBounds = true
            }
        }
    }
    #endif
}
