import SwiftUI
import PhotoCore

/// Schriften des Grundstils „Drückjagd-Signal“ (Entwürfe v3, Platz 1): Anton für Titel, Wind und Zahlen,
/// Public Sans für alles andere. Beide unter SIL Open Font License, siehe `Resources/Fonts/LIZENZEN.md`.
/// Zentral hier, damit ein anderer Grundstil nur diese Datei und `Recipe.swift` ändert (SOLL.md Nachtrag 17:00).
/// Alle Größen wachsen mit der eingestellten Schriftgröße (relativeTo). Fehlt eine Datei, fällt iOS still auf die Systemschrift zurück.
enum JKFont {
    static let head = "Anton-Regular"
    static let regular = "PublicSans-Regular"
    static let semibold = "PublicSans-SemiBold"
    static let heavy = "PublicSans-ExtraBold"

    /// Großer Kopf (Bildschirmtitel, Wind „SW 2“, Sitznamen in der Ampel).
    static func display(_ size: CGFloat = 34) -> Font { .custom(head, size: size, relativeTo: .largeTitle) }
    /// Zwischentitel in Anton (Abschnitte, Sitz-Kopf).
    static func heading(_ size: CGFloat = 22) -> Font { .custom(head, size: size, relativeTo: .title2) }
    static let body: Font = .custom(regular, size: 17, relativeTo: .body)
    static let bodyStrong: Font = .custom(semibold, size: 17, relativeTo: .body)
    static let note: Font = .custom(regular, size: 13, relativeTo: .footnote)
    /// Kleine Etiketten in Großbuchstaben (Ampel-Wort, Feldnamen).
    static let label: Font = .custom(heavy, size: 12, relativeTo: .caption)
}

/// Eigene Schrift-Rangordnung der App (SOLL.md 6a „Kein KI-Look“: mindestens drei klar verschiedene Stufen):
/// Anton groß → Public Sans halbfett → Public Sans klein. Ersetzt in der App die Kern-Textrollen.
private struct JKRoleModifier: ViewModifier {
    let role: TextRole
    @ScaledMetric(relativeTo: .title) private var figureSize: CGFloat = 34

    func body(content: Content) -> some View {
        switch role {
        case .title: content.font(JKFont.display())
        case .figure: content.font(.custom(JKFont.head, size: figureSize)).monospacedDigit()
        case .body: content.font(JKFont.body).monospacedDigit()
        case .bodyStrong: content.font(JKFont.bodyStrong).monospacedDigit()
        case .note: content.font(JKFont.note).monospacedDigit()
        }
    }
}

extension View {
    /// Textrolle in den Schriften des Grundstils.
    func jkRole(_ role: TextRole) -> some View { modifier(JKRoleModifier(role: role)) }
}
