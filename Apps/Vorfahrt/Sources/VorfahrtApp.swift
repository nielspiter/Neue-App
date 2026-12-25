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
    /// Erste Seite schon gesehen? „Alle Daten löschen“ zeigt sie wieder.
    @AppStorage(WelcomeView.seenKey) private var welcomeSeen = false

    @MainActor init() {
        _core = State(initialValue: AppRecipe.services())
        let s = LearningStore(bank: QuestionBank.load(language: ContentLang.current))
        s.practiceLimit = FreeLimits.legQuestions
        // Nur für automatische Bildschirmfotos in der CI: Beispieldaten ersetzen immer den ganzen Lernstand.
        if UserDefaults.standard.bool(forKey: "seedDemo") { s.seedDemo() }
        if UserDefaults.standard.bool(forKey: "seedNext") { s.seedNext() }
        if UserDefaults.standard.bool(forKey: "seedStart") { s.seedStart() }
        if UserDefaults.standard.bool(forKey: "seedPlan") { s.seedPlan() }
        if UserDefaults.standard.bool(forKey: "seedEmpty") { s.deleteAll() }
        if UserDefaults.standard.bool(forKey: "shotLimit") { s.seedLimitReached() }
        _store = State(initialValue: s)
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if WelcomeView.isNeeded(seen: welcomeSeen, shotStage: UserDefaults.standard.string(forKey: "shotStage")) {
                    WelcomeView { welcomeSeen = true }
                } else {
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
                }
            }
            // Nebentexte des Fragebogens im selben, gut lesbaren Grau wie in der App.
            .foregroundStyle(Palette.ink, Palette.muted)
            .environment(core)
            .environment(store)
            .environment(nav)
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

/// Nach dem Fragebogen: wie viele Fragen heute, alle Tage bis zur Prüfung, wie weit man damit kommt (mit Wahl für mehr am Tag)
/// und woraus die erste Etappe besteht.
struct FirstPlanView: View {
    let onContinue: () -> Void
    @Environment(LearningStore.self) private var store

    /// Vorschlag der App und zwei größere Tagesziele.
    private var choices: [Int] {
        let base = store.suggestedTotal()
        return base == 0 ? [] : [base, base + 10, base + 25]
    }

    private var perDay: Int { store.data.dailyGoal ?? store.suggestedTotal() }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("plan.kicker")).font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 24)
                    Text(T("plan.title", store.todayQuestions().count)).font(AppFont.head(40, relativeTo: .largeTitle)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        .accessibilityAddTraits(.isHeader)
                    Text(RoadText.days(store)).font(AppFont.text(17)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 6)
                    DayGrid().padding(.top, 22)
                    if !choices.isEmpty { pace.padding(.top, 26) }
                    LegParts().padding(.top, 18)
                    if let limit = store.practiceLimit {
                        Text(T("plan.free", limit)).font(AppFont.small).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 18)
                    }
                    Text(T("legal.practice")).font(AppFont.small).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
                }
                .padding(.horizontal, 24).padding(.bottom, 28)
            }
            LaneButton(title: T("plan.go"), action: onContinue).padding(.horizontal, 24).padding(.vertical, 12).softFooter()
        }
        .asphalt()
    }

    private var pace: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(planLine).font(AppFont.text(18)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            Text(T("plan.perDay")).font(AppFont.small).foregroundStyle(Palette.muted).padding(.top, 14)
            HStack(spacing: 8) {
                ForEach(Array(choices.enumerated()), id: \.offset) { i, n in
                    let on = perDay == n
                    Button { Haptic.tap(); store.setDailyGoal(i == 0 ? nil : n) } label: {
                        Text(verbatim: "\(n)").font(AppFont.text(17, weight: on ? .semibold : .regular)).foregroundStyle(Palette.ink)
                            .padding(.horizontal, 20).frame(minHeight: 44)
                            .background(Palette.card, in: Capsule())
                            .overlay { if on { Capsule().stroke(Palette.ink, lineWidth: 1.5) } }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("plan.perDay") + " \(n)")
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.top, 6)
            Text(T("plan.hint")).font(AppFont.small).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
        }
    }

    /// Sagt nur dann „alle Fragen“, wenn der Plan das bis zur Prüfung wirklich schafft.
    private var planLine: String {
        let total = store.bank.count, seen = store.seenAtExam(perDay: perDay)
        return seen >= total ? T("plan.all", perDay, total) : T("plan.some", perDay, seen)
    }
}
