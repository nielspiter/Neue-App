import SwiftUI
import PhotoCore

@main
struct SchaltpultApp: App {
    @State private var core: CoreServices
    @State private var store = TVStore()
    @State private var nav = AppNav()
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""
    /// Stand des Einstiegs im Kern (2 = fertig). Danach zeigt Zapuno sich selbst: Jeder Weg zum Kauf führt zu derselben Seite (`FullView`).
    @AppStorage("core.stage") private var stage = 0

    init() {
        let demo = Bundle.main.url(forResource: "DemoLabel", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
        _core = State(initialValue: CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demo))
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if stage == 2 { MainRoot() } else { intro }
            }
            .environment(core)
            .environment(store)
            .environment(nav)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            .tint(Palette.accent)
            .id(language)
            .onChange(of: language) { _, _ in
                core.paywall = AppRecipe.paywall
            }
        }
    }

    private var intro: some View {
        CoreRoot(
            questions: AppRecipe.questions,
            finishTitle: T("q.finish"),
            onAnswers: { answers in
                if let brand = answers["brand"] { UserDefaults.standard.set(brand, forKey: Prefs.brandKey) }
                // Marke bekannt: diese zuerst suchen. „Weiß ich nicht“: gleich das Typenschild fotografieren.
                if answers["brand"] == "unknown" { nav.showLabelScan = true }
                else if let b = answers["brand"].flatMap(TVBrand.init(rawValue:)) { nav.expectedBrand = b }
            },
            plan: { _, next in Color.clear.onAppear(perform: next) },
            main: { Color.clear }
        )
    }
}

/// Hauptbereich mit der einen Bezahlseite, auch für die Knöpfe des Kerns (Profil, verbrauchte Prüfungen).
private struct MainRoot: View {
    @Environment(CoreServices.self) private var core

    var body: some View {
        @Bindable var core = core
        RootView().fullScreenCover(isPresented: $core.isPaywallPresented) { FullView() }
    }
}

/// Einstellungen der App (nur lokal).
enum Prefs {
    static let brandKey = "schaltpult.brand"
    static let favouritesKey = "schaltpult.favourites"
    static let hapticsKey = "schaltpult.haptics"
}

/// Navigation zwischen den Bereichen.
@MainActor
@Observable
final class AppNav {
    enum Tab: String, CaseIterable, Identifiable {
        case pult, tafel, apps, devices, me
        var id: String { rawValue }
        var titleKey: String { "tab.\(rawValue)" }
        /// SF-Symbol der Menüleiste (Blindtest d).
        var symbol: String {
            switch self {
            case .pult: "av.remote"
            case .tafel: "square.grid.2x2"
            case .apps: "play.rectangle.on.rectangle"
            case .devices: "tv"
            case .me: "person.crop.circle"
            }
        }
    }
    /// Bereiche der Leiste: „Apps“ nur, wenn der Fernseher Apps starten kann.
    static func tabs(for brand: TVBrand?) -> [Tab] { Tab.allCases.filter { $0 != .apps || brand?.hasApps == true } }

    var tab: Tab = .pult
    /// „Fernseher hinzufügen“ im Bereich Geräte geöffnet.
    var addDevice = false
    var showKeyboard = false
    var showCheck = false
    var showLabelScan = false
    /// Dieser Fernseher soll neu gekoppelt werden (Bereich Geräte übernimmt).
    var repair: UUID?
    func pairAgain(_ d: TVDevice?) {
        guard let d else { return }
        repair = d.id
        tab = .devices
    }
    /// Bezahlseite „Zapuno Voll“.
    var showFull = false
    /// Marke aus dem Typenschild-Foto: Suche startet sofort und prüft diese Marke zuerst.
    var expectedBrand: TVBrand?
}
