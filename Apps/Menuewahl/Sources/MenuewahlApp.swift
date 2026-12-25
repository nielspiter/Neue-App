import SwiftUI
import SwiftData
import PhotoCore

@main
struct MenuewahlApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    init() {
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: DemoMenu.data))
        ScreenshotSupport.seedProfileIfRequested()
    }

    var body: some Scene {
        WindowGroup {
            AppRoot()
                .environment(core)
                .environment(badges)
                .environment(\.theme, AppRecipe.theme)
                // Auch der Foto-Ablauf des Kerns zeigt diese Bezahlseite.
                .environment(\.paywallPage, { close in AnyView(MenuPaywall(onClose: close)) })
        }
        .modelContainer(for: Visit.self)
    }
}

/// Beispiel-Auswertung der Karte „Trattoria da Lucia“, Deutsch oder Englisch.
enum DemoMenu {
    static var data: Data? {
        let isGerman = Bundle.main.preferredLocalizations.first?.hasPrefix("de") ?? true
        return Bundle.main.url(forResource: isGerman ? "DemoMenu" : "DemoMenu-en", withExtension: "json")
            .flatMap { try? Data(contentsOf: $0) }
    }

    /// Allergien, nach denen der Beispielsatz fragt.
    static let askedAllergies: [Restriction] = [.nuts]
}

/// Einstieg: Begrüßung, zwei Fragen, dann der Hauptbereich.
struct AppRoot: View {
    /// Stand des Kerns (0 = Fragen, 2 = fertig); „Einführung noch einmal zeigen“ und Löschen setzen ihn zurück.
    @AppStorage("core.stage") private var stage = 0
    @AppStorage("menuewahl.welcomeSeen") private var welcomeSeen = false

    /// Bildschirmfotos der Fragen (`-shotQuestion 0`) überspringen die Begrüßung.
    private let showsQuestions = UserDefaults.standard.object(forKey: "shotQuestion") != nil

    var body: some View {
        if stage == 0 && !welcomeSeen && !showsQuestions {
            WelcomeView { withAnimation(.easeInOut) { welcomeSeen = true } }
        } else {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                // Beim nächsten Einstieg beginnt es wieder mit der Begrüßung.
                onAnswers: { _ in welcomeSeen = false },
                // Bei diesem Einstieg gibt es keine Plan-Seite: nach dem Fragebogen öffnet sich sofort die Kamera.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView() }
            )
        }
    }
}

/// Abzeichen auswerten.
@MainActor
enum Achievements {
    static func evaluate(visits: [Visit], badges: BadgeStore) {
        let menus = visits.filter { $0.analysis?.isUsable ?? true }
        badges.evaluate("first_menu", when: !menus.isEmpty)
        badges.evaluate("first_pick", when: !MenuInsights.chosen(visits).isEmpty)
        badges.evaluate("waiter", when: visits.contains { $0.usedWaiterCard })
        let places = MenuInsights.places(visits).count
        badges.evaluate("places_3", when: places >= 3)
        badges.evaluate("places_10", when: places >= 10)
        badges.evaluate("fit_10", when: MenuInsights.goodChoices(visits) >= 10)
        badges.evaluate("abroad", when: visits.contains { MenuInsights.isForeign($0) })
    }

    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let all = (try? context.fetch(FetchDescriptor<Visit>())) ?? []
        evaluate(visits: all, badges: badges)
    }
}
