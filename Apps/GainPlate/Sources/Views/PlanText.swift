import SwiftUI
import SwiftData
import PhotoCore

/// Texte und Eintragen für Wochenplan und Rezepte, gemeinsam für Plan, Rezeptliste und Rezept-Ansicht.
enum PlanText {
    static func slotTitle(_ slot: PlanDish.Slot) -> String {
        switch slot {
        case .breakfast: return T("slot.breakfast")
        case .lunch: return T("slot.lunch")
        case .dinner: return T("slot.dinner")
        case .snack: return T("week.slot.snack")
        }
    }

    /// Symbol im Bildfeld des Wochenplans (GP-0370).
    static func slotSymbol(_ slot: PlanDish.Slot) -> String {
        switch slot {
        case .breakfast: return "sunrise"
        case .lunch: return "sun.max"
        case .dinner: return "moon"
        case .snack: return "takeoutbag.and.cup.and.straw"
        }
    }

    /// Ein Ei in Gramm: USDA food_portion „1 large“ = 50 g (`Ingredients.json`, „egg.large“; Messlatte Nr. 38). Die
    /// Zahl hinter `??` gilt nur, wenn die Datei nicht lesbar ist, und ist derselbe USDA-Wert.
    static let eggGrams: Double = USDATables.portionGrams("egg.large") ?? 50

    /// Einkaufsübliche Einheiten: Milch in Litern, Eier in Stück (`eggGrams`, 50 g), sonst g/kg.
    static func amountText(_ id: String, _ grams: Double, exact: Bool = false) -> String {
        switch id {
        case "milk": return exact ? "\(((grams / 10).rounded() * 10).whole) ml" : "\((grams / 1000).formatted(.number.precision(.fractionLength(0...1)))) l"
        case "eggs": return T("week.eggs", max(Int((grams / eggGrams).rounded(exact ? .toNearestOrAwayFromZero : .up)), 1))
        default: return exact ? "\(((grams / 5).rounded() * 5).whole) g" : amountText(grams)
        }
    }

    static func amountText(_ grams: Double) -> String {
        grams >= 1000
            ? "\((grams / 1000).formatted(.number.precision(.fractionLength(0...2)))) kg"
            : "\(grams.whole) g"
    }

    /// Kurz: „850 kcal · 32 g Eiweiß · 101 g KH · 33 g Fett“.
    static func macroLine(kcal: Double, protein: Double, carbs: Double, fat: Double) -> String {
        T("week.macroLine", kcal.whole, protein.whole, carbs.whole, fat.whole)
    }

    static func dishName(_ id: String) -> String {
        switch id {
        case "oatbowl": return T("dish.oatbowl")
        case "eggtoast": return T("dish.eggtoast")
        case "skyrbowl": return T("dish.skyrbowl")
        case "chickenrice": return T("dish.chickenrice")
        case "bolognese": return T("dish.bolognese")
        case "beanwrap": return T("dish.beanwrap")
        case "salmonpotato": return T("dish.salmonpotato")
        case "chickenpasta": return T("dish.chickenpasta")
        case "potatoeggpan": return T("dish.potatoeggpan")
        case "shake": return T("dish.shake")
        case "yoghurtnuts": return T("dish.yoghurtnuts")
        case "cheesebread": return T("dish.cheesebread")
        case "semolinapudding": return T("dish.semolinapudding")
        case "pancakes": return T("dish.pancakes")
        case "quarkbowl": return T("dish.quarkbowl")
        case "avocadotoast": return T("dish.avocadotoast")
        case "lentilstew": return T("dish.lentilstew")
        case "cheesespaetzle": return T("dish.cheesespaetzle")
        case "chiliconcarne": return T("dish.chiliconcarne")
        case "tunapasta": return T("dish.tunapasta")
        case "fishmash": return T("dish.fishmash")
        case "spinachpotato": return T("dish.spinachpotato")
        case "chickpeacurry": return T("dish.chickpeacurry")
        case "milletbowl": return T("dish.milletbowl")
        case "tofuscramble": return T("dish.tofuscramble")
        case "soyyoghurtbowl": return T("dish.soyyoghurtbowl")
        case "ricepuddingsoy": return T("dish.ricepuddingsoy")
        case "coconutrice": return T("dish.coconutrice")
        case "lentilcurry": return T("dish.lentilcurry")
        case "tofuricebowl": return T("dish.tofuricebowl")
        case "beanchili": return T("dish.beanchili")
        case "peanutrice": return T("dish.peanutrice")
        case "chickpeapotato": return T("dish.chickpeapotato")
        case "tofucurry": return T("dish.tofucurry")
        case "lentilshepherd": return T("dish.lentilshepherd")
        case "beanavocadorice": return T("dish.beanavocadorice")
        case "soyshake": return T("dish.soyshake")
        case "hummusveg": return T("dish.hummusveg")
        case "berrysoyyoghurt": return T("dish.berrysoyyoghurt")
        case "bananaricecakes": return T("dish.bananaricecakes")
        case "creamchicken": return T("dish.creamchicken")
        case "ricepudding": return T("dish.ricepudding")
        case "cocoashake": return T("dish.cocoashake")
        case "smoothie": return T("dish.smoothie")
        case "tunabread": return T("dish.tunabread")
        case "muesli": return T("dish.muesli")
        case "rolljam": return T("dish.rolljam")
        case "hamegg": return T("dish.hamegg")
        case "frenchtoast": return T("dish.frenchtoast")
        case "pbtoast": return T("dish.pbtoast")
        case "potatosoup": return T("dish.potatosoup")
        case "friedrice": return T("dish.friedrice")
        case "pestochicken": return T("dish.pestochicken")
        case "meatballs": return T("dish.meatballs")
        case "pastabake": return T("dish.pastabake")
        case "omelette": return T("dish.omelette")
        case "pizzabread": return T("dish.pizzabread")
        case "chickenwrap": return T("dish.chickenwrap")
        case "gnocchitomato": return T("dish.gnocchitomato")
        case "ricepan": return T("dish.ricepan")
        case "bananabutter": return T("dish.bananabutter")
        case "trailmix": return T("dish.trailmix")
        case "hamroll": return T("dish.hamroll")
        case "berryquark": return T("dish.berryquark")
        case "eggwrap": return T("dish.eggwrap")
        case "leanskyr": return T("dish.leanskyr")
        case "leaneggtoast": return T("dish.leaneggtoast")
        case "leantofutoast": return T("dish.leantofutoast")
        case "leanchickenrice": return T("dish.leanchickenrice")
        case "leantunasalad": return T("dish.leantunasalad")
        case "leanlentilsoup": return T("dish.leanlentilsoup")
        case "leansalmon": return T("dish.leansalmon")
        case "leanchickenpan": return T("dish.leanchickenpan")
        case "leanchickpea": return T("dish.leanchickpea")
        case "leanquark": return T("dish.leanquark")
        case "leanwrap": return T("dish.leanwrap")
        case "leansoyoat": return T("dish.leansoyoat")
        case "leanporridge": return T("dish.leanporridge")
        case "leancottagebread": return T("dish.leancottagebread")
        case "leanturkeybread": return T("dish.leanturkeybread")
        case "leanomelette": return T("dish.leanomelette")
        case "leanquarkbanana": return T("dish.leanquarkbanana")
        case "leantofuscramble": return T("dish.leantofuscramble")
        case "leansalmonbread": return T("dish.leansalmonbread")
        case "leaneggwrap": return T("dish.leaneggwrap")
        case "leanturkeypasta": return T("dish.leanturkeypasta")
        case "leanbeanchili": return T("dish.leanbeanchili")
        case "leancodpotato": return T("dish.leancodpotato")
        case "leanlentilsalad": return T("dish.leanlentilsalad")
        case "leanchickenwraps": return T("dish.leanchickenwraps")
        case "leanpotatosalad": return T("dish.leanpotatosalad")
        case "leantofuveg": return T("dish.leantofuveg")
        case "leanturkeycurry": return T("dish.leanturkeycurry")
        case "leanturkeypan": return T("dish.leanturkeypan")
        case "leanmushroompasta": return T("dish.leanmushroompasta")
        case "leanfishcurry": return T("dish.leanfishcurry")
        case "leanlentilbolo": return T("dish.leanlentilbolo")
        case "leanchickensalad": return T("dish.leanchickensalad")
        case "leanbakedpotato": return T("dish.leanbakedpotato")
        case "leantofuzucchini": return T("dish.leantofuzucchini")
        case "leanshakshuka": return T("dish.leanshakshuka")
        case "leancottageveg": return T("dish.leancottageveg")
        case "leanskyrshake": return T("dish.leanskyrshake")
        case "leansoyshake": return T("dish.leansoyshake")
        case "leaneggsbread": return T("dish.leaneggsbread")
        case "leantunabread": return T("dish.leantunabread")
        case "leanchickpeasnack": return T("dish.leanchickpeasnack")
        case "leanbeansalad": return T("dish.leanbeansalad")
        case "leanturkeysandwich": return T("dish.leanturkeysandwich")
        default: return id
        }
    }

    static func ingredientName(_ id: String) -> String {
        switch id {
        case "oats": return T("ing.oats")
        case "milk": return T("ing.milk")
        case "banana": return T("ing.banana")
        case "peanutbutter": return T("ing.peanutbutter")
        case "eggs": return T("ing.eggs")
        case "bread": return T("ing.bread")
        case "cheese": return T("ing.cheese")
        case "oil": return T("ing.oil")
        case "skyr": return T("ing.skyr")
        case "berries": return T("ing.berries")
        case "honey": return T("ing.honey")
        case "nuts": return T("ing.nuts")
        case "chicken": return T("ing.chicken")
        case "rice": return T("ing.rice")
        case "broccoli": return T("ing.broccoli")
        case "pasta": return T("ing.pasta")
        case "beef": return T("ing.beef")
        case "tomatosauce": return T("ing.tomatosauce")
        case "wraps": return T("ing.wraps")
        case "beans": return T("ing.beans")
        case "salmon": return T("ing.salmon")
        case "potatoes": return T("ing.potatoes")
        case "yoghurt": return T("ing.yoghurt")
        case "semolina": return T("ing.semolina")
        case "butter": return T("ing.butter")
        case "flour": return T("ing.flour")
        case "quark": return T("ing.quark")
        case "avocado": return T("ing.avocado")
        case "lentils": return T("ing.lentils")
        case "carrots": return T("ing.carrots")
        case "spaetzle": return T("ing.spaetzle")
        case "tuna": return T("ing.tuna")
        case "fishfingers": return T("ing.fishfingers")
        case "spinach": return T("ing.spinach")
        case "cream": return T("ing.cream")
        case "chickpeas": return T("ing.chickpeas")
        case "coconutmilk": return T("ing.coconutmilk")
        case "puddingrice": return T("ing.puddingrice")
        case "cocoa": return T("ing.cocoa")
        case "creamcheese": return T("ing.creamcheese")
        case "apple": return T("ing.apple")
        case "rolls": return T("ing.rolls")
        case "jam": return T("ing.jam")
        case "ham": return T("ing.ham")
        case "sausages": return T("ing.sausages")
        case "peas": return T("ing.peas")
        case "pesto": return T("ing.pesto")
        case "gnocchi": return T("ing.gnocchi")
        case "mozzarella": return T("ing.mozzarella")
        case "peppers": return T("ing.peppers")
        case "raisins": return T("ing.raisins")
        case "soydrink": return T("ing.soydrink")
        case "tofu": return T("ing.tofu")
        case "soyyoghurt": return T("ing.soyyoghurt")
        case "milletflakes": return T("ing.milletflakes")
        case "ricecakes": return T("ing.ricecakes")
        case "hummus": return T("ing.hummus")
        case "tomatoes": return T("ing.tomatoes")
        case "cucumber": return T("ing.cucumber")
        case "zucchini": return T("ing.zucchini")
        case "mushrooms": return T("ing.mushrooms")
        case "onions": return T("ing.onions")
        case "turkey": return T("ing.turkey")
        case "cod": return T("ing.cod")
        case "cottagecheese": return T("ing.cottagecheese")
        default: return id
        }
    }

    /// Ein Gericht als heutige Mahlzeit (Portion mal Faktor des Tages), alle vier Nährwerte. Gebucht wird über `DayAsk`.
    static func meal(_ dish: PlanDish, factor: Double) -> Meal {
        Meal(name: dishName(dish.id), kcal: (dish.kcal * factor).rounded(), protein: (dish.protein * factor).rounded(),
             carbs: (dish.carbs * factor).rounded(), fat: (dish.fat * factor).rounded(), origin: .list)
    }
}

/// Eine Kachel mit Zahl und Bezeichnung (kcal, Eiweiß, Kohlenhydrate, Fett).
struct PlanMacroTile: View {
    @Environment(\.theme) private var theme
    let value: String
    let label: String
    var highlighted = false

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(GPText.section.font.monospacedDigit())
                .foregroundStyle(Color.primary)
                .fontWeight(highlighted ? .bold : nil)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(GPText.caption.font)
                .foregroundStyle(Color.surfaceSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        // GP-0373: Zahlen frei nebeneinander, ohne graue Kästen.
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }
}

/// Vier Nährwerte nebeneinander; ab den Bedienungshilfen-Größen untereinander, damit jede Zahl ganz zu lesen ist.
struct PlanMacroRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let kcal: Double
    let protein: Double
    let carbs: Double
    let fat: Double

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 10) {
                line("\(kcal.whole) kcal", T("macro.kcal"), isMain: true)
                line("\(protein.whole) g", T("macro.protein"))
                line("\(carbs.whole) g", T("macro.carbs"))
                line("\(fat.whole) g", T("macro.fat"))
            }
        } else {
            HStack(spacing: 8) {
                PlanMacroTile(value: kcal.whole, label: "kcal", highlighted: true)
                PlanMacroTile(value: "\(protein.whole) g", label: T("macro.protein"))
                PlanMacroTile(value: "\(carbs.whole) g", label: T("macro.carbsShort"))
                PlanMacroTile(value: "\(fat.whole) g", label: T("macro.fat"))
            }
        }
    }

    /// Bezeichnung links, Zahl rechts; passt beides nicht nebeneinander, steht die Zahl darunter.
    private func line(_ value: String, _ label: String, isMain: Bool = false) -> some View {
        let number = Text(value)
            .font(GPText.section.font.monospacedDigit())
            .fontWeight(isMain ? .bold : nil)
            .foregroundStyle(Color.primary)
        // „Kohlenhydrate“ ist in größter Schrift breiter als das kleine iPhone: Es wird etwas kleiner, statt mitten im Wort umzubrechen.
        let name = Text(label)
            .font(GPText.caption.font)
            .foregroundStyle(Color.surfaceSecondary)
            .lineLimit(1)
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                name
                Spacer(minLength: 0)
                number.lineLimit(1)
            }
            VStack(alignment: .leading, spacing: 0) {
                name.minimumScaleFactor(0.5)
                number.fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Kleine Auswahl-Kapsel für Filter und Tage.
struct PlanChip: View {
    @Environment(\.theme) private var theme
    let title: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(selected ? .semibold : .regular))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .gpChoice(selected)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
