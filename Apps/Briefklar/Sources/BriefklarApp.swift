import SwiftUI
import SwiftData
import PhotoCore

@main
struct BriefklarApp: App {
    @State private var core: CoreServices
    @State private var badges = BadgeStore(badges: AppRecipe.badges)
    @AppStorage(AppLang.key) private var language = ""

    @MainActor init() {
        PostFont.styleBars()
        let demo = BriefklarApp.demoData()
        // Nur für das Bildschirmfoto der Schwärz-Vorschau (`-shotRedact YES -qaPhoto demo-scan.jpg`):
        // Zustimmung als gegeben setzen und den Foto-Ablauf sofort öffnen, damit die Vorschau erscheint.
        #if DEBUG
        let redactShot = UserDefaults.standard.bool(forKey: "shotRedact")
        #else
        let redactShot = false
        #endif
        if redactShot { AIConsent.give(for: AppRecipe.config.aiService) }
        let services = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo)
        if redactShot { services.wantsImmediateScan = true }
        // Nach dem Anlegen der Dienste: Der Kern setzt dort seine Texte auf den Stand der iPhone-Sprache.
        AppLang.applyToCore()
        _core = State(initialValue: services)
    }

    /// Beispiel-Ergebnis für den Demo-Modus. Der Brief ist immer eine Woche alt, damit Beispiel und Bildschirmfotos nicht
    /// mit der Zeit „überfällig“ werden. Die Erklärung kommt in der Sprache der App, der Brief bleibt deutsch.
    static func demoData() -> Data? {
        guard let url = Bundle.main.url(forResource: "DemoLetter", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        guard var analysis = try? JSONDecoder().decode(LetterAnalysis.self, from: data) else { return data }
        if let letterDate = Calendar.current.date(byAdding: .day, value: -7, to: .now) {
            let printed = "20.11.2026"
            analysis.letterDate = Letters.dayString(letterDate)
            let german = letterDate.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(Locale(identifier: "de_DE")))
            analysis.reply.body = analysis.reply.body.replacingOccurrences(of: printed, with: german)
        }
        analysis.useAppLanguage()
        return (try? JSONEncoder().encode(analysis)) ?? data
    }

    var body: some Scene {
        WindowGroup {
            AppRoot()
            .environment(core)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            // Auch der Foto-Ablauf des Kerns zeigt diese Bezahlseite.
            .environment(\.paywallPage, { close in AnyView(BriefPaywall(onClose: close)) })
            .environment(\.font, Font.post(.body))
            .environment(\.locale, AppLang.locale)
            // Bis gut zur doppelten Größe; darüber zerfielen auch kurze Wörter in Bruchstücke.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .modifier(DayWatcher())
            .onChange(of: language) { _, _ in
                AppLang.applyToCore()
                core.paywall = AppRecipe.paywall
            }
        }
        .modelContainer(for: LetterCase.self)
    }
}

/// Einstieg, danach der Hauptbereich; darüber die Bezahlseite.
struct AppRoot: View {
    @Environment(CoreServices.self) private var core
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
        .tint(Palette.ink)
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            BriefPaywall { core.isPaywallPresented = false }
                .environment(core)
                .environment(\.locale, AppLang.locale)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        }
    }
}
