import SwiftUI
import PhotoCore

// Bausteine des Stils „Taschenkalender“ (entwuerfe/v2, Empfehlung): Lineatur statt Karten, Stempel, Schraffur für
// Geschätztes, Zyklusband wie ein Lineal. Farben und Schriften nur aus `Palette` und `Typo` (Recipe.swift).

// MARK: Papier und Linien

extension View {
    /// Graupapier als Hintergrund eines Bildschirms (statt der Kern-Fläche).
    func paperBackground() -> some View {
        background(Palette.paper.ignoresSafeArea())
    }
}

/// Tintenlinie über die ganze Breite.
struct Rule: View {
    var weight: CGFloat = 1

    var body: some View {
        Rectangle().fill(Palette.ink).frame(height: weight).accessibilityHidden(true)
    }
}

/// Kleine gesperrte Überzeile, z. B. „Vorausschau · geschätzt“.
struct Kicker: View {
    let text: String
    var color: Color = Palette.mute

    var body: some View {
        Text(text)
            .font(Typo.kicker)
            .tracking(1.2)
            .textCase(.uppercase)
            .foregroundStyle(color)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Zahlen in einem Satz stempelrot hervorheben („Periode in ca. **4** Tagen“).
enum StampedText {
    static func make(_ s: String) -> Text {
        var result = Text(verbatim: "")
        var current = ""
        var currentIsDigit = false
        for ch in s {
            let isDigit = ch.isNumber
            if isDigit != currentIsDigit, !current.isEmpty {
                result = result + piece(current, digit: currentIsDigit)
                current = ""
            }
            currentIsDigit = isDigit
            current.append(ch)
        }
        if !current.isEmpty { result = result + piece(current, digit: currentIsDigit) }
        return result
    }

    private static func piece(_ s: String, digit: Bool) -> Text {
        digit ? Text(verbatim: s).foregroundColor(Palette.stampText) : Text(verbatim: s)
    }
}

// MARK: Stempel

/// Schräger Doppelring-Stempel („Zyklustag 24“).
struct StampView: View {
    let top: String
    let number: String
    @ScaledMetric(relativeTo: .title) private var size: CGFloat = 92

    var body: some View {
        ZStack {
            Circle().strokeBorder(Palette.stamp, lineWidth: 3)
            Circle().strokeBorder(Palette.stamp, lineWidth: 1.5).padding(8)
            VStack(spacing: 0) {
                Text(top)
                    .font(Typo.kicker)
                    .tracking(1)
                    .textCase(.uppercase)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(number)
                    .font(Typo.stampNumber)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
            .foregroundStyle(Palette.stampText)
            .padding(.horizontal, 16)
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(-12))
    }
}

/// Eckiger Stempel mit Text, z. B. „Nur auf diesem iPhone“ oder „ZT 24“.
struct TagStamp: View {
    let text: String
    var color: Color = Palette.pencil
    var angle: Double = 4

    var body: some View {
        Text(text)
            .font(Typo.kicker)
            .tracking(0.8)
            .textCase(.uppercase)
            .multilineTextAlignment(.center)
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(color, lineWidth: 2))
            .rotationEffect(.degrees(angle))
    }
}

// MARK: Schraffur

/// Schräge Schraffur (= geschätzt), als Fläche einsetzbar.
struct Hatch: View {
    var color: Color
    var spacing: CGFloat = 5
    var lineWidth: CGFloat = 1.6

    var body: some View {
        Canvas { context, size in
            Hatch.draw(in: context, rect: CGRect(origin: .zero, size: size), color: color, spacing: spacing, lineWidth: lineWidth)
        }
        .accessibilityHidden(true)
    }

    static func draw(in context: GraphicsContext, rect: CGRect, color: Color, spacing: CGFloat = 5, lineWidth: CGFloat = 1.6) {
        guard rect.width > 0, rect.height > 0 else { return }
        context.drawLayer { layer in
            layer.clip(to: Path(rect))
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

// MARK: Zyklusband

/// Der laufende Zyklus als Linealleiste (Markenzeichen auf „Heute“): Tagesstriche, gefüllt = Periode (eingetragen),
/// schraffiert mit gestricheltem Rand = vorausberechnet, Linie = fruchtbar (geschätzt), Raute = Eisprung (geschätzt),
/// senkrechter Strich = heute. Alle Tage 1-basiert.
struct CycleRibbon: View {
    let days: Int
    let periodDays: Int
    let today: Int?
    let fertile: ClosedRange<Int>?
    let ovulation: Int?
    let nextPeriod: ClosedRange<Int>?
    let startLabel: String
    let ovulationLabel: String?
    let endLabel: String?
    let todayLabel: String
    @ScaledMetric(relativeTo: .footnote) private var labelLine: CGFloat = 16

    var body: some View {
        Canvas { context, size in
            draw(context, size: size)
        }
        .frame(height: 58 + labelLine * 2)
        .accessibilityHidden(true)
    }

    private func draw(_ context: GraphicsContext, size: CGSize) {
        let n = max(days, 1)
        let width = size.width
        let unit = width / CGFloat(n)
        let base: CGFloat = 44
        let barTop: CGFloat = 20
        func left(_ d: Int) -> CGFloat { CGFloat(d - 1) * unit }
        func center(_ d: Int) -> CGFloat { (CGFloat(d) - 0.5) * unit }
        func bar(_ range: ClosedRange<Int>) -> CGRect {
            let lo = min(max(range.lowerBound, 1), n), hi = min(max(range.upperBound, lo), n)
            return CGRect(x: left(lo), y: barTop, width: CGFloat(hi - lo + 1) * unit, height: base - barTop)
        }

        if periodDays > 0 {
            context.fill(Path(bar(1...periodDays)), with: .color(Palette.stamp))
        }
        if let fertile {
            // Fruchtbar (geschätzt) als Linie wie im Kalender, nicht als Fläche.
            let r = bar(fertile)
            context.fill(Path(CGRect(x: r.minX, y: base - 8, width: r.width, height: 6)), with: .color(Palette.pencil))
        }
        if let nextPeriod {
            let r = bar(nextPeriod)
            Hatch.draw(in: context, rect: r, color: Palette.stamp)
            context.stroke(Path(r.insetBy(dx: 0.75, dy: 0.75)), with: .color(Palette.stamp),
                           style: StrokeStyle(lineWidth: 1.5, dash: [3, 2]))
        }
        if let ovulation, ovulation >= 1, ovulation <= n {
            // Raute statt Punkt: auch ohne Farbe von Periode (Fläche) und fruchtbar (Schraffur) zu unterscheiden.
            let c = center(ovulation)
            let diamond = Diamond().path(in: CGRect(x: c - 7, y: 1, width: 14, height: 14))
            context.fill(diamond, with: .color(Palette.mustard))
            context.stroke(diamond, with: .color(Palette.ink), lineWidth: 1)
        }

        var baseline = Path()
        baseline.move(to: CGPoint(x: 0, y: base))
        baseline.addLine(to: CGPoint(x: width, y: base))
        context.stroke(baseline, with: .color(Palette.ink), lineWidth: 2)

        var ticks = Path()
        for d in 1...n {
            let x = center(d)
            ticks.move(to: CGPoint(x: x, y: (d - 1) % 7 == 0 ? barTop + 6 : barTop + 14))
            ticks.addLine(to: CGPoint(x: x, y: base))
        }
        context.stroke(ticks, with: .color(Palette.ink), lineWidth: 1.2)

        let labelY = base + 6
        context.draw(Text(startLabel).font(Typo.note).foregroundColor(Palette.ink), at: CGPoint(x: 0, y: labelY), anchor: .topLeading)
        if let endLabel {
            context.draw(Text(endLabel).font(Typo.note).foregroundColor(Palette.ink), at: CGPoint(x: width, y: labelY), anchor: .topTrailing)
        }
        if let ovulationLabel, let ovulation {
            let x = center(ovulation)
            // Nur, wenn genug Abstand zu den Rändern bleibt (keine überlappenden Beschriftungen).
            if x > 70, x < width - 80 {
                context.draw(Text(ovulationLabel).font(Typo.note).foregroundColor(Palette.ink), at: CGPoint(x: x, y: labelY), anchor: .top)
            }
        }
        if let today, today >= 1 {
            let x = center(min(today, n))
            var line = Path()
            line.move(to: CGPoint(x: x, y: 2))
            line.addLine(to: CGPoint(x: x, y: base + 12))
            context.stroke(line, with: .color(Palette.ink), lineWidth: 3)
            let lx = min(max(x, 30), width - 30)
            context.draw(Text(todayLabel).font(Typo.kicker).foregroundColor(Palette.ink),
                         at: CGPoint(x: lx, y: labelY + labelLine), anchor: .top)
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

/// Legende unter Band und Kalender. Jede Art hat eine eigene Form (Fläche, Schraffur mit gestricheltem Rand, Linie,
/// Raute, Punkt), damit sie auch ohne Farbe unterscheidbar ist.
struct LegendItem: View {
    enum Kind { case period, forecast, fertile, ovulation, entry }
    let kind: Kind
    let title: String

    var body: some View {
        HStack(spacing: 6) {
            swatch.frame(width: 14, height: 10)
            Text(title).font(Typo.note).foregroundStyle(Palette.mute)
        }
    }

    @ViewBuilder private var swatch: some View {
        switch kind {
        case .period:
            Rectangle().fill(Palette.stamp)
        case .forecast:
            Hatch(color: Palette.stamp, spacing: 4, lineWidth: 1.2)
                .overlay(Rectangle().strokeBorder(Palette.stamp, style: StrokeStyle(lineWidth: 1.2, dash: [2, 1.5])))
        case .fertile:
            Rectangle().fill(Palette.pencil).frame(height: 4)
        case .ovulation:
            Diamond().fill(Palette.mustard)
                .overlay(Diamond().stroke(Palette.ink, lineWidth: 1))
                .frame(width: 11, height: 11)
        case .entry:
            Circle().fill(Palette.stampText).frame(width: 6, height: 6)
        }
    }
}

// MARK: Linierte Zeilen

/// Etikett links, Inhalt rechts. Passt das Etikett nicht in die Spalte (lange Wörter, große Schrift), steht es über
/// dem Inhalt (Pflicht-Verbesserung Nr. 2). Erwartet genau zwei Unteransichten: Etikett und Inhalt.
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
        return CGSize(width: width, height: l.height + 6 + c.height)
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
            subviews[1].place(at: CGPoint(x: bounds.minX, y: bounds.minY + l.height + 6),
                              proposal: ProposedViewSize(width: bounds.width, height: c.height))
        }
    }
}

/// Linierte Zeile wie im Taschenkalender: Frage links, Inhalt rechts, Linie darunter (oder darüber bei `ruleOnTop`).
struct RuledRow<Content: View>: View {
    let label: String
    var ruleWeight: CGFloat = 1
    var ruleOnTop: Bool = false
    var labelColor: Color = Palette.ink
    let content: Content
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .subheadline) private var labelWidth: CGFloat = 104

    init(_ label: String, ruleWeight: CGFloat = 1, ruleOnTop: Bool = false, labelColor: Color = Palette.ink,
         @ViewBuilder content: () -> Content) {
        self.label = label
        self.ruleWeight = ruleWeight
        self.ruleOnTop = ruleOnTop
        self.labelColor = labelColor
        self.content = content()
    }

    var body: some View {
        LabelColumn(labelWidth: labelWidth, forceStack: typeSize.isAccessibilitySize) {
            Text(label)
                .font(Typo.label)
                .foregroundStyle(labelColor)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 6) { content }
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: ruleOnTop ? .top : .bottom) { Rule(weight: ruleWeight) }
    }
}

// MARK: Bedienelemente

/// Kästchen zum Ankreuzen (mindestens 44 pt hoch).
struct TickBox: View {
    let title: String
    let isOn: Bool
    var fill: Color = Palette.ink
    var onFill: Color = Palette.paper
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Typo.body)
                .padding(.horizontal, 12)
                .frame(minHeight: 48)
                .foregroundStyle(isOn ? onFill : Palette.ink)
                .background(isOn ? fill : Color.clear, in: RoundedRectangle(cornerRadius: 3))
                .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(isOn ? fill : Palette.ink, lineWidth: 1.5))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }
}

/// Breite Leiste als Knopf (z. B. „Periode hat heute begonnen“). `filled` = Tinte als Fläche.
struct BarButtonStyle: ButtonStyle {
    var filled: Bool = false
    var color: Color = Palette.ink
    var textOnFill: Color = Palette.paper
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.bodyStrong)
            .foregroundStyle(filled ? textOnFill : color)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .background(filled ? color : Color.clear, in: RoundedRectangle(cornerRadius: 3))
            .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(color, lineWidth: 2))
            .contentShape(Rectangle())
            .opacity(isEnabled ? (configuration.isPressed ? 0.7 : 1) : 0.45)
    }
}

/// Textknopf in einer linierten Zeile (mindestens 44 pt hoch), optional mit „›“.
struct LineButtonLabel: View {
    let title: String
    var color: Color = Palette.ink
    var chevron: Bool = true

    var body: some View {
        HStack(spacing: 8) {
            Text(title).font(Typo.body).foregroundStyle(color).multilineTextAlignment(.leading)
            Spacer(minLength: 4)
            if chevron { Text(verbatim: "›").font(Typo.bodyStrong).foregroundStyle(Palette.mute).accessibilityHidden(true) }
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// Eckiger Schalter (Kopierstift-Blau, wenn an), ganze Zeile antippbar, mindestens 44 pt hoch.
struct BoxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack(spacing: 12) {
                configuration.label
                    .font(Typo.body)
                    .foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(configuration.isOn ? Palette.pencil : Color.clear)
                    RoundedRectangle(cornerRadius: 3)
                        .strokeBorder(configuration.isOn ? Palette.pencil : Palette.ink, lineWidth: 2)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(configuration.isOn ? Palette.onStamp : Palette.mute)
                        .frame(width: 18, height: 18)
                        .padding(5)
                }
                .frame(width: 50, height: 30)
                .animation(.easeOut(duration: Motion.release), value: configuration.isOn)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }
}

/// Strichliste (je fünf: vier Striche und ein Querstrich).
struct TallyMarks: View {
    let count: Int

    var body: some View {
        let groups = max(1, (count + 4) / 5)
        Canvas { context, size in
            var path = Path()
            for i in 0..<max(0, count) {
                let g = CGFloat(i / 5) * 34
                let pos = i % 5
                if pos < 4 {
                    let x = g + 2 + CGFloat(pos) * 6
                    path.move(to: CGPoint(x: x, y: 2))
                    path.addLine(to: CGPoint(x: x, y: size.height - 2))
                } else {
                    path.move(to: CGPoint(x: g - 2, y: size.height - 6))
                    path.addLine(to: CGPoint(x: g + 26, y: 6))
                }
            }
            context.stroke(path, with: .color(Palette.stamp), lineWidth: 2.4)
        }
        .frame(width: CGFloat(groups) * 34, height: 24)
        .accessibilityHidden(true)
    }
}

/// Abrisszettel: gestrichelter Rand mit zwei Kerben (Bericht).
struct TearOffBackground: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 3)
                .strokeBorder(Palette.ink, style: StrokeStyle(lineWidth: 2, dash: [6, 4]))
            HStack {
                notch.offset(x: -9)
                Spacer()
                notch.offset(x: 9)
            }
        }
        .accessibilityHidden(true)
    }

    private var notch: some View {
        Circle()
            .fill(Palette.paper)
            .overlay(Circle().strokeBorder(Palette.ink, style: StrokeStyle(lineWidth: 2, dash: [3, 2])))
            .frame(width: 18, height: 18)
    }
}

/// Skala für die Basaltemperatur (35,8–37,6 °C) mit Zeiger beim eingetragenen Wert.
struct TemperatureScale: View {
    let value: Double?
    static let range: ClosedRange<Double> = 35.8...37.6

    var body: some View {
        Canvas { context, size in
            let lo = Self.range.lowerBound, hi = Self.range.upperBound
            let steps = Int(((hi - lo) * 10).rounded())
            let base = size.height - 4
            var ticks = Path()
            for i in 0...steps {
                let x = 4 + CGFloat(i) / CGFloat(steps) * (size.width - 8)
                let major = (i + 2) % 5 == 0
                ticks.move(to: CGPoint(x: x, y: major ? base - 16 : base - 9))
                ticks.addLine(to: CGPoint(x: x, y: base))
            }
            var line = Path()
            line.move(to: CGPoint(x: 4, y: base))
            line.addLine(to: CGPoint(x: size.width - 4, y: base))
            context.stroke(ticks, with: .color(Palette.ink), lineWidth: 1)
            context.stroke(line, with: .color(Palette.ink), lineWidth: 1)
            if let value {
                let v = min(max(value, lo), hi)
                let x = 4 + CGFloat((v - lo) / (hi - lo)) * (size.width - 8)
                var marker = Path()
                marker.move(to: CGPoint(x: x, y: 2))
                marker.addLine(to: CGPoint(x: x, y: size.height))
                context.stroke(marker, with: .color(Palette.stamp), lineWidth: 3)
            }
        }
        .frame(height: 36)
        .accessibilityHidden(true)
    }
}
