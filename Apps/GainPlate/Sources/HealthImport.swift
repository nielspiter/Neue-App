import Foundation
import SwiftData
import HealthKit

// Paket P4 (Restliste Nr. 20 und 24): Trainings und Ernährung aus Apple Health lesen. Nur lesen, jede Art einzeln
// eingeschaltet (Profil › Körper › Apple Health), ab Werk aus. Gelesenes bleibt in SwiftData auf diesem iPhone und
// geht nie an Vermittler oder KI.
//
// Doppelt zählen vermeiden:
// - Was GainPlate selbst in Health schreibt (Tagessummen der Ernährung), wird nie zurückgelesen: nicht aus der eigenen
//   Quelle (`HKSource.default()`) und nichts mit einer GainPlate-Kennung (`HKMetadataKeySyncIdentifier` „gainplate.…“).
// - Übernommene Tagessummen schreibt GainPlate nicht wieder nach Health (`HealthImport.isImportedNutrition`).
// - Eigene Einträge gehen vor: An einem Tag mit eigenen Einträgen in GainPlate wird keine Summe übernommen. Die
//   Summe steht als „Tag als Summe“ im Tagebuch; trägt man danach selbst etwas ein, fragt das Tagebuch wie bei
//   jeder Tagessumme, ob die Summe angepasst oder ersetzt wird (nie addieren).
// - Ein selbst gelöschter oder geänderter übernommener Tag wird nicht wieder überschrieben, solange sich die Werte in
//   Health nicht ändern.

enum HealthImportSettings {
    static let readWorkouts = "gain.health.readWorkouts"
    static let readNutrition = "gain.health.readNutrition"
    /// Schon übernommene Trainings (Kennungen aus Health), damit gelöschte nicht wiederkommen.
    static let workoutIDs = "gain.health.workoutIDs"
    /// Zuletzt übernommene Tagessummen („JJJJ-MM-TT“ → „kcal|p|c|f“).
    static let nutritionDays = "gain.health.nutritionDays"

    static var toggleKeys: [String] { [readWorkouts, readNutrition] }
    static var allKeys: [String] { [readWorkouts, readNutrition, workoutIDs, nutritionDays] }
}

/// Reine Regeln für die Übernahme, ohne HealthKit (für Tests).
enum HealthImport {
    /// Kennung übernommener Tagessummen im Feld `Meal.plateID`.
    static let nutritionPrefix = "health.day."
    /// Kennungen, mit denen GainPlate selbst in Health schreibt (`HealthBridge`).
    static let ownSyncPrefix = "gainplate."

    static func nutritionPlateID(_ dayKey: String) -> String { nutritionPrefix + dayKey }

    /// Übernommene Tagessumme aus Apple Health? Solche Einträge schreibt GainPlate nie zurück nach Health.
    static func isImportedNutrition(_ meal: Meal) -> Bool { meal.plateID.hasPrefix(nutritionPrefix) }

    /// Ein Nährwert-Messwert aus Health. `index`: 0 kcal, 1 Eiweiß, 2 Kohlenhydrate, 3 Fett.
    struct NutritionSample: Equatable {
        var date: Date
        var index: Int
        var value: Double
        var syncID: String?
        var fromThisApp: Bool
    }

    /// Tagessummen aus fremden Quellen: ohne eigene Werte, ohne GainPlate-Kennung, ohne Unsinn.
    static func dayTotals(_ samples: [NutritionSample], calendar: Calendar = .app) -> [String: [Double]] {
        var out: [String: [Double]] = [:]
        for sample in samples {
            guard !sample.fromThisApp, !(sample.syncID ?? "").hasPrefix(ownSyncPrefix) else { continue }
            guard (0...3).contains(sample.index), sample.value.isFinite, sample.value > 0 else { continue }
            let key = HealthMerge.dayKey(sample.date, calendar: calendar)
            var sum = out[key] ?? [0, 0, 0, 0]
            sum[sample.index] += sample.value
            out[key] = sum
        }
        // Nur Tage mit Kalorien; ein Tag mit über 10.000 kcal ist ein Fehler in der Quelle.
        return out.filter { $0.value[0] > 0 && $0.value[0] <= 10_000 }
    }

    struct NutritionPlan: Equatable {
        var create: [String: [Double]] = [:]
        var update: [String: [Double]] = [:]
    }

    /// Was übernommen wird.
    /// - `health`: Tagessummen aus fremden Quellen.
    /// - `ownDays`: Tage mit eigenen Einträgen in GainPlate (ohne übernommene Summen).
    /// - `imported`: übernommene Summen, die noch im Tagebuch stehen (Tag → heutige Werte, kodiert).
    /// - `last`: zuletzt übernommene Werte je Tag (kodiert).
    static func plan(health: [String: [Double]], ownDays: Set<String>, imported: [String: String],
                     last: [String: String]) -> NutritionPlan {
        var out = NutritionPlan()
        for (day, values) in health {
            guard !ownDays.contains(day) else { continue }
            let fresh = HealthMerge.encode(values)
            if let current = imported[day] {
                // Steht schon da: nur auffrischen, wenn der Nutzer nichts daran geändert hat und Health Neues hat.
                if current == last[day], current != fresh { out.update[day] = values }
            } else if last[day] != fresh {
                // Fehlt: neu, außer der Nutzer hat genau diese Werte schon einmal entfernt.
                out.create[day] = values
            }
        }
        return out
    }

    // MARK: Trainings

    struct Workout: Equatable {
        var id: String
        var start: Date
        var minutes: Double
        var kind: ExerciseKind
        /// kcal aus Health (aktive Energie), `nil` = nicht angegeben.
        var kcal: Double?
        var fromThisApp: Bool
    }

    /// Welche Trainings neu übernommen werden: nicht aus dieser App, nicht schon übernommen (auch nicht früher
    /// übernommen und gelöscht), mit Dauer.
    static func workoutsToImport(_ workouts: [Workout], known: Set<String>) -> [Workout] {
        var seen = known
        var out: [Workout] = []
        for w in workouts.sorted(by: { $0.start < $1.start }) {
            guard !w.fromThisApp, !seen.contains(w.id), w.minutes > 0, w.minutes.isFinite else { continue }
            seen.insert(w.id)
            out.append(w)
        }
        return out
    }

    /// kcal eines übernommenen Trainings: der Wert aus Health, sonst eine MET-Schätzung mit mittlerer Stärke.
    static func workoutKcal(_ w: Workout, weightKg: Double) -> Double {
        if let kcal = w.kcal, kcal > 0, kcal.isFinite { return (kcal / 5).rounded() * 5 }
        return ExerciseMET.kcal(kind: w.kind, intensity: .moderate, minutes: w.minutes, weightKg: weightKg)
    }

    /// Art der Bewegung zu einer Trainingsart aus Health.
    static func kind(_ type: HKWorkoutActivityType) -> ExerciseKind {
        switch type {
        case .walking, .hiking: return .walking
        case .running: return .running
        case .cycling, .handCycling: return .cycling
        case .swimming, .waterFitness: return .swimming
        case .traditionalStrengthTraining, .functionalStrengthTraining, .coreTraining: return .strength
        case .yoga, .pilates, .flexibility, .mindAndBody: return .yoga
        case .highIntensityIntervalTraining, .crossTraining, .mixedCardio, .elliptical, .stairs, .stepTraining,
             .jumpRope, .cardioDance, .socialDance, .fitnessGaming:
            return .workout
        default: return .other
        }
    }
}

/// Lesen aus HealthKit. Still: ohne Health oder ohne Erlaubnis kommt nichts zurück.
enum HealthImportBridge {
    private static let store = HKHealthStore()
    private static let nutritionIDs: [HKQuantityTypeIdentifier] = [.dietaryEnergyConsumed, .dietaryProtein, .dietaryCarbohydrates, .dietaryFatTotal]
    private static let nutritionUnits: [HKUnit] = [.kilocalorie(), .gram(), .gram(), .gram()]

    /// Arten, die zusätzlich gelesen werden, je nach Schalter.
    static func readTypes() -> Set<HKObjectType> {
        var out: Set<HKObjectType> = []
        if HealthSettings.isOn(HealthImportSettings.readWorkouts) {
            out.insert(HKObjectType.workoutType())
            if let energy = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) { out.insert(energy) }
        }
        if HealthSettings.isOn(HealthImportSettings.readNutrition) {
            for id in nutritionIDs { if let t = HKObjectType.quantityType(forIdentifier: id) { out.insert(t) } }
        }
        return out
    }

    static func nutritionSamples(since: Date) async -> [HealthImport.NutritionSample] {
        guard HKHealthStore.isHealthDataAvailable() else { return [] }
        var out: [HealthImport.NutritionSample] = []
        let own = HKSource.default()
        for (index, id) in nutritionIDs.enumerated() {
            guard let type = HKObjectType.quantityType(forIdentifier: id) else { continue }
            let unit = nutritionUnits[index]
            let predicate = HKQuery.predicateForSamples(withStart: since, end: Date(), options: [])
            let samples: [HKQuantitySample] = await withCheckedContinuation { (continuation: CheckedContinuation<[HKQuantitySample], Never>) in
                let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, results, _ in
                    continuation.resume(returning: (results as? [HKQuantitySample]) ?? [])
                }
                store.execute(query)
            }
            for s in samples {
                out.append(HealthImport.NutritionSample(
                    date: s.startDate, index: index, value: s.quantity.doubleValue(for: unit),
                    syncID: s.metadata?[HKMetadataKeySyncIdentifier] as? String,
                    fromThisApp: s.sourceRevision.source.bundleIdentifier == own.bundleIdentifier))
            }
        }
        return out
    }

    static func workouts(since: Date) async -> [HealthImport.Workout] {
        guard HKHealthStore.isHealthDataAvailable() else { return [] }
        let own = HKSource.default()
        let predicate = HKQuery.predicateForSamples(withStart: since, end: Date(), options: [])
        let found: [HKWorkout] = await withCheckedContinuation { (continuation: CheckedContinuation<[HKWorkout], Never>) in
            let query = HKSampleQuery(sampleType: HKObjectType.workoutType(), predicate: predicate, limit: HKObjectQueryNoLimit,
                                      sortDescriptors: nil) { _, results, _ in
                continuation.resume(returning: (results as? [HKWorkout]) ?? [])
            }
            store.execute(query)
        }
        let energyType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)
        return found.map { w in
            var kcal: Double? = nil
            if let energyType, let sum = w.statistics(for: energyType)?.sumQuantity() {
                kcal = sum.doubleValue(for: .kilocalorie())
            }
            return HealthImport.Workout(id: w.uuid.uuidString, start: w.startDate, minutes: w.duration / 60,
                                        kind: HealthImport.kind(w.workoutActivityType), kcal: kcal,
                                        fromThisApp: w.sourceRevision.source.bundleIdentifier == own.bundleIdentifier)
        }
    }
}

/// Übernahme beim Abgleich (`HealthSync.run`).
@MainActor
enum HealthImportSync {
    struct Result: Equatable {
        var workouts = 0
        var nutritionDays = 0
    }

    @discardableResult
    static func run(context: ModelContext, defaults: UserDefaults = .standard) async -> Result {
        var result = Result()
        // Gemerkt wird erst nach dem Sichern: Sonst käme ein nicht gesichertes Training nie wieder.
        var remembered: [(key: String, value: Any)] = []
        guard HKHealthStore.isHealthDataAvailable() else { return result }
        let calendar = Calendar.app
        let start = calendar.date(byAdding: .day, value: -HealthMerge.importDays, to: calendar.startOfDay(for: .now)) ?? .now
        let plan = Rollover.storedPlan(defaults: defaults)
        let protection = Protection(plan: plan).isActive

        if ExerciseRules.importsWorkouts(stored: defaults.bool(forKey: HealthImportSettings.readWorkouts), protection: protection) {
            // Erst warten, dann lesen, was schon da ist: Sonst käme ein Training bei zwei Abgleichen nebeneinander doppelt.
            let found: [HealthImport.Workout] = await HealthImportBridge.workouts(since: start)
            let known = Set(defaults.stringArray(forKey: HealthImportSettings.workoutIDs) ?? [])
            let stored = (try? context.fetch(FetchDescriptor<ExerciseEntry>())) ?? []
            let present = Set(stored.map(\.healthID).filter { !$0.isEmpty })
            let picked = HealthImport.workoutsToImport(found, known: known.union(present))
            let weights = (try? context.fetch(FetchDescriptor<WeightEntry>(sortBy: [SortDescriptor(\.date, order: .reverse)]))) ?? []
            let kg: Double = weights.first?.kg ?? plan?.startWeight ?? ExerciseMET.fallbackKg
            for w in picked {
                context.insert(ExerciseEntry(date: w.start, kind: w.kind, minutes: (w.minutes).rounded(), intensity: .moderate,
                                             kcal: HealthImport.workoutKcal(w, weightKg: kg),
                                             source: ExerciseEntry.healthSource, healthID: w.id))
            }
            remembered.append((key: HealthImportSettings.workoutIDs, value: Array(known.union(picked.map(\.id))).sorted()))
            result.workouts = picked.count
        }

        if defaults.bool(forKey: HealthImportSettings.readNutrition) {
            let health = HealthImport.dayTotals(await HealthImportBridge.nutritionSamples(since: start), calendar: calendar)
            let meals = (try? context.fetch(FetchDescriptor<Meal>(predicate: #Predicate<Meal> { $0.date >= start }))) ?? []
            var ownDays: Set<String> = []
            var imported: [String: Meal] = [:]
            for meal in meals {
                let key = HealthMerge.dayKey(meal.date, calendar: calendar)
                if HealthImport.isImportedNutrition(meal) {
                    imported[key] = meal
                } else {
                    // Jeder eigene Eintrag, auch „Nichts gegessen“, geht vor.
                    ownDays.insert(key)
                }
            }
            var last = (defaults.dictionary(forKey: HealthImportSettings.nutritionDays) as? [String: String]) ?? [:]
            let currentImported = imported.mapValues { HealthMerge.encode([$0.kcal, $0.protein, $0.carbs, $0.fat]) }
            let change = HealthImport.plan(health: health, ownDays: ownDays, imported: currentImported, last: last)
            for (key, values) in change.create {
                guard let day = HealthBridge.date(fromKey: key, calendar: calendar) else { continue }
                context.insert(makeSummary(day: day, key: key, values: values, calendar: calendar))
                last[key] = HealthMerge.encode(values)
            }
            for (key, values) in change.update {
                guard let meal = imported[key] else { continue }
                meal.kcal = values[0]
                meal.protein = values[1]
                meal.carbs = values[2]
                meal.fat = values[3]
                last[key] = HealthMerge.encode(values)
            }
            // Nur das Fenster der Übernahme merken.
            let oldestKey = HealthMerge.dayKey(start, calendar: calendar)
            last = last.filter { $0.key >= oldestKey }
            remembered.append((key: HealthImportSettings.nutritionDays, value: last))
            result.nutritionDays = change.create.count + change.update.count
        }
        do {
            try context.save()
        } catch {
            // Der Abgleich läuft von selbst; beim nächsten Mal kommt alles noch einmal.
            return Result()
        }
        for entry in remembered { defaults.set(entry.value, forKey: entry.key) }
        return result
    }

    /// Tagessumme aus Health: Mittag des Tages, als „Tag als Summe“, Herkunft „eigener Wert“, eigene Kennung.
    static func makeSummary(day: Date, key: String, values: [Double], calendar: Calendar = .app) -> Meal {
        let noon = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: calendar.startOfDay(for: day)) ?? day
        let meal = Meal(date: noon, name: T("p4.nutrition.entryName"), kcal: values[0], protein: values[1],
                        carbs: values[2], fat: values[3], origin: .own)
        meal.isDaySummary = true
        meal.plateID = HealthImport.nutritionPlateID(key)
        return meal
    }
}
