import Foundation

/// Häufige Auslöser außerhalb der festen Liste („Kiwi“, „Knoblauch“) in acht Sprachen: So steht die Zutat auf der Bestellkarte in der
/// Sprache des Lokals, und die Prüfung am Gerät findet sie auch auf einer fremden Karte. Schreibweise der Suchwörter wie in `Allergenwoerter`.
struct Zutat: Equatable {
    /// Reihenfolge: de, en, fr, es, it, pt, nl, pl.
    let namen: [String]
    let suche: String
    /// Gerichte und Teilwörter, die nur beim Aussortieren zählen.
    var gerichte = ""
    var nicht = ""

    func name(_ sprache: String) -> String {
        let stelle = AppLanguageChoice.supported.firstIndex(of: String(sprache.prefix(2)).lowercased()) ?? 1
        return namen[stelle]
    }

    /// Die Zutat zu einem getippten Eintrag; `nil` = kennt die App nicht, dann bleibt er im Wortlaut.
    static func zu(_ eintrag: String) -> Zutat? {
        let worte = Allergenpruefung.woerter(eintrag)
        guard (1...3).contains(worte.count) else { return nil }
        let gefunden = genannt(worte)
        guard gefunden.count == 1, let eine = gefunden.first else { return nil }
        // „Kiwi Mango“ ist mehr als Kiwi: Erklärt die Zutat nur einen Teil der Wörter, bliebe der Rest im Satz fürs Personal unerwähnt.
        let eigene = Set(eine.namen.flatMap { Allergenpruefung.woerter($0) })
        let erklaert: Int = worte.filter { eigene.contains($0) || genannt([$0]).contains(eine) }.count
        return erklaert == 0 || erklaert == worte.count ? eine : nil
    }

    /// Steht eine der Zutaten eines getippten Eintrags in den Texten?
    static func steckt(_ eintrag: String, in texte: [Allergenpruefung.Suchtext]) -> Bool {
        genannt(Allergenpruefung.woerter(eintrag)).contains { $0.steckt(in: texte) }
    }

    static func genannt(_ worte: [String]) -> [Zutat] {
        let text = [Allergenpruefung.roh(worte)]
        return alle.filter { Allergenpruefung.steht($0.suche, nicht: $0.nicht, in: text) }
    }

    func steckt(in texte: [Allergenpruefung.Suchtext]) -> Bool {
        Allergenpruefung.steht(suche + ", " + gerichte, nicht: nicht, in: texte)
    }

    private static func eine(_ namen: String, _ suche: String, _ gerichte: String = "", nicht: String = "") -> Zutat {
        Zutat(namen: namen.components(separatedBy: "|"), suche: suche, gerichte: gerichte, nicht: nicht)
    }

    static let alle: [Zutat] = [
        eine("Kiwi|kiwi|kiwi|kiwi|kiwi|kiwi|kiwi|kiwi", "kiwi"),
        eine("Mais|corn|maïs|maíz|mais|milho|maïs|kukurydza", "=mais, maisk, maism, maisst, =corn, sweetcorn, =maiz, milho, kukurydz", "polenta, nacho"),
        eine("Tomate|tomato|tomate|tomate|pomodoro|tomate|tomaat|pomidor", "tomat, tomaat, pomodor, pomidor", "ketchup, gazpacho, salmorejo, marinara, arrabbiat, bolognes, pizza"),
        eine("Erdbeere|strawberry|fraise|fresa|fragola|morango|aardbei|truskawka", "erdbeer, strawberr, fraise, =fresa, =fresas, fragol, morango, aardbei, truskaw", "eton mess"),
        eine("Apfel|apple|pomme|manzana|mela|maçã|appel|jabłko", "apfel, =apple, =apples, =pomme, manzan, =mela, =mele, =maca, =macas, =appel, appelt, jablk", "tarte tatin, waldorf",
             nicht: "pomme de terre, granatapfel, erdapfel"),
        eine("Banane|banana|banane|plátano|banana|banana|banaan|banan", "banan, banaan, platano", "banoffee"),
        eine("Zitrusfrüchte|citrus fruit|agrumes|cítricos|agrumi|citrinos|citrusvruchten|cytrusy",
             "zitrus, zitron, citrus, citron, lemon, limon, limett, =lime, =orange, =orangen, agrum, citric, citrin, arancia, laranja, limao, naranja, cytrus, cytryn, sinaas", "ceviche"),
        eine("Pfirsich|peach|pêche|melocotón|pesca|pêssego|perzik|brzoskwinia", "pfirsich, =peach, peaches, =peche, =peches, melocoton, =pesca, =pesche, pessego, perzik, brzoskwin", "bellini"),
        eine("Ananas|pineapple|ananas|piña|ananas|ananás|ananas|ananas", "ananas, pineapple, =pina", "hawai"),
        eine("Avocado|avocado|avocat|aguacate|avocado|abacate|avocado|awokado", "avocado, =avocat, aguacat, abacate, awokado", "guacamol"),
        eine("Zwiebeln|onion|oignon|cebolla|cipolla|cebola|ui|cebula", "zwiebel, onion, oignon, cebolla, cipoll, cebola, =ui, =uien, uiens, cebul", "schalott, shallot"),
        eine("Knoblauch|garlic|ail|ajo|aglio|alho|knoflook|czosnek", "knoblauch, garlic, =ail, =ajo, =ajos, =aglio, =alho, knoflook, czosn", "aioli, alioli, tzatziki, zaziki, pesto"),
        eine("Paprika|bell pepper|poivron|pimiento|peperone|pimento|paprika|papryka", "paprik, bell pepper, poivron, pimient, peperon, =pimento, papryk", "ratatouill, peperonat, ajvar"),
        eine("Pilze|mushrooms|champignons|setas|funghi|cogumelos|paddenstoelen|grzyby", "pilz, mushroom, champignon, =seta, =setas, fungh, cogumel, paddenst, grzyb", "porcini, truffel, truffe, tartuf, stroganoff"),
        eine("Karotte|carrot|carotte|zanahoria|carota|cenoura|wortel|marchew", "karott, mohre, carrot, carott, zanahor, carota, =carote, cenoura, wortel, marchew"),
        eine("Erbsen|peas|petits pois|guisantes|piselli|ervilhas|erwten|groszek", "^erbse, =pea, =peas, petits pois, guisant, pisell, ervilh, ^erwt, =groszek", "zuckerschot"),
        eine("Kichererbsen|chickpeas|pois chiches|garbanzos|ceci|grão-de-bico|kikkererwten|ciecierzyca",
             "kichererb, chickpea, pois chiche, garbanz, =ceci, grao de bico, kikkererwt, ciecierz", "hummus, humus, houmous, falafel"),
        eine("Buchweizen|buckwheat|sarrasin|trigo sarraceno|grano saraceno|trigo-sarraceno|boekweit|gryka", "buchweiz, buckwheat, sarrasin, sarracen, saracen, boekweit, =gryka, =gryke, grycz", "=soba, blini"),
        eine("Zimt|cinnamon|cannelle|canela|cannella|canela|kaneel|cynamon", "=zimt, zimts, cinnamon, cannelle, canela, cannella, kaneel, cynamon"),
        eine("Koriander|coriander|coriandre|cilantro|coriandolo|coentros|koriander|kolendra", "koriander, coriand, cilantro, coentro, kolendr"),
        eine("Huhn|chicken|poulet|pollo|pollo|frango|kip|kurczak", "huhn, hahnch, chicken, poulet, =pollo, frango, galinha, =kip, kipf, kurcz", nicht: "huhnerei"),
        eine("Rindfleisch|beef|bœuf|vacuno|manzo|carne de vaca|rundvlees|wołowina", "=rind, rinder, rinds, rindfl, beef, boeuf, vacuno, manzo, =vaca, rundvl, runder, wolow", "tafelspitz, bresaola, pastrami, ternera"),
        eine("Fruktose|fructose|fructose|fructosa|fruttosio|frutose|fructose|fruktoza", "fruktos, fructos, fruttosi, =frutose, fruktoz"),
        eine("Histamin|histamine|histamine|histamina|istamina|histamina|histamine|histamina", "histamin, istamin"),
        eine("Glutamat|MSG|glutamate|glutamato|glutammato|glutamato|glutamaat|glutaminian", "glutam, =msg")
    ]
}
