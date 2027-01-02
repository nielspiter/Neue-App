import Foundation
import PhotoCore

/// Welche Nummer der Hinweis bei sehr hohen Werten nennt. Es zählt das Land, das im iPhone eingestellt ist, nie die Sprache:
/// Portugiesisch spricht man auch in Brasilien. Steht das Land nicht in der Liste, nennt der Hinweis keine Nummer, sondern den
/// „örtlichen Notruf“. Neue Einträge nur mit amtlicher Quelle.
enum EmergencyCall {
    /// EU: überall 112 (Europäische Kommission, digital-strategy.ec.europa.eu/en/policies/112).
    private static let union: Set<String> = ["AT", "BE", "BG", "CY", "CZ", "DE", "DK", "EE", "ES", "FI", "FR", "GR", "HR", "HU", "IE", "IT",
                                             "LT", "LU", "LV", "MT", "NL", "PL", "PT", "RO", "SE", "SI", "SK"]

    /// Nummern, unter denen dort der Rettungsdienst zu rufen ist (Quellen gelesen im Dezember 2026 als Suchauszug).
    private static let others: [String: String] = [
        "CH": "144",  // ch.ch, „Alarmierung“
        "GB": "999",  // nhs.uk, „Chest pain“
        "US": "911",  // cdc.gov, „About Heart Attack Symptoms“
        "CA": "911",  // alberta.ca, „What to expect when calling 911“
        "MX": "911",  // gob.mx/911
        "BR": "192",  // gov.br, SAMU 192
        "AU": "000",  // healthdirect.gov.au, „Calling triple zero“
        "NZ": "111"   // govt.nz, „111 emergency service“
    ]

    static func number(region: String?) -> String? {
        guard let code = region?.uppercased() else { return nil }
        return union.contains(code) ? "112" : others[code]
    }

    /// Zu welchem Land die Nummer gehört, und was auf Reisen gilt: Das iPhone kennt nur das eingestellte Land, nicht den Aufenthaltsort.
    /// `nil`, wenn der Hinweis keine Nummer nennt.
    static func place(region: String? = Locale.current.region?.identifier) -> String? {
        guard let region, let number = number(region: region),
              let country = LanguageChoice.locale.localizedString(forRegionCode: region.uppercased()) else { return nil }
        return T("veryhigh.emergency.place", country, number)
    }

    /// Ruft die Nummer des eingestellten Landes an; iOS fragt vorher nach. `nil`, wenn der Hinweis keine Nummer nennt.
    static func url(region: String? = Locale.current.region?.identifier) -> URL? {
        number(region: region).flatMap { URL(string: "tel:" + $0) }
    }

    static func text(region: String? = Locale.current.region?.identifier) -> String {
        number(region: region).map { T("veryhigh.emergency", $0) } ?? T("veryhigh.emergency.local")
    }
}
