import Foundation

/// Wann anrufen, und wen. Allgemeine Warnzeichen nach der Liste „Urgent Maternal Warning Signs“ (CDC, Hear Her);
/// die App wertet nichts aus und beruhigt nie.
enum Warning {
    /// Sofort Praxis, Hebamme oder Klinik anrufen. Texte `urgent.call.<n>`.
    static let callNow = ["bleeding", "fluid", "movement", "pain", "headache", "swelling", "fever", "burning", "leg", "thoughts"]
    /// Sofort den Notruf wählen. Texte `urgent.sos.<n>`.
    static let emergency = ["unconscious", "seizure", "breath", "heavybleeding"]
    /// Nach Geburt oder Verlust.
    static let afterwards = ["bleeding", "fever", "pain", "breast", "leg", "thoughts"]

    static let numberKey = "bauch.callNumber"

    /// Medizinischer Notruf (Quellen: `QUELLEN.md`) für das Land des iPhones; `nil`, wenn sie nicht sicher bekannt ist (dann steht nur „Notruf wählen“ da).
    static func emergencyNumber(region: String) -> String? {
        switch region.uppercased() {
        case "US", "CA", "MX": return "911"
        case "AU": return "000"
        case "NZ": return "111"
        case "BR": return "192"
        case "GB": return "999"
        case "CH", "LI": return "144"
        // 112 ist in Norwegen die Polizei und wird erst weitergeleitet.
        case "NO": return "113"
        case "DE", "AT", "BE", "BG", "CY", "CZ", "DK", "EE", "ES", "FI", "FR", "GR", "HR", "HU", "IE", "IT", "LT", "LU", "LV", "MT", "NL",
             "PL", "PT", "RO", "SE", "SI", "SK", "IS": return "112"
        default: return nil
        }
    }

    /// Für welches Land die Nummer gilt. Die App kennt nur die Region aus den iPhone-Einstellungen, nicht den Aufenthaltsort.
    static func regionName(_ region: String) -> String {
        AppLanguage.locale.localizedString(forRegionCode: region) ?? region
    }

    /// Verweis zum Anrufen aus einer frei eingetippten Nummer („030 / 123-45“ → tel:03012345).
    static func telURL(_ text: String) -> URL? {
        var digits = text.filter { $0.isASCII && $0.isNumber }
        guard digits.count >= 3 else { return nil }
        if text.trimmingCharacters(in: .whitespaces).hasPrefix("+") { digits = "+" + digits }
        return URL(string: "tel:\(digits)")
    }
}

/// Prüft nur, ob eine Eingabe überhaupt stimmen kann (Tippfehler), nicht, ob sie gesund ist.
enum MeasureRules {
    static func isPlausible(_ kind: MeasureKind, value: Double, value2: Double = 0, unit: String = "") -> Bool {
        switch kind {
        case .weight: return (30...250).contains(value)
        case .bloodPressure: return (60...260).contains(value) && (30...160).contains(value2) && value > value2
        case .glucose: return unit == "mmol/l" ? (1...33).contains(value) : (20...600).contains(value)
        }
    }

    static func number(_ text: String) -> Double? {
        Double(text.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces))
    }
}
