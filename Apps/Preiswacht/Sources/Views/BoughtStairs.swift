import SwiftUI
import PhotoCore

/// Maße des Bildes nach dem Kauf: eine Zeitachse von Kauf bis Frist, darauf Treppe und Leiste; rechts von heute die gelbe Klammer.
struct BoughtLayout: Equatable {
    let width: CGFloat
    let height: CGFloat
    /// Ende der Zeitachse; rückt nach links, wenn heute so weit rechts liegt, dass die Klammer keinen Platz hätte.
    let axisEnd: CGFloat
    let today: CGFloat

    static let edge: CGFloat = 7, top: CGFloat = 34, bracketGap: CGFloat = 16.5, bracketWidth: CGFloat = 9
    /// So breit muss der Platz rechts der Klammer sein, damit der Betrag dort steht.
    static let amountWidth: CGFloat = 125

    init(width: CGFloat, height: CGFloat, share: CGFloat) {
        self.width = width
        self.height = height
        let plain = Self.edge + share * (width - 2 * Self.edge)
        let end = plain > width - 32 ? width - Self.edge - 30 : width - Self.edge
        axisEnd = end
        today = Self.edge + share * (end - Self.edge)
    }

    func x(_ share: CGFloat) -> CGFloat { Self.edge + share * (axisEnd - Self.edge) }
    var low: CGFloat { height - 116 }
    var axis: CGFloat { height - 54 }
    /// Linke Kante der Klammer: 12 rechts vom Rand des Punkts.
    var bracket: CGFloat { today + Self.bracketGap }
    var bracketRight: CGFloat { bracket + Self.bracketWidth }
    /// Beginn des Betrags neben der Klammer; `nil`, wenn er dort nicht hinpasst und darum über dem Bild steht.
    var amountLeft: CGFloat? {
        let left = bracketRight + 15
        return width - left >= Self.amountWidth ? left : nil
    }
}

/// Nach dem Kauf: Die Treppe beginnt am Kauftag und läuft auf derselben Achse wie die Frist. Links der bezahlte Preis,
/// am heutigen Punkt die Klammer mit dem Betrag, darunter gelb die Tage, die noch bleiben.
struct BoughtStairs: View {
    let watch: Watch
    let now: Date
    /// Sehr große Schrift: Die Beschriftung steht über dem Bild.
    var silent = false
    @State private var drawn: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Stelle eines Tages zwischen Kauf und Fristende, 0…1.
    static func share(_ date: Date, from: Date, to: Date) -> CGFloat {
        guard to > from else { return 1 }
        return CGFloat(min(1, max(0, date.timeIntervalSince(from) / to.timeIntervalSince(from))))
    }

    /// Preise ab dem Kauf: zuerst der bezahlte, danach jeder spätere Messpunkt.
    static func steps(_ watch: Watch) -> [StairGeometry.Step] {
        let start = watch.purchasedAt ?? watch.createdAt
        let paid = watch.purchasePrice ?? watch.current ?? 0
        let later = watch.sortedMarks.filter { $0.date > start }.map { StairGeometry.Step(date: $0.date, price: $0.price) }
        // Seit dem Kauf noch nichts Neues gemessen, aber der Preis davor war ein anderer: Er gilt weiter.
        if later.isEmpty, let known = watch.current, abs(known - paid) > 0.004 {
            return [.init(date: start, price: paid), .init(date: start, price: known)]
        }
        return [.init(date: start, price: paid)] + later
    }

    static func layout(_ watch: Watch, width: CGFloat, height: CGFloat, now: Date) -> BoughtLayout {
        BoughtLayout(width: width, height: height, share: share(now, from: start(watch), to: end(watch, now: now)))
    }

    private static func start(_ watch: Watch) -> Date { watch.purchasedAt ?? watch.createdAt }
    private static func end(_ watch: Watch, now: Date) -> Date { max(watch.deadline ?? now, start(watch).addingTimeInterval(3600)) }

    var body: some View {
        GeometryReader { geo in chart(Self.layout(watch, width: geo.size.width, height: geo.size.height, now: now)) }
            // Beschriftung im Bild: größer verdeckt sie die Linie.
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Claim.spoken(watch, now: now))
            .onAppear {
                if reduceMotion || ShotDemo.isOn { drawn = 1 } else { withAnimation(.easeOut(duration: 0.3)) { drawn = 1 } }
            }
    }

    private var paid: Double { watch.purchasePrice ?? watch.current ?? 0 }
    private var current: Double { Self.steps(watch).last?.price ?? paid }
    private var expired: Bool { Claim.expired(watch, now: now) }
    private var saves: Bool { !expired && Claim.saving(watch) != nil }

    /// Senkrecht gestreckt: der bezahlte Preis oben, der heutige unten, unabhängig vom Betrag. Ist es teurer geworden, umgekehrt.
    private func y(_ price: Double, _ m: BoughtLayout) -> CGFloat {
        let top = BoughtLayout.top, high = max(paid, current), low = min(paid, current)
        guard high - low >= 0.005 else { return top }
        // Zwischenstände außerhalb der beiden Preise bleiben knapp daneben, damit sie die Schrift nicht treffen.
        return min(m.low + 8, max(top - 8, top + CGFloat((high - price) / (high - low)) * (m.low - top)))
    }

    private func corners(_ m: BoughtLayout) -> [CGPoint] {
        let steps = Self.steps(watch), from = Self.start(watch), to = Self.end(watch, now: now)
        var level = y(steps[0].price, m)
        var out = [CGPoint(x: m.x(0), y: level)]
        for s in steps.dropFirst() {
            let x = min(m.today, m.x(Self.share(s.date, from: from, to: to)))
            out.append(CGPoint(x: x, y: level))
            level = y(s.price, m)
            out.append(CGPoint(x: x, y: level))
        }
        out.append(CGPoint(x: m.today, y: level))
        return out
    }

    private func chart(_ m: BoughtLayout) -> some View {
        let points = corners(m)
        let today = points[points.count - 1]
        return ZStack(alignment: .topLeading) {
            deadlineBar(m, today: today)
            if saves { claimMarks(m, points: points) }
            Path { p in p.addLines(points) }
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            Circle().fill(Palette.mark).frame(width: 12, height: 12).position(points[0])
            Circle().fill(Palette.accent).frame(width: 9, height: 9).position(today)
            if !silent {
                prices(m, today: today)
                dates(m)
                if saves { amount(m, middle: (points[0].y + today.y) / 2) }
            }
        }
    }

    /// Frist auf derselben Zeitachse.
    @ViewBuilder private func deadlineBar(_ m: BoughtLayout, today: CGPoint) -> some View {
        bar(from: m.x(0), to: m.axisEnd, y: m.axis, color: Palette.line)
        if watch.deadline != nil, !expired {
            bar(from: m.today, to: m.axisEnd, y: m.axis, color: Palette.mark)
            Circle().fill(Palette.paper).overlay(Circle().strokeBorder(Palette.ink, lineWidth: 2)).frame(width: 13, height: 13)
                .position(x: m.today, y: m.axis)
            Path { p in
                p.move(to: CGPoint(x: today.x, y: today.y + 8))
                p.addLine(to: CGPoint(x: today.x, y: m.axis - 10))
            }
            .stroke(Palette.ghost, style: StrokeStyle(lineWidth: 1, dash: [2, 4]))
        }
    }

    /// Der bezahlte Preis läuft gestrichelt weiter bis vor die Klammer; sie misst, was dazwischen liegt.
    @ViewBuilder private func claimMarks(_ m: BoughtLayout, points: [CGPoint]) -> some View {
        let paidY = points[0].y, todayY = points[points.count - 1].y
        let fall = points.last { $0.y <= paidY + 0.5 }?.x ?? points[0].x
        Path { p in
            p.move(to: CGPoint(x: min(fall + 5, m.bracket - 4), y: paidY))
            p.addLine(to: CGPoint(x: m.bracket - 3, y: paidY))
        }
        .stroke(Palette.ghost, style: StrokeStyle(lineWidth: 1.5, dash: [3, 3]))
        Path { p in
            p.move(to: CGPoint(x: m.bracket, y: paidY))
            p.addLine(to: CGPoint(x: m.bracketRight, y: paidY))
            p.addLine(to: CGPoint(x: m.bracketRight, y: todayY))
            p.addLine(to: CGPoint(x: m.bracket, y: todayY))
        }
        .trim(from: 0, to: drawn)
        .stroke(Palette.mark, style: StrokeStyle(lineWidth: 3, lineJoin: .round))
    }

    @ViewBuilder private func amount(_ m: BoughtLayout, middle: CGFloat) -> some View {
        if let left = m.amountLeft, let saving = Claim.saving(watch) {
            let value = saving.shortMoney(watch.currency)
            VStack(alignment: .leading, spacing: 0) {
                Text(value).font(.custom(Typo.face(.light), fixedSize: 56).monospacedDigit()).tracking(-1.1).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.6).frame(height: 60)
                Text(T("bought.toClaim")).font(Typo.text(17)).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(width: m.width - left, alignment: .leading)
            .position(x: left + (m.width - left) / 2 - 3, y: middle)
        }
    }

    @ViewBuilder private func prices(_ m: BoughtLayout, today: CGPoint) -> some View {
        let dearer = current > paid + 0.005
        // Ist es später teurer geworden, steht der bezahlte Preis unter seiner Linie statt in der Stufe.
        text(T("bought.paidShort", paid.shortMoney(watch.currency)), Palette.ink, 15, .medium)
            .frame(width: m.width, alignment: .leading)
            .position(x: m.width / 2, y: dearer ? y(paid, m) + 20 : BoughtLayout.top - 20)
        if abs(current - paid) > 0.004 {
            let label = text(T("bought.nowShort", current.shortMoney(watch.currency)), Palette.ink, 15, .medium)
            let y = dearer ? today.y - 20 : today.y + 22
            if today.x >= 110 {
                label.frame(width: today.x - 10, alignment: .trailing).position(x: (today.x - 10) / 2, y: y)
            } else {
                label.frame(width: m.width - today.x - 10, alignment: .leading).position(x: (m.width + today.x + 10) / 2, y: y)
            }
        }
    }

    private func dates(_ m: BoughtLayout) -> some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                text(T("bought.on", "").trimmingCharacters(in: .whitespaces), Palette.muted, 13)
                text(Self.start(watch).shortDay, Palette.muted, 13)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 1) {
                if expired {
                    text(T("bought.expired"), Palette.muted, 13)
                } else if let deadline = watch.deadline {
                    // Ist sie fast um, steht die Frist groß unter dem Namen.
                    if !Claim.urgent(watch, now: now) { text(Claim.daysText(deadline, now: now), Palette.markInk, 15, .semibold) }
                    text(T("bought.until", deadline.shortDay), Palette.muted, 13)
                }
            }
        }
        .frame(width: m.width, height: 40, alignment: .top)
        .position(x: m.width / 2, y: m.axis + 14 + 20)
    }

    private func bar(from: CGFloat, to: CGFloat, y: CGFloat, color: Color) -> some View {
        Capsule().fill(color).frame(width: max(6, to - from), height: 6).position(x: (from + to) / 2, y: y)
    }

    private func text(_ s: String, _ color: Color, _ size: CGFloat, _ weight: Font.Weight = .regular) -> some View {
        Text(s).font(Typo.text(size, weight, .caption).monospacedDigit()).foregroundStyle(color).lineLimit(1).minimumScaleFactor(0.7)
    }
}

/// Noch kein Kauf: wie es aussähe, gepunktet und ohne erfundene Zahlen.
struct EmptyBought: View {
    var body: some View {
        Canvas { ctx, size in
            let s = min(1, size.width / 353)
            var stairs = Path()
            stairs.addLines([CGPoint(x: 7, y: 20), CGPoint(x: 130 * s, y: 20), CGPoint(x: 130 * s, y: 120), CGPoint(x: 176 * s, y: 120)])
            ctx.stroke(stairs, with: .color(Palette.ghost), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [1, 6]))
            var bracket = Path()
            bracket.addLines([CGPoint(x: 192 * s, y: 20), CGPoint(x: 192 * s + 9, y: 20), CGPoint(x: 192 * s + 9, y: 120), CGPoint(x: 192 * s, y: 120)])
            ctx.stroke(bracket, with: .color(Palette.mark), style: StrokeStyle(lineWidth: 3, lineJoin: .round))
            ctx.fill(Path(ellipseIn: CGRect(x: 176 * s - 4.5, y: 115.5, width: 9, height: 9)), with: .color(Palette.ghost))
            ctx.fill(Path(ellipseIn: CGRect(x: 1, y: 14, width: 12, height: 12)), with: .color(Palette.mark))
        }
        .frame(height: 190)
        .accessibilityHidden(true)
    }
}
