import Foundation

/// Liest Namen von Zutaten und Gerichten genauer als eine reine Wortsuche: zerlegt sie in Teile („Bier und Rum“),
/// erkennt „alkoholfrei“, „0,0 %“ und Essig und weiß, wann ein Reizwort etwas anderes meint (Cocktailtomate, Rote-Bete-Carpaccio).
/// Eine Ausnahme gilt immer nur für den Teil, in dem sie steht: „Alkoholfreies Bier und Rum“ bleibt Alkohol.
enum FoodText {
    static func has(_ text: String, _ pattern: String) -> Bool {
        guard let regex = regex(pattern) else { return false }
        return regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) != nil
    }

    /// Die Muster sind lang und werden je Name dutzendfach gebraucht: nur einmal übersetzen.
    private static let regexes = NSCache<NSString, NSRegularExpression>()
    private static func regex(_ pattern: String) -> NSRegularExpression? {
        if let known = regexes.object(forKey: pattern as NSString) { return known }
        guard let made = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            assertionFailure("Muster ungültig: \(pattern)")
            return nil
        }
        regexes.setObject(made, forKey: pattern as NSString)
        return made
    }

    static func words(_ text: String) -> [String] {
        text.lowercased().components(separatedBy: CharacterSet.letters.inverted).filter { !$0.isEmpty }
    }

    private static let marks = [", ", ";", "/", "+", "&", "(", ")", "[", "]", " - ", " – ", ": "]
    private static let joiners = [" und ", " mit ", " and ", " with ", " et ", " avec ", " y ", " con ", " e ", " com ", " en ", " met ", " i "]

    /// Teile eines Namens, klein geschrieben. Steht „alkoholfrei“ oder „0,0 %“ allein in einem Teil, gehört es zum Nachbarn
    /// („Bier (alkoholfrei)“, „Bier, 0,0 %“).
    static func parts(_ text: String) -> [String] {
        let segments = split([text.lowercased()], marks)
        var merged: [String] = []
        var waiting = ""
        for segment in segments {
            if isOnlyMarker(segment) {
                if merged.isEmpty { waiting += segment + " " } else { merged[merged.count - 1] += " " + segment }
            } else {
                merged.append(waiting + segment)
                waiting = ""
            }
        }
        if !waiting.isEmpty { merged.append(waiting) }
        return split(merged, joiners)
    }

    private static func split(_ texts: [String], _ separators: [String]) -> [String] {
        var out = texts
        for separator in separators { out = out.flatMap { $0.components(separatedBy: separator) } }
        return out.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    // MARK: Alkoholfrei

    private static let freePattern = "alkoholfrei|alcohol[- ]?free|non[- ]?alcoholic|ohne alkohol|without alcohol|sans alcool|sin alcohol"
        + "|analcolic|senza alcol|sem álcool|alcoholvrij|zonder alcohol|bezalkoholow|bez alkoholu"
    private static let notFreePattern = "(?<!\\p{L})(nicht|not|pas|no es|non è|não é|niet|nie jest)\\s+(\(freePattern))"
    /// „0,0 %“, „0.0“, „0,00 % vol“, aber nicht „0,05 %“ und nicht „0,0 g Zucker“.
    private static let zeroPattern = "(?<![0-9.,])0[.,]0+(?![0-9.,]*[1-9])(?!\\s*(g|mg|ml|kcal|kj)(?!\\p{L}))"
    /// „0,0 % Zucker“ sagt nichts über Alkohol.
    private static let otherZero = "zucker|sugar|sucre|azúcar|zuccher|açúcar|suiker|cukr|fett|grasa|gordura|grass[io]|matière|tłuszcz|(?<!\\p{L})(fat|vet)(?!\\p{L})"

    static func saysAlcoholFree(_ part: String) -> Bool { has(part, freePattern) && !has(part, notFreePattern) }
    static func saysZeroPercent(_ part: String) -> Bool { has(part, zeroPattern) && !has(part, otherZero) }

    private static func isOnlyMarker(_ segment: String) -> Bool {
        // „Hähnchen, durchgegart“
        if saysDone(segment), words(segment.replacingOccurrences(of: done, with: " ", options: .regularExpression)).isEmpty { return true }
        guard saysAlcoholFree(segment) || saysZeroPercent(segment) else { return false }
        let rest = segment.replacingOccurrences(of: freePattern, with: " ", options: .regularExpression)
        return words(rest).allSatisfy { ["alk", "alc", "vol", "er", "es", "e", "en", "a", "o", "e", "te", "we", "ca", "co"].contains($0) }
    }

    // MARK: Roh

    private static let rawWord = "(?<!\\p{L})(roh(e[nrsm]?)?|raw|uncooked|crus?|crues?|crud[oaie]s?|cruas?|rauwe?|surow(y|a|e|ą|ego|ych))(?!\\p{L})"
    static func saysRaw(_ part: String) -> Bool { has(part, rawWord) }

    /// Wörter in einem Namen, bei denen die Zubereitung selbst das Risiko sein kann.
    static func soundsRisky(_ name: String) -> Bool {
        saysRaw(name) || words(name).contains(where: KnownFoods.touchesRisk) || has(name, "(?<!\\p{L})(bier|räucher|rillette|brandade|faux gras|tarama|pâté|pate(?!\\p{L}))|(?<!\\p{L})di mare(?!\\p{L})|geräuchert|(?<!\\p{L})(smoked|cured|raw|rare|unpasteuri[sz]ed|home ?made|fermented)|fumé|ahumad|affumicat|fumad|defumad|gerookt|wędzon|marin|gebeizt|gravad|graved|hausgemacht|selbst ?gemacht"
            + "|(?<!\\p{L})(maison|caser[oa]s?|caseir[oa]s?|domow\\p{L}*)(?!\\p{L})|fatt[oa] in casa|zelfgemaakt|fermentiert|fermenté|rosa|medium|tee(?!\\p{L})|(?<!\\p{L})(tea|thé|té|tè|chá|thee|herbat\\p{L}*|tisane|infusi\\p{L}*|elixier|tinktur|tropfen|drops)(?!\\p{L})")
    }

    // MARK: Ausnahmen je Eintrag der Tabelle

    private static let start = "(?<!\\p{L})"
    private static let vegan = "\(start)(vegan|vegán|végan|végétalien|wegań)"
    private static let vegetarian = "\(start)(vegetar|végétar|wegetar|veggie)"
    private static let negated = "\(start)(nicht|not|non|no|pas|não|niet|nie)\\s+(vegan|vegán|végan|végétalien|wegań|vegetar|végétar|wegetar)"

    /// Pflanzen, aus denen man Tatar und Carpaccio macht (Wortstämme, alle Sprachen der App).
    private static let plants = "bete|beete|rande|beet|betterave|remolacha|barbabietol|beterraba|bieten|biet|burak"
        + "|zucchini|zucchin|courgette|calabac|cukini|tomat|pomodor|pomidor|avocado|avocat|aguacate|abacate|awokado|ananas|piña|pineapple|abacaxi"
        + "|gurke|cucumber|concombre|pepino|cetriol|komkommer|ogór|kohlrabi|kalarep|sellerie|celeri|céleri|selder|champignon|pilz|mushroom|funghi|setas"
        + "|cogumel|karotte|möhre|carrot|carotte|zanahoria|carot|cenoura|wortel|marchew|orange|naranja|aranci|laranja|sinaasappel|pomarańcz|melon|sandía"
        + "|anguria|mango|erdbeer|strawberr|fraise|fresa|fragol|morango|aardbei|truskawk|apfel|äpfel|apple|pomme|manzana|maçã|jabłk|birne|pear|poire"
        + "|aubergine|eggplant|melanzan|berenjena|berinjela|bakłażan|kürbis|pumpkin|calabaza|zucca|abóbora|pompoen|dyni|fenchel|fennel|fenouil|hinojo"
        + "|finocchi|funcho|venkel|radieschen|rettich|radish|gemüse|vegetable|légume|verdura|groente|warzyw|tofu|seitan|linse|lentil|obst|frucht|frücht|fruit|frut|owoc"
    /// Fleisch, Fisch, Ei: Dann ist es keine reine Pflanzen-Speise.
    private static let animals = "rind|beef|bœuf|boeuf|buey|ternera|manzo|bovin|vaca|rund|wołow|kalb|veal|veau|vitell|vitela|kalf|cielęc|schwein|pork|porc|cerdo|maiale"
        + "|varken|wieprz|fleisch|meat|viande|carne|vlees|mięs|filet|fisch|fish|poisson|pescad|pesce|peixe|(?<!\\p{L})vis|ryb|lachs|salmon|saumon|salmón|salmão|zalm"
        + "|łosoś|thun|tuna|thon|atún|tonno|atum|tonijn|tuńczyk|garnel|shrimp|jakobsmuschel|scallop|hirsch|reh|venison|(?<!\\p{L})ei(er|gelb)?(?!\\p{L})|egg"
    private static let rawStyle = "(tatar|tartare?|carpaccio)"
    private static let of = "(?:\\s+(?:de|di|da|do|of|van|von|vom|aus|z|ze|la|el|al|alla|à|del|della)|\\s+d['’])*"

    /// Mayonnaise mit Kräutern, kein rohes Fleisch: Danach fragt der Eintrag `mayo` („aus dem Glas?“).
    private static let tartareSauce = "sauce\\s+tartare?|tartare?[\\s-]*(sauce|soße|sosse|saus)|tatar(en)?[\\s-]*(sauce|soße|sosse|saus)|tartaarsaus|salsa\\s+t[aá]rtar|molho\\s+t[aá]rtar|sos\\s+tatarski"

    static func isTartareSauce(_ part: String) -> Bool { has(part, tartareSauce) }

    /// Pflanzlicher „Käse“ in allen Sprachen, auch „Camembert végétal“.
    private static let plantBased = "\(vegan)|\(start)(pflanzlich|végétal|vegetal|plantaardig|roślinn|plant[- ]based)"
    private static let cheeseWord = "käse|cheese|fromage|queso|formaggio|queijo|kaas|\(start)ser(em|a)?(?!\\p{L})|camembert|\(start)brie|feta|harzer|gorgonzola|roquefort|mozzarella|ricotta|gouda|cheddar|parmesan|parmigiano|blauschimmel|limburger|münster|halloumi"
    static func isVeganCheese(_ part: String) -> Bool { ["veg", "vég", "weg", "pflanz", "plant", "rośl"].contains(where: part.contains) && has(part, plantBased) && !has(part, negated) && has(part, cheeseWord) }

    /// Tee und Aufguss, auch als Mischung („Kräutertee“, „Tisane“). „Teewurst“ gehört nicht dazu.
    static func isTea(_ text: String) -> Bool {
        has(text, "tee(?!\\p{L})|teebeutel|teemischung|kräuteraufguss|(?<!\\p{L})(teas?|thés?|tés?|tè|chás?|thee|herbat\\p{L}*|tisan\\p{L}*|infusi[oó]n\\p{L}*|infus[iã]\\p{L}*|napar\\p{L}*)(?!\\p{L})|kruidenthee|venkelthee")
    }

    /// Obst, das man fertig geschnitten kauft und roh isst. Bananen und Zitronenscheiben sind immer selbst geschnitten.
    private static let cutFruit = "mel[oó]n|melão|melões|meloen|cantaloup|pastèque|sandía|anguria|melancia|arbuz|mango|manga|ananas|pineapple|piña|abacaxi|papaya|papaja|kiwi|(?<!\\p{L})(apfel|äpfel|apple|pomme(?!s? de terre)|manzana|mela(?!\\p{L})|mele(?!\\p{L})|maçã|appel|jabłk)"
        + "|birne|(?<!\\p{L})pears?|poire|(?<!\\p{L})peras?|pfirsich|peach|pêche|erdbeer|strawberr|fraise|fresa|fragol|morango|aardbei|truskaw|(?<!\\p{L})(obst|früchte|fruits?|frutas?|frutta|owoc\\p{L}*)"
    private static let cutWord = "(fertig ?)?geschnitten\\p{L}*|spieße?|bällchen|kugeln|platten?|teller|platter|skewers?|kebabs?|balls|spies(je|jes|en)?|schaal gesneden|vorgeschnitten\\p{L}*|stücke?n?|stückchen|würfeln?|scheiben|spalten|schnitze|becher|cups?|cut|pre-cut|sliced|slices|chunks|cubes|diced|pieces|coupée?s?|découpée?s?|morceaux|tranches|cortad\\p{L}*|trozos|rodajas|tagliat\\p{L}*|pezzi|fette"
        + "|pedaços|fatias|fatiad\\p{L}*|gesneden|stukjes|blokjes|plakjes|krojon\\p{L}*|pokrojon\\p{L}*|kawałk\\p{L}*|plastr\\p{L}*"
    /// „Brochette de fruits“, „Spiedini di frutta“: Die Form steht vor dem Obst.
    private static let cutServing = "brochettes?|plateau|billes|brochetas?|bandejas?|bolitas|spiedin[oi]|vassoio|palline|espetadas?|travessa|bolinhas|szaszłyk\\p{L}*|kulki|patera|półmisek"
    private static let cutStems = ["spieß", "bällchen", "kugeln", "platte", "teller", "skewer", "kebab", "balls", "spies", "schaal", "brochet", "plateau", "billes", "bandeja", "bolitas", "spiedin", "vassoio", "palline", "espetada", "travessa", "bolinhas", "szaszłyk", "kulki", "patera", "półmisek",
                                   "schnitt", "stück", "würfel", "scheib", "spalten", "schnitze", "becher", "cup", "cut", "slice", "chunk", "cube", "dice", "piece", "coup", "morceau", "tranche", "cortad", "trozo", "rodaja",
                                   "tagliat", "pezzi", "fette", "pedaço", "fatia", "gesneden", "stukje", "blokje", "plakje", "kroj", "kawał", "plastr"]
    private static let keptFruit = "getrocknet|gedörrt|trocken|dried|séch|sec[oa]?s?(?!\\p{L})|gedroogd|suszon|gekocht|gebacken|gedünstet|gebraten|cooked|baked|stewed|cuit|cocid|cott|asad|cozid|dose|konserve|canned|tinned|en conserve|almíbar|sciroppat|em calda|in blik|kuchen|cake|torte|tarte|kompott|compote|mus(?!\\p{L})|tiefkühl|frozen|selbst geschnitten|joghurt|yogurt|yaourt"

    /// „Melonenstücke“, „Mango geschnitten“, „Fruit cup“: wie geschnittenes Obst, mit derselben Frage.
    static func isCutFruit(_ text: String) -> Bool {
        // Schnell vorab: Das hier läuft beim Zeichnen oft.
        let lower = text.lowercased()
        guard cutStems.contains(where: lower.contains), !has(text, keptFruit) else { return false }
        return has(text, "(\(cutFruit))\\p{L}*?[\\s,(-]*((in|en|a|em|w|i)\\s+)?(\(cutWord))(?!\\p{L})") || has(text, "(?<!\\p{L})(\(cutWord)|\(cutServing))\\s+((of|de|di|z)\\s+)?(\(cutFruit))")
    }

    // MARK: Fertig gekauft: to go, Beutel, Buffet, Theke, vorgeschnitten

    private static let end = "(?!\\p{L})"
    /// Aus dem Beutel oder schon geschnitten.
    private static let packed = "beuteln?|tüten?|packung(en)?|verpackt\\p{L}*|abgepackt\\p{L}*|vorgeschnitten\\p{L}*|fertig[- ]?geschnitten\\p{L}*|bags?|bagged|pre-?packed|(pre|ready)[- ]?(cut|sliced|chopped)|sachets?|(pré|déjà |toute? )(dé)?coupé?e?s?|bolsas?|(ya |pre-?)cortad\\p{L}*"
        + "|bust[ae]|sacchett[oi]|(già |pre-?)tagliat\\p{L}*|pacotes?|sacos?|(já |pré-?)cortad\\p{L}*|zak(je|jes|ken)?|voorgesneden|voorverpakt\\p{L}*|toreb\\p{L}*|paczk\\p{L}*|krojon\\p{L}*"
    /// Offen angeboten oder zum Mitnehmen.
    private static let counter = "to[- ]go|zum mitnehmen|(\\p{L}+-?)?b[uü]ff?ett?s?|(käse|frisch|kühl|feinkost|bedien)?theken?|salatbar|imbiss|kühlregal|take[- ]?(away|out)|(on the|grab (and|&)) go|counter|deli|(salad|sallad)[- ]?bar|ready[- ]to[- ]eat|à emporter|(rayon )?traiteur|bar à salades|prête?s? à manger"
        + "|para llevar|bufés?|mostrador|barra de ensaladas|list[ao]s? para (comer|llevar)|da asporto|da portare via|(dal|al|del) banco( frigo)?|pront[aeio]|para levar|bufetes?|bufê|balcão|om mee te nemen|meeneem\\p{L}*|toonbank|saladebar|kant[- ]en[- ]klaar"
        + "|na wynos|bufet\\p{L}*|(z |na )?lad[ayz]ie|z lady|baru? sałatkow\\p{L}*|gotow\\p{L}* do jedzenia"
    private static let shopWay = "\(start)(\(packed)|\(counter))\(end)"
    /// Zusammengeschrieben: „Beutelsalat“, „Salattheke“.
    private static let shopSalad = "\(start)((beutel|tüten|fertig)salat|salat(beutel|tüte))\(end)"
    private static let shopCounter = "\(start)((theken|büf+ett?|buf+ett?)salat|snack[- ]?sala[td]|salat(theke|bar|buf+ett?|büf+ett?)|obst(theke|buf+ett?|büf+ett?))\(end)"
    private static let leaves = "baby[- ]?(spinat|spinach|leaf|leaves)|radicchio|(?<!\\p{L})iceberg|(?<!\\p{L})romaine|lollo ros|mesclun|misticanza|can[oó]nigos|ruccola|salat|salad|sallad|insalat|ensalad|sałat|\(start)((veld|ijsberg|krop|boter|snij|pluk|bind)?sla|rucola|rocket|arugula|roquette|rúcula|rukola|laitue|mâche|lechuga|lattuga|alface|lettuce|roszponka)\(end)"
    private static let cutLeaves = "\(start)(geschnitten\\p{L}*|shredded|cut|sliced|chopped|coupée?s?|cortad[ao]s?|tagliat[aeo]|gesneden|(po)?krojon\\p{L}*)\(end)"
    private static let mixedSalad = "obst|frucht|frücht|fruit|fruta|frutta|owoc"
    /// Roh gegessenes Obst und Gemüse ohne Sorte.
    private static let rawProduce = "\(start)(obst|früchten?|fruits?|frutas?|frutta|owoc(e|ów)?|rohkost|gemüse(sticks?|streifen|stifte)?|crudités|crudites|légumes crus|verdur[ae]s?|veg(etables?|gies?|etable sticks|gie sticks)?|legumes( crus)?|groenten?|rauwkost|warzyw[ay]?|surów\\p{L}*)\(end)"

    private static let madeOfFruit = "saft|juice|\(start)(jus|zumo|succo|suco|sumo|sap|sok|gelato|helado|glace|lody|ijs)\(end)|smoothie|sorbet|eis\(end)|ice cream|marmelade|marmellata|mermelada|konfitüre|confiture|\(start)jam\(end)|dżem"

    private static let shopFood = "\(leaves)|\(mixedSalad)|\(rawProduce)|\(cutFruit)"

    enum Shop { case bag, counter, fruit }
    /// Salat, Obst oder Rohkost „to go“, aus dem Beutel, vom Buffet, von der Theke oder vorgeschnitten: Die Verpackung ist hier die
    /// Gefahr (Listerien) und nie eine harmlose Beschreibung.
    static func shop(_ whole: String) -> Shop? {
        let text = withoutPackedTopping(whole)
        // Schnell vorab: ohne Salat, Obst oder Rohkost im Text gibt es nichts zu fragen.
        guard has(text, shopFood) else { return nil }
        if has(text, shopSalad) { return .bag }
        guard has(text, shopWay) || has(text, shopCounter) else {
            // „Geschnittener Salat“, „shredded lettuce“: Wer hat geschnitten?
            return has(text, leaves) && !has(text, mixedSalad) && has(text, cutLeaves) ? .counter : nil
        }
        if has(text, leaves), !has(text, mixedSalad) { return has(text, "\(start)(\(packed))\(end)") ? .bag : .counter }
        // Saft, Kuchen oder Eis von der Theke ist kein geschnittenes Obst: Das Wort bleibt dort unbekannt.
        guard !has(text, keptFruit), !has(text, madeOfFruit) else { return nil }
        if has(text, rawProduce) || has(text, shopCounter) || has(text, mixedSalad + "salat") { return .fruit }
        // Äpfel oder Birnen im Beutel sind ganz.
        let isWhole = has(text, "apfel|äpfel|apple|pomme|manzana|\(start)mel[ae]\(end)|maçã|appel|jabłk|birne|pear|poire|pera|pfirsich|peach|pêche|kiwi")
        return has(text, "(\(cutFruit))\\p{L}{0,3}\(end)") && !(isWhole && !has(text, "\(start)(\(counter))\(end)")) ? .fruit : nil
    }
    /// Was abgepackt auf den Teller gestreut wird. Nur ausgeschriebene Wörter: „Nusssalat“ ist ein Salat.
    private static let toppings = "croutons?|croûtons?|crostini|picatostes|crutones|grzanki|grzankami|kerne[n]?|(sonnenblumen|kürbis|pinien)kerne[n]?|(wal)?nüsse[n]?|nuts|seeds|noix|graines|nueces|semillas|noci|semi|nozes|sementes|noten|pitten|zaden|orzechy|orzechami|pestki|pestkami|röstzwiebeln"
    private static let toppingStems = ["crout", "croût", "crost", "picatost", "crutone", "grzank", "kern", "nüss", "nuts", "seeds", "noix", "graines", "nueces", "semillas", "noci", "semi", "nozes", "sementes", "noten", "pitten", "zaden", "orzech", "pestk", "röstzwiebel"]
    private static let toppingPacked = "\(start)(\(toppings))\\s+((aus|vom) (der |dem |einer |einem )?|from (a |the )?|de |du |d['’]un |do |da |dalla |z |ze |uit (de |een )?)(\(packed))\(end)"
    private static let packedTopping = "\(start)(abgepackt\\p{L}*|verpackt\\p{L}*|pre-?packed|bagged|packaged)\\s+(\(toppings))\(end)"

    private static let moreLeaves = "spinat|spinach|épinard|espinaca|spinaci|espinafre|spinazie|szpinak|mangold|endiv|escarol|scarol|chicor|cykori|radicchio|valerian|songino|can[oó]nigo|mesclun|misticanza|iceberg|batavia|berros|agrião|kresse|cress|grünkohl|(?<!\\p{L})kale(?!\\p{L})|romana|romaine|cogollo|lollo|ruccola|roszponk|rukol"

    private static func hasPackedTopping(_ text: String) -> Bool {
        let lower = text.lowercased()
        return toppingStems.contains(where: lower.contains) && (has(text, toppingPacked) || has(text, packedTopping))
    }

    /// „Feldsalat mit Kernen aus dem Beutel“: Kommt nur die Zugabe aus der Packung oder der ganze Salat? Das sagt der Name nicht,
    /// also fragt die Tabelle immer. „In der Packung“, „in a bag“, „en bolsa“, „in busta“ meinen das Ganze, ebenso ein Komma dazwischen.
    static func asksAboutTopping(_ text: String) -> Bool {
        guard !has(text, mixedSalad) else { return false }
        if hasPackedTopping(text) { return has(text, "\(leaves)|\(moreLeaves)") }
        // „Spinat mit Croutons in der Packung“: Spinat allein kann gekocht sein und ist deshalb nicht rot, gefragt wird trotzdem.
        let lower = text.lowercased()
        return toppingStems.contains(where: lower.contains) && has(text, moreLeaves) && has(text, "\(start)(\(toppings))\(end)") && has(text, "\(start)(\(packed))\(end)")
    }

    /// Streicht die Packung nur, wo danach gefragt wird, oder wenn die Zugabe allein dasteht („Croutons aus der Packung“).
    /// Überall sonst („Melone mit Nüssen aus dem Beutel“) gilt sie weiter für das Ganze.
    /// `plain` setzt statt der Zugabe ein Wort ein, das die Tabelle in jeder Sprache kennt.
    static func withoutPackedTopping(_ text: String, plain: String? = nil) -> String {
        guard hasPackedTopping(text), asksAboutTopping(text) || has(text, "^\\s*(\(toppingPacked)|\(packedTopping))\\s*$") else { return text }
        return text.replacingOccurrences(of: toppingPacked, with: plain ?? "$1", options: [.regularExpression, .caseInsensitive])
            .replacingOccurrences(of: packedTopping, with: plain ?? "$2", options: [.regularExpression, .caseInsensitive])
    }

    private static let homemade = "(selbst[- ]?(gemacht|geschnippelt)\\p{L}*|home-?made|fait maison|maison|caser[oa]|fatt[oa] in casa|caseir[oa]|zelfgemaakte?|domow[ay])"
    private static let fruitDish = "(obstsalat|obstteller|fruchtsalat|fruit salad|salade de fruits|ensalada de frutas?|macedonia( di frutta)?|salada de fruta|fruitsalade|sałatka owocowa)"
    /// Obst auf Teller, Platte oder in der Schale ist meist geschnitten. „Fruits de mer“ und Trockenobst gehören nicht dazu.
    private static let fruitPlate = "\(start)((obst|frucht|früchte)[- ]?(teller|platten?|schalen?|schüssel|brett|bowls?)|(teller|platte|schale|schüssel) (mit )?(frische[nm] )?(obst|früchten?)|fruits?[- ]?(plate|platter|bowl|tray|board)s?|(plate|platter|bowl|tray) (of|with) (fresh )?fruits?"
        + "|fruit[- ]?(schaal|schalen|schaaltje|bord|bordje|borden|schotel|schotels|plank|plankje)|(bord|schaal) (met )?fruit|(assiette|plateau|coupe|corbeille|bol|planche) (de|aux) fruits?(?! (de mer|secs?|séchés?|confits?))"
        + "|(plato|fuente|bandeja|bol|cuenco|tabla) (de|con) frutas?(?! (seca|deshidratada))|(piatto|vassoio|tagliere|ciotola|coppa) (di|con) frutta(?! secca)|(prato|travessa|bandeja|taça|tábua|tigela) (de|com) frutas?(?! seca)"
        + "|(talerz|patera|półmisek|miska|misa|deska) ((z )?owoc(ów|ami)|owocow[aey]))\(end)"

    /// Fragt immer „selbst frisch geschnitten?“, auch neben Bananen, Kuchen oder Joghurt.
    static func isFruitPlate(_ text: String) -> Bool {
        let lower = text.lowercased()
        return ["obst", "frucht", "frücht", "fruit", "frut", "owoc"].contains(where: lower.contains) && has(text, fruitPlate)
    }

    /// „Obstteller“, „selbst gemachter Obstsalat“: Teller und Handarbeit sagen nichts Neues. Ob selbst geschnitten, fragt schon der Eintrag.
    static func withoutFruitServing(_ text: String) -> String {
        // Schnell vorab: Das hier läuft beim Zeichnen oft.
        let lower = text.lowercased()
        guard ["obst", "frucht", "frücht", "fruit", "frut", "macedonia", "owoc"].contains(where: lower.contains) else { return text }
        return text.replacingOccurrences(of: fruitPlate, with: "obstsalat", options: [.regularExpression, .caseInsensitive])
            .replacingOccurrences(of: "\(start)\(homemade)\\s+\(fruitDish)\(end)", with: "$3", options: [.regularExpression, .caseInsensitive])
            .replacingOccurrences(of: "\(start)\(fruitDish)\\s+\(homemade)\(end)", with: "$1", options: [.regularExpression, .caseInsensitive])
    }

    /// Derselbe Name ohne „to go“, „aus dem Beutel“: Danach fragt schon der Eintrag der Tabelle, das Wort ist damit nicht unbekannt.
    static func withoutShopWords(_ text: String) -> String {
        var out = text
        for (pattern, plain) in [("\(start)(sall?ad[- ]?bar|saladebar|bar à salades)\(end)", "salat"), (shopSalad, "salat"), (shopCounter, "salat"), (shopWay, " ")] {
            out = out.replacingOccurrences(of: pattern, with: plain, options: [.regularExpression, .caseInsensitive])
        }
        return out
    }

    /// „Brochette de fruits“ ohne die Form: Nach dem Obst fragt schon der Eintrag.
    static func withoutServing(_ text: String) -> String {
        text.replacingOccurrences(of: "\(start)(\(cutServing)|skewers?|spies(je|jes)?)\(end)", with: " ", options: [.regularExpression, .caseInsensitive])
    }

    // MARK: Roher Teig, unreife Papaya, Fenchel

    private static let sweets = "(?<!flamm)(?<!zwiebel)kuchen|waffel|gebäck|torten?|brownies?|keks|kekse|plätzchen|muffins?|cookies?|rühr|cupcakes?|blondies?"
    private static let sweetDough = "(\(sweets))[\\s-]*teig|(ungebacken\\p{L}*|unbaked)\\s+(\(sweets))|teig (für|von|vom|zum) (\\p{L}+ )?(\(sweets))|\(start)(cakes?|brownies?|cookies?|biscuits?|muffins?|pancakes?|cupcakes?|blondies?)\\s+(batter|dough)"
        + "|pâte\\s+(à|de|des|du)\\s+(brownies?|gâteaux?|cookies?|biscuits?|muffins?|cake)|\(start)masa\\s+(de|para)\\s+(brownies?|galletas?|bizcochos?|pastel|muffins?|magdalenas?|cookies)"
        + "|impasto\\s+((per|della?|dei|di|del|da)\\s+)?(biscotti|tort[ae]|brownies?|muffin|cookies)|massa\\s+(de|do|para)\\s+(bolos?|brownies?|bolachas?|biscoitos?|muffins?|cookies)"
        + "|(koekjes|koek|cake|brownie|muffin)[- ]?(deeg|beslag)|surow\\p{L}*\\s+(ciast|mas)\\p{L}*|ciasto na (ciast|brownie|muffin)\\p{L}*"
    /// „Brownie-Teig“, „cake batter“: roher Teig mit Ei und Mehl, wie Keksteig.
    static func isSweetDough(_ text: String) -> Bool {
        has(text, sweetDough) && !has(text, "(?<!un)gebacken|\(start)(baked|cuite?s?|cotto|cotta)\(end)|hornead|assad|cozid|upiecz|pieczon")
    }

    /// Unreife („grüne“) Papaya steht nicht in der Tabelle, reife schon. Im Thai-Salat ist sie immer unreif.
    static func isUnripePapaya(_ text: String) -> Bool {
        has(text, "\(start)som t[au]m") || (has(text, "papa[yij]") && has(text, "\(start)(grün|unreif|green|unripe|raw|vertes?\(end)|verdes?\(end)|inmadur|acerb|groene?\(end)|onrijp|zielon|niedojrz)|salat|salad|insalat|ensalad|sałat"))
    }

    /// Fenchel als Gemüse („Fenchelsalat“, „gebratener Fenchel“) ist nie der Fenchel im Tee.
    static func isFennelDish(_ part: String) -> Bool {
        has(part, "fenchel(salat|gemüse|knollen?|suppe|cremesuppe|gratin|auflauf|risotto|püree|rohkost|pfanne|scheiben|streifen)|(ofen|schmor|brat|grill)fenchel|(gebraten|geschmort|gegrillt|gedünstet|gebacken|überbacken|mariniert)\\p{L}*\\s+fenchel"
            + "|fennel (salad|bulbs?|soup|gratin|slaw)|(roast|grill|brais|shaved|sauté)\\p{L}*\\s+fennel|(salade|gratin|soupe|velouté|bulbes?) de fenouil|fenouils? (brais|rôti|grill|confit|poêl)|(ensalada|crema|sopa|bulbos?) de hinojo|hinojo (asad|saltead|a la)"
            + "|(insalata|crema|zuppa|vellutata) di finocchi|finocchi\(end)|(salada|sopa|creme) de funcho|funcho (assad|grelhad|saltead)|venkel(salade|knol|soep)|(geroosterde|gegrilde|gestoofde|gebakken) venkel|(sałatka|zupa) z (fenkuł|kopr)|fenkuł\\p{L}* (piecz|dusz|grill)|(piecz|dusz|grill)\\p{L}* fenkuł")
    }
    private static let fennel = "fenchel|fennel|fenouil|hinojo|finocchi|funcho|erva[- ]doce|venkel|kop(er|ru|rem) włosk|fenku[łl]"
    static func namesFennel(_ text: String) -> Bool { has(text, fennel) }
    private static let anise = "an[ií]s|\(start)anice|anijs|anyż|aniseed|kümmel|caraway|\(start)carvi|alcaravea|cumino tedesco|alcaravia|karwij|kmin"
    private static let herbs = "\(fennel)|\(anise)|kamill|camomil|chamomil|camomille|manzanilla|camomilla|camomila|rumian|minz|mint|menthe|menta|hortelã|munt|mięt|melisse|balm|mélisse|melisa|melissa|erva-cidreira|citroenmelisse|salbei|sage|sauge|salvia|sálvia|salie|szałwi"
        + "|süßholz|lakritz|li(c|qu)orice|réglisse|regaliz|liquirizia|alcaçuz|zoethout|lukrecj|thym|timo|tomilho|tijm|tymian|brennnessel|nettle|ortie|ortiga|ortica|urtiga|brandnetel|pokrzyw|eisenkraut|verveine|verbena|verben|linden|tilleul|\(start)tila|tiglio|tília|lipa|hibis|hagebutt|rose ?hip"
        + "|himbeerblätter|brombeerblätter|schafgarbe|ringelblume|lavendel|lavender|lavande|lavanda|koriander|coriander|coriandre|cilantro|coriandolo|coentro|kolendra|bockshornklee|fenugreek"
    /// „Fenchel, Anis, Kümmel“ als ganze Liste, ohne das Wort Tee: So sieht nur ein Tee aus (oder ein Gewürz, das sich so nennt).
    static func isFennelMix(_ parts: [String]) -> Bool {
        let named = parts.map { $0.trimmingCharacters(in: CharacterSet(charactersIn: " .:")) }.filter { !words($0).isEmpty && !has($0, "^(zutaten|ingredients|ingrédients|ingredientes|ingredienti|ingrediënten|składniki)$") }
        return named.count > 1 && named.contains { has($0, fennel) && !isFennelDish($0) } && named.contains { has($0, anise) } && named.allSatisfy { has($0, herbs) }
    }
    static func isSpiceMix(_ name: String) -> Bool { has(name, "gewürz|spice|seasoning|épice|especia|spezie|specerij|kruidenmix|przypraw|\(start)brot|bread|pain|\(start)pan\(end)|pane\(end)|pão|chleb") }

    /// Ausdrücklich ganz durchgegart: Damit ist die Frage beantwortet. „Gebraten“ allein sagt das nicht.
    private static let done = "durch(ge)?gegart|durchgegart|durchgebraten|durcherhitzt|well[- ]done|cooked through|fully cooked|bien cuite?s? à cœur|muy hech[oa]|bien hech[oa]|ben cott[oaie]|bem passad[oa]|doorbakken|doorgegaard|dobrze wysmażon"
    private static func saysDone(_ part: String) -> Bool {
        has(part, "\(start)(\(done))") && !has(part, "\(start)(nicht|kaum|fast|halb|not|nearly|half|pas|no|non|poco|não|niet|nie|bijna)\\s+(\\p{L}+\\s+)?(\(done))")
    }
    private static let pasteurised = "(?<!\\p{L})(pasteuri[sz]|pastöri|pasteurisé|pasteurizad|pastorizzat|gepasteuriseerd|pasteryzow)"

    /// Sauce tartare und Tatar oder Carpaccio aus Gemüse und Obst sind kein rohes Fleisch.
    private static func isPlantTartare(_ part: String, in whole: String) -> Bool {
        if has(part, tartareSauce) { return true }
        // „Avocado-Tatar mit Lachs“: Der Fisch daneben ist wahrscheinlich roh.
        guard !has(whole, animals) else { return false }
        return has(part, "(\(plants))\\p{L}*[\\s-]*\(rawStyle)") || has(part, "\(rawStyle)\(of)[\\s-]+(rote[nr]?\\s+)?(\(plants))")
    }

    private static let exceptions: [String: String] = [
        "meat": "(?<!\\p{L})(beefsteaktomat|beef tomato|carne de membrillo|veggie|vegetable)",
        "egg": "\(pasteurised)|(hard|hart)[- ]?(boiled|gekocht)\\p{L}*",
        "cheese": "\(pasteurised)|cheese ?cake|käsekuchen|käsesahne|cheese ?burger",
        "ham": "\(start)(gekocht|cooked)|\(start)cuit|blanc|cocid|york|cott[oa]|cozid|gekookt|gotowan|konserwow",
        "mayo": "aus (dem|einem) (glas|päckchen)|aus der (tube|flasche)|(from|in) a jar|en (pot|bocal|sachet)|de (bote|sobre|frasco|pacote)|in (vasetto|bustina)|uit (een )?pot|ze słoika",
        "mussels": "(?<!\\p{L})muschelnudel",
        "shrimp": "crab ?sticks|krebsfleisch-sticks|surimi",
        "oysters": "austernpilz|austernseitling|austernsau|austernso|oyster (mushroom|sauce)|oesterzwam|sauce d['’]huître|salsa de ostras|salsa di ostriche",
        // „Poudre à lever“ ist Backpulver.
        "liver": "à lever",
        "sausage": "(?<!\\p{L})wiener[\\s-]+(schnitzel|saftgulasch|backhendl|tafelspitz|rostbraten)|schnitzel,?\\s+(nach\\s+)?wiener\\s+art",
        "tiramisu": "mousselin|(?<!\\p{L})mousser(on|end)",
        "sprouts": "brussels?[- ]sprout",
        "sushi": "vegetar|veggie|vegan|végétar|wegetar",
        "rawham": "serrano[- ](chil|pepper)|(chile|chili|pimiento|jalape\\p{L}*) serrano|(jamón|prosciutto|presunto) (cocido|cotto|cozido)",
        "coffee": "\(decaf)|(malz|getreide|dinkel|lupinen)kaffee|kaffeekuchen|coffee cake",
        "greentea": decaf
    ]
    private static let decaf = "entkoffein|koffeinfrei|decaf|caffeine[- ]free|décaféin|sans caféine|descafein|sin cafeína|decaffein|senza caffeina|sem cafeína|cafeïnevrij|bezkofein"

    /// Meint das Reizwort hier etwas Harmloses?
    static func isExempt(_ entry: LexiconEntry, _ part: String, in whole: String) -> Bool {
        if !has(part, negated) {
            let isVegan = has(part, vegan) || (entry.category == .dairy && has(part, plantBased))
            if [.meat, .fish].contains(entry.category), isVegan || has(part, vegetarian) { return true }
            // Rohes Mehl, Lakritz und Keime aus dem Automaten bleiben auch vegan ein Thema.
            if isVegan, [.dairy, .eggs].contains(entry.category), !["dough", "liquorice", "softice"].contains(entry.id) { return true }
        }
        // „Leche en polvo“ ist Milchpulver, „polvo“ allein Tintenfisch.
        if entry.id == "fish", part == "polvo", has(whole, "(en|in) polvo") { return true }
        if entry.id == "mett" {
            let clear = entry.keywords.contains { !["tatar", "tartare", "carpaccio"].contains($0) && Lexicon.has(part, $0) }
            return !clear && isPlantTartare(part, in: whole)
        }
        if ["meat", "chicken", "fish", "egg"].contains(entry.id), saysDone(part) { return true }
        return exceptions[entry.id].map { has(part, $0) } ?? false
    }

    /// Cocktailtomaten, Cocktailsoße und Garnelencocktail sind keine Getränke.
    static func isDrinkCocktail(_ part: String) -> Bool {
        guard has(part, "\(start)cocktails?(?!\\p{L})") else { return false }
        return !has(part, "tomat|pomodor|pomidor|soße|sosse|sauce|salsa|molho|saus|\(start)sos(?!\\p{L})|garnel|krabb|krebs|shrimp|prawn|crevette|gamb|camar|langostin|marisco"
                    + "|garnaal|garnalen|krewet|seafood|crab|würst|wurst|sausage|saucisse|salchich|zwiebel|onion|fruit cocktail|cocktail de fru|cocktail di frutta")
    }
}
