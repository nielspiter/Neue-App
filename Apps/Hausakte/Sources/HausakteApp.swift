import SwiftUI
import PhotoCore

@main
struct HausakteApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    @State private var store = DocStore()
    @State private var nav = AppNav()
    /// Sprachauswahl unter „Ich“: Wechsel zeichnet die ganze App neu, ohne Neustart. Reiter und Papier bleiben (`nav`).
    @AppStorage(AppLang.key) private var language = ""

    var body: some Scene {
        WindowGroup {
            AppRoot()
                .environment(core)
                .environment(store)
                .environment(nav)
                .environment(\.theme, AppRecipe.theme)
                .environment(\.locale, AppLang.locale)
                .id(language)
        }
    }
}

/// Einstieg: Begrüßung, danach der Hauptbereich; darüber die Bezahlseite. Eigene Fassung statt `CoreRoot`, weil der Kern
/// seine Texte in der iPhone-Sprache zeigt (nicht in der hier gewählten) und dort von Foto-Auswertungen spricht, die es
/// in Folenda nicht gibt.
struct AppRoot: View {
    @Environment(CoreServices.self) private var core
    @Environment(DocStore.self) private var store
    @Environment(AppNav.self) private var nav
    @AppStorage(AppRoot.stageKey) private var stage = 0
    @AppStorage(Prefs.appearanceKey) private var appearance = 0

    /// Schlüssel und Werte wie im Kern (0 = Begrüßung, 2 = fertig), damit `core.resetOnboarding()` wirkt.
    static let stageKey = "core.stage"

    var body: some View {
        @Bindable var core = core
        Group {
            if stage == 2 {
                RootView(nav: nav).transition(.opacity)
            } else {
                WelcomeView { scan in
                    if scan { core.wantsImmediateScan = true }
                    withAnimation(.easeInOut) { stage = 2 }
                }
                .transition(.opacity)
            }
        }
        .tint(Palette.tab)
        .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            FullAccessView { core.isPaywallPresented = false }
                .environment(core)
                .environment(\.locale, AppLang.locale)
        }
    }
}

/// Einstellungen der App (nur lokal, UserDefaults).
enum Prefs {
    static let remindersKey = "akte.reminders"
    static let lockKey = "akte.lock"
    static let appearanceKey = "akte.appearance"
    /// Antwort der Begrüßung („Was legen Sie zuerst ab?“): Mappe für das erste Papier, falls sein Text nichts verrät.
    static let firstFolderKey = "akte.firstFolder"

    static func reset(_ defaults: UserDefaults = .standard) {
        [remindersKey, lockKey, appearanceKey, firstFolderKey, AppLang.key].forEach { defaults.removeObject(forKey: $0) }
    }

    static func firstFolder(_ defaults: UserDefaults = .standard) -> Folder? {
        defaults.string(forKey: firstFolderKey).flatMap(Folder.init(rawValue:))
    }
}

/// Navigation zwischen den Reitern (SOLL.md P1: Akte · Fristen · [Scannen] · Notfallmappe · Ich).
@MainActor
@Observable
final class AppNav {
    enum Tab: String, CaseIterable { case archive, deadlines, emergency, me }
    var tab: Tab = .archive
    /// Papier, das als Deckblatt geöffnet werden soll (aus Start, Fristen, Suche).
    var openDoc: Doc?
    /// Scannen oder Einlesen von überall starten.
    enum Request { case scan, photos, files }
    var request: Request?
}
