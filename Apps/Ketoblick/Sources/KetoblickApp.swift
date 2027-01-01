import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct KetoblickApp: App {
    @State private var core: CoreServices
    @State private var planStore = PlanStore()
    @State private var badges = BadgeStore(badges: Recipe.badges)

    init() {
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        let saved = UserDefaults.standard.integer(forKey: "core.onboarding.index")
        let resumed = Recipe.resumeIndex(saved: saved, answers: OnboardingStore.load())
        if resumed != saved { UserDefaults.standard.set(resumed, forKey: "core.onboarding.index") }
        // Das Beispiel nur für automatische Bildschirmfotos: Sonst käme es als Ergebnis des eigenen Fotos.
        let demo = Availability.demoResult(isShot: UserDefaults.standard.bool(forKey: "shotScan"), load: DemoResult.data)
        _core = State(initialValue: CoreServices(config: Recipe.config, paywall: Recipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            AppEntry()
                .environment(core)
                .environment(planStore)
                .environment(badges)
                .environment(\.theme, Recipe.theme)
                // Auch die Datumswahl zeigt gregorianische Daten.
                .environment(\.calendar, TextLanguage.calendar)
                .environment(\.paywallPage, { close in AnyView(KetoPaywall(plan: planStore.plan, onClose: close)) })
        }
        .modelContainer(for: KetoMeal.self)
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

/// Erster Start: die Begrüßung mit der Dose, ihre Größe und das Ziel dazu, danach Fragebogen, Plan und App aus dem Kern.
private struct AppEntry: View {
    @Environment(PlanStore.self) private var planStore
    /// Stand des Kerns: 0 = Fragebogen, 1 = Plan, 2 = App.
    @AppStorage("core.stage") private var stage = 0
    @AppStorage("keto.welcomed") private var welcomed = false
    /// Nach der Begrüßung: die Größe der Dose wählen. Bildschirmfotos: `-shotStyle YES`.
    @State private var isChoosingSize = UserDefaults.standard.bool(forKey: "shotStyle")
    /// Nach der Größe: das Ziel. Bildschirmfotos: `-shotGoal YES`.
    @State private var isChoosingGoal = UserDefaults.standard.bool(forKey: "shotGoal")

    /// Nur für Bildschirmfotos: `-shotQuestions YES` oder `-shotQuestion 2` beginnt gleich im Fragebogen.
    private var startsInQuestions: Bool {
        UserDefaults.standard.bool(forKey: "shotQuestions") || UserDefaults.standard.integer(forKey: "shotQuestion") > 0
    }

    var body: some View {
        Group {
            if stage == 0, !welcomed, !startsInQuestions {
                if isChoosingGoal {
                    GoalView(onBack: {
                        withAnimation {
                            isChoosingSize = true
                            isChoosingGoal = false
                        }
                    }, onContinue: {
                        // Die ersten zwei Fragen sind beantwortet; der Fragebogen des Kerns macht bei der dritten weiter.
                        UserDefaults.standard.set(2, forKey: "core.onboarding.index")
                        withAnimation {
                            welcomed = true
                            isChoosingGoal = false
                        }
                    })
                } else if isChoosingSize {
                    BoxSizeView(onBack: {
                        withAnimation { isChoosingSize = false }
                    }, onContinue: {
                        withAnimation {
                            isChoosingSize = false
                            isChoosingGoal = true
                        }
                    })
                } else {
                    WelcomeView { withAnimation { isChoosingSize = true } }
                }
            } else {
                root
            }
        }
        .onAppear { ScreenshotSupport.seedPlanIfRequested(planStore) }
        // Nach „Einführung noch einmal“ oder „Alle Daten löschen“ beginnt es wieder mit der Begrüßung.
        .onChange(of: stage, initial: true) { _, now in
            if now != 0 { welcomed = false }
        }
    }

    private var root: some View {
        CoreRoot(
            questions: Recipe.questions,
            finishTitle: T("q.finish"),
            onAnswers: { planStore.plan = KetoPlan.make(from: $0, keeping: planStore.plan) },
            plan: { _, next in KetoPlanView(onContinue: next) },
            main: { RootView() }
        )
    }
}
