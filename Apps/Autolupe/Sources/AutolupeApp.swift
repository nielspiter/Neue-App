import SwiftUI
import PhotoCore

@main
struct AutolupeApp: App {
    @State private var core = AutolupeApp.services()
    @State private var store = GarageStore()
    @AppStorage(LupeLanguage.key) private var language = ""
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(Units.key) private var units = Units.km.rawValue

    init() {
        OpenAppReminders.start()
        // Geteilte PDF-Dateien vom letzten Mal wegräumen.
        ReportExport.cleanUp()
    }

    @MainActor private static func services() -> CoreServices {
        // Texte, Datum und Zahlen des Kerns in der Sprache, die im Profil gewählt ist.
        let language = LupeLanguage.current
        CoreText.apply(language: language.isEmpty ? nil : language, overrides: AppRecipe.coreTexts)
        return CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: AppRecipe.demoResult(isShot: UserDefaults.standard.bool(forKey: "shotScan")))
    }

    var body: some Scene {
        WindowGroup {
            AppRoot()
            .environment(core)
            .environment(store)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, LupeLanguage.locale)
            // Auch der Foto-Ablauf des Kerns zeigt diese Bezahlseite.
            .environment(\.paywallPage, { close in AnyView(LupePaywall(onClose: close)) })
            // Bis gut zur doppelten Größe; darüber zerfielen auch kurze Wörter in Bruchstücke.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            // Einheit und Sprache sofort wirksam: Ansichten neu aufbauen. Bei der Sprache entstehen die Dienste neu, weil die
            // Texte des Kerns (Bezahlseite, Zustimmung, Einstellungen) beim Anlegen gesetzt werden.
            .id("\(ObjectIdentifier(core).hashValue)|\(units)")
            .onChange(of: language) { _, _ in core = Self.services() }
            // War die Datei beim Start noch gesperrt (iPhone nicht entsperrt), jetzt erneut lesen.
            .onChange(of: scenePhase) { _, phase in if phase == .active { store.reloadIfLocked() } }
        }
    }
}

/// Einstieg: Begrüßung, danach der Hauptbereich; darüber die Bezahlseite.
struct AppRoot: View {
    @Environment(CoreServices.self) private var core
    @Environment(GarageStore.self) private var store
    @AppStorage(AppRoot.stageKey) private var stage = 0

    /// Schlüssel und Werte wie im Kern (0 = Begrüßung, 2 = fertig), damit `core.resetOnboarding()` wirkt.
    static let stageKey = "core.stage"

    var body: some View {
        @Bindable var core = core
        Group {
            if stage == 2 {
                RootView().transition(.opacity)
            } else {
                WelcomeView {
                    core.wantsImmediateScan = true
                    withAnimation(.easeInOut) { stage = 2 }
                }
                .transition(.opacity)
            }
        }
        .tint(Lupe.ac)
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            LupePaywall { core.isPaywallPresented = false }
                .environment(core)
                .environment(store)
                .environment(\.locale, LupeLanguage.locale)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        }
    }
}
