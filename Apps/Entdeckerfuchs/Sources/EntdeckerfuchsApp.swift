import SwiftUI
import SwiftData
import PhotoCore

@main
struct EntdeckerfuchsApp: App {
    @State private var core: CoreServices
    @State private var badges: BadgeStore
    @AppStorage(AppLang.key) private var language = ""
    /// Zählt „Alle Daten löschen“: Danach baut sich die App neu auf und kennt keine alten Antworten mehr.
    @AppStorage(Prefs.resets) private var resets = 0
    @AppStorage(Prefs.seenWelcome) private var seenWelcome = false
    /// Stand der Einrichtung, gespeichert vom Kern (0 = Fragebogen noch offen).
    @AppStorage("core.stage") private var coreStage = 0

    /// Solange die Eltern die Fragen beantworten, sitzt oben der Fuchs auf der Wiese.
    private var asking: Bool { coreStage == 0 }

    init() {
        ExplorerBook.removeOldFiles()
        _core = State(initialValue: Self.makeCore())
        _badges = State(initialValue: BadgeStore(badges: AppRecipe.badges))
    }

    /// Dienste des Kerns mit Texten in der gewählten Sprache.
    @MainActor
    private static func makeCore() -> CoreServices {
        // Kern-Texte, Datum und die Sprache der KI-Antworten folgen sofort der Wahl in der App.
        CoreText.apply(language: AppLang.effective)
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: DemoData.result())
        // Die Bezahlseite des Kerns bleibt immer zu: Diese App zeigt ihre eigene, nur hinter der Elternsperre.
        core.isPaywallPresented = false
        // Bildschirmfotos: `-shotStage 0` zeigt die Begrüßung, mit `-shotQuestion` gleich die Fragen.
        if ShotArgs.string("shotStage") == "0" {
            UserDefaults.standard.set(ShotArgs.string("shotQuestion") != nil, forKey: Prefs.seenWelcome)
        }
        return core
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if coreStage == 0, !seenWelcome {
                    WelcomePage { withAnimation(.easeInOut) { seenWelcome = true } }
                } else {
                    VStack(spacing: 0) {
                        if asking { QuestionScene() }
                        CoreRoot(
                            questions: AppRecipe.questions,
                            finishTitle: T("q.finish"),
                            onAnswers: { _ in },
                            // Platz "persönlicher Plan": hier richten die Eltern die App ein (Elternsperre, Zustimmung).
                            plan: { _, next in ParentSetupView(onContinue: next) },
                            main: { RootView() }
                        )
                        // Leise Texte der Fragen sind auf der hellblauen Erde sonst zu blass: dort überall die volle Schriftfarbe.
                        .foregroundStyle(asking ? Color.foxInk : Color.primary, asking ? Color.foxInk : Color.secondary)
                    }
                }
            }
            // Neue Sprache oder alles gelöscht: alle Ansichten neu aufbauen.
            .id("\(language)-\(resets)")
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            .onChange(of: language) { _, _ in
                core = Self.makeCore()
                badges = BadgeStore(badges: AppRecipe.badges)
                Task {
                    await WeekendReminder.refreshTexts()
                    await TrialReminder.refreshTexts()
                }
            }
        }
        .modelContainer(for: Find.self)
    }
}

/// Über den Fragen: Himmel, Wiese und der Fuchs, der zuhört. Bei der letzten Frage geht es ums Vorlesen, da spricht er selbst.
struct QuestionScene: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Bei welcher Frage die Eltern sind, gespeichert vom Kern.
    @AppStorage("core.onboarding.index") private var savedIndex = 0

    private var index: Int { ShotArgs.string("shotQuestion").flatMap { Int($0) } ?? savedIndex }

    var body: some View {
        let big = typeSize.isAccessibilitySize
        HillStage(height: big ? 52 : 128) {
            if !big {
                FoxView(pose: index == 1 ? .sniff : .sit, width: index == 1 ? 134 : 88, look: CGPoint(x: 0.4, y: 0.6),
                        mood: index == 2 ? .amazed : .calm)
                    .padding(.bottom, -1)
            }
        }
        .topBar(.burrowSky)
    }
}

/// Abzeichen auswerten. Keine Serien, die verfallen, und nichts, was nur mit Abo geht.
@MainActor
enum Achievements {
    static func evaluate(finds: [Find], badges: BadgeStore) {
        badges.evaluate("first", when: !finds.isEmpty)
        badges.evaluate("five", when: finds.count >= 5)
        badges.evaluate("twenty", when: finds.count >= 20)
        badges.evaluate("animals", when: finds.filter { $0.category == .animals }.count >= 3)
        badges.evaluate("vehicles", when: finds.filter { $0.category == .vehicles }.count >= 3)
        badges.evaluate("plants", when: finds.filter { $0.category == .plants }.count >= 3)
        for category in [FindCategory.nature, .home, .food, .tech, .buildings, .toys] {
            badges.evaluate(category.rawValue, when: finds.filter { $0.category == category }.count >= 3)
        }
        let month = MonthChallenge.ofTheMonth()
        badges.evaluate("month", when: month.progress(finds: finds) >= month.target)
        badges.evaluate("allpages", when: Set(finds.map(\.category)).count == FindCategory.allCases.count)
        badges.evaluate("quiz", when: finds.reduce(0) { $0 + $1.quizCorrect } >= 10)
        badges.evaluate("mission", when: finds.contains { find in
            Mission.ofTheDay(find.date).isMet(by: find)
        })
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let all = (try? context.fetch(FetchDescriptor<Find>())) ?? []
        evaluate(finds: all, badges: badges)
    }
}
