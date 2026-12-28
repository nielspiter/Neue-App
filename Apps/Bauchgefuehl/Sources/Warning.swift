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
        case "CH", "LI", "AT": return "144"
        // 112 landet in Österreich bei der Polizei, die erst weitergibt.
        // 112 ist in Norwegen die Polizei und wird erst weitergeleitet.
        case "NO": return "113"
        case "DE", "BE", "BG", "CY", "CZ", "DK", "EE", "ES", "FI", "FR", "GR", "HR", "HU", "IE", "IT", "LT", "LU", "LV", "MT", "NL",
             "PL", "PT", "RO", "SE", "SI", "SK", "IS", "TR": return "112"
        case "RS", "MK": return "194"
        case "BA": return "124"
        case "JP": return "119"
        default: return nil
        }
    }

    /// Jemand zum Reden, Tag und Nacht. Nur Länder, für die eine Quelle vorliegt (`QUELLEN.md`).
    struct TalkLine: Equatable { let name: String; let number: String }

    static func talkLine(region: String) -> TalkLine? {
        switch region.uppercased() {
        case "DE": return TalkLine(name: "TelefonSeelsorge", number: "0800 1110111")
        case "AT": return TalkLine(name: "Telefonseelsorge", number: "142")
        case "CH", "LI": return TalkLine(name: "Die Dargebotene Hand", number: "143")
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

    /// Blutzucker in einer gemeinsamen Einheit, sonst stünden 90 mg/dl und 5,0 mmol/l in einer Kurve.
    static func plotted(_ value: Double, unit: String, as target: String) -> Double {
        guard unit != target else { return value }
        switch (unit, target) {
        case ("mg/dl", "mmol/l"): return value / 18.016
        case ("mmol/l", "mg/dl"): return value * 18.016
        default: return value
        }
    }

    static func number(_ text: String) -> Double? {
        Double(text.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces))
    }
}
