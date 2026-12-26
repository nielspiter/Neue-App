import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct WandklarApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @State private var reminders = ReminderCenter()
    /// Sprache aus Profil → Sprache; leer = wie das iPhone. Ein Wechsel zeichnet die App sofort neu.
    @AppStorage(AppLanguage.key) private var language = ""
    @AppStorage(WelcomePage.key) private var welcomed = false
    /// Stufe des Kerns: 0 = Fragen noch nicht beantwortet, 2 = Hauptbereich.
    @AppStorage("core.stage") private var stage = 0

    init() {
        let demo = Bundle.main.url(forResource: "DemoMold", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        ScreenshotSupport.seedAnswersIfRequested()
        _ = AppLanguage.atLaunch
        // Liegen gebliebene PDFs (Name, Adresse) nach einem Absturz entfernen.
        DefectPDF.removeFiles()
        UNUserNotificationCenter.current().delegate = NotificationTap.shared
        let services = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo)
        AppLanguage.applyToCore()
        _core = State(initialValue: services)
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if stage == 0 && !welcomed {
                    WelcomePage { withAnimation(.easeInOut) { welcomed = true } }
                        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                } else if stage == 0 {
                    QuestionsPage(questions: AppRecipe.questions, finishTitle: T("q.finish")) {
                        // Wie im Kern beim Einstieg `.straightToScan`: nach den Fragen kommt sofort das erste Foto.
                        core.wantsImmediateScan = true
                        withAnimation(.easeInOut) { stage = 2 }
                    }
                    .dynamicTypeSize(...DynamicTypeSize.accessibility3)
                } else {
                    CoreRoot(
                        questions: AppRecipe.questions,
                        finishTitle: T("q.finish"),
                        onAnswers: { _ in },
                        // Bei diesem Einstieg gibt es keine Plan-Seite: nach den Fragen kommt sofort das erste Foto.
                        plan: { _, next in Color.clear.onAppear(perform: next) },
                        main: { RootView() }
                    )
                }
            }
            .environment(\.paywallPage, { close in AnyView(MurentoPaywall(onClose: close).dynamicTypeSize(...DynamicTypeSize.accessibility3)) })
            .environment(core)
            .environment(badges)
            .environment(reminders)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLanguage.locale)
            .id(language)
            .onChange(of: language) { _, _ in
                // Diese beiden halten fertige Texte; der Rest liest die Sprache beim Zeichnen.
                core.paywall = AppRecipe.paywall
                badges = BadgeStore(badges: AppRecipe.badges)
            }
        }
        .modelContainer(for: [Spot.self, SpotCheck.self, ClimateReading.self])
    }
}
