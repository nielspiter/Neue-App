import SwiftUI
import UIKit
import PhotoCore

/// Farben der App: kühles Hellgrau, dunkle Schrift, dazu die eine Aktionsfarbe aus dem Rezept (`theme.accent`).
enum Ink {
    static let ground = dynamic(0xF5F7FA, 0x0B0B0F)
    static let surface = dynamic(0xFFFFFF, 0x17181F)
    static let text = dynamic(0x0E1116, 0xF3F4F7)
    static let sub = dynamic(0x4B5262, 0xACB2C0)
    static let hair = dynamic(0xE0E4EB, 0x2B2E38)
    /// Älteste Körperlinie.
    static let lineOld = dynamic(0xB8BFCC, 0x4C5262)

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
        })
    }

    /// Farbe der n-ten von `count` Linien: je neuer, desto dunkler (im Dunkeln heller). Die neueste bekommt die Aktionsfarbe.
    static func line(_ index: Int, of count: Int) -> Color {
        let share = count > 2 ? Double(index) / Double(count - 1) : 0
        return Color(uiColor: UIColor { traits in
            let dark = traits.userInterfaceStyle == .dark
            let old: (Double, Double, Double) = dark ? (0.30, 0.32, 0.38) : (0.72, 0.75, 0.80)
            let new: (Double, Double, Double) = dark ? (0.72, 0.75, 0.82) : (0.32, 0.36, 0.45)
            func mix(_ a: Double, _ b: Double) -> CGFloat { CGFloat(a + (b - a) * share) }
            return UIColor(red: mix(old.0, new.0), green: mix(old.1, new.1), blue: mix(old.2, new.2), alpha: 1)
        })
    }
}

extension Font {
    /// SF Pro Expanded für Titel und Zahlen; wächst mit der eingestellten Schriftgröße.
    static func wide(_ style: Font.TextStyle, _ weight: Font.Weight = .semibold) -> Font {
        .system(style, weight: weight).width(.expanded)
    }
}

/// Große Zahl (64 pt in Normalgröße), eine Zeile, schrumpft statt abzuschneiden.
struct BigFigure: View {
    let text: String
    @ScaledMetric private var size: CGFloat

    private let limit: CGFloat
    private let isWide: Bool

    init(_ text: String, size: CGFloat = 64, isWide: Bool = true) {
        self.text = text
        self.isWide = isWide
        limit = max(96, size * 1.2)
        _size = ScaledMetric(wrappedValue: size, relativeTo: .largeTitle)
    }

    var body: some View {
        Text(text)
            .font(.system(size: min(size, limit), weight: .medium).width(isWide ? .expanded : .standard))
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.45)
            .foregroundStyle(Ink.text)
    }
}

/// Der eine Hauptknopf je Bildschirm: flach, 56 hoch.
struct FormMainButton: ButtonStyle {
    @Environment(\.theme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.body, weight: .semibold))
            .foregroundStyle(isEnabled ? theme.onAccent : Ink.sub)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(isEnabled ? theme.accent : Ink.hair, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Alles andere: Text in der Aktionsfarbe, mindestens 44 hoch.
struct FormTextButton: ButtonStyle {
    @Environment(\.theme) private var theme
    var quiet = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.body, weight: quiet ? .regular : .semibold))
            .foregroundStyle(quiet ? Ink.sub : theme.accent)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

extension ButtonStyle where Self == FormMainButton {
    static var formMain: FormMainButton { FormMainButton() }
}

extension ButtonStyle where Self == FormTextButton {
    static var formText: FormTextButton { FormTextButton() }
    static var formQuiet: FormTextButton { FormTextButton(quiet: true) }
}

/// Überschrift eines Abschnitts, direkt auf dem Grund.
struct FormHeading: View {
    let title: String
    var trailing: String?

    init(_ title: String, trailing: String? = nil) {
        self.title = title
        self.trailing = trailing
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                heading.lineLimit(1)
                Spacer(minLength: 12)
                note.lineLimit(1)
            }
            VStack(alignment: .leading, spacing: 2) {
                heading
                note
            }
        }
        .padding(.top, 12)
    }

    private var heading: some View {
        Text(title).font(.wide(.title3)).foregroundStyle(Ink.text).accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder private var note: some View {
        if let trailing { Text(trailing).font(.subheadline).foregroundStyle(Ink.sub) }
    }
}

/// Seite mit Titel und scrollendem Inhalt.
struct FormPage<Content: View>: View {
    /// `nil` = die Seite bringt ihre Überschrift selbst mit (Start).
    let title: String?
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if let title {
                    Text(title)
                        .font(.wide(.title, .semibold))
                        .foregroundStyle(Ink.text)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                }
                content
            }
            .frame(maxWidth: 640, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 32)
            .frame(maxWidth: .infinity)
        }
        .background(Ink.ground.ignoresSafeArea())
        .coversStatusBar()
    }
}

extension View {
    /// Beim Scrollen läuft kein Text unter Uhrzeit und Akku durch.
    func coversStatusBar() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Ink.ground, ignoresSafeAreaEdges: .top).allowsHitTesting(false)
        }
    }
}
