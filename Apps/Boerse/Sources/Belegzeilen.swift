import Foundation

/// Die Zeilen eines Belegs, die mit einer Buchung auf dem iPhone bleiben: Beschriftung, Zahl, Währung, Tag und Kennung, sonst nichts.
extension DokumentLeser {
    /// Nur die Zeilen, aus denen die Zahlen stammen. Name, Anschrift, Konto-, Depot-, Kunden- und Steuernummer und IBAN kommen nie mit: Erlaubt
    /// ist, was mit einer bekannten Beschriftung beginnt oder die ISIN trägt, und davon nur die bekannten Teile (`kuerze`).
    static func belegZeilen(_ text: String, isin: String) -> [String] {
        var liste: [String] = []
        let alle = rohZeilen(text)
        for (nummer, roh) in alle.enumerated() {
            var zeile = ersetze("\\s{2,}", in: roh, mit: " ")
            // Steht die Zahl erst darunter, gehört sie mit in die Zeile.
            if !zeile.contains(where: \.isNumber), nummer + 1 < alle.count, beginntErlaubt(zeile) {
                let naechste = alle[nummer + 1]
                if istBetragszeile(naechste) || !treffer("^" + tagMuster, in: naechste).isEmpty { zeile += " " + naechste }
            }
            guard ohnePerson(zeile).count <= laengste, let kurz = kuerze(zeile, isin: isin), !liste.contains(kurz) else { continue }
            liste.append(kurz)
        }
        return Array(liste.prefix(14))
    }

    /// Schon gespeicherte Zeilen einer Buchung nach denselben Regeln.
    static func kuerze(gespeichert: String, isin: String) -> String {
        var liste: [String] = []
        for zeile in gespeichert.components(separatedBy: "\n") {
            if let kurz = kuerze(zeile, isin: isin), !liste.contains(kurz) { liste.append(kurz) }
        }
        return liste.joined(separator: "\n")
    }

    /// Eine Zeile, von der nur Bekanntes bleibt. Nach einem unbekannten Wort („Auftraggeber“, ein Name, eine Straße) zählt erst wieder, was
    /// hinter der nächsten bekannten Beschriftung steht oder ein Betrag mit Währung ist. `nil`: Von der Zeile bleibt keine Zahl.
    static func kuerze(_ roh: String, isin: String) -> String? {
        let zeile = ohnePerson(ersetze("\\s{2,}", in: roh.trimmingCharacters(in: .whitespaces), mit: " "))
        let erlaubt = beginntErlaubt(zeile)
        guard !zeile.isEmpty, erlaubt || (!isin.isEmpty && zeile.contains(isin)) else { return nil }
        let worte = zeile.components(separatedBy: " ")
        var teile: [Zeilenteil] = []
        var gueltig = erlaubt
        var davor = Wortart.unbekannt
        for (i, wort) in worte.enumerated() {
            let art = wortart(wort, nach: davor, isin: isin)
            let vorher = davor
            davor = art
            switch art {
            case .tageswort, .stueckwort, .geldwort, .wkn:
                teile.append(Zeilenteil(text: wort, nummer: i, art: art))
                gueltig = true
            case .kennung:
                teile.append(Zeilenteil(text: wort, nummer: i, art: art))
            case .waehrung:
                let folgtBetrag = i + 1 < worte.count && passt(dezimal, blank(worte[i + 1]))
                let nachBetrag = teile.last.map { $0.nummer == i - 1 && $0.art == .zahl } ?? false
                if gueltig || folgtBetrag || nachBetrag { teile.append(Zeilenteil(text: wort, nummer: i, art: art)) }
            case .prozent:
                if let letztes = teile.last, letztes.nummer == i - 1, letztes.art == .zahl { teile.append(Zeilenteil(text: wort, nummer: i, art: .zahl)) }
            case .bindewort:
                if gueltig { teile.append(Zeilenteil(text: wort, nummer: i, art: art)) }
                davor = vorher
            case .tag:
                if gueltig { teile.append(Zeilenteil(text: wort, nummer: i, art: .zahl)) }
            case .zahl:
                // „1.950,00- EUR 0815“, „66,00 Stück 0815“: Währung und Stück gehören schon zu der Zahl davor.
                let vergeben = i > 1 && worte[i - 2].contains(where: \.isNumber)
                let danach = istWaehrung(worte, i + 1) || (i + 1 < worte.count && worte[i + 1] == "%")
                let mitWaehrung = danach || (istWaehrung(worte, i - 1) && !vergeben) || wort.hasSuffix("€") || wort.hasSuffix("%")
                let beschriftung: Wortart = vorher == .stueckwort && vergeben ? .unbekannt : vorher
                if behalte(blank(wort), nach: beschriftung, mitWaehrung: mitWaehrung, gueltig: gueltig) {
                    teile.append(Zeilenteil(text: wort, nummer: i, art: .zahl))
                } else {
                    gueltig = false
                }
            case .unbekannt:
                gueltig = false
            }
        }
        while let letztes = teile.last, letztes.art == .bindewort, !letztes.text.dropFirst().contains("/") { teile.removeLast() }
        guard let erstes = teile.first else { return nil }
        // Ist schon das erste Wort unbekannt („KESt-pflichtiger Kapitalertrag“), sagt der Rest der Zeile nicht mehr, was er bedeutet.
        guard teile.contains(where: { $0.art == .kennung }) || (erstes.nummer == 0 && erstes.art != .waehrung && erstes.art != .zahl) else { return nil }
        let text = teile.map(\.text).joined(separator: " ").trimmingCharacters(in: CharacterSet(charactersIn: ",; "))
        return text.contains(where: \.isNumber) ? text : nil
    }

    /// Ab dem ersten Wort, das nach Person oder Konto aussieht, bleibt nichts.
    private static func ohnePerson(_ zeile: String) -> String {
        guard let t = treffer(verboten, in: zeile, optionen: [.caseInsensitive]).first, let bereich = Range(t.range, in: zeile) else { return zeile }
        return String(zeile[..<bereich.lowerBound]).trimmingCharacters(in: .whitespaces)
    }

    private struct Zeilenteil {
        var text: String
        var nummer: Int
        var art: Wortart
    }

    private enum Wortart {
        case tageswort, stueckwort, geldwort, wkn, kennung, waehrung, prozent, bindewort, tag, zahl, unbekannt
    }

    /// Welche Zahl bleibt: Beträge mit Nachkommastellen immer, solange die Zeile gilt; ganze Zahlen nur als Stückzahl, mit Währung oder direkt
    /// hinter einer Beschriftung. So fallen Kontonummern, Hausnummern und Postleitzahlen heraus, auch in Vierergruppen.
    private static func behalte(_ zahl: String, nach davor: Wortart, mitWaehrung: Bool, gueltig: Bool) -> Bool {
        let mitKomma = passt(dezimal, zahl)
        guard gueltig else { return mitKomma && mitWaehrung }
        if mitKomma || passt(tausender, zahl) { return true }
        guard passt(ganz, zahl) else { return false }
        if mitWaehrung || davor == .stueckwort { return true }
        return davor == .geldwort && zahl.filter(\.isNumber).count <= 4
    }

    private static func wortart(_ wort: String, nach davor: Wortart, isin: String) -> Wortart {
        let nackt = blank(wort), klein = nackt.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: "."))
        if passt(waehrungspaar, nackt) { return .bindewort }
        if istWaehrung([wort], 0) { return .waehrung }
        if !isin.isEmpty, nackt == isin { return .kennung }
        if passt(isinMuster, nackt), istGueltigeISIN(nackt) { return .kennung }
        if davor == .wkn, passt("[A-Z0-9]{6}", nackt) { return .kennung }
        if besteht(klein, aus: tagesworte) { return .tageswort }
        if besteht(klein, aus: stueckworte) { return .stueckwort }
        if klein == "wkn" { return .wkn }
        if besteht(klein, aus: geldworte) { return .geldwort }
        if wort == "%" { return .prozent }
        if klein.isEmpty || passt("[-/:–=+]+", wort) || passt(bindeworte, klein) { return .bindewort }
        if passt("\\d{1,2}\\.\\d{1,2}\\.\\d{2,4}|\\d{1,2}:\\d{2}(?::\\d{2}){0,2}", klein) { return .tag }
        return nackt.contains(where: \.isNumber) && (passt(dezimal, nackt) || passt(tausender, nackt) || passt(ganz, nackt)) ? .zahl : .unbekannt
    }

    /// „Schlusstag/-Zeit“, „Nominale/Stück“: jedes Teil muss bekannt sein.
    private static func besteht(_ wort: String, aus muster: String) -> Bool {
        let teile = wort.components(separatedBy: "/").map { $0.trimmingCharacters(in: CharacterSet(charactersIn: "-")) }.filter { !$0.isEmpty }
        return !teile.isEmpty && teile.allSatisfy { passt(muster, $0) }
    }

    private static func istWaehrung(_ worte: [String], _ stelle: Int) -> Bool {
        worte.indices.contains(stelle) && passt("(?i)(?:" + kuerzel + ")|[€£\\$]", blank(worte[stelle]))
    }

    /// Ohne Klammern und Satzzeichen am Rand.
    private static func blank(_ wort: String) -> String { wort.trimmingCharacters(in: CharacterSet(charactersIn: "():,;")) }

    /// Passt das ganze Wort?
    private static func passt(_ muster: String, _ wort: String) -> Bool { !treffer("^(?:" + muster + ")$", in: wort).isEmpty }

    private static func beginntErlaubt(_ zeile: String) -> Bool { !treffer(erlaubteAnfaenge, in: zeile.lowercased()).isEmpty }

    /// Längere Zeilen sind Sätze.
    private static let laengste = 90

    private static let kuerzel = "EUR|USD|CHF|GBP|DKK|SEK|NOK|JPY|CAD|AUD|HKD|SGD|PLN|CZK|HUF|ZAR"
    private static let waehrungspaar = "(?i)(?:" + kuerzel + ")/(?:" + kuerzel + ")"
    private static let dezimal = "[-+–−]*[€£\\$]?(?:\\d{1,3}(?:[.'’]\\d{3})+|\\d{1,6})[.,]\\d+[-+–−]*[€%]?"
    private static let tausender = "[-+–−]*[€£\\$]?\\d{1,3}(?:[.'’]\\d{3})+[-+–−]*[€%]?"
    private static let ganz = "[-+–−]*\\d{1,6}[-+–−]*[€%]?"

    private static let tagesworte = "schlu(?:ss|ß)tag|handelstag|handelsdatum|handelszeit|ausführungs(?:tag|datum|zeit)|ausführung|zahltag|zahlungstag|zahlbar"
        + "|zahlbarkeitstag|ex-tag|valuta|wertstellung|wert|zeit"
    private static let stueckworte = "stück|stueck|stk|st|nominale?|anzahl"
    private static let geldworte: String = geldliste.joined(separator: "|")
    private static let geldliste: [String] = [
        "kurs", "ausführungskurs", "devisenkurs", "umrechnungskurs", "wechselkurs", "durchschnittskurs", "(?:gesamt)?kurswert", "(?:order|gesamt)?provision",
        "(?:order|grund|liefer|abwicklungs|transaktions|börsen|börsenplatz|handelsplatz)gebühr(?:en)?", "übertragungs", "börsenplatzabhäng",
        "(?:order|transaktions|börsen|börsenplatz|handels|handelsplatz|abwicklungs|xetra-)?entgelt", "spesen", "fremdspesen", "fremdkosten",
        "fremdkostenzuschlag", "maklercourtage", "courtage", "umsatzabgabe", "eigene", "fremde", "xetra-kosten", "franz(?:ö|oe)sische",
        "finanztransaktions?steuer", "kapitalertrags?steuer", "kapest", "kapst", "kest", "kest-gutschrift", "solidarit[^\\s\\d]*", "soli", "solz",
        "kirchensteuer", "kist", "quellensteuer", "qust", "verrechnungssteuer", "steuergutschrift", "steuererstattung", "optimierung", "erstattung",
        "brutto", "bruttobetrag", "bruttoertrag", "dividende", "dividendengutschrift", "dividendenbetrag", "ausschüttung", "ausschüttungsbetrag",
        "ausmachender", "betrag", "endbetrag", "gesamt", "gesamtbetrag", "total", "gutschrift", "gutschriftsbetrag", "belastung", "isin", "anteil",
        "(?:ver)?kauf"
    ]
    private static let bindeworte = "auf|zu|ihren|lasten|gunsten|pro|je|nach|mit|am|um|uhr|vom|inkl|mez|aus|verlustausgleich"

    private static let erlaubteAnfaenge: String = "^(?:" + anfaenge.joined(separator: "|") + ")"
    private static let anfaenge: [String] = [
        "stück", "stueck", "stk\\b", "st\\.?\\s+\\d", "nominale", "anzahl", "kurs", "gesamt", "ausführung", "provision", "orderprovision", "ordergebühr",
        "orderentgelt", "transaktions", "grundgebühr", "eigene spesen", "fremde ", "fremdspesen", "fremdkosten", "übertragungs-", "liefergebühr",
        "abwicklungs", "börsengebühr", "börsenentgelt", "börsenplatz(?:entgelt|gebühr|abhäng)", "handelsplatz(?:gebühr|entgelt)", "maklercourtage",
        "xetra-", "spesen", "courtage", "umsatzabgabe", "\\S+ finanztransaktion", "finanztransaktion", "steuergutschrift", "steuererstattung",
        "handelsentgelt", "kapitalertrag", "kapest", "kapst", "kest", "solidarit", "solz", "kirchensteuer", "kist\\b", "quellensteuer", "qust",
        "verrechnungssteuer", "brutto", "dividende", "ausschüttung", "ausmachender", "endbetrag", "devisenkurs", "umrechnungskurs", "schlusstag",
        "schlußtag", "handelstag", "handelsdatum", "zahltag", "zahlungstag", "valuta", "wertstellung", "wert\\s+\\d", "total\\b", "gutschriftsbetrag",
        "gutschrift\\b", "belastung\\b", "(?:ver)?kauf am\\s", "zu ihren (?:lasten|gunsten)"
    ]

    private static let verboten = "iban|bic|konto|depotinhaber|depot-?nr|depotnummer|depotbezeichnung|kunde|inhaber|herrn|frau|strasse|straße|anschrift|auftraggeber"
        + "|adresszeile|verrechnungskonto|steuernummer|steuer-?nr|steuer-?id"
}
