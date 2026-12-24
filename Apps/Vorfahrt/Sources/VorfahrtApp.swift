import SwiftUI
import PhotoCore

@main
struct VorfahrtApp: App {
    @State private var core: CoreServices
    @State private var store: LearningStore
    @State private var nav = AppNav()
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(ContentLang.key) private var contentLanguage = ""

    @MainActor init() {
        _core = State(initialValue: AppRecipe.services())
        let s = LearningStore(bank: QuestionBank.load(language: ContentLang.current))
        s.practiceLimit = FreeLimits.legQuestions
        // Nur für automatische Bildschirmfotos in der CI.
        if UserDefaults.standard.bool(forKey: "seedDemo") { s.deleteAll(); s.seedDemo() }
        if UserDefaults.standard.bool(forKey: "seedEmpty") { s.deleteAll() }
        if UserDefaults.standard.bool(forKey: "shotLimit") { s.seedLimitReached() }
        _store = State(initialValue: s)
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    store.setExamKind(AppRecipe.examKind(answers))
                    store.setExamDate(AppRecipe.examDate(answers), rough: true)
                },
                plan: { _, next in FirstPlanView(onContinue: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(store)
            .environment(nav)
            .environment(\.onboardingHero, AnyView(WelcomeRoad()))
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            .id(language)
            .onChange(of: language) { _, new in
                // Auch Fenster von iOS (Kauf, Kamera-Frage) folgen ab dem nächsten Start der gewählten Sprache.
                if new.isEmpty { UserDefaults.standard.removeObject(forKey: "AppleLanguages") }
                else { UserDefaults.standard.set([new], forKey: "AppleLanguages") }
                // Der Kern liest seine Texte nur beim Anlegen: Dienste mit den Texten der neuen Sprache neu erzeugen.
                core = AppRecipe.services()
                store.reload(bank: QuestionBank.load(language: ContentLang.current))
                Task { await StageReminder.refresh(store) }
            }
            .onChange(of: contentLanguage) { _, _ in
                store.reload(bank: QuestionBank.load(language: ContentLang.current))
            }
        }
    }
}

/// Nach dem Fragebogen: der Plan bis zur Prüfung in einem Satz, die Strecke dorthin und die erste Etappe.
struct FirstPlanView: View {
    let onContinue: () -> Void
    @Environment(LearningStore.self) private var store

    var body: some View {
        let leg = store.legProgress()
        let count = leg.done < leg.total ? leg.total : store.todayPlan().total
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("plan.kicker")).font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 24)
                    Text(T("plan.title", count)).font(AppFont.head(40, relativeTo: .largeTitle)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                        .accessibilityAddTraits(.isHeader)
                    Text(planLine(count: count)).font(AppFont.text(18)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 14)
                    RoadBlock().padding(.top, 36)
                    LegParts().padding(.top, 16)
                    if let limit = store.practiceLimit {
                        Text(T("plan.free", limit)).font(AppFont.body).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 28)
                    }
                    Text(T("legal.practice")).font(AppFont.small).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
                }
                .padding(.horizontal, 24).padding(.bottom, 24)
            }
            LaneButton(title: T("plan.go"), action: onContinue).padding(.horizontal, 24).padding(.vertical, 12)
        }
        .asphalt()
    }

    /// Sagt nur dann „alle Fragen“, wenn der Plan das bis zur Prüfung wirklich schafft.
    private func planLine(count: Int) -> String {
        let total = store.bank.count
        let unseen = store.unseenAtExam()
        return unseen == 0 ? T("plan.covers", total) : T("plan.partial", total - unseen, total, count)
    }
}
