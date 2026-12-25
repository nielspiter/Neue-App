import SwiftUI
import SwiftData
import PhotoCore

@main
struct RasenratApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        let demo = Bundle.main.url(forResource: "DemoLawn", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { answers, next in
                    LawnPlanView(answers: answers, onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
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
        let year = Calendar.current.component(.year, from: .now)
        badges.evaluate("season", when: marks.filter { $0.key.hasSuffix("-\(year)") }.count >= 6)
    }
}

/// Erinnerungen an den Pflegekalender (lokal auf dem iPhone).
enum CareReminders {
    static let storageKey = "rasen.reminders"

    static var isOn: Bool { UserDefaults.standard.bool(forKey: storageKey) }

    /// Plant für jede Aufgabe eine Erinnerung zum Beginn ihres nächsten Monats.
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
                guard let date = CareCalendar.nextReminderDate(for: task) else { continue }
                await Reminders.scheduleOnce(id: Self.id(task.id), at: date, title: T(task.titleKey), body: T(task.detailKey))
            }
        }
    }

    static func cancelAll() {
        Reminders.cancel(allTaskIDs.map { Self.id($0) })
    }

    static let allTaskIDs = ["mower_service", "soil_test", "first_mow", "feed_spring", "weeds_dig", "feed_summer", "water",
                             "feed_autumn", "leaves", "last_mow", "winter_rest", "scarify", "overseed", "aerate", "nematodes", "shade_cut"]

    private static func id(_ taskID: String) -> String { "rasen.care.\(taskID)" }
}
