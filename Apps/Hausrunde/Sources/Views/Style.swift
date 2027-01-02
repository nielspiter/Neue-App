import SwiftUI
import UIKit
import PhotoCore

/// Zentrale Stil-Werte (Entwurf H2): weißer Grund ohne Karten, Zeilen mit Haarlinien, Schwarz als Hauptfarbe, große leichte Zahlen in Jost.
/// Reflexgrün (`flag`) heißt in der ganzen App nur Bestzeit: ihr Ring, ihr Punkt, die Lupe. „Schneller“ ist das dunkle Grün `ahead`.
enum S {
    private static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }

    static let bg = dyn(0xFFFFFF, 0x0B0B0F)
    static let ink = dyn(0x111318, 0xF2F4F7)
    static let sub = dyn(0x5F6673, 0xA3AAB6)
    /// Beschriftung, die im Laufen lesbar sein muss.
    static let near = dyn(0x3A414B, 0xC9D0D8)
    /// Haarlinie zwischen Zeilen.
    static let hair = dyn(0xE8EBEF, 0x2A2D34)
    static let ac = dyn(0x111318, 0xF2F4F7)
    static let onAc = dyn(0xFFFFFF, 0x0B0B0F)
    /// Reflexgrün: nur Bestzeit (Fläche und Linie, nie Schrift).
    static let flag = dyn(0xB8E600, 0xC8F031)
    /// Schrift auf Reflexgrün, hell und dunkel dieselbe.
    static let onFlag = dyn(0x111318, 0x111318)
    static let warn = dyn(0xC9372F, 0xFF6B70)
    static let ok = dyn(0x0F7F63, 0x3DD9A6)
    /// Hinter bzw. vor der eigenen Bestzeit (als Schrift mindestens 4,5:1, auch auf der leisen Fläche).
    static let behind = dyn(0xC9372F, 0xFF6B70)
    static let ahead = dyn(0x3E7D00, 0x4FD58A)
    /// Noch nicht gelaufener Teil der Runde.
    static let track = dyn(0xD9DFE4, 0x3A3E47)
    /// Punkte und Striche einer Runde, die es noch nicht gibt oder die nicht ganz gelaufen wurde.
    static let dash = dyn(0xB9C0C9, 0x5A616D)
    /// Punkte eines Abschnitts, der nicht verglichen wurde.
    static let unknown = dyn(0x7F8793, 0x858D99)
    /// Feiner Ring je Lauf um die Runde (`RingDrawing`).
    static let ring = dyn(0xAEB7C1, 0x5A626E)
    /// Kräftigerer Ring für je zehn ältere Läufe.
    static let tens = dyn(0x77808C, 0x9098A5)
    /// Kante um Reflexgrün, damit es auf Weiß nicht verschwindet (dunkel unnötig).
    static let flagEdge = dyn(0x5E7300, 0xC8F031)
    /// Vergangene Wochen im Wochenbild.
    static let past = dyn(0xAEB7C0, 0x5A6270)
    /// Leise Fläche: Kapseln, Auswahl, zweiter Knopf.
    static let tint = dyn(0xEEF1F4, 0x22242B)
    /// Schieber der Auswahl.
    static let slider = dyn(0xFFFFFF, 0x3A3E47)
    /// Schalter aus.
    static let off = dyn(0xC9CED6, 0x3A3E47)

    static let radius: CGFloat = 20

    // Schrift: Jost (moderne Grotesk, OFL). Große Zahlen leicht, Text normal bis halbfett.
    static func num(_ size: CGFloat, bold: Bool = true) -> Font {
        let name: String
        if size >= 40 { name = "Jost-Light" } else { name = bold ? "Jost-Medium" : "Jost-Regular" }
        return .custom(name, size: size, relativeTo: size > 40 ? .largeTitle : .title2)
    }
    static func head(_ size: CGFloat = 22) -> Font { 
        // Seitentitel wachsen wie Apples große Titel langsamer, sonst bricht „Hausrunden“ mitten im Wort.
        .custom("Jost-SemiBold", size: size, relativeTo: size >= 28 ? .largeTitle : .title2)
    }
    static func text(_ size: CGFloat = 16, weight: Font.Weight = .regular) -> Font {
        let name: String
        switch weight {
        case .bold, .heavy, .black: name = "Jost-SemiBold"
        case .semibold: name = "Jost-Medium"
        case .medium: name = "Jost-Medium"
        default: name = "Jost-Regular"
        }
        return .custom(name, size: size, relativeTo: size >= 17 ? .body : .subheadline)
    }
    /// Große leichte Zahl in Listen und Antworten.
    static func light(_ size: CGFloat) -> Font { .custom("Jost-Light", size: size, relativeTo: .title) }
    /// Feste Größe für den Aufzeichnen-Bildschirm bei sehr großer Schrift (dort bleibt alles auf einem Bildschirm).
    static func fixed(_ size: CGFloat, medium: Bool = false) -> Font { .custom(medium ? "Jost-Medium" : "Jost-Regular", fixedSize: size) }
    /// Kleine Zeile über Abschnitten.
    static let label = Font.custom("Jost-Medium", size: 13, relativeTo: .caption)
}

extension View {
    /// Hintergrund aller Bildschirme.
    func hrScreen() -> some View {
        background(S.bg.ignoresSafeArea())
    }

    /// Seite zum Rollen ohne Blatt darüber: Was nach oben hinausrollt, endet unter Uhr, Kamera-Insel und Akku auf der Grundfarbe. `-shotBottom` nur für Bildschirmfotos.
    func hrPage() -> some View {
        defaultScrollAnchor(DemoData.shot("shotBottom") == nil ? .top : .bottom)
            .overlay {
                GeometryReader { geo in
                    S.bg.frame(height: geo.safeAreaInsets.top).offset(y: -geo.safeAreaInsets.top)
                }
                .allowsHitTesting(false).accessibilityHidden(true)
            }
            .hrScreen()
    }

    /// Fester Knopf unten: Der Text darüber läuft weich aus, statt mitten im Buchstaben abgeschnitten zu werden.
    func hrFadeAbove() -> some View {
        background(S.bg)
            .overlay(alignment: .top) {
                LinearGradient(colors: [S.bg.opacity(0), S.bg], startPoint: .top, endPoint: .bottom)
                    .frame(height: 16).offset(y: -16).allowsHitTesting(false).accessibilityHidden(true)
            }
    }

    /// Jost bringt viel Luft über und unter der Zeile mit. `line`: Zeilenhöhe des Entwurfs für eine Zeile dieser Schriftgröße.
    func hrLine(_ size: CGFloat, _ line: CGFloat) -> some View { modifier(LineBox(size: size, line: line)) }
}

private struct LineBox: ViewModifier {
    @ScaledMetric private var cut: CGFloat

    init(size: CGFloat, line: CGFloat) {
        _cut = ScaledMetric(wrappedValue: (line - size * 1.445) / 2, relativeTo: size >= 28 ? .largeTitle : .body)
    }

    func body(content: Content) -> some View { content.padding(.vertical, cut) }
}

/// Haarlinie zwischen Zeilen.
struct Hairline: View {
    var body: some View { Rectangle().fill(S.hair).frame(height: 1).accessibilityHidden(true) }
}

/// Seitentitel.
struct PageTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        // Jede Zeile für sich: So gilt der enge Zeilenabstand auch bei einem Titel mit Umbruch.
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(text.components(separatedBy: "\n").enumerated()), id: \.offset) { _, line in
                Text(line).font(S.head(30)).foregroundStyle(S.ink).hrLine(30, 40).fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Abschnitts-Überschrift.
struct SectionLabel: View {
    let text: String
    var trailing: String?
    var isStrong = false
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        // Bei sehr großer Schrift untereinander statt in zwei schmalen Spalten.
        let layout = size.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                                              : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
        layout {
            Text(text).font(isStrong ? S.text(14, weight: .medium) : S.label).foregroundStyle(isStrong ? S.ink : S.sub)
            if !size.isAccessibilitySize { Spacer() }
            if let trailing { Text(trailing).font(S.text(isStrong ? 14 : 13)).foregroundStyle(S.sub) }
        }
        .accessibilityAddTraits(.isHeader)
    }
}

/// Hinweis auf Plus als Zeile: öffnet die Bezahlseite.
struct PlusRow: View {
    let text: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 0) {
                Hairline()
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("plus.title")).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
                        Text(text).font(S.text(15)).foregroundStyle(S.sub).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    Chevron()
                }
                .padding(.vertical, 14)
                Hairline()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Pfeil am Ende einer Zeile, bündig mit dem rechten Rand.
struct Chevron: View {
    var body: some View { Image(systemName: "chevron.right").font(.system(size: 15, weight: .semibold)).foregroundStyle(S.ink).accessibilityHidden(true) }
}

/// Umbruch mit eigenem Abstand zwischen den Zeilen (der Baustein des Kerns nimmt für beides denselben).
struct WrapLayout: Layout {
    var spacing: CGFloat = 14
    var lineSpacing: CGFloat = 2

    private func rows(_ width: CGFloat, _ subviews: Subviews) -> [(items: [Int], height: CGFloat)] {
        var out: [(items: [Int], height: CGFloat)] = [], x: CGFloat = 0
        for i in subviews.indices {
            let size = subviews[i].sizeThatFits(ProposedViewSize(width: width, height: nil))
            if out.isEmpty || x + spacing + size.width > width {
                out.append((items: [i], height: size.height))
                x = size.width
            } else {
                out[out.count - 1].items.append(i)
                out[out.count - 1].height = max(out[out.count - 1].height, size.height)
                x += spacing + size.width
            }
        }
        return out
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 360, all = rows(width, subviews)
        let height = all.reduce(CGFloat(0)) { $0 + $1.height } + lineSpacing * CGFloat(max(0, all.count - 1))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in rows(bounds.width, subviews) {
            var x = bounds.minX
            for i in row.items {
                let size = subviews[i].sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
                subviews[i].place(at: CGPoint(x: x, y: y + row.height - size.height), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += row.height + lineSpacing
        }
    }
}

/// Schalter mit dunklem Knopf auf hellem Grund im Dunkeln; für VoiceOver ein gewöhnlicher Schalter.
struct InkToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.15)) { configuration.isOn.toggle() }
            Haptics.tick()
        } label: {
            HStack(spacing: 14) {
                configuration.label.frame(maxWidth: .infinity, alignment: .leading)
                Capsule().fill(configuration.isOn ? S.ink : S.off).frame(width: 51, height: 31)
                    .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                        Circle().fill(configuration.isOn ? S.onAc : Color.white).frame(width: 27, height: 27).padding(2)
                    }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation { Toggle(isOn: configuration.$isOn) { configuration.label }.toggleStyle(.switch) }
    }
}

/// Haupt-Knopf: Akzent, weich gerundet.
struct StartButtonStyle: ButtonStyle {
    var color: Color = S.ac
    var height: CGFloat = 56
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(S.text(17, weight: .medium))
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 12)
            .foregroundStyle(S.onAc)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(color.opacity(configuration.isPressed ? 0.8 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

/// Zweiter Knopf: Kapsel auf der leisen Fläche.
struct OutlineButtonStyle: ButtonStyle {
    /// Nur so breit wie der Text.
    var hugs = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(S.text(16, weight: .medium))
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(S.ink)
            .padding(.horizontal, hugs ? 20 : 10).padding(.vertical, 6)
            .frame(maxWidth: hugs ? nil : .infinity, minHeight: 44)
            .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(S.tint.opacity(configuration.isPressed ? 0.6 : 1)))
            .contentShape(Rectangle())
    }
}

/// Segment-Wahl als helle Kapsel mit weißem Schieber. Bei sehr großer Schrift eine Zeile je Wahl mit Haken, damit kein Wort bricht.
struct SegmentRow: View {
    let items: [(id: String, title: String)]
    @Binding var selection: String
    /// Kurze Wörter („km“, „mi“) bleiben auch bei großer Schrift nebeneinander.
    var stacks = true
    /// Bei sehr großer Schrift eine Zeile mit Menü statt einer Zeile je Wahl, damit der Inhalt darunter sichtbar bleibt.
    var menu = false
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        if menu, size.isAccessibilitySize { picker } else if stacks, size.isAccessibilitySize { rows } else { capsule }
    }

    private var picker: some View {
        Menu {
            ForEach(items, id: \.id) { item in
                Button { choose(item.id) } label: {
                    if selection == item.id { Label(item.title, systemImage: "checkmark") } else { Text(item.title) }
                }
            }
        } label: {
            HStack(spacing: 10) {
                Text(items.first { $0.id == selection }?.title ?? "").font(S.text(16, weight: .medium)).lineLimit(1)
                Image(systemName: "chevron.down").font(.system(size: 20, weight: .semibold))
            }
            .foregroundStyle(S.ink)
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
    }

    private func choose(_ id: String) {
        selection = id
        Haptics.tick()
    }

    private var rows: some View {
        VStack(spacing: 0) {
            ForEach(items, id: \.id) { item in
                Button { choose(item.id) } label: {
                    HStack {
                        Text(item.title).font(S.text(14, weight: .medium)).foregroundStyle(selection == item.id ? S.ink : S.sub)
                        Spacer(minLength: 8)
                        if selection == item.id { Image(systemName: "checkmark").font(.system(size: 24, weight: .semibold)).foregroundStyle(S.ink) }
                    }
                    .frame(minHeight: 56)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == item.id ? .isSelected : [])
                Rectangle().fill(S.hair).frame(height: 1)
            }
        }
    }

    private var capsule: some View {
        HStack(spacing: 0) {
            ForEach(items, id: \.id) { item in
                Button { choose(item.id) } label: {
                    Text(item.title)
                        .font(S.text(15, weight: .medium))
                        .lineLimit(1).minimumScaleFactor(0.8)
                        .padding(.horizontal, 6)
                        .foregroundStyle(selection == item.id ? S.ink : S.sub)
                        .frame(maxWidth: .infinity, minHeight: 34)
                        .background(
                            Capsule().fill(selection == item.id ? S.slider : Color.clear)
                                .shadow(color: Color(red: 0.07, green: 0.075, blue: 0.094).opacity(selection == item.id ? 0.1 : 0), radius: 4, y: 1)
                        )
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == item.id ? .isSelected : [])
            }
        }
        .padding(3)
        .background(Capsule().fill(S.tint))
    }
}
