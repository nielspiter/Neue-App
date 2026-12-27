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
    static func devisenkurs(_ zeilen: [String], von: String, nach heim: String) -> Devisenkurs? {
        // „(USD = 1,089718)“: so viele Dollar je Euro.
        for zeile in zeilen {
            let gross = zeile.uppercased()
            if let t = treffer("\\(\\s*" + von + "\\s*=\\s*([\\d.,]+)\\s*\\)", in: gross).first, let kurs = gruppe(t, 1, in: gross).flatMap(kurszahl), kurs > 0 {
                return Devisenkurs(zahl: kurs, fremd: von, heim: heim, heimJeFremd: false)
            }
        }
        // Zuerst die Zahl direkt neben dem Währungspaar: Unter dem Spaltenkopf „Wechselkurs“ steht oft zuerst etwas anderes.
        for (index, zeile) in zeilen.enumerated() {
            let gross = zeile.uppercased()
            guard let kurs = amPaar(gross, von, heim) else { continue }
            let andersherum = !treffer(von + "\\s*/\\s*" + heim, in: gross).isEmpty
            return gerichtet(Devisenkurs(zahl: kurs, fremd: von, heim: heim, heimJeFremd: andersherum), zeilen, index)
        }
        for (index, zeile) in zeilen.enumerated() {
            let gross = zeile.uppercased()
            let knapp = gross.replacingOccurrences(of: " ", with: "")
            let genannt = ["DEVISEN", "DEV.-KURS", "DEV. KURS", "UMRECHNUNGSKURS", "WECHSELKURS", "UMRECHNUNG"].contains { gross.contains($0) }
            guard genannt || knapp.contains(heim + "/" + von) || knapp.contains(von + "/" + heim) else { continue }
            guard let kurs = ersteKurszahl(zeile) ?? (zahlen(in: zeile).isEmpty && index + 1 < zeilen.count ? ersteKurszahl(zeilen[index + 1]) : nil) else { continue }
            let gelesen = Devisenkurs(zahl: kurs, fremd: von, heim: heim, heimJeFremd: knapp.contains(von + "/" + heim))
            return gerichtet(gelesen, zeilen, index)
        }
        return nil
    }

    /// Neben einem Währungspaar steht immer eine Zahl mit Nachkommastellen: „1.073 USD/EUR“ ist nicht tausend.
    private static func kurszahl(_ text: String) -> Double? {
        treffer("^\\d{1,4}\\.\\d{2,8}$", in: text).isEmpty ? zahl(text) : Double(text)
    }

    private static func amPaar(_ gross: String, _ von: String, _ heim: String) -> Double? {
        let paar = "(?:" + von + "\\s*/\\s*" + heim + "|" + heim + "\\s*/\\s*" + von + ")", ziffern = "(?<![\\d.,])(\\d{1,4}[.,]\\d{2,8})(?![\\d.,]*\\d)"
        let texte = [ziffern + "\\s*" + paar, paar + "\\s*:?\\s*" + ziffern].compactMap { m in treffer(m, in: gross).first.flatMap { gruppe($0, 1, in: gross) } }
        // Auf beiden Seiten eine Zahl („5,40 EUR/CHF 0,93673“): Der Kurs ist die mit mehr Nachkommastellen.
        func stellen(_ text: String) -> Int { text.reversed().prefix { $0.isNumber }.count }
        return texte.enumerated().max { (stellen($0.element), -$0.offset) < (stellen($1.element), -$1.offset) }.flatMap { kurszahl($0.element) }.flatMap { $0 > 0 ? $0 : nil }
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
