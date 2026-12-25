import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct RezeptheftApp: App {
    @State private var core: CoreServices
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLanguage.key) private var language = ""
    /// Zählt „Alle Daten löschen“: danach beginnt die Oberfläche frisch.
    @AppStorage(AppReset.generationKey) private var generation = 0

    init() {
        AppLanguage.syncCore()
        UNUserNotificationCenter.current().delegate = NotificationPresenter.shared
        let services = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
        // Die App zeigt ihre eigene Seite `PlusView` (RootView); auch `-showPaywall YES` landet dort.
        services.isPaywallPresented = false
        _core = State(initialValue: services)
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in AppRecipe.apply(answers) },
                plan: { _, next in ReadyView(onContinue: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.onboardingHero, AnyView(WelcomeShelf()))
            .environment(\.locale, AppLanguage.locale)
            .id("\(language)-\(generation)")
            .onChange(of: language, initial: true) { _, _ in
                AppLanguage.syncCore()
                core.paywall = AppRecipe.paywall
            }
        }
        .modelContainer(for: [SavedRecipe.self, Cookbook.self, PlanEntry.self, ShoppingExtra.self, ShoppingCheck.self, PantryStaple.self, ShoppingRecipe.self])
    }
}
