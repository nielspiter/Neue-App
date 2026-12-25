import SwiftUI
import SwiftData
import UIKit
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
        #if DEBUG
        Self.useShotDay()
        #endif
        AppLanguage.syncCore()
        UNUserNotificationCenter.current().delegate = NotificationPresenter.shared
        let services = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
        // Die App zeigt ihre eigene Seite `PlusView` (RootView); auch `-showPaywall YES` landet dort.
        services.isPaywallPresented = false
        _core = State(initialValue: services)
        // Große Titel der Navigationsleiste wie alle Titel der App: halbfett statt fett.
        let title = UIFontMetrics(forTextStyle: .largeTitle).scaledFont(for: .systemFont(ofSize: 34, weight: .semibold), maximumPointSize: 46)
        UINavigationBar.appearance().largeTitleTextAttributes = [.font: title, .kern: -0.7]
    }

    #if DEBUG
    /// Bildschirmfotos an einem festen Tag (`-shotDay 2027-01-15`): Datum und Beispielplan passen dann immer zusammen.
    /// Nur vorgemerkt (`register`), nicht gespeichert.
    private static func useShotDay() {
        let defaults = UserDefaults.standard
        guard let day = defaults.string(forKey: "shotDay").flatMap({ DayKey.date($0) }) else { return }
        let today = Calendar.current.startOfDay(for: Date())
        guard let days = Calendar.current.dateComponents([.day], from: today, to: day).day else { return }
        defaults.register(defaults: ["qaDateOffset": days])
    }
    #endif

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
            .environment(\.onboardingHero, AnyView(BeispielBild(ratio: 0.6)))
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
