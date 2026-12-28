import Foundation

/// Prüfungen auf dem Gerät, unabhängig von der KI.
enum IBANCheck {
    /// Feste Länge je Land (nur die Länder, deren Konten in Briefen aus DE, AT und CH üblich sind).
    private static let lengths = ["DE": 22, "AT": 20, "CH": 21, "LI": 21, "LU": 20, "NL": 18, "BE": 16, "FR": 27, "IT": 27, "ES": 24, "PL": 28]

    /// „IBAN: DE89 …“ ohne den Vorsatz, damit auch so gelesene Nummern geprüft werden.
    static func plain(_ raw: String) -> String {
        let text = raw.uppercased().filter { !$0.isWhitespace }
        return text.replacingOccurrences(of: #"^(?:IBAN(?:-?NR\.?)?|KONTO(?:NUMMER)?)[:.\-]*(?=[A-Z]{2}\d{2})"#, with: "", options: .regularExpression)
    }

    /// Prüfziffer nach ISO 13616 (Modulo 97). Leerzeichen werden ignoriert.
    static func isValid(_ raw: String) -> Bool {
        let iban = plain(raw)
        guard iban.count >= 15, iban.count <= 34, iban.allSatisfy({ $0.isASCII && ($0.isLetter || $0.isNumber) }),
              iban.prefix(2).allSatisfy(\.isLetter) else { return false }
        if let length = lengths[String(iban.prefix(2))], iban.count != length { return false }
        let rearranged = iban.dropFirst(4) + iban.prefix(4)
        var remainder = 0
        for character in rearranged {
            let digits: String
            if let value = character.wholeNumberValue {
                digits = String(value)
            } else if let ascii = character.asciiValue {
                digits = String(Int(ascii) - 55)
            } else {
                return false
            }
            for digit in digits {
                remainder = (remainder * 10 + Int(String(digit))!) % 97
            }
        }
        return remainder == 1
    }

    /// Sieht der Wert wie eine IBAN aus (zwei Buchstaben, zwei Ziffern, Rest)?
    static func looksLikeIBAN(_ raw: String) -> Bool {
        let iban = plain(raw)
        guard iban.count >= 15 else { return false }
        let chars = Array(iban)
        return chars[0].isLetter && chars[1].isLetter && chars[2].isNumber && chars[3].isNumber
    }

    static func country(_ raw: String) -> String {
        String(plain(raw).prefix(2))
    }
}

/// Warnzeichen für gefälschte Briefe: die der KI plus eigene Regeln auf dem Gerät.
enum ScamCheck {
    /// Absender, die immer auf ein Konto im eigenen Land überweisen lassen.
    static let officialKinds: Set<String> = ["tax_office", "job_center", "employment_agency", "pension",
                                             "health_insurance", "court", "police", "authority"]

    static func signs(for analysis: LetterAnalysis, country: String = Letters.country) -> [String] {
        var signs: [String] = []
        for reference in analysis.references where IBANCheck.looksLikeIBAN(reference.value) {
            if !IBANCheck.isValid(reference.value) {
                signs.append(T("scam.ibanInvalid", reference.value))
            } else if officialKinds.contains(analysis.sender.kind), IBANCheck.country(reference.value) != country {
                signs.append(T("scam.ibanForeign", IBANCheck.country(reference.value)))
            }
        }
        let ai = (analysis.scamSignsRaw ?? []).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        return signs + ai
    }
}
