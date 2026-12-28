import SwiftUI
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der Testfassung (Startargumente, z. B. `-seedDemo YES -startTab shop`).
/// In der App aus dem App Store ohne Wirkung.
///
/// `-seedStand` wählt den Stand derselben Beispielperson:
/// ohne Angabe = Donnerstag vor dem Abendessen, `nachher` = mit der Falafel-Bowl, `frei` = Dienstag mit drei Gratis-Fotos,
/// `leer` = noch nichts eingetragen, `morgen` = die erste Mahlzeit dieser Woche, `wochendosis` = B12 einmal am Sonntag der Vorwoche,
/// `schwanger` = Ziele und Hinweise in der Schwangerschaft, `algen` = Sushi am Mittag,
/// `algenjod` = dazu die Jod-Tablette vom Morgen.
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
        let stand = UserDefaults.standard.string(forKey: "seedStand")
        return OnboardingAnswers(values: [
            "since": "years", "sex": "female", "birthYear": "1997", "weight": "62",
            "activity": "medium", "pregnant": stand == "schwanger" ? "pregnant" : "no", "supplements": stand == "algenjod" ? "b12,iodine" : "b12",
            "b12Rhythm": stand == "wochendosis" ? "weekly" : "daily",
            "habits": "none", "shopDay": "7"
        ])
    }

    /// Eine Frage mitten im Fragebogen (`-shotQuestion 5 -seedDemo YES`) zeigt die Antworten der Beispielperson,
    /// ohne `-seedDemo` beginnt er leer, auch wenn ein früherer Start Antworten gespeichert hat.
    nonisolated static func seedAnswersIfRequested() {
        #if DEBUG
        let defaults = UserDefaults.standard
        guard defaults.object(forKey: "shotQuestion") != nil else { return }
        OnboardingStore.save(defaults.bool(forKey: "seedDemo") ? demoAnswers : OnboardingAnswers())
        #endif
    }

    /// Einmal je Start: Beispieldaten ersetzen, was da war.
    private static var didSeed = false

    static func seedIfRequested(context: ModelContext, targetsStore: TargetsStore, badges: BadgeStore) {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "seedDemo"), !didSeed else { return }
        didSeed = true
        let stand = UserDefaults.standard.string(forKey: "seedStand") ?? ""
        try? context.deleteEach(Plate.self)
        try? context.deleteEach(SupplementLog.self)
        try? context.deleteEach(ShoppingItem.self)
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
            let today = stand == "nachher" ? ["brei", "tofu", "bowl"] : ["brei", "tofu"]
            let full = [["brei", "linsen", "tofu"], ["brei", "nudeln", "gruenkohl"], ["brei", "tempeh", "curry"], today]
            // Tage ohne Mahlzeit bleiben ganz leer, auch ohne B12.
            seedWeek(stand == "morgen" ? [[], [], [], ["brei"]] : full, back: 0, context: context)
            // Frühere Wochen: Jod bleibt jedes Mal leer, das Übrige wird besser.
            seedWeek([["klein", "tofu", "nudeln"], ["tofu", "brot"], ["curry", "tofu"]], back: 3, context: context)
            seedWeek([["klein", "curry", "brot"], ["bowl", "nudeln"], ["klein", "tempeh", "bowl"]], back: 2, context: context)
            seedWeek([["brei", "gruenkohl", "curry"], ["brei", "nudeln", "tofu"], ["brei", "bowl", "gruenkohl"], ["brei", "tempeh"]], back: 1, context: context)
            for (food, nutrient, done) in [("iodsalt", Nutrient.iodine, false), ("calciumdrink", Nutrient.calcium, false), ("pumpkinseeds", Nutrient.iron, true)] {
                let item = ShoppingItem(title: T("food.\(food)"), detail: T("food.\(food).d"), nutrient: nutrient, source: "gap", foodID: food)
                item.done = done
                if stand == "nachher" || UserDefaults.standard.string(forKey: "startTab") == "shop" { context.insert(item) }
            }
        }
        if stand == "wochendosis" {
            // Nur eine Einnahme, am Sonntag vor dieser Woche: Sie gilt bis Samstag.
            try? context.deleteEach(SupplementLog.self)
            let sunday = Calendar.current.date(byAdding: .day, value: -4, to: AppClock.now) ?? AppClock.now
            context.insert(SupplementLog(date: sunday, supplement: .b12, targets: targetsStore.current))
        }
        if stand == "algenjod" {
            let morning = Calendar.current.date(bySettingHour: 8, minute: 0, second: 0, of: AppClock.now) ?? AppClock.now
            context.insert(SupplementLog(date: morning, supplement: .iodine, targets: targetsStore.current))
        }
        if stand == "algen" || stand == "algenjod" {
            let noon = Calendar.current.date(bySettingHour: 13, minute: 15, second: 0, of: AppClock.now) ?? AppClock.now
            context.insert(Plate(date: noon, name: T("quick.seaweed"), amounts: NutrientAmounts(kcal: 260, protein: 5.4, iron: 0.4, calcium: 20),
                                 plantNames: [T("quick.rice")], source: "table", seaweed: true))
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
        for (offset, menu) in days.enumerated() where !menu.isEmpty {
            guard let day = calendar.date(byAdding: .day, value: offset, to: monday) else { continue }
            for (index, key) in menu.enumerated() {
                guard let dish = Self.dish(for: key) else { continue }
                let time = key == "brei" || key == "klein" ? (8, 10) : index == 2 ? (19, 7) : (12, 40)
                let date = calendar.date(bySettingHour: time.0, minute: time.1, second: index, of: day) ?? day
                context.insert(Plate(date: date, name: dish.name, amounts: dish.amounts, confidence: "high", photo: photo(dish.photo),
                                     swaps: dish.swaps, plantNames: dish.plants.map { T("quick.\($0)") },
                                     source: dish.photo == nil ? "table" : "photo"))
            }
            context.insert(SupplementLog(date: calendar.date(bySettingHour: 8, minute: 0, second: 0, of: day) ?? day, supplement: .b12,
                                         targets: .fallback))
        }
    }

    /// Beispiel mit Algen und einem Drink, bei dem die Auswertung B12 vermutet.
    nonisolated static func withSeaweed(_ data: Data?) -> Data? {
        guard let data, var plate = try? JSONDecoder().decode(PlateAnalysis.self, from: data), var last = plate.items.popLast() else { return data }
        last.name = T("quick.seaweed")
        last.seaweed = true
        last.amounts.b12 = 0.8
        plate.items.append(last)
        plate.total.b12 = 0.8
        return try? JSONEncoder().encode(plate)
    }

    /// Außer Deutsch und Englisch heißen die Beispielteller nach ihren Zutaten.
    private static func dish(for key: String) -> Dish? {
        guard var dish = germanOrEnglishDish(for: key) else { return nil }
        if !["de", "en"].contains(FoodWords.appLanguage) {
            dish.name = dish.plants.prefix(3).map { T("quick.\($0)") }.joined(separator: ", ")
        }
        return dish
    }

    private static func germanOrEnglishDish(for key: String) -> Dish? {
        let de = Bundle.main.preferredLocalizations.first != "en"
        switch key {
        case "brei":
            return Dish(name: de ? "Haferbrei mit Walnüssen und Chia" : "Porridge with walnuts and chia",
                        amounts: NutrientAmounts(kcal: 521, protein: 20.3, iron: 5.8, calcium: 178, iodine: 3.4, b12: 0, omega3: 5.55),
                        plants: ["oats", "soydrink", "walnuts", "chia"], photo: "demo-brei")
        case "klein":
            // Halbe Portion von „brei“.
            return Dish(name: de ? "Kleiner Haferbrei mit Walnüssen und Chia" : "Small porridge with walnuts and chia",
                        amounts: NutrientAmounts(kcal: 260, protein: 10.2, iron: 2.9, calcium: 89, iodine: 1.7, b12: 0, omega3: 2.8),
                        plants: ["oats", "soydrink", "walnuts", "chia"], photo: "demo-brei")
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
            // Tofu, Brokkoli und Karotte liefern Protein, Eisen und Calcium, kaum Omega-3.
            return Dish(name: de ? "Tofu-Pfanne" : "Tofu stir-fry",
                        amounts: NutrientAmounts(kcal: 480, protein: 26, iron: 4.5, calcium: 400, iodine: 6, b12: 0, omega3: 0.1),
                        plants: ["tofu", "broccoli", "carrot"], photo: "demo-tofu")
        // Werte der folgenden Gerichte aus den Portionen in QuickFoods zusammengezählt.
        case "linsen":
            return Dish(name: de ? "Linsen-Dal mit Spinat und Reis" : "Lentil dal with spinach and rice",
                        amounts: NutrientAmounts(kcal: 500, protein: 20.7, iron: 6.8, calcium: 91, iodine: 4, b12: 0, omega3: 0.1),
                        plants: ["lentils", "spinach", "rice"], photo: "demo-linsen")
        case "nudeln":
            return Dish(name: de ? "Vollkorn-Nudeln mit weißen Bohnen" : "Wholegrain pasta with white beans",
                        amounts: NutrientAmounts(kcal: 452, protein: 22.5, iron: 6.2, calcium: 116, iodine: 5, b12: 0, omega3: 0.25),
                        plants: ["pasta", "beans", "tomato", "spinach"], photo: "demo-nudeln")
        case "gruenkohl":
            return Dish(name: de ? "Grünkohl mit Kartoffeln und Räuchertofu" : "Kale with potatoes and smoked tofu",
                        amounts: NutrientAmounts(kcal: 334, protein: 22.6, iron: 6.2, calcium: 349, iodine: 6, b12: 0, omega3: 0.5),
                        plants: ["kale", "potatoes", "tofu"], photo: "demo-gruenkohl")
        case "tempeh":
            return Dish(name: de ? "Quinoa mit Tempeh und Brokkoli" : "Quinoa with tempeh and broccoli",
                        amounts: NutrientAmounts(kcal: 516, protein: 29.9, iron: 6.1, calcium: 193, iodine: 4, b12: 0, omega3: 0.3),
                        plants: ["quinoa", "tempeh", "broccoli", "avocado"], photo: "demo-tempeh")
        case "brot":
            return Dish(name: de ? "Vollkornbrot mit Hummus und Tomate" : "Wholegrain bread with hummus and tomato",
                        amounts: NutrientAmounts(kcal: 348, protein: 13.2, iron: 3.8, calcium: 80, iodine: 5, b12: 0, omega3: 0.1),
                        plants: ["bread", "hummus", "tomato", "carrot"], photo: "demo-brot")
        default:
            return nil
        }
    }

    private static func photo(_ name: String?) -> Data? {
        name.flatMap(PlatePhotos.sample).flatMap(ImagePrep.thumbnailJPEG)
    }
    #endif
}

extension View {
    /// Nur für Bildschirmfotos: `-shotBreite 320` zeichnet die App so schmal wie das kleinste iPhone, das es als Simulator nicht mehr gibt.
    @ViewBuilder
    func shotWidth() -> some View {
        #if DEBUG
        let width = UserDefaults.standard.double(forKey: "shotBreite")
        if width > 0 {
            frame(width: width).frame(maxWidth: .infinity).background(Gruen.mute.ignoresSafeArea())
        } else {
            self
        }
        #else
        self
        #endif
    }
}
