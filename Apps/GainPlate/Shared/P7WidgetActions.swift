import Foundation
import PhotoCoreShared

// Paket P7 (Restliste Nr. 40): Knöpfe im Widget („Nochmal“, „+1 Glas“) über App Intents (iOS 17).
//
// Ein Knopf im Widget läuft im Widget, nicht in der App. Das Widget sieht nur die kleine Ablage der App-Gruppe, nicht
// das Tagebuch. Darum legt der Knopf einen kleinen Auftrag in der App-Gruppe ab (`WidgetAction`); die App übernimmt
// ihn beim nächsten Öffnen ins Tagebuch bzw. in die Wasser-Tabelle (`WidgetActionDrain` in der App). Bis dahin zählt das
// Widget den Auftrag selbst schon mit, damit die Zahl sofort stimmt. Geht nichts verloren, wenn die App nicht läuft:
// Der Auftrag bleibt liegen, bis sie öffnet. Nichts verlässt das iPhone.
//
// Diese Datei gehört zu App und Widget.

/// Die zuletzt eingetragene Mahlzeit, wie die App sie für den Knopf „Nochmal“ ablegt. Ohne Foto, nur Name und Werte.
struct WidgetLastMeal: Codable, Equatable {
    var id: String
    var name: String
    var kcal: Double
    var low: Double
    var high: Double
    var protein: Double
    var proteinLow: Double
    var proteinHigh: Double
    /// Ist eine Schätzung (Foto oder Text, nicht bestätigt): dann zählt das Widget mit Spanne und „ca.“.
    var estimated: Bool

    /// GP-0163: Was die App für „Nochmal“ in der App-Gruppe ablegen darf. Im Schutzfall und in der zahlenarmen Ansicht
    /// (`hidesName`) ohne Namen: Der Name kommt gar nicht erst in die Ablage, ein schon abgelegter wird beim Wechsel
    /// überschrieben. Der Knopf bleibt nutzbar, denn die App findet die Mahlzeit über die Kennung.
    /// GP-0164: Dann auch ohne kcal und Eiweiß (das Widget zeigt dort ohnehin keine Zahlen); nur die Kennung bleibt.
    static func storable(_ meal: WidgetLastMeal?, hidesName: Bool) -> WidgetLastMeal? {
        guard let meal else { return nil }
        guard hidesName else { return meal }
        return WidgetLastMeal(id: meal.id, name: "", kcal: 0, low: 0, high: 0, protein: 0, proteinLow: 0, proteinHigh: 0,
                              estimated: false)
    }
}

/// Ein Auftrag aus einem Widget-Knopf, der auf die App wartet.
struct WidgetAction: Codable, Equatable, Identifiable {
    enum Kind: String, Codable {
        /// „Nochmal“: letzte Mahlzeit noch einmal, mit der Uhrzeit des Tipps.
        case repeatLast
        /// „+1 Glas“.
        case water
    }

    var id: String
    var kind: Kind
    /// Bei `repeatLast`: Kennung der Mahlzeit.
    var refID: String?
    /// Bei `repeatLast`: die Werte zum Zeitpunkt des Tipps, damit das Widget bis zum Öffnen der App mitzählen kann.
    var meal: WidgetLastMeal?
    var date: Date

    init(id: String = UUID().uuidString, kind: Kind, refID: String? = nil, meal: WidgetLastMeal? = nil, date: Date = Date()) {
        self.id = id
        self.kind = kind
        self.refID = refID
        self.meal = meal
        self.date = date
    }
}

enum WidgetActionStore {
    /// Warteschlange der Aufträge (JSON). Schreibt das Widget, leert die App.
    static let queueKey = "gain.widget.p7.queue"
    /// Letzte Mahlzeit für „Nochmal“ (JSON). Schreibt die App.
    static let lastMealKey = "gain.widget.p7.lastMeal"
    /// 1 = Wasser ist eingeschaltet und darf gezeigt werden (nie im Schutzfall). Schreibt die App.
    static let waterOnKey = "gain.widget.p7.waterOn"
    /// Heutige Gläser laut App und der Tag dazu. Schreibt die App.
    static let glassesKey = "gain.widget.p7.glasses"
    static let glassesDayKey = "gain.widget.p7.glassesDay"

    /// Höchstens so viele wartende Aufträge (Schutz vor Dauertippen).
    static let maxQueue = 50
    /// Höchstens so viele Gläser je Tag (gleiche Grenze wie in der App).
    static let maxGlasses = 40
    /// Zweimal „Nochmal“ für dieselbe Mahlzeit innerhalb dieser Sekunden gilt als Doppeltipp und zählt einmal.
    static let repeatDebounce: TimeInterval = 20

    static var allKeys: [String] { [queueKey, lastMealKey, waterOnKey, glassesKey, glassesDayKey] }

    /// Ablage der App-Gruppe. Das Widget schreibt die Warteschlange direkt hinein und nicht über `SharedSnapshot`, damit
    /// ein Tipp nach Mitternacht nicht den Zeitstempel der Tageswerte erneuert (sonst sähen alte Werte wie heutige aus).
    static var groupDefaults: UserDefaults? { UserDefaults(suiteName: GainWidget.appGroup) }

    // MARK: Warteschlange

    static func queue(_ defaults: UserDefaults?) -> [WidgetAction] {
        guard let data = defaults?.string(forKey: queueKey)?.data(using: .utf8) else { return [] }
        return (try? JSONDecoder().decode([WidgetAction].self, from: data)) ?? []
    }

    static func writeQueue(_ actions: [WidgetAction], to defaults: UserDefaults?) {
        guard let defaults else { return }
        if actions.isEmpty {
            defaults.removeObject(forKey: queueKey)
            return
        }
        let json: String? = (try? JSONEncoder().encode(actions)).flatMap { String(data: $0, encoding: .utf8) }
        defaults.set(json, forKey: queueKey)
    }

    /// Reine Regel: Wird der Auftrag angenommen? Gibt die neue Warteschlange zurück oder nil (abgelehnt).
    static func accepting(_ action: WidgetAction, into queue: [WidgetAction], storedGlassesToday: Int = 0,
                          now: Date = Date(), calendar: Calendar = .current) -> [WidgetAction]? {
        guard queue.count < maxQueue else { return nil }
        switch action.kind {
        case .repeatLast:
            guard let ref = action.refID, !ref.isEmpty else { return nil }
            let doubleTap: Bool = queue.contains { other in
                other.kind == .repeatLast && other.refID == ref && abs(other.date.timeIntervalSince(action.date)) < repeatDebounce
            }
            guard !doubleTap else { return nil }
        case .water:
            let pending: Int = queue.filter { $0.kind == .water && calendar.isDate($0.date, inSameDayAs: now) }.count
            guard storedGlassesToday + pending < maxGlasses else { return nil }
        }
        return queue + [action]
    }

    /// „Nochmal“ aus dem Widget ablegen. Nur, wenn die Mahlzeit noch die abgelegte letzte ist (sonst nichts).
    @discardableResult
    static func enqueueRepeat(mealID: String, defaults: UserDefaults?, now: Date = Date()) -> Bool {
        guard let last = lastMeal(defaults), last.id == mealID else { return false }
        let action = WidgetAction(kind: .repeatLast, refID: mealID, meal: last, date: now)
        guard let next = accepting(action, into: queue(defaults), now: now) else { return false }
        writeQueue(next, to: defaults)
        return true
    }

    /// „+1 Glas“ aus dem Widget ablegen. Nur, wenn Wasser eingeschaltet ist.
    @discardableResult
    static func enqueueWater(defaults: UserDefaults?, now: Date = Date(), calendar: Calendar = .current) -> Bool {
        guard waterOn(defaults) else { return false }
        let action = WidgetAction(kind: .water, date: now)
        let stored: Int = storedGlasses(defaults, now: now, calendar: calendar)
        guard let next = accepting(action, into: queue(defaults), storedGlassesToday: stored, now: now, calendar: calendar) else {
            return false
        }
        writeQueue(next, to: defaults)
        return true
    }

    /// Erledigte Aufträge entfernen. Liest die Schlange neu, damit ein Tipp, der gerade dazukam, liegen bleibt.
    static func remove(ids: Set<String>, from defaults: UserDefaults?) {
        guard !ids.isEmpty else { return }
        writeQueue(queue(defaults).filter { !ids.contains($0.id) }, to: defaults)
    }

    // MARK: Werte der App

    static func writeLastMeal(_ meal: WidgetLastMeal?, to store: SharedSnapshot) {
        let json: String? = meal.flatMap { try? JSONEncoder().encode($0) }.flatMap { String(data: $0, encoding: .utf8) }
        store.update { s in s.set(json, for: lastMealKey) }
    }

    static func lastMeal(_ defaults: UserDefaults?) -> WidgetLastMeal? {
        guard let data = defaults?.string(forKey: lastMealKey)?.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(WidgetLastMeal.self, from: data)
    }

    static func writeWater(on: Bool, glasses: Int, to store: SharedSnapshot, now: Date = Date()) {
        store.update { s in
            s.set(Int(on ? 1 : 0), for: waterOnKey)
            s.set(Int(max(glasses, 0)), for: glassesKey)
            s.set(Optional(now), for: glassesDayKey)
        }
    }

    /// Fehlt der Merker (ältere App), gilt: kein Wasser im Widget.
    static func waterOn(_ defaults: UserDefaults?) -> Bool {
        (defaults?.object(forKey: waterOnKey) as? Int ?? 0) == 1
    }

    /// Gläser laut App, nur wenn von heute.
    static func storedGlasses(_ defaults: UserDefaults?, now: Date = Date(), calendar: Calendar = .current) -> Int {
        guard let day = defaults?.object(forKey: glassesDayKey) as? Date, calendar.isDate(day, inSameDayAs: now) else { return 0 }
        return max(defaults?.object(forKey: glassesKey) as? Int ?? 0, 0)
    }

    // MARK: Was das Widget zeigt

    /// Gläser heute: Stand der App plus wartende „+1 Glas“ von heute.
    static func shownGlasses(stored: Int, pending: [WidgetAction], now: Date = Date(), calendar: Calendar = .current) -> Int {
        let open: Int = pending.filter { $0.kind == .water && calendar.isDate($0.date, inSameDayAs: now) }.count
        return min(max(stored, 0) + open, maxGlasses)
    }

    /// Tageswerte mit den wartenden „Nochmal“ von heute, damit die Zahl im Widget gleich nach dem Tipp stimmt.
    /// Eine wiederholte Schätzung bleibt eine Schätzung (Spanne und „ca.“).
    static func valuesWithPending(_ values: GainWidgetValues, pending: [WidgetAction], now: Date = Date(),
                                  calendar: Calendar = .current) -> GainWidgetValues {
        var out: GainWidgetValues = values
        for action in pending where action.kind == .repeatLast && calendar.isDate(action.date, inSameDayAs: now) {
            guard let meal = action.meal else { continue }
            let low: Double = meal.estimated ? meal.low : meal.kcal
            let high: Double = meal.estimated ? meal.high : meal.kcal
            let proteinLow: Double = meal.estimated ? meal.proteinLow : meal.protein
            let proteinHigh: Double = meal.estimated ? meal.proteinHigh : meal.protein
            out.eaten += meal.kcal
            out.low += low
            out.high += high
            out.protein += meal.protein
            out.proteinLow += proteinLow
            out.proteinHigh += proteinHigh
            out.hasEstimates = out.hasEstimates || meal.estimated
        }
        return out
    }

    /// Ein „Nochmal“ wartet seit höchstens zwei Minuten: Das Widget sagt kurz, dass es vorgemerkt ist.
    static func recentRepeat(_ pending: [WidgetAction], now: Date = Date()) -> Bool {
        pending.contains { $0.kind == .repeatLast && now.timeIntervalSince($0.date) >= 0 && now.timeIntervalSince($0.date) < 120 }
    }

    /// Nach „Alle Daten löschen“.
    static func clear(_ defaults: UserDefaults?) {
        for key in allKeys { defaults?.removeObject(forKey: key) }
    }
}
