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

    /// Eigene erste Seite vor den Fragen des Kerns; `core.stage` 0 = Einstieg noch nicht durchlaufen.
    @AppStorage(WillkommenView.seenKey) private var welcomed = false
    @AppStorage("core.stage") private var stage = 0

    init() {
        #if DEBUG
        Self.useShotDay()
        Self.useShotWelcome()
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

    /// Bildschirmfotos: `-shotWelcome YES` zeigt die erste Seite wieder, `-shotWelcome NO` springt zu den Fragen.
    private static func useShotWelcome() {
        let defaults = UserDefaults.standard
        guard defaults.string(forKey: "shotWelcome") != nil else { return }
        defaults.set(!defaults.bool(forKey: "shotWelcome"), forKey: WillkommenView.seenKey)
    }
    #endif

    var body: some Scene {
        WindowGroup {
            Group {
                if stage == 0 && !welcomed {
                    WillkommenView { withAnimation(.easeInOut) { welcomed = true } }
                        .transition(.opacity)
                } else {
                    CoreRoot(
                        questions: AppRecipe.questions,
                        finishTitle: T("q.finish"),
                        onAnswers: { answers in AppRecipe.apply(answers) },
                        // Keine Zwischenseite mehr. Wer beim Aktualisieren gerade dort stand, kommt gleich in die App.
                        plan: { _, next in Color.clear.onAppear(perform: next) },
                        main: { RootView() }
                    )
                }
            }
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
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
