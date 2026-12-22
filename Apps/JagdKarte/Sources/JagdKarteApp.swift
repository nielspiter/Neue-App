import SwiftUI
import SwiftData
import PhotoCore

@main
struct JagdKarteApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    @State private var wind = WindStore()
    @State private var location = LocationProvider()
    @AppStorage(LanguageChoice.storageKey) private var language = ""
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { _, next in PlanView(onContinue: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(wind)
            .environment(location)
            .environment(\.theme, AppRecipe.theme)
            .font(JKFont.body)
            // Blindtest Runde 4/5: Abschnittsköpfe in Satzschreibung statt grauer Großbuchstaben (iOS-Standard wirkt nach Vorlage).
            .textCase(nil)
            .environment(\.locale, LanguageChoice.locale)
            .id(language)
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
