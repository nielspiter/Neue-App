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

    /// Wie viele Schritte ein Wisch bedeutet: nach oben mehr, je 26 pt ein Schritt.
    static func steps(forDrag height: CGFloat) -> Int {
        Int((-height / 26).rounded(.towardZero))
    }
}

/// Die fünf Zahlen zum Antippen für Wiederholungen oder Sekunden. Sie bleiben während eines Satzes stehen, damit der
/// Daumen dieselbe Stelle trifft; nur eine getippte Zahl außerhalb rückt die Reihe nach.
enum AmountRow {
    static func values(around base: Int, step: Int) -> [Int] {
        let step = max(step, 1)
        let first = max(base - 2 * step, step)
        return (0..<5).map { first + $0 * step }
    }

    static func shown(value: Int?, anchor: Int, step: Int) -> [Int] {
        let row = values(around: anchor, step: step)
        guard let value, value > 0, !row.contains(value) else { return row }
        return values(around: value, step: step)
    }

    /// Mitte der Reihe, solange noch nichts eingetragen ist.
    static func fallback(measure: Measure) -> Int { measure == .time ? 30 : 10 }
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

/// Das Bild zum Satz: rechts die Scheiben von heute, links in Zahlen, was auf jede Seite kommt.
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
                ZStack(alignment: .leading) {
                    image
                    numbers(side)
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

    private func numbers(_ side: SideLoad) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            small(T("plates.perside"))
            Self.chain(side)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.top, 3)
            if side.plus > 0.01 {
                small(T("more.by", WeightUnit.current.label(LogMath.kg(side.plus)))).padding(.top, 2)
            }
            small(T("plates.bar.kg", WeightUnit.current.label(LogMath.kg(side.bar)))).padding(.top, 14)
        }
        // Neben dem Bild ist nur die linke Hälfte frei.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .frame(maxWidth: 190, alignment: .leading)
        .padding(.leading, 20)
    }

    private func small(_ text: String) -> some View {
        Text(text).font(Brand.font(.subheadline)).foregroundStyle(Brand.muted)
    }

    /// So viele Scheiben je Seite stehen einzeln da, darüber nur ihre Summe.
    static let mostNamed = 3

    /// „20 + 5 kg“, neue Scheiben orange; ab vier Scheiben „42,5 kg“.
    static func chain(_ side: SideLoad) -> Text {
        let unit = Text("\u{00A0}" + WeightUnit.current.symbol).font(Brand.font(.callout)).foregroundStyle(Brand.muted)
        guard side.plates.count <= mostNamed else { return number(LogMath.kg(side.side), isNew: false) + unit }
        var line = Text(verbatim: "")
        for (index, plate) in side.plates.enumerated() {
            if index > 0 { line = line + number(" + ", isNew: false) }
            line = line + number(LogMath.kg(plate.weight), isNew: plate.fresh > 0)
        }
        return line + unit
    }

    private static func number(_ value: String, isNew: Bool) -> Text {
        Text(verbatim: value).font(Brand.big(26)).foregroundStyle(isNew ? Brand.accent : Brand.ink)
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
    var startsEditing = false
    var onEndEditing: () -> Void = {}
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
                  startsEditing: startsEditing, onEndEditing: onEndEditing, onCommit: { value in
            var changed = set
            changed.reps = SetAmount.stored(value, inMinutes: lift.countsMinutes)
            onChange(changed)
        })
    }
}

/// Fünf Wiederholungszahlen zum Antippen; „Andere Zahl“ öffnet die Tastatur für alles dazwischen und darüber hinaus.
struct RepsPicker: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let set: LoggedSet
    let ready: LoggedSet
    let lift: Lift
    let target: Int?
    let onChange: (LoggedSet) -> Void

    /// Mitte der Zahlenreihe; bleibt während des Satzes stehen.
    @State private var anchor: Int?
    @State private var types = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if typeSize.isAccessibilitySize {
                // Das Wort steht unter der Zahl (`BigNumber`), nicht zweimal.
                AmountNumber(set: set, ready: ready, lift: lift, size: 56, cap: 96, onChange: onChange)
            } else {
                HStack(spacing: 8) {
                    Text(T("set.reps"))
                        .font(Brand.font(.body, weight: .medium))
                        .foregroundStyle(Brand.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 0)
                    Button(types ? T("common.done") : T("set.reps.other")) { types.toggle() }
                        .buttonStyle(SoftButtonStyle())
                        .fixedSize()
                }
                if types {
                    AmountNumber(set: set, ready: ready, lift: lift, size: 48, startsEditing: true,
                                 onEndEditing: { types = false }, onChange: onChange)
                        .frame(minHeight: 54)
                } else {
                    row
                }
            }
        }
        .onAppear {
            if anchor == nil { anchor = ready.reps }
        }
    }

    private var row: some View {
        let middle = anchor ?? ready.reps ?? target ?? AmountRow.fallback(measure: lift.measure)
        let numbers = AmountRow.shown(value: ready.reps, anchor: middle, step: 1)
        return HStack(spacing: 8) {
            ForEach(numbers, id: \.self) { number in capsule(number) }
        }
    }

    private func capsule(_ number: Int) -> some View {
        let isOn = number == ready.reps
        return Button {
            Haptics.tick()
            var changed = set
            changed.reps = number
            onChange(changed)
        } label: {
            Text("\(number)")
                .font(isOn ? Brand.font(.title2, weight: .medium) : Brand.big(24))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(isOn ? Brand.onInk : Brand.ink)
                .frame(maxWidth: .infinity, minHeight: 54)
                // Dunkel gefüllt wie die Trainingstage im Verlauf.
                .background(isOn ? Brand.ink : Brand.surface2, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(number) " + lift.amountTitle)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

extension View {
    /// Auswahl überall gleich: graue Kapsel, gewählt weiß mit dunklem Rand.
    func choiceSurface(_ isOn: Bool, radius: CGFloat = 36) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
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
    /// Gleich mit offener Tastatur erscheinen.
    var startsEditing = false
    var onEndEditing: () -> Void = {}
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
        .onAppear { if startsEditing { startEditing() } }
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
                    if !now {
                        isEditing = false
                        onEndEditing()
                    }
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
                let base = dragBase ?? value ?? 0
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
        onCommit(StepMath.advance(value ?? 0, steps: steps, step: step, snap: snap))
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

/// Vorschlag als fertige Zahl zum Antippen. `nil` bei „halten“.
struct AdviceOffer: Equatable {
    var kg: Double?
    var reps: Int?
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
            title = T("advice.try", unit.format(next))
            reason = T("advice.why.kg", sets, reps, unit.format(from))
            stayTitle = T("advice.stay", unit.format(from))
            stayKg = from
            stayReps = nil
        case let .moreReps(more):
            reps = least + more
            title = T("advice.try", T("set.text.reps", least + more))
            reason = T("advice.why.reps", least)
            stayTitle = T("advice.stay", T("set.text.reps", least))
            stayKg = nil
            stayReps = least
        case let .moreTime(seconds):
            reps = least + seconds
            title = T("advice.try", SetText.time(least + seconds))
            reason = T("advice.why.time", least)
            stayTitle = T("advice.stay", SetText.time(least))
            stayKg = nil
            stayReps = least
        case .hold:
            return nil
        }
    }

    func isApplied(to set: LoggedSet) -> Bool {
        if let kg { return (set.kg ?? 0) >= kg - 0.01 }
        if let reps { return (set.reps ?? 0) >= reps }
        return true
    }
}

/// Die Zeile unter dem Namen der Übung: warum heute mehr geht, warum nicht, oder einfach das letzte Mal.
enum AdviceText {
    static func line(advice: LogMath.Advice?, offer: AdviceOffer?, measure: Measure, last: LoggedSet?, easy: Bool) -> String {
        if let offer { return easy ? offer.reason + " " + T("advice.rpe.easy") : offer.reason }
        if case let .hold(setNumber, got, target)? = advice {
            return measure == .time ? T("advice.hold.time", setNumber, got, target) : T("advice.hold.reps", setNumber, got, target)
        }
        guard let last else { return T("focus.first") }
        return T("focus.last") + " " + SetText.short(last, measure: measure)
    }
}
