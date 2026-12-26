import Foundation

/// comdirect und Commerzbank rechnen eine Abrechnung nur bis „Zu Ihren Gunsten vor Steuern“. Die Steuer steht auf einer eigenen Seite oder in
/// einem eigenen Schreiben, der Steuermitteilung: „vor Steuern“ beweist also nie, dass keine Steuer abging.
extension DokumentLeser {
    /// Die Seite „Steuerliche Behandlung: …“ innerhalb eines Dokuments.
    struct Steuerseite: Equatable {
        /// Ihre Zeilen. Sie zählen nicht zur Abrechnung davor.
        var bereich: Range<Int>
        var isin: String?
        /// `nil`: nicht ganz zu lesen, oder die Rechnung geht nicht auf.
        var rechnung: Steuerrechnung?
        /// Die Seite rechnet eine Summe „vor Steuern“ weiter. Unter „Steuerliche Behandlung“ erklären andere Banken nur, was schon abgezogen ist.
        var nachDerSumme = false
    }

    /// „vor Steuern“ und „nach Steuern“ mit den drei Steuern dazwischen, auf den Cent geprüft.
    struct Steuerrechnung: Equatable {
        var vor: Double
        var nach: Double
        var zeileNach: Int
        /// Kapitalertragsteuer, Solidaritätszuschlag, Kirchensteuer; der Wert ist nie negativ.
        var steuern: [[Betrag]]
        /// Die Bank hat Steuer zurückgegeben, statt sie einzubehalten.
        var erstattet: Bool
        var summe: Double
    }

    static func steuerseite(_ zeilen: [String]) -> Steuerseite? {
        // Beide Banken sperren die Schrift („K ap it a l ert…“): Verglichen wird ohne Leerzeichen und Unterstriche.
        let knapp = zeilen.map { $0.filter { !$0.isWhitespace && $0 != "_" } }, klein = knapp.map { $0.lowercased() }
        let koepfe = klein.indices.filter { klein[$0] == "steuerlichebehandlung" || klein[$0].hasPrefix("steuerlichebehandlung:") }
        guard let beginn = koepfe.first else { return nil }
        let abrechnung = "^(?:dividendengutschrift|ertragsgutschrift|gutschriftfällig|wertpapier(?:kauf|verkauf)$|geschäftsabrechnung|abrechnung(?:dividende|ertrag))"
        let ende = klein.indices.first { $0 > beginn && !treffer(abrechnung, in: klein[$0]).isEmpty } ?? klein.endIndex
        var seite = Steuerseite(bereich: beginn..<ende)
        let kopf = knapp[beginn..<min(ende, beginn + 6)].joined(separator: " ")
        seite.isin = treffer("[A-Z]{2}[A-Z0-9]{9}[0-9](?![A-Z0-9])", in: kopf).compactMap { gruppe($0, 0, in: kopf) }.first(where: istGueltigeISIN)
        seite.nachDerSumme = klein[seite.bereich].contains { $0.contains("vorsteuern") || $0.hasPrefix("steuerlichebehandlung:") }
        if koepfe.count == 1 { seite.rechnung = steuerrechnung(klein, seite.bereich) }
        return seite
    }

    /// Betrag am Ende einer Zeile ohne Leerzeichen, mit Vorzeichen: „kapitalertragsteuer(2)eur-551,67“.
    private static func endbetrag(_ klein: String, nach wort: String) -> Double? {
        let muster = "^" + wort + "(?:\\(\\d+\\))*:?eur([-−–]?)(\\d{1,3}(?:\\.\\d{3})*|\\d+),(\\d{2})([-−–]?)$"
        guard let t = treffer(muster, in: klein).first, let ganz = gruppe(t, 2, in: klein), let cent = gruppe(t, 3, in: klein),
              let wert = Double(ganz.replacingOccurrences(of: ".", with: "") + "." + cent) else { return nil }
        let minus = [1, 4].contains { !(gruppe(t, $0, in: klein) ?? "").isEmpty }
        return minus ? -wert : wert
    }

    private static func steuerrechnung(_ klein: [String], _ bereich: Range<Int>) -> Steuerrechnung? {
        func erste(_ wort: String, ab: Int) -> (wert: Double, zeile: Int)? {
            for i in ab..<bereich.upperBound { if let w = endbetrag(klein[i], nach: wort) { return (w, i) } }
            return nil
        }
        guard let vor = erste("zuihrengunstenvorsteuern", ab: bereich.lowerBound), let nach = erste("zuihrengunstennachsteuern", ab: vor.zeile + 1),
              vor.wert > 0, nach.wert > 0 else { return nil }
        var steuern: [[Betrag]] = [], gesamt = 0.0, zeichen: Set<Bool> = []
        for wort in ["kapitalertragsteuer", "solidaritätszuschlag", "kirchensteuer"] {
            guard let s = erste(wort, ab: vor.zeile + 1), s.zeile < nach.zeile else { return nil }
            gesamt += s.wert
            if s.wert != 0 { zeichen.insert(s.wert > 0) }
            steuern.append(s.wert == 0 ? [] : [Betrag(wert: abs(s.wert), waehrung: nil, zeile: s.zeile)])
        }
        guard zeichen.count < 2, abs(vor.wert + gesamt - nach.wert) < 0.0051 else { return nil }
        // Die Bank nennt die Summe noch einmal: Ist sie zu lesen, muss auch sie stimmen.
        if let summe = erste("(?:abgeführte|erstattete)steuern", ab: vor.zeile + 1), summe.zeile < nach.zeile, abs(summe.wert - gesamt) >= 0.0051 { return nil }
        return Steuerrechnung(vor: vor.wert, nach: nach.wert, zeileNach: nach.zeile, steuern: steuern, erstattet: zeichen == [true], summe: Rechner.runde(abs(gesamt)))
    }

    /// Steht bei der Summe „vor Steuern“, oder verweist der Beleg auf die Steuermitteilung?
    static func istVorSteuern(_ summe: Betrag?, _ zeilen: [String], _ klein: String) -> Bool {
        if klein.contains("separaten steuermitteilung") { return true }
        guard let zeile = summe?.zeile else { return false }
        return (max(0, zeile - 1)...min(zeilen.count - 1, zeile + 1)).contains { i in
            let text = zeilen[i].lowercased()
            // Darunter nur, wenn die Zeile selbst keine Zahl hat: „Gewinn vor Steuern 100,00“ gehört nicht zur Summe.
            return text.contains("vor steuern") && (i <= zeile || !text.contains(where: \.isNumber))
        }
    }
}
