import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct PfotencheckApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        let demo = Bundle.main.url(forResource: "DemoCheck", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { answers, next in
                    PetSetupView(answers: answers, onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
        }
        .modelContainer(for: [Pet.self, HealthCheck.self])
    }
}

/// Abzeichen. Belohnt Vorsorge und Nachkontrolle, nie "viele Probleme".
@MainActor
enum Achievements {
    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let checks = (try? context.fetch(FetchDescriptor<HealthCheck>())) ?? []
        let pets = (try? context.fetch(FetchDescriptor<Pet>())) ?? []
        badges.evaluate("first_check", when: !checks.isEmpty)
        badges.evaluate("follow_up", when: checks.contains { $0.followUpDone })
        let allRound = pets.contains { pet in Set(checks.filter { $0.petID == pet.id }.map(\.areaRaw)).count >= 4 }
        badges.evaluate("all_round", when: allRound)
        badges.evaluate("checkup", when: pets.contains { pet in
            guard let last = pet.lastCheckup else { return false }
            return last > pet.createdAt.addingTimeInterval(-60)
        })
        badges.evaluate("checks_10", when: checks.count >= 10)
        badges.evaluate("family", when: pets.count >= 2)
    }
}

/// Einmalige Erinnerung an ein Kontrollfoto (lokal auf dem iPhone).
enum FollowUpReminder {
    static func schedule(for check: HealthCheck) {
        guard let date = check.followUpDate, date > .now else { return }
        let body = T("rem.followup", check.petName.isEmpty ? T("pet.yours") : check.petName, T("area.\(check.areaRaw)"))
        let identifier = id(check)
        var parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        parts.hour = 18
        Task {
            guard await Reminders.requestPermission() else { return }
            let content = UNMutableNotificationContent()
            content.title = "Pfotencheck"
            content.body = body
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
            try? await UNUserNotificationCenter.current().add(
                UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            )
        }
    }

    static func cancel(for check: HealthCheck) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id(check)])
    }

    private static func id(_ check: HealthCheck) -> String { "pfote.followup.\(check.id.uuidString)" }
}
