import Foundation

/// Der Umrechnungskurs, wie er auf dem Beleg steht.
struct Devisenkurs: Equatable {
    /// Die gedruckte Zahl.
    var zahl: Double
    var fremd: String
    var heim: String
    /// `true`: Die Zahl ist Heimatwährung je Einheit der fremden („1 USD = 0,9217 EUR“), sonst umgekehrt („1 EUR = 1,0850 USD“).
    var heimJeFremd: Bool
    /// Zwei Beträge des Belegs („21,42 USD“ und „19,97 EUR“) beweisen die Richtung. Die Beschriftung allein tut das nicht: Dieselbe Bank druckt
    /// „EUR/USD“ und „USD/EUR“ für dieselbe Zahl.
    var belegt = false

    /// So, wie es auf dem Beleg steht: „1 EUR = 1,073 USD“.
    var text: String { "1 " + (heimJeFremd ? fremd : heim) + " = " + zahl.feld(2...8) + " " + (heimJeFremd ? heim : fremd) }

    /// Heimatwährung je Einheit der fremden.
    var wert: Double { heimJeFremd ? zahl : 1 / zahl }
    /// So kommt man vom fremden Betrag zur Heimatwährung: „ ÷ 1,1348“.
    var rechenweg: String { (heimJeFremd ? " × " : " ÷ ") + zahl.feld(2...8) }
    var andersherum: Devisenkurs { Devisenkurs(zahl: zahl, fremd: fremd, heim: heim, heimJeFremd: !heimJeFremd) }
}

extension DokumentLeser {
    /// Umrechnungskurs des Belegs. Üblich ist „Devisenkurs EUR/USD 1,0850“ (Fremdwährung je Euro); steht das Paar umgekehrt da
    /// („USD/EUR 0,9217“), gilt die Zahl direkt, außer zwei Beträge daneben beweisen das Gegenteil.
    ///
    /// Ein Kurs gilt nur für sein eigenes Paar. Nennt die Zeile ein anderes („USD/CHF“ auf dem Beleg für ein Euro-Depot), zählt sie nicht. Nennt sie
    /// keins, gilt sie nur, wenn der Beleg außer diesen beiden Währungen keine weitere kennt oder zwei Beträge das Paar beweisen.
    static func devisenkurs(_ zeilen: [String], von: String, nach heim: String) -> Devisenkurs? {
        let paar: Set<String> = [von, heim]
        let nurDiesePaarung = Set(zeilen.flatMap { alleWaehrungen(in: $0) }) == paar
        // „(USD = 1,089718)“: so viele Dollar je Euro.
        for zeile in zeilen {
            let gross = zeile.uppercased()
            if let t = treffer("\\(\\s*" + von + "\\s*=\\s*([\\d.,]+)\\s*\\)", in: gross).first, let kurs = gruppe(t, 1, in: gross).flatMap(kurszahl), kurs > 0 {
                let gelesen = Devisenkurs(zahl: kurs, fremd: von, heim: heim, heimJeFremd: false)
                if nurDiesePaarung || (zeilen.firstIndex(of: zeile).map { gerichtet(gelesen, zeilen, $0).belegt } ?? false) { return gelesen }
            }
        }
        // Zuerst die Zahl direkt neben dem Währungspaar: Unter dem Spaltenkopf „Wechselkurs“ steht oft zuerst etwas anderes.
        for (index, zeile) in zeilen.enumerated() {
            let gross = zeile.uppercased()
            guard let kurs = amPaar(gross, von, heim) else { continue }
            let andersherum = !treffer("(?<![A-Z])" + von + "(?:\\s*/\\s*)?" + heim, in: gross).isEmpty
            return gerichtet(Devisenkurs(zahl: kurs, fremd: von, heim: heim, heimJeFremd: andersherum), zeilen, index)
        }
        for (index, zeile) in zeilen.enumerated() {
            let gross = zeile.uppercased()
            let knapp = gross.replacingOccurrences(of: " ", with: "")
            let genannt = ["DEVISEN", "DEV.-KURS", "DEV. KURS", "UMRECHNUNGSKURS", "WECHSELKURS", "UMRECHNUNG"].contains { gross.contains($0) }
            guard genannt || knapp.contains(heim + "/" + von) || knapp.contains(von + "/" + heim) else { continue }
            let darunter = zahlen(in: zeile).isEmpty && index + 1 < zeilen.count ? zeilen[index + 1] : nil
            // „Wechselkurs des Bruttowertes fehlt“, darunter eine Auftragsnummer: Ein Kurs in der nächsten Zeile hat Nachkommastellen.
            if let darunter, treffer("(?<![\\d.,])\\d{1,4}[.,]\\d{2,8}(?![\\d.,]*\\d)", in: darunter).isEmpty { continue }
            guard let kurs = darunter.map(ersteKurszahl) ?? ersteKurszahl(zeile) else { continue }
            let genannte = Set(alleWaehrungen(in: zeile + " " + (darunter ?? ""))), paare = waehrungspaare(in: zeile + " " + (darunter ?? ""))
            // Mehrere Paare in einer Zeile hat schon `amPaar` zugeordnet: Hier ließe sich nur raten.
            guard paare.isEmpty ? genannte.isSubset(of: paar) : Set(paare) == [paar] else { continue }
            let gelesen = Devisenkurs(zahl: kurs, fremd: von, heim: heim, heimJeFremd: knapp.contains(von + "/" + heim))
            let gerichtet = gerichtet(gelesen, zeilen, index)
            if genannte == paar || nurDiesePaarung || gerichtet.belegt { return gerichtet }
        }
        return nil
    }

    /// Steht ein Umrechnungskurs da, aber nicht, für welches Paar? Dann fehlt er nicht, er ist nur nicht sicher.
    static func nenntKursOhnePaar(_ zeilen: [String], von: String, nach heim: String) -> Bool {
        guard zeilen.contains(where: { alleWaehrungen(in: $0).contains(heim) }) else { return false }
        return zeilen.contains { zeile in
            let gross = zeile.uppercased()
            return ["DEVISENKURS", "UMRECHNUNGSKURS", "WECHSELKURS"].contains { gross.contains($0) }
                && Set(alleWaehrungen(in: zeile)).isSubset(of: [von, heim]) && !treffer("(?<![\\d.,])\\d{1,4}[.,]\\d{3,8}(?!\\d)", in: gross).isEmpty
        }
    }

    private static let waehrungscodes = "(?:EUR|USD|CHF|GBP|GBX|DKK|SEK|NOK|ISK|JPY|CAD|AUD|NZD|HKD|SGD|CNY|CNH|TWD|KRW|INR|THB|IDR|MYR|PHP|PLN|CZK|HUF|RON|BGN|HRK|TRY|RUB|ILS|ZAR|BRL|MXN|CLP)"

    /// Jede Währung, die eine Zeile nennt, auch als Wort („Franken“, „US-Dollar“).
    static func alleWaehrungen(in zeile: String) -> [String] {
        let gross = zeile.uppercased()
        let woerter = ["€": "EUR", "$": "USD", "£": "GBP", "EURO": "EUR", "FRANKEN": "CHF", "US-DOLLAR": "USD"]
        return treffer("(?<![A-Z])(?:" + waehrungscodes + "|EURO|(?:SCHWEIZER )?FRANKEN|US-DOLLAR)(?![A-Z])|[$€£]", in: gross)
            .compactMap { gruppe($0, 0, in: gross) }.map { $0.hasSuffix("FRANKEN") ? "CHF" : woerter[$0] ?? $0 }
    }

    /// Ein Schweizer Depot und ein Beleg, der Beträge nur in Euro und Dollar kennt: Seine Zahlen ohne Zeichen sind keine Franken. `nil`, wenn die
    /// Heimatwährung irgendwo vorkommt oder kein Betrag eine Währung nennt.
    static func fremdeOhneZeichen(_ zeilen: [String], heim: String) -> String? {
        guard !zeilen.contains(where: { alleWaehrungen(in: $0).contains(heim) }) else { return nil }
        // „Fr. 1'234.50“: Franken, auch ohne CHF.
        if heim == "CHF", zeilen.contains(where: { !$0.lowercased().contains("uhr") && !treffer("(?<![A-Z])S?FR\\.?\\s*\\d[\\d'’.]*[.,]\\d{2}(?!\\d)|\\d[.,]\\d{2}\\s*S?FR(?![A-Z\\d])", in: $0.uppercased()).isEmpty }) { return nil }
        let zeichen = "(?:" + waehrungscodes + "|[$€£])"
        let genannt = zeilen.filter { !treffer("(?<![A-Z])" + zeichen + "\\s*[-+]?\\d|\\d[-+]?\\s*" + zeichen + "(?![A-Z])", in: $0.uppercased()).isEmpty }
        guard !genannt.isEmpty else { return nil }
        let alle = zeilen.flatMap { alleWaehrungen(in: $0) }
        return alle.first { $0 == "EUR" } ?? alle.first { $0 == "CHF" } ?? genannt.flatMap { alleWaehrungen(in: $0) }.first
    }

    /// „EUR/USD“, „USD zu EUR“, „CHF-USD“ und „EURUSD“.
    private static func waehrungspaare(in zeile: String) -> [Set<String>] {
        let gross = zeile.uppercased()
        return treffer("(?<![A-Z])(" + waehrungscodes + ")(?:\\s*[/:-]\\s*|\\s+(?:ZU|IN|AUF|TO)\\s+)?(" + waehrungscodes + ")(?![A-Z])", in: gross)
            .compactMap { t in gruppe(t, 1, in: gross).flatMap { a in gruppe(t, 2, in: gross).map { [a, $0] } } }.filter { $0.count == 2 }
    }

    /// Neben einem Währungspaar steht immer eine Zahl mit Nachkommastellen: „1.073 USD/EUR“ ist nicht tausend.
    private static func kurszahl(_ text: String) -> Double? {
        treffer("^\\d{1,4}\\.\\d{2,8}$", in: text).isEmpty ? zahl(text) : Double(text)
    }

    private static func amPaar(_ gross: String, _ von: String, _ heim: String) -> Double? {
        let paar = "(?<![A-Z])(?:" + von + "(?:\\s*/\\s*)?" + heim + "|" + heim + "(?:\\s*/\\s*)?" + von + ")(?![A-Z])", ziffern = "(?<![\\d.,])(\\d{1,4}[.,]\\d{2,8})(?![\\d.,]*\\d)"
        let texte = [ziffern + "\\s*" + paar, paar + "\\s*:?\\s*" + ziffern].map { m in treffer(m, in: gross).first.flatMap { gruppe($0, 1, in: gross) } }
        let alle = waehrungspaare(in: gross)
        if Set(alle).count > 1 {
            // „EUR/CHF 0,9400 EUR/USD 1,0850“: Womit die Zeile beginnt, sagt, ob der Kurs hinter seinem Paar steht oder davor. Bleibt eine Zahl
            // oder ein Paar übrig, ist das nicht zu entscheiden.
            guard treffer(ziffern, in: gross).count == alle.count, let ersteZahl = treffer(ziffern, in: gross).first?.range.location,
                  let erstesPaar = treffer(waehrungscodes, in: gross).first?.range.location else { return nil }
            return texte[ersteZahl < erstesPaar ? 0 : 1].flatMap(kurszahl).flatMap { $0 > 0 ? $0 : nil }
        }
        // Auf beiden Seiten eine Zahl („5,40 EUR/CHF 0,93673“): Der Kurs ist die mit mehr Nachkommastellen.
        func stellen(_ text: String) -> Int { text.reversed().prefix { $0.isNumber }.count }
        return texte.compactMap { $0 }.enumerated().max { (stellen($0.element), -$0.offset) < (stellen($1.element), -$1.offset) }.flatMap { kurszahl($0.element) }.flatMap { $0 > 0 ? $0 : nil }
    }

    /// Vier und mehr Stellen vor dem Komma gibt es bei diesen Paaren nicht: dann lieber nachfragen. „1 EUR = 1,0850 USD“: Die 1 ist nicht der
    /// Kurs, und hinter ihm kann der umgerechnete Betrag stehen („1,102 EUR/USD 5,11 EUR“).
    private static func ersteKurszahl(_ zeile: String) -> Double? {
        let moegliche = zahlen(in: ersetze("(?<![\\d.,])(\\d{1,3})\\.(\\d{3,8})(?![\\d.,]*\\d)", in: zeile, mit: "$1,$2")).filter { $0 > 0 && $0 < 1000 }
        return moegliche.first { $0 != 1 } ?? moegliche.first
    }

    /// Sucht neben dem Kurs einen Betrag in beiden Währungen: Teilt oder vervielfacht der Kurs den einen zum anderen, ist die Richtung bewiesen.
    private static func gerichtet(_ kurs: Devisenkurs, _ zeilen: [String], _ index: Int) -> Devisenkurs {
        func betraege(_ code: String, _ bereich: ClosedRange<Int>) -> [Double] {
            let geld = "((?:\\d{1,3}(?:\\.\\d{3})+|\\d+)[.,]\\d{2})(?!\\d)"
            let muster = "(?<![\\d.,])" + geld + "\\s*[-+]?\\s*" + code + "(?![A-Z/])|" + code + "\\s*[-+]?\\s*" + geld
            return bereich.filter(zeilen.indices.contains).flatMap { i -> [Double] in
                let zeile = zeilen[i].uppercased().replacingOccurrences(of: " / ", with: "/")
                return treffer(muster, in: zeile).compactMap { t in (gruppe(t, 1, in: zeile) ?? gruppe(t, 2, in: zeile)).flatMap(zahl) }
            }
        }
        let fremde = betraege(kurs.fremd, (index - 4)...(index + 1)), eigene = betraege(kurs.heim, (index - 1)...(index + 1))
        let stelle = 0.5 * pow(10, -Double(max(2, nachkommastellen(kurs.zahl)))) / kurs.zahl
        func passt(_ wert: Double) -> Bool {
            fremde.contains { f in eigene.contains { e in e >= 0.05 && abs(f * wert - e) <= 0.0051 + stelle * e } }
        }
        let teilt = passt(1 / kurs.zahl), nimmtMal = passt(kurs.zahl)
        guard teilt != nimmtMal else { return kurs }
        return Devisenkurs(zahl: kurs.zahl, fremd: kurs.fremd, heim: kurs.heim, heimJeFremd: nimmtMal, belegt: true)
    }
}
