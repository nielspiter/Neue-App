import Foundation
import SwiftData

// Paket P7 (Restliste Nr. 39 und 40): Essen per Sprache und Wasser von der Apple Watch, Knöpfe im Widget.
// Reine Regeln ohne Ansicht, damit sie getestet werden können (`Tests/P7DeviceTests.swift`). Alles bleibt auf dem
// iPhone; ins Netz geht ein diktierter Text erst, wenn man auf dem iPhone „Schätzen“ nutzt, genau wie getippter Text.

// MARK: - Diktat von der Uhr (Nr. 39)

/// Eine auf der Uhr diktierte Beschreibung, die auf das Blatt „Eintragen“ wartet.
struct WatchVoiceNote: Codable, Equatable {
    var id: String
    var text: String
    var date: Date
}

/// Wartende Diktate. Das Blatt „Eintragen“ öffnet sich damit beim Reiter „Foto · Text“, der Text steht im Feld
/// „Beschreiben“ und wird wie getippter Text geschätzt und eingetragen. Liegt nur in den App-Einstellungen des iPhones.
enum WatchVoiceInbox {
    static let storageKey = "gain.p7.voiceInbox"
    /// Höchstens so viele wartende Diktate.
    static let maxNotes = 10
    /// Ältere Diktate verfallen (sie passen dann nicht mehr zur Uhrzeit des Essens).
    static let maxAge: TimeInterval = 36 * 3600

    static func notes(_ defaults: UserDefaults = .standard, now: Date = .now) -> [WatchVoiceNote] {
        guard let data = defaults.data(forKey: storageKey) else { return [] }
        let all: [WatchVoiceNote] = (try? JSONDecoder().decode([WatchVoiceNote].self, from: data)) ?? []
        return all.filter { now.timeIntervalSince($0.date) < maxAge }
    }

    private static func write(_ notes: [WatchVoiceNote], _ defaults: UserDefaults) {
        if notes.isEmpty {
            defaults.removeObject(forKey: storageKey)
        } else {
            defaults.set(try? JSONEncoder().encode(notes), forKey: storageKey)
        }
    }

    /// Diktat ablegen (jede Kennung nur einmal, die jüngsten `maxNotes`).
    static func add(_ note: WatchVoiceNote, defaults: UserDefaults = .standard, now: Date = .now) {
        var all: [WatchVoiceNote] = notes(defaults, now: now)
        guard !all.contains(where: { $0.id == note.id }) else { return }
        all.append(note)
        write(Array(all.suffix(maxNotes)), defaults)
    }

    /// Ältestes wartendes Diktat ansehen, ohne es zu entnehmen.
    static func peek(_ defaults: UserDefaults = .standard, now: Date = .now) -> WatchVoiceNote? {
        notes(defaults, now: now).first
    }

    /// Ältestes wartendes Diktat entnehmen (das Feld „Beschreiben“ übernimmt es).
    static func take(_ defaults: UserDefaults = .standard, now: Date = .now) -> WatchVoiceNote? {
        var all: [WatchVoiceNote] = notes(defaults, now: now)
        guard !all.isEmpty else {
            defaults.removeObject(forKey: storageKey)
            return nil
        }
        let first: WatchVoiceNote = all.removeFirst()
        write(all, defaults)
        return first
    }

    static func hasPending(_ defaults: UserDefaults = .standard, now: Date = .now) -> Bool {
        !notes(defaults, now: now).isEmpty
    }

    static func clear(_ defaults: UserDefaults = .standard) { defaults.removeObject(forKey: storageKey) }
}

// MARK: - Wasser von der Uhr (Nr. 39)

/// Gläser von der Uhr zählen gleich beim Empfang (Wasser liegt in den App-Einstellungen, nicht im Tagebuch, darum geht
/// das auch, wenn GainPlate im Hintergrund ist). Jede Kennung zählt einmal; die gezählten Kennungen von heute gehen mit
/// den Tageswerten zurück an die Uhr (`WatchDaySnapshot.countedWaterIDs`).
enum WatchWaterLog {
    static let countedKey = "gain.p7.watchWaterIDs"
    static let countedDayKey = "gain.p7.watchWaterDay"

    /// Gezählte Kennungen von heute.
    static func countedIDs(_ defaults: UserDefaults = .standard, now: Date = .now, calendar: Calendar = .app) -> [String] {
        guard let day = defaults.object(forKey: countedDayKey) as? Date, calendar.isDate(day, inSameDayAs: now) else { return [] }
        return defaults.stringArray(forKey: countedKey) ?? []
    }

    /// Ein Glas von der Uhr zählen. Nur wenn Wasser eingeschaltet ist, nur einmal je Kennung, nur für heute.
    @discardableResult
    static func count(_ entry: WatchEntry, defaults: UserDefaults = .standard, now: Date = .now,
                      calendar: Calendar = .app) -> Bool {
        guard entry.kind == .water, entry.isPlausible else { return false }
        guard ProtectionDefaults.bool(EverydaySettings.waterOnKey, default: EverydaySettings.waterOn, defaults: defaults) else {
            return false
        }
        // Ein Glas von gestern (Uhr war lange getrennt) zählt an seinem Tag, ohne die Liste von heute zu ändern.
        let log = EverydayLog(defaults: defaults, calendar: calendar)
        guard calendar.isDate(entry.date, inSameDayAs: now) else {
            log.addGlass(Int(entry.value.rounded()), on: entry.date)
            return true
        }
        var ids: [String] = countedIDs(defaults, now: now, calendar: calendar)
        guard !ids.contains(entry.id) else { return false }
        log.addGlass(Int(entry.value.rounded()), on: entry.date)
        ids.append(entry.id)
        defaults.set(Array(ids.suffix(WatchDaySnapshot.maxGlasses * 2)), forKey: countedKey)
        defaults.set(now, forKey: countedDayKey)
        return true
    }

    static func clear(_ defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: countedKey)
        defaults.removeObject(forKey: countedDayKey)
    }
}

// MARK: - Widget-Knöpfe übernehmen (Nr. 40)

extension WidgetLastMeal {
    /// Werte einer gespeicherten Mahlzeit für den Knopf „Nochmal“ (ohne Foto).
    init(meal: Meal) {
        let kcalSpan = meal.kcalSpan
        let proteinSpan = meal.proteinSpan
        self.init(id: meal.id.uuidString, name: meal.name, kcal: meal.kcal.rounded(), low: kcalSpan.low.rounded(),
                  high: kcalSpan.high.rounded(), protein: meal.protein.rounded(), proteinLow: proteinSpan.low.rounded(),
                  proteinHigh: proteinSpan.high.rounded(), estimated: meal.isEstimate)
    }

    /// Letzte eingetragene Mahlzeit (ohne Tagessummen), bis zu sieben Tage zurück; sonst keine.
    static func latest(in meals: [Meal], now: Date = .now) -> WidgetLastMeal? {
        let since: Date = now.addingTimeInterval(-7 * 24 * 3600)
        let candidates = meals.filter { !$0.isDaySummary && $0.date <= now && $0.date >= since }
        guard let last = candidates.max(by: { $0.date < $1.date }) else { return nil }
        return WidgetLastMeal(meal: last)
    }
}

/// Reine Regel: Was wird aus einem Widget-Auftrag?
enum WidgetActionApplier {
    enum Result {
        case meal(Meal)
        case water(Date)
        case skip
    }

    static func apply(_ action: WidgetAction, meals: [Meal], waterOn: Bool) -> Result {
        switch action.kind {
        case .repeatLast:
            guard let ref = action.refID, let meal = meals.first(where: { $0.id.uuidString == ref }) else { return .skip }
            // Herkunft, Spanne und Bestätigung wandern mit (`Meal.repeated`), wie „Nochmal“ auf „Heute“ und der Uhr.
            return .meal(meal.repeated(at: action.date))
        case .water:
            return waterOn ? .water(action.date) : .skip
        }
    }
}

/// Wartende Widget-Aufträge ins Tagebuch und in die Wasser-Tabelle übernehmen (beim Öffnen der App).
enum WidgetActionDrain {
    /// Gibt die Zahl der übernommenen Aufträge zurück.
    @discardableResult
    static func drain(into context: ModelContext, group: UserDefaults? = WidgetActionStore.groupDefaults,
                      defaults: UserDefaults = .standard, now: Date = .now) -> Int {
        let pending: [WidgetAction] = WidgetActionStore.queue(group)
        guard !pending.isEmpty else { return 0 }
        let oldest: Date = min(pending.map(\.date).min() ?? now, now)
        let since: Date = oldest.addingTimeInterval(-14 * 24 * 3600)
        let meals: [Meal] = (try? context.fetch(FetchDescriptor<Meal>(predicate: #Predicate<Meal> { $0.date >= since }))) ?? []
        let waterOn: Bool = ProtectionDefaults.bool(EverydaySettings.waterOnKey, default: EverydaySettings.waterOn, defaults: defaults)
        let log = EverydayLog(defaults: defaults)
        var done: Set<String> = []
        var water: Set<String> = []
        var held: [String] = []
        var applied = 0
        for action in pending {
            done.insert(action.id)
            // „Nochmal“ zu einer Mahlzeit, die inzwischen eine Tagessumme ersetzt hat: Ihre Werte liegen noch bei der Summe.
            var known: [Meal] = meals
            if action.kind == .repeatLast, let ref = action.refID, !known.contains(where: { $0.id.uuidString == ref }) {
                known += HeldMeals.replaced(ref, in: context)
            }
            switch WidgetActionApplier.apply(action, meals: known, waterOn: waterOn) {
            case .meal(let meal):
                // Tag mit Summe oder „Nichts gegessen“: nie still dazuzählen, sondern aufheben und auf „Heute“ fragen.
                if let id = HeldMeals.holdIfNeeded(meal, in: context) { held.append(id) } else { context.insert(meal) }
                applied += 1
            case .water(let date):
                log.addGlass(1, on: date)
                water.insert(action.id)
                applied += 1
            case .skip:
                break
            }
        }
        // Misslingt das Speichern, bleiben die Mahlzeiten in der Warteschlange; gezähltes Wasser nicht (sonst doppelt).
        guard Z2SaveGuard.attempt({ try context.save() }, cleanUp: { context.rollback() }) == .saved else {
            WidgetActionStore.remove(ids: water, from: group)
            return water.count
        }
        HeldMeals.remember(held, defaults: defaults)
        WidgetActionStore.remove(ids: done, from: group)
        return applied
    }
}

// MARK: - Was Uhr und Widget über Wasser wissen dürfen

enum P7Water {
    /// Wasser eingeschaltet und laut Schutzprüfung sichtbar (im Schutzfall nie, wie „Wasser“ auf „Heute“).
    static func allowed(waterOn: Bool, _ state: GateState) -> Bool {
        waterOn && ProtectionGate.shows(.waterSteps, state)
    }
}

extension WatchDaySnapshot {
    /// Paket P7: Wasser für die Uhr dazulegen. Nicht erlaubt (aus oder Schutzfall): kein Wasser, keine Zahl.
    /// GP-0164: zahlenarm „+1 Glas“ ohne Gläserzahl, darum geht die Zahl dann gar nicht erst zur Uhr.
    func withWater(allowed: Bool, glasses: Int, countedIDs: [String]) -> WatchDaySnapshot {
        var out: WatchDaySnapshot = self
        let count: Bool = allowed && showsGlassCount
        out.waterOn = allowed
        out.glasses = count ? max(glasses, 0) : 0
        out.countedWaterIDs = count ? countedIDs : []
        return out
    }

    /// GP-0163: Zahlen in den Komplikationen nach derselben Regel wie der Sperrbildschirm des iPhones
    /// (`ProtectionGate.lockScreenNumbers`): nur nach Wahl, nie zahlenarm oder im Schutzfall.
    func withLockNumbers(stored: Bool, gate: GateState) -> WatchDaySnapshot {
        var out: WatchDaySnapshot = self
        out.lockNumbers = ProtectionGate.lockScreenNumbers(stored: stored, gate)
        return out
    }
}

/// Heutige Gläser und die schon gezählten Uhr-Gläser, wie `DeviceSync` sie an Uhr und Widget weitergibt.
struct P7WaterState: Equatable {
    var glasses: Int = 0
    var countedIDs: [String] = []

    static func current(_ defaults: UserDefaults = .standard, now: Date = .now) -> P7WaterState {
        P7WaterState(glasses: EverydayLog(defaults: defaults).glasses(on: now),
                     countedIDs: WatchWaterLog.countedIDs(defaults, now: now))
    }
}

/// Nur für Bildschirmfotos (`-p7VoiceShot YES`): ein Beispiel-Diktat von der Uhr, ohne Schätzung im Netz.
enum P7Shots {
    static var voice: Bool { UserDefaults.standard.string(forKey: "p7VoiceShot") != nil }

    static func seedVoiceIfRequested() {
        guard voice, !WatchVoiceInbox.hasPending() else { return }
        WatchVoiceInbox.add(WatchVoiceNote(id: "p7-shot", text: T("p7.voice.shotText"), date: .now))
    }
}
