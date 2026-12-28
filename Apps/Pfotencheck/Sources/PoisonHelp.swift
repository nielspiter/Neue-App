import Foundation

/// Giftauskunft, die auch bei Tieren hilft. Nur Länder, deren Nummer am 28.12.2026 auf der Seite der Stelle selbst (oder bei PDSA) zu finden war;
/// überall sonst zeigt die App nur die Suche nach dem tierärztlichen Notdienst. Belege und Kosten: APP.md, Abschnitt „Nummern“.
/// Bewusst weggelassen: Deutschland (kein gemeinsamer Giftnotruf für Tiere), Schweiz und Belgien (Seiten nennen für Tierhalter zuerst die Praxis).
struct PoisonHelp: Equatable {
    let region: String
    /// Name der Stelle, in der Sprache des Landes.
    let name: String
    let phone: String
    /// Text-Schlüssel: Zeiten und, soweit belegt, Kosten.
    let infoKey: String

    static let all = [
        PoisonHelp(region: "AT", name: "Vergiftungsinformationszentrale", phone: "+4314064343", infoKey: "poison.info.AT"),
        PoisonHelp(region: "FR", name: "CNITV", phone: "+33478871040", infoKey: "poison.info.FR"),
        PoisonHelp(region: "GB", name: "Animal PoisonLine", phone: "+441202509000", infoKey: "poison.info.GB"),
        PoisonHelp(region: "US", name: "ASPCA Poison Control", phone: "+18884264435", infoKey: "poison.info.US")
    ]

    /// Nach der Region des iPhones, nicht nach der Sprache: Wer Deutsch spricht, ist nicht immer in Deutschland.
    static func current(_ region: String? = Locale.current.region?.identifier) -> PoisonHelp? { all.first { $0.region == region } }

    var url: URL? { URL(string: "tel:" + phone) }
}
