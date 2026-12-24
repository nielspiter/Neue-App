import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Etapio leicht“ (koordination/DESIGN_STANDARD.md, 16.12.2026; Aufbau aus Fassung 4 bleibt):
/// Weiß und kühles Hellgrau, Systemschrift, feine Linien, Radius 20, ein Ultramarin-Akzent für Handlungen,
/// Pillen-Knöpfe, keine Versalien-Etiketten, keine Schreibmaschinenschrift. Name „Grundriss“ bleibt als Bezeichner.
/// Alle Stilwerte stehen nur hier, damit ein späterer Stilwechsel an einer Stelle passiert.
enum Grundriss {
    // MARK: Farben (hell wie im Entwurf, dunkel passend abgeleitet)

    /// Akzent als feste Farbe (Theme des Kerns, Knopf-Flächen mit weißer Schrift, Kontrast etwa 6,6:1).
    static let accentHex: UInt32 = 0x2B3BE8
    static let inkHex: UInt32 = 0x111318
    static let accentFill = Color(hex: accentHex)

    /// Hintergrund: Weiß, im Dunkeln echtes Dunkel.
    static let bg = dynamic(light: 0xFFFFFF, dark: 0x0B0B0F)
    /// Tusche (Text, Linien).
    static let ink = dynamic(light: inkHex, dark: 0xF2F3F5)
    /// Grau für Nebentexte (auf dem Hintergrund mindestens 4,5:1).
    static let mute = dynamic(light: 0x5F6672, dark: 0x9CA3AF)
    /// Feine Linien.
    static let line = dynamic(light: 0xECEDF0, dark: 0x2A2C33)
    /// Helle Fläche für Kästen.
    static let card = dynamic(light: 0xF6F7F9, dark: 0x16171C)
    /// Gesperrter Knopf: ruhige Fläche, Schrift bleibt lesbar.
    static let disabled = dynamic(light: 0xE6E8EC, dark: 0x2A2C33)
    /// Hinweis auf ein Problem (Möbel überschneiden sich).
    static let warn = dynamic(light: 0xB42318, dark: 0xFF9A8F)
    /// Heller Akzentgrund (ausgewählte Zeile).
    static let tint = dynamic(light: 0xECEEFD, dark: 0x1E2350)
    /// Akzent für Schrift und Linien (im Dunkeln aufgehellt, damit lesbar).
    static let accent = dynamic(light: accentHex, dark: 0x8F99FF)
    /// Schrift auf der Akzentfläche.
    static let onAccent = Color.white

    // MARK: Maße

    static let hairline: CGFloat = 1
    static let gutter: CGFloat = 16
    /// Rundung von Karten und Kästen.
    static let radius: CGFloat = 20

    // MARK: Schriften (alle wachsen mit der eingestellten Schriftgröße)

    /// Eigene Schrift der App (Schibsted Grotesk, freie Lizenz OFL, `Resources/Fonts`).
    static let regularFont = "SchibstedGrotesk-Regular"
    static let strongFont = "SchibstedGrotesk-SemiBold"

    static let title = Font.custom(strongFont, size: 34, relativeTo: .largeTitle)
    static let title2 = Font.custom(strongFont, size: 27, relativeTo: .title)
    static let heading = Font.custom(strongFont, size: 20, relativeTo: .title3)
    static let rowTitle = Font.custom(strongFont, size: 17, relativeTo: .body)
    static let strong = Font.custom(strongFont, size: 17, relativeTo: .body)
    static let body = Font.custom(regularFont, size: 17, relativeTo: .body)
    static let note = Font.custom(regularFont, size: 14, relativeTo: .footnote)
    static let noteStrong = Font.custom(strongFont, size: 14, relativeTo: .footnote)
    /// Etiketten und Maßzahlen.
    static let label = Font.custom(regularFont, size: 14, relativeTo: .footnote)
    /// Preise in Zeilen.
    static let figure = Font.custom(strongFont, size: 14, relativeTo: .footnote)
    /// Große Zahl (Budget, Liter).
    static let bigFigure = Font.custom(regularFont, size: 44, relativeTo: .largeTitle)

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            Grundriss.uiColor(traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    private static func uiColor(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

extension View {
    /// Hintergrund über den ganzen Bildschirm, Tusche als Grundfarbe der Schrift.
    func grundrissScreen() -> some View {
        foregroundStyle(Grundriss.ink)
            .background(Grundriss.bg.ignoresSafeArea())
    }

    /// Karte: hellgraue Fläche, Radius 20, feine Linie (oder Akzentrand für das Wichtigste).
    func grundrissBox(accented: Bool = false) -> some View {
        background(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous).fill(accented ? Grundriss.bg : Grundriss.card))
            .overlay(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous)
                .strokeBorder(accented ? Grundriss.accent.opacity(0.35) : Grundriss.line, lineWidth: Grundriss.hairline))
            .shadow(color: .black.opacity(accented ? 0.05 : 0), radius: 8, y: 4)
            .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
    }
}

/// Haarlinie über die ganze Breite.
struct Hairline: View {
    var color: Color = Grundriss.line
    var body: some View {
        Rectangle().fill(color).frame(height: Grundriss.hairline).accessibilityHidden(true)
    }
}

/// Kleine graue Überschrift über einem Abschnitt.
struct SectionLabel: View {
    let text: String
    var color: Color = Grundriss.mute

    init(_ text: String, color: Color = Grundriss.mute) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text)
            .font(Grundriss.noteStrong)
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Fortschritt als bemaßte Strecke: Grundlinie, Endstriche, gefüllter Akzentteil, darüber links und rechts Maße.
struct Masskette: View {
    /// 0 bis 1; Werte darüber oder darunter werden begrenzt.
    let progress: Double
    var leading: String = ""
    var trailing: String = ""

    private var clamped: Double { progress.isFinite ? min(max(progress, 0), 1) : 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if !leading.isEmpty || !trailing.isEmpty {
                AdaptiveRow(spacing: 8) {
                    Text(leading)
                        .foregroundStyle(Grundriss.ink)
                    Spacer(minLength: 0)
                    Text(trailing)
                        .foregroundStyle(Grundriss.mute)
                        .multilineTextAlignment(.trailing)
                }
                .font(Grundriss.label)
            }
            MasskettenLinie(progress: clamped)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([leading, trailing].filter { !$0.isEmpty }.joined(separator: ", "))
        .accessibilityValue("\(Int((clamped * 100).rounded())) %")
    }
}

private struct MasskettenLinie: View {
    let progress: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Grundriss.card)
                    .overlay(Capsule().strokeBorder(Grundriss.line, lineWidth: Grundriss.hairline))
                if progress > 0 {
                    Capsule().fill(Grundriss.accentFill)
                        .frame(width: max(8, geo.size.width * CGFloat(progress)))
                }
            }
        }
        .frame(height: 8)
        .accessibilityHidden(true)
    }
}

/// Großer Titel, auf Wunsch mit kleinem Etikett darüber.
struct GrundrissTitle: View {
    let title: String
    var label: String?
    var font: Font = Grundriss.title

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let label { SectionLabel(label) }
            Text(title)
                .font(font)
                .foregroundStyle(Grundriss.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
    }
}

/// Breiter Pillen-Knopf in Ultramarin.
struct GrundrissButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 8) {
            configuration.label
                .font(Grundriss.strong)
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(isEnabled ? Grundriss.onAccent : Grundriss.mute)
        .padding(.horizontal, 22)
        .frame(maxWidth: .infinity, minHeight: 54)
        .padding(.vertical, 4)
        .background(Capsule().fill(isEnabled ? Grundriss.accentFill : Grundriss.disabled))
        .contentShape(Capsule())
        .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

/// Zweiter Knopf: Pille mit feiner Linie, dunkle Schrift, keine Fläche.
struct GrundrissOutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Grundriss.strong)
            .foregroundStyle(Grundriss.ink)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 48)
            .overlay(Capsule().strokeBorder(Grundriss.line, lineWidth: 1.5))
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

extension ButtonStyle where Self == GrundrissButtonStyle {
    static var grundriss: GrundrissButtonStyle { GrundrissButtonStyle() }
}

extension ButtonStyle where Self == GrundrissOutlineButtonStyle {
    static var grundrissOutline: GrundrissOutlineButtonStyle { GrundrissOutlineButtonStyle() }
}

/// Budget eines Raums: selbst eingetragene Ausgaben gegen das gewählte Budget, darunter, was noch offen ist.
struct BudgetMasskette: View {
    let room: SavedRoom

    var body: some View {
        let open = room.openCost
        VStack(alignment: .leading, spacing: 6) {
            if room.budget > 0 {
                Masskette(progress: Double(room.paidTotal) / Double(room.budget),
                          leading: T("budget.spent", room.paidTotal.euro),
                          trailing: T("budget.of", room.budget.euro))
            } else {
                Text(T("budget.spent", room.paidTotal.euro)).font(Grundriss.label).foregroundStyle(Grundriss.ink)
            }
            if open.max > 0 {
                Text(T("budget.open.est", InteriorProposal.rangeText(open.min, open.max)))
                    .font(Grundriss.label).foregroundStyle(Grundriss.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if room.budget > 0, room.paidTotal > room.budget {
                Text(T("budget.over", (room.paidTotal - room.budget).euro))
                    .font(Grundriss.noteStrong).foregroundStyle(Grundriss.warn)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Nebeneinander, bei den Bedienungshilfe-Größen untereinander, damit kein Wort mitten im Wort umbricht.
struct AdaptiveRow<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var size
    var alignment: VerticalAlignment = .firstTextBaseline
    var spacing: CGFloat = 12
    @ViewBuilder let content: () -> Content

    var body: some View {
        if size.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 6) { content() }
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: alignment, spacing: spacing) { content() }
        }
    }
}

extension View {
    /// Seite ohne Titelleiste: Inhalt läuft beim Rollen nicht unter Uhr und Statusleiste.
    func statusBarShield() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Grundriss.bg, ignoresSafeAreaEdges: .top)
        }
    }
}
