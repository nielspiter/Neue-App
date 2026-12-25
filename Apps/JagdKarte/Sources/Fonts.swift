import SwiftUI
import UIKit
import PhotoCore

/// Schrift der App: Public Sans (SIL Open Font License, `Resources/Fonts/PublicSans-OFL.txt`) in zwei Schnitten.
/// Alle Größen hängen an einer Textstufe von iOS und wachsen darum mit der eingestellten Schriftgröße.
enum JKFont {
    static let regular = "PublicSans-Regular"
    static let strong = "PublicSans-SemiBold"

    /// Große Zahl (Wind „SW 2“, Büchsenlicht „16:59“).
    static func display(_ size: CGFloat = 40) -> Font { .custom(strong, size: size, relativeTo: .largeTitle) }
    /// Titel und Sitznamen.
    static func heading(_ size: CGFloat = 22) -> Font { .custom(strong, size: size, relativeTo: size >= 28 ? .title : .title3) }
    static let body: Font = .custom(regular, size: 17, relativeTo: .body)
    static let bodyStrong: Font = .custom(strong, size: 17, relativeTo: .body)
    static let sub: Font = .custom(regular, size: 15, relativeTo: .subheadline)
    static let small: Font = .custom(regular, size: 12, relativeTo: .caption)
    static let note: Font = .custom(regular, size: 13, relativeTo: .footnote)

    /// Titel der Navigationsleiste in derselben Schrift (SwiftUI kennt dafür keinen eigenen Weg).
    @MainActor
    static func applyToNavigationBars() {
        if let large = UIFont(name: strong, size: 32) {
            UINavigationBar.appearance().largeTitleTextAttributes = [.font: UIFontMetrics(forTextStyle: .largeTitle).scaledFont(for: large, maximumPointSize: 44)]
        }
        if let inline = UIFont(name: strong, size: 17) {
            UINavigationBar.appearance().titleTextAttributes = [.font: UIFontMetrics(forTextStyle: .headline).scaledFont(for: inline, maximumPointSize: 22)]
        }
    }
}

/// Textrollen der App: große Zahl → Titel → Text → Nebentext.
private struct JKRoleModifier: ViewModifier {
    let role: TextRole

    func body(content: Content) -> some View {
        switch role {
        case .title: content.font(JKFont.heading(32))
        case .figure: content.font(JKFont.display(40)).monospacedDigit()
        case .body: content.font(JKFont.body).monospacedDigit()
        case .bodyStrong: content.font(JKFont.bodyStrong).monospacedDigit()
        case .note: content.font(JKFont.note).monospacedDigit()
        }
    }
}

extension View {
    /// Grund der App unter Listen und Formularen.
    func jkPage() -> some View { scrollContentBackground(.hidden).background(AppRecipe.page.ignoresSafeArea()) }

    /// Inhalt läuft beim Blättern nicht unter Uhr und Akku.
    func jkCoversStatusBar(_ color: Color = AppRecipe.page) -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top).allowsHitTesting(false)
        }
    }

    /// Feste Fläche am unteren Rand mit weichem Übergang statt harter Kante.
    func jkFooter() -> some View {
        background(AppRecipe.page)
            .overlay(alignment: .top) {
                LinearGradient(colors: [AppRecipe.page.opacity(0), AppRecipe.page], startPoint: .top, endPoint: .bottom)
                    .frame(height: 20).offset(y: -20).allowsHitTesting(false)
            }
    }

    /// Textrolle der App.
    func jkRole(_ role: TextRole) -> some View { modifier(JKRoleModifier(role: role)) }

    /// Feld über der Karte: Fläche, Radius 20, feine Linie, kaum Schatten.
    func jkCard() -> some View {
        self
            .background(AppRecipe.card, in: RoundedRectangle(cornerRadius: AppRecipe.cardRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: AppRecipe.cardRadius, style: .continuous).stroke(AppRecipe.hairline, lineWidth: 1))
            .shadow(color: .black.opacity(0.04), radius: 8, y: 3)
    }
}

/// Hauptknopf der App. Anders als der Kern-Knopf bleibt er gesperrt gut lesbar (Grau mit dunkler Schrift statt blasser Tinte).
struct JKPrimaryStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(JKFont.bodyStrong)
            .multilineTextAlignment(.center)
            .foregroundStyle(isEnabled ? AppRecipe.onInk : AppRecipe.disabledText)
            .padding(.horizontal, PremiumMetrics.outer)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(isEnabled ? AppRecipe.ink : AppRecipe.disabledFill, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

/// Zweiter Knopf: nur Umriss, gleiche Höhe wie der Hauptknopf (mit Handschuhen zu treffen).
struct JKOutlineStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(JKFont.bodyStrong)
            .multilineTextAlignment(.center)
            .foregroundStyle(isEnabled ? AppRecipe.ink : AppRecipe.disabledText)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .frame(minWidth: 60, minHeight: 60)
            .overlay(Capsule().strokeBorder(AppRecipe.chipLine, lineWidth: 1.5))
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

extension ButtonStyle where Self == JKOutlineStyle {
    static var jkOutline: JKOutlineStyle { JKOutlineStyle() }
}

extension ButtonStyle where Self == JKPrimaryStyle {
    static var jkPrimary: JKPrimaryStyle { JKPrimaryStyle() }
}
