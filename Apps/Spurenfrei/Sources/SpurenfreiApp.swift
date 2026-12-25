import SwiftUI
import SwiftData
import PhotoCore

@main
struct SpurenfreiApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        let defaults = UserDefaults.standard
        // Nur für Bildschirmfotos: `-shotStage 0` ohne Frage zeigt wieder die Begrüßung.
        if defaults.string(forKey: "shotStage") == "0", defaults.object(forKey: "shotQuestion") == nil {
            defaults.removeObject(forKey: Keys.welcomed)
        }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: DemoData.json()))
    }

    var body: some Scene {
        WindowGroup {
            EntryView()
                .environment(core)
                .environment(badges)
                .environment(\.theme, AppRecipe.config.theme)
                .environment(\.paywallPage, { close in AnyView(PaywallPage(onClose: close)) })
        }
        .modelContainer(for: Check.self)
    }
}

/// Beim ersten Start die Begrüßung und die zwei Fragen (`QuestionsView`), danach der Ablauf des Kerns: Plan, App.
private struct EntryView: View {
    @AppStorage("core.stage") private var stage = 0
    @AppStorage(Keys.welcomed) private var welcomed = false

    private var showsWelcome: Bool {
        stage == 0 && !welcomed && UserDefaults.standard.object(forKey: "shotQuestion") == nil
    }

    var body: some View {
        Group {
            if showsWelcome {
                WelcomeView { withAnimation(.easeInOut) { welcomed = true } }.transition(.opacity)
            } else if stage == 0 {
                // Die Antworten sind schon gespeichert; der Kern liest sie beim Aufbau und macht beim Plan weiter.
                QuestionsView { withAnimation(.easeInOut) { stage = 1 } }.transition(.opacity)
            } else {
                CoreRoot(
                    questions: AppRecipe.questions,
                    finishTitle: T("q.finish"),
                    onAnswers: { _ in },
                    plan: { answers, next in ShieldPlanView(profile: AllergyProfile(answers: answers), onContinue: next) },
                    main: { RootView() }
                )
            }
        }
        // „Einführung erneut zeigen“ und „Alles löschen“ beginnen wieder bei der Begrüßung.
        .onChange(of: stage) { old, new in
            if new == 0 && old != 0 { welcomed = false }
        }
    }
}

/// Schlüssel für kleine Einstellungen (nur auf dem Gerät).
enum Keys {
    static let cardShown = "spurenfrei.cardShown"
    static let cardLanguage = "spurenfrei.cardLanguage"
    /// Die große Karte zeigt zum Gegenüber (gedreht) oder zu mir.
    static let cardFacing = "spurenfrei.cardFacing"
    static let welcomed = "spurenfrei.welcomed"

    static let all = [cardShown, cardLanguage, cardFacing, welcomed]
}

/// Abzeichen auswerten.
@MainActor
enum Achievements {
    static func evaluate(checks: [Check], badges: BadgeStore) {
        let usable = checks.filter { $0.analysis?.isUsable ?? true }
        badges.evaluate("first_check", when: !usable.isEmpty)
        badges.evaluate("checks_10", when: usable.count >= 10)
        badges.evaluate("checks_50", when: usable.count >= 50)
        badges.evaluate("card", when: UserDefaults.standard.bool(forKey: Keys.cardShown))
        badges.evaluate("recheck", when: ShelfInsights.recheckedProducts(usable) >= 1)
        badges.evaluate("abroad", when: usable.contains { ShelfInsights.isForeign($0) })
        badges.evaluate("menu", when: usable.contains { $0.kind == .menu })
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let all = (try? context.fetch(FetchDescriptor<Check>())) ?? []
        evaluate(checks: all, badges: badges)
    }

    static func noteCardShown(context: ModelContext, badges: BadgeStore) {
        UserDefaults.standard.set(true, forKey: Keys.cardShown)
        evaluate(context: context, badges: badges)
    }
}
