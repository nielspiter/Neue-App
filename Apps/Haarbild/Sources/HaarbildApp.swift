import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct HaarbildApp: App {
    @State private var core: CoreServices
    @State private var planStore: PlanStore
    @State private var badges: BadgeStore
    /// Sprachauswahl unter „Ich“: Der Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""
    /// Stand des Einstiegs, wie ihn der Kern speichert (0 = Fragebogen, 1 = Plan).
    @AppStorage("core.stage") private var stage = 0
    @State private var showsWelcome = !UserDefaults.standard.bool(forKey: Welcome.seenKey)

    @MainActor init() {
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        AppLang.applyToCore()
        HairReport.removeOldFiles()
        let store = PlanStore()
        _planStore = State(initialValue: store)
        _core = State(initialValue: AppRecipe.services(plan: store.plan))
        _badges = State(initialValue: BadgeStore(badges: AppRecipe.badges))
        HairWidget.shareLanguage(AppLang.choice)
    }

    /// Antworten werden zum Plan. Wer den Fragebogen wiederholt, behält Beginn, Rhythmus und übernommene Vorschläge.
    @MainActor private func adopt(_ answers: OnboardingAnswers) {
        let fresh = HairPlan.make(from: answers)
        let plan = planStore.plan.map(fresh.keeping) ?? fresh
        planStore.plan = plan
        core.paywall = AppRecipe.paywall(plan: plan)
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if showsWelcome, stage == 0 {
                    WelcomeView {
                        UserDefaults.standard.set(true, forKey: Welcome.seenKey)
                        withAnimation(.easeInOut) { showsWelcome = false }
                    }
                } else if stage == 0 {
                    // Eigene Fragen-Seiten statt der des Kerns: Bereiche als Fotostreifen. Danach übernimmt der Kern.
                    HairQuestions(questions: AppRecipe.questions) { answers in
                        OnboardingStore.save(answers)
                        adopt(answers)
                        withAnimation(.easeInOut) { stage = 1 }
                    }
                } else {
                    CoreRoot(
                        questions: AppRecipe.questions,
                        finishTitle: T("q.finish"),
                        onAnswers: adopt,
                        plan: { _, next in
                            PlanRevealView(onContinue: next)
                        },
                        main: {
                            RootView()
                        }
                    )
                }
            }
            .environment(core)
            .environment(planStore)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.paywallPage, { close in AnyView(HairPaywall(onClose: close)) })
            .environment(\.locale, AppLang.locale)
            // Auch die Datumswahl zeigt gregorianische Jahre, nicht den Kalender der Region.
            .environment(\.calendar, TextLanguage.calendar)
            .id(language)
            // Neubeginn (alles gelöscht, Begrüßung neu gestartet): wieder mit der Begrüßung anfangen.
            .onChange(of: stage) { _, new in
                guard new == 0 else { return }
                UserDefaults.standard.removeObject(forKey: Welcome.seenKey)
                showsWelcome = true
            }
            .onChange(of: language) { _, new in
                // Auch Fenster von iOS (Kauf, Kamera-Frage) folgen ab dem nächsten Start der gewählten Sprache.
                if new.isEmpty {
                    UserDefaults.standard.removeObject(forKey: "AppleLanguages")
                } else {
                    UserDefaults.standard.set([new], forKey: "AppleLanguages")
                }
                AppLang.applyToCore()
                core = AppRecipe.services(plan: planStore.plan)
                badges = BadgeStore(badges: AppRecipe.badges)
                HairWidget.shareLanguage(new)
            }
        }
        .modelContainer(for: [HairCheck.self, CareLog.self, Treatment.self])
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
