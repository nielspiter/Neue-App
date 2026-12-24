import Foundation

/// Notrufnummer des Landes, das im iPhone eingestellt ist. Unbekanntes Land: 112 (gilt in der ganzen EU und wird von
/// Mobiltelefonen in vielen weiteren Ländern weitergeleitet).
enum EmergencyNumber {
    private static let special: [String: String] = [
        "US": "911", "CA": "911", "MX": "911", "AR": "911",
        "BR": "192", "CL": "131", "CO": "123", "PE": "106",
        "GB": "999", "IE": "999",
        "AU": "000", "NZ": "111"
    ]

    static func number(region: String?) -> String {
        guard let region else { return "112" }
        return special[region.uppercased()] ?? "112"
    }

    static var current: String { number(region: Locale.current.region?.identifier) }
}

/// Krisentelefon des Landes: Gespräch mit einem Menschen, rund um die Uhr (Stand der Nummern: Dezember 2026, Quellen in APP.md).
struct CrisisLine: Equatable {
    let name: String
    /// So, wie man die Nummer liest.
    let display: String

    var dialURL: URL? { URL(string: "tel:" + display.filter { $0.isASCII && $0.isNumber }) }

    /// `nil` = für dieses Land ist keine Nummer hinterlegt; dann zeigt die App das weltweite Verzeichnis und den Notruf.
    static func line(region: String?, languageCode: String) -> CrisisLine? {
        switch region?.uppercased() {
        case "DE": return CrisisLine(name: "TelefonSeelsorge", display: "116 123")
        case "AT": return CrisisLine(name: "Telefonseelsorge", display: "142")
        case "CH": return CrisisLine(name: "Die Dargebotene Hand", display: "143")
        case "GB", "IE": return CrisisLine(name: "Samaritans", display: "116 123")
        case "US": return CrisisLine(name: "988 Suicide & Crisis Lifeline", display: "988")
        case "CA": return CrisisLine(name: "9-8-8 Suicide Crisis Helpline", display: "988")
        case "FR": return CrisisLine(name: "Numéro national de prévention du suicide", display: "3114")
        case "ES": return CrisisLine(name: "Línea 024", display: "024")
        case "IT": return CrisisLine(name: "Telefono Amico Italia", display: "02 2327 2327")
        case "PT": return CrisisLine(name: "Linha Nacional de Prevenção do Suicídio", display: "1411")
        case "NL": return CrisisLine(name: "113 Zelfmoordpreventie", display: "0800 0113")
        case "BE":
            return languageCode == "fr"
                ? CrisisLine(name: "Centre de Prévention du Suicide", display: "0800 32 123")
                : CrisisLine(name: "Zelfmoordlijn", display: "1813")
        case "PL": return CrisisLine(name: "Centrum Wsparcia", display: "800 70 2222")
        case "BR": return CrisisLine(name: "CVV", display: "188")
        case "AU": return CrisisLine(name: "Lifeline", display: "13 11 14")
        case "NZ": return CrisisLine(name: "1737, Need to talk?", display: "1737")
        default: return nil
        }
    }

    static var current: CrisisLine? {
        line(region: Locale.current.region?.identifier, languageCode: AppLanguageChoice.resolvedCode)
    }

    /// Weltweites Verzeichnis von Krisentelefonen.
    static let directory = URL(string: "https://findahelpline.com")!
}

/// Erkennt auf dem iPhone, ob jemand von Suizid oder Selbstverletzung schreibt. Dann zeigt die App sofort das Krisentelefon,
/// auch ohne Internet, ohne Zustimmung zur KI und wenn die Gratis-Fragen verbraucht sind. Lieber einmal zu oft als zu selten.
enum CrisisCheck {
    private static let phrases: [String] = [
        // Deutsch
        "selbstmord", "suizid", "mich umbringen", "bringe mich um", "bring mich um", "mir das leben nehmen", "mein leben beenden",
        "will nicht mehr leben", "mochte nicht mehr leben", "will sterben", "mochte sterben", "mir etwas antun", "mich selbst verletzen",
        // Englisch
        "suicide", "suicidal", "kill myself", "end my life", "want to die", "don't want to live", "do not want to live", "harm myself",
        // Französisch
        "me suicider", "me tuer", "envie de mourir", "veux mourir", "mettre fin a mes jours", "plus envie de vivre", "en finir avec la vie",
        // Spanisch, Italienisch, Portugiesisch
        "suicid", "matarme", "quiero morir", "quitarme la vida", "no quiero vivir", "acabar con mi vida",
        "uccidermi", "ammazzarmi", "voglio morire", "togliermi la vita", "non voglio piu vivere",
        "matar-me", "me matar", "quero morrer", "tirar a minha vida", "nao quero viver", "acabar com a minha vida",
        // Niederländisch
        "zelfmoord", "mezelf doden", "mezelf iets aandoen", "ik wil dood", "wil niet meer leven", "einde aan mijn leven",
        // Polnisch
        "samobojstw", "zabic sie", "chce umrzec", "nie chce zyc", "odebrac sobie zycie", "skonczyc ze soba"
    ]

    static func matches(_ text: String) -> Bool {
        let plain = text
            .replacingOccurrences(of: "’", with: "'")
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
        return phrases.contains { plain.contains($0) }
    }
}

/// Nimmt Internet-Adressen aus einer verdächtigen Nachricht, bevor sie an die Vertrauensperson geht:
/// Sonst stünde dort ein antippbarer Link zum Betrüger.
enum LinkCleaner {
    static func removingLinks(from text: String, replacement: String) -> String {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else { return text }
        let all = NSRange(text.startIndex..., in: text)
        var result = text
        for match in detector.matches(in: text, options: [], range: all).reversed() {
            guard let range = Range(match.range, in: result) else { continue }
            result.replaceSubrange(range, with: replacement)
        }
        return result
    }
}

/// Antworten, die der Kern auf dem iPhone zwischenspeichert (gleiche Frage, gleiche Antwort). Wer Zettel löscht, löscht auch diese Kopien.
enum AnswerCopies {
    static func clear(in folder: URL? = nil) {
        let standard = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("PhotoCoreResults", isDirectory: true)
        guard let target = folder ?? standard else { return }
        try? FileManager.default.removeItem(at: target)
    }
}

/// „Antwort melden“: Was in der Meldung steht. Verschickt wird sie nur vom Nutzer selbst, aus seiner eigenen Mail-App.
enum AnswerReport {
    enum Reason: String, CaseIterable, Identifiable {
        case wrong, dangerous, offensive, other
        var id: String { rawValue }
        var title: String { T("report.reason.\(rawValue)") }
    }

    /// Fertiger Text; Frage und Antwort nur, wenn der Nutzer sie mitschicken möchte.
    static func text(zettel: Zettel, reason: Reason, includesNote: Bool, version: String) -> String {
        var lines = [T("report.reasonLine", reason.title), T("report.versionLine", version)]
        if includesNote {
            lines.append("")
            if !zettel.question.isEmpty { lines.append(T("note.youAsked", zettel.question)) }
            lines.append(zettel.note.title)
            if !zettel.note.shortAnswer.isEmpty { lines.append(zettel.note.shortAnswer) }
            for (index, step) in zettel.note.cleanSteps.enumerated() { lines.append("\(index + 1). \(step)") }
            if zettel.mode == .scam {
                lines.append(ScamWords.title(zettel.note.verdict))
                for reason in zettel.note.scam.reasons { lines.append("- \(reason)") }
                for item in zettel.note.scam.whatToDo { lines.append("- \(item)") }
            }
            if !zettel.note.more.isEmpty { lines.append(zettel.note.more) }
        }
        return lines.joined(separator: "\n")
    }

    /// Adresse aus der Info.plist (`SupportEmail`); leer, solange der Inhaber keine eingetragen hat.
    static func address(in bundle: Bundle = .main) -> String? {
        let raw = (bundle.object(forInfoDictionaryKey: "SupportEmail") as? String)?.trimmingCharacters(in: .whitespaces) ?? ""
        return raw.contains("@") ? raw : nil
    }

    static func mailURL(address: String, subject: String, body: String) -> URL? {
        var parts = URLComponents()
        parts.scheme = "mailto"
        parts.path = address
        parts.queryItems = [URLQueryItem(name: "subject", value: subject), URLQueryItem(name: "body", value: body)]
        // „+“ bliebe sonst stehen und Mail macht daraus ein Leerzeichen.
        parts.percentEncodedQuery = parts.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        return parts.url
    }
}
