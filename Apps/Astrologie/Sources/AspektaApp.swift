import SwiftUI
import SwiftData
import PhotoCore

@main
struct AspektaApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    /// Gewählte Sprache: Wechsel zeichnet die App-Bildschirme sofort neu.
    @AppStorage(AspektaLanguage.key) private var language = ""
    /// Stufe des Einstiegs im Kern (0 = Fragebogen).
    @AppStorage("core.stage") private var stage = 0
    /// Für das Bildschirmfoto der Frage überspringt `-shotWelcomed YES` die Begrüßung.
    @State private var isWelcomed = UserDefaults.standard.bool(forKey: "shotWelcomed")

    init() {
        // Reste einer früheren Weitergabe gehören nicht aufs Gerät.
        DiaryExport.removeFile()
        _core = State(initialValue: Self.makeCore())
        CoreText.apply(language: AspektaLanguage.effective)
    }

    private static func makeCore() -> CoreServices {
        let demo = Bundle.main.url(forResource: "DemoDiary", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        return CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo)
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if WelcomeView.isShown(stage: stage, isDone: isWelcomed) {
                    WelcomeView { withAnimation(.easeInOut) { isWelcomed = true } }.transition(.opacity)
                } else if stage == 0 {
                    // Eigene Seite statt der Kern-Liste: vier kleine Zeichnungen aus der App.
                    StartQuestionView { answer in
                        StartPage.save(answer: answer)
                        var answers = OnboardingStore.load()
                        answers["use"] = answer
                        OnboardingStore.save(answers)
                        withAnimation(.easeInOut) { stage = 1 }
                    }
                    .transition(.opacity)
                } else {
                    CoreRoot(
                        questions: AppRecipe.questions,
                        finishTitle: T("q.finish"),
                        onAnswers: { StartPage.save(answer: $0["use"]) },
                        // Plan-Seite des Kerns = Geburtsdaten eingeben (bleiben auf dem Gerät).
                        plan: { _, next in BirthSetupView(onDone: next) },
                        main: { RootContainer() }
                    )
                }
            }
            // „Alle Daten löschen“ und „Begrüßung noch einmal zeigen“ fangen wieder ganz vorn an.
            .onChange(of: stage) { _, now in if now == 0 { isWelcomed = false } }
            // Neue Sprache: allgemeine Seiten, Bezahlseite und Abzeichen sprechen sie sofort. Der Kaufstand bleibt, wie er ist.
            .onChange(of: language) { _, _ in
                CoreText.apply(language: AspektaLanguage.effective, overrides: AppRecipe.coreTexts)
                core.paywall = AppRecipe.paywall
                badges = BadgeStore(badges: AppRecipe.badges)
            }
            .environment(\.paywallPage, { close in AnyView(AspektaPaywall(onClose: close)) })
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AspektaLanguage.locale)
            .tint(Ink.midnight)
        }
        .modelContainer(for: [DiaryEntry.self, Companion.self])
    }
}

/// Abzeichen nach jeder Änderung prüfen.
@MainActor
enum Achievements {
    /// `days`: Tage mit Eintrag. Mehrere Einträge an einem Tag zählen einmal.
    static func evaluate(days: Int, companions: Int, badges: BadgeStore) {
        badges.evaluate("first_entry", when: days >= 1)
        badges.evaluate("entries_14", when: days >= 14)
        badges.evaluate("entries_28", when: days >= 28)
        badges.evaluate("compare_1", when: companions >= 1)
    }
}
