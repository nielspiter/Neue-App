import SwiftUI
import PhotoCore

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

/// Ordnet Essen nach dem Namen einer Gruppe zu (deutsch und englisch); daraus folgt das Zeichen im schmalen Fach.
enum Food {
    private static let green: UInt32 = 0xB3C78F
    private static let red: UInt32 = 0xE79A82
    private static let yellow: UInt32 = 0xF3CB6B
    private static let brown: UInt32 = 0xCDA47F
    private static let cream: UInt32 = 0xEFE2C6
    private static let sand: UInt32 = 0xDFD1B9

    private static let words: [(UInt32, [String])] = [
        (green, ["salat", "salad", "grünkohl", "kohl", "kale", "cabbage", "spinat", "spinach", "brokkoli", "broccoli", "gurke", "cucumber",
                 "zucchini", "courgette", "avocado", "guacamole", "kräuter", "herb", "rucola", "arugula", "rocket", "lettuce", "spargel",
                 "asparagus", "gemüse", "vegetable", "olive", "pesto", "lauch", "leek", "sellerie", "celery", "erbse", "peas", "green bean"]),
        (red, ["tomat", "paprika", "pepper", "beere", "berr", "lachs", "salmon", "garnele", "shrimp", "schinken", "ham ", "speck", "bacon",
               "karotte", "möhre", "carrot", "rotkohl", "red cabbage", "salami", "bolognese"]),
        (yellow, [" ei ", "eier", "spiegelei", "rührei", "egg", "omelett", "käse", "cheese", "halloumi", "butter", "mais", "corn", "kürbis",
                  "pumpkin", "zitrone", "lemon", "curry", "kichererbse", "chickpea", "hummus"]),
        (brown, ["fleisch", "hack", "beef", "meat", "rind", "steak", "schwein", "pork", "huhn", "hähnchen", "hühn", "chicken", "pute", "turkey",
                 "wurst", "sausage", "tofu", "pilz", "champignon", "mushroom", "nuss", "nüsse", "nut", "mandel", "almond", "falafel", "kerne",
                 "seed", "kaffee", "coffee", "bohne", "bean", "schoko", "choco", "burger", "schnitzel", "zwiebel", "onion"]),
        (cream, ["blumenkohl", "cauliflower", "joghurt", "yog", "sahne", "cream", "creme", "quark", "skyr", "mozzarella", "feta", "mayo", "reis",
                 "rice", "nudel", "pasta", "spaghetti", "noodle", "brot", "bread", "kartoffel", "potato", "pommes", "fries", "fisch", "fish",
                 "thunfisch", "tuna", "milch", "milk", "kokos", "coconut", "kohlrabi"])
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
        if has(["kaffee", "coffee", "espresso", "cappuccino", "latte", " tee ", " tea "]) { return "cup.and.saucer.fill" }
        if has(["fisch", "fish", "lachs", "salmon", "tuna"]) { return "fish.fill" }
        return hex(for: name) == green ? "leaf.fill" : "fork.knife"
    }
}
