import SwiftUI
import SwiftData
import PhotoCore

@main
struct JagdKarteApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    @State private var wind = WindStore()
    @State private var location = LocationProvider()
    @State private var sitPlan = SitPlan()
    @State private var focus = MapFocus()
    @AppStorage(LanguageChoice.storageKey) private var language = ""

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { answers, next in PlanView(role: answers["role"], onContinue: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(wind)
            .environment(location)
            .environment(sitPlan)
            .environment(focus)
            .environment(\.theme, AppRecipe.theme)
            .font(JKFont.body)
            // Blindtest Runde 4/5: Abschnittsköpfe in Satzschreibung statt grauer Großbuchstaben (iOS-Standard wirkt nach Vorlage).
            .textCase(nil)
            .environment(\.locale, LanguageChoice.locale)
            .id(language)
        }
        .modelContainer(for: [Revier.self, Facility.self, Harvest.self, Sighting.self], inMemory: ScreenshotSupport.empty)
    }
}
