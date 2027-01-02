import Foundation
import PhotoCore

/// Weitere Lebensmittelfotos nur für die neue Gestaltung (`photo_mushroom` usw.). `FoodArt`, die Zeichnungen und „Bisher“ bleiben, wie sie sind.
enum FoodExtra: String, CaseIterable {
    case mushroom, cucumber, banana, berries, grapes, leek, cabbage, cauliflower, mince, beef, ham, butter, legumes, tofu, pear, avocado
    case corn, pumpkin, beetroot, asparagus, ginger, chili, juice, leftovers, spinach, lettuce

    var photoAssetName: String { "photo_\(rawValue)" }

    /// Andere Sachen, die neben dieser im Namen stehen dürfen („carne picada de ternera“, „Traubensaft“).
    var friends: [FoodExtra] {
        switch self {
        case .mince: return [.beef]
        case .juice: return [.banana, .berries, .grapes, .pear]
        default: return []
        }
    }
}

/// Bild einer Sache in der neuen Gestaltung.
enum FoodPick: Hashable {
    case art(FoodArt)
    case extra(FoodExtra)

    /// Ein falsches Bild ist schlimmer als keines: Nur ganze Wörter in der Sprache der App zählen, feste Wendungen zuerst. Steht noch ein
    /// anderes Lebensmittel, eine Zubereitung („soup“, „chips“) oder ein Wort aus `FoodExtraWords.not` daneben, gilt wieder `FoodArt`.
    static func match(_ name: String, language: String = AppLanguage.current) -> FoodPick? {
        let text: String = FoodArt.normalized(name)
        if FoodExtraWords.isNoFoodArt(text, language: language) { return nil }
        if let extra = FoodExtraWords.match(text, language: language) { return .extra(extra) }
        // „Tomatensaft“ ohne passendes Foto ist trotzdem keine Tomate.
        if FoodExtraWords.isJuice(text, language: language) { return nil }
        return FoodArt.match(name, language: language).map { .art($0) }
    }
}

/// Wörter zu `FoodExtra`: klein, ohne Akzente, durch Komma getrennt. `*` vorn: Wortende („*saft“); sonst immer das ganze Wort.
enum FoodExtraWords {
    private struct Hit {
        let food: FoodExtra
        let key: String
        /// Was vom Namen übrig bleibt.
        let rest: [String]
    }

    static func match(_ text: String, language: String) -> FoodExtra? {
        let words: [String] = list(text, by: " ")
        guard let hit = hits(words, language: language).first else { return nil }
        let isSalad: Bool = hit.food == .leftovers && !leftoverWords.contains(hit.key)
        // „Nudelsalat“, „pasta salad“: ein fertiges Gericht, egal was darin ist.
        if isSalad { return .leftovers }
        let rest: Set<String> = Set(hit.rest)
        if !rest.isDisjoint(with: blocked) || !rest.isDisjoint(with: Set(list(not[hit.food] ?? "", by: ","))) { return nil }
        if hit.food != .legumes && !rest.isDisjoint(with: dried) { return nil }
        let restText: String = hit.rest.joined(separator: " ")
        if FoodArt.isOtherFood(restText, words: hit.rest) { return nil }
        if let other = FoodArt.match(restText, language: language) {
            // Apfel- und Orangensaft ja; Tomatensaft sieht anders aus.
            guard hit.food == .juice, other == .apple || other == .lemon else { return nil }
        }
        let others: [FoodExtra] = hits(hit.rest, language: language).map(\.food)
        guard others.allSatisfy({ $0 == hit.food || hit.food.friends.contains($0) }) else { return nil }
        return hit.food
    }

    /// Treffer, die längste feste Wendung zuerst; Saft vor den Früchten, aus denen er ist.
    private static func hits(_ words: [String], language: String) -> [Hit] {
        var phrases: [Hit] = [], single: [Hit] = []
        for food in FoodExtra.allCases {
            for parts in table[language]?[food] ?? [] {
                let key: String = parts.joined(separator: " ")
                if parts.count > 1 {
                    guard words.count >= parts.count else { continue }
                    for start in 0...(words.count - parts.count) where Array(words[start..<(start + parts.count)]) == parts {
                        let rest: [String] = Array(words[..<start]) + Array(words[(start + parts.count)...])
                        phrases.append(Hit(food: food, key: key, rest: rest))
                        break
                    }
                    continue
                }
                let isEnd: Bool = key.hasPrefix("*")
                let stem: String = isEnd ? String(key.dropFirst()) : key
                guard let index = words.firstIndex(where: { isEnd ? $0.hasSuffix(stem) : $0 == stem }) else { continue }
                var rest: [String] = words
                let before: String = String(words[index].dropLast(stem.count))
                if before.isEmpty { rest.remove(at: index) } else { rest[index] = before }
                single.append(Hit(food: food, key: key, rest: rest))
            }
        }
        phrases.sort { $0.key.count > $1.key.count }
        let juice: [Hit] = single.filter { $0.food == .juice }
        return phrases + juice + single.filter { $0.food != .juice }
    }

    /// Hier läge auch `FoodArt` falsch: Süßkartoffel ist keine Kartoffel, Kokosmilch keine Milch, Leberkäse kein Käse, Obstsalat kein Blattsalat.
    /// Mangold und Grünkohl haben kein eigenes Foto: lieber die Kiste als gemischter Salat.
    static func isNoFoodArt(_ text: String, language: String) -> Bool {
        let padded: String = " " + text + " "
        let stems: [String] = wrongStems + list(wrongArtOnly[language] ?? "", by: ",")
        return stems.contains { padded.contains(" " + $0) }
    }

    static func isJuice(_ text: String, language: String) -> Bool {
        let end: String = language == "nl" ? "sap" : "saft"
        return list(text, by: " ").contains { $0.hasSuffix(end) && $0 != end }
    }

    private static func list(_ text: String, by separator: Character) -> [String] {
        text.split(separator: separator).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    /// Wortanfänge, in jeder Sprache.
    private static let wrongArt: String = """
    susskartoffel, sweet potato, patate douce, patates douces, patata dolce, patate dolci, patata americana, patate americane, zoete aardappel,
    slodki ziemniak, slodkie ziemniaki, batata doce, batatas doces, boniato, camote,
    kokosmilch, coconut milk, coconut cream, lait de coco, leche de coco, crema de coco, latte di cocco, kokosmelk, mleko kokosowe, mleczko kokosowe,
    leite de coco, leberkase, fleischkase, eierlikor, chou a la creme, choux a la creme,
    mangold, grunkohl, kale, chard, rahmspinat, creamed spinach,
    obstsalat, gurkensalat, krautsalat, bohnensalat, tomatensalat, mohrensalat, fruit salad, cucumber salad, bean salad, tuna salad, chicken salad,
    tomato salad, salade de fruits, salade de tomates, salade de concombre, ensalada de fruta, ensalada de tomate, ensalada de col,
    insalata di frutta, insalata di pomodori, insalata di mare, fruitsalade, komkommersalade, koolsalade, tonijnsalade, salada de fruta,
    salada de tomate, salatka owocowa, salatka z tunczyk
    """
    /// Auf Spanisch ist „batata“ die Süßkartoffel, auf Portugiesisch die Kartoffel.
    private static let wrongArtOnly: [String: String] = ["es": "batata", "de": "batate", "nl": "bataat, bataten", "pl": "batat"]

    private static let wrongStems: [String] = list(wrongArt, by: ",")
    /// `keys`, einmal zerlegt: je Schlüssel seine Wörter.
    private static let table: [String: [FoodExtra: [[String]]]] = keys.mapValues { foods in
        foods.mapValues { text in list(text, by: ",").map { list($0, by: " ") } }
    }

    private static let leftoverWords: Set<String> = [
        "reste", "essensreste", "leftovers", "leftover", "restes", "sobras", "avanzi", "restjes", "restje", "kliekje", "kliekjes", "resztki", "restos"
    ]

    /// Zubereitungen und Zusätze, mit denen die Sache anders aussieht.
    private static let blocked: Set<String> = Set(list("""
    chips, crisps, suppe, soup, soupe, soep, sopa, zuppa, zupa, creme, cremesuppe, veloute, sauce, sosse, saus, salsa, sugo, sos, molho, dip, pesto,
    crema, paste, pasta, puree, pure, purea, mus, ol, oil, huile, aceite, olio, olie, olej, oleo, azeite, essig, pie, pies, tart, tarte, cake, cakes, muffin,
    muffins, cookie, cookies, biscuit, biscuits, biscotti, galletas, koekjes, ciastka, bolachas, bolo, gateau, keks, kekse, eis, glace, helado, gelato,
    ijs, lody, sorbet, sorbetto, sorvete, gelado, jam, jelly, marmelade, konfiture, confiture, compote, kompott, mermelada, marmellata, dzem, compota,
    geleia, sirup, syrup, sirop, sciroppo, siroop, syrop, xarope, tee, tea, the, te, thee, herbata, cha, likor, liqueur, licor, liquore, wein, wine, vin,
    vino, wijn, wino, vinho, beer, bier, ale, cider, cidre, sidra, sidro, most, schnaps, vodka, water, wasser, eau, agua, acqua, seeds, seed, kerne, graines, semillas, semi, pitten,
    pestki, sementes, flakes, flocken, flour, mehl, farine, harina, farina, meel, bloem, maka, farinha, starch, powder, pulver, poudre, polvo, polvere,
    poeder, proszek, po, ground, gemahlen, gemahlener, moulu, moulue, molido, molida, macinato, macinata, gemalen, mielony, mielone, moido, moida,
    pickled, eingelegt, eingelegte, eingelegter, sott, sottaceto, encurtido, encurtidos, marynowane, marynowany, stuffed, gefullt, gefullte, farci,
    farcis, relleno, rellenos, ripieni, gevulde, faszerowane, recheados, burger, burgers, patty, patties, nuggets, balls, sandwich, pizza, quiche,
    risotto, curry, lasagne, lasagna, salat, salad, salade, ensalada, insalata, salatka, surowka, salada, smoothie, shake, milkshake, yogurt, bonbons,
    candy, caramel, schokolade, chocolate, brot, bread, toast, wraps, spread, aufstrich, bouillon, broth, stock, gravy, jerky, gewurz, spice, spices,
    vegan, vegane, veganer, veganes, vegetarisch, vegetarische, vegetarisches, vegetarian, vegano, vegana, veganistisch, veganistische, vegetariano,
    vegetal, vegetale, weganski, weganska, weganskie, plant
    """, by: ","))

    private static let dried: Set<String> = Set(list("""
    dried, getrocknet, getrocknete, getrockneter, trocken, sec, secs, seche, seches, sechee, sechees, seco, seca, secos, secas, secco, secca, secchi,
    secche, gedroogd, gedroogde, suszone, suszony, suszona, desidratado, desidratados, candied, kandiert, kandierter, confit
    """, by: ","))

    /// Steht eines davon daneben, ist es etwas anderes oder sieht anders aus.
    private static let not: [FoodExtra: String] = [
        .mushroom: "shiitake, oyster, porcini, enoki, king, magic, paris noir, hallucinogenes",
        .cucumber: "saure, saurer, sauer, conserva, conserve, sea, mer, mar, mare, dulce, kiszone, kiszony, konserwowe, konserwowy, malosolne, malosolny, zure",
        .banana: "macho, verde, pepper, peppers, blossom, ketchup",
        .berries: "goji, juniper, acai, ginepro",
        .grapes: "pasas, pasa, passa, passas, passolina",
        .leek: "ramson, sauvage",
        .cabbage: """
        red, rouge, rosso, rode, czerwona, roxo, roxa, lombarda, morada, sauer, bruxelles, bruselas, bruxelas, brussel, rave, rapa, kale, romanesco, nero,
        frise, chinois, china, chinese, chinesischer, napa, pekinska, kiszona, kwaszona, palmier, rolls, mer, gruner, chino, cinese, brukselska, wloska
        """,
        .cauliflower: "rice, romanesco, romanesca",
        .mince: "meat free, soja, soya, soy, lamb, fish",
        .beef: "corned, pork, lamb, gammon, tomatoes, dried, porco, cerdo, schwein, tartare, tartar, smoked, liver, tongue, tail, leber, foie, langue, higado, lengua, rabo, fegato, lingua, figado, lever",
        .ham: """
        parma, parme, parmaschinken, serrano, iberico, schwarzwalder, roher, rauwe, cru, crudo, bayonne, sec, parmenska, surowa, dojrzewajaca, beurre,
        hock, smoked, bones, beenham
        """,
        .butter: """
        peanut, almond, cashew, nut, cocoa, shea, apple, body, erdnuss, mandel, kakao, cacahuete, cacahuetes, cacahouete, cacao, amande, amandes,
        karite, marron, noix, noisette, petit, petits, haricots, haricot, mani, almendra, almendras, arachidi, mandorle, nocciole, pinda, orzechowe,
        arachidowe, kakaowe, klarowane, migdalowe, amendoim, cacau, amendoa, lettuce, chicken, kaas, bean, beans, ghee, krauter, knoblauch
        """,
        .legumes: "grune, gruner, griechische, dicke, szparagowa, verde, verdes, green, verts, sperziebonen, kaffee, coffee, tonka, soja",
        .tofu: "skin, wurst",
        .pear: "prickly, cactus, kaktus, nashi",
        .avocado: "",
        .corn: "corned, dog, dogs, baby, pop, popcorn, meal, tortillas, nuts, frito",
        .pumpkin: "butternut, spaghetti, manteiga, menina, doce, fiori, fiore, flor, flores, fleur, fleurs, blossom, blossoms",
        .beetroot: "sugar, zucker, cukrowy, cukrowe, sucre, azucar, zucchero",
        .asparagus: "",
        .ginger: "snaps, snap, shot, shots, nut, nuts, root beer, hair",
        .chili: "con, carne, doux, dulce, dolce, doce, beans, cheese",
        .juice: """
        braten, husten, fleisch, kraut, sauerkraut, ahorn, gurken, zwiebel, sellerie, birken, natur, eigener, eigenem, eigenen, own, in, im, en, em, au, w,
        al, nel, ao, no, pickle, meat, clam, viande, cuisson, roti, carne, vlees, cebolla, aloe, gemuse, vegetable, vegetables, legumes, verdura,
        verduras, groente, warzywny, warzyw
        """,
        .leftovers: "",
        .spinach: "rahm, creamed, knodel, ricotta",
        .lettuce: "lamb, lambs, mixed, mix, red, rossa, rouge, roter, rote, czerwona"
    ]

    /// Je Sprache, damit „por“ (Polnisch Lauch), „burro“ (Italienisch Butter) oder „ham“ nur dort gelten.
    private static let keys: [String: [FoodExtra: String]] = [
        "de": [
            .mushroom: "champignon, champignons, pilz, pilze, egerlinge, steinchampignons, zuchtchampignons",
            .cucumber: "gurke, gurken, salatgurke, salatgurken, schlangengurke, schlangengurken, minigurke, minigurken, landgurken",
            .banana: "banane, bananen",
            .berries: """
            beeren, erdbeere, erdbeeren, himbeere, himbeeren, heidelbeere, heidelbeeren, blaubeere, blaubeeren, brombeere, brombeeren, waldbeeren,
            beerenmischung, beerenmix
            """,
            .grapes: "traube, trauben, weintraube, weintrauben, tafeltrauben",
            .leek: "lauch, porree, lauchstange, lauchstangen",
            .cabbage: "weisskohl, kohl, kohlkopf, spitzkohl, wirsing, wirsingkohl, weisskraut",
            .cauliflower: "blumenkohl, karfiol",
            .mince: "hackfleisch, hack, rinderhack, rinderhackfleisch, schweinehack, schweinehackfleisch, gehacktes, faschiertes",
            .beef: """
            rindfleisch, rindersteak, rindersteaks, rumpsteak, rumpsteaks, rinderfilet, rinderbraten, rindergulasch, entrecote, rinderhufte, hufsteak,
            hufsteaks, rinderroulade, rinderrouladen
            """,
            .ham: "schinken, kochschinken, hinterschinken, formschinken, schinkenscheiben",
            .butter: "butter, sussrahmbutter, sauerrahmbutter, weidebutter, markenbutter",
            .legumes: """
            hulsenfruchte, linsen, rote linsen, tellerlinsen, berglinsen, belugalinsen, kichererbsen, bohnen, kidneybohnen, weisse bohnen, schwarze bohnen
            """,
            .tofu: "tofu, rauchertofu, naturtofu, seidentofu",
            .pear: "birne, birnen",
            .avocado: "avocado, avocados",
            .corn: "mais, zuckermais, maiskolben, gemusemais",
            .pumpkin: "kurbis, kurbisse, hokkaido, hokkaidokurbis, speisekurbis",
            .beetroot: "rote bete, rote beete, rote rube, rote ruben, rande, randen, rohnen",
            .asparagus: "spargel, spargelstangen, gruner spargel, weisser spargel",
            .ginger: "ingwer, ingwerknolle, ingwerwurzel",
            .chili: "chili, chilis, chilli, chillies, chilischote, chilischoten, peperoni, peperonis, jalapeno, jalapenos",
            .juice: "saft, *saft",
            .spinach: "spinat, blattspinat, babyspinat, junger spinat",
            .lettuce: "kopfsalat, kopfsalate, eisbergsalat, romanasalat",
            .leftovers: """
            reste, essensreste, nudelsalat, pastasalat, kartoffelsalat, reissalat, eiersalat, fleischsalat, wurstsalat, couscoussalat, schichtsalat
            """
        ],
        "en": [
            .mushroom: "mushroom, mushrooms, button mushrooms, chestnut mushrooms, champignons",
            .cucumber: "cucumber, cucumbers",
            .banana: "banana, bananas",
            .berries: "berries, strawberries, raspberries, blueberries, blackberries",
            .grapes: "grapes",
            .leek: "leek, leeks",
            .cabbage: "cabbage, white cabbage, savoy cabbage, pointed cabbage, green cabbage",
            .cauliflower: "cauliflower, cauliflowers",
            .mince: """
            mince, minced meat, minced beef, minced pork, beef mince, pork mince, ground beef, ground pork, ground meat
            """,
            .beef: "beef, steak, steaks, sirloin, ribeye, beef steak, rump steak",
            .ham: "ham, cooked ham",
            .butter: "butter",
            .legumes: """
            lentils, red lentils, green lentils, chickpeas, garbanzos, kidney beans, black beans, white beans, butter beans, cannellini beans, pinto beans,
            pulses, legumes
            """,
            .tofu: "tofu",
            .pear: "pear, pears",
            .avocado: "avocado, avocados",
            .corn: "corn, sweetcorn, sweet corn, corn on the cob",
            .pumpkin: "pumpkin, pumpkins",
            .beetroot: "beetroot, beetroots, beet, beets",
            .asparagus: "asparagus",
            .ginger: "ginger, ginger root",
            .chili: "chilli, chillies, chilies, chilis, chiles, chili pepper, chili peppers, chilli pepper, chilli peppers, jalapeno, jalapenos",
            .juice: "juice",
            .spinach: "spinach, baby spinach",
            .lettuce: "lettuce, lettuces, iceberg lettuce, romaine lettuce, butter lettuce",
            .leftovers: "leftovers, leftover, pasta salad, potato salad, rice salad, egg salad"
        ],
        "es": [
            .mushroom: "champinon, champinones, setas",
            .cucumber: "pepino, pepinos",
            .banana: "platano, platanos, banana, bananas",
            .berries: "fresas, fresones, frambuesas, arandanos, moras, frutos rojos, frutos del bosque",
            .grapes: "uva, uvas",
            .leek: "puerro, puerros",
            .cabbage: "repollo, col, berza",
            .cauliflower: "coliflor, coliflores",
            .mince: "carne picada, carne molida, ternera picada",
            .beef: "ternera, carne de vaca, carne de res, filete de ternera, chuleton, entrecot",
            .ham: "jamon york, jamon de york, jamon cocido",
            .butter: "mantequilla",
            .legumes: "lentejas, garbanzos, alubias, judias blancas, judias rojas, judias negras, frijoles, legumbres",
            .tofu: "tofu",
            .pear: "pera, peras",
            .avocado: "aguacate, aguacates, palta, paltas",
            .corn: "maiz, mazorca, mazorcas, elote, elotes, choclo, maiz dulce",
            .pumpkin: "calabaza, calabazas",
            .beetroot: "remolacha, remolachas, betabel, betarraga",
            .asparagus: "esparrago, esparragos",
            .ginger: "jengibre",
            .chili: "chile, chiles, guindilla, guindillas, jalapeno, jalapenos",
            .juice: "zumo, zumos, jugo, jugos",
            .spinach: "espinaca, espinacas",
            .lettuce: "lechuga, lechugas, lechuga iceberg",
            .leftovers: """
            sobras, ensalada de pasta, ensalada de arroz, ensalada de patata, ensalada de patatas, ensalada de papa, ensaladilla, ensaladilla rusa
            """
        ],
        "fr": [
            .mushroom: "champignon, champignons, champignons de paris",
            .cucumber: "concombre, concombres",
            .banana: "banane, bananes",
            .berries: "fraises, framboises, myrtilles, mures, fruits rouges",
            .grapes: "raisin, raisins",
            .leek: "poireau, poireaux",
            .cabbage: "chou, choux, chou blanc, chou vert, chou pointu",
            .cauliflower: "chou fleur, choux fleurs",
            .mince: "viande hachee, boeuf hache",
            .beef: "boeuf, steak, steaks, entrecote, entrecotes, rumsteck, bavette",
            .ham: "jambon, jambon blanc, jambon cuit",
            .butter: "beurre, beurre doux, beurre demi sel",
            .legumes: "lentilles, lentilles vertes, pois chiches, haricots rouges, haricots blancs, haricots noirs, legumineuses",
            .tofu: "tofu",
            .pear: "poire, poires",
            .avocado: "avocat, avocats",
            .corn: "mais, mais doux, epi de mais, epis de mais",
            .pumpkin: "citrouille, citrouilles, potiron, potirons, potimarron, potimarrons, courge, courges",
            .beetroot: "betterave, betteraves",
            .asparagus: "asperge, asperges",
            .ginger: "gingembre",
            .chili: "piment, piments, piment rouge, piments rouges",
            .juice: "jus",
            .spinach: "epinard, epinards, pousses d epinards",
            .lettuce: "laitue, laitues, laitue iceberg",
            .leftovers: "restes, reste, salade de pates, salade de riz, salade de pommes de terre, salade piemontaise"
        ],
        "it": [
            .mushroom: "funghi, champignon, funghi champignon",
            .cucumber: "cetriolo, cetrioli",
            .banana: "banana, banane",
            .berries: "fragole, lamponi, mirtilli, frutti di bosco",
            .grapes: "uva",
            .leek: "porro, porri",
            .cabbage: "cavolo, cavolo cappuccio, cavolo bianco, verza",
            .cauliflower: "cavolfiore, cavolfiori",
            .mince: "carne macinata, carne trita, manzo macinato, macinato di manzo, trita di manzo",
            .beef: "manzo, carne di manzo, carne bovina, bistecca di manzo",
            .ham: "prosciutto cotto",
            .butter: "burro",
            .legumes: "lenticchie, ceci, fagioli, legumi, fagioli borlotti, fagioli cannellini",
            .tofu: "tofu",
            .pear: "pera, pere",
            .avocado: "avocado",
            .corn: "mais, mais dolce, pannocchia, pannocchie",
            .pumpkin: "zucca, zucche",
            .beetroot: "barbabietola, barbabietole, rapa rossa, rape rosse",
            .asparagus: "asparago, asparagi",
            .ginger: "zenzero",
            .chili: "peperoncino, peperoncini",
            .juice: "succo, succhi",
            .spinach: "spinaci, spinacino, spinacini",
            .lettuce: "lattuga, lattughe, lattuga iceberg",
            .leftovers: "avanzi, insalata di pasta, insalata di riso, insalata di patate, insalata russa"
        ],
        "nl": [
            .mushroom: "champignon, champignons, paddenstoelen, kastanjechampignons",
            .cucumber: "komkommer, komkommers, snackkomkommers",
            .banana: "banaan, bananen",
            .berries: "aardbeien, frambozen, blauwe bessen, bosbessen, bramen, bessen, rood fruit",
            .grapes: "druif, druiven",
            .leek: "prei, preien",
            .cabbage: "kool, witte kool, spitskool, savooiekool, groene kool",
            .cauliflower: "bloemkool, bloemkolen",
            .mince: "gehakt, rundergehakt, varkensgehakt, half om half gehakt",
            .beef: "rundvlees, biefstuk, biefstukken, runderlap, runderlappen, entrecote, rundergehaktlap",
            .ham: "ham, achterham, kookham, gekookte ham, schouderham",
            .butter: "boter, roomboter",
            .legumes: "linzen, rode linzen, kikkererwten, kidneybonen, bruine bonen, witte bonen, zwarte bonen, peulvruchten",
            .tofu: "tofu, tahoe",
            .pear: "peer, peren",
            .avocado: "avocado, avocados",
            .corn: "mais, maiskolf, maiskolven",
            .pumpkin: "pompoen, pompoenen",
            .beetroot: "rode biet, rode bieten, biet, bieten, bietjes, kroot, kroten",
            .asparagus: "asperge, asperges",
            .ginger: "gember, gemberwortel",
            .chili: "chilipeper, chilipepers, rode peper, rode pepers, spaanse peper, spaanse pepers, jalapeno, jalapenos",
            .juice: "sap, *sap",
            .spinach: "spinazie, bladspinazie, babyspinazie",
            .lettuce: "kropsla, krop sla, ijsbergsla",
            .leftovers: "restjes, restje, kliekje, kliekjes, pastasalade, aardappelsalade, rijstsalade, eiersalade, huzarensalade"
        ],
        "pl": [
            .mushroom: "pieczarka, pieczarki, pieczarek",
            .cucumber: "ogorek, ogorki, ogorek zielony, ogorki zielone",
            .banana: "banan, banany",
            .berries: "truskawki, maliny, borowki, jagody, jezyny, owoce lesne",
            .grapes: "winogrona, winogrono",
            .leek: "por, pory",
            .cabbage: "kapusta, kapusta biala, mloda kapusta",
            .cauliflower: "kalafior, kalafiory",
            .mince: "mieso mielone, wolowina mielona, mielona wolowina, mielone wolowe, mieso mielone wolowe, mieso mielone wieprzowe",
            .beef: "wolowina, stek wolowy, steki wolowe, mieso wolowe",
            .ham: "szynka, szynka gotowana, szynka konserwowa",
            .butter: "maslo",
            .legumes: "soczewica, ciecierzyca, cieciorka, fasola, biala fasola, czerwona fasola, czarna fasola",
            .tofu: "tofu",
            .pear: "gruszka, gruszki",
            .avocado: "awokado, avocado",
            .corn: "kukurydza, kolba kukurydzy, kolby kukurydzy",
            .pumpkin: "dynia, dynie, dynia hokkaido",
            .beetroot: "burak, buraki, burak cwiklowy, buraki cwiklowe",
            .asparagus: "szparag, szparagi",
            .ginger: "imbir",
            .chili: "chili, papryczka chili, papryczki chili, papryka chili, ostra papryczka, ostre papryczki, jalapeno",
            .juice: "sok, soki",
            .spinach: "szpinak, mlody szpinak",
            .lettuce: "salata, salata maslowa, salata lodowa, glowka salaty",
            .leftovers: "resztki, salatka makaronowa, salatka ziemniaczana, salatka ryzowa, salatka jarzynowa, salatka z makaronem, salatka z ryzem"
        ],
        "pt": [
            .mushroom: "cogumelo, cogumelos, champignon, champignons",
            .cucumber: "pepino, pepinos",
            .banana: "banana, bananas",
            .berries: "morangos, framboesas, mirtilos, amoras, frutos vermelhos, frutas vermelhas",
            .grapes: "uva, uvas",
            .leek: "alho frances, alho poro, alho porro, alhos franceses",
            .cabbage: "repolho, repolho verde, couve branca, couve coracao",
            .cauliflower: "couve flor, couves flor",
            .mince: "carne picada, carne moida",
            .beef: "carne de vaca, carne bovina, bife, bifes, bife de vaca, vitela",
            .ham: "fiambre, presunto cozido",
            .butter: "manteiga",
            .legumes: "lentilhas, grao de bico, feijao, feijao preto, feijao branco, feijao vermelho, leguminosas",
            .tofu: "tofu",
            .pear: "pera, peras",
            .avocado: "abacate, abacates",
            .corn: "milho, milho doce, espiga de milho, macaroca",
            .pumpkin: "abobora, aboboras",
            .beetroot: "beterraba, beterrabas",
            .asparagus: "espargo, espargos, aspargo, aspargos",
            .ginger: "gengibre",
            .chili: "malagueta, malaguetas, pimenta malagueta, piripiri",
            .juice: "sumo, sumos, suco, sucos",
            .spinach: "espinafre, espinafres",
            .lettuce: "alface, alfaces, alface iceberg",
            .leftovers: "sobras, restos, salada de massa, salada de arroz, salada de batata, salada russa"
        ]
    ]
}
