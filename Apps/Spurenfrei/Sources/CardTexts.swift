import Foundation

/// Texte der Allergie-Karte in der Landessprache. Fest in der App, damit die Karte auch ohne Internet
/// (im Ausland, im Restaurant) funktioniert. Die Allergen-Namen folgen den amtlichen Bezeichnungen der EU.
struct CardLanguage: Identifiable, Equatable {
    let code: String
    /// Name der Sprache in ihr selbst (z. B. "Español").
    let name: String
    let title: String
    let intro: String
    /// Einleitung bei Unverträglichkeit: keine "Lebensmittelallergie" (Lauf 4, N11).
    let introIntolerance: String
    let severe: String
    let ask: String
    let custom: String
    let names: [Allergen: String]
    /// Titel der fertigen Gruppen (Laktose, Fruktose …) in dieser Sprache, nach Kennung (Lauf 4, N11: vorher fielen
    /// Türkisch und Griechisch auf die Sprache der App zurück).
    let groups: [String: String]

    var id: String { code }

    func label(for allergen: Allergen) -> String { names[allergen] ?? allergen.title }

    /// Lauf 7 (D51): Oberbegriff und Beispiele getrennt: "Nüsse (Mandeln, Haselnüsse …)" → ("Nüsse", "Mandeln,
    /// Haselnüsse …"). Die Karte zeigt den Oberbegriff groß und die Beispiele kleiner darunter. Ohne Klammer am Ende
    /// bleibt alles Oberbegriff.
    /// Lauf 21 (W9): Erdnüsse und Sesam haben jetzt auch eine Unterzeile („auch Erdnussöl, Erdnussbutter“, „auch
    /// Sesamöl, Tahini“) – vorher stand „Erdnüsse“ ohne Zeile neben „Nüsse“ mit Aufzählung (Verwechslungsgefahr für
    /// das Personal). In allen 10 Sprachen.
    static func split(_ label: String) -> (head: String, examples: String?) {
        guard label.hasSuffix(")"), let open = label.firstIndex(of: "(") else { return (label, nil) }
        let head = label[..<open].trimmingCharacters(in: .whitespaces)
        let inner = label[label.index(after: open)..<label.index(before: label.endIndex)]
            .trimmingCharacters(in: .whitespaces)
        guard !head.isEmpty, !inner.isEmpty else { return (label, nil) }
        return (head, inner)
    }

    /// Einleitung passend zur Stärke der Reaktion.
    func introduction(for severity: Severity) -> String { severity == .intolerance ? introIntolerance : intro }

    static func == (lhs: CardLanguage, rhs: CardLanguage) -> Bool { lhs.code == rhs.code }

    static func find(_ code: String) -> CardLanguage? {
        all.first { $0.code == code.prefix(2).lowercased() }
    }

    /// Standard: Sprache des Geräts, sonst Englisch.
    static var deviceDefault: CardLanguage {
        find(Locale.current.language.languageCode?.identifier ?? "en") ?? english
    }

    static let all: [CardLanguage] = [german, english, french, spanish, italian, portuguese, dutch, polish, turkish, greek]

    /// Lauf 15 (O1, Sicherheit): Beispiele auf der Karte werden nie gekürzt. Vorher stand bei den Nüssen in allen
    /// Sprachen „Cashews …“ – das las sich wie abgeschnittener Text und ließ vier der acht Schalenfrüchte weg. Jetzt
    /// steht die vollständige EU-Liste (Anhang II: Mandeln, Haselnüsse, Walnüsse, Cashews, Pekannüsse, Paranüsse,
    /// Pistazien, Macadamianüsse) da, ohne Auslassungspunkte; die Karte bricht mehrzeilig um, wird kleiner oder scrollt.
    static let ellipsis: [String] = ["…", "..."]

    /// Lauf 15 (O1): Steht irgendwo auf der Karte dieser Sprache eine Auslassung (getestet: nie)?
    var hasEllipsis: Bool {
        let texts: [String] = Array(names.values) + Array(groups.values) + [title, intro, introIntolerance, severe, ask, custom]
        return texts.contains { text in CardLanguage.ellipsis.contains { text.contains($0) } }
    }

    static let german = CardLanguage(
        code: "de", name: "Deutsch", title: "Allergie-Karte",
        intro: "Ich habe eine Lebensmittelallergie. Mein Essen darf Folgendes nicht enthalten:",
        introIntolerance: "Ich habe eine Lebensmittelunverträglichkeit. Mein Essen darf Folgendes nicht enthalten:",
        severe: "Schon kleinste Mengen oder Spuren können für mich gefährlich sein. Bitte verwenden Sie saubere Geräte und Arbeitsflächen.",
        ask: "Bitte sagen Sie mir, welche Gerichte ich ohne diese Zutaten essen kann. Vielen Dank!",
        custom: "Außerdem:",
        names: [
            .gluten: "Gluten (Weizen, Roggen, Gerste, Hafer)", .crustaceans: "Krebstiere (Garnelen, Krabben, Hummer)",
            .eggs: "Eier", .fish: "Fisch", .peanuts: "Erdnüsse (auch Erdnussöl, Erdnussbutter)", .soy: "Soja",
            .milk: "Milch und Milchprodukte (auch Laktose)", .nuts: "Nüsse (Mandeln, Haselnüsse, Walnüsse, Cashews, Pekannüsse, Paranüsse, Pistazien, Macadamianüsse)",
            .celery: "Sellerie", .mustard: "Senf", .sesame: "Sesam (auch Sesamöl, Tahini)", .sulphites: "Schwefeldioxid und Sulfite",
            .lupin: "Lupinen", .molluscs: "Weichtiere (Muscheln, Tintenfisch, Schnecken)"
        ],
        groups: ["lactose": "Laktose", "fructose": "Fruktose", "sorbitol": "Sorbit", "histamine": "Histamin",
                 "glutamate": "Glutamat"]
    )

    static let english = CardLanguage(
        code: "en", name: "English", title: "Allergy card",
        intro: "I have a food allergy. My meal must not contain:",
        introIntolerance: "I have a food intolerance. My meal must not contain:",
        severe: "Even tiny amounts or traces can be dangerous for me. Please use clean utensils and surfaces.",
        ask: "Please tell me which dishes I can eat without these ingredients. Thank you very much!",
        custom: "Also:",
        names: [
            .gluten: "Gluten (wheat, rye, barley, oats)", .crustaceans: "Crustaceans (prawns, crab, lobster)",
            .eggs: "Eggs", .fish: "Fish", .peanuts: "Peanuts (also peanut oil, peanut butter)", .soy: "Soy",
            .milk: "Milk and dairy (including lactose)", .nuts: "Tree nuts (almonds, hazelnuts, walnuts, cashews, pecans, Brazil nuts, pistachios, macadamia nuts)",
            .celery: "Celery", .mustard: "Mustard", .sesame: "Sesame (also sesame oil, tahini)", .sulphites: "Sulphur dioxide and sulphites",
            .lupin: "Lupin", .molluscs: "Molluscs (mussels, squid, snails)"
        ],
        groups: ["lactose": "Lactose", "fructose": "Fructose", "sorbitol": "Sorbitol", "histamine": "Histamine",
                 "glutamate": "Glutamate (MSG)"]
    )

    static let french = CardLanguage(
        code: "fr", name: "Français", title: "Carte d’allergie",
        intro: "J’ai une allergie alimentaire. Mon repas ne doit pas contenir :",
        introIntolerance: "J’ai une intolérance alimentaire. Mon repas ne doit pas contenir :",
        severe: "Même de très petites quantités ou des traces peuvent être dangereuses pour moi. Merci d’utiliser des ustensiles et des surfaces propres.",
        ask: "Pourriez-vous me dire quels plats je peux manger sans ces ingrédients ? Merci beaucoup !",
        custom: "Et aussi :",
        names: [
            .gluten: "Gluten (blé, seigle, orge, avoine)", .crustaceans: "Crustacés (crevettes, crabe, homard)",
            .eggs: "Œufs", .fish: "Poisson", .peanuts: "Arachides (cacahuètes, aussi huile d’arachide, beurre de cacahuète)", .soy: "Soja",
            .milk: "Lait et produits laitiers (y compris le lactose)", .nuts: "Fruits à coque (amandes, noisettes, noix, noix de cajou, noix de pécan, noix du Brésil, pistaches, noix de macadamia)",
            .celery: "Céleri", .mustard: "Moutarde", .sesame: "Sésame (aussi huile de sésame, tahini)", .sulphites: "Anhydride sulfureux et sulfites",
            .lupin: "Lupin", .molluscs: "Mollusques (moules, calamars, escargots)"
        ],
        groups: ["lactose": "Lactose", "fructose": "Fructose", "sorbitol": "Sorbitol", "histamine": "Histamine",
                 "glutamate": "Glutamate"]
    )

    static let spanish = CardLanguage(
        code: "es", name: "Español", title: "Tarjeta de alergias",
        intro: "Tengo una alergia alimentaria. Mi comida no debe contener:",
        introIntolerance: "Tengo una intolerancia alimentaria. Mi comida no debe contener:",
        severe: "Incluso cantidades mínimas o trazas pueden ser peligrosas para mí. Por favor, utilice utensilios y superficies limpios.",
        ask: "¿Podría decirme qué platos puedo comer sin estos ingredientes? ¡Muchas gracias!",
        custom: "Además:",
        names: [
            .gluten: "Gluten (trigo, centeno, cebada, avena)", .crustaceans: "Crustáceos (gambas, cangrejo, langosta)",
            .eggs: "Huevos", .fish: "Pescado", .peanuts: "Cacahuetes (también aceite y crema de cacahuete)", .soy: "Soja",
            .milk: "Leche y lácteos (incluida la lactosa)", .nuts: "Frutos de cáscara (almendras, avellanas, nueces, anacardos, pacanas, nueces de Brasil, pistachos, nueces de macadamia)",
            .celery: "Apio", .mustard: "Mostaza", .sesame: "Sésamo (también aceite de sésamo, tahini)", .sulphites: "Dióxido de azufre y sulfitos",
            .lupin: "Altramuces", .molluscs: "Moluscos (mejillones, calamares, caracoles)"
        ],
        groups: ["lactose": "Lactosa", "fructose": "Fructosa", "sorbitol": "Sorbitol", "histamine": "Histamina",
                 "glutamate": "Glutamato"]
    )

    static let italian = CardLanguage(
        code: "it", name: "Italiano", title: "Scheda allergie",
        intro: "Ho un’allergia alimentare. Il mio pasto non deve contenere:",
        introIntolerance: "Ho un’intolleranza alimentare. Il mio pasto non deve contenere:",
        severe: "Anche quantità minime o tracce possono essere pericolose per me. Per favore usate utensili e superfici puliti.",
        ask: "Potete dirmi quali piatti posso mangiare senza questi ingredienti? Grazie mille!",
        custom: "Inoltre:",
        names: [
            .gluten: "Glutine (frumento, segale, orzo, avena)", .crustaceans: "Crostacei (gamberi, granchio, aragosta)",
            .eggs: "Uova", .fish: "Pesce", .peanuts: "Arachidi (anche olio e burro di arachidi)", .soy: "Soia",
            .milk: "Latte e latticini (incluso il lattosio)", .nuts: "Frutta a guscio (mandorle, nocciole, noci, anacardi, noci pecan, noci del Brasile, pistacchi, noci macadamia)",
            .celery: "Sedano", .mustard: "Senape", .sesame: "Sesamo (anche olio di sesamo, tahina)", .sulphites: "Anidride solforosa e solfiti",
            .lupin: "Lupini", .molluscs: "Molluschi (cozze, calamari, lumache)"
        ],
        groups: ["lactose": "Lattosio", "fructose": "Fruttosio", "sorbitol": "Sorbitolo", "histamine": "Istamina",
                 "glutamate": "Glutammato"]
    )

    static let portuguese = CardLanguage(
        code: "pt", name: "Português", title: "Cartão de alergias",
        intro: "Tenho uma alergia alimentar. A minha refeição não pode conter:",
        introIntolerance: "Tenho uma intolerância alimentar. A minha refeição não pode conter:",
        severe: "Mesmo quantidades mínimas ou vestígios podem ser perigosos para mim. Por favor, use utensílios e superfícies limpos.",
        ask: "Pode dizer-me que pratos posso comer sem estes ingredientes? Agradeço muito!",
        custom: "Também:",
        names: [
            .gluten: "Glúten (trigo, centeio, cevada, aveia)", .crustaceans: "Crustáceos (camarão, caranguejo, lagosta)",
            .eggs: "Ovos", .fish: "Peixe", .peanuts: "Amendoins (também óleo e manteiga de amendoim)", .soy: "Soja",
            .milk: "Leite e laticínios (incluindo lactose)", .nuts: "Frutos de casca rija (amêndoas, avelãs, nozes, cajus, nozes-pecã, castanhas-do-pará, pistácios, nozes de macadâmia)",
            .celery: "Aipo", .mustard: "Mostarda", .sesame: "Sésamo (também óleo de sésamo, tahini)", .sulphites: "Dióxido de enxofre e sulfitos",
            .lupin: "Tremoço", .molluscs: "Moluscos (mexilhões, lulas, caracóis)"
        ],
        groups: ["lactose": "Lactose", "fructose": "Frutose", "sorbitol": "Sorbitol", "histamine": "Histamina",
                 "glutamate": "Glutamato"]
    )

    static let dutch = CardLanguage(
        code: "nl", name: "Nederlands", title: "Allergiekaart",
        intro: "Ik heb een voedselallergie. Mijn maaltijd mag het volgende niet bevatten:",
        introIntolerance: "Ik heb een voedselintolerantie. Mijn maaltijd mag het volgende niet bevatten:",
        severe: "Zelfs kleine hoeveelheden of sporen kunnen gevaarlijk voor mij zijn. Gebruik alstublieft schoon keukengerei en schone werkvlakken.",
        ask: "Kunt u mij zeggen welke gerechten ik zonder deze ingrediënten kan eten? Hartelijk dank!",
        custom: "Ook:",
        names: [
            .gluten: "Gluten (tarwe, rogge, gerst, haver)", .crustaceans: "Schaaldieren (garnalen, krab, kreeft)",
            .eggs: "Eieren", .fish: "Vis", .peanuts: "Pinda’s (ook pindaolie, pindakaas)", .soy: "Soja",
            .milk: "Melk en zuivel (ook lactose)", .nuts: "Noten (amandelen, hazelnoten, walnoten, cashewnoten, pecannoten, paranoten, pistachenoten, macadamianoten)",
            .celery: "Selderij", .mustard: "Mosterd", .sesame: "Sesamzaad (ook sesamolie, tahin)", .sulphites: "Zwaveldioxide en sulfiet",
            .lupin: "Lupine", .molluscs: "Weekdieren (mosselen, inktvis, slakken)"
        ],
        groups: ["lactose": "Lactose", "fructose": "Fructose", "sorbitol": "Sorbitol", "histamine": "Histamine",
                 "glutamate": "Glutamaat"]
    )

    static let polish = CardLanguage(
        code: "pl", name: "Polski", title: "Karta alergii",
        intro: "Mam alergię pokarmową. Mój posiłek nie może zawierać:",
        introIntolerance: "Mam nietolerancję pokarmową. Mój posiłek nie może zawierać:",
        severe: "Nawet najmniejsze ilości lub śladowe ilości mogą być dla mnie niebezpieczne. Proszę używać czystych naczyń i powierzchni.",
        ask: "Proszę mi powiedzieć, które dania mogę zjeść bez tych składników. Bardzo dziękuję!",
        custom: "Także:",
        names: [
            .gluten: "Gluten (pszenica, żyto, jęczmień, owies)", .crustaceans: "Skorupiaki (krewetki, kraby, homary)",
            .eggs: "Jaja", .fish: "Ryby", .peanuts: "Orzeszki ziemne (arachidowe, także olej i masło orzechowe)", .soy: "Soja",
            .milk: "Mleko i produkty mleczne (także laktoza)", .nuts: "Orzechy (migdały, orzechy laskowe, orzechy włoskie, nerkowce, orzechy pekan, orzechy brazylijskie, pistacje, orzechy makadamia)",
            .celery: "Seler", .mustard: "Gorczyca (musztarda)", .sesame: "Sezam (także olej sezamowy, tahini)", .sulphites: "Dwutlenek siarki i siarczyny",
            .lupin: "Łubin", .molluscs: "Mięczaki (małże, kałamarnice, ślimaki)"
        ],
        groups: ["lactose": "Laktoza", "fructose": "Fruktoza", "sorbitol": "Sorbitol", "histamine": "Histamina",
                 "glutamate": "Glutaminian sodu"]
    )

    static let turkish = CardLanguage(
        code: "tr", name: "Türkçe", title: "Alerji kartı",
        intro: "Gıda alerjim var. Yemeğimde şunlar bulunmamalı:",
        introIntolerance: "Gıda intoleransım var. Yemeğimde şunlar bulunmamalı:",
        severe: "Çok küçük miktarlar veya eser miktarlar bile benim için tehlikeli olabilir. Lütfen temiz mutfak aletleri ve tezgâhlar kullanın.",
        ask: "Bu malzemeler olmadan hangi yemekleri yiyebileceğimi söyler misiniz? Çok teşekkür ederim!",
        custom: "Ayrıca:",
        names: [
            .gluten: "Gluten (buğday, çavdar, arpa, yulaf)", .crustaceans: "Kabuklular (karides, yengeç, ıstakoz)",
            .eggs: "Yumurta", .fish: "Balık", .peanuts: "Yer fıstığı (fıstık yağı ve fıstık ezmesi dahil)", .soy: "Soya",
            .milk: "Süt ve süt ürünleri (laktoz dahil)", .nuts: "Sert kabuklu yemişler (badem, fındık, ceviz, kaju, pekan cevizi, Brezilya fındığı, antep fıstığı, makadamya)",
            .celery: "Kereviz", .mustard: "Hardal", .sesame: "Susam (susam yağı ve tahin dahil)", .sulphites: "Kükürt dioksit ve sülfitler",
            .lupin: "Acı bakla (lupin)", .molluscs: "Yumuşakçalar (midye, kalamar, salyangoz)"
        ],
        groups: ["lactose": "Laktoz", "fructose": "Fruktoz", "sorbitol": "Sorbitol", "histamine": "Histamin",
                 "glutamate": "Glutamat (MSG)"]
    )

    static let greek = CardLanguage(
        code: "el", name: "Ελληνικά", title: "Κάρτα αλλεργιών",
        intro: "Έχω τροφική αλλεργία. Το φαγητό μου δεν πρέπει να περιέχει:",
        introIntolerance: "Έχω τροφική δυσανεξία. Το φαγητό μου δεν πρέπει να περιέχει:",
        severe: "Ακόμη και ελάχιστες ποσότητες ή ίχνη μπορεί να είναι επικίνδυνα για μένα. Παρακαλώ χρησιμοποιήστε καθαρά σκεύη και επιφάνειες.",
        ask: "Μπορείτε να μου πείτε ποια πιάτα μπορώ να φάω χωρίς αυτά τα συστατικά; Ευχαριστώ πολύ!",
        custom: "Επίσης:",
        names: [
            .gluten: "Γλουτένη (σιτάρι, σίκαλη, κριθάρι, βρώμη)", .crustaceans: "Καρκινοειδή (γαρίδες, καβούρια, αστακός)",
            .eggs: "Αυγά", .fish: "Ψάρια", .peanuts: "Αράπικα φιστίκια (και φυστικέλαιο, φυστικοβούτυρο)", .soy: "Σόγια",
            .milk: "Γάλα και γαλακτοκομικά (και λακτόζη)", .nuts: "Ξηροί καρποί (αμύγδαλα, φουντούκια, καρύδια, κάσιους, πεκάν, καρύδια Βραζιλίας, φιστίκια Αιγίνης, μακαντάμια)",
            .celery: "Σέλινο", .mustard: "Μουστάρδα", .sesame: "Σουσάμι (και σησαμέλαιο, ταχίνι)", .sulphites: "Διοξείδιο του θείου και θειώδη",
            .lupin: "Λούπινο", .molluscs: "Μαλάκια (μύδια, καλαμάρια, σαλιγκάρια)"
        ],
        groups: ["lactose": "Λακτόζη", "fructose": "Φρουκτόζη", "sorbitol": "Σορβιτόλη", "histamine": "Ισταμίνη",
                 "glutamate": "Γλουταμινικό νάτριο"]
    )

    /// Lauf 7 (D34-Rest): Haftungshinweis der Vollbild-Karte in der Kartensprache (wer die Karte liest, versteht die
    /// Sprache der App oft nicht). Fehlt eine Sprache, gilt der Text der App (`card.disclaimer`).
    static let disclaimers: [String: String] = [
        "de": "Diese Karte ersetzt kein Gespräch über die Zubereitung des Essens.",
        "en": "This card does not replace a conversation about how the food is prepared.",
        "fr": "Cette carte ne remplace pas une discussion sur la préparation du plat.",
        "es": "Esta tarjeta no sustituye una conversación sobre cómo se prepara la comida.",
        "it": "Questa scheda non sostituisce una conversazione su come viene preparato il cibo.",
        "pt": "Este cartão não substitui uma conversa sobre a forma como a comida é preparada.",
        "nl": "Deze kaart vervangt geen gesprek over hoe het eten wordt bereid.",
        "pl": "Ta karta nie zastępuje rozmowy o sposobie przygotowania jedzenia.",
        "tr": "Bu kart, yemeğin nasıl hazırlandığına dair bir konuşmanın yerini tutmaz.",
        "el": "Αυτή η κάρτα δεν αντικαθιστά μια συζήτηση για τον τρόπο παρασκευής του φαγητού."
    ]

    var disclaimer: String { CardLanguage.disclaimers[code] ?? T("card.disclaimer") }

    /// Lauf 10 (Notfall): Notruf-Zeile der Karte in der Kartensprache, für jede Stärke der Allergie (vorher stand die
    /// 112 nur bei schwerer Allergie auf der Startseite und nie auf der Karte). 112 gilt EU-weit (auch in der Türkei).
    static let emergencyLines: [String: String] = [
        "de": "Notfall in der EU: 112",
        "en": "Emergency in the EU: 112",
        "fr": "Urgence dans l’UE : 112",
        "es": "Emergencias en la UE: 112",
        "it": "Emergenza nell’UE: 112",
        "pt": "Emergência na UE: 112",
        "nl": "Noodgeval in de EU: 112",
        "pl": "Nagły wypadek w UE: 112",
        "tr": "AB’de acil durum: 112",
        "el": "Έκτακτη ανάγκη στην ΕΕ: 112"
    ]

    /// Lauf 10 (Notfall): fehlt eine Sprache, gilt der Text der App (`home.emergency.short`, enthält auch 112).
    var emergency: String { CardLanguage.emergencyLines[code] ?? T("home.emergency.short") }
}
