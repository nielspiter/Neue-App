import SwiftUI

/// Freigestelltes Bild für ein Feld ohne eigenes Foto. Es zeigt nur, was wirklich gemeint ist.
enum IngredientPicture: String, Sendable {
    /// Fläschchen und Tablette: jede abgehakte Ergänzung (B12, Jod-Tablette, Algenöl).
    case supplement = "zutat-b12"
    case salt = "zutat-jodsalz"
    /// Walnüsse und geschrotete Leinsamen.
    case omega = "zutat-omega"
    /// Kichererbsen, Linsen, Bohnen.
    case legumes = "zutat-huelsen"
    /// Brokkoli, Grünkohl, Paprika.
    case vegetables = "zutat-gemuese"
    /// Haferflocken, Reis, Brot.
    case grains = "zutat-getreide"

    /// Ein einzelnes Ding steht ganz im Feld; Loses füllt es bis an den Rand.
    var isSingle: Bool { self == .supplement || self == .salt }

    /// Nur Lebensmittel, die auf dem Bild zu sehen sind (Leinöl steht beim Leinsamen).
    static func of(_ food: String) -> IngredientPicture? {
        switch food {
        case "iodsalt": return .salt
        case "walnuts", "linseeds", "linseedoil": return .omega
        case "lentils", "chickpeas", "beans": return .legumes
        case "broccoli", "kale": return .vegetables
        case "oats", "rice", "bread": return .grains
        default: return nil
        }
    }
}

/// Was in einem Feld ohne Foto liegt: ein Bild oder, wenn keines passt, der Name.
enum FieldMotif: Equatable, Sendable {
    case picture(IngredientPicture)
    case name(String)

    static func food(_ food: QuickFood) -> FieldMotif {
        if let picture = IngredientPicture.of(food.id) { return .picture(picture) }
        return .name(shortName(food))
    }

    /// Kurz genug für ein Feld.
    private static func shortName(_ food: QuickFood) -> String {
        switch food.id {
        case "calciumdrink", "soydrink": return T("field.name.drink")
        case "soyyogurt": return T("field.name.yogurt")
        case "yeastflakes": return T("field.name.yeast")
        case "mineralwater": return T("field.name.water")
        default: return food.title
        }
    }

    static func extra(_ extra: PlateExtra) -> FieldMotif {
        switch extra {
        case .iodisedSalt: return .picture(.salt)
        case .fortifiedDrink: return .name(T("field.name.drink"))
        case .linseedOil: return .picture(.omega)
        }
    }

    /// Das Lebensmittel mit dem größten Beitrag zu diesem Nährstoff.
    static func top(_ nutrient: Nutrient, in picks: [(QuickFood, Double)]) -> FieldMotif? {
        var best: QuickFood?
        var most = 0.0
        for (food, portions) in picks {
            let amount = food.amounts[nutrient] * portions
            if amount > most {
                most = amount
                best = food
            }
        }
        return best.map { FieldMotif.food($0) }
    }

    /// Die Ergänzung am Ergebnis mit dem größten Beitrag.
    static func top(_ nutrient: Nutrient, in extras: Set<PlateExtra>) -> FieldMotif? {
        let giving = extras.filter { $0.amounts[nutrient] > 0 }
        let best = giving.max { $0.amounts[nutrient] < $1.amounts[nutrient] }
        return best.map { FieldMotif.extra($0) }
    }

    /// Eine gespeicherte Mahlzeit: ihre Zutaten stehen im Namen und in der Pflanzenliste, Jodsalz nur in der Menge.
    static func meal(_ nutrient: Nutrient, name: String, plants: [String], amount: Double, fromTable: Bool) -> FieldMotif? {
        guard amount > 0 else { return nil }
        let foods = fromTable ? QuickFoods.named(name, plants: plants) : []
        if nutrient == .iodine {
            let known = foods.reduce(0.0) { $0 + $1.amounts.iodine }
            let least = fromTable ? 15.0 : PlateExtra.iodisedSalt.amounts.iodine
            if amount >= max(least, known * 2) { return .picture(.salt) }
        }
        if let motif = top(nutrient, in: foods.map { ($0, 1.0) }) { return motif }
        if nutrient == .b12, amount >= PlateExtra.fortifiedDrink.amounts.b12 { return .extra(.fortifiedDrink) }
        return nil
    }
}

extension QuickFoods {
    /// Lebensmittel eines gespeicherten Tellers aus der Tabelle.
    static func named(_ name: String, plants: [String]) -> [QuickFood] {
        let titles = Set(plants.map { $0.lowercased() })
        var found = all.filter { titles.contains($0.title.lowercased()) }
        for food in match(name) where !found.contains(food) { found.append(food) }
        return found
    }
}

extension Plate {
    /// Motiv eines Felds, wenn dort kein Foto liegt.
    func motif(_ nutrient: Nutrient) -> FieldMotif? {
        FieldMotif.meal(nutrient, name: name, plants: plantNames, amount: amounts[nutrient], fromTable: source == "table")
    }

    func motifs(covered: Set<Nutrient> = []) -> [Nutrient: FieldMotif] {
        var out: [Nutrient: FieldMotif] = [:]
        for nutrient in Nutrient.allCases {
            out[nutrient] = covered.contains(nutrient) ? .picture(.supplement) : motif(nutrient)
        }
        return out
    }

    /// Bild für die Vorschau ohne Foto: die Zutat mit den meisten Kalorien, von der es ein Bild gibt.
    var thumbPicture: IngredientPicture? {
        let foods = QuickFoods.named(name, plants: plantNames).sorted { $0.amounts.kcal > $1.amounts.kcal }
        return foods.lazy.compactMap { IngredientPicture.of($0.id) }.first
    }
}

/// Inhalt eines Felds ohne Foto auf neutralem Grund. `radius` = Essfläche, `reach` = Füllhöhe.
struct FieldMotifView: View {
    let motif: FieldMotif?
    let index: Int
    let radius: CGFloat
    let reach: CGFloat
    let gap: CGFloat
    /// Auf sehr kleinen Tellern wären Wörter nicht lesbar, dort steht ein Besteck-Zeichen.
    var showsNames = true

    var body: some View {
        ZStack {
            PlateWedge(index: index, reach: reach, gap: gap).fill(Gruen.tray)
            content
        }
        .frame(width: radius * 2, height: radius * 2)
    }

    @ViewBuilder
    private var content: some View {
        switch motif {
        case .picture(let picture):
            image(picture).clipShape(PlateWedge(index: index, reach: reach, gap: gap))
        case .name(let name) where showsNames:
            Text(name)
                .font(.system(size: max(radius * 0.115, 10), weight: .semibold))
                .foregroundStyle(Gruen.ink)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .frame(width: radius * 0.66)
                .offset(place(0.64))
        default:
            Image(systemName: "fork.knife")
                .font(.system(size: max(radius * 0.17, 9), weight: .medium))
                .foregroundStyle(Gruen.ink)
                .offset(place(0.6 * reach))
        }
    }

    private func place(_ share: CGFloat) -> CGSize {
        PlateWedge.place(PlateWedge.angle(index), radius * share)
    }

    private func image(_ picture: IngredientPicture) -> some View {
        let filled = radius * reach
        let side = filled * (picture.isSingle ? 0.6 : 1.2)
        let distance: CGFloat = picture.isSingle ? 0.68 : 0.58
        return Color.clear
            .overlay {
                if let image = PlatePhotos.ingredient(picture) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: side, height: side)
                        .offset(place(distance * reach))
                }
            }
    }
}
