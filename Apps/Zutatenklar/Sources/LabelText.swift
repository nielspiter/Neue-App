import Foundation

/// Pflanzliche Lebensmittel, deren Name wie Milch, Ei oder Fleisch klingt („Sojasahne“, „burro di soia“, „vegane Butter“),
/// und Wörter, die einen Fund unsicher machen („Käsearoma“, „saveur jambon“). Reine Textlogik, getestet.
enum PlantWording {
    /// Wort im gefalteten Text, das ein pflanzliches Lebensmittel überdeckt, und eins, das offen bleibt.
    static let plantMark = "§"
    static let openMark = "¿"

    private static func list(_ words: String) -> String {
        words.split(whereSeparator: \.isWhitespace).map { NSRegularExpression.escapedPattern(for: Lexicon.fold(String($0))) }.joined(separator: "|")
    }

    private static func regex(_ pattern: String) -> NSRegularExpression {
        // Die Muster stehen fest im Code; ein Tippfehler fällt im ersten Test sofort auf.
        // swiftlint:disable:next force_try
        try! NSRegularExpression(pattern: pattern)
    }

    private static let start = #"(?<![\p{L}\d])"#
    private static let end = #"(?![\p{L}\d])"#

    /// Milch, Sahne und Butter aus Pflanzen: „Hafersahne“, „oat cream“, „leche de almendras“, „śmietanka sojowa“.
    private static let plant: [NSRegularExpression] = {
        let milk = list("milch melk sahne drink schlagcreme cuisine")
        // „Kokosmilchpulver“, „sojamelkpoeder“: getrocknet bleibt es Pflanzenmilch (M4).
        let dried = "(?:" + list("pulver poeder extrakt extract konzentrat concentraat") + ")?"
        let dePlants = list("soja hafer haver kokos kokosnuss mandel amandel reis rijst cashew dinkel erbsen hanf lupinen pflanzen haselnuss hazelnoot macadamia quinoa")
        // Aus Hafer, Soja, Reis und Kokos heißt „Creme“ Sahneersatz oder Kokoscreme. „Haselnusscreme“ hat oft Milch: unten bei `open`.
        let creams = list("creme cream rahm room")
        let creamGrains = list("soja hafer haver kokos kokosnuss reis rijst dinkel pflanzen")
        let nuts = list("erdnuss erdnüsse mandel amandel cashew haselnuss walnuss pistazien sesam kakao cacao shea kokos pinda noten hazelnoot sonnenblumen soja pflanzen")
        let animalHeads = list("""
        joghurt jogurt yoghurt yogurt quark skyr käse kaas wurst worst fleisch vlees schinken ham hack hackfleisch gehakt schnitzel geschnetzeltes
        mozzarella feta aufschnitt speck spek schmalz butter boter sahne milch
        """)
        let strong = list("soja tofu seitan lupinen pflanzen tempeh")
        let enPlants = list("soy soya oat coconut almond rice cashew hazelnut pea hemp macadamia")
        let enCreams = list("soy soya oat coconut rice")
        let enNuts = list("peanut almond cashew hazelnut cocoa cacao shea coconut nut seed sesame pistachio soy soya")
        let enAnimal = list("yogurt yoghurt cheese meat sausage sausages mince bacon ham egg mozzarella cream milk butter")
        let of = #" (?:de |di |d'|da |do |z )(?:la |l')?"#
        let milkHeads = list("lait leche latte leite boisson bebida bevanda")
        let creamHeads = list("crème crema creme nata natas panna")
        let butterHeads = list("beurre mantequilla manteca manteiga burro")
        let grains = list("""
        soja soia almendra almendras amêndoa amêndoas mandorla mandorle amande amandes coco cocco avena avoine aveia arroz riz riso cajou caju anacardo
        anacardos anacardi noisette noisettes nocciola nocciole avellana avellanas avelã avelãs épeautre farro chanvre quinoa pois
        """)
        let creamPlants = list("soja soia coco cocco avena avoine aveia arroz riz riso")
        let butterPlants = list("""
        soja soia almendra almendras amêndoa amêndoas mandorla mandorle amande amandes coco cocco cajou caju anacardo anacardos anacardi noisette noisettes
        nocciola nocciole maní cacahuete cacahuetes cacahuate cacahouète cacahouètes cacahuète cacahuètes arachide arachides arachidi amendoim cacao cacau karité
        sésame sésamo sesamo pistache pistaches pistacho pistachos pistacchio
        """)
        let meatHeads = list("""
        yaourt yogur yogurt iogurte fromage queso formaggio queijo carne viande saucisse saucisses salchicha salchichas salsiccia salsicce jambon jamón
        prosciutto œuf oeuf huevo
        """)
        let strongRomance = list("soja soia tofu seitan lupin lupino altramuz tremoço")
        let plMilk = list("mleko mleczko masło jogurt ser napój") + "|" + Lexicon.fold("śmietan") + #"\p{L}*"#
        let plStrong = [Lexicon.fold("sojow"), Lexicon.fold("roślinn"), Lexicon.fold("wegańsk")].joined(separator: "|")
        let plMilkOnly = list("mleko mleczko masło napój") + "|" + Lexicon.fold("śmietan") + #"\p{L}*"#
        let plPlants = ["migdałow", "owsian", "kokosow", "ryżow", "orzechow"].map { Lexicon.fold($0) }.joined(separator: "|")
        return [
            start + "(?:\(dePlants))(?:n|en|s)?-?(?:\(milk))-?" + dried + end,
            start + "(?:\(creamGrains))(?:n|en|s)?-?(?:\(creams))-?" + dried + end,
            start + "(?:\(nuts))(?:n)?-?(?:butter|boter|mus)-?" + dried + end,
            start + "(?:\(strong))-?(?:\(animalHeads))" + end,
            start + "(?:\(enPlants))[ -]?(?:milk|creamer|drink|butter)" + end,
            start + "(?:\(enCreams))[ -]cream" + end,
            start + "(?:\(enNuts))[ -]butter" + end,
            start + "(?:soy|soya|tofu|seitan)[ -](?:\(enAnimal))" + end,
            start + "(?:\(milkHeads))\(of)(?:\(grains))" + end,
            start + "(?:\(creamHeads))\(of)(?:\(creamPlants))" + end,
            start + "(?:\(butterHeads))\(of)(?:\(butterPlants))" + end,
            start + "(?:\(meatHeads))\(of)(?:\(strongRomance))" + end,
            start + #"(?:yaourt|dessert) au (?:soja)"# + end,
            start + "(?:\(plMilk)) (?:\(plStrong))\\p{L}*" + end,
            start + "(?:\(plMilkOnly)) (?:\(plPlants))\\p{L}*" + end
        ].map(regex)
    }()

    /// Beides möglich: „Kokosjoghurt“ ist Joghurt mit Kokos oder aus Kokos. Bleibt offen, nie „passt nicht“ und nie Entwarnung.
    private static let open: [NSRegularExpression] = {
        let plants = list("hafer haver kokos mandel amandel reis cashew dinkel erbsen haselnuss hanf")
        let heads = list("joghurt jogurt yoghurt yogurt quark skyr käse kaas")
        let en = list("oat coconut almond rice cashew hazelnut pea hemp")
        let enHeads = list("yogurt yoghurt cheese")
        let of = #" (?:de |di |d')"#
        let romance = list("yaourt yogur yogurt iogurte fromage queso formaggio queijo")
        let nutCreams = list("haselnuss haselnüsse mandel mandeln walnuss cashew pistazien nuss nüsse erbsen macadamia hazelnoot hazelnoten amandel noten")
        let enNuts = list("hazelnut almond walnut cashew pistachio nut pea macadamia")
        let romanceCream = list("crème creme crema cream nata panna")
        let romanceNuts = list("""
        almendra almendras amêndoa amêndoas mandorla mandorle amande amandes cajou caju anacardo anacardos anacardi noisette noisettes nocciola nocciole
        avellana avellanas avelã avelãs pistache pistaches pistacho pistachos pistacchio noix nuez noce noci pois piselli
        """)
        let savoury = list("""
        champiñones champiñón champignon champignons setas funghi cogumelos espárragos asperges asparagi espargos calabaza zucca abóbora potiron verduras verdure
        legumes légumes tomate tomates pomodoro espinacas épinards spinaci puerros poireaux
        """)
        let enSavoury = list("mushroom mushrooms tomato asparagus celery broccoli spinach leek pumpkin vegetable vegetables onion")
        let grains = list("almendra almendras amêndoa mandorla mandorle amande amandes coco cocco avena avoine aveia arroz riz riso cajou caju anacardo anacardos anacardi")
        return [
            start + "(?:\(plants))(?:n|en)?-?(?:\(heads))" + end,
            start + "(?:\(en))[ -](?:\(enHeads))" + end,
            // „Haselnusscreme“, „crème d'amandes“, „crema di nocciole“: Nussmus oder Aufstrich mit Milch (K2).
            start + "(?:\(nutCreams))(?:n|en|s)?-?(?:creme|cream|rahm|room)" + end,
            start + "(?:\(enNuts))[ -]cream" + end,
            start + "(?:\(romanceCream)) (?:de |di |d'|al |alla |alle |aux |à la )(?:la |le |l'|les )?(?:\(romanceNuts))" + end,
            // „crema de champiñones“, „cream of mushroom“: oft mit Sahne (k6).
            start + "(?:\(romanceCream)) (?:de |di |d'|ai |agli |aux |con )(?:la |le |l'|les )?(?:\(savoury))" + end,
            start + "cream of (?:\(enSavoury))" + end,
            start + "(?:\(romance))\(of)(?:\(grains))" + end
        ].map(regex)
    }()

    /// „milchfrei“, „laktosefreie“, „sans lactose“, „dairy-free“: Das Genannte ist gerade nicht drin. „freiland“ bleibt.
    private static let without: [NSRegularExpression] = [
        start + #"\p{L}+-?frei(?:e|er|es|en|em)?"# + end,
        start + #"\p{L}+vrije?"# + end,
        start + #"\p{L}+[ -]free"# + end,
        start + "(?:ohne|sans|senza|sin|sem|bez|zonder|without) (?:l'|d')?" + #"\p{L}+"# + end
    ].map(regex)

    /// Überdeckt, was nur tierisch klingt. `plant` und `open` sagen, ob etwas gefunden wurde.
    static func mask(_ segment: String) -> (text: String, plant: Bool, open: Bool) {
        var text = segment
        func replace(_ patterns: [NSRegularExpression], _ mark: String) -> Bool {
            var hit = false
            for pattern in patterns {
                let range = NSRange(text.startIndex..., in: text)
                let new = pattern.stringByReplacingMatches(in: text, range: range, withTemplate: mark)
                if new != text { hit = true; text = new }
            }
            return hit
        }
        _ = replace(without, Lexicon.neutralMark)
        let plant = replace(self.plant, plantMark)
        let open = replace(self.open, openMark)
        return (text, plant, open)
    }

    // MARK: Einzelne Wörter

    private static let veganStarts = ["vegan", "wegansk", "wegańsk"].map { Lexicon.fold($0) }
    private static let beforeStarts = ["pflanzlich", "plantaardig", "plantbased", "roślinn"].map { Lexicon.fold($0) }
    private static let afterStarts = ["roślinn", "pflanzlich"].map { Lexicon.fold($0) }
    /// Nur die Einzahl: „vegetales“, „vegetais“ und „vegetali“ heißen auch „Gemüse“ („jamón vegetales“ ohne Komma, Nachprüfung k5).
    private static let afterWords: Set<String> = ["vegetal", "vegetale"]
    private static let afterPlurals: Set<String> = ["vegetales", "vegetais", "vegetali", "vegetaux"]
    /// Bei Milchwörtern in der Mehrzahl ist es immer das Eigenschaftswort („natas vegetais“).
    private static let milkPlurals: Set<String> = ["natas", "cremas", "cremes", "leches", "laits", "leites", "quesos", "queijos", "fromages", "formaggi", "yogures", "yogurts", "yaourts",
                                                   "iogurtes", "margarinas", "mantequillas", "manteigas", "beurres", "burri", "panne"]
    private static let negations: Set<String> = ["nicht", "not", "non", "no", "pas", "niet", "nie", "kein", "keine"]

    /// Steht direkt vor oder hinter dem Wort „vegan“ oder „pflanzlich“? „Huile végétale, beurre“ zählt nicht: Das Wort gehört zum Öl.
    static func statesPlant(words: [String], around index: Int) -> Bool {
        func starts(_ i: Int, _ list: [String]) -> Bool {
            guard words.indices.contains(i), list.contains(where: { words[i].hasPrefix($0) }) else { return false }
            return !(words.indices.contains(i - 1) && negations.contains(words[i - 1]))
        }
        if starts(index - 1, veganStarts) || starts(index + 1, veganStarts) || starts(index - 1, beforeStarts) { return true }
        // „Sahne pflanzliches Öl“ (fehlendes Komma): Folgt noch ein Hauptwort, gehört das Eigenschaftswort dazu.
        guard words.indices.contains(index + 1), !negations.contains(words[index]) else { return false }
        let next = words[index + 1]
        let states = starts(index + 1, afterStarts) || afterWords.contains(next) || (afterPlurals.contains(next) && milkPlurals.contains(words[index]))
        return states && index + 2 >= words.count
    }

    private static let openEndings = ["aroma", "aromen", "gewürz", "gewürze", "gewürzmischung", "geschmack", "ersatz", "alternative", "imitat",
                                      "kulturen", "kultur", "würze", "smaak", "kruiden", "vervanger"].map { Lexicon.fold($0) }
    private static let openStarts = ["flavour", "flavor", "seasoning", "substitut", "alternativ", "imitat", "replacer", "saveur", "goût", "arôme",
                                     "arome", "assaisonnement", "ersatz", "sabor", "sustitut", "gusto", "aroma", "sostitut", "smaak", "vervanger",
                                     "zamiennik", "przypraw", "aromat", "vegetari", "wegetaria", "cultur", "kultur", "geschmack",
                                     "gewürz", "ferment"].map { Lexicon.fold($0) }
    private static let links: Set<String> = ["de", "di", "d", "a", "à", "au", "al", "of", "z", "van", "o"]

    /// „Käsearoma“, „cheese flavour“, „saveur jambon“: nur Geschmack oder Ersatz. Ob das Genannte drin ist, steht nicht da.
    static func isOnlyTaste(words: [String], at index: Int) -> Bool {
        guard words.indices.contains(index) else { return false }
        if openEndings.contains(where: { words[index].hasSuffix($0) }) { return true }
        func opens(_ i: Int) -> Bool { words.indices.contains(i) && openStarts.contains { words[i].hasPrefix($0) } }
        if opens(index + 1) || opens(index - 1) { return true }
        // „salchichas vegetales“: vegetarische Würstchen oder Würstchen und Gemüse ohne Komma dazwischen. Offen.
        if words.indices.contains(index + 1), afterPlurals.contains(words[index + 1]), let last = words[index].last,
           "sx".contains(last) || ["salsicce", "polpette", "bistecche", "cotolette", "wurstel"].contains(words[index]) { return true }
        return words.indices.contains(index - 1) && links.contains(words[index - 1]) && opens(index - 2)
    }
}

/// Der gelesene Volltext und die Aufzählung der Zutaten gegeneinander (Nachprüfung N3): Was nur im Volltext steht, darf nicht verschwinden.
enum LabelText {
    private static let headers = ["zutaten", "zutatenliste", "ingredients", "ingrédients", "ingredientes", "ingredienti", "ingrediënten", "składniki"]
    private static let traces = ["kann spuren", "kann ", "können ", "spuren von", "may contain", "may also contain", "traces of", "contains traces",
                                 "peut contenir", "peuvent contenir", "traces", "puede contener", "pueden contener", "trazas", "può contenere",
                                 "possono contenere", "tracce", "pode conter", "podem conter", "vestígios", "kan sporen", "kan ", "sporen van",
                                 "może zawierać", "mogą zawierać", "śladowe",
                                 // „In einem Betrieb hergestellt, der auch Milch verarbeitet“
                                 "in einem betrieb", "in einer anlage", "in a facility", "in a factory", "on equipment", "dans un atelier", "dans une usine", "en una fábrica",
                                 "en una instalación", "en instalaciones", "in uno stabilimento", "in uno stabile", "numa fábrica", "numa instalação", "in een bedrijf", "in een fabriek",
                                 "w zakładzie"]
    /// Ab hier folgen keine Zutaten mehr, sondern die Nährwert-Tabelle („Fett“, „Eiweiß“).
    private static let ends = ["nährwert", "durchschnittliche nähr", "nutrition", "valeurs nutri", "información nutri", "valor nutri", "valores nutri",
                               "valori nutri", "dichiarazione nutri", "informação nutri", "declaração nutri", "voedingswaarde", "wartość odżywcza"]
    /// Lagerung und Haltbarkeit. Danach kommt meist nichts mehr, aber eine bekannte Zutat dahinter zählt weiter (K4).
    private static let storage = ["mindestens haltbar", "best before", "à consommer", "consumir preferentemente", "da consumarsi", "consumir de preferência",
                                  "ten minste houdbaar", "najlepiej spożyć", "lagerung", "kühl und trocken", "store in", "keep in", "conserver", "conservar",
                                  "conservare", "bewaren", "przechowywać"]
    /// Nach diesen Wörtern ist der Spuren-Satz zu Ende, auch ohne Punkt.
    private static let traceEnds = ["enthalten", "bevatten"]

    private static func position(_ words: [String], in text: String) -> String.Index? {
        words.compactMap { text.range(of: $0, options: [.caseInsensitive, .diacriticInsensitive])?.lowerBound }.min()
    }

    /// Nur der Teil des Textes, der die Zutaten nennt: ohne Überschrift davor, Spuren-Satz, Nährwerte und Lagerhinweis.
    static func listPart(_ raw: String) -> String { sections(raw).map(\.list).joined(separator: ", ") }

    /// Ein Teil des Etiketts: die Zutaten, dahinter Lagerung und Spuren ohne erkennbares Ende.
    private struct Section {
        var list: String
        /// Was nach dem Lagerhinweis steht: Hier zählt nur noch, was die Tabelle kennt.
        var after = ""
        /// Spuren-Satz ohne Punkt: Wer weiß, ob danach wieder Zutaten kommen.
        var openTraces = ""
    }

    private static func sections(_ raw: String) -> [Section] {
        // „Country of origin: Turkey“ ist das Land, nicht der Truthahn.
        let raw = raw.replacingOccurrences(of: #"(?i)(origin\s*:?\s*|product of |produced in |made in |grown in )turkey\b"#, with: "$1Türkei", options: .regularExpression)
        // Zeilenumbrüche mitten im Wort und im Satz aufheben.
        var text = raw.replacingOccurrences(of: #"(\p{L})-\s*\n\s*(?!(?:und|oder|and|et|y|e|en|i)\s)(\p{Ll})"#, with: "$1$2", options: .regularExpression)
            .replacingOccurrences(of: #"\s*\n\s*"#, with: " ", options: .regularExpression)
        let marker = "(?i)(?<![\\p{L}])(?:" + headers.joined(separator: "|") + ")\\s*:"
        var parts: [String] = []
        if let first = text.range(of: marker, options: .regularExpression) {
            // Mehrsprachige Etiketten: jede Liste für sich, ohne das, was vor der ersten steht.
            text = String(text[first.upperBound...])
            while let next = text.range(of: marker, options: .regularExpression) {
                parts.append(String(text[..<next.lowerBound]))
                text = String(text[next.upperBound...])
            }
        }
        parts.append(text)
        return parts.map(section)
    }

    private static func section(_ part: String) -> Section {
        var rest = part
        if let end = position(ends, in: rest) { rest = String(rest[..<end]) }
        var section = Section(list: "")
        var kept = ""
        while let begin = traceStart(in: rest) {
            kept += rest[..<begin]
            let tail = rest[begin...]
            let stops = [tail.range(of: #"[.!](?=\s|$)"#, options: .regularExpression)?.upperBound]
                + traceEnds.map { tail.range(of: $0, options: .caseInsensitive)?.upperBound }
                + [isInBrackets(kept) ? closing(of: tail) : nil]
            if let stop = stops.compactMap({ $0 }).min() {
                rest = String(tail[stop...])
            } else {
                section.openTraces += String(tail)
                rest = ""
            }
        }
        kept += rest
        if let begin = position(storage, in: kept) {
            section.after = String(kept[begin...])
            kept = String(kept[..<begin])
        }
        section.list = kept
        return section
    }

    /// Steht am Ende des Textes noch eine Klammer offen („Zucker (contains traces of milk), Gelatine“)?
    private static func isInBrackets(_ text: String) -> Bool {
        text.reduce(0) { depth, sign in "([".contains(sign) ? depth + 1 : ")]".contains(sign) ? max(0, depth - 1) : depth } > 0
    }

    /// Das Ende der Klammer, in der der Text beginnt.
    private static func closing(of text: Substring) -> String.Index? {
        var depth = 0
        for index in text.indices {
            if "([".contains(text[index]) { depth += 1 }
            if ")]".contains(text[index]) {
                if depth == 0 { return index }
                depth -= 1
            }
        }
        return nil
    }

    /// Anfang des Spuren-Satzes, nur am Wortanfang („Kann Milch enthalten“, nicht „bekannt“).
    private static func traceStart(in text: String) -> String.Index? {
        traces.compactMap { phrase -> String.Index? in
            let pattern = "(?<![\\p{L}])" + NSRegularExpression.escapedPattern(for: phrase)
            return text.range(of: pattern, options: [.regularExpression, .caseInsensitive])?.lowerBound
        }.min()
    }

    /// Einzelne Zutaten des Textes.
    static func items(_ raw: String) -> [String] { split(listPart(raw)) }

    private static func split(_ text: String) -> [String] {
        text.components(separatedBy: CharacterSet(charactersIn: ",;:()[]•·*"))
            .flatMap { $0.components(separatedBy: ". ") }
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: "."))) }
            .filter { !$0.isEmpty }
    }

    /// „Agente de recubrimiento:“ kündigt eine Zutat an und ist selbst keine, ebenso „pflanzliche Öle (Palm, Raps)“ vor der Klammer.
    private static func isHeading(_ text: String, in raw: String, lexicon: Lexicon) -> Bool {
        if raw.contains(text + ":") || raw.contains(text + " :") { return true }
        return lexicon.isGeneric(text) && (raw.contains(text + " (") || raw.contains(text + "(") || raw.contains(text + " ["))
    }

    /// Zutaten, die im Volltext stehen, in der Aufzählung aber fehlen, so wie sie gedruckt sind. Schlichtes wie „Zucker“ und Hinweise wie
    /// „aus biologischem Anbau“ zählen nicht, Unbekanntes schon: Auch das könnte ein Tier sein.
    static func missing(_ reading: LabelReading, lexicon: Lexicon = .shared) -> [ReadIngredient] {
        guard !reading.rawText.isEmpty else { return [] }
        var key = [reading.rawText, reading.product.labelLanguage]
        for item in reading.ingredients { key.append("\(item.printed)|\(item.name)|\(item.eNumber)|\(item.alcohol)") }
        key.append("¦")
        key.append(contentsOf: reading.mayContain)
        key.append("¦")
        key.append(contentsOf: reading.settledTexts)
        return lexicon.cachedGaps(key.joined(separator: "\n")) { find(reading, lexicon: lexicon) }
    }

    /// Die Wörter eines gefalteten Textes. An einer Ziffer mitten im Wort wird nicht getrennt („Spe0k“, „jam6n“ sind verlesene Wörter);
    /// Mengen und Nummern („100g“, „b12“) sind keine (Nachprüfung k2).
    static func ownWords(_ fold: String) -> [String] {
        fold.split(whereSeparator: { !$0.isLetter && !$0.isNumber }).flatMap { token -> [String] in
            let digits = token.filter(\.isNumber).count
            guard digits > 0 else { return [String(token)] }
            let letters = token.count - digits
            if digits <= 2, letters >= 3, token.first?.isLetter == true || (digits == 1 && !units.contains(String(token.dropFirst()))) { return [String(token)] }
            return token.split(whereSeparator: \.isNumber).map(String.init)
        }
    }
    private static let units: Set<String> = ["kcal", "gramm", "gram", "grams", "liter", "litre", "prozent"]

    private static func find(_ reading: LabelReading, lexicon: Lexicon) -> [ReadIngredient] {
        let listed = reading.ingredients.map { Lexicon.fold($0.printed) } + reading.ingredients.map { Lexicon.fold($0.name) }
        var covered = Set<String>()
        let language = Homonyms.language(of: reading)
        for item in reading.ingredients {
            let looked = Homonyms.localized(item, language: language)
            covered.formUnion(lexicon.matches(looked).map(\.id))
            covered.formUnion(lexicon.entries(inText: looked.name).map(\.id))
        }
        // Käse ist Milch, und die Frage nach dem Lab steckt schon im Käse.
        if covered.contains("cheese") || covered.contains("microrennet") { covered.formUnion(["dairy", "rennet"]) }
        if reading.ingredients.contains(where: { $0.alcohol || lexicon.mentionsCarrierAlcohol($0) }) { covered.insert("e1510") }
        // Zurückgenommenes und Berichtigtes: die ganze Zeile und, was darin zwischen Kommas und Klammern steht.
        var seen = Set(reading.settledTexts.flatMap { [$0] + split($0) }.map(Lexicon.fold))
        let words = Set(listed.flatMap(Self.ownWords))
        let numbers = Set(reading.ingredients.flatMap { [Lexicon.normalizedENumber($0.eNumber)] + lexicon.unknownNumbers(in: $0.printed) })
        /// Steht das Wort in der Aufzählung? Ein verlesenes mit Ziffer („M1lch“) zählt auch neben dem richtigen („Milch“).
        func isListed(_ word: String) -> Bool {
            words.contains(word) || (word.contains(where: \.isNumber) && words.contains { OverrideCarry.distance(Array(word), Array($0)) <= 1 })
        }

        /// `known`: nur melden, was die Tabelle kennt.
        func gap(_ text: String, known: Bool = false, except: Set<String> = []) -> ReadIngredient? {
            let fold = Lexicon.fold(text)
            guard !fold.isEmpty, seen.insert(fold).inserted, !listed.contains(where: { " \($0) ".contains(" \(fold) ") }) else { return nil }
            let localized = Homonyms.localized(text, language: language)
            let entries = lexicon.entries(inText: LabelNotes.neutral(localized))
            if !known, lexicon.unknownNumbers(in: text).contains(where: { !numbers.contains($0) }) {
                // „E630“ steht nur im Volltext, und die Tabelle kennt die Nummer nicht: auch das ist eine Lücke.
            } else if entries.isEmpty {
                // „Hack“, „Korn“, „vet“: Was als einzelne Zutat offen wäre, zählt auch, wenn die Wörter an sich bekannt sind (Rest r2).
                let open = lexicon.isOpenAlone(text)
                let own = Self.ownWords(fold).filter { $0.count > (open ? 2 : 3) }
                guard !known, !own.isEmpty, !isHeading(text, in: reading.rawText, lexicon: lexicon), !lexicon.isPlain(localized), !lexicon.isLabel(text) || open,
                      !own.contains(where: isListed), !LabelNotes.isNote(text, lexicon: lexicon) else { return nil }
            } else if entries.allSatisfy({ covered.contains($0.id) || except.contains($0.id) }) {
                return nil
            }
            return ReadIngredient.typed(text)
        }

        let sections = sections(reading.rawText)
        var found = sections.flatMap { split($0.list) }.compactMap { gap($0) }
        found += sections.flatMap { split($0.after) }.compactMap { gap($0, known: true) }
        // Endet der Spuren-Satz nirgends, zeigt der Vergleich mit den gelesenen Spuren, was noch dazugehört.
        if !reading.mayContain.isEmpty {
            let traces = Set(reading.mayContain.flatMap { lexicon.entries(inText: $0).map(\.id) })
            found += sections.flatMap { split($0.openTraces) }.compactMap { gap($0, known: true, except: traces) }
        }
        return found
    }
}
