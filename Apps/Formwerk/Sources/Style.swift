import SwiftUI
import UIKit
import PhotoCore

/// Farben der App: Weiß und Schwarz, dazu Blau nur für die Stellen, die seit dem ersten Foto breiter sind.
/// Knöpfe, Leiste und Schalter sind schwarz (dunkel: hell). Blau heißt immer „breiter“, schmaler ist schraffiert.
enum Ink {
    static let ground = dynamic(0xFFFFFF, 0x0B0B0F)
    static let text = dynamic(0x0E1116, 0xF3F4F7)
    /// Schrift auf schwarzen Knöpfen.
    static let onText = dynamic(0xFFFFFF, 0x0E1116)
    static let sub = dynamic(0x5A6170, 0xA3A9B8)
    static let hair = dynamic(0xE6E9EF, 0x262934)
    /// Stille Fläche: zweiter Knopf, Schließen-Kreis.
    static let soft = dynamic(0xF1F3F7, 0x1B1D25)
    /// Körperfläche hinter der Linie.
    static let body = dynamic(0xF3F5F9, 0x17181F)
    /// Körperfläche der großen Figur auf der neuen Startseite: kräftiger, damit sie als Körper steht und nicht als leerer Umriss.
    static let figure = dynamic(0xDCE2EB, 0x2A2E3A)
    /// Erste Körperlinie, offene Kreise.
    static let lineOld = dynamic(0xA4ACBB, 0x626A7C)
    static let gap = dynamic(0x3D3DF5, 0x7C7CFF)
    static let gapText = dynamic(0x3D3DF5, 0x9A9AFF)

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
        })
    }
}

/// Große Zahl, eine Zeile, schrumpft statt abzuschneiden.
struct BigFigure: View {
    let text: String
    @ScaledMetric private var size: CGFloat

    private let limit: CGFloat
    private let weight: Font.Weight

    init(_ text: String, size: CGFloat = 64, weight: Font.Weight = .medium) {
        self.text = text
        self.weight = weight
        limit = max(96, size * 1.2)
        _size = ScaledMetric(wrappedValue: size, relativeTo: .largeTitle)
    }

    var body: some View {
        Text(text)
            .font(.system(size: min(size, limit), weight: weight))
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.45)
            .foregroundStyle(Ink.text)
    }
}

/// Knöpfe als Pille, 56 hoch: schwarz für das Wichtigste, hellgrau für das Zweite.
struct FormMainButton: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    var soft = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .foregroundStyle(!isEnabled ? Ink.sub : soft ? Ink.text : Ink.onText)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(!isEnabled ? Ink.hair : soft ? Ink.soft : Ink.text, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.8 : 1)
            // Darüber zerfielen auch kurze Wörter in Stücke; gut doppelt so groß wie normal bleibt der Knopf trotzdem.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

/// Alles andere: Text ohne Fläche, mindestens 44 hoch.
struct FormTextButton: ButtonStyle {
    var quiet = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(quiet ? .regular : .semibold))
            .foregroundStyle(quiet ? Ink.sub : Ink.text)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Schwarzer Schalter. Im Dunkeln ist die Fläche hell, darum wird dort der Knopf dunkel (der von iOS bliebe weiß auf weiß).
struct FormToggle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack(spacing: 12) {
                configuration.label.multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Capsule()
                    .fill(configuration.isOn ? Ink.text : Ink.hair)
                    .frame(width: 51, height: 31)
                    .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                        Circle().fill(configuration.isOn ? Ink.onText : Color.white).padding(2)
                            .shadow(color: .black.opacity(0.15), radius: 1.5, y: 1)
                    }
                    .animation(.easeOut(duration: 0.18), value: configuration.isOn)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation { Toggle(isOn: configuration.$isOn) { configuration.label }.toggleStyle(.switch) }
    }
}

extension ToggleStyle where Self == FormToggle {
    static var form: FormToggle { FormToggle() }
}

/// Runder Knopf zum Schließen.
struct CloseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Ink.text)
                .frame(width: 44, height: 44)
                .background(Ink.soft, in: Circle())
        }
        .accessibilityLabel(T("common.close"))
    }
}

extension ButtonStyle where Self == FormMainButton {
    static var formMain: FormMainButton { FormMainButton() }
    static var formSoft: FormMainButton { FormMainButton(soft: true) }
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
        Text(title).font(.title3.weight(.semibold)).foregroundStyle(Ink.text).accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder private var note: some View {
        if let trailing { Text(trailing).font(.subheadline).foregroundStyle(Ink.sub) }
    }
}

enum FormLayout {
    static let margin: CGFloat = 24
}

/// Große Überschrift einer Seite.
struct PageTitle: View {
    let text: String
    /// Kleiner auf niedrigen Geräten, wo darunter viel Platz finden muss.
    private let isCompact: Bool

    init(_ text: String, isCompact: Bool = false) {
        self.text = text
        self.isCompact = isCompact
    }

    var body: some View {
        let font: Font = isCompact ? .title : .largeTitle
        Text(text)
            .font(font.weight(.semibold))
            .tracking(-0.5)
            .foregroundStyle(Ink.text)
            .minimumScaleFactor(0.7)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Seite mit Titel und scrollendem Inhalt.
struct FormPage<Content: View>: View {
    /// `nil` = die Seite bringt ihre Überschrift selbst mit (Start).
    let title: String?
    /// Sichtbare Höhe der Seite, von außen gemessen; `nil` = ohne Rücksicht auf den unteren Rand.
    var fold: CGFloat?
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            FoldStack(fold: fold.map { $0 - 9 - FoldStack.edge } ?? 0, spacing: 20) {
                if let title {
                    PageTitle(title)
                }
                content
            }
            .frame(maxWidth: 640, alignment: .leading)
            .padding(.horizontal, FormLayout.margin)
            .padding(.top, 9)
            .padding(.bottom, 32)
            .frame(maxWidth: .infinity)
        }
        .background(Ink.ground.ignoresSafeArea())
        .coversStatusBar()
    }
}

/// Untereinander wie `VStack`, linksbündig. Ein Block, der über den unteren Bildrand liefe, beginnt erst darunter: So steht beim Öffnen
/// keine angeschnittene oder halb verblasste Zeile über Leiste oder Knopf. Der Rand kommt fest von außen; hier misst sich nichts selbst.
struct FoldStack: Layout {
    /// Höhe des Auslaufs über festen Knöpfen (`softEdge`).
    static let edge: CGFloat = 28

    /// Unterer Rand in den Maßen dieser Fläche; 0 = keiner.
    var fold: CGFloat = 0
    var spacing: CGFloat = 20

    struct Gap: LayoutValueKey {
        static let defaultValue: CGFloat? = nil
    }

    /// Oberkanten aller Blöcke und die Gesamthöhe. `gaps`: Abstand jedes Blocks zum vorigen.
    static func tops(heights: [CGFloat], gaps: [CGFloat], fold: CGFloat) -> (tops: [CGFloat], height: CGFloat) {
        var tops: [CGFloat] = []
        var bottom: CGFloat = 0
        for index in heights.indices {
            let height = heights[index]
            var top: CGFloat = index == 0 ? 0 : bottom + gaps[index]
            let isCut = top < fold && top + height > fold
            // Große Blöcke (Figur, Foto) bleiben stehen: Sie wegzuschieben ließe die Seite leer aussehen.
            if isCut, index > 0, height < fold * 0.6 { top = fold + edge }
            tops.append(top)
            bottom = top + height
        }
        return (tops, bottom)
    }

    private func arranged(_ width: CGFloat?, _ subviews: Subviews) -> (tops: [CGFloat], height: CGFloat) {
        let proposal = ProposedViewSize(width: width, height: nil)
        let heights: [CGFloat] = subviews.map { $0.sizeThatFits(proposal).height }
        let gaps: [CGFloat] = subviews.map { $0[Gap.self] ?? spacing }
        return Self.tops(heights: heights, gaps: gaps, fold: fold)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let height = arranged(proposal.width, subviews).height
        if let width = proposal.width, width.isFinite { return CGSize(width: width, height: height) }
        let widths: [CGFloat] = subviews.map { $0.sizeThatFits(.unspecified).width }
        return CGSize(width: widths.max() ?? 0, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops = arranged(bounds.width, subviews).tops
        let size = ProposedViewSize(width: bounds.width, height: nil)
        for index in subviews.indices {
            let spot = CGPoint(x: bounds.minX, y: bounds.minY + tops[index])
            subviews[index].place(at: spot, anchor: .topLeading, proposal: size)
        }
    }
}

extension View {
    /// Eigener Abstand zum Block darüber in einem `FoldStack`.
    func foldGap(_ gap: CGFloat) -> some View { layoutValue(key: FoldStack.Gap.self, value: gap) }

    /// Über festen Knöpfen läuft der Inhalt weich aus, statt mitten in einer Zeile zu enden.
    /// `isFirm` = feine Linie statt Auslauf, wo sonst eine halb verblasste Textzeile stehen bliebe.
    func softEdge(isFirm: Bool = false) -> some View {
        overlay(alignment: .top) {
            if isFirm {
                Hairline()
            } else {
                LinearGradient(colors: [Ink.ground.opacity(0), Ink.ground], startPoint: .top, endPoint: .bottom)
                    .frame(height: 28)
                    .offset(y: -28)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }

    /// Beim Scrollen läuft kein Text unter Uhrzeit und Akku durch.
    func coversStatusBar() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Ink.ground, ignoresSafeAreaEdges: .top).allowsHitTesting(false)
        }
    }
}
