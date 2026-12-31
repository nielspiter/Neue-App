import SwiftUI
import PhotoCore

/// Die geprüften Tage nach Stimmung gezählt. Ohne Oberfläche und darum prüfbar.
struct MoodSpread: Equatable {
    /// Tage je Stufe, von „schwer“ bis „hell“.
    let counts: [Int]
    /// Die Stimmung, wenn sie an allen Tagen dieselbe war: Dann gibt es nichts zu vergleichen.
    let only: Int?

    init(moods: [Double]) {
        var counts = [Int](repeating: 0, count: 5)
        for mood in moods { counts[Self.level(mood) - 1] += 1 }
        self.counts = counts
        if let low = moods.min(), let high = moods.max(), high - low < 0.001 { only = Self.level(low) } else { only = nil }
    }

    /// Mehrere Einträge an einem Tag ergeben ein Mittel; gezählt wird die nächste Stufe.
    static func level(_ mood: Double) -> Int { min(5, max(1, Int(mood.rounded()))) }

    /// Höchstens so viele Punkte stehen übereinander.
    static let tallest = 7
    /// Punkte nebeneinander, damit auch viele Tage in das Bild passen.
    var perRow: Int { max(1, ((counts.max() ?? 0) + Self.tallest - 1) / Self.tallest) }
}

/// Neue Gestaltung (`LookVariant.bold`) von „Kein Zusammenhang“: das Ergebnis, die eigenen Tage nach Stimmung, wann wieder geprüft wird
/// und was dieses Ergebnis nach so vielen Tagen wert ist.
struct PatternNone: View {
    let report: PatternReport
    /// Heute eintragen; nil, wenn der Tag schon einen Eintrag hat.
    var onAdd: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize

    private var spread: MoodSpread { MoodSpread(moods: report.checked.map(\.mood)) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Headline(text: T("pattern.none.title")).padding(.top, 14)
            text(Self.result(report, spread: spread), size: 17).padding(.top, 10)
            InkText(T("none.days", report.checkedDays)).padding(.top, 24)
            if typeSize.isAccessibilitySize { list.padding(.top, 8) } else { picture.padding(.top, 12) }
            InkText(T("none.next", report.nextCheck)).padding(.top, 26)
            progress.padding(.top, 12)
            text(T("none.progress", report.days, report.nextCheck), size: 15, weight: .semibold).padding(.top, 8)
            text(T(Self.worthKey(checkedDays: report.checkedDays)), size: 15).padding(.top, 6)
            if let onAdd { InkButton(title: T("diary.add"), action: onAdd).padding(.top, 16) }
            text(T("none.fixed"), size: 13, color: Ink.mute).padding(.top, 14)
        }
        .padding(.horizontal, Ink.gutter)
    }

    static func result(_ report: PatternReport, spread: MoodSpread) -> String {
        guard let only = spread.only else { return T("pattern.none", report.checkedDays) }
        return T("none.same", report.checkedDays, T("mood.\(only)"))
    }

    /// Gemessen (APP.md, „Muster-Bericht“): Ein deutliches Muster fällt nach 14 Tagen in 6 bis 8 % der Fälle auf, nach 28 in 88 %, nach 56 in 98 %.
    static func worthKey(checkedDays: Int) -> String { checkedDays < 28 ? "none.worth.early" : "none.worth.late" }

    private func text(_ text: String, size: CGFloat, weight: Font.Weight = .regular, color: Color = Ink.ink) -> some View {
        Text(text).font(InkFont.text(size, weight: weight)).foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Tage nach Stimmung

    private var picture: some View {
        let spread = self.spread
        let isSmall: Bool = UIScreen.main.bounds.height < 700
        return VStack(spacing: 8) {
            Canvas { context, size in Self.draw(spread, context, size) }
                .frame(height: isSmall ? 100 : 150)
                .background(Ink.sky, in: RoundedRectangle(cornerRadius: Ink.radius, style: .continuous))
            HStack(alignment: .top, spacing: 0) {
                ForEach(1...5, id: \.self) { level in
                    VStack(spacing: 0) {
                        Text(verbatim: "\(spread.counts[level - 1])").font(InkFont.text(15, weight: .semibold)).monospacedDigit()
                            .foregroundStyle(Ink.ink)
                        Text(T("mood.\(level)")).font(InkFont.text(15)).foregroundStyle(Ink.mute)
                            .lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Self.spoken(level, spread.counts[level - 1]))
                }
            }
        }
    }

    static func spoken(_ level: Int, _ count: Int) -> String { T("mood.\(level)") + ": \(count)" }

    /// Je Tag ein Punkt, von unten nach oben gestapelt.
    private static func draw(_ spread: MoodSpread, _ context: GraphicsContext, _ size: CGSize) {
        let perRow = spread.perRow
        let column: CGFloat = size.width / 5
        let across: CGFloat = (column - 12) / CGFloat(perRow)
        let up: CGFloat = (size.height - 20) / CGFloat(MoodSpread.tallest)
        let step: CGFloat = min(20, across, up)
        let r: CGFloat = step * 0.37
        for (index, count) in spread.counts.enumerated() {
            let middle: CGFloat = column * (CGFloat(index) + 0.5)
            for day in 0..<count {
                let row = day / perRow
                let inRow = min(perRow, count - row * perRow)
                let offset: CGFloat = CGFloat(day % perRow) - CGFloat(inRow - 1) / 2
                let x: CGFloat = middle + offset * step
                let y: CGFloat = size.height - 10 - step * (CGFloat(row) + 0.5)
                context.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: 2 * r, height: 2 * r)), with: .color(Ink.onSky))
            }
        }
    }

    /// Große Schrift: fünf Zeilen untereinander.
    private var list: some View {
        let counts = spread.counts
        return VStack(spacing: 0) {
            ForEach(1...5, id: \.self) { level in
                HStack(spacing: 12) {
                    Text(T("mood.\(level)")).foregroundStyle(Ink.ink)
                    Spacer(minLength: 0)
                    Text(verbatim: "\(counts[level - 1])").fontWeight(.semibold).monospacedDigit().foregroundStyle(Ink.ink)
                }
                .font(InkFont.text(17))
                .padding(.vertical, 8)
                .accessibilityElement(children: .combine)
                Hairline()
            }
        }
    }

    // MARK: Nächste Prüfung

    /// Anteil der Tage bis zur nächsten Prüfung (0…1).
    static func part(days: Int, of next: Int) -> Double { min(1, max(0, Double(days) / Double(max(next, 1)))) }

    private var progress: some View {
        let part = Self.part(days: report.days, of: report.nextCheck)
        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Ink.below)
                Capsule().fill(Ink.midnight).frame(width: geo.size.width * part)
            }
        }
        .frame(height: 8)
        .accessibilityHidden(true)
    }
}
