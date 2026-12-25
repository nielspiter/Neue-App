import SwiftUI
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der Testfassung (Startargumente, z. B. `-seedDemo YES -startTab shop`).
/// In der App aus dem App Store ohne Wirkung.
///
/// `-seedStand` wählt den Stand derselben Beispielperson:
/// ohne Angabe = Donnerstag vor dem Abendessen, `nachher` = mit der Falafel-Bowl, `frei` = Dienstag mit drei Gratis-Fotos,
/// `leer` = noch nichts eingetragen, `morgen` = heute erst eine Mahlzeit.
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    private struct Dish {
        var name: String
        var amounts: NutrientAmounts
        var plants: [String]
        var photo: String?
        var swaps: [Swap] = []
    }

    nonisolated private static var demoAnswers: OnboardingAnswers {
        OnboardingAnswers(values: [
            "since": "years", "sex": "female", "birthYear": "1997", "weight": "62",
            "activity": "medium", "pregnant": "no", "supplements": "b12", "b12Rhythm": "daily", "habits": "none", "shopDay": "7"
        ])
    }

    /// Eine Frage mitten im Fragebogen (`-shotQuestion 5 -seedDemo YES`) zeigt die Antworten der Beispielperson.
    nonisolated static func seedAnswersIfRequested() {
        #if DEBUG
        let defaults = UserDefaults.standard
        guard defaults.bool(forKey: "seedDemo"), defaults.object(forKey: "shotQuestion") != nil else { return }
        OnboardingStore.save(demoAnswers)
        #endif
    }

    /// Einmal je Start: Beispieldaten ersetzen, was da war.
    private static var didSeed = false

    static func seedIfRequested(context: ModelContext, targetsStore: TargetsStore, badges: BadgeStore) {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "seedDemo"), !didSeed else { return }
        didSeed = true
        let stand = UserDefaults.standard.string(forKey: "seedStand") ?? ""
        try? context.delete(model: Plate.self)
        try? context.delete(model: SupplementLog.self)
        try? context.delete(model: ShoppingItem.self)
        try? context.save()
        PlatePhotos.clear()
        badges.reset()

        let answers = demoAnswers
        OnboardingStore.save(answers)
        targetsStore.targets = NutrientTargets.make(from: answers, now: AppClock.now)
        UserDefaults.standard.set(7, forKey: "gruen.shopDay")
        UserDefaults.standard.set(stand != "leer", forKey: "gruen.rem.supplement")
        guard stand != "leer" else { return }

        if stand == "frei" {
            seedWeek([["curry", "tofu"], ["curry"]], back: 0, context: context)
        } else {
            let evening = stand == "nachher" ? ["brei", "tofu", "bowl"] : stand == "morgen" ? ["brei"] : ["brei", "tofu"]
            seedWeek([["brei", "curry", "tofu"], ["brei", "curry", "tofu"], ["brei", "tofu", "curry"], evening], back: 0, context: context)
            // Frühere Wochen: Jod bleibt jedes Mal leer, das Übrige wird besser.
            seedWeek([["tofu", "curry", "nuss"], ["tofu", "tofu"], ["curry", "tofu"]], back: 3, context: context)
            seedWeek([["curry", "curry", "nuss"], ["bowl", "curry"], ["curry", "bowl", "nuss"]], back: 2, context: context)
            seedWeek([["brei", "tofu", "curry"], ["brei", "curry", "tofu"], ["brei", "bowl", "curry"], ["brei", "tofu"]], back: 1, context: context)
            for (food, nutrient, done) in [("iodsalt", Nutrient.iodine, false), ("calciumdrink", Nutrient.calcium, false), ("pumpkinseeds", Nutrient.iron, true)] {
                let item = ShoppingItem(title: T("food.\(food)"), detail: T("food.\(food).d"), nutrient: nutrient, source: "gap", foodID: food)
                item.done = done
                if stand == "nachher" || UserDefaults.standard.string(forKey: "startTab") == "shop" { context.insert(item) }
            }
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, targets: targetsStore.current)
        badges.justUnlocked = nil
        #endif
    }

    #if DEBUG
    /// Tage ab Montag, je Tag die Gerichte in Reihenfolge; dazu jeden Tag B12.
    private static func seedWeek(_ days: [[String]], back: Int, context: ModelContext) {
        let calendar = Calendar.current
        guard let anchor = calendar.date(byAdding: .weekOfYear, value: -back, to: AppClock.now),
              let monday = calendar.dateInterval(of: .weekOfYear, for: anchor)?.start else { return }
        for (offset, menu) in days.enumerated() {
            guard let day = calendar.date(byAdding: .day, value: offset, to: monday) else { continue }
            for (index, key) in menu.enumerated() {
                guard let dish = Self.dish(for: key) else { continue }
                let time = dish.photo == nil ? (8, 10) : index == 2 ? (19, 7) : (12, 40)
                let date = calendar.date(bySettingHour: time.0, minute: time.1, second: index, of: day) ?? day
                context.insert(Plate(date: date, name: dish.name, amounts: dish.amounts, confidence: "high", photo: photo(dish.photo),
                                     swaps: dish.swaps, plantNames: dish.plants.map { T("quick.\($0)") },
                                     source: dish.photo == nil ? "table" : "photo"))
            }
            context.insert(SupplementLog(date: calendar.date(bySettingHour: 8, minute: 0, second: 0, of: day) ?? day, supplement: .b12))
        }
    }

    private static func dish(for key: String) -> Dish? {
        let de = Bundle.main.preferredLocalizations.first != "en"
        switch key {
        case "brei":
            return Dish(name: de ? "Haferbrei mit Walnüssen und Chia" : "Porridge with walnuts and chia",
                        amounts: NutrientAmounts(kcal: 521, protein: 20.3, iron: 5.8, calcium: 178, iodine: 3.4, b12: 0, omega3: 5.55),
                        plants: ["oats", "soydrink", "walnuts", "chia"])
        case "nuss":
            return Dish(name: de ? "Apfel mit Walnüssen" : "Apple with walnuts",
                        amounts: NutrientAmounts(kcal: 180, protein: 3, iron: 0.6, calcium: 24, iodine: 1, b12: 0, omega3: 2.1),
                        plants: ["apple", "walnuts"])
        case "curry":
            // Werte nach QuickFoods: rund 165 g Kichererbsen, eine Portion Reis, 25 g Spinat, dazu Kürbis und Soße.
            return Dish(name: de ? "Kichererbsen-Curry mit Kürbis und Reis" : "Chickpea curry with pumpkin and rice",
                        amounts: NutrientAmounts(kcal: 720, protein: 24, iron: 6.5, calcium: 160, iodine: 5, b12: 0, omega3: 0.2),
                        plants: ["chickpeas", "rice", "spinach"], photo: "demo-curry",
                        swaps: [Swap(from: "", to: T("paywall.idea"), nutrient: "calcium", gain: T("paywall.idea.gain"))])
        case "bowl":
            return Dish(name: de ? "Bowl mit Falafel" : "Falafel bowl",
                        amounts: NutrientAmounts(kcal: 650, protein: 22, iron: 5.8, calcium: 190, iodine: 4, b12: 0, omega3: 0.3),
                        plants: ["chickpeas", "avocado", "carrot", "tomato", "pumpkinseeds"], photo: "demo-bowl")
        case "tofu":
            return Dish(name: de ? "Tofu-Pfanne" : "Tofu stir-fry",
                        amounts: NutrientAmounts(kcal: 480, protein: 26, iron: 4.5, calcium: 400, iodine: 6, b12: 0, omega3: 0.5),
                        plants: ["tofu", "broccoli", "carrot"], photo: "demo-tofu")
        default:
            return nil
        }
    }

    private static func photo(_ name: String?) -> Data? {
        name.flatMap(PlatePhotos.sample).flatMap(ImagePrep.thumbnailJPEG)
    }
    #endif
}
