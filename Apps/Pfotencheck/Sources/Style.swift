import SwiftUI
import UIKit
import PhotoCore

/// Farben: Papierweiß, ein zartes Blau als Boden für das Tier, dunkles Tintenblau für Schrift und Linie, ein kräftiges Blau für Aktionen.
/// Farbe trägt sonst nur die Dringlichkeit, immer als Punkt neben dem Wort.
enum Palette {
    static let page = dynamic(0xFFFFFF, 0x0B1622)
    static let field = dynamic(0xEFF6FD, 0x14273B)
    static let ink = dynamic(0x10233A, 0xEAF2FB)
    static let muted = dynamic(0x56677C, 0xA3B4C6)
    static let line = dynamic(0xDCE6F0, 0x25394E)
    static let action = dynamic(0x1467C8, 0x7DB8FF)
    static let onAction = dynamic(0xFFFFFF, 0x0B1622)
    static let alarm = dynamic(0xCC2B2B, 0xFF8A83)
    static let onAlarm = dynamic(0xFFFFFF, 0x2A0A08)

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: uiDynamic(light, dark))
    }

    static func uiDynamic(_ light: UInt32, _ dark: UInt32) -> UIColor {
        UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        }
    }
}

enum AppFont {
    static func rounded(_ style: Font.TextStyle, _ weight: Font.Weight = .regular) -> Font {
        .system(style, design: .rounded, weight: weight)
    }
    static let body = rounded(.body)
    static let strong = rounded(.body, .semibold)
    static let small = rounded(.subheadline)
    static let title = rounded(.title, .bold)
    static let section = rounded(.title3, .bold)
}

extension Urgency {
    var color: Color {
        switch self {
        case .emergency: return Palette.dynamic(0xCC2B2B, 0xFF6F68)
        case .today: return Palette.dynamic(0xE0620D, 0xFF9145)
        case .soon: return Palette.dynamic(0xD08A00, 0xF0B02E)
        case .watch: return Palette.dynamic(0x1E9E57, 0x46C782)
        }
    }

    var title: String { T("urgency.\(rawValue)") }
    var short: String { T("urgency.\(rawValue).short") }
    var advice: String { T("urgency.\(rawValue).advice") }
}

extension Coat {
    var color: Color {
        switch self {
        case .white: return Palette.dynamic(0xFFFFFF, 0xF4F7FA)
        case .cream: return Color(hex: 0xF3E3C8)
        case .ginger: return Color(hex: 0xE3A567)
        case .brown: return Color(hex: 0x8E5E41)
        case .grey: return Color(hex: 0xAEB6BF)
        case .black: return Color(hex: 0x3B414B)
        }
    }
    /// Striche auf dem Fell.
    var detail: Color { isDark ? Color.white : Color(hex: 0x10233A) }
}

/// Punkt in der Farbe der Dringlichkeit; das Wort steht immer daneben.
struct UrgencyDot: View {
    let level: Urgency
    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 12

    var body: some View {
        Circle().fill(level.color).frame(width: size, height: size).accessibilityHidden(true)
    }
}

/// Zeile mit Punkt, dessen Höhe zur ersten Textzeile passt.
struct DotLine: View {
    let level: Urgency
    let text: String
    var font: Font = AppFont.strong

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 9) {
            UrgencyDot(level: level)
            Text(text).font(font).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct Hairline: View {
    var body: some View { Rectangle().fill(Palette.line).frame(height: 1).accessibilityHidden(true) }
}

/// Zeile einer Liste: Titel, Zusatz, Pfeil. Oben eine feine Linie, keine Karte.
struct LinkRow: View {
    let title: String
    var detail: String?
    var chevron = true

    var body: some View {
        VStack(spacing: 0) {
            Hairline()
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(AppFont.strong).foregroundStyle(Palette.ink)
                    if let detail, !detail.isEmpty {
                        Text(detail).font(AppFont.small).foregroundStyle(Palette.muted)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if chevron {
                    Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
                        .accessibilityHidden(true)
                }
            }
            .padding(.vertical, 15)
            .contentShape(Rectangle())
        }
    }
}

/// Abschnitt im Text: kleine Überschrift, darunter Inhalt.
struct TextSection<Content: View>: View {
    let title: String
    var tint: Color = Palette.ink
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title).font(AppFont.rounded(.subheadline, .bold)).foregroundStyle(tint)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Sätze untereinander, ohne Aufzählungszeichen.
struct Sentences: View {
    let items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                Text(item).font(AppFont.body).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Auswahl als Wörter: gewählt dunkel gefüllt, sonst zartes Blau.
struct WordChip: View {
    let title: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            Text(title)
                .font(AppFont.rounded(.callout, selected ? .semibold : .medium))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(selected ? Palette.page : Palette.ink)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .frame(minHeight: 44)
                .background(selected ? Palette.ink : Palette.field, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct WordOption: Identifiable {
    let id: String
    let title: String
}

/// Eine Frage mit wenigen Antworten zum Antippen.
struct WordQuestion: View {
    let title: String
    let options: [WordOption]
    @Binding var selection: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(AppFont.section).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            FlowLayout(spacing: 8) {
                ForEach(options) { option in
                    WordChip(title: option.title, selected: selection == option.id) { selection = option.id }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Knopf für den Notfall: rot gefüllt oder mit rotem Rand.
struct AlarmButtonStyle: ButtonStyle {
    var filled = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.rounded(.title3, .bold))
            .multilineTextAlignment(.center)
            .foregroundStyle(filled ? Palette.onAlarm : Palette.alarm)
            .frame(maxWidth: .infinity, minHeight: 64)
            .padding(.horizontal, 18)
            .background(filled ? Palette.alarm : Color.clear, in: RoundedRectangle(cornerRadius: 32, style: .continuous))
            .overlay {
                if !filled { RoundedRectangle(cornerRadius: 32, style: .continuous).strokeBorder(Palette.alarm, lineWidth: 2) }
            }
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Textknopf in der Aktionsfarbe.
struct QuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.strong)
            .foregroundStyle(Palette.action)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

extension View {
    /// Seite der App; unter der Uhr liegt immer eine undurchsichtige Fläche.
    func paper(top: Color = Palette.page) -> some View {
        background(Palette.page.ignoresSafeArea())
            .overlay(alignment: .top) {
                Color.clear.frame(height: 1).background(top, ignoresSafeAreaEdges: .top).allowsHitTesting(false).accessibilityHidden(true)
            }
    }

    /// Fester Knopf am unteren Rand auf der Seitenfarbe.
    func bottomAction<Actions: View>(@ViewBuilder _ actions: () -> Actions) -> some View {
        let bar = VStack(spacing: 10) { actions() }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 10)
            .frame(maxWidth: .infinity)
            .background(Palette.page, ignoresSafeAreaEdges: .bottom)
        return safeAreaInset(edge: .bottom, spacing: 0) { bar }
    }
}
