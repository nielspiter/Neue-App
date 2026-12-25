import Foundation

/// Texte der Allergie-Karte in der Landessprache. Fest in der App, damit die Karte auch ohne Internet
/// (im Ausland, im Restaurant) funktioniert. Die Allergen-Namen folgen den amtlichen Bezeichnungen der EU.
struct CardLanguage: Identifiable, Equatable {
    let code: String
    /// Name der Sprache in ihr selbst (z. B. "Español").
    let name: String
    let intro: String
    /// Einleitung bei schwerer Allergie.
    let introSevere: String
    let severe: String
    let ask: String
    let names: [Allergen: String]

    var id: String { code }

    func label(for allergen: Allergen) -> String { names[allergen] ?? allergen.title }

    /// Name und Beispiele getrennt: „Frutos de cáscara“ groß, „almendras, avellanas …“ klein darunter.
    func parts(for allergen: Allergen) -> (name: String, examples: String?) {
        let label = self.label(for: allergen)
        guard let open = label.range(of: " ("), label.hasSuffix(")") else { return (label, nil) }
        return (String(label[..<open.lowerBound]), String(label[open.upperBound...].dropLast()))
    }

    func opening(for severity: Severity) -> String { severity == .severe ? introSevere : intro }

    /// Name der Sprache in der Sprache der App, z. B. „Spanisch“.
    var localizedName: String {
        Locale(identifier: Self.appLanguage.code).localizedString(forLanguageCode: code) ?? name
    }

    /// Sprache, in der die App gerade läuft (Deutsch oder Englisch).
    static var appLanguage: CardLanguage { find(Bundle.main.preferredLocalizations.first ?? "en") ?? english }

    /// Englische Zeile unter jeder anderen Sprache, mit allen Allergenen, Beispielen und eigenen Einträgen.
    static func englishFallback(for profile: AllergyProfile) -> String {
        let list = profile.allergens.map { english.label(for: $0) } + profile.custom
        var text = english.opening(for: profile.severity) + " " + list.joined(separator: "; ") + "."
        if profile.severity.tracesMatter { text += " " + english.severe }
        return text
    }

    static func == (lhs: CardLanguage, rhs: CardLanguage) -> Bool { lhs.code == rhs.code }

    static func find(_ code: String) -> CardLanguage? {
        all.first { $0.code == code.prefix(2).lowercased() }
    }

    /// Standard: Sprache des Geräts, sonst Englisch.
    static var deviceDefault: CardLanguage {
        find(Locale.current.language.languageCode?.identifier ?? "en") ?? english
    }

    static let all: [CardLanguage] = [german, english, french, spanish, italian, portuguese, dutch, turkish, greek]

    static let german = CardLanguage(
        code: "de", name: "Deutsch",
        intro: "Ich habe eine Lebensmittelallergie. Mein Essen darf Folgendes nicht enthalten:",
        introSevere: "Ich habe eine schwere Lebensmittelallergie. Mein Essen darf Folgendes nicht enthalten:",
        severe: "Schon kleinste Mengen oder Spuren können für mich gefährlich sein. Bitte verwenden Sie saubere Geräte und Arbeitsflächen.",
        ask: "Bitte sagen Sie mir, welche Gerichte ich ohne diese Zutaten essen kann. Vielen Dank!",
        names: [
            .gluten: "Gluten (Weizen, Roggen, Gerste, Hafer)", .crustaceans: "Krebstiere (Garnelen, Krabben, Hummer)",
            .eggs: "Eier", .fish: "Fisch", .peanuts: "Erdnüsse", .soy: "Soja",
            .milk: "Milch und Milchprodukte (auch Laktose)", .nuts: "Nüsse (Mandeln, Haselnüsse, Walnüsse, Cashews …)",
            .celery: "Sellerie", .mustard: "Senf", .sesame: "Sesam", .sulphites: "Schwefeldioxid und Sulfite",
            .lupin: "Lupinen", .molluscs: "Weichtiere (Muscheln, Tintenfisch, Schnecken)"
        ]
    )

    static let english = CardLanguage(
        code: "en", name: "English",
        intro: "I have a food allergy. My meal must not contain:",
        introSevere: "I have a severe food allergy. My meal must not contain:",
        severe: "Even tiny amounts or traces can be dangerous for me. Please use clean utensils and surfaces.",
        ask: "Please tell me which dishes I can eat without these ingredients. Thank you very much!",
        names: [
            .gluten: "Gluten (wheat, rye, barley, oats)", .crustaceans: "Crustaceans (prawns, crab, lobster)",
            .eggs: "Eggs", .fish: "Fish", .peanuts: "Peanuts", .soy: "Soy",
            .milk: "Milk and dairy (including lactose)", .nuts: "Tree nuts (almonds, hazelnuts, walnuts, cashews …)",
            .celery: "Celery", .mustard: "Mustard", .sesame: "Sesame", .sulphites: "Sulphur dioxide and sulphites",
            .lupin: "Lupin", .molluscs: "Molluscs (mussels, squid, snails)"
        ]
    )

    static let french = CardLanguage(
        code: "fr", name: "Français",
        intro: "J’ai une allergie alimentaire. Mon repas ne doit pas contenir :",
        introSevere: "J’ai une allergie alimentaire grave. Mon repas ne doit pas contenir :",
        severe: "Même de très petites quantités ou des traces peuvent être dangereuses pour moi. Merci d’utiliser des ustensiles et des surfaces propres.",
        ask: "Pourriez-vous me dire quels plats je peux manger sans ces ingrédients ? Merci beaucoup !",
        names: [
            .gluten: "Gluten (blé, seigle, orge, avoine)", .crustaceans: "Crustacés (crevettes, crabe, homard)",
            .eggs: "Œufs", .fish: "Poisson", .peanuts: "Arachides (cacahuètes)", .soy: "Soja",
            .milk: "Lait et produits laitiers (y compris le lactose)", .nuts: "Fruits à coque (amandes, noisettes, noix, noix de cajou …)",
            .celery: "Céleri", .mustard: "Moutarde", .sesame: "Sésame", .sulphites: "Anhydride sulfureux et sulfites",
            .lupin: "Lupin", .molluscs: "Mollusques (moules, calamars, escargots)"
        ]
    )

    static let spanish = CardLanguage(
        code: "es", name: "Español",
        intro: "Tengo una alergia alimentaria. Mi comida no debe contener:",
        introSevere: "Tengo una alergia alimentaria grave. Mi comida no debe contener:",
        severe: "Incluso cantidades mínimas o trazas pueden ser peligrosas para mí. Por favor, utilice utensilios y superficies limpios.",
        ask: "¿Podría decirme qué platos puedo comer sin estos ingredientes? ¡Muchas gracias!",
        names: [
            .gluten: "Gluten (trigo, centeno, cebada, avena)", .crustaceans: "Crustáceos (gambas, cangrejo, langosta)",
            .eggs: "Huevos", .fish: "Pescado", .peanuts: "Cacahuetes", .soy: "Soja",
            .milk: "Leche y lácteos (incluida la lactosa)", .nuts: "Frutos de cáscara (almendras, avellanas, nueces, anacardos …)",
            .celery: "Apio", .mustard: "Mostaza", .sesame: "Sésamo", .sulphites: "Dióxido de azufre y sulfitos",
            .lupin: "Altramuces", .molluscs: "Moluscos (mejillones, calamares, caracoles)"
        ]
    )

    static let italian = CardLanguage(
        code: "it", name: "Italiano",
        intro: "Ho un’allergia alimentare. Il mio pasto non deve contenere:",
        introSevere: "Ho un’allergia alimentare grave. Il mio pasto non deve contenere:",
        severe: "Anche quantità minime o tracce possono essere pericolose per me. Per favore usate utensili e superfici puliti.",
        ask: "Potete dirmi quali piatti posso mangiare senza questi ingredienti? Grazie mille!",
        names: [
            .gluten: "Glutine (frumento, segale, orzo, avena)", .crustaceans: "Crostacei (gamberi, granchio, aragosta)",
            .eggs: "Uova", .fish: "Pesce", .peanuts: "Arachidi", .soy: "Soia",
            .milk: "Latte e latticini (incluso il lattosio)", .nuts: "Frutta a guscio (mandorle, nocciole, noci, anacardi …)",
            .celery: "Sedano", .mustard: "Senape", .sesame: "Sesamo", .sulphites: "Anidride solforosa e solfiti",
            .lupin: "Lupini", .molluscs: "Molluschi (cozze, calamari, lumache)"
        ]
    )

    static let portuguese = CardLanguage(
        code: "pt", name: "Português",
        intro: "Tenho uma alergia alimentar. A minha refeição não pode conter:",
        introSevere: "Tenho uma alergia alimentar grave. A minha refeição não pode conter:",
        severe: "Mesmo quantidades mínimas ou vestígios podem ser perigosos para mim. Por favor, use utensílios e superfícies limpos.",
        ask: "Pode dizer-me que pratos posso comer sem estes ingredientes? Agradeço muito!",
        names: [
            .gluten: "Glúten (trigo, centeio, cevada, aveia)", .crustaceans: "Crustáceos (camarão, caranguejo, lagosta)",
            .eggs: "Ovos", .fish: "Peixe", .peanuts: "Amendoins", .soy: "Soja",
            .milk: "Leite e laticínios (incluindo lactose)", .nuts: "Frutos de casca rija (amêndoas, avelãs, nozes, cajus …)",
            .celery: "Aipo", .mustard: "Mostarda", .sesame: "Sésamo", .sulphites: "Dióxido de enxofre e sulfitos",
            .lupin: "Tremoço", .molluscs: "Moluscos (mexilhões, lulas, caracóis)"
        ]
    )

    static let dutch = CardLanguage(
        code: "nl", name: "Nederlands",
        intro: "Ik heb een voedselallergie. Mijn maaltijd mag het volgende niet bevatten:",
        introSevere: "Ik heb een ernstige voedselallergie. Mijn maaltijd mag het volgende niet bevatten:",
        severe: "Zelfs kleine hoeveelheden of sporen kunnen gevaarlijk voor mij zijn. Gebruik alstublieft schoon keukengerei en schone werkvlakken.",
        ask: "Kunt u mij zeggen welke gerechten ik zonder deze ingrediënten kan eten? Hartelijk dank!",
        names: [
            .gluten: "Gluten (tarwe, rogge, gerst, haver)", .crustaceans: "Schaaldieren (garnalen, krab, kreeft)",
            .eggs: "Eieren", .fish: "Vis", .peanuts: "Pinda’s", .soy: "Soja",
            .milk: "Melk en zuivel (ook lactose)", .nuts: "Noten (amandelen, hazelnoten, walnoten, cashewnoten …)",
            .celery: "Selderij", .mustard: "Mosterd", .sesame: "Sesamzaad", .sulphites: "Zwaveldioxide en sulfiet",
            .lupin: "Lupine", .molluscs: "Weekdieren (mosselen, inktvis, slakken)"
        ]
    )

    static let turkish = CardLanguage(
        code: "tr", name: "Türkçe",
        intro: "Gıda alerjim var. Yemeğimde şunlar bulunmamalı:",
        introSevere: "Ciddi bir gıda alerjim var. Yemeğimde şunlar bulunmamalı:",
        severe: "Çok küçük miktarlar veya eser miktarlar bile benim için tehlikeli olabilir. Lütfen temiz mutfak aletleri ve tezgâhlar kullanın.",
        ask: "Bu malzemeler olmadan hangi yemekleri yiyebileceğimi söyler misiniz? Çok teşekkür ederim!",
        names: [
            .gluten: "Gluten (buğday, çavdar, arpa, yulaf)", .crustaceans: "Kabuklular (karides, yengeç, ıstakoz)",
            .eggs: "Yumurta", .fish: "Balık", .peanuts: "Yer fıstığı", .soy: "Soya",
            .milk: "Süt ve süt ürünleri (laktoz dahil)", .nuts: "Sert kabuklu yemişler (badem, fındık, ceviz, kaju …)",
            .celery: "Kereviz", .mustard: "Hardal", .sesame: "Susam", .sulphites: "Kükürt dioksit ve sülfitler",
            .lupin: "Acı bakla (lupin)", .molluscs: "Yumuşakçalar (midye, kalamar, salyangoz)"
        ]
    )

    static let greek = CardLanguage(
        code: "el", name: "Ελληνικά",
        intro: "Έχω τροφική αλλεργία. Το φαγητό μου δεν πρέπει να περιέχει:",
        introSevere: "Έχω σοβαρή τροφική αλλεργία. Το φαγητό μου δεν πρέπει να περιέχει:",
        severe: "Ακόμη και ελάχιστες ποσότητες ή ίχνη μπορεί να είναι επικίνδυνα για μένα. Παρακαλώ χρησιμοποιήστε καθαρά σκεύη και επιφάνειες.",
        ask: "Μπορείτε να μου πείτε ποια πιάτα μπορώ να φάω χωρίς αυτά τα συστατικά; Ευχαριστώ πολύ!",
        names: [
            .gluten: "Γλουτένη (σιτάρι, σίκαλη, κριθάρι, βρώμη)", .crustaceans: "Καρκινοειδή (γαρίδες, καβούρια, αστακός)",
            .eggs: "Αυγά", .fish: "Ψάρια", .peanuts: "Αράπικα φιστίκια", .soy: "Σόγια",
            .milk: "Γάλα και γαλακτοκομικά (και λακτόζη)", .nuts: "Ξηροί καρποί (αμύγδαλα, φουντούκια, καρύδια, κάσιους …)",
            .celery: "Σέλινο", .mustard: "Μουστάρδα", .sesame: "Σουσάμι", .sulphites: "Διοξείδιο του θείου και θειώδη",
            .lupin: "Λούπινο", .molluscs: "Μαλάκια (μύδια, καλαμάρια, σαλιγκάρια)"
        ]
    )
}
