import SwiftUI
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (Startargumente, z. B. `-seedDemo YES -startTab shop`).
/// Im normalen Betrieb ohne Wirkung.
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func seedIfRequested(context: ModelContext, targetsStore: TargetsStore, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        let existing = (try? context.fetchCount(FetchDescriptor<Plate>())) ?? 0
        guard existing == 0 else { return }
        let year = Calendar.current.component(.year, from: .now) - 29
        let targets = NutrientTargets.make(from: OnboardingAnswers(values: [
            "since": "years", "sex": "female", "birthYear": String(year), "weight": "62",
            "activity": "medium", "pregnant": "no", "supplements": "b12", "b12Rhythm": "daily", "habits": "iodsalt", "shopDay": "7"
        ]))
        targetsStore.targets = targets
        let calendar = Calendar.current
        let de = Locale.current.language.languageCode?.identifier != "en"
        typealias Sample = (hour: Int, name: String, en: String, amounts: NutrientAmounts, plants: [String])
        let samples: [Sample] = [
            (8, "Haferbrei mit Sojadrink und Walnüssen", "Oat porridge with soy drink and walnuts",
             NutrientAmounts(kcal: 470, protein: 17, iron: 3.6, calcium: 330, iodine: 4, b12: 0.4, omega3: 1.4),
             ["oats", "soydrink", "walnuts", "banana"]),
            (13, "Linsen-Curry mit Reis", "Lentil curry with rice",
             NutrientAmounts(kcal: 610, protein: 28, iron: 7.5, calcium: 150, iodine: 6, b12: 0, omega3: 0.2),
             ["lentils", "rice", "spinach", "tomato", "carrot"]),
            (19, "Tofu-Bowl mit Brokkoli und Sesam", "Tofu bowl with broccoli and sesame",
             NutrientAmounts(kcal: 540, protein: 27, iron: 4.1, calcium: 380, iodine: 8, b12: 0, omega3: 0.4),
             ["tofu", "broccoli", "tahini", "quinoa", "avocado"])
        ]
        let todayIndex = (calendar.component(.weekday, from: .now) + 5) % 7
        for dayOffset in 0...max(todayIndex, 3) {
            let day = calendar.date(byAdding: .day, value: -dayOffset, to: .now) ?? .now
            for (index, sample) in samples.enumerated() {
                guard dayOffset > 0 || index < 2 else { continue }
                let date = calendar.date(bySettingHour: sample.hour, minute: 10, second: 0, of: day) ?? day
                context.insert(Plate(date: date, name: de ? sample.name : sample.en, amounts: sample.amounts, confidence: "high",
                                     plantNames: sample.plants.map { T("quick.\($0)") }))
            }
            context.insert(SupplementLog(date: calendar.date(bySettingHour: 8, minute: 0, second: 0, of: day) ?? day, supplement: .b12))
        }
        for (food, nutrient, done) in [("iodsalt", Nutrient.iodine, false), ("linseedoil", .omega3, false), ("pumpkinseeds", .iron, true)] {
            let item = ShoppingItem(title: T("food.\(food)"), detail: T("food.\(food).d"), nutrient: nutrient, source: "gap", foodID: food)
            item.done = done
            context.insert(item)
        }
        context.insert(ShoppingItem(
            title: de ? "Calcium-Sojadrink statt Haferdrink" : "Calcium soy drink instead of oat drink",
            detail: de ? "+300 mg Calcium" : "+300 mg calcium", nutrient: .calcium, source: "swap"
        ))
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, targets: targets)
        badges.justUnlocked = nil
    }
}
