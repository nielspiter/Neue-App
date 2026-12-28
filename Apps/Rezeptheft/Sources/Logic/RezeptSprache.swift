import Foundation

/// Sprache eines Rezepts, erkannt an seinen Zutaten. Einheiten und Mehrzahl folgen ihr, nicht der Sprache der App:
/// Ein deutsches Rezept bleibt auf einem englischen iPhone deutsch („2 EL Honig“, nicht „2 tbsp Honig“).
/// Reine Wortzählung auf dem Gerät. Ohne Hinweis im Text (nur „200 g“) gilt die Sprache der App.
enum RezeptSprache {
    /// Einheiten je Sprache. „g“, „kg“, „ml“ und „l“ schreibt jede Sprache gleich.
    private static let units: [String: Set<String>] = table([
        "de": """
            el essl esslöffel esslöffeln eßl eßlöffel eßlöffeln tl teel teelöffel teelöffeln tasse tassen tas prise prisen pr msp messerspitze messerspitzen
            zehe zehen dose dosen bund packung packungen päckchen pck pkt paket pakete päckli packerl scheibe scheiben stück stk stck stücke handvoll glas gläser
            gramm kilogramm milliliter liter pfund pfd viertelpfund achtelliter viertelliter dreiviertelliter dutzend
            """,
        "en": """
            tsp teaspoon teaspoons tbsp tbs tbls tblsp tablespoon tablespoons cup cups pinch pinches clove cloves can cans tin tins bunch bunches pack packs packet packets
            package packages pkg slice slices piece pieces pc pcs handful handfuls jar jars ounce ounces oz lb lbs pound pounds stick sticks quart quarts qt pint pints pt
            gram grams kilogram kilograms liters litres milliliters millilitres dozen
            """,
        "fr": """
            cs càs cc càc cuil cuill cuillère cuillères cuillerée cuillerées tasse tasses pincée pincées gousse gousses boîte boîtes botte bottes bouquet sachet sachets
            paquet paquets tranche tranches pièce pièces poignée poignées bocal bocaux pot pots gramme grammes kilogramme litre litres millilitre millilitres douzaine
            """,
        "es": """
            cda cdas cucharada cucharadas cdta cdtas cucharadita cucharaditas taza tazas pizca pizcas diente dientes lata latas bote botes manojo manojos paquete paquetes
            sobre sobres rebanada rebanadas rodaja rodajas loncha lonchas pieza piezas puñado puñados tarro tarros gramos kilogramos litro litros mililitro mililitros docena
            """,
        "it": """
            cucchiaio cucchiai cucchiaino cucchiaini tazza tazze pizzico pizzichi spicchio spicchi scatola scatole lattina lattine mazzo mazzi mazzetto mazzetti bustina bustine
            fetta fette pezzo pezzi manciata manciate barattolo barattoli vasetto vasetti grammi kilogrammi litro litri millilitro millilitri etto etti dozzina
            """,
        "pt": """
            colher colheres xícara xícaras chávena chávenas pitada pitadas dente dentes lata latas maço maços molho molhos pacote pacotes fatia fatias peça peças
            punhado punhados frasco frascos grama gramas quilo quilos litro litros mililitro mililitros dúzia
            """,
        "nl": """
            el tl eetl eetlepel eetlepels theel theelepel theelepels kopje kopjes snufje snufjes teen tenen teentje teentjes blik blikken blikje blikjes bos bosje bosjes
            pakje pakjes zakje zakjes plak plakken plakje plakjes stuk stuks handje handjes pot potje potjes gram grammen liter pond dozijn
            """,
        "pl": """
            łyżka łyżki łyżek łyż łyżeczka łyżeczki łyżeczek łyżecz szklanka szklanki szklanek szkl szczypta szczypty szczypt ząbek ząbki ząbków puszka puszki puszek
            pęczek pęczki pęczków opakowanie opakowania paczka paczki plaster plastry plastrów kromka kromki kromek sztuka sztuki sztuk szt garść garści
            słoik słoika słoiki słoików gramy gramów kilogramy kilogramów litr litry litrów mililitry mililitrów tuzin
            """
    ])

    /// Häufige Zutaten und kleine Wörter, die eine Sprache verraten.
    private static let hints: [String: Set<String>] = table([
        "de": "und mit für von zum zur oder mehl zucker butter salz pfeffer milch sahne öl olivenöl wasser honig reis käse brühe knoblauch hefe quark nudeln essig senf",
        "en": "and with for of the or flour sugar butter salt pepper milk cream oil water honey rice cheese stock garlic yeast vinegar mustard",
        "fr": "et avec pour de du des au ou farine sucre beurre sel poivre lait crème huile eau miel riz fromage bouillon ail levure vinaigre moutarde",
        "es": "y con para de del o harina azúcar mantequilla sal pimienta leche nata aceite agua miel arroz queso caldo ajo levadura vinagre mostaza",
        "it": "e con per di del della o farina zucchero burro sale pepe latte panna olio acqua miele riso formaggio brodo aglio lievito aceto senape",
        "pt": "e com para de do da ou farinha açúcar manteiga sal pimenta leite natas óleo azeite água mel arroz queijo caldo alho fermento vinagre mostarda",
        "nl": "en met voor van of bloem suiker boter zout peper melk room olie water honing rijst kaas bouillon knoflook gist azijn mosterd",
        "pl": "i z ze do lub mąka mąki cukier cukru masło masła sól soli pieprz pieprzu mleko mleka śmietana śmietany olej oleju oliwa oliwy woda wody miód miodu ryż ryżu ser czosnek czosnku drożdże"
    ])

    private static func table(_ lists: [String: String]) -> [String: Set<String>] {
        var out: [String: Set<String>] = [:]
        for (language, text) in lists {
            for word in text.split(whereSeparator: \.isWhitespace) { out[String(word), default: []].insert(language) }
        }
        return out
    }

    private static func words(_ text: String) -> [String] {
        text.split(whereSeparator: { !$0.isLetter }).map(String.init)
    }

    /// Sprachen, in denen man dieses Wort als Einheit schreibt. „EL“ und „Tasse“ groß geschrieben sind deutsch, nicht niederländisch oder französisch.
    private static func unitLanguages(_ word: String) -> Set<String>? {
        // Amerikanisch „1 T“, „2 C“.
        if word == "T" || word == "C" { return ["en"] }
        guard let found = units[word.lowercased()] else { return nil }
        return word.first?.isUppercase == true && found.contains("de") ? ["de"] : found
    }

    /// Die Sprache mit den meisten Hinweisen; bei Gleichstand die der App, sonst die erste in der Reihenfolge der App. nil = kein Hinweis.
    static func detect(_ lines: [String]) -> String? {
        var score: [String: Double] = [:]
        for word in lines.flatMap(words) {
            guard let found = unitLanguages(word) ?? hints[word.lowercased()] ?? Mehrzahl.languages(word) else { continue }
            for language in found { score[language, default: 0] += 1 / Double(found.count) }
        }
        guard let best = score.values.max() else { return nil }
        return pick(Set(score.filter { $0.value > best - 0.001 }.keys))
    }

    /// Sprache einer Zeile. Ein Einheitenwort, das es in der Sprache des Rezepts nicht gibt, behält seine eigene („1 cup“ in einem deutschen Rezept).
    static func language(of line: String, unit: MeasureUnit?, recipe: String?) -> String? {
        guard let unit, let word = words(line).first(where: { MeasureUnit.words[$0.lowercased()] == unit || (["T", "C"].contains($0) && unitLanguages($0) != nil) }),
              let own = unitLanguages(word), !own.contains(recipe ?? "") else { return recipe }
        return pick(own)
    }

    private static func pick(_ languages: Set<String>) -> String? {
        languages.contains(AppLanguage.current) ? AppLanguage.current : AppLanguage.codes.first(where: languages.contains)
    }
}
