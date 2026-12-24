import SwiftUI
import PhotoCore

/// Grundstil „Porzellanblau“ (22.12.2026, design/Fundwert.md D1 bis D6 und koordination/DESIGN_STANDARD.md):
/// Weiß, SF Pro, große leichte Zahlen, ein Akzent #1466B8. Keine Verläufe, keine Serifen, kein Weinrot, kein Orange.
/// Markenzeichen ist die „Wertspanne als Vitrinenglas“ (`WertVitrine`). Alle Stil-Werte stehen nur hier.
enum Inv {
    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
        })
    }

    /// Hintergrund aller Bildschirme.
    static let paper = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Karten, nur wo nötig.
    static let card = dynamic(0xF5F7FA, 0x16171C)
    /// Schrift.
    static let ink = dynamic(0x14181F, 0xF4F4F6)
    /// Feine Linien.
    static let line = dynamic(0xECEDF0, 0x2A2B31)
    /// Akzent Porzellanblau (Weiß darauf 5,9:1), dunkel heller.
    static let stamp = dynamic(0x1466B8, 0x5AA2EC)
    /// Schrift auf dem Akzent: im Dunkeln dunkel, weil der Akzent dort hell ist.
    static let onStamp = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Nebentext.
    static let blue = dynamic(0x5B6673, 0xA1A6AE)
    /// Neutrale Fläche für Skala und Pillen.
    static let tint = dynamic(0xEAEEF3, 0x26272D)
    /// Statuspunkte (nur als Punkt, nie als Fläche).
    static let warn = dynamic(0xE0A100, 0xF0B93A)
    static let good = dynamic(0x1E8E5A, 0x45C486)
    static let bad = dynamic(0xC8372D, 0xFF6B5E)
    /// Eckenradius der Karten.
    static let radius: CGFloat = 20
    /// Seitenrand aller Bildschirme.
    static let edge: CGFloat = 20
}

/// Schriften: iOS-Systemschrift (SF Pro). Größen wachsen mit der Textgröße des iPhones.
enum InvFont {
    private static func scaled(_ size: CGFloat, _ style: Font.TextStyle) -> CGFloat {
        let ui: UIFont.TextStyle
        switch style {
        case .largeTitle: ui = .largeTitle
        case .title: ui = .title1
        case .title2: ui = .title2
        case .title3: ui = .title3
        case .headline: ui = .headline
        case .subheadline: ui = .subheadline
        case .callout: ui = .callout
        case .footnote: ui = .footnote
        case .caption: ui = .caption1
        case .caption2: ui = .caption2
        default: ui = .body
        }
        // Obergrenze je Größe: Text wächst bis gut auf das Doppelte, Titel weniger. Sonst brechen lange Wörter mitten im Wort um.
        let limit: CGFloat = size >= 30 ? 1.35 : size >= 20 ? 1.7 : 2.2
        return min(UIFontMetrics(forTextStyle: ui).scaledValue(for: size), size * limit)
    }

    static func head(_ size: CGFloat, relativeTo style: Font.TextStyle = .title2) -> Font {
        .system(size: scaled(size, style), weight: .semibold)
    }

    static func text(_ size: CGFloat, relativeTo style: Font.TextStyle = .body, weight: Font.Weight = .regular) -> Font {
        .system(size: scaled(size, style), weight: weight)
    }

    /// Große Zahlen: leicht, mit gleich breiten Ziffern.
    static func wert(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .system(size: scaled(size, style), weight: size >= 30 ? .light : .regular).monospacedDigit()
    }
}

/// Feine Form für Karten (Radius aus `Inv.radius`).
extension Shape where Self == RoundedRectangle {
    static var invCard: RoundedRectangle { RoundedRectangle(cornerRadius: Inv.radius, style: .continuous) }
}

/// Wertspanne als große Zahl. Der ganze Betrag bleibt immer lesbar: erst kleiner, dann zweizeilig, nie abgeschnitten.
struct WertZahl: View {
    let estimate: PriceEstimate
    var size: CGFloat = 48
    var style: Font.TextStyle = .largeTitle

    private var value: PriceEstimate { estimate.normalized }
    private var text: String { Money.span(value) }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            zahl(size)
            zahl(size * 0.84)
            zahl(size * 0.7)
            VStack(alignment: .leading, spacing: 0) {
                Text(T("inv.value.from", Money.format(value.low, currency: value.currency)))
                Text(T("inv.value.to", Money.format(value.high, currency: value.currency)))
            }
            .font(InvFont.wert(size * 0.62, relativeTo: style))
            .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(Inv.ink)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(value.low == value.high ? text
            : T("inv.value.a11y", Money.format(value.low, currency: value.currency), Money.format(value.high, currency: value.currency)))
    }

    private func zahl(_ points: CGFloat) -> some View {
        Text(text).font(InvFont.wert(points, relativeTo: style)).lineLimit(1).fixedSize()
            .contentTransition(.numericText())
    }
}

extension Money {
    /// Wie `range`, aber ein einzelner Betrag, wenn unterer und oberer Wert gleich sind (z. B. Gutachten).
    static func span(_ estimate: PriceEstimate) -> String {
        let value = estimate.normalized
        return value.low == value.high ? format(value.high, currency: value.currency) : range(value)
    }
}

/// Markenzeichen „Wertspanne als Vitrinenglas“ (D3): eine Skala von 0 bis zu einer runden Zahl, darauf ein durchgehendes blaues Band
/// wie eine Glasscheibe, durch die man die Teilstriche sieht. Der Regler „Zustand“ hat drei Rasten; Band und Preis gleiten mit.
/// Alle Zahlen stammen aus der Schätzung; die Skala selbst bleibt stehen.
struct WertVitrine: View {
    let analysis: AntiqueAnalysis
    /// Gewählte Raste: `damaged`, `used` oder `very_good`.
    @Binding var stage: String
    /// Verlangter Preis am Stand als Strich auf der Skala (0 = keiner).
    var asking: Double = 0
    var showsPrice = true
    var showsControl = true

    var body: some View {
        Vitrine(
            value: Valuation.range(for: analysis, stage: stage),
            maxValue: Valuation.scaleMax(for: analysis, asking: asking),
            note: showsPrice ? (Valuation.isValueUnclear(analysis) ? T("row.unclear") : T("inv.stamp.estimated")) : nil,
            stages: showsControl && Valuation.hasStages(analysis) ? Valuation.stages.map { ($0, T("vitrine.\($0)")) } : [],
            label: T("result.condition"),
            hint: T("vitrine.here", T("vitrine.\(Valuation.conditionStage(analysis.condition))")),
            selection: $stage,
            asking: asking
        )
    }
}

/// Preis, Skala mit Band und Regler mit festen Rasten (`WertVitrine` für Fundstücke, Möbel mit den drei Wegen).
struct Vitrine: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    let value: PriceEstimate
    let maxValue: Double
    /// Kleines Wort neben dem Preis; `nil` = Preis nicht zeigen.
    var note: String?
    /// Rasten des Reglers von links nach rechts; leer = kein Regler.
    let stages: [(id: String, title: String)]
    var label = ""
    var hint = ""
    @Binding var selection: String
    var asking: Double = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let note {
                if typeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 2) {
                        WertZahl(estimate: value, size: 48)
                        noteText(note)
                    }
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        WertZahl(estimate: value, size: 48)
                        noteText(note).lineLimit(1).fixedSize()
                        Spacer(minLength: 0)
                    }
                }
            }
            skala
            if stages.count > 1 { regler }
        }
        .animation(reduceMotion ? nil : .spring(response: 0.45, dampingFraction: 0.88), value: selection)
    }

    private func noteText(_ text: String) -> some View {
        Text(text).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
    }

    private var skala: some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                let width = geo.size.width
                let left = CGFloat(value.low / maxValue) * width
                let band = max(CGFloat((value.high - value.low) / maxValue) * width, 8)
                ZStack(alignment: .leading) {
                    striche(width, color: Inv.blue.opacity(0.45))
                    RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Inv.stamp)
                        .frame(width: band, height: 30)
                        .offset(x: left)
                    striche(width, color: Inv.onStamp.opacity(0.55))
                        .mask(alignment: .leading) {
                            Rectangle().frame(width: max(band - 8, 0), height: 30).offset(x: left + 4)
                        }
                    if asking > 0 {
                        Capsule().fill(Inv.ink)
                            .overlay(Capsule().stroke(Inv.paper, lineWidth: 2))
                            .frame(width: 7, height: 40)
                            .offset(x: min(max(CGFloat(asking / maxValue) * width - 3.5, 0), width - 7))
                    }
                }
                .frame(width: width, height: 40, alignment: .leading)
            }
            .frame(height: 40)
            HStack {
                Text(Money.format(0, currency: value.currency))
                Spacer()
                Text(Money.format(maxValue, currency: value.currency))
            }
            .font(InvFont.text(13, relativeTo: .footnote)).monospacedDigit()
            .foregroundStyle(Inv.blue)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(asking > 0
            ? T("inv.ruler.a11y.asking", Money.range(value), Money.format(asking, currency: value.currency))
            : T("inv.ruler.a11y", Money.range(value)))
    }

    /// Neun Teilstriche (Achtel der Skala), Mitte und Enden länger.
    private func striche(_ width: CGFloat, color: Color) -> some View {
        ZStack(alignment: .leading) {
            ForEach(0..<9, id: \.self) { index in
                Capsule().fill(color)
                    .frame(width: 1.5, height: index % 4 == 0 ? 18 : 10)
                    .offset(x: CGFloat(index) / 8 * (width - 1.5))
            }
        }
        .frame(width: width, height: 40, alignment: .leading)
    }

    private var regler: some View {
        VStack(alignment: .leading, spacing: 2) {
            Reihe {
                Text(label).font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.ink)
            } trailing: {
                Text(hint).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Slider(value: position, in: 0...Double(stages.count - 1), step: 1)
                .tint(Inv.stamp)
                .accessibilityLabel(label)
                .accessibilityValue((stages.first { $0.id == selection }?.title ?? "") + ", " + Money.range(value))
            // Sehr große Schrift: Drei Wörter passen nicht nebeneinander, dann steht nur die gewählte Raste da.
            // VoiceOver bedient den Regler selbst.
            Group {
                if typeSize.isAccessibilitySize {
                    Text(stages.first { $0.id == selection }?.title ?? "")
                        .font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.ink)
                } else {
                    rasten
                }
            }
            .accessibilityHidden(true)
        }
    }

    private var rasten: some View {
        HStack(alignment: .top, spacing: 4) {
            ForEach(stages.indices, id: \.self) { index in
                let item = stages[index]
                Button { select(index) } label: {
                    Text(item.title)
                        .font(InvFont.text(15, relativeTo: .subheadline, weight: item.id == selection ? .semibold : .regular))
                        .foregroundStyle(item.id == selection ? Inv.ink : Inv.blue)
                        .lineLimit(1).minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity, minHeight: 32, alignment: index == 0 ? .leading : index == stages.count - 1 ? .trailing : .center)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func select(_ index: Int) {
        let next = stages[min(max(index, 0), stages.count - 1)].id
        if next != selection { Haptics.tick(); selection = next }
    }

    private var position: Binding<Double> {
        Binding(
            get: { Double(stages.firstIndex { $0.id == selection } ?? 0) },
            set: { select(Int($0.rounded())) }
        )
    }
}

/// Zwei Teile nebeneinander; bei sehr großer Schrift untereinander, damit nichts gequetscht oder abgeschnitten wird.
struct Reihe<Leading: View, Trailing: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var alignment: VerticalAlignment = .firstTextBaseline
    var spacing: CGFloat = 12
    @ViewBuilder let leading: () -> Leading
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 6) {
                leading()
                trailing()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: alignment, spacing: spacing) {
                leading()
                Spacer(minLength: 8)
                trailing()
            }
        }
    }
}

/// Knöpfe nebeneinander; bei sehr großer Schrift untereinander.
struct KnopfPaar<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @ViewBuilder let content: () -> Content

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 10) { content() }
        } else {
            HStack(spacing: 12) { content() }
        }
    }
}

/// Waagrechte Auswahl als Text, gewählter Punkt in Schwarz mit blauem Strich.
struct RegisterTabs: View {
    @Binding var selection: String
    let tabs: [(id: String, title: String)]

    var body: some View {
        // Passt die Reihe nicht (große Schrift, lange Wörter), lässt sie sich schieben statt zu schrumpfen.
        ViewThatFits(in: .horizontal) {
            reihe
            ScrollView(.horizontal, showsIndicators: false) { reihe }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var reihe: some View {
        HStack(spacing: 24) {
            ForEach(tabs.indices, id: \.self) { index in
                let tab = tabs[index]
                let selected = tab.id == selection
                Button { selection = tab.id } label: {
                    Text(tab.title)
                        .font(InvFont.text(17, weight: selected ? .semibold : .regular))
                        .lineLimit(1).fixedSize()
                        .foregroundStyle(selected ? Inv.ink : Inv.blue)
                        .frame(minHeight: 44)
                        .overlay(alignment: .bottom) {
                            Capsule().fill(selected ? Inv.stamp : Color.clear).frame(height: 3)
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? [.isSelected, .isButton] : .isButton)
            }
        }
    }
}

/// Zeile von mindestens 56 pt mit Titel, kurzer Angabe und Pfeil; darunter eine feine Linie. Ohne Symbol.
struct InvZeile: View {
    let title: String
    var detail: String = ""
    var showsChevron = true

    var body: some View {
        HStack(spacing: 12) {
            Reihe(alignment: .center) {
                Text(title).font(InvFont.text(17)).foregroundStyle(Inv.ink)
                    .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            } trailing: {
                if !detail.isEmpty {
                    Text(detail).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                        .lineLimit(2).multilineTextAlignment(.leading)
                }
            }
            if showsChevron {
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Inv.blue)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 8)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
    }
}

/// Aufklappbare Zeile (56 pt): Titel mit Pfeil, Inhalt erst nach Tippen. Der Zustand kommt von außen.
struct InvFach<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let title: String
    var detail: String = ""
    @Binding var open: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { open.toggle() }
            } label: {
                HStack(spacing: 12) {
                    Reihe(alignment: .center) {
                        Text(title).font(InvFont.text(17, weight: open ? .semibold : .regular)).foregroundStyle(Inv.ink)
                            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    } trailing: {
                        if !detail.isEmpty {
                            Text(detail).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                                .lineLimit(2).multilineTextAlignment(.leading)
                        }
                    }
                    Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).foregroundStyle(Inv.blue)
                        .rotationEffect(.degrees(open ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(open ? T("inv.section.open") : T("inv.section.closed"))
            if open {
                VStack(alignment: .leading, spacing: 10) { content() }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 14)
            }
        }
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
    }
}

/// Wie `InvFach`, merkt sich den Zustand selbst.
struct InvAbschnitt<Content: View>: View {
    let title: String
    let detail: String
    let content: () -> Content
    @State private var open: Bool

    init(title: String, detail: String = "", startsOpen: Bool = false, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.detail = detail
        self.content = content
        _open = State(initialValue: startsOpen)
    }

    var body: some View {
        InvFach(title: title, detail: detail, open: $open, content: content)
    }
}

/// Statuspunkt mit kurzem Satz. Farbe nur im Punkt, die Aussage steht immer im Text.
struct StatusPunkt: View {
    let text: String
    let color: Color

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Circle().fill(color).frame(width: 9, height: 9).accessibilityHidden(true)
            Text(text).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Text-Verweis im Akzent, mindestens 44 pt hoch.
struct InvLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.stamp)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Fester Knopfblock am unteren Rand: deckender Grund mit feiner Linie, nichts scheint durch.
struct KnopfLeiste<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 8) { content() }
            .padding(.horizontal, Inv.edge)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity)
            .background(Inv.paper.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { Rectangle().fill(Inv.line).frame(height: 1) }
    }
}
