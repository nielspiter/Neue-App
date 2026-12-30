import SwiftUI
import SwiftData
import Combine
import PhotoCore

@main
struct NachtbuchApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    @State private var engine = AlarmEngine.shared
    /// Gewählte Sprache (Profil → Sprache); ein Wechsel zeichnet alles neu.
    @AppStorage(AppSprache.key) private var language = ""
    /// Stand des Einstiegs, gemeinsam mit dem Kern: 0 = Begrüßung und Fragen, 1 = Plan, 2 = App.
    @AppStorage("core.stage") private var stage = 0

    init() {
        // Preise und Zahlen des Kerns in der Schreibweise der gewählten Sprache.
        TextLanguage.chosen = AppSprache.code
    }

    var body: some Scene {
        WindowGroup {
            Group {
                switch stage {
                case 0: IntroView { withAnimation(.easeInOut) { stage = 1 } }
                case 1: PlanView { withAnimation(.easeInOut) { stage = 2 } }
                default: RootView()
                }
            }
            .environment(core)
            .environment(engine)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppSprache.locale)
            .tint(Palette.ink)
            .id(language)
            .modifier(EveningDarkness())
            .task { await core.purchases.loadProducts() }
            .onChange(of: language) { _, code in
                AppSprache.applyToSystem(code)
                TextLanguage.chosen = AppSprache.code
                // Bezahlseite sofort in der neuen Sprache.
                core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
                Task { await BedtimeReminder.refresh() }
            }
        }
        .modelContainer(for: [Night.self])
    }
}

/// Abends von selbst dunkel (`EveningLook`), sonst wie das iPhone. Prüft jede halbe Minute und beim Zurückkehren in die App.
struct EveningDarkness: ViewModifier {
    @AppStorage(AlarmSettings.autoDarkKey) private var isOn = true
    @Environment(\.scenePhase) private var scenePhase
    @State private var now = Date.now
    private let clock = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    func body(content: Content) -> some View {
        content
            .preferredColorScheme(EveningLook.isDark(isOn: isOn, now: now) ? .dark : nil)
            .onReceive(clock) { now = $0 }
            .onChange(of: scenePhase) { _, phase in if phase == .active { now = .now } }
    }
}
