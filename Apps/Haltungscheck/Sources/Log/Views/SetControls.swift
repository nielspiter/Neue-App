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

/// Eingabe im Daumenbereich: Gewicht mit − und +, darunter fünf Wiederholungszahlen zum Antippen. Die Werte vom letzten
/// Mal stehen schon da, meist reicht ein Tipp auf „Satz erledigt“.
struct SetControls: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let set: LoggedSet
    /// Satz mit übernommenen Werten (`FocusSetValues.filled`).
    let ready: LoggedSet
    let lift: Lift
    let target: Int?
    /// Vorschlag „70 kg probieren“, solange er noch nicht übernommen ist.
    let offer: AdviceOffer?
    let onApply: (AdviceOffer) -> Void
    let onChange: (LoggedSet) -> Void

    /// Zusatzgewicht bei Übungen mit dem eigenen Körper erst auf Wunsch zeigen.
    @State private var showsWeight = false
    /// Mitte der Zahlenreihe; bleibt während des Satzes stehen.
    @State private var anchor: Int?
    @State private var typesAmount = false

    private var hasWeight: Bool {
        switch lift.measure {
        case .weightReps: return true
        case .time: return false
        case .reps: return showsWeight || (ready.kg ?? 0) > 0
        }
    }

    private var amountStep: Int { lift.measure == .time ? 5 : 1 }

    var body: some View {
        VStack(spacing: 10) {
            if hasWeight {
                weight
            } else if lift.measure == .reps {
                linkButton(T("focus.addweight")) {
                    withAnimation(.easeInOut(duration: 0.2)) { showsWeight = true }
                }
            }
            if let offer {
                linkButton(offer.title) {
                    Haptics.tick()
                    onApply(offer)
                }
            }
            if lift.countsMinutes || typesAmount {
                amountNumber
            } else {
                amountRow
            }
        }
        .onAppear {
            if anchor == nil { anchor = ready.reps }
        }
    }

    private var weight: some View {
        // Anzeige und Eingabe in der gewählten Einheit, gespeichert in kg.
        let unit = WeightUnit.current
        return BigNumber(title: unit.symbol, value: ready.kg.map(unit.value), step: unit.step(kgIncrement: lift.increment),
                         decimals: true, snap: unit == .lb, onCommit: { value in
            var changed = set
            changed.kg = unit.kilograms(from: value)
            onChange(changed)
        })
    }

    /// Minuten (Ausdauer) oder eine von Hand getippte Zahl.
    private var amountNumber: some View {
        BigNumber(title: lift.amountTitle, value: ready.reps.map { SetAmount.shown($0, inMinutes: lift.countsMinutes) },
                  step: lift.countsMinutes ? 1 : Double(amountStep), decimals: lift.countsMinutes,
                  startsEditing: typesAmount, onEndEditing: { typesAmount = false }, onCommit: { value in
            store(SetAmount.stored(value, inMinutes: lift.countsMinutes))
        })
    }

    @ViewBuilder
    private var amountRow: some View {
        let middle = anchor ?? ready.reps ?? target ?? AmountRow.fallback(measure: lift.measure)
        let numbers = AmountRow.shown(value: ready.reps, anchor: middle, step: amountStep)
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 6) {
                amountLabel
                HStack(spacing: 6) {
                    ForEach(numbers, id: \.self) { number in amountButton(number) }
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        } else {
            HStack(spacing: 8) {
                ForEach(numbers, id: \.self) { number in amountButton(number) }
                amountLabel
                    .minimumScaleFactor(0.7)
                    .frame(width: 40, alignment: .trailing)
            }
        }
    }

    private var amountLabel: some View {
        Text(lift.amountTitle)
            .font(Brand.font(.subheadline))
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .accessibilityHidden(true)
    }

    private func amountButton(_ number: Int) -> some View {
        let isOn = number == ready.reps
        return Button {
            Haptics.tick()
            // Noch einmal auf dieselbe Zahl öffnet die Tastatur für jede andere Zahl.
            if isOn, set.reps == number { typesAmount = true } else { store(number) }
        } label: {
            Text("\(number)")
                .font(Brand.big(27))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(isOn ? Brand.page : Brand.ink)
                .frame(maxWidth: .infinity, minHeight: 58)
                .background(isOn ? Brand.ink : Brand.surface2, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(number) " + lift.amountTitle)
        .accessibilityHint(isOn ? T("focus.type.hint") : "")
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    private func store(_ reps: Int) {
        var changed = set
        changed.reps = reps
        onChange(changed)
    }

    private func linkButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Brand.font(.body, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(Brand.accentText)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, -6)
    }
}

/// Der eine große Knopf im Training. Darunter klein, was eingetragen wird.
struct SetDoneButton: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let ready: LoggedSet
    let measure: Measure
    let onDone: (LoggedSet) -> Void

    private var canFinish: Bool { (ready.reps ?? 0) > 0 }

    var body: some View {
        Button {
            onDone(ready)
        } label: {
            // Gesperrt: graue Fläche mit dunkler Schrift, damit das Wort lesbar bleibt.
            VStack(spacing: 1) {
                Text(T("set.done"))
                    .font(Brand.heading(.title3))
                if canFinish, !typeSize.isAccessibilitySize {
                    Text(SetText.short(ready, measure: measure))
                        .font(Brand.font(.subheadline))
                        .monospacedDigit()
                }
            }
            .foregroundStyle(canFinish ? Brand.onAccent : Brand.ink.opacity(0.7))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 66)
            .background(canFinish ? Brand.accent : Brand.surface2, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .disabled(!canFinish)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

/// Große Zahl zwischen − und +. Wischen nach oben oder unten ändert sie, Tippen öffnet die Tastatur.
struct BigNumber: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    let value: Double?
    let step: Double
    let decimals: Bool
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
    @ScaledMetric(relativeTo: .largeTitle) private var numberHeight: CGFloat = 66

    private var display: String { value.map { NumberCell.format($0, decimals: decimals) } ?? "0" }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(spacing: 10) {
                    number.frame(height: numberHeight)
                    HStack(spacing: 12) {
                        minus.frame(maxWidth: .infinity)
                        plus.frame(maxWidth: .infinity)
                    }
                }
            } else {
                HStack(spacing: 12) {
                    minus.frame(width: 76)
                    number.frame(height: numberHeight)
                    plus.frame(width: 76)
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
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
                .font(Brand.big(52))
                .monospacedDigit()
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
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text(display)
                    .font(Brand.big(62))
                    .monospacedDigit()
                    .foregroundStyle(value == nil ? Color.secondary : Brand.ink)
                    .contentTransition(.numericText())
                Text(title)
                    .font(Brand.number(.title3))
                    .foregroundStyle(.secondary)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.45)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture { startEditing() }
            .highPriorityGesture(drag)
            .accessibilityElement()
            .accessibilityLabel(title)
            .accessibilityValue(display)
            .accessibilityAddTraits(.isButton)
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
        Button(action: action) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(Brand.ink)
                .frame(maxWidth: .infinity, minHeight: 64)
                .background(Brand.surface2, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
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

    init?(_ advice: LogMath.Advice, measure: Measure, previous: [LoggedSet], unit: WeightUnit = .current) {
        // Mehr geht vom schwächsten Arbeitssatz des letzten Mals aus, nicht vom besten.
        let least = previous.filter { $0.kind.isWorking && $0.kind != .drop && $0.done }.compactMap(\.reps).min() ?? 0
        switch advice {
        case let .increase(from, step, sets, reps):
            let next = unit.increased(from, kgIncrement: step)
            kg = next
            title = T("advice.try", unit.format(next))
            reason = T("advice.why.kg", sets, reps, unit.format(from))
        case let .moreReps(more):
            reps = least + more
            title = T("advice.try", T("set.text.reps", least + more))
            reason = T("advice.why.reps", least)
        case let .moreTime(seconds):
            reps = least + seconds
            title = T("advice.try", SetText.time(least + seconds))
            reason = T("advice.why.time", least)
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

/// Die eine Zeile über der Stange: warum heute mehr geht, warum nicht, oder einfach das letzte Mal.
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
