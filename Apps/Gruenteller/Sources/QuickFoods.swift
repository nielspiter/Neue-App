import Foundation
import PhotoCore

/// Geprüfte Lebensmittel-Tabelle für das Eintragen ohne Foto: typische Portion mit Durchschnittswerten.
/// Rechnet nur auf dem Gerät, ohne KI. Quelle: USDA FoodData Central (gemeinfrei, Durchschnittswerte), angereicherte
/// Produkte nach typischen Packungsangaben. Stand Nov 2026, neu prüfen bis 30.11.2027 (siehe SOLL.md).
struct QuickFood: Identifiable, Equatable, Sendable {
    var id: String
    /// Wörter, an denen ein beschreibender Satz das Lebensmittel erkennt (klein geschrieben, Deutsch und Englisch).
    var keywords: [String]
    /// Werte für eine Portion (siehe `portion`).
    var amounts: NutrientAmounts
    /// Zählt für die Pflanzen-Vielfalt der Woche (Wasser und Salz nicht).
    var isPlant: Bool = true

    var title: String { T("quick.\(id)") }
    var portion: String { T("quick.\(id).p") }
}

enum QuickFoods {
    private static func a(_ kcal: Double, _ protein: Double, _ iron: Double, _ calcium: Double,
                          _ iodine: Double, _ b12: Double, _ omega3: Double) -> NutrientAmounts {
        NutrientAmounts(kcal: kcal, protein: protein, iron: iron, calcium: calcium, iodine: iodine, b12: b12, omega3: omega3)
    }

    /// Reihenfolge = Reihenfolge in der Suche ohne Suchwort.
    static let all: [QuickFood] = [
        QuickFood(id: "oats", keywords: ["hafer", "porridge", "müsli", "muesli", "oat"], amounts: a(186, 6.7, 2.9, 27, 0.4, 0, 0.05)),
        QuickFood(id: "calciumdrink", keywords: ["calcium-drink", "angereichert", "fortified", "calciumdrink"], amounts: a(78, 6.6, 0.8, 240, 2, 0.76, 0.2)),
        QuickFood(id: "soydrink", keywords: ["sojadrink", "sojamilch", "hafermilch", "haferdrink", "pflanzendrink", "soy milk", "soy drink", "oat milk", "plant milk"], amounts: a(66, 6.6, 0.8, 26, 2, 0, 0.2)),
        QuickFood(id: "soyyogurt", keywords: ["sojajoghurt", "joghurt", "soy yogurt", "yoghurt", "yogurt"], amounts: a(75, 6, 0.6, 180, 2, 0.6, 0.2)),
        QuickFood(id: "tofu", keywords: ["tofu"], amounts: a(180, 18, 3.5, 160, 2, 0, 0.5)),
        QuickFood(id: "tempeh", keywords: ["tempeh"], amounts: a(190, 19, 2.7, 110, 1, 0, 0.1)),
        QuickFood(id: "seitan", keywords: ["seitan"], amounts: a(130, 25, 2.2, 30, 1, 0, 0)),
        QuickFood(id: "lentils", keywords: ["linsen", "dal", "dhal", "lentil"], amounts: a(232, 18, 6.6, 38, 2, 0, 0.1)),
        QuickFood(id: "chickpeas", keywords: ["kichererbse", "chickpea", "falafel"], amounts: a(328, 17.8, 5.8, 98, 2, 0, 0.08)),
        QuickFood(id: "hummus", keywords: ["hummus", "humus"], amounts: a(90, 4, 1.2, 20, 1, 0, 0.05)),
        QuickFood(id: "beans", keywords: ["bohnen", "kidney", "beans", "chili"], amounts: a(254, 17.4, 4.4, 70, 2, 0, 0.3)),
        QuickFood(id: "rice", keywords: ["reis", "rice"], amounts: a(260, 5.4, 0.4, 20, 1, 0, 0)),
        QuickFood(id: "pasta", keywords: ["nudeln", "pasta", "spaghetti", "penne", "noodles"], amounts: a(300, 12, 2.6, 30, 2, 0, 0.05)),
        QuickFood(id: "bread", keywords: ["brot", "brötchen", "toast", "bread"], amounts: a(220, 8, 2.2, 30, 3, 0, 0.05)),
        QuickFood(id: "quinoa", keywords: ["quinoa"], amounts: a(180, 6.6, 2.2, 25, 1, 0, 0.1)),
        QuickFood(id: "millet", keywords: ["hirse", "millet"], amounts: a(215, 6.6, 4.1, 6, 1, 0, 0.07)),
        QuickFood(id: "potatoes", keywords: ["kartoffel", "potato"], amounts: a(140, 4, 0.8, 12, 2, 0, 0.02)),
        QuickFood(id: "sweetpotato", keywords: ["süßkartoffel", "suesskartoffel", "sweet potato"], amounts: a(170, 3, 1.2, 60, 2, 0, 0)),
        QuickFood(id: "spinach", keywords: ["spinat", "spinach"], amounts: a(23, 3, 3.6, 136, 2, 0, 0.1)),
        QuickFood(id: "kale", keywords: ["grünkohl", "gruenkohl", "kale"], amounts: a(45, 4, 1.9, 150, 2, 0, 0.1)),
        QuickFood(id: "broccoli", keywords: ["brokkoli", "broccoli"], amounts: a(51, 4.2, 1.1, 70, 2, 0, 0.03)),
        QuickFood(id: "carrot", keywords: ["karotte", "möhre", "moehre", "carrot"], amounts: a(36, 0.9, 0.3, 33, 1, 0, 0)),
        QuickFood(id: "tomato", keywords: ["tomate", "tomato"], amounts: a(18, 0.9, 0.3, 10, 1, 0, 0)),
        QuickFood(id: "avocado", keywords: ["avocado"], amounts: a(110, 1.4, 0.4, 9, 1, 0, 0.08)),
        QuickFood(id: "banana", keywords: ["banane", "banana"], amounts: a(105, 1.3, 0.3, 6, 3, 0, 0.03)),
        QuickFood(id: "apple", keywords: ["apfel", "apple"], amounts: a(80, 0.4, 0.2, 8, 1, 0, 0.01)),
        QuickFood(id: "orange", keywords: ["orange"], amounts: a(60, 1.2, 0.2, 52, 1, 0, 0.01)),
        QuickFood(id: "walnuts", keywords: ["walnuss", "walnüsse", "walnut"], amounts: a(196, 4.5, 0.9, 30, 1, 0, 2.7)),
        QuickFood(id: "almonds", keywords: ["mandel", "almond"], amounts: a(175, 6, 1.1, 75, 0.6, 0, 0)),
        QuickFood(id: "peanuts", keywords: ["erdnuss", "peanut"], amounts: a(170, 7.5, 0.6, 18, 0.4, 0, 0)),
        QuickFood(id: "pumpkinseeds", keywords: ["kürbiskern", "kuerbiskern", "pumpkin seed"], amounts: a(170, 9, 2.5, 13, 0, 0, 0.04)),
        QuickFood(id: "linseeds", keywords: ["leinsamen", "linseed", "flax"], amounts: a(80, 3, 0.9, 38, 0, 0, 2.5)),
        QuickFood(id: "chia", keywords: ["chia"], amounts: a(73, 2.5, 1.2, 95, 0, 0, 2.6)),
        QuickFood(id: "tahini", keywords: ["sesam", "tahin", "sesame"], amounts: a(90, 2.6, 1.3, 63, 0, 0, 0.05)),
        QuickFood(id: "linseedoil", keywords: ["leinöl", "leinoel", "linseed oil", "flaxseed oil"], amounts: a(90, 0, 0, 0, 0, 0, 5.3)),
        QuickFood(id: "yeastflakes", keywords: ["hefeflocken", "yeast flakes", "nutritional yeast"], amounts: a(35, 5, 0.5, 5, 0, 1.5, 0)),
        QuickFood(id: "mineralwater", keywords: ["mineralwasser", "mineral water"], amounts: a(0, 0, 0, 250, 0, 0, 0), isPlant: false),
        QuickFood(id: "iodsalt", keywords: ["jodsalz", "iodised salt", "iodized salt"], amounts: a(0, 0, 0, 0, 30, 0, 0), isPlant: false)
    ]

    static func food(_ id: String) -> QuickFood? { all.first { $0.id == id } }

    /// Lebensmittel, die ein Satz wie „Haferbrei mit Sojadrink und Walnüssen“ nennt. Längere Treffer zuerst, damit
    /// „Leinöl“ nicht zusätzlich als „Leinsamen“ zählt und „Süßkartoffel“ nicht als „Kartoffel“.
    static func match(_ sentence: String) -> [QuickFood] {
        var text = " " + sentence.lowercased() + " "
        var found: [(food: QuickFood, position: Int)] = []
        let pairs = all.flatMap { food in food.keywords.map { (food, $0) } }.sorted { $0.1.count > $1.1.count }
        for (food, keyword) in pairs where !found.contains(where: { $0.food.id == food.id }) {
            guard let range = text.range(of: keyword) else { continue }
            found.append((food, text.distance(from: text.startIndex, to: range.lowerBound)))
            // Treffer ausblenden, damit kürzere Wörter darin nicht noch einmal zählen (gleiche Zeichenzahl, Positionen bleiben).
            text.replaceSubrange(range, with: String(repeating: "#", count: keyword.count))
        }
        return found.sorted { $0.position < $1.position }.map(\.food)
    }

    static func search(_ query: String) -> [QuickFood] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return all }
        return all.filter { $0.title.lowercased().contains(q) || $0.keywords.contains { $0.contains(q) } }
    }

    static func total(_ picks: [(QuickFood, Double)]) -> NutrientAmounts {
        picks.reduce(NutrientAmounts.zero) { $0 + $1.0.amounts.scaled($1.1) }
    }
}

/// Tageszeit einer Mahlzeit, für die Erinnerung „heute fehlt noch …“.
enum Meal: String, CaseIterable, Sendable {
    case breakfast, lunch, dinner

    static func of(_ date: Date, calendar: Calendar = .current) -> Meal {
        let hour = calendar.component(.hour, from: date)
        return hour < 11 ? .breakfast : hour < 16 ? .lunch : .dinner
    }

    var title: String { T("meal.\(rawValue)") }

    /// Erste Mahlzeit des Tages, zu der noch nichts eingetragen ist.
    static func firstMissing(in dates: [Date], calendar: Calendar = .current) -> Meal? {
        let logged = Set(dates.map { of($0, calendar: calendar) })
        return allCases.first { !logged.contains($0) }
    }
}

/// Pflanzen-Vielfalt: wie viele verschiedene Pflanzen in einer Woche auf den Tellern lagen.
enum PlantVariety {
    /// Vorbild: „30 Pflanzen pro Woche“ (American Gut Project); eine Zahl, die nur steigt, kein Druck.
    static let weeklyGoal = 30

    static func count(names: [[String]]) -> Int {
        Set(names.joined().map { $0.trimmingCharacters(in: .whitespaces).lowercased() }.filter { !$0.isEmpty }).count
    }
}

/// Abend-Erinnerung, die die fehlende Mahlzeit beim Namen nennt („Heute fehlt noch dein Mittagessen“).
/// Wird bei jedem Öffnen und nach jedem neuen Teller neu geplant; nur wenn im Profil eingeschaltet.
@MainActor
enum MealReminder {
    static let id = "gruen.meal"
    static let settingKey = "gruen.rem.meal"
    static let hour = 20
    static let minute = 30

    static func refresh(todayDates: [Date], now: Date = AppClock.now, calendar: Calendar = .current) async {
        Reminders.cancel([id])
        guard UserDefaults.standard.bool(forKey: settingKey),
              let today = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: now) else { return }
        if today > now, let missing = Meal.firstMissing(in: todayDates, calendar: calendar) {
            await Reminders.scheduleOnce(id: id, at: today, title: "Grünteller", body: T("rem.meal", missing.title))
        } else if let tomorrow = calendar.date(byAdding: .day, value: 1, to: today) {
            await Reminders.scheduleOnce(id: id, at: tomorrow, title: "Grünteller", body: T("rem.meal.any"))
        }
    }
}
