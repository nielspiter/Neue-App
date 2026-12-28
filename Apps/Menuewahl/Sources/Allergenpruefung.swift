import Foundation

/// Eigene Prüfung am Gerät: sucht in Gerichtsname, Beschreibung und Kürzeln der Karte nach dem, was zu einer Einschränkung nicht passt.
/// Sie ergänzt den KI-Dienst und hebt seine Warnung nie auf. Sie kennt nicht jedes Gericht: Kein Treffer heißt „unklar, bitte fragen“,
/// nie „verträglich“.
enum Allergenpruefung {
    /// Text, zum Suchen vorbereitet.
    struct Suchtext {
        /// Wörter klein und ohne Akzente, mit Leerzeichen getrennt, eines davor und danach.
        fileprivate var text: String
        fileprivate var glutenfrei = false
        fileprivate var laktosefrei = false
        fileprivate var vegetarisch = false
        fileprivate var vegan = false
    }

    // MARK: Text vorbereiten

    static func woerter(_ text: String) -> [String] {
        var klar = text.lowercased()
        for (von, nach) in [("ß", "ss"), ("œ", "oe"), ("æ", "ae"), ("ł", "l"), ("ø", "o"), ("ı", "i")] {
            klar = klar.replacingOccurrences(of: von, with: nach)
        }
        return klar.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US"))
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
    }

    private static let ohne: Set<String> = ["ohne", "without", "senza", "sans", "sin", "sem", "zonder", "bez"]
    /// „Auf Wunsch ohne Nüsse“ heißt: Es sind welche drin. Dann zählt keine Angabe wie „ohne“ oder „vegan“.
    private static let wahlweise: Set<String> = [
        "wunsch", "moglich", "wahlweise", "auch", "oder", "option", "optional", "available", "request", "can", "or", "also", "possible", "demande", "ou", "aussi",
        "disponible", "opcion", "opcional", "o", "tambien", "richiesta", "anche", "possibile", "oppure", "pedido", "tambem", "opcao", "verzoek", "ook", "mogelijk", "of",
        "mozliwosc", "zyczenie", "lub", "takze", "opcja"
    ]

    /// - Parameter name: Gerichtsname; nur dort zählt „vegan“ oder „vegetarisch“ als Angabe zum ganzen Gericht.
    static func suchtext(name: [String], beschreibung: [String] = []) -> [Suchtext] {
        let namen = name.filter { !$0.isEmpty }
        let vegan = namen.contains { angabe($0, veganWoerter) }
        let vegetarisch = vegan || namen.contains { angabe($0, vegetarischWoerter) }
        return (namen + beschreibung.filter { !$0.isEmpty }).map { text in
            var liste = woerter(text)
            var ergebnis = Suchtext(text: "", vegetarisch: vegetarisch, vegan: vegan)
            if Set(liste).isDisjoint(with: wahlweise) {
                let zeile = " " + liste.joined(separator: " ") + " "
                func nennt(_ angaben: [String]) -> Bool { angaben.contains { zeile.contains(" " + $0) } }
                ergebnis.glutenfrei = nennt(["glutenfrei", "gluten free", "glutenfree", "sans gluten", "senza glutine", "sin gluten", "sem gluten", "glutenvrij", "zonder gluten", "bezglutenow", "bez glutenu", "ohne gluten", "without gluten"])
                ergebnis.laktosefrei = nennt(["laktosefrei", "lactosefrei", "lactose free", "sans lactose", "senza lattosio", "sin lactosa", "sem lactose", "lactosevrij", "bez laktozy", "ohne laktose", "zonder lactose"])
                liste = ohneVerneintes(liste)
            } else {
                // „Glutenfrei auf Wunsch“ sagt nichts über das Gericht; das Wort selbst ist aber auch keine Zutat.
                liste.removeAll { istFreiWort($0) }
            }
            ergebnis.text = " " + liste.joined(separator: " ") + " "
            return ergebnis
        }
    }

    /// Wörter ohne jede Deutung von „ohne“ oder „frei“, für die Notiz an der Kamera.
    static func roh(_ worte: [String]) -> Suchtext { Suchtext(text: " " + worte.joined(separator: " ") + " ") }

    private static func angabe(_ name: String, _ anfaenge: [String]) -> Bool {
        let liste = woerter(name)
        return Set(liste).isDisjoint(with: wahlweise) && liste.contains { wort in anfaenge.contains { wort.hasPrefix($0) } }
    }

    private static func istFreiWort(_ wort: String) -> Bool {
        ["frei", "freie", "freier", "freies", "freien", "freiem", "vrij", "vrije"].contains { wort.count > $0.count && wort.hasSuffix($0) } || wort.hasPrefix("bezglut")
    }

    /// Nimmt „ohne Nüsse“, „nussfrei“ und „nut free“ heraus, damit sie keinen Treffer auslösen. Immer nur das eine Wort dahinter oder davor.
    private static func ohneVerneintes(_ liste: [String]) -> [String] {
        var rest: [String] = []
        var index = 0
        while index < liste.count {
            let wort = liste[index]
            if ohne.contains(wort) { index += 2; continue }
            // „Free range“ heißt Freiland und verneint nichts.
            if wort == "free", index + 1 < liste.count, liste[index + 1].hasPrefix("rang") { index += 2; continue }
            if wort == "free" { if !rest.isEmpty { rest.removeLast() }; index += 1; continue }
            if !istFreiWort(wort) { rest.append(wort) }
            index += 1
        }
        return rest
    }

    // MARK: Suchen

    private struct Muster {
        let offen: [[UInt8]]
        let gerichte: [[UInt8]]
        let nicht: [String]
    }

    private static let muster: [String: Muster] = Allergenwoerter.alle.mapValues { liste in
        Muster(offen: teile(liste.offen).map(form), gerichte: teile(liste.gerichte).map(form),
               nicht: teile(liste.nicht).map { $0.contains(" ") ? " " + $0 : $0 })
    }

    private static func teile(_ text: String) -> [String] {
        text.split(whereSeparator: { $0 == "," || $0 == "\n" }).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    /// `=x` wird „ x “, `^x` wird „ x“, eine Wortfolge beginnt am Wortanfang, alles andere darf mitten im Wort stehen.
    private static func form(_ eintrag: String) -> [UInt8] {
        if eintrag.hasPrefix("=") { return Array((" " + eintrag.dropFirst() + " ").utf8) }
        if eintrag.hasPrefix("^") { return Array((" " + eintrag.dropFirst()).utf8) }
        return Array((eintrag.contains(" ") ? " " + eintrag : eintrag).utf8)
    }

    private static func enthaelt(_ text: [UInt8], _ muster: [UInt8]) -> Bool {
        guard let erstes = muster.first, text.count >= muster.count else { return false }
        var start = 0
        let ende = text.count - muster.count
        while start <= ende {
            if text[start] == erstes {
                var laenge = 1
                while laenge < muster.count, text[start + laenge] == muster[laenge] { laenge += 1 }
                if laenge == muster.count { return true }
            }
            start += 1
        }
        return false
    }

    /// Steckt diese Kennung (z. B. „tree_nuts“) in einem der Texte?
    /// - Parameter ernaehrung: „vegan“ oder „vegetarisch“ im Namen beruhigt nur, wer sich so ernährt oder kein Schwein isst, nie bei einer Allergie.
    /// - Parameter nurOffen: nur die Zutat selbst zählt, nicht Gerichte, in denen sie üblicherweise steckt (Legende, „Mag ich nicht“).
    static func trifft(_ kennung: String, in texte: [Suchtext], nurOffen: Bool = false, ernaehrung: Bool = false) -> Bool {
        guard let muster = muster[kennung] else { return false }
        return texte.contains { eintrag in
            if kennung == "gluten", eintrag.glutenfrei { return false }
            if ernaehrung, eintrag.vegan, ["dairy", "egg", "honey"].contains(kennung) { return false }
            if ernaehrung, eintrag.vegetarisch, ["meat", "pork", "poultry", "fish", "seafood", "animal_derived"].contains(kennung) { return false }
            var text = eintrag.text
            for wort in muster.nicht where text.contains(wort) { text = text.replacingOccurrences(of: wort, with: " # ") }
            let bytes = Array(text.utf8)
            return muster.offen.contains { enthaelt(bytes, $0) } || (!nurOffen && muster.gerichte.contains { enthaelt(bytes, $0) })
        }
    }

    /// Steht eines der Suchwörter (Schreibweise wie in `Allergenwoerter`) in den Texten?
    static func steht(_ suche: String, nicht: String = "", in texte: [Suchtext]) -> Bool {
        let gesucht = teile(suche).map(form), ausnahmen = teile(nicht)
        return texte.contains { eintrag in
            var text = eintrag.text
            for wort in ausnahmen { text = text.replacingOccurrences(of: wort, with: "#") }
            let bytes = Array(text.utf8)
            return gesucht.contains { enthaelt(bytes, $0) }
        }
    }

    /// Nennt die Karte das Gericht selbst „vegan“ oder „vegetarisch“? Nur im Namen oder über ein erklärtes Kürzel, nie „auf Wunsch“ und nie „nicht vegan“.
    static func ernaehrung(name: String, kuerzel: [String], legende: [Kuerzel]) -> Restriction? {
        let texte = [name] + einzeln(kuerzel, legende: legende).compactMap { bedeutung($0, legende: legende) }
        let gueltig = texte.filter { Set(woerter($0)).isDisjoint(with: ["nicht", "kein", "keine", "not", "non", "no", "pas", "niet", "geen", "nie", "nao", "fast", "almost"]) }
        if gueltig.contains(where: { angabe($0, veganWoerter) }) { return .vegan }
        return gueltig.contains(where: { angabe($0, vegetarischWoerter) }) ? .vegetarian : nil
    }

    private static let veganWoerter = ["vegan", "wegansk", "vegetalien"]
    private static let vegetarischWoerter = ["vegetaris", "vegetaria", "vegetarien", "wegetaria", "veggie", "fleischlos", "meatless"]

    /// Erste Einschränkung, der die Texte oder die erklärten Kürzel widersprechen; `nil` = nichts gefunden (nicht: verträglich).
    static func widerspruch(_ einschraenkungen: [Restriction], name: [String], beschreibung: [String] = [], kuerzel: Set<String> = []) -> Restriction? {
        guard !einschraenkungen.isEmpty else { return nil }
        let texte = suchtext(name: name, beschreibung: beschreibung)
        return einschraenkungen.first { einschraenkung in
            einschraenkung.forbiddenContents.contains { kennung in
                if kuerzel.contains(kennung) { return true }
                // Laktosefreier Käse passt bei Laktose, nicht bei vegan.
                let geprueft = einschraenkung == .lactose ? texte.filter { !$0.laktosefrei } : texte
                return trifft(kennung, in: geprueft, ernaehrung: !einschraenkung.isAllergy)
            }
        }
    }

    // MARK: Kürzel der Karte

    /// Kürzel eines Gerichts in einzelne Zeichen zerlegt: „A, C, G“ und „A C G“, dazu „ACG“, wenn die Legende jedes davon einzeln erklärt.
    static func einzeln(_ kuerzel: [String], legende: [Kuerzel]) -> [String] {
        let bekannt = Set(legende.map { $0.code.lowercased() })
        return kuerzel.flatMap { $0.components(separatedBy: CharacterSet.alphanumerics.inverted) }.filter { !$0.isEmpty }.flatMap { teil -> [String] in
            guard teil.count > 1, !bekannt.contains(teil.lowercased()) else { return [teil] }
            let zeichen = teil.map(String.init)
            return zeichen.allSatisfy { bekannt.contains($0.lowercased()) } ? zeichen : [teil]
        }
    }

    /// Bedeutung eines Kürzels laut Legende auf dem Foto; `nil` = nicht erklärt. Nie eine Annahme: „H“ heißt je nach Land etwas anderes.
    static func bedeutung(_ kuerzel: String, legende: [Kuerzel]) -> String? {
        if let genau = legende.first(where: { $0.code == kuerzel }) { return genau.meaning }
        let aehnlich = legende.filter { $0.code.lowercased() == kuerzel.lowercased() }
        if aehnlich.count == 1 { return aehnlich[0].meaning }
        // „A1“ ist eine Unterart von „A“, wenn nur „A“ erklärt ist.
        let stamm = String(kuerzel.prefix { $0.isLetter })
        guard !stamm.isEmpty, stamm.count < kuerzel.count else { return nil }
        return legende.first { $0.code == stamm }?.meaning
    }

    /// Allergene, die die Kürzel laut Legende nennen, als Kennungen.
    static func kennungen(_ kuerzel: [String], legende: [Kuerzel]) -> Set<String> {
        let texte = einzeln(kuerzel, legende: legende).compactMap { bedeutung($0, legende: legende) }.flatMap { suchtext(name: [], beschreibung: [$0]) }
        return Set(Allergenwoerter.alle.keys.filter { trifft($0, in: texte, nurOffen: true) })
    }

    /// Kürzel ohne Erklärung auf dem Foto. „V“ und „Vegan“ sind keine Allergene und zählen nicht mit.
    static func unerklaert(_ kuerzel: [String], legende: [Kuerzel]) -> [String] {
        einzeln(kuerzel, legende: legende).filter { !["v", "vg", "veg", "vegan"].contains($0.lowercased()) && bedeutung($0, legende: legende) == nil }
    }
}

/// Eine Zeile der Legende auf der Karte, z. B. „H“ und „Schalenfrüchte“.
struct Kuerzel: Codable, Equatable, Hashable {
    var code: String
    var meaning: String
}
