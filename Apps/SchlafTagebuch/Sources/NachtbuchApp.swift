import SwiftUI
import SwiftData
import PhotoCore

@main
struct NachtbuchApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    @State private var engine = AlarmEngine.shared
    /// Gewählte Sprache (Profil → Sprache); ein Wechsel zeichnet alles neu.
    @AppStorage(AppSprache.key) private var language = ""
    /// Stand des Einstiegs, gemeinsam mit dem Kern: 0 = Begrüßung und Fragen, 1 = Plan, 2 = App.
    @AppStorage("core.stage") private var stage = 0

    var body: some Scene {
        WindowGroup {
            Group {
                switch stage {
                case 0: IntroView { withAnimation(.easeInOut) { stage = 1 } }
                case 1: PlanView { withAnimation(.easeInOut) { stage = 2 } }
                default:
                    // Der Kern zeigt hier die App und bei Bedarf die Bezahlseite.
                    CoreRoot(questions: [], onAnswers: { _ in }, plan: { _, next in PlanView(onContinue: next) }, main: { RootView() })
                }
            }
            .environment(core)
            .environment(engine)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppSprache.locale)
            .tint(Palette.accent)
            .id(language)
            .task { await core.purchases.loadProducts() }
            .onChange(of: language) { _, code in
                AppSprache.applyToSystem(code)
                // Bezahlseite sofort in der neuen Sprache.
                core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
                Task { await BedtimeReminder.refresh() }
            }
        }
        .modelContainer(for: [Night.self])
    }
}
