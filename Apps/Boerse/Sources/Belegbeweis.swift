import Foundation

/// Der Beweis eines Belegs. Gelesene Beträge gelten nur dann ohne Nachfrage, wenn sie sich selbst belegen: Stück × Kurs ergibt den Kurswert, und
/// Kurswert, Gebühren und Steuern ergeben auf den Cent die Summe, die der Beleg selbst nennt. Fehlt ein Glied oder geht es nicht auf, wird gefragt.
extension DokumentLeser {
    /// Alles, was auf dem Beleg als Betrag, Abzug oder Summe in Frage kommt, jedes mit seiner Zeile.
    struct Posten {
        var art: BuchungsArt?
        /// Kurswert oder Bruttobetrag; leer, wenn der Beleg keinen nennt.
        var werte: [Betrag] = []
        /// Stück × Kurs in Heimatwährung, wenn der Beleg keinen Betrag nennt.
        var errechnet: Double?
        /// Stück × Kurs ergibt den genannten Betrag.
        var kursBelegt = false
        var gebuehren: [Betrag] = []
        var gutschriften: [Betrag] = []
        /// Kapitalertragsteuer, Solidaritätszuschlag, Kirchensteuer.
        var steuern: [[Betrag]] = [[], [], []]
        /// Eine Zeile „Steuern“ für alle zusammen; mit Plus ist sie zurückgegeben.
        var sammelsteuer: [(betrag: Betrag, zurueck: Bool)] = []
        var quellensteuer: [Betrag] = []
        /// „Anrechenbare Quellensteuer“ kann einbehalten sein oder nur in der Steuerrechnung stehen.
        var anrechenbar: [Betrag] = []
        var summen: [Betrag] = []
        /// Zeilen, die eine Gebühr oder Steuer ohne lesbare Zahl nennen.
        var gebuehrOhneZahl: [Int] = []
        var steuerOhneZahl: [Int] = []

        var mitSteuer: Bool { art == .verkauf || art == .ausschuettung }
    }

    /// Eine Lesart: welcher Betrag und welche Abzüge zusammengehören.
    struct Lesart: Equatable {
        var wert: Betrag?
        var gebuehren: [Betrag] = []
        var gutschriften: [Betrag] = []
        var steuern: [[Betrag]] = [[], [], []]
        var quellensteuer: [Betrag] = []

        var alle: [Betrag] { (wert.map { [$0] } ?? []) + gebuehren + gutschriften + steuern.flatMap { $0 } + quellensteuer }
    }

    /// Umrechnung in Heimatwährung und wie ungenau der gedruckte Kurs höchstens ist.
    struct Umrechnung {
        var heim: String
        /// Heimatwährung je Einheit der fremden; `nil`: Der Beleg nennt keinen Kurs.
        var kurs: (String) -> Double?
        var ungenau: Double
        /// Worin ein Betrag ohne Währungszeichen zählt, wenn der Beleg die Heimatwährung nirgends nennt, eine andere aber schon.
        var ohneZeichen: String?

        func waehrung(_ b: Betrag) -> String { b.waehrung ?? ohneZeichen ?? heim }
        func istFremd(_ b: Betrag) -> Bool { waehrung(b) != heim }

        func wert(_ b: Betrag) -> Double? { istFremd(b) ? kurs(waehrung(b)).map { b.wert * $0 } : b.wert }

        /// Auf Cent gerundet; `nil`, wenn für einen der Beträge der Kurs fehlt.
        func summe(_ liste: [Betrag]) -> Double? {
            var gesamt = 0.0
            for b in liste {
                guard let w = wert(b) else { return nil }
                gesamt += w
            }
            return Rechner.runde(gesamt)
        }
    }

    /// Was aus einer Lesart herauskommt, in Heimatwährung.
    struct Ergebnis {
        var betrag: Double
        var abzuege: Double
        /// Kommt vom Konto weg oder dort an.
        var ende: Double
    }

    static func rechne(_ l: Lesart, _ p: Posten, _ u: Umrechnung) -> Ergebnis? {
        guard let betrag = l.wert.map({ u.summe([$0]) }) ?? p.errechnet, betrag > 0, let gebuehren = u.summe(l.gebuehren), gebuehren >= 0 else { return nil }
        guard p.mitSteuer else { return Ergebnis(betrag: betrag, abzuege: gebuehren, ende: betrag + gebuehren) }
        guard let zurueck = u.summe(l.gutschriften), let quelle = u.summe(l.quellensteuer) else { return nil }
        var steuer = 0.0
        for art in l.steuern {
            guard let s = u.summe(art) else { return nil }
            steuer += s
        }
        // Kostet ein kleiner Verkauf mehr, als er bringt, nennt der Beleg die Belastung; gelesen wird sie ohne Vorzeichen.
        return Ergebnis(betrag: betrag, abzuege: gebuehren + zurueck + steuer + quelle, ende: abs(betrag - gebuehren - steuer + zurueck - quelle))
    }

    /// In Heimatwährung auf den Cent. Nach einer Umrechnung bleibt je Betrag ein halber Cent und die Rundung des gedruckten Kurses.
    static func spielraum(_ l: Lesart, _ summe: Betrag, _ u: Umrechnung) -> Double {
        let anzahl = (l.alle + [summe]).filter(u.istFremd).count
        return anzahl == 0 ? 0.0051 : 0.0051 + 0.005 * Double(anzahl) + u.ungenau * (u.wert(summe) ?? 0)
    }

    /// Sucht die Lesart, deren Rechnung eine Summe des Belegs trifft; die letzte Summe zuerst.
    static func beweise(_ p: Posten, _ u: Umrechnung) -> (lesart: Lesart, summe: Betrag)? {
        for summe in p.summen.reversed() {
            let zeile = summe.zeile ?? 0
            for lesart in lesarten(p, vor: zeile, u) where beweist(lesart, summe, p, u) { return (lesart, summe) }
        }
        return nil
    }

    /// Was gilt, solange nichts bewiesen ist: von jedem die erste Zeile. Es wird nur vorgeschlagen und abgefragt.
    static func ersteLesart(_ p: Posten, _ heim: String) -> Lesart {
        Lesart(wert: p.werte.first, gebuehren: einmalig(p.gebuehren), gutschriften: einmalig(p.gutschriften),
               steuern: p.steuern.map { Array(bevorzugt($0, heim).prefix(1)) }, quellensteuer: Array(p.quellensteuer.prefix(1)))
    }

    private static func lesarten(_ p: Posten, vor zeile: Int, _ u: Umrechnung) -> [Lesart] {
        func davor(_ l: [Betrag]) -> [Betrag] { l.filter { ($0.zeile ?? 0) < zeile } }
        func verschiedene<T: Equatable>(_ l: [T]) -> [T] { l.reduce(into: []) { if !$0.contains($1) { $0.append($1) } } }
        let heimisch = p.steuern.map { bevorzugt($0, u.heim) }
        // Mal steht jede Steuer einmal da, mal je Inhaber, mal auf Seite 2 noch einmal, mal in zwei Währungen.
        let steuern = verschiedene([heimisch.map { Array($0.prefix(1)) }, heimisch.map(davor), heimisch.map { einmalig(davor($0)) }, heimisch.map(einmalig), heimisch,
                                    p.steuern.map { einmalig(davor($0)) }])
        let gebuehrHeim = bevorzugt(p.gebuehren, u.heim)
        let gebuehren = verschiedene([p.gebuehren, einmalig(p.gebuehren), einmalig(davor(p.gebuehren)), gebuehrHeim, einmalig(gebuehrHeim)])
        var quellen = [Array(p.quellensteuer.prefix(1)), p.quellensteuer, davor(p.quellensteuer)]
        if p.art == .ausschuettung, p.quellensteuer.isEmpty, let eine = p.anrechenbar.first { quellen.append([eine]) }
        let gutschriften = verschiedene([p.gutschriften, einmalig(p.gutschriften)])
        let werte: [Betrag?] = p.werte.isEmpty ? [nil] : p.werte
        var liste: [Lesart] = []
        for wert in werte {
            for s in steuern {
                for q in verschiedene(quellen) {
                    for g in gebuehren {
                        for z in gutschriften { liste.append(Lesart(wert: wert, gebuehren: g, gutschriften: z, steuern: s, quellensteuer: q)) }
                    }
                }
            }
            for eine in p.sammelsteuer {
                for q in verschiedene(quellen) {
                    liste.append(Lesart(wert: wert, gebuehren: p.gebuehren, gutschriften: eine.zurueck ? [eine.betrag] : [],
                                        steuern: [eine.zurueck ? [] : [eine.betrag], [], []], quellensteuer: q))
                }
            }
        }
        return liste
    }

    /// Belegt diese Summe die Lesart? Dazu muss die Rechnung aufgehen, und hinter der Summe darf nichts stehen, was sie nicht erklärt: Sonst ist es
    /// nur eine Zwischensumme.
    private static func beweist(_ l: Lesart, _ summe: Betrag, _ p: Posten, _ u: Umrechnung) -> Bool {
        guard let e = rechne(l, p, u), let ende = u.wert(summe).map(Rechner.runde), ende > 0, abs(e.ende - ende) <= spielraum(l, summe, u) else { return false }
        let zeile = summe.zeile ?? 0
        func danach(_ b: Betrag) -> Bool { (b.zeile ?? 0) > zeile }
        // Eine Zeile beweist sich nicht selbst, außer Stück × Kurs ergibt sie.
        if let wert = l.wert, wert.zeile == summe.zeile, !p.kursBelegt { return false }
        // Eine Gebühr hinter der Summe, die nicht mitgerechnet ist.
        for g in p.gebuehren where danach(g) && !l.gebuehren.contains(where: { $0.beschriftung == g.beschriftung && $0.wert == g.wert }) { return false }
        let ohneSteuer = l.steuern.allSatisfy { ($0.first?.wert ?? 0) == 0 } && l.quellensteuer.allSatisfy { $0.wert == 0 }
        let spaeteSteuern = (p.steuern + [p.quellensteuer]).flatMap { $0 }.filter { danach($0) && $0.wert > 0 }
        if p.art == .ausschuettung, ohneSteuer, !spaeteSteuern.isEmpty { return false }
        // Eine spätere, andere Summe muss die Erstattung einer Steuer sein, die vor ihr steht.
        for andere in p.summen where danach(andere) && abs(andere.wert - summe.wert) >= 0.0051 {
            let steuerDavor = p.steuern.contains { $0.contains { danach($0) && ($0.zeile ?? 0) < (andere.zeile ?? 0) } }
            if !steuerDavor || andere.wert >= summe.wert * 0.4 { return false }
        }
        // Eine Gebühr oder Steuer ohne lesbare Zahl hinter der Summe.
        let offeneGebuehr = p.gebuehrOhneZahl.contains { $0 > zeile }, offeneSteuer = p.steuerOhneZahl.contains { $0 > zeile }
        if e.abzuege > 0 { return !offeneGebuehr && (!offeneSteuer || !ohneSteuer) }
        let offen = !p.gebuehrOhneZahl.isEmpty || !p.steuerOhneZahl.isEmpty
        return !offen || (l.wert != nil && !offeneGebuehr && !offeneSteuer)
    }

    /// Ein Steuerausgleich hinter der Summe eines Verkaufs hat eine eigene Gutschrift.
    enum Ausgleich: Equatable { case keiner, erstattet([Betrag], Double), unklar }

    static func ausgleich(_ l: Lesart, _ summe: Betrag, _ p: Posten) -> Ausgleich {
        guard p.mitSteuer, l.gutschriften.isEmpty, l.steuern.allSatisfy(\.isEmpty) else { return .keiner }
        let zeilen = p.steuern.flatMap { $0 }.filter { ($0.zeile ?? 0) > (summe.zeile ?? 0) && $0.wert > 0 }
        guard let letzte = zeilen.compactMap(\.zeile).max() else { return .keiner }
        let steuern = p.steuern.flatMap { art in einmalig(art.filter { zeilen.contains($0) }) }, gesamt = Rechner.runde(steuern.reduce(0) { $0 + $1.wert })
        let belegt = p.summen.contains { ($0.zeile ?? 0) > letzte && abs($0.wert - gesamt) < 0.0051 }
        return belegt && p.art == .verkauf ? .erstattet(steuern, gesamt) : .unklar
    }

    /// Ergibt Stück × Kurs den Betrag? Auf den Cent, soweit der gedruckte, gerundete Kurs das zulässt, und nie mehr als fünf Cent daneben.
    static func ergibt(stueck: Double?, kurs: Double?, betrag: Double?, genau: Bool = false) -> Bool {
        guard let stueck, let kurs, let betrag, stueck > 0, kurs > 0, betrag > 0 else { return false }
        let rundung = genau ? 0 : min(0.045, stueck * 0.5 * pow(10, -Double(nachkommastellen(kurs))))
        return abs(Rechner.runde(stueck * kurs) - betrag) <= 0.0051 + rundung
    }

    /// Passt Stück × Betrag je Stück im Rahmen der gedruckten Rundung? Das beweist keine Stückzahl, widerspricht ihr aber auch nicht.
    /// `kurs`: Umrechnung, wenn beides in verschiedenen Währungen dasteht.
    static func vertraegt(stueck: Double, satz: Double, betrag: Double, kurs: Double = 1) -> Bool {
        guard stueck > 0, satz > 0, betrag > 0, kurs > 0 else { return false }
        let rundung = stueck * 0.5 * pow(10, -Double(nachkommastellen(satz))) * kurs
        return abs(stueck * satz * kurs - betrag) <= 0.0051 + rundung + betrag * 0.000_5
    }

    /// Zwei bis acht.
    static func nachkommastellen(_ wert: Double) -> Int {
        (2..<8).first { stellen in
            let gross = wert * pow(10, Double(stellen))
            return abs(gross - gross.rounded()) < 0.000_001
        } ?? 8
    }

    /// Steht derselbe Posten auch in Heimatwährung da, zählt nur die.
    static func bevorzugt(_ liste: [Betrag], _ heim: String) -> [Betrag] {
        let eigene = liste.filter { $0.waehrung == heim }
        return eigene.isEmpty ? liste : eigene
    }

    /// Dieselbe Beschriftung mit demselben Betrag nur einmal (Belege über zwei Seiten wiederholen sie).
    static func einmalig(_ liste: [Betrag]) -> [Betrag] {
        var ergebnis: [Betrag] = []
        for b in liste where !ergebnis.contains(where: { $0.beschriftung == b.beschriftung && $0.wert == b.wert && $0.waehrung == b.waehrung }) { ergebnis.append(b) }
        return ergebnis
    }

    /// Halbe letzte Stelle des gedruckten Umrechnungskurses im Verhältnis zum Kurs.
    static func ungenau(_ kurs: Double?, in zeilen: [String]) -> Double {
        guard let kurs, kurs > 0 else { return 0.000_05 }
        for zeile in zeilen {
            for t in treffer("(?<![\\d.,])(\\d{1,3}),(\\d{3,8})(?!\\d)", in: zeile) {
                guard let ganz = gruppe(t, 1, in: zeile), let bruch = gruppe(t, 2, in: zeile), let wert = Double(ganz + "." + bruch), wert > 0 else { continue }
                if abs(wert - kurs) < 1e-9 || abs(1 / wert - kurs) < 1e-9 { return 0.5 * pow(10, -Double(bruch.count)) / wert }
            }
        }
        return 0.000_05
    }

    // MARK: Mehrere Belege

    /// Nennt der Text zwei Abrechnungen: zwei gültige Kennungen, jede mit eigenem Betrag und eigener Summe?
    static func mehrereBelege(_ text: String) -> Bool {
        let zeilen = einheitlich(zeilen: rohZeilen(text))
        var kennungen: [(isin: String, zeile: Int)] = []
        for (nummer, zeile) in zeilen.enumerated() {
            for kennung in gueltigeKennungen(zeile) where kennungen.last?.isin != kennung { kennungen.append((kennung, nummer)) }
        }
        guard Set(kennungen.map(\.isin)).count > 1 else { return false }
        var eigene: Set<String> = []
        for (i, k) in kennungen.enumerated() {
            let ende = i + 1 < kennungen.count ? kennungen[i + 1].zeile : zeilen.count
            guard k.zeile < ende else { continue }
            let teil = Array(zeilen[k.zeile..<ende]).filter { !$0.isEmpty }
            let betrag = alleBetraege(nach: ["kurswert"] + bruttoMuster, in: teil, letzte: true).contains { $0.wert > 0 }
            if betrag, !summenBetraege(teil).isEmpty { eigene.insert(k.isin) }
        }
        return eigene.count > 1
    }

    /// Die Halbjahresabrechnung eines Sparplans: mehrere Zeilen, jede mit eigenem Tag, Stück, Kurs und Betrag, dafür keine Summe je Kauf.
    static func istSammelabrechnung(_ text: String) -> Bool {
        let zeilen = einheitlich(zeilen: rohZeilen(text))
        var tage: Set<String> = []
        for (i, zeile) in zeilen.enumerated() {
            guard let t = treffer("(?<!\\d)" + tagMuster + "(?!\\d)", in: zeile).first, let tag = gruppe(t, 0, in: zeile) else { continue }
            // Schlusstag, Stück, Kurs, Betrag in festen Spalten.
            if !treffer("^" + tagMuster + "\\s+\\d+,\\d{4}\\s+\\d+,\\d{4}\\s+(?:EUR\\s+)?[\\d.]+,\\d{2} EUR$", in: zeile).isEmpty {
                tage.insert(tag)
                continue
            }
            let hier = zahlen(in: zeile)
            guard (3...10).contains(hier.count) else { continue }
            // Ein Rabatt steht mit der Summe in der Zeile darunter.
            let betraege = hier + (i + 1 < zeilen.count ? zahlen(in: zeilen[i + 1]) : [])
            let geht = hier.indices.contains { a in
                hier.indices.contains { b in
                    a != b && nachkommastellen(hier[a]) > 2 && hier[b] > 1.05 && hier[a] != 1
                        && betraege.enumerated().contains { c, betrag in c != a && c != b && betrag > 1 && abs(hier[a] * hier[b] - betrag) <= 0.0051 + 0.000_05 * hier[b] }
                }
            }
            if geht { tage.insert(tag) }
        }
        return tage.count > 1
    }

    static func gueltigeKennungen(_ text: String) -> [String] {
        treffer(isinMuster, in: text).compactMap { gruppe($0, 0, in: text) }.filter(istGueltigeISIN)
    }

    /// Welche Seiten einer Aufnahme zusammengehören. Eine Seite beginnt einen neuen Beleg, wenn sie ein anderes Wertpapier mit eigenem Betrag
    /// nennt oder für sich allein eine andere, vollständige Abrechnung ist. Eine Fortsetzung (Steuerseite, Kleingedrucktes) bleibt beim Beleg davor.
    static func gruppen(seiten: [String], heim: String = Steuerland.aktuell.waehrung) -> [[Int]] {
        var gruppen: [[Int]] = [[]]
        var kennungen: Set<String> = []
        var geld: (betrag: Double, ende: Double)?
        var ganzer: ErkannteAbrechnung?
        for (nummer, text) in seiten.enumerated() {
            let e = parse(text: text, heim: heim), hier = Set(gueltigeKennungen(text))
            var neu = !hier.isEmpty && !kennungen.isEmpty && hier.isDisjoint(with: kennungen) && (e.gelesenerBetrag != nil || e.ausmachenderBetrag != nil)
            var betraege: (betrag: Double, ende: Double)?
            if let b = e.gelesenerBetrag, let s = e.ausmachenderBetrag { betraege = (b, s) }
            if let geld, let betraege, abs(geld.betrag - betraege.betrag) >= 0.005, abs(geld.ende - betraege.ende) >= 0.005 { neu = true }
            let allein = e.istGanzerBeleg ? e : nil
            if let allein, let ganzer, !allein.istDerselbe(ganzer) { neu = true }
            if neu, gruppen[gruppen.count - 1].isEmpty == false {
                gruppen.append([])
                kennungen = []
                ganzer = nil
            }
            kennungen.formUnion(hier)
            geld = betraege ?? geld
            ganzer = allein ?? ganzer
            gruppen[gruppen.count - 1].append(nummer)
        }
        return gruppen
    }

    /// Teilt eine Aufnahme mit mehreren Belegen, jeden mit seinen Seiten und Zeilen. Ein Beleg bleibt, wie er ist.
    static func belege(in dokument: GelesenesDokument, heim: String = Steuerland.aktuell.waehrung) -> [GelesenesDokument] {
        guard dokument.seitentexte.count > 1 else { return [dokument] }
        let gruppen = gruppen(seiten: dokument.seitentexte, heim: heim)
        guard gruppen.count > 1 else { return [dokument] }
        return gruppen.map { gruppe in
            // Von langen PDFs gibt es nur für die ersten Seiten Bilder.
            let mitBild = gruppe.filter { dokument.seiten.indices.contains($0) }
            let texte = gruppe.map { dokument.seitentexte[$0] }
            var teil = GelesenesDokument(text: texte.joined(separator: "\n"), seitentexte: texte)
            teil.seiten = mitBild.map { dokument.seiten[$0] }
            for (neu, alt) in mitBild.enumerated() {
                teil.zeilen += dokument.zeilen.filter { $0.seite == alt }.map { GeleseneZeile(text: $0.text, rahmen: $0.rahmen, seite: neu) }
            }
            return teil
        }
    }
}

extension ErkannteAbrechnung {
    /// Der Betrag, wie er auf dem Beleg steht oder sich aus der Summe ergibt.
    var gelesenerBetrag: Double? { art == .ausschuettung ? bruttobetrag : kurswert }

    /// Kennung, Stück, Tag und ein belegter Betrag: Das ist für sich allein eine Abrechnung.
    var istGanzerBeleg: Bool {
        guard let art, [.kauf, .verkauf, .ausschuettung].contains(art), isin != nil, stueck != nil, datum != nil else { return false }
        return summeBelegt || (kursBelegt && ausmachenderBetrag != nil)
    }

    func istDerselbe(_ e: ErkannteAbrechnung) -> Bool {
        isin == e.isin && art == e.art && stueck == e.stueck && gelesenerBetrag == e.gelesenerBetrag && datum == e.datum
    }
}
