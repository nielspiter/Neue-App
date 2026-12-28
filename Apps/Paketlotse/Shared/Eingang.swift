import Foundation
import PhotoCoreShared

/// Eine Nummer, die aus einer anderen App geteilt wurde und auf die nächste Öffnung von Pakuno wartet.
struct GeteilteNummer: Codable, Equatable, Identifiable {
    var id = UUID()
    let number: String
    let carrierID: String
    var date = Date()
}

/// Kleine Ablage zwischen „Teilen“ und App (App-Gruppe auf dem iPhone, kein Netz). Nur Nummer und Dienst, nie der geteilte Text.
enum Eingang {
    static let store = SharedSnapshot(appGroup: "group.com.nielspiter.paketlotse")
    private static let listKey = "share.inbox"
    private static let freeKey = "share.free"
    private static let languageKey = "share.language"

    static func lesen(_ store: SharedSnapshot = Eingang.store) -> [GeteilteNummer] {
        store.string(listKey).flatMap { try? JSONDecoder().decode([GeteilteNummer].self, from: Data($0.utf8)) } ?? []
    }

    private static func schreiben(_ liste: [GeteilteNummer], _ store: SharedSnapshot) {
        guard !liste.isEmpty, let data = try? JSONEncoder().encode(liste) else { return store.set(nil as String?, for: listKey) }
        store.set(String(data: data, encoding: .utf8), for: listKey)
    }

    /// Dieselbe Nummer steht nur einmal da; die letzte Wahl des Dienstes gilt.
    static func ablegen(_ neu: GeteilteNummer, _ store: SharedSnapshot = Eingang.store) {
        schreiben(lesen(store).filter { $0.number != neu.number } + [neu], store)
    }

    /// Nur, was die App übernommen hat: Inzwischen Geteiltes bleibt liegen.
    static func entfernen(_ ids: Set<UUID>, _ store: SharedSnapshot = Eingang.store) {
        schreiben(lesen(store).filter { !ids.contains($0.id) }, store)
    }

    /// Freie Plätze, von der App gemeldet; `nil` = unbegrenzt.
    static func melden(frei: Int?, sprache: String, _ store: SharedSnapshot = Eingang.store) {
        store.set(frei ?? -1, for: freeKey)
        store.set(sprache.isEmpty ? nil : sprache, for: languageKey)
    }

    /// Passt noch eine Sendung in die Liste? Unbekannt (App noch nie offen) zählt als ja.
    static func hatPlatz(_ store: SharedSnapshot = Eingang.store) -> Bool {
        guard let frei = store.int(freeKey), frei >= 0 else { return true }
        return lesen(store).count < frei
    }

    /// In der App gewählte Sprache, leer = wie das iPhone.
    static func sprache(_ store: SharedSnapshot = Eingang.store) -> String { store.string(languageKey) ?? "" }

    /// „Alle Daten löschen“.
    static func leeren(_ store: SharedSnapshot = Eingang.store) {
        store.set(nil as String?, for: listKey)
        store.set(nil as Int?, for: freeKey)
        store.set(nil as String?, for: languageKey)
    }
}
