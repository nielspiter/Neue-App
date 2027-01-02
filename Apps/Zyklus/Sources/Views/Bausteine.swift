import SwiftUI
import PhotoCore

// Bausteine der Seiten: Titel, große Zahl, Knöpfe, Zeilen, Auswahlfelder. Keine Karten, keine Schatten; getrennt wird durch
// Weißraum und Haarlinien. Farben und Schriften nur aus `Palette` und `Typo` (Recipe.swift).

enum Metrics {
    /// Rand links und rechts, auf jeder Seite.
    static let gutter: CGFloat = 20
    /// Freiraum am Ende jeder Seite.
    static let pageBottom: CGFloat = 24
    static let tile: CGFloat = 18
    static let plan: CGFloat = 20
    static let goal: CGFloat = 24
}

// MARK: Seiten

extension View {
    func appBackground() -> some View {
        background(Palette.bg.ignoresSafeArea())
    }

    /// Deckender Streifen hinter Uhr und Akku: Auf Seiten ohne Kopfleiste liefe der Inhalt sonst beim Rollen unter die
    /// Uhrzeit.
    func coversStatusBar() -> some View {
        overlay(alignment: .top) {
            Color.clear
                .frame(height: 1)
                .background(Palette.bg, ignoresSafeAreaEdges: .top)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// Dasselbe unten: Auf Seiten ohne Menüleiste liefe die letzte Zeile sonst unter den Balken des iPhones.
    func coversHomeBar() -> some View {
        overlay(alignment: .bottom) {
            Color.clear
                .frame(height: 1)
                .background(Palette.bg, ignoresSafeAreaEdges: .bottom)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// Platz für die Menüleiste. Steht auf den vier Hauptseiten selbst, nicht außen um den `NavigationStack`: Dort käme der
    /// Abstand auf der Seite nicht an, und ihr Knopf läge hinter der Leiste.
    func clearsTabBar() -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) {
            Color.clear.frame(height: TabBar.height).allowsHitTesting(false).accessibilityHidden(true)
        }
    }

    /// Deckende Kopfleiste eines Blatts mit Haarlinie darunter: Rollender Inhalt scheint nicht durch den Titel.
    func coversTitleBar() -> some View {
        overlay(alignment: .top) {
            Hairline()
                .background(Palette.bg, ignoresSafeAreaEdges: .top)
                .allowsHitTesting(false)
        }
        .toolbarBackground(Palette.bg, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }

    /// Meldet die Höhe der Ansicht.
    func readsHeight(_ report: @escaping (CGFloat) -> Void) -> some View {
        background {
            GeometryReader { geo in
                Color.clear.onChange(of: geo.size.height, initial: true) { _, height in report(height) }
            }
            .accessibilityHidden(true)
        }
    }

    /// Schrift wächst mit, höchstens bis zur zweiten der fünf besonders großen Stufen: Darüber bräche jedes längere Wort
    /// mitten im Wort um.
    func limitsLargestType() -> some View {
        dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Nur für Bildschirmfotos (`-shotScroll end`): Die Seite beginnt unten.
    @ViewBuilder func shotScroll() -> some View {
        #if DEBUG
        if UserDefaults.standard.string(forKey: "shotScroll") == "end" {
            defaultScrollAnchor(.bottom)
        } else {
            self
        }
        #else
        self
        #endif
    }

    /// „Nicht gespeichert“, wenn das iPhone nichts mehr annimmt.
    func saveErrorAlert(_ isShown: Binding<Bool>) -> some View {
        alert(T("save.failed.title"), isPresented: isShown) {
            Button(T("core.common.ok"), role: .cancel) {}
        } message: {
            Text(T("save.failed.body"))
        }
    }

    /// Haarlinie über einer Zeile.
    func ruled() -> some View {
        overlay(alignment: .top) { Hairline() }
    }
}

/// Seite, die rollt, mit Knöpfen am unteren Rand. Bei sehr großer Schrift rollen die Knöpfe mit, sonst nähmen sie den
/// halben Schirm ein. Mit `footAtEnd: false` setzt die Seite sie dann selbst weiter oben in ihren Inhalt; im Einstieg
/// (`pinsFoot`) stehen sie immer fest.
struct FootPage<Content: View, Foot: View>: View {
    let footAtEnd: Bool
    let pinsFoot: Bool
    let content: Content
    let foot: Foot
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var contentHeight: CGFloat = 0
    @State private var pageHeight: CGFloat = 0

    init(footAtEnd: Bool = true, pinsFoot: Bool = false, @ViewBuilder content: () -> Content, @ViewBuilder foot: () -> Foot) {
        self.footAtEnd = footAtEnd
        self.pinsFoot = pinsFoot
        self.content = content()
        self.foot = foot()
    }

    var body: some View {
        let rolls = typeSize.isAccessibilitySize && !pinsFoot
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                content.environment(\.pageRoom, rolls ? 0 : pageHeight)
                if rolls, footAtEnd {
                    VStack(spacing: 12) { foot }
                        .padding(.horizontal, Metrics.gutter)
                        .padding(.top, 26)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, rolls ? Metrics.pageBottom : FootRoom.bottom)
            .readsHeight { contentHeight = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .shotScroll()
        .readsHeight { pageHeight = $0 }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !rolls { FootBar(isCut: contentHeight > pageHeight + 1) { foot } }
        }
        .appBackground()
    }
}

/// Sichtbare Höhe einer `FootPage` über ihren Knöpfen; 0 = nicht gemessen oder die Knöpfe rollen mit.
private struct FootRoom: EnvironmentKey {
    static let defaultValue: CGFloat = 0
    /// Luft unter dem Inhalt.
    static let bottom: CGFloat = 12
}

extension EnvironmentValues {
    var pageRoom: CGFloat {
        get { self[FootRoom.self] }
        set { self[FootRoom.self] = newValue }
    }
}

/// Knöpfe am unteren Rand auf deckendem Grund. Rollt Inhalt darunter durch (`isCut`), trennt ihn eine Haarlinie.
struct FootBar<Content: View>: View {
    let isCut: Bool
    let content: Content

    init(isCut: Bool, @ViewBuilder content: () -> Content) {
        self.isCut = isCut
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 6) { content }
            .padding(.horizontal, Metrics.gutter)
            .padding(.top, 10)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity)
            .background { Palette.bg.ignoresSafeArea(edges: .bottom) }
            .overlay(alignment: .top) { if isCut { Hairline() } }
    }
}

// MARK: Schrift

/// Seitentitel, 32 halbfett.
struct AppTitle: View {
    let text: String
    @ScaledMetric private var size: CGFloat

    /// Kleiner nur, wo auf dem kleinsten iPhone sonst nichts darunter passt.
    init(_ text: String, size: CGFloat = 32) {
        self.text = text
        _size = ScaledMetric(wrappedValue: size, relativeTo: .largeTitle)
    }

    var body: some View {
        Text(text)
            .font(.system(size: size, weight: .semibold))
            .tracking(-0.5)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Zwischentitel, 20 halbfett.
struct SectionTitle: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Typo.section)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Große dünne Zahl mit der Einheit daneben („5–7 Tage“). Passt beides nicht nebeneinander, steht die Einheit darunter.
struct BigNumber: View {
    let figure: String
    var unit: String = ""
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric private var size: CGFloat
    @ScaledMetric(relativeTo: .title2) private var unitSize: CGFloat = 24

    init(_ figure: String, unit: String = "", size: CGFloat = 68) {
        self.figure = figure
        self.unit = unit
        _size = ScaledMetric(wrappedValue: size, relativeTo: .largeTitle)
    }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                stacked
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 9) {
                        number
                        if !unit.isEmpty { unitText.lineLimit(1) }
                    }
                    stacked
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var stacked: some View {
        VStack(alignment: .leading, spacing: 0) {
            number
            if !unit.isEmpty { unitText.fixedSize(horizontal: false, vertical: true) }
        }
    }

    private var number: some View {
        Text(figure)
            .font(.system(size: size, weight: .light))
            .tracking(-size * 0.03)
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .padding(.leading, -size * 0.04)
    }

    private var unitText: some View {
        Text(unit)
            .font(.system(size: unitSize, weight: .semibold))
            .foregroundStyle(Palette.ink)
    }
}

// MARK: Knöpfe

/// Knöpfe am Seitenende: `main` als Pille in Koralle (einer je Seite, 50 hoch), `second` nur als Schrift in Koralle (44),
/// `idle` grau, solange es noch nichts zu tun gibt, `soft` graue Fläche mit Schrift in Tinte (44) für zwei gleichwertige
/// Antworten nebeneinander.
struct PillStyle: ButtonStyle {
    enum Kind { case main, second, idle, soft }
    var kind: Kind = .main

    func makeBody(configuration: Configuration) -> some View {
        PillBody(kind: kind, isPressed: configuration.isPressed, label: configuration.label)
    }
}

private struct PillBody<Label: View>: View {
    let kind: PillStyle.Kind
    let isPressed: Bool
    let label: Label
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var mainSize: CGFloat = 18

    var body: some View {
        label
            .font(isTall ? .system(size: mainSize, weight: .semibold) : Typo.bodyStrong)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .foregroundStyle(foreground)
            .padding(.horizontal, kind == .soft ? 10 : 20)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .background(background, in: shape)
            .contentShape(shape)
            .opacity(isPressed ? 0.7 : 1)
    }

    /// Mehrzeilig bei großer Schrift: Radius begrenzt, sonst schneidet die Rundung in die Schrift.
    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: typeSize.isAccessibilitySize ? 39 : 28, style: .circular) }

    private var minHeight: CGFloat {
        if typeSize.isAccessibilitySize { return isTall ? 78 : 60 }
        return isTall ? 50 : 44
    }

    private var isTall: Bool { kind == .main || kind == .idle }

    private var foreground: Color {
        guard isEnabled else { return Palette.mute }
        switch kind {
        case .main: return Palette.onAction
        case .second: return Palette.coralText
        case .idle: return Palette.mute
        case .soft: return Palette.ink
        }
    }

    private var background: Color {
        guard isEnabled || kind == .second else { return Palette.soft }
        switch kind {
        case .main: return Palette.action
        case .second: return Color.clear
        case .idle, .soft: return Palette.soft
        }
    }
}

/// Zwei gleich breite Antworten nebeneinander, bei sehr großer Schrift untereinander.
struct AnswerPair: View {
    let first: String
    let second: String
    let onFirst: () -> Void
    let onSecond: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        layout {
            Button(action: onFirst) { Text(first) }
            Button(action: onSecond) { Text(second) }
        }
        .buttonStyle(PillStyle(kind: .soft))
    }
}

/// Verweis in Koralle, mindestens 44 hoch.
struct LinkButton: View {
    let title: String
    var color: Color = Palette.coralText
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Typo.bodyStrong)
                .foregroundStyle(color)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Zeichen-Knopf ohne Fläche, 44 × 44.
struct IconButton: View {
    let systemImage: String
    let label: String
    var color: Color = Palette.ink
    var alignment: Alignment = .center
    let action: () -> Void
    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 19

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: min(size, 30), weight: .regular))
                .foregroundStyle(color)
                .frame(width: 44, height: 44, alignment: alignment)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

// MARK: Zeilen

/// Feine Trennlinie.
struct Hairline: View {
    var body: some View {
        Rectangle().fill(Palette.line).frame(height: 1).accessibilityHidden(true)
    }
}

/// Titel eines Blatts in der Leiste oben.
struct SheetTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Typo.bodyStrong)
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Kleiner Pfeil nach rechts am Zeilenende.
struct Chevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(Palette.mute)
            .accessibilityHidden(true)
    }
}

/// Zeile „Titel (Zusatz darunter) ……… Wert ›“, 54 hoch, Haarlinie darüber. Passen Titel und Wert nicht nebeneinander, steht
/// der Wert darunter.
struct RowLabel: View {
    let title: String
    var value: String? = nil
    var detail: String? = nil
    var color: Color = Palette.ink
    var chevron: Bool = true

    var body: some View {
        HStack(spacing: 12) {
            if let value {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        titleText.lineLimit(1)
                        Spacer(minLength: 0)
                        valueText(value).lineLimit(1)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        titleText
                        valueText(value)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    titleText
                    if let detail {
                        Text(detail)
                            .font(Typo.label)
                            .foregroundStyle(Palette.mute)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            if chevron { Chevron() }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: detail == nil ? 54 : 66, alignment: .leading)
        .ruled()
        .contentShape(Rectangle())
    }

    private var titleText: some View {
        Text(title).font(Typo.body).foregroundStyle(color).multilineTextAlignment(.leading)
    }

    private func valueText(_ value: String) -> some View {
        Text(verbatim: value).font(Typo.body).foregroundStyle(Palette.mute).multilineTextAlignment(.leading)
    }
}

/// Schalter-Zeile, optional mit Zeichen davor und erklärender Zeile darunter.
struct ToggleRow<Icon: View>: View {
    let title: String
    var detail: String?
    @Binding var isOn: Bool
    let icon: Icon

    init(title: String, detail: String? = nil, isOn: Binding<Bool>, @ViewBuilder icon: () -> Icon) {
        self.title = title
        self.detail = detail
        _isOn = isOn
        self.icon = icon()
    }

    var body: some View {
        HStack(spacing: 12) {
            icon
            Toggle(isOn: $isOn) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Typo.body).foregroundStyle(Palette.ink)
                    if let detail {
                        Text(detail).font(Typo.label).foregroundStyle(Palette.mute)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .tint(Palette.action)
            // Der Schalter zeichnet etwas über seinen Rahmen hinaus: So endet er mit der Trennlinie.
            .padding(.trailing, 2)
        }
        .padding(.vertical, 12)
        .frame(minHeight: 66)
        .ruled()
    }
}

extension ToggleRow where Icon == EmptyView {
    init(title: String, detail: String? = nil, isOn: Binding<Bool>) {
        self.init(title: title, detail: detail, isOn: isOn) { EmptyView() }
    }
}

/// Kleiner grauer Absatz.
/// Antwort auf den letzten Eintrag: ein Satz aus eigenen Daten, mit „Schließen“.
struct EchoBox: View {
    let echo: EntryEcho
    let onClose: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text(echo.text)
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 11)
            IconButton(systemImage: "xmark", label: T("core.common.close"), color: Palette.mute, action: onClose)
        }
        .padding(.leading, 14)
        .background(Palette.soft, in: RoundedRectangle(cornerRadius: Metrics.tile, style: .continuous))
    }
}

/// Zeigt `EchoBox`, solange es eine Antwort gibt.
struct EchoRow: View {
    @Environment(CycleStore.self) private var store

    var body: some View {
        if let echo = store.echo {
            EchoBox(echo: echo) { store.echo = nil }
                .padding(.top, 10)
        }
    }
}

struct NoteText: View {
    let text: String
    var font: Font = Typo.label

    init(_ text: String, font: Font = Typo.label) {
        self.text = text
        self.font = font
    }

    var body: some View {
        Text(text)
            .font(font)
            .foregroundStyle(Palette.mute)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Etikett links, Inhalt rechts. Passt das Etikett nicht in die Spalte (lange Wörter, große Schrift), steht es über
/// dem Inhalt. Erwartet genau zwei Unteransichten: Etikett und Inhalt.
struct LabelColumn: Layout {
    var labelWidth: CGFloat
    var spacing: CGFloat = 12
    var forceStack: Bool = false
    /// Höhe der ersten Inhaltszeile, an der das Etikett mittig steht.
    var firstLine: CGFloat = 44

    private func sideBySide(_ subviews: Subviews) -> Bool {
        guard !forceStack, subviews.count == 2 else { return false }
        let ideal = subviews[0].sizeThatFits(.unspecified)
        if ideal.width <= labelWidth { return true }
        // Zwei Zeilen sind in Ordnung, solange das Etikett nicht viel breiter als die Spalte ist.
        let wrapped = subviews[0].sizeThatFits(ProposedViewSize(width: labelWidth, height: nil))
        return ideal.width <= labelWidth * 1.8 && wrapped.height <= ideal.height * 2.2
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 360
        guard subviews.count == 2 else { return CGSize(width: width, height: 0) }
        if sideBySide(subviews) {
            let contentWidth = max(0, width - labelWidth - spacing)
            let l = subviews[0].sizeThatFits(ProposedViewSize(width: labelWidth, height: nil))
            let c = subviews[1].sizeThatFits(ProposedViewSize(width: contentWidth, height: nil))
            return CGSize(width: width, height: max(l.height, c.height))
        }
        let l = subviews[0].sizeThatFits(ProposedViewSize(width: width, height: nil))
        let c = subviews[1].sizeThatFits(ProposedViewSize(width: width, height: nil))
        return CGSize(width: width, height: l.height + 4 + c.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        if sideBySide(subviews) {
            let contentWidth = max(0, bounds.width - labelWidth - spacing)
            let l = subviews[0].sizeThatFits(ProposedViewSize(width: labelWidth, height: nil))
            let c = subviews[1].sizeThatFits(ProposedViewSize(width: contentWidth, height: nil))
            let lineHeight = min(c.height, firstLine)
            let labelY = bounds.minY + max(0, (lineHeight - l.height) / 2)
            subviews[0].place(at: CGPoint(x: bounds.minX, y: labelY), proposal: ProposedViewSize(width: labelWidth, height: l.height))
            subviews[1].place(at: CGPoint(x: bounds.minX + labelWidth + spacing, y: bounds.minY),
                              proposal: ProposedViewSize(width: contentWidth, height: c.height))
        } else {
            let l = subviews[0].sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            let c = subviews[1].sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            subviews[0].place(at: CGPoint(x: bounds.minX, y: bounds.minY), proposal: ProposedViewSize(width: bounds.width, height: l.height))
            subviews[1].place(at: CGPoint(x: bounds.minX, y: bounds.minY + l.height + 4),
                              proposal: ProposedViewSize(width: bounds.width, height: c.height))
        }
    }
}

/// Zeile mit Etikett links (grau) und Inhalt rechts, Haarlinie darüber.
struct RuledRow<Content: View>: View {
    let label: String
    let content: Content
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .subheadline) private var labelWidth: CGFloat = 104

    init(_ label: String, @ViewBuilder content: () -> Content) {
        self.label = label
        self.content = content()
    }

    var body: some View {
        LabelColumn(labelWidth: labelWidth, forceStack: typeSize.isAccessibilitySize, firstLine: 23) {
            Text(label)
                .font(Typo.label)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 6) { content }
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .ruled()
    }
}

// MARK: Auswahl

/// Auswahlfeld, 44 hoch. Gewählt: Fläche in Tinte, Schrift hell und halbfett, also auch ohne Farbe erkennbar. `isQuiet` für
/// „nichts davon“: Schrift in Grau.
struct Chip: View {
    let title: String
    let isOn: Bool
    var isQuiet = false
    let action: () -> Void

    var body: some View {
        Button {
            action()
            Haptics.tick()
        } label: {
            Text(title)
                .font(isOn ? Typo.bodyStrong : Typo.body)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .foregroundStyle(isOn ? Palette.onInk : isQuiet ? Palette.mute : Palette.ink)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .frame(minWidth: 44, minHeight: 44)
                .background(isOn ? Palette.ink : Palette.soft, in: RoundedRectangle(cornerRadius: 22, style: .circular))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }
}

/// Runder Auswahlkreis: gewählt gefüllt mit Haken.
struct RadioMark: View {
    let isOn: Bool
    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 26

    var body: some View {
        let size = min(self.size, 36)
        ZStack {
            if isOn {
                Circle().fill(Palette.action)
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.5, weight: .bold))
                    .foregroundStyle(Palette.onAction)
            } else {
                Circle().strokeBorder(Palette.passed, lineWidth: 1.5)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Stärke der Blutung als gleich breite Kacheln mit wachsender Blüte. Ein langes Wort bricht an seiner Trennstelle um; passt
/// auch das nicht, stehen sie in zwei Reihen; sehr große Schrift: je Stärke eine Zeile.
struct FlowTiles: View {
    var levels: [Flow] = Flow.allCases
    let selected: Flow?
    let pick: (Flow) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 10) {
                ForEach(levels) { tile($0, isRow: true) }
            }
        } else {
            EqualTiles(spacing: 6) {
                ForEach(levels) { tile($0, isRow: false) }
            }
        }
    }

    private func tile(_ flow: Flow, isRow: Bool) -> some View {
        let isOn = selected == flow
        return Button {
            pick(flow)
            Haptics.tick()
        } label: {
            Group {
                if isRow {
                    HStack(spacing: 14) {
                        BloomView(radius: flow.tileRadius * 1.2, count: flow.petals, heart: true).frame(width: 72)
                        name(flow, isOn: isOn, font: isOn ? Typo.bodyStrong : Typo.body)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 8)
                    .frame(maxWidth: .infinity, minHeight: 92)
                } else {
                    VStack(spacing: 2) {
                        BloomView(radius: flow.tileRadius, count: flow.petals, heart: true).frame(height: 62)
                        // Der Platz für die halbfette Schrift ist immer frei: Beim Antippen springt nichts. Der längste
                        // Wortteil gibt die kleinste Breite vor, damit kein Wort an falscher Stelle bricht.
                        ZStack(alignment: .top) {
                            Text(verbatim: longestPart(flow.title)).font(Typo.note.weight(.semibold)).lineLimit(1).fixedSize().hidden()
                            name(flow, isOn: isOn, font: Typo.note.weight(.semibold)).hidden()
                            name(flow, isOn: isOn, font: isOn ? Typo.note.weight(.semibold) : Typo.note)
                        }
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 4)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity, minHeight: 104, maxHeight: .infinity, alignment: hasBreak ? .top : .center)
                }
            }
            .background(isOn ? Palette.ink : Palette.soft, in: RoundedRectangle(cornerRadius: Metrics.tile, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(flow.title)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }

    /// Steht ein Wort in zwei Zeilen, beginnen alle Kacheln oben: So bleiben die Blüten auf einer Höhe.
    private var hasBreak: Bool { levels.contains { $0.title.contains("\u{00AD}") } }

    /// Längster Teil zwischen Leerzeichen und weichen Trennstrichen, mit Trennstrich.
    private func longestPart(_ title: String) -> String {
        let parts = title.components(separatedBy: "\u{00AD}")
        let words = parts.enumerated().flatMap { index, part in
            (index < parts.count - 1 ? part + "-" : part).components(separatedBy: " ")
        }
        return words.max { $0.count < $1.count } ?? title
    }

    private func name(_ flow: Flow, isOn: Bool, font: Font) -> some View {
        Text(flow.title).font(font).foregroundStyle(isOn ? Palette.onInk : Palette.ink)
    }
}

/// Gleich breite, gleich hohe Kacheln in einer Reihe; ist eine zu schmal für ihren Inhalt, je zwei nebeneinander.
struct EqualTiles: Layout {
    var spacing: CGFloat = 6

    private func measure(_ width: CGFloat, _ subviews: Subviews) -> (columns: Int, size: CGSize) {
        let least = subviews.map { $0.sizeThatFits(ProposedViewSize(width: 0, height: nil)).width }.max() ?? 0
        let count = max(1, subviews.count)
        let single = (width - CGFloat(count - 1) * spacing) / CGFloat(count)
        let columns = least <= single ? count : min(2, count)
        let side = max(0, (width - CGFloat(columns - 1) * spacing) / CGFloat(columns))
        let height = subviews.map { $0.sizeThatFits(ProposedViewSize(width: side, height: nil)).height }.max() ?? 0
        return (columns, CGSize(width: side, height: height))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 353
        guard !subviews.isEmpty else { return CGSize(width: width, height: 0) }
        let tile = measure(width, subviews)
        let rows = CGFloat((subviews.count + tile.columns - 1) / tile.columns)
        return CGSize(width: width, height: rows * tile.size.height + (rows - 1) * spacing)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }
        let tile = measure(bounds.width, subviews)
        for (index, view) in subviews.enumerated() {
            let x = bounds.minX + CGFloat(index % tile.columns) * (tile.size.width + spacing)
            let y = bounds.minY + CGFloat(index / tile.columns) * (tile.size.height + spacing)
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(tile.size))
        }
    }
}

/// Zeilen, die umbrechen (Chips).
struct FlowRows: Layout {
    var spacing: CGFloat = 8
    /// Abstand der Zeilen, ohne Angabe wie `spacing`.
    var lineSpacing: CGFloat? = nil

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 360
        var x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 0
        for s in subviews {
            let sz = s.sizeThatFits(ProposedViewSize(width: width, height: nil))
            if x + sz.width > width, x > 0 { x = 0; y += rowH + (lineSpacing ?? spacing); rowH = 0 }
            x += sz.width + spacing
            rowH = max(rowH, sz.height)
        }
        return CGSize(width: width, height: y + rowH)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowH: CGFloat = 0
        for s in subviews {
            let sz = s.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            if x + sz.width > bounds.maxX, x > bounds.minX { x = bounds.minX; y += rowH + (lineSpacing ?? spacing); rowH = 0 }
            s.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(sz))
            x += sz.width + spacing
            rowH = max(rowH, sz.height)
        }
    }
}

// MARK: Monat zum Antippen

/// Monatskalender, in dem man einen Tag wählt. Anders als der des iPhones beginnt er ohne Auswahl: Niemand übernimmt
/// aus Versehen einen vorgeschlagenen Tag. Nach der Wahl zeigt das Band des Kalenders, welche Tage die App als Periode
/// einträgt.
struct MonthPick: View {
    @Binding var day: Date?
    let range: ClosedRange<Date>
    /// Tage, die ab dem gewählten eingetragen werden (`Diary.logFirstPeriod`), höchstens bis heute.
    let periodLength: Int
    @State private var month: Date

    init(day: Binding<Date?>, range: ClosedRange<Date>, periodLength: Int) {
        _day = day
        self.periodLength = max(1, periodLength)
        self.range = CycleMath.day(range.lowerBound)...CycleMath.day(range.upperBound)
        _month = State(initialValue: CycleMath.monthStart(day.wrappedValue ?? range.upperBound))
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Text(month.monthYear)
                    .font(Typo.section)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                IconButton(systemImage: "chevron.left", label: T("cal.prev")) { shift(-1) }
                    .disabled(!canShift(-1))
                    .opacity(canShift(-1) ? 1 : 0.35)
                IconButton(systemImage: "chevron.right", label: T("cal.next")) { shift(1) }
                    .disabled(!canShift(1))
                    .opacity(canShift(1) ? 1 : 0.35)
            }
            HStack(spacing: 0) {
                ForEach(Array(CycleMath.weekdaySymbols(AppLanguageChoice.locale).enumerated()), id: \.offset) { _, name in
                    Text(name)
                        .font(Typo.note)
                        .foregroundStyle(Palette.mute)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)
            ForEach(CycleMath.weeks(of: month), id: \.self) { monday in
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { i in
                        cell(CycleMath.add(i, to: monday), column: i)
                    }
                }
            }
            // Der Platz ist immer frei: Beim Antippen springt nichts.
            HStack(spacing: 6) {
                PeriodSign()
                Text(T("legend.period")).font(Typo.note).foregroundStyle(Palette.mute)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .opacity(day == nil ? 0 : 1)
            .accessibilityHidden(true)
        }
        // Sieben Spalten: Größere Ziffern passten nicht mehr nebeneinander.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    @ViewBuilder private func cell(_ d: Date, column: Int) -> some View {
        if CycleMath.calendar.isDate(d, equalTo: month, toGranularity: .month) {
            let isOn = d == day
            let isOpen = range.contains(d)
            let isPeriod = self.isPeriod(d)
            Button {
                day = d
                Haptics.tick()
            } label: {
                Text(verbatim: "\(CycleMath.calendar.component(.day, from: d))")
                    .font(isOn ? Typo.bodyStrong : Typo.body)
                    .foregroundStyle(isOn ? Palette.onInk : (isOpen ? Palette.ink : Palette.mute))
                    .frame(width: 40, height: 40)
                    .background(isOn ? Palette.ink : Color.clear, in: Circle())
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background { if isPeriod { band(d, column: column) } }
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!isOpen)
            .accessibilityLabel(isPeriod ? d.longDay + ", " + T("legend.period") : d.longDay)
            .accessibilityAddTraits(isOn ? [.isSelected] : [])
        } else {
            Color.clear.frame(maxWidth: .infinity, minHeight: 44).accessibilityHidden(true)
        }
    }

    private func isPeriod(_ d: Date) -> Bool {
        guard let day, d <= range.upperBound else { return false }
        return (0..<periodLength).contains(CycleMath.days(from: day, to: d))
    }

    /// Ein Stück des Bandes: rund am ersten und letzten Tag und am Rand der Zeile, sonst ohne Lücke zum Nachbartag.
    private func band(_ d: Date, column: Int) -> some View {
        let before = CycleMath.add(-1, to: d), after = CycleMath.add(1, to: d)
        let isFirst = !isPeriod(before), isLast = !isPeriod(after)
        let opens = isFirst || column == 0 || !CycleMath.calendar.isDate(before, equalTo: month, toGranularity: .month)
        let closes = isLast || column == 6 || !CycleMath.calendar.isDate(after, equalTo: month, toGranularity: .month)
        return Canvas { context, size in
            let height: CGFloat = 40
            let side: CGFloat = max(0, (size.width - height) / 2)
            let left: CGFloat = isFirst ? side : opens ? 3 : 0
            let right: CGFloat = isLast ? side : closes ? 3 : 0
            let rect = CGRect(x: left, y: (size.height - height) / 2, width: size.width - left - right, height: height)
            let start: CGFloat = opens ? height / 2 : 0
            let end: CGFloat = closes ? height / 2 : 0
            let shape = UnevenRoundedRectangle(topLeadingRadius: start, bottomLeadingRadius: start, bottomTrailingRadius: end,
                                               topTrailingRadius: end)
            context.fill(shape.path(in: rect), with: .color(Palette.band))
        }
        .accessibilityHidden(true)
    }

    private func canShift(_ by: Int) -> Bool {
        guard let m = CycleMath.calendar.date(byAdding: .month, value: by, to: month) else { return false }
        return by < 0 ? month > range.lowerBound : m <= range.upperBound
    }

    private func shift(_ by: Int) {
        guard canShift(by), let m = CycleMath.calendar.date(byAdding: .month, value: by, to: month) else { return }
        withAnimation(Motion.selectAnimation) { month = m }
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
