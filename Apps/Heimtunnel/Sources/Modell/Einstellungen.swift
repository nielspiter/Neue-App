import Foundation

/// Einstellungen für den Auto-Schutz (Plus). Lokal gespeichert.
struct AutoSchutzEinstellungen: Codable, Equatable {
    /// Tunnel automatisch in fremden WLANs.
    var aktiv: Bool = false
    /// Namen der WLANs, in denen kein Tunnel nötig ist (z. B. das eigene Zuhause).
    var vertrauteWLANs: [String] = []
    /// Auch im Mobilfunk automatisch tunneln.
    var mobilfunkSchuetzen: Bool = false
    /// Notbremse („Kill Switch“ beim Marktführer): Solange der Tunnel aufgebaut wird oder abreißt, lässt iOS keinen
    /// Verkehr am Tunnel vorbei. Drucker/Fernseher im selben WLAN bleiben erreichbar. Nachbesserung mit 53 Videos (14.12.2026).
    var notbremse: Bool = false

    init(aktiv: Bool = false, vertrauteWLANs: [String] = [], mobilfunkSchuetzen: Bool = false, notbremse: Bool = false) {
        self.aktiv = aktiv
        self.vertrauteWLANs = vertrauteWLANs
        self.mobilfunkSchuetzen = mobilfunkSchuetzen
        self.notbremse = notbremse
    }

    private enum CodingKeys: String, CodingKey { case aktiv, vertrauteWLANs, mobilfunkSchuetzen, notbremse }

    /// Ältere Dateien ohne `notbremse` laden weiter (Feld fehlt → aus).
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        aktiv = try c.decodeIfPresent(Bool.self, forKey: .aktiv) ?? false
        vertrauteWLANs = try c.decodeIfPresent([String].self, forKey: .vertrauteWLANs) ?? []
        mobilfunkSchuetzen = try c.decodeIfPresent(Bool.self, forKey: .mobilfunkSchuetzen) ?? false
        notbremse = try c.decodeIfPresent(Bool.self, forKey: .notbremse) ?? false
    }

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
