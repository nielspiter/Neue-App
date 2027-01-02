import PhotoCore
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

    /// Titel ohne Befund: „Alles gut“ nur, wenn sich jeder Punkt beurteilen ließ.
    static func satzOhneBefund(_ m: Messung) -> String {
        T(BefundRegeln.nichtBeurteilt(m).isEmpty ? "satz.gut" : "satz.gut.offen")
    }

    /// Überschrift im Archiv: wie der Satz, nur der Horizont allein kürzer. Ohne Befund, aber von Hand geändert: nicht „Alles gut“.
    static func archivTitel(_ arten: [BefundArt], korrektur: Korrektur? = nil) -> String {
        if arten.isEmpty, let korrektur, korrektur != Korrektur() { return T("jetzt.anders") }
        return licht(arten) == nil && arten.contains(.horizont) ? titel(.horizont) : satz(arten)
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
        if k.viereck != nil { return T("jetzt.entzerrt") }
        if k.ohneAusschnitt == Korrektur() { return T("jetzt.zugeschnitten") }
        if gerade { return T("jetzt.horizont") }
        return T(erledigt.contains { $0.art.istFarbe } ? "jetzt.farbe" : "jetzt.anders")
    }

    /// Was Gradino mit diesem Punkt tut: „Heller“, „Gerade drehen“. Farbe ist Geschmack und wird nur genannt.
    static func handlung(_ art: BefundArt) -> String { T("handlung.\(art.rawValue)") }

    /// Ab so vielen Stufen heißt es „deutlich“.
    static let deutlichAb = 1.5

    /// Neue Gestaltung: beim Licht mit der Stärke in Worten („Deutlich heller“) statt in Stufen.
    static func wirkung(_ b: Befund) -> String {
        let licht: Bool = [.dunkel, .hell, .gesichtImSchatten].contains(b.art)
        return licht && b.wert >= deutlichAb ? T("handlung.\(b.art.rawValue).deutlich") : handlung(b.art)
    }

    /// Der Wert neben `wirkung`: Beim Licht steckt er schon im Wort.
    static func wertKurz(_ b: Befund) -> String {
        [.dunkel, .hell, .gesichtImSchatten].contains(b.art) ? "" : wert(b)
    }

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
        case .unscharf, .kontrast, .saettigung: return ""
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
        var teile = [BefundArt.dunkel, .gesichtImSchatten, .horizont, .zuBlau, .kontrast, .saettigung].compactMap { art -> String? in
            let wert = k.wert(art)
            guard wert != 0 else { return nil }
            if art == .horizont || art.istFarbe { return zahl(wert, art) }
            // Mehrere Prozentwerte: Hier muss dabeistehen, wovon.
            if art.inProzent { return T("punkt.\(art.rawValue)") + "\u{00A0}" + zahl(wert, art) }
            return stufen(wert, zeichen: wert < 0 ? "−" : "+")
        }
        if k.viereck != nil { teile.append(T("entzerren.mass")) }
        if k.ausschnitt != nil { teile.append(T("zuschnitt.mass")) }
        return teile.isEmpty ? nil : teile.joined(separator: "\u{00A0}· ")
    }

    /// „+1½ Stufen“, „0,3 Stufe“. Mit dem Schieber gibt es Zehntel, die kein Viertel sind.
    private static func stufen(_ wert: Double, zeichen: String = "") -> String {
        let betrag = abs(wert), viertel = abs(betrag * 4 - (betrag * 4).rounded()) < 0.001
        return T(betrag <= 1 ? "wert.stufe" : "wert.stufen", zeichen + (viertel ? betrag.stufe : betrag.oneDecimal))
    }

    /// Was eingestellt ist, in Worten: „1 Stufe dunkler“, „12 % wärmer“, „2,5° links“; bei null „Original“.
    static func einstellung(_ wert: Double, _ art: BefundArt) -> String {
        if abs(wert) < 0.05 { return T("streifen.original") }
        if art == .horizont { return gedreht(wert) }
        return (art.inProzent ? abs(wert).whole + "\u{00A0}%" : stufen(wert)) + " " + richtung(wert, art)
    }

    /// „heller“ oder „dunkler“, „wärmer“ oder „kühler“, bei Kontrast und Sättigung „mehr“ oder „weniger“.
    static func richtung(_ wert: Double, _ art: BefundArt) -> String { T("regler.\(richtungsWort(wert > 0, art))") }

    private static func richtungsWort(_ mehr: Bool, _ art: BefundArt) -> String {
        if art.istFarbe { return mehr ? "waermer" : "kuehler" }
        return art.inProzent ? (mehr ? "mehr" : "weniger") : (mehr ? "heller" : "dunkler")
    }

    /// Was an den beiden Enden des Schiebers steht. Wo er beim Original beginnt (Schatten), steht das da.
    static func enden(_ mass: ReglerMass, _ art: BefundArt) -> (links: String, rechts: String) {
        func ende(_ stelle: Double) -> String {
            let wert = mass.wert(an: stelle)
            return wert == 0 ? T("streifen.original") : richtung(wert, art)
        }
        return (links: ende(0), rechts: ende(1))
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
        case .unscharf, .kontrast, .saettigung: return false
        }
    }

    // MARK: Streifen

    /// Beschriftung der fünf Streifen: Original, Vorschlag, dazwischen Wörter statt Zahlen („etwas heller“, „viel heller“).
    /// Nur beim Drehen steht der Winkel da: Er ist auf der Skala abzulesen.
    static func streifen(_ i: Int, art: BefundArt, vorschlag v: Double) -> String {
        if i == (v == 0 ? 2 : 0) { return T("streifen.original") }
        let wert = Korrektur.stufenWerte(art, vorschlag: v)[i]
        if art == .horizont { return v == 0 ? gedreht(wert) : zahl(wert, art) }
        if i == 2 { return T("streifen.mitte") }
        return T("streifen.\(staerke(i, ohneVorschlag: v == 0)).\(richtungsWort(wert > 0, art))")
    }

    /// Ohne Vorschlag liegt das Original in der Mitte, dann steht das Kräftige an beiden Enden.
    private static func staerke(_ i: Int, ohneVorschlag: Bool) -> String {
        if i == 4 || (ohneVorschlag && i == 0) { return "viel" }
        return i == 3 && !ohneVorschlag ? "noch" : "etwas"
    }

    /// Mit Vorzeichen beim Licht und bei der Farbe („+1½“, „−6 %“), beim Drehen nur der Winkel.
    static func zahl(_ wert: Double, _ art: BefundArt) -> String {
        let betrag = abs(wert), zeichen = wert < 0 ? "−" : "+"
        if art == .horizont { return T("wert.grad", betrag.oneDecimal) }
        if art.inProzent { return zeichen + betrag.whole + "\u{00A0}%" }
        return zeichen + betrag.stufe
    }

    /// „2,0° links“: von Hand gedreht, da muss die Richtung dabeistehen. Plus dreht gegen den Uhrzeigersinn, also nach links.
    static func gedreht(_ grad: Double) -> String {
        let winkel = zahl(grad, .horizont)
        return abs(grad) < 0.05 ? winkel : winkel + " " + T(grad > 0 ? "streifen.links" : "streifen.rechts")
    }

    /// Dasselbe zum Vorlesen; beim Winkel steht beim Vorschlag dieses Wort davor.
    static func gewaehlt(_ i: Int, art: BefundArt, vorschlag v: Double) -> String {
        let text = streifen(i, art: art, vorschlag: v)
        return art == .horizont && i == 2 && v != 0 ? T("streifen.mitte") + ", " + text : text
    }

    /// Vorgelesen, wenn nichts zu richten ist: nennt nur, was wirklich gemessen wurde, und sagt offen, was nicht.
    static func unauffaellig(_ m: Messung) -> String {
        let offen = BefundRegeln.nichtBeurteilt(m)
        let gut = T("befund.keiner.text", namen(BefundRegeln.Pruefpunkt.allCases.filter { !offen.contains($0) }))
        return [gut, offenSatz(m)].compactMap { $0 }.joined(separator: " ")
    }

    /// „Auf diesem Foto nicht zu beurteilen: Horizont.“ nil = alles ließ sich beurteilen.
    static func offenSatz(_ m: Messung) -> String? {
        let offen = BefundRegeln.nichtBeurteilt(m)
        return offen.isEmpty ? nil : T("befund.keiner.offen", namen(offen))
    }

    private static func namen(_ liste: [BefundRegeln.Pruefpunkt]) -> String {
        liste.map { T("messung.\($0.rawValue)") }.joined(separator: ", ")
    }

    // MARK: Tage

    /// „4,3° · 27. Dezember 2026, 9:13“: unter dem Titel eines Archiv-Eintrags.
    static func archivZeile(_ k: Korrektur?, _ datum: Date) -> String {
        [k.flatMap(mass), datum.local(date: .long, time: .shortened)].compactMap { $0 }.joined(separator: "\u{00A0}· ")
    }

    /// „Heute, 14:05“: im Archiv, wo mehrere Fotos am selben Tag liegen.
    static func tagUndUhrzeit(_ datum: Date, heute: Date = .now) -> String {
        tag(datum, heute: heute) + ", " + datum.local(date: .omitted, time: .shortened)
    }

    /// „Heute“, „Gestern“, „Montag“, sonst „11. Dezember“ (mit Jahr, wenn es nicht das laufende ist).
    static func tag(_ datum: Date, heute: Date = .now) -> String {
        let kalender = TextLanguage.calendar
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
