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

/// „Essen eintragen“ (E-19): öffnet GainPlate mit dem Blatt „Eintragen“ (Suche, Strichcode, eigene Zahlen).
struct OpenLogIntent: AppIntent {
    static var title: LocalizedStringResource = "intent.log.title"
    static var description = IntentDescription("intent.log.description")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        ShortcutRouter.shared.request = .quickAdd
        return .result()
    }
}

/// „Gewicht eintragen“: öffnet das gewohnte Blatt. Bei Essstörung kein Anstoß zum Wiegen: dann nur Heute
/// (gleiche Regel wie die Schnellaktion auf dem App-Symbol, `Protection.offersWeightQuickAction`).
struct OpenWeightIntent: AppIntent {
    static var title: LocalizedStringResource = "intent.weight.title"
    static var description = IntentDescription("intent.weight.description")
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        let plan = UserDefaults.standard.data(forKey: "gain.plan").flatMap { try? JSONDecoder().decode(GainPlan.self, from: $0) }
        ShortcutRouter.shared.request = Protection.offersWeightQuickAction(plan: plan) ? .weight : .today
        return .result()
    }
}

/// „Glas Wasser eintragen“ (E-33): trägt ein Glas ein, ohne die App zu öffnen. Nur wenn Wasser eingeschaltet ist;
/// sonst ein ruhiger Satz, wo es sich einschalten lässt. Nie eine Trinkaufforderung, nie ein Ziel in der Antwort.
struct LogWaterIntent: AppIntent {
    static var title: LocalizedStringResource = "intent.water.title"
    static var description = IntentDescription("intent.water.description")
    static var openAppWhenRun: Bool = false

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let on: Bool = ProtectionDefaults.bool(EverydaySettings.waterOnKey, default: EverydaySettings.waterOn)
        guard on else { return .result(dialog: "\(T("intent.water.off"))") }
        EverydayLog.standard.addGlass(1, on: .now)
        let count: Int = EverydayLog.standard.glasses(on: .now)
        return .result(dialog: "\(T("intent.water.done", count))")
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
        AppShortcut(
            intent: OpenLogIntent(),
            phrases: [
                "Essen eintragen mit \(.applicationName)",
                "\(.applicationName) Essen eintragen",
                "Log food in \(.applicationName)",
                "Log a meal in \(.applicationName)"
            ],
            shortTitle: "intent.log.short",
            systemImageName: "square.and.pencil"
        )
        AppShortcut(
            intent: OpenWeightIntent(),
            phrases: [
                "Gewicht eintragen mit \(.applicationName)",
                "\(.applicationName) Gewicht eintragen",
                "Log weight in \(.applicationName)",
                "Log my weight in \(.applicationName)"
            ],
            shortTitle: "intent.weight.short",
            systemImageName: "scalemass"
        )
        AppShortcut(
            intent: LogWaterIntent(),
            phrases: [
                "Glas Wasser eintragen mit \(.applicationName)",
                "\(.applicationName) Wasser eintragen",
                "Log a glass of water in \(.applicationName)",
                "Log water in \(.applicationName)"
            ],
            shortTitle: "intent.water.short",
            systemImageName: "drop"
        )
    }
}
