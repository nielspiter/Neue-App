import SwiftUI
import SwiftData
import PhotoCore

@main
struct JagdKarteApp: App {
    @State private var core = JagdKarteApp.services()
    @State private var wind = WindStore()
    @State private var location = LocationProvider()
    @AppStorage(LanguageChoice.storageKey) private var language = ""
    @Environment(\.scenePhase) private var scenePhase

    init() { JKFont.applyToNavigationBars() }

    /// Dienste des Kerns mit allen Texten in der gewählten Sprache.
    @MainActor
    private static func services() -> CoreServices {
        LanguageChoice.syncCore()
        let core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
        // Die App zeigt ihre eigene Bezahlseite (`PremiumView`, geöffnet über `MapFocus`), nie die des Kerns.
        core.isPaywallPresented = false
        return core
    }

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { _, next in PlanView(onContinue: next) },
                main: { RootView() }
            )
            .modifier(DuskLook())
            .environment(core)
            .environment(wind)
            .environment(location)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.onboardingHero, AnyView(WelcomeHero()))
            .font(JKFont.body)
            // Abschnittsköpfe in Satzschreibung statt grauer Großbuchstaben.
            .textCase(nil)
            // Schrift wächst bis gut zur doppelten Größe mit; darüber zerfallen auch kurze Wörter in Bruchstücke.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .environment(\.locale, LanguageChoice.locale)
            .id(language)
            .onChange(of: language) { _, _ in core = Self.services() }
            // Prüfung 22.12. (P1): beim Zurückkehren und alle 10 Minuten alten Wind verwerfen und Apple Wetter neu fragen.
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { Task { await refreshWind() } }
            }
            .task {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(600))
                    await refreshWind()
                }
            }
        }
        .modelContainer(for: [Revier.self, Facility.self, Harvest.self, Sighting.self])
    }

    @MainActor
    private func refreshWind() async {
        wind.revalidate()
        if let place = wind.lastPlace { await wind.refresh(at: place) }  // nur Reviermitte, nie der eigene Standort
    }
}
