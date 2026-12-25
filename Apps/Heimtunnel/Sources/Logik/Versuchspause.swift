import Foundation

/// Pause zwischen den Versuchen des Auto-Schutzes, solange das Zuhause nicht antwortet.
/// iOS startet den Tunnel „bei Bedarf“ sofort wieder, sobald irgendeine App etwas lädt, und während jedes Versuchs (bis 15 s) kann das Internet
/// stocken. Abstellen kann die Erweiterung das nicht. Sie kann einen Start aber sofort ablehnen, dann bleibt das Internet frei. So wachsen die
/// Abstände: gleich, 15 s, 30 s, 1 und höchstens 2 Minuten. Der erste neue Versuch kommt sofort, weil zu Hause oft nur die Adresse neu ist.
/// Zwei WLANs mit derselben Router-Adresse kann `NetzKennung` nicht unterscheiden: Auch dort dauert es dann nie länger als 2 Minuten.
/// Kein Warten: nach einem Tipp auf „Verbinden“, ohne Auto-Schutz (Schalter in den iOS-Einstellungen), in einem anderen Netz, und mit Notbremse (dort ist das Internet ohnehin angehalten).
struct Versuchspause: Codable, Equatable {
    static let stufen: [TimeInterval] = [0, 15, 30, 60, 120]
    /// Älter als das gehört zu einem früheren Ausfall.
    static let verfall: TimeInterval = 1_800
    /// So lange stand ein Tunnel, der nicht mehr zum vorigen Ausfall zählt.
    static let stabil: TimeInterval = 120
    static let konto = "versuchspause"
    /// Steht so in der VPN-Konfiguration: Gerade sind Regeln des Auto-Schutzes eingeschaltet.
    static let autoMerker = "auto"

    var fehlversuche: Int
    var zuletzt: Date
    /// Kennung des Netzes beim letzten Versuch.
    var netz: String
    /// true = kein Fehlversuch: Hier meldet sich gerade jemand beim WLAN an. nil bei allen anderen (und in älteren Merkzetteln).
    var anmeldung: Bool? = nil

    var dauer: TimeInterval { Self.stufen[min(max(fehlversuche, 1), Self.stufen.count) - 1] }

    /// Gehört der letzte Fehlversuch zu einem Ausfall, der noch andauert? (Länger als die Pause und ein Versuch liegen sie nie auseinander.)
    func laeuftNoch(_ jetzt: Date) -> Bool { abs(jetzt.timeIntervalSince(zuletzt)) < dauer + 30 }

    /// Soll dieser Start abgelehnt werden? `automatisch`: Bei iOS sind Regeln des Auto-Schutzes eingeschaltet.
    static func ablehnen(_ p: Versuchspause?, netz: String, vonHand: Bool, notbremse: Bool, automatisch: Bool = true, jetzt: Date) -> Bool {
        guard let p, automatisch, !vonHand, !notbremse, p.netz == netz else { return false }
        let her = jetzt.timeIntervalSince(p.zuletzt)
        return her >= 0 && her < p.dauer
    }

    /// Stand nach einem Fehlversuch. `stand`: so lange stand der Tunnel davor (0 = kam gar nicht zustande).
    static func nachFehlversuch(_ p: Versuchspause?, netz: String, stand: TimeInterval, jetzt: Date) -> Versuchspause {
        let zaehltWeiter = p.map { $0.anmeldung != true && $0.netz == netz && abs(jetzt.timeIntervalSince($0.zuletzt)) < Self.verfall } ?? false
        let bisher = zaehltWeiter && stand < Self.stabil ? p?.fehlversuche ?? 0 : 0
        return Versuchspause(fehlversuche: min(bisher + 1, Self.stufen.count), zuletzt: jetzt, netz: netz)
    }

    /// Vor dem Öffnen der Anmeldeseite: Der Auto-Schutz lässt das Internet in diesem Netz die längste Pause lang in Ruhe, sonst hinge die Seite
    /// während eines Versuchs fest. Danach versucht er es von selbst.
    static func fuerAnmeldung(netz: String, jetzt: Date) -> Versuchspause {
        Versuchspause(fehlversuche: stufen.count, zuletzt: jetzt, netz: netz, anmeldung: true)
    }

    /// Meldet sich gerade jemand an? Dann ist ein abgelehnter Start kein Fehler.
    static func anmeldungLaeuft(_ p: Versuchspause?, jetzt: Date) -> Bool { p?.anmeldung == true && p?.laeuftNoch(jetzt) == true }

    /// Was die App beim Öffnen mit dem Merkzettel tut. Nach einem Fehlversuch sagt sie es und gibt gleich einen neuen frei. Die Pause für die
    /// Anmeldung bleibt, bis das WLAN frei ist: Wer nur kurz zurückschaut, dem hinge die Seite sonst wieder fest.
    static func beimOeffnen(_ p: Versuchspause, tunnelAus: Bool, regelnAktiv: Bool, jetzt: Date) -> (fehler: Bool, loeschen: Bool) {
        if p.anmeldung == true { return (false, !p.laeuftNoch(jetzt)) }
        return (tunnelAus && regelnAktiv && p.laeuftNoch(jetzt), true)
    }

    // MARK: Ablage (gemeinsamer Schlüsselbund von App und Erweiterung)

    static func laden() -> Versuchspause? {
        VerbindungsProtokoll.daten(konto).flatMap { try? JSONDecoder().decode(Versuchspause.self, from: $0) }
    }

    func sichern() {
        if let data = try? JSONEncoder().encode(self) { VerbindungsProtokoll.ablegen(data, konto: Self.konto) }
    }

    static func loeschen() { VerbindungsProtokoll.loeschen(konto) }
}
