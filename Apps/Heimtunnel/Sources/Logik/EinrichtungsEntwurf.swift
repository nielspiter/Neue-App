import Foundation

/// Angefangenes Einrichten: Wer zwischendurch zur FRITZ!Box wechselt oder angerufen wird, findet Adresse, Benutzer und Häkchen wieder, auch wenn
/// iOS Homevia inzwischen beendet hat. Kennwort und Schlüssel stehen hier nie: Die gehören nur in den Schlüsselbund.
struct EinrichtungsEntwurf: Codable, Equatable {
    static let schluessel = "einrichten.entwurf"

    var art: TunnelArt
    var adresse: String
    var konto: String
    var gruppe: String
    var name: String
    var erledigt: [String]

    init(_ e: EinrichtungsEingabe, erledigt: Set<String>) {
        art = e.art
        adresse = e.serverAdresse
        konto = e.konto
        gruppe = e.gruppe
        name = e.name
        self.erledigt = erledigt.sorted()
    }

    var istLeer: Bool { [adresse, konto, gruppe, name].allSatisfy(\.isEmpty) && erledigt.isEmpty }

    var eingabe: EinrichtungsEingabe {
        EinrichtungsEingabe(name: name, art: art, serverAdresse: adresse, konto: konto, gruppe: gruppe)
    }

    static func laden(_ d: UserDefaults = .standard) -> EinrichtungsEntwurf? {
        d.data(forKey: schluessel).flatMap { try? JSONDecoder().decode(EinrichtungsEntwurf.self, from: $0) }
    }

    func sichern(_ d: UserDefaults = .standard) {
        if istLeer { return Self.loeschen(d) }
        if let daten = try? JSONEncoder().encode(self) { d.set(daten, forKey: Self.schluessel) }
    }

    static func loeschen(_ d: UserDefaults = .standard) { d.removeObject(forKey: schluessel) }
}
