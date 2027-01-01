import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct FormwerkApp: App {
    @State private var core: CoreServices
    @State private var planStore: PlanStore
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @State private var lock = AppLock()
    @AppStorage(FormLanguage.key) private var language = ""
    /// Stand des Einstiegs im Kern: 0 = Fragebogen.
    @AppStorage("core.stage") private var stage = 0
    @AppStorage(WelcomeView.key) private var welcomed = false
    private let container: ModelContainer
    private let isPersistent: Bool

    init() {
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        let defaults = UserDefaults.standard
        // Stand des Einstiegs im Kern: 0 = Fragebogen, 1 = Plan, 2 = fertig.
        let isSetUp = defaults.integer(forKey: "core.stage") > 0
        if !isSetUp {
            let key = "core.onboarding.index", saved = defaults.integer(forKey: key)
            let index = AppRecipe.resumeIndex(saved: saved, answers: OnboardingStore.load())
            if index != saved { defaults.set(index, forKey: key) }
        }
        let store = PlanStore(isSetUp: isSetUp)
        if ScreenshotSupport.stage > 0, store.plan == nil {
            store.plan = ScreenshotSupport.plan()
        } else if isSetUp, store.needsQuestions {
            // Aus der Sicherung kam nicht alles zurück, oder eine Frage ist neu: noch einmal fragen, mit den alten Antworten als Vorauswahl.
            defaults.set(0, forKey: "core.stage")
        }
        let opened = FormStore.open()
        container = opened.container
        isPersistent = opened.isPersistent
        // Reste vom letzten Teilen (Tabelle, Bilder) liegen nie länger als bis zum nächsten Start.
        PhotoVault.clearTemporaryFiles()
        PhotoVault.tidyAnswerCache()
        FormLanguage.applyToCore()
        _planStore = State(initialValue: store)
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall,
                                                 demoResult: AppRecipe.trialResult))
    }

    var body: some Scene {
        WindowGroup {
            root
                .onChange(of: language) { _, _ in
                    core.paywall = AppRecipe.paywall
                    badges = BadgeStore(badges: AppRecipe.badges)
                }
        }
        .modelContainer(container)
    }

    /// Erste Seite vor dem Fragebogen. Bildschirmfotos einzelner Fragen (`-shotQuestion 3`) springen darüber hinweg.
    private var showsWelcome: Bool {
        stage == 0 && !welcomed && UserDefaults.standard.integer(forKey: "shotQuestion") == 0
    }

    private var root: some View {
        // Vor dem Zeichnen: Auch Bezahlseite, Zustimmung und Hilfe sprechen die gewählte Sprache.
        let _ = language
        FormLanguage.applyToCore()
        return Group {
            if showsWelcome {
                WelcomeView { withAnimation(.easeInOut) { welcomed = true } }
            } else {
                flow
            }
        }
        // Fragebogen neu begonnen oder alles gelöscht: Die erste Seite kommt wieder.
        .onChange(of: stage) { _, now in if now == 0 { welcomed = false } }
        // Nach „Alle Daten löschen“ beginnt auch der Fragebogen wieder leer.
        .id(planStore.resets)
        .environment(core)
        .environment(planStore)
        .environment(badges)
        .environment(\.theme, AppRecipe.theme)
        .environment(\.locale, FormLanguage.locale)
        // Datumswahl gregorianisch, auch wenn das iPhone (z. B. Region Saudi-Arabien) einen anderen Kalender führt.
        .environment(\.calendar, TextLanguage.calendar)
        .environment(\.onboardingHero, AnyView(SetupSketch()))
        .environment(\.paywallPage, { close in AnyView(FormPaywall(onClose: close)) })
        .privacyShield()
        .environment(lock)
        .tint(Ink.text)
        // Bis gut zur doppelten Größe; darüber zerfielen auch kurze Wörter in Stücke.
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    private var flow: some View {
        CoreRoot(
            questions: AppRecipe.questions,
            finishTitle: T("q.finish"),
            onAnswers: { answers in
                planStore.plan = BodyPlan.make(from: answers)
            },
            plan: { _, next in
                PlanRevealView(onContinue: next)
            },
            main: {
                RootView(isPersistent: isPersistent)
            }
        )
    }
}

/// Ist die App gerade offen, zeigt iOS eine fällige Mitteilung nur, wenn die App es ausdrücklich will. Sonst ginge die Erinnerung verloren:
/// `CheckInReminder` setzt je Termin nur eine.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    /// Die Mitteilungszentrale hält ihren Delegaten nicht fest.
    static let shared = OpenAppReminders()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}
