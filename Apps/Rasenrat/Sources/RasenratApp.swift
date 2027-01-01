import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct RasenratApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        AppRoot.prepareForShots()
        FirstUse.markIfNeeded()
        // Das Beispiel gibt es nur für automatische Bildschirmfotos. Ohne Adresse des KI-Dienstes sagt die App sonst ehrlich,
        // dass es gerade nicht geht (`core.error.notConfigured`); nichts wird verschickt, gespeichert oder gezählt.
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: DemoPhoto.shotResult()))
    }

    var body: some Scene {
        WindowGroup {
            AppRoot()
                .smallShot()
                .environment(core)
                .environment(\.calendar, TextLanguage.calendar)
                .environment(badges)
                .environment(\.theme, AppRecipe.theme)
                .environment(\.locale, AppLocale.current)
                // Auch der Foto-Ablauf des Kerns zeigt diese Bezahlseite.
                .environment(\.paywallPage, { close in AnyView(RasenPaywall(onClose: close)) })
        }
        .modelContainer(for: [LawnCheck.self, CareMark.self, DiaryEntry.self])
    }
}

private extension View {
    /// Nur für Bildschirmfotos im Testbau: die App im Maß eines kleinen iPhones (375 mal 667 Punkte).
    @ViewBuilder func smallShot() -> some View {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "shotSmall") {
            safeAreaInset(edge: .top, spacing: 0) { Color.clear.frame(height: 20) }
                .frame(width: 375, height: 667)
                .clipped()
                .border(Color.gray)
        } else {
            self
        }
        #else
        self
        #endif
    }
}

/// Ist die App gerade offen, zeigt iOS eine fällige Mitteilung nur, wenn die App es ausdrücklich will. Sonst ginge die Erinnerung verloren.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    /// Die Mitteilungszentrale hält ihren Delegaten nicht fest.
    static let shared = OpenAppReminders()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}

/// Abzeichen. Belohnt Pflege und Fortschritt.
@MainActor
enum Achievements {
    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let checks = (try? context.fetch(FetchDescriptor<LawnCheck>())) ?? []
        let marks = (try? context.fetch(FetchDescriptor<CareMark>())) ?? []
        badges.evaluate("first_check", when: checks.contains { $0.countsForTraits })
        badges.evaluate("first_weed", when: checks.contains { !($0.analysis?.weeds.isEmpty ?? true) })
        badges.evaluate("first_task", when: !marks.isEmpty)
        badges.evaluate("spot", when: Spots.names(checks).contains { Spots.checks($0, in: checks).count >= 2 })
        badges.evaluate("all_good", when: checks.contains { $0.countsForTraits && ($0.analysis?.traits.allGood ?? false) })
        let year = Heute.year
        badges.evaluate("season", when: marks.filter { $0.key.hasSuffix("-\(year)") && !PrepWork.isPrep($0.key) }.count >= 6)
    }
}

/// Erinnerungen an den Pflegekalender (lokal auf dem iPhone).
enum CareReminders {
    static let storageKey = "rasen.reminders"

    static var isOn: Bool { UserDefaults.standard.bool(forKey: storageKey) }

    /// Eine geplante Mitteilung.
    struct Planned: Equatable {
        let id: String
        let date: Date
        let titleKey: String
        let bodyKey: String
        /// Hinweise am Schritt (`StepNotes`), wie überall sonst.
        var notes: [String] = []

        var body: String { ([T(bodyKey)] + notes).joined(separator: " ") }
    }

    /// Je Zeitfenster die nächsten zwei Termine, erledigte ausgelassen. Neu geplant wird bei jedem Start und jeder Änderung,
    /// so hören die Erinnerungen nicht nach einem Jahr auf. iOS nimmt höchstens 64 Mitteilungen an.
    static func plan(_ tasks: [CareTask], done: Set<String>, after now: Date, calendar: Calendar = TextLanguage.calendar,
                     notes: (CareTask) -> [String]) -> [Planned] {
        var result: [Planned] = []
        for task in tasks where !task.isFindingOnly {
            for (window, first) in CareCalendar.reminderDates(for: task, after: now, calendar: calendar).enumerated() {
                for turn in 0..<2 {
                    guard let date = calendar.date(byAdding: .year, value: turn, to: first) else { continue }
                    let day = calendar.dateComponents([.year, .month], from: date)
                    guard let year = day.year, let month = day.month,
                          !CareCalendar.isDone(task, marks: done, year: year, month: month) else { continue }
                    result.append(Planned(id: id(task.id, window: window, turn: turn), date: date, titleKey: task.titleKey, bodyKey: task.detailKey,
                                          notes: notes(task)))
                }
            }
        }
        return Array(result.sorted { $0.date < $1.date }.prefix(limit))
    }

    static let limit = 60

    /// Bei automatischen Bildschirmfotos keine Mitteilungs-Abfrage.
    private static var isShot: Bool {
        UserDefaults.standard.bool(forKey: "shotScan") || UserDefaults.standard.bool(forKey: "seedDemo")
    }

    /// Schalter eingeschaltet: um Erlaubnis fragen und planen. `false` = Mitteilungen sind nicht erlaubt.
    static func turnOn(_ items: [Planned]) async -> Bool {
        guard !isShot else { return true }
        guard await Reminders.requestPermission() else { return false }
        await submit(items)
        return true
    }

    /// Beim Start und nach jeder Änderung an Plan, Haken oder Angaben. Fragt nie nach der Erlaubnis; ist sie weg, steht der Schalter auf aus.
    static func refresh(_ items: [Planned]) async {
        guard isOn, !isShot else { return }
        switch await Reminders.promise() {
        case .sure: break
        // Die Frage nach der Erlaubnis steht gerade offen (`turnOn`).
        case .ifAllowed: return
        case .none:
            UserDefaults.standard.set(false, forKey: storageKey)
            cancelAll()
            return
        }
        await submit(items)
    }

    private static func submit(_ items: [Planned]) async {
        cancelAll()
        for item in items {
            guard !Task.isCancelled, isOn else { return }
            await Reminders.scheduleOnce(id: item.id, at: item.date, title: T(item.titleKey), body: item.body)
        }
    }

    static func cancelAll() {
        Reminders.cancel(allTaskIDs.flatMap { task in (0..<3).flatMap { window in (0..<2).map { id(task, window: window, turn: $0) } } })
    }

    static let allTaskIDs = ["mower_service", "soil_test", "first_mow", "feed_spring", "weeds_dig", "feed_summer", "water",
                             "feed_autumn", "leaves", "last_mow", "winter_rest", "scarify", "overseed", "aerate", "nematodes", "shade_cut"]

    private static func id(_ taskID: String, window: Int, turn: Int) -> String {
        "rasen.care.\(taskID)" + (window == 0 ? "" : ".\(window)") + (turn == 0 ? "" : ".next")
    }
}
