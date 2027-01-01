import SwiftUI
import PhotoCore

@main
struct MonatsrestApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: AppRecipe.demoReceipt)
    @State private var store = BudgetStore()
    @AppStorage(MRLanguage.key) private var language = ""
    @AppStorage(MRAppearance.key) private var appearance = 0

    init() {
        MRLanguage.applyToCore()
        OpenAppReminders.start()
    }

    var body: some Scene {
        WindowGroup {
            MRLockGate { AppWurzel() }
                .environment(core)
                .environment(store)
                .environment(\.theme, AppRecipe.theme)
                .environment(\.locale, MRLanguage.locale)
                .environment(\.calendar, .app)
                .tint(MR.ac)
                .preferredColorScheme(MRAppearance.scheme(appearance))
                // Sprache gewechselt: alle Ansichten neu aufbauen.
                .id(language)
                .onChange(of: language) { _, _ in
                    MRLanguage.applyToCore()
                    core.paywall = AppRecipe.paywall
                    Task { await NoticeReminders.refresh(store) }
                }
        }
    }
}

/// Eigener Einstieg, dann der Hauptbereich. Ersetzt `CoreRoot` des Kerns, weil Fragebogen und Bezahlseite hier eigene sind;
/// der Stand liegt im selben Schlüssel, damit niemand die Einrichtung ein zweites Mal sieht.
struct AppWurzel: View {
    @Environment(CoreServices.self) private var core
    @Environment(BudgetStore.self) private var store
    /// 0 und 1 = Einrichtung noch offen, 2 = fertig.
    @AppStorage("core.stage") private var stage = 0

    var body: some View {
        @Bindable var core = core
        Group {
            if stage < 2 {
                Einstieg(store: store) { stage = 2 }
            } else {
                RootView()
            }
        }
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            Bezahlseite { core.isPaywallPresented = false }
        }
    }
}
