import SwiftUI
import PhotoCore

/// Beispielbilder von Speisen (mit KI erzeugt, eine Serie auf demselben Teller), nie als Foto aus dem Restaurant ausgegeben. Gezeigt wird eines nur,
/// wenn der Name des Gerichts das Sichtbare nennt; im Zweifel bleibt der Teller bei den Worten der Karte.
enum Beispielbild: String, CaseIterable {
    case falafel
    case hackfleisch = "ragu"
    case haehnchenAvocado = "chicken-avocado"
    case haehnchen = "chicken"
    case salatMitEi = "kale-egg"
    case reisMitEi = "fried-rice"
    case spiegeleier = "fried-eggs"
    case curry
    case bruschetta
    case halloumi

    /// Was auf dem Foto zu sehen ist, z. B. „Grünkohl, Ei, Tomaten“.
    var zutaten: String { T("bild.\(rawValue)") }

    var foto: UIImage? { Self.geladen[self] }

    private static let geladen: [Beispielbild: UIImage] = Dictionary(uniqueKeysWithValues: allCases.compactMap { bild -> (Beispielbild, UIImage)? in
        Tischbild.lade("dish-" + bild.rawValue, "jpg").map { (bild, $0) }
    })

    // MARK: Zuordnung

    /// Aus jeder Gruppe muss ein Wort im Namen stehen (DE, EN, IT, FR, ES). Bis vier Buchstaben gilt nur das ganze Wort.
    private var gruppen: [[String]] {
        switch self {
        case .falafel: return [["falafel"]]
        case .hackfleisch: return [["spaghetti", "spaghettis", "espaguetis"], ["ragu", "bolognese", "bolognaise", "bolonesa", "hackfleisch", "hacksosse", "hacksauce", "meat sauce"]]
        case .haehnchenAvocado: return [["avocado", "aguacate"], Self.huhn]
        case .haehnchen:
            return [Self.huhn, ["gegrillt", "grillhahnchen", "brathahnchen", "gebraten", "schenkel", "grill", "griglia", "roast", "arrosto", "forno", "coscia",
                                "roti", "cuisse", "asado", "plancha", "brasa", "muslo"]]
        case .salatMitEi: return [["salat", "salad", "cavolo nero", "cavolo riccio"], Self.ei]
        case .reisMitEi: return [["reis", "rice", "riso", "riz", "arroz", "bratreis", "eierreis", "nasi"], Self.ei]
        case .spiegeleier: return [["spiegelei", "fried egg", "fried eggs", "occhio di bue", "uova fritte", "oeufs au plat", "huevos fritos"]]
        case .curry: return [["curry"], ["kichererbse", "chickpea", "ceci", "pois chiche", "garbanzo", "chana"]]
        case .bruschetta: return [["bruschetta", "bruschette"], ["tomate", "tomato", "pomodor"]]
        case .halloumi: return [["halloumi"], ["salat", "salad"]]
        }
    }

    /// Steht eines davon im Namen, sieht das Gericht anders aus als das Foto.
    private var ausschluss: [String] {
        switch self {
        case .falafel: return Self.imBrot + Self.schale
        case .hackfleisch: return [Self.ohneFleisch, Self.andereFleisch].flatMap { $0 }
        case .haehnchenAvocado: return [Self.ohneFleisch, Self.imBrot, Self.nudeln, Self.suppe, Self.kartoffel, Self.schale, Self.andereAvocado].flatMap { $0 }
        case .haehnchen: return [Self.ohneFleisch, Self.imBrot, Self.nudeln, Self.suppe, Self.kartoffel, Self.andereHaehnchen].flatMap { $0 }
        case .salatMitEi: return [Self.huhn, Self.imBrot, Self.nudeln, Self.suppe, Self.andereKohlgerichte, Self.kartoffel, Self.schinken, Self.schale, Self.andereSalate].flatMap { $0 }
        case .reisMitEi: return [Self.huhn, Self.suppe, Self.schale, ["vegan", "sushi", "nigiri", "maki", "salat", "salad", "curry"]].flatMap { $0 }
        case .spiegeleier: return [Self.imBrot, Self.nudeln, Self.kartoffel, Self.schinken, Self.schale, Self.andereEier].flatMap { $0 }
        case .curry: return [Self.huhn, Self.suppe, Self.schale, Self.andereFleisch, ["lamm", "lamb", "rind", "beef", "wurst"]].flatMap { $0 }
        case .bruschetta: return [Self.huhn, Self.schinken, Self.andereFleisch, Self.andereBruschetta].flatMap { $0 }
        case .halloumi:
            return [Self.huhn, Self.ei, Self.imBrot, Self.nudeln, Self.kartoffel, Self.schinken, Self.andereFleisch, Self.andereHalloumi].flatMap { $0 }
        }
    }

    /// Eine Bowl kommt in einer Schale; alle Bilder zeigen flache Teller.
    private static let schale = ["bowl", "bowls", "schussel"]
    private static let andereAvocado = ["salat", "salad", "insalata", "ensalada", "curry", "pizza", "sushi", "roll", "schnitzel", "tostada", "quesadilla"]
    private static let nudeln = ["nudel", "noodle", "pasta", "ramen"]
    private static let suppe = ["suppe", "soup", "zuppa", "sopa"]
    private static let kartoffel = ["kartoffel", "potato", "patat", "pommes", "fries", "chips", "frites", "pure"]
    private static let schinken = ["speck", "bacon", "lardon", "schinken", "ham", "jamon", "prosciutto"]
    private static let andereFleisch = ["fisch", "fish", "pesce", "lachs", "salmon", "garnele", "prawn", "shrimp", "wildschwein", "cinghiale"]
    private static let andereHaehnchen = ["bowl", "curry", "salat", "salad", "wok", "schnitzel", "nugget", "wing", "flugel", "spiess", "skewer",
                                          "brust", "breast", "petto", "pechuga", "filet", "risotto", "pizza"]
    private static let andereSalate = ["vegan", "reis", "rice", "riso", "thunfisch", "tuna", "tonno", "thon", "atun", "nicoise", "nizza", "eiersalat", "halloumi"]
    /// „Cavolo nero“ mit Ei gibt es auch als Nudel-, Reis- oder Ofengericht.
    private static let andereKohlgerichte = ["risotto", "spaghetti", "tagliatell", "pappardell", "ravioli", "tortell", "gnocchi", "lasagn", "frittata", "torta", "pizza", "crostin", "ribollita"]
    private static let andereBruschetta = ["vegan", "pilz", "champignon", "mushroom", "fungh", "seta", "avocado", "wurst", "salami", "nduja", "salsiccia", "thunfisch",
                                           "tuna", "tonno", "sardelle", "anchov", "acciug", "suppe", "soup", "pasta", "burger"]
    private static let andereHalloumi = ["vegan", "burger", "reis", "rice", "couscous", "bulgur", "quinoa", "linse", "lentil", "melone", "melon", "bowl", "falafel", "rind", "beef"]
    private static let andereEier = ["reis", "rice", "nasi", "schnitzel", "steak", "spinat", "spinach", "pizza", "salat", "salad", "bohnen", "beans"]
    private static let huhn = ["huhn", "brathuhn", "hahnchen", "hendl", "poulet", "pollo", "chicken"]
    private static let ei = ["ei", "eier", "eiern", "spiegelei", "egg", "eggs", "uovo", "uova", "oeuf", "oeufs", "huevo", "huevos"]
    private static let imBrot = ["wrap", "burger", "sandwich", "brot", "fladenbrot", "bread", "toast", "pita", "durum", "doner", "doener", "tasche", "baguette", "panini", "taco"]
    private static let ohneFleisch = ["vegan", "veggie", "vegetar", "vegetal", "tofu", "soja", "linse", "lentil", "lentic", "lentej"]
    private static let ohne = ["ohne", "without", "no", "senza", "sans", "sin"]

    /// Tierische Bestandteile auf dem Foto (Kennungen wie in `TopDish.contains`).
    private var tierisches: Set<String> {
        switch self {
        case .falafel, .curry, .bruschetta, .halloumi: return []
        case .hackfleisch: return ["meat"]
        case .haehnchenAvocado, .haehnchen: return ["poultry"]
        case .salatMitEi, .reisMitEi, .spiegeleier: return ["egg"]
        }
    }

    /// Alles, was jemand auf dem Foto erkennen und meiden könnte.
    private var zeigt: Set<String> {
        switch self {
        case .falafel: return ["dairy", "sesame", "gluten"]
        case .hackfleisch: return ["meat", "gluten", "dairy"]
        case .reisMitEi: return ["egg", "soy"]
        // Weiße Krümel im Grünkohl: Feta.
        case .haehnchen: return ["poultry", "dairy"]
        case .salatMitEi: return ["egg", "dairy"]
        // Grobes Salz auf dem Brot lässt sich für Käse halten.
        case .bruschetta: return ["gluten", "dairy"]
        case .halloumi: return ["dairy"]
        case .haehnchenAvocado, .spiegeleier, .curry: return tierisches
        }
    }

    /// Das passende Beispielbild oder `nil`. `enthaelt` sind die erkannten Bestandteile des Gerichts (leer = unbekannt).
    static func passend(zu namen: [String], enthaelt: [String] = [], profil: DinerProfile) -> Beispielbild? {
        let worte = namen.flatMap(zerlegt)
        guard !worte.isEmpty, !steht(ohne, in: worte) else { return nil }
        let gemieden = Set(profil.restrictions.flatMap(\.forbiddenContents))
        return allCases.first { bild in
            bild.gruppen.allSatisfy { steht($0, in: worte) } && !steht(bild.ausschluss, in: worte)
                && bild.stimmt(mit: Set(enthaelt))
                && bild.zeigt.isDisjoint(with: gemieden)
                && Dislikes.found(profil.dislikes, in: [bild.zutaten]).isEmpty
        }
    }

    /// Widerspricht das Foto den erkannten Bestandteilen? Kein anderes Fleisch, und das gezeigte muss drin sein.
    private func stimmt(mit bestandteile: Set<String>) -> Bool {
        guard !bestandteile.isEmpty else { return true }
        var tiere = bestandteile.intersection(["meat", "pork", "poultry", "fish", "seafood"])
        if tiere.remove("pork") != nil { tiere.insert("meat") }
        return tierisches.isSubset(of: tiere.union(bestandteile)) && tiere.isSubset(of: tierisches)
    }

    private static func zerlegt(_ text: String) -> [String] {
        text.replacingOccurrences(of: "œ", with: "oe").replacingOccurrences(of: "Œ", with: "oe").replacingOccurrences(of: "ß", with: "ss")
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
    }

    private static func steht(_ gesucht: [String], in worte: [String]) -> Bool {
        let satz = " " + worte.joined(separator: " ") + " "
        return gesucht.contains { wort in
            if wort.contains(" ") { return satz.contains(" " + wort + " ") }
            return wort.count <= 4 ? worte.contains(wort) : worte.contains { $0.contains(wort) }
        }
    }
}

extension TopDish {
    func beispielbild(_ profil: DinerProfile) -> Beispielbild? {
        Beispielbild.passend(zu: [dish, originalName], enthaelt: contains, profil: profil)
    }

    /// Die Zutaten, die im Namen stehen, das Wichtigste zuerst: „Gegrillter Wolfsbarsch mit Gemüse“ wird
    /// „Gegrillter Wolfsbarsch“ und „Gemüse“. Nichts wird ergänzt.
    var lesbareZutaten: [String] {
        var text = dish
        for wort in [" mit ", " und ", " with ", " and ", " an ", " auf "] { text = text.replacingOccurrences(of: wort, with: "|") }
        let teile: [String] = text.components(separatedBy: CharacterSet(charactersIn: "|,;"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { $0.prefix(1).uppercased() + $0.dropFirst() }
        return Array(teile.prefix(3))
    }
}

extension Visit {
    /// Beispielbild zum gewählten Gericht; `nil` ohne Wahl oder ohne passendes Bild.
    func beispielbild(_ profil: DinerProfile) -> Beispielbild? {
        guard chosenRank != nil else { return nil }
        return chosen?.beispielbild(profil) ?? Beispielbild.passend(zu: [chosenDish], profil: profil)
    }
}

// MARK: - Ansichten

/// Runder Teller: das Beispielbild, sonst der leere Teller mit den Worten der Karte (groß) oder einem Zeichen (klein).
struct Speiseteller: View {
    let bild: Beispielbild?
    let durchmesser: CGFloat
    var worte: [String] = []
    /// Schriftgröße der Worte im Verhältnis zum Teller; kleine Teller brauchen eine größere.
    var schriftanteil: CGFloat = 0.1

    var body: some View {
        Group {
            if let foto = bild?.foto {
                Tellerfoto(foto: foto, durchmesser: durchmesser)
            } else {
                Teller(durchmesser: durchmesser) {
                    if worte.isEmpty, durchmesser < 100 {
                        Image(systemName: "fork.knife").font(.system(size: durchmesser * 0.3)).foregroundStyle(Farbe.grauAufWeiss)
                    } else {
                        schrift
                    }
                }
            }
        }
        .accessibilityHidden(true)
    }

    private var schrift: some View {
        VStack(spacing: durchmesser * 0.02) {
            ForEach(worte.indices, id: \.self) { index in
                if index == 0 {
                    Tellertext(text: worte[index], groesse: durchmesser * schriftanteil, breite: durchmesser * 0.66, zeilen: 3)
                } else {
                    Text(worte[index])
                        .font(.system(size: max(durchmesser * 0.07, 12)))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.6)
                }
            }
        }
        .frame(maxHeight: durchmesser * 0.62)
    }
}

/// Schild „Beispiel“ auf dem Tuch im Einstieg und auf der Bezahlseite; es liegt nie auf Teller oder Essen.
struct Bildschild: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Farbe.schwarz, in: Capsule())
            .accessibilityHidden(true)
    }
}
