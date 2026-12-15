import SwiftUI
import PhotoCore

@main
struct VorfahrtApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: AppRecipe.demoResult)
    @State private var store: LearningStore
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""

    @MainActor init() {
        let s = LearningStore(bank: QuestionBank.load(language: AppLang.current))
        // Nur für automatische Bildschirmfotos in der CI.
        if UserDefaults.standard.bool(forKey: "seedDemo") { s.seedDemo() }
        _store = State(initialValue: s)
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    if let d = AppRecipe.examDate(answers) { store.setExamDate(d) }
                },
                plan: { _, next in FirstPlanView(onContinue: next).environment(store) },
                main: { RootView() }
            )
            .environment(core)
            .environment(store)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            .preferredColorScheme(.light)
            .id(language)
            .onChange(of: language) { _, _ in
                store.reload(bank: QuestionBank.load(language: AppLang.current))
                core.paywall = AppRecipe.paywall
            }
        }
    }
}

/// Nach dem Fragebogen: der Plan bis zur Prüfung in einem Satz und die erste Etappe.
struct FirstPlanView: View {
    let onContinue: () -> Void
    @Environment(LearningStore.self) private var store

    var body: some View {
        let p = store.todayPlan
        VStack(alignment: .leading, spacing: 16) {
            Text(T("plan.kicker")).font(AppFont.smallBold).foregroundStyle(Palette.muted)
            Text(T("plan.title", p.total)).font(AppFont.head(42, relativeTo: .largeTitle)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(store.daysLeft.map { T("plan.withDate", $0) } ?? T("plan.noDate")).font(AppFont.body).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            LaneBar(counts: store.counts)
            Text(T("legal.practice")).font(AppFont.small).foregroundStyle(Palette.muted)
            Spacer()
            LaneButton(title: T("plan.go"), action: onContinue)
        }
        .padding(20)
        .asphalt()
    }
}
