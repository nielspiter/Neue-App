import SwiftUI
import PhotoCore

/// Ein Bestandteil in einem Fach ohne Foto.
struct FoodPart: Hashable {
    let name: String
    /// Menge auf dem Teller in Gramm.
    let weight: Double
}

/// Großes Fach ohne Foto, dessen Bestandteile bekannt sind: beschriftete Felder in den Farben des Essens, wie in einer Dose
/// mit Trennwänden. Kein erfundenes Bild. Die Aufteilung folgt der Menge auf dem Teller, die ganze Fläche bleibt Netto-Kohlenhydrate.
struct FoodFields: View {
    let parts: [FoodPart]
    let size: CGSize
    /// So viel Platz braucht unten eine Beschriftung; dort steht kein Name.
    var captionHeight: CGFloat = 0

    private static let gap: CGFloat = 3
    private static let fontSize: CGFloat = 14
    private static let smallestShare: Double = 0.2

    /// Unter dieser Größe blieben Felder ohne Namen; dann zeigt das Fach nur eine ruhige Fläche (`FoodFill`).
    static func fits(_ parts: [FoodPart], in size: CGSize) -> Bool {
        parts.count > 1 && size.width >= 72 && size.height >= 110
    }

    /// Die größten vier.
    static func shown(_ parts: [FoodPart]) -> [FoodPart] {
        let named = parts.filter { !$0.name.isEmpty }
        return Array(named.sorted { $0.weight > $1.weight }.prefix(4))
    }

    /// Anteile der Felder, zusammen 1; auch wenig bleibt lesbar.
    static func shares(_ parts: [FoodPart]) -> [Double] {
        let sum: Double = parts.reduce(0) { $0 + max($1.weight, 0) }
        let raw: [Double] = parts.map { part in
            let share: Double = sum > 0 ? part.weight / sum : 0
            return max(share, smallestShare)
        }
        let all: Double = raw.reduce(0, +)
        return raw.map { $0 / all }
    }

    var body: some View {
        let list = Self.shown(parts)
        let count = CGFloat(max(list.count, 1))
        // Breite Fächer teilen sich nebeneinander, hohe untereinander.
        let isRow = size.width > size.height * 1.4 && size.width / count >= 90
        let length: CGFloat = isRow ? size.width : size.height
        let room: CGFloat = max(length - Self.gap * (count - 1), 1)
        let lengths: [CGFloat] = Self.shares(list).map { room * CGFloat($0) }
        let layout = isRow ? AnyLayout(HStackLayout(spacing: Self.gap)) : AnyLayout(VStackLayout(spacing: Self.gap))
        return layout {
            ForEach(list.indices, id: \.self) { index in
                let width: CGFloat = isRow ? lengths[index] : size.width
                let height: CGFloat = isRow ? size.height : lengths[index]
                let top: CGFloat = isRow ? 0 : lengths.prefix(index).reduce(0, +)
                field(list[index], CGSize(width: width, height: height), top: top)
            }
        }
        .frame(width: size.width, height: size.height)
        .background(Tone.floor)
    }

    private func field(_ part: FoodPart, _ field: CGSize, top: CGFloat) -> some View {
        let isFree = top + Self.fontSize * 2 <= size.height - captionHeight
        let hasRoom = field.width >= 60 && field.height >= Self.fontSize * 1.7
        let radius: CGFloat = min(9, min(field.width, field.height) / 3)
        return ZStack(alignment: .topLeading) {
            Food.color(for: part.name)
            if isFree, hasRoom {
                Text(part.name)
                    .font(.system(size: Self.fontSize, weight: .semibold))
                    .lineLimit(field.height >= Self.fontSize * 3.4 ? 2 : 1)
                    .minimumScaleFactor(0.75)
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(Food.ink)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
            }
        }
        .frame(width: field.width, height: field.height)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
}

/// Fach ohne Foto: eine ruhige Fläche mit Name und Grammzahl. Kein erfundenes Bild, keine Farben, die etwas bedeuten könnten.
/// Schmale Fächer zeigen statt des Namens ein Zeichen, das nie an den Rand stößt.
struct FoodFill: View {
    let name: String
    /// „≈ 16 g“; leer = nicht zeigen.
    var amount = ""
    let size: CGSize
    var fontSize: CGFloat = 15
    var padding: CGFloat = 12
    var showsNames = true

    private var hasName: Bool { showsNames && size.width >= fontSize * 5 && size.height >= fontSize * 1.7 }
    private var hasAmount: Bool { showsNames && !amount.isEmpty && size.height >= fontSize * 3.6 }

    var body: some View {
        ZStack {
            name.isEmpty ? Tone.plain : Tone.tile
            if name.isEmpty {
                EmptyView()
            } else if hasName {
                texts
            } else {
                VStack(spacing: 3) {
                    symbol
                    if hasAmount, size.width >= fontSize * 2.4 {
                        Text(amount).font(.system(size: fontSize - 2)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7).padding(.horizontal, 2)
                    }
                }
            }
        }
        .foregroundStyle(Tone.text)
        .frame(width: size.width, height: size.height)
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(name)
                .font(.system(size: fontSize, weight: .semibold))
                .lineLimit(size.height > 100 ? 4 : size.height >= fontSize * 5.5 ? 2 : 1)
                .minimumScaleFactor(0.8)
                .multilineTextAlignment(.leading)
            if hasAmount { Text(amount).font(.system(size: fontSize)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.8) }
        }
        .padding(.horizontal, padding)
        .padding(.vertical, min(padding, size.height * 0.12))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    /// Ringsum bleibt mindestens ein Viertel frei; in ganz schmalen Fächern steht kein Zeichen.
    @ViewBuilder
    private var symbol: some View {
        let side = min(size.width, size.height)
        if side >= 12 {
            Image(systemName: Food.symbol(for: name))
                .resizable()
                .scaledToFit()
                .frame(width: min(side * 0.5, 20), height: min(side * 0.5, 20))
        }
    }
}

/// Ordnet Essen nach dem Namen einer Gruppe zu (in den acht Sprachen der App); daraus folgen Farbe und Zeichen. Unbekanntes bleibt sandfarben.
enum Food {
    /// Schrift auf den Farben, hell wie dunkel dieselbe.
    static let ink = Color(hex: 0x17131A)

    private static let green: UInt32 = 0xB3C78F
    private static let red: UInt32 = 0xE79A82
    private static let yellow: UInt32 = 0xF3CB6B
    private static let brown: UInt32 = 0xCDA47F
    private static let cream: UInt32 = 0xEFE2C6
    private static let sand: UInt32 = 0xDFD1B9

    private static let words: [(UInt32, [String])] = [
        (green, ["salat", "salad", "grünkohl", "kohl", "kale", "cabbage", "spinat", "spinach", "brokkoli", "broccoli", "gurke", "cucumber",
                 "zucchini", "courgette", "avocado", "guacamole", "kräuter", "herb", "rucola", "arugula", "rocket", "lettuce", "spargel",
                 "asparagus", "gemüse", "vegetable", "olive", "pesto", "lauch", "leek", "sellerie", "celery", "erbse", "peas", "green bean",
                 "laitue", "épinard", "concombre", "chou", "courgette", "roquette", "asperge", "légume", "poireau", "céleri", "petits pois", "haricots verts",
                 "ensalada", "lechuga", "espinaca", "pepino", "col rizada", "brócoli", "calabac", "aguacate", "rúcula", "espárrago", "verdura", "puerro", "apio",
                 "insalata", "lattuga", "spinaci", "cetriol", "cavolo", "zucchin", "rucola", "asparag", "porro", "sedano", "piselli",
                 "alface", "espinafre", "couve", "abobrinha", "curgete", "abacate", "espargo", "legumes", "alho francês", "aipo", "ervilha",
                 " sla ", "spinazie", "komkommer", "kool", "asperge", "groente", "prei", "selderij", "erwt", "olijven",
                 "sałat", "szpinak", "ogórek", "ogórk", "kapust", "jarmuż", "brokuł", "cukini", "awokado", "szparag", "warzyw", " por ", "seler", "groszek", "oliwk"]),
        (red, ["tomat", "paprika", "pepper", "beere", "berr", "lachs", "salmon", "garnele", "shrimp", "schinken", "ham ", "speck", "bacon",
               "karotte", "möhre", "carrot", "rotkohl", "red cabbage", "salami", "bolognese",
               "tomate", "poivron", "fraise", "framboise", "saumon", "crevette", "jambon", "carotte", "chou rouge",
               "pimiento", "fresa", "frambuesa", "salmón", "gamba", "jamón", "zanahoria",
               "pomodor", "peperon", "fragol", "lampon", "salmone", "gamber", "prosciutto", "carot",
               "pimento", "morango", "framboesa", "salmão", "camar", "presunto", "cenoura",
               "aardbei", "framboz", "zalm", "garnal", "ham ", "wortel", "rode kool",
               "pomidor", "papryk", "truskawk", " malin", "łoso", "krewet", "szynk", "boczek", "marchew"]),
        (yellow, [" ei ", "eier", "spiegelei", "rührei", "egg", "omelett", "käse", "cheese", "halloumi", "butter", "mais", "corn", "kürbis",
                  "pumpkin", "zitrone", "lemon", "curry", "kichererbse", "chickpea", "hummus",
                  "oeuf", "œuf", "omelette", "fromage", "beurre", "maïs", "potiron", "citrouille", "citron", "pois chiche",
                  "huevo", "tortilla", "queso", "mantequilla", "maíz", "calabaza", "limón", "garbanzo",
                  "uovo", "uova", "frittata", "formaggio", "burro", "zucca", "limone", "ceci ",
                  " ovo ", " ovos ", "omelete", "queijo", "manteiga", "milho", "abóbora", "limão", "grão de bico",
                  "eieren", "omelet", "kaas", "boter", "maïs", "pompoen", "citroen", "kikkererwt",
                  "jajk", "jajecznic", "omlet", " ser ", " sera ", " serem ", "masł", "kukurydz", "dyni", "cytryn", "ciecierzyc"]),
        (brown, ["fleisch", "hack", "beef", "meat", "rind", "steak", "schwein", "pork", "huhn", "hähnchen", "hühn", "chicken", "pute", "turkey",
                 "wurst", "sausage", "tofu", "pilz", "champignon", "mushroom", "nuss", "nüsse", "nut", "mandel", "almond", "falafel", "kerne",
                 "seed", "kaffee", "coffee", "bohne", "bean", "schoko", "choco", "burger", "schnitzel", "zwiebel", "onion",
                 "viande", "bœuf", "boeuf", "porc", "poulet", "dinde", "saucisse", "champignon", "noix", "amande", "graine", "café", "chocolat", "oignon",
                 "carne", "ternera", "cerdo", "pollo", "pavo", "salchicha", " seta", "nuez", "nueces", "almendra", "semilla", "alubia", "cebolla",
                 "manzo", "maiale", "tacchino", "salsiccia", "fungh", "noci", "mandorl", "semi ", "caffè", "fagiol", "cioccolat", "cipoll",
                 "frango", "porco", " peru ", "salsicha", "cogumelo", "nozes", "amêndoa", "semente", "feijão", "cebola",
                 "vlees", "gehakt", " rund", "varken", " kip ", "kipfilet", "kalkoen", "worst", "paddenstoel", "noten", "amandel", "zaden", "koffie", "bonen", " ui ",
                 "mięs", "wołow", "wieprz", "kurczak", "indyk", "kiełbas", "grzyb", "pieczark", "orzech", "migdał", "pestk", "kawa", "fasol", "czekolad", "cebul"]),
        (cream, ["blumenkohl", "cauliflower", "joghurt", "yog", "sahne", "cream", "creme", "quark", "skyr", "mozzarella", "feta", "mayo", "reis",
                 "rice", "nudel", "pasta", "spaghetti", "noodle", "brot", "bread", "kartoffel", "potato", "pommes", "fries", "fisch", "fish",
                 "thunfisch", "tuna", "milch", "milk", "kokos", "coconut", "kohlrabi",
                 "chou fleur", "yaourt", "crème", "lait ", " riz ", "pâtes", "nouille", " pain ", "pomme de terre", "frites", "poisson", "thon ", "noix de coco",
                 "coliflor", "yogur", " nata ", "leche", "arroz", "fideos", " pan ", "patata", "pescado", "atún", "coco ",
                 "cavolfiore", "panna", "latte ", " riso ", " pane ", "patat", "pesce", "tonno", "cocco",
                 "couve flor", "iogurte", "natas", "leite", "massa", "pão ", "batata", "peixe", "atum",
                 "bloemkool", "slagroom", "melk", "rijst", "brood", "aardappel", "friet", " vis ", "tonijn",
                 "kalafior", "jogurt", "śmietan", "mlek", "ryż", "makaron", "chleb", "ziemniak", "frytk", " ryb", "tuńczyk", "kokos"])
    ]

    /// Es zählt, was im Namen zuerst steht („Kaffee mit Sahne“ ist Kaffee), bei gleicher Stelle das längere Wort.
    static func hex(for name: String) -> UInt32 {
        let text = " " + name.lowercased().map { $0.isLetter ? String($0) : " " }.joined() + " "
        var best: (start: String.Index, length: Int, hex: UInt32)?
        for (hex, list) in words {
            for word in list {
                guard let start = text.range(of: word)?.lowerBound else { continue }
                if let known = best, start > known.start || (start == known.start && word.count <= known.length) { continue }
                best = (start, word.count, hex)
            }
        }
        return best?.hex ?? sand
    }

    /// Zeichen zum Essen; was keines hat, bekommt Gabel und Messer.
    static func symbol(for name: String) -> String {
        let text = " " + name.lowercased() + " "
        func has(_ words: [String]) -> Bool { words.contains { text.contains($0) } }
        if has(["kaffee", "coffee", "espresso", "cappuccino", "latte", "caffè", "café", "koffie", " kawa", " tee ", " tea ", " thé ", " té ", " tè ", " chá ", " thee ", "herbat"]) { return "cup.and.saucer.fill" }
        if has(["fisch", "fish", "lachs", "salmon", "tuna", "poisson", "saumon", " thon ", "pescado", "salmón", "atún", "pesce", "tonno", "peixe",
                "salmão", "atum", " vis ", "zalm", "tonijn", "ryb", "łoso", "tuńczyk"]) { return "fish.fill" }
        return hex(for: name) == green ? "leaf.fill" : "fork.knife"
    }

    static func color(for name: String) -> Color { Color(hex: hex(for: name)) }
}
