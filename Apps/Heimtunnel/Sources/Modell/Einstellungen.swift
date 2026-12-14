import Foundation

/// Einstellungen für den Auto-Schutz (Plus). Lokal gespeichert.
struct AutoSchutzEinstellungen: Codable, Equatable {
    /// Tunnel automatisch in fremden WLANs.
    var aktiv: Bool = false
    /// Namen der WLANs, in denen kein Tunnel nötig ist (z. B. das eigene Zuhause).
    var vertrauteWLANs: [String] = []
    /// Auch im Mobilfunk automatisch tunneln.
    var mobilfunkSchuetzen: Bool = false

    /// Namen ohne Leerzeichen am Rand, ohne leere Einträge, ohne Doppelte (Reihenfolge bleibt).
    var bereinigteWLANs: [String] {
        var gesehen = Set<String>()
        var out: [String] = []
        for roh in vertrauteWLANs {
            let name = roh.trimmingCharacters(in: .whitespacesAndNewlines)
            if name.isEmpty || gesehen.contains(name) { continue }
            gesehen.insert(name)
            out.append(name)
        }
        return out
    }

    func istVertraut(_ wlan: String?) -> Bool {
        guard let wlan else { return false }
        return bereinigteWLANs.contains(wlan.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}
