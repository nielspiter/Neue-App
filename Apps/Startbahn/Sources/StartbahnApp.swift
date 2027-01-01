import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

/// Zeigt eine Erinnerung auch, wenn die App gerade offen ist. Ohne das verschluckt iOS sie.
final class AlertPresenter: NSObject, UNUserNotificationCenterDelegate {
    static let shared = AlertPresenter()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}

@main
struct StartbahnApp: App {
    @State private var core = Kasse.dienste(CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall))
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""

    init() { UNUserNotificationCenter.current().delegate = AlertPresenter.shared }

    var body: some Scene {
        WindowGroup {
            AppWurzel {
                CoreRoot(
                    questions: [],
                    finishTitle: T("q.finish"),
                    onAnswers: { _ in },
                    plan: { _, next in Color.clear.onAppear(perform: next) },
                    main: { RootView() }
                )
            }
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            .id(language)
            .onChange(of: language) { _, _ in
                core.paywall = AppRecipe.paywall
            }
            #if DEBUG
            .task { await ShotTime.markVisible() }
            #endif
        }
        // Bildschirmfotos (`-shotStage`) beginnen jedes Mal leer und im Speicher; sonst liegt alles auf dem iPhone.
        .modelContainer(for: [Flight.self], inMemory: UserDefaults.standard.object(forKey: "shotStage") != nil)
    }
}

/// Einstellungen der App (nur lokal).
enum Prefs {
    static let remindersKey = "flug.reminders"
    static let appearanceKey = "flug.appearance"

    /// Alles, was diese App und ihr Kern in den Einstellungen ablegen und was „Alle Daten löschen“ entfernt.
    static let erased = [AppLang.key, remindersKey, appearanceKey, DemoData.seededKey, DemoData.cleanedKey, HeldEntry.key, LookVariant.storageKey,
                         "core.positiveMoments", "core.reviewAskedVersion", "core.firstOfferShown",
                         "core.onboarding.answers", "core.onboarding.index", "core.stage", "core.aiConsent.service"]
    /// Bleibt mit Absicht: der Testzugang (nur TestFlight), er steht wie ein Abo für den Zugang.
    static let kept = ["core.devUnlock"]

    /// „Alle Daten löschen“: alles wieder wie am ersten Tag.
    static func reset(_ defaults: UserDefaults = .standard) {
        for key in erased { defaults.removeObject(forKey: key) }
    }
}

/// Navigation zwischen den Reitern.
@MainActor
@Observable
final class AppNav {
    enum Tab: String, CaseIterable { case flights, add, rights, logbook, me }
    var tab: Tab = .flights
    /// Vom leeren Start: „Neu“ öffnet gleich den Scanner.
    var scan = false
    /// Vom leeren Logbuch: „Neu“ öffnet mit gestern unter „Datum“.
    var past = false
    /// Unter „Neu“ schon getippt, aber noch nicht weiter: bleibt beim Wechsel des Reiters. Heute ist `nil`, damit nach Mitternacht nicht gestern steht.
    var typedNumber = ""
    var typedDay: Date?
    /// Eben gelöscht, mit „Rückgängig“ über der Leiste.
    var removal: Removal?
    /// Flug, der im Rechte-Reiter geöffnet werden soll.
    var rightsFlight: UUID?
    /// Mitteilungen sind in den iPhone-Einstellungen aus, obwohl Erinnerungen gebraucht werden.
    var remindersDenied = false
    /// Nur für Bildschirmfotos: Das verlangte Blatt ist wirklich aufgegangen.
    var sheetSeen = false
}

/// Mitteilungen des iPhones hinter einer kleinen Schnittstelle, damit Tests Frage und Planung mitzählen können.
protocol ReminderCenter: Sendable {
    func promise() async -> Reminders.Promise
    func ask() async -> Bool
    func schedule(id: String, at date: Date, title: String, body: String) async
    func removePending(prefix: String) async
}

struct SystemReminderCenter: ReminderCenter {
    func promise() async -> Reminders.Promise { await Reminders.promise() }
    func ask() async -> Bool { await Reminders.requestPermission() }
    func schedule(id: String, at date: Date, title: String, body: String) async {
        guard let trigger = Self.trigger(for: date) else { return }
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
    }
    /// Ein fester Zeitpunkt, keine Uhrzeit: Sonst käme die Erinnerung an den Rückflug nach der Landung in einer anderen Zeitzone um Stunden falsch.
    static func trigger(for date: Date, now: Date = .now) -> UNTimeIntervalNotificationTrigger? {
        let seconds = date.timeIntervalSince(now)
        return seconds > 0 ? UNTimeIntervalNotificationTrigger(timeInterval: seconds, repeats: false) : nil
    }
    func removePending(prefix: String) async {
        let ids = await UNUserNotificationCenter.current().pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        Reminders.cancel(ids)
    }
}

/// Lokale Erinnerungen (SOLL.md P4): Check-in (24 h) und 3 h vor Abflug. Alles bleibt auf dem iPhone.
enum ReminderPlanner {
    static let prefix = "flug."

    /// Ergebnis der Planung: ob Mitteilungen gerade fehlen, damit die App darauf hinweisen kann.
    enum Outcome: Equatable { case planned(Int), off, denied }

    /// Alles neu planen. Mit Plus und einem eigenen kommenden Flug fragt die App beim ersten Mal nach der Erlaubnis.
    @MainActor
    @discardableResult
    static func refresh(flights: [Flight], hasAccess: Bool, center: ReminderCenter = SystemReminderCenter(), now: Date = .now) async -> Outcome {
        let items = plans(flights: flights, now: now)
        // Immer nur eine Planung zugleich, in der Reihenfolge der Änderungen: Sonst trüge eine ältere, die noch läuft, die Erinnerung an einen
        // eben gelöschten Flug wieder ein.
        let before = last
        let task = Task { @MainActor in
            _ = await before?.value
            return await schedule(items, hasAccess: hasAccess, center: center)
        }
        last = task
        return await task.value
    }

    @MainActor private static var last: Task<Outcome, Never>?

    @MainActor
    private static func schedule(_ items: [Item], hasAccess: Bool, center: ReminderCenter) async -> Outcome {
        await center.removePending(prefix: prefix)
        guard hasAccess, !items.isEmpty, UserDefaults.standard.object(forKey: Prefs.remindersKey) as? Bool ?? true else { return .off }
        switch await center.promise() {
        case .sure: break
        case .ifAllowed: guard await center.ask() else { return .denied }
        case .none: return .denied
        }
        for plan in items { await center.schedule(id: plan.id, at: plan.date, title: plan.title, body: plan.body) }
        return .planned(items.count)
    }

    struct Item: Equatable {
        let id: String
        let date: Date
        let title: String
        let body: String
    }

    /// Welche Erinnerungen gelten (ohne Seiteneffekte, testbar). Nur eigene, kommende Flüge, in denen man sitzen wird: nicht annulliert, nicht ohne einen abgeflogen,
    /// nicht verpasst, nicht vom Ersatz mit abgedeckt, nicht schon weg, bevor man dort ankommt; nichts in der Vergangenheit.
    static func plans(flights: [Flight], now: Date = .now) -> [Item] {
        var out: [Item] = []
        let journey = Journey(flights)
        for f in journey.taken where !f.isSample && !f.isGrounded && !f.isMissed && journey.tooLate[f.uuid] == nil && f.departure > now {
            let key = f.uuid.uuidString
            let tz = f.originAirport?.timeZone
            let title = "\(f.displayNumber) · \(f.origin) → \(f.destination)"
            let checkin = f.departure.addingTimeInterval(-24 * 3600)
            let soon = f.departure.addingTimeInterval(-3 * 3600)
            if checkin > now {
                out.append(Item(id: prefix + "checkin." + key, date: checkin, title: title, body: T("remind.checkin")))
            }
            if soon > now {
                let gate = f.gate.isEmpty ? "" : "\u{00A0}· " + T("detail.gate") + " " + f.gate
                out.append(Item(id: prefix + "soon." + key, date: soon, title: title,
                                body: T("remind.soon", f.departure.clock(in: tz)) + gate))
            }
        }
        return out
    }
}
