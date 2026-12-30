import Foundation
import Observation

/// Was noch nach Apple Health muss: nur die Kennungen, nie die Werte. Gesendet wird immer der Stand, der gerade gespeichert ist, eine
/// Messung nach der anderen. So überholt eine frühere Fassung nie eine spätere, gleich wie schnell jemand ändert, löscht oder zurückholt.
/// Die Liste übersteht das Schließen der App; was nicht ankam, kommt beim nächsten Durchgang noch einmal dran.
@MainActor
@Observable
final class HealthOutbox {
    nonisolated static let key = "pulsbuch.health.pending"

    private let defaults: UserDefaults
    private(set) var isRunning = false
    /// In diesem Durchgang nicht angekommen: erst beim nächsten wieder.
    private var held: Set<String> = []

    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    /// Bei jedem Zugriff frisch gelesen: „Alle Daten löschen“ leert auch diese Liste.
    var pending: [String] { defaults.stringArray(forKey: Self.key) ?? [] }

    func add(_ id: String) {
        guard !id.isEmpty else { return }
        held.remove(id)
        let list = pending
        if !list.contains(id) { defaults.set(list + [id], forKey: Self.key) }
    }

    private func remove(_ id: String) {
        let list = pending.filter { $0 != id }
        if list.isEmpty { defaults.removeObject(forKey: Self.key) } else { defaults.set(list, forKey: Self.key) }
    }

    /// Arbeitet die Liste ab. Läuft schon ein Durchgang, nimmt der auch das Neue mit.
    /// - Parameter current: der gespeicherte Stand; `nil` = gelöscht. Lässt er sich nicht lesen, gilt die Messung nicht als gelöscht.
    /// - Parameter send: legt den Stand ab oder nimmt ihn weg. `false`: nicht angekommen.
    func run(current: @MainActor (String) throws -> HealthSync.Export?,
             send: @MainActor (String, HealthSync.Export?) async -> Bool) async {
        guard !isRunning else { return }
        isRunning = true
        defer {
            isRunning = false
            held = []
        }
        while let id = pending.first(where: { !held.contains($0) }) {
            do {
                let item = try current(id)
                let hasArrived = await send(id, item)
                // Inzwischen alles gelöscht: nichts mehr anfassen.
                guard pending.contains(id) else { continue }
                if !hasArrived {
                    held.insert(id)
                } else if try current(id) == item {
                    remove(id)
                }
                // Sonst wurde sie während des Sendens geändert: Der neue Stand folgt sofort.
            } catch {
                held.insert(id)
            }
        }
    }
}
