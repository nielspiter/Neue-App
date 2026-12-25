import SwiftUI
import UIKit
import PhotoCore

/// Farben nach dem Projektstandard Design (koordination/DESIGN_STANDARD.md): ein Grund auf allen Seiten, auch auf denen des
/// Kerns (Weiß, dunkel Schwarz), Flächen in kühlem Hellgrau ohne Rahmen und Schatten, eine Akzentfarbe Bernstein.
/// Bernstein nur als Fläche; als Schrift auf Hell gilt `link` (dunkles Bernstein, 6,6:1).
enum Palette {
    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    static let accent = dynamic(0xDD9228, 0xDD9228)
    static let onAccent = dynamic(0x111418, 0x111418)
    /// Tippbare Schrift.
    static let link = dynamic(0x8A5200, 0xE0A957)
    static let accentSoft = dynamic(0xFCF1DF, 0x2E2414)
    static let ground = dynamic(0xFFFFFF, 0x000000)
    static let card = dynamic(0xF5F6F8, 0x16171C)
    static let line = dynamic(0xE6E8EC, 0x2A2B31)
    /// Stiller Strich der Rampe, Balken vergangener Nächte.
    static let quiet = dynamic(0xC9D1DB, 0x4A4F59)
    /// Umriss: geplant, aber nicht gestellt; vorhanden, aber nicht freigeschaltet.
    static let hollow = dynamic(0x8C95A3, 0x7A818E)
    static let ink = dynamic(0x111418, 0xF3F4F6)
    static let muted = dynamic(0x5F6672, 0x9CA3AF)

    /// Nachtbildschirm (immer dunkel, blendet nachts nicht).
    static let night = Color(hex: 0x000000)
    static let nightInk = Color(hex: 0xF3F4F6)
    static let nightMuted = Color(hex: 0x9CA3AF)
    static let nightLine = Color(hex: 0x33353C)
    static let nightAccent = Color(hex: 0xDD9228)
    /// Gestellter, noch stiller Strich der Nacht: gedimmtes Bernstein, blendet nicht.
    static let nightSet = Color(hex: 0x5C4117)
}

/// Seitenrand aller Seiten.
enum Metrics {
    static let side: CGFloat = 20
    static let button: CGFloat = 56
}

/// Systemschrift, Uhrzeiten und Zahlen in SF Pro Rounded. Wächst mit der eingestellten Schriftgröße (gedeckelt, damit
/// große Uhrzeiten auf den Bildschirm passen).
enum Typo {
    static func book(_ size: CGFloat, bold: Bool = false) -> Font {
        scaled(size, weight: bold ? .semibold : (size >= 34 ? .light : .regular), rounded: true)
    }
    static func text(_ size: CGFloat = 17, bold: Bool = false) -> Font { scaled(size, weight: bold ? .semibold : .regular) }
    static func title(_ size: CGFloat) -> Font { scaled(size, weight: .semibold) }
    static var body: Font { text(17) }
    static var label: Font { text(13, bold: true) }

    /// `limit` = größte erlaubte Schrift; ohne Angabe je nach Grundgröße.
    static func scaled(_ size: CGFloat, weight: UIFont.Weight, rounded: Bool = false, limit: CGFloat? = nil) -> Font {
        var font = UIFont.systemFont(ofSize: size, weight: weight)
        if rounded, let design = font.fontDescriptor.withDesign(.rounded) { font = UIFont(descriptor: design, size: size) }
        let largest = limit ?? (size >= 34 ? size * 1.15 : (size >= 24 ? size * 1.5 : size * 2))
        return Font(UIFontMetrics(forTextStyle: .body).scaledFont(for: font, maximumPointSize: largest))
    }
}

/// Der eine Hauptknopf der App: Pille, 56 Punkt, Bernstein.
struct MainButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.text(17, bold: true))
            .multilineTextAlignment(.center)
            .foregroundStyle(isEnabled ? Palette.onAccent : Palette.muted)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: Metrics.button)
            .background(isEnabled ? Palette.accent : Palette.card, in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Zweiter Knopf: gleiche Pille, neutrale Fläche.
struct QuietButtonStyle: ButtonStyle {
    var fill: Color = Palette.card
    var ink: Color = Palette.ink

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.text(17, bold: true))
            .multilineTextAlignment(.center)
            .foregroundStyle(ink)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: Metrics.button)
            .background(fill, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

extension View {
    /// Fläche in kühlem Hellgrau, Radius 20, ohne Rahmen und Schatten.
    func nachtCard(padding: CGFloat = 16) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    func nachtBackground() -> some View {
        self.font(Typo.body)
            .foregroundStyle(Palette.ink)
            .background(Palette.ground.ignoresSafeArea())
    }

    /// Fester Knopf unten auf deckendem Grund: Inhalt endet sauber darüber.
    func bottomAction<Action: View>(@ViewBuilder _ action: () -> Action) -> some View {
        let content = action()
        return safeAreaInset(edge: .bottom, spacing: 0) {
            content
                .padding(.horizontal, Metrics.side)
                .padding(.top, 10)
                .padding(.bottom, 10)
                .frame(maxWidth: .infinity)
                .background(Palette.ground)
                .overlay(alignment: .top) { SoftEdge().offset(y: -SoftEdge.height) }
        }
    }

    /// Deckt den Streifen unter Uhr und Statusleiste: Beim Scrollen läuft kein Text dahinter durch.
    func coversStatusBar(_ color: Color = Palette.ground) -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1)
                .background(color, ignoresSafeAreaEdges: .top)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// Inhalt läuft vor der Menüleiste weich aus statt mitten in einer Zeile abgeschnitten zu werden.
    func softBottom() -> some View {
        overlay(alignment: .bottom) { SoftEdge() }
    }
}

struct SoftEdge: View {
    static let height: CGFloat = 12

    var body: some View {
        LinearGradient(colors: [Palette.ground.opacity(0), Palette.ground], startPoint: .top, endPoint: .bottom)
            .frame(height: Self.height)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Seitentitel.
struct PageTitle: View {
    let text: String
    var size: CGFloat = 30

    init(_ text: String, size: CGFloat = 30) {
        self.text = text
        self.size = size
    }

    var body: some View {
        Text(text)
            .font(Typo.title(size))
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Kleine Überschrift über einem Abschnitt.
struct SectionLabel: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Typo.label)
            .foregroundStyle(Palette.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Ein Strich, das Grundelement der App. Gefüllt = klingt, gilt oder ist eingetragen; umrandet = noch nicht.
struct NightStroke: View {
    let color: Color
    var hollow = false

    var body: some View {
        if hollow {
            Capsule().strokeBorder(color, lineWidth: 1.5)
        } else {
            Capsule().fill(color)
        }
    }
}

/// Gefühl 1 bis 5 als kleine Weckrampe: so viele Striche, wie der Morgen gut war. Der Rest bleibt still.
struct FeelingMark: View {
    let value: Int
    var height: CGFloat = 26
    var color: Color = Palette.accent
    var idle: Color = Palette.quiet

    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            ForEach(1...5, id: \.self) { step in
                let on = step <= value
                NightStroke(color: on ? color : idle)
                    .frame(width: 4, height: on ? max(4, height * CGFloat(step) / 5) : 4)
            }
        }
        .frame(height: height, alignment: .bottom)
        .fixedSize()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Feeling.title(value))
    }
}

/// Beschriftung des Hauptknopfs mit einer zweiten Zeile, die sagt, was dann passiert.
struct TwoLineLabel: View {
    let title: String
    let detail: String

    var body: some View {
        VStack(spacing: 1) {
            Text(title)
            Text(detail).font(Typo.scaled(13, weight: .regular, limit: 20))
        }
    }
}
