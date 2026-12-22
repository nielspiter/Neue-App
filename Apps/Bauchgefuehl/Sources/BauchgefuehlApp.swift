import SwiftUI
import SwiftData
import PhotoCore

@main
struct BauchgefuehlApp: App {
    @State private var core: CoreServices
    @State private var badges: BadgeStore
    @AppStorage(AppLanguage.storageKey) private var language = AppLanguage.system.rawValue

    init() {
        Pregnancy.migrate()
        ScreenshotSupport.prepareDefaults()
        // Geteilte PDF-Dateien vom letzten Mal wegräumen.
        ReportBuilder.cleanUp()
        _core = State(initialValue: Self.services())
        _badges = State(initialValue: BadgeStore(badges: AppRecipe.badges))
    }

    @MainActor private static func services() -> CoreServices {
        let demo = Bundle.main.url(forResource: "DemoCheck", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        return CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo)
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { _, next in DueDateSetupPage(onDone: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLanguage.locale)
            // Sprachwechsel wirkt sofort: Die Dienste entstehen neu, weil der Kern seine Texte beim Anlegen bekommt.
            .id(ObjectIdentifier(core))
            .onChange(of: language) { _, _ in
                core = Self.services()
                badges = BadgeStore(badges: AppRecipe.badges)
                Task { await SupplementLog.refreshText() }
            }
        }
        .modelContainer(for: [FoodCheck.self, CaffeineEntry.self, KickSession.self, Contraction.self, HealthValue.self,
                              SymptomLog.self, Appointment.self, ListItem.self, BumpPhoto.self])
    }
}

/// Abzeichen. Belohnt Nachschauen und Vorsorge, nie "viel essen" oder "wenig essen".
@MainActor
enum Achievements {
    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let checks = (try? context.fetch(FetchDescriptor<FoodCheck>())) ?? []
        let caffeine = (try? context.fetch(FetchDescriptor<CaffeineEntry>())) ?? []
        badges.evaluate("first_check", when: !checks.isEmpty)
        badges.evaluate("label_reader", when: checks.contains { $0.analysis?.photoKind == "label" || $0.analysis?.photoKind == "packaged" })
        badges.evaluate("checks_10", when: checks.count >= 10)
        let streak = SupplementLog.streak()
        badges.evaluate("supplement_7", when: streak.best >= 7)
        badges.evaluate("supplement_30", when: streak.best >= 30)
        badges.evaluate("caffeine_calm", when: Caffeine.calmDays(caffeine) >= 7)
    }
}
