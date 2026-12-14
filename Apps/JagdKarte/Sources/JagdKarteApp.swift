import SwiftUI
import SwiftData
import PhotoCore

@main
struct JagdKarteApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    @State private var wind = WindStore()
    @State private var location = LocationProvider()
    @AppStorage(LanguageChoice.storageKey) private var language = ""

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
            .environment(\.locale, LanguageChoice.locale)
            .id(language)
        }
        .modelContainer(for: [Revier.self, Facility.self, Harvest.self, Sighting.self])
    }
}
