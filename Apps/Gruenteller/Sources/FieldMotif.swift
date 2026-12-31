import SwiftUI

/// Bild für ein Feld ohne eigenes Foto. Jedes zeigt genau eine Zutat, nie etwas, das nicht auf dem Teller lag.
enum IngredientPicture: String, CaseIterable, Sendable {
    /// Fläschchen und Tablette: abgehakte Ergänzung für B12 oder Algenöl.
    case supplement = "zutat-b12"
    /// Nur die Tablette: Jod gibt es hier nie als Tropfen.
    case tablet = "zutat-tablette"
    case salt = "zutat-jodsalz"
    case oats = "zutat-hafer"
    case rice = "zutat-reis"
    case bread = "zutat-brot"
    case walnuts = "zutat-walnuss"
    /// Geschrotete Leinsamen, nicht das Öl.
    case linseeds = "zutat-leinsamen"
    /// Kichererbsen, Linsen, Bohnen.
    case legumes = "zutat-huelsen"
    case broccoli = "zutat-brokkoli"
    case kale = "zutat-gruenkohl"

    /// Ein einzelnes Ding steht freigestellt im Feld; Loses füllt es ganz, bis an den Rand.
    var isSingle: Bool { self == .supplement || self == .tablet || self == .salt }
    var fileType: String { isSingle ? "png" : "jpg" }

    /// Nur Lebensmittel, die auf dem Bild zu sehen sind. Alles andere (Drink, Tofu, Öl) bekommt seinen Namen.
    static func of(_ food: String) -> IngredientPicture? {
        switch food {
        case "iodsalt": return .salt
        case "oats": return .oats
        case "rice": return .rice
        case "bread": return .bread
        case "walnuts": return .walnuts
        case "linseeds": return .linseeds
        case "lentils", "chickpeas", "beans": return .legumes
        case "broccoli": return .broccoli
        case "kale": return .kale
        default: return nil
        }
    }
}

/// Foto zu einem Eintrag aus `GapFoods`: eine Datei und der Ausschnitt, auf dem nur dieses Lebensmittel zu sehen ist.
struct FoodPhoto: Equatable, Sendable {
    let file: String
    var type = "jpg"
    /// Quadrat in Anteilen des Bildes; `nil` = freigestelltes Ding, ganz gezeigt.
    var part: CGRect?

    private static let supplement = FoodPhoto(file: "zutat-b12", type: "png")

    static func of(_ food: String) -> FoodPhoto? {
        switch food {
        case "iodsalt": return FoodPhoto(file: "zutat-jodsalz", type: "png")
        case "b12tablet", "algaeoil": return supplement
        case "iodtablet": return FoodPhoto(file: "zutat-tablette", type: "png")
        case "oats": return FoodPhoto(file: "zutat-hafer", part: CGRect(x: 0, y: 0, width: 0.5, height: 0.5))
        case "walnuts": return FoodPhoto(file: "zutat-walnuss", part: CGRect(x: 0, y: 0, width: 0.5, height: 0.5))
        case "linseeds": return FoodPhoto(file: "zutat-leinsamen", part: CGRect(x: 0, y: 0, width: 0.5, height: 0.5))
        case "kale": return FoodPhoto(file: "zutat-gruenkohl", part: CGRect(x: 0, y: 0, width: 1, height: 1))
        case "iodbread": return FoodPhoto(file: "zutat-brot", part: CGRect(x: 0, y: 0, width: 1, height: 1))
        case "chickpeas": return FoodPhoto(file: "zutat-kichererbsen", type: "png")
        case "lentils", "lentils_iron":
            return FoodPhoto(file: "zutat-huelsen", part: CGRect(x: 0.594, y: 0.802, width: 0.198, height: 0.198))
        case "tofu", "calciumtofu": return FoodPhoto(file: "demo-tofu", part: CGRect(x: 0.464, y: 0.381, width: 0.202, height: 0.202))
        case "tempeh": return FoodPhoto(file: "demo-tempeh", part: CGRect(x: 0.488, y: 0.071, width: 0.333, height: 0.333))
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

    /// Bild der Ergänzung, die diesen Nährstoff deckt.
    static func supplement(for nutrient: Nutrient) -> FieldMotif {
        .picture(nutrient == .iodine ? .tablet : .supplement)
    }

    /// Kurz genug für ein Feld.
    private static func shortName(_ food: QuickFood) -> String {
        switch food.id {
        case "calciumdrink", "calciumplain", "soydrink", "oatdrink", "almonddrink", "oatcalcium", "oatfortified", "almondcalcium",
             "almondfortified", "b12plain", "oatb12", "almondb12":
            return T("field.name.drink")
        case "soyyogurt": return T("field.name.yogurt")
        case "yeastflakes", "yeastplain": return T("field.name.yeast")
        case "mineralwater": return T("field.name.water")
        default: return food.title
        }
    }

    static func extra(_ extra: PlateExtra) -> FieldMotif {
        switch extra {
        case .iodisedSalt: return .picture(.salt)
        case .fortifiedDrink: return .name(T("field.name.drink"))
        case .linseedOil: return .name(T("quick.linseedoil"))
        }
    }

    /// Wofür ein Lebensmittel bekannt ist. Liefert es mindestens halb so viel wie das stärkste, steht es im Feld:
    /// Bei Haferbrei mit Sojadrink, Walnüssen und Leinsamen zeigt Calcium den Drink und Eisen die Haferflocken.
    private static func isTypical(_ food: String, for nutrient: Nutrient) -> Bool {
        switch nutrient {
        case .calcium:
            return ["calciumdrink", "calciumplain", "soydrink", "oatcalcium", "oatfortified", "almondcalcium", "almondfortified", "soyyogurt", "tofu",
                    "kale", "broccoli", "mineralwater"].contains(food)
        case .iron: return ["oats", "millet", "lentils", "chickpeas", "beans", "tofu", "tempeh"].contains(food)
        case .omega3: return ["walnuts", "linseeds", "linseedoil", "chia"].contains(food)
        case .protein, .iodine, .b12: return false
        }
    }

    /// Das Lebensmittel, das diesen Nährstoff vor allem liefert.
    static func top(_ nutrient: Nutrient, in picks: [(QuickFood, Double)]) -> FieldMotif? {
        guard let best = strongest(nutrient, in: picks) else { return nil }
        let typical = picks.filter { isTypical($0.0.id, for: nutrient) }
        if let known = strongest(nutrient, in: typical), known.amount >= best.amount / 2 {
            return FieldMotif.food(known.food)
        }
        return FieldMotif.food(best.food)
    }

    /// Motive eines ganzen Tellers: Nebeneinander liegt nie zweimal dasselbe Bild, wenn eine andere Zutat den Nährstoff
    /// mindestens halb so gut liefert. Was es als Bild gibt, geht dabei vor.
    static func plate(_ picks: [(QuickFood, Double)], covered: Set<Nutrient> = []) -> [Nutrient: FieldMotif] {
        var out: [Nutrient: FieldMotif] = [:]
        for nutrient in covered { out[nutrient] = supplement(for: nutrient) }
        let order: [Nutrient] = [.iron, .calcium, .omega3, .iodine, .b12, .protein]
        for nutrient in order where !covered.contains(nutrient) {
            guard let first = top(nutrient, in: picks) else { continue }
            let beside = neighbours(nutrient).compactMap { out[$0] }
            if beside.contains(first) {
                out[nutrient] = second(nutrient, in: picks, avoiding: beside) ?? first
            } else {
                out[nutrient] = first
            }
        }
        return out
    }

    private static func neighbours(_ nutrient: Nutrient) -> [Nutrient] {
        let order = Nutrient.plateOrder
        guard let index = order.firstIndex(of: nutrient) else { return [] }
        return [order[(index + 1) % order.count], order[(index + order.count - 1) % order.count]]
    }

    private static func second(_ nutrient: Nutrient, in picks: [(QuickFood, Double)], avoiding used: [FieldMotif]) -> FieldMotif? {
        let least = (strongest(nutrient, in: picks)?.amount ?? 0) / 2
        var name: (motif: FieldMotif, amount: Double)?
        var picture: (motif: FieldMotif, amount: Double)?
        for (food, portions) in picks {
            let amount = food.amounts[nutrient] * portions
            let motif = FieldMotif.food(food)
            guard amount > 0, amount >= least, !used.contains(motif) else { continue }
            if case .picture = motif {
                if amount > (picture?.amount ?? 0) { picture = (motif: motif, amount: amount) }
            } else if amount > (name?.amount ?? 0) {
                name = (motif: motif, amount: amount)
            }
        }
        return picture?.motif ?? name?.motif
    }

    private static func strongest(_ nutrient: Nutrient, in picks: [(QuickFood, Double)]) -> (food: QuickFood, amount: Double)? {
        var best: (food: QuickFood, amount: Double)?
        for (food, portions) in picks {
            let amount = food.amounts[nutrient] * portions
            if amount > (best?.amount ?? 0) { best = (food: food, amount: amount) }
        }
        return best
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
            out[nutrient] = covered.contains(nutrient) ? FieldMotif.supplement(for: nutrient) : motif(nutrient)
        }
        guard source == "table" else { return out }
        // Jod und B12 kennt nur `motif` (Jodsalz steht nicht im Namen); die übrigen Felder wiederholen sich nicht.
        let foods = QuickFoods.named(name, plants: plantNames).map { ($0, 1.0) }
        let shown = FieldMotif.plate(foods, covered: covered)
        for nutrient in [Nutrient.iron, .calcium, .omega3, .protein] {
            if let motif = shown[nutrient] { out[nutrient] = motif }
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
    /// Platz für Schrift im Feld: siehe `PlateView.leavesRoom`.
    var leavesRoom = false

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
        case _ where leavesRoom:
            EmptyView()
        case .name(let name) where showsNames:
            Text(name)
                .font(.system(size: min(max(radius * 0.122, 11), 18), weight: .semibold))
                .foregroundStyle(Gruen.ink)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.6)
                .frame(width: radius * 0.66)
                .offset(place(nameShare))
        default:
            Image(systemName: "fork.knife")
                .font(.system(size: max(radius * 0.17, 9), weight: .medium))
                .foregroundStyle(Gruen.ink)
                .offset(place(0.6 * reach))
        }
    }

    /// Ist das Feld nur teils gefüllt, steht der Name oben und unten im freien Teil darüber, nicht auf der Kante der Füllung.
    private var nameShare: CGFloat { reach < 1 && index % 3 == 0 ? 0.83 : 0.64 }

    private func place(_ share: CGFloat) -> CGSize {
        PlateWedge.place(PlateWedge.angle(index), radius * share)
    }

    private func image(_ picture: IngredientPicture) -> some View {
        let filled = radius * reach
        let distance: CGFloat = picture.isSingle ? 0.68 : 0.58
        var side: CGFloat = filled * (picture.isSingle ? 0.6 : 1.2)
        var spot: CGSize = place(distance * reach)
        if leavesRoom && picture.isSingle {
            let single = PlateLabels.single(index: index, filled: filled)
            side = single.side
            spot = CGSize(width: single.center.x, height: single.center.y)
        }
        return Color.clear
            .overlay {
                if let image = PlatePhotos.ingredient(picture) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: side, height: side)
                        .offset(spot)
                }
            }
    }
}
