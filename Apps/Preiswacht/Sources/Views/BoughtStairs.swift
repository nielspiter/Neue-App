import SwiftUI

/// Maße des Bildes nach dem Kauf: eine Zeitachse von Kauf bis Frist, darauf Treppe und Leiste; rechts von heute die gelbe Klammer.
struct BoughtLayout: Equatable {
    let width: CGFloat
    let height: CGFloat
    /// Höhe des bezahlten Preises: 34 mit Beschriftung darüber, 14 ohne, 8 im stummen Bild.
    let top: CGFloat
    /// Höhe des heutigen Preises und der Leiste.
    let low: CGFloat
    let axis: CGFloat
    /// Ende der Zeitachse; rückt nach links, wenn heute so weit rechts liegt, dass die Klammer keinen Platz hätte.
    let axisEnd: CGFloat
    let today: CGFloat

    static let edge: CGFloat = 7, bracketGap: CGFloat = 16.5, bracketWidth: CGFloat = 9
    /// Höhe des Bildes, wenn nur die Frist darin steht: Leiste oben, darunter die beiden Tage.
    static let nurFrist: CGFloat = 64

    init(width: CGFloat, height: CGFloat, share: CGFloat, top: CGFloat = 34, silent: Bool = false, expired: Bool = false) {
        self.width = width
        self.height = height
        self.top = silent ? 8 : top
        low = height - (silent ? 60 : 116)
        axis = height - (silent ? 10 : 54)
        let plain = Self.edge + share * (width - 2 * Self.edge)
        let end = plain > width - 32 && !expired ? width - Self.edge - 30 : width - Self.edge
        axisEnd = end
        today = Self.edge + share * (end - Self.edge)
    }

    func x(_ share: CGFloat) -> CGFloat { Self.edge + share * (axisEnd - Self.edge) }
    /// Linke Kante der Klammer: 12 rechts vom Rand des Punkts.
    var bracket: CGFloat { today + Self.bracketGap }
    var bracketRight: CGFloat { bracket + Self.bracketWidth }
}

/// Nach dem Kauf: Die Treppe beginnt am Kauftag und läuft auf derselben Achse wie die Frist. Links der bezahlte Preis,
/// am heutigen Punkt die Klammer, darunter gelb die Tage, die noch bleiben. Betrag und Resttage stehen als Text über dem Bild.
struct BoughtStairs: View {
    let watch: Watch
    let now: Date
    /// Sehr große Schrift: Die Beschriftung steht über und unter dem Bild.
    var silent = false
    /// Der Preis hat sich seit dem Kauf nicht bewegt: ohne Treppe, nur die Frist.
    var nurFrist = false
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

    private static func start(_ watch: Watch) -> Date { watch.purchasedAt ?? watch.createdAt }
    private static func end(_ watch: Watch, now: Date) -> Date { max(watch.deadlineDay() ?? now, start(watch).addingTimeInterval(3600)) }

    var body: some View {
        GeometryReader { geo in
            chart(BoughtLayout(width: geo.size.width, height: geo.size.height, share: Self.share(now, from: Self.start(watch), to: Self.end(watch, now: now)),
                               top: nenntBezahlt ? 34 : 14, silent: silent, expired: expired || nurFrist))
        }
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
    private var saves: Bool { Claim.lohnt(watch, now: now) }
    private var nenntBezahlt: Bool { !Claim.nenntBezahlt(watch, now: now) }

    /// Senkrecht gestreckt: der bezahlte Preis oben, der heutige unten, unabhängig vom Betrag. Ist es teurer geworden, umgekehrt.
    private func y(_ price: Double, _ m: BoughtLayout) -> CGFloat {
        let high = max(paid, current), low = min(paid, current)
        guard high - low >= 0.005 else { return m.top }
        // Zwischenstände außerhalb der beiden Preise bleiben knapp daneben, damit sie die Schrift nicht treffen.
        return min(m.low + 8, max(m.top - 8, m.top + CGFloat((high - price) / (high - low)) * (m.low - m.top)))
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
            if !nurFrist { treppe(m, points: points, today: today) }
            if !silent { dates(m) }
        }
    }

    @ViewBuilder private func treppe(_ m: BoughtLayout, points: [CGPoint], today: CGPoint) -> some View {
        if saves { claimMarks(m, points: points) }
        Path { p in p.addLines(points) }
            .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
        Circle().fill(Palette.mark).frame(width: 12, height: 12).position(points[0])
        Circle().fill(Palette.accent).frame(width: 9, height: 9).position(today)
        if !silent { prices(m, today: today) }
    }

    /// Frist auf derselben Zeitachse; ist sie vorbei, ist die ganze Leiste grau.
    @ViewBuilder private func deadlineBar(_ m: BoughtLayout, today: CGPoint) -> some View {
        bar(from: m.x(0), to: m.axisEnd, y: m.axis, color: Palette.line)
        if watch.deadline != nil, !expired {
            bar(from: m.today, to: m.axisEnd, y: m.axis, color: Palette.mark)
            Circle().fill(Palette.paper).overlay(Circle().strokeBorder(Palette.ink, lineWidth: 2)).frame(width: 14, height: 14)
                .position(x: m.today, y: m.axis)
            if !nurFrist {
                Path { p in
                    p.move(to: CGPoint(x: today.x, y: today.y + 9))
                    p.addLine(to: CGPoint(x: today.x, y: m.axis - 10))
                }
                .stroke(Palette.ghost, style: StrokeStyle(lineWidth: 1, dash: [2, 4]))
            }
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

    @ViewBuilder private func prices(_ m: BoughtLayout, today: CGPoint) -> some View {
        let dearer = current > paid + 0.005
        // Ist es später teurer geworden, steht der bezahlte Preis unter seiner Linie statt in der Stufe.
        if nenntBezahlt {
            text(Claim.bezahlt(watch), Palette.ink, .bildBetrag, .medium)
                .frame(width: m.width, alignment: .leading)
                .position(x: m.width / 2, y: dearer ? y(paid, m) + 20 : m.top - 20)
        }
        if abs(current - paid) > 0.004 {
            let label = text(T("bought.nowShort", current.money(watch.currency)), Palette.ink, .bildBetrag, .medium)
            let y = dearer ? today.y - 20 : today.y + 22
            if today.x >= 110 {
                label.frame(width: today.x - 10, alignment: .trailing).position(x: (today.x - 10) / 2, y: y)
            } else {
                label.frame(width: m.width - today.x - 10, alignment: .leading).position(x: (m.width + today.x + 10) / 2, y: y)
            }
        }
    }

    /// Links der Kauf, rechts das Ende der Rückgabe, je in zwei Zeilen. Fehlt die Treppe, steht der bezahlte Preis beim Kauftag.
    private func dates(_ m: BoughtLayout) -> some View {
        HStack(alignment: .top, spacing: 8) {
            VStack(alignment: .leading, spacing: 0) {
                text(nurFrist && nenntBezahlt ? Claim.bezahlt(watch) : T("bought.on", "").trimmingCharacters(in: .whitespaces), Palette.muted, .bild)
                text(watch.purchaseDay(Self.start(watch)).shortDay, Palette.muted, .bild)
            }
            Spacer(minLength: 8)
            if let deadline = watch.deadlineDay() {
                VStack(alignment: .trailing, spacing: 0) {
                    text(T("bought.returnLabel"), Palette.muted, .bild)
                    text(deadline.shortDay, Palette.muted, .bild)
                }
            }
        }
        .frame(width: m.width, height: 40, alignment: .top)
        .position(x: m.width / 2, y: m.axis + 14 + 20)
    }

    private func bar(from: CGFloat, to: CGFloat, y: CGFloat, color: Color) -> some View {
        Capsule().fill(color).frame(width: max(6, to - from) + 6, height: 6).position(x: (from + to) / 2, y: y)
    }

    private func text(_ s: String, _ color: Color, _ stil: Stil, _ weight: Font.Weight = .regular) -> some View {
        Text(s).schrift(stil, weight).foregroundStyle(color).lineLimit(1)
    }
}

/// Noch kein Kauf: wie es aussähe, gepunktet, beschriftet und ohne erfundene Zahlen.
struct EmptyBought: View {
    var mass = Mass()

    var body: some View {
        let zeile = mass.line(.neben)
        GeometryReader { geo in
            let s = min(1, geo.size.width / 353), top: CGFloat = 12, low = geo.size.height - zeile - 14
            zeichnung(s: s, top: top, low: low)
            wort(T("empty.paid")).offset(x: 1, y: top + 12)
            wort(T("day.today")).frame(width: 132 * s, alignment: .trailing).offset(x: 138 * s, y: low + 12)
            // Links der Klammer, die misst, was dazwischen liegt.
            Text(T("empty.claim")).schrift(.neben, .semibold).foregroundStyle(Palette.ink).multilineTextAlignment(.trailing)
                .frame(width: 132 * s, height: max(0, low - top), alignment: .trailing).offset(x: 138 * s, y: top)
        }
        // Beschriftung im Bild: größer verdeckt sie die Linien.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityHidden(true)
    }

    private func wort(_ text: String) -> some View { Text(text).schrift(.neben).foregroundStyle(Palette.muted).lineLimit(1) }

    private func zeichnung(s: CGFloat, top: CGFloat, low: CGFloat) -> some View {
        Canvas { ctx, _ in
            var stairs = Path()
            stairs.addLines([CGPoint(x: 7, y: top), CGPoint(x: 126 * s, y: top), CGPoint(x: 126 * s, y: low), CGPoint(x: 262 * s, y: low)])
            ctx.stroke(stairs, with: .color(Palette.ghost), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [1, 6]))
            var bracket = Path()
            bracket.addLines([CGPoint(x: 278 * s, y: top), CGPoint(x: 278 * s + 9, y: top), CGPoint(x: 278 * s + 9, y: low), CGPoint(x: 278 * s, y: low)])
            ctx.stroke(bracket, with: .color(Palette.mark), style: StrokeStyle(lineWidth: 3, lineJoin: .round))
            ctx.fill(Path(ellipseIn: CGRect(x: 262 * s - 4.5, y: low - 4.5, width: 9, height: 9)), with: .color(Palette.ghost))
            ctx.fill(Path(ellipseIn: CGRect(x: 1, y: top - 6, width: 12, height: 12)), with: .color(Palette.mark))
        }
    }
}
