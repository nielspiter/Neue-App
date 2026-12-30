import Foundation
import SwiftData
#if canImport(WatchConnectivity)
import WatchConnectivity
#endif

/// Verbindung zur eigenen Apple Watch (Zeilen 188–193 des Abgleichs). Ohne Server: WatchConnectivity spricht nur mit der
/// gekoppelten Uhr. Das iPhone schickt die Tageswerte (`WatchDaySnapshot`), die Uhr schickt Einträge zurück
/// (`WatchEntry`), die das iPhone als Mahlzeit oder Wiegung speichert. Ohne Uhr passiert nichts.
///
/// Einträge von der Uhr kommen im Hintergrund an. Sie werden zuerst in einer kleinen Warteschlange auf dem iPhone
/// abgelegt (UserDefaults) und beim nächsten Erscheinen der App gespeichert, damit nichts verloren geht.
final class WatchLink: NSObject {
    static let shared = WatchLink()
    static let didReceive = Notification.Name("gain.watch.didReceive")
    static let queueKey = "gain.watch.queue"
    static let handledKey = "gain.watch.handled"

    private var lastSent: Data?
    private var waiting: WatchDaySnapshot?

    private override init() { super.init() }

    /// Einmal beim Start: Verbindung aufnehmen, falls dieses Gerät eine Uhr haben kann.
    func activate() {
        #if canImport(WatchConnectivity)
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        if session.delegate == nil { session.delegate = self }
        if session.activationState != .activated { session.activate() }
        #endif
    }

    /// Neueste Tageswerte an die Uhr. Gleiche Werte werden nicht doppelt geschickt. Ohne gekoppelte Uhr mit
    /// installierter GainPlate-App geht nichts weg.
    func send(_ snapshot: WatchDaySnapshot) {
        #if canImport(WatchConnectivity)
        guard WCSession.isSupported() else { return }
        let session = WCSession.default
        guard session.activationState == .activated else {
            waiting = snapshot
            activate()
            return
        }
        guard session.isPaired, session.isWatchAppInstalled else { return }
        let data = snapshot.encoded()
        guard data != lastSent else { return }
        do {
            try session.updateApplicationContext(snapshot.context)
            lastSent = data
        } catch {
            // Uhr gerade nicht bereit: beim nächsten Wechsel der Werte erneut.
        }
        #endif
    }

    // MARK: Warteschlange der Uhr-Einträge

    /// Eintrag von der Uhr merken (läuft im Hintergrund).
    func enqueue(_ entry: WatchEntry, defaults: UserDefaults = .standard) {
        var pending = Self.queue(defaults)
        guard !pending.contains(where: { $0.id == entry.id }) else { return }
        pending.append(entry)
        defaults.set(try? JSONEncoder().encode(pending), forKey: Self.queueKey)
    }

    static func queue(_ defaults: UserDefaults = .standard) -> [WatchEntry] {
        guard let data = defaults.data(forKey: queueKey) else { return [] }
        return (try? JSONDecoder().decode([WatchEntry].self, from: data)) ?? []
    }

    /// Alle wartenden Einträge speichern. Jede Kennung nur einmal (die Uhr kann bei Verbindungsabbruch doppelt senden).
    /// Gibt die Zahl der gespeicherten Einträge zurück.
    @discardableResult
    static func drain(into context: ModelContext, defaults: UserDefaults = .standard) -> Int {
        let pending = Self.queue(defaults)
        guard !pending.isEmpty else { return 0 }
        let handledBefore: [String] = defaults.stringArray(forKey: handledKey) ?? []
        var handled: [String] = handledBefore
        let favorites = (try? context.fetch(FetchDescriptor<FavoriteMeal>())) ?? []
        let calendar = Calendar.app
        // Die Uhr kann vor Mitternacht senden und das iPhone erst am nächsten Tag geöffnet werden: darum ab dem Vortag des
        // ältesten wartenden Eintrags suchen, nicht nur unter den Mahlzeiten von heute. Die Kennung bestimmt die Mahlzeit.
        let earliest: Date = min(pending.map(\.date).min() ?? .now, .now)
        let earliestDay: Date = calendar.startOfDay(for: earliest)
        let start: Date = calendar.date(byAdding: .day, value: -1, to: earliestDay) ?? earliestDay
        let todayMeals = (try? context.fetch(FetchDescriptor<Meal>(predicate: #Predicate<Meal> { $0.date >= start }))) ?? []
        var saved = 0
        var held: [String] = []
        // Was sich beim nächsten Versuch nicht noch einmal übernehmen lässt (Wasser, Diktat), gilt auch dann als erledigt, wenn
        // das Speichern der Einträge misslingt.
        var handledAnyway: [String] = handledBefore
        for entry in pending where !handled.contains(entry.id) {
            handled.append(entry.id)
            // „Nochmal“ zu einer Mahlzeit, die inzwischen eine Tagessumme ersetzt hat: Ihre Werte liegen noch bei der Summe.
            var known: [Meal] = todayMeals
            if entry.kind == .repeatMeal, let ref = entry.refID, !known.contains(where: { $0.id.uuidString == ref }) {
                known += HeldMeals.replaced(ref, in: context)
            }
            switch WatchEntryApplier.apply(entry, favorites: favorites, todayMeals: known) {
            case .meal(let meal):
                // Tag mit Summe oder „Nichts gegessen“: nie still dazuzählen, sondern aufheben und auf „Heute“ fragen.
                if let id = HeldMeals.holdIfNeeded(meal, in: context) { held.append(id) } else { context.insert(meal) }
                saved += 1
            case .weight(let weight):
                context.insert(weight)
                saved += 1
            case .water:
                // Paket P7: Gläser zählen schon beim Empfang (`WatchWaterLog`); hier nur, falls eines in der Schlange lag.
                if WatchWaterLog.count(entry, defaults: defaults) { saved += 1 }
                handledAnyway.append(entry.id)
            case .voice(let note):
                // Paket P7: Diktat wartet aufs Blatt „Eintragen“; geschätzt wird erst dort, wie getippter Text.
                WatchVoiceInbox.add(note, defaults: defaults)
                handledAnyway.append(entry.id)
                saved += 1
            case .skip:
                break
            }
        }
        // Misslingt das Speichern, bleiben die Einträge in der Warteschlange und kommen beim nächsten Öffnen dran.
        guard Z2SaveGuard.attempt({ try context.save() }, cleanUp: { context.rollback() }) == .saved else {
            defaults.set(Array(handledAnyway.suffix(200)), forKey: handledKey)
            return 0
        }
        HeldMeals.remember(held, defaults: defaults)
        defaults.set(Array(handled.suffix(200)), forKey: handledKey)
        defaults.removeObject(forKey: queueKey)
        return saved
    }

    /// Nach „Alle Daten löschen“.
    static func clear(_ defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: queueKey)
        defaults.removeObject(forKey: handledKey)
        HeldMeals.clear(defaults)
        // Paket P7: wartende Diktate und gezählte Uhr-Gläser.
        WatchVoiceInbox.clear(defaults)
        WatchWaterLog.clear(defaults)
    }
}

#if canImport(WatchConnectivity)
extension WatchLink: WCSessionDelegate {
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        guard activationState == .activated, let snapshot = waiting else { return }
        DispatchQueue.main.async {
            self.waiting = nil
            self.send(snapshot)
        }
    }

    func sessionDidBecomeInactive(_ session: WCSession) {}

    /// Uhr gewechselt: mit der neuen Uhr weitermachen.
    func sessionDidDeactivate(_ session: WCSession) {
        lastSent = nil
        session.activate()
    }

    func sessionWatchStateDidChange(_ session: WCSession) {
        lastSent = nil
    }

    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        guard let entry = WatchEntry.from(userInfo: userInfo) else { return }
        DispatchQueue.main.async {
            // Paket P7: ein Glas Wasser gleich zählen (nur App-Einstellungen, kein Tagebuch), auch im Hintergrund.
            if entry.kind == .water {
                WatchWaterLog.count(entry)
                NotificationCenter.default.post(name: WatchLink.didReceive, object: nil)
                return
            }
            self.enqueue(entry)
            NotificationCenter.default.post(name: WatchLink.didReceive, object: nil)
        }
    }
}
#endif

/// Reine Regel: Was wird aus einem Uhr-Eintrag? Ohne Ansicht, damit die Tests sie festhalten.
enum WatchEntryApplier {
    enum Result {
        case meal(Meal)
        case weight(WeightEntry)
        /// Paket P7: ein Glas Wasser (gezählt über `WatchWaterLog`).
        case water
        /// Paket P7: diktierte Beschreibung für das Feld „Beschreiben“.
        case voice(WatchVoiceNote)
        case skip
    }

    static func apply(_ entry: WatchEntry, favorites: [FavoriteMeal], todayMeals: [Meal]) -> Result {
        guard entry.isPlausible else { return .skip }
        switch entry.kind {
        case .quickKcal:
            // Eigene Zahl wie „Eigene Werte“ im Blatt „Eintragen“: sicher gezählt, keine Schätzung.
            return .meal(Meal(date: entry.date, name: T("devsync.watchQuickName"), kcal: entry.value.rounded(), protein: 0, origin: .own))
        case .weight:
            return .weight(WeightEntry(date: entry.date, kg: (entry.value * 10).rounded() / 10))
        case .favorite:
            guard let favorite = favorites.first(where: { $0.key == entry.refID }) else { return .skip }
            return .meal(favorite.booking(date: entry.date).scaled(by: entry.factor))
        case .repeatMeal:
            guard let meal = todayMeals.first(where: { $0.id.uuidString == entry.refID }) else { return .skip }
            return .meal(meal.repeated(at: entry.date).scaled(by: entry.factor))
        case .water:
            return .water
        case .voiceText:
            let text: String = WatchEntry.cleanedText(entry.text ?? "")
            guard !text.isEmpty else { return .skip }
            return .voice(WatchVoiceNote(id: entry.id, text: text, date: entry.date))
        }
    }
}

extension Meal {
    /// Portion ändern (½, 1½, 2 …): alle Werte und Spannen mal Faktor. Herkunft und Bestätigung bleiben.
    func scaled(by factor: Double) -> Meal {
        guard factor != 1, factor > 0 else { return self }
        kcal = (kcal * factor).rounded()
        protein = (protein * factor * 10).rounded() / 10
        carbs = (carbs * factor * 10).rounded() / 10
        fat = (fat * factor * 10).rounded() / 10
        kcalLow = (kcalLow * factor).rounded()
        kcalHigh = (kcalHigh * factor).rounded()
        proteinLow = (proteinLow * factor * 10).rounded() / 10
        proteinHigh = (proteinHigh * factor * 10).rounded() / 10
        amount = (amount * factor * 10).rounded() / 10
        itemsData = try? JSONEncoder().encode(items.map { $0.scaled(by: factor) })
        let micros = self.micros
        if !micros.isEmpty { self.micros = micros.mapValues { $0 * factor } }
        return self
    }
}

extension WatchDaySnapshot {
    /// Tageswerte für die Uhr aus denselben Quellen wie Widget und „Heute“. Im Schutzfall ohne Ziel und ohne Restzahl;
    /// bei Essstörung ohne letzte Wiegung als Zahl. GP-0164: zahlenarm oder Schutzfall nur Kennung und Uhrzeit je
    /// Mahlzeit (`dataSparse()`).
    static func make(todayMeals: [Meal], favorites: [FavoriteMeal], weights: [WeightEntry], plan: GainPlan?,
                     gate: GateState? = nil, now: Date = .now, calendar: Calendar = .app) -> WatchDaySnapshot {
        let protection = Protection(plan: plan)
        // Zentrale Schutzprüfung (F5): zahlenarm oder Schutzfall → die Uhr zeigt keine Zahlen, kein Gewicht.
        let gateState: GateState = gate ?? GateState.current(plan: plan)
        let numberFree: Bool = !ProtectionGate.showsNumbers(.watch, gateState)
        // Gleiche Regel wie Widget, Siri und Mitteilungen (G-31).
        let calm = CareRules.widgetCalm(state: CareState(plan: plan))
        let targets = DayTargets.make(plan: plan, on: now, calendar: calendar)
        let span = todayMeals.kcalSpan
        let protein = todayMeals.proteinSpan
        let totals = todayMeals.totals
        let lastWeight = protection.hasEDCaution || numberFree ? nil : weights.max(by: { $0.date < $1.date })?.kg
        let meals = todayMeals.sorted { $0.date < $1.date }.suffix(30).map { meal -> WatchMeal in
            let s = meal.kcalSpan
            return WatchMeal(id: meal.id.uuidString, name: meal.name, date: meal.date, kcal: meal.kcal.rounded(),
                             low: s.low.rounded(), high: s.high.rounded())
        }
        let favs = favorites.sorted { ($0.sortOrder, $0.created) < ($1.sortOrder, $1.created) }.prefix(12).map { f -> WatchFavorite in
            let estimated = (f.source == Meal.Origin.photo.rawValue || f.source == Meal.Origin.text.rawValue) && !f.confirmed
            let low = estimated && f.kcalHigh > f.kcalLow && f.kcalLow > 0 ? f.kcalLow : f.kcal
            let high = estimated && f.kcalHigh > f.kcalLow && f.kcalLow > 0 ? f.kcalHigh : f.kcal
            return WatchFavorite(id: f.key, name: f.name, kcal: f.kcal.rounded(), low: low.rounded(), high: high.rounded(),
                                 protein: f.protein.rounded())
        }
        // GP-0164: Im Schutzfall und zahlenarm nur, was die Uhr zeigt (keine kcal, keine Summen, keine Namen).
        return WatchDaySnapshot(
            day: calendar.startOfDay(for: now),
            kcal: totals.kcal.rounded(), kcalLow: span.low.rounded(), kcalHigh: span.high.rounded(),
            estimated: todayMeals.hasEstimates,
            protein: totals.protein.rounded(), proteinLow: protein.low.rounded(), proteinHigh: protein.high.rounded(),
            kcalTarget: calm ? 0 : targets.kcal.rounded(), proteinTarget: calm ? 0 : targets.protein.rounded(),
            calm: calm, massUnit: Units.symbol(Units.mass), energyUnit: Units.symbol(Units.energy),
            lastWeightKg: lastWeight, meals: Array(meals), favorites: Array(favs), numberFree: numberFree
        ).dataSparse()
    }
}
