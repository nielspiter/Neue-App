import SwiftUI
import SwiftData
import Combine
import PhotoCore

@main
struct NachtbuchApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    @State private var engine = AlarmEngine.shared
    @State private var undo = UndoCenter()
    /// Gewählte Sprache (Profil → Sprache); ein Wechsel zeichnet alles neu.
    @AppStorage(AppSprache.key) private var language = ""
    /// Stand des Einstiegs, gemeinsam mit dem Kern: 0 = Begrüßung und Fragen, 1 = Plan, 2 = App.
    @AppStorage("core.stage") private var stage = 0

    init() {
        OpenAppReminders.start()
        // Preise und Zahlen des Kerns in der Schreibweise der gewählten Sprache.
        TextLanguage.chosen = AppSprache.code
    }

    var body: some Scene {
        WindowGroup {
            Group {
                switch stage {
                case 0: IntroView { withAnimation(.easeInOut) { stage = 1 } }
                case 1: PlanView {
                    withAnimation(.easeInOut) { stage = 2 }
                    offerPlusAfterSetup()
                }
                default: RootView()
                }
            }
            .environment(core)
            .environment(engine)
            .environment(undo)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppSprache.locale)
            // Auch die Datumsräder im Eintrag zeigen den gregorianischen Kalender.
            .environment(\.calendar, AppSprache.calendar(device: .autoupdatingCurrent))
            .tint(Palette.ink)
            .id(language)
            .modifier(EveningDarkness())
            .task { await core.purchases.loadProducts() }
            .onChange(of: language) { _, code in
                undo.clear()
                AppSprache.applyToSystem(code)
                TextLanguage.chosen = AppSprache.code
                // Bezahlseite sofort in der neuen Sprache.
                core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
                Task { await BedtimeReminder.refresh() }
            }
        }
        .modelContainer(for: [Night.self])
    }

    /// Gleich nach der Einrichtung einmal das Angebot, mit „Schließen“ von Anfang an. Kurz danach, damit die App schon dasteht.
    private func offerPlusAfterSetup() {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            if SetupOffer.take(hasAccess: core.purchases.hasAccess), !engine.hasRung { core.isPaywallPresented = true }
        }
    }
}

/// Die Bezahlseite erscheint nach der Einrichtung höchstens einmal von selbst.
enum SetupOffer {
    static let key = "tintono.setupOfferShown"

    static func take(hasAccess: Bool, defaults: UserDefaults = .standard) -> Bool {
        guard !hasAccess, !defaults.bool(forKey: key) else { return false }
        defaults.set(true, forKey: key)
        return true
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
