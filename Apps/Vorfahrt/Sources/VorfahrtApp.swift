import SwiftUI
import PhotoCore
import UserNotifications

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
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        // Preise und Zahlen des Kerns in der Schreibweise der gewählten Sprache.
        TextLanguage.chosen = AppLang.current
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
                TextLanguage.chosen = AppLang.current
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

/// Nach dem Fragebogen: zuerst das Erreichbare (so viele Fragen lernt man bis zur Prüfung kennen), dann je Tagesziel eine Straße, so lang wie der Anteil der
/// Fragen, die man damit bis zur Prüfung kennenlernt. Antippen wählt.
struct FirstPlanView: View {
    let onContinue: () -> Void
    @Environment(LearningStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    /// Vorschlag der App und zwei größere Tagesziele.
    private var choices: [Int] {
        let base = store.suggestedTotal()
        return base == 0 ? [] : [base, base + 10, base + 25]
    }

    private var perDay: Int { store.data.dailyGoal ?? store.suggestedTotal() }

    /// Sagt nur dann „reichen für alle“, wenn der Plan das bis zur Prüfung wirklich schafft.
    static func statement(perDay: Int, seen: Int, total: Int) -> String {
        seen >= total ? T("plan.enough", perDay, total) : T("plan.seen", seen)
    }

    /// Warum aus so vielen Fragen am Tag nur so viele neue werden: Der Rest sind Wiederholungen.
    private var reckoning: String {
        let isFresh = store.newQuestions.count == store.bank.count
        return Self.reckoning(perDay: perDay, days: store.planningDays() ?? 28, seen: store.seenAtExam(perDay: perDay),
                              total: isFresh ? store.bank.count : 0)
    }

    /// Die Rechnung geht nur auf, solange jeden Tag alle Plätze gebraucht werden; sonst steht dort der allgemeine Satz.
    static func reckoning(perDay: Int, days: Int, seen: Int, total: Int) -> String {
        let repeats = days * perDay - seen
        guard seen < total, repeats > 0 else { return T("plan.repeats") }
        return T("plan.sum", days, perDay, seen, repeats)
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenTitle(text: T("plan.kicker"))
                    Text(RoadText.days(store)).font(AppFont.text(17)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    if !choices.isEmpty {
                        Text(Self.statement(perDay: perDay, seen: store.seenAtExam(perDay: perDay), total: store.bank.count))
                            .font(AppFont.number(38)).tracking(-1).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                            .padding(.top, 40)
                        Text(reckoning).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                        VStack(spacing: 0) {
                            ForEach(Array(choices.enumerated()), id: \.offset) { i, n in choice(n, isDefault: i == 0) }
                        }
                        .padding(.top, 28)
                    }
                    Text(note).font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 20)
                }
                .padding(.horizontal, 24).padding(.top, ScreenTitle.top).padding(.bottom, 28)
            }
            LaneButton(title: T("plan.go"), action: onContinue).padding(.horizontal, 24).padding(.vertical, 10).fixedFooter()
        }
        .asphalt()
    }

    private func choice(_ n: Int, isDefault: Bool) -> some View {
        let on = perDay == n, total = store.bank.count, seen = store.seenAtExam(perDay: n)
        // Mehr als die Gratis-Fragen geht nur mit der Vollversion; das steht gleich an der Wahl.
        let paid = store.practiceLimit.map { n > $0 } ?? false
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
        return Button { Haptic.tap(); store.setDailyGoal(isDefault ? nil : n) } label: {
            VStack(alignment: .leading, spacing: 8) {
                layout {
                    Text(T("paywall.day", n)).font(AppFont.text(17, weight: on ? .semibold : .regular)).foregroundStyle(Palette.ink)
                    if paid { Text(T("me.section.full")).font(AppFont.small).foregroundStyle(Palette.muted) }
                    if !big { Spacer(minLength: 0) }
                    Text(T("quiz.count", seen, total)).font(AppFont.text(15, weight: on ? .semibold : .regular))
                        .foregroundStyle(on ? Palette.ink : Palette.muted)
                }
                .lineLimit(1).minimumScaleFactor(0.8)
                CoverageLane(share: Double(seen) / Double(max(1, total)), selected: on)
            }
            .padding(.vertical, 12).contentShape(Rectangle())
        }
        .buttonStyle(QuietPress())
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("paywall.day", n) + (paid ? ", " + T("me.section.full") : "") + ": " + T("today.count", seen, total))
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
    }

    /// Ein Absatz statt drei: wie gerechnet wird und was gratis ist. Wessen Fragen es sind, steht auf der ersten Seite.
    private var note: String {
        var parts: [String] = []
        if let limit = store.practiceLimit { parts.insert(T("plan.free", limit), at: 0) }
        if !choices.isEmpty { parts.insert(T("plan.hint"), at: 0) }
        if store.planningDays() == nil { parts.insert(T("plan.fourWeeks"), at: 0) }
        return parts.joined(separator: " ")
    }
}

/// Fällige Erinnerungen auch zeigen, wenn die App gerade offen ist: iOS verschluckt sie sonst. Ohne Ton, damit niemand mitten in einer Frage erschrickt.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    static let shared = OpenAppReminders()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list])
    }
}
