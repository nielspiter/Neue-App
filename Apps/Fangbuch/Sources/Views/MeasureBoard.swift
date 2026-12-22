import SwiftUI
import PhotoCore

/// Digitales Messbrett im Grundstil (Markenzeichen Messbrett-Leiste): cm-Lineal mit Teilstrichen und Zahlen, die Schätzspanne
/// als Chartreuse-Feld (gemessen: schmale Marke) und das Schonmaß als rote Linie mit Beschriftung.
/// So sieht man auf einen Blick, ob die Spanne das Schonmaß berührt.
struct MeasureBoard: View {
    let length: Double
    /// Schätzspanne (nur wenn nicht selbst gemessen).
    let range: ClosedRange<Double>?
    /// 0 = kein Schonmaß bekannt.
    let minSize: Double

    /// Ende des Maßbands in cm, auf volle 10 cm gerundet.
    var scaleMax: Double { Self.scaleMax(length: length, range: range, minSize: minSize) }
    /// Anfang des Maßbands in cm, auf volle 10 cm abgerundet.
    var scaleMin: Double { Self.scaleMin(length: length, range: range, minSize: minSize) }

    static func scaleMax(length: Double, range: ClosedRange<Double>?, minSize: Double) -> Double {
        let top = max(minSize * 1.35, (range?.upperBound ?? length) * 1.2, 30)
        return (top / 10).rounded(.up) * 10
    }

    /// Das Brett beginnt unter dem kleinsten Wert (Länge, Spanne, Schonmaß), damit der wichtige Teil breit zu sehen ist.
    static func scaleMin(length: Double, range: ClosedRange<Double>?, minSize: Double) -> Double {
        var low = min(range?.lowerBound ?? length, length)
        if minSize > 0 { low = min(low, minSize) }
        let start = ((low * 0.65) / 10).rounded(.down) * 10
        let top = scaleMax(length: length, range: range, minSize: minSize)
        return min(max(start, 0), max(top - 20, 0))
    }

    /// Nur knapp am Schonmaß (höchstens 6 cm daneben) lohnt der vergrößerte Ausschnitt.
    static func isClose(length: Double, range: ClosedRange<Double>?, minSize: Double) -> Bool {
        guard minSize > 0 else { return false }
        let low = min(range?.lowerBound ?? length, length)
        let high = max(range?.upperBound ?? length, length)
        return low - minSize <= 6 && minSize - high <= 6
    }

    /// Abstand der kleinen Teilstriche in cm: 1 cm, bei langen Brettern 5 cm.
    static func tickStep(span: Double, width: CGFloat) -> Double {
        guard span > 0 else { return 1 }
        return Double(width) / span >= 3 ? 1 : 5
    }

    var body: some View {
        let low = scaleMin
        let high = scaleMax
        let minLabel = T("board.min", CatchInsights.cm(minSize))
        return Canvas { context, size in
            let width = size.width
            let span = max(high - low, 1)
            let x: (Double) -> CGFloat = { cm in CGFloat(min(max((cm - low) / span, 0), 1)) * width }
            let boardTop: CGFloat = 18
            let boardHeight: CGFloat = 46
            let board = CGRect(x: 1, y: boardTop, width: width - 2, height: boardHeight)
            // Teilstriche
            let step = Self.tickStep(span: span, width: width)
            var cm = low
            while cm <= high + 0.001 {
                let isTen = abs(cm.truncatingRemainder(dividingBy: 10)) < 0.001
                let isFive = abs(cm.truncatingRemainder(dividingBy: 5)) < 0.001
                let tick: CGFloat = isTen ? 16 : (isFive ? 11 : 6)
                let tx = min(max(x(cm), board.minX), board.maxX - 1)
                context.fill(Path(CGRect(x: tx - 0.5, y: boardTop, width: isFive ? 1.5 : 1, height: tick)), with: .color(FangStyle.ink))
                if isTen {
                    context.draw(Text(cm.whole).font(FangStyle.label(12)).foregroundColor(FangStyle.ink),
                                 at: CGPoint(x: min(max(x(cm), 8), width - 8), y: boardTop + boardHeight + 10))
                }
                cm += step
            }
            // Spanne (geschätzt) oder Marke (gemessen)
            let markTop = boardTop + 22
            let markHeight = boardHeight - 28
            let markRect: CGRect
            if let range, range.upperBound > range.lowerBound {
                let left = x(range.lowerBound)
                markRect = CGRect(x: left, y: markTop, width: max(x(range.upperBound) - left, 6), height: markHeight)
            } else {
                markRect = CGRect(x: x(length) - 4, y: markTop, width: 8, height: markHeight)
            }
            context.fill(Path(markRect), with: .color(FangStyle.chartreuse))
            context.stroke(Path(markRect.insetBy(dx: 0.75, dy: 0.75)), with: .color(FangStyle.onChartreuse), lineWidth: 1.5)
            // Brett-Rahmen
            context.stroke(Path(roundedRect: board, cornerRadius: FangStyle.cornerSmall), with: .color(FangStyle.ink), lineWidth: FangStyle.rule)
            // Schonmaß
            if minSize > 0 {
                let mx = x(minSize)
                context.fill(Path(CGRect(x: mx - 1.25, y: 12, width: 2.5, height: boardTop + boardHeight - 8)), with: .color(FangStyle.bad))
                let label = context.resolve(Text(minLabel).font(FangStyle.label(12)).foregroundColor(FangStyle.bad))
                let labelSize = label.measure(in: size)
                let lx = min(max(mx, labelSize.width / 2), width - labelSize.width / 2)
                context.draw(label, at: CGPoint(x: lx, y: 6))
            }
        }
        .frame(height: 86)
        .textCase(nil)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        var parts = [T("board.a11y.length", CatchInsights.cm(length))]
        if minSize > 0 { parts.append(T("board.a11y.min", CatchInsights.cm(minSize))) }
        return parts.joined(separator: ", ")
    }
}

/// Urteil als Zeile: Ampel-Balken links, Urteil fett in Ampelfarbe, darunter die Begründung. Keine Fläche, kein Schatten.
struct VerdictBanner: View {
    @Environment(\.theme) private var theme
    let verdict: Verdict
    /// Gebiets-Hinweis (Schlüssel für `T`), z. B. "nur im Rheinhauptstrom".
    var areaNote: String? = nil
    /// Verwechslungsart, deren Regel gerade gilt.
    var lookalike: FishSpecies? = nil
    /// Die verwendete Regel ist nicht am amtlichen Text belegt. Der Hinweis dazu steht einmal bei der Regel (`RulesSummary`).
    var unproven = false
    /// Wir haben einen Tabellenwert, aber keine bestätigte Auskunft: kein Urteil, sondern der Weg zur amtlichen Stelle.
    private var tableOnly: Bool { unproven && verdict == .notVerified }

    var tint: Color { Self.color(verdict) }

    /// Ampelfarbe: Grün maßig, Gelb knapp oder prüfen, Rot zurück. Immer zusammen mit einem Wort zeigen.
    static func color(_ verdict: Verdict) -> Color {
        switch verdict {
        case .legal: return FangStyle.ok
        case .borderline, .measure, .confirmSpecies, .checkArea: return FangStyle.warn
        case .undersized, .oversized, .protected, .closedSeason: return FangStyle.bad
        case .notVerified: return FangStyle.sub
        }
    }

    static func tint(_ verdict: Verdict, theme: Theme) -> Color { color(verdict) }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Rectangle().fill(tint).frame(width: 4)
            VStack(alignment: .leading, spacing: 4) {
                Text(verdict.decision)
                    .font(FangStyle.label(12)).foregroundStyle(tint)
                Text(tableOnly ? T("verdict.tableOnly") : verdict.title).font(FangStyle.text(.headline, bold: true)).foregroundStyle(tint)
                Text(tableOnly ? T("verdict.tableOnly.d") : verdict.detail).font(FangStyle.text(.subheadline)).foregroundStyle(FangStyle.ink)
                if let lookalike {
                    Text(T("verdict.lookalike", lookalike.title)).font(FangStyle.text(.footnote, bold: true)).foregroundStyle(tint)
                }
                if let areaNote {
                    Text(T(areaNote)).font(FangStyle.text(.footnote, bold: true)).foregroundStyle(tint)
                }
            }
            .padding(.vertical, 2)
            Spacer(minLength: 0)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
