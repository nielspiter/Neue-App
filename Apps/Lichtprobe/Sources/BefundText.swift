import Foundation

/// Texte zu einem Befund: ein Satz als Titel, je Sache eine Zeile, die sagt, was Gradino tut.
enum BefundText {
    /// Kurzer Name, für das Archiv und die Marken.
    static func titel(_ art: BefundArt) -> String { T("befund.\(art.rawValue)") }

    /// Lichtsache unter den Punkten, wenn es eine gibt (höchstens eine zählt für den Satz).
    private static func licht(_ arten: [BefundArt]) -> BefundArt? {
        arten.first { [.dunkel, .hell, .gesichtImSchatten].contains($0) }
    }

    /// Der Befund als ein Satz. Je Kombination ein eigener Text, nicht zusammengesetzt.
    static func satz(_ arten: [BefundArt]) -> String {
        let schief = arten.contains(.horizont)
        if let licht = licht(arten) { return T(schief ? "satz.\(licht.rawValue).horizont" : "satz.\(licht.rawValue)") }
        if schief { return T("satz.horizont") }
        if arten.contains(.unscharf) { return T("satz.unscharf") }
        if let farbe = arten.first(where: \.istFarbe) { return titel(farbe) }
        return T("satz.gut")
    }

    /// Titel ohne Befund: „Alles gut“ nur, wenn sich jeder Punkt beurteilen ließ, sonst „3 von 4 Punkten gut“.
    static func satzOhneBefund(_ m: Messung) -> String {
        let alle = BefundRegeln.Pruefpunkt.allCases.count, offen = BefundRegeln.nichtBeurteilt(m).count
        return offen == 0 ? T("satz.gut") : T("satz.gut.offen", alle - offen, alle)
    }

    /// Überschrift im Archiv: wie der Satz, nur der Horizont allein kürzer.
    static func archivTitel(_ arten: [BefundArt]) -> String {
        licht(arten) == nil && arten.contains(.horizont) ? titel(.horizont) : satz(arten)
    }

    /// Was nach dem Richten wirklich anders ist. Was gelassen wurde, wird nicht behauptet.
    static func ergebnisSatz(_ befunde: [Befund], korrektur k: Korrektur) -> String {
        if k == Korrektur() { return T("jetzt.original") }
        let erledigt = befunde.filter { gerichtet($0, k) }
        let gerade = erledigt.contains { $0.art == .horizont }
        if let licht = licht(erledigt.map(\.art)) {
            if licht == .hell, !gerade, befunde.contains(where: \.ausgebrannt) { return T("jetzt.ausgebrannt") }
            return T(gerade ? "jetzt.\(licht.rawValue).horizont" : "jetzt.\(licht.rawValue)")
        }
        if gerade { return T("jetzt.horizont") }
        return T(erledigt.contains { $0.art.istFarbe } ? "jetzt.farbe" : "jetzt.anders")
    }

    /// Was Gradino mit diesem Punkt tut: „Heller“, „Gerade drehen“. Farbe ist Geschmack und wird nur genannt.
    static func handlung(_ art: BefundArt) -> String { T("handlung.\(art.rawValue)") }

    /// Was der Hauptknopf richtet: alles Reparierbare außer der Farbe.
    static func richtbar(_ befunde: [Befund]) -> [Befund] { befunde.filter { $0.reparierbar && !$0.art.istFarbe } }

    /// Der Hauptknopf nennt die Wirkung: „Gerade drehen“, „Person aufhellen“, bei mehreren Punkten „Beides richten“.
    static func knopf(_ befunde: [Befund]) -> String {
        let liste = richtbar(befunde)
        if liste.count == 1 { return T("befund.knopf.\(liste[0].art.rawValue)") }
        return T(liste.count == 2 ? "befund.beides" : "befund.alles")
    }

    static func wert(_ b: Befund) -> String {
        switch b.art {
        case .horizont: return T("wert.grad", abs(b.wert).oneDecimal)
        case .dunkel, .hell, .gesichtImSchatten: return blenden(b.wert)
        case .zuBlau, .zuWarm: return T("wert.ansehen")
        case .unscharf: return ""
        }
    }

    /// Kleine Zeile unter dem Punkt, wenn die Reparatur Grenzen hat.
    static func grenze(_ b: Befund) -> String? {
        if !b.reparierbar { return T("befund.nichtReparierbar") }
        return b.ausgebrannt ? T("befund.ausgebrannt") : nil
    }

    /// „½ Stufe“, „1 Stufe“, „1½ Stufen“.
    static func blenden(_ wert: Double) -> String { T(wert <= 1 ? "wert.stufe" : "wert.stufen", wert.stufe) }

    /// Alles, was eine Korrektur ändert, mit seinem Maß: „+2 Stufen · 2,5°“; nil = nichts geändert.
    static func mass(_ k: Korrektur) -> String? {
        let teile = [BefundArt.dunkel, .gesichtImSchatten, .horizont, .zuBlau].compactMap { art -> String? in
            let wert = k.wert(art)
            guard wert != 0 else { return nil }
            if art == .horizont || art.istFarbe { return zahl(wert, art) }
            // Mit dem Schieber gibt es Zehntel, die kein Viertel sind.
            let viertel = abs(wert * 4 - (wert * 4).rounded()) < 0.001
            let text = viertel ? zahl(wert, art) : (wert < 0 ? "−" : "+") + abs(wert).oneDecimal
            return T(abs(wert) <= 1 ? "wert.stufe" : "wert.stufen", text)
        }
        return teile.isEmpty ? nil : teile.joined(separator: "\u{00A0}· ")
    }

    /// Hat die Korrektur diesen Punkt in die richtige Richtung verändert?
    static func gerichtet(_ b: Befund, _ k: Korrektur) -> Bool {
        switch b.art {
        // „Gerade“ nur, wenn von der Neigung höchstens ein halbes Grad bleibt; wer bewusst schief dreht, bekommt kein „gerade“.
        case .horizont: return k.drehungGrad != 0 && abs(b.wert + k.drehungGrad) <= 0.5
        case .dunkel: return k.belichtung > 0
        case .hell: return k.belichtung < 0
        case .gesichtImSchatten: return k.schatten > 0
        case .zuBlau: return k.waerme > 0
        case .zuWarm: return k.waerme < 0
        case .unscharf: return false
        }
    }

    // MARK: Streifen

    /// Beschriftung der fünf Streifen: Original, sonst der echte Wert. „2 Stufen“ im Befund heißt hier „+2“.
    static func streifen(_ i: Int, art: BefundArt, vorschlag v: Double) -> String {
        if i == (v == 0 ? 2 : 0) { return T("streifen.original") }
        return zahl(Korrektur.stufenWerte(art, vorschlag: v)[i], art)
    }

    /// Mit Vorzeichen beim Licht und bei der Farbe („+1½“, „−6 %“), beim Drehen nur der Winkel.
    static func zahl(_ wert: Double, _ art: BefundArt) -> String {
        let betrag = abs(wert), zeichen = wert < 0 ? "−" : "+"
        if art == .horizont { return T("wert.grad", betrag.oneDecimal) }
        if art.istFarbe { return zeichen + betrag.whole + "\u{00A0}%" }
        return zeichen + betrag.stufe
    }

    /// Dasselbe zum Vorlesen: beim Licht mit dem Wort „Stufe“, beim Vorschlag mit diesem Wort davor.
    static func gewaehlt(_ i: Int, art: BefundArt, vorschlag v: Double) -> String {
        let text = streifen(i, art: art, vorschlag: v)
        guard i != (v == 0 ? 2 : 0) else { return text }
        let stufen = art == .horizont || art.istFarbe ? text
            : T(abs(Korrektur.stufenWerte(art, vorschlag: v)[i]) <= 1 ? "wert.stufe" : "wert.stufen", text)
        return i == 2 ? T("streifen.mitte") + ", " + stufen : stufen
    }

    /// Vorgelesen, wenn nichts zu richten ist: nennt nur, was wirklich gemessen wurde, und sagt offen, was nicht.
    static func unauffaellig(_ m: Messung) -> String {
        let offen = BefundRegeln.nichtBeurteilt(m)
        func namen(_ liste: [BefundRegeln.Pruefpunkt]) -> String { liste.map { T("messung.\($0.rawValue)") }.joined(separator: ", ") }
        let gut = T("befund.keiner.text", namen(BefundRegeln.Pruefpunkt.allCases.filter { !offen.contains($0) }))
        return offen.isEmpty ? gut : gut + " " + T("befund.keiner.offen", namen(offen))
    }

    // MARK: Tage

    /// „Heute“, „Gestern“, „Montag“, sonst „11. Dezember“ (mit Jahr, wenn es nicht das laufende ist).
    static func tag(_ datum: Date, heute: Date = .now) -> String {
        let kalender = Calendar.current
        let abstand = kalender.dateComponents([.day], from: kalender.startOfDay(for: datum), to: kalender.startOfDay(for: heute)).day ?? 0
        let text: String
        switch abstand {
        case 0: text = T("tag.heute")
        case 1: text = T("tag.gestern")
        case 2...6: text = datum.local(.dateTime.weekday(.wide))
        default:
            let gleichesJahr = kalender.component(.year, from: datum) == kalender.component(.year, from: heute)
            text = gleichesJahr ? datum.local(.dateTime.day().month(.wide)) : datum.local(.dateTime.day().month(.wide).year())
        }
        return text.prefix(1).uppercased() + text.dropFirst()
    }
}

extension Double {
    /// Blendenstufen mit Vierteln als Bruch, z. B. „1½“.
    var stufe: String {
        let viertel = Int((self * 4).rounded()), ganz = viertel / 4
        let bruch = ["", "¼", "½", "¾"][viertel % 4]
        if ganz == 0 { return bruch.isEmpty ? "0" : bruch }
        return "\(ganz)\(bruch)"
    }
}
