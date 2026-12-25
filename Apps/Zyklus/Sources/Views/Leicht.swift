import SwiftUI
import PhotoCore

// Bausteine des Stils „Calendula hell“ (entwuerfe/v3, Projektstandard Design 14.12.2026): weiße Karten mit Radius 20
// und sehr leichtem Schatten, feine Trennlinien, runde Auswahlfelder, Pillenknöpfe, dicke und dünne Linien. Farben und
// Schriften nur aus `Palette` und `Typo` (Recipe.swift).

enum Leicht {
    /// Radius der Karten.
    static let radius: CGFloat = 20
    /// Innenabstand der Karten.
    static let padding: CGFloat = 20
    /// Seitenrand der Bildschirme.
    static let gutter: CGFloat = 16
    /// Freiraum am Ende jeder Seite, damit die letzte Karte nicht an der Menüleiste klebt.
    static let pageBottom: CGFloat = 24
}

// MARK: Grund und Karten

extension View {
    /// Kühles Hellgrau als Hintergrund eines Bildschirms.
    func appBackground() -> some View {
        background(Palette.bg.ignoresSafeArea())
    }

    /// Deckender Streifen hinter Uhr und Akku: Auf Seiten ohne Kopfleiste liefe der Inhalt sonst beim Rollen unter die
    /// Uhrzeit.
    func coversStatusBar(_ color: Color = Palette.bg) -> some View {
        overlay(alignment: .top) {
            Color.clear
                .frame(height: 1)
                .background(color, ignoresSafeAreaEdges: .top)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// Schrift wächst mit, höchstens bis zur zweiten der fünf besonders großen Stufen: Darüber bräche jedes längere Wort
    /// mitten im Wort um.
    func limitsLargestType() -> some View {
        dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Weiße Karte: Radius 20, sehr leichter Schatten (hell) bzw. feine Kante (dunkel).
    func cardStyle(padding: CGFloat = Leicht.padding) -> some View {
        modifier(CardStyle(padding: padding))
    }
}

struct CardStyle: ViewModifier {
    var padding: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: Leicht.radius, style: .continuous)
                    .fill(Palette.surface)
                    .shadow(color: Palette.shadow, radius: 8, x: 0, y: 4)
            }
            .overlay {
                RoundedRectangle(cornerRadius: Leicht.radius, style: .continuous)
                    .strokeBorder(Palette.cardEdge, lineWidth: 1)
            }
    }
}

/// Karte mit senkrecht gestapeltem Inhalt.
struct Card<Content: View>: View {
    var spacing: CGFloat
    var padding: CGFloat
    let content: Content

    init(spacing: CGFloat = 0, padding: CGFloat = Leicht.padding, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) { content }
            .cardStyle(padding: padding)
    }
}

/// Feine Trennlinie (#ECEDF0).
struct Hairline: View {
    var body: some View {
        Rectangle().fill(Palette.line).frame(height: 1).accessibilityHidden(true)
    }
}

/// Kartentitel links, optional ein Zusatz rechts (z. B. „geschätzt“ oder ein Textknopf).
struct CardHeader<Trailing: View>: View {
    let title: String
    let trailing: Trailing

    init(_ title: String, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.trailing = trailing()
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(title)
                .font(Typo.sheetTitle)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            trailing
        }
    }
}

extension CardHeader where Trailing == EmptyView {
    init(_ title: String) {
        self.init(title) { EmptyView() }
    }
}

/// Titel eines Blatts in der Leiste oben, in der App-Titelschrift `Typo.sheetTitle` (SF Pro halbfett; Blindtest v9: eine Schrift-Linie).
/// Steht als `ToolbarItem(placement: .principal)`; `navigationTitle` bleibt für Bedienungshilfen gesetzt.
struct SheetTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Typo.sheetTitle)
            .foregroundStyle(Palette.ink)
            .lineLimit(1)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Kleiner Pfeil nach rechts am Zeilenende.
struct Chevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 14, weight: .regular))
            .foregroundStyle(Palette.mute)
            .accessibilityHidden(true)
    }
}

// MARK: Zeilen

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

/// Zeile in einer Karte: Etikett links (grau), Inhalt rechts, feine Linie darunter (abschaltbar für die letzte Zeile).
struct RuledRow<Content: View>: View {
    let label: String
    var showsLine: Bool
    let content: Content
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .subheadline) private var labelWidth: CGFloat = 104

    init(_ label: String, showsLine: Bool = true, @ViewBuilder content: () -> Content) {
        self.label = label
        self.showsLine = showsLine
        self.content = content()
    }

    var body: some View {
        LabelColumn(labelWidth: labelWidth, forceStack: typeSize.isAccessibilitySize) {
            Text(label)
                .font(Typo.label)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 6) { content }
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { if showsLine { Hairline() } }
    }
}

/// Zeile „Titel (· Zusatz) ………… Wert ›“ (mindestens 48 pt hoch, ganze Zeile antippbar).
struct MeRowLabel: View {
    let title: String
    let value: String?
    var detail: String? = nil
    var color: Color = Palette.ink
    var chevron: Bool = true

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(Typo.body)
                    .foregroundStyle(color)
                    .multilineTextAlignment(.leading)
                if let detail {
                    Text(detail)
                        .font(Typo.note)
                        .foregroundStyle(Palette.mute)
                        .multilineTextAlignment(.leading)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let value {
                Text(verbatim: value).font(Typo.body).foregroundStyle(Palette.mute).multilineTextAlignment(.trailing)
            }
            if chevron { Chevron() }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// Textknopf (mindestens 44 pt hoch), optional mit Pfeil.
struct LineButtonLabel: View {
    let title: String
    var color: Color = Palette.coralText
    var chevron: Bool = true

    var body: some View {
        HStack(spacing: 6) {
            Text(title).font(Typo.bodyStrong).foregroundStyle(color).multilineTextAlignment(.leading)
            if chevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(color)
                    .accessibilityHidden(true)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }
}

// MARK: Bedienelemente

/// Farbton einer Gruppe im Eintragen-Blatt. Gewählte Felder sind getönt, halbfett und tragen einen Haken; voll gefüllt
/// sähen sie aus wie ein Aktionsknopf. Zwei Töne: Apricot, Himmelblau für Fruchtbares.
enum GroupTone {
    case coral, teal, neutral

    /// Fläche eines gewählten Felds.
    var tint: Color {
        switch self {
        case .coral, .neutral: return Palette.coralSelect
        case .teal: return Palette.fertileSelect
        }
    }

    /// Schrift auf `tint` (Kontraste siehe `Palette`).
    var text: Color {
        switch self {
        case .coral, .neutral: return Palette.coralSelectText
        case .teal: return Palette.fertileText
        }
    }

}

/// Rundes Auswahlfeld (Kapsel, mindestens 44 pt hoch): ungewählt ruhige helle Fläche, gewählt getönt, halbfett und mit
/// Haken. Die Auswahl ist also auch ohne Farbe erkennbar. Ohne `minimumScaleFactor`: damit blieb „Ich“ einmal leer.
struct ChoiceChip: View {
    let title: String
    let isOn: Bool
    var tone: GroupTone = .neutral
    /// Fläche im ungewählten Zustand.
    var fill: Color = Palette.chipFill
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if isOn {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .semibold))
                        .accessibilityHidden(true)
                }
                Text(title)
                    .font(isOn ? Typo.bodyStrong : Typo.body)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(isOn ? tone.text : Palette.ink)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .frame(minWidth: 44, minHeight: 46)
            .background(isOn ? tone.tint : fill, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }
}

/// Umschalter mit zwei Feldern: das gewählte liegt weiß auf der grauen Schiene. Passen die Wörter nicht nebeneinander,
/// stehen die Felder untereinander.
struct SegmentPair<Value: Hashable>: View {
    let options: [(value: Value, title: String)]
    @Binding var selection: Value

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) { segments }
            VStack(spacing: 0) { segments }
        }
        .padding(4)
        .background(Palette.track, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
    }

    private var segments: some View {
        ForEach(options.indices, id: \.self) { index in
            segment(options[index].value, options[index].title)
        }
    }

    private func segment(_ value: Value, _ title: String) -> some View {
        let isOn = selection == value
        return Button {
            guard !isOn else { return }
            selection = value
            Haptics.tick()
        } label: {
            Text(title)
                .font(isOn ? Typo.bodyStrong : Typo.body)
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(isOn ? Palette.segment : Color.clear, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }
}

/// „nein“ einer Frage („keine Blutung“, „nichts davon“, „kein Ausfluss“) als echte, aber zurückhaltende Kapsel am Ende
/// der Gruppe (Blindtest v12: der kleine graue Kreis-Knopf war deutlich schwächer als die Felder und leicht zu übersehen;
/// v11: als gleiche Kapsel zwischen den Merkmalen sah es aus wie ein Merkmal). Gleiche Form und Höhe wie `ChoiceChip`,
/// aber gestrichelter Rand in Nebentext-Grau und Schrift in Nebentext-Grau (#6B7280 auf Weiß 4,8:1, dunkel 6,2:1), ohne
/// Fläche – bleibt damit neben den randlosen Feldern (Blindtest v22) die zurückhaltende Text-Kapsel.
/// Gewählt wie jedes Feld: getönt ohne Rand, halbfett und mit Haken.
struct NoneChip: View {
    let title: String
    let isOn: Bool
    var tone: GroupTone = .neutral
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if isOn {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .semibold))
                        .accessibilityHidden(true)
                }
                Text(title)
                    .font(isOn ? Typo.bodyStrong : Typo.body)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(isOn ? tone.text : Palette.mute)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .frame(minWidth: 44, minHeight: 46)
            .background(isOn ? tone.tint : Color.clear, in: Capsule())
            .overlay(
                Capsule().strokeBorder(isOn ? Color.clear : Palette.mute.opacity(0.7),
                                       style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
            )
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }
}

/// Breiter Knopf in Pillenform, 56 pt hoch: Koralle (Hauptknopf, einzige Handlungsfarbe) oder ruhig (weiß mit feinem
/// Rand). Gesperrt bleibt die Schrift lesbar: ruhige Fläche mit Nebentext statt verblasster Koralle.
struct PillButtonStyle: ButtonStyle {
    enum Kind { case coral, quiet }
    var kind: Kind = .coral
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.bodyStrong)
            .multilineTextAlignment(.center)
            .foregroundStyle(foreground)
            .padding(.horizontal, 24)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(background, in: Capsule())
            .overlay(Capsule().strokeBorder(border, lineWidth: 1))
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
    }

    private var foreground: Color {
        guard isEnabled else { return Palette.mute }
        return kind == .coral ? Palette.onAction : Palette.ink
    }

    private var background: Color {
        guard isEnabled else { return Palette.chipFill }
        return kind == .coral ? Palette.action : Palette.surface
    }

    private var border: Color {
        isEnabled && kind == .coral ? Color.clear : Palette.line
    }
}

/// Runder Knopf mit Pfeil (Monatswechsel, Tag vor/zurück), 44 pt.
struct RoundIconButton: View {
    let systemImage: String
    let label: String
    var fill: Color = Palette.surface
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44)
                .background(fill, in: Circle())
                .shadow(color: Palette.shadow, radius: 6, x: 0, y: 2)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Punkte für Häufigkeiten („●●●●○○“ = in 4 von 6 Zyklen).
struct DotMeter: View {
    let count: Int
    let total: Int

    var body: some View {
        let n = min(max(total, 0), 12)
        HStack(spacing: 4) {
            ForEach(0..<n, id: \.self) { i in
                Circle()
                    .fill(i < count ? Palette.coral : Color.clear)
                    .overlay(Circle().strokeBorder(Palette.coral, lineWidth: 1.2))
                    .frame(width: 9, height: 9)
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: Dünne Linien und Raute

/// Geschätzte Tage: dünne waagrechte Linien. Eingetragenes ist überall eine einzige dicke Linie, die Schätzung ist auch
/// ohne Farbe daran zu erkennen, dass sie nur aus feinen Linien besteht.
struct ThinLines: View {
    let count: Int
    let color: Color
    /// Läuft in den Nachbartag weiter (dann ohne rundes Ende und ohne Rand).
    var joinsBefore = false
    var joinsAfter = false
    var inset: CGFloat = 0
    private static let line: CGFloat = 2.2

    var body: some View {
        VStack(spacing: 2) {
            ForEach(0..<count, id: \.self) { _ in
                BandShape(joinsBefore: joinsBefore, joinsAfter: joinsAfter).fill(color).frame(height: Self.line)
            }
        }
        .padding(.leading, joinsBefore ? 0 : inset)
        .padding(.trailing, joinsAfter ? 0 : inset)
        .accessibilityHidden(true)
    }
}

/// Waagrechtes Band: rund, wo es endet, gerade, wo es in den Nachbartag weiterläuft.
struct BandShape: Shape {
    var joinsBefore = false
    var joinsAfter = false

    func path(in rect: CGRect) -> Path {
        let r = rect.height / 2
        return UnevenRoundedRectangle(topLeadingRadius: joinsBefore ? 0 : r, bottomLeadingRadius: joinsBefore ? 0 : r,
                                      bottomTrailingRadius: joinsAfter ? 0 : r, topTrailingRadius: joinsAfter ? 0 : r)
            .path(in: rect)
    }
}

/// Raute (Eisprung, geschätzt).
struct Diamond: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY))
        p.closeSubpath()
        return p
    }
}

// MARK: Legende

/// Legende im Kalender. Jede Art hat eine eigene Form (eine dicke Linie, drei, zwei oder eine dünne, Raute, Punkt), damit
/// sie auch ohne Farbe unterscheidbar ist.
struct LegendItem: View {
    /// `forecastEarly`: Vorausberechnung mit „früher möglich“ davor, `fertileOvulation`: fruchtbar mit Eisprung – je ein
    /// Eintrag mit beiden Zeichen (Blindtest v15: Legende kürzer).
    enum Kind { case period, possible, forecast, forecastEarly, fertile, fertileOvulation, ovulation, entry }
    let kind: Kind
    let title: String

    var body: some View {
        HStack(spacing: 8) {
            LegendSwatch(kind: kind)
            Text(title).font(Typo.note).foregroundStyle(Palette.mute)
        }
    }
}

/// Nur das Zeichen der Legende (18 × 11 pt).
struct LegendSwatch: View {
    let kind: LegendItem.Kind

    var body: some View {
        swatch
            .frame(width: 18, height: 11)
            .accessibilityHidden(true)
    }

    @ViewBuilder private var swatch: some View {
        switch kind {
        case .period:
            Capsule().fill(Palette.coral).frame(height: 9)
        case .possible:
            ThinLines(count: 1, color: Palette.coral)
        case .forecast, .forecastEarly:
            ThinLines(count: 3, color: Palette.coral)
        case .fertile, .fertileOvulation:
            ThinLines(count: 2, color: Palette.fertile)
        case .ovulation:
            Diamond().fill(Palette.ovulation).frame(width: 10, height: 10)
        case .entry:
            Circle().fill(Palette.mute).frame(width: 7, height: 7)
        }
    }
}

// MARK: Monat zum Antippen

/// Monatskalender, in dem man einen Tag wählt. Anders als der des iPhones beginnt er ohne Auswahl: Niemand übernimmt
/// aus Versehen einen vorgeschlagenen Tag.
struct MonthPick: View {
    @Binding var day: Date?
    let range: ClosedRange<Date>
    @State private var month: Date

    init(day: Binding<Date?>, range: ClosedRange<Date>) {
        _day = day
        self.range = CycleMath.day(range.lowerBound)...CycleMath.day(range.upperBound)
        _month = State(initialValue: CycleMath.monthStart(day.wrappedValue ?? range.upperBound))
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Text(month.monthYear)
                    .font(Typo.sheetTitle)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                RoundIconButton(systemImage: "chevron.left", label: T("cal.prev"), fill: Palette.inset) { shift(-1) }
                    .disabled(!canShift(-1))
                    .opacity(canShift(-1) ? 1 : 0.35)
                RoundIconButton(systemImage: "chevron.right", label: T("cal.next"), fill: Palette.inset) { shift(1) }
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
                        cell(CycleMath.add(i, to: monday))
                    }
                }
            }
        }
        // Sieben Spalten: Größere Ziffern passten nicht mehr nebeneinander.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    @ViewBuilder private func cell(_ d: Date) -> some View {
        if CycleMath.calendar.isDate(d, equalTo: month, toGranularity: .month) {
            let isOn = d == day
            let isOpen = range.contains(d)
            Button {
                day = d
                Haptics.tick()
            } label: {
                Text(verbatim: "\(CycleMath.calendar.component(.day, from: d))")
                    .font(isOn ? Typo.calendarDay.weight(.semibold) : Typo.calendarDay)
                    .foregroundStyle(isOn ? Palette.onAction : (isOpen ? Palette.ink : Palette.mute))
                    .frame(width: 40, height: 40)
                    .background(isOn ? Palette.action : Color.clear, in: Circle())
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!isOpen)
            .accessibilityLabel(d.longDay)
            .accessibilityAddTraits(isOn ? [.isSelected] : [])
        } else {
            Color.clear.frame(maxWidth: .infinity, minHeight: 44).accessibilityHidden(true)
        }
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
