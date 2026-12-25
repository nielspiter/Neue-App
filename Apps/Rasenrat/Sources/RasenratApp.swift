import SwiftUI
import SwiftData
import PhotoCore

@main
struct RasenratApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        AppRoot.prepareForShots()
        FirstUse.markIfNeeded()
        let demo = DemoPhoto.resultJSON
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            AppRoot()
                .environment(core)
                .environment(badges)
                .environment(\.theme, AppRecipe.theme)
                .environment(\.locale, AppLocale.current)
                // Auch der Foto-Ablauf des Kerns zeigt diese Bezahlseite.
                .environment(\.paywallPage, { close in AnyView(RasenPaywall(onClose: close)) })
        }
        .modelContainer(for: [LawnCheck.self, CareMark.self, DiaryEntry.self])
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

    /// Plant für jedes Zeitfenster einer Aufgabe eine Erinnerung zu dessen Beginn.
    static func schedule(_ tasks: [CareTask]) {
        let defaults = UserDefaults.standard
        // Bei automatischen Bildschirmfotos keine Mitteilungs-Abfrage.
        guard !defaults.bool(forKey: "shotScan"), !defaults.bool(forKey: "seedDemo") else { return }
        Task {
            guard await Reminders.requestPermission() else {
                await MainActor.run { UserDefaults.standard.set(false, forKey: Self.storageKey) }
                return
            }
            Self.cancelAll()
            for task in tasks {
                for (window, date) in CareCalendar.reminderDates(for: task, after: Heute.now).enumerated() {
                    await Reminders.scheduleOnce(id: Self.id(task.id, window: window), at: date, title: T(task.titleKey), body: T(task.detailKey))
                }
            }
        }
    }

    static func cancelAll() {
        Reminders.cancel(allTaskIDs.flatMap { task in (0..<3).map { Self.id(task, window: $0) } })
    }

    static let allTaskIDs = ["mower_service", "soil_test", "first_mow", "feed_spring", "weeds_dig", "feed_summer", "water",
                             "feed_autumn", "leaves", "last_mow", "winter_rest", "scarify", "overseed", "aerate", "nematodes", "shade_cut"]

    private static func id(_ taskID: String, window: Int) -> String {
        window == 0 ? "rasen.care.\(taskID)" : "rasen.care.\(taskID).\(window)"
    }
}
