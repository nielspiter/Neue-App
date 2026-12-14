import SwiftUI
import PhotoCore

/// Schriften nach Projektstandard Design 23:25: SF Pro (Systemschrift) mit klarer Rangordnung, große Zahlen leicht in SF Pro Rounded.
/// Die frühere Fassung (Anton / Public Sans, Grundstil „Drückjagd-Signal“) liegt unter `Resources/Fonts/` und wird nicht mehr verwendet.
/// Zentral hier, damit ein Wechsel des Grundstils nur diese Datei und `Recipe.swift` ändert (SOLL.md Nachtrag 17:00).
enum JKFont {
    /// Große Zahl (Wind „SW 2“, Büchsenlicht „16:59“): leicht, gerundete Ziffern.
    static func display(_ size: CGFloat = 40) -> Font { .system(size: size, weight: .light, design: .rounded) }
    /// Titel und Sitznamen: halbfett.
    static func heading(_ size: CGFloat = 22) -> Font { .system(size: size, weight: .semibold) }
    static let body: Font = .body
    static let bodyStrong: Font = .body.weight(.semibold)
    static let note: Font = .footnote
    /// Kleine Statuswörter (passt / knapp / heute nicht).
    static let label: Font = .caption.weight(.semibold)
}

/// Schrift-Rangordnung der App: große leichte Zahlen → halbfette Titel → Text → graue Nebentexte.
private struct JKRoleModifier: ViewModifier {
    let role: TextRole
    @ScaledMetric(relativeTo: .title) private var figureSize: CGFloat = 40

    func body(content: Content) -> some View {
        switch role {
        case .title: content.font(.largeTitle.weight(.semibold))
        case .figure: content.font(.system(size: figureSize, weight: .light, design: .rounded)).monospacedDigit()
        case .body: content.font(JKFont.body).monospacedDigit()
        case .bodyStrong: content.font(JKFont.bodyStrong).monospacedDigit()
        case .note: content.font(JKFont.note).monospacedDigit()
        }
    }
}

extension View {
    /// Textrolle der App.
    func jkRole(_ role: TextRole) -> some View { modifier(JKRoleModifier(role: role)) }

    /// Feine Karte nach Standard: Fläche, Radius 20, Linie #ECEDF0, ganz leichter Schatten.
    func jkCard() -> some View {
        self
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: AppRecipe.cardRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: AppRecipe.cardRadius, style: .continuous).stroke(AppRecipe.hairline, lineWidth: 1))
            .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
}
