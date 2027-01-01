import SwiftUI
import SwiftData
import PhotoCore

@main
struct MenuewahlApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)

    @State private var heute = Heute()
    /// Gewählte Sprache (Ich → Sprache): zeichnet alles neu, auch Abzeichen und Bezahlseite.
    @AppStorage(AppLanguageChoice.defaultsKey) private var language = ""

    init() {
        OpenAppReminders.start()
        AppLanguageChoice.syncCore()
        // Vor den Diensten des Kerns: Er liest die Zustimmung beim Start.
        if Einwilligung.mussNeuFragen() { AIConsent.withdraw() }
        // Das Beispiel gibt es nur für Bildschirmfotos. Ohne Dienst-Adresse bekäme sonst jedes eigene Foto das Beispiel als Ergebnis.
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: ScanService.usesSample() ? DemoMenu.data : nil))
        ScreenshotSupport.seedProfileIfRequested()
    }

    var body: some Scene {
        WindowGroup {
            // Vor dem Zeichnen: Nach einem Sprachwechsel sprechen auch die gemeinsamen Bildschirme sofort die neue Sprache.
            let _ = AppLanguageChoice.syncCore()
            AppRoot()
                .id(AppLanguageChoice.current)
                .environment(\.locale, AppLanguageChoice.locale)
                .environment(\.heute, heute.stand)
                .environment(core)
                .environment(badges)
                .environment(\.theme, AppRecipe.theme)
                // Auch der Foto-Ablauf des Kerns zeigt diese Bezahlseite.
                .environment(\.paywallPage, { close in AnyView(MenuPaywall(onClose: close)) })
                .onChange(of: language) { _, _ in
                    core.paywall = AppRecipe.paywall
                    badges = BadgeStore(badges: AppRecipe.badges)
                }
        }
        .modelContainer(for: Visit.self)
    }
}

/// Beispiel-Auswertung der Karte „Trattoria da Lucia“ in der Sprache der App.
enum DemoMenu {
    static var data: Data? {
        Bundle.main.url(forResource: file(for: AppLanguageChoice.current), withExtension: "json").flatMap { try? Data(contentsOf: $0) }
    }

    static func file(for language: String) -> String { language == "de" ? "DemoMenu" : "DemoMenu-" + language }

    /// Allergien, nach denen der Beispielsatz fragt.
    static let askedAllergies: [Restriction] = [.nuts]
}

/// Einstieg: Begrüßung, Ziel am gedeckten Tisch, worauf achten, dann der Hauptbereich.
struct AppRoot: View {
    /// Stand des Kerns (0 = Fragen, 2 = fertig); „Einführung noch einmal zeigen“ und Löschen setzen ihn zurück.
    @AppStorage("core.stage") private var stage = 0
    @AppStorage("menuewahl.welcomeSeen") private var welcomeSeen = false

    @AppStorage("menuewahl.goalSeen") private var goalSeen = false

    /// Bildschirmfotos: `-shotQuestion 0` zeigt die Zielfrage, `-shotQuestion 1` die Frage „Worauf soll ich achten?“.
    @State private var shotQuestion = UserDefaults.standard.string(forKey: "shotQuestion").flatMap { Int($0) }

    private var showsWelcome: Bool { stage == 0 && !welcomeSeen && shotQuestion == nil }
    private var showsGoal: Bool { stage == 0 && (shotQuestion.map { $0 == 0 } ?? !goalSeen) }

    var body: some View {
        if showsWelcome {
            WelcomeView { withAnimation(.easeInOut) { welcomeSeen = true } }
        } else if showsGoal {
            GoalWelcomeView {
                withAnimation(.easeInOut) {
                    shotQuestion = nil
                    welcomeSeen = true
                    goalSeen = true
                }
            }
        } else {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                // Beim nächsten Einstieg beginnt es wieder mit der Begrüßung.
                onAnswers: { _ in
                    welcomeSeen = false
                    goalSeen = false
                },
                // Bei diesem Einstieg gibt es keine Plan-Seite: nach dem Fragebogen öffnet sich sofort die Kamera.
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView() }
            )
            // Der Fragebogen hat nur noch eine Seite; zurück zum Ziel geht es hier.
            .overlay(alignment: .topLeading) { if stage == 0 { backToGoal } }
        }
    }

    private var backToGoal: some View {
        Button {
            Haptics.tap()
            withAnimation(.easeInOut) { goalSeen = false }
        } label: {
            Image(systemName: "chevron.left")
                .font(.headline)
                .foregroundStyle(Farbe.tinte)
                .frame(width: 44, height: 44)
                .knopfkreis()
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.back"))
        .padding(.leading, 20)
        .padding(.top, 10)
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
