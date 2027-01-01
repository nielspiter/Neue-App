import Foundation
import UserNotifications
import PhotoCore

/// Geprüfte Lebensmittel-Tabelle für das Eintragen ohne Foto: typische Portion mit Durchschnittswerten.
/// Rechnet nur auf dem Gerät, ohne KI. Quelle: USDA FoodData Central (gemeinfrei, Durchschnittswerte), angereicherte
/// Produkte nach typischen Packungsangaben. Stand Dez 2026, neu prüfen bis 30.11.2027 (siehe SOLL.md).
struct QuickFood: Identifiable, Equatable, Sendable {
    var id: String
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
        QuickFood(id: "oats", amounts: a(190, 6.6, 2.1, 26, 0.4, 0, 0.05)),
        QuickFood(id: "calciumdrink", amounts: a(78, 6.6, 0.8, 240, 2, 0.76, 0.2)),
        QuickFood(id: "calciumplain", amounts: a(78, 6.6, 0.8, 240, 2, 0, 0.2)),
        QuickFood(id: "soydrink", amounts: a(66, 6.6, 0.8, 26, 2, 0, 0.2)),
        QuickFood(id: "oatdrink", amounts: a(90, 2, 0.2, 10, 0, 0, 0)),
        QuickFood(id: "almonddrink", amounts: a(26, 1, 0.1, 10, 0, 0, 0)),
        QuickFood(id: "b12plain", amounts: a(66, 6.6, 0.8, 26, 2, 0.76, 0.2)),
        QuickFood(id: "oatb12", amounts: a(90, 2, 0.2, 10, 0, 0.76, 0)),
        QuickFood(id: "almondb12", amounts: a(26, 1, 0.1, 10, 0, 0.76, 0)),
        QuickFood(id: "oatcalcium", amounts: a(90, 2, 0.2, 240, 0, 0, 0)),
        QuickFood(id: "oatfortified", amounts: a(90, 2, 0.2, 240, 0, 0.76, 0)),
        QuickFood(id: "almondcalcium", amounts: a(26, 1, 0.1, 240, 0, 0, 0)),
        QuickFood(id: "almondfortified", amounts: a(26, 1, 0.1, 240, 0, 0.76, 0)),
        QuickFood(id: "soyyogurt", amounts: a(75, 6, 0.6, 180, 2, 0, 0.2)),
        QuickFood(id: "tofu", amounts: a(180, 18, 3.5, 160, 2, 0, 0.5)),
        QuickFood(id: "tempeh", amounts: a(190, 19, 2.7, 110, 1, 0, 0.1)),
        QuickFood(id: "seitan", amounts: a(130, 25, 2.2, 30, 1, 0, 0)),
        QuickFood(id: "lentils", amounts: a(232, 18, 6.6, 38, 2, 0, 0.1)),
        QuickFood(id: "chickpeas", amounts: a(328, 17.8, 5.8, 98, 2, 0, 0.08)),
        QuickFood(id: "hummus", amounts: a(90, 4, 1.2, 20, 1, 0, 0.05)),
        QuickFood(id: "beans", amounts: a(254, 17.4, 4.4, 70, 2, 0, 0.3)),
        QuickFood(id: "rice", amounts: a(260, 5.4, 0.4, 20, 1, 0, 0)),
        QuickFood(id: "pasta", amounts: a(300, 12, 2.6, 30, 2, 0, 0.05)),
        QuickFood(id: "bread", amounts: a(220, 8, 2.2, 30, 3, 0, 0.05)),
        QuickFood(id: "quinoa", amounts: a(180, 6.6, 2.2, 25, 1, 0, 0.1)),
        QuickFood(id: "millet", amounts: a(227, 6.6, 1.8, 5, 1, 0, 0.07)),
        QuickFood(id: "potatoes", amounts: a(140, 4, 0.8, 12, 2, 0, 0.02)),
        QuickFood(id: "sweetpotato", amounts: a(170, 3, 1.2, 60, 2, 0, 0)),
        QuickFood(id: "spinach", amounts: a(23, 3, 3.6, 136, 2, 0, 0.1)),
        QuickFood(id: "kale", amounts: a(45, 4, 1.9, 150, 2, 0, 0.1)),
        QuickFood(id: "broccoli", amounts: a(51, 4.2, 1.1, 70, 2, 0, 0.03)),
        QuickFood(id: "carrot", amounts: a(36, 0.9, 0.3, 33, 1, 0, 0)),
        QuickFood(id: "tomato", amounts: a(18, 0.9, 0.3, 10, 1, 0, 0)),
        QuickFood(id: "avocado", amounts: a(110, 1.4, 0.4, 9, 1, 0, 0.08)),
        QuickFood(id: "banana", amounts: a(105, 1.3, 0.3, 6, 3, 0, 0.03)),
        QuickFood(id: "apple", amounts: a(80, 0.4, 0.2, 8, 1, 0, 0.01)),
        QuickFood(id: "orange", amounts: a(60, 1.2, 0.2, 52, 1, 0, 0.01)),
        QuickFood(id: "walnuts", amounts: a(196, 4.5, 0.9, 30, 1, 0, 2.7)),
        QuickFood(id: "almonds", amounts: a(175, 6, 1.1, 75, 0.6, 0, 0)),
        QuickFood(id: "peanuts", amounts: a(170, 7.5, 0.6, 18, 0.4, 0, 0)),
        QuickFood(id: "pumpkinseeds", amounts: a(170, 9, 2.5, 13, 0, 0, 0.04)),
        QuickFood(id: "linseeds", amounts: a(80, 3, 0.9, 38, 0, 0, 2.5)),
        QuickFood(id: "chia", amounts: a(73, 2.5, 1.2, 95, 0, 0, 2.6)),
        QuickFood(id: "tahini", amounts: a(90, 2.6, 1.3, 63, 0, 0, 0.05)),
        QuickFood(id: "linseedoil", amounts: a(90, 0, 0, 0, 0, 0, 5.3)),
        QuickFood(id: "yeastplain", amounts: a(35, 5, 0.5, 5, 0, 0, 0)),
        QuickFood(id: "yeastflakes", amounts: a(35, 5, 0.5, 5, 0, 1.5, 0)),
        QuickFood(id: "mineralwater", amounts: a(0, 0, 0, 250, 0, 0, 0), isPlant: false),
        QuickFood(id: "iodsalt", amounts: a(0, 0, 0, 0, 30, 0, 0), isPlant: false),
        // Jod aus Algen schwankt um das Tausendfache: ohne Zahl, dafür mit Warnung.
        QuickFood(id: "seaweed", amounts: a(0, 0, 0, 0, 0, 0, 0), isPlant: false)
    ]

    static func food(_ id: String) -> QuickFood? { all.first { $0.id == id } }

    /// Lebensmittel, die ein Satz wie „Haferbrei mit Sojadrink und Walnüssen“ nennt (siehe `read`).
    static func match(_ sentence: String, language: String = FoodWords.appLanguage) -> [QuickFood] {
        read(sentence, language: language).foods
    }

    static func search(_ query: String, language: String = FoodWords.appLanguage) -> [QuickFood] {
        let q = FoodWords.fold(query.trimmingCharacters(in: .whitespaces))
        guard !q.isEmpty else { return all }
        return all.filter { food in
            FoodWords.fold(food.title).contains(q)
                || FoodWords.languages(language).contains { FoodWords.fold(FoodLexicon.foods[$0]?[food.id] ?? "").contains(q) }
        }
    }

    static func total(_ picks: [(QuickFood, Double)]) -> NutrientAmounts {
        picks.reduce(NutrientAmounts.zero) { $0 + $1.0.amounts.scaled($1.1) }
    }
}

/// Zutat, die der Nutzer am Foto-Ergebnis selbst ergänzt hat, mit der Zahl der Portionen aus der Tabelle.
struct AddedFood: Identifiable, Equatable, Sendable {
    var food: QuickFood
    var portions: Double = 1

    var id: String { food.id }
    var amounts: NutrientAmounts { food.amounts.scaled(portions) }

    static func total(_ added: [AddedFood]) -> NutrientAmounts { added.reduce(NutrientAmounts.zero) { $0 + $1.amounts } }

    /// Für die Pflanzen-Vielfalt der Woche (Wasser und Algen nicht).
    static func plants(_ added: [AddedFood]) -> [String] { added.filter { $0.food.isPlant }.map { $0.food.title } }

    /// Treffer der Tabelle, die noch nicht auf dem Teller sind, auch nicht als angetippte Ergänzung.
    static func offers(_ query: String, added: [AddedFood], extras: Set<PlateExtra>, language: String = FoodWords.appLanguage) -> [QuickFood] {
        QuickFoods.search(query, language: language).filter { food in
            if let extra = PlateExtra.same(as: food.id) { return !extras.contains(extra) }
            return !added.contains { $0.id == food.id }
        }
    }
}

extension PlateExtra {
    /// Dieselbe Zutat steht am Ergebnis schon als Haken bereit („Was das Foto nicht sieht“).
    static func same(as foodID: String) -> PlateExtra? {
        switch foodID {
        case "iodsalt": return .iodisedSalt
        case "calciumdrink": return .fortifiedDrink
        case "linseedoil": return .linseedOil
        default: return nil
        }
    }
}

/// Tageszeit einer Mahlzeit, für die Erinnerung „heute fehlt noch …“.
enum Meal: String, CaseIterable, Sendable {
    case breakfast, lunch, dinner

    static func of(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> Meal {
        let hour = calendar.component(.hour, from: date)
        return hour < 11 ? .breakfast : hour < 16 ? .lunch : .dinner
    }

    var title: String { T("meal.\(rawValue)") }

    /// Erste Mahlzeit des Tages, zu der noch nichts eingetragen ist.
    static func firstMissing(in dates: [Date], calendar: Calendar = TextLanguage.calendar) -> Meal? {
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
    nonisolated static let id = "gruen.meal"
    /// So viele Abende sind vorgemerkt: Wer die App ein paar Tage nicht öffnet, wird trotzdem erinnert.
    nonisolated static let evenings = 7
    nonisolated static var ids: [String] { (0..<evenings).map { $0 == 0 ? id : "\(id).\($0)" } }
    static let settingKey = "gruen.rem.meal"
    nonisolated static let hour = 20
    nonisolated static let minute = 30

    struct Plan: Equatable, Sendable {
        var date: Date
        /// Fehlende Mahlzeit; ohne Angabe die allgemeine Frage am nächsten Abend.
        var missing: Meal?
    }

    /// Nächste Erinnerung. Mahlzeiten von gestern zählen nicht für heute.
    nonisolated static func plan(dates: [Date], now: Date, calendar: Calendar = TextLanguage.calendar) -> Plan? {
        guard let today = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: now) else { return nil }
        let todayDates = dates.filter { calendar.isDate($0, inSameDayAs: now) }
        if today > now, let missing = Meal.firstMissing(in: todayDates, calendar: calendar) { return Plan(date: today, missing: missing) }
        return calendar.date(byAdding: .day, value: 1, to: today).map { Plan(date: $0, missing: nil) }
    }

    /// Die nächste Erinnerung und die Abende danach mit der allgemeinen Frage.
    nonisolated static func plans(dates: [Date], now: Date, calendar: Calendar = TextLanguage.calendar) -> [Plan] {
        guard let first = plan(dates: dates, now: now, calendar: calendar) else { return [] }
        let later = (1..<evenings).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: first.date).map { Plan(date: $0, missing: nil) }
        }
        return [first] + later
    }

    static func refresh(todayDates: [Date], now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) async {
        Reminders.cancel(ids)
        guard UserDefaults.standard.bool(forKey: settingKey) else { return }
        for (id, plan) in zip(ids, plans(dates: todayDates, now: now, calendar: calendar)) {
            // Inzwischen ausgeschaltet: nichts mehr vormerken.
            guard UserDefaults.standard.bool(forKey: settingKey) else { return }
            let body = plan.missing.map { T("rem.meal", $0.title) } ?? T("rem.meal.any")
            await Reminders.scheduleOnce(id: id, at: plan.date, title: "Grünteller", body: body)
        }
    }
}

/// Einmal je Woche, am Abend vor dem Einkaufstag: der leerste Platz und zwei Lebensmittel dafür. Nur wenn im Profil eingeschaltet.
@MainActor
enum ShoppingReminder {
    static let id = "gruen.shopping"
    static let settingKey = "gruen.rem.shopping"

    /// Einkaufstag (1 = Sonntag … 7 = Samstag, 0 = keiner).
    static var weekday: Int {
        let own = UserDefaults.standard.integer(forKey: "gruen.shopDay")
        return own > 0 ? own : (OnboardingStore.load().int("shopDay") ?? 0)
    }

    /// Größte Lücke der laufenden Woche; ist noch nichts eingetragen, die der Vorwoche.
    static func gap(entries: [WeekStatus.Entry], supplements: [WeekStatus.SupplementTaken], targets: NutrientTargets,
                    now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> Nutrient? {
        let current = WeekStatus.compute(entries: entries, supplements: supplements, targets: targets, weekOf: now, calendar: calendar, now: now)
        if current.plateCount > 0 { return current.gaps.first?.nutrient }
        guard let before = calendar.date(byAdding: .day, value: -7, to: now) else { return nil }
        let last = WeekStatus.compute(entries: entries, supplements: supplements, targets: targets, weekOf: before, calendar: calendar, now: now)
        return last.plateCount > 0 ? last.gaps.first?.nutrient : nil
    }

    static func body(gap: Nutrient?, owned: Set<String>) -> String {
        guard let gap else { return T("rem.shopping") }
        let foods = GapFoods.foods(for: gap).filter { !owned.contains($0.id) }
        guard foods.count >= 2 else { return T("rem.shopping") }
        return T("rem.shopping.gap", gap.title, foods[0].title, foods[1].title)
    }

    static func refresh(gap: Nutrient?, owned: Set<String>) async {
        Reminders.cancel([id])
        let day = weekday
        guard UserDefaults.standard.bool(forKey: settingKey), day > 0 else { return }
        let dayBefore = day == 1 ? 7 : day - 1
        await Reminders.scheduleWeekly(id: id, weekday: dayBefore, hour: 19, title: "Grünteller", body: body(gap: gap, owned: owned))
    }
}

/// Ein Tipp auf die Einkaufs-Erinnerung führt direkt zur Liste.
final class ReminderTap: NSObject, UNUserNotificationCenterDelegate {
    static let shared = ReminderTap()
    static let opened = Notification.Name("gruen.openList")
    /// Gemerkt, falls die App erst durch den Tipp startet.
    @MainActor static var wantsList = false

    /// Auch bei offener App zeigen: Ohne das verschluckt iOS die Erinnerung.
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let tapped = response.notification.request.identifier
        Task { @MainActor in
            guard tapped == ShoppingReminder.id else { return }
            ReminderTap.wantsList = true
            NotificationCenter.default.post(name: ReminderTap.opened, object: nil)
        }
        completionHandler()
    }
}

/// Das einmalige Angebot nach dem ersten gesicherten Teller. Schließen geht sofort; die Gratis-Fotos bleiben.
enum FirstOffer {
    static let key = "gruen.firstOfferShown"

    static func isDue(newPhotoPlate: Bool, hasAccess: Bool, defaults: UserDefaults = .standard) -> Bool {
        guard newPhotoPlate, !hasAccess, !defaults.bool(forKey: key) else { return false }
        defaults.set(true, forKey: key)
        return true
    }
}
