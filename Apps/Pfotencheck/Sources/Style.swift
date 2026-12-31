import SwiftUI
import UIKit
import PhotoCore

/// Farben: Weiß, eine kühle helle Fläche hinter dem Tier, dunkles Tintenblau für Schrift, ein kräftiges Blau für Aktionen.
/// Farbe trägt sonst nur die Dringlichkeit, als Ring oder Punkt, und das Wort steht immer dabei. Rot ist nur für den Notfall da.
enum Palette {
    static let page = dynamic(0xFFFFFF, 0x0B1016)
    static let field = dynamic(0xF1F5F9, 0x18212C)
    /// Rand des Feldes hinter dem Tier; im Dunkeln heller als die Seite, sonst verschwindet dunkles Fell.
    static let stage = dynamic(0xF1F5F9, 0x1B2530)
    static let ink = dynamic(0x10233A, 0xEEF3F9)
    static let muted = dynamic(0x56677C, 0xA3B1C1)
    static let line = dynamic(0xE1E8F0, 0x24303D)
    static let action = dynamic(0x1467C8, 0x7DB8FF)
    static let onAction = dynamic(0xFFFFFF, 0x0B1622)
    static let alarm = dynamic(0xCC2B2B, 0xFF8A83)
    static let onAlarm = dynamic(0xFFFFFF, 0x2A0A08)
    /// Ring einer erledigten Stelle.
    static let done = Color(hex: 0x8796A8)

    /// Rand der Ringe: hell weiß, im Dunkeln gedämpft, damit er nicht leuchtet.
    static let rim = dynamic(0xFFFFFF, 0x4A5766)
    /// Schalter: überall dasselbe Blau.
    static let toggle = dynamic(0x1467C8, 0x3B82D6)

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
    static func text(_ style: Font.TextStyle, _ weight: Font.Weight = .regular) -> Font {
        .system(style, design: .default, weight: weight)
    }
    static let body = text(.body)
    static let strong = text(.body, .semibold)
    static let small = text(.subheadline)
    static let title = text(.title, .semibold)
    static let section = text(.title3, .semibold)
}

extension Urgency {
    var color: Color {
        switch self {
        case .emergency: return Palette.dynamic(0xCC2B2B, 0xFF6F68)
        case .today: return Palette.dynamic(0xE0620D, 0xFF9145)
        case .soon: return Palette.dynamic(0xE39A00, 0xF0B02E)
        case .noted, .unsure: return Palette.dynamic(0x6E7480, 0xA3A9B5)
        case .watch: return Palette.dynamic(0x1E9E57, 0x46C782)
        }
    }

    var title: String { T("urgency.\(rawValue)") }
    var short: String { T("urgency.\(rawValue).short") }
    /// Bleibt die Notiz offen, steht überall derselbe Satz.
    var advice: String { T(self == .unsure ? "urgency.noted.advice" : "urgency.\(rawValue).advice") }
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

/// Zeile einer Liste: Titel, rechts der Wert, Pfeil. Oben eine feine Linie, keine Karte. Bei großer Schrift steht der Wert darunter.
struct LinkRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    var value = ""
    /// Zweite Zeile unter dem Titel.
    var detail = ""
    var minHeight: CGFloat = 50

    var body: some View {
        VStack(spacing: 0) {
            Hairline()
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(AppFont.text(.body, .medium)).foregroundStyle(Palette.ink)
                    if !detail.isEmpty { Text(detail).font(AppFont.small).foregroundStyle(Palette.muted) }
                    if typeSize.isAccessibilitySize, !value.isEmpty { Text(value).font(AppFont.body).foregroundStyle(Palette.muted) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .layoutPriority(1)
                Spacer(minLength: 0)
                if !typeSize.isAccessibilitySize, !value.isEmpty {
                    Text(value).font(AppFont.body).foregroundStyle(Palette.muted).lineLimit(2).multilineTextAlignment(.trailing)
                }
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 8)
            .frame(minHeight: minHeight)
            .contentShape(Rectangle())
        }
        .accessibilityElement(children: .combine)
    }
}

/// Abschnitt im Text: kleine Überschrift, darunter Inhalt.
struct TextSection<Content: View>: View {
    let title: String
    var tint: Color = Palette.ink
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title).font(AppFont.strong).foregroundStyle(tint)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Zeile zum Aufklappen für Gründe und Einzelheiten. Warnungen und Ratschläge stehen immer offen da, nie hier drin.
struct FoldRow<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content
    @State private var isOpen = false

    var body: some View {
        VStack(spacing: 0) {
            Hairline()
            DisclosureGroup(isExpanded: $isOpen) {
                VStack(alignment: .leading, spacing: 8) { content() }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 14)
            } label: {
                Text(title).font(AppFont.text(.body, .medium)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 50)
            }
            .tint(Palette.muted)
        }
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

/// Der Ring als Auswahl: gewählt blau, sonst eine feine graue Linie. Im Fragebogen und auf der Bezahlseite gleich.
struct ChoiceRing: View {
    let isOn: Bool

    var body: some View {
        Circle()
            .strokeBorder(isOn ? Palette.action : Palette.done, lineWidth: isOn ? 7 : 1.5)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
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
                .font(AppFont.text(.callout, selected ? .semibold : .medium))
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
    var detail = ""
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

/// Knopf für den Notfall. Rot gefüllt ist nur der Anruf, alles andere daneben bleibt ruhig.
struct AlarmButtonStyle: ButtonStyle {
    var filled = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.text(filled ? .title3 : .body, .semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(filled ? Palette.onAlarm : Palette.ink)
            .padding(.vertical, 8)
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, minHeight: filled ? 64 : 54)
            .background(filled ? Palette.alarm : Palette.field, in: RoundedRectangle(cornerRadius: filled ? 32 : 27, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Zweiter Knopf: helle Fläche, dunkle Schrift.
struct SoftButtonStyle: ButtonStyle {
    /// Klein und in einer Reihe gleich hoch.
    var isSmall = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(isSmall ? AppFont.text(.subheadline, .semibold) : AppFont.strong)
            .multilineTextAlignment(.center)
            .foregroundStyle(Palette.ink)
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: isSmall ? 44 : 50, maxHeight: isSmall ? .infinity : nil)
            .background(Palette.field, in: RoundedRectangle(cornerRadius: 27, style: .continuous))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// Runder Knopf mit einem Zeichen, z. B. Schließen.
struct RoundButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44)
                .background(Palette.field, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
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

/// Bei großer Schrift bricht eine Zeile nur zwischen Wörtern um („Tierarzt“, nie „Tier-arzt“); für lange Wörter wird die Schrift etwas kleiner.
enum WholeWords {
    /// Größte Schrift, bei der das längste Wort in eine Zeile passt. `nil`: passt nie, dann darf getrennt werden.
    static func limit(_ text: String, isTitle: Bool) -> DynamicTypeSize? {
        let longest: Int = text.split(whereSeparator: \.isWhitespace).map(\.count).max() ?? 0
        let steps: [(letters: Int, size: DynamicTypeSize)] = isTitle
            ? [(11, .accessibility3), (13, .accessibility2), (15, .accessibility1)]
            : [(11, .accessibility5), (13, .accessibility4), (15, .accessibility3), (18, .accessibility2), (21, .accessibility1)]
        return steps.first { longest <= $0.letters }?.size
    }
}

extension View {
    func wholeWords(_ text: String, isTitle: Bool = false) -> some View {
        let limit = WholeWords.limit(text, isTitle: isTitle)
        let fallback: DynamicTypeSize = isTitle ? .accessibility3 : .accessibility5
        return typesettingLanguage(Locale.Language(identifier: "und"), isEnabled: limit != nil)
            .dynamicTypeSize(...(limit ?? fallback))
    }

    /// Seite der App; unter der Uhr liegt immer eine undurchsichtige Fläche.
    func paper(top: Color = Palette.page) -> some View {
        background(Palette.page.ignoresSafeArea())
            .overlay(alignment: .top) {
                Color.clear.frame(height: 1).background(top, ignoresSafeAreaEdges: .top).allowsHitTesting(false).accessibilityHidden(true)
            }
    }

    /// Über einer festen Fläche läuft der Inhalt weich aus, statt mitten in einer Zeile zu enden.
    func softEdge(_ height: CGFloat = 18) -> some View {
        overlay(alignment: .top) {
            LinearGradient(colors: [Palette.page.opacity(0), Palette.page], startPoint: .top, endPoint: .bottom)
                .frame(height: height)
                .offset(y: -height)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// Schließen-Knopf oben links in einem Blatt, bleibt beim Rollen stehen.
    func closeBar(_ label: String, action: @escaping () -> Void) -> some View {
        safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                RoundButton(symbol: "xmark", label: label, action: action)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 24)
            .padding(.top, 14)
            .padding(.bottom, 6)
            .background(Palette.page)
        }
    }

    /// Hinter der schwebenden Tab-Leiste liegt die Seitenfarbe, damit kein Text durch sie hindurchscheint.
    func quietTabBar() -> some View {
        overlay(alignment: .bottom) {
            Color.clear.frame(height: 1).background(Palette.page, ignoresSafeAreaEdges: .bottom).softEdge(9)
                .allowsHitTesting(false).accessibilityHidden(true)
        }
    }

    /// Fester Knopf am unteren Rand auf der Seitenfarbe. `edge`: So hoch läuft der Inhalt darüber weich aus.
    func bottomAction<Actions: View>(when shown: Bool = true, edge: CGFloat = 18, @ViewBuilder _ actions: () -> Actions) -> some View {
        let bar = VStack(spacing: 6) { actions() }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 10)
            .frame(maxWidth: .infinity)
            .multilineTextAlignment(.center)
            .background(Palette.page, ignoresSafeAreaEdges: .bottom)
            .softEdge(edge)
        return safeAreaInset(edge: .bottom, spacing: 0) { if shown { bar } }
    }
}

// MARK: Seiten auf kleinen iPhones

/// Stapelt Blöcke untereinander. Was im ersten Ausschnitt nicht mehr ganz Platz hat, beginnt erst darunter: Keine Zeile steht halb
/// abgeschnitten über einem festen Knopf. Passt alles, ist es ein gewöhnlicher Stapel.
struct WholeBlocks: Layout {
    /// Höhe des sichtbaren Ausschnitts.
    let viewport: CGFloat

    /// Obere Kanten der Blöcke und die ganze Höhe.
    static func tops(_ heights: [CGFloat], viewport: CGFloat) -> (tops: [CGFloat], total: CGFloat) {
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for height in heights {
            // Ein Block, der höher ist als der ganze Ausschnitt, ließe sich nirgends ganz zeigen.
            let isCut = y > 0 && y < viewport && y + height > viewport + 0.5
            if isCut && height <= viewport { y = viewport }
            tops.append(y)
            y += height
        }
        return (tops, y)
    }

    private func heights(_ subviews: Subviews, width: CGFloat?) -> [CGFloat] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let width: CGFloat = proposal.width ?? ideal
        return CGSize(width: width, height: Self.tops(heights(subviews, width: width), viewport: viewport).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops = Self.tops(heights(subviews, width: bounds.width), viewport: viewport).tops
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + tops[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }
}

/// Rollt nur, wenn nicht alles passt, und zeigt im ersten Ausschnitt nur ganze Blöcke.
struct WholeBlocksScroll<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                WholeBlocks(viewport: geo.size.height) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicatorsFlash(onAppear: true)
        }
    }
}
