import Foundation

/// Wortschatz zu den passenden Einträgen der Tabelle, in acht Sprachen. „Passt“ gibt es nur, wenn jedes Wort eines Namens
/// hier oder in `Lexicon` steht. Alles andere ist „Nicht sicher, frag nach“: Die App rät nie, was ein unbekanntes Wort bedeutet.
/// Bewusst nicht enthalten ist, was erst durch Garen oder Herkunft passt (Fleisch, Geflügel, Fisch, Ei, „Käse“ ohne Sorte): Das steht mit Frage in `Lexicon`.
enum KnownFoods {
    /// Name eines Lebensmittels, Beschreibung („gekocht“, „mit“) oder Gericht ohne Aussage über den Inhalt („Suppe“, „Teller“).
    private enum Kind { case food, plain, dish }

    // MARK: Prüfen

    /// Wörter eines Namens, die weder in der Tabelle stehen noch harmlose Beschreibung sind. Leer = alles bekannt.
    static func unknownWords(_ name: String) -> [String] {
        let unknown = read(withoutAskedWords(name)).unknown
        return unknown.isEmpty && FoodText.isUnripePapaya(name) ? ["papaya"] : unknown
    }

    /// „to go“, „aus dem Beutel“, „vom Buffet“: Bei Salat und Obst fragt die Tabelle danach, überall sonst bleiben die Wörter unbekannt.
    private static func withoutAskedWords(_ whole: String) -> String {
        let name = FoodText.withoutFruitServing(FoodText.withoutPackedTopping(whole, plain: "croutons"))
        if Lexicon.shopEntry(name) != nil { return FoodText.withoutShopWords(name) }
        return FoodText.isCutFruit(name) ? FoodText.withoutServing(name) : name
    }

    /// Steht das Lebensmittel eindeutig in der Tabelle? Jeder Teil („Nudeln mit Soße“) muss ein bekanntes Lebensmittel nennen;
    /// „Soße“, „Suppe“ oder „Füllung“ allein sagt nicht, was darin ist.
    static func isListed(_ name: String) -> Bool {
        let key = name as NSString
        if let known = cache.object(forKey: key) { return known.boolValue }
        let result = listed(name)
        cache.setObject(NSNumber(value: result), forKey: key)
        return result
    }

    /// Eintrag der Tabelle, zu dem ein passendes Lebensmittel gehört (für Quelle und Stand).
    static func entry(_ name: String) -> LexiconEntry? {
        guard isListed(name) else { return nil }
        let words = tokens(name)
        for start in words.indices {
            for length in stride(from: min(longest, words.count - start), through: 1, by: -1) {
                let piece = words[start..<(start + length)].joined(separator: " ")
                // Ein gelber oder roter Eintrag ist nie die Quelle für „Passt“ („Rote-Bete-Carpaccio“, „Vegane Wurst“).
                if let id = owner(piece), let entry = Lexicon.entries.first(where: { $0.id == id }), entry.verdict == .ok { return entry }
            }
        }
        return nil
    }

    /// Nennt der Teil ein Lebensmittel dieses Eintrags („lait“ gehört zu `milk`)?
    static func names(_ part: String, as id: String) -> Bool { owners(part).contains(id) }

    /// Alle Einträge, deren Lebensmittel im Text genannt sind.
    private static func owners(_ text: String) -> Set<String> {
        let words = tokens(text)
        var out: Set<String> = []
        for start in words.indices {
            for length in 1...max(1, min(longest, words.count - start)) where start + length <= words.count {
                if let id = foods[words[start..<(start + length)].joined(separator: " ")] { out.insert(id) }
            }
        }
        return out
    }

    /// Steht der Teil genau so (ohne Beschreibung wie „frisch“) im Wortschatz? Dann ist er geprüft („Kalbsfond“, „Käsekuchen“, „Eiernudeln“).
    static func isExact(_ part: String) -> Bool {
        let words = tokens(part)
        return foods[words.joined(separator: " ")] != nil || foods[words.filter { !plain.contains($0) }.joined(separator: " ")] != nil
    }

    /// Nur „Salat“, „gemischter Salat“: Was darin ist, bleibt offen.
    static func isOnlySalad(_ part: String) -> Bool {
        // „Salat Bowl“, „Snack-Salat“ sagen nur, wie er serviert wird. Für Soßen gibt es einen eigenen Eintrag.
        let isSauce = FoodText.has(part, "dressing|so(ß|ss)e|sauce|saus|(?<!\\p{L})sos(?!\\p{L})|salsa|molho|gewürz|seasoning|topping")
        return tokens(part).allSatisfy { word in
            risks(in: word).contains("salad") || (!isSauce && dishes.contains(word)) || plain.contains(word) || stems(word).contains(where: plain.contains)
        }
    }

    // MARK: Zusammengesetzte Wörter

    /// Heikle Bestandteile eines Wortes: „Lachsbrötchen“ gehört zu Fisch, „Leberpfanne“ zu Leber, „Zwiebelmett“ zu Mett.
    /// Ein Wort, das selbst in der Tabelle steht („Fischstäbchen“), wird nicht zerlegt.
    static func risks(in word: String) -> Set<String> {
        let key = word as NSString
        if let known = riskCache.object(forKey: key) { return known.ids }
        let result = resolve(word).risks
        riskCache.setObject(Ids(result), forKey: key)
        return result
    }

    private final class Ids {
        let ids: Set<String>
        init(_ ids: Set<String>) { self.ids = ids }
    }
    private static let riskCache = NSCache<NSString, Ids>()

    /// Einzelne Stichwörter der gelben und roten Einträge (ohne Alkohol, den bewertet `AlcoholNet`).
    private static let risky: [String: Set<String>] = {
        var out: [String: Set<String>] = [:]
        for entry in Lexicon.entries where entry.verdict != .ok && entry.id != "alcohol" {
            for keyword in entry.keywords where tokens(keyword).count == 1 { out[tokens(keyword)[0], default: []].insert(entry.id) }
        }
        return out
    }()

    /// Diese Wörter sind auch mitten in einem unbekannten Wort eindeutig.
    private static let loose = ["fisch", "lachs", "leber", "steak", "tatar", "sushi", "speck", "vlees", "zalm"]

    private static let longKeywords: [String: [String]] = Dictionary(uniqueKeysWithValues: loose.map { piece in
        (piece, (Array(risky.keys) + Array(keywords.keys)).filter { $0.count > piece.count && $0.contains(piece) })
    })
    private static let riskEndings = risky.filter { $0.key.count >= 4 }.sorted { $0.key.count > $1.key.count }

    /// Beginnt oder endet ein unbekanntes Wort wie ein heikles („Fetaspinatstrudel“, „Räucheraal“, „Kipsaté“)? Dann ist es kein bloßer Titel.
    static func touchesRisk(_ word: String) -> Bool {
        !isListed(word) && risky.keys.contains { ($0.count >= 4 || ["aal", "kip", "ham", "cod", "ei", "hai"].contains($0)) && (word.hasPrefix($0) || word.hasSuffix($0)) }
    }

    /// Tiere als vorderer Wortteil („Hirschgulasch“, „Rinderrouladen“). Allein stehen sie nicht hier: „rind“ heißt auf Englisch Rinde.
    private static let animals: [String: String] = {
        var out: [String: String] = [:]
        for name in ["rind", "rinder", "schwein", "schweine", "kalb", "kalbs", "lamm", "hammel", "schaf", "ziegen", "zicklein", "hirsch", "reh", "wild", "wildschwein", "hasen", "kaninchen", "enten", "gänse",
                     "strauß", "straußen", "pferde", "bison", "elch", "rentier", "spanferkel", "ochsen", "gamsfleisch", "gams", "döner"] { out[name] = "meat" }
        for name in ["hähnchen", "hühner", "hühnchen", "huhn", "puten", "truthahn", "geflügel", "poularden", "perlhuhn", "wachtel"] { out[name] = "chicken" }
        return out
    }()
    /// Endet ein Wort so, ist es Fleisch, außer der vordere Teil ist Gemüse („Selleriesteak“) oder etwas Genaueres („Lachsfilet“).
    private static let cuts = ["fleisch", "braten", "rouladen", "roulade", "gulasch", "gulaschsuppe", "filet", "filets", "brustfilet", "schnitzel", "steak", "steaks", "lende", "rücken", "keule", "keulen", "schenkel",
                               "flügel", "brust", "nuggets", "geschnetzeltes", "hack", "medaillons", "nacken", "haxe", "haxen", "rippchen", "schulter", "bein", "beine", "frikassee", "kotelett", "koteletts", "bäckchen", "hüfte", "tafelspitz", "wickel", "beinscheibe", "beinscheiben"]
        .sorted { $0.count > $1.count }
    private static let plantFronts = ["sellerie", "kohlrabi", "kartoffel", "pilz", "champignon", "gemüse", "soja", "tofu", "seitan", "kürbis", "aubergine", "zucchini", "bohnen", "linsen", "erbsen", "blumenkohl",
                                      "frucht", "kokos", "tomaten", "nuss", "austernpilz", "kichererbsen", "rote bete", "melonen"]

    /// Fleischwörter: `nil`, wenn das Wort keines ist.
    private static func meat(_ word: String, depth: Int) -> (known: Bool, risks: Set<String>)? {
        guard !word.hasSuffix("gebraten"), let cut = cuts.first(where: { word.hasSuffix($0) }) else { return nil }
        var front = String(word.dropLast(cut.count))
        // „Putenrollbraten“, „Schweinekrustenbraten“
        for middle in ["roll", "krusten", "schmor", "rost", "spieß"] where front.hasSuffix(middle) && front.count > middle.count + 2 { front = String(front.dropLast(middle.count)) }
        guard front.count >= 3 else { return nil }
        for piece in [front, front + "e", front + "n"] + (front.hasSuffix("s") ? [String(front.dropLast())] : []) + stems(front) {
            if let ids = risky[piece] { return (true, ids) }
            if let id = animals[piece] { return (true, [id]) }
        }
        if plantFronts.contains(where: front.hasPrefix) { return (true, []) }
        // „Seelachsfilet“, „Kabeljaufilet“: Fisch, der in der Tabelle passt.
        if ["whitefish", "cannedfish"].contains(owner(front)) { return (true, []) }
        let inner = resolve(front, depth: depth + 1)
        if !inner.risks.isEmpty { return inner }
        // „Orangenfilets“
        if cut.hasPrefix("filet"), !front.hasPrefix("kräuter"), owner(front) == "fruit" || owner(front + "e") == "fruit" { return (true, []) }
        // „Paprikaschnitzel“, „Zwiebelrostbraten“: bekannt ist nur die Zutat vorn, die Frage gilt dem Fleisch.
        return (inner.known, ["meat"])
    }

    /// Sagen nur, wie etwas verarbeitet ist: „Vollkornroggenmehl“, „Trockenpflaumen“.
    private static let prefixes = ["vollkorn", "trocken", "dörr", "bio", "mini", "röst", "instant", "speise", "brat", "back", "ofen", "grill", "schmor", "pfannen", "misch", "dosen"]

    private static func resolve(_ word: String, depth: Int = 0) -> (known: Bool, risks: Set<String>) {
        if let ids = risky[word] { return (true, ids) }
        if foods[word] != nil || keywords[word] != nil || plain.contains(word) || dishes.contains(word) { return (true, []) }
        for stem in stems(word) {
            if let ids = risky[stem] { return (true, ids) }
            if foods[stem] != nil || keywords[stem] != nil || plain.contains(stem) { return (true, []) }
        }
        guard depth < 3 else { return (false, []) }
        if let found = meat(word, depth: depth) { return found }
        for form in forms where word.hasSuffix(form) {
            let front = String(word.dropLast(form.count))
            guard front.count >= 2 else { continue }
            // Fugen und Beugung: „Lachs-“, „Puten-“, „Rinds-“, „Muschel-“.
            for piece in [front, front + "e", front + "n"] + (front.hasSuffix("s") ? [String(front.dropLast())] : []) + stems(front) {
                if let ids = risky[piece] { return (true, ids) }
                if let id = animals[piece] { return (true, [id]) }
            }
            guard front.count >= 3 else { continue }
            if let id = owner(front) ?? owner(front + "e") ?? (front.hasSuffix("s") ? owner(String(front.dropLast())) : nil) {
                // Aus Obst und Gemüse ist ein Salat harmlos; Nudel-, Kartoffel- und Reissalat stehen mit Frage in der Tabelle.
                if form != "salat" || ["fruit", "legumes", "mushrooms", "avocado"].contains(id) { return (true, []) }
                continue
            }
            let inner = resolve(front, depth: depth + 1)
            if inner.known, !plain.contains(front), !dishes.contains(front), form != "salat" || !inner.risks.isEmpty { return inner }
        }
        // „Zwiebelmett“, „Pfefferlachs“: der heikle Teil steht hinten.
        for (piece, ids) in riskEndings where word.hasSuffix(piece) {
            let front = String(word.dropLast(piece.count))
            guard front.count >= 3 else { continue }
            if let more = risky[front] ?? risky[front + "e"] { return (true, ids.union(more)) }
            if owner(front) != nil || owner(front + "e") != nil || animals[front] != nil || prefixes.contains(front) || plain.contains(front) || forms.contains(front) { return (true, ids) }
        }
        // Mineralsalze auf Etiketten: „Magnesiumchlorid“, „Calciumcitrat“.
        let minerals = ["magnesium", "calcium", "kalzium", "natrium", "kalium", "ammonium", "eisen", "zink", "di", "tri"]
        let salts = ["chlorid", "carbonat", "karbonat", "phosphat", "diphosphat", "citrat", "citrate", "lactat", "sorbat", "benzoat", "acetat", "sulfat", "gluconat", "ascorbat", "propionat", "carbonate", "phosphate", "hydrogencarbonat"]
        if minerals.contains(where: word.hasPrefix), salts.contains(where: word.hasSuffix) { return (true, []) }
        // „Kirschsaft“, „Birnensaft“. Kräuter wie Petersilie als Saft sind etwas anderes und bleiben unbekannt.
        if word.hasSuffix("saft") {
            let front = String(word.dropLast(4))
            let isHerb = ["petersilie", "basilikum", "kräuter", "brennnessel", "minz", "salbei", "sauerkraut", "aloe"].contains(where: front.hasPrefix)
            if front.count >= 3, !isHerb, [front, front + "e", front + "n"].contains(where: { owner($0) == "fruit" }) { return (true, []) }
        }
        for prefix in prefixes where word.hasPrefix(prefix) {
            let rest = String(word.dropFirst(prefix.count))
            guard rest.count >= 4, !plain.contains(rest), !dishes.contains(rest) else { continue }
            let inner = resolve(rest, depth: depth + 1)
            if inner.known || !inner.risks.isEmpty { return inner }
        }
        // Nicht im „Kleber“ und nicht, wenn ein genaueres Stichwort passt („Leberkäs-“).
        let inside = loose.filter { piece in
            word.contains(piece) && !word.contains("k" + piece) && !(longKeywords[piece] ?? []).contains(where: word.contains)
        }
        return (false, inside.reduce(into: Set<String>()) { $0.formUnion(risky[$1] ?? []) })
    }

    /// Unbekanntes im gelesenen Text eines Etiketts, ohne Spurenhinweis und Überschrift.
    static func unknownOnLabel(_ text: String) -> [String] {
        read(ingredients(text)).unknown.filter { !labelWords.contains($0) }
    }

    /// Text eines Etiketts ohne „Kann Spuren von … enthalten“.
    static func ingredients(_ text: String) -> String {
        text.replacingOccurrences(of: "(kann|may contain|peut contenir|puede contener|può contenere|pode conter|kan sporen|może zawierać)[^.]*(spuren|trace|traza|tracce|vestígio|sporen|ślad|contain|conten|conter|zawiera)[^.]*(\\.|$)",
                                  with: " ", options: [.regularExpression, .caseInsensitive])
    }

    private static let cache = NSCache<NSString, NSNumber>()

    private static func listed(_ whole: String) -> Bool {
        guard !FoodText.isUnripePapaya(whole) else { return false }
        let name = withoutAskedWords(whole)
        let parts = FoodText.parts(name).map { read($0, in: name) }
        guard parts.contains(where: \.hasFood) else { return false }
        return parts.allSatisfy { $0.unknown.isEmpty && ($0.hasFood || !$0.hasDish) }
    }

    private static func tokens(_ text: String) -> [String] { FoodText.words(text) }

    private struct Reading { var unknown: [String] = []; var hasFood = false; var hasDish = false }

    private static func read(_ text: String, in whole: String? = nil) -> Reading {
        let words = tokens(text)
        let isFree = AlcoholNet.isAlcoholFree(whole ?? text)
        let isHarmless = AlcoholNet.isHarmless(text.lowercased())
        var out = Reading()
        var index = 0
        while index < words.count {
            var step = 0
            for length in stride(from: min(longest, words.count - index), through: 1, by: -1) {
                let piece = words[index..<(index + length)].joined(separator: " ")
                guard let kind = kind(of: piece) else { continue }
                if kind == .food { out.hasFood = true } else if kind == .dish { out.hasDish = true }
                step = length
                break
            }
            if step == 0 {
                let word = words[index]
                if (isFree || isHarmless) && (AlcoholNet.words.contains(word) || FoodText.saysAlcoholFree(word)
                                              || word.range(of: "essig|bier|azijn|winn", options: .regularExpression) != nil) {
                    out.hasFood = true
                } else {
                    out.unknown.append(word)
                }
                step = 1
            }
            index += step
        }
        return out
    }

    private static func kind(of piece: String) -> Kind? {
        if owner(piece) != nil || nutrients.contains(piece) { return .food }
        if piece.count == 1 || plain.contains(piece) { return .plain }
        if dishes.contains(piece) { return .dish }
        guard !piece.contains(" ") else { return nil }
        // Gebeugte Eigenschaftswörter: „gekochter“, „frisches“.
        if stems(piece).contains(where: plain.contains) { return .plain }
        return resolve(piece).known ? .food : nil
    }

    /// Eintrag, zu dem das Wort gehört: aus dem Wortschatz oder den Stichwörtern der Tabelle.
    private static func owner(_ piece: String) -> String? {
        if let id = foods[piece] ?? keywords[piece] { return id }
        guard !piece.contains(" ") else { return nil }
        return stems(piece).lazy.compactMap { foods[$0] ?? keywords[$0] }.first
    }

    private static let endings = ["n", "en", "e", "s", "es", "er", "r", "x", "i"]
    private static func stems(_ word: String) -> [String] {
        endings.filter { word.hasSuffix($0) && word.count - $0.count >= 4 }.map { String(word.dropLast($0.count)) }
    }

    /// „Tomatensoße“, „Apfelkuchen“: bekanntes Lebensmittel und dahinter eine bekannte Zubereitung. Zwei Lebensmittel hintereinander
    /// („Wasserkefir“) sind etwas Neues und bleiben unbekannt. „Tee“ und „Saft“ fehlen absichtlich (Petersilientee).
    static let forms = [
        "brust", "brustfilet", "filet", "filets", "keule", "keulen", "schenkel", "flügel", "nuggets", "schnitzel", "risotto", "kloß", "schale", "extrudat", "häppchen", "aufschnitt", "crêpe", "gulasch", "pasta",
        "soße", "sosse", "sauce", "suppe", "cremesuppe", "rahmsuppe", "püree", "mus", "kuchen", "torte", "törtchen", "brot", "brötchen", "auflauf", "pfanne", "gratin",
        "scheiben", "scheibe", "stücke", "stückchen", "würfel", "streifen", "spalten", "ringe", "chips", "sticks", "riegel", "keks", "kekse", "plätzchen", "schorle",
        "lasagne", "curry", "teller", "quark", "joghurt", "brezel", "brezeln", "kartoffel", "kartoffeln", "knödel", "klöße", "klösse", "brei", "salat", "nudeln", "nudel", "spätzle", "reis",
        "burger", "sandwich", "toast", "bagel", "wrap", "semmel", "baguette", "stulle", "schnitte", "schnitten", "bowl", "topf", "eintopf", "platte", "spieß", "spieße", "ragout",
        "pfannkuchen", "waffel", "waffeln", "muffin", "muffins", "strudel", "schnecke", "schnecken", "tarte", "quiche", "pizza", "puffer", "bratling", "bratlinge", "frikadelle", "frikadellen", "bällchen", "röllchen",
        "pudding", "kompott", "grütze", "konfitüre", "marmelade", "gelee", "smoothie", "shake", "eis", "dip", "aufstrich", "butter", "öl", "mehl", "stärke", "pulver", "sirup",
        "flocken", "grieß", "tortilla", "tortillas", "platten", "extrakt", "tofu", "klößchen", "kolben", "hörnchen", "kipferl", "stangen", "taschen", "ecken", "zopf", "kranz", "schnecken", "taler", "crumble", "glasur", "schoten", "mark", "schrot", "konzentrat", "püreepulver", "granulat", "gemüse", "omelett",
        "cake", "cakes", "pie", "burgers", "balls",
        "saus", "soep", "taart", "plakjes", "blokjes", "koek", "koekjes", "salade", "schotel", "stamppot", "brood", "broodje", "pannenkoek", "ovenschotel", "puree", "poeder", "olie", "meel", "pannenkoeken", "crackers", "burger"
    ].sorted { $0.count > $1.count }

    /// Stichwörter der Tabelle als ganze Wörter (ohne Alkohol, den bewertet `AlcoholNet`).
    private static let keywords: [String: String] = {
        var out: [String: String] = [:]
        for entry in Lexicon.entries where entry.id != "alcohol" {
            for keyword in entry.keywords { out[tokens(keyword).joined(separator: " ")] = entry.id }
        }
        return out
    }()

    private static let foods: [String: String] = {
        var out: [String: String] = [:]
        for (id, list) in words {
            for word in split(list) { out[tokens(word).joined(separator: " ")] = id }
        }
        return out
    }()

    private static let longest = max(5, (Array(foods.keys) + Array(keywords.keys)).map { $0.split(separator: " ").count }.max() ?? 5)

    private static func split(_ list: String) -> [String] {
        list.components(separatedBy: CharacterSet(charactersIn: ",\n")).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    // MARK: Wortschatz je Eintrag (Reihenfolge: de, en, fr, es, it, pt, nl, pl)

    static let words: [String: String] = [
        "fruit": """
        muskatellertrauben, muskateller trauben, muskat trauben, muscat grapes, muscat raisins, raisin muscat, raisins muscat, uvas moscatel, uva moscatel, uva moscato, uvas moscato, muskaatdruiven, muscaatdruiven, winogrona muszkat
        fenchel, fenchelgemüse, fenchelknolle, linsenbolognese, gemüsebolognese, sojabolognese, holunderblütensirup, holunderblüten, elderflower cordial, melanzane alla parmigiana, parmigiana di melanzane, croquetas de espinacas
        arrabbiata, mirepoix, pebre, chermoula, harissa, ajvar, sambal, escabeche de verduras, verdure grigliate, ensalada mixta de verduras, tumbet, menestra, menestra de verduras, trinxat, tajine de légumes, légumes au four, jardineira, legumes salteados, groentecurry, groentesoep, groenteschotel, hutspot, warzywa na parze, leczo warzywne, kapuśniak, żurawiną
        jabłek, gruszek, śliwek, wiśni, czereśni, malin, truskawek, ziemniaków, marchwi, buraków, pomidorów, ogórków, papryki, cebuli, warzywa mieszane, kompot, sok owocowy
        kresse, leipziger allerlei, trockenpflaume, backobst, krautsalat, möhrensalat, warzywo, légumes de saison
        melanzane, brócolos, koperkiem, cranberrys, waldbeeren, beerenmischung, beerenobst, zwetschgen, pflaumenmus, backpflaumen, möhrengemüse, rübchen, kräutermischung, onion rings, corn on the cob, corn cob, carrot sticks, celery sticks, cauliflower rice, mixed salad vegetables, spring greens, collard greens, edamame beans, snow peas, sugar snap peas
        fleurs de brocoli, légumes grillés, légumes rôtis, légumes verts, champignon de paris, tomate séchée, tomates séchées, aubergines grillées, fruits secs, fruits frais, pommes, poires, oranges, bananes, citrons, pêches, abricots, kiwis, raisins secs, pruneaux, pruneau, papaye, fruit de la passion, endive, endives, fenouil, topinambour, choux de bruxelles
        manzanas, peras, naranjas, plátanos, fresas, uvas, arándanos, cerezas, melocotones, espinacas, espárragos, berenjenas, cebollas, zanahorias, tomates cherry, pepinos, pimiento rojo, pimientos asados, judía verde, col rizada, coles de bruselas, boniato, frutos secos, calabaza asada, verduras asadas
        arance, limoni, banane, ciliegie, pesche, albicocche, prugne, fichi, lamponi, mirtilli, cavoletti di bruxelles, cavolo nero, cime di rapa, peperone rosso, peperoni grigliati, verdure al forno, verdure saltate, cipolle, patata americana, zucca al forno
        maçãs, laranjas, morangos, cerejas, pêssegos, uvas passas, cenouras, espinafres, brócolis, abobrinhas, beringelas, cogumelos salteados, legumes assados, legumes cozidos, agrião, nabo, frutas vermelhas, frutos vermelhos
        appels, peren, sinaasappels, mandarijnen, perziken, abrikozen, pruimen, gegrilde groente, roerbakgroenten, wokgroenten, snijbonen, rode biet, rode ui, bosui, rauwkost sla, krop sla, ijsbergsla, veldsla, rucola sla, paddestoel
        gruszki, śliwki, brzoskwinie, morele, wiśnie, czereśnie, pomarańcze, banany, cytryny, sałata lodowa, sałata masłowa, roszponka, brokułami, kalafiorem, dynią, cukinią, papryką, pietruszką, kukurydzą, porem, selerem, owoce suszone, żurawina, porzeczki, agrest, warzywa gotowane, mieszanka warzyw, truskawkowy, truskawkowa, malinowy, wiśniowy, jabłkowy, morelowy
        schalotte, schalotten, fleischtomate, rispentomate, datteltomate, spitzkohl, blaukraut, rotkraut, weißkraut, kraut, knollensellerie, stangensellerie, staudensellerie, suppengemüse, suppengrün, grünkohl, pak choi, pastinake, schwarzwurzel, steckrübe, topinambur, chinakohl, blattgemüse, wurzelgemüse, ofengemüse, grillgemüse, röstzwiebeln, tomatensalsa, tomatenstücke, tomatenwürfel, salatblatt, salatblätter, salatgurke, frühlingslauch, lauchzwiebel, zitronenschale, zitronenzeste, rote grütze, kompott, apfelkompott, fruchtaufstrich, früchte, frucht, kartoffelsuppe
        honigmelone, galiamelone, litschi, papaya, maracuja, passionsfrucht, physalis, sauerkirsche, mirabelle, quitte, sultaninen, korinthen, trockenobst, trockenfrüchte, majoran, estragon, salatherzen, tomatensugo, sugo, letscho, spargelspitzen, zuckerschoten, rübe, karottensticks, gemüsesticks, gemüsespieß, gemüsecurry, gemüsebratling
        vegetable, veg, mixed vegetables, bell peppers, peppers, mixed greens, greens, tomato salsa, salsa roja, pico de gallo, brussels sprouts, parsnip, turnip, bok choy, scallion, scallions, shallot, shallots, fennel, zucchini noodles, papaya, passion fruit, lychee, currants, sultanas, cranberry sauce, ratatouille, ratatouille niçoise, gazpacho, minestrone, minestrone soup, crudités, vegetable stir fry
        poivrons, échalote, échalotes, petits légumes, compote, compote de pommes, compote de pomme, navet, panais, mâche, salade de tomates, salade de concombre, carottes râpées, chou rouge, fruits rouges, julienne de légumes, jardinière de légumes, haricot vert, poêlée de légumes, soupe à l'oignon, velouté, purée de carottes, purée de légumes
        pimientos, chalota, nabo, tomate frito, tomate triturado, salsa de tomate, sofrito, escalivada, pisto, crema de calabaza, crema de verduras, crema de calabacín, puré de verduras, compota de manzana, tomate rallado, ensalada de tomate, verduras, calabacines, champiñón
        polpa di pomodoro, passata di pomodoro, passata, pomodori, pomodori pelati, peperoni, scalogno, caponata, insalata di pomodori, verdure miste, minestrone di verdure, vellutata, bietole, finocchi, radicchio, salsa di pomodoro, sugo di pomodoro
        molho de tomate, salada de tomate, sopa de legumes, creme de legumes, nabiças, grelos, cebola frita, tomates, verduras, batata doce assada, couves, maçã assada, chuchu, pimentos
        tomatensaus, sjalot, sjalotten, witlof, andijvie, spruitjes, rodekool, zuurkool, snijbiet, courgettes, champignonnen, paprika's, appelmoes, bessen, worteltjes, komkommersalade, tomatensalade, broccoliroosjes, venkel, uitjes
        pomidorowa, pomidorowy, jarzynowa, jarzynowy, warzywna, warzywny, warzywami, warzyw, ogórkowa, dyniowa, dyniowy, brokułowa, buraczkami, buraczki, barszcz czerwony, barszcz, kapustą, kiszona kapusta, kapusta kiszona, ogórkiem, ogórki, ogórek kiszony, mizeria, surówka z marchewki, surówka z kapusty, natka pietruszki, natką pietruszki, pietruszki, włoszczyzna, jabłkiem, jabłkami, owocami, owocowa, owocowy, truskawkami, malinami, borówkami, bananem, pomidorem, pomidorami, szpinakiem, marchewką, cebulą, cebulka, cukinii, buraków, mus jabłkowy, kompot
        apfel, äpfel, birne, banane, orange, mandarine, clementine, zitrone, limette, kiwi, mango, ananas, pfirsich, nektarine, aprikose, pflaume, zwetschge, kirsche, traube, weintraube, rosine, dattel, feige, melone, wassermelone, erdbeere, himbeere, heidelbeere, blaubeere, brombeere, johannisbeere, preiselbeere, cranberry, beeren, granatapfel, apfelmus
        tomate, kirschtomate, cocktailtomate, gurke, paprika, karotte, möhre, zwiebel, frühlingszwiebel, lauch, porree, knoblauch, zucchini, aubergine, brokkoli, blumenkohl, kohl, weißkohl, rotkohl, sauerkraut, wirsing, spinat, mangold, kürbis, mais, sellerie, spargel, kohlrabi, rettich, radieschen, rote bete, süßkartoffel, artischocke, okra, rucola, kopfsalat, eisbergsalat, romanasalat, blattsalat, feldsalat, chicorée, kräuter, petersilie, schnittlauch, basilikum, basilikumblätter, petersilienblätter, babyspinat, rahmspinat, brokkoliröschen, rosenkohl, romanesco, dill, oregano, thymian, rosmarin, koriander, minze, gemüsepfanne
        apple, pear, banana, orange, mandarin, clementine, lemon, lime, peach, nectarine, apricot, plum, cherry, cherries, grape, raisin, date, fig, melon, watermelon, strawberry, strawberries, raspberry, raspberries, blueberry, blueberries, blackberry, blackberries, cranberries, berries, pomegranate, pineapple, applesauce
        tomato, cherry tomato, cucumber, bell pepper, green pepper, red pepper, yellow pepper, carrot, onion, spring onion, leek, garlic, courgette, eggplant, broccoli, cauliflower, cabbage, spinach, baby spinach, romaine lettuce, kale, chard, pumpkin, squash, corn, sweetcorn, celery, asparagus, radish, beetroot, sweet potato, artichoke, arugula, rocket, lettuce, herbs, parsley, chives, basil, thyme, rosemary, coriander, cilantro, mint
        pomme, poire, banane, citron, citron vert, ananas, pêche, abricot, prune, cerise, raisin, datte, figue, melon, pastèque, fraise, framboise, myrtille, mûre, mandarine, clémentine, grenade, fruits, légumes, tomates cerises, concombre, poivron, poivron vert, carotte, oignon, poireau, ail, courgette, brocoli, chou, chou fleur, épinard, potiron, courge, maïs, céleri, asperge, radis, betterave, patate douce, artichaut, roquette, laitue, herbes, persil, ciboulette, basilic, aneth, origan, thym, romarin, coriandre, menthe
        manzana, pera, plátano, naranja, limón, lima, piña, melocotón, albaricoque, ciruela, cereza, uva, pasas, dátil, higo, melón, sandía, fresa, frambuesa, arándano, mora, mandarina, granada, frutas, tomate cherry, pepino, pimiento, pimiento verde, zanahoria, cebolla, puerro, ajo, calabacín, berenjena, brócoli, coliflor, col, repollo, espinaca, calabaza, maíz, apio, espárrago, rábano, remolacha, batata, alcachofa, rúcula, lechuga, hierbas, perejil, cebollino, albahaca, orégano, tomillo, romero, cilantro, menta
        mela, mele, pera, arancia, limone, pesca, albicocca, prugna, ciliegia, uva passa, uvetta, dattero, fico, melone, anguria, fragola, fragole, lampone, mirtillo, mora, mandarino, clementina, melagrana, frutta, verdure, pomodoro, pomodorini, cetriolo, peperone, peperone verde, carota, carote, cipolla, porro, aglio, zucchine, zucchina, melanzana, broccolo, cavolfiore, cavolo, spinaci, zucca, mais, sedano, asparago, asparagi, ravanello, barbabietola, patata dolce, carciofo, lattuga, erbe aromatiche, erbe, prezzemolo, erba cipollina, basilico, origano, timo, rosmarino, coriandolo
        maçã, pêra, laranja, limão, abacaxi, pêssego, damasco, ameixa, cereja, tâmara, figo, melão, melancia, morango, framboesa, mirtilo, amora, tangerina, romã, legumes, tomate cereja, pimento, pimento verde, pimentão, cenoura, cebola, alho francês, alho, abobrinha, curgete, beringela, berinjela, couve flor, couve, repolho, espinafre, abóbora, milho, aipo, espargo, aspargo, rabanete, beterraba, batata doce, alcachofra, alface, ervas aromáticas, ervas, salsa, cebolinho, manjericão, orégãos, tomilho, alecrim, coentros, hortelã
        appel, peer, banaan, bananen, sinaasappel, citroen, limoen, perzik, abrikoos, pruim, kers, kersen, druif, druiven, rozijn, dadel, vijg, meloen, watermeloen, aardbei, aardbeien, framboos, frambozen, blauwe bes, blauwe bessen, bosbes, bramen, mandarijn, granaatappel, groente, groenten, tomaat, tomaten, cherrytomaten, komkommer, groene paprika, wortel, ui, uien, prei, knoflook, bloemkool, kool, spinazie, boerenkool, pompoen, selderij, asperge, radijs, biet, bieten, zoete aardappel, artisjok, sla, kruiden, peterselie, bieslook, basilicum, tijm, rozemarijn, munt
        jabłko, jabłka, gruszka, banan, pomarańcza, cytryna, limonka, brzoskwinia, morela, śliwka, wiśnia, czereśnia, winogrona, rodzynki, daktyle, figa, arbuz, truskawka, truskawki, malina, maliny, borówki, jagody, mandarynka, granat, owoce, warzywa, pomidor, pomidory, pomidorki, ogórek, papryka, zielona papryka, marchew, marchewka, cebula, por, czosnek, cukinia, bakłażan, brokuł, brokuły, kalafior, kapusta, szpinak, dynia, kukurydza, seler, szparagi, rzodkiewka, burak, buraki, batat, karczoch, rukola, sałata, zioła, pietruszka, szczypiorek, bazylia, koperek, tymianek, rozmaryn, kolendra, mięta
        """,
        "grains": """
        püree, stampf, maize, maize starch, modified maize starch, weizenprotein, erbsenprotein, reisstärke, tapioka, tapioca
        pilaf, riz pilaf, pilau, blätterteig, hefeteig, mürbeteig, strudelteig, pizzateig, filoteig, frühlingsrolle, gemüsemaultasche, puff pastry, shortcrust pastry, filo pastry, dough balls, spring roll, vegetable spring rolls, pâte feuilletée, pâte brisée, pâte à pizza, rouleau de printemps, hojaldre, rollito de primavera, pasta sfoglia, sfoglia, involtino primavera, massa folhada, crepe de legumes, bladerdeeg, ciasto francuskie, sajgonki warzywne, pierogi ruskie, pierogi z serem, pierogi z owocami, pierogi z jagodami, kluski, knedle, łazanki, pyzy, orecchiette, farfalle, rigatoni, pappardelle, linguine, tortiglioni, macarrones, fideos, macarrão, esparguete, spaghetti, penne, fusilli, vermicelli, couscous, cuscuz, cuscús
        malzkaffee, getreidekaffee, dinkelkaffee
        cornbread, flatbread, breadsticks, soda bread, krupnik jęczmienny, kasza jęczmienna
        dinkel, roggen, weizen, hafer, gerste, buchweizen, hirse, mais, tortilla de maíz, tortilla de trigo, wraps, corn tortilla, flour tortilla, wheat tortilla, pain complet, pain de campagne, céréales, céréales complètes, cereales, cereales integrales, cereali, cereali integrali, cereais, cereais integrais, granen, zboża, chleb razowy, pan de molde, boterham, boterhammen, bruine boterham, volkoren boterham, beschuit
        knuspermüsli, crunchy müsli, dampfkartoffeln, stampfkartoffeln, kartoffelgratin, couscoussalat, bulgursalat, ackerbohnenmehl, gerstenmehl, hafermehl, maismehl, reismehl, sojamehl, nudelgericht, spirelli, farfalle nudeln, hörnchennudeln, glasnudeln, mie nudeln, ramennudeln, penne in tomato sauce, wholemeal, wholemeal flour, wholemeal wheat flour, wholewheat flour, whole grain wheat, whole grain oats, rolled oats, oat flakes, wheat semolina, durum wheat, durum wheat semolina, rice cakes, rice cake, tater tots, home fries
        semoule de blé dur, semoule de blé, farine complète, farine de seigle, farine d'épeautre, épeautre, riz cantonais, riz sauté, galettes de riz, pomme purée, pain burger, pain hamburger, baguette tradition, pâtes complètes, coquillettes
        sémola de trigo duro, harina integral, harina de centeno, harina de arroz, harina de maíz, espelta, tortitas de arroz, arroz frito, pan de hamburguesa, papas fritas, patatas cocidas, patatas fritas caseras, ñoquis
        farina integrale, farina di riso, farina di mais, farina di farro, farina di segale, farina di grano tenero tipo, gallette di riso, panini, patate lesse, riso venere, pasta integrale, penne rigate, grano tenero, frumento integrale, fiocchi di avena
        mingau, mingau de aveia, farinha integral, farinha de arroz, farinha de milho, farinha de centeio, espelta integral, bolachas de arroz, batata frita, pão com, massa fresca, nhoque, sêmola de trigo duro, arroz integral
        volkoren, volkoren tarwemeel, volkorenbloem, roggebloem, rijstebloem, maismeel, spelt, speltmeel, durumtarwe, harde tarwe, griesmeel van harde tarwe, volkorenrijst, zilvervliesrijst, witte rijst, gebakken rijst, patat, patatjes, gerstemoutextract, moutmeel, haverzemelen, tarwezemelen, beschuiten, knäckebröd, broodje hamburgerbrood
        semolina z pszenicy durum, mąka pełnoziarnista, mąka ryżowa, mąka kukurydziana, orkisz, mąka orkiszowa, wafle ryżowe, ryż biały, ryż brązowy, ryż basmati, makaron pełnoziarnisty, otręby, otręby pszenne, bułka do hamburgera, pyzy, knedle
        milchreis, reisbrei, grießbrei, grießpudding, haferschleim, rundkornreis, langkornreis, jasminreis, wildreis, naturreis, risottoreis, kartoffelpuffer, reibekuchen, reiberdatschi, rösti, bratkartoffeln, ofenkartoffel, ofenkartoffeln, pellkartoffeln, salzkartoffeln, röstkartoffeln, backkartoffel, kartoffelecken, kartoffelspalten, folienkartoffel, kroketten, schupfnudeln, eiernudeln, eierspätzle, bandnudeln, tagliatelle, muschelnudeln, vollkornspaghetti, lasagneblätter, nudelteig, pizzateig, pizzaboden, flammkuchenteig, fladen, naan, naanbrot, pita, pitabrot, ciabatta, focaccia, semmel, semmeln, semmelknödel, semmelbrösel, brösel, körnerbrötchen, burgerbrötchen, burger bun, bun, mischbrot, graubrot, schwarzbrot, bauernbrot, sauerteigbrot, vollkornbrötchen, roggenmischbrot, roggenvollkornbrot, dinkelbrot, pumpernickel, brotscheibe, brotwürfel, grünkern, buchweizen, amaranth, popcorn, maiswaffel, reiswaffel, reiswaffeln, maiswaffeln, puffreis, weizenflocken, vollkorn, hartweizen, dinkelvollkornmehl, roggenvollkornmehl, weizenvollkornmehl, roggenvollkornschrot, roggenschrot, weizenschrot, gerstenmalz, malz, gerstenmalzmehl, röstmalzmehl, malzextrakt, hafervollkornflocken, kleie, haferfaser, weizenfaser, weizengluten, weizeneiweiß, gluten
        rice pudding, burger buns, roll, rolls, sourdough bread, sourdough toast, rye bread, pita bread, naan bread, flatbread, garlic bread, english muffin, tortillas, flour tortilla, corn tortilla, tortilla wrap, hash browns, roast potatoes, roast potato, jacket potato, baked potato, potato wedges, wedges, egg noodles, rice noodles, ramen noodles, udon, soba, mac, macaroni pasta, risotto rice, wild rice, basmati rice, jasmine rice, muesli, overnight oats, oats porridge, bran, wheat bran, buckwheat, corn flakes, modified starch, modified cornflour, cornflour, modified corn starch, wheat starch, potato starch, rice flour, malt, malted barley, barley malt, wheat gluten, pizza dough, pizza crust, pizza base, dumpling wrappers
        pain de mie, pain grille, tartine, biscotte, biscottes, riz au lait, riz rond, vermicelles, blé tendre, blé complet, farine de riz, gratin dauphinois, pommes sautées, pommes vapeur, pommes noisettes, pomme de terre au four, galette de pommes de terre, flocons d avoine, amidon modifié, amidon modifié de maïs, gluten de blé, malt d'orge, pâte à pizza, taboulé, galette de sarrasin, sarrasin
        arroz con leche, arroz blanco, arroz redondo, pan de molde, pan de barra, tostada, tostadas, picos, pasta fresca, tallarines, espaguetis, patata asada, patatas asadas, patatas bravas, puré de patatas, arroz basmati, almidón modificado, almidón modificado de maíz, trigo duro, salvado, salvado de trigo, trigo sarraceno, palomitas, masa de pizza, tortilla de maíz, tortillas de trigo, muesli de avena, gluten de trigo
        pane tostado, bruschetta, piadina, grissini, fette biscottate, farro, riso in bianco, risotto bianco, riso basmati, rigatoni, farfalle, linguine, orecchiette, maccheroni, sfoglie di pasta, pasta fresca, pasta sfoglia, pasta di semola, patate al forno, patate arrosto, purè, amido modificato, amido modificato di mais, crusca, grano duro, grano saraceno, glutine di frumento, malto d'orzo, impasto per pizza
        arroz doce, pudim de arroz, arroz branco, purê, purê de batata, puré, batatas assadas, batata assada, batatas, batata cozida, pão de forma, broa, broa de milho, torrada, torradas, tapioca, cuscuz, farofa, trigo duro, farelo de trigo, amido modificado, amido modificado de milho, trigo sarraceno, pipocas, pipoca, massa de pizza, glúten de trigo, papas
        boterham, boterhammen, broodje, bruin brood, beschuit, rijstwafel, muesli, stamppot, hutspot, gebakken aardappels, gebakken aardappeltjes, gekookte aardappels, aardappels, aardappelpuree, krieltjes, rijstepap, rijstebrij, griesmeelpap, macaroni, spaghetti's, volkoren pasta, gemodificeerd zetmeel, gemodificeerd maiszetmeel, tarwegluten, moutextract, gerstemout, boekweit, pizzadeeg, pizzabodem, volkorenmeel, roggebrood, roggemeel
        ryżem, ryżowy, ryżu, makaronem, makaronu, ziemniakami, ziemniaków, ziemniaczane, ziemniaczana, ziemniaczany, placki ziemniaczane, kluski, kluski śląskie, kopytka, kaszą, kasza jaglana, kasza bulgur, kasza pęczak, kaszy, chlebem, chlebek, bagietka, bułki, bułką, grzanki, grzanka, tortilla pszenna, płatki kukurydziane, płatkami owsianymi, kanapka, kanapki, ciasto na pizzę, ciasto pierogowe, ciasto na pierogi, skrobia modyfikowana, gluten pszenny, słód jęczmienny, ryż na mleku, kaszka, kaszka manna, mąka żytnia, mąka ziemniaczana
        brötchen, toastbrot, toast, vollkorntoast, croutons, fladenbrot, reisnudeln, kartoffelbrei, süßkartoffelpommes, tortilla chips, knäckebrot, weißbrot, roggenbrot, baguette, tortilla, wrap, reis, basmatireis, vollkornreis, nudel, spaghetti, penne, makkaroni, spätzle, gnocchi, lasagneplatten, couscous, bulgur, quinoa, hirse, dinkel, gerste, hafer, haferbrei, porridge, cornflakes, granola, kartoffel, pommes, pommes frites, kartoffelpüree, mehl, weizenmehl, dinkelmehl, roggenmehl, vollkornmehl, hartweizengrieß, grieß, weizen, roggen, stärke, maisstärke, speisestärke, kartoffelstärke, paniermehl, polenta, müsliriegel, haferkleie, weizenkleie, vollkornhaferflocken, vollkornnudeln
        bread roll, bagel, crispbread, wholegrain bread, white bread, noodles, macaroni, barley, millet, oatmeal, porridge oats, cereal, potato, fries, french fries, mashed potatoes, flour, wheat flour, wheat, rye, oat, semolina, starch, corn starch, cornstarch, breadcrumbs, muesli bar, whole wheat, brown rice, white rice
        pain, pain grillé, pain de campagne, riz basmati, riz complet, pain complet, riz, pâtes, nouilles, orge, avoine, flocons d'avoine, semoule, pomme de terre, pommes de terre, frites, purée de pommes de terre, farine, farine de blé, blé, seigle, amidon, amidon de maïs, fécule, chapelure
        pan, pan tostado, pan integral, arroz, arroz integral, fideos, macarrones, cebada, avena, copos de avena, gachas de avena, sémola, patata, patatas, papas, patatas fritas, puré de patata, harina, harina de trigo, trigo, centeno, almidón, almidón de maíz, pan rallado
        pane, pane tostato, pane integrale, riso, tagliatelle, fusilli, orzo, avena, fiocchi d'avena, semola, semola di grano duro, patata, patate, patatine fritte, purè di patate, farina, farina di frumento, farina di grano tenero, frumento, grano, segale, amido, amido di mais, pangrattato
        pão, pão torrado, pão integral, massa, esparguete, macarrão, cevada, aveia, flocos de aveia, papas de aveia, sêmola, batata, batatas fritas, puré de batata, farinha, farinha de trigo, centeio, amido, amido de milho, pão ralado
        brood, geroosterd brood, volkorenbrood, rijst, noedels, gerst, haver, havermout, griesmeel, aardappel, aardappelen, friet, aardappelpuree, bloem, tarwebloem, tarwemeel, tarwe, rogge, zetmeel, maiszetmeel, paneermeel
        chleb, chleb żytni, tost, chleb pełnoziarnisty, bułka, ryż, makaron, kasza, kasza gryczana, jęczmień, owies, płatki owsiane, owsianka, kasza manna, ziemniak, ziemniaki, frytki, puree ziemniaczane, mąka, mąka pszenna, pszenica, żyto, skrobia, skrobia kukurydziana, bułka tarta
        """,
        "legumes": """
        fasolka, fasolka po bretońsku, fasolka w sosie pomidorowym, haricots secs, haricots beurre, lentilles vertes, lentilles corail, purée de pois cassés, red lentils, green lentils, lentil curry, rote linsen, berglinsen, belugalinsen, lentejas rojas, alubias rojas, lenticchie rosse, feijão vermelho, rode linzen, czerwona soczewica, soczewica czerwona
        gemüseburger, veggieburger, veggie burger, veggie patty, vegetable burger, bean burger, falafelbällchen, kichererbsenpüree, weiße riesenbohnen, sojagranulat, tempeh, linsenbratling, chili sin carne, dal, dhal, baked beans, refried beans, bean, split peas, pea soup, navy beans, pinto beans, cannellini beans, butter beans, hummus dip, bean chili
        pois cassés, haricots blancs, haricots rouges, haricot, galette végétale, galette de lentilles, potaje de garbanzos, judías blancas, judías pintas, alubias blancas, lentejas estofadas, lenteja, garbanzo, habas, hamburguesa vegetal, hamburguesa de lentejas, fagioli borlotti, fagioli cannellini, fave, burger vegetale, pasta e fagioli, zuppa di lenticchie, feijão preto, feijão branco, feijoca, favas, hambúrguer vegetal
        erwtensoep, bruine bonen, witte bonen, kidneybonen, linzensoep, groenteburger, vegaburger, grochówka, fasolowa, fasolą, soczewicą, soczewicy, ciecierzycą, grochem, groszkiem, burger warzywny
        linse, bohne, kidneybohnen, grüne bohnen, weiße bohnen, schwarze bohnen, kichererbse, erbse, sojabohnen, edamame, falafel, sojaprotein, erbsenprotein
        lentil, chickpea, bean, green beans, kidney beans, black beans, pea, peas, soybeans, soy, soya, pea protein, soy protein
        lentilles, pois chiches, haricots, haricots verts, petits pois, pois, soja, lentejas, garbanzos, judías, judías verdes, alubias, frijoles, guisantes
        lenticchie, ceci, fagioli, fagiolini, piselli, soia, lentilhas, grão de bico, feijão, feijão verde, ervilhas
        linzen, kikkererwten, bonen, sperziebonen, erwten, doperwten, soczewica, ciecierzyca, fasola, fasolka szparagowa, groszek, groch
        """,
        "nuts": """
        nüssen, gehackte mandeln, mandelsplitter, mandelmehl, haselnussmus, studentenfutter, nussmischung, maronen, esskastanien, trail mix, hazelnut butter, chestnuts, mixed nuts, beurre d'arachide, crema de cacahuete, burro di arachidi, manteiga de amendoim, orzechami, orzechów, masłem orzechowym
        nuss, mandel, mandelblättchen, walnuss, haselnuss, erdnuss, cashew, cashewkerne, pistazien, pinienkerne, pekannüsse, erdnussbutter, erdnussmus, mandelmus, kokosraspel
        nut, almond, walnut, hazelnut, hazelnuts, peanut, cashews, pistachios, pine nuts, pecans, peanut butter, almond butter
        noix, amandes, noisettes, cacahuètes, noix de cajou, pistaches, pignons, beurre de cacahuète, nueces, almendras, avellanas, cacahuetes, anacardos, pistachos, piñones
        noci, mandorle, nocciole, arachidi, anacardi, pistacchi, pinoli, nozes, amêndoas, avelãs, amendoins, cajus, pistácios, pinhões
        noten, amandelen, walnoten, hazelnoten, pinda, pinda's, cashewnoten, pistachenoten, pijnboompitten, pindakaas, orzechy, migdały, orzechy włoskie, orzechy laskowe, orzeszki ziemne, nerkowce, pistacje, masło orzechowe
        """,
        "seeds": """
        tahini dressing, tahinisoße, sesampaste, hanfsamen, kerne, saaten, körner, kernemischung, hemp seeds, mixed seeds, graines, semillas, semi, sementes, zaden, pitten, nasiona, sezamem
        sesam, leinsaat, sonnenblumenkern, kürbiskern, chia, sesame, sesame seeds, sunflower seeds, pumpkin seeds, linseed, tahini, tahin
        sésame, graines de tournesol, graines de lin, graines de courge, sésamo, semillas de girasol, semillas de lino, semillas de calabaza
        semi di sesamo, semi di girasole, semi di lino, semi di zucca, sementes de girassol, sementes de linhaça, sementes de abóbora
        sesamzaad, zonnebloempitten, lijnzaad, pompoenpitten, sezam, słonecznik, siemię lniane, pestki dyni
        """,
        "milk": """
        budyń waniliowy, budyń czekoladowy, vanillesoße, vanillesauce, vla vanille, crema pasticcera cotta, pudding al cioccolato, crème anglaise cuite, vanilla custard
        magermilchjoghurtpulver, süßmolkenpulver, molkenerzeugnis, buttermilchpulver, sahnepulver, haltbare milch, warme milch, milchschaum, kondensmilch, dulce de leche, pudding, vanillepudding, schokoladenpudding, grießpudding, custard, vanilla pudding, skim milk powder, condensed milk, evaporated milk, milk solids, crème dessert, flan vanille, natillas, budino, pudim, vla, budyń, mlekiem, mleko pasteryzowane, mleka, latte pastorizzato, leche pasteurizada, lait pasteurisé, leite pasteurizado, gepasteuriseerde melk
        milch, magermilch, milchpulver, magermilchpulver, vollmilchpulver, molke, molkenpulver, milchzucker, laktose, milcheiweiß
        milk, whole milk, skimmed milk, skimmed milk powder, milk powder, whey, whey powder, lactose, milk protein
        lait, lait demi écrémé, lait entier, lait en poudre, lait écrémé, lactosérum, leche, leche entera, leche desnatada, leche en polvo, suero de leche, lactosa
        latte, latte intero, latte in polvo, siero di latte, lattosio, leite, leite em pó, soro de leite, melk, volle melk, halfvolle melk, melkpoeder, magere melkpoeder, wei
        mleko, mleko w proszku, serwatka, laktoza
        """,
        "butter": """
        rahm, süßrahm, schlagrahm, sahnesoße, rahmsoße, cremefine, butterschmalz, ghee, kräuterbutter, béchamel, bechamel, béchamelsoße, sauce béchamel, besciamella, bechamelsaus, molho branco, sauce blanche, clarified butter, herb butter, single cream, heavy cream, cream sauce, crème liquide, crème entière, crema de leche, crème chantilly, panna da cucina, panna montata, natas batidas, kookroom, bakboter, masłem, śmietaną, śmietanką, masła, beurre demi sel, margarines, halbfettmargarine
        süßrahmbutter, sauerrahm, saure sahne, kochsahne, butterreinfett, margarine, whipped cream, sour cream, double cream, crème, crème fraîche, beurre, mantequilla, nata, nata para cocinar, margarina
        burro, panna, manteiga, natas, creme de leite, boter, room, slagroom, zure room, masło, śmietana, śmietanka, margaryna
        """,
        "yogurt": """
        joghurt mild, yoghurt mild, joghurterzeugnis, greek style yogurt, yaourt grec
        joghurtsoße, joghurtdip, joghurtdressing, tzatziki, raita, lassi, joghurtkulturen, milchsäurebakterien, yogurt sauce, live cultures, bacterial cultures, ferments lactiques, fermentos lácticos, fermenti lattici, fermentos láticos, zuursel, melkzuurbacteriën, żywe kultury bakterii, żywe kultury bakterii fermentacji mlekowej, kultury bakterii, jogurtem, jogurt naturalny, yaourt aux fruits, yogur griego, yogurt greco, iogurte natural, iogurte grego, griekse yoghurt
        naturjoghurt, fruchtjoghurt, yaourt, yogur, yogurt, iogurte, yoghurt, jogurt, plain yogurt, greek yogurt, griechischer joghurt, yaourt nature
        """,
        "hardcheese": """
        reibekäse, streukäse, pizzakäse, scheibenkäse, appenzeller, raclette käse, sbrinz, havarti, leerdammer, maasdamer, cheddarkäse, goudakäse, grated cheese, sliced cheese, cheddar slices, swiss cheese, provolone, asiago, emmental râpé, fromage râpé, cantal, queso rallado, formaggio grattugiato, queijo ralado, geraspte kaas, jonge kaas, belegen kaas, oude kaas, ser starty, tarty ser, serem żółtym, żółtym serem, żółty ser, sera żółtego
        butterkäse, schnittkäse, emmental, edamer, edam, gruyère, greyerzer, comté, manchego, parmigiano, parmigiano reggiano, grana padano, pecorino, parmezaan, parmezan, parmesano, parmesão, hard cheese, hard cheeses, cheddar cheese, parmesan cheese, gouda cheese, queso manchego, queijo flamengo, goudse kaas, ser żółty, ser gouda
        """,
        "mozzarella": """
        mozzarellakugel, tomate mozzarella, caprese, insalata caprese, caprese salad, pizza margherita, pizza margarita, margherita pizza, burrata pasteurisiert, frischkäsezubereitung, kräuterfrischkäse, topfen, cream cheese spread, twarogiem, twarogu, twarożek, serek, sernik, biały ser, queso de untar, formaggio fresco spalmabile
        doppelrahmfrischkäse, magerquark, speisequark, fromage frais, fromage blanc, queso crema, requeijão, roomkaas, kwark, twaróg, serek śmietankowy, formaggio spalmabile, queijo creme, mozzarella di bufala
        """,
        "whitefish": "kabeljauw, kabeljauwfilet, kabeljaufilet, dorschfilet, zanderfilet, pangasiusfilet, cod fillet",
        "tofu": """
        tofu saltato, seitan, sojamilch, hafermilch, mandelmilch, mandeldrink, reisdrink, kokosmilch, soy drink, oat drink, almond milk, coconut milk, lait de coco, lait d'avoine, lait d'amande, leche de coco, bebida de avena, latte di cocco, bevanda di avena, leite de coco, bebida de aveia, kokosmelk, haverdrank, mleko kokosowe, napój owsiany
        """,
        "avocado": """
        pesto, basilikumpesto, pesto genovese, pesto rosso, tapenade, mashed avocado, smashed avocado, guacamole dip, avocadocreme, purée d'avocat, oliwkami, oliwek
        olive, avocat, aguacate, abacate, awokado, aceitunas, azeitonas, olijven, oliwki, olives noires, olive nere, zwarte olijven
        """,
        "baked": """
        windbeutel, profiterole, profiteroles, éclair, cream puff
        donauwelle, biskuitroulade, biskuitrolle, biskuit, löffelbiskuit, löffelbiskuits, savoiardi, ladyfingers, lady fingers, boudoirs, bizcochos de soletilla, palitos la reine, lange vingers, biszkopty, biszkopt
        digestive biscuits, digestives, oat cookies, oatcakes, galletas maría, biscuit sec, biscuits secs, hefekloß, hefeklöße, germknödel, schokotorte, bolo de chocolate, torta al cioccolato, tarta de chocolate, gâteau au chocolat, chocoladecake
        gebäck, käsekuchen, cheesecake, marmorkuchen, rührkuchen, eierkuchen, palatschinken, crêpes, crepe, kaiserschmarrn, apfelpfannkuchen, streuselkuchen, streusel, biskuitboden, hefezopf, hefekuchen, hefeteilchen, hefeschnecke, plunder, blätterteig, mürbeteig, mürbeteigboden, strudelteig, kuchenboden, obstkuchen, lebkuchen, printen, spekulatius, butterkekse, vollkornkeks, salzstangen, laugengebäck, laugenstange, laugenbrötchen, berliner, krapfen, dampfnudel, buchteln, brandteig, quicheteig, rosinenschnecke, nussecke
        cookie, apple pie, pie crust, pastry crust, puff pastry, shortcrust pastry, shortbread, gingerbread, banana bread, carrot cake, sponge cake, scones, doughnut, doughnuts, cinnamon roll, cinnamon bun, danish pastry, crumble, apple crumble, brownies, pretzel, pretzels, cracker, yorkshire pudding, french toast
        tarte, tarte aux pommes, tarte aux fruits, pâte brisée, pâte feuilletée, pâte sablée, pain au chocolat, chausson aux pommes, chouquettes, madeleine, madeleines, gâteau au yaourt, petit beurre, petits beurre, sablés, pain d'épices, galette, clafoutis
        churros, magdalena, magdalenas, tarta, galleta, empanada de verduras, roscón, torrijas, hojaldre, bizcochos, torta, torta di mele, ciambella, plumcake, sbrisolona, pandoro, panettone, colomba, pasta frolla, crostate, pan di spagna, cantucci
        pão de queijo, bolo de cenoura, bolo de laranja, massa folhada, rabanadas, bolacha, bolacha maria, queque, queques, folhado
        pannenkoek, pannenkoeken met stroop, appeltaart, appelflap, ontbijtkoek, peperkoek, speculaas, cake, poffertjes, bladerdeeg, stroopwafel, eierkoek, koekje, wafel
        szarlotka, jabłecznik, racuchy, piernik, drożdżówka, naleśnik, naleśnikami, babka, ciastko, ciasto francuskie, ciasto kruche, ciasto drożdżowe, gofr, pączek, pączki, biszkopt, sucharki, faworki
        keks, butterkeks, zwieback, löffelbiskuit, biskuit, waffel, muffin, croissant, brezel, laugenbrezel, hefeteig gebacken, blechkuchen, apfelstrudel, schokokuchen, pfannkuchen, donut
        cookies, biscuit, biscuits, pancake, waffle, scone, brownie, crackers, gâteau, crêpe, crêpes, gaufre, brioche, galletas, bizcocho, tarta de manzana, gofres, biscotti, crostata, cornetto, bolachas, bolo, panquecas, koekjes, pannenkoeken, wafels, beschuit, ciasto, ciastka, naleśniki, gofry, herbatniki
        """,
        "chocolate": """
        schokoladenglasur, schokoglasur, kuvertüre, haselnusscreme, nusscreme, nougatcreme, mandelcreme, chocolate icing
        schoko, schokostreusel, chocolat blanc, chocolate blanco, cioccolato bianco, chocolate branco, witte chocolade, biała czekolada, white chocolate, weiße schokolade, confiture de fraises, mermelada de fresa, marmellata di fragole, confettura, confettura extra, marmellate, doce de morango
        nussnougatcreme, nuss nougat creme, schokocreme, schokosoße, schokoraspel, schokodrops, schokostückchen, blaubeermarmelade, aprikosenmarmelade, fruchtgummi, bonbon, bonbons, karamellbonbon, kuvertüre, kakaoglasur, zuckerguss, chocolate chips, chocolate spread, chocolate sauce, marmalade, apricot jam, raspberry jam, pâte à tartiner, gelée, chocolate con leche, chocolate negro, crema di nocciole, cioccolato fondente, cioccolato al latte, chocolate de leite, compota de morango, hagelslag, chocoladepasta, melkchocolade, pure chocolade, aardbeienjam, dżemem, czekoladą, konfitura, powidła, czekolada mleczna
        zartbitterschokolade, milchschokolade, vollmilchschokolade, nougat, dark chocolate, milk chocolate, chocolat, chocolat noir, chocolat au lait, tablette de chocolat, cioccolato, chocolade, czekolada, konfitüre, marmelade, erdbeermarmelade, jam, strawberry jam, confiture, mermelada, marmellata, geleia, compota, dżem
        """,
        "cocoa": """
        kakaopulver, kakaobutter, kakaomasse, cocoa butter, cocoa powder, cocoa mass, cocoa solids, cacao, beurre de cacao, pâte de cacao, manteca de cacao, burro di cacao, cacau, manteiga de cacau, cacaoboter, cacaopoeder, cacaomassa, tłuszcz kakaowy, miazga kakaowa
        """,
        "honey": """
        blütenhonig, waldhonig, miodem, miodu, ahornhonig
        honig, miel, miele, mel, honing, miód
        """,
        "water": """
        stilles wasser, mineralwasser still, still water, sparkling water, kohlensäure, carbon dioxide, dioxyde de carbone, gaz carbonique, dióxido de carbono, anidride carbonica, koolzuur, dwutlenek węgla
        mineralwasser, leitungswasser, trinkwasser, sparkling water, mineral water, eau, agua, acqua, água, woda, apfelschorle, eiswürfel, ice cubes
        """,
        "juice": """
        limonade, zitronenlimonade, orangenlimonade, lemonade, limonada, limonata, lemoniada
        saft, karottensaft, traubensaft, zitronensaft, limettensaft, tomatensaft, orangensaftkonzentrat, juice, lemon juice, lime juice, jus d'orange, jus de pomme, jus de citron, zumo de naranja, zumo de manzana, zumo de limón, succo d'arancia, succo di mela, succo di limone, sumo de laranja, sumo de maçã, sumo de limão, sinaasappelsap, appelsap, citroensap, sok pomarańczowy, sok jabłkowy, sok z cytryny
        """,
        "broth": """
        gulasz, gulasz wołowy, gemüsegulasch, kartoffelgulasch
        bratensoße, bratensaft, kalbsfond, gemüsefond, hühnerfond, hühnerfrikassee, brühpulver, gemüsebrühpulver, gravy, stock, stock cube, bouillon cube, jus de cuisson, sauce brune, jus de viande, bouillon de volaille, fond de veau, caldo, brodo, brodo di pollo, brodo di carne, jus, vleesjus, kippensoep, rosół, bulionem, zupa jarzynowa, chicken soup
        gemüsebrühe, hühnerbrühe, rinderbrühe, vegetable broth, vegetable stock, chicken broth, chicken stock, bouillon, bouillon de légumes, caldo de verduras, caldo de pollo, brodo vegetale, caldo de legumes, groentebouillon, kippenbouillon, bulion, bulion warzywny
        """,
        "mushrooms": """
        pilz, steinpilze, kräuterseitlinge, shiitakepilze, pfifferling, pilzrahmsoße, button mushrooms, portobello, porcini, champignonsaus, cèpes, girolles, setas, champiñones salteados, funghi porcini, funghi trifolati, cogumelo, paddenstoelen, grzyby, grzybami, grzybowa, grzybowy, pieczarkami, pieczarek
        champignon, pilze, austernpilz, shiitake, champignons de paris, champiñones, funghi, cogumelos, pieczarki
        """,
        "mince": "bolognese sauce, bolognaise, boloñesa, ragù, hackfleischsoße, spaghetti bolognese, lasagne bolognese, lasagne alla bolognese, cottage pie, shepherd's pie",
        "pantry": """
        rohrohrzucker, rohrzucker, vollrohrzucker, kokosblütenzucker, gerinnungsmittel, festigungsmittel, trennmittel, feuchthaltemittel, geliermittel, füllstoff, mehlbehandlungsmittel, schaumverhüter, würze, aromen, raucharoma, buchenholzrauch, natürliche aromen
        leinöl, sonnenblume, sonnenblumen, carnaubawachs, carnauba wax, cire de carnauba, bienenwachs, schellack, lecithin, lecithine, sonnenblumenlecithin, sonnenblumenlecithine, sojalecithin, sojalecithine, rapslecithin, rapslecithine, citrate, citrates, citratos, citrati, acidulante, acidulantes, acidulant, säuerungsmittel, tomatensugo
        mehlbehandlungsmittel, natriumacetate, ascorbinsäure e, himbeeraroma, erdbeeraroma, vanillearoma, natürliches vanillearoma, natürliches himbeeraroma, natürliches zitronenaroma, zitronenaroma, orangenaroma, raucharoma, fruchtsaftkonzentrat, fruchtsaftkonzentrate, invertzuckercreme, gezuckert, gesüßt, schmelzsalz, schmelzsalze, schaummittel, festigungsmittel, säureregulatoren, säuerungsmittel milchsäure, füllstoff, trägerstoff, modifizierte tapiokastärke, tapiokastärke, wachsmaisstärke, high oleic sunflower oil, partially inverted sugar syrup, inverted sugar syrup, inverted sugar, raising agents, flour treatment agent, acidity regulators, thickeners, emulsifiers, antioxidants, firming agent, emulsifying salts, anti caking agent, bulking agent, spices and herbs, syrup, concentrated lemon juice, concentrated apple juice, tapioca starch
        antioxydant, antioxydants, sirop de sucre, jus de citron concentré, jus de pomme concentré, affermissant, agent de traitement de la farine, agent levant, amidon de blé, amidon de pomme de terre, sel iodé, sel de guérande, arôme naturel de vanille, vanille en gousse, extrait de vanille, huile de tournesol oléique, sucre inverti
        aceite de girasol alto oleico, alto oleico, bicarbonato amónico, sódico, amónico, antiaglomerante, antioxidantes, estabilizantes, espesantes, conservadores, colorantes, azúcar invertido, jarabe de azúcar invertido, zumo de limón concentrado, zumo de limón a partir de concentrado, sal yodada, agente de tratamiento de la harina, extracto de vainilla, almidón de trigo, almidón de patata
        tipo, olio di girasole alto oleico, sciroppo di zucchero invertito, succo di limone concentrato, antiossidanti, stabilizzanti, addensanti, conservanti, coloranti, agente di trattamento della farina, antiagglomerante, amido di frumento, fecola di patate, estratto di vaniglia, estratto di malto d'orzo, pectine, lievito di birra, sale marino iodato
        açúcar invertido, xarope de açúcar invertido, sumo de limão concentrado, antioxidantes naturais, estabilizadores, espessantes, corantes, conservantes, reguladores de acidez, antiaglomerante natural, amido de trigo, fécula de batata, extrato de baunilha, pectinas, agente de tratamento da farinha
        invertsuikerstroop, glucose fructosestroop, citroensapconcentraat, geconcentreerd citroensap, antioxidanten, stabilisatoren, verdikkingsmiddelen, kleurstoffen, conserveermiddelen, zuurteregelaars, meelverbeteraar, antiklontermiddel, tarwezetmeel, aardappelzetmeel, vanille extract, pectinen, bietsuiker
        syrop glukozowo fruktozowy, syrop glukozowo, fruktozowy, syrop cukru inwertowanego, syrop, pektyny, przeciwutleniacz, przeciwutleniacze, stabilizatory, substancje zagęszczające, substancje żelujące, substancje konserwujące, regulatory kwasowości, środek do przetwarzania mąki, koncentrat soku cytrynowego, sok cytrynowy z koncentratu, zagęszczony sok cytrynowy, skrobia pszenna, skrobia ziemniaczana, ekstrakt słodowy jęczmienny, ekstrakt z wanilii, kwas l askorbinowy, olej rzepakowy rafinowany
        vinaigrette, balsamicodressing, essig öl dressing, essigdressing, balsamicocreme, currypaste, tomatensoße, tomatensauce, gewürzmischung, paprikagewürz, brathähnchengewürz, gewürzzubereitung, gewürzextrakt, gewürzextrakte, kräuterextrakt, hefeextrakt, chiliflocken, chilischote, speisesalz, salzflocken, zimt und zucker, zimtzucker, vanillinzucker, vanillin, vanillearoma, brauner zucker, kristallzucker, hagelzucker, dekorzucker, weißweinessig, branntweinessig, weinessig, essigessenz, senfsaaten, senfsaat, senfkörner, senfpulver, senfmehl, liebstöckel, liebstöckelwurzel, knoblauchpulver, zwiebelpulver, tomatenpulver, zitronensaftkonzentrat, apfelsaftkonzentrat, karottenkonzentrat, färbendes lebensmittel, färberdistel, piment, nelken, kardamom, anis, lorbeer, wacholderbeeren, safran, sternanis
        modifizierte stärke, modifizierte maisstärke, modifizierte kartoffelstärke, modifizierte, modifiziert, fett, fette, pflanzenfett, pflanzliche fette, pflanzliche öle und fette, raps, palm, kokos, shea, sheafett, sheabutter, sonnenblumen, maiskeimöl, weizenkeimöl, diglyceride von speisefettsäuren, speisefettsäuren, diglyceride, fettsäuren, polyglycerinester, konservierungsstoff, konservierungsstoffe, kaliumsorbat, natriumbenzoat, sorbinsäure, calciumpropionat, milchsäure, äpfelsäure, weinsäure, essigsäure, phosphorsäure, calciumlactat, natriumlactat, natriumacetat, calciumcarbonat, calciumphosphat, calciumchlorid, calciumcitrat, natriumcitrat, natriumcitrate, natriumphosphate, diphosphate, kaliumphosphate, triphosphate, kaliumchlorid, kaliumcarbonat, ammoniumhydrogencarbonat, ammoniumcarbonate, ammoniumcarbonat, natriumcarbonat, natriumbicarbonat, backtriebmittel natron, weinstein, farbstoff, farbstoffe, carotin, carotine, beta carotin, paprikaextrakt, rote bete saftpulver, zuckerkulör, zuckercouleur, curcumin, anthocyane, stabilisator, stabilisatoren, trennmittel, feuchthaltemittel, glycerin, überzugsmittel, bienenwachs, geschmacksverstärker, mononatriumglutamat, geliermittel, agar agar, alginat, gummi arabicum, gellan, tarakernmehl, cellulose, methylcellulose, pektine, süßungsmittel sorbit, fruktose, fructose, glukose, glucose, saccharose, isoglukose, karamellsirup, zuckerrübensirup, zuckerrohrmelasse, melasse, maissirup, invertzucker, reissirup, dattelsirup, milcheiweißerzeugnis, joghurtpulver, mikrobielles lab, lab, säuerungskulturen, hühnereigelbpulver, volleipulver, hühnervolleipulver, eigelbpulver, hühnereiweißpulver, hühnereiweiß, natursauerteig, roggensauerteig, weizensauerteig, rauch, rauchsalz
        niacin, riboflavin, thiamin, pantothensäure, biotin, calcium, kalzium, folat
        spice, spice mix, spice extract, spice extracts, herb extract, herb extracts, yeast extract, garlic powder, onion powder, paprika powder, red pepper flakes, chili flakes, chilli flakes, spirit vinegar, wine vinegar, cider vinegar, apple cider vinegar, white wine vinegar, mustard seeds, mustard seed, mustard flour, tomato sauce, pasta sauce, marinara sauce, tomato puree, ketchup, bbq sauce, barbecue sauce, sweet chili sauce, teriyaki sauce, hoisin sauce, cinnamon sugar, vegetable fat, vegetable fats, palm fat, palm kernel oil, shea butter, peanut oil, corn oil, avocado oil, preservative, preservatives, potassium sorbate, sodium benzoate, calcium propionate, lactic acid, malic acid, tartaric acid, acetic acid, phosphoric acid, calcium carbonate, calcium phosphate, calcium phosphates, tricalcium phosphate, dipotassium phosphate, disodium phosphate, sodium phosphate, potassium phosphate, calcium chloride, sodium citrate, potassium iodide, potassium chloride, ammonium bicarbonate, ammonium carbonates, monocalcium phosphate, disodium diphosphate, sodium carbonate, colour, color, colours, carotenes, beta carotene, annatto, paprika extract, caramel colour, caramel color, stabiliser, stabilizer, stabilisers, stabilizers, gelling agent, glazing agent, humectant, glycerine, glycerol, gellan gum, locust bean gum, acacia gum, gum arabic, cellulose, diglycerides of fatty acids, diglycerides, fatty acids, soluble corn fibre, chicory root fiber, chicory root fibre, oat fibre, fibre, fiber, fructose, glucose, sucrose, high fructose corn syrup, molasses, golden syrup, invert sugar syrup, rice syrup, date syrup, agave syrup, enzymes, rennet, microbial rennet, natural flavours, natural flavors, flavourings, natural flavourings, thiamine, folate, iron phosphate, reduced iron, thiamine mononitrate, niacinamide
        sauce tomate, vinaigre de vin blanc, vinaigre d'alcool, vinaigre de cidre, graines de moutarde, sucre vanillé, sucre glace, sucre roux, sirop d'érable, sirop d'agave, sirop de sucre inverti, sirop de glucose fructose, graisse végétale, graisses végétales, huiles végétales, huile végétale, huile d'arachide, poudres à lever, poudre à lever, carbonates d'ammonium, carbonates de sodium, carbonate d'ammonium, carbonate de sodium, carbonate de calcium, diphosphates, extrait de levure, extrait de malt, extraits d'épices, conservateur, sorbate de potassium, acide lactique, acide ascorbique, colorant, colorants, carotènes, caroténoïdes, stabilisant, gélifiant, gomme de guar, gomme xanthane, gomme de caroube, farine de graines de caroube, carraghénanes, diglycérides d'acides gras, acides gras, fibres, dextrose de maïs, sirop, caramels, émulsifiants, épaississants, correcteurs d'acidité, présure, arômes naturels, ail en poudre, oignon en poudre, curry en poudre, piment, piment doux, herbes de provence, cornichon, cornichons
        cornichon, cornichons, essiggurke, essiggurken, gewürzgurke, gewürzgurken, saure gurken, gherkin, gherkins, pickles, pickled cucumber, pepinillos, cetriolini, pickles de pepino, augurk, augurken, ogórki konserwowe
        vinagreta, vinagre de vino, vinagre de manzana, vinagre de alcohol, azúcar moreno, azúcar glas, azúcar vainillado, sirope de arce, sirope de agave, aceite vegetal, aceites vegetales, grasa vegetal, grasas vegetales, aceite de colza, aceite de oliva virgen, aceite de soja, gasificantes, carbonato de sodio, carbonatos de amonio, bicarbonato sódico, bicarbonato de sodio, extracto de levadura, extracto de malta, extractos de especias, conservador, conservante, sorbato potásico, ácido láctico, ácido ascórbico, antioxidante, colorante, carotenos, estabilizante, gelificante, goma guar, goma xantana, goma garrofín, diglicéridos de ácidos grasos, ácidos grasos, fibra, fructosa, glucosa, jarabe de glucosa y fructosa, melaza, cuajo, aromas, pimentón, ajo en polvo, cebolla en polvo, guindilla, laurel, comino, cúrcuma, canela y azúcar, emulgentes, corrector, acidez, almidones
        aceto di vino, aceto di mele, aceto di alcol, zucchero a velo, zucchero vanigliato, sciroppo d'acero, sciroppo d'agave, olio vegetale, oli vegetali, grassi vegetali, olio di semi di girasole, olio di semi, olio di mais, agenti lievitanti, carbonati di sodio, carbonati di ammonio, bicarbonato di sodio, estratto di lievito, estratto di malto, estratti di spezie, conservante, sorbato di potassio, acido lattico, acido ascorbico, antiossidante, colorante, caroteni, stabilizzante, gelificante, farina di semi di guar, farina di semi di carrube, gomma di guar, gomma di xanthan, digliceridi degli acidi grassi, acidi grassi, fibre, fruttosio, glucosio, destrosio, melassa, caglio, caglio microbico, aromi, aromi naturali, emulsionanti, lecitine di soia, correttori di acidità, peperoncino, alloro, curcuma, capperi, ketchup di pomodoro, lievito di birra, sale iodato
        vinagrete, vinagre de vinho, vinagre de maçã, vinagre de álcool, açúcar em pó, açúcar mascavado, xarope de ácer, xarope de agave, óleo vegetal, óleos vegetais, gordura vegetal, gorduras vegetais, azeite virgem, óleo de colza, óleo de soja, levedantes, carbonatos de sódio, carbonatos de amónio, bicarbonato de sódio, extrato de levedura, extrato de malte, extratos de especiarias, conservante, sorbato de potássio, ácido láctico, ácido lático, ácido cítrico, ácido ascórbico, corante, carotenos, estabilizador, estabilizante, gelificante, goma de guar, goma xantana, farinha de semente de alfarroba, diglicéridos de ácidos gordos, ácidos gordos, fibras, frutose, glucose, melaço, coalho, aromas naturais, emulsionantes, levedura, fermento em pó, alho em pó, cebola em pó, piripíri, louro, cominhos, colorau, sal iodado
        wijnazijn, natuurazijn, appelazijn, mosterdzaad, poedersuiker, vanillesuiker, basterdsuiker, ahornsiroop, stroop, schenkstroop, appelstroop, suikerstroop, agavesiroop, plantaardige olie, plantaardige oliën, plantaardig vet, plantaardige vetten, vetten, natriumcarbonaten, ammoniumcarbonaten, natriumwaterstofcarbonaat, gistextract, moutextracten, kruidenextract, specerijenextract, conserveermiddel, kaliumsorbaat, melkzuur, ascorbinezuur, kleurstof, carotenen, stabilisator, geleermiddel, guarpitmeel, johannesbroodpitmeel, xanthaangom, diglyceriden van vetzuren, vetzuren, vezels, fructose, dextrose, melasse, stremsel, aroma's, natuurlijke aroma's, knoflookpoeder, uienpoeder, kerriepoeder, kerrie, laurier, komijn, kappertjes, pindasaus, kokosvet, gejodeerd zout, emulgatoren, currysaus, tafelzuur
        ocet winny, ocet jabłkowy, ocet spirytusowy, gorczyca, cukier puder, cukier waniliowy, cukier brązowy, cukrem, syrop klonowy, syrop z agawy, olej roślinny, oleje roślinne, tłuszcz roślinny, tłuszcze roślinne, tłuszcz palmowy, substancje spulchniające, węglany sodu, węglany amonu, wodorowęglan sodu, ekstrakt drożdżowy, ekstrakt słodowy, ekstrakty przypraw, substancja konserwująca, sorbinian potasu, kwas mlekowy, kwas askorbinowy, barwnik, barwniki, karoteny, stabilizator, substancja żelująca, guma guar, guma ksantanowa, mączka chleba świętojańskiego, diglicerydy kwasów tłuszczowych, kwasów tłuszczowych, błonnik, fruktoza, glukoza, dekstroza, melasa, podpuszczka, aromaty, naturalne aromaty, emulgatory, czosnek w proszku, cebula w proszku, papryka w proszku, liść laurowy, kurkuma, kminek, kapary, sos pomidorowy, sosem pomidorowym, solą, sól jodowana, oliwą, oliwą z oliwek, przecier pomidorowy, ketchupem
        salz, meersalz, jodsalz, speisesalz, pfeffer, zucker, rohrzucker, puderzucker, vanillezucker, vanille, vanilleextrakt, öl, olivenöl, rapsöl, sonnenblumenöl, kokosöl, kokosfett, palmöl, palmfett, pflanzenöl, pflanzliche öle, pflanzliches fett, sojaöl, sesamöl, essig, apfelessig, balsamico, senf, ketchup, tomatenmark, tomatenketchup, passierte tomaten, sojasoße, sojasauce, currypulver, curry, currysoße, kreuzkümmel, kümmel, kurkuma, paprikapulver, chili, chilipulver, lorbeerblatt, kapern, hefe, backhefe, trockenhefe, sauerteig, backpulver, natron, gelatine, pektin, glukosesirup, glukose fruktose sirup, invertzuckersirup, karamell, ahornsirup, agavendicksaft, traubenzucker, dextrose, maltodextrin, gerstenmalzextrakt, emulgator, lecithin, lecithine, sojalecithin, citronensäure, zitronensäure, säuerungsmittel, säureregulator, ascorbinsäure, antioxidationsmittel, verdickungsmittel, guarkernmehl, johannisbrotkernmehl, xanthan, carrageen, backtriebmittel, natriumcarbonate, natriumhydrogencarbonat, aroma, natürliches aroma, ballaststoffe, inulin
        salt, sea salt, iodised salt, pepper, black pepper, sugar, cane sugar, icing sugar, brown sugar, vanilla, vanilla extract, oil, olive oil, rapeseed oil, canola oil, sunflower oil, coconut oil, palm oil, vegetable oil, vegetable oils, soybean oil, vinegar, balsamic vinegar, mustard, tomato paste, soy sauce, curry powder, cumin, turmeric, chili powder, chilli, yeast, sourdough, baking powder, baking soda, gelatin, pectin, glucose syrup, glucose fructose syrup, corn syrup, caramel, maple syrup, barley malt extract, emulsifier, lecithins, soy lecithin, soya lecithin, citric acid, acidity regulator, ascorbic acid, antioxidant, thickener, guar gum, xanthan gum, carrageenan, raising agent, sodium carbonates, sodium bicarbonate, flavouring, natural flavouring, natural flavour, natural flavor, dietary fibre, spices
        sel, sel de mer, poivre, sucre, sucre de canne, huile, huile d'olive, huile de colza, huile de tournesol, huile de coco, huile de palme, vinaigre, vinaigre balsamique, moutarde, concentré de tomate, sauce soja, levure, levain, poudre à lever, gélatine, pectine, sirop de glucose, émulsifiant, lécithine, lécithines, lécithine de soja, acide citrique, correcteur d'acidité, épaississant, arôme, arôme naturel, épices
        sal, sal marina, pimienta, azúcar, azúcar de caña, aceite, aceite de oliva, aceite de girasol, aceite de coco, aceite de palma, vinagre, vinagre balsámico, mostaza, tomate concentrado, salsa de soja, levadura, masa madre, gelatina, pectina, jarabe de glucosa, emulgente, emulsionante, lecitina, lecitinas, lecitina de soja, ácido cítrico, corrector de acidez, espesante, gasificante, aroma natural, especias, vainilla
        sale, sale marino, pepe, zucchero, zucchero di canna, olio, olio d'oliva, olio di oliva, olio extravergine di oliva, olio extravergine d'oliva, aceite de oliva virgen extra, huile d'olive vierge extra, azeite virgem extra, extra virgin olive oil, olio di girasole, olio di colza, olio di palma, aceto, aceto balsamico, senape, concentrato di pomodoro, salsa di soia, lievito, lievito madre, sciroppo di glucosio, lecitina di soia, acido citrico, correttore di acidità, addensante, aroma naturale, spezie, vaniglia
        sal marinho, pimenta, açúcar, açúcar de cana, óleo, azeite, óleo de girassol, óleo de coco, óleo de palma, vinagre balsâmico, mostarda, molho de soja, fermento, xarope de glucose, lecitina de soja, regulador de acidez, espessante, especiarias, baunilha
        zout, zeezout, peper, suiker, rietsuiker, olie, olijfolie, raapzaadolie, zonnebloemolie, kokosolie, palmolie, azijn, balsamicoazijn, mosterd, tomatenpuree, sojasaus, gist, zuurdesem, bakpoeder, glucosestroop, sojalecithine, citroenzuur, zuurteregelaar, verdikkingsmiddel, rijsmiddel, natuurlijk aroma, specerijen
        sól, sól morska, pieprz, cukier, cukier trzcinowy, olej, oliwa, oliwa z oliwek, olej rzepakowy, olej słonecznikowy, olej kokosowy, olej palmowy, ocet, ocet balsamiczny, musztarda, koncentrat pomidorowy, sos sojowy, drożdże, zakwas, proszek do pieczenia, żelatyna, pektyna, syrop glukozowy, emulgator, lecytyna, lecytyny, lecytyna sojowa, kwas cytrynowy, regulator kwasowości, substancja zagęszczająca, substancja spulchniająca, aromat, aromat naturalny, przyprawy, wanilia
        """
    ]

    // MARK: Beschreibungen und Gerichte

    /// Sagen nichts über den Inhalt. „Roh“, „geräuchert“, „mariniert“, „hausgemacht“ stehen absichtlich nicht hier.
    private static let plain: Set<String> = Set(split("""
    all, allo, aglio e olio, ajillo, al ajillo, alla griglia, alla norma, primavera, boscaiola, jardinera, campesina, estilo, forestière, paysanne, parisienne, bretonne, normande, milanaise, śląskie, śląska, wiejski, wiejska, polskie, polska, domowego, babuni, boerenstijl, oma, wiener art, badisch, bayerisch, schwäbisch, westfälisch, hausfrauenart, jägerart, bauernart, sweet, sour, süß sauer, teriyaki, tikka, masala, korma, madras, cajun, bbq, barbecue
    basquaise, provençale, saisonnier, still, konzentrat, cup, becher, schnitze, portion, portionen, schabowy, bruine, bruin, complètes, complete, madrileño, powder
    mono, gousse, herb, sticks, rings, wedge, chunks, cubes, crumbs, sprig, handful, contain, waniliowy, waniliowa, czekoladowy, czekoladowa, natürliches, natürlich, ungeschwefelt, geschwefelt, konventionell, regional, saisonal, lauwarm, abgekühlt, saftig, luftig, locker, zart, bissfest, al dente
    gefüllt, geschmolzen, zerlassen, gestampft, paniert, geschmort, geröstetes, durchgegart, durchgebraten, durcherhitzt, zerkleinert, gewürfelte, geviertelt, halbiert, entsteint, entkernt, geriebene, cremig, mild, würzig, scharf, pikant, gewürzt, herzhaft, fruchtig, lecker, bunter, klassisch, traditionell, deutsch, italienisch, griechisch, französisch, spanisch, indisch, asiatisch, mexikanisch, thailändisch, türkisch, schwäbisch, bayerisch, einfach, leicht, selbstgebacken, dünn, dick, lang, kurz, passiert, konzentriert, teilentölt, entrahmt, raffiniert, kaltgepresst, nativ, pflanzlich, tierisch, jodiert, löslich, fein, grob, filet, brust, keule, schenkel, flügel, garniert, serviert, belegt, dazu, beilagen, extra, sorte, haltung, freilandhaltung, bodenhaltung, anbau, deutschland, frei, laktosefrei, glutenfrei, zuckerfrei, ofen, pur, sowie, je, nach, bei, an, für, bis, davon, anteil, enthalten, gesamt
    melted, stuffed, mashed, minced, breaded, crushed, smashed, creamy, mild, spicy, savoury, savory, seasoned, homestyle, classic, traditional, italian, greek, french, spanish, mexican, indian, asian, thai, simple, light, thin, thick, topped, served, drizzled, garnished, fillet, breast, thigh, thighs, wings, leg, drumstick, nuggets, nugget, strips, roast, stir fry, stir fried, pan, oven, garden, buddha, overnight, new, baby, garnish, sprinkle, free, gluten, dairy, reduced, enriched, modified, refined, concentrated, soluble, whole grain, iodised, no, added, a, to, for, as, per, contains, big, soft, crunchy, golden, assorted, with skin, skin
    farci, farcie, farcis, fondu, fondue, pané, panée, haché, hachée, écrasé, écrasée, épicé, crémeux, mie, aile, cuisse, filet, blancs, vierge, extra, raffiné, concentré, râpée, râpés, râpées, mixte, mixtes, classique, traditionnel, italien, grec, français, maïzena, entier, entière, entiers, demi, sec, sèche, fourré, garni, garnie, four, poêlé, poêlés, à la, l, d
    relleno, rellenos, rellena, fundido, fundida, empanado, empanada, picado, picada, triturado, rallada, cremoso, suave, picante, clásico, italiano, griego, español, mexicano, pechuga, muslo, alitas, filete, virgen, refinado, modificado, modificada, concentrado, entero, enteros, blancos, negros, rojos, amarilla, salteados, salteadas, asados, asadas, tostados, producto, por, mixtas, ligero, guarnición, trozo, estofado, estofada, estofados, estofadas, vapor
    ripieno, ripieni, ripiene, fuso, fusa, impanato, impanata, tritato, tritata, grattugiata, cremoso, piccante, classico, classica, greco, petto, coscia, ali, filetto, extravergine, raffinato, modificato, concentrato, intero, integrale, bianchi, neri, rossi, gialla, saltati, saltate, arrosti, tostata, miste, misti, leggero, contorno, pezzo, vapore, in umido, padella, casereccio
    recheado, recheada, derretido, derretida, panado, panada, picado, moído, esmagado, cremoso, picante, clássico, italiano, grego, peito, coxa, asas, filé, virgem, refinado, modificado, concentrado, inteiro, inteira, brancos, brancas, pretos, vermelhos, salteada, assados, assadas, cozidas, grelhados, grelhadas, torrados, mista, mistos, leve, acompanhamento, pedaço, vapor, estufado, estufada, estufados, refogado, simples, frita, fritas, frito, fritos
    gevuld, gevulde, gesmolten, gepaneerd, gepaneerde, gehakte, geprakt, geprakte, romig, romige, pittig, pittige, klassiek, italiaans, griekse, indiase, filet, poot, dij, vleugels, geraffineerd, gemodificeerd, geconcentreerd, hele, halve, lichte, luchtig, stuk, stukken, oven, de, in de, uit de, gestoofd, gestoofde, geraspte, gehalveerd, verwarmd, krokant, krokante, extra, bijgerecht
    nadziewany, nadziewana, nadziewane, faszerowany, faszerowana, faszerowane, roztopiony, roztopione, panierowany, panierowana, siekany, siekana, mielony, tłuczone, kremowy, kremowa, pikantny, klasyczny, włoski, grecki, po grecku, filet, pierś, udko, skrzydełka, rafinowany, modyfikowana, cały, cała, całe, lekki, lekka, kawałek, kawałkami, pieczonymi, pieczonym, gotowanym, gotowanymi, smażonym, świeżym, świeżymi, świeżych, z, w, parze, piekarnika, z piekarnika, duszona, tarta, tarte, starty, mieszana, mieszane, ruskie, białą, zielonym
    und, oder, mit, ohne, aus, auf, in, im, von, vom, zum, zur, der, die, das, den, dem, des, ein, eine, etwas, etwa, viel, wenig, klein, groß, ganz, halb, rot, rote, roter, roten, grün, gelb, weiß, schwarz, braun, bunt, orangefarben, frisch, gekocht, gebraten, gebacken, gegart, gedünstet, gedämpft, gegrillt, geröstet, getoastet, gewaschen, geschält, geschnitten, gehackt, gerieben, gewürfelt, püriert, gemahlen, getrocknet, tiefgekühlt, überbacken, warm, heiß, kalt, vegan, vegetarisch, pasteurisiert, bio, natur, gemischt, reif, süß, salzig, knusprig, hell, dunkel, fein, art, stück, scheibe, portion, glas, tasse, dose, packung, beilage, vollkorn, fettarm, ungesüßt, vegane, enthält, zubereitet
    and, or, with, without, of, on, in, from, the, an, some, small, large, whole, half, red, green, yellow, white, black, brown, mixed, fresh, cooked, boiled, fried, baked, steamed, grilled, roasted, toasted, washed, peeled, sliced, chopped, grated, shredded, scrambled, leaves, diced, mashed, ground, dried, frozen, warm, hot, cold, vegan, vegetarian, pasteurised, pasteurized, organic, plain, ripe, sweet, crispy, light, dark, style, piece, pieces, slice, slices, portion, glass, cup, can, side, wholegrain, unsweetened, stir
    et, ou, avec, sans, de, du, des, la, le, les, au, aux, en, un, une, petit, petite, grand, grande, rouge, vert, verte, jaune, blanc, blanche, noir, noire, frais, fraîche, cuit, cuite, cuits, cuites, sauté, sautée, sautés, grillé, grillée, grillés, grillées, rôti, rôtie, rôtis, vapeur, lavé, lavée, lavés, poudre, coupé, râpé, séché, surgelé, chaud, froid, végétarien, végétalien, pasteurisé, bio, nature, mélangé, mûr, doux, tranche, tranches, morceau, morceaux
    con, sin, del, el, los, las, al, una, uno, pequeño, grande, rojo, roja, verde, verdes, amarillo, blanco, blanca, negro, fresco, fresca, frescos, frescas, cocida, cocidos, cocidas, hervido, salteado, salteada, asado, asada, plancha, horno, tostado, tostada, frito, frita, lavado, en polvo, cortado, rallado, seco, mixta, congelado, caliente, frío, vegano, vegana, vegetariano, pasteurizado, pasteurizada, natural, mixto, maduro, dulce, rodaja, rodajas, trozos, ecológico
    senza, di, da, il, lo, gli, alla, alle, agli, ai, allo, nel, piccolo, rosso, rossa, giallo, bianco, bianca, nero, fresche, freschi, cotto, cotta, cotti, cotte, bollito, saltato, arrosto, forno, grigliato, grigliata, grigliati, grigliate, griglia, in polvere, tostato, fritto, fritta, lavato, tagliato, grattugiato, secco, surgelato, mista, caldo, freddo, vegetariano, pastorizzato, naturale, misto, maturo, dolce, fetta, fette, pezzi, biologico
    com, sem, do, dos, das, no, na, um, uma, pequeno, vermelho, vermelha, amarelo, branco, branca, preto, cozido, cozida, cozidos, salteados, assado, assada, forno, grelhado, grelhada, torrado, torrada, lavada, cortada, ralado, congelada, quente, frio, pasteurizada, misto, doce, fatia, fatias, pedaços, biológico
    met, zonder, van, op, uit, het, een, klein, kleine, groot, rode, rood, groen, groene, geel, gele, wit, witte, zwart, vers, verse, gekookt, gekookte, gebakken, geroosterd, geroosterde, gestoomd, gestoomde, gegrild, gegrilde, gewassen, gesneden, geraspt, gedroogd, warme, koud, veganistisch, vegetarisch, gepasteuriseerd, gepasteuriseerde, naturel, gemengd, gemengde, rijp, zoet, plak, plakje, stukjes, biologisch, roergebakken
    lub, bez, na, ze, do, mały, duży, czerwony, czerwona, czerwone, zielony, zielona, zielone, żółty, biały, biała, białe, czarny, czarne, świeży, świeża, świeże, gotowany, gotowana, gotowane, smażony, smażona, smażone, pieczony, pieczona, pieczone, duszony, duszone, grillowany, grillowane, umyte, pokrojone, tarty, suszone, mrożony, ciepły, gorący, zimny, wegański, wegańska, wegetariański, pasteryzowany, pasteryzowane, naturalny, mieszany, dojrzały, słodki, kromka, plasterki, kawałki, ekologiczny
    """))

    /// Gerichte und Zubereitungen, deren Name den Inhalt offen lässt. „Tee“ fehlt absichtlich: Petersilie passt, Petersilientee nicht ohne Weiteres.
    private static let dishes: Set<String> = Set(split("""
    eintopf, topf, bratling, spieß, ofengericht, nudelgericht, reisgericht, nudelauflauf, frühstücksteller, obstteller, gemüseteller, vorspeise, hauptgericht, häppchen, quiche, buddha bowl, hähnchenpfanne
    pie, wrap, burrito, taco, tacos, quesadilla, enchilada, enchiladas, bake, sauce, dip, starter, side dish, main course, curry bowl, noodle soup, sandwiches, toastie
    quiche, tourte, tarte salée, velouté de saison, sauce, plat principal, entrée, accompagnement, croque monsieur, croque, paella, tapas, crema, puré, cazuela, salteado, guarnición, bocadillo, sándwich, empanadillas
    primo, secondo, panino, tramezzino, torta salata, crema, vellutata del giorno, sformato, sandes, sanduíche, sande, creme, empada, açorda, ensopado
    ovenschotel, tosti, stoofpot, curryschotel, tussendoortje, bijgerecht, pierogi, zapiekanka, gołąbki, krokiety, surówki, przekąska, danie główne
    teller, bowl, schale, gericht, speise, mahlzeit, essen, frühstück, mittagessen, abendessen, abendbrot, brotzeit, snack, imbiss, pfanne, suppe, salat, soße, sosse, sauce, auflauf, pizza, burger, sandwich, lasagne, risotto, dip, dressing, füllung, belag, topping, aufstrich, creme, dessert, nachtisch, eis, getränk, riegel, gewürz, gewürze, gebäck, teig, platte, menü, belegtes
    plate, dish, meal, breakfast, lunch, dinner, soup, salad, filling, spread, ice, drink, bar, seasoning, pastry, platter, menu, stew, casserole
    assiette, plat, repas, petit déjeuner, déjeuner, dîner, soupe, salade, garniture, poêlée, gratin, glace, boisson
    plato, comida, desayuno, cena, sopa, ensalada, relleno, postre, helado, bebida, guiso
    piatto, pasto, colazione, pranzo, cena, zuppa, minestra, insalata, salsa, ripieno, dolce, gelato, bevanda
    prato, refeição, pequeno almoço, almoço, jantar, salada, molho, recheio, sobremesa, gelado
    bord, gerecht, maaltijd, ontbijt, middageten, avondeten, soep, salade, saus, vulling, toetje, ijs, drankje
    talerz, danie, posiłek, śniadanie, obiad, kolacja, zupa, sałatka, sos, nadzienie, deser, lody, napój
    """))

    /// Vitamine und Mineralstoffe als Zutat (Mehl, Cornflakes, Haferdrink). Als Name des Ganzen sind sie ein Mittel, siehe `Remedies`.
    private static let nutrients: Set<String> = Set(split("""
    vitamin, vitamine, vitamins, vitamines, vitaminas, vitamina, vitaminen, witaminy, witamina, eisen, iron, fer, hierro, ferro, ijzer, żelazo, zink, zinc, cynk, magnesium, magnésium, magnesio, magnésio, magnez, calcium, kalzium, calcio, cálcio, wapń
    folsäure, folic acid, acide folique, ácido fólico, acido folico, foliumzuur, kwas foliowy, folat, folate, niacin, niacine, niacina, niacyna, riboflavin, riboflavine, riboflavina, ryboflawina, thiamin, thiamine, tiamina, tiamine, jod, iodine, iode, yodo, iodio, iodo, jodid, kaliumjodid, kaliumjodat, iodide, iodure
    potassium, sodium, phosphate, phosphates, carbonate, carbonates, ammonium, sulfat, sulfate, eisenpulver, eisenphosphat, taurin, taurine, taurina, tauryna
    """))

    private static let labelWords: Set<String> = Set(split("""
    muskatnuss, muskat, i, tr, traces, konzentraten, agent, agents, regulator, regulators
    allergene, allergens, allergènes, alérgenos, allergeni, spuren, trace, gewichtsprozent, vol, min, mindestgehalt, nährwerte, produit, product, produkt, erzeugnis, prodotto, produto, moins, almeno, pelo, menos, minstens, origin, origine, herkunft, landwirtschaft, non, kann, may, enriched
    zutaten, zutat, ingredients, ingrédients, ingredientes, ingredienti, ingrediënten, składniki, enthält, contains, contient, contiene, contém, bevat, zawiera, kakao, mindestens, minimum, davon, g, kg, ml, mg, wasser, aus, eu, nicht
    """))
}
