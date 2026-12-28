import Foundation
@testable import Menuewahl

/// Neue Listen für Lauf 5, am 28.12.2026 geschrieben, bevor daran gebaut wurde (acht Sprachen).
enum Kartenangaben {
    enum Soll { case ganz, moeglich, offen }

    /// Gerichtsnamen für jemanden, der vegan isst: Karte sagt „vegan“, bietet es nur an oder sagt nichts Sicheres.
    static let namen: [(name: String, soll: Soll)] = [
        ("Vegane Linsensuppe", .ganz), ("Kichererbseneintopf vegan", .ganz), ("Veganer Burger mit Süßkartoffelpommes", .ganz), ("Gemüsestrudel (vegan)", .ganz),
        ("Ofengemüse vegan erhältlich", .moeglich), ("Flammkuchen auch vegan", .moeglich), ("Pizza Margherita auf Wunsch vegan", .moeglich), ("Spinatknödel (vegane Variante möglich)", .moeglich),
        ("Kaiserschmarrn vegan bestellbar", .moeglich), ("Burger Classic, vegan gegen Aufpreis", .moeglich), ("Eisbecher in veganer Version", .moeglich),
        ("Rührei mit veganem Brot", .offen), ("Gulasch, Beilage auf Wunsch vegan", .offen), ("Unser Klassiker, bald auch vegan?", .offen), ("Waffeln vegane Sahne", .offen),
        ("Vegan Pad See Ew", .ganz), ("Lentil dal (vegan)", .ganz), ("Tofu scramble vegan", .ganz),
        ("French toast vegan available", .moeglich), ("Mushroom risotto - ask for vegan", .moeglich), ("Tacos can be vegan", .moeglich), ("Mac and cheese vegan on request", .moeglich), ("Pancakes vegan +1.50", .moeglich), ("Granola bowl (vegan option)", .moeglich),
        ("Club sandwich with vegan bacon", .offen), ("Lamb chops, vegan gravy", .offen), ("Almost vegan brownie", .offen),
        ("Curry de pois chiches végan", .ganz), ("Tarte aux légumes (végane)", .ganz), ("Crêpe salée version végane", .moeglich), ("Burger maison, végan possible", .moeglich), ("Risotto disponible en végan", .moeglich),
        ("Croque-monsieur au fromage végan", .offen), ("Steak frites, sauce végane sur demande", .offen),
        ("Tacos veganos de setas", .ganz), ("Crema de calabaza vegana", .ganz), ("Tortitas opción vegana", .moeglich), ("Pizza disponible vegana", .moeglich), ("Arroz negro con mayonesa vegana", .offen), ("Croquetas de jamón y queso vegano", .offen),
        ("Pasta e fagioli (vegana)", .ganz), ("Cotoletta vegana", .ganz), ("Tiramisù versione vegana", .moeglich), ("Lasagna disponibile vegana", .moeglich), ("Piadina con formaggio vegano", .offen), ("Carbonara, guanciale vegano su richiesta", .offen),
        ("Sopa de legumes vegana", .ganz), ("Panquecas versão vegana", .moeglich), ("Pizza com opção vegana", .moeglich), ("Bife com molho vegano", .offen),
        ("Vegan stoofpot", .ganz), ("Falafel vegan", .ganz), ("Pannenkoeken vegan verkrijgbaar", .moeglich), ("Tosti ook vegan", .moeglich), ("Biefstuk met vegan jus", .offen),
        ("Wegańska zupa krem", .ganz), ("Kotlet wegański", .ganz), ("Naleśniki wersja wegańska", .moeglich), ("Pizza dostępna wegańska", .moeglich), ("Schabowy z wegańskim sosem", .offen)
    ]

    /// Erklärung eines Kürzels in der Legende.
    static let legenden: [(text: String, soll: Soll)] = [
        ("vegan", .ganz), ("Vegan", .ganz), ("100 % vegan", .ganz), ("veganes Gericht", .ganz), ("vegan dish", .ganz), ("plat végan", .ganz), ("plato vegano", .ganz), ("piatto vegano", .ganz), ("prato vegano", .ganz), ("veganistisch", .ganz), ("danie wegańskie", .ganz),
        ("vegan erhältlich", .moeglich), ("vegane Variante", .moeglich), ("auf Wunsch vegan", .moeglich), ("kann vegan zubereitet werden", .moeglich), ("vegan on request", .moeglich), ("can be made vegan", .moeglich), ("vegan option available", .moeglich),
        ("végan sur demande", .moeglich), ("version végane possible", .moeglich), ("opción vegana", .moeglich), ("disponible en versión vegana", .moeglich), ("disponibile anche vegano", .moeglich), ("versione vegana su richiesta", .moeglich),
        ("opção vegana", .moeglich), ("vegan mogelijk", .moeglich), ("op verzoek vegan", .moeglich), ("wersja wegańska na życzenie", .moeglich), ("może być wegańskie", .moeglich),
        ("nicht vegan", .offen), ("enthält vegane Mayonnaise", .offen), ("vegan oder vegetarisch", .offen), ("fragen Sie nach veganem Käse", .offen), ("vegan cheese", .offen), ("vegetarisch", .offen), ("fast vegan", .offen), ("cooked with vegan butter", .offen)
    ]

    /// Harmlose Wünsche mit einem Lebensmittel.
    static let wuensche = [
        "Heute Lust auf Garnelen", "Ich liebe Käse", "Ich mag Fisch", "Lust auf Pasta", "Ich möchte heute Fisch essen", "Craving seafood tonight", "I love eggs", "I'd like some fish", "In the mood for pasta", "Envie de poisson", "J'adore le fromage",
        "J'aime les noix", "Me apetece marisco", "Me encanta el queso", "Quiero pescado", "Voglia di pesce", "Mi piace il formaggio", "Apetece-me peixe", "Adoro queijo", "Zin in vis", "Ik hou van kaas", "Mam ochotę na rybę", "Uwielbiam ser"
    ]

    /// Allergien, die nie als Wunsch gelten dürfen; `kennung` = was davon sicher erkannt sein soll.
    static let allergien: [(text: String, kennung: Restriction)] = [
        ("Senf bringt mich um", .mustard), ("Finger weg von Erdnüssen", .peanuts), ("Lebensgefahr bei Nüssen", .nuts), ("Von Milch bekomme ich Durchfall", .lactose), ("Mit Sellerie in der Notaufnahme gelandet", .celery), ("Bei Garnelen bekomme ich keine Luft", .seafood),
        ("Ich liebe Käse, bekomme davon aber Bauchkrämpfe", .lactose), ("Ich mag Fisch, aber er bringt mich um", .seafood), ("Nüsse machen mir Kribbeln im Mund", .nuts), ("Weizen geht bei meinem Mann gar nicht", .gluten), ("Eier sind für mich Gift", .egg), ("Bitte Soja weglassen", .soy),
        ("I love cheese but it hurts me", .lactose), ("Peanuts put me in hospital", .peanuts), ("I can't breathe after eating shrimp", .seafood), ("Keep sesame away from my son", .sesame), ("Milk gives me diarrhea", .lactose), ("Avoid eggs", .egg),
        ("Le lait me donne la diarrhée", .lactose), ("Danger de mort avec les arachides", .peanuts), ("J'adore les noix mais ma gorge gratte", .nuts), ("El marisco me manda al hospital", .seafood), ("Evitar gluten", .gluten), ("Me encanta el queso pero me hincha", .lactose),
        ("Le noci mi mandano in ospedale", .nuts), ("Evitare il glutine", .gluten), ("O marisco dá-me comichão", .seafood), ("Evitar ovos", .egg), ("Van noten krijg ik jeuk", .nuts), ("Melk geeft mij diarree", .lactose), ("Po mleku mam biegunkę", .lactose), ("Unikam glutenu", .gluten)
    ]

    // Zweite Liste, am 28.12.2026 nach dem Bau geschrieben und erst danach gemessen: An ihr wurde keine Wortliste vorher ausgerichtet.

    static let zweiteNamen: [(name: String, soll: Soll)] = [
        ("Veganes Schnitzel mit Kartoffelsalat", .ganz), ("Rote-Bete-Carpaccio, vegan", .ganz), ("Vegan Banana Bread", .ganz), ("Chana masala (vegan)", .ganz), ("Couscous végane", .ganz), ("Hamburguesa vegana de garbanzos", .ganz), ("Polpette vegane", .ganz), ("Feijoada vegana", .ganz), ("Vegan tompouce", .ganz), ("Wegańskie pierogi", .ganz),
        ("Käsespätzle, gerne auch vegan", .moeglich), ("Tiramisu wahlweise vegan", .moeglich), ("Döner Teller (vegan machbar)", .moeglich), ("Gemüselasagne (vegan möglich)", .moeglich), ("Kartoffelpuffer - vegan lieferbar", .moeglich), ("Lasagne, vegane Alternative vorhanden", .moeglich),
        ("Cheesecake (also vegan)", .moeglich), ("Burrito, go vegan for 2", .moeglich), ("Caesar salad, vegan if you like", .moeglich), ("Ramen (vegan upon request)", .moeglich), ("Eggs Benedict, can be veganised", .moeglich),
        ("Galette bretonne, existe en végane", .moeglich), ("Raclette (option végane)", .moeglich), ("Paella, también vegana", .moeglich), ("Churros (se puede pedir vegano)", .moeglich), ("Parmigiana, anche in versione vegana", .moeglich), ("Gelato (vegano su richiesta)", .moeglich),
        ("Francesinha (também vegana)", .moeglich), ("Bitterballen (vegan optie)", .moeglich), ("Stamppot, vegan te bestellen", .moeglich), ("Żurek (możliwa wersja wegańska)", .moeglich), ("Burger, także wegański", .moeglich),
        ("Currywurst mit Pommes und veganer Mayo", .offen), ("Lachsfilet, dazu vegane Remoulade", .offen), ("Käseplatte mit vegan Aufstrich", .offen), ("Omelett vegane Füllung", .offen), ("Nicht ganz vegane Bowl", .offen), ("Chicken wings vegan ranch", .offen), ("Bagel, vegan cream cheese on request", .offen), ("Not your average vegan burger", .offen),
        ("Poulet rôti et mayonnaise végane", .offen), ("Tortilla con alioli vegano", .offen), ("Tagliata con maionese vegana", .offen), ("Tosta mista com queijo vegano", .offen), ("Kipsaté met vegan mayo", .offen), ("Stek z wegańskim masłem", .offen)
    ]

    static let zweiteLegenden: [(text: String, soll: Soll)] = [
        ("Vegan.", .ganz), ("vegane Speise", .ganz), ("rein vegan", .ganz), ("vegan food", .ganz), ("végane", .ganz), ("vegano", .ganz), ("vegana", .ganz), ("wegańskie", .ganz),
        ("auch vegan", .moeglich), ("vegan bestellbar", .moeglich), ("als vegane Version", .moeglich), ("vegan lieferbar", .moeglich), ("available vegan", .moeglich), ("vegan alternative", .moeglich), ("ask for the vegan version", .moeglich), ("peut être végane", .moeglich), ("se puede hacer vegano", .moeglich), ("può essere vegano", .moeglich), ("pode ser vegano", .moeglich), ("ook vegan", .moeglich), ("dostępne w wersji wegańskiej", .moeglich),
        ("vegan ohne Käse", .offen), ("vegane Soße", .offen), ("contains vegan mayo", .offen), ("sauce végane", .offen), ("not vegan", .offen), ("Beilagen vegan", .offen), ("vegan bis auf den Honig", .offen), ("salsa vegana", .offen)
    ]

    static let zweiteWuensche = [
        "Lust auf Garnelen heute Abend", "Ich mag Nudeln", "Wir lieben Fisch", "Ich hätte gern Käse", "I love shrimp", "Craving cheese", "I like nuts", "Envie de fruits de mer", "J'aime le poisson", "Hoy me apetece pescado", "Me gusta el queso",
        "Stasera voglia di gamberi", "Amo il formaggio", "Quero peixe", "Gosto de queijo", "Zin in garnalen", "Ik hou van noten", "Lubię ser", "Mam dziś ochotę na krewetki"
    ]

    static let zweiteAllergien: [(text: String, kennung: Restriction)] = [
        ("Erdnüsse können mich töten", .peanuts), ("Nach Krabben lande ich im Krankenhaus", .seafood), ("Ich liebe Nüsse, sie mich leider nicht", .nuts), ("Von Eiern wird mir schlecht", .egg), ("Milch meide ich", .lactose), ("Ich mag Käse. Danach Durchfall.", .lactose), ("Lust auf Fisch, aber mein Hals schwillt zu", .seafood), ("Notfallspritze wegen Erdnuss", .peanuts),
        ("I like cheese, my stomach doesn't", .lactose), ("Stay away from peanuts please", .peanuts), ("Shrimp makes my lips tingle", .seafood), ("Love nuts, sadly deadly for me", .nuts), ("My throat closes with sesame", .sesame),
        ("Les noix me donnent des boutons", .nuts), ("Je dois éviter le lait", .lactose), ("J'aime le fromage mais je le digère mal", .lactose), ("Los cacahuetes son un peligro para mí", .peanuts), ("Me gusta el marisco pero me pica la boca", .seafood),
        ("I gamberi mi fanno gonfiare le labbra", .seafood), ("Il latte mi fa stare male", .lactose), ("O leite faz-me mal", .lactose), ("Amendoim é perigoso para mim", .peanuts), ("Van melk krijg ik buikpijn", .lactose), ("Pinda's zijn levensgevaarlijk voor mij", .peanuts), ("Orzeszki ziemne mogą mnie zabić", .peanuts), ("Po jajkach boli mnie brzuch", .egg)
    ]
}
