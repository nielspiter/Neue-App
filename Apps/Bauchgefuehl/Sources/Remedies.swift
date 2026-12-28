import Foundation

/// Medikamente, Nahrungsergänzung, Heilkräuter und Kosmetik. Die App erkennt sie selbst und bewertet sie nie:
/// kein „Passt“, kein „Lieber nicht“, sondern der Weg zu Arztpraxis, Apotheke und einer Beratungsstelle.
enum Remedies {
    /// Wirkstoffe, Marken und Kräuter; als Wortanfang gelesen („Ibuprofen400“, „Johanniskrauttee“).
    private static let names = [
        // Schmerz, Erkältung, Magen, Allergie, Haut
        "ibuprofen", "ibuprofène", "ibuprofeno", "ibuprom", "ibuflam", "nurofen", "advil", "dolormin", "aspirin", "aspirine", "aspirina", "acetylsalicyl", "acétylsalicyl",
        "acetilsalic", "paracetamol", "paracétamol", "paracetamolo", "acetaminophen", "tylenol", "doliprane", "panadol", "apap", "diclofenac", "voltaren",
        "naproxen", "novalgin", "metamizol", "nolotil", "naproksen", "diklofenak", "codein", "tramadol", "thomapyrin", "grippostad", "wick medinait", "vicks", "nyquil", "strepsils", "pseudoephedrin",
        "ibuprofin", "ibuprophen", "vomex", "dimenhydrinat", "l-thyroxin", "thyroxin", "levothyrox", "euthyrox", "lewotyroksyna", "metformin", "metformina", "penicillin", "pénicilline", "penicilina", "penicylina", "dulcolax", "bisacodyl",
        "omeprazol", "pantoprazol", "rennie", "gaviscon", "buscopan", "imodium", "loperamid", "cetirizin", "loratadin", "amoxicillin", "antibioti", "antybiotyk", "cortison",
        "kortison", "hydrocortison", "isotretinoin", "roaccutan", "accutane", "tretinoin", "adapalen", "methotrexat", "valproat", "sertralin", "citalopram", "melatonin", "mélatonine",
        // Ergänzung
        "retinol", "rétinol", "retynol", "retinal", "retinyl", "lebertran", "cod liver oil", "huile de foie de morue", "aceite de hígado de bacalao",
        "olio di fegato di merluzzo", "óleo de fígado de bacalhau", "levertraan", "tran z wątroby", "olej z wątroby dorsza", "femibion", "elevit", "floradix", "kräuterblut", "orthomol", "folio forte", "ashwagandha",
        "spirulina", "chlorella", "kreatin", "creatine", "creatina",
        // Heilkräuter und -mittel
        "johanniskraut", "st john's wort", "st johns wort", "st. john's wort", "millepertuis", "hierba de san juan", "hipérico", "iperico", "erva de são joão",
        "sint janskruid", "sint-janskruid", "dziurawiec", "mönchspfeffer", "vitex", "chasteberry", "gattilier", "sauzgatillo", "agnocasto", "monnikenpeper",
        "niepokalanek", "himbeerblätter", "raspberry leaf", "feuilles de framboisier", "hojas de frambueso", "foglie di lampone", "folhas de framboesa", "frambozenblad",
        "liście malin", "ginseng", "ginkgo", "baldrian", "valerian", "valériane", "valeriana", "valeriaan", "waleriana", "kozłek lekarski", "echinacea", "échinacée", "jeżówka",
        "frauenmantel", "beifuß", "mugwort", "armoise", "artemisia", "bylica", "traubensilberkerze", "black cohosh", "aloe vera saft", "rizinus", "castor oil", "huile de ricin",
        "aceite de ricino", "olio di ricino", "óleo de rícino", "wonderolie", "olej rycynowy", "sennes", "senna", "séné", "schüßler", "globuli", "homöopath", "homeopat", "homéopath",
        "bachblüten", "cbd", "teebaumöl", "tea tree oil",
        // Kosmetik
        "bepanthen", "bepanthol", "nivea", "shampoo", "shampooing", "champú", "szampon", "lippenstift", "lipstick", "rouge à lèvres", "pintalabios", "rossetto", "batom", "szminka", "nagellack", "nail polish",
        "vernis à ongles", "esmalte de uñas", "smalto per unghie", "nagellak", "lakier do paznokci", "haarfarbe", "hair dye", "coloration cheveux", "tinte de pelo", "tinta per capelli", "haarverf",
        "farba do włosów", "sonnencreme", "sonnenmilch", "sunscreen", "sun cream", "crème solaire", "protector solar", "crema solare", "protetor solar", "zonnebrand",
        "krem do twarzy", "hautcreme", "gesichtscreme", "handcreme", "nachtcreme", "tagescreme", "anti-aging", "face cream", "hand cream", "night cream", "crème visage", "crème de nuit",
        "crema facial", "crema viso", "creme facial", "gezichtscrème", "bodylotion", "body lotion", "deodorant", "déodorant", "desodorante", "dezodorant", "zahnpasta", "toothpaste", "dentifric",
        "pasta de dientes", "pasta de dentes", "tandpasta", "pasta do zębów", "mascara", "make-up", "maquillage", "duschgel", "shower gel"
    ]

    /// Darreichung: Was als Kapsel oder Tablette kommt, ist kein Essen.
    private static let shapes = "(?<!\\p{L})(kapseln?|capsules?|gélules?|comprimés?|cápsulas?|comprimidos?|capsul[ae]|compress[ae]|tabletten?|tablets?|tabletk[aię]|kapsułk[aię]|dragees?|dragées?|pills?|pílulas?|zäpfchen|suppositor\\p{L}*"
        + "|salbe|ointment|pommade|pomada|unguento|zalf|maść|hustensaft|hustenbonbons?|cough syrup|nasenspray|nasal spray|augentropfen|eye drops)(?!\\p{L})"
        + "|\\p{L}{3,}(kapseln?|tabletten?|dragees?|capsules)(?!\\p{L})"
    /// Kaffee-Kapseln und „tablette de chocolat“ sind Lebensmittel.
    private static let notShapes = "(?<!\\p{L})(kaffee|coffee|café|caffè|koffie|kaw[aąy]|tee|espresso|nespresso|kakao|chocolat|schoko|chocolade|bouillon|brühe)"

    /// So muss es auf der Packung stehen (Nahrungsergänzung) oder so nennt es sich selbst.
    private static let declared = [
        "nahrungsergänzung", "food supplement", "dietary supplement", "complément alimentaire", "complemento alimenticio", "complementos alimenticios",
        "integratore alimentare", "integratori alimentari", "suplemento alimentar", "suplementy", "voedingssupplement", "suplement diety", "arzneimittel", "medikament", "medicinal product", "medication", "medicine",
        "médicament", "medicamento", "medicinale", "medicijn", "geneesmiddel", "produkt leczniczy", "kosmetik", "cosmetic", "cosmétique", "cosmético", "kosmetyk"
    ]

    /// Vitamine und Mineralstoffe zählen nur als Name des Ganzen: In Mehl oder Margarine sind sie Zutat.
    private static let vitamins = "^\\W*(vitamine?|vitamina|witamina|folsäure|folic acid|acide folique|ácido fólico|acido folico|foliumzuur|kwas foliowy|eisenpräparat|iron supplement|magnesium|magnésium|magnesio|magnésio|magnez|omega[- ]?3|fischöl|fish oil|huile de poisson|jodid|zink|zinc|eisen)(\\W|$)"

    static func isRemedy(_ name: String) -> Bool {
        isRemedy(ingredient: name) || startsWord("spirulina", in: name.lowercased()) || FoodText.has(name, vitamins)
    }

    /// Eine einzelne Zutat: Vitamine, Eisen und Folsäure stecken in Energydrinks, Cornflakes und Leberwurst und machen daraus kein Mittel.
    static func isRemedy(ingredient name: String) -> Bool {
        let text = name.lowercased().replacingOccurrences(of: "’", with: "'")
        if (names.filter { $0 != "spirulina" } + declared).contains(where: { startsWord($0, in: text) }) { return true }
        return FoodText.has(text, shapes) && !FoodText.has(text, notShapes)
    }

    /// Auf dem Etikett zählt nur, was eindeutig ist; Vitamine und „Creme“ stehen auch auf Lebensmitteln.
    static func isDeclared(onLabel text: String) -> Bool {
        let label = text.lowercased().replacingOccurrences(of: "’", with: "'")
        // Als Farbstoff steckt die Alge auch in Fruchtgummi.
        // „Retinylacetat“ ist zugesetztes Vitamin A (Margarine).
        return (names.filter { !["spirulina", "retinyl"].contains($0) } + declared).contains { startsWord($0, in: label) }
    }

    /// Beim Tippen in der Suche: „Ibup“ genügt.
    static func isRemedy(typing query: String) -> Bool {
        let text = query.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        return isRemedy(text) || (text.count >= 4 && (names + declared).contains { $0.hasPrefix(text) })
    }

    private static func startsWord(_ name: String, in text: String) -> Bool {
        var from = text.startIndex
        while let found = text.range(of: name, range: from..<text.endIndex) {
            let startsHere = found.lowerBound == text.startIndex || !text[text.index(before: found.lowerBound)].isLetter
            // Kurze Namen („CBD“, „Vitex“) nur als ganzes Wort.
            let endsHere = found.upperBound == text.endIndex || !text[found.upperBound].isLetter
            if startsHere && (name.count > 5 || endsHere) { return true }
            from = found.upperBound
        }
        return false
    }
}

/// Öffentliche Beratungsstelle zu Arzneimitteln in der Schwangerschaft. Nur Länder, für die eine Quelle vorliegt (`QUELLEN.md`).
struct AdviceCentre: Equatable {
    let name: String
    let address: String
    var url: URL? { URL(string: address) }

    static func of(region: String) -> AdviceCentre? {
        switch region.uppercased() {
        case "DE": return AdviceCentre(name: "Embryotox (Charité Berlin)", address: "https://www.embryotox.de")
        case "GB": return AdviceCentre(name: "Bumps (UKTIS)", address: "https://www.medicinesinpregnancy.org")
        case "NL": return AdviceCentre(name: "Moeders van Morgen (Lareb)", address: "https://www.moedersvanmorgen.nl")
        case "FR": return AdviceCentre(name: "CRAT", address: "https://www.lecrat.fr")
        case "US": return AdviceCentre(name: "MotherToBaby", address: "https://mothertobaby.org")
        default: return nil
        }
    }
}
