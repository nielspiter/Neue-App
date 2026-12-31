import SwiftUI
import PhotoCore

/// Der heutige Tag (0 Uhr). RootView setzt ihn neu um Mitternacht und bei der Rückkehr in die App; alle Bildschirme, die ihn
/// lesen, zeichnen sich dann neu („noch 4 Tage“ bleibt nicht über Nacht stehen).
private struct TodayKey: EnvironmentKey {
    static var defaultValue: Date { .now }
}

extension EnvironmentValues {
    var today: Date {
        get { self[TodayKey.self] }
        set { self[TodayKey.self] = newValue }
    }
}

extension View {
    /// Deckt die Kopfleiste (oder nur den Streifen unter der Uhr) ab, damit gescrollter Text dort nicht durchscheint.
    func statusBarShield(_ color: Color) -> some View {
        modifier(TopShield(color: color))
    }
}

private struct TopShield: ViewModifier {
    let color: Color
    @State private var isScrolled = false

    func body(content: Content) -> some View {
        content
            .modifier(ScrolledDown(isScrolled: $isScrolled))
            .overlay(alignment: .top) {
                VStack(spacing: 0) {
                    Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top)
                    // Gerollter Text läuft weich aus, statt mitten im Buchstaben abzubrechen.
                    if isScrolled {
                        LinearGradient(colors: [color, color.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: 28)
                    }
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
    }
}

/// Meldet, ob oben schon etwas hinausgerollt ist. Vor iOS 18 nicht messbar, dort bleibt die feste Kante.
private struct ScrolledDown: ViewModifier {
    @Binding var isScrolled: Bool

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.onScrollGeometryChange(for: Bool.self) { geo in
                geo.contentOffset.y + geo.contentInsets.top > 12
            } action: { _, new in
                isScrolled = new
            }
        } else {
            content
        }
    }
}

/// Wer gerade handeln muss, als kurzer Satz. Läuft eine Frist, sagt das das Band (`DeadlineBand`).
struct TurnLine: View {
    let party: String
    /// true = Sie sind am Zug.
    let yours: Bool

    /// Läuft die Frist noch, ist die Gegenseite am Zug; danach (und im Entwurf) Sie.
    static func isYours(_ c: CaseFile, now: Date = .now) -> Bool {
        switch c.stage {
        case .waitingFirst, .waitingSecond: return !c.hasNoClaim && CaseFlow.isOverdue(c, now: now)
        case .conciliation, .registered: return false
        case .draft, .rejected, .paid: return true
        }
    }

    var body: some View {
        Text(yours ? T("turn.a11y.you") : T("turn.a11y.party", party))
            .font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("turnLine")
    }
}

/// Ein Grund als Zeile: Haken für Erfülltes, Strich für Vorbehalte. Im Ergebnis die Kurzform, in „Rechenweg“ der ganze Satz.
struct ReasonRow: View {
    let key: String
    var short = false

    var body: some View {
        let met = ReasonKind.of(key) == .met
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: met ? "checkmark" : "minus")
                .font(Typo.text(15, .semibold, .subheadline))
                .foregroundStyle(met ? Palette.accent : Palette.subtle)
                .frame(minWidth: 18)
                .accessibilityHidden(true)
            Text(T(short ? key + ".short" : key)).font(Typo.text(short ? 16 : 17, .regular, .callout))
                .foregroundStyle(met || !short ? Palette.ink : Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, short ? 5 : 12)
        .accessibilityElement(children: .combine)
    }
}

/// Nummerierter Schritt: die Zahl in Akzentfarbe, daneben, was zu tun ist.
struct StepRow: View {
    let number: Int
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(String(number)).font(Typo.text(17, .semibold)).monospacedDigit().foregroundStyle(Palette.accent)
                .frame(minWidth: 14, alignment: .leading)
            Text(text).font(Typo.text(17)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Breiter Hauptknopf in Pillenform. Gesperrt ist er hell mit lesbarer Schrift; was fehlt, steht darüber.
struct MainButton: View {
    let title: String
    var symbol: String?
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let symbol { Image(systemName: symbol) }
                Text(title).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20).padding(.vertical, 8)
            .font(Typo.text(17, .semibold, .headline))
            .foregroundStyle(isEnabled ? Palette.onAccent : Palette.muted)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(isEnabled ? Palette.accent : Palette.tint, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(PressStyle())
    }
}

/// Nur beim Drücken etwas blasser, gesperrt unverändert.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.75 : 1)
    }
}

/// Der eine runde Knopf in jedem Kopf: Schließen oben rechts, Zurück oben links.
struct RoundCloseButton: View {
    var symbol = "xmark"
    var id = "close"
    var label = T("common.close")
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 17, weight: .medium)).foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44)
                .background(Palette.card, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
        .accessibilityIdentifier(id)
    }
}

/// Großer Titel links, runder Knopf rechts.
struct SheetHeader: View {
    let title: String
    var font: Font = Typo.title
    /// In einem festen Kopf höchstens so viele Zeilen, damit lange Namen bei großer Schrift nicht die Seite füllen.
    var lines: Int?
    var closeID = "close"
    var closeLabel = T("common.close")
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(title).font(font).tracking(-0.4).foregroundStyle(Palette.ink)
                .lineLimit(lines).minimumScaleFactor(lines == nil ? 1 : 0.6)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            RoundCloseButton(id: closeID, label: closeLabel, action: onClose)
        }
    }
}

/// Auswahlpunkt vor einer Zeile (Vorfall, Tarif).
struct RadioMark: View {
    let isOn: Bool

    var body: some View {
        Circle().strokeBorder(isOn ? Palette.accent : Palette.muted, lineWidth: isOn ? 7 : 1.5)
            .frame(width: 22, height: 22)
            .accessibilityHidden(true)
    }
}

/// Schalter der App: endet genau an der Trennlinie (der Schalter von iOS ragt darüber hinaus). Vorgelesen wird er wie jeder andere.
struct LineSwitchStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            Haptics.tick()
            withAnimation(.snappy(duration: 0.2)) { configuration.isOn.toggle() }
        } label: {
            HStack(spacing: 14) {
                configuration.label.multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Capsule().fill(configuration.isOn ? Palette.accent : Palette.bandOpen)
                    .frame(width: 51, height: 31)
                    .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                        Circle().fill(configuration.isOn ? Palette.onAccent : Color.white).frame(width: 27, height: 27).padding(2)
                    }
            }
            .padding(.vertical, 8)
            .frame(minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }.toggleStyle(.switch)
        }
    }
}

/// Textlink in Akzentfarbe.
struct TextLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.accent)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Gleichrangige Antworten in einer Zeile („Geld ist da“, „Abgelehnt“, „Etwas anderes“): gleiche Farbe, gleiche Schrift, gleiche Höhe.
/// Passen sie nicht nebeneinander oder ist die Schrift sehr groß, stehen sie untereinander.
struct AnswerRow: View {
    struct Choice {
        let title: String
        let id: String
        let action: () -> Void
    }

    let choices: [Choice]
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            column(height: 64)
        } else {
            ViewThatFits(in: .horizontal) {
                EvenRow(spacing: 8) {
                    ForEach(choices.indices, id: \.self) { i in
                        button(choices[i], height: 50) {
                            Text(choices[i].title).font(Typo.text(15, .semibold, .subheadline)).lineLimit(1)
                        }
                    }
                }
                column(height: 50)
            }
        }
    }

    private func column(height: CGFloat) -> some View {
        VStack(spacing: 10) {
            ForEach(choices.indices, id: \.self) { i in
                button(choices[i], height: height) {
                    Text(choices[i].title).font(Typo.text(17, .semibold, .headline))
                        .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func button<Label: View>(_ choice: Choice, height: CGFloat, @ViewBuilder label: () -> Label) -> some View {
        Button(action: choice.action) {
            label().foregroundStyle(Palette.accent)
                .padding(.horizontal, 10).padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: height)
                .background(Palette.tint, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(PressStyle())
        .accessibilityIdentifier(choice.id)
    }
}

/// Knöpfe nebeneinander: jeder so breit wie sein Wort, der übrige Platz gleich verteilt.
struct EvenRow: Layout {
    var spacing: CGFloat = 8

    /// Breiten, die zusammen `total` füllen; nil, wenn die Wörter nicht passen.
    static func widths(_ ideal: [CGFloat], total: CGFloat, spacing: CGFloat) -> [CGFloat]? {
        guard !ideal.isEmpty else { return [] }
        let rest = total - ideal.reduce(0, +) - spacing * CGFloat(ideal.count - 1)
        guard rest >= 0 else { return nil }
        return ideal.map { $0 + rest / CGFloat(ideal.count) }
    }

    private func ideal(_ subviews: Subviews) -> [CGFloat] { subviews.map { $0.sizeThatFits(.unspecified).width } }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal = ideal(subviews)
        let needed = ideal.reduce(0, +) + spacing * CGFloat(max(ideal.count - 1, 0))
        let height = subviews.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0
        let offered = proposal.width ?? needed
        return CGSize(width: offered.isFinite ? max(offered, needed) : needed, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let ideal = ideal(subviews)
        let widths = Self.widths(ideal, total: bounds.width, spacing: spacing) ?? ideal
        var x = bounds.minX
        for (view, width) in zip(subviews, widths) {
            view.place(at: CGPoint(x: x, y: bounds.minY), proposal: ProposedViewSize(width: width, height: bounds.height))
            x += width + spacing
        }
    }
}

/// Überschrift eines Abschnitts, überall gleich.
struct SectionTitle: View {
    let text: String
    @Environment(\.dynamicTypeSize) private var typeSize

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(typeSize.isAccessibilitySize ? Typo.question : Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Zeile zu einer weiteren Akte auf „Fristen“: Name, was ansteht, rechts die Resttage. Bei großer Schrift untereinander.
struct NextRow: View {
    let title: String
    let subtitle: String
    var value = ""
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
                Text(subtitle).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                if typeSize.isAccessibilitySize, !value.isEmpty { valueText }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            if !typeSize.isAccessibilitySize, !value.isEmpty { valueText.lineLimit(1).fixedSize() }
            Chevron()
        }
        .padding(.vertical, 14)
        .frame(minHeight: 76)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var valueText: some View {
        Text(value).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.accent)
    }
}

/// Der Pfeil jeder Zeile, die etwas öffnet.
struct Chevron: View {
    var body: some View {
        Image(systemName: "chevron.right").font(Typo.fixed(14, .semibold, max: 22)).foregroundStyle(Palette.subtle)
            .accessibilityHidden(true)
    }
}

/// Zeilen eines Blocks mit feinen Linien dazwischen, keine nach der letzten.
struct RowStack<Item, Row: View>: View {
    let items: [Item]
    @ViewBuilder let row: (Item) -> Row

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { i, item in
                if i > 0 { Hairline() }
                row(item)
            }
        }
    }
}

struct Hairline: View {
    var body: some View { Rectangle().fill(Palette.line).frame(height: 1).accessibilityHidden(true) }
}

/// Seitentitel, überall gleich.
struct ScreenHeader: View {
    let title: String

    var body: some View {
        Text(title).font(Typo.title).tracking(-0.4).foregroundStyle(Palette.ink)
            .lineLimit(1).minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

extension View {
    /// Eingabe ohne Kasten: eine Linie darunter, in Akzentfarbe und kräftiger, solange man tippt.
    func fieldBox(isOn: Bool = false) -> some View {
        overlay(alignment: .bottom) {
            Rectangle().fill(isOn ? Palette.accent : Palette.bandOpen).frame(height: isOn ? 2 : 1).accessibilityHidden(true)
        }
        .contentShape(Rectangle())
    }

    /// Die eine Feldform beim Eintippen: Beschriftung klein oben, Wert darunter, Linie.
    func editorField(isOn: Bool = false, alignment: Alignment = .leading) -> some View {
        font(Typo.text(17)).foregroundStyle(Palette.ink)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 64, maxHeight: .infinity, alignment: alignment)
            .fieldBox(isOn: isOn)
    }

    /// Formular in den Farben der App, mit einem Hauptknopf darunter.
    func formSheet<Footer: View>(@ViewBuilder _ footer: () -> Footer) -> some View {
        scrollContentBackground(.hidden).background(Palette.card).fixedFooter(color: Palette.card, footer)
    }

    /// Fester Kopf eines Blatts statt der Kopfleiste: Titel und Schließen bleiben beim Rollen stehen. Unterseiten behalten ihre Leiste.
    func fixedHeader<Header: View>(@ViewBuilder _ header: () -> Header) -> some View {
        safeAreaInset(edge: .top, spacing: 0) {
            header()
                .padding(.horizontal, 20).padding(.top, 10).padding(.bottom, 4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.paper)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    /// Fester Fuß über der Leiste oder dem Bildschirmrand, deckend: Kein Satz steht halb ausgeblendet da. Bei
    /// Bedienungshilfe-Schriftgrößen stehen die Knöpfe stattdessen im Inhalt (`shown: false`) und rollen mit.
    func fixedFooter<Footer: View>(shown: Bool = true, color: Color = Palette.paper, @ViewBuilder _ footer: () -> Footer) -> some View {
        modifier(FixedFooter(shown: shown, color: color, footer: footer()))
    }
}

private struct FixedFooter<Footer: View>: ViewModifier {
    let shown: Bool
    let color: Color
    let footer: Footer
    @State private var hidesContent = false

    func body(content: Content) -> some View {
        content
            .modifier(HiddenBelow(isHidden: $hidesContent))
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if shown {
                    VStack(spacing: 10) { footer }
                        .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, 20)
                        .frame(maxWidth: .infinity)
                        .background(color)
                        .overlay(alignment: .top) { if hidesContent { Hairline() } }
                }
            }
    }
}

/// Meldet, ob unter dem Fuß noch Inhalt liegt: Nur dann trägt er eine Linie. Vor iOS 18 ist das nicht messbar, dort steht sie immer.
private struct HiddenBelow: ViewModifier {
    @Binding var isHidden: Bool

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.onScrollGeometryChange(for: Bool.self) { geo in
                // 24 = der leere Rand am Ende jeder Seite. Der Teil unter dem Fuß (`contentInsets`) zählt als verdeckt.
                geo.visibleRect.maxY - geo.contentInsets.bottom < geo.contentSize.height - 25
            } action: { _, new in
                isHidden = new
            }
        } else {
            content.onAppear { isHidden = true }
        }
    }
}

/// Einfache Zeile, die etwas öffnet: Bezeichnung, Wert, Pfeil; mindestens 50 hoch. Bei großer Schrift untereinander.
struct LinkRow: View {
    let title: String
    var value = ""
    var isStrong = false
    /// Ohne Pfeil, wenn die Zeile nur etwas nennt oder gleich etwas tut.
    var opens = true
    var color: Color = Palette.ink
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        titleText
                        if !value.isEmpty { valueText }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    if opens { Chevron() }
                }
            } else {
                HStack(spacing: 10) {
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            titleText.lineLimit(1)
                            Spacer(minLength: 0)
                            valueText.lineLimit(1)
                        }
                        VStack(alignment: .leading, spacing: 2) { titleText; valueText }
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    if opens { Chevron() }
                }
            }
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var titleText: Text { Text(title).font(Typo.text(16)).foregroundColor(color) }
    private var valueText: Text {
        Text(value).font(Typo.text(16, isStrong ? .semibold : .regular)).foregroundColor(isStrong ? Palette.ink : Palette.muted)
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
