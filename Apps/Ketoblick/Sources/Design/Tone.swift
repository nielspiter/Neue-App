import SwiftUI
import UIKit
import PhotoCore

/// Farben der Dose und der Seiten (hell / dunkel). Eine Akzentfarbe: Aubergine.
enum Tone {
    static let accent = pair(0x5B2350, 0x8C4A80)
    /// Akzent für Schrift, auch auf dunklem Grund lesbar.
    static let ink = pair(0x5B2350, 0xD9A0CF)
    static let text = pair(0x17131A, 0xF5F3F7)
    static let mute = pair(0x66616C, 0xA9A4B0)
    /// Kleine Angaben in der neuen Gestaltung (Uhrzeit, Eiweiß, Fett): dunkler als `mute`, damit sie ohne Mühe zu lesen sind.
    static let quiet = pair(0x46414C, 0xCAC5D0)
    static let line = pair(0xEBEAEF, 0x2A2730)
    static let ground = pair(0xFFFFFF, 0x0E0D11)
    static let soft = pair(0xF4F3F7, 0x1D1B22)
    /// Gewählter Teil einer Auswahl-Leiste.
    static let raised = pair(0xFFFFFF, 0x3A3540)
    static let ring = pair(0xAAA5B2, 0x625D6B)

    // Dose
    static let rimTop = pair(0x73346A, 0xA35F97)
    static let wallTop = pair(0x3E1537, 0x43203C)
    static let wallBottom = pair(0x7E4075, 0xB477A8)
    static let floor = pair(0xF9F7FA, 0x1B191F)
    /// Fach ohne Foto: ruhiges Grau.
    static let tile = pair(0xE4E2E9, 0x37343D)
    /// Gefüllter Tag im Kalender und Beispielfläche ohne Namen.
    static let plain = pair(0xCFC4D0, 0x3A333D)
    /// Verlauf: was über der Tagesgrenze liegt. Helleres Aubergine, keine Warnfarbe.
    static let over = pair(0xAF82A7, 0xD9A0CF)
    static let innerShade = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(white: 0, alpha: 0.6)
            : UIColor(red: 60.0 / 255, green: 20.0 / 255, blue: 55.0 / 255, alpha: 0.22)
    })

    private static func pair(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light)) })
    }
}

enum Metric {
    static let margin: CGFloat = 20
    static let button: CGFloat = 54
}

/// Der eine Hauptknopf je Seite: volle Kapsel in Aubergine. Wächst mit der Schrift.
struct MainButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(isEnabled ? Color.white : Tone.text)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: Metric.button)
            .background(isEnabled ? Tone.accent : Tone.soft, in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(Capsule())
    }
}

/// Zweiter Knopf: helle Fläche, dunkle Schrift.
struct SoftButtonStyle: ButtonStyle {
    var fillsWidth = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(Tone.text)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, fillsWidth ? 14 : 19)
            .padding(.vertical, 8)
            .frame(maxWidth: fillsWidth ? CGFloat.infinity : nil, minHeight: Metric.button)
            .background(Tone.soft, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(Capsule())
    }
}

/// Dritter Knopf: nur Schrift in der Akzentfarbe.
struct TextButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(Tone.ink)
            .frame(maxWidth: .infinity, minHeight: 44)
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(Rectangle())
    }
}

/// Rundes Zeichen im Kopf einer Seite (44 pt).
struct RoundGlyph: View {
    let systemImage: String

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Tone.text)
            .frame(width: 44, height: 44)
            .background(Tone.soft, in: Circle())
            .contentShape(Circle())
    }
}

/// Seitentitel (34 pt, halbfett). Lange Wörter werden bei großer Schrift eher verkleinert als zerteilt.
struct PageTitle: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.largeTitle.weight(.semibold))
            .tracking(-0.6)
            .foregroundStyle(Tone.text)
            .lineLimit(3)
            .minimumScaleFactor(0.6)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

struct SectionTitle: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.title3.weight(.semibold))
            .foregroundStyle(Tone.text)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

struct Hairline: View {
    var body: some View { Rectangle().fill(Tone.line).frame(height: 1) }
}

/// Zeile: links Name und Nebentext, rechts der Wert. Bei großer Schrift steht der Wert darunter.
struct ValueRow<Trailing: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    private let title: String
    private let detail: String?
    /// Die Angabe darunter größer und dunkler (neue Gestaltung).
    private let isClear: Bool
    private let trailing: Trailing

    init(_ title: String, detail: String? = nil, isClear: Bool = false, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.detail = detail
        self.isClear = isClear
        self.trailing = trailing()
    }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 4) {
                    texts
                    trailing
                }
            } else {
                HStack(spacing: 12) {
                    texts
                    Spacer(minLength: 0)
                    trailing.layoutPriority(1)
                }
            }
        }
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title).font(.body).foregroundStyle(Tone.text)
            if let detail { Text(detail).font(isClear ? .subheadline : .footnote).foregroundStyle(isClear ? Tone.quiet : Tone.mute) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Auswahl-Leiste mit gleich breiten Teilen (44 pt). Bei großer Schrift stehen die Teile untereinander.
struct ChoiceBar<Value: Hashable>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let options: [Value]
    @Binding var selection: Value
    let title: (Value) -> String

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(spacing: 0) { parts }
            } else {
                HStack(spacing: 0) { parts }
            }
        }
        .padding(.horizontal, 3)
        .background(Tone.soft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var parts: some View {
        ForEach(options, id: \.self) { option in
            part(option, isOn: option == selection)
        }
    }

    private func part(_ option: Value, isOn: Bool) -> some View {
        Button {
            guard !isOn else { return }
            Haptics.tick()
            selection = option
        } label: {
            Text(title(option))
                .font(.subheadline.weight(isOn ? .semibold : .regular))
                .foregroundStyle(Tone.text)
                .lineLimit(typeSize.isAccessibilitySize ? 2 : 1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 4)
                .frame(maxWidth: .infinity, minHeight: 38)
                .background {
                    if isOn {
                        RoundedRectangle(cornerRadius: 11, style: .continuous)
                            .fill(Tone.raised)
                            .shadow(color: .black.opacity(0.12), radius: 2, y: 1)
                    }
                }
                // Tippfläche 44 pt: oben und unten bis an den Rand der Leiste.
                .padding(.vertical, 3)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Deckender Grund hinter der Menüleiste bis zum unteren Bildrand, darüber ein weicher Übergang.
private struct BottomGround: View {
    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: 1)
            .background(Tone.ground, ignoresSafeAreaEdges: .bottom)
            .overlay(alignment: .top) {
                LinearGradient(colors: [Tone.ground.opacity(0), Tone.ground], startPoint: .top, endPoint: .bottom)
                    .frame(height: 24)
                    .offset(y: -24)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

extension View {
    /// Seitengrund; Inhalt läuft beim Rollen nicht hinter der Uhr weiter.
    func pageGround() -> some View {
        background(Tone.ground.ignoresSafeArea())
            .overlay(alignment: .top) {
                Color.clear.frame(height: 1).background(Tone.ground, ignoresSafeAreaEdges: .top)
            }
    }

    /// Unterseite: Der Titel steht im Inhalt auf derselben Kante wie auf „Heute“, die Leiste zeigt nur „Zurück“.
    func subpage(_ title: String) -> some View {
        navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) { Color.clear.frame(width: 1, height: 1).accessibilityHidden(true) }
            }
    }

    /// Feste Knöpfe unten auf deckendem Grund, darüber läuft der Inhalt weich aus. `isFixed == false` = keine Leiste
    /// (große Schrift: dann stehen die Knöpfe im Inhalt und rollen mit).
    func bottomActions<Actions: View>(isFixed: Bool, @ViewBuilder _ actions: () -> Actions) -> some View {
        let content = actions()
        return safeAreaInset(edge: .bottom, spacing: 0) {
            if isFixed {
                content
                    .padding(.horizontal, Metric.margin)
                    .padding(.top, 6)
                    .padding(.bottom, 14)
                    .background(Tone.ground)
                    .overlay(alignment: .top) {
                        LinearGradient(colors: [Tone.ground.opacity(0), Tone.ground], startPoint: .top, endPoint: .bottom)
                            .frame(height: 24)
                            .offset(y: -24)
                            .allowsHitTesting(false)
                    }
            } else {
                BottomGround()
            }
        }
    }

    /// Seiten ohne feste Knöpfe: Zeilen laufen über der Menüleiste weich aus, statt hinter ihr durchzuscheinen.
    func bottomGround() -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) { BottomGround() }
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
            // Auch ein Block, der höher ist als der ganze Ausschnitt, beginnt erst darunter statt halb über dem festen Fuß.
            let isCut = y > 0 && y < viewport && y + height > viewport + 0.5
            if isCut { y = viewport }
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
