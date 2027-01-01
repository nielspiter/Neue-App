import Foundation
import SwiftData
import HealthKit

/// Apple Health in beide Richtungen (Zeilen 2, 121, 167–171, 173 des Abgleichs), jede Datenart einzeln schaltbar
/// und ab Werk aus. Gelesen wird nur auf dem iPhone, und Gelesenes geht nie an Vermittler oder KI.
///
/// - Lesen: Schritte (nur anzeigen, ändern nie ein Ziel), aktive Energie (GP-0116: Karte „Verbrannt“ auf Heute, auf Wunsch
///   mit Obergrenze zum Tagesziel, `Z2Activity`), Gewicht, Körperfett.
/// - Schreiben: Tagessummen der Ernährung (kcal, Eiweiß, Kohlenhydrate, Fett) und eigene Wiegungen.
/// - Eigene Einträge gehen vor: An einem Tag mit eigener Wiegung (oder eigenem Körperfett) wird nichts übernommen.
/// - Was GainPlate selbst geschrieben hat, wird nie zurückgelesen (kein Kreislauf).
enum HealthSettings {
    static let readSteps = "gain.health.readSteps"
    /// GP-0116: aktive Energie (verbrannte Kalorien) je Tag, nur gelesen, nur angezeigt und nicht gespeichert.
    static let readActiveEnergy = "gain.health.readActiveEnergy"
    static let readWeight = "gain.health.readWeight"
    static let readBodyFat = "gain.health.readBodyFat"
    static let writeNutrition = "gain.health.writeNutrition"
    static let writeWeight = "gain.health.writeWeight"
    /// Zuletzt geschriebene Tagessummen („yyyy-MM-dd“ → „kcal|p|c|f“), damit nur Geändertes neu geht.
    static let writtenDays = "gain.health.writtenDays"
    /// Zuletzt geschriebene Wiegungen (Kennungen), um gelöschte wieder aus Health zu nehmen.
    static let writtenWeights = "gain.health.writtenWeights"
    static let lastSync = "gain.health.lastSync"

    static var allKeys: [String] { [readSteps, readActiveEnergy, readWeight, readBodyFat, writeNutrition, writeWeight, writtenDays, writtenWeights, lastSync] + HealthImportSettings.allKeys }

    static func isOn(_ key: String) -> Bool { UserDefaults.standard.bool(forKey: key) }
    static var anyOn: Bool { ([readSteps, readActiveEnergy, readWeight, readBodyFat, writeNutrition, writeWeight] + HealthImportSettings.toggleKeys).contains { isOn($0) } }
}

/// Reine Regeln für den Abgleich, ohne HealthKit (für Tests).
enum HealthMerge {
    /// Wie weit zurück beim ersten Verbinden übernommen wird (Zeile 2: „30 Tage übernehmen“).
    static let importDays = 30
    /// Wie weit zurück Tagessummen geschrieben werden (Nachträge im Tagebuch kommen so mit).
    static let writeDays = 14

    struct Reading: Equatable {
        var date: Date
        var value: Double
    }

    /// Welche gelesenen Werte als neue Einträge übernommen werden: je Tag der neueste Wert, nur im erlaubten Bereich,
    /// nicht an Tagen mit eigenem Eintrag (Vorrang eigene Eingabe, Zeile 170) und nicht doppelt.
    static func toImport(readings: [Reading], ownDays: [Date], importedDays: [Date], range: ClosedRange<Double>,
                         calendar: Calendar = .app) -> [Reading] {
        let blocked = Set((ownDays + importedDays).map { calendar.startOfDay(for: $0) })
        var newestPerDay: [Date: Reading] = [:]
        for reading in readings where range.contains(reading.value) {
            let day = calendar.startOfDay(for: reading.date)
            guard !blocked.contains(day) else { continue }
            if let existing = newestPerDay[day], existing.date >= reading.date { continue }
            newestPerDay[day] = reading
        }
        return newestPerDay.values.sorted { $0.date < $1.date }
    }

    /// Tagessummen zum Schreiben: Kennung „yyyy-MM-dd“ → Summen. Nur Tage mit Einträgen.
    static func dayTotals(meals: [(date: Date, kcal: Double, protein: Double, carbs: Double, fat: Double)],
                          since: Date, calendar: Calendar = .app) -> [String: [Double]] {
        var out: [String: [Double]] = [:]
        for meal in meals where meal.date >= since {
            let key = dayKey(meal.date, calendar: calendar)
            var sum = out[key] ?? [0, 0, 0, 0]
            sum[0] += meal.kcal
            sum[1] += meal.protein
            sum[2] += meal.carbs
            sum[3] += meal.fat
            out[key] = sum
        }
        return out
    }

    /// Was sich gegenüber dem zuletzt Geschriebenen geändert hat: neu oder anders (schreiben), weggefallen (löschen).
    static func diff(current: [String: [Double]], written: [String: String], windowKeys: Set<String>)
        -> (write: [String: [Double]], remove: [String]) {
        var write: [String: [Double]] = [:]
        for (key, values) in current where written[key] != encode(values) { write[key] = values }
        let remove = written.keys.filter { windowKeys.contains($0) && current[$0] == nil }.sorted()
        return (write, remove)
    }

    static func encode(_ values: [Double]) -> String { values.map { String(Int($0.rounded())) }.joined(separator: "|") }

    static func dayKey(_ date: Date, calendar: Calendar = .app) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func weightKey(_ date: Date) -> String { "w-\(Int(date.timeIntervalSince1970))" }

    typealias OwnWeight = (key: String, date: Date, kg: Double)

    /// Merker einer geschriebenen Wiegung: Kennung und Zahl. Nur mit der Kennung bliebe nach einer Berichtigung (gleiche Uhrzeit,
    /// andere Zahl) für immer die alte Zahl in Health stehen.
    static func weightMark(_ weight: OwnWeight) -> String { weight.key + "|" + String(format: "%.2f", weight.kg) }

    /// Neue und berichtigte Wiegungen schreiben, Kennungen gelöschter entfernen. Merker aus früheren Fassungen (ohne Zahl)
    /// werden einmal neu geschrieben; Health ersetzt den Wert über die Kennung.
    static func weightDiff(own: [OwnWeight], written: Set<String>) -> (write: [OwnWeight], remove: [String]) {
        let keys: Set<String> = Set(own.map(\.key))
        let writtenKeys: Set<String> = Set(written.map { String($0.prefix { $0 != "|" }) })
        return (own.filter { !written.contains(weightMark($0)) }, writtenKeys.subtracting(keys).sorted())
    }

    /// Durchschnitt der Tage mit Schritten (Tage ohne Messung zählen nicht als 0).
    static func averageSteps(_ days: [Reading]) -> Double? {
        let counted = days.filter { $0.value > 0 }
        guard !counted.isEmpty else { return nil }
        return counted.reduce(0) { $0 + $1.value } / Double(counted.count)
    }
}

/// Die Verbindung zu HealthKit. Alle Aufrufe sind still: ohne Health oder ohne Erlaubnis kommt nichts zurück.
enum HealthBridge {
    static var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }
    private static let store = HKHealthStore()
    private static let syncPrefix = "gainplate."

    private static func quantity(_ id: HKQuantityTypeIdentifier) -> HKQuantityType? { HKObjectType.quantityType(forIdentifier: id) }
    private static var nutritionIDs: [HKQuantityTypeIdentifier] { [.dietaryEnergyConsumed, .dietaryProtein, .dietaryCarbohydrates, .dietaryFatTotal] }

    /// Fragt nach genau den Arten, die eingeschaltet sind. Apple zeigt die Abfrage nur für noch nicht gefragte Arten.
    static func requestAccess() async -> Bool {
        guard isAvailable else { return false }
        var read: Set<HKObjectType> = []
        var share: Set<HKSampleType> = []
        if HealthSettings.isOn(HealthSettings.readSteps), let t = quantity(.stepCount) { read.insert(t) }
        if HealthSettings.isOn(HealthSettings.readActiveEnergy), let t = quantity(.activeEnergyBurned) { read.insert(t) }
        if HealthSettings.isOn(HealthSettings.readWeight), let t = quantity(.bodyMass) { read.insert(t) }
        if HealthSettings.isOn(HealthSettings.readBodyFat), let t = quantity(.bodyFatPercentage) { read.insert(t) }
        // Paket P4: Trainings und Ernährung lesen (`HealthImport.swift`).
        read.formUnion(HealthImportBridge.readTypes())
        if HealthSettings.isOn(HealthSettings.writeWeight), let t = quantity(.bodyMass) { share.insert(t) }
        if HealthSettings.isOn(HealthSettings.writeNutrition) {
            for id in nutritionIDs { if let t = quantity(id) { share.insert(t) } }
        }
        guard !read.isEmpty || !share.isEmpty else { return true }
        do {
            try await store.requestAuthorization(toShare: share, read: read)
            return true
        } catch {
            return false
        }
    }

    // MARK: Lesen

    /// Werte einer Art seit einem Tag, ohne die von GainPlate selbst geschriebenen.
    static func samples(_ id: HKQuantityTypeIdentifier, unit: HKUnit, since: Date) async -> [HealthMerge.Reading] {
        guard isAvailable, let type = quantity(id) else { return [] }
        let range = HKQuery.predicateForSamples(withStart: since, end: Date(), options: [])
        let notOwn = NSCompoundPredicate(notPredicateWithSubpredicate: HKQuery.predicateForObjects(from: HKSource.default()))
        let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [range, notOwn])
        return await withCheckedContinuation { (continuation: CheckedContinuation<[HealthMerge.Reading], Never>) in
            let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: true)
            let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: [sort]) { _, samples, _ in
                let readings = (samples as? [HKQuantitySample] ?? []).map {
                    HealthMerge.Reading(date: $0.endDate, value: $0.quantity.doubleValue(for: unit))
                }
                continuation.resume(returning: readings)
            }
            store.execute(query)
        }
    }

    /// Schritte je Tag der letzten `days` Tage (Health rechnet doppelte Quellen wie iPhone und Uhr selbst heraus).
    static func dailySteps(days: Int, calendar: Calendar = .app) async -> [HealthMerge.Reading] {
        guard isAvailable, let type = quantity(.stepCount) else { return [] }
        let today = calendar.startOfDay(for: Date())
        guard let start = calendar.date(byAdding: .day, value: -(days - 1), to: today) else { return [] }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date(), options: [])
        return await withCheckedContinuation { (continuation: CheckedContinuation<[HealthMerge.Reading], Never>) in
            let query = HKStatisticsCollectionQuery(quantityType: type, quantitySamplePredicate: predicate,
                                                    options: .cumulativeSum, anchorDate: today,
                                                    intervalComponents: DateComponents(day: 1))
            query.initialResultsHandler = { _, collection, _ in
                var out: [HealthMerge.Reading] = []
                collection?.enumerateStatistics(from: start, to: Date()) { stats, _ in
                    let value = stats.sumQuantity()?.doubleValue(for: .count()) ?? 0
                    out.append(HealthMerge.Reading(date: stats.startDate, value: value))
                }
                continuation.resume(returning: out)
            }
            store.execute(query)
        }
    }

    /// GP-0116: Schritte eines Tages (Summe, Health rechnet doppelte Quellen selbst heraus); `nil` ohne Werte oder Erlaubnis.
    static func daySteps(on day: Date, calendar: Calendar = .app) async -> Double? {
        await daySum(.stepCount, unit: .count(), on: day, calendar: calendar)
    }

    /// GP-0116: aktive Energie eines Tages in kcal (Summe); `nil` ohne Werte oder Erlaubnis.
    static func dayActiveEnergy(on day: Date, calendar: Calendar = .app) async -> Double? {
        await daySum(.activeEnergyBurned, unit: .kilocalorie(), on: day, calendar: calendar)
    }

    private static func daySum(_ id: HKQuantityTypeIdentifier, unit: HKUnit, on day: Date, calendar: Calendar) async -> Double? {
        guard isAvailable, let type = quantity(id) else { return nil }
        let start = calendar.startOfDay(for: day)
        guard let end = calendar.date(byAdding: .day, value: 1, to: start) else { return nil }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        return await withCheckedContinuation { (continuation: CheckedContinuation<Double?, Never>) in
            let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, stats, _ in
                continuation.resume(returning: stats?.sumQuantity()?.doubleValue(for: unit))
            }
            store.execute(query)
        }
    }

    // MARK: Schreiben

    private static func save(_ objects: [HKObject]) async {
        guard !objects.isEmpty else { return }
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            store.save(objects) { _, _ in continuation.resume() }
        }
    }

    /// Löscht von GainPlate geschriebene Werte mit diesen Kennungen.
    private static func remove(syncIDs: [String], types: [HKQuantityType]) async {
        guard !syncIDs.isEmpty else { return }
        let predicate = HKQuery.predicateForObjects(withMetadataKey: HKMetadataKeySyncIdentifier, allowedValues: syncIDs)
        for type in types {
            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                store.deleteObjects(of: type, predicate: predicate) { _, _, _ in continuation.resume() }
            }
        }
    }

    /// Ein Wert mit fester Kennung: Schreibt GainPlate denselben Tag neu, ersetzt Health den alten Wert (höhere Version).
    private static func sample(_ id: HKQuantityTypeIdentifier, unit: HKUnit, value: Double, start: Date, end: Date, syncID: String) -> HKQuantitySample? {
        guard let type = quantity(id) else { return nil }
        let metadata: [String: Any] = [
            HKMetadataKeySyncIdentifier: syncID,
            HKMetadataKeySyncVersion: NSNumber(value: Int(Date().timeIntervalSince1970))
        ]
        return HKQuantitySample(type: type, quantity: HKQuantity(unit: unit, doubleValue: value), start: start, end: end, metadata: metadata)
    }

    /// Tagessummen der Ernährung schreiben und weggefallene Tage löschen.
    static func writeNutrition(write: [String: [Double]], remove: [String], calendar: Calendar = .app) async {
        var objects: [HKObject] = []
        let units: [HKUnit] = [.kilocalorie(), .gram(), .gram(), .gram()]
        for (key, values) in write {
            guard let start = date(fromKey: key, calendar: calendar),
                  let dayEnd = calendar.date(byAdding: .day, value: 1, to: start) else { continue }
            let end = min(dayEnd, max(Date(), start.addingTimeInterval(60)))
            for (index, id) in nutritionIDs.enumerated() where values[index] > 0 {
                if let s = sample(id, unit: units[index], value: values[index], start: start, end: end,
                                  syncID: syncPrefix + "day." + key + "." + id.rawValue) {
                    objects.append(s)
                }
            }
            // Ein Nährwert ist auf 0 gefallen: den alten Wert dieses Tages entfernen.
            let zeroIDs = nutritionIDs.enumerated().filter { values[$0.offset] <= 0 }.map { syncPrefix + "day." + key + "." + $0.element.rawValue }
            await self.remove(syncIDs: zeroIDs, types: nutritionIDs.compactMap(quantity))
        }
        await save(objects)
        let removeIDs = remove.flatMap { key in nutritionIDs.map { syncPrefix + "day." + key + "." + $0.rawValue } }
        await self.remove(syncIDs: removeIDs, types: nutritionIDs.compactMap(quantity))
    }

    /// Eigene Wiegungen schreiben, gelöschte aus Health nehmen.
    static func writeWeights(_ weights: [(key: String, date: Date, kg: Double)], remove: [String]) async {
        let objects: [HKObject] = weights.compactMap {
            sample(.bodyMass, unit: .gramUnit(with: .kilo), value: $0.kg, start: $0.date, end: $0.date, syncID: syncPrefix + $0.key)
        }
        await save(objects)
        if let type = quantity(.bodyMass) {
            await self.remove(syncIDs: remove.map { syncPrefix + $0 }, types: [type])
        }
    }

    static func date(fromKey key: String, calendar: Calendar = .app) -> Date? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }
}

/// Abgleich auf Wunsch oder beim Öffnen der App: übernimmt, was eingeschaltet ist, und schreibt, was eingeschaltet ist.
@MainActor
enum HealthSync {
    struct Result: Equatable {
        var weights = 0
        var bodyFat = 0
    }

    @discardableResult
    static func run(context: ModelContext) async -> Result {
        var result = Result()
        guard HealthBridge.isAvailable, HealthSettings.anyOn else { return result }
        let calendar = Calendar.app
        let importStart = calendar.date(byAdding: .day, value: -HealthMerge.importDays, to: calendar.startOfDay(for: .now)) ?? .now

        // Die eigenen Einträge immer erst nach dem Warten auf Health lesen: Läuft ein zweiter Abgleich daneben (Öffnen der App und
        // „Jetzt abgleichen“), käme sonst jede Wiegung doppelt, und eine inzwischen gelöschte würde noch angefasst.
        func storedWeights() -> [WeightEntry] {
            (try? context.fetch(FetchDescriptor<WeightEntry>(sortBy: [SortDescriptor(\.date)]))) ?? []
        }
        if HealthSettings.isOn(HealthSettings.readWeight) {
            let readings = await HealthBridge.samples(.bodyMass, unit: .gramUnit(with: .kilo), since: importStart)
            let weights: [WeightEntry] = storedWeights()
            let picked = HealthMerge.toImport(readings: readings,
                                              ownDays: weights.filter { $0.source.isEmpty }.map(\.date),
                                              importedDays: weights.filter { $0.source == "health" }.map(\.date),
                                              range: 30...250)
            for r in picked {
                let entry = WeightEntry(date: r.date, kg: (r.value * 10).rounded() / 10)
                entry.source = "health"
                context.insert(entry)
            }
            result.weights = picked.count
        }

        if HealthSettings.isOn(HealthSettings.readBodyFat) {
            let readings = await HealthBridge.samples(.bodyFatPercentage, unit: .percent(), since: importStart)
                .map { HealthMerge.Reading(date: $0.date, value: $0.value * 100) }
            let fats = (try? context.fetch(FetchDescriptor<BodyFatEntry>())) ?? []
            let picked = HealthMerge.toImport(readings: readings,
                                              ownDays: fats.filter { $0.source.isEmpty }.map(\.date),
                                              importedDays: fats.filter { $0.source == "health" }.map(\.date),
                                              range: BodyMath.bodyFatRange)
            for r in picked {
                context.insert(BodyFatEntry(date: r.date, percent: (r.value * 10).rounded() / 10, method: .other, source: "health"))
            }
            result.bodyFat = picked.count
        }
        try? context.save()
        // Paket P4: Trainings und Ernährung aus anderen Apps übernehmen (nur wenn eingeschaltet).
        await HealthImportSync.run(context: context)

        let defaults = UserDefaults.standard
        if HealthSettings.isOn(HealthSettings.writeNutrition) {
            let since = calendar.date(byAdding: .day, value: -(HealthMerge.writeDays - 1), to: calendar.startOfDay(for: .now)) ?? .now
            let meals = (try? context.fetch(FetchDescriptor<Meal>(predicate: #Predicate<Meal> { $0.date >= since }))) ?? []
            // Aus Health übernommene Tagessummen nie zurückschreiben (sonst stünden sie dort doppelt).
            let rows = meals.filter { !HealthImport.isImportedNutrition($0) }
                .map { (date: $0.date, kcal: $0.kcal, protein: $0.protein, carbs: $0.carbs, fat: $0.fat) }
            let current = HealthMerge.dayTotals(meals: rows, since: since)
            let written = (defaults.dictionary(forKey: HealthSettings.writtenDays) as? [String: String]) ?? [:]
            var window: Set<String> = []
            for offset in 0..<HealthMerge.writeDays {
                if let d = calendar.date(byAdding: .day, value: -offset, to: .now) { window.insert(HealthMerge.dayKey(d)) }
            }
            let change = HealthMerge.diff(current: current, written: written, windowKeys: window)
            await HealthBridge.writeNutrition(write: change.write, remove: change.remove)
            var updated = written.filter { window.contains($0.key) }
            for (key, values) in change.write { updated[key] = HealthMerge.encode(values) }
            for key in change.remove { updated[key] = nil }
            defaults.set(updated, forKey: HealthSettings.writtenDays)
        }

        if HealthSettings.isOn(HealthSettings.writeWeight) {
            // Nur eigene Wiegungen (übernommene stammen schon aus Health).
            let own: [HealthMerge.OwnWeight] = storedWeights().filter { $0.source.isEmpty }
                .map { (key: HealthMerge.weightKey($0.date), date: $0.date, kg: $0.kg) }
            let written = Set(defaults.stringArray(forKey: HealthSettings.writtenWeights) ?? [])
            let change = HealthMerge.weightDiff(own: own, written: written)
            await HealthBridge.writeWeights(change.write, remove: change.remove)
            defaults.set(own.map { HealthMerge.weightMark($0) }, forKey: HealthSettings.writtenWeights)
        }
        defaults.set(Date().timeIntervalSince1970, forKey: HealthSettings.lastSync)
        return result
    }
}
