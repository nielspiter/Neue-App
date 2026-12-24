import Foundation

/// Ein Paketdienst: Name und Adresse seiner offiziellen Verfolgungsseite.
/// Die Seite wird erst auf Tippen geöffnet („Beim Paketdienst ansehen“); vorher verlässt die Nummer das iPhone nicht.
struct Carrier: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    /// Adresse mit `{n}` als Platzhalter für die Sendungsnummer.
    let trackingTemplate: String

    func trackingURL(for number: String) -> URL? {
        let clean = Carriers.normalize(number)
        let encoded = clean.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? clean
        return URL(string: trackingTemplate.replacingOccurrences(of: "{n}", with: encoded))
    }
}

/// Erkennung des Paketdienstes am Muster der Nummer, ganz auf dem Gerät.
/// Freigabetest (SOLL.md 3): Bei Zweifel liefert `detect` mehrere Kandidaten und die App fragt nach – nie still falsch.
enum Carriers {
    static let dhl = Carrier(id: "dhl", name: "DHL",
                             trackingTemplate: "https://www.dhl.de/de/privatkunden/pakete-empfangen/verfolgen.html?piececode={n}")
    static let post = Carrier(id: "dpag", name: "Deutsche Post",
                              trackingTemplate: "https://www.dhl.de/de/privatkunden/pakete-empfangen/verfolgen.html?piececode={n}")
    static let hermes = Carrier(id: "hermes", name: "Hermes",
                                trackingTemplate: "https://www.myhermes.de/empfangen/sendungsverfolgung/sendungsinformation#{n}")
    static let dpd = Carrier(id: "dpd", name: "DPD",
                             trackingTemplate: "https://tracking.dpd.de/status/de_DE/parcel/{n}")
    static let gls = Carrier(id: "gls", name: "GLS",
                             trackingTemplate: "https://gls-group.com/DE/de/paketverfolgung?match={n}")
    static let ups = Carrier(id: "ups", name: "UPS",
                             trackingTemplate: "https://www.ups.com/track?tracknum={n}")
    static let fedex = Carrier(id: "fedex", name: "FedEx",
                               trackingTemplate: "https://www.fedex.com/fedextrack/?trknbr={n}")
    static let amazon = Carrier(id: "amazon", name: "Amazon",
                                trackingTemplate: "https://track.amazon.de/tracking/{n}")
    static let postAT = Carrier(id: "postat", name: "Österreichische Post",
                                trackingTemplate: "https://www.post.at/s/sendungsdetails?snr={n}")
    static let postCH = Carrier(id: "postch", name: "Die Post (Schweiz)",
                                trackingTemplate: "https://service.post.ch/ekp-web/ui/entry/search/{n}")
    static let postNL = Carrier(id: "postnl", name: "PostNL",
                                trackingTemplate: "https://jouw.postnl.nl/track-and-trace/{n}")
    static let other = Carrier(id: "other", name: "Weltweit (17TRACK)",
                               trackingTemplate: "https://t.17track.net/de#nums={n}")

    /// Reihenfolge in der Auswahl „Paketdienst ändern“.
    static let all: [Carrier] = [dhl, post, hermes, dpd, gls, ups, fedex, amazon, postAT, postCH, postNL, other]

    static func carrier(_ id: String) -> Carrier {
        all.first { $0.id == id } ?? other
    }

    /// Großbuchstaben, ohne Leerzeichen, Punkte und Bindestriche.
    static func normalize(_ raw: String) -> String {
        raw.uppercased().filter { $0.isLetter || $0.isNumber }
    }

    /// Kandidaten für eine Nummer, wahrscheinlichster zuerst. Leer = kein Muster passt (Nutzer wählt selbst).
    static func detect(_ raw: String) -> [Carrier] {
        let n = normalize(raw)
        guard n.count >= 8, n.count <= 35 else { return [] }

        // Eindeutige Muster
        if matches(n, #"^1Z[0-9A-Z]{8}[0-9]{8}$"#) { return [ups] }
        if matches(n, #"^TBA[0-9]{9,15}$"#) || matches(n, #"^DE[0-9]{10}$"#) { return [amazon] }
        if matches(n, #"^H[0-9]{19}$"#) { return [hermes] }
        if matches(n, #"^JJD[0-9]{14,}$"#) || matches(n, #"^JVGL[0-9]{8,}$"#) || matches(n, #"^00340434[0-9]{12}$"#) { return [dhl] }
        if matches(n, #"^99[0-9]{16}$"#) { return [postCH] }
        if matches(n, #"^3S[0-9A-Z]{2,6}[0-9]{7,9}$"#), (13...15).contains(n.count) { return [postNL] }

        // Weltpost-Muster (UPU S10): zwei Buchstaben, neun Ziffern, Länderkennung
        if matches(n, #"^[A-Z]{2}[0-9]{9}[A-Z]{2}$"#) {
            switch String(n.suffix(2)) {
            case "DE": return [post, dhl]
            case "AT": return [postAT]
            case "CH": return [postCH]
            case "NL": return [postNL]
            default: return [other]
            }
        }

        // Nur Ziffern: hier überschneiden sich die Dienste, darum mehrere Kandidaten
        guard n.allSatisfy(\.isNumber) else {
            // GLS druckt acht Zeichen aus Buchstaben und Ziffern. Das passt auf vieles: nur als Vorschlag, nie als sicher.
            return matches(n, #"^[A-Z0-9]{8}$"#) && n.contains(where: \.isNumber) ? [gls] : []
        }
        switch n.count {
        case 12: return [dhl, gls, fedex]
        case 14: return n.hasPrefix("0") ? [dpd, hermes] : [hermes, dpd]
        case 11: return [gls]
        case 15: return [fedex]
        case 20: return [dhl]
        case 22: return [postAT]
        case 16, 18, 19: return [hermes, dhl]
        default: return []
        }
    }

    /// Ist die Erkennung eindeutig? Reine Ziffernfolgen sind es nie (11 Ziffern können auch eine Telefonnummer sein),
    /// außer mit festem Vorspann: DHL „00340434…“ und Schweizer Post „99…“ mit 18 Stellen.
    static func isCertain(_ raw: String) -> Bool {
        let n = normalize(raw)
        guard detect(n).count == 1 else { return false }
        if n.allSatisfy(\.isNumber) { return matches(n, #"^00340434[0-9]{12}$"#) || matches(n, #"^99[0-9]{16}$"#) }
        // Diese Vorspänne kommen auch in Adressen, Umsatzsteuer- und Kontonummern vor: Dann nur mit strengerem Aufbau sicher.
        if matches(n, #"^[A-Z]{2}[0-9]{9}[A-Z]{2}$"#) { return hasValidS10Check(n) }
        if n.hasPrefix("3S") { return matches(n, #"^3S[A-Z][0-9A-Z]{1,3}[0-9]{9}$"#) }
        if n.hasPrefix("1Z") { return n.dropFirst(2).prefix(8).filter(\.isNumber).count >= 2 }
        if matches(n, #"^DE[0-9]{10}$"#) { return false }
        return n.count > 8
    }

    /// Prüfziffer der Weltpost-Nummer (S10): Gewichte 8 6 4 2 3 5 9 7, Rest von 11.
    static func hasValidS10Check(_ n: String) -> Bool {
        let digits = n.compactMap(\.wholeNumberValue)
        guard digits.count == 9 else { return false }
        let sum = zip(digits, [8, 6, 4, 2, 3, 5, 9, 7]).reduce(0) { $0 + $1.0 * $1.1 }
        let check = 11 - sum % 11
        return digits[8] == (check == 10 ? 0 : check == 11 ? 5 : check)
    }

    /// Was der Scanner ohne Tippen übernehmen darf: einen Strichcode mit passender Nummer oder eine eindeutige Nummer im Text.
    static func autoPick(_ text: String, isBarcode: Bool) -> String? {
        guard let n = extractNumber(from: text) else { return nil }
        return isBarcode || isCertain(n) ? n : nil
    }

    /// Sucht in einem Text (Zwischenablage, Versandmail, erkannter Etikett-Text) die erste Zeichenfolge,
    /// die wie eine Sendungsnummer aussieht. Bevorzugt eindeutige Treffer.
    static func extractNumber(from text: String) -> String? {
        let tokens = candidates(in: text)
        if let certain = tokens.first(where: { isCertain($0) }) { return certain }
        return tokens.first { !detect($0).isEmpty }
    }

    /// Muster der Dienste, wie sie auf Etiketten und in Mails stehen: mit Leerzeichen, Punkten oder Strichen dazwischen.
    /// Das Kürzel am Anfang (1Z, 3S, JJD …) steht immer zusammen, sonst wird aus „3 Stiege 2 Top 14“ eine Nummer.
    private static let spaced: [String] = {
        let s = "[ \\-.\u{00A0}]{0,2}"
        func digits(_ n: String) -> String { "(?:" + s + "[0-9])" + n }
        func signs(_ n: String) -> String { "(?:" + s + "[0-9A-Z])" + n }
        let dhl = "00340434".map { String($0) }.joined(separator: s)
        return ["1Z" + signs("{8}") + digits("{8}"), "JJD" + digits("{14,20}"), "JVGL" + digits("{8,20}"),
                dhl + digits("{12}"), "[A-Z]{2}" + digits("{9}") + s + "[A-Z]{2}", "3S" + signs("{2,4}") + digits("{9}"),
                "99" + digits("{16}"), "H" + digits("{19}"), "TBA" + digits("{9,15}")]
            .map { "(?<![A-Za-z0-9])" + $0 + "(?![A-Za-z0-9])" }
    }()

    /// Datum und Uhrzeit gehören nie zur Nummer („Lieferung am 21.12.2026 0034 …“).
    private static func withoutDates(_ text: String) -> String {
        let date = #"(?<![0-9.])(?:0?[1-9]|[12][0-9]|3[01])\.(?:0?[1-9]|1[0-2])\.(?:[0-9]{4}|[0-9]{2})?(?![0-9])"#
        let iso = #"(?<![0-9])20[0-9]{2}-[01][0-9]-[0-3][0-9](?![0-9])"#
        let clock = #"(?<![0-9])[0-2]?[0-9]:[0-5][0-9](?![0-9])"#
        return [date, iso, clock].reduce(text) { $0.replacingOccurrences(of: $1, with: "\n", options: .regularExpression) }
    }

    static func candidates(in raw: String) -> [String] {
        let text = withoutDates(raw)
        // Zusammenhängende Blöcke aus Ziffern/Buchstaben, Leerzeichen innerhalb von Ziffernfolgen zulassen (z. B. „0034 0434 …“).
        var out: [String] = []
        // Zuerst bekannte Muster im ganzen Text, sonst zerfiele „1Z 999 AA1 01 2345 6784“ in Bruchstücke.
        for p in spaced {
            guard let re = try? NSRegularExpression(pattern: p) else { continue }
            let whole = text as NSString
            for m in re.matches(in: text, range: NSRange(location: 0, length: whole.length)) {
                let token = normalize(whole.substring(with: m.range))
                if !out.contains(token) { out.append(token) }
            }
        }
        // Der erste Block enthält immer eine Ziffer: Ein Wort davor („Sendungsnummer 0123 …“) klebt nicht mit an.
        let pattern = "(?=[A-Za-z]*[0-9])[A-Za-z0-9]{2,}(?:[ \\-.\u{00A0}][0-9]{2,})*"
        guard let re = try? NSRegularExpression(pattern: pattern) else { return [] }
        let ns = text as NSString
        for m in re.matches(in: text, range: NSRange(location: 0, length: ns.length)) {
            let token = normalize(ns.substring(with: m.range))
            if token.count >= 8, token.contains(where: \.isNumber), !out.contains(token) { out.append(token) }
        }
        return out
    }

    /// Zum Lesen, überall gleich: UPS „1Z 999 AA1 01 2345 6784“, Weltpost „RR 123 456 785 DE“, alle anderen in Vierern.
    /// Gespeichert, kopiert und verschickt wird immer ohne Leerzeichen.
    static func grouped(_ number: String, dienst: String? = nil) -> String {
        let signs = Array(normalize(number)), ganz = String(signs)
        var teile: [Int] = []
        if dienst == nil || dienst == ups.id, matches(ganz, #"^1Z[0-9A-Z]{8}[0-9]{8}$"#) {
            teile = [2, 3, 3, 2, 4, 4]
        } else if matches(ganz, #"^[A-Z]{2}[0-9]{9}[A-Z]{2}$"#) {
            teile = [2, 3, 3, 3, 2]
        }
        var gruppen: [String] = [], stelle = 0
        while stelle < signs.count {
            let laenge = gruppen.count < teile.count ? teile[gruppen.count] : 4
            gruppen.append(String(signs[stelle..<min(stelle + laenge, signs.count)]))
            stelle += laenge
        }
        return gruppen.joined(separator: " ")
    }

    /// Länger ist keine Sendungsnummer, auch nicht mit Leerzeichen.
    static let laengsteNummer = 35

    /// Was beim Einfügen oder Antippen ins Feld kommt: die erkannte Nummer, sonst der ganze Text statt eines Bruchstücks.
    /// Leer, wenn keine zu finden ist und der Text länger ist, als eine Nummer sein kann (ganze Mail, Link).
    static func fieldText(from text: String) -> String {
        if let nummer = extractNumber(from: text) { return nummer }
        let ganz = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return ganz.count > laengsteNummer ? "" : ganz
    }

    private static func matches(_ s: String, _ pattern: String) -> Bool {
        s.range(of: pattern, options: .regularExpression) != nil
    }
}
