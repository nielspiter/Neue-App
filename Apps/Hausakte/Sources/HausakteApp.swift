import SwiftUI
import PhotoCore

@main
struct HausakteApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    @State private var store = DocStore()
    /// Sprachauswahl unter „Ich“: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { _ in },
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(store)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            .id(language)
            .onChange(of: language) { _, _ in
                core.paywall = AppRecipe.paywall
            }
        }
    }
}

/// Einstellungen der App (nur lokal, UserDefaults).
enum Prefs {
    static let remindersKey = "akte.reminders"
    static let lockKey = "akte.lock"
    static let appearanceKey = "akte.appearance"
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
