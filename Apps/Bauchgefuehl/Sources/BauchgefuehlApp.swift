import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct BauchgefuehlApp: App {
    @State private var core: CoreServices
    @State private var badges: BadgeStore
    @State private var dayClock = DayClock()
    @AppStorage(PregnancyPhase.key) private var phaseRaw = PregnancyPhase.active.rawValue
    /// Schritt des Kern-Einstiegs: 0 Begrüßung, 1 Termin, 2 App. Die Begrüßung zeichnet die App selbst (`WelcomePage`).
    @AppStorage("core.stage") private var stage = 0
    @AppStorage(AppLanguage.storageKey) private var language = AppLanguage.system.rawValue

    init() {
        UNUserNotificationCenter.current().delegate = OpenAppReminders.shared
        Pregnancy.migrate()
        ScreenshotSupport.prepareDefaults()
        // Geteilte PDF-Dateien vom letzten Mal wegräumen.
        ReportBuilder.cleanUp()
        _core = State(initialValue: Self.services())
        _badges = State(initialValue: BadgeStore(badges: AppRecipe.badges))
    }

    @MainActor private static func services() -> CoreServices {
        // Auch Datum und Zahlen des Kerns (Bezahlseite) folgen der Sprache der App.
        CoreText.apply(language: AppLanguage.selected == .system ? nil : AppLanguage.code)
        return CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall, demoResult: demoResult())
    }

    /// Das Beispiel gibt es nur für Bildschirmfotos. Fehlt im Bau die Adresse des Dienstes, sagt der Kern „Zurzeit nicht möglich“
    /// und zählt nichts, statt ein fremdes Ergebnis unter das eigene Foto zu setzen.
    static func demoResult(isScreenshot: Bool = ScreenshotSupport.isActive) -> Data? {
        guard isScreenshot else { return nil }
        return try? JSONEncoder().encode(DemoCheck.toast())
    }

    var body: some Scene {
        WindowGroup {
            Group {
                switch AppRoute.of(phaseRaw: phaseRaw) {
                case .closed(let phase):
                    ClosingView(phase: phase).tellsWhenNotSaved().modifier(UndoHost(lift: 8, tab: "")).tint(Pass.ink)
                case .tracking where stage == 0:
                    WelcomePage { withAnimation(.easeInOut) { stage = 1 } }
                case .tracking:
                    CoreRoot(
                        questions: AppRecipe.questions,
                        finishTitle: T("q.finish"),
                        onAnswers: { _ in },
                        plan: { _, next in DueDateSetupPage(onDone: next).tint(Pass.ink) },
                        main: { MainTabs() }
                    )
                }
            }
            .environment(core)
            .environment(dayClock)
            .environment(badges)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.paywallPage, PaywallPage { close in TrinotaPaywall(onClose: close) })
            .environment(\.locale, AppLanguage.locale)
            // Sprachwechsel wirkt sofort: Die Dienste entstehen neu, weil der Kern seine Texte beim Anlegen bekommt.
            .id(ObjectIdentifier(core))
            .onChange(of: language) { _, _ in
                core = Self.services()
                badges = BadgeStore(badges: AppRecipe.badges)
                Task { await SupplementLog.refreshText() }
            }
        }
        .modelContainer(for: Storage.models)
    }
}

/// Alles, was die App in ihrer Datenbank speichert. „Alles löschen“ geht dieselbe Liste durch; so kann nichts fehlen.
enum Storage {
    static let models: [any PersistentModel.Type] = [
        FoodCheck.self, CaffeineEntry.self, KickSession.self, Contraction.self, HealthValue.self,
        SymptomLog.self, Appointment.self, ListItem.self, BumpPhoto.self
    ]
}

/// Was die App zeigt. Nach dem Ende steht der ganze Kern-Einstieg nicht mehr in der Ansicht: Begrüßung, Terminfrage und
/// Bezahlseite können dann von keiner Stelle aus erscheinen.
enum AppRoute: Equatable {
    case tracking
    case closed(PregnancyPhase)

    static func of(phaseRaw: String) -> AppRoute {
        let phase = PregnancyPhase(rawValue: phaseRaw) ?? .active
        return phase.isClosed ? .closed(phase) : .tracking
    }
}

/// Abzeichen. Belohnt Nachschauen und Vorsorge, nie "viel essen" oder "wenig essen".
@MainActor
enum Achievements {
    static func evaluate(context: ModelContext, badges: BadgeStore) {
        let checks = (try? context.fetch(FetchDescriptor<FoodCheck>())) ?? []
        let caffeine = (try? context.fetch(FetchDescriptor<CaffeineEntry>())) ?? []
        badges.evaluate("first_check", when: !checks.isEmpty)
        badges.evaluate("label_reader", when: checks.contains { $0.analysis?.photoKind == "label" || $0.analysis?.photoKind == "packaged" })
        badges.evaluate("checks_10", when: checks.count >= 10)
        let streak = SupplementLog.streak()
        badges.evaluate("supplement_7", when: streak.best >= 7)
        badges.evaluate("supplement_30", when: streak.best >= 30)
        badges.evaluate("caffeine_calm", when: Caffeine.calmDays(caffeine) >= 7)
    }
}

/// Ist die App gerade offen, zeigt iOS eine fällige Mitteilung nur, wenn die App es ausdrücklich will. Sonst ginge die Erinnerung verloren.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    /// Die Mitteilungszentrale hält ihren Delegaten nicht fest.
    static let shared = OpenAppReminders()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}
