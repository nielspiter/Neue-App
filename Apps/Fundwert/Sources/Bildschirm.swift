import SwiftUI
import UIKit

/// Größe des Bildschirms, nach der sich die Höhe des Stücks richtet.
@MainActor
enum Bildschirm {
    /// iPhone SE: das kleinste iPhone mit iOS 17.
    nonisolated static let klein = CGSize(width: 375, height: 667)

    static var hoehe: CGFloat {
        #if DEBUG
        if istKlein { return klein.height }
        #endif
        return UIScreen.main.bounds.height
    }

    #if DEBUG
    /// `-shotSmall YES`: Die CI hat nur ein großes iPhone. Für Bildschirmfotos wird das Fenster so klein wie auf dem kleinsten iPhone.
    static var istKlein: Bool { UserDefaults.standard.bool(forKey: "shotSmall") }

    static func verkleinern() {
        guard istKlein else { return }
        let ganz = UIScreen.main.bounds.size
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            for window in scene.windows where window.bounds.width > klein.width {
                // Oben ragt genau die Statusleiste des kleinen iPhones (20 Punkte) in den geschützten Rand.
                let x: CGFloat = ((ganz.width - klein.width) / 2).rounded()
                let y: CGFloat = max(window.safeAreaInsets.top - 20, 0)
                window.frame = CGRect(x: x, y: y, width: klein.width, height: klein.height)
                window.clipsToBounds = true
            }
        }
    }
    #endif
}
