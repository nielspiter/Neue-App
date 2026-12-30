import Foundation
import PhotoCore

/// Rechnungen über das Tagebuch. Nur was eingetragen ist, keine Schätzung über den Körper.
enum LogMath {
    /// Geschätztes Maximum für eine Wiederholung (Epley). Nur als Vergleichswert mit sich selbst, ab 1 bis 12 Wdh.
    static func oneRepMax(kg: Double, reps: Int) -> Double {
        guard kg > 0, reps > 0 else { return 0 }
        if reps == 1 { return kg }
        return kg * (1 + Double(min(reps, 12)) / 30)
    }

    /// Alle erledigten Sätze einer Übung in einem Training. Steht die Übung zweimal im Training, zählen beide Einträge zusammen.
    static func doneSets(of liftID: String, in workout: Workout) -> [LoggedSet] {
        doneSets(of: liftID, in: workout.entries)
    }

    /// Wie oben für schon gelesene Einträge (`Workout.entries` liest bei jedem Zugriff neu).
    static func doneSets(of liftID: String, in entries: [LoggedExercise]) -> [LoggedSet] {
        entries.filter { $0.liftID == liftID }.flatMap(\.doneSets)
    }

    /// Letzte Sätze einer Übung vor `date` (für die Vorwert-Spalte).
    static func previousSets(liftID: String, before date: Date, in workouts: [Workout]) -> [LoggedSet] {
        lastTime(liftID: liftID, before: date, in: workouts)?.sets ?? []
    }

    /// Das letzte Training vor `date`, in dem die Übung einen erledigten Satz hat, samt diesen Sätzen.
    static func lastTime(liftID: String, before date: Date, in workouts: [Workout]) -> (workout: Workout, sets: [LoggedSet])? {
        let earlier = workouts.filter { $0.start < date }.sorted { $0.start > $1.start }
        for workout in earlier {
            let sets = doneSets(of: liftID, in: workout)
            if !sets.isEmpty { return (workout, sets) }
        }
        return nil
    }

    /// Vorwert für den Satz an Stelle `index` in `sets`, nach Satz-Art zugeordnet: der n-te Aufwärmsatz bekommt den
    /// n-ten Aufwärmsatz vom letzten Mal, der n-te Arbeitssatz den n-ten Arbeitssatz (Aufwärmsätze zählen dort nicht mit).
    /// Gleich für Vorwert-Spalte, Zeile „Letztes Mal“ und Startwerte (Soll P4). `fallbackToLast`: gibt es vom letzten Mal
    /// weniger Sätze dieser Art, gilt der letzte davon.
    static func previousSet(at index: Int, in sets: [LoggedSet], previous: [LoggedSet], fallbackToLast: Bool = false) -> LoggedSet? {
        guard index >= 0, index < sets.count else { return nil }
        let isWarmup = sets[index].kind == .warmup
        let ordinal = sets.prefix(index).filter { ($0.kind == .warmup) == isWarmup }.count
        let sameKind = previous.filter { ($0.kind == .warmup) == isWarmup }
        if ordinal < sameKind.count { return sameKind[ordinal] }
        return fallbackToLast ? sameKind.last : nil
    }

    /// Bestwerte einer Übung.
    struct Records: Equatable {
        var heaviest: Double = 0
        var heaviestDate: Date?
        var bestOneRepMax: Double = 0
        var bestOneRepMaxDate: Date?
        var mostReps: Int = 0
        var mostRepsDate: Date?
        var bestSetVolume: Double = 0

        var isEmpty: Bool { heaviest == 0 && mostReps == 0 }
    }

    static func records(liftID: String, in workouts: [Workout], before date: Date? = nil) -> Records {
        var r = Records()
        for workout in workouts where date == nil || workout.start < date! {
            for entry in workout.entries where entry.liftID == liftID {
                for set in entry.doneSets where set.kind.isWorking {
                    let kg = set.kg ?? 0
                    let reps = set.reps ?? 0
                    if kg > r.heaviest { r.heaviest = kg; r.heaviestDate = workout.start }
                    let orm = oneRepMax(kg: kg, reps: reps)
                    if orm > r.bestOneRepMax { r.bestOneRepMax = orm; r.bestOneRepMaxDate = workout.start }
                    if reps > r.mostReps { r.mostReps = reps; r.mostRepsDate = workout.start }
                    r.bestSetVolume = max(r.bestSetVolume, kg * Double(reps))
                }
            }
        }
        return r
    }

    /// Bestwerte einer Reihe von Arbeitssätzen, Grundlage jedes Rekord-Vergleichs.
    struct Best: Equatable {
        var kg: Double = 0
        var orm: Double = 0
        /// Wiederholungen, bei Halte-Übungen Sekunden.
        var reps: Int = 0

        init(_ sets: [LoggedSet]) {
            for set in sets where set.kind.isWorking && set.done {
                kg = max(kg, set.kg ?? 0)
                orm = max(orm, LogMath.oneRepMax(kg: set.kg ?? 0, reps: set.reps ?? 0))
                reps = max(reps, set.reps ?? 0)
            }
        }

        var isEmpty: Bool { kg == 0 && reps == 0 }

        func merged(_ other: Best) -> Best {
            var result = self
            result.kg = max(kg, other.kg)
            result.orm = max(orm, other.orm)
            result.reps = max(reps, other.reps)
            return result
        }
    }

    /// Art des Rekords gegenüber allem davor oder `nil`. Eine Regel für Abschluss, Verlauf und Übungs-Seite.
    /// Bei Halte-Übungen zählt nur die Zeit („time“), nie ein geschätztes Maximum.
    static func recordKind(_ now: Best, over before: Best, isTime: Bool) -> String? {
        // Erstes Mal ist kein Rekord, sondern ein Startwert.
        guard !before.isEmpty, !now.isEmpty else { return nil }
        if isTime { return now.reps > before.reps ? "time" : nil }
        if now.kg > before.kg { return "heaviest" }
        if now.orm > before.orm + 0.01 { return "orm" }
        if now.reps > before.reps { return "reps" }
        return nil
    }

    /// Übungen eines Trainings ohne Doppelte, in Reihenfolge.
    private static func liftIDs(_ entries: [LoggedExercise]) -> [String] {
        var seen = Set<String>()
        return entries.map(\.liftID).filter { seen.insert($0).inserted }
    }

    /// Neue Rekorde in einem Training gegenüber allen Trainings davor: (Übung, Art des Rekords), je Übung höchstens einer.
    static func newRecords(in workout: Workout, all workouts: [Workout], custom: [CustomLift] = []) -> [(liftID: String, kind: String)] {
        let earlier = workouts.filter { $0.start < workout.start && $0.id != workout.id }.flatMap(\.entries)
        let entries = workout.entries
        var found: [(liftID: String, kind: String)] = []
        for id in liftIDs(entries) {
            let before = Best(doneSets(of: id, in: earlier))
            let now = Best(doneSets(of: id, in: entries))
            let isTime = LiftLibrary.lift(id, custom: custom).measure == .time
            if let kind = recordKind(now, over: before, isTime: isTime) { found.append((liftID: id, kind: kind)) }
        }
        return found
    }

    /// Zahl neuer Rekorde je Training in einem Durchgang (älteste zuerst), für die Karten im Verlauf.
    static func recordCounts(_ workouts: [Workout], custom: [CustomLift] = []) -> [UUID: Int] {
        var best: [String: Best] = [:]
        var times: [String: Bool] = [:]
        var counts: [UUID: Int] = [:]
        for workout in workouts.sorted(by: { $0.start < $1.start }) {
            var found = 0
            let entries = workout.entries
            for id in liftIDs(entries) {
                let now = Best(doneSets(of: id, in: entries))
                guard !now.isEmpty else { continue }
                let isTime = times[id] ?? (LiftLibrary.lift(id, custom: custom).measure == .time)
                times[id] = isTime
                let before = best[id]
                if let before, recordKind(now, over: before, isTime: isTime) != nil { found += 1 }
                best[id] = before.map { $0.merged(now) } ?? now
            }
            counts[workout.id] = found
        }
        return counts
    }

    /// Hinweis „Steigern?“ mit Begründung aus dem letzten Mal.
    enum Advice: Equatable {
        /// Alle Arbeitssätze erreicht: Gewicht um `step` erhöhen (oder 1 Wdh. / 5 s mehr ohne Gewicht).
        case increase(from: Double, step: Double, sets: Int, reps: Int)
        case moreReps(reps: Int)
        case moreTime(seconds: Int)
        /// Nicht alle Sätze erreicht: halten. `setNumber` ist der erste zu kurze Satz.
        case hold(setNumber: Int, got: Int, target: Int)
    }

    /// Regel: Ziel ist die Wiederholungszahl der Routine, sonst 10 (bei Halte-Übungen keine Steigerung ohne Ziel).
    /// Steigern nur, wenn jeder Arbeitssatz des letzten Mals das Ziel erreicht hat, mit demselben Gewicht.
    static func advice(lift: Lift, previous: [LoggedSet], target: Int?) -> Advice? {
        // Dropsätze sind mit Absicht leichter und zählen für die Steigerung nicht mit.
        let working = previous.filter { $0.kind.isWorking && $0.kind != .drop && $0.done }
        guard working.count >= 2 else { return nil }
        // Ohne Ziel gibt es bei Halte-Übungen keinen Vorschlag: „10“ wären dort zehn Sekunden.
        if lift.measure == .time, target == nil { return nil }
        // Laufen, Rad und Co.: „fünf Sekunden länger“ wäre kein sinnvoller Vorschlag.
        if lift.countsMinutes { return nil }
        let goal = target ?? 10
        if let short = working.enumerated().first(where: { ($0.element.reps ?? 0) < goal }) {
            return .hold(setNumber: short.offset + 1, got: short.element.reps ?? 0, target: goal)
        }
        switch lift.measure {
        case .time:
            return .moreTime(seconds: 5)
        case .reps where (working.first?.kg ?? 0) == 0:
            return .moreReps(reps: 1)
        default:
            let weights = Set(working.map { $0.kg ?? 0 })
            guard weights.count == 1, let kg = weights.first, kg > 0 else { return nil }
            return .increase(from: kg, step: lift.increment, sets: working.count, reps: goal)
        }
    }

    /// Warum heute kein Steigern vorgeschlagen wird, obwohl letztes Mal vielleicht alles geschafft war.
    enum Brake: Equatable {
        /// Lange nicht gemacht: gleiches Gewicht als Ausgangspunkt, dazu der Rat, leichter anzufangen.
        case pause
        /// Letztes Mal an der Grenze (RPE ab 9 oder das Training „sehr schwer“).
        case effort
        /// Im Fragebogen Schmerzen bei Bewegung angegeben.
        case pain
    }

    /// Ab mehr als so vielen Tagen Abstand gibt es keinen Vorschlag zum Steigern. Quelle: McMaster u. a. 2013, Sports Medicine 43(5),
    /// 367–384 (doi 10.1007/s40279-013-0031-3): Kraft hält bis etwa drei Wochen ohne Training, danach nimmt sie schneller ab.
    static let longPauseDays = 21
    /// Ab dieser Anstrengung war höchstens noch eine Wiederholung drin (Skala 6 bis 10); vorsichtig gewählt.
    static let hardRPE: Double = 9

    /// Grund gegen das Steigern oder `nil`. Die lange Pause geht vor, dann Schmerzen, dann die Anstrengung vom letzten Mal.
    static func brake(last: Date, sets: [LoggedSet], feeling: Int, pain: Bool, now: Date, calendar: Calendar = TextLanguage.calendar) -> Brake? {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: last), to: calendar.startOfDay(for: now)).day ?? 0
        if days > longPauseDays { return .pause }
        if pain { return .pain }
        let hardest = sets.filter { $0.kind.isWorking && $0.done }.compactMap(\.rpe).max() ?? 0
        // Gefühl: 1 ist „sehr schwer“, 0 heißt keine Angabe.
        return hardest >= hardRPE || feeling == 1 ? .effort : nil
    }

    /// Letztes Mal hatten alle erledigten Arbeitssätze eine Anstrengung (RPE) bis 8 eingetragen: es war noch Luft.
    /// Ohne RPE-Angabe bei auch nur einem Satz `false` (keine Vermutung).
    static func allSetsEasy(_ previous: [LoggedSet]) -> Bool {
        let working = previous.filter { $0.kind.isWorking && $0.done }
        guard !working.isEmpty else { return false }
        return working.allSatisfy { set in
            guard let rpe = set.rpe else { return false }
            return rpe <= RPE.easyLimit
        }
    }

    // MARK: Kalenderwochen
    // Eine Rechnung für Statistik, „Ich“ und Verlauf: Eine Woche reicht von ihrem ersten Augenblick bis vor den der nächsten.

    /// Beginn der Kalenderwoche, `offset` Wochen nach der von `date`. Geht über die Wochenmitte, damit eine Zeitumstellung um
    /// Mitternacht den Beginn nicht verschiebt.
    static func weekStart(_ date: Date, offset: Int = 0, calendar: Calendar = TextLanguage.calendar) -> Date? {
        guard let start = calendar.dateInterval(of: .weekOfYear, for: date)?.start,
              let middle = calendar.date(byAdding: .day, value: offset * 7 + 3, to: start) else { return nil }
        return calendar.dateInterval(of: .weekOfYear, for: middle)?.start
    }

    /// Zahl der Kalenderwochen von der Woche mit `first` bis zur Woche mit `now`, beide mitgezählt.
    static func weekCount(from first: Date, to now: Date, calendar: Calendar = TextLanguage.calendar) -> Int {
        guard let start = weekStart(first, calendar: calendar), let end = weekStart(now, calendar: calendar) else { return 1 }
        return max(Int((end.timeIntervalSince(start) / (7 * 86_400)).rounded()) + 1, 1)
    }

    /// Trainings der letzten `weeks` Kalenderwochen, je Woche eine Liste (älteste Woche zuerst, die laufende zuletzt).
    static func byWeek(_ workouts: [Workout], weeks: Int, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [(week: Date, workouts: [Workout])] {
        guard weeks > 0 else { return [] }
        let starts = (0...weeks).compactMap { weekStart(now, offset: $0 - weeks + 1, calendar: calendar) }
        guard starts.count == weeks + 1 else { return [] }
        var lists = [[Workout]](repeating: [], count: weeks)
        for workout in workouts {
            let start = workout.start
            guard start >= starts[0], start < starts[weeks] else { continue }
            // Letzte Woche, die nicht nach dem Training beginnt.
            var low = 0
            var high = weeks - 1
            while low < high {
                let middle = (low + high + 1) / 2
                if starts[middle] <= start { low = middle } else { high = middle - 1 }
            }
            lists[low].append(workout)
        }
        return lists.enumerated().map { (week: starts[$0.offset], workouts: $0.element) }
    }

    /// Trainings der laufenden Kalenderwoche.
    static func thisWeek(_ workouts: [Workout], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Workout] {
        byWeek(workouts, weeks: 1, now: now, calendar: calendar).first?.workouts ?? []
    }

    /// Wochen in Folge mit mindestens einem Training, bis zur aktuellen Woche (die laufende Woche zählt mit, wenn trainiert).
    static func weekStreak(_ workouts: [Workout], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        let weeks = Set(workouts.compactMap { weekStart($0.start, calendar: calendar) })
        func trained(_ back: Int) -> Bool { weekStart(now, offset: -back, calendar: calendar).map(weeks.contains) ?? false }
        // Laufende Woche ohne Training bricht die Serie noch nicht.
        let first = trained(0) ? 0 : 1
        var count = 0
        while trained(first + count) { count += 1 }
        return count
    }

    /// Trainingstage der laufenden Woche (Montag bis Sonntag nach Kalender) als Wahrheitswerte.
    struct DayMark: Identifiable {
        let day: Date
        let trained: Bool
        var id: Date { day }
    }

    static func weekDays(_ workouts: [Workout], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [DayMark] {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: now) else { return [] }
        return (0..<7).compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: week.start) else { return nil }
            return DayMark(day: day, trained: workouts.contains { calendar.isDate($0.start, inSameDayAs: day) })
        }
    }

    /// Volumen je Woche für die letzten `weeks` Wochen (älteste zuerst).
    static func weeklyVolume(_ workouts: [Workout], weeks: Int = 12, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [(week: Date, volume: Double, count: Int)] {
        byWeek(workouts, weeks: weeks, now: now, calendar: calendar).map { item in
            (week: item.week, volume: item.workouts.reduce(0) { $0 + $1.volume }, count: item.workouts.count)
        }
    }

    // MARK: Statistik je Woche (Soll 6b: Volumen · Dauer · Wiederholungen · Trainings)

    /// Kennzahl im Wochen-Diagramm der Statistik.
    enum WeeklyMetric: String, CaseIterable, Identifiable {
        case volume, duration, reps, workouts
        var id: String { rawValue }
    }

    /// Wiederholungen eines Trainings: nur erledigte Arbeitssätze (ohne Aufwärmsätze) und ohne Halte-Übungen,
    /// weil dort Sekunden statt Wiederholungen stehen.
    static func repCount(_ workout: Workout, custom: [CustomLift] = []) -> Int {
        var total = 0
        for entry in workout.entries where LiftLibrary.lift(entry.liftID, custom: custom).measure != .time {
            for set in entry.doneSets where set.kind.isWorking {
                total += max(set.reps ?? 0, 0)
            }
        }
        return total
    }

    /// Wert eines Trainings für eine Kennzahl: Volumen in kg, Dauer in Minuten, Wiederholungen, Trainings (je 1).
    /// Mit `unit` steht das Volumen in dieser Einheit, je Training gerundet wie im Verlauf.
    static func metricValue(_ workout: Workout, metric: WeeklyMetric, custom: [CustomLift] = [], unit: WeightUnit? = nil) -> Double {
        switch metric {
        case .volume: return unit?.moved(workout.volume) ?? workout.volume
        case .duration: return workout.duration / 60
        case .reps: return Double(repCount(workout, custom: custom))
        case .workouts: return 1
        }
    }

    /// Summe einer Kennzahl je Woche für die letzten `weeks` Wochen (älteste zuerst), dieselben Wochen wie `weeklyVolume`.
    static func weeklyMetric(_ workouts: [Workout], metric: WeeklyMetric, custom: [CustomLift] = [], weeks: Int = 12,
                             now: Date = .now, calendar: Calendar = TextLanguage.calendar, unit: WeightUnit? = nil) -> [(week: Date, value: Double)] {
        byWeek(workouts, weeks: weeks, now: now, calendar: calendar).map { item in
            (week: item.week, value: item.workouts.reduce(0.0) { $0 + metricValue($1, metric: metric, custom: custom, unit: unit) })
        }
    }

    /// Trainingsdauer je Woche in Minuten (älteste zuerst).
    static func weeklyMinutes(_ workouts: [Workout], weeks: Int = 12, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [(week: Date, value: Double)] {
        weeklyMetric(workouts, metric: .duration, weeks: weeks, now: now, calendar: calendar)
    }

    /// Wiederholungen (erledigte Arbeitssätze) je Woche (älteste zuerst).
    static func weeklyReps(_ workouts: [Workout], custom: [CustomLift] = [], weeks: Int = 12, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [(week: Date, value: Double)] {
        weeklyMetric(workouts, metric: .reps, custom: custom, weeks: weeks, now: now, calendar: calendar)
    }

    /// Zahl der Trainings je Woche (älteste zuerst).
    static func weeklyWorkoutCount(_ workouts: [Workout], weeks: Int = 12, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [(week: Date, value: Double)] {
        weeklyMetric(workouts, metric: .workouts, weeks: weeks, now: now, calendar: calendar)
    }

    /// Veränderung in Prozent nur aus vollen Wochen: `values` endet mit der laufenden Woche, sie zählt noch nicht mit.
    /// Reicht das Tagebuch nicht über den ganzen Vergleichszeitraum, gibt es keine Zahl.
    static func fullWeeksChange(_ values: [(week: Date, value: Double)], weeks: Int, firstWorkout: Date?) -> Int? {
        guard values.count == weeks * 2 + 1, let secondWeek = values.dropFirst().first?.week,
              let firstWorkout, firstWorkout < secondWeek else { return nil }
        return percentChange(values.dropLast().map { $0.value }, weeks: weeks)
    }

    /// Veränderung in Prozent: Summe der letzten `weeks` Werte gegenüber der Summe der Werte davor (gleich lang).
    /// `nil`, wenn es keinen Vergleichszeitraum oder davor nichts gab.
    static func percentChange(_ values: [Double], weeks: Int) -> Int? {
        guard weeks > 0, values.count >= weeks * 2 else { return nil }
        let before = values.prefix(values.count - weeks).reduce(0, +)
        let now = values.suffix(weeks).reduce(0, +)
        guard before > 0 else { return nil }
        return Int(((now - before) / before * 100).rounded())
    }

    /// Erledigte Arbeitssätze je Muskelgruppe in den letzten `weeks` Kalenderwochen, denselben wie bei den Summen daneben.
    static func muscleSets(_ workouts: [Workout], custom: [CustomLift], weeks: Int, now: Date = .now,
                           calendar: Calendar = TextLanguage.calendar) -> [(muscle: MuscleGroup, sets: Int)] {
        var counts: [MuscleGroup: Int] = [:]
        for workout in byWeek(workouts, weeks: weeks, now: now, calendar: calendar).flatMap(\.workouts) {
            for entry in workout.entries {
                let muscle = LiftLibrary.lift(entry.liftID, custom: custom).muscle
                counts[muscle, default: 0] += entry.doneSets.filter { $0.kind.isWorking }.count
            }
        }
        let list: [(muscle: MuscleGroup, sets: Int)] = counts.map { (muscle: $0.key, sets: $0.value) }
        return list.filter { $0.sets > 0 }.sorted { $0.sets > $1.sets }
    }

    /// Bester erledigter Arbeitssatz: schwerster, bei gleichem Gewicht der mit den meisten Wiederholungen.
    static func bestSet(_ sets: [LoggedSet]) -> LoggedSet? {
        sets.filter { $0.kind.isWorking && $0.done }.max { first, second in
            let firstKg: Double = first.kg ?? 0, secondKg: Double = second.kg ?? 0
            let firstReps: Int = first.reps ?? 0, secondReps: Int = second.reps ?? 0
            return firstKg == secondKg ? (firstReps < secondReps) : (firstKg < secondKg)
        }
    }

    /// Bestwerte je Training einer Übung (für das Diagramm auf der Übungs-Seite), älteste zuerst.
    static func bestPerWorkout(liftID: String, in workouts: [Workout]) -> [(date: Date, kg: Double, oneRepMax: Double, reps: Int)] {
        workouts.sorted { $0.start < $1.start }.compactMap { workout in
            let sets = doneSets(of: liftID, in: workout).filter { $0.kind.isWorking }
            guard !sets.isEmpty else { return nil }
            let kg = sets.map { $0.kg ?? 0 }.max() ?? 0
            let orm = sets.map { oneRepMax(kg: $0.kg ?? 0, reps: $0.reps ?? 0) }.max() ?? 0
            let reps = sets.map { $0.reps ?? 0 }.max() ?? 0
            return (date: workout.start, kg: kg, oneRepMax: orm, reps: reps)
        }
    }

    /// Laufende Zeit als „12:05“ oder „1:02:05“.
    static func clock(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds))
        let h = total / 3600, m = (total % 3600) / 60, s = total % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }

    /// Gewicht ohne überflüssige Nachkommastellen: „60“, „62,5“ (Englisch „62.5“). Zahlenformat der App-Sprache wie beim
    /// Volumen (`Double.oneDecimal`), nicht der Region des iPhones; sonst stand im Englischen „52,5 kg“ neben „24.4 t“.
    static func kg(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...2)).locale(AppLanguage.locale))
    }

    /// Dauer als „1:05 h“ oder „45 min“.
    static func duration(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds / 60)
        if minutes >= 60 { return T("time.hours", minutes / 60, minutes % 60) }
        return T("time.minutes", max(minutes, 1))
    }

    /// Volumen kurz in der gewählten Einheit: „4.250 kg“ oder „12,3 t“ (lb: „9.370 lb“ oder „27,1k lb“).
    static func volume(_ kg: Double, unit: WeightUnit = WeightUnit.current) -> String {
        unit.volume(kg)
    }

    // MARK: Scheibenrechner

    /// Übliche Scheiben im Studio (kg), schwerste zuerst.
    static let standardPlates: [Double] = LoadBarMath.sizes

    /// Welche Scheiben je Seite auf die Stange gehören, damit `target` erreicht wird.
    /// Gierig von der schwersten Scheibe an; `rest` ist, was sich mit den Scheiben nicht legen lässt (je Seite).
    static func platesPerSide(target: Double, bar: Double, plates: [Double] = standardPlates) -> (plates: [Double], rest: Double) {
        guard target > bar else { return ([], 0) }
        var left = (target - bar) / 2
        var result: [Double] = []
        for plate in plates.sorted(by: >) {
            while left + 0.0001 >= plate {
                result.append(plate)
                left -= plate
            }
        }
        return (result, max(0, (left * 100).rounded() / 100))
    }

    // MARK: Supersätze

    /// Stellen aller Übungen, die mit `index` einen Supersatz bilden (verbundene Nachbarn), in Reihenfolge.
    static func supersetGroup(_ entries: [LoggedExercise], at index: Int) -> [Int] {
        guard entries.indices.contains(index) else { return [] }
        var first = index
        while first > 0, entries[first - 1].linkedNext == true { first -= 1 }
        var last = index
        while last < entries.count - 1, entries[last].linkedNext == true { last += 1 }
        return Array(first...last)
    }

    /// Nächste Übung im Supersatz mit offenem Satz nach `index` (reihum). `wraps` = die Runde ist zu Ende (zurück zur ersten).
    static func nextInSuperset(_ entries: [LoggedExercise], after index: Int) -> (index: Int, wraps: Bool)? {
        let group = supersetGroup(entries, at: index)
        guard group.count > 1, let position = group.firstIndex(of: index) else { return nil }
        for step in 1..<group.count {
            let candidate = group[(position + step) % group.count]
            if entries[candidate].sets.contains(where: { !$0.done }) {
                return (candidate, position + step >= group.count)
            }
        }
        return nil
    }

    /// Nächster offener Satz nach der Übung `last`: Partner im Supersatz, sonst dieselbe Übung, sonst die erste offene.
    static func nextOpen(_ entries: [LoggedExercise], after last: UUID?) -> (entry: Int, set: Int)? {
        func open(_ index: Int) -> (entry: Int, set: Int)? {
            entries[index].sets.firstIndex { !$0.done }.map { (entry: index, set: $0) }
        }
        if let last, let index = entries.firstIndex(where: { $0.id == last }) {
            if let partner = nextInSuperset(entries, after: index), let found = open(partner.index) { return found }
            if let found = open(index) { return found }
        }
        for index in entries.indices {
            if let found = open(index) { return found }
        }
        return nil
    }

    /// Nummer eines normalen Satzes (Aufwärmsätze zählen nicht mit).
    static func workingNumber(_ sets: [LoggedSet], _ index: Int) -> Int {
        sets.prefix(index + 1).filter { $0.kind != .warmup }.count
    }

    // MARK: Pause je Übung

    /// Auswahl für „Pause für diese Übung“ (Sekunden); dazu kommt „Standard“ (`nil`).
    static let restChoices = [30, 60, 90, 120, 150, 180, 240, 300]

    /// Pause nach einem Satz der Übung an `index`: eigener Wert der Übung, sonst `fallback` (Standard-Pause).
    /// Im Supersatz läuft die Pause erst nach der Runde, darum gilt der Wert der letzten Übung der Runde.
    static func restSeconds(_ entries: [LoggedExercise], at index: Int, fallback: Int) -> Int {
        let group = supersetGroup(entries, at: index)
        guard let last = group.last else { return max(fallback, 0) }
        return max(entries[last].restSeconds ?? fallback, 0)
    }

    /// Im Training geänderte Pausen in die Routine übernehmen: je geänderter Übung die erste noch nicht vergebene
    /// Routinen-Übung mit derselben Übungs-ID. Alles andere bleibt, wie es ist.
    static func applyChangedRest(from entries: [LoggedExercise], to items: [RoutineItem]) -> [RoutineItem] {
        var result = items
        var used = Set<Int>()
        for entry in entries {
            guard let match = result.indices.first(where: { !used.contains($0) && result[$0].liftID == entry.liftID }) else { continue }
            used.insert(match)
            if entry.restChanged == true { result[match].restSeconds = entry.restSeconds }
        }
        return result
    }

    // MARK: Aufwärmsätze

    /// Aufwärmsätze vor einem Arbeitsgewicht (wie Strongs Aufwärm-Rechner): leere Stange × 10, dann 40 % × 5, 60 % × 3, 80 % × 2,
    /// abgerundet auf `step`; nur Gewichte zwischen Stange und Arbeitsgewicht, ohne Doppelte.
    static func warmupSets(workKg: Double, bar: Double, step: Double) -> [LoggedSet] {
        guard workKg > bar else { return [] }
        let step = step > 0 ? step : 2.5
        var result = [LoggedSet(kind: .warmup, kg: bar, reps: 10)]
        for (share, reps) in [(0.4, 5), (0.6, 3), (0.8, 2)] {
            let kg = (workKg * share / step).rounded(.down) * step
            guard kg > (result.last?.kg ?? bar), kg < workKg else { continue }
            result.append(LoggedSet(kind: .warmup, kg: kg, reps: reps))
        }
        return result
    }

    // MARK: Freies Training als Routine

    /// Routine aus einem gespeicherten Training: je Übung Zahl der Arbeitssätze, Wiederholungen und Gewicht des letzten Arbeitssatzes.
    static func routineItems(from entries: [LoggedExercise]) -> [RoutineItem] {
        entries.compactMap { entry in
            let working = entry.doneSets.filter { $0.kind.isWorking }
            guard let last = working.last ?? entry.doneSets.last else { return nil }
            return RoutineItem(liftID: entry.liftID, sets: max(working.count, 1), reps: last.reps ?? 10, kg: last.kg,
                               restSeconds: entry.restSeconds)
        }
    }
}
