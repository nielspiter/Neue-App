import Foundation

/// Was das feste Betrugs-Netz an einem Text gefunden hat.
struct ScamFinding: Equatable, Sendable {
    enum Level: Int, Sendable { case none, unclear, caution }

    var level: Level = .none
    var signals: Set<String> = []

    /// Schlüssel der festen Sätze, die den Verdacht begründen (höchstens drei).
    var reasonKeys: [String] {
        guard level != .none else { return [] }
        var keys: [String] = []
        for signal in ScamNet.reasonOrder where signals.contains(signal) {
            guard let key = ScamNet.rules.reasons[signal], !keys.contains(key) else { continue }
            keys.append(key)
        }
        return Array(keys.prefix(3))
    }

    var verdict: ScamVerdict {
        switch level {
        case .caution: return .caution
        case .unclear: return .unclear
        case .none: return .likelyHarmless
        }
    }

    static let nothing = ScamFinding()
}

/// Festes Betrugs-Netz: erkennt bekannte Merkmale auf dem iPhone, ohne KI, Internet, Zustimmung oder Abo. Die Regeln stehen in
/// netz/regeln.py und gelten wortgleich im Rezept `askhelper`. „Nichts gefunden“ heißt nie „sicher“.
enum ScamNet {
    struct Rules: Decodable {
        struct Signal: Decodable {
            let sentence: Bool
            let any: [String]
            let unless: [String]
        }
        let official: [String]
        let signals: [String: Signal]
        let caution: [[String]]
        let unclear: [[String]]
        let reasons: [String: String]
        let assure: [String]
        let assureUnless: [String]
        let assureAlways: [String]
        let repeats: [String]
        let repeatsUnless: [String]
    }

    private struct Signal {
        let name: String
        let isSentence: Bool
        let any: [NSRegularExpression]
        let unless: [NSRegularExpression]
    }

    static let rules: Rules = {
        do { return try JSONDecoder().decode(Rules.self, from: Data(ScamRules.json.utf8)) } catch { fatalError("ScamRules: \(error)") }
    }()

    /// Das Wichtigste zuerst: Geheimes, Fremde am Computer, Geld, dann Druck und Links.
    static let reasonOrder = [
        "secret", "code", "askCode", "approve", "personal", "remote", "gift", "giftBuy", "number", "numberMe", "shock", "bail", "takeover", "renew", "pickup", "fetch", "envelope", "safe", "withdraw", "tech", "support", "url", "link", "parcelFee",
        "lend", "demand", "helpSum", "newAccount", "repay", "gains", "recover", "payHere", "prize", "won", "stranger", "invest", "job", "advance", "door", "dating", "urgentPay", "refund", "lock", "threat", "robot", "blackmail", "orElse", "cutoff", "secrecy", "hush", "notMe",
        "urgent", "police", "amount", "pay", "call"
    ]

    private static let signals: [Signal] = rules.signals.map { name, signal in
        Signal(name: name, isSentence: signal.sentence, any: compile(signal.any), unless: compile(signal.unless))
    }
    private static let assure = compile(rules.assure)
    private static let assureUnless = compile(rules.assureUnless)
    private static let assureAlways = compile(rules.assureAlways)

    private static func compile(_ patterns: [String]) -> [NSRegularExpression] {
        patterns.map { pattern in
            guard let regex = try? NSRegularExpression(pattern: pattern) else { fatalError("ScamRules: \(pattern.prefix(80))") }
            return regex
        }
    }

    private static func hits(_ regexes: [NSRegularExpression], _ text: String) -> Bool {
        let range = NSRange(text.startIndex..., in: text)
        return regexes.contains { $0.firstMatch(in: text, range: range) != nil }
    }

    static func check(_ text: String) -> ScamFinding {
        let plain = PlainText.plain(text)
        let whole = PlainText.oneLine(plain)
        guard !whole.isEmpty else { return .nothing }
        let sentences = PlainText.sentences(plain)
        var found: Set<String> = []
        for signal in signals {
            let parts = signal.isSentence ? sentences : [whole]
            if parts.contains(where: { hits(signal.any, $0) && !hits(signal.unless, $0) }) { found.insert(signal.name) }
        }
        let links = links(in: text)
        if links.foreign { found.insert("url") }
        if links.foreign || (found.contains("linkWord") && !links.any) { found.insert("link") }
        let level: ScamFinding.Level
        if rules.caution.contains(where: { found.isSuperset(of: $0) }) {
            level = .caution
        } else if rules.unclear.contains(where: { found.isSuperset(of: $0) }) {
            level = .unclear
        } else {
            level = .none
        }
        return ScamFinding(level: level, signals: found)
    }

    /// Gehört diese Frage in den Betrugs-Check? Sie zeigt ein Merkmal oder fragt selbst danach („Ist das Betrug?“).
    static func isFraudQuestion(_ finding: ScamFinding) -> Bool {
        finding.level != .none || finding.signals.contains("asks")
    }

    /// Text auf einem Foto im Bereich „Fragen“: Ein einzelnes Merkmal genügt nicht, sonst wäre jedes Kartengerät mit „PIN eingeben“ ein Verdacht.
    static func isFraudPhoto(_ finding: ScamFinding) -> Bool {
        finding.level == .caution && finding.reasonKeys.count >= 2
    }

    /// „Diese Nachricht ist sicher“, „Sie können den Link antippen“: Solche Sätze der KI erscheinen bei einer Prüfung nie.
    static func isAssurance(_ text: String) -> Bool {
        PlainText.sentences(PlainText.plain(text)).contains {
            hits(assureAlways, $0) || (hits(assure, $0) && !hits(assureUnless, $0))
        }
    }

    /// Text ohne solche Sätze.
    static func withoutAssurances(_ text: String) -> String {
        guard isAssurance(text) else { return text }
        return PlainText.sentencesWithMarks(text).filter { !isAssurance($0) }.joined(separator: " ")
    }

    private static let repeats = compile(rules.repeats)
    private static let repeatsUnless = compile(rules.repeatsUnless)

    /// Rat der KI, der nur „Nichts zahlen und nichts antippen“ wiederholt. Sagt er auch, was zu tun ist (anrufen, sperren), bleibt er.
    static func repeatsFixedAdvice(_ text: String) -> Bool {
        let plain = PlainText.oneLine(PlainText.plain(text))
        return hits(repeats, plain) && !hits(repeatsUnless, plain)
    }

    // MARK: Adressen

    /// Beliebige Endung („hmrc-refund.claims“, „bank.example/login“): klein geschrieben und mit Bindestrich, Ziffer oder Pfad,
    /// sonst wäre jeder fehlende Leerschritt nach einem Punkt eine Adresse. Dateien und E-Mail-Adressen zählen nicht.
    private static let otherLink = compile([
        #"(?<![\p{L}\p{N}@._/-])(?=[\p{L}\p{N}.-]*[-\d]|[\p{L}.]+/[^\s])[\p{L}\p{N}-]*\p{L}[\p{L}\p{N}-]*(?:\.[\p{L}\p{N}-]+)*\.(?!(?:pdf|jpe?g|png|heic|docx?|xlsx?|txt|mp[34]|zip|uhr|std|min|nr|str)\b)[a-z]{2,24}(?![\p{L}\p{N}@-])(?:/[^\s<>"“”„]*)?"#
    ])[0]

    private static let linkPattern = compile([
        #"(?:https?://|www\.)[^\s<>"“”„]+|(?<![\p{L}\p{N}@._-])[\p{L}\p{N}-]+(?:\.[\p{L}\p{N}-]+)*\.(?:com|net|org|info|biz|de|at|ch|eu|uk|fr|es|it|pt|nl|be|pl|br|us|ie|ly|me|io|co|cc|ru|cn|top|xyz|online|site|shop|club|live|app|link|click|vip|icu|support|help|page|dev|store|tk|ml|ga|cf|gq|to|gl|gd|am|id|in)(?![\p{L}\p{N}@-])(?:/[^\s<>"“”„]*)?"#
    ])[0]

    private static func matches(_ pattern: NSRegularExpression, _ text: String) -> [String] {
        pattern.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap { Range($0.range, in: text).map { String(text[$0]) } }
    }

    /// Gibt es eine Adresse, und ist mindestens eine davon keine bekannte echte?
    static func links(in text: String) -> (any: Bool, foreign: Bool) {
        let lower = text.lowercased()
        let found = matches(linkPattern, lower) + matches(otherLink, text).map { $0.lowercased() }
        let foreign = found.contains { link in
            let host = host(of: link)
            return !rules.official.contains { host == $0 || host.hasSuffix("." + $0) }
        }
        return (!found.isEmpty, foreign)
    }

    /// Wohin eine Adresse wirklich führt: bei „https://dhl.de@boese.example“ zu boese.example.
    private static func host(of link: String) -> String {
        var rest = Substring(link)
        for scheme in ["https://", "http://"] where rest.hasPrefix(scheme) { rest = rest.dropFirst(scheme.count) }
        let authority = rest.prefix { !"/?#\\".contains($0) }
        var host = String(authority.split(separator: "@", omittingEmptySubsequences: false).last ?? "")
        host = String(host.prefix { $0 != ":" })
        while let last = host.last, ".,;!)".contains(last) { host.removeLast() }
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }
}

/// Vereinfachter Text für die Prüfungen auf dem iPhone: klein, ohne Akzente und unsichtbare Zeichen; nachgeahmte (kyrillische,
/// griechische) Buchstaben werden zu lateinischen.
enum PlainText {
    private static let lookalikes: [Unicode.Scalar: String] = [
        "а": "a", "е": "e", "о": "o", "р": "p", "с": "c", "у": "y", "х": "x", "і": "i", "к": "k", "м": "m", "т": "t", "н": "h", "в": "b",
        "ο": "o", "α": "a", "ι": "i", "ß": "ss", "ł": "l", "ø": "o", "æ": "ae", "œ": "oe", "ı": "i", "’": "'", "‘": "'", "´": "'", "`": "'"
    ]

    static func plain(_ text: String) -> String {
        var result = ""
        var lastWasSpace = false
        for scalar in text.decomposedStringWithCompatibilityMapping.lowercased().unicodeScalars {
            switch scalar.properties.generalCategory {
            case .nonspacingMark, .format: continue
            default: break
            }
            if scalar != "\n", scalar.properties.isWhitespace {
                if !lastWasSpace { result += " " }
                lastWasSpace = true
                continue
            }
            lastWasSpace = false
            if let latin = lookalikes[scalar] { result += latin } else { result.unicodeScalars.append(scalar) }
        }
        return result
    }

    static func oneLine(_ plain: String) -> String {
        plain.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    private static let sentenceEnd = try? NSRegularExpression(pattern: #"[.!?;]+(?=\s|$)|\n+"#)

    /// Sätze samt Satzzeichen.
    static func sentencesWithMarks(_ text: String) -> [String] {
        guard let sentenceEnd else { return [text] }
        let marked = sentenceEnd.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: "$0\u{1}")
        return marked.split(separator: "\u{1}").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    static func sentences(_ plain: String) -> [String] {
        guard let sentenceEnd else { return [plain] }
        let marked = sentenceEnd.stringByReplacingMatches(in: plain, range: NSRange(plain.startIndex..., in: plain), withTemplate: "\u{1}")
        return marked.split(separator: "\u{1}").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }
}

/// Macht geheime Angaben unkenntlich, bevor ein Text das iPhone verlässt oder gespeichert wird: PIN, TAN, Passwort, Codes, IBAN,
/// Kartennummer, Ausweis- und Versicherungsnummern. Telefonnummern, Beträge und Daten bleiben stehen.
enum SecretFilter {
    static let mask = "•••"

    static func redacted(_ text: String) -> String {
        var result = maskIBANs(text)
        result = replace(result, cardPattern) { isCard($0) }
        for pattern in labelled { result = replace(result, pattern) { _ in true } }
        return result
    }

    static func containsMask(_ text: String) -> Bool { text.contains(mask) }

    private static func regex(_ pattern: String) -> NSRegularExpression {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else { fatalError("SecretFilter: \(pattern)") }
        return regex
    }

    private static let cardPattern = regex(#"(?<![\d+])([1-9]\d{3}(?:[ -]?\d){9,15})(?!\d)"#)

    /// Bezeichnung, wenige Zeichen, dann der Wert (erste Klammer).
    private static let labelled: [NSRegularExpression] = [
        // PIN, TAN, Geheimzahl, Prüfnummer: Ziffern
        regex(#"\b(?:pins?|pin-?(?:code|nummer)|(?:push|sms|photo|chip|m)?-?tans?|geheimzahl|geheimnummer|cvv2?|cvc2?|pincode|(?:karten)?prüfnummer|kod pin|codice pin|código pin|code pin)\b[^\d.!?\n]{0,24}?(\d(?:[ -]?\d){2,7})(?![\d]|[.:/,]\d| ?(?:€|euro|uhr|zł|£|\$|%|prozent|grad|cm|mm|kg|watt|volt))"#),
        // Codes nur, wenn es um Anmeldung, Bank oder Bestätigung geht. Fehlercode, QR-Code und der Code am Gerät bleiben stehen.
        regex(#"\b(?:(?:sms|bestätigungs|sicherheits|freigabe|aktivierungs|registrierungs|verifizierungs|zugangs|einmal|anmelde|login|bank(?:ing)?|entsperr|geheim)-?(?:codes?|kennwort|passwort)|(?:verification|confirmation|security|access|login|one-time|activation|bank|sms|secret) (?:code|passcode)|passcode|otp|code (?:de (?:confirmation|sécurité|vérification|validation)|secret|confidentiel|reçu)|(?:código|clave) (?:de (?:confirmación|seguridad|verificación|acceso|confirmação|segurança|verificação)|secret[ao]|sms)|codice (?:di (?:conferma|sicurezza|verifica|accesso)|segreto|sms|otp)|(?:bevestigings|beveiligings|verificatie|inlog|sms-?)codes?|kod (?:sms|weryfikacyjny|bezpieczeństwa|autoryzacyjny|potwierdzający))\b[^\d.!?\n]{0,24}?(\d(?:[ -]?\d){2,7})(?![\d]|[.:/,]\d| ?(?:€|euro|uhr|zł|£|\$|%|prozent|grad|cm|mm|kg|watt|volt))"#),
        regex(#"\b(?:(?:ihr|dein|mein|ihren|your|my|votre|mon|ton|su|tu|mi|suo|tuo|mio|seu|teu|meu|uw|je|mijn|twój|mój|pana|pani) (?:código |codice )?(?:codes?|clave|código|codice|kod))\b(?! (?:für|am|vom|von|on the|for the|of the|del|della|do|de la|van) )\s*(?:für \w+ |for \w+ )?(?:lautet|ist|is|est|es|è|é|to|:|=)\s*(\d(?:[ -]?\d){2,7})(?![\d]|[.:/,]\d| ?(?:€|euro|uhr|zł|£|\$|%|prozent|grad|cm|mm|kg|watt|volt))"#),
        // SMS der Banken und Dienste: „482913 ist Ihr Bestätigungscode“, „G-482913 is your Google verification code“
        regex(#"(?<![\d.,/])(?:[A-Z]{1,3}-)?(\d(?:[ -]?\d){3,7})\s+(?:ist|is|est|es|è|é|to|jest)\s+(?:(?:il|o|la|a|le|de) )?(?:ihr|dein|der|your|the|votre|ton|su|tu|suo|tuo|seu|teu|uw|je|jouw|twój|pana|pani|państwa)\b(?![^.!?\n]{0,30}(?:fehler|error|erreur|erro|fout|błęd))[^.!?\n]{0,40}?(?:codes?|kennwort|passwort|passcode|otp|pin|tan|código|clave|codice|kod)\b"#),
        // „Ich habe den Code 482913 per SMS bekommen“, „Die Bank schickte mir den Code 482913“; Code und SMS oder Bank im selben Satz
        regex(#"\b(?:code|kode|código|clave|codice|kod)\b[^\d.!?\n]{0,14}?(\d(?:[ -]?\d){3,7})(?![\d]|[.:/,]\d)(?=[^.!?\n]{0,60}\b(?:sms|bank\w*|whatsapp|text message|by text|google|paypal|banque|banco|banca|bekommen|erhalten|reçu|recibido|ricevuto|recebi\w*|received|ontvangen|gekregen|dostał\w*|otrzymał\w*))"#),
        regex(#"\b(?:sms|bank\w*|whatsapp|text message|google|paypal|banque|banco|banca)\b[^\d.!?\n]{0,60}\b(?:code|kode|código|clave|codice|kod)\b[^\d.!?\n]{0,14}?(\d(?:[ -]?\d){3,7})(?![\d]|[.:/,]\d)"#),
        // Sechs Ziffern nach „Der Code ist“ sind ein Einmalcode; Türen, Geräte und Fehler haben meist vier.
        regex(#"\b(?:der|the|le|el|il|o|de|ten) (?:code|kode|código|codice|kod) (?:ist|lautet|is|est|es|è|é|to|:)\s*(\d{6}|\d{3}[ -]\d{3})(?![\d]|[.:/,]\d)"#),
        // Passwort: Wort nach „ist“ oder „:“, das wie ein Passwort aussieht
        regex(#"\b(?:pass?w[oö]rt|passwords?|passcode|kennwort|mot de passe|contraseña|palavra-?passe|senha|wachtwoord|hasło|losungswort|geheimwort|kodewort)\b[^\n.!?:=]{0,16}?(?:[:=]|\b(?:ist|lautet|war|hei(?:ß|ss)t|is|was|est|es|è|é|jest|to)\b)\s*["„“»«']?((?=\S*[\d!?#$%&*+@_])[^\s"“”„«»']{4,40})"#),
        regex(#"\b(?:pass?w[oö]rt|passwords?|kennwort|mot de passe|contraseña|palavra-?passe|senha|wachtwoord|hasło)\s*[:=]\s*["„“»«']?([^\s"“”„«»'•]{4,40})"#),
        // Ausweis, Versicherung, Steuer, Konto: Nummern mit Bezeichnung
        regex(#"\b(?:(?:personal)?ausweis\w*|reisepass\w*|pass-?nummer|passport|id[- ]?card|identity card|national insurance|social security|ssn|medicare|nhs number|\w*versicherungsnummer|versichertennummer|steuer-?(?:id|nummer|identifikationsnummer)|kontonummer|kontonr\.?|account number|carte d'identit[ée]|passeport|s[ée]curit[ée] sociale|(?-i:DNI|NIE|NIF)|pasaporte|seguridad social|codice fiscale|carta d'identit[àa]|passaporto|cart[ãa]o de cidad[ãa]o|passaporte|bsn|burgerservicenummer|paspoort\w*|rijbewijs\w*|pesel|dow[oó]d\w*|paszport\w*|iban)\b[^\d\n!?]{0,20}?((?=[A-Z0-9-]*\d[A-Z0-9-]*\d[A-Z0-9-]*\d[A-Z0-9-]*\d[A-Z0-9-]*\d)[A-Z0-9-]{5,24}|\d(?:[ /-]?\d){5,16})(?![\d])"#),
        // US-Sozialversicherung ohne Bezeichnung
        regex(#"(?<![\d-])(\d{3}-\d{2}-\d{4})(?![\d-])"#)
    ]

    /// Ersetzt die erste Klammer jedes Treffers, von hinten nach vorn.
    private static func replace(_ text: String, _ pattern: NSRegularExpression, where isSecret: (String) -> Bool) -> String {
        let source = text as NSString
        let result = NSMutableString(string: text)
        for match in pattern.matches(in: text, range: NSRange(location: 0, length: source.length)).reversed() {
            let range = match.range(at: 1)
            guard range.location != NSNotFound, isSecret(source.substring(with: range)) else { continue }
            result.replaceCharacters(in: range, with: mask)
        }
        return result as String
    }

    /// Kartennummern haben 13 bis 19 Ziffern und eine Prüfziffer (Luhn).
    static func isCard(_ text: String) -> Bool {
        let digits = text.compactMap(\.wholeNumberValue)
        guard (13...19).contains(digits.count) else { return false }
        let sum = digits.reversed().enumerated().reduce(0) { sum, item in
            guard item.offset % 2 == 1 else { return sum + item.element }
            let double = item.element * 2
            return sum + (double > 9 ? double - 9 : double)
        }
        return sum % 10 == 0
    }

    private static let ibanLengths: [String: Int] = [
        "DE": 22, "AT": 20, "CH": 21, "LI": 21, "LU": 20, "FR": 27, "ES": 24, "IT": 27, "PT": 25, "NL": 18, "PL": 28, "BE": 16, "GB": 22, "IE": 22
    ]
    private static let ibanStart = regex(#"(?<![A-Z0-9])[A-Z]{2} ?\d{2}(?=[ -]?[A-Z0-9])"#)

    /// Eine IBAN hat je Land eine feste Länge; andere Länder erkennt die Prüfzahl.
    private static func maskIBANs(_ text: String) -> String {
        let source = text as NSString
        let result = NSMutableString(string: text)
        for match in ibanStart.matches(in: text, range: NSRange(location: 0, length: source.length)).reversed() {
            var letters = ""
            var ends: [Int: Int] = [:]
            var position = match.range.location
            while position < source.length, letters.count < 34 {
                let unit = source.character(at: position)
                guard let scalar = Unicode.Scalar(unit), scalar.isASCII else { break }
                let character = Character(scalar)
                if character.isLetter || character.isNumber {
                    letters.append(contentsOf: character.uppercased())
                    ends[letters.count] = position + 1
                } else if character != " " && character != "-" {
                    break
                }
                position += 1
            }
            let country = String(letters.prefix(2))
            let length: Int?
            if let known = ibanLengths[country] {
                length = letters.count >= known && letters.prefix(known).dropFirst(2).filter(\.isNumber).count >= 10 ? known : nil
            } else {
                length = letters.count < 15 || letters.filter(\.isNumber).count < 10 ? nil : (15...min(34, letters.count)).last { isIBAN(String(letters.prefix($0))) }
            }
            guard let length, let end = ends[length] else { continue }
            result.replaceCharacters(in: NSRange(location: match.range.location, length: end - match.range.location), with: mask)
        }
        return result as String
    }

    static func isIBAN(_ text: String) -> Bool {
        guard text.count >= 15 else { return false }
        var rest = 0
        for character in text.dropFirst(4) + text.prefix(4) {
            guard let value = Int(String(character), radix: 36) else { return false }
            rest = (rest * (value > 9 ? 100 : 10) + value) % 97
        }
        return rest == 1
    }
}
