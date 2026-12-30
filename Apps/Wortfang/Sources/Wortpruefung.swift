import Foundation

/// Sicheres Wissen über Artikel, um Vorschläge der KI zu prüfen (Nachprüfung 27.12.2026, K2). Es steht nur drin, was ohne Ausnahme
/// gilt oder dessen Ausnahmen mit aufgeführt sind. Widerspricht ein Vorschlag, fragt die App nach; sie ändert nie selbst.
enum Wortwissen {
    /// Weibliche spanische Wörter mit „el“, weil sie mit betontem a beginnen: el agua, las aguas. Ohne Akzente geschrieben.
    static let elWeiblich: Set<String> = [
        "agua", "aguila", "ala", "alba", "alga", "alma", "ama", "ancla", "ansia", "area", "arma", "arpa", "asa", "aula", "ave",
        "haba", "habla", "hacha", "hada", "hambre"
    ]

    /// Wörter, deren Endung täuscht oder die oft verwechselt werden. Ohne Akzente geschrieben; Niederländisch: „c“ = de, „n“ = het.
    private static let woerter: [String: [String: Set<String>]] = [
        "es": ["m": ["clima", "dia", "diploma", "esquema", "idioma", "mapa", "planeta", "poema", "problema", "programa", "sistema", "sofa", "tema"],
               "f": ["foto", "mano", "moto"]],
        // Männlich in der Einzahl, weiblich in der Mehrzahl: l'uovo, le uova.
        "it": ["m": ["braccio", "dito", "ginocchio", "labbro", "lenzuolo", "orecchio", "uovo", "cinema", "clima", "diploma", "panorama", "pianeta", "pigiama", "poema", "problema", "programma", "schema", "sistema", "tema"],
               "f": ["auto", "foto", "mano", "moto", "radio"]],
        "pt": ["m": ["cacao", "calcao", "cinema", "clima", "coracao", "dia", "diploma", "idioma", "mapa", "planeta", "poema", "problema", "programa", "sistema", "sofa", "tema"],
               "f": ["foto", "mao", "moto"]],
        "fr": ["m": ["musee", "probleme", "programme", "systeme", "theme"], "f": ["eau", "main"]],
        "nl": ["n": ["bed", "boek", "bord", "brood", "ei", "fruit", "glas", "hotel", "huis", "kind", "mes", "papier", "park", "raam", "station",
                     "toilet", "vlees", "water", "ziekenhuis"],
               "c": ["appel", "auto", "bloem", "boom", "bus", "deur", "fiets", "fles", "hond", "jas", "kamer", "kat", "lamp", "lepel", "sleutel",
                     "stad", "stoel", "straat", "tafel", "tas", "trein", "vork", "winkel"]]
    ]

    static func ohneAkzente(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespaces).folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }

    /// Geschlecht, das für dieses Wort feststeht: „m“, „f“, „n“ (Niederländisch „c“ oder „n“); sonst `nil`.
    static func geschlecht(_ lemma: String, sprache: String) -> String? {
        let wort = ohneAkzente(lemma)
        if sprache == "es" && elWeiblich.contains(wort) { return "f" }
        for (geschlecht, liste) in woerter[sprache] ?? [:] where liste.contains(wort) { return geschlecht }
        let klein = lemma.trimmingCharacters(in: .whitespaces).lowercased()
        func endet(_ enden: String...) -> Bool { enden.contains { klein.hasSuffix($0) && klein.count > $0.count + 1 } }
        switch sprache {
        case "de":
            // „-chen“ ohne Verkleinerung.
            if ["kuchen", "knochen", "rachen", "drachen", "rochen", "rechen", "groschen"].contains(where: { klein.hasSuffix($0) }) { return nil }
            // „-schen“ ist fast immer eine Mehrzahl (Kirschen, Taschen); Verkleinerungen tragen einen Umlaut (Häuschen, Röschen).
            if klein.hasSuffix("schen") && !klein.contains(where: { "äöü".contains($0) }) { return nil }
            if endet("chen", "lein") { return "n" }
            if klein.hasSuffix("sprung") || klein.hasSuffix("schwung") { return "m" }
            if endet("ung", "heit", "keit", "schaft", "tion", "tät") { return "f" }
        case "es":
            if endet("ción", "sión", "dad", "tad") { return "f" }
        case "it":
            if endet("zione", "sione", "tà") { return "f" }
        case "pt":
            if endet("ção", "dade") { return "f" }
        case "fr":
            if endet("tion", "sion") && klein != "bastion" { return "f" }
        case "nl":
            // Verkleinerungen: het kopje, het broodje. Nicht „de kastanje“, „de franje“.
            if endet("je") && !klein.hasSuffix("nje") { return "n" }
        default: break
        }
        return nil
    }

    /// Deutsche Wörter, die man auch ohne Artikel großschreibt: Ausrufe, Wochentage, Monate, Sprachen.
    static let ausrufe: Set<String> = [
        "achtung", "bitte", "danke", "entschuldigung", "gesundheit", "hallo", "ja", "mahlzeit", "nein", "prost", "stopp", "tschüss", "vorsicht", "willkommen",
        "montag", "dienstag", "mittwoch", "donnerstag", "freitag", "samstag", "sonnabend", "sonntag",
        "januar", "februar", "märz", "april", "mai", "juni", "juli", "august", "september", "oktober", "november", "dezember",
        "deutsch", "englisch", "französisch", "spanisch", "italienisch", "portugiesisch", "niederländisch", "polnisch"
    ]

    /// Wörter mit zwei Artikeln und zwei Bedeutungen: a caixa (Schachtel), o caixa (Kassierer). Ohne Akzente geschrieben.
    static let zweiArtikel: [String: Set<String>] = ["pt": ["caixa"]]

    /// Wörter aus dem Startpaket, bei denen auch ein zweiter Artikel richtig ist: die See (Meer), das Laptop, de jacht (Jagd).
    static let weitereArtikel: [String: [String: Set<String>]] = ["de": ["see": ["die"], "laptop": ["das"]], "nl": ["jacht": ["de"]]]

    /// Artikel der geprüften Wörter aus dem Startpaket: Sprache → Wort → Artikel.
    static let startpaket: [String: [String: Set<String>]] = {
        var liste: [String: [String: Set<String>]] = [:]
        for wort in Startpaket.laden()?.scenes.flatMap(\.words) ?? [] {
            for (sprache, form) in wort.f where form.count >= 2 && !form[0].isEmpty {
                liste[sprache, default: [:]][form[1], default: []].insert(form[0])
            }
        }
        return liste
    }()
}

extension Artikelpruefung {
    /// Artikel, die in der Mehrzahl stehen dürfen.
    private static let mehrzahlArtikel: [String: Set<String>] = [
        "de": ["die"], "en": ["the"], "fr": ["les"], "es": ["los", "las"], "it": ["i", "gli", "le"], "pt": ["os", "as"], "nl": ["de"]
    ]

    /// Passen Artikel, Geschlecht und Mehrzahl zusammen und zu dem, was über das Wort feststeht?
    /// `false` heißt nur: nachfragen. Die App berichtigt nichts von selbst.
    static func stimmig(artikel rohArtikel: String, lemma: String, mehrzahl: String, geschlecht rohGeschlecht: String,
                        uebersetzung: String, sprache: String) -> Bool {
        guard passt(artikel: rohArtikel, lemma: lemma, sprache: sprache) else { return false }
        guard sprache != "pl", erlaubt[sprache] != nil else { return true }
        let artikel = rohArtikel.trimmingCharacters(in: .whitespaces).lowercased().replacingOccurrences(of: "’", with: "'")
        let wort = lemma.trimmingCharacters(in: .whitespaces)
        let zweiArtikel = Wortwissen.zweiArtikel[sprache]?.contains(Wortwissen.ohneAkzente(wort)) == true
        let weiterer = Wortwissen.weitereArtikel[sprache]?[Wortwissen.ohneAkzente(wort)]?.contains(artikel) == true
        if !artikel.isEmpty, !zweiArtikel, !weiterer, let bekannt = Wortwissen.startpaket[sprache]?[wort], !bekannt.contains(artikel) { return false }
        let angabe = ["m", "f", "n"].contains(rohGeschlecht) ? rohGeschlecht : nil
        let mehr = mehrzahl.trimmingCharacters(in: .whitespaces)
        if artikel.isEmpty {
            // „Prost“, „Montag“, „Deutsch“ stehen auch mit Geschlecht oder Übersetzung zu Recht allein.
            if sprache == "de" && Wortwissen.ausrufe.contains(wort.lowercased()) { return true }
            // Ein Hauptwort ohne Artikel: an Mehrzahl, Geschlecht, Großschreibung (Deutsch) oder der Übersetzung zu erkennen.
            let grossGeschrieben = sprache == "de" && !wort.contains(" ") && wort.first?.isUppercase == true
            return !(grossGeschrieben || !mehr.isEmpty || angabe != nil || nenntHauptwort(uebersetzung))
        }
        guard sprache != "en" else { return true }

        // „die Möbel, die Möbel“: Die Grundform ist schon die Mehrzahl. Das Geschlecht der Einzahl passt dann nicht zu „die“.
        if istMehrzahlform(artikel, wort, mehr, sprache) { return true }
        if sprache == "es" && artikel == "la" && Wortwissen.elWeiblich.contains(Wortwissen.ohneAkzente(wort)) { return false }
        if let angabe, !angabePasst(angabe, artikel, wort, sprache) { return false }
        if let sicher = Wortwissen.geschlecht(wort, sprache: sprache), !artikelPasst(artikel, wort, sprache, zu: sicher) { return false }

        // Mehrzahl: der Artikel davor muss einer der Mehrzahl sein und zum Geschlecht passen.
        let teile = mehr.lowercased().replacingOccurrences(of: "’", with: "'").split(separator: " ").map(String.init)
        guard let vorn = teile.first else { return true }
        if vorn.hasPrefix("l'") && ["it", "fr"].contains(sprache) { return false }
        guard teile.count > 1, erlaubt[sprache]?.contains(vorn) == true else { return true }
        if mehrzahlArtikel[sprache]?.contains(vorn) != true { return false }
        guard let inMehrzahl = pluralGeschlecht(vorn, sprache: sprache) else { return true }
        // il dito, le dita; l'uovo, le uova; l'orecchio, le orecchie: männlich in der Einzahl, weiblich in der Mehrzahl.
        if sprache == "it" && vorn == "le" && (mehr.hasSuffix("a") || wort.lowercased() == "orecchio") { return angabe != "f" }
        // el arte, las artes: ebenso.
        if sprache == "es" && vorn == "las" && Wortwissen.ohneAkzente(wort) == "arte" { return angabe != "f" }
        if let angabe { return angabe == inMehrzahl }
        return artikelPasst(artikel, wort, sprache, zu: inMehrzahl)
    }

    /// Kann ein Wort mit diesem Artikel dieses Geschlecht haben? „el“ kann vor betontem a auch weiblich sein, „l'“ sagt nichts.
    private static func artikelPasst(_ artikel: String, _ wort: String, _ sprache: String, zu geschlecht: String) -> Bool {
        guard let amArtikel = Spickzettel.geschlecht(artikel: artikel, sprache: sprache).map({ String($0.suffix(1)) }) else { return true }
        if sprache == "nl" { return (amArtikel == "n") == (geschlecht == "n") }
        let elVorA = sprache == "es" && artikel == "el"
            && ["a", "ha"].contains { Wortwissen.ohneAkzente(wort).hasPrefix($0) }
            && !["ción", "sión", "dad", "tad"].contains { wort.lowercased().hasSuffix($0) }
        return amArtikel == geschlecht || (elVorA && geschlecht == "f")
    }

    /// Passt das genannte Geschlecht zum Artikel und zu dem, was über das Wort feststeht?
    private static func angabePasst(_ angabe: String, _ artikel: String, _ wort: String, _ sprache: String) -> Bool {
        guard artikelPasst(artikel, wort, sprache, zu: angabe) else { return false }
        // Sächlich gibt es nur im Deutschen und Niederländischen.
        if angabe == "n" && !["de", "nl"].contains(sprache) { return false }
        guard sprache != "nl", let sicher = Wortwissen.geschlecht(wort, sprache: sprache) else { return true }
        return angabe == sicher
    }

    /// Deutsches Wort, dessen Grundform schon die Mehrzahl ist (Möbel, Schuhe, Kirschen). „die Mädchen“ bleibt eine Rückfrage wert.
    private static func istMehrzahlform(_ artikel: String, _ wort: String, _ mehrzahl: String, _ sprache: String) -> Bool {
        guard sprache == "de", artikel == "die", mehrzahl == "die " + wort else { return false }
        return Wortwissen.geschlecht(wort, sprache: sprache) != "n"
    }

    /// Geschlecht nach dem OK oder der Korrektur des Nutzers: Widerspricht es dem bestätigten Artikel („der Löffel“ mit „n“), gilt das
    /// sicher bekannte oder keines. Sonst lehrte der Spickzettel weiter das Falsche, und ändern ließe es sich nirgends.
    static func bereinigt(_ geschlecht: String?, artikel rohArtikel: String, lemma: String, mehrzahl: String, sprache: String) -> String? {
        guard let geschlecht, ["m", "f", "n"].contains(geschlecht), !["en", "pl"].contains(sprache) else { return geschlecht }
        let artikel = rohArtikel.trimmingCharacters(in: .whitespaces).lowercased().replacingOccurrences(of: "’", with: "'")
        let wort = lemma.trimmingCharacters(in: .whitespaces)
        guard !artikel.isEmpty, !istMehrzahlform(artikel, wort, mehrzahl.trimmingCharacters(in: .whitespaces), sprache),
              !angabePasst(geschlecht, artikel, wort, sprache) else { return geschlecht }
        guard let sicher = Wortwissen.geschlecht(wort, sprache: sprache), ["m", "f", "n"].contains(sicher),
              artikelPasst(artikel, wort, sprache, zu: sicher) else { return nil }
        return sicher
    }

    static func pluralGeschlecht(_ artikel: String, sprache: String) -> String? {
        switch (sprache, artikel) {
        case ("es", "los"), ("pt", "os"), ("it", "i"), ("it", "gli"): return "m"
        case ("es", "las"), ("pt", "as"), ("it", "le"): return "f"
        default: return nil
        }
    }

    /// Beginnt die Übersetzung mit einem Artikel („die Tasse“, „the cup“)? Nur eindeutige Artikel, nur ein einzelnes Wort dahinter.
    private static func nenntHauptwort(_ uebersetzung: String) -> Bool {
        let teile = uebersetzung.split(separator: " ")
        guard teile.count == 2 else { return false }
        switch teile[0].lowercased() {
        case "the", "el", "il", "het": return true
        case "der", "die", "das": return teile[1].first?.isUppercase == true
        default: return false
        }
    }
}

/// Eine Korrektur von Hand ändert alles zusammen (Nachprüfung 27.12.2026, K1): Wer Artikel oder Wort berichtigt, soll nicht das alte
/// Geschlecht, die alte Mehrzahl oder einen Satz mit dem alten Artikel behalten. Was der Nutzer selbst geändert hat, bleibt immer.
/// Was sich nicht sicher ableiten lässt, fällt weg, statt Falsches zu lehren.
enum Korrektur {
    struct Angaben: Equatable {
        var lemma: String
        var artikel: String
        var mehrzahl: String
        var geschlecht: String?
        var satz: String
        var satzUebersetzt: String
    }

    static func abgleich(alt: Angaben, neu: Angaben, sprache: String) -> Angaben {
        let artikelNeu = glatt(alt.artikel) != glatt(neu.artikel)
        let wortNeu = alt.lemma.trimmingCharacters(in: .whitespaces) != neu.lemma.trimmingCharacters(in: .whitespaces)
        guard artikelNeu || wortNeu else { return neu }
        // Nur Akzente oder Groß/Klein berichtigt: Es bleibt dasselbe Wort.
        let anderesWort = Eingabe.normal(alt.lemma) != Eingabe.normal(neu.lemma)
        let vorher = amArtikel(alt.artikel, sprache), nachher = amArtikel(neu.artikel, sprache)
        let elVorA = sprache == "es" && glatt(neu.artikel) == "el" && Wortwissen.elWeiblich.contains(Wortwissen.ohneAkzente(neu.lemma))
        let genusNeu = !elVorA && vorher != nil && nachher != nil && vorher != nachher

        var fertig = neu
        fertig.geschlecht = geschlecht(alt: alt, neu: neu, anderesWort: anderesWort, artikelNeu: artikelNeu, elVorA: elVorA, vorher: vorher)
        if neu.mehrzahl == alt.mehrzahl {
            if anderesWort { fertig.mehrzahl = "" } else if genusNeu { fertig.mehrzahl = mehrzahl(neu.mehrzahl, geschlecht: nachher, sprache: sprache) }
        }
        if neu.satz == alt.satz, !neu.satz.isEmpty {
            let neuesWort = WordCard.join(neu.artikel, neu.lemma)
            if anderesWort || genusNeu {
                if stelle(neuesWort, in: neu.satz) == nil {
                    fertig.satz = ""
                    fertig.satzUebersetzt = ""
                }
            } else {
                fertig.satz = ersetzt(WordCard.join(alt.artikel, alt.lemma), durch: neuesWort, in: neu.satz)
                if wortNeu { fertig.satz = ersetzt(alt.lemma, durch: neu.lemma, in: fertig.satz) }
            }
        }
        return fertig
    }

    private static func geschlecht(alt: Angaben, neu: Angaben, anderesWort: Bool, artikelNeu: Bool, elVorA: Bool, vorher: String?) -> String? {
        if elVorA { return "f" }
        if anderesWort { return nil }
        if !artikelNeu { return neu.geschlecht }
        // „la addition“ zu „l'addition“: Der neue Artikel verschweigt das Geschlecht, der alte hat es gesagt.
        let apostroph = glatt(neu.artikel).hasSuffix("'")
        return apostroph && (vorher == nil || vorher == alt.geschlecht) ? alt.geschlecht : nil
    }

    /// „las problemas“ zu „los problemas“. Im Italienischen ändert sich auch die Endung (le probleme, i problemi): lieber keine Angabe.
    private static func mehrzahl(_ text: String, geschlecht: String?, sprache: String) -> String {
        let teile = text.trimmingCharacters(in: .whitespaces).split(separator: " ", maxSplits: 1).map(String.init)
        guard teile.count == 2, let geschlecht, let bisher = Artikelpruefung.pluralGeschlecht(teile[0].lowercased(), sprache: sprache),
              bisher != geschlecht else { return text }
        switch (sprache, geschlecht) {
        case ("es", "m"): return "los " + teile[1]
        case ("es", "f"): return "las " + teile[1]
        case ("pt", "m"): return "os " + teile[1]
        case ("pt", "f"): return "as " + teile[1]
        default: return ""
        }
    }

    private static func glatt(_ artikel: String) -> String {
        artikel.trimmingCharacters(in: .whitespaces).lowercased().replacingOccurrences(of: "’", with: "'")
    }

    private static func amArtikel(_ artikel: String, _ sprache: String) -> String? {
        Spickzettel.geschlecht(artikel: artikel, sprache: sprache).map { String($0.suffix(1)) }
    }

    /// Stelle eines Ausdrucks im Satz, nur als ganze Wörter.
    private static func stelle(_ ausdruck: String, in satz: String, ab: String.Index? = nil) -> Range<String.Index>? {
        guard !ausdruck.isEmpty else { return nil }
        var anfang = ab ?? satz.startIndex
        while anfang < satz.endIndex, let fund = satz.range(of: ausdruck, options: .caseInsensitive, range: anfang..<satz.endIndex) {
            let davorFrei = fund.lowerBound == satz.startIndex || !satz[satz.index(before: fund.lowerBound)].isLetter
            let danachFrei = fund.upperBound == satz.endIndex || !satz[fund.upperBound].isLetter
            if davorFrei && danachFrei { return fund }
            anfang = satz.index(after: fund.lowerBound)
        }
        return nil
    }

    private static func ersetzt(_ alt: String, durch neu: String, in satz: String) -> String {
        guard alt != neu, let fund = stelle(alt, in: satz) else { return satz }
        // Am Satzanfang bleibt der große Buchstabe.
        let gross = fund.lowerBound == satz.startIndex && satz.first?.isUppercase == true
        return satz.replacingCharacters(in: fund, with: gross ? neu.prefix(1).uppercased() + String(neu.dropFirst()) : neu)
    }
}

extension WordCard {
    var angaben: Korrektur.Angaben {
        Korrektur.Angaben(lemma: lemma, artikel: article, mehrzahl: plural, geschlecht: gender, satz: example, satzUebersetzt: exampleTranslation)
    }

    /// Diese von Hand geänderte Fassung, abgeglichen mit der Fassung davor.
    func berichtigt(aus vorher: WordCard) -> WordCard {
        let neu = Korrektur.abgleich(alt: vorher.angaben, neu: angaben, sprache: language)
        var wort = self
        wort.plural = neu.mehrzahl
        wort.gender = Artikelpruefung.bereinigt(neu.geschlecht, artikel: article, lemma: lemma, mehrzahl: neu.mehrzahl, sprache: language)
        wort.example = neu.satz
        wort.exampleTranslation = neu.satzUebersetzt
        return wort
    }
}

extension CaughtWord {
    var angaben: Korrektur.Angaben {
        Korrektur.Angaben(lemma: lemma, artikel: article, mehrzahl: plural, geschlecht: gender.isEmpty ? nil : gender,
                          satz: example, satzUebersetzt: exampleTranslation)
    }

    /// Diese von Hand geänderte Fassung, abgeglichen mit der Fassung davor.
    func berichtigt(aus vorher: CaughtWord, sprache: String) -> CaughtWord {
        let neu = Korrektur.abgleich(alt: vorher.angaben, neu: angaben, sprache: sprache)
        var wort = self
        wort.plural = neu.mehrzahl
        wort.gender = Artikelpruefung.bereinigt(neu.geschlecht, artikel: article, lemma: lemma, mehrzahl: neu.mehrzahl, sprache: sprache) ?? ""
        wort.example = neu.satz
        wort.exampleTranslation = neu.satzUebersetzt
        return wort
    }

    /// „Stimmt so“: vom Nutzer bestätigt. Ein Geschlecht, das dem bestätigten Artikel widerspricht, bleibt nicht stehen.
    func bestaetigt(sprache: String) -> CaughtWord {
        var wort = alsGeprueft
        wort.gender = Artikelpruefung.bereinigt(gender, artikel: article, lemma: lemma, mehrzahl: plural, sprache: sprache) ?? ""
        return wort
    }

    /// So viele Wörter kommen mit dem Sichern in die Runde; die übrigen warten im Foto auf das OK.
    static func bereit(_ words: [CaughtWord], sprache: String) -> Int {
        words.filter { !$0.brauchtPruefung(sprache: sprache) }.count
    }
}
