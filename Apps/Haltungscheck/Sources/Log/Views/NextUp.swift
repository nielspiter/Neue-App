import SwiftUI
import PhotoCore

/// Schrift für große Zahlen: dünn und groß (Outfit Light).
extension Theme {
    func number(_ style: Font.TextStyle) -> Font {
        Brand.number(style)
    }
}

/// Nächste fällige Routine: nach der zuletzt trainierten Routine kommt die nächste
/// im selben Ordner, sonst die erste Routine. Trainings ohne Routinen-Kennung zählen über den gleichen Titel.
struct NextUp {
    let routine: Routine
    /// Mittlere Dauer früherer Trainings dieser Routine in Minuten, sonst `nil` (keine Schätzung ohne Daten).
    let typicalMinutes: Int?

    /// „Heute dran, etwa 52 Minuten“ (Minuten nur, wenn es frühere Trainings gibt).
    var dueText: String { typicalMinutes.map { T("next.due.minutes", $0) } ?? T("next.due") }

    /// Kurz für die größte Schrift: „52 Minuten“.
    var dueShort: String { typicalMinutes.map { T("next.minutes", $0) } ?? T("next.due") }

    static func find(routines: [Routine], workouts: [Workout]) -> NextUp? {
        guard let first = routines.first else { return nil }
        let recent = workouts.sorted { $0.start > $1.start }

        func belongs(_ workout: Workout, to routine: Routine) -> Bool {
            if let id = workout.routineID { return id == routine.id }
            return workout.title == routine.name
        }

        var next = first
        if let last = recent.first(where: { workout in routines.contains { belongs(workout, to: $0) } }),
           let lastRoutine = routines.first(where: { belongs(last, to: $0) }) {
            let group = routines.filter { $0.folder == lastRoutine.folder }
            if let index = group.firstIndex(where: { $0.id == lastRoutine.id }) {
                next = group[(index + 1) % group.count]
            }
        }
        let done = recent.filter { belongs($0, to: next) }
        var minutes: Int?
        if !done.isEmpty {
            let sample = Array(done.prefix(5))
            let seconds: TimeInterval = sample.reduce(0.0) { $0 + $1.duration }
            let average = Int((seconds / Double(sample.count) / 60).rounded())
            if average > 0 { minutes = average }
        }
        return NextUp(routine: next, typicalMinutes: minutes)
    }

    /// Startet mit den Vorwerten aus dem Verlauf. Wo beim letzten Mal alle Sätze geschafft sind, liegt der Vorschlag
    /// („5 kg mehr“) schon auf der Stange; „Bei 65 kg bleiben“ nimmt ihn mit einem Tipp zurück.
    static func start(title: String, routineID: UUID?, items: [RoutineItem], session: WorkoutSession, workouts: [Workout],
                      custom: [CustomLift]) {
        guard session.current == nil else {
            session.isPresented = true
            return
        }
        let now = Date.now
        session.start(title: title, routineID: routineID, items: items) { liftID in
            LogMath.previousSets(liftID: liftID, before: now, in: workouts)
        }
        for entry in session.current?.entries ?? [] {
            let lift = LiftLibrary.lift(entry.liftID, custom: custom)
            let previous = LogMath.previousSets(liftID: entry.liftID, before: now, in: workouts)
            guard let advice = LogMath.advice(lift: lift, previous: previous, target: entry.targetReps),
                  let offer = AdviceOffer(advice, measure: lift.measure, previous: previous) else { continue }
            session.applyAdvice(kg: offer.kg, reps: offer.reps, to: entry.id)
        }
    }
}

/// Eine Übung der nächsten Routine, so wie sie auf der Startseite steht: was heute auf der Stange liegt und was davon neu ist.
struct PlannedLift: Identifiable, Equatable {
    let id: UUID
    let name: String
    let lift: Lift
    /// Gewicht vom letzten Mal, sonst aus der Routine.
    let lastKg: Double?
    /// Gewicht für heute; gleich wie `lastKg`, wenn nichts dazukommt.
    let todayKg: Double?
    /// Zahl und Einheit für heute: „70“ und „kg“, „12“ und „Wdh.“, „30“ und „s“.
    let number: String
    let unit: String
    /// „3 × 8“, beim Halten nur „3 Sätze“, denn die Sekunden stehen schon als Zahl da.
    let sets: String
    /// „+5“, wenn das letzte Mal alle Sätze geschafft sind, sonst `nil`.
    let plus: String?
    /// „5 kg mehr“, passend zu `plus`.
    let more: String?
    /// „Je Seite 2,5 kg mehr“, nur bei der Langhantel und wenn sich das Gewicht laden lässt.
    let side: String?

    /// Ganzer Wert in einer Zeile: „55 kg“.
    var value: String { number + "\u{00A0}" + unit }

    static func list(_ items: [RoutineItem], workouts: [Workout], custom: [CustomLift], now: Date = .now,
                     unit: WeightUnit = .current) -> [PlannedLift] {
        items.map { one($0, workouts: workouts, custom: custom, now: now, unit: unit) }
    }

    private static func one(_ item: RoutineItem, workouts: [Workout], custom: [CustomLift], now: Date, unit: WeightUnit) -> PlannedLift {
        let lift = LiftLibrary.lift(item.liftID, custom: custom)
        let previous = LogMath.previousSets(liftID: item.liftID, before: now, in: workouts)
        let best = LogMath.bestSet(previous)
        let bestKg = (best?.kg ?? 0) > 0 ? best?.kg : nil
        let last = bestKg ?? item.kg
        var today = last
        var reps = best?.reps ?? item.reps
        var plus: String?
        var more: String?
        if let advice = LogMath.advice(lift: lift, previous: previous, target: item.reps),
           let offer = AdviceOffer(advice, measure: lift.measure, previous: previous, unit: unit) {
            if let kg = offer.kg, let last {
                today = kg
                plus = LoadText.plus(from: last, to: kg, unit: unit)
                more = T("more.by", LoadText.difference(from: last, to: kg, unit: unit))
            } else if case let .moreReps(extra) = advice {
                reps = offer.reps ?? reps
                plus = "+\(extra)"
                more = T("more.by", T("set.text.reps", extra))
            } else if case let .moreTime(seconds) = advice {
                reps = offer.reps ?? reps
                plus = "+\(seconds)"
                more = T("more.by", T("set.text.time", seconds))
            }
        }
        let shown = amount(kg: today, reps: reps, lift: lift, unit: unit)
        return PlannedLift(id: item.id, name: lift.name, lift: lift, lastKg: last, todayKg: today,
                           number: shown.number, unit: shown.unit, sets: setsText(item, lift: lift), plus: plus, more: more,
                           side: SideLoad.moreText(kg: today, previous: last, equipment: lift.equipment, unit: unit))
    }

    private static func amount(kg: Double?, reps: Int, lift: Lift, unit: WeightUnit) -> (number: String, unit: String) {
        if let kg, kg > 0 { return (unit.number(kg), unit.symbol) }
        if lift.measure == .time {
            return reps < 120 ? ("\(reps)", T("unit.seconds")) : (LogMath.clock(TimeInterval(reps)), reps < 3_600 ? "min" : "h")
        }
        return ("\(reps)", T("set.col.reps"))
    }

    private static func setsText(_ item: RoutineItem, lift: Lift) -> String {
        if lift.measure == .time { return item.sets == 1 ? T("routine.sets.one") : T("routine.sets", item.sets) }
        return T("routine.sets.reps", item.sets, item.reps)
    }
}

/// Zeile der nächsten Routine: Name und daneben „3 × 8“, rechts orange was dazukommt und das Gewicht von heute. Passt beides nicht
/// nebeneinander, stehen die Sätze darunter.
struct PlannedRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let item: PlannedLift
    var height: CGFloat = 64

    var body: some View {
        row
        .frame(maxWidth: .infinity, minHeight: height, alignment: .leading)
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .accessibilityElement(children: .combine)
    }

    /// Name, Zuwachs und Gewicht stehen immer auf derselben Grundlinie, auch wenn die Sätze unter den Namen rutschen.
    @ViewBuilder
    private var row: some View {
        if typeSize.isAccessibilitySize {
            // Sehr große Schrift: Name und Sätze nebeneinander, wo es passt, das Gewicht darunter.
            VStack(alignment: .leading, spacing: 8) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        name(item.name).lineLimit(1)
                        sets.lineLimit(1)
                    }
                    twoLines
                }
                amount
            }
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    name(item.name).lineLimit(1)
                    sets.lineLimit(1)
                    Spacer(minLength: 0)
                    amount
                }
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    twoLines.frame(maxWidth: .infinity, alignment: .leading)
                    amount
                }
            }
        }
    }

    private var twoLines: some View {
        VStack(alignment: .leading, spacing: 1) {
            name(item.name.softHyphens).fixedSize(horizontal: false, vertical: true)
            sets
        }
    }

    private var amount: some View { LoadValue(value: item.value, plus: item.plus) }

    private func name(_ text: String) -> some View {
        Text(text)
            .font(Brand.font(.body, weight: .medium))
            .foregroundStyle(Brand.ink)
    }

    private var sets: some View {
        Text(item.sets)
            .font(Brand.font(.subheadline))
            .foregroundStyle(Brand.muted)
    }
}

/// Rechte Seite einer Zeile: „+2,5  55 kg“, die Differenz orange.
struct LoadValue: View {
    let value: String
    var plus: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            if let plus {
                Text(plus)
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(Brand.accent)
            }
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(parts.number).font(Brand.big(24)).foregroundStyle(Brand.ink)
                if !parts.unit.isEmpty { Text(parts.unit).font(Brand.font(.callout)).foregroundStyle(Brand.muted) }
            }
        }
        .lineLimit(1)
        .fixedSize()
    }

    /// „55 kg“ in Zahl und Einheit; ohne geschütztes Leerzeichen bleibt alles zusammen.
    private var parts: (number: String, unit: String) {
        guard let gap = value.lastIndex(of: "\u{00A0}") else { return (value, "") }
        return (String(value[..<gap]), String(value[value.index(after: gap)...]))
    }
}

/// Wochenziel: Trainings pro Woche aus dem Fragebogen, sonst eigener Wert (Standard 3).
enum WeeklyGoal {
    static let storageKey = "satzbuch.weeklyGoal"

    static func value(plan: TechniquePlan?, stored: Int) -> Int {
        min(max(plan?.sessionsPerWeek ?? stored, 1), 7)
    }

    /// Trainings in der laufenden Kalenderwoche.
    static func doneThisWeek(_ workouts: [Workout], now: Date = .now, calendar: Calendar = .current) -> Int {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: now) else { return 0 }
        return workouts.filter { week.contains($0.start) }.count
    }
}
