import Foundation

/// Pause zwischen den Versuchen des Auto-Schutzes, solange das Zuhause nicht antwortet.
/// iOS startet den Tunnel „bei Bedarf“ sofort wieder, sobald irgendeine App etwas lädt, und während jedes Versuchs (bis 15 s) kann das Internet
/// stocken. Abstellen kann die Erweiterung das nicht. Sie kann einen Start aber sofort ablehnen, dann bleibt das Internet frei. So wachsen die
/// Abstände: gleich, 15 s, 30 s, 1, 2 und höchstens 5 Minuten. Der erste neue Versuch kommt sofort, weil zu Hause oft nur die Adresse neu ist.
/// Kein Warten: nach einem Tipp auf „Verbinden“, in einem anderen Netz, und mit Notbremse (dort ist das Internet ohnehin angehalten).
struct Versuchspause: Codable, Equatable {
    static let stufen: [TimeInterval] = [0, 15, 30, 60, 120, 300]
    /// Älter als das gehört zu einem früheren Ausfall.
    static let verfall: TimeInterval = 1_800
    /// So lange stand ein Tunnel, der nicht mehr zum vorigen Ausfall zählt.
    static let stabil: TimeInterval = 120
    static let konto = "versuchspause"

    var fehlversuche: Int
    var zuletzt: Date
    /// Kennung des Netzes beim letzten Versuch.
    var netz: String

    var dauer: TimeInterval { Self.stufen[min(max(fehlversuche, 1), Self.stufen.count) - 1] }

    /// Gehört der letzte Fehlversuch zu einem Ausfall, der noch andauert? (Länger als die Pause und ein Versuch liegen sie nie auseinander.)
    func laeuftNoch(_ jetzt: Date) -> Bool { abs(jetzt.timeIntervalSince(zuletzt)) < dauer + 30 }

    /// Soll dieser Start abgelehnt werden?
    static func ablehnen(_ p: Versuchspause?, netz: String, vonHand: Bool, notbremse: Bool, jetzt: Date) -> Bool {
        guard let p, !vonHand, !notbremse, p.netz == netz else { return false }
        let her = jetzt.timeIntervalSince(p.zuletzt)
        return her >= 0 && her < p.dauer
    }

    /// Stand nach einem Fehlversuch. `stand`: so lange stand der Tunnel davor (0 = kam gar nicht zustande).
    static func nachFehlversuch(_ p: Versuchspause?, netz: String, stand: TimeInterval, jetzt: Date) -> Versuchspause {
        let zaehltWeiter = p.map { $0.netz == netz && abs(jetzt.timeIntervalSince($0.zuletzt)) < Self.verfall } ?? false
        let bisher = zaehltWeiter && stand < Self.stabil ? p?.fehlversuche ?? 0 : 0
        return Versuchspause(fehlversuche: min(bisher + 1, Self.stufen.count), zuletzt: jetzt, netz: netz)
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
