import SwiftUI
import PhotoCore

/// Rechnet zwischen Datum/Preis und Punkten auf dem Schirm. Rein, damit die Wirkung des Ziehens prüfbar ist.
struct StairGeometry: Equatable {
    struct Step: Equatable {
        let date: Date
        /// Preis mit Versand, wie der Wunschpreis.
        let price: Double
    }

    let steps: [Step]
    let end: Date
    let low: Double
    let high: Double
    let size: CGSize
    static let inset: CGFloat = 14
    /// Unter dem tiefsten Wert nur Platz für den Punkt, damit das Datum dicht unter der Linie steht.
    static let bottomInset: CGFloat = 5
    /// So weit lässt sich die Goldlinie beim Ziehen unter das Bild schieben.
    static let below: CGFloat = 60

    init(steps: [Step], target: Double?, size: CGSize, now: Date = Date()) {
        self.steps = steps
        end = max(now, steps.last?.date ?? now)
        let all = steps.map(\.price) + (target.map { [$0] } ?? [])
        let top = all.max() ?? 1, bottom = all.min() ?? 0
        let span = max(top - bottom, top * 0.12, 1)
        high = target == nil ? top : max(top, bottom + span)
        low = target == nil ? bottom - span * 0.08 : bottom
        self.size = size
    }

    func x(_ date: Date) -> CGFloat {
        guard let first = steps.first?.date, end > first else { return 0 }
        return CGFloat(date.timeIntervalSince(first) / end.timeIntervalSince(first)) * size.width
    }

    func y(_ price: Double) -> CGFloat {
        guard high > low else { return size.height / 2 }
        return Self.inset + CGFloat((high - price) / (high - low)) * plotHeight
    }

    private var plotHeight: CGFloat { max(1, size.height - Self.inset - Self.bottomInset) }

    /// Tiefster Preis, der sich durch Ziehen erreichen lässt.
    var floor: Double { max(0, low - (high - low) * Double(Self.below / plotHeight)) }

    /// Preis an einer Höhe, auf die Schrittweite gerundet und im sichtbaren Bereich gehalten.
    func price(atY y: CGFloat) -> Double {
        let raw = high - Double((y - Self.inset) / plotHeight) * (high - low)
        let step = Self.step(raw)
        return max(step, (min(high, max(floor, raw)) / step).rounded() * step)
    }

    /// Ganze Euro; bei kleinen Preisen zehn Cent.
    static func step(_ price: Double) -> Double { price < 20 ? 0.1 : 1 }

    /// Eckpunkte der Treppe bis heute.
    var corners: [CGPoint] {
        guard let first = steps.first else { return [] }
        var out = [CGPoint(x: x(first.date), y: y(first.price))]
        for s in steps.dropFirst() {
            if let last = out.last { out.append(CGPoint(x: x(s.date), y: last.y)) }
            out.append(CGPoint(x: x(s.date), y: y(s.price)))
        }
        if let last = out.last { out.append(CGPoint(x: size.width, y: last.y)) }
        return out
    }
}

/// Markenzeichen „Goldlinie ziehen“: Die Preistreppe und die Linie des Wunschpreises. Am Griff hoch- und runterziehen ändert den
/// Wunschpreis, der gestrichelte Rest dazwischen zeigt, was noch fehlt. Tippen auf den Griff öffnet die Zifferneingabe.
struct GoldLine: View {
    let steps: [StairGeometry.Step]
    @Binding var target: Double?
    let currency: String
    var height: CGFloat = 200
    /// Früherer Wunschpreis als Strichlinie (nur Bildschirmfoto; sonst merkt ihn sich das Ziehen).
    var before: Double? = nil
    /// Beim ersten Öffnen einmal wippen, damit man sieht, dass sich die Linie bewegen lässt.
    var showsHint = false
    /// Im Formular: ohne Achse und Datum, darunter nur, wie man die Linie bewegt.
    var compact = false
    let onType: () -> Void

    /// Während des Ziehens bleibt der Maßstab stehen, sonst liefe die Linie dem Finger davon.
    @State private var frozen: StairGeometry?
    @State private var dragStart: CGFloat = 0
    @State private var wobble: CGFloat = 0
    @AppStorage(Prefs.goldHintKey) private var hintSeen = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var big: Bool { typeSize.isAccessibilitySize }
    private var grip: CGSize { big ? CGSize(width: 136, height: 56) : CGSize(width: typeSize > .large ? 118 : 104, height: 44) }
    /// Beim Ziehen wächst das Bild nach unten, danach passt sich der Maßstab an.
    private var extra: CGFloat { frozen == nil ? 0 : StairGeometry.below }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if big { GapLine(current: current, target: target, currency: currency) }
            HStack(alignment: .top, spacing: 8) {
                if !big, !compact { axis.frame(width: 64, height: height + extra, alignment: .topLeading) }
                GeometryReader { geo in plot(CGSize(width: max(1, geo.size.width - grip.width - 6), height: height), full: geo.size.width) }
                    .frame(height: height + extra)
            }
            if compact {
                Text(T("target.howto")).font(Typo.label).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            } else { dates }
        }
        .task { await wobbleOnce() }
    }

    private var dates: some View {
            HStack(spacing: 8) {
                Text(steps.first?.date.formatted(.dateTime.day().month(.abbreviated).locale(AppLang.locale)) ?? "")
                Spacer(minLength: 0)
                Text(T("day.today"))
            }
            .font(Typo.label).foregroundStyle(Palette.muted)
            .lineLimit(1).minimumScaleFactor(0.7)
            .padding(.leading, big ? 0 : 72)
            .padding(.trailing, grip.width + 6)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Einmal 8 pt auf und ab.
    private func wobbleOnce() async {
        guard showsHint, !hintSeen, !reduceMotion, !ShotDemo.isOn else { return }
        try? await Task.sleep(for: .milliseconds(700))
        guard !Task.isCancelled else { return }
        hintSeen = true
        for step: CGFloat in [-8, 8, 0] {
            withAnimation(.easeInOut(duration: 0.22)) { wobble = step }
            try? await Task.sleep(for: .milliseconds(220))
        }
    }

    private var current: Double? { steps.last?.price }
    private func geometry(_ size: CGSize) -> StairGeometry { frozen ?? StairGeometry(steps: steps, target: target ?? current, size: size) }

    /// Nur der höchste Preis an der Achse; der heutige steht schon groß darüber.
    private var axis: some View {
        let g = geometry(CGSize(width: 1, height: height))
        let top = steps.map(\.price).max() ?? 0
        return ZStack(alignment: .topLeading) {
            if top > (current ?? top) + 0.004 { label(top).offset(y: g.y(top) - 9) }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityHidden(true)
    }

    private func label(_ price: Double) -> some View {
        Text(price.money(currency)).font(Typo.text(13, .regular, .caption).monospacedDigit()).foregroundStyle(Palette.muted)
            .lineLimit(1).minimumScaleFactor(0.6)
    }

    private func plot(_ size: CGSize, full: CGFloat) -> some View {
        let g = geometry(size)
        let corners = g.corners
        let lineY = g.y(target ?? current ?? 0)
        let oldY: CGFloat? = frozen == nil ? before.map { g.y($0) } : dragStart
        return ZStack(alignment: .topLeading) {
            if let oldY, abs(oldY - lineY) > 2 {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: oldY))
                    p.addLine(to: CGPoint(x: size.width, y: oldY))
                }
                .stroke(Palette.dash, style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
            }
            Path { p in
                p.move(to: CGPoint(x: 0, y: lineY))
                p.addLine(to: CGPoint(x: full - grip.width, y: lineY))
            }
            .stroke(Palette.mark, lineWidth: 3)
            .offset(y: wobble)
            Path { p in p.addLines(corners) }
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            if let last = corners.last {
                rest(from: last, to: lineY)
                Circle().fill(Palette.accent).frame(width: 9, height: 9).position(last)
            }
            handle(g, lineY: lineY, size: size)
                .position(x: full - grip.width / 2, y: lineY)
                .offset(y: wobble)
        }
        .animation(frozen == nil ? .snappy : nil, value: target)
    }

    /// Nur der offene Rest: gestrichelt vom heutigen Punkt zur Goldlinie, mit dem Betrag daneben, sobald er dazwischen passt.
    @ViewBuilder private func rest(from last: CGPoint, to lineY: CGFloat) -> some View {
        if lineY - last.y > 8, let gap = PriceRules.gap(current: current, target: target), gap > 0 {
            Path { p in
                p.move(to: CGPoint(x: last.x, y: last.y + 6))
                p.addLine(to: CGPoint(x: last.x, y: lineY - 2))
            }
            .stroke(Palette.mark, style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
            if lineY - last.y >= 24 {
                Text(gap.money(currency)).font(Typo.text(14, .semibold).monospacedDigit()).foregroundStyle(Palette.ink)
                    .dynamicTypeSize(...DynamicTypeSize.xLarge)
                    .lineLimit(1).fixedSize()
                    .frame(width: 120, alignment: .trailing)
                    .position(x: last.x - 70, y: (last.y + lineY) / 2)
                    .accessibilityHidden(true)
            }
        }
    }

    private func handle(_ g: StairGeometry, lineY: CGFloat, size: CGSize) -> some View {
        HStack(spacing: 4) {
            Text(target.map { $0.money(currency) } ?? "–")
                .font(Typo.text(17, .medium).monospacedDigit())
                .lineLimit(1).minimumScaleFactor(0.6)
            Image(systemName: "chevron.up.chevron.down").font(.system(size: big ? 14 : 10, weight: .bold))
        }
            .foregroundStyle(Palette.onMark)
            // Griff im Bild: über 24 pt Schrift verdeckt er die Treppe.
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .padding(.horizontal, 10)
            .frame(width: grip.width, height: grip.height)
            .background(Palette.mark, in: Capsule())
            .contentShape(Rectangle())
            .onTapGesture(perform: onType)
            .highPriorityGesture(DragGesture(minimumDistance: 3, coordinateSpace: .global)
                .onChanged { move in
                    if frozen == nil {
                        frozen = g
                        dragStart = lineY
                    }
                    let new = (frozen ?? g).price(atY: dragStart + move.translation.height)
                    if abs(new - (target ?? -1)) > 0.004 {
                        target = new
                        Haptics.tick()
                    }
                }
                .onEnded { _ in withAnimation(.snappy) { frozen = nil } })
            .accessibilityElement()
            .accessibilityLabel(T("detail.target"))
            .accessibilityValue(target.map { $0.money(currency) } ?? "")
            .accessibilityHint(T("target.edit.hint"))
            .accessibilityAdjustableAction { direction in
                guard let base = target ?? current else { return }
                let step = StairGeometry.step(base)
                target = max(step, base + (direction == .increment ? step : -step))
            }
            .accessibilityAction(.default, onType)
            .accessibilityIdentifier("targetHandle")
    }
}

/// Was bis zum Wunschpreis noch fehlt, als ein Satz.
struct GapLine: View {
    let current: Double?
    let target: Double?
    let currency: String

    private var gap: Double? { PriceRules.gap(current: current, target: target) }

    var body: some View {
        Text(gap.map { $0 == 0 ? T("status.reached") : T("status.left", $0.money(currency)) } ?? T("target.none"))
            .font(Typo.text(20, .semibold).monospacedDigit()).foregroundStyle(gap == 0 ? Palette.down : Palette.ink)
            .contentTransition(.numericText())
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Nach dem Kauf: Die Treppe beginnt am Kauftag und läuft auf derselben Achse wie die Frist. Links der bezahlte Preis,
/// am heutigen Punkt die Klammer mit dem Gewinn, darunter gelb die Tage, die noch bleiben.
struct BoughtStairs: View {
    let watch: Watch
    var now = Date()

    /// Stelle eines Tages zwischen Kauf und Fristende, 0…1.
    static func share(_ date: Date, from: Date, to: Date) -> CGFloat {
        guard to > from else { return 1 }
        return CGFloat(min(1, max(0, date.timeIntervalSince(from) / to.timeIntervalSince(from))))
    }

    /// Wo der Betrag steht, den man zurückholen kann. Er liegt immer ganz im Bild: am liebsten mit Klammer rechts von heute,
    /// sonst rechts neben der letzten Stufe, und nur wenn auch dort kein Platz ist, links davon.
    struct AmountPlace: Equatable {
        let left: CGFloat
        let width: CGFloat
        let bracket: Bool
        let trailing: Bool
        var right: CGFloat { left + width }
    }

    static func amountPlace(width: CGFloat, today: CGFloat, lastStep: CGFloat) -> AmountPlace {
        if width - today > 118 { return AmountPlace(left: today + 30, width: min(90, width - today - 30), bracket: true, trailing: false) }
        let rest = width - lastStep - 10
        if rest >= 100 { return AmountPlace(left: lastStep + 10, width: min(110, rest), bracket: false, trailing: false) }
        let room = min(110, max(0, lastStep - 10))
        return AmountPlace(left: lastStep - 10 - room, width: room, bracket: false, trailing: true)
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

    var body: some View {
        GeometryReader { geo in chart(geo.size) }
            // Beschriftung im Bild: größer verdeckt sie die Linie.
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken)
    }

    private var paid: Double { watch.purchasePrice ?? watch.current ?? 0 }
    private var current: Double { Self.steps(watch).last?.price ?? paid }
    private var saving: Double? { Claim.expired(watch) || current > paid - 0.005 ? nil : paid - current }
    private var spoken: String {
        [T("bought.prices", current.money(watch.currency), paid.money(watch.currency)), watch.deadline.map { Claim.daysText($0, now: now) }]
            .compactMap { $0 }.joined(separator: ", ")
    }

    private func chart(_ size: CGSize) -> some View {
        let steps = Self.steps(watch)
        let start = steps[0].date
        let end = max(watch.deadline ?? now, start.addingTimeInterval(3600))
        let edge: CGFloat = 7, width = max(1, size.width - 2 * edge)
        func x(_ d: Date) -> CGFloat { edge + Self.share(d, from: start, to: end) * width }
        let top: CGFloat = 34, bottom = max(top + 1, size.height - 92), axis = size.height - 32
        let high = steps.map(\.price).max() ?? 0, low = steps.map(\.price).min() ?? 0
        func y(_ p: Double) -> CGFloat { high - low < 0.005 ? bottom : top + CGFloat((high - p) / (high - low)) * (bottom - top) }
        var corners = [CGPoint(x: x(start), y: y(steps[0].price))]
        for s in steps.dropFirst() {
            corners.append(CGPoint(x: x(s.date), y: corners[corners.count - 1].y))
            corners.append(CGPoint(x: x(s.date), y: y(s.price)))
        }
        let today = CGPoint(x: x(now), y: corners[corners.count - 1].y)
        corners.append(today)
        let lastStep = corners.count > 2 ? corners[corners.count - 2].x : today.x
        let paidY = y(paid), place = Self.amountPlace(width: size.width, today: today.x, lastStep: lastStep)
        return ZStack(alignment: .topLeading) {
            // Frist auf derselben Zeitachse.
            bar(from: x(start), to: x(end), y: axis, color: Palette.line)
            if let deadline = watch.deadline, !Claim.expired(watch) {
                bar(from: today.x, to: x(end), y: axis, color: Palette.mark)
                Circle().fill(Palette.paper).overlay(Circle().strokeBorder(Palette.ink, lineWidth: 2)).frame(width: 13, height: 13)
                    .position(x: today.x, y: axis)
                Path { p in
                    p.move(to: CGPoint(x: today.x, y: today.y + 8))
                    p.addLine(to: CGPoint(x: today.x, y: axis - 9))
                }
                .stroke(Palette.dash, style: StrokeStyle(lineWidth: 1, dash: [2, 4]))
                text(Claim.daysText(deadline, now: now), Palette.soon, 15, .semibold).frame(width: size.width, alignment: .trailing)
                    .position(x: size.width / 2, y: axis - 20)
            }
            HStack {
                text(T("bought.on", start.shortDay), Palette.muted, 13)
                Spacer(minLength: 8)
                if let deadline = watch.deadline {
                    text(Claim.expired(watch) ? T("bought.expired") : T("bought.until", deadline.shortDay), Palette.muted, 13)
                }
            }
            .frame(width: size.width).position(x: size.width / 2, y: axis + 20)

            Path { p in p.addLines(corners) }
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            Circle().fill(Palette.mark).frame(width: 13, height: 13).position(corners[0])
            Circle().fill(Palette.accent).frame(width: 9, height: 9).position(today)
            // Ist es später teurer geworden, steht der bezahlte Preis unter der Linie statt in der Stufe.
            text(T("bought.paidShort", short(paid)), Palette.ink, 15, .medium)
                .frame(width: size.width, alignment: .leading)
                .position(x: size.width / 2, y: high > paid + 0.005 ? paidY + 20 : paidY - 20)

            if let saving {
                if place.bracket {
                    Path { p in
                        p.move(to: CGPoint(x: lastStep, y: paidY))
                        p.addLine(to: CGPoint(x: today.x + 10, y: paidY))
                    }
                    .stroke(Palette.dash, style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                    Path { p in
                        p.move(to: CGPoint(x: today.x + 12, y: paidY + 1))
                        p.addLine(to: CGPoint(x: today.x + 20, y: paidY + 1))
                        p.addLine(to: CGPoint(x: today.x + 20, y: today.y - 1))
                        p.addLine(to: CGPoint(x: today.x + 12, y: today.y - 1))
                    }
                    .stroke(Palette.mark, style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))
                }
                amount(saving).frame(width: place.width, alignment: place.trailing ? .trailing : .leading)
                    .position(x: place.left + place.width / 2, y: (paidY + today.y) / 2)
            }
            if abs(current - paid) > 0.004 {
                let label = text(T("bought.nowShort", short(current)), Palette.ink, 15, .medium)
                if lastStep >= 128, current < paid {
                    label.frame(width: 118, alignment: .trailing).position(x: lastStep - 10 - 59, y: today.y)
                } else if current < paid {
                    label.frame(width: 130, alignment: .leading).position(x: min(size.width - 65, max(65, today.x + 73)), y: today.y + 18)
                } else {
                    label.frame(width: 130, alignment: .trailing).position(x: max(65, today.x - 65), y: today.y - 18)
                }
            }
        }
    }

    private func bar(from: CGFloat, to: CGFloat, y: CGFloat, color: Color) -> some View {
        Capsule().fill(color).frame(width: max(6, to - from), height: 6).position(x: (from + to) / 2, y: y)
    }

    private func amount(_ value: Double) -> some View {
        Text(short(value)).font(Typo.price(28, .bold, .title2)).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.6)
    }

    private func text(_ s: String, _ color: Color, _ size: CGFloat, _ weight: Font.Weight = .regular) -> some View {
        Text(s).font(Typo.text(size, weight, .caption).monospacedDigit()).foregroundStyle(color).lineLimit(1).minimumScaleFactor(0.7)
    }

    /// Runde Beträge ohne Nachkommastellen, sonst passt es nicht an den Punkt.
    private func short(_ value: Double) -> String {
        abs(value - value.rounded()) < 0.005
            ? value.formatted(.currency(code: watch.currency).precision(.fractionLength(0)).locale(AppLang.locale))
            : value.money(watch.currency)
    }
}
