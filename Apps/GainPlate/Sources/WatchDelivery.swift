import Foundation

/// GP-0370 (P6): Die Uhr-App ist gebaut, wird aber nicht mit ausgeliefert (`project.yml`: kein eingebettetes Uhr-Ziel). Solange
/// sie nicht im App-Paket liegt, verspricht die App sie nirgends: keine Seite „Apple Watch“, kein Treffer in der Suche, kein
/// Satz in der Widget-Anleitung. Liegt sie einmal im Paket, erscheint alles von selbst wieder.
enum WatchDelivery {
    static let isIncluded: Bool = isIncluded(in: Bundle.main.bundleURL)

    static func isIncluded(in app: URL) -> Bool {
        let folder: URL = app.appendingPathComponent("Watch")
        let found: [URL] = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        return found.contains { $0.pathExtension == "app" }
    }
}
