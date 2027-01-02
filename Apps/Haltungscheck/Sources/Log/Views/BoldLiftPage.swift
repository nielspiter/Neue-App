import SwiftUI
import PhotoCore

// Übungs-Seite in der neuen Gestaltung (`LookVariant.bold`): „Die Treppe“. Jedes der letzten Trainings ist eine Stufe, so hoch wie sein
// Gewicht; auf der letzten steht der Mensch in der Übung oder ihr Gerät.

/// Ein Training auf der Treppe.
struct BoldStep: Equatable {
    let date: Date
    /// Gewicht in der gewählten Einheit, sonst Wiederholungen oder Sekunden.
    let value: Double
    /// „70“ auf der Stufe und „70 kg“ in Worten.
    let short: String
    let full: String

    /// Höchstens so viele Trainings stehen auf der Treppe, die übrigen unter „Alle Sätze“.
    static let most = 4
}

/// Was eine Übungs-Seite über die letzten Trainings sagt. Reine Rechnung, testbar.
struct BoldLiftStory: Equatable {
    enum Change: Equatable {
        case first
        /// Mehr als im Training davor, und nur dann wird etwas orange.
        case more(String)
        case same
        /// Weniger: gesagt wird es wie „mehr“, aber ohne Farbe und ohne Wertung.
        case less
    }

    /// Älteste zuerst, höchstens `BoldStep.most`.
    let steps: [BoldStep]
    let change: Change
    /// „5 kg“, um so viel war es weniger als im Training davor; sonst `nil`.
    var drop: String?
    /// Große Zahl und Einheit des letzten Trainings.
    let number: String
    let unit: String
    /// Gewicht in kg für das Gerätebild; `nil`, wenn Wiederholungen oder Zeit zählen.
    let kg: Double?
    let kgBefore: Double?
    /// Arbeitssätze und meiste Wiederholungen des letzten Trainings.
    let sets: Int
    let reps: Int
    /// Trainings mit mindestens einem erledigten Satz dieser Übung.
    let trainings: Int

    var isMore: Bool {
        if case .more = change { return true }
        return false
    }

    /// `nil`, solange kein Arbeitssatz eingetragen ist.
    static func of(_ lift: Lift, workouts: [Workout], unit: WeightUnit = .current) -> BoldLiftStory? {
        var trainings = 0
        var days: [(date: Date, kg: Double, reps: Int, sets: Int)] = []
        for workout in workouts.sorted(by: { $0.start < $1.start }) {
            let done = LogMath.doneSets(of: lift.id, in: workout)
            guard !done.isEmpty else { continue }
            trainings += 1
            let working = done.filter { $0.kind.isWorking }
            guard !working.isEmpty else { continue }
            let kg: Double = working.map { $0.kg ?? 0 }.max() ?? 0
            let reps: Int = working.map { $0.reps ?? 0 }.max() ?? 0
            days.append((date: workout.start, kg: kg, reps: reps, sets: working.count))
        }
        // Wie bisher: Bei Übungen mit Gewicht zählen nur Trainings mit Gewicht, sonst Wiederholungen oder Zeit.
        let heavy = days.filter { $0.kg > 0 }
        let usesWeight: Bool = lift.measure == .weightReps && !heavy.isEmpty
        let shown = Array((usesWeight ? heavy : days).suffix(BoldStep.most))
        guard let last = shown.last else { return nil }
        let before = shown.dropLast().last

        let steps: [BoldStep] = shown.map { day in
            if usesWeight {
                return BoldStep(date: day.date, value: unit.value(day.kg), short: unit.number(day.kg), full: unit.format(day.kg))
            }
            return BoldStep(date: day.date, value: Double(day.reps), short: shortAmount(day.reps, lift: lift), full: amount(day.reps, lift: lift))
        }

        var change = Change.first
        var drop: String?
        if let before {
            let now: Double = usesWeight ? last.kg : Double(last.reps)
            let then: Double = usesWeight ? before.kg : Double(before.reps)
            if now > then + 0.01 {
                change = .more(usesWeight ? LoadText.difference(from: before.kg, to: last.kg, unit: unit) : amount(last.reps - before.reps, lift: lift))
            } else if now < then - 0.01 {
                change = .less
                drop = usesWeight ? LoadText.difference(from: last.kg, to: before.kg, unit: unit) : amount(before.reps - last.reps, lift: lift)
            } else {
                change = .same
            }
        }
        let isTime = lift.measure == .time
        let number: String = usesWeight ? unit.number(last.kg) : (isTime ? amount(last.reps, lift: lift) : "\(last.reps)")
        let sign: String = usesWeight ? unit.symbol : (isTime ? "" : T("set.col.reps"))
        return BoldLiftStory(steps: steps, change: change, drop: drop, number: number, unit: sign, kg: usesWeight ? last.kg : nil,
                             kgBefore: usesWeight ? before?.kg : nil, sets: last.sets, reps: last.reps, trainings: trainings)
    }

    private static func amount(_ reps: Int, lift: Lift) -> String {
        lift.measure == .time ? SetText.time(reps) : T("set.text.reps", reps)
    }

    /// Auf der Stufe ohne „Wdh.“, das steht schon an der großen Zahl.
    private static func shortAmount(_ reps: Int, lift: Lift) -> String {
        guard lift.measure == .time else { return "\(reps)" }
        return reps < 120 ? SetText.time(reps) : LogMath.clock(TimeInterval(reps))
    }

    /// „5 kg weniger“, die Zeile über „als am 25. Dezember“.
    var lessLine: String? { drop.map { T("less.by", $0) } }

    /// Die beiden Zeilen unter der Zahl; die erste nur bei „mehr“.
    var lines: (more: String?, note: String) {
        guard let last = steps.last, let before = steps.dropLast().last else {
            let amount = T("set.text.reps", reps)
            // Ohne Gewicht steht die Menge schon groß da.
            guard kg != nil else { return (nil, sets == 1 ? T("lift.sets.one") : T("routine.sets", sets)) }
            if sets == 1 { return (nil, T("lift.sets.one") + ", " + amount) }
            return (nil, T("routine.sets", sets) + ", " + T("lift.upto", amount))
        }
        // Zwei Trainings am selben Tag: ein Datum würde beide meinen.
        let isSameDay = TextLanguage.calendar.isDate(last.date, inSameDayAs: before.date)
        let day = Self.day(before.date, from: last.date)
        switch change {
        case .more(let more): return (T("more.by", more), isSameDay ? T("lift.than.before") : T("lift.than.day", day))
        case .same: return (nil, isSameDay ? T("lift.same.before") : T("lift.same.day", day))
        // Wie viel es damals war, steht auf der Stufe davor.
        case .less, .first: return (nil, isSameDay ? T("lift.than.before") : T("lift.than.day", day))
        }
    }

    /// Liegt fast ein Jahr dazwischen, gehört das Jahr dazu.
    private static func day(_ date: Date, from last: Date) -> String {
        last.timeIntervalSince(date) > 300 * 86_400 ? date.text(date: .abbreviated, time: .omitted) : date.dayMonth
    }

    /// Alles in Worten, für VoiceOver.
    var spoken: String {
        let lines = self.lines
        let first = ([unit.isEmpty ? number : number + " " + unit, lines.more ?? lessLine].compactMap { $0 }).joined(separator: ", ")
        let row = steps.map { $0.date.dayMonth + ": " + $0.full }.joined(separator: ", ")
        return first + " " + lines.note + ". " + T("lift.latest") + ": " + row
    }
}

/// Maße der Treppe. Reine Rechnung, testbar.
struct BoldStairs: Equatable {
    struct Box: Equatable {
        let x: CGFloat
        let width: CGFloat
        let height: CGFloat
    }

    let boxes: [Box]
    /// Letzte Stufe: Sie reicht bis an den rechten Rand.
    var lead: Box? { boxes.last }

    /// Tiefe der Trittflächen.
    static let depth: CGFloat = 12

    /// Anteil zwischen kleinster (0) und großer Vorlage (1) aus der Höhe der Szene.
    static func share(_ height: CGFloat) -> CGFloat { min(max((height - 354) / 109, 0), 1) }

    /// Die letzte Stufe ist immer gleich hoch, darum ist auch die Figur immer gleich groß; die anderen liegen darunter oder darüber. Eine
    /// Stufe Unterschied ist die halbe Spanne, erst bei drei verschiedenen Werten wird die ganze genutzt: 70 statt 60 kg sieht man klar,
    /// es wirkt aber nie doppelt so hoch.
    /// `room`: höher dürfen die Stufen links nicht werden, darüber steht Text.
    static func heights(_ values: [Double], share: CGFloat, room: CGFloat = .infinity) -> [CGFloat] {
        let top: CGFloat = 104 + 26 * share
        let span: CGFloat = 40 + 18 * share
        /// So viel braucht die Beschriftung der letzten Stufe.
        let least: CGFloat = 76 + 6 * share
        guard let low = values.min(), let high = values.max(), let last = values.last else { return [] }
        var kinds: [Double] = []
        for value in values where !kinds.contains(where: { abs($0 - value) < 0.01 }) { kinds.append(value) }
        guard kinds.count > 1 else { return values.map { _ in top } }
        var used: CGFloat = kinds.count == 2 ? span / 2 : span
        var lead: CGFloat = top
        let above = CGFloat((high - last) / (high - low))
        if above > 0, lead + above * used > room {
            lead = min(top, max(room - above * used, least))
            used = min(used, max(room - lead, 12) / above)
        }
        return values.map { lead + CGFloat(($0 - last) / (high - low)) * used }
    }

    /// `leadX`: linke Kante der letzten Stufe. Weniger als vier Trainings lassen links Platz.
    static func make(_ values: [Double], width: CGFloat, leadX: CGFloat, share: CGFloat, room: CGFloat = .infinity) -> BoldStairs {
        let heights = Self.heights(values, share: share, room: room)
        let wide: CGFloat = leadX / CGFloat(BoldStep.most - 1)
        let count = heights.count
        let boxes: [Box] = heights.enumerated().map { index, height in
            guard index < count - 1 else { return Box(x: leadX, width: width - leadX, height: height) }
            return Box(x: leadX - CGFloat(count - 1 - index) * wide, width: wide, height: height)
        }
        return BoldStairs(boxes: boxes)
    }
}

/// Wo Körper und Füße in den fertigen Bildern der Übungen liegen, am Bild ausgemessen (0 bis 1). Wer ein Bild tauscht, misst neu.
struct BoldStand: Equatable {
    /// Größe des Bildes; nur das Verhältnis zählt.
    let size: CGSize
    let left: CGFloat
    let top: CGFloat
    let right: CGFloat
    let bottom: CGFloat
    /// Was im untersten Siebtel auf dem Boden steht.
    let footLeft: CGFloat
    let footRight: CGFloat

    private init(_ width: CGFloat, _ height: CGFloat, _ left: CGFloat, _ top: CGFloat, _ right: CGFloat, _ bottom: CGFloat,
                 _ footLeft: CGFloat, _ footRight: CGFloat) {
        size = CGSize(width: width, height: height)
        self.left = left
        self.top = top
        self.right = right
        self.bottom = bottom
        self.footLeft = footLeft
        self.footRight = footRight
    }

    /// Schlüssel: Name des Bildes in `BodyFigure.key`.
    static let all: [String: BoldStand] = [
        "figur-squat-1": BoldStand(659, 900, 0.102, 0.068, 0.804, 0.976, 0.352, 0.675),
        "figur-deadlift-0": BoldStand(812, 900, 0.089, 0.074, 0.828, 0.974, 0.169, 0.725),
        "figur-bench_press-1": BoldStand(900, 529, 0.091, 0.074, 0.894, 1.0, 0.143, 0.894),
        "figur-barbell_row-1": BoldStand(768, 900, 0.068, 0.103, 0.835, 0.993, 0.285, 0.549),
        "figur-overhead_press-1": BoldStand(302, 899, 0.262, 0.031, 0.927, 0.984, 0.291, 0.738),
        "figur-lunge-1": BoldStand(900, 897, 0.174, 0.065, 0.861, 0.978, 0.176, 0.861),
        "figur-push_up-1": BoldStand(900, 236, 0.074, 0.250, 0.836, 1.0, 0.114, 0.692),
        "figur-plank-0": BoldStand(900, 265, 0.078, 0.185, 0.874, 1.0, 0.108, 0.874),
        "figur-lat_pulldown-1": BoldStand(517, 900, 0.097, 0.002, 0.849, 0.979, 0.155, 0.849)
    ]

    /// Bildrahmen mit den Füßen bei `floor`, und die linke Kante der Stufe, auf der alles steht.
    func place(width: CGFloat, floor: CGFloat, room: CGFloat) -> (frame: CGRect, leadX: CGFloat) {
        let high: CGFloat = (bottom - top) * size.height
        let wide: CGFloat = (right - left) * size.width
        let scale: CGFloat = min(max(room, 40) / high, width * 0.52 / wide)
        let w: CGFloat = size.width * scale
        let h: CGFloat = size.height * scale
        let base: CGFloat = width * 0.361
        // Füße mittig auf der Stufe, der Körper bleibt ganz im Bild.
        let middle: CGFloat = width - base / 2 - 6 - (footLeft + footRight) / 2 * w
        let x: CGFloat = min(middle, width - 6 - right * w)
        let frame = CGRect(x: x, y: floor - bottom * h, width: w, height: h)
        return (frame, min(width - base, x + footLeft * w - 10))
    }
}

/// Wo das Gerät steht, wenn es zur Übung keine Figur gibt.
enum BoldGearStand {
    static let aspect: CGFloat = 140.0 / 180

    /// Unterkante der Zeichnung in ihrem Rahmen (`LoadDrawing.swift`), damit nichts über der Stufe schwebt.
    static func bottom(lift: Lift, kg: Double?, size: CGSize) -> CGFloat {
        let middle: CGFloat = size.height / 2
        func high(_ breadth: CGFloat) -> CGFloat { min(size.height, size.width / breadth) }
        switch Gear.of(lift, kg: kg) {
        case .barbell, .pin, .disc:
            let spots = LiftDrawing(lift: lift, kg: kg, previous: nil).end(place: .alone).spots(in: size)
            return middle + (spots.map(\.radius).max() ?? 12)
        case .dumbbell: return middle + high(0.96) * 0.30
        case .kettlebell: return middle + high(0.76) * 0.41
        case .stack: return middle + high(0.76) * 0.47
        case .mat: return middle + high(1.28) * 0.30
        case .watch: return middle + high(0.6) * 0.5
        }
    }
}

/// Übungen mit der Langhantel, zu denen es keine Figur gibt: die ganze Hantel liegt auf der Stufe, was dazukam orange. Ein Ende allein sähe aus,
/// als fehlte der Rest.
struct BoldBarbell: View {
    @Environment(\.colorScheme) private var scheme
    let lift: Lift
    let kg: Double?
    var previous: Double?

    static let aspect: CGFloat = LoadArc.size.height / LoadArc.size.width

    static func shows(_ lift: Lift, kg: Double?) -> Bool { Gear.of(lift, kg: kg) == .barbell }

    static func bar(_ lift: Lift, kg: Double?, previous: Double? = nil) -> LoadArc {
        LoadArc(plates: LiftLoad.plates(kg: kg, previous: previous, equipment: lift.equipment), bend: 0)
    }

    var body: some View {
        let colors = LoadColors.of(scheme)
        let bar = Self.bar(lift, kg: kg, previous: previous)
        Canvas { context, size in bar.draw(in: context, size: size, colors: colors) }
            .accessibilityHidden(true)
    }
}

/// Farben der Stufen, hell und dunkel.
struct BoldStairColors {
    let front: Gradient
    let tread: Gradient
    let side: Color
    let edge: Color
    let lead: Gradient
    let leadTread: Gradient
    let more: Gradient
    let leadSide: Color
    let shade: Color

    static func of(_ scheme: ColorScheme) -> BoldStairColors { scheme == .dark ? dark : light }

    private static func pair(_ top: UInt32, _ bottom: UInt32) -> Gradient { Gradient(colors: [Color(hex: top), Color(hex: bottom)]) }

    static let light = BoldStairColors(front: pair(0xE9EEF4, 0xD3DBE5), tread: pair(0xF6F8FB, 0xFFFFFF), side: Color(hex: 0xBCC7D5),
                                       edge: Color(hex: 0xDCE3EB), lead: pair(0x364254, 0x19212D), leadTread: pair(0x4A586D, 0x66738A),
                                       more: pair(0xD45A20, 0xF0793F), leadSide: Color(hex: 0x131A24), shade: Color(hex: 0x1D2740).opacity(0.2))
    static let dark = BoldStairColors(front: pair(0x2B3543, 0x1E2631), tread: pair(0x3A4657, 0x465367), side: Color(hex: 0x171D26),
                                      edge: Color(hex: 0x4A5769), lead: pair(0x56657C, 0x38445A), leadTread: pair(0x7E8DA3, 0x94A3B8),
                                      more: pair(0xE06A30, 0xFF9562), leadSide: Color(hex: 0x2A3445), shade: Color.black.opacity(0.4))
}

/// Die gezeichneten Stufen; Schrift liegt darüber. Der Boden ist die Unterkante.
struct BoldStairsImage: View {
    @Environment(\.colorScheme) private var scheme
    let stairs: BoldStairs
    let isMore: Bool

    var body: some View {
        let colors = BoldStairColors.of(scheme)
        Canvas { context, size in
            for index in stairs.boxes.indices { draw(index, in: context, floor: size.height, colors: colors) }
            context.fill(Path(CGRect(x: 0, y: size.height - 1, width: size.width, height: 1)), with: .color(Brand.oldArc))
        }
        .accessibilityHidden(true)
    }

    private func fill(_ context: GraphicsContext, _ path: Path, _ gradient: Gradient, _ rect: CGRect) {
        context.fill(path, with: .linearGradient(gradient, startPoint: CGPoint(x: 0, y: rect.minY), endPoint: CGPoint(x: 0, y: rect.maxY)))
    }

    private func draw(_ index: Int, in context: GraphicsContext, floor: CGFloat, colors: BoldStairColors) {
        let box = stairs.boxes[index]
        let isLead = index == stairs.boxes.count - 1
        let depth = BoldStairs.depth
        let y: CGFloat = floor - box.height
        let right: CGFloat = box.x + box.width
        let next: BoldStairs.Box? = isLead ? nil : stairs.boxes[index + 1]
        let goesUp: Bool = next.map { $0.height > box.height + 0.5 } ?? false
        let goesDown: Bool = next.map { $0.height < box.height - 0.5 } ?? false

        // Tritt: nach hinten rechts; hinter einer höheren Stufe verschwindet seine Ecke, die letzte läuft aus dem Bild.
        var tread = Path()
        tread.move(to: CGPoint(x: box.x, y: y))
        tread.addLine(to: CGPoint(x: box.x + depth, y: y - depth))
        if goesUp || isLead {
            tread.addLine(to: CGPoint(x: right, y: y - depth))
        } else {
            tread.addLine(to: CGPoint(x: right + depth, y: y - depth))
        }
        tread.addLine(to: CGPoint(x: right, y: y))
        tread.closeSubpath()
        let top = CGRect(x: box.x, y: y - depth, width: box.width, height: depth)
        fill(context, tread, isLead ? (isMore ? colors.more : colors.leadTread) : colors.tread, top)
        if !isLead { context.stroke(tread, with: .color(colors.edge), lineWidth: 1) }

        let front = CGRect(x: box.x, y: y, width: box.width, height: box.height)
        fill(context, Path(front), isLead ? colors.lead : colors.front, front)
        if goesUp {
            let shadow = CGRect(x: right - 26, y: y, width: 26, height: box.height)
            context.fill(Path(shadow), with: .linearGradient(Gradient(colors: [colors.shade.opacity(0), colors.shade]),
                                                             startPoint: CGPoint(x: shadow.minX, y: 0), endPoint: CGPoint(x: shadow.maxX, y: 0)))
        }
        if goesDown, let next {
            // Geht es abwärts, sieht man die rechte Seite der höheren Stufe.
            let low: CGFloat = floor - next.height
            var side = Path()
            side.move(to: CGPoint(x: right, y: y))
            side.addLine(to: CGPoint(x: right + depth, y: y - depth))
            side.addLine(to: CGPoint(x: right + depth, y: low - depth))
            side.addLine(to: CGPoint(x: right, y: low))
            side.closeSubpath()
            context.fill(side, with: .color(colors.side))
        }
        if index > 0, abs(stairs.boxes[index - 1].height - box.height) < 0.5, !isLead {
            context.fill(Path(CGRect(x: box.x, y: y, width: 1, height: box.height)), with: .color(colors.edge))
        }
    }
}

/// Zahl links, Treppe unten, darauf der Mensch oder das Gerät. Füllt die Höhe, die ihr gegeben wird.
struct BoldLiftScene: View {
    let lift: Lift
    let story: BoldLiftStory?

    /// Niedriger wird die Szene nie, dann rollt die Seite; höher auch nicht, sonst stünde alles verloren.
    static let least: CGFloat = 285
    static let most: CGFloat = 560

    var body: some View {
        GeometryReader { geo in
            let look = BoldLiftLook.of(lift: lift, story: story, size: geo.size)
            ZStack(alignment: .topLeading) {
                let glow: CGFloat = max(look.motif.height * 0.62, 110)
                BoldGlow(reach: glow).position(x: min(look.motif.midX + 24, geo.size.width - 60), y: look.motif.midY)
                BoldStairsImage(stairs: look.stairs, isMore: story?.isMore ?? false)
                motif(look)
                labels(look, height: geo.size.height)
                head(look)
                if (story?.steps.count ?? 0) < 2 { hint(look) }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
        // Zahlen und Stufen teilen sich eine feste Breite; für sehr große Schrift gibt es die Liste.
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private var spoken: String {
        let muscle = lift.muscle.title
        guard let story else { return muscle + ". " + T("empty.title") + ". " + T("liftpage.empty.msg") }
        return muscle + ". " + story.spoken
    }

    @ViewBuilder
    private func motif(_ look: BoldLiftLook) -> some View {
        if let art = look.art {
            Image(art)
                .resizable()
                .interpolation(.high)
                .frame(width: look.motif.width, height: look.motif.height)
                .offset(x: look.motif.minX, y: look.motif.minY)
        } else if BoldBarbell.shows(lift, kg: story?.kg) {
            BoldBarbell(lift: lift, kg: story?.kg, previous: story?.isMore == true ? story?.kgBefore : nil)
                .frame(width: look.motif.width, height: look.motif.height)
                .offset(x: look.motif.minX, y: look.motif.minY)
        } else {
            ArrivingImage(lift: lift, kg: story?.kg, previous: story?.isMore == true ? story?.kgBefore : nil, place: .alone)
                .frame(width: look.motif.width, height: look.motif.height)
                .offset(x: look.motif.minX, y: look.motif.minY)
        }
    }

    @ViewBuilder
    private func labels(_ look: BoldLiftLook, height: CGFloat) -> some View {
        let steps = story?.steps ?? []
        ForEach(Array(zip(steps, look.stairs.boxes).enumerated()), id: \.offset) { index, item in
            let isLead = index == steps.count - 1
            let box = item.1
            VStack(spacing: isLead ? 2 : 0) {
                Text(item.0.short)
                    .font(isLead ? Brand.bigFixed(34) : Brand.fixed(22))
                    .foregroundStyle(isLead ? Color.white : Brand.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                ViewThatFits(in: .horizontal) {
                    Text(item.0.date.dayMonthShort)
                    Text(item.0.date.formatted(.appDateTime.day().month(.defaultDigits).locale(AppLanguage.locale)))
                }
                .font(Brand.fixed(13))
                .foregroundStyle(isLead ? Color(hex: 0xE3E9F1) : Brand.ink.opacity(0.8))
                .lineLimit(1)
            }
            .frame(width: max(box.width - 6, 10))
            .offset(x: box.x + 3, y: height - box.height + (isLead ? look.leadGap : look.stepGap))
        }
    }

    /// Muskel, Zahl und was sich geändert hat.
    private func head(_ look: BoldLiftLook) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            BoldMuscle(lift: lift, isFixed: true)
                .frame(width: max(look.motif.minY < 24 ? look.textRoom : look.wideRoom, 80), alignment: .leading)
            if let story {
                BoldNumber(value: story.number, unit: story.unit, size: look.number)
                    .padding(.leading, -look.number * 0.03)
                    .padding(.vertical, -look.number * 0.1)
                    .padding(.top, 14 + 16 * look.share)
                let lines = story.lines
                VStack(alignment: .leading, spacing: 1) {
                    if let more = lines.more {
                        Text(more).font(Brand.fixed(20, medium: true)).foregroundStyle(Brand.accent)
                    } else if let less = story.lessLine {
                        Text(less).font(Brand.fixed(20, medium: true)).foregroundStyle(Brand.ink)
                    }
                    Text(lines.note)
                        .font(Brand.fixed(story.change == .first ? 17 : 15))
                        .foregroundStyle(story.change == .first ? Brand.ink : Brand.muted)
                }
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: max(look.textRoom, 80), alignment: .leading)
                .padding(.top, 8)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("empty.title")).font(Brand.fixed(24, medium: true)).foregroundStyle(Brand.ink)
                    Text(T("liftpage.empty.msg")).font(Brand.fixed(17)).foregroundStyle(Brand.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: max(look.textRoom, 80), alignment: .leading)
                .padding(.top, 24)
            }
        }
        .padding(.leading, 20)
        .padding(.top, 4)
    }

    private func hint(_ look: BoldLiftLook) -> some View {
        VStack {
            Spacer(minLength: 0)
            Text(T("lift.next.step"))
                .font(Brand.fixed(15))
                .foregroundStyle(Brand.muted)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)
                .frame(width: max((look.stairs.lead?.x ?? 200) - 32, 80), alignment: .leading)
        }
        .padding(.leading, 20)
        .padding(.bottom, 20)
    }
}

/// Der Muskel, mit dem Punkt in der Farbe, die er in der Figur trägt; ohne Figur dazu das Gerät.
struct BoldMuscle: View {
    let lift: Lift
    var isFixed = false

    var body: some View {
        let font = isFixed ? Brand.fixed(15) : Brand.font(.subheadline)
        if BodyFigure.key(lift.id) == nil {
            Text(lift.muscle.title + ", " + lift.equipment.title).font(font).foregroundStyle(Brand.muted)
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Circle().fill(Brand.muscle).frame(width: 10, height: 10)
                Text(lift.muscle.title).font(font).foregroundStyle(Brand.ink)
            }
        }
    }
}

/// Aufteilung der Szene. Reine Rechnung, testbar.
struct BoldLiftLook: Equatable {
    let share: CGFloat
    let stairs: BoldStairs
    /// Rahmen von Figur oder Gerät.
    let motif: CGRect
    /// Name des Bildes; `nil` heißt Gerät.
    let art: String?
    let number: CGFloat
    /// So breit darf Text neben dem Motiv sein und so breit über ihm.
    let textRoom: CGFloat
    let wideRoom: CGFloat
    let leadGap: CGFloat
    let stepGap: CGFloat

    static func of(lift: Lift, story: BoldLiftStory?, size: CGSize) -> BoldLiftLook {
        let share = BoldStairs.share(size.height)
        let values: [Double] = story?.steps.map(\.value) ?? [0]
        let stepRoom: CGFloat = size.height - 185
        let lead: CGFloat = BoldStairs.heights(values, share: share, room: stepRoom).last ?? 0
        // Die Füße stehen auf der Mitte des Tritts.
        let floor: CGFloat = size.height - lead - 4
        let art: String? = BodyFigure.key(lift.id)?.art
        let frame: CGRect
        let leadX: CGFloat
        /// Linke und obere Kante des Sichtbaren.
        let left: CGFloat
        let top: CGFloat
        if let art, let stand = BoldStand.all[art] {
            let place = stand.place(width: size.width, floor: floor, room: floor - 2)
            frame = place.frame
            leadX = place.leadX
            left = frame.minX + stand.left * frame.width
            top = frame.minY + stand.top * frame.height
        } else if BoldBarbell.shows(lift, kg: story?.kg) {
            // Die ganze Hantel ist breit: Die letzte Stufe beginnt weiter links, damit beide Enden auf ihr liegen.
            leadX = size.width * 0.46
            let wide: CGFloat = min(size.width - leadX - 2, (floor - 40) / BoldBarbell.aspect)
            let box = CGSize(width: wide, height: wide * BoldBarbell.aspect)
            let radius: CGFloat = BoldBarbell.bar(lift, kg: story?.kg).radius(in: box)
            frame = CGRect(x: leadX + (size.width - leadX - wide) / 2, y: floor - box.height / 2 - radius, width: wide, height: box.height)
            left = frame.minX + 8
            top = frame.midY - radius
        } else {
            leadX = size.width * 0.54
            let wide: CGFloat = min(size.width - leadX - 4, (floor - 40) / BoldGearStand.aspect)
            let box = CGSize(width: wide, height: wide * BoldGearStand.aspect)
            let bottom: CGFloat = BoldGearStand.bottom(lift: lift, kg: story?.kg, size: box)
            frame = CGRect(x: leadX + (size.width - leadX - wide) / 2, y: floor - bottom, width: wide, height: box.height)
            left = frame.minX
            top = frame.minY
        }
        let stairs = BoldStairs.make(values, width: size.width, leadX: leadX, share: share, room: stepRoom)
        let largest: CGFloat = 84 + 20 * share
        let wide: CGFloat = size.width - 40
        let beside: CGFloat = max(left - 28, 80)
        // Liegt der Körper niedrig, darf die Zahl über ihm die ganze Breite nehmen.
        let numberEnd: CGFloat = 38 + 16 * share + largest
        let room: CGFloat = top > numberEnd ? wide : beside
        var number: CGFloat = largest
        if let story { number = BoldNumber.fit(story.number, unit: story.unit, room: room, largest: largest) }
        return BoldLiftLook(share: share, stairs: stairs, motif: frame, art: art, number: number,
                            textRoom: top > numberEnd + 64 ? wide : beside, wideRoom: wide, leadGap: 12 + 8 * share, stepGap: 2 + 4 * share)
    }
}

/// Titel, Szene, Zeilen: Die Szene nimmt, was die anderen übrig lassen. Reicht es nicht, rollt die Seite.
struct BoldLiftFold: Layout {
    let viewport: CGFloat

    static func scene(viewport: CGFloat, others: CGFloat) -> CGFloat {
        min(max(viewport - others, BoldLiftScene.least), BoldLiftScene.most)
    }

    private func heights(_ subviews: Subviews, width: CGFloat) -> [CGFloat] {
        var heights: [CGFloat] = subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
        guard heights.count == 3 else { return heights }
        heights[1] = Self.scene(viewport: viewport, others: heights[0] + heights[2])
        return heights
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width: CGFloat = proposal.width ?? 375
        return CGSize(width: width, height: heights(subviews, width: width).reduce(0, +))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y: CGFloat = bounds.minY
        for (subview, height) in zip(subviews, heights(subviews, width: bounds.width)) {
            subview.place(at: CGPoint(x: bounds.minX, y: y), anchor: .topLeading, proposal: ProposedViewSize(width: bounds.width, height: height))
            y += height
        }
    }
}

/// Die ganze Seite. `sets`, `records`, `howTo` und `technique` öffnen die Bereiche, die bisher Reiter waren.
struct BoldLiftPage<Sets: View, Records: View, HowTo: View, Technique: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let lift: Lift
    let story: BoldLiftStory?
    let record: String?
    let guide: ExerciseHowTo?
    var onCheck: (() -> Void)?
    @ViewBuilder let sets: () -> Sets
    @ViewBuilder let records: () -> Records
    @ViewBuilder let howTo: () -> HowTo
    @ViewBuilder let technique: () -> Technique

    var body: some View {
        GeometryReader { geo in
            // Auf niedrigen iPhones steht der Name neben dem Pfeil.
            let isLow = geo.size.height < 660 && !typeSize.isAccessibilitySize
            ScrollView {
                if typeSize.isAccessibilitySize {
                    readable
                } else {
                    // 52: die Leiste mit dem Pfeil.
                    BoldLiftFold(viewport: geo.size.height - 52) {
                        if isLow {
                            Color.clear.frame(height: 0)
                        } else {
                            PageTitle(lift.name.softHyphens)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 20)
                        }
                        BoldLiftScene(lift: lift, story: story)
                        rows
                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .subpage {
                if isLow {
                    Text(lift.name)
                        .font(Brand.headingBig(28))
                        .foregroundStyle(Brand.ink)
                        .lineLimit(2)
                        .minimumScaleFactor(0.55)
                        .dynamicTypeSize(...DynamicTypeSize.large)
                        .frame(width: max(geo.size.width - 104, 100), height: 50, alignment: .leading)
                        .accessibilityAddTraits(.isHeader)
                }
            }
        }
    }

    // MARK: Zeilen

    private var rows: some View {
        VStack(spacing: 0) {
            if let story {
                NavigationLink { sets() } label: {
                    row(T("lift.sets.all"), story.trainings == 1 ? T("me.count.one") : T("me.count", story.trainings))
                }
                Hairline()
                NavigationLink { records() } label: { row(T("liftpage.records"), record) }
                Hairline()
            }
            if let guide {
                NavigationLink { howTo() } label: { row(T("liftpage.howto.title"), T("lift.steps", guide.steps.count), note: guide.safety) }
            } else {
                NavigationLink { technique() } label: { row(T("liftpage.technique"), nil) }
            }
            if let onCheck {
                Button(T("liftpage.tech.cta"), action: onCheck)
                    .buttonStyle(MainButtonStyle())
                    .padding(.top, 10)
            }
        }
        .buttonStyle(BoldRowPress())
        .padding(.horizontal, 20)
        .padding(.bottom, 14)
    }

    private func row(_ title: String, _ value: String?, note: String? = nil) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(Brand.font(.body)).foregroundStyle(Brand.ink)
                if let note {
                    Text(note)
                        .font(Brand.font(.subheadline))
                        .foregroundStyle(Brand.muted)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if typeSize.isAccessibilitySize, let value {
                    Text(value).font(Brand.font(.body)).foregroundStyle(Brand.muted)
                }
            }
            Spacer(minLength: 4)
            if !typeSize.isAccessibilitySize, let value {
                Text(value).font(Brand.font(.body)).foregroundStyle(Brand.muted).fixedSize()
            }
            RowArrow()
        }
        .padding(.vertical, 8)
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    // MARK: Größte Schrift

    /// Dieselben Angaben untereinander, die Treppe als Liste.
    private var readable: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 10) {
                PageTitle(lift.name.softHyphens)
                BoldMuscle(lift: lift).fixedSize(horizontal: false, vertical: true)
                if let story {
                    NumberUnit(value: story.number, unit: story.unit, size: 72)
                    let lines = story.lines
                    if let more = lines.more { Text(more).font(Brand.font(.title3, weight: .medium)).foregroundStyle(Brand.accent) }
                    if let less = story.lessLine { Text(less).font(Brand.font(.title3, weight: .medium)).foregroundStyle(Brand.ink) }
                    Text(lines.note).font(Brand.font(.body)).foregroundStyle(Brand.muted)
                } else {
                    Text(T("empty.title")).font(Brand.heading(.title2)).foregroundStyle(Brand.ink)
                    Text(T("liftpage.empty.msg")).font(Brand.font(.body)).foregroundStyle(Brand.muted)
                }
                picture.padding(.vertical, 8)
                if let story, story.steps.count > 1 {
                    SectionTitle(T("lift.latest"))
                    ForEach(Array(story.steps.reversed().enumerated()), id: \.offset) { _, step in
                        VStack(alignment: .leading, spacing: 0) {
                            Text(step.full).font(Brand.font(.body, weight: .medium)).foregroundStyle(Brand.ink)
                            Text(step.date.dayMonth).font(Brand.font(.body)).foregroundStyle(Brand.muted)
                        }
                        .accessibilityElement(children: .combine)
                    }
                } else {
                    Text(T("lift.next.step")).font(Brand.font(.body)).foregroundStyle(Brand.muted)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
            Hairline().padding(.horizontal, 20)
            rows
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var picture: some View {
        if let figure = BodyFigure.key(lift.id) {
            let ratio = BodyFigure.aspect([figure])
            BodyFigureView(figure: figure)
                .frame(height: min(220, 300 / ratio))
                .frame(maxWidth: .infinity)
        } else if BoldBarbell.shows(lift, kg: story?.kg) {
            BoldBarbell(lift: lift, kg: story?.kg, previous: story?.isMore == true ? story?.kgBefore : nil)
                .frame(maxWidth: 300)
                .frame(height: 150)
                .frame(maxWidth: .infinity)
        } else {
            ArrivingImage(lift: lift, kg: story?.kg, previous: story?.isMore == true ? story?.kgBefore : nil, place: .alone)
                .frame(width: 180, height: 140)
                .frame(maxWidth: .infinity)
        }
    }
}

/// Zeilen reagieren sofort, ohne ihre Farbe zu wechseln.
struct BoldRowPress: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.55 : 1)
    }
}
