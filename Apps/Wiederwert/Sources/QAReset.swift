import Foundation
import SwiftData

/// WW-0175: Startargument `-qaReset YES` (nur Debug-Bauten, für die UI-Rundgänge in `UITests/`): Die App startet wie nach
/// einer frischen Installation – gespeicherte Einstellungen (Zustimmung, Fragebogen, Börsen-Einrichtung, Zähler) und
/// alle Teile werden gelöscht, bevor irgendetwas sie liest. Startargumente selbst bleiben (eigener Bereich). In
/// Release-Bauten ohne Wirkung.
enum QAReset {
    static let argument = "qaReset"

    static func runIfRequested(defaults: UserDefaults = .standard, bundleID: String? = Bundle.main.bundleIdentifier) {
        guard isRequested(defaults: defaults), let bundleID else { return }
        defaults.removePersistentDomain(forName: bundleID)
        if let container = try? ModelContainer(for: ClosetItem.self) {
            let context = ModelContext(container)
            let all: [ClosetItem] = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
            for item in all { context.delete(item) }
            try? context.save()
        }
        PhotoStackStore.clear()
    }

    static func isRequested(defaults: UserDefaults = .standard) -> Bool {
        #if DEBUG
        return defaults.bool(forKey: argument)
        #else
        return false
        #endif
    }
}
