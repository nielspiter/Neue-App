import SwiftUI
import PhotoCore

// Neue Gestaltung von „Heute“ (`LookVariant.bold`): die Bauchlinie als Zeitleiste und die Seite bei frühen Wehen.

/// Der Bauch ist bis heute gefüllt, außen liegt die Linie der Woche 40, dazwischen als einziges Farbband die nächste Untersuchung.
/// Der Griff zieht durch die Wochen.
struct BauchzeitBild: View {
    /// Nach der ersten Nutzung verschwindet der Satz am Griff.
    static let knowsGripKey = "bauch.knowsGrip"

    @AppStorage(CareStep.doneKey) private var doneRaw = ""
    @AppStorage(BauchzeitBild.knowsGripKey) private var knowsGrip = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var picked: Int? = ScreenshotSupport.pickedWeek
    @State private var moving: WochenWahl? = nil
    /// Ob gezogen wird, steht mit der ersten Bewegung fest; die Strecke zählt ab da.
    @State private var isSideways: Bool? = nil
    @State private var origin: CGFloat = 0
    @GestureState private var isTouched = false

    let width: CGFloat
    let height: CGFloat
    let top: CGFloat
    let due: Date
    let now: Date
    let onOpenWeek: (Int?) -> Void
    let onEditDue: () -> Void
    let onOpenCare: () -> Void

    // MARK: Auswahl

    private var progress: (week: Int, day: Int) {
        let found = Pregnancy.progress(due: due, now: now)
        return (week: found.week, day: found.day)
    }

    private var resting: WochenWahl { WochenWahl(todayWeek: progress.week, todayDay: progress.day, picked: picked) }
    private var choice: WochenWahl { moving ?? resting }

    private func change(_ edit: (inout WochenWahl) -> Void) {
        var next: WochenWahl = resting
        edit(&next)
        if next != resting { Haptics.tick() }
        picked = next.picked
        knowsGrip = true
    }

    // MARK: Maße

    private var columnX: CGFloat { width * 200 / 393 }
    private var columnWidth: CGFloat { width - columnX - Pass.side }
    /// Auf dem kleinen iPhone kleiner, damit der Bauch seine Form behält.
    private var numberSize: CGFloat { height < 480 ? 60 : 72 }

    private var dueLine: String {
        T("home.duedate", due.formatted(.dateTime.day().month(.wide).locale(AppLanguage.locale).gregorian))
    }

    private var dateHeight: CGFloat {
        let small: CGFloat = TextMass.scaled(15, .subheadline)
        let number: CGFloat = min(TextMass.scaled(numberSize, .largeTitle), max(numberSize, 96))
        let caption: CGFloat = TextMass.height(T("tab.week"), small, .regular, width: columnWidth)
        let digits: CGFloat = UIFont.systemFont(ofSize: number, weight: .light).lineHeight - 12
        let days: CGFloat = TextMass.height(Pregnancy.countdown(due, now: now), TextMass.scaled(17), .semibold, width: columnWidth)
        let date: CGFloat = TextMass.height(dueLine, small, .regular, width: columnWidth)
        // Beim Blättern stehen hier zwei Pfeile und „Heute“.
        return caption + digits + max(days + 2 + date, 44)
    }

    private var titleSize: CGFloat { TextMass.scaled(15, .subheadline) }
    private var rangeSize: CGFloat { TextMass.scaled(13, .footnote) }
    private var captionSize: CGFloat { TextMass.scaled(14, .footnote) }

    /// Immer derselbe Platz, auch wenn beim Ziehen gerade kein Zeitfenster zu sehen ist.
    private var legendRoom: CGSize {
        let open: [CareStep] = Zeitfenster.open(doneRaw)
        guard !open.isEmpty else { return .zero }
        let title: CGFloat = titleSize
        let range: CGFloat = rangeSize
        var widest: CGFloat = 0
        for step in open {
            widest = max(widest, TextMass.width(step.title, title), TextMass.width(rangeText(step, isNow: true), range, .regular))
        }
        return CGSize(width: widest + 2, height: max(rowHeight + Self.legendTop, 44))
    }

    /// Luft über dem Namen, hier endet der Strich vom Farbband.
    private static let legendTop: CGFloat = 6
    private var rowHeight: CGFloat {
        let one: CGFloat = UIFont.systemFont(ofSize: titleSize, weight: .semibold).lineHeight
        let two: CGFloat = UIFont.systemFont(ofSize: rangeSize).lineHeight
        return ceil(one) + ceil(two)
    }

    /// Unterkante der Uhr. Auf dem kleinen iPhone steht sie in der Mitte, dort stört nichts.
    static func clockBottom(_ top: CGFloat) -> CGFloat { top > 40 ? top - 12 : 0 }

    private var plan: BauchzeitPlan {
        let word: String = T("week.title", 40)
        let label = CGSize(width: TextMass.width(word, captionSize) + 2, height: ceil(UIFont.systemFont(ofSize: captionSize, weight: .semibold).lineHeight))
        return BauchzeitPlan(width: width, height: height, columnX: columnX, dateBottom: top + 2 + dateHeight, legend: legendRoom, week40: label,
                             clock: Self.clockBottom(top))
    }

    // MARK: Bild

    var body: some View {
        let plan = self.plan
        let choice = self.choice
        let girth: CGFloat = choice.girth
        // Nur die nächste Untersuchung; alle weiteren stehen im Vorsorge-Fahrplan.
        let step: CareStep? = Zeitfenster.next(from: choice.shown, doneRaw: doneRaw).first
        return ZStack(alignment: .topLeading) {
            timeline(plan, choice: choice, girth: girth, step: step)
            if progress.week < 39 { week40(plan) }
            if let step { legend(plan, step: step, girth: girth) }
            dateColumn(choice)
        }
        .frame(width: width, height: plan.height, alignment: .topLeading)
        .clipped()
        .onChange(of: choice.shown) { _, _ in if moving != nil { Haptics.tick() } }
        .onChange(of: due) { _, _ in
            picked = nil
            moving = nil
        }
        // Unterbricht das Rollen den Zug, meldet iOS kein Ende: Dann bleibt die Woche hier stehen.
        .onChange(of: isTouched) { _, touched in if !touched { finish() } }
    }

    private func timeline(_ plan: BauchzeitPlan, choice: WochenWahl, girth: CGFloat, step: CareStep?) -> some View {
        let hint: CGRect? = showsHint(choice) ? plan.hint(girth, size: hintSize) : nil
        return ZStack(alignment: .topLeading) {
            filled(plan, choice: choice, girth: girth, hint: hint)
            if let step {
                let edges = Zeitfenster.girths(step)
                BauchBand(plan: plan, from: edges.from, to: edges.to, girth: girth).fill(Pass.windowNext)
            }
            BauchBogen(plan: plan, girth: girth).fill(Pass.weekOutline)
            grip(at: plan.handle(girth))
            if let hint { hintLabel(hint) }
        }
        .frame(width: width, height: plan.height, alignment: .topLeading)
        .contentShape(Rectangle())
        .onTapGesture { point in tapped(plan.tap(point, girth: girth), choice: choice) }
        .gesture(drag(perWeek: plan.perWeek))
        .animation(moving == nil && !reduceMotion ? .spring(response: 0.35, dampingFraction: 0.9) : nil, value: girth)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("week.title", choice.shown))
        .accessibilityValue(spoken(choice))
        .accessibilityHint(T("home.week.hint"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onOpenWeek(picked) }
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: change { $0.step(1) }
            case .decrement: change { $0.step(-1) }
            @unknown default: break
            }
        }
        .accessibilityIdentifier("home.timeline")
    }

    // MARK: Satz zum Griff

    private func showsHint(_ choice: WochenWahl) -> Bool { !knowsGrip && moving == nil && choice.isToday }
    private var hintFont: CGFloat { min(TextMass.scaled(12, .caption1), 15) }
    private var hintSize: CGSize {
        CGSize(width: TextMass.width(T("home.drag"), hintFont) + 22, height: ceil(hintFont * 1.2) + 12)
    }

    private func hintLabel(_ place: CGRect) -> some View {
        Text(T("home.drag"))
            .font(.system(size: hintFont, weight: .semibold)).foregroundStyle(Color(hex: 0x111827))
            .lineLimit(1).minimumScaleFactor(0.8)
            .padding(.horizontal, 10)
            .frame(width: place.width, height: place.height)
            .background { Capsule().fill(Color.white).shadow(color: Color.black.opacity(0.2), radius: 4, y: 2) }
            .offset(x: place.minX, y: place.minY)
    }

    /// Was bis zur gezeigten Woche gefüllt ist: Frucht und Vergleich.
    private func filled(_ plan: BauchzeitPlan, choice: WochenWahl, girth: CGFloat, hint: CGRect?) -> some View {
        // Neben dem Satz zum Griff macht der Vergleich Platz.
        let limit: CGFloat = hint.map { $0.minX - 8 - Pass.side } ?? .greatestFiniteMagnitude
        return ZStack(alignment: .topLeading) {
            plan.line(girth).fill(Pass.belly)
            if choice.shown >= WeekInfo.first {
                let info = WeekInfo.info(for: choice.shown)
                let fruit: CGRect = plan.fruit(girth)
                FruitView(key: info.sizeKey)
                    .frame(width: fruit.width, height: fruit.height)
                    .position(x: fruit.midX, y: fruit.midY)
                comparison(info, plan: plan, girth: girth, bottom: plan.endTop, limit: limit)
            }
        }
        .clipShape(plan.end)
    }

    private func comparison(_ info: WeekInfo, plan: BauchzeitPlan, girth: CGFloat, bottom: CGFloat, limit: CGFloat) -> some View {
        let start: CGFloat = plan.textTop(girth)
        let large: CGFloat = min(TextMass.scaled(17), 22)
        let small: CGFloat = min(rangeSize, 17)
        let measure: String = Self.measure(info)
        let set = Self.fit(info.headline, measure: measure, plan: plan, girth: girth, start: start, bottom: bottom, large: large, small: small,
                           limit: limit)
        return VStack(alignment: .leading, spacing: 2) {
            (Text(info.headline) + Text(verbatim: "\u{00A0}") + Text(Image(systemName: "chevron.right")).font(.system(size: set.size * 0.7, weight: .bold)))
                .font(.system(size: set.size, weight: .semibold))
            if set.showsMeasure { Text(measure).font(.system(size: small)) }
        }
        .foregroundStyle(Color.white)
        .fixedSize(horizontal: false, vertical: true)
        .frame(width: set.width, alignment: .leading)
        .offset(x: Pass.side, y: start)
    }

    /// Zuerst zwei Zeilen so groß wie möglich, sonst mehr Zeilen; zuletzt fällt das Maß weg (es steht auf der Seite der Woche).
    static func fit(_ headline: String, measure: String, plan: BauchzeitPlan, girth: CGFloat, start: CGFloat, bottom: CGFloat,
                    large: CGFloat, small: CGFloat, limit: CGFloat = .greatestFiniteMagnitude) -> (size: CGFloat, width: CGFloat, showsMeasure: Bool) {
        // Der Pfeil steht mit in der letzten Zeile.
        let text: String = headline + "\u{00A0}›"
        for lines in [2, 3, 4] {
            let head: CGFloat = large * 1.22 * CGFloat(lines)
            let width: CGFloat = min(plan.textWidth(girth, from: start, height: head), limit)
            guard width > 40 else { continue }
            let found = TextMass.fit(text, from: large, to: lines < 4 ? 14 : 11, width: width, height: head + 1)
            guard found.fits else { continue }
            let used: CGFloat = TextMass.height(text, found.size, width: width)
            let below: CGFloat = measure.isEmpty ? 0 : TextMass.height(measure, small, .regular, width: width) + 2
            let inside: CGFloat = min(plan.textWidth(girth, from: start, height: used + below), limit)
            let isInside: Bool = inside >= TextMass.width(measure, small, .regular)
            return (found.size, width, !measure.isEmpty && start + used + below <= bottom && isInside)
        }
        let height: CGFloat = max(bottom - start, 40)
        return (11, max(min(plan.textWidth(girth, from: start, height: height), limit), 60), false)
    }

    /// „etwa 29 cm, 570 g“; ohne gültige Formel (Woche 4 und 5) nichts.
    static func measure(_ info: WeekInfo) -> String {
        guard info.lengthCm != nil else { return "" }
        guard let weight = info.weightText else { return T("home.measure.one", info.lengthText) }
        return T("home.measure", info.lengthText, weight)
    }

    private func spoken(_ choice: WochenWahl) -> String {
        guard choice.shown >= WeekInfo.first else { return "" }
        let info = WeekInfo.info(for: choice.shown)
        return info.headline + ". " + info.measures
    }

    private func grip(at point: CGPoint) -> some View {
        HStack(spacing: 7) {
            Image(systemName: "chevron.left")
            Image(systemName: "chevron.right")
        }
        .font(.system(size: 14, weight: .bold))
        .foregroundStyle(Color(hex: 0x111827))
        .frame(width: 2 * BauchzeitPlan.grip, height: 2 * BauchzeitPlan.grip)
        .background { Circle().fill(Color.white).shadow(color: Color.black.opacity(0.28), radius: 5, y: 2) }
        .position(x: point.x, y: point.y)
    }

    private func week40(_ plan: BauchzeitPlan) -> some View {
        Text(T("week.title", 40))
            .font(.system(size: captionSize, weight: .semibold)).foregroundStyle(Pass.ink)
            .lineLimit(1)
            .offset(x: plan.week40.minX, y: plan.week40.minY)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    // MARK: Nächste Untersuchung

    private func rangeText(_ step: CareStep, isNow: Bool) -> String { step.range + (isNow ? " · " + T("week.now") : "") }

    /// Name und Zeitraum, mit einem Strich am Farbband festgemacht. Antippen öffnet den Vorsorge-Fahrplan.
    private func legend(_ plan: BauchzeitPlan, step: CareStep, girth: CGFloat) -> some View {
        let edges = Zeitfenster.girths(step)
        let anchor: CGPoint? = plan.anchor(from: edges.from, to: edges.to, girth: girth)
        let end = CGPoint(x: plan.legend.minX + 2, y: plan.legend.minY + 2)
        return ZStack(alignment: .topLeading) {
            if let anchor {
                Path { path in
                    path.move(to: anchor)
                    path.addLine(to: end)
                }
                .stroke(Pass.ink, style: StrokeStyle(lineWidth: 1, lineCap: .round))
                .allowsHitTesting(false)
                .accessibilityHidden(true)
                Circle().fill(Pass.ink).frame(width: 6, height: 6)
                    .position(anchor)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            Button(action: onOpenCare) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(step.title).font(.system(size: titleSize, weight: .semibold)).foregroundStyle(Pass.ink)
                    Text(rangeText(step, isNow: step.contains(week: progress.week))).font(.system(size: rangeSize)).foregroundStyle(Pass.mute)
                }
                .lineLimit(1).minimumScaleFactor(0.7)
                .padding(.top, Self.legendTop)
                .frame(width: plan.legend.width, height: plan.legend.height, alignment: .topLeading)
                .contentShape(Rectangle())
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            .offset(x: plan.legend.minX, y: plan.legend.minY)
            .accessibilityHint(T("tool.care"))
        }
    }

    // MARK: Woche und Termin

    private func dateColumn(_ choice: WochenWahl) -> some View {
        Group {
            if choice.isToday { today } else { chosen(choice) }
        }
        .frame(width: columnWidth, alignment: .leading)
        .offset(x: columnX, y: top + 2)
    }

    private func number(_ text: String) -> some View {
        Text(verbatim: text)
            .font(Pass.number(numberSize)).tracking(-3)
            .foregroundStyle(Pass.ink)
            .lineLimit(1).minimumScaleFactor(0.5)
            .padding(.vertical, -6)
    }

    private var caption: some View {
        Text(T("tab.week")).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute)
    }

    private var today: some View {
        Button(action: onEditDue) {
            VStack(alignment: .leading, spacing: 0) {
                caption
                number("\(progress.week)+\(progress.day)")
                Text(Pregnancy.countdown(due, now: now)).font(Pass.body(17, bold: true)).foregroundStyle(Pass.ink)
                Text(dueLine).font(Pass.body(15, relativeTo: .subheadline)).foregroundStyle(Pass.mute).padding(.top, 2)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Pregnancy.label(week: progress.week, day: progress.day) + ", " + Pregnancy.countdown(due, now: now) + ", " + dueLine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(T("home.editdue"))
    }

    /// Eine andere Woche: ihre Zahl, zwei Pfeile und der Weg zurück.
    private func chosen(_ choice: WochenWahl) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            caption
            number("\(choice.shown)")
            HStack(spacing: 4) {
                arrow("chevron.left", step: -1, label: "week.previous", choice: choice)
                Button { change { $0.backToToday() } } label: {
                    Text(T("tab.home")).font(Pass.capped(16, bold: true, upTo: .extraExtraLarge)).foregroundStyle(Pass.onButton)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .padding(.horizontal, 12)
                        .frame(minWidth: 60, minHeight: 34)
                        .background(Pass.button, in: Capsule())
                        .frame(height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("home.backToToday")
                arrow("chevron.right", step: 1, label: "week.next", choice: choice)
            }
            .padding(.leading, -14)
        }
    }

    private func arrow(_ symbol: String, step: Int, label: String, choice: WochenWahl) -> some View {
        let isPossible: Bool = choice.canStep(step)
        return Button { change { $0.step(step) } } label: {
            Image(systemName: symbol).font(.system(size: 16, weight: .bold)).foregroundStyle(Pass.ink)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(isPossible ? 1 : 0.35)
        .disabled(!isPossible)
        .accessibilityLabel(T(label))
    }

    // MARK: Bedienung

    private func tapped(_ tap: BauchzeitPlan.Tap, choice: WochenWahl) {
        switch tap {
        case .step(let step): change { $0.step(step) }
        case .week(let week): change { $0.pick(week) }
        case .belly: onOpenWeek(choice.isToday ? nil : choice.shown)
        case .none: break
        }
    }

    private func drag(perWeek: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 12)
            .updating($isTouched) { _, state, _ in state = true }
            .onChanged { value in
                if isSideways == nil {
                    isSideways = WochenWahl.isSideways(value.translation)
                    origin = value.translation.width
                }
                guard isSideways == true else { return }
                var next: WochenWahl = resting
                next.drag(by: Double((value.translation.width - origin) / perWeek))
                moving = next
            }
            .onEnded { _ in finish() }
    }

    private func finish() {
        isSideways = nil
        guard var last = moving else { return }
        last.release()
        picked = last.picked
        knowsGrip = true
        moving = nil
    }
}

/// Frühe Wehen: zuerst anrufen, dann warum, dann der Notruf. Regel und Wortlaut wie im Wehen-Timer und auf „Wann sofort anrufen?“.
struct FrueheWehenView<Rows: View>: View {
    @Environment(\.openURL) private var openURL
    @AppStorage(Warning.numberKey) private var number = ""
    let width: CGFloat
    let height: CGFloat
    let top: CGFloat
    let due: Date
    let now: Date
    let contractions: [Contraction]
    let onOpenTimer: () -> Void
    @ViewBuilder var rows: Rows

    private var hint: (reason: String, action: String) { FruehHinweis.split(T("ctr.early")) }
    private var hour: [Contraction] { ContractionMath.lastHour(contractions, now: now) }
    private var emergency: String? { Warning.emergencyNumber(region: PhotoCore.AppLanguage.region) }

    /// Platz für Satz, Knöpfe und die ersten Zeilen darunter.
    private var below: CGFloat { height < 660 ? 372 : 394 }
    private var columnX: CGFloat { width * 180 / 393 }
    private var columnWidth: CGFloat { width - columnX - Pass.side }
    private var isSmall: Bool { height < 660 }
    private var lineSize: CGFloat { min(TextMass.scaled(isSmall ? 14 : 16), 20) }
    private var shown: [Contraction] { Array(hour.prefix(4)) }

    /// Spalten so breit wie ihr längster Eintrag; passt die Zeile nicht in den Bauch, wird die Schrift kleiner.
    private var columns: (size: CGFloat, widths: [CGFloat]) {
        let starts: [String] = shown.map { began($0) }
        let lengths: [String] = shown.map { lasted($0) }
        let gaps: [String] = shown.indices.map { gap(at: $0) }
        func widest(_ texts: [String], _ size: CGFloat) -> CGFloat { (texts.map { TextMass.width($0, size) }.max() ?? 0) + 2 }
        var size: CGFloat = lineSize
        var widths: [CGFloat] = []
        while true {
            widths = [widest(starts, size), widest(lengths, size), widest(gaps, size)]
            if Self.total(widths) <= width * 0.6 || size <= 11 { return (size, widths) }
            size -= 0.5
        }
    }
    private var headSize: CGFloat { min(TextMass.scaled(isSmall ? 16 : 18), 22) }
    private var lineHeight: CGFloat { ceil(lineSize * (isSmall ? 1.42 : 1.8)) }

    var body: some View {
        let progress = Pregnancy.progress(due: due, now: now)
        VStack(alignment: .leading, spacing: 0) {
            picture(girth: Growing.share(week: progress.week, day: progress.day))
            VStack(alignment: .leading, spacing: 0) {
                reason(week: progress.week, day: progress.day)
                callButton.padding(.top, 10)
                emergencyPart.padding(.top, 12)
                VStack(alignment: .leading, spacing: 0) { rows }.padding(.top, 10)
                if emergency != nil {
                    Text(T("urgent.sos.region", Warning.regionName(PhotoCore.AppLanguage.region)))
                        .font(Pass.caption).foregroundStyle(Pass.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
                }
            }
            .padding(.horizontal, Pass.side).padding(.top, 12).padding(.bottom, 20)
        }
    }

    // MARK: Bild

    private func picture(girth: CGFloat) -> some View {
        let title: String = hint.action
        let limit: CGFloat = isSmall ? 84 : 112
        let largest: CGFloat = min(TextMass.scaled(isSmall ? 24 : 30, .title1), 36)
        let size: CGFloat = TextMass.fit(title, from: largest, to: 17, width: columnWidth, height: limit).size
        let titleHeight: CGFloat = TextMass.height(title, size, width: columnWidth)
        let columns = self.columns
        let headline: String = T("home.early.count", hour.count)
        let head: CGFloat = TextMass.fit(headline.replacingOccurrences(of: " ", with: "\u{00A0}"), from: headSize, to: 11, width: width * 0.6, height: 100).size
        let table = CGSize(width: max(TextMass.width(headline, head), Self.total(columns.widths)), height: ceil(headSize * 1.3) + 4 + CGFloat(shown.count) * lineHeight)
        let plan = FruehPlan(width: width, height: min(height + top - below, 430), girth: girth, columnX: columnX,
                             titleBottom: top + 4 + titleHeight, table: table, clock: BauchzeitBild.clockBottom(top))
        return ZStack(alignment: .topLeading) {
            Button(action: onOpenTimer) {
                ZStack(alignment: .topLeading) {
                    BauchTropfen(line: plan.line, bottom: plan.height, roundness: plan.roundness).fill(Pass.belly)
                    list(headline, size: head, columns: columns).frame(width: table.width, alignment: .leading).offset(x: Pass.side, y: plan.tableTop)
                }
                .frame(width: width, height: plan.height, alignment: .topLeading)
                .contentShape(BauchTropfen(line: plan.line, bottom: plan.height, roundness: plan.roundness))
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("tool.contractions"))
            Text(title)
                .font(.system(size: size, weight: .semibold)).foregroundStyle(Pass.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: columnWidth, alignment: .leading)
                .offset(x: columnX, y: top + 4)
                .accessibilityAddTraits(.isHeader)
                .accessibilitySortPriority(1)
        }
        .frame(width: width, height: plan.height, alignment: .topLeading)
        .clipped()
    }

    private func list(_ headline: String, size: CGFloat, columns: (size: CGFloat, widths: [CGFloat])) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(headline).font(.system(size: size, weight: .semibold))
                .fixedSize()
                .frame(height: ceil(headSize * 1.3) + 4, alignment: .topLeading)
            ForEach(Array(shown.enumerated()), id: \.element.id) { index, item in
                HStack(spacing: 12) {
                    Text(verbatim: began(item))
                        .frame(width: columns.widths[0], alignment: .leading)
                    Text(verbatim: lasted(item)).fontWeight(.semibold)
                        .frame(width: columns.widths[1], alignment: .leading)
                    Text(verbatim: gap(at: index))
                        .frame(width: columns.widths[2], alignment: .leading)
                }
                .font(.system(size: columns.size)).monospacedDigit()
                .lineLimit(1).minimumScaleFactor(0.6)
                .frame(height: lineHeight)
            }
        }
        .foregroundStyle(Color.white)
        .accessibilityElement(children: .combine)
    }

    /// Alle Spalten mit zwei Abständen von 12.
    private static func total(_ widths: [CGFloat]) -> CGFloat { widths.reduce(CGFloat(24)) { $0 + $1 } }

    private func began(_ item: Contraction) -> String {
        item.start.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: AppLanguage.locale).gregorian)
    }

    private func lasted(_ item: Contraction) -> String {
        guard let seconds = item.duration else { return "–" }
        return T("ctr.row.duration", DurationText.clock(seconds))
    }

    private func gap(at index: Int) -> String {
        guard let seconds = ContractionMath.interval(hour, at: index) else { return "" }
        return T("ctr.row.interval", DurationText.clock(seconds))
    }

    // MARK: Texte und Knöpfe

    private func reason(week: Int, day: Int) -> some View {
        let date: String = due.formatted(.dateTime.day().month(.wide).locale(AppLanguage.locale).gregorian)
        let own: String = " " + Pregnancy.label(week: week, day: day) + ", " + T("home.duedate", date)
        return (Text(hint.reason).foregroundStyle(Pass.ink) + Text(own).foregroundStyle(Pass.mute))
            .font(Pass.body(isSmall ? 15 : 16))
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Ein Hörer steht nur, wo wirklich gewählt wird; ohne Nummer führt der Knopf zum Eintragen.
    @ViewBuilder
    private var callButton: some View {
        let tall: CGFloat = isSmall ? 48 : 56
        if let url = Warning.telURL(number) {
            Button { openURL(url) } label: { CallLabel(text: T("urgent.call", number)) }
                .buttonStyle(PassButtonStyle(height: tall))
        } else {
            NavigationLink { NumberView() } label: { Text(T("call.add")) }
                .buttonStyle(PassButtonStyle(height: tall))
        }
    }

    private var emergencyPart: some View {
        let signs: [String] = Warning.emergency.map { T("urgent.sos.\($0)") }
        return VStack(alignment: .leading, spacing: 2) {
            Text(T("urgent.sos.title")).font(Pass.body(16, bold: true)).foregroundStyle(Pass.ink)
                .accessibilityAddTraits(.isHeader)
            Text(signs.joined(separator: " · ")).font(Pass.body(14, relativeTo: .footnote)).foregroundStyle(Pass.ink)
                .accessibilityLabel(signs.joined(separator: ". "))
            if let emergency, let url = Warning.telURL(emergency) {
                Button { openURL(url) } label: { CallLabel(text: T("urgent.sos.button", emergency)) }
                    .buttonStyle(PassOutlineStyle())
                    .padding(.top, 6)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
