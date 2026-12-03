import SwiftUI
import UIKit

extension Color {
    /// Dunkleres Orange nur für Text „noch offen“ (Design-Prüfung Punkt 7): Das System-Orange ist als kleine Schrift
    /// auf Weiß zu schwach. Hell etwa 5,5:1 auf Weiß, dunkel ein helles Orange auf dunklem Grund. Symbole dürfen hell bleiben.
    static let openText = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 1.0, green: 0.70, blue: 0.25, alpha: 1)
            : UIColor(red: 0.66, green: 0.29, blue: 0.0, alpha: 1)
    })
}
