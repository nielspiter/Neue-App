import SwiftUI
import PhotoCore

/// Ein Bestandteil in einem Fach ohne Foto.
struct FoodPart: Hashable {
    let name: String
    /// Menge auf dem Teller in Gramm.
    let weight: Double
}

/// Fach ohne Foto: die Bestandteile als beschriftete Felder in den Farben des Essens, wie in einer Dose mit Trennwänden.
/// Kein erfundenes Bild. Die Aufteilung zeigt die Menge auf dem Teller, die ganze Fläche weiterhin die Netto-Kohlenhydrate.
struct FoodFill: View {
    let parts: [FoodPart]
    let size: CGSize
    var fontSize: CGFloat = 15
    var padding: CGFloat = 12
    /// So viel Platz braucht unten eine Beschriftung; dort steht kein Name.
    var captionHeight: CGFloat = 0
    var showsNames = true

    private static let gap: CGFloat = 3
    private static let smallestShare: Double = 0.14

    private var shown: [FoodPart] {
        Array(parts.filter { !$0.name.isEmpty }.sorted { $0.weight > $1.weight }.prefix(4))
    }

    var body: some View {
        if shown.isEmpty {
            Tone.plain
        } else if shown.count == 1 {
            single(shown[0].name)
        } else {
            fields
        }
    }

    /// Ein einzelnes Essen: Name und Zeichen, im schmalen Fach nur das Zeichen. So bleibt kein Streifen ohne Erklärung.
    private func single(_ name: String) -> some View {
        let hasName = showsNames && size.width >= fontSize * 5
        let isRoomy = size.height >= fontSize * 5 && captionHeight == 0
        return ZStack {
            Food.color(for: name)
            if hasName {
                TileName(name: name, size: size, fontSize: fontSize, padding: padding)
                if isRoomy {
                    Image(systemName: Food.symbol(for: name))
                        .font(.system(size: min(min(size.width, size.height) * 0.3, 44)))
                        .foregroundStyle(Food.ink.opacity(0.4))
                        .padding(padding)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                }
            } else {
                Image(systemName: Food.symbol(for: name))
                    .font(.system(size: min(max(size.width * 0.6, 7), 18)))
                    .foregroundStyle(Food.ink)
            }
        }
    }

    /// Breite Fächer teilen sich nebeneinander, hohe untereinander.
    private var isRow: Bool { size.width > size.height * 1.4 }

    private var lengths: [CGFloat] {
        let list = shown
        let sum: Double = list.reduce(0) { $0 + max($1.weight, 0) }
        let shares: [Double] = list.map { max(sum > 0 ? $0.weight / sum : 0, Self.smallestShare) }
        let all: Double = shares.reduce(0, +)
        let room: CGFloat = max((isRow ? size.width : size.height) - Self.gap * CGFloat(list.count - 1), 1)
        return shares.map { room * CGFloat($0 / all) }
    }

    private var fields: some View {
        let list = shown
        let lengths = self.lengths
        let layout = isRow ? AnyLayout(HStackLayout(spacing: Self.gap)) : AnyLayout(VStackLayout(spacing: Self.gap))
        return layout {
            ForEach(list.indices, id: \.self) { index in
                field(list[index], isRow ? CGSize(width: lengths[index], height: size.height) : CGSize(width: size.width, height: lengths[index]),
                      top: isRow ? 0 : lengths.prefix(index).reduce(0, +))
            }
        }
        .frame(width: size.width, height: size.height)
        .background(Tone.floor)
    }

    private func field(_ part: FoodPart, _ field: CGSize, top: CGFloat) -> some View {
        let isFree = top + fontSize * 2 <= size.height - captionHeight
        let hasRoom = field.width >= fontSize * 4.5 && field.height >= fontSize * 1.7
        return ZStack(alignment: .topLeading) {
            Food.color(for: part.name)
            if showsNames, isFree, hasRoom {
                Text(part.name)
                    .font(.system(size: fontSize - 1, weight: .semibold))
                    .lineLimit(field.height >= fontSize * 3.2 ? 2 : 1)
                    .minimumScaleFactor(0.75)
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(Food.ink)
                    .padding(.horizontal, padding * 0.8)
                    .padding(.vertical, 5)
            }
        }
        .frame(width: field.width, height: field.height)
        .clipShape(RoundedRectangle(cornerRadius: min(9, min(field.width, field.height) / 3), style: .continuous))
    }
}

/// Ruhige Farben nach dem Namen des Essens (deutsch und englisch). Unbekanntes bleibt sandfarben.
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

    static func color(for name: String) -> Color { Color(hex: hex(for: name)) }
}
