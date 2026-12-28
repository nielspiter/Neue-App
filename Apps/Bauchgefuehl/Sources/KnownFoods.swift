import Foundation

/// Wortschatz zu den passenden Einträgen der Tabelle, in acht Sprachen. „Passt“ gibt es nur, wenn jedes Wort eines Namens
/// hier oder in `Lexicon` steht. Alles andere ist „Nicht sicher, frag nach“: Die App rät nie, was ein unbekanntes Wort bedeutet.
/// Bewusst nicht enthalten ist, was erst durch Garen oder Herkunft passt (Fleisch, Fisch, Ei, „Käse“ ohne Sorte): Das steht mit Frage in `Lexicon`.
enum KnownFoods {
    /// Name eines Lebensmittels, Beschreibung („gekocht“, „mit“) oder Gericht ohne Aussage über den Inhalt („Suppe“, „Teller“).
    private enum Kind { case food, plain, dish }

    // MARK: Prüfen

    /// Wörter eines Namens, die weder in der Tabelle stehen noch harmlose Beschreibung sind. Leer = alles bekannt.
    static func unknownWords(_ name: String) -> [String] { read(name).unknown }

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
                if let id = owner(piece) { return Lexicon.entries.first { $0.id == id } }
            }
        }
        return nil
    }

    /// Nennt der Teil ein Lebensmittel dieses Eintrags („lait“ gehört zu `milk`)?
    static func names(_ part: String, as id: String) -> Bool { tokens(part).contains { foods[$0] == id } }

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

    private static func listed(_ name: String) -> Bool {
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
        if owner(piece) != nil { return .food }
        if piece.count == 1 || plain.contains(piece) { return .plain }
        if dishes.contains(piece) { return .dish }
        guard !piece.contains(" ") else { return nil }
        // Gebeugte Eigenschaftswörter: „gekochter“, „frisches“.
        if stems(piece).contains(where: plain.contains) { return .plain }
        return isCompound(piece) ? .food : nil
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
    /// („Wasserkefir“) sind etwas Neues und bleiben unbekannt.
    private static func isCompound(_ word: String) -> Bool {
        for form in forms where word.hasSuffix(form) && word.count - form.count >= 3 {
            let front = String(word.dropLast(form.count))
            if owner(front) != nil || owner(front + "e") != nil || (front.hasSuffix("s") && owner(String(front.dropLast())) != nil) { return true }
        }
        return false
    }
    private static let forms = ["soße", "sosse", "sauce", "suppe", "cremesuppe", "püree", "mus", "kuchen", "torte", "brot", "brötchen", "auflauf", "pfanne", "gratin",
                                "scheiben", "scheibe", "stücke", "würfel", "streifen", "spalten", "chips", "riegel", "keks", "kekse", "schorle",
                                "saus", "soep", "taart", "plakjes", "blokjes", "koek", "koekjes"]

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
        apfel, äpfel, birne, banane, orange, mandarine, clementine, zitrone, limette, kiwi, mango, ananas, pfirsich, nektarine, aprikose, pflaume, zwetschge, kirsche, traube, weintraube, rosine, dattel, feige, melone, wassermelone, erdbeere, himbeere, heidelbeere, blaubeere, brombeere, johannisbeere, preiselbeere, cranberry, beeren, granatapfel, apfelmus
        tomate, kirschtomate, cocktailtomate, gurke, paprika, karotte, möhre, zwiebel, frühlingszwiebel, lauch, porree, knoblauch, zucchini, aubergine, brokkoli, blumenkohl, kohl, weißkohl, rotkohl, sauerkraut, wirsing, spinat, mangold, kürbis, mais, sellerie, spargel, kohlrabi, rettich, radieschen, rote bete, süßkartoffel, artischocke, okra, rucola, kopfsalat, eisbergsalat, romanasalat, blattsalat, feldsalat, chicorée, kräuter, petersilie, schnittlauch, basilikum, basilikumblätter, petersilienblätter, babyspinat, rahmspinat, brokkoliröschen, rosenkohl, romanesco, dill, oregano, thymian, rosmarin, koriander, minze, gemüsepfanne
        apple, pear, banana, orange, mandarin, clementine, lemon, lime, peach, nectarine, apricot, plum, cherry, cherries, grape, raisin, date, fig, melon, watermelon, strawberry, strawberries, raspberry, raspberries, blueberry, blueberries, blackberry, blackberries, cranberries, berries, pomegranate, pineapple, applesauce
        tomato, cherry tomato, cucumber, bell pepper, green pepper, red pepper, yellow pepper, carrot, onion, spring onion, leek, garlic, courgette, eggplant, broccoli, cauliflower, cabbage, spinach, baby spinach, romaine lettuce, kale, chard, pumpkin, squash, corn, sweetcorn, celery, asparagus, radish, beetroot, sweet potato, artichoke, arugula, rocket, lettuce, herbs, parsley, chives, basil, thyme, rosemary, coriander, cilantro, mint
        pomme, poire, banane, citron, citron vert, ananas, pêche, abricot, prune, cerise, raisin, datte, figue, melon, pastèque, fraise, framboise, myrtille, mûre, mandarine, clémentine, grenade, fruits, légumes, tomates cerises, concombre, poivron, poivron vert, carotte, oignon, poireau, ail, courgette, brocoli, chou, chou fleur, épinard, potiron, courge, maïs, céleri, asperge, radis, betterave, patate douce, artichaut, roquette, laitue, herbes, persil, ciboulette, basilic, aneth, origan, thym, romarin, coriandre, menthe
        manzana, pera, plátano, naranja, limón, lima, piña, melocotón, albaricoque, ciruela, cereza, uva, pasas, dátil, higo, melón, sandía, fresa, frambuesa, arándano, mora, mandarina, granada, frutas, verdura, tomate cherry, pepino, pimiento, pimiento verde, zanahoria, cebolla, puerro, ajo, calabacín, berenjena, brócoli, coliflor, col, repollo, espinaca, calabaza, maíz, apio, espárrago, rábano, remolacha, batata, alcachofa, rúcula, lechuga, hierbas, perejil, cebollino, albahaca, orégano, tomillo, romero, cilantro, menta
        mela, mele, pera, arancia, limone, pesca, albicocca, prugna, ciliegia, uva passa, uvetta, dattero, fico, melone, anguria, fragola, fragole, lampone, mirtillo, mora, mandarino, clementina, melagrana, frutta, verdure, pomodoro, pomodorini, cetriolo, peperone, peperone verde, carota, carote, cipolla, porro, aglio, zucchine, zucchina, melanzana, broccolo, cavolfiore, cavolo, spinaci, zucca, mais, sedano, asparago, asparagi, ravanello, barbabietola, patata dolce, carciofo, lattuga, erbe aromatiche, erbe, prezzemolo, erba cipollina, basilico, origano, timo, rosmarino, coriandolo
        maçã, pêra, laranja, limão, abacaxi, pêssego, damasco, ameixa, cereja, tâmara, figo, melão, melancia, morango, framboesa, mirtilo, amora, tangerina, romã, legumes, tomate cereja, pimento, pimento verde, pimentão, cenoura, cebola, alho francês, alho, abobrinha, curgete, beringela, berinjela, couve flor, couve, repolho, espinafre, abóbora, milho, aipo, espargo, aspargo, rabanete, beterraba, batata doce, alcachofra, alface, ervas aromáticas, ervas, salsa, cebolinho, manjericão, orégãos, tomilho, alecrim, coentros, hortelã
        appel, peer, banaan, bananen, sinaasappel, citroen, limoen, perzik, abrikoos, pruim, kers, kersen, druif, druiven, rozijn, dadel, vijg, meloen, watermeloen, aardbei, aardbeien, framboos, frambozen, blauwe bes, blauwe bessen, bosbes, bramen, mandarijn, granaatappel, groente, groenten, tomaat, tomaten, cherrytomaten, komkommer, groene paprika, wortel, ui, uien, prei, knoflook, bloemkool, kool, spinazie, boerenkool, pompoen, selderij, asperge, radijs, biet, bieten, zoete aardappel, artisjok, sla, kruiden, peterselie, bieslook, basilicum, tijm, rozemarijn, munt
        jabłko, jabłka, gruszka, banan, pomarańcza, cytryna, limonka, brzoskwinia, morela, śliwka, wiśnia, czereśnia, winogrona, rodzynki, daktyle, figa, arbuz, truskawka, truskawki, malina, maliny, borówki, jagody, mandarynka, granat, owoce, warzywa, pomidor, pomidory, pomidorki, ogórek, papryka, zielona papryka, marchew, marchewka, cebula, por, czosnek, cukinia, bakłażan, brokuł, brokuły, kalafior, kapusta, szpinak, dynia, kukurydza, seler, szparagi, rzodkiewka, burak, buraki, batat, karczoch, rukola, sałata, zioła, pietruszka, szczypiorek, bazylia, koperek, tymianek, rozmaryn, kolendra, mięta
        """,
        "grains": """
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
        linse, bohne, kidneybohnen, grüne bohnen, weiße bohnen, schwarze bohnen, kichererbse, erbse, sojabohnen, edamame, falafel, sojaprotein, erbsenprotein
        lentil, chickpea, bean, green beans, kidney beans, black beans, pea, peas, soybeans, soy, soya, pea protein, soy protein
        lentilles, pois chiches, haricots, haricots verts, petits pois, pois, soja, lentejas, garbanzos, judías, judías verdes, alubias, frijoles, guisantes
        lenticchie, ceci, fagioli, fagiolini, piselli, soia, lentilhas, grão de bico, feijão, feijão verde, ervilhas
        linzen, kikkererwten, bonen, sperziebonen, erwten, doperwten, soczewica, ciecierzyca, fasola, fasolka szparagowa, groszek, groch
        """,
        "nuts": """
        nuss, mandel, mandelblättchen, walnuss, haselnuss, erdnuss, cashew, cashewkerne, pistazien, pinienkerne, pekannüsse, erdnussbutter, erdnussmus, mandelmus, kokosraspel
        nut, almond, walnut, hazelnut, hazelnuts, peanut, cashews, pistachios, pine nuts, pecans, peanut butter, almond butter
        noix, amandes, noisettes, cacahuètes, noix de cajou, pistaches, pignons, beurre de cacahuète, nueces, almendras, avellanas, cacahuetes, anacardos, pistachos, piñones
        noci, mandorle, nocciole, arachidi, anacardi, pistacchi, pinoli, nozes, amêndoas, avelãs, amendoins, cajus, pistácios, pinhões
        noten, amandelen, walnoten, hazelnoten, pinda, pinda's, cashewnoten, pistachenoten, pijnboompitten, pindakaas, orzechy, migdały, orzechy włoskie, orzechy laskowe, orzeszki ziemne, nerkowce, pistacje, masło orzechowe
        """,
        "seeds": """
        sesam, leinsaat, sonnenblumenkern, kürbiskern, chia, sesame, sesame seeds, sunflower seeds, pumpkin seeds, linseed, tahini, tahin
        sésame, graines de tournesol, graines de lin, graines de courge, sésamo, semillas de girasol, semillas de lino, semillas de calabaza
        semi di sesamo, semi di girasole, semi di lino, semi di zucca, sementes de girassol, sementes de linhaça, sementes de abóbora
        sesamzaad, zonnebloempitten, lijnzaad, pompoenpitten, sezam, słonecznik, siemię lniane, pestki dyni
        """,
        "milk": """
        milch, magermilch, milchpulver, magermilchpulver, vollmilchpulver, molke, molkenpulver, milchzucker, laktose, milcheiweiß
        milk, whole milk, skimmed milk, skimmed milk powder, milk powder, whey, whey powder, lactose, milk protein
        lait, lait demi écrémé, lait entier, lait en poudre, lait écrémé, lactosérum, leche, leche entera, leche desnatada, leche en polvo, suero de leche, lactosa
        latte, latte intero, latte in polvo, siero di latte, lattosio, leite, leite em pó, soro de leite, melk, volle melk, halfvolle melk, melkpoeder, magere melkpoeder, wei
        mleko, mleko w proszku, serwatka, laktoza
        """,
        "butter": """
        süßrahmbutter, sauerrahm, saure sahne, kochsahne, butterreinfett, margarine, whipped cream, sour cream, double cream, crème, crème fraîche, beurre, mantequilla, nata, nata para cocinar, margarina
        burro, panna, manteiga, natas, creme de leite, boter, room, slagroom, zure room, masło, śmietana, śmietanka, margaryna
        """,
        "yogurt": """
        naturjoghurt, fruchtjoghurt, yaourt, yogur, yogurt, iogurte, yoghurt, jogurt, plain yogurt, greek yogurt, griechischer joghurt, yaourt nature
        """,
        "hardcheese": """
        butterkäse, schnittkäse, emmental, edamer, edam, gruyère, greyerzer, comté, manchego, parmigiano, parmigiano reggiano, grana padano, pecorino, parmezaan, parmezan, parmesano, parmesão, hard cheese, hard cheeses, cheddar cheese, parmesan cheese, gouda cheese, queso manchego, queijo flamengo, goudse kaas, ser żółty, ser gouda
        """,
        "mozzarella": """
        doppelrahmfrischkäse, magerquark, speisequark, fromage frais, fromage blanc, queso crema, requeijão, roomkaas, kwark, twaróg, serek śmietankowy, formaggio spalmabile, queijo creme, mozzarella di bufala
        """,
        "chicken": """
        hähnchenbrust, hähnchenbrustfilet, hähnchenfilet, hühnerbrust, hühnerfleisch, putenfleisch, chicken breast, roast chicken, poulet, dinde, blanc de poulet, pollo, pechuga de pollo, pavo, petto di pollo, tacchino, frango, peito de frango, peru, kip, kipfilet, kalkoen, kurczak, pierś z kurczaka, indyk
        """,
        "tofu": """
        tofu saltato, seitan, sojamilch, hafermilch, mandelmilch, mandeldrink, reisdrink, kokosmilch, soy drink, oat drink, almond milk, coconut milk, lait de coco, lait d'avoine, lait d'amande, leche de coco, bebida de avena, latte di cocco, bevanda di avena, leite de coco, bebida de aveia, kokosmelk, haverdrank, mleko kokosowe, napój owsiany
        """,
        "avocado": """
        olive, avocat, aguacate, abacate, awokado, aceitunas, azeitonas, olijven, oliwki, olives noires, olive nere, zwarte olijven
        """,
        "baked": """
        keks, butterkeks, zwieback, löffelbiskuit, biskuit, waffel, muffin, croissant, brezel, laugenbrezel, hefeteig gebacken, blechkuchen, apfelstrudel, schokokuchen, pfannkuchen, donut
        cookies, biscuit, biscuits, pancake, waffle, scone, brownie, crackers, gâteau, crêpe, crêpes, gaufre, brioche, galletas, bizcocho, tarta de manzana, gofres, biscotti, crostata, cornetto, bolachas, bolo, panquecas, koekjes, pannenkoeken, wafels, beschuit, ciasto, ciastka, naleśniki, gofry, herbatniki
        """,
        "chocolate": """
        zartbitterschokolade, milchschokolade, vollmilchschokolade, nougat, dark chocolate, milk chocolate, chocolat, chocolat noir, chocolat au lait, tablette de chocolat, cioccolato, chocolade, czekolada, konfitüre, marmelade, erdbeermarmelade, jam, strawberry jam, confiture, mermelada, marmellata, geleia, compota, dżem
        """,
        "cocoa": """
        kakaopulver, kakaobutter, kakaomasse, cocoa butter, cocoa powder, cocoa mass, cocoa solids, cacao, beurre de cacao, pâte de cacao, manteca de cacao, burro di cacao, cacau, manteiga de cacau, cacaoboter, cacaopoeder, cacaomassa, tłuszcz kakaowy, miazga kakaowa
        """,
        "honey": "honig, miel, miele, mel, honing, miód",
        "water": """
        mineralwasser, leitungswasser, trinkwasser, sparkling water, mineral water, eau, agua, acqua, água, woda, apfelschorle, eiswürfel, ice cubes
        """,
        "juice": """
        saft, karottensaft, traubensaft, zitronensaft, limettensaft, tomatensaft, orangensaftkonzentrat, juice, lemon juice, lime juice, jus d'orange, jus de pomme, jus de citron, zumo de naranja, zumo de manzana, zumo de limón, succo d'arancia, succo di mela, succo di limone, sumo de laranja, sumo de maçã, sumo de limão, sinaasappelsap, appelsap, citroensap, sok pomarańczowy, sok jabłkowy, sok z cytryny
        """,
        "broth": """
        gemüsebrühe, hühnerbrühe, rinderbrühe, vegetable broth, vegetable stock, chicken broth, chicken stock, bouillon, bouillon de légumes, caldo de verduras, caldo de pollo, brodo vegetale, caldo de legumes, groentebouillon, kippenbouillon, bulion, bulion warzywny
        """,
        "mushrooms": "champignon, pilze, austernpilz, shiitake, champignons de paris, champiñones, funghi, cogumelos, pieczarki",
        "mince": "bolognese sauce, bolognaise, boloñesa, ragù, hackbällchen",
        "pantry": """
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
    und, oder, mit, ohne, aus, auf, in, im, von, vom, zum, zur, der, die, das, den, dem, des, ein, eine, etwas, etwa, viel, wenig, klein, groß, ganz, halb, rot, rote, roter, roten, grün, gelb, weiß, schwarz, braun, bunt, orangefarben, frisch, gekocht, gebraten, gebacken, gegart, gedünstet, gedämpft, gegrillt, geröstet, getoastet, gewaschen, geschält, geschnitten, gehackt, gerieben, gewürfelt, püriert, gemahlen, getrocknet, tiefgekühlt, überbacken, warm, heiß, kalt, vegan, vegetarisch, pasteurisiert, bio, natur, gemischt, reif, süß, salzig, knusprig, hell, dunkel, fein, art, stück, scheibe, portion, glas, tasse, dose, packung, beilage, vollkorn, fettarm, ungesüßt, vegane, enthält, zubereitet
    and, or, with, without, of, on, in, from, the, an, some, small, large, whole, half, red, green, yellow, white, black, brown, mixed, fresh, cooked, boiled, fried, baked, steamed, grilled, roasted, toasted, washed, peeled, sliced, chopped, grated, shredded, scrambled, leaves, diced, mashed, ground, dried, frozen, warm, hot, cold, vegan, vegetarian, pasteurised, pasteurized, organic, plain, ripe, sweet, crispy, light, dark, style, piece, pieces, slice, slices, portion, glass, cup, can, side, wholegrain, unsweetened, stir
    et, ou, avec, sans, de, du, des, la, le, les, au, aux, en, un, une, petit, petite, grand, grande, rouge, vert, verte, jaune, blanc, blanche, noir, noire, frais, fraîche, cuit, cuite, cuits, cuites, sauté, sautée, sautés, grillé, grillée, grillés, grillées, rôti, rôtie, rôtis, vapeur, lavé, lavée, lavés, poudre, coupé, râpé, séché, surgelé, chaud, froid, végétarien, végétalien, pasteurisé, bio, nature, mélangé, mûr, doux, tranche, tranches, morceau, morceaux
    con, sin, del, el, los, las, al, una, uno, pequeño, grande, rojo, roja, verde, verdes, amarillo, blanco, blanca, negro, fresco, fresca, frescos, frescas, cocido, cocida, cocidos, cocidas, hervido, salteado, salteada, asado, asada, plancha, horno, tostado, tostada, frito, frita, lavado, polvo, cortado, rallado, seco, mixta, congelado, caliente, frío, vegano, vegana, vegetariano, pasteurizado, pasteurizada, natural, mixto, maduro, dulce, rodaja, rodajas, trozos, ecológico
    senza, di, da, il, lo, gli, alla, alle, agli, ai, allo, nel, piccolo, rosso, rossa, giallo, bianco, bianca, nero, fresche, freschi, cotto, cotta, cotti, cotte, bollito, saltato, arrosto, forno, grigliato, grigliata, grigliati, grigliate, griglia, polvere, tostato, fritto, fritta, lavato, tagliato, grattugiato, secco, surgelato, mista, caldo, freddo, vegetariano, pastorizzato, naturale, misto, maturo, dolce, fetta, fette, pezzi, biologico
    com, sem, do, dos, das, no, na, um, uma, pequeno, vermelho, vermelha, amarelo, branco, branca, preto, cozido, cozida, cozidos, salteados, assado, assada, forno, grelhado, grelhada, torrado, torrada, lavada, cortada, ralado, congelada, quente, frio, pasteurizada, misto, doce, fatia, fatias, pedaços, biológico
    met, zonder, van, op, uit, het, een, klein, kleine, groot, rode, rood, groen, groene, geel, gele, wit, witte, zwart, vers, verse, gekookt, gekookte, gebakken, geroosterd, geroosterde, gestoomd, gestoomde, gegrild, gegrilde, gewassen, gesneden, geraspt, gedroogd, warme, koud, veganistisch, vegetarisch, gepasteuriseerd, gepasteuriseerde, naturel, gemengd, gemengde, rijp, zoet, plak, plakje, stukjes, biologisch, roergebakken
    lub, bez, na, ze, do, mały, duży, czerwony, czerwona, czerwone, zielony, zielona, zielone, żółty, biały, biała, białe, czarny, czarne, świeży, świeża, świeże, gotowany, gotowana, gotowane, smażony, smażona, smażone, pieczony, pieczona, pieczone, duszony, duszone, grillowany, grillowane, umyte, pokrojone, tarty, suszone, mrożony, ciepły, gorący, zimny, wegański, wegańska, wegetariański, pasteryzowany, pasteryzowane, naturalny, mieszany, dojrzały, słodki, kromka, plasterki, kawałki, ekologiczny
    """))

    /// Gerichte und Zubereitungen, deren Name den Inhalt offen lässt. „Tee“ fehlt absichtlich: Petersilie passt, Petersilientee nicht ohne Weiteres.
    private static let dishes: Set<String> = Set(split("""
    teller, bowl, schale, gericht, speise, mahlzeit, essen, frühstück, mittagessen, abendessen, abendbrot, brotzeit, snack, imbiss, pfanne, suppe, salat, soße, sosse, sauce, auflauf, pizza, burger, sandwich, lasagne, risotto, dip, dressing, füllung, belag, topping, aufstrich, creme, dessert, nachtisch, eis, getränk, riegel, gewürz, gewürze, gebäck, teig, platte, buffet, menü, belegtes
    plate, dish, meal, breakfast, lunch, dinner, soup, salad, filling, spread, ice, drink, bar, seasoning, pastry, platter, menu, stew, casserole
    assiette, plat, repas, petit déjeuner, déjeuner, dîner, soupe, salade, garniture, poêlée, gratin, glace, boisson
    plato, comida, desayuno, cena, sopa, ensalada, relleno, postre, helado, bebida, guiso
    piatto, pasto, colazione, pranzo, cena, zuppa, minestra, insalata, salsa, ripieno, dolce, gelato, bevanda
    prato, refeição, pequeno almoço, almoço, jantar, salada, molho, recheio, sobremesa, gelado
    bord, gerecht, maaltijd, ontbijt, middageten, avondeten, soep, salade, saus, vulling, toetje, ijs, drankje
    talerz, danie, posiłek, śniadanie, obiad, kolacja, zupa, sałatka, sos, nadzienie, deser, lody, napój
    """))

    private static let labelWords: Set<String> = Set(split("""
    zutaten, zutat, ingredients, ingrédients, ingredientes, ingredienti, ingrediënten, składniki, enthält, contains, contient, contiene, contém, bevat, zawiera, kakao, mindestens, minimum, davon, g, kg, ml, mg, wasser, aus, eu, nicht
    """))
}
