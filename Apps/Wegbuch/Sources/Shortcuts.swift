import AppIntents
import Foundation
import Observation

/// Kurzbefehle (Kurzbefehle-App, Siri, Spotlight): „Fahrt starten“, „Fahrt beenden“, „Offene Fahrten zeigen“.
/// Die Kurzbefehle öffnen die App und hinterlegen nur einen Wunsch im `ShortcutRouter`; `RootView` führt ihn aus wie
/// ein Tippen im Plus-Menü (gleiche Regeln: Gratis-Grenze, Start sofort bei bekanntem Tachostand, sonst Aufzeichnen-Blatt).
/// So gibt es nur ein Buch (`LogbookStore` aus `WegbuchApp`), nie ein zweites, das dieselbe Datei schreibt.
enum ShortcutAction: String, Equatable {
    case startTrip
    case stopTrip
    case openInbox
}

/// Was die App für einen Kurzbefehl zeigt (reine Regel, in den Tests geprüft).
enum ShortcutRoute: Equatable {
    /// Eingang zeigen (läuft schon eine Fahrt, steht dort „Fahrt läuft seit …“).
    case inbox
    /// Wie „Fahrt starten / beenden“ im Plus-Menü.
    case record

    static func route(for action: ShortcutAction, isRunning: Bool) -> ShortcutRoute {
        switch action {
        case .startTrip: return isRunning ? .inbox : .record
        case .stopTrip: return isRunning ? .record : .inbox
        case .openInbox: return .inbox
        }
    }
}

/// Wunsch eines Kurzbefehls, bis `RootView` ihn abholt (auch nach einem Kaltstart oder erst nach der Einrichtung).
@MainActor
@Observable
final class ShortcutRouter {
    static let shared = ShortcutRouter()

    private(set) var pending: ShortcutAction?
    /// Das Buch der laufenden App (gesetzt in `WegbuchApp`), nur zum Lesen der Zahl offener Fahrten.
    @ObservationIgnored weak var store: LogbookStore?

    func request(_ action: ShortcutAction) {
        pending = action
    }

    /// Holt den Wunsch ab und leert ihn.
    func take() -> ShortcutAction? {
        let action = pending
        pending = nil
        return action
    }
}

struct StartTripIntent: AppIntent {
    static var title: LocalizedStringResource = LocalizedStringResource("shortcut.start.title")
    static var description = IntentDescription(LocalizedStringResource("shortcut.start.desc"))
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        ShortcutRouter.shared.request(.startTrip)
        return .result()
    }
}

struct StopTripIntent: AppIntent {
    static var title: LocalizedStringResource = LocalizedStringResource("shortcut.stop.title")
    static var description = IntentDescription(LocalizedStringResource("shortcut.stop.desc"))
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        ShortcutRouter.shared.request(.stopTrip)
        return .result()
    }
}

struct OpenInboxIntent: AppIntent {
    static var title: LocalizedStringResource = LocalizedStringResource("shortcut.inbox.title")
    static var description = IntentDescription(LocalizedStringResource("shortcut.inbox.desc"))
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let router = ShortcutRouter.shared
        router.request(.openInbox)
        let text: String
        if let count = router.store?.openTrips.count {
            switch count {
            case 0: text = T("shortcut.inbox.none")
            case 1: text = T("shortcut.inbox.one")
            default: text = T("shortcut.inbox.count", count)
            }
        } else {
            text = T("tab.inbox")
        }
        return .result(dialog: "\(text)")
    }
}

/// Fertige Kurzbefehle, sofort in der Kurzbefehle-App und für Siri verfügbar (jede Formulierung nennt den App-Namen).
/// Die Sätze unten sind Schlüssel; die Fassung je Sprache steht in Resources/<sprache>.lproj/AppShortcuts.strings (8 Sprachen).
struct KiloviaShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartTripIntent(),
            phrases: [
                "Fahrt mit \(.applicationName) starten",
                "\(.applicationName) Fahrt starten",
                "Start a trip with \(.applicationName)",
                "Start trip in \(.applicationName)"
            ],
            shortTitle: LocalizedStringResource("shortcut.start.title"),
            systemImageName: "play.circle"
        )
        AppShortcut(
            intent: StopTripIntent(),
            phrases: [
                "Fahrt mit \(.applicationName) beenden",
                "\(.applicationName) Fahrt beenden",
                "End the trip with \(.applicationName)",
                "Stop trip in \(.applicationName)"
            ],
            shortTitle: LocalizedStringResource("shortcut.stop.title"),
            systemImageName: "stop.circle"
        )
        AppShortcut(
            intent: OpenInboxIntent(),
            phrases: [
                "Offene Fahrten in \(.applicationName) zeigen",
                "\(.applicationName) Eingang öffnen",
                "Show open trips in \(.applicationName)",
                "Open \(.applicationName) inbox"
            ],
            shortTitle: LocalizedStringResource("shortcut.inbox.title"),
            systemImageName: "tray"
        )
    }
}
