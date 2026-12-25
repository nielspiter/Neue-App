import SwiftUI
import PhotoCore

/// Schrift für große Zahlen: dünn und groß (Outfit Light).
extension Theme {
    func number(_ style: Font.TextStyle) -> Font {
        Brand.number(style)
    }
}

/// Nächste fällige Routine (Entwürfe Verlauf-3 und Leiste-3): nach der zuletzt trainierten Routine kommt die nächste
/// im selben Ordner, sonst die erste Routine. Trainings ohne Routinen-Kennung zählen über den gleichen Titel.
struct NextUp {
    let routine: Routine
    /// Platz in der Gruppe (1 = erste) und Größe der Gruppe (Routinen im selben Ordner).
    let position: Int
    let groupCount: Int
    let folder: String
    /// Wann diese Routine zuletzt trainiert wurde.
    let lastDone: Date?
    /// Mittlere Dauer früherer Trainings dieser Routine in Minuten, sonst `nil` (keine Schätzung ohne Daten).
    let typicalMinutes: Int?

    /// Zeile über dem Routinen-Namen: „Als Nächstes · 2 von 3 in Push/Pull“.
    var positionText: String {
        guard groupCount > 1 else { return T("next.title") }
        if folder.isEmpty { return T("next.position", position, groupCount) }
        return T("next.position.folder", position, groupCount, folder)
    }

    /// „5 Übungen · ca. 55 min · zuletzt vor 4 Tagen“ (nur was bekannt ist).
    var detailText: String {
        var parts = [T("starter.count", routine.items.count)]
        if let typicalMinutes { parts.append(T("next.minutes", typicalMinutes)) }
        if let lastDone { parts.append(T("next.last", lastDone.relativeNamed)) }
        return parts.joined(separator: " · ")
    }

    /// „4 Übungen · 52 min“ für den großen Einstieg (Minuten nur, wenn es frühere Trainings gibt).
    var shortDetail: String {
        var parts = [T("starter.count", routine.items.count)]
        if let typicalMinutes { parts.append(T("time.minutes", typicalMinutes)) }
        return parts.joined(separator: " · ")
    }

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
        let group = routines.filter { $0.folder == next.folder }
        let position = (group.firstIndex(where: { $0.id == next.id }) ?? 0) + 1
        let done = recent.filter { belongs($0, to: next) }
        var minutes: Int?
        if !done.isEmpty {
            let sample = Array(done.prefix(5))
            let seconds: TimeInterval = sample.reduce(0.0) { $0 + $1.duration }
            let average = Int((seconds / Double(sample.count) / 60).rounded())
            if average > 0 { minutes = average }
        }
        return NextUp(routine: next, position: position, groupCount: group.count, folder: next.folder,
                      lastDone: done.first?.start, typicalMinutes: minutes)
    }

    /// Startet die Routine mit den Vorwerten aus dem Verlauf.
    static func start(_ routine: Routine, session: WorkoutSession, workouts: [Workout]) {
        Haptics.tap()
        session.start(title: routine.name, routineID: routine.id, items: routine.items) { liftID in
            LogMath.previousSets(liftID: liftID, before: .now, in: workouts)
        }
    }
}

/// Eine Übung der nächsten Routine, so wie sie auf der Startseite steht: das letzte Mal und was heute dazukommt.
struct PlannedLift: Identifiable, Equatable {
    let id: UUID
    let name: String
    let equipment: Equipment
    /// Gewicht vom letzten Mal, sonst aus der Routine.
    let lastKg: Double?
    /// Gewicht für heute; gleich wie `lastKg`, wenn nichts dazukommt.
    let todayKg: Double?
    /// „65 kg“, „12 Wdh.“, „30 s“ oder „3 × 8“ vor dem ersten Mal.
    let value: String
    /// „+5“, wenn das letzte Mal alle Sätze geschafft sind, sonst `nil`.
    let plus: String?

    static func list(_ items: [RoutineItem], workouts: [Workout], custom: [CustomLift], now: Date = .now,
                     unit: WeightUnit = .current) -> [PlannedLift] {
        items.map { item in
            let lift = LiftLibrary.lift(item.liftID, custom: custom)
            let previous = LogMath.previousSets(liftID: item.liftID, before: now, in: workouts)
            let best = LogMath.bestSet(previous)
            let bestKg = (best?.kg ?? 0) > 0 ? best?.kg : nil
            let last = bestKg ?? item.kg
            var today = last
            var plus: String?
            if let advice = LogMath.advice(lift: lift, previous: previous, target: item.reps),
               let offer = AdviceOffer(advice, measure: lift.measure, previous: previous, unit: unit) {
                if let kg = offer.kg, let last {
                    today = kg
                    plus = LoadText.plus(from: last, to: kg, unit: unit)
                } else if case let .moreReps(more) = advice {
                    plus = "+\(more)"
                } else if case let .moreTime(seconds) = advice {
                    plus = "+\(seconds)"
                }
            }
            return PlannedLift(id: item.id, name: lift.name, equipment: lift.equipment, lastKg: last, todayKg: today,
                               value: text(item, lift: lift, kg: last, best: best, unit: unit), plus: plus)
        }
    }

    private static func text(_ item: RoutineItem, lift: Lift, kg: Double?, best: LoggedSet?, unit: WeightUnit) -> String {
        if let kg, kg > 0 { return unit.format(kg) }
        if lift.measure == .time { return SetText.time(best?.reps ?? item.reps) }
        if let reps = best?.reps, reps > 0 { return T("set.text.reps", reps) }
        return T("routine.sets.reps", item.sets, item.reps)
    }
}

/// Zeile der nächsten Routine: Stange, Name, Gewicht vom letzten Mal, orange was heute dazukommt.
struct PlannedRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let item: PlannedLift

    var body: some View {
        HStack(spacing: 14) {
            LiftBar(kg: item.todayKg, previous: item.lastKg, equipment: item.equipment)
                .frame(width: 82, height: 38)
            AdaptiveStack(spacing: 8, vertical: .firstTextBaseline) {
                Text(item.name)
                    .font(Brand.font(.body, weight: .medium))
                    .foregroundStyle(Brand.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(item.value)
                        .font(Brand.number(.headline))
                        .foregroundStyle(Brand.ink)
                    Text(item.plus ?? "")
                        .font(Brand.font(.body, weight: .medium))
                        .foregroundStyle(Brand.accentText)
                        .frame(minWidth: typeSize.isAccessibilitySize ? 0 : 38, alignment: .trailing)
                }
                .monospacedDigit()
                .lineLimit(1)
                .fixedSize()
            }
        }
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityElement(children: .combine)
    }
}

/// Wochenziel (Entwurf Ich-3): Trainings pro Woche aus dem Fragebogen, sonst eigener Wert (Standard 3).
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

/// Der eine gefüllte Hauptknopf im Akzent („Starten“, „Fortsetzen“).
struct AccentButtonStyle: ButtonStyle {
    @Environment(\.theme) private var theme
    @Environment(\.isEnabled) private var isEnabled
    var fullWidth = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Brand.heading(.headline))
            // Gesperrt: graue Fläche mit dunkler Schrift statt blassem Akzent.
            .foregroundStyle(isEnabled ? theme.onAccent : Brand.ink.opacity(0.7))
            .lineLimit(2)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.8)
            .padding(.vertical, 6)
            .padding(.horizontal, 20)
            .frame(maxWidth: fullWidth ? .infinity : nil, minHeight: fullWidth ? 56 : 44)
            .background(isEnabled ? theme.accent : Brand.surface2, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}
