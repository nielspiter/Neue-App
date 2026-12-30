import SwiftUI
import UIKit

/// Farben von Haarbild: weiße Seite, fast schwarze Schrift. Hellblau heißt genau eins: Hier beginnt das neueste Foto.
/// Nie Knopf, nie Warnung.
enum Ink {
    static let page = shade(0xFFFFFF, 0x0F1013)
    static let sheet = shade(0xFFFFFF, 0x0F1013)
    static let text = shade(0x17181C, 0xF2F3F5)
    static let muted = shade(0x5C626B, 0xA9AEB7)
    /// Beispieltext in leeren Feldern, auf der Seite mindestens 4,5:1.
    static let placeholder = shade(0x6B7280, 0x8A909B)
    static let line = shade(0xE3E6EB, 0x2A2D33)
    static let soft = shade(0xF1F3F6, 0x1E2025)
    /// Platz für ein Foto, das es noch nicht gibt.
    static let slot = shade(0xEEF1F5, 0x1B1D22)
    /// Ring eines leeren Kreises.
    static let quiet = shade(0x858B95, 0x7D838E)
    static let button = shade(0x17181C, 0xF2F3F5)
    static let onButton = shade(0xFFFFFF, 0x17181C)
    /// Schalter: dunkel genug, dass der weiße Knopf darauf auch im Dunkelmodus zu sehen ist.
    static let toggle = shade(0x17181C, 0x7D838E)
    static let signal = shade(0x00A3E0, 0x3DBCEF)
    /// Zeichen auf dem weißen Grund runder Knöpfe über Fotos, hell wie dunkel gleich.
    static let onWhite = Color(red: 0.09, green: 0.094, blue: 0.11)

    /// Seitenrand.
    static let margin: CGFloat = 20

    private static func shade(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? uiColor(dark) : uiColor(light) })
    }

    private static func uiColor(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

/// Hauptaussage einer Seite: groß und halbfett. Wächst mit der Schriftgröße, aber nur so weit, dass Wörter ganz bleiben.
private struct Headline: ViewModifier {
    var base: CGFloat = 34
    var limit: CGFloat = 46
    @ScaledMetric(relativeTo: .largeTitle) private var scale: CGFloat = 1

    func body(content: Content) -> some View {
        content
            .font(.system(size: min(base * scale, limit), weight: .semibold))
            .tracking(-0.7)
            .minimumScaleFactor(0.7)
            .foregroundStyle(Ink.text)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

private struct SectionTitle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.title3.weight(.semibold))
            .foregroundStyle(Ink.text)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

extension View {
    func headline(_ base: CGFloat = 34, limit: CGFloat = 46) -> some View { modifier(Headline(base: base, limit: limit)) }
    func sectionTitle() -> some View { modifier(SectionTitle()) }

    /// Seitenfarbe auch hinter Uhr und Statusleiste, damit gescrollter Inhalt nicht hineinläuft.
    func inkPage(_ color: Color = Ink.page) -> some View {
        background(color.ignoresSafeArea())
            .overlay(alignment: .top) {
                Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top)
            }
    }
}

extension View {
    /// Über festen Knöpfen läuft der Inhalt weich aus, statt mitten in einer Zeile zu enden.
    func softEdge() -> some View {
        overlay(alignment: .top) {
            LinearGradient(colors: [Ink.page.opacity(0), Ink.page], startPoint: .top, endPoint: .bottom)
                .frame(height: 24)
                .offset(y: -24)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

/// Senkrechte Seite, deren erstes Bild mit einer ganzen Zeile endet: Was am unteren Rand (`fold`) mitten im Text abgeschnitten
/// wäre, beginnt erst darunter. Mehr als `maxGap` Luft entsteht dabei nie; dann läuft der Inhalt (ein Foto) einfach weiter.
struct PageStack: Layout {
    /// Höhe des ersten Bildes ab der Oberkante dieser Seite; `nil` = einfach untereinander.
    var fold: CGFloat?
    var maxGap: CGFloat = 96

    /// Obere Kanten der Teile und die ganze Höhe.
    static func tops(heights: [CGFloat], fold: CGFloat?, maxGap: CGFloat) -> (tops: [CGFloat], total: CGFloat) {
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for height in heights {
            if let fold, height > 0, y < fold, y + height > fold - 6, fold - y <= maxGap { y = fold }
            tops.append(y)
            y += height
        }
        return (tops, y)
    }

    private func heights(_ subviews: Subviews, width: CGFloat) -> [CGFloat] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        return CGSize(width: width, height: Self.tops(heights: heights(subviews, width: width), fold: fold, maxGap: maxGap).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops = Self.tops(heights: heights(subviews, width: bounds.width), fold: fold, maxGap: maxGap).tops
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + tops[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }
}

/// Großer Knopf, einer je Seite.
struct InkButton: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(isEnabled ? Ink.onButton : Ink.muted)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(isEnabled ? Ink.button : Ink.soft, in: RoundedRectangle(cornerRadius: 27, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Ruhiger Text-Knopf mit voller Tippfläche.
struct InkTextButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .foregroundStyle(Ink.text)
            .multilineTextAlignment(.center)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

struct Hairline: View {
    var body: some View { Rectangle().fill(Ink.line).frame(height: 1).accessibilityHidden(true) }
}

/// Zeile mit Bezeichnung links und Wert rechts; passt beides nicht nebeneinander, steht der Wert darunter.
struct PairRow: View {
    let title: String
    let value: String
    var line = true
    /// Bezeichnung halbfett.
    var strong = false
    /// Wert immer unter der Bezeichnung, damit gleiche Zeilen untereinander gleich aussehen.
    var stacked = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if line { Hairline() }
            ViewThatFits(in: .horizontal) {
                if !stacked {
                    HStack(alignment: .firstTextBaseline, spacing: 16) {
                        Text(title).fontWeight(strong ? .semibold : .regular).foregroundStyle(Ink.text).lineLimit(1)
                        Spacer(minLength: 8)
                        Text(value).foregroundStyle(Ink.muted).lineLimit(1)
                    }
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).fontWeight(strong ? .semibold : .regular).foregroundStyle(Ink.text)
                    Text(value).foregroundStyle(Ink.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(.body)
            .padding(.vertical, line ? 14 : 2)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Zeile, die etwas öffnet, auf Wunsch mit einem Wert rechts. Passt beides nicht nebeneinander, steht der Wert darunter.
struct LinkRow: View {
    let title: String
    var value: String?
    var symbol = "chevron.right"
    /// Obere Linie; die erste Zeile unter einem Bild braucht keine.
    var line = true

    var body: some View {
        VStack(spacing: 0) {
            if line { Hairline() }
            HStack(spacing: 12) {
                if let value {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 12) {
                            name.lineLimit(1)
                            Spacer(minLength: 8)
                            Text(value).foregroundStyle(Ink.muted).lineLimit(1)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            name
                            Text(value).foregroundStyle(Ink.muted)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                } else {
                    name.fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 8)
                }
                Image(systemName: symbol).font(.footnote.weight(.semibold)).foregroundStyle(Ink.muted)
                    .accessibilityHidden(true)
            }
            .font(.body)
            .multilineTextAlignment(.leading)
            .padding(.vertical, 12)
            .frame(minHeight: 51)
            .contentShape(Rectangle())
        }
    }

    private var name: some View { Text(title).foregroundStyle(Ink.text) }
}

/// Runder Knopf mit Zeichen, 44 pt. `onPhoto`: weißer Grund mit Schatten wie der Griff der Naht,
/// damit er im dunklen Haar und auf heller Haut zu sehen ist.
struct RoundIcon: View {
    let symbol: String
    var onPhoto = false

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(onPhoto ? Ink.onWhite : Ink.text)
            .frame(width: 44, height: 44)
            .background {
                Circle().fill(onPhoto ? Color.white : Ink.soft)
                    .shadow(color: .black.opacity(onPhoto ? 0.35 : 0), radius: 6, y: 1)
            }
            .contentShape(Circle())
    }
}

/// Schließen-Kreuz mit voller Tippfläche.
struct CloseButton: View {
    var onPhoto = false
    let action: () -> Void

    var body: some View {
        Button(action: action) { RoundIcon(symbol: "xmark", onPhoto: onPhoto) }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
    }
}
