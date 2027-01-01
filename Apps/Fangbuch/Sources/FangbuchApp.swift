import SwiftUI
import SwiftData
import PhotoCore

@main
struct FangbuchApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(FangLanguage.key) private var language = ""
    /// „Alle Daten löschen“ ist gescheitert. Der Kern wechselt danach zum Fragebogen, darum meldet sich die App hier oben.
    @AppStorage(LocalData.deleteFailedKey) private var deleteFailed = false
    /// Eine Änderung an einem Fang ließ sich beim Verlassen seiner Seite nicht speichern.
    @AppStorage(LocalData.saveFailedKey) private var saveFailed = false

    init() {
        OpenAppReminders.start()
        FangLanguage.syncSystem()
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: AppRecipe.demoForThisRun))
        FangLanguage.syncCore()
    }

    var body: some Scene {
        WindowGroup {
            // Vor dem Zeichnen: Nach einem Sprachwechsel sprechen auch die Kern-Seiten sofort die neue Sprache.
            let _ = FangLanguage.syncCore()
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { answers, next in
                    SeasonPlanView(profile: ScreenshotSupport.profile(for: answers), onContinue: next)
                },
                main: { RootView() }
            )
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            // Eigenes Bild auf der ersten Seite des Kerns und die eigene Bezahlseite.
            .environment(\.onboardingHero, AnyView(WelcomeHero()))
            .environment(\.paywallPage, { close in AnyView(FangPaywall(onClose: close)) })
            .environment(\.locale, FangLanguage.locale)
            // Auch die Datumsräder zeigen den gregorianischen Kalender.
            .environment(\.calendar, FangLanguage.calendar(device: .autoupdatingCurrent))
            #if DEBUG
            .task { FangScreen.shrinkIfRequested() }
            #endif
            .id(language)
            .alert(T("delete.failed.title"), isPresented: $deleteFailed) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("delete.failed.body"))
            }
            .alert(T("save.failed.title"), isPresented: $saveFailed) {
                Button(T("common.close"), role: .cancel) {}
            } message: {
                Text(T("save.failed.body"))
            }
            .onChange(of: language) { _, _ in
                FangLanguage.syncSystem()
                badges = BadgeStore(badges: AppRecipe.badges)
                core.paywall = AppRecipe.paywall
            }
        }
        .modelContainer(for: Catch.self)
    }
}

/// Abzeichen auswerten.
@MainActor
enum Achievements {
    static func evaluate(catches: [Catch], badges: BadgeStore, newRecord: Bool = false) {
        badges.evaluate("first_catch", when: !catches.isEmpty)
        badges.evaluate("measured", when: catches.contains(where: \.measured))
        badges.evaluate("species_5", when: CatchInsights.speciesCount(catches) >= 5)
        badges.evaluate("catches_25", when: catches.count >= 25)
        badges.evaluate("release_10", when: catches.filter(\.released).count >= 10)
        badges.evaluate("waters_3", when: CatchInsights.waters(catches).count >= 3)
        if newRecord { badges.evaluate("record", when: true) }
    }

    /// Beim Start: gespeicherte Urteile mit der heutigen Tabelle abgleichen (z. B. nach einer Korrektur der Regeln).
    static func refreshVerdicts(context: ModelContext) {
        let all = (try? context.fetch(FetchDescriptor<Catch>())) ?? []
        for item in all { item.refreshVerdict() }
        if context.hasChanges { try? context.save() }
    }

    static func evaluate(context: ModelContext, badges: BadgeStore, newRecord: Bool = false) {
        let all = (try? context.fetch(FetchDescriptor<Catch>())) ?? []
        evaluate(catches: all, badges: badges, newRecord: newRecord)
    }
}
