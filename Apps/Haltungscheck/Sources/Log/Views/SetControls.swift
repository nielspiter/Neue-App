import SwiftUI
import PhotoCore

/// Schrittweises Ändern einer Zahl (Knöpfe und Wischen), mit Rasten in lb.
enum StepMath {
    /// `steps` Schritte weiter, nie unter 0. `snap`: auf das Raster springen (132,3 lb → 135 bzw. 130).
    static func advance(_ base: Double, steps: Int, step: Double, snap: Bool) -> Double {
        guard steps != 0, step > 0 else { return base }
        guard snap else { return max(0, base + Double(steps) * step) }
        let start = steps > 0 ? (base / step).rounded(.down) : (base / step).rounded(.up)
        return max(0, (start + Double(steps)) * step)
    }

    /// Wie `advance`; steht noch nichts da, setzt der erste Tipp den Startwert, statt bei 0 zu beginnen.
    static func next(_ value: Double?, start: Double?, steps: Int, step: Double, snap: Bool) -> Double {
        guard let value else { return start ?? advance(0, steps: steps, step: step, snap: snap) }
        return advance(value, steps: steps, step: step, snap: snap)
    }

    /// Wie viele Schritte ein Wisch bedeutet: nach oben mehr, je 26 pt ein Schritt.
    static func steps(forDrag height: CGFloat) -> Int {
        Int((-height / 26).rounded(.towardZero))
    }
}

/// Womit die Zahl beginnt, wenn es weder ein letztes Mal noch ein Ziel gibt: Der erste Tipp auf + oder − setzt sie.
enum AmountStart {
    /// In der gespeicherten Größe: Wiederholungen oder Sekunden.
    static func stored(_ lift: Lift) -> Int { lift.countsMinutes ? 600 : lift.measure == .time ? 30 : 10 }
}

/// Dauer bei Ausdauer-Übungen: Anzeige und Eingabe in Minuten, gespeichert in Sekunden. Sonst unverändert.
enum SetAmount {
    static func shown(_ stored: Int, inMinutes: Bool) -> Double {
        inMinutes ? (Double(stored) / 60 * 100).rounded() / 100 : Double(stored)
    }

    static func stored(_ typed: Double, inMinutes: Bool) -> Int {
        inMinutes ? Int((typed * 60).rounded()) : Int(typed)
    }
}

/// Werte des aktuellen Satzes: eingetragen, sonst vom letzten Mal, sonst das Ziel der Routine.
enum FocusSetValues {
    static func filled(_ set: LoggedSet, previous: LoggedSet?, lift: Lift, target: Int?) -> LoggedSet {
        var result = set
        if result.kg == nil, lift.measure != .time { result.kg = previous?.kg }
        if result.reps == nil { result.reps = previous?.reps ?? target }
        return result
    }
}

/// Die Hauptsache des Satzes: große Zahl zwischen − und +. Bei Übungen ohne Gewicht Wiederholungen oder Sekunden.
/// Das Bild dazu steht in `SetLoad`.
struct SetHero: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let set: LoggedSet
    /// Satz mit übernommenen Werten (`FocusSetValues.filled`).
    let ready: LoggedSet
    let lift: Lift
    let showsWeight: Bool
    let onChange: (LoggedSet) -> Void

    var body: some View {
        Group {
            if showsWeight { weight } else { AmountNumber(set: set, ready: ready, lift: lift, size: 108, onChange: onChange) }
        }
        // Über und unter den Ziffern lässt die Schrift viel Luft; die braucht hier niemand.
        .padding(.vertical, typeSize.isAccessibilitySize ? 0 : -12)
        .padding(.horizontal, 20)
    }

    private var weight: some View {
        // Anzeige und Eingabe in der gewählten Einheit, gespeichert in kg.
        let unit = WeightUnit.current
        return BigNumber(title: T("set.weight"), unit: unit.symbol, value: ready.kg.map(unit.value), step: unit.step(kgIncrement: lift.increment),
                         decimals: true, size: 108, cap: typeSize.isAccessibilitySize ? 96 : 128, snap: unit == .lb, onCommit: { value in
            var changed = set
            changed.kg = unit.kilograms(from: value)
            onChange(changed)
        })
    }
}

/// Das Bild zum Satz: rechts die Scheiben von heute, direkt links daneben in Zahlen, was auf jede Seite kommt.
/// Tippen öffnet den Scheibenrechner.
struct SetLoad: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let ready: LoggedSet
    let lift: Lift
    let previousKg: Double?
    let onPlates: () -> Void

    var body: some View {
        let side = SideLoad.of(kg: ready.kg, previous: previousKg, equipment: lift.equipment)
        let image = ArrivingImage(lift: lift, kg: ready.kg, previous: previousKg, place: .set)
        if let side {
            Button(action: onPlates) {
                image.overlay {
                    GeometryReader { geo in numbers(side, size: geo.size) }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken(side))
            .accessibilityHint(T("plates.title"))
            .accessibilityAddTraits(.isButton)
        } else {
            image
        }
    }

    /// Nur was auf jede Seite kommt. Die Stange und jede Scheibe einzeln stehen im Scheibenrechner, ein Tipp öffnet ihn.
    /// Die Zahlen enden kurz vor der Scheibe; viele Scheiben brechen eher um, als klein zu werden.
    private func numbers(_ side: SideLoad, size: CGSize) -> some View {
        let edge = LiftDrawing(lift: lift, kg: ready.kg, previous: previousKg).end(place: .set).leftEdge(in: size)
        let room: CGFloat = max(edge - 10 - 20, 90)
        return VStack(alignment: .trailing, spacing: 2) {
            Text(T("plates.perside"))
                .font(Brand.font(.body))
                .foregroundStyle(Brand.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            ViewThatFits(in: .horizontal) {
                Self.chain(side, size: 30).lineLimit(1)
                Self.chain(side, size: 25).lineLimit(1)
                Self.chain(side, size: 25).lineLimit(2).minimumScaleFactor(0.7)
            }
            .multilineTextAlignment(.trailing)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .frame(width: room, height: size.height, alignment: .trailing)
        .padding(.leading, 20)
    }

    /// So viele Scheiben je Seite stehen einzeln da, darüber nur ihre Summen.
    static let mostNamed = 3

    /// Teile der Rechnung: „20 + 2,5“ und neu „2,5“; ab vier Scheiben „32,5“ und neu „2,5“.
    static func parts(_ side: SideLoad) -> [(weight: Double, isNew: Bool)] {
        guard side.plates.count > mostNamed else { return side.plates.map { (weight: $0.weight, isNew: $0.fresh > 0) } }
        let added = side.plates.filter { $0.fresh > 0 }.reduce(0.0) { $0 + $1.weight }
        let kept = side.side - added
        return [(weight: kept, isNew: false), (weight: added, isNew: true)].filter { $0.weight > 0.001 }
    }

    /// „20 + 2,5 + 2,5 kg“, orange ist, was dazukommt.
    static func chain(_ side: SideLoad, size: CGFloat = 26) -> Text {
        var line = Text(verbatim: "")
        for (index, part) in parts(side).enumerated() {
            if index > 0 { line = line + number(" + ", isNew: false, size: size) }
            line = line + number(LogMath.kg(part.weight), isNew: part.isNew, size: size)
        }
        let unit = Text("\u{00A0}" + WeightUnit.current.symbol).font(Brand.font(.body)).foregroundStyle(Brand.muted)
        return line + unit
    }

    private static func number(_ value: String, isNew: Bool, size: CGFloat) -> Text {
        Text(verbatim: value).font(Brand.big(size)).foregroundStyle(isNew ? Brand.accent : Brand.ink)
    }

    private func spoken(_ side: SideLoad) -> String {
        let unit = WeightUnit.current
        let plates = side.plates.map { unit.label(LogMath.kg($0.weight)) }.joined(separator: ", ")
        let more = SideLoad.moreText(kg: ready.kg, previous: previousKg, equipment: lift.equipment)
        return [T("plates.a11y", plates), more, T("plates.bar.kg", unit.label(LogMath.kg(side.bar)))].compactMap { $0 }.joined(separator: ", ")
    }
}

/// Wiederholungen, Sekunden oder Minuten als große Zahl mit − und +.
struct AmountNumber: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let set: LoggedSet
    let ready: LoggedSet
    let lift: Lift
    var size: CGFloat = 56
    var cap: CGFloat = 128
    let onChange: (LoggedSet) -> Void

    /// Ausgeschrieben: „Wiederholungen“ steht bei großer Schrift unter der Zahl.
    private var fullUnit: String {
        if lift.countsMinutes { return T("set.col.min") }
        if lift.measure == .time { return T("unit.seconds") }
        return typeSize.isAccessibilitySize ? T("set.reps") : T("set.col.reps")
    }

    private var step: Double { lift.countsMinutes ? 1 : lift.measure == .time ? 5 : 1 }

    var body: some View {
        BigNumber(title: lift.amountTitle, unit: fullUnit,
                  value: ready.reps.map { SetAmount.shown($0, inMinutes: lift.countsMinutes) },
                  step: step, decimals: lift.countsMinutes, size: size, cap: cap,
                  start: SetAmount.shown(AmountStart.stored(lift), inMinutes: lift.countsMinutes), onCommit: { value in
            var changed = set
            changed.reps = SetAmount.stored(value, inMinutes: lift.countsMinutes)
            onChange(changed)
        })
    }
}

extension View {
    /// Auswahl überall gleich: graue Kapsel, gewählt weiß mit dunklem Rand.
    func choiceSurface(_ isOn: Bool, radius: CGFloat = 36) -> some View {
        // Kreisbogen statt „continuous“: Bei fast halber Höhe als Radius bekäme der Rand sonst kleine Stufen.
        let shape = RoundedRectangle(cornerRadius: radius, style: .circular)
        return self
            .background(isOn ? Brand.page : Brand.surface2, in: shape)
            .overlay { if isOn { shape.strokeBorder(Brand.ink, lineWidth: 2.5) } }
    }
}

/// Große Zahl zwischen − und +. Wischen nach oben oder unten ändert sie, Tippen öffnet die Tastatur.
struct BigNumber: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Wofür die Zahl steht (VoiceOver).
    let title: String
    let unit: String
    let value: Double?
    let step: Double
    let decimals: Bool
    let size: CGFloat
    var cap: CGFloat = 128
    var snap = false
    /// Setzt der erste Tipp, solange noch kein Wert dasteht.
    var start: Double?
    let onCommit: (Double) -> Void

    @State private var isEditing = false
    @State private var text = ""
    /// Wert und Schrittzahl zu Beginn des Wischens.
    @State private var dragBase: Double?
    @State private var dragSteps = 0
    @FocusState private var fieldFocused: Bool

    /// „kg“ und „lb“ stehen immer neben der Zahl; nur lange Wörter rücken bei größter Schrift darunter.
    static func unitBelow(_ unit: String, largeType: Bool) -> Bool { largeType && unit.count > 2 }

    private var isUnitBelow: Bool { Self.unitBelow(unit, largeType: typeSize.isAccessibilitySize) }

    private var display: String { value.map { NumberCell.format($0, decimals: decimals) } ?? "0" }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(spacing: 4) {
                    HStack(spacing: 8) {
                        minus
                        number
                        plus
                    }
                    if isUnitBelow {
                        Text(unit)
                            .font(Brand.font(.body))
                            .foregroundStyle(Brand.muted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                            // Ziffern haben keine Unterlänge; ohne den Ausgleich stünde das Wort weit unter der Zahl.
                            .padding(.top, -20)
                            .accessibilityHidden(true)
                    }
                }
                .frame(maxWidth: .infinity)
            } else {
                HStack(spacing: 8) {
                    minus
                    number
                    plus
                }
            }
        }
    }

    private var minus: some View { stepButton("minus", label: T("focus.minus", title)) { change(-1) } }
    private var plus: some View { stepButton("plus", label: T("focus.plus", title)) { change(1) } }

    @ViewBuilder
    private var number: some View {
        if isEditing {
            TextField(display, text: $text)
                .keyboardType(decimals ? .decimalPad : .numberPad)
                .multilineTextAlignment(.center)
                .font(Brand.bigFixed(size))
                .foregroundStyle(Brand.ink)
                .minimumScaleFactor(0.45)
                .frame(maxWidth: .infinity)
                .focused($fieldFocused)
                .onAppear { DispatchQueue.main.async { fieldFocused = true } }
                .onChange(of: text) { _, new in
                    if let parsed = NumberCell.parse(new) { onCommit(parsed) }
                }
                .onChange(of: fieldFocused) { _, now in
                    if !now { isEditing = false }
                }
                .accessibilityLabel(title)
        } else {
            NumberUnit(value: display, unit: isUnitBelow ? "" : unit, size: size, cap: cap, color: value == nil ? Brand.muted : Brand.ink)
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
                .onTapGesture { startEditing() }
                .highPriorityGesture(drag)
                .accessibilityElement()
                .accessibilityLabel(title)
                .accessibilityValue(display + " " + unit)
                .accessibilityAddTraits(.isButton)
                .accessibilityHint(T("focus.type.hint"))
                .accessibilityAction { startEditing() }
                .accessibilityAdjustableAction { direction in
                    switch direction {
                    case .increment: change(1)
                    case .decrement: change(-1)
                    @unknown default: break
                    }
                }
        }
    }

    private var drag: some Gesture {
        DragGesture(minimumDistance: 10)
            .onChanged { gesture in
                let base = dragBase ?? value ?? start ?? 0
                dragBase = base
                let steps = StepMath.steps(forDrag: gesture.translation.height)
                guard steps != dragSteps else { return }
                dragSteps = steps
                onCommit(StepMath.advance(base, steps: steps, step: step, snap: snap))
                Haptics.tick()
            }
            .onEnded { _ in
                dragBase = nil
                dragSteps = 0
            }
    }

    private func startEditing() {
        text = ""
        isEditing = true
    }

    private func change(_ steps: Int) {
        onCommit(StepMath.next(value, start: start, steps: steps, step: step, snap: snap))
        Haptics.tick()
    }

    private func stepButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        let side: CGFloat = typeSize.isAccessibilitySize ? 72 : 56
        return Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: typeSize.isAccessibilitySize ? 28 : 19, weight: .regular))
                .foregroundStyle(Brand.ink)
                .frame(width: side, height: side)
                .background(Brand.surface2, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Vorschlag als fertige Zahl zum Antippen; er gilt erst nach dem Tipp. `nil` bei „halten“.
struct AdviceOffer: Equatable {
    var kg: Double?
    var reps: Int?
    /// „70 kg“, „13 Wdh.“, „35 s“.
    let amount: String
    let title: String
    let reason: String
    /// Zurück auf das letzte Mal: „Bei 65 kg bleiben“.
    let stayTitle: String
    let stayKg: Double?
    let stayReps: Int?

    init?(_ advice: LogMath.Advice, measure: Measure, previous: [LoggedSet], unit: WeightUnit = .current) {
        // Mehr geht vom schwächsten Arbeitssatz des letzten Mals aus, nicht vom besten.
        let least = previous.filter { $0.kind.isWorking && $0.kind != .drop && $0.done }.compactMap(\.reps).min() ?? 0
        switch advice {
        case let .increase(from, step, sets, reps):
            let next = unit.increased(from, kgIncrement: step)
            kg = next
            amount = unit.format(next)
            reason = T("advice.why.kg", sets, reps, unit.format(from))
            stayTitle = T("advice.stay", unit.format(from))
            stayKg = from
            stayReps = nil
        case let .moreReps(more):
            reps = least + more
            amount = T("set.text.reps", least + more)
            reason = T("advice.why.reps", least)
            stayTitle = T("advice.stay", T("set.text.reps", least))
            stayKg = nil
            stayReps = least
        case let .moreTime(seconds):
            reps = least + seconds
            amount = SetText.time(least + seconds)
            reason = T("advice.why.time", least)
            stayTitle = T("advice.stay", SetText.time(least))
            stayKg = nil
            stayReps = least
        case .hold:
            return nil
        }
        title = T("advice.try", amount)
    }

    func isApplied(to set: LoggedSet) -> Bool {
        if let kg { return (set.kg ?? 0) >= kg - 0.01 }
        if let reps { return (set.reps ?? 0) >= reps }
        return true
    }
}

/// Was heute für eine Übung vorgeschlagen wird. Startseite und Training rechnen beide hiermit und zeigen darum dasselbe:
/// das Gewicht vom letzten Mal und, wenn nichts dagegen spricht, ein Angebot zum Steigern.
struct TodayAdvice {
    let previous: [LoggedSet]
    let advice: LogMath.Advice?
    let offer: AdviceOffer?
    /// Grund, warum es kein Angebot gibt; nur gesetzt, wenn er dastehen soll.
    let brake: LogMath.Brake?

    /// `pain`: Schmerzen bei Bewegung im Fragebogen angegeben.
    init(lift: Lift, target: Int?, workouts: [Workout], pain: Bool, now: Date, calendar: Calendar = TextLanguage.calendar, unit: WeightUnit = .current) {
        let last = LogMath.lastTime(liftID: lift.id, before: now, in: workouts)
        let sets = last?.sets ?? []
        let found = LogMath.advice(lift: lift, previous: sets, target: target)
        let possible = found.flatMap { AdviceOffer($0, measure: lift.measure, previous: sets, unit: unit) }
        let reason = last.flatMap {
            LogMath.brake(last: $0.workout.start, sets: sets, feeling: $0.workout.feeling, pain: pain, now: now, calendar: calendar)
        }
        previous = sets
        offer = reason == nil ? possible : nil
        // Ohne Angebot bleibt nur „noch nicht steigern“ mit seinem Grund stehen.
        advice = reason != nil && possible != nil ? nil : found
        // Die lange Pause steht immer da, die anderen Gründe nur, wenn sonst mehr vorgeschlagen worden wäre.
        brake = reason == .pause || possible != nil ? reason : nil
    }
}

/// Die Zeile unter dem Namen der Übung: warum heute mehr geht, warum nicht, oder einfach das letzte Mal.
enum AdviceText {
    static func line(advice: LogMath.Advice?, offer: AdviceOffer?, measure: Measure, last: LoggedSet?, easy: Bool,
                     brake: LogMath.Brake? = nil) -> String {
        if let brake { return self.brake(brake) }
        if let offer { return easy ? offer.reason + " " + T("advice.rpe.easy") : offer.reason }
        if case let .hold(setNumber, got, target)? = advice {
            return measure == .time ? T("advice.hold.time", setNumber, got, target) : T("advice.hold.reps", setNumber, got, target)
        }
        guard let last else { return T("focus.first") }
        return T("focus.last") + " " + SetText.short(last, measure: measure)
    }

    /// „Länger nicht trainiert, fang leichter an.“
    static func brake(_ brake: LogMath.Brake) -> String {
        switch brake {
        case .pause: return T("advice.brake.pause")
        case .effort: return T("advice.brake.effort")
        case .pain: return T("advice.brake.pain")
        }
    }
}
