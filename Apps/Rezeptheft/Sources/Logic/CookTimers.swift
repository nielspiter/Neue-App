import AudioToolbox
import Foundation
import Observation
import UserNotifications
import PhotoCore

/// Küchentimer: laufen weiter, wenn der Kochmodus geschlossen, die App verlassen oder das iPhone gesperrt ist.
/// Der Stand liegt nur auf dem iPhone (UserDefaults); ist die Zeit um, meldet sich eine Mitteilung mit Ton.
@MainActor
@Observable
final class CookTimers {
    static let shared = CookTimers()
    nonisolated static let storageKey = "cook.timers"

    /// Ein laufender oder angehaltener Countdown.
    struct Item: Codable, Equatable, Identifiable, Sendable {
        var id = UUID()
        /// Zeitangabe aus dem Schritt („18 Minuten“).
        var label: String
        var recipeID: UUID
        var recipeTitle: String
        var servings: Int
        /// Läuft: Endzeit. Angehalten: nil.
        var end: Date?
        /// Angehalten: Restsekunden.
        var paused: Int
        /// Gesamtdauer (für den Ring).
        var total: Int
        /// Schon gemeldet, dass die Zeit um ist.
        var alerted = false
        /// Schritt (ab 0) und Stelle im Schritt, aus der die Zeit stammt. Fehlt bei älteren gespeicherten Timern.
        var step: Int?
        var spot: Int?

        func remaining(at now: Date) -> Int {
            guard let end else { return paused }
            return max(0, Int(end.timeIntervalSince(now).rounded(.up)))
        }

        /// Anteil der Zeit, der noch bleibt (0…1, für den Ring).
        func share(at now: Date) -> Double {
            min(1, max(0, Double(remaining(at: now)) / Double(max(1, total))))
        }

        func isFinished(at now: Date) -> Bool { end != nil && remaining(at: now) == 0 }

        var notificationID: String { "cook.timer." + id.uuidString }

        mutating func toggle(at now: Date) {
            if end != nil {
                paused = remaining(at: now)
                end = nil
            } else {
                end = now.addingTimeInterval(TimeInterval(paused))
            }
        }

        /// Eine Minute dazu; ein abgelaufener Timer läuft ab jetzt noch eine Minute.
        mutating func addMinute(at now: Date) {
            if let running = end {
                end = max(running, now).addingTimeInterval(60)
            } else {
                paused += 60
            }
            total += 60
            alerted = false
        }
    }

    private(set) var items: [Item] = []
    /// Uhrzeit der letzten Aktualisierung (zweimal je Sekunde, solange etwas läuft).
    private(set) var now = Date()
    /// Mitteilungen sind nicht erlaubt: Der Ton kommt dann nur bei offener App (Hinweis im Kochmodus).
    private(set) var silent = false

    @ObservationIgnored private var loop: Task<Void, Never>?
    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        items = Self.load(defaults: defaults, now: Date())
        if !items.isEmpty {
            startLoop()
            Task { silent = !(await Reminders.isAuthorized()) }
        }
    }

    /// Gespeicherte Timer; seit über einer Stunde abgelaufene werden nicht mehr gezeigt.
    nonisolated static func load(defaults: UserDefaults, now: Date) -> [Item] {
        guard let data = defaults.data(forKey: storageKey),
              let list = try? JSONDecoder().decode([Item].self, from: data) else { return [] }
        return list.filter { item in item.end.map { now.timeIntervalSince($0) < 3600 } ?? true }
    }

    /// Zeiten eines Schritts, für die noch kein Timer läuft, mit ihrer Stelle im Schritt. Zwei Schritte mit „10 Minuten“ sind zwei Timer.
    nonisolated static func startable(_ times: [StepTime], step: Int, recipeID: UUID, items: [Item]) -> [(spot: Int, time: StepTime)] {
        let own = items.filter { $0.recipeID == recipeID }
        return times.enumerated().filter { pair in
            !own.contains { $0.label == pair.element.text && ($0.step == nil || ($0.step == step && $0.spot == pair.offset)) }
        }.map { (spot: $0.offset, time: $0.element) }
    }

    /// „10 Minuten · Schritt 3“ für die Mitteilung.
    nonisolated static func title(_ item: Item) -> String {
        item.step.map { item.label + " · " + T("cook.timer.step", $0 + 1) } ?? item.label
    }

    /// `elapsed`: schon vergangene Sekunden (nur Bildschirmfotos).
    func start(_ time: StepTime, recipe: SavedRecipe, servings: Int, step: Int? = nil, spot: Int? = nil, notify: Bool = true, elapsed: Int = 0) {
        now = Date()
        let left = max(0, time.seconds - elapsed)
        let item = Item(label: time.text, recipeID: recipe.id, recipeTitle: recipe.title, servings: servings,
                        end: now.addingTimeInterval(TimeInterval(left)), paused: left, total: max(1, time.seconds),
                        step: step, spot: spot)
        items.append(item)
        save()
        startLoop()
        guard notify else { return }
        Task {
            // Erst jetzt fragen: Der Timer ist der Grund für die Mitteilung.
            let allowed = await Reminders.requestPermission()
            silent = !allowed
            if allowed { await schedule(item.id) }
        }
    }

    func toggle(_ id: UUID) {
        change(id) { $0.toggle(at: Date()) }
    }

    func addMinute(_ id: UUID) {
        change(id) { $0.addMinute(at: Date()) }
    }

    func stop(_ id: UUID) {
        guard let item = items.first(where: { $0.id == id }) else { return }
        cancel(item)
        items.removeAll { $0.id == id }
        save()
    }

    /// Timer eines gelöschten Rezepts beenden.
    func stopAll(recipeID: UUID) {
        items.filter { $0.recipeID == recipeID }.forEach { stop($0.id) }
    }

    func stopAll() {
        items.forEach { cancel($0) }
        items = []
        save()
    }

    private func change(_ id: UUID, _ edit: (inout Item) -> Void) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        now = Date()
        cancel(items[index])
        edit(&items[index])
        save()
        startLoop()
        Task { await schedule(id) }
    }

    private func cancel(_ item: Item) {
        Reminders.cancel([item.notificationID])
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [item.notificationID])
    }

    private func schedule(_ id: UUID) async {
        guard let item = items.first(where: { $0.id == id }), let end = item.end else { return }
        await Reminders.scheduleOnce(id: item.notificationID, at: end, title: T("cook.timer.done"),
                                     body: T("cook.timer.note", Self.title(item), item.recipeTitle))
        // Zwischenzeitlich angehalten oder beendet: nicht mehr melden.
        if items.first(where: { $0.id == id })?.end != end { Reminders.cancel([item.notificationID]) }
    }

    private func save() {
        if items.isEmpty { defaults.removeObject(forKey: Self.storageKey) }
        else if let data = try? JSONEncoder().encode(items) { defaults.set(data, forKey: Self.storageKey) }
    }

    private func startLoop() {
        guard loop == nil else { return }
        loop = Task { [weak self] in
            while !Task.isCancelled {
                guard let self, self.tick() else { break }
                try? await Task.sleep(nanoseconds: 500_000_000)
            }
            self?.loop = nil
        }
    }

    /// Aktualisiert die Uhr und meldet Abgelaufenes einmal. `false`, wenn nichts mehr läuft.
    private func tick() -> Bool {
        now = Date()
        var changed = false
        for index in items.indices where !items[index].alerted && items[index].isFinished(at: now) {
            items[index].alerted = true
            changed = true
            Haptics.warning()
            // Mit Erlaubnis bringt die Mitteilung den Ton mit, sonst spielt ihn die offene App.
            if silent { AudioServicesPlayAlertSound(1005) }
        }
        if changed { save() }
        return items.contains { $0.end != nil && !$0.alerted }
    }
}

/// Zeigt Mitteilungen auch bei offener App (Timer ist um, während man auf der Einkaufsliste ist).
final class NotificationPresenter: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationPresenter()

    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}

/// „Alle Daten löschen“: Einstellungen, Merker und Timer. Rezepte, Plan und Listen löscht das Profil aus dem Speicher.
enum AppReset {
    /// Alles, was die App selbst in den Einstellungen ablegt. Nicht dabei: der Zähler der Gratis-Importe (`ImportAllowance.key`),
    /// sonst wäre Löschen ein Weg um die Grenze; der Löschen-Hinweis im Profil sagt das.
    static let keys = [
        Prefs.householdKey, Prefs.unitsKey, Prefs.sourceKey, Prefs.mealsKey, AppLanguage.key, CookProgress.key, CookTimers.storageKey,
        RecipeSort.storageKey, Aisle.overridesKey, "aisle.order", "shop.grouping", "home.clipboard.handled", "rezeptheft.firstOfferShown", "welcome.seen",
        LookVariant.storageKey
    ]

    /// Zählt die Löschungen; ein neuer Wert baut die Oberfläche frisch auf (keine alten Antworten im Fragebogen).
    static let generationKey = "app.generation"

    static func clearDefaults(_ defaults: UserDefaults = .standard, inbox: SharedInbox = SharedInbox()) {
        keys.forEach { defaults.removeObject(forKey: $0) }
        // Geteilte Links, die noch auf das Einlesen warten.
        inbox.clear()
    }
}
