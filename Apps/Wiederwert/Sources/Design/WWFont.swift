import SwiftUI
import UIKit

/// Schriftwelt des Grundstils „Preisauszeichner“ (Design-Abstimmung 14.12.2026): Titel in Bricolage Grotesque ExtraBold,
/// Zahlen und Preise in DM Mono (wie aus der Etikettierpistole), Fließtext bleibt die Systemschrift (Textrollen des Kerns).
/// Beide Schriften liegen unter `Resources/Fonts` (SIL Open Font License, Lizenztexte daneben) und sind in `project.yml`
/// unter `UIAppFonts` eingetragen. Alle Größen wachsen mit der eingestellten Schriftgröße (`relativeTo`).
/// Seit dem Projektstandard Design (15.12.2026, Stil „Orchidee“) ist das der Normalfall: SF Pro, Zahlen in SF Pro Rounded.
/// Hat der aktive Stil keine eigenen Schriften (`SurfaceStyle.ownFonts == false`) oder fehlt die Datei, gilt die Systemschrift.
enum WWFont {
    static let headName = "BricolageGrotesque-ExtraBold"
    static let figureName = "DMMono-Medium"

    /// Ist die Schrift wirklich geladen? (Test `WWFontTests`; ohne Datei fällt alles auf die Systemschrift zurück.)
    static func isAvailable(_ name: String) -> Bool { UIFont(name: name, size: 12) != nil }

    private static var on: Bool { SurfaceStyle.current.ownFonts }

    /// Titel einer Ansicht oder eines Bereichs.
    static func head(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        guard on, isAvailable(headName) else { return .system(style, weight: .bold) }
        return .custom(headName, size: size, relativeTo: style)
    }

    /// Zahl oder Preis (Laufband, Etikett, Summe).
    static func figure(_ size: CGFloat, relativeTo style: Font.TextStyle = .title2) -> Font {
        guard on, isAvailable(figureName) else { return .system(style, design: .rounded, weight: .medium).monospacedDigit() }
        return .custom(figureName, size: size, relativeTo: style)
    }

    /// Große Titel der Navigationsleiste in der Titelschrift (einmal beim Start, nur wenn der Stil eigene Schriften hat).
    static func applyNavigationTitles() {
        guard on, let large = UIFont(name: headName, size: 34), let inline = UIFont(name: headName, size: 17) else { return }
        let metrics = UIFontMetrics(forTextStyle: .largeTitle)
        let appearance = UINavigationBar.appearance()
        appearance.largeTitleTextAttributes = [.font: metrics.scaledFont(for: large)]
        appearance.titleTextAttributes = [.font: UIFontMetrics(forTextStyle: .headline).scaledFont(for: inline)]
    }
}
