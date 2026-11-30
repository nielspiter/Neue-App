import Foundation
import AppIntents
import Observation

/// Wunsch aus Siri oder der Kurzbefehle-App: Die App öffnet sich, `RootView` erledigt den Rest.
/// Wird nur im Arbeitsspeicher gehalten und nach dem Ausführen gelöscht; es wird nichts gespeichert oder gesendet.
@MainActor
@Observable
final class ShortcutRouter {
    /// `quickAdd` und `weight` kommen von den Schnellaktionen auf dem App-Symbol (`QuickActions.swift`).
    /// `screen`: Direktlink auf eine Bildschirm-ID aus C0, schon von der Schutzprüfung freigegeben (`DeepLink`).
    /// `neutral`: Ziel gesperrt oder unbekannt → Heute mit neutraler Zeile.
    enum Request: Equatable { case scan, today, quickAdd, weight, screen(ScreenID), neutral }

    static let shared = ShortcutRouter()
    var request: Request?
}

/// „Mahlzeit fotografieren“: öffnet GainPlate und startet gleich die Kamera.
struct OpenScanIntent: AppIntent {
    static var title: LocalizedStringResource = "intent.scan.title"
    static var description = IntentDescription("intent.scan.description")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        ShortcutRouter.shared.request = .scan
        return .result()
    }
}

/// „Heute in GainPlate“: öffnet GainPlate auf der Seite „Heute“.
struct OpenTodayIntent: AppIntent {
    static var title: LocalizedStringResource = "intent.today.title"
    static var description = IntentDescription("intent.today.description")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        ShortcutRouter.shared.request = .today
        return .result()
    }
}

/// „Wie steht mein Tag?“: Siri antwortet, ohne die App zu öffnen, aus denselben Tageswerten wie das Widget.
/// Die Antwort folgt dem Schutz-Zustand (G-31, `CareRules.siriAnswer`): im Schutzfall nur, was gegessen ist.
struct TodayStatusIntent: AppIntent {
    static var title: LocalizedStringResource = "intent.status.title"
    static var description = IntentDescription("intent.status.description")
    static var openAppWhenRun: Bool = false

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        // Gleiche Ablage wie `PlanStore` („gain.plan“), gelesen ohne die App zu starten.
        let plan = UserDefaults.standard.data(forKey: "gain.plan").flatMap { try? JSONDecoder().decode(GainPlan.self, from: $0) }
        // Zentrale Schutzprüfung (F5): zahlenarm und Schutzfall antworten ohne Zahlen.
        let gate: GateState = GateState.current(plan: plan)
        let answer = CareRules.siriAnswer(values: GainWidgetValues.read(from: GainWidget.store),
                                          state: CareState.current(plan: plan),
                                          display: ProtectionGate.display(.siri, gate),
                                          mealCount: GainWidget.readTodayMealCount(from: GainWidget.store))
        return .result(dialog: "\(answer)")
    }
}

/// Fertige Kurzbefehle für Siri und Spotlight, ohne Einrichtung. Deutsch und Englisch.
struct GainPlateShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenScanIntent(),
            phrases: [
                "Mahlzeit fotografieren mit \(.applicationName)",
                "Essen fotografieren mit \(.applicationName)",
                "\(.applicationName) Mahlzeit fotografieren",
                "Photograph a meal with \(.applicationName)",
                "Snap a meal in \(.applicationName)",
                "Log a meal photo in \(.applicationName)"
            ],
            shortTitle: "intent.scan.short",
            systemImageName: "camera"
        )
        AppShortcut(
            intent: OpenTodayIntent(),
            phrases: [
                "Heute in \(.applicationName)",
                "Zeig mir heute in \(.applicationName)",
                "\(.applicationName) heute öffnen",
                "Today in \(.applicationName)",
                "Show today in \(.applicationName)",
                "Open today in \(.applicationName)"
            ],
            shortTitle: "intent.today.short",
            systemImageName: "house"
        )
        AppShortcut(
            intent: TodayStatusIntent(),
            phrases: [
                "Wie steht mein Tag in \(.applicationName)",
                "Was habe ich heute gegessen in \(.applicationName)",
                "How is my day in \(.applicationName)",
                "What did I eat today in \(.applicationName)"
            ],
            shortTitle: "intent.status.short",
            systemImageName: "chart.bar"
        )
    }
}
