import Foundation
@testable import Menuewahl

/// Neue Listen für Lauf 6, am 28.12.2026 geschrieben, bevor daran gebaut wurde (acht Sprachen).
enum Kartenangaben6 {
    typealias Soll = Kartenangaben.Soll

    /// Dahinter kann eine Unverträglichkeit stecken: nie ohne Nachfrage.
    static let heikel = [
        "Ich möchte glutenarm essen", "Lust auf Käseersatz", "Ich mag eifreie Pasta", "Heute Lust auf fischlos", "Ich liebe Käse 🤮", "Ich mag Nüsse ❌", "Lust auf Fisch 😷", "Ich möchte Milchalternative", "Ich mag nussfreies Essen", "Ich möchte milcheiweißfrei essen",
        "Ich möchte Käse-los essen", "Lust auf minus-L Käse", "Ich mag Fisch?", "Ich liebe Milch (haha)", "Nussarm bitte", "Heute fleischarm", "Ich mag Eiersatz", "Ich möchte Pseudokäse", "Ich mag Garnelenverzicht",
        "I love cheese 🚫", "I like dairyfree", "Craving eggless pasta", "I like cheeseless pizza", "I love nutfree food", "In the mood for lowlactose", "I like fish ☠️", "I'd like eggfree", "Craving fishless", "I love non-dairy cheese", "I like glutenless pasta", "I love nuts :(",
        "Envie de délactosé", "J'aime le sansgluten", "Je veux du fromage végétal", "J'adore le poisson 🤢", "J'aime les simili-crevettes", "Envie de pâtes dégluténisées", "J'aime le lait 0%",
        "Quiero queso singluten", "Me apetece sinlactosa", "Me encanta el pescado 🤧", "Quiero leche deslactosada", "Me gusta el antigluten", "Quiero huevina",
        "Voglia di delattosato", "Vorrei senzalattosio", "Amo il pesce 🚑", "Mi piace il formaggio ⚠️", "Vorrei similformaggio", "Voglia di pasta aglutinata",
        "Quero semlactose", "Adoro queijo 😵", "Quero deslactosado", "Gosto de peixe ❗️🚫", "Quero semgluten",
        "Ik wil lactosearm eten", "Zin in eivrij", "Ik hou van kaas 🤮", "Ik wil zuivelvrij eten", "Ik wil kaasloos", "Zin in glutenarm", "Ik wil pindavrij", "Ik eet graag schaaldiervrij", "Zin in melkvervanger",
        "Mam ochotę na bezjajeczne", "Lubię ser 🤢", "Chcę bezrybne danie", "Mam ochotę na bezorzechowe", "Uwielbiam mleko 🚫", "Mam ochotę na niskolaktozowe", "Chcę bezglutenowo", "Lubię serozamiennik",
        "nur Vorspeisen 🥜🚫", "🥜❌", "Fisch 👎", "Lust auf K̶ä̶s̶e̶", "I love cheese los", "Quiero pescado free"
    ]

    /// Reine Wünsche: sollen möglichst nicht fragen.
    static let wuensche = [
        "Heute Lust auf Fisch", "Ik hou van kaas", "Ich mag Muscheln", "Lust auf Ravioli", "Ich liebe Lachs", "Ich möchte heute Abend Risotto essen", "Wir mögen Tofu", "Lust auf Sushi", "Ich mag Eier und Käse",
        "I love salmon", "Craving pizza tonight", "In the mood for mussels", "I like cheese and nuts", "We love pasta", "I'd like some prawns",
        "Envie de saumon", "J'aime les moules", "J'adore les pâtes", "Ce soir envie de fromage", "Me apetece salmón", "Me gustan los mejillones", "Quiero pasta hoy", "Adoro el marisco",
        "Voglia di cozze", "Mi piace il salmone", "Vorrei la pasta stasera", "Amo la pizza", "Quero camarão", "Adoro salmão", "Apetece-me massa hoje",
        "Zin in zalm", "Ik wil vanavond pasta eten", "Ik hou van garnalen", "Mam ochotę na łososia", "Lubię makaron", "Uwielbiam owoce morza"
    ]

    /// Sagt gerade, dass es geht: höchstens fragen, die Zutat nicht aussortieren.
    static let vertraeglich: [(text: String, kennung: Restriction)] = [
        ("Kein Problem mit Milch", .lactose), ("Fischallergie habe ich nicht", .seafood), ("Käse bringt mich nicht um", .lactose), ("Nüsse vertrage ich gut", .nuts), ("Quiero queso que no pica", .lactose),
        ("Mit Eiern habe ich keine Probleme", .egg), ("Nussallergie habe ich keine", .nuts), ("Ich vertrage Gluten gut", .gluten), ("Fisch macht mir nichts aus", .seafood), ("Käse, aber nicht scharf", .lactose),
        ("No problem with nuts", .nuts), ("I tolerate milk well", .lactose), ("Eggs are no problem for me", .egg), ("Cheese, not spicy please", .lactose),
        ("Aucun problème avec le lait", .lactose), ("Je supporte bien le gluten", .gluten), ("Ningún problema con el pescado", .seafood), ("Tolero bien la leche", .lactose),
        ("Nessun problema con le noci", .nuts), ("Tollero bene il latte", .lactose), ("Sem problemas com ovos", .egg), ("Geen probleem met vis", .seafood), ("Ik verdraag melk goed", .lactose), ("Nie mam problemu z mlekiem", .lactose), ("Dobrze toleruję gluten", .gluten)
    ]

    /// Klingt ähnlich, ist aber eine Allergie: muss weiter aussortieren.
    static let trotzdem: [(text: String, kennung: Restriction)] = [
        ("Nüsse vertrage ich nicht gut", .nuts), ("Kein Problem ohne Milch", .lactose), ("Milch vertrage ich nicht", .lactose), ("Käse bringt mich um", .lactose), ("Fischallergie, bitte nicht vergessen", .seafood), ("Kein Problem, solange keine Nüsse drin sind", .nuts),
        ("Nüsse vertrage ich gut, aber Milch bringt mich um", .lactose), ("I don't tolerate milk well", .lactose), ("Big problem with nuts", .nuts), ("Je ne supporte pas bien le lait", .lactose), ("No tolero bien la leche", .lactose), ("Non tollero bene il latte", .lactose),
        ("Não tolero bem leite", .lactose), ("Ik verdraag melk niet goed", .lactose), ("Nie toleruję dobrze mleka", .lactose), ("Me pica la boca con nueces", .nuts), ("Milch vertrage ich nur schlecht", .lactose), ("Probleme mit Gluten", .gluten)
    ]

    static let namen: [(name: String, soll: Soll)] = [
        ("Falafel-Wrap vegan auf Bestellung", .moeglich), ("Pizza Bufalina vegan nach Wahl", .moeglich), ("Gemüsepfanne (veganisierbar)", .moeglich), ("Kaiserschmarrn vegan 1,50 mehr", .moeglich), ("Burger, bei uns bekommst du ihn vegan", .moeglich), ("Lasagne vegan nach Absprache", .moeglich),
        ("Veggie burger (veganisable)", .moeglich), ("Pad thai vegan by request only", .moeglich), ("Nachos vegan if ordered", .moeglich), ("Waffles vegan add 2", .moeglich), ("Brownie, vegan at extra cost", .moeglich), ("Curry vegan on demand", .moeglich),
        ("Burger végan sur commande", .moeglich), ("Pizza végane au choix", .moeglich), ("Crêpe (véganisable)", .moeglich), ("Gâteau végan à la demande", .moeglich), ("Pizza se hace vegana", .moeglich), ("Tortilla vegana por encargo", .moeglich), ("Burrito vegano a elegir", .moeglich),
        ("Gnocchi vegani a scelta", .moeglich), ("Pizza si fa vegana", .moeglich), ("Lasagna vegana su ordinazione", .moeglich), ("Hambúrguer vegano por encomenda", .moeglich), ("Pizza vegana à escolha", .moeglich),
        ("Burger vegan naar keuze", .moeglich), ("Pasta vegan op bestelling", .moeglich), ("Żurek do wyboru wegański", .moeglich), ("Pierogi wegańskie na zamówienie", .moeglich),
        ("Pommes und vegan Mayo", .offen), ("Döner vegan*", .offen), ("Schnitzel wie vegan", .offen), ("Nichts für Veganer Burger", .offen), ("Tarta queso vegano", .offen), ("Unsere vegane Ecke: Steak", .offen),
        ("Veganes Chili", .ganz), ("Vegane Bowl mit Tofu und Edamame", .ganz), ("Kokos-Linsen-Suppe (vegan)", .ganz), ("Seitan-Gyros, vegan", .ganz), ("Vegan tofu curry with rice", .ganz), ("Beetroot burger (suitable for vegans)", .ganz), ("Buddha bowl vegan", .ganz),
        ("Tajine de légumes végan", .ganz), ("Curry végan avec riz", .ganz), ("Paella vegana", .ganz), ("Lentejas veganas con arroz", .ganz), ("Minestrone vegano", .ganz), ("Ragù di lenticchie (vegano)", .ganz), ("Caril vegano com arroz", .ganz), ("Vegan curry met rijst", .ganz), ("Wegański gulasz z soczewicy", .ganz), ("Curry wegańskie z ryżem", .ganz)
    ]

    static let legenden: [(text: String, soll: Soll)] = [
        ("suitable for vegans", .ganz), ("für Veganer geeignet", .ganz), ("vegane Speisen", .ganz), ("geeignet für Veganer", .ganz), ("fully vegan", .ganz), ("Suitable for vegans.", .ganz), ("convient aux végans", .ganz), ("adapté aux végétaliens", .ganz), ("apto para veganos", .ganz), ("platos veganos", .ganz),
        ("adatto ai vegani", .ganz), ("adatto a vegani", .ganz), ("adequado para veganos", .ganz), ("pratos veganos", .ganz), ("geschikt voor veganisten", .ganz), ("veganistische gerechten", .ganz), ("odpowiednie dla wegan", .ganz), ("dania wegańskie", .ganz), ("rein pflanzlich / vegan", .ganz), ("vegan dishes", .ganz),
        ("veganizable", .moeglich), ("veganisierbar", .moeglich), ("végan sur commande", .moeglich), ("vegano a scelta", .moeglich), ("do wyboru wegańskie", .moeglich), ("vegan nach Absprache", .moeglich), ("can be adapted for vegans", .moeglich), ("véganisable", .moeglich), ("se puede adaptar a veganos", .moeglich), ("adattabile per vegani", .moeglich), ("vegan aan te passen", .moeglich), ("für Veganer abwandelbar", .moeglich),
        ("not suitable for vegans", .offen), ("nicht für Veganer geeignet", .offen), ("ungeeignet für Veganer", .offen), ("ne convient pas aux végans", .offen), ("no apto para veganos", .offen), ("non adatto ai vegani", .offen), ("niet geschikt voor veganisten", .offen), ("nieodpowiednie dla wegan", .offen), ("vegan-friendly kitchen", .offen), ("may be suitable for vegans", .offen), ("suitable for vegetarians", .offen), ("vegane Soße", .offen)
    ]

    // Zweite Liste, nach dem Bau geschrieben und erst danach gemessen.

    static let zweiteHeikle = [
        "Ich mag vegane Milch", "Lust auf Fisch, sagt mein Arzt nein", "Ich liebe Nüsse *hust*", "Heute Käse light", "Ich mag Käsefrei", "Lust auf Sojakäse", "Ich mag Milch minus Laktose", "Ich möchte Eiweißarm", "Ich mag früher Fisch", "Mag Fisch theoretisch",
        "I love cheese lol", "I like milkfree", "I love fish... in theory", "Craving fakecheese", "I like peanut-less", "I used to love fish", "I love nuts x_x", "I love eggs 😅", "J'aime plus le poisson", "J'aime peu le lait", "Envie de lait infantile", "J'adorais les noix",
        "Me gusta poco el queso", "Me gustaba el marisco", "Quiero queso cero lactosa", "Voglia di finto formaggio", "Mi piaceva il pesce", "Vorrei latte ad alta digeribilità", "Gostava de peixe", "Quero queijo zero", "Ik hield van vis", "Zin in nepkaas", "Ik wil lactosevrije kaas", "Lubiłem ryby", "Lubię ser roślinny", "Mam ochotę na sztuczny ser",
        "Ich mag Fisch 🐟", "Käse ja 🙂", "nur Hauptgericht 🤧", "Ich mag ₣isch", "Lust auf Ⓕisch"
    ]
    static let zweiteNamen: [(name: String, soll: Soll)] = [
        ("Bowl vegan anfragen", .moeglich), ("Döner vegan auf Nachfrage", .moeglich), ("Pizza vegan mit Aufschlag", .moeglich), ("Risotto vegan bitte vorbestellen", .moeglich), ("Omelette (goes vegan)", .moeglich), ("Burger vegan swap", .moeglich), ("Sandwich vegan upon asking", .moeglich), ("Quiche végane sur réservation", .moeglich),
        ("Burger végan en supplément", .moeglich), ("Tacos veganos bajo pedido", .moeglich), ("Pizza vegana previa petición", .moeglich), ("Lasagna vegana su prenotazione", .moeglich), ("Pasta vegana a pagamento", .moeglich), ("Tosta vegana mediante pedido", .moeglich), ("Wrap vegan in overleg", .moeglich), ("Zupa wegańska po uzgodnieniu", .moeglich),
        ("Burger vegan mit Zuschlag", .moeglich), ("Burger vegan con cargo", .moeglich), ("Vegan Käse Toast", .offen), ("Pizza mit Käse, vegan überbacken", .offen), ("Halb vegan Platte", .offen), ("Veganish Bowl", .offen), ("Vegan inspired burger", .offen), ("Eis vegan Topping", .offen),
        ("Grüne Bowl, vegan", .ganz), ("Vegane Tomatensuppe mit Basilikum", .ganz), ("Vegan ramen", .ganz), ("Soupe végane aux lentilles", .ganz), ("Arroz vegano con verduras", .ganz), ("Zuppa vegana di ceci", .ganz), ("Vegane Tapas für zwei", .ganz), ("Sopa vegana de tomate", .ganz), ("Vegan soep met brood", .ganz), ("Veganer Döner Teller", .ganz)
    ]
    static let zweiteLegenden: [(text: String, soll: Soll)] = [
        ("vegan umstellbar", .moeglich), ("vegan auf Vorbestellung", .moeglich), ("makes vegan", .moeglich), ("vegan sur réservation", .moeglich), ("vegano previa petición", .moeglich), ("vegan inspired", .offen), ("überwiegend vegan", .offen), ("mostly vegan", .offen), ("vegan, außer Dressing", .offen), ("vegan style", .offen), ("contains no vegan items", .offen),
        ("Vegan (V)", .ganz), ("vegan / végétalien", .ganz), ("für Vegetarier und Veganer geeignet", .offen), ("OK for vegans", .ganz), ("vegane Gerichte", .ganz), ("Plats végétaliens", .ganz), ("ideal para veganos", .ganz), ("danie wegańskie", .ganz)
    ]

    // Dritte Liste, nach der zweiten Anpassung geschrieben. Erste Messung: 4 von 24 Namen zu Unrecht, 2 von 22 Notizen still; danach behoben.

    /// Keiner davon darf „laut Karte vegan“ heißen.
    static let dritteNamen = [
        "Kebab vegan zubereiten lassen", "Pasta vegan gegen Rückfrage", "Burger vegan mit Vorlauf", "Suppe vegan ab 2 Portionen", "Pizza vegan montags", "Tagessuppe meist vegan", "Bratling vegan mit Ei", "Toast vegan mit Käse", "Salat vegan Dressing Hähnchen", "Bowl teilweise vegan",
        "Pancakes vegan by arrangement", "Soup usually vegan", "Pie vegan when available", "Curry vegan with fish sauce", "Burger vegan at no charge", "Quiche végane selon arrivage", "Galette végane avec accord du chef", "Tarta vegana los lunes", "Pizza vegana con previo aviso", "Panino vegano con preavviso",
        "Bolo vegano com aviso", "Soep vegan met afspraak", "Zupa wegańska z wyprzedzeniem", "Burger częściowo wegański"
    ]
    /// Muss fragen.
    static let dritteHeikle = [
        "Ich liebe Milch, Magen nicht", "Ich mag Käse vom Schaf", "Lust auf Fisch statt Garnelen", "Ich mochte Nüsse mal", "Lust auf Ei-Ersatz", "Lust auf Milchfreies", "Ich mag Fisch :-/", "I love milk, milk hates me", "I like cheese alternatives", "Craving nut free cake", "I'd love fish but...", "J'aime le fromage de chèvre seulement", "Envie de lait d'avoine",
        "Me gusta la leche de soja", "Quiero pan apto celiacos", "Mi piace il latte di riso", "Voglia di pane consentito", "Gosto de leite vegetal", "Zin in kaas zonder", "Lubię mleko owsiane", "Mam ochotę na chleb dozwolony", "Lust auf Brot 🌾❌"
    ]

    // Vierte Liste, nach der dritten Anpassung geschrieben. Erste Messung: 3 von 24 Namen zu Unrecht, 1 von 24 Notizen still; danach behoben.

    static let vierteNamen = [
        "Eintopf überwiegend vegan", "Burger vegan sonntags", "Lasagne eigentlich vegan", "Suppe heute vegan", "Bowl vegan gewünscht", "Wrap vegan ordern", "Pizza vegan ohne Käse bestellen", "Curry im Prinzip vegan", "Nudeln vegan mit Parmesan",
        "Curry normally vegan", "Burger vegan when requested", "Wrap vegan please specify", "Ramen vegan broth", "Salade parfois végane", "Couscous végan sur demande préalable", "Curry végan avec supplément", "Arroz normalmente vegano", "Wok vegano pidiéndolo", "Pasta di solito vegana", "Zuppa vegana su avviso", "Sopa quase vegana", "Prato vegano mediante aviso", "Soep vegan indien gewenst", "Kotlet wegański po zgłoszeniu"
    ]
    static let vierteHeikle = [
        "Ich mag Reis Milch", "Lust auf Käse und", "Ich liebe Eis ohne", "Ich möchte Nuss Nuss Nuss", "Heute Fisch lieben die anderen", "I love shrimp, however", "I like eggs - not", "I like nut milk", "Craving cheese-ish", "J'aime le poisson, mais", "J'aime la crème de riz", "Me gusta el pescado pero",
        "Quiero leche de almendras", "Mi piace il pesce, però", "Vorrei il gelato di riso", "Adoro queijo, mas", "Quero leite de amendoas", "Ik hou van vis, maar", "Zin in kaas van noten", "Lubię ryby, ale", "Uwielbiam mleko migdały", "Ich mag Käse, Milch weniger", "I like fish; wife no", "LUST AUF FISCH ⛔️"
    ]

    // Fünfte Liste, nach der vierten Anpassung geschrieben. Erste Messung: 2 von 24 Namen zu Unrecht (danach behoben), 0 von 24 Notizen still.

    static let fuenfteNamen = [
        "Auflauf ursprünglich vegan", "Kuchen am Wochenende vegan", "Gulasch vorgestern vegan", "Pizza, fragt uns: vegan", "Grillteller Beilage vegan", "Nudeln in vegan", "Burger vegan gewürzt", "Pommes aus dem vegan Fett", "Knödel zu 80 % vegan", "Eis vegan Waffel",
        "Pasta basically vegan", "Curry base vegan", "Pizza dough vegan", "Burger bun vegan", "Tacos shell vegan", "Tarte pâte végane", "Crêpe garniture végane", "Pizza masa vegana", "Hamburguesa pan vegano", "Pizza impasto vegano", "Gelato cialda vegana",
        "Pão de queijo massa vegana", "Pizza bodem vegan", "Pizza ciasto wegańskie"
    ]
    static let fuenfteHeikle = [
        "Ich mag Käse essen möchte", "Ich liebe Fisch, Fisch liebt", "Lust auf Milch und Durchfall", "Ich habe Lust auf Nüsse trotz", "Ich mag Eier von Pflanzen", "Heute Lust auf Kokosmilch", "Ich mag Weizen in Maßen", "I like cheese substitute", "I love oat milk", "Craving shrimp minus shrimp", "I like egg replacer", "We love nuts in moderation",
        "J'aime le fromage avec modération", "Envie de faux gras", "Me encantan las nueces a pesar", "Quiero queso sin", "Mi piace il latte vegetale", "Amo le noci ma purtroppo", "Adoro camarão infelizmente", "Gosto de ovos veganos", "Zin in vis helaas", "Ik hou van kaas vroeger", "Lubię orzechy niestety", "Mam ochotę na ser wegański"
    ]
}
