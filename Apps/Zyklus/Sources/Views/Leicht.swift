import SwiftUI
import PhotoCore

// Bausteine des Stils „Calendula hell“ (entwuerfe/v3, Projektstandard Design 14.12.2026): weiße Karten mit Radius 20
// und sehr leichtem Schatten, feine Trennlinien, runde Auswahlfelder, Pillenknöpfe, das Zyklus-Band. Farben und
// Schriften nur aus `Palette` und `Typo` (Recipe.swift).

enum Leicht {
    /// Radius der Karten.
    static let radius: CGFloat = 20
    /// Innenabstand der Karten.
    static let padding: CGFloat = 20
    /// Seitenrand der Bildschirme.
    static let gutter: CGFloat = 16
}

// MARK: Grund und Karten

extension View {
    /// Kühles Hellgrau als Hintergrund eines Bildschirms.
    func appBackground() -> some View {
        background(Palette.bg.ignoresSafeArea())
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

/// Kleiner Pfeil nach rechts am Zeilenende.
struct Chevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 14, weight: .regular))
            .foregroundStyle(Palette.mute)
            .accessibilityHidden(true)
    }
}

/// Feines Linien-Symbol in einheitlicher Strichstärke.
struct LineIcon: View {
    let systemImage: String
    var color: Color = Palette.ink

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 19, weight: .light))
            .foregroundStyle(color)
            .frame(width: 26)
            .accessibilityHidden(true)
    }
}

/// Zahlen in einem Satz groß, gerundet und leicht („Periode voraussichtlich in **4** Tagen“).
enum BigNumberText {
    static func make(_ s: String, numberFont: Font = Typo.display, textFont: Font = Typo.emphasis) -> Text {
        var result = Text(verbatim: "")
        var current = ""
        var currentIsDigit = false
        for ch in s {
            let isDigit = ch.isNumber
            if isDigit != currentIsDigit, !current.isEmpty {
                result = result + piece(current, digit: currentIsDigit, numberFont: numberFont, textFont: textFont)
                current = ""
            }
            currentIsDigit = isDigit
            current.append(ch)
        }
        if !current.isEmpty { result = result + piece(current, digit: currentIsDigit, numberFont: numberFont, textFont: textFont) }
        return result
    }

    private static func piece(_ s: String, digit: Bool, numberFont: Font, textFont: Font) -> Text {
        Text(verbatim: s).font(digit ? numberFont : textFont)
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

/// Zeile „Symbol · Titel (· Zusatz) ………… Wert ›“ (mindestens 48 pt hoch, ganze Zeile antippbar).
struct MeRowLabel: View {
    let title: String
    let value: String?
    var detail: String? = nil
    var systemImage: String? = nil
    var color: Color = Palette.ink
    var iconColor: Color = Palette.mute
    var chevron: Bool = true

    var body: some View {
        HStack(spacing: 14) {
            if let systemImage { LineIcon(systemImage: systemImage, color: iconColor) }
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

/// Farbton einer Gruppe im Eintragen-Blatt: Symbol auf heller Tönung, gewählte Auswahlfelder voll gefüllt.
/// Wenige Töne aus der Marke (Koralle, Ringelblume, Himmelblau, Tinte), damit es ruhig bleibt.
enum GroupTone {
    case coral, marigold, teal, neutral

    /// Fläche eines gewählten Auswahlfelds.
    var fill: Color {
        switch self {
        case .coral: return Palette.coralText
        case .marigold: return Palette.marigold
        case .teal: return Palette.fertileText
        case .neutral: return Palette.ink
        }
    }

    /// Schrift auf `fill`.
    var onFill: Color {
        switch self {
        case .coral: return Palette.onCoral
        case .marigold: return Palette.onMarigold
        case .teal: return Palette.onFertile
        case .neutral: return Palette.onInk
        }
    }

    /// Helle Tönung hinter dem Gruppen-Symbol.
    var tint: Color {
        switch self {
        case .coral: return Palette.coralTint
        case .marigold: return Palette.marigoldTint
        case .teal: return Palette.fertileTint
        case .neutral: return Palette.inset
        }
    }

    /// Farbe des Gruppen-Symbols.
    var icon: Color {
        switch self {
        case .coral: return Palette.coralText
        case .marigold: return Palette.marigoldText
        case .teal: return Palette.fertileText
        case .neutral: return Palette.ink
        }
    }
}

/// Rundes Auswahlfeld (Kapsel, mindestens 44 pt hoch). Gewählt: voll gefüllt im Ton der Gruppe mit Haken.
struct ChoiceChip: View {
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
            .foregroundStyle(isOn ? tone.onFill : Palette.ink)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .frame(minWidth: 44, minHeight: 46)
            .background(isOn ? tone.fill : Palette.surface, in: Capsule())
            .overlay(Capsule().strokeBorder(isOn ? tone.fill : Palette.line, lineWidth: 1))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }
}

/// Gruppen-Symbol: feines SF-Symbol auf einer hellen runden Tönung (einheitlich in Eintragen und „Ich“).
struct ToneIcon: View {
    let systemImage: String
    var tone: GroupTone = .neutral
    var size: CGFloat = 32

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: size * 0.5, weight: .regular))
            .foregroundStyle(tone.icon)
            .frame(width: size, height: size)
            .background(tone.tint, in: Circle())
            .accessibilityHidden(true)
    }
}

/// Großer Knopf in Pillenform: schwarz (Hauptknopf, auch Speichern), Koralle (dunkle Koralle, nur ausnahmsweise) oder
/// ruhig (weiß mit feinem Rand).
struct PillButtonStyle: ButtonStyle {
    enum Kind { case ink, coral, quiet }
    var kind: Kind = .ink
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
            .overlay(Capsule().strokeBorder(kind == .quiet ? Palette.line : Color.clear, lineWidth: 1))
            .contentShape(Capsule())
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.45)
    }

    private var foreground: Color {
        switch kind {
        case .ink: return Palette.onInk
        case .coral: return Palette.onCoral
        case .quiet: return Palette.ink
        }
    }

    private var background: Color {
        switch kind {
        case .ink: return Palette.ink
        case .coral: return Palette.coralText
        case .quiet: return Palette.surface
        }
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

// MARK: Streifen und Raute

/// Schräge Streifen (= erwartet, geschätzt). Nur im Zyklus-Band, im Kalender und in der Legende.
struct Stripes: View {
    var color: Color
    var spacing: CGFloat = 4
    var lineWidth: CGFloat = 1.3

    var body: some View {
        Canvas { context, size in
            Stripes.draw(in: context, clip: Path(CGRect(origin: .zero, size: size)), rect: CGRect(origin: .zero, size: size),
                         color: color, spacing: spacing, lineWidth: lineWidth)
        }
        .accessibilityHidden(true)
    }

    static func draw(in context: GraphicsContext, clip: Path, rect: CGRect, color: Color, spacing: CGFloat = 4, lineWidth: CGFloat = 1.3) {
        guard rect.width > 0, rect.height > 0 else { return }
        context.drawLayer { layer in
            layer.clip(to: clip)
            var path = Path()
            var x = rect.minX - rect.height
            while x < rect.maxX {
                path.move(to: CGPoint(x: x, y: rect.maxY))
                path.addLine(to: CGPoint(x: x + rect.height, y: rect.minY))
                x += spacing
            }
            layer.stroke(path, with: .color(color), lineWidth: lineWidth)
        }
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

// MARK: Zyklus-Band

/// Ein Zyklus als feines Band (Kalender: Zyklus des gewählten Tages). Formen statt nur Farben: gefüllter Balken =
/// Periode (eingetragen), gestreifter Balken mit Rand = erwartet, himmelblaue Linie = fruchtbar (geschätzt), Raute =
/// Eisprung (geschätzt, Ringelblume), senkrechter Strich = heute. Alle Tage 1-basiert. Beschriftungen überlappen nie (wer keinen Platz
/// hat, entfällt).
struct CycleRibbon: View {
    let days: Int
    let periodDays: Int
    let today: Int?
    let fertile: ClosedRange<Int>?
    let ovulation: Int?
    let nextPeriod: ClosedRange<Int>?
    let startLabel: String
    /// Beschriftung unter den fruchtbaren Tagen (Himmelblau).
    let ovulationLabel: String?
    let endLabel: String?
    /// Wort über dem Heute-Strich („heute“).
    let todayLabel: String
    /// Datum unter dem Heute-Strich.
    var todayDateLabel: String? = nil
    @ScaledMetric(relativeTo: .footnote) private var labelLine: CGFloat = 18

    var body: some View {
        Canvas { context, size in
            draw(context, size: size)
        }
        .frame(height: labelLine * 2 + 46)
        .accessibilityHidden(true)
    }

    private func draw(_ context: GraphicsContext, size: CGSize) {
        let n = max(days, 1)
        let width = size.width
        let unit = width / CGFloat(n)
        // Wort über dem Heute-Strich vorab messen: der Strich beginnt erst 6 pt unter dem Wort (Blindtest v4, Kalender).
        let todayText = context.resolve(Text(todayLabel).font(Typo.kicker).foregroundColor(Palette.ink))
        let todaySize = todayLabel.isEmpty ? CGSize.zero : todayText.measure(in: CGSize(width: size.width, height: labelLine * 2))
        let top = max(labelLine, todaySize.height) + 6
        let barY = top + 12
        let barHeight: CGFloat = 12
        func left(_ d: Int) -> CGFloat { CGFloat(d - 1) * unit }
        func center(_ d: Int) -> CGFloat { (CGFloat(d) - 0.5) * unit }
        func bar(_ range: ClosedRange<Int>) -> CGRect {
            let lo = min(max(range.lowerBound, 1), n), hi = min(max(range.upperBound, lo), n)
            return CGRect(x: left(lo), y: barY - barHeight / 2, width: CGFloat(hi - lo + 1) * unit, height: barHeight)
        }

        // Spur
        var track = Path()
        track.move(to: CGPoint(x: 0, y: barY))
        track.addLine(to: CGPoint(x: width, y: barY))
        context.stroke(track, with: .color(Palette.track), style: StrokeStyle(lineWidth: 2, lineCap: .round))

        if periodDays > 0 {
            let r = bar(1...periodDays)
            context.fill(Path(roundedRect: r, cornerRadius: barHeight / 2), with: .color(Palette.coral))
        }
        if let fertile {
            let r = bar(fertile)
            var line = Path()
            line.move(to: CGPoint(x: r.minX + 2, y: barY))
            line.addLine(to: CGPoint(x: r.maxX - 2, y: barY))
            context.stroke(line, with: .color(Palette.fertile), style: StrokeStyle(lineWidth: 4, lineCap: .round))
        }
        if let nextPeriod {
            let r = bar(nextPeriod).insetBy(dx: 1, dy: 0.75)
            let shape = Path(roundedRect: r, cornerRadius: r.height / 2)
            Stripes.draw(in: context, clip: shape, rect: r, color: Palette.coral, spacing: 4, lineWidth: 1.4)
            context.stroke(shape, with: .color(Palette.coral), lineWidth: 1.5)
        }
        if let ovulation, ovulation >= 1, ovulation <= n {
            let c = center(ovulation)
            let diamond = Diamond().path(in: CGRect(x: c - 7, y: barY - 7, width: 14, height: 14))
            context.fill(diamond, with: .color(Palette.marigold))
            context.stroke(diamond, with: .color(Palette.surface), lineWidth: 1.5)
        }

        // Heute: senkrechter Strich mit Wort darüber.
        var todayX: CGFloat?
        if let today, today >= 1 {
            let x = center(min(today, n))
            todayX = x
            var line = Path()
            line.move(to: CGPoint(x: x, y: top))
            line.addLine(to: CGPoint(x: x, y: barY + 12))
            context.stroke(line, with: .color(Palette.ink), style: StrokeStyle(lineWidth: 2, lineCap: .round))
            if !todayLabel.isEmpty {
                let lx = min(max(x - todaySize.width / 2, 0), max(0, width - todaySize.width))
                context.draw(todayText, at: CGPoint(x: lx, y: 0), anchor: .topLeading)
            }
        }

        // Beschriftungen darunter: Beginn, Ende, Heute-Datum, fruchtbar – in dieser Rangfolge, ohne Überlappung.
        let labelY = barY + 16
        var placed: [CGRect] = []
        func place(_ string: String?, at x: CGFloat, anchor: UnitPoint, color: Color) {
            guard let string, !string.isEmpty else { return }
            let t = context.resolve(Text(string).font(Typo.note).foregroundColor(color))
            let s = t.measure(in: CGSize(width: width, height: labelLine * 2))
            var minX = x - s.width * anchor.x
            minX = min(max(minX, 0), max(0, width - s.width))
            let rect = CGRect(x: minX, y: labelY, width: s.width, height: s.height)
            guard !placed.contains(where: { $0.insetBy(dx: -6, dy: 0).intersects(rect) }) else { return }
            placed.append(rect)
            context.draw(t, at: CGPoint(x: minX, y: labelY), anchor: .topLeading)
        }
        place(startLabel, at: 0, anchor: .leading, color: Palette.mute)
        place(endLabel, at: width, anchor: .trailing, color: Palette.mute)
        if let todayX { place(todayDateLabel, at: todayX, anchor: .center, color: Palette.mute) }
        if let fertile {
            let r = bar(fertile)
            place(ovulationLabel, at: r.midX, anchor: .center, color: Palette.fertileText)
        }
    }
}

/// Legende unter Band und Kalender. Jede Art hat eine eigene Form (gefüllt, gestreift mit Rand, Linie, Raute, Punkt),
/// damit sie auch ohne Farbe unterscheidbar ist.
struct LegendItem: View {
    enum Kind { case period, forecast, fertile, ovulation, entry }
    let kind: Kind
    let title: String

    var body: some View {
        HStack(spacing: 8) {
            LegendSwatch(kind: kind)
            Text(title).font(Typo.note).foregroundStyle(Palette.mute)
        }
    }
}

/// Nur das Zeichen der Legende (18 × 10 pt).
struct LegendSwatch: View {
    let kind: LegendItem.Kind

    var body: some View {
        swatch
            .frame(width: 18, height: 10)
            .accessibilityHidden(true)
    }

    @ViewBuilder private var swatch: some View {
        switch kind {
        case .period:
            Capsule().fill(Palette.coral).frame(height: 8)
        case .forecast:
            Stripes(color: Palette.coral, spacing: 3, lineWidth: 1)
                .clipShape(Capsule())
                .overlay(Capsule().strokeBorder(Palette.coral, lineWidth: 1.2))
                .frame(height: 9)
        case .fertile:
            RoundedRectangle(cornerRadius: 4, style: .continuous).fill(Palette.fertileTint)
                .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).strokeBorder(Palette.fertile, lineWidth: 1))
                .frame(height: 10)
        case .ovulation:
            Diamond().fill(Palette.marigold).frame(width: 10, height: 10)
        case .entry:
            Circle().fill(Palette.mute).frame(width: 7, height: 7)
        }
    }
}

// MARK: Zyklus-Bogen

/// Der laufende Zyklus als Bogen (Markenzeichen auf „Heute“, Blindtest 15.12.2026): ein Halbkreis von Tag 1 (links
/// unten) bis zum Ende der erwarteten nächsten Periode (rechts unten), kein voller Ring. Periode (eingetragen) Koralle,
/// fruchtbare Tage Himmelblau, Eisprung als Ringelblumen-Punkt, erwartete Periode als helle Koralle ab dem frühesten
/// möglichen Beginn, heute als dunkler Punkt. Beschriftet direkt an der Grafik statt mit Legende; in der Mitte
/// „Tag 24 · von ca. 29“. Beschriftungen überlappen nie (wer keinen Platz hat, entfällt). Alle Tage 1-basiert.
struct CycleArc: View {
    let days: Int
    let periodDays: Int
    let today: Int?
    let fertile: ClosedRange<Int>?
    let ovulation: Int?
    let nextPeriod: ClosedRange<Int>?
    var periodLabel: String? = nil
    var fertileLabel: String? = nil
    var ovulationLabel: String? = nil
    var nextLabel: String? = nil
    var centerTop: String? = nil
    var centerNumber: String? = nil
    var centerBottom: String? = nil
    @ScaledMetric(relativeTo: .footnote) private var labelLine: CGFloat = 18
    /// Höhe des Mitteltexts (Zahl und Zusatz), wächst mit der Schriftgröße.
    @ScaledMetric(relativeTo: .largeTitle) private var centerHeight: CGFloat = 86
    /// Höhe der optionalen Zeile über der Zahl.
    @ScaledMetric(relativeTo: .subheadline) private var centerTopLine: CGFloat = 22

    private static let lineWidth: CGFloat = 14

    private var bottomReserve: CGFloat { labelLine + 14 }

    var body: some View {
        Canvas { context, size in
            draw(context, size: size)
        }
        .frame(height: 170 + labelLine * 2)
        .frame(maxWidth: .infinity)
        .overlay(alignment: .bottom) {
            VStack(spacing: 0) {
                if let centerTop {
                    Text(centerTop)
                        .font(Typo.label)
                        .foregroundStyle(Palette.mute)
                }
                if let centerNumber {
                    Text(verbatim: centerNumber)
                        .font(Typo.arcNumber)
                        .foregroundStyle(Palette.ink)
                        .monospacedDigit()
                }
                if let centerBottom {
                    Text(centerBottom)
                        .font(Typo.label)
                        .foregroundStyle(Palette.mute)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(maxWidth: 160)
            .padding(.bottom, bottomReserve + 2)
        }
    }

    private func draw(_ context: GraphicsContext, size: CGSize) {
        let n = max(days, 1)
        let lw = Self.lineWidth
        let cy = size.height - bottomReserve
        let cx = size.width / 2
        let r = max(20, min(size.width / 2 - lw / 2 - 2, cy - labelLine - 12 - lw / 2))

        /// Punkt auf dem Bogen: t = 0 links unten, 0,5 oben, 1 rechts unten.
        func point(_ t: CGFloat, _ radius: CGFloat) -> CGPoint {
            let a = Double.pi * (1 + Double(min(max(t, 0), 1)))
            return CGPoint(x: cx + radius * CGFloat(cos(a)), y: cy + radius * CGFloat(sin(a)))
        }
        func arc(_ t0: CGFloat, _ t1: CGFloat) -> Path {
            var path = Path()
            let steps = max(2, Int((t1 - t0) * 160))
            for i in 0...steps {
                let p = point(t0 + (t1 - t0) * CGFloat(i) / CGFloat(steps), r)
                if i == 0 { path.move(to: p) } else { path.addLine(to: p) }
            }
            return path
        }
        /// Anteil am Bogen für die Tage `range`, mit kleinem Abstand an den Enden.
        func span(_ range: ClosedRange<Int>) -> (CGFloat, CGFloat) {
            let lo = min(max(range.lowerBound, 1), n), hi = min(max(range.upperBound, lo), n)
            let gap: CGFloat = 0.006
            let t0 = CGFloat(lo - 1) / CGFloat(n) + gap
            let t1 = CGFloat(hi) / CGFloat(n) - gap
            return (t0, max(t1, t0 + 0.001))
        }
        func middle(_ d: Int) -> CGFloat { (CGFloat(min(max(d, 1), n)) - 0.5) / CGFloat(n) }
        let stroke = StrokeStyle(lineWidth: lw, lineCap: .round)

        context.stroke(arc(0, 1), with: .color(Palette.track), style: stroke)
        if let nextPeriod {
            let s = span(nextPeriod)
            context.stroke(arc(s.0, s.1), with: .color(Palette.coral.opacity(0.35)), style: stroke)
        }
        if let fertile {
            let s = span(fertile)
            context.stroke(arc(s.0, s.1), with: .color(Palette.fertile), style: stroke)
        }
        if periodDays > 0 {
            let s = span(1...periodDays)
            context.stroke(arc(s.0, s.1), with: .color(Palette.coral), style: stroke)
        }
        if let ovulation, ovulation >= 1, ovulation <= n {
            let p = point(middle(ovulation), r)
            let dot = Path(ellipseIn: CGRect(x: p.x - 6, y: p.y - 6, width: 12, height: 12))
            context.fill(dot, with: .color(Palette.marigold))
            context.stroke(dot, with: .color(Palette.surface), lineWidth: 2)
        }
        if let today, today >= 1 {
            let p = point(middle(min(today, n)), r)
            context.fill(Path(ellipseIn: CGRect(x: p.x - 12, y: p.y - 12, width: 24, height: 24)), with: .color(Palette.surface))
            context.fill(Path(ellipseIn: CGRect(x: p.x - 8, y: p.y - 8, width: 16, height: 16)), with: .color(Palette.ink))
        }

        // Beschriftungen: Mitteltext freihalten, dann Periode und nächste Periode unter den Enden, fruchtbar außen,
        // Eisprung innen am Punkt.
        // Freifläche für den Mitteltext plus 12 pt Luft nach oben, damit „Eisprung“ nicht an der Zahl klebt.
        let reserved = centerHeight + (centerTop == nil ? 0 : centerTopLine) + 12
        var placed: [CGRect] = [CGRect(x: cx - 80, y: cy - reserved, width: 160, height: reserved)]
        func place(_ string: String?, at p: CGPoint, anchor: UnitPoint, color: Color) {
            guard let string, !string.isEmpty else { return }
            let t = context.resolve(Text(string).font(Typo.note).foregroundColor(color))
            let s = t.measure(in: CGSize(width: size.width / 2, height: labelLine * 2))
            let minX = min(max(p.x - s.width * anchor.x, 0), max(0, size.width - s.width))
            let minY = min(max(p.y - s.height * anchor.y, 0), max(0, size.height - s.height))
            let rect = CGRect(x: minX, y: minY, width: s.width, height: s.height)
            guard !placed.contains(where: { $0.insetBy(dx: -6, dy: -2).intersects(rect) }) else { return }
            placed.append(rect)
            context.draw(t, at: CGPoint(x: minX, y: minY), anchor: .topLeading)
        }
        /// Beschriftung am Bogen: außen bzw. innen, die Ecke des Textes zeigt auf den Bogen.
        func radial(_ string: String?, t: CGFloat, inside: Bool, color: Color) {
            let a = Double.pi * (1 + Double(min(max(t, 0), 1)))
            let c = CGFloat(cos(a)), s = CGFloat(sin(a))
            let radius = inside ? r - lw / 2 - 8 : r + lw / 2 + 8
            let p = CGPoint(x: cx + radius * c, y: cy + radius * s)
            let anchor = inside ? UnitPoint(x: 0.5 + 0.5 * c, y: 0.5 + 0.5 * s) : UnitPoint(x: 0.5 - 0.5 * c, y: 0.5 - 0.5 * s)
            place(string, at: p, anchor: anchor, color: color)
        }
        let below = cy + lw / 2 + 4
        if periodDays > 0 { place(periodLabel, at: CGPoint(x: cx - r, y: below), anchor: .top, color: Palette.coralText) }
        if nextPeriod != nil { place(nextLabel, at: CGPoint(x: cx + r, y: below), anchor: .top, color: Palette.mute) }
        if let fertile {
            let s = span(fertile)
            radial(fertileLabel, t: (s.0 + s.1) / 2, inside: false, color: Palette.fertileText)
        }
        if let ovulation, ovulation >= 1, ovulation <= n {
            radial(ovulationLabel, t: middle(ovulation), inside: true, color: Palette.mute)
        }
    }
}
