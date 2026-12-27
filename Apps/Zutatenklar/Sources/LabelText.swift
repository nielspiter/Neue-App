import Foundation

/// Pflanzliche Lebensmittel, deren Name wie Milch, Ei oder Fleisch klingt („Sojasahne“, „burro di soia“, „vegane Butter“),
/// und Wörter, die einen Fund unsicher machen („Käsearoma“, „saveur jambon“). Reine Textlogik, getestet.
enum PlantWording {
    /// Wort im gefalteten Text, das ein pflanzliches Lebensmittel überdeckt, und eins, das offen bleibt.
    static let plantMark = "§"
    static let openMark = "¿"

    private static func list(_ words: String) -> String {
        words.split(separator: " ").map { NSRegularExpression.escapedPattern(for: Lexicon.fold(String($0))) }.joined(separator: "|")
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
        let milk = list("milch melk sahne rahm room creme cream drink schlagcreme cuisine")
        let dePlants = list("soja hafer haver kokos kokosnuss mandel amandel reis rijst cashew dinkel erbsen hanf lupinen pflanzen haselnuss hazelnoot macadamia quinoa")
        let nuts = list("erdnuss erdnüsse mandel amandel cashew haselnuss walnuss pistazien sesam kakao cacao shea kokos pinda noten hazelnoot sonnenblumen soja pflanzen")
        let animalHeads = list("""
        joghurt jogurt yoghurt yogurt quark skyr käse kaas wurst worst fleisch vlees schinken ham hack hackfleisch gehakt schnitzel geschnetzeltes
        mozzarella feta aufschnitt speck spek schmalz butter boter sahne milch
        """)
        let strong = list("soja tofu seitan lupinen pflanzen tempeh")
        let enPlants = list("soy soya oat coconut almond rice cashew hazelnut pea hemp macadamia")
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
        let creamPlants = list("soja soia coco cocco avena avoine aveia arroz riz riso amande amandes")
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
            start + "(?:\(dePlants))(?:n|en|s)?-?(?:\(milk))" + end,
            start + "(?:\(nuts))(?:n)?-?(?:butter|boter|mus)" + end,
            start + "(?:\(strong))-?(?:\(animalHeads))" + end,
            start + "(?:\(enPlants))[ -](?:milk|cream|creamer|drink|butter)" + end,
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
        let grains = list("almendra almendras amêndoa mandorla mandorle amande amandes coco cocco avena avoine aveia arroz riz riso cajou caju anacardo anacardos anacardi")
        return [
            start + "(?:\(plants))(?:n|en)?-?(?:\(heads))" + end,
            start + "(?:\(en))[ -](?:\(enHeads))" + end,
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
    private static let afterStarts = ["végétal", "vegetal", "vegetais", "végétaux", "roślinn", "pflanzlich"].map { Lexicon.fold($0) }
    private static let negations: Set<String> = ["nicht", "not", "non", "no", "pas", "niet", "nie", "kein", "keine"]

    /// Steht direkt vor oder hinter dem Wort „vegan“ oder „pflanzlich“? „Huile végétale, beurre“ zählt nicht: Das Wort gehört zum Öl.
    static func statesPlant(words: [String], around index: Int) -> Bool {
        func starts(_ i: Int, _ list: [String]) -> Bool {
            guard words.indices.contains(i), list.contains(where: { words[i].hasPrefix($0) }) else { return false }
            return !(words.indices.contains(i - 1) && negations.contains(words[i - 1]))
        }
        if starts(index - 1, veganStarts) || starts(index + 1, veganStarts) || starts(index - 1, beforeStarts) { return true }
        // „Sahne pflanzliches Öl“ (fehlendes Komma): Folgt noch ein Hauptwort, gehört das Eigenschaftswort dazu.
        return starts(index + 1, afterStarts) && index + 2 >= words.count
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
        return words.indices.contains(index - 1) && links.contains(words[index - 1]) && opens(index - 2)
    }
}

/// Der gelesene Volltext und die Aufzählung der Zutaten gegeneinander (Nachprüfung N3): Was nur im Volltext steht, darf nicht verschwinden.
enum LabelText {
    private static let headers = ["zutaten", "zutatenliste", "ingredients", "ingrédients", "ingredientes", "ingredienti", "ingrediënten", "składniki"]
    private static let traces = ["kann spuren", "kann ", "können ", "spuren von", "may contain", "may also contain", "traces of", "contains traces",
                                 "peut contenir", "peuvent contenir", "traces", "puede contener", "pueden contener", "trazas", "può contenere",
                                 "possono contenere", "tracce", "pode conter", "podem conter", "vestígios", "kan sporen", "kan ", "sporen van",
                                 "może zawierać", "mogą zawierać", "śladowe"]
    private static let ends = ["nährwert", "durchschnittliche nähr", "nutrition", "valeurs nutri", "información nutri", "valor nutri", "valores nutri",
                               "valori nutri", "dichiarazione nutri", "informação nutri", "declaração nutri", "voedingswaarde", "wartość odżywcza",
                               "mindestens haltbar", "best before", "à consommer", "consumir preferentemente", "da consumarsi", "consumir de preferência",
                               "ten minste houdbaar", "najlepiej spożyć", "lagerung", "kühl und trocken", "store in", "keep in", "conserver", "conservar",
                               "conservare", "bewaren", "przechowywać"]
    /// Nach diesen Wörtern ist der Spuren-Satz zu Ende, auch ohne Punkt.
    private static let traceEnds = ["enthalten", "bevatten"]

    private static func position(_ words: [String], in text: String) -> String.Index? {
        words.compactMap { text.range(of: $0, options: [.caseInsensitive, .diacriticInsensitive])?.lowerBound }.min()
    }

    /// Nur der Teil des Textes, der die Zutaten nennt: ohne Überschrift davor, Spuren-Satz, Nährwerte und Lagerhinweis.
    static func listPart(_ raw: String) -> String {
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
        return parts.map(withoutNotes).joined(separator: ", ")
    }

    private static func withoutNotes(_ part: String) -> String {
        var rest = part
        if let end = position(ends, in: rest) { rest = String(rest[..<end]) }
        var kept = ""
        while let begin = traceStart(in: rest) {
            kept += rest[..<begin]
            let tail = rest[begin...]
            let stops = [tail.range(of: #"[.!](?=\s|$)"#, options: .regularExpression)?.upperBound]
                + traceEnds.map { tail.range(of: $0, options: .caseInsensitive)?.upperBound }
            rest = stops.compactMap { $0 }.min().map { String(tail[$0...]) } ?? ""
        }
        return kept + rest
    }

    /// Anfang des Spuren-Satzes, nur am Wortanfang („Kann Milch enthalten“, nicht „bekannt“).
    private static func traceStart(in text: String) -> String.Index? {
        traces.compactMap { phrase -> String.Index? in
            let pattern = "(?<![\\p{L}])" + NSRegularExpression.escapedPattern(for: phrase)
            return text.range(of: pattern, options: [.regularExpression, .caseInsensitive])?.lowerBound
        }.min()
    }

    /// Einzelne Zutaten des Textes.
    static func items(_ raw: String) -> [String] {
        listPart(raw).components(separatedBy: CharacterSet(charactersIn: ",;:()[]•·*"))
            .flatMap { $0.components(separatedBy: ". ") }
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: "."))) }
            .filter { !$0.isEmpty }
    }

    /// „Agente de recubrimiento:“ kündigt eine Zutat an und ist selbst keine.
    private static func isHeading(_ text: String, in raw: String) -> Bool {
        raw.contains(text + ":") || raw.contains(text + " :")
    }

    /// Zutaten, die im Volltext stehen, in der Aufzählung aber fehlen, so wie sie gedruckt sind. Schlichtes wie „Zucker“ zählt nicht,
    /// Unbekanntes schon: Auch das könnte ein Tier sein.
    static func missing(_ reading: LabelReading, lexicon: Lexicon = .shared) -> [ReadIngredient] {
        guard !reading.rawText.isEmpty else { return [] }
        let key = [reading.rawText] + reading.ingredients.map { "\($0.printed)|\($0.name)|\($0.eNumber)|\($0.alcohol)" } + ["¦"] + (reading.notIngredients ?? [])
        return lexicon.cachedGaps(key.joined(separator: "\n")) { find(reading, lexicon: lexicon) }
    }

    private static func find(_ reading: LabelReading, lexicon: Lexicon) -> [ReadIngredient] {
        let listed = reading.ingredients.map { Lexicon.fold($0.printed) } + reading.ingredients.map { Lexicon.fold($0.name) }
        var covered = Set(reading.ingredients.flatMap { item in
            (lexicon.matches(item) + lexicon.entries(inText: item.name)).map(\.id)
        })
        // Käse ist Milch, und die Frage nach dem Lab steckt schon im Käse.
        if covered.contains("cheese") || covered.contains("microrennet") { covered.formUnion(["dairy", "rennet"]) }
        if reading.ingredients.contains(where: { $0.alcohol || lexicon.mentionsCarrierAlcohol($0) }) { covered.insert("e1510") }
        var seen = Set(reading.notIngredients ?? [])
        let words = Set(listed.flatMap { $0.split(whereSeparator: { !$0.isLetter }).map(String.init) })
        return items(reading.rawText).compactMap { text in
            let fold = Lexicon.fold(text)
            guard !fold.isEmpty, seen.insert(fold).inserted, !listed.contains(where: { " \($0) ".contains(" \(fold) ") }) else { return nil }
            let entries = lexicon.entries(inText: text)
            if entries.isEmpty {
                let own = fold.split(whereSeparator: { !$0.isLetter }).map(String.init).filter { $0.count > 3 }
                guard !own.isEmpty, !isHeading(text, in: reading.rawText), !lexicon.isPlain(text), !lexicon.isLabel(text), !own.contains(where: words.contains) else { return nil }
            } else if entries.allSatisfy({ covered.contains($0.id) }) {
                return nil
            }
            return ReadIngredient.typed(text)
        }
    }
}
