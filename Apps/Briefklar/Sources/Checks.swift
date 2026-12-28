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
        return signs + aiSigns(analysis)
    }

    private static func aiSigns(_ analysis: LetterAnalysis) -> [String] {
        (analysis.scamSignsRaw ?? []).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    // MARK: Verdacht

    /// „Stimmt, der Brief ist echt“ (in `LetterCase.checkedValues`).
    static let clearedKey = "scam:ok"

    /// Hinweise zum Vergleichen: eine Kontonummer mit falscher Prüfziffer ist meist nur falsch gelesen, nie ein Betrugszeichen.
    static func hints(for analysis: LetterAnalysis, checked: Set<String> = []) -> [String] {
        analysis.references.enumerated().filter { index, reference in
            IBANCheck.looksLikeIBAN(reference.value) && !IBANCheck.isValid(reference.value)
                && !checked.contains(ReplyTemplates.key(index, reference))
        }.map { T("scam.ibanInvalid", $0.element.value) }
    }

    /// Alle echten Zeichen zum Anzeigen, ohne die Hinweise zur Prüfziffer.
    static func warnings(for analysis: LetterAnalysis, country: String, checked: Set<String> = []) -> [String] {
        guard !checked.contains(clearedKey) else { return [] }
        let hints = Set(hints(for: analysis))
        return signs(for: analysis, country: country).filter { !hints.contains($0) }
    }

    private static let account = "account"
    /// Was dasselbe meint, zählt nur einmal: Zwei Sätze über das Konto sind ein Zeichen, nicht zwei.
    private static let themes: [(name: String, pattern: String)] = [
        ("voucher", #"gutschein|voucher|gift ?card|cadeau|tarjetas? regalo|buon[oi]|cartão|cartões|podarunk|krypto|crypto|cripto|kryptow|bitcoin"#),
        (account, #"iban|konto|bankverb|\baccount|compte|cuenta|\bconto\b|\bconta\b|rekening|\bkonta\b"#),
        ("link", #"\blinks?\b|\bqr\b|qr-?code|http|enlace|\blien\b|collegamento|\błącz"#),
        ("pressure", #"\b24\b|stunde|hours?\b|heures?\b|\bore\b|\bhoras?\b|\buur\b|godzin|zeitdruck|sofort|immediat|inmediat|immédiat|unverzüglich|droh|threat|menac|amenaz|minacci|ameaç|dreig|groź|pfänd|verhaft|arrest"#)
    ]

    /// Unabhängige Zeichen. Eins allein kann ein Lesefehler sein.
    static func evidence(for analysis: LetterAnalysis, country: String, checked: Set<String> = []) -> Set<String> {
        guard !checked.contains(clearedKey) else { return [] }
        var found = Set<String>()
        let ibans = analysis.references.map(\.value).filter(IBANCheck.looksLikeIBAN)
        if officialKinds.contains(analysis.sender.kind), ibans.contains(where: { IBANCheck.isValid($0) && IBANCheck.country($0) != country }) { found.insert(account) }
        let misread = ibans.contains { !IBANCheck.isValid($0) }
        for sign in aiSigns(analysis) {
            let theme = themes.first { sign.range(of: $0.pattern, options: [.regularExpression, .caseInsensitive]) != nil }?.name
            // Meldet die KI etwas zum Konto und ist die Nummer falsch gelesen, liegt es wohl daran.
            if theme == account, misread { continue }
            found.insert(theme ?? sign.lowercased())
        }
        return found
    }

    /// Verdacht erst ab zwei unabhängigen Zeichen. Er ordnet ein, verdrängt aber nie Frist, Gericht, Kündigung, Schritte oder Entwurf.
    static func isSuspicious(_ analysis: LetterAnalysis, country: String, checked: Set<String> = []) -> Bool {
        evidence(for: analysis, country: country, checked: checked).count >= 2
    }

    /// Soll zu dieser Art Frist „erst prüfen“ stehen statt der Forderung? Zum Zahlen genügt dafür ein einziges Zeichen.
    /// Ein Rechtsmittel bleibt immer genannt: Es verlangt nichts, es schützt.
    static func hidesDemand(_ kind: String, in analysis: LetterAnalysis, country: String, checked: Set<String> = []) -> Bool {
        let count = evidence(for: analysis, country: country, checked: checked).count
        guard count > 0, kind != "objection" else { return false }
        let isDunning = ["bill", "reminder", "warning"].contains(analysis.letterType) || analysis.sender.kind == "debt_collector"
        return count >= 2 || kind == "pay" || (isDunning && !analysis.amounts.isEmpty && kind != "appear")
    }
}
