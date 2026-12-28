import SwiftUI
import PhotoCore

@main
struct SchaltpultApp: App {
    @State private var core: CoreServices
    @State private var store: TVStore
    @State private var nav: AppNav
    @State private var connector: Connector
    /// Sprachauswahl in „Ich“: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""
    /// Stand des Einstiegs im Kern (2 = fertig).
    @AppStorage(Prefs.stageKey) private var stage = 0

    init() {
        let core = AppRecipe.services()
        let store = TVStore(make: ShotArgs.client), nav = AppNav()
        let connector = Connector(store: store, nav: nav) { core.purchases.hasAccess }
        ShotArgs.apply(store: store, nav: nav, connector: connector)
        _core = State(initialValue: core)
        _store = State(initialValue: store)
        _nav = State(initialValue: nav)
        _connector = State(initialValue: connector)
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if stage == Prefs.stageDone { RootView() } else { IntroView() }
            }
            .modifier(SmallShot())
            .environment(core)
            .environment(store)
            .environment(nav)
            .environment(connector)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            .tint(Palette.blue)
            .id(language)
            .onChange(of: language) { _, _ in renew() }
            .onChange(of: nav.fresh) { _, _ in renew() }
        }
    }

    /// Der Kern liest seine Sätze nur beim Anlegen. Erst wenn die neuen Dienste den Kauf kennen, lösen sie die alten ab:
    /// Sonst stünde in „Ich“ kurz „gratis“.
    private func renew() {
        let next = AppRecipe.services()
        Task { @MainActor in
            await next.purchases.refreshEntitlements()
            core = next
            connector.hasAccess = { next.purchases.hasAccess }
        }
    }
}

/// Einstellungen der App (nur lokal).
enum Prefs {
    /// Antwort auf die frühere Frage nach der Marke; „Alle Daten löschen“ entfernt sie weiterhin.
    static let brandKey = "schaltpult.brand"
    static let favouritesKey = "schaltpult.favourites"
    /// Gehört dem Kern (`CoreRootStage`): So bleibt der Einstieg für alle erledigt, die ihn schon hinter sich haben.
    static let stageKey = "core.stage"
    static let stageDone = 2
}
