import SwiftUI
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (Startargumente, z. B. `-seedDemo YES -startTab week`).
/// Im normalen Betrieb ohne Wirkung.
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    /// `-shotSwap YES`: Ergebnis mit schon übernommenem Tausch zeigen.
    static var showsSwap: Bool { UserDefaults.standard.bool(forKey: "shotSwap") }

    /// `-shotManual YES`: „Selbst eintragen“ mit einem Etikett je 100 g.
    static var showsManual: Bool { UserDefaults.standard.bool(forKey: "shotManual") }

    /// `-shotManualConflict YES`: dazu widersprüchliche Werte, „Speichern“ ist grau und das Blatt sagt warum.
    static var showsManualConflict: Bool { UserDefaults.standard.bool(forKey: "shotManualConflict") }

    /// `-shotCameraPreview YES`: die Kamera auch ohne eingerichtete Auswertung zeigen.
    static var showsCamera: Bool { UserDefaults.standard.bool(forKey: "shotCameraPreview") }

    /// `-seedPlan pregnant|disorder|cautions|sglt2|insulin|practice|pressure|other|oldmeds|nobody`: Beispielplan mit Schutz-Angaben
    /// (`practice` = Insulin mit Wert der Praxis, `oldmeds` = nur die alte Sammelfrage beantwortet,
    /// `nobody` = Ziel „Mehr Energie“ ohne Angaben zum Körper).
    private static var planAnswers: [String: String] {
        switch UserDefaults.standard.string(forKey: "seedPlan") {
        case "pregnant": return ["pregnant": "yes"]
        case "disorder": return ["edHistory": "yes"]
        case "cautions": return ["sglt2": "yes", "insulin": "yes", "pressure": "yes", "kidney": "yes"]
        case "sglt2": return ["sglt2": "yes"]
        case "insulin", "practice": return ["insulin": "yes"]
        case "other": return ["insulin": "other"]
        case "pressure": return ["pressure": "yes"]
        case "oldmeds": return ["meds": "yes"]
        case "nobody": return ["goal": "energy"]
        default: return [:]
        }
    }

    /// Beispiel-Mahlzeit: `manual` = selbst eingetragen, sonst Schätzung vom Foto.
    private struct Sample {
        let name: String
        let net: Double
        let protein: Double
        let fat: Double
        let confidence: String
        let photo: String?

        static var eggs: Sample { Sample(name: T("seed.eggs"), net: 3, protein: 21, fat: 28, confidence: "manual", photo: "demo-ei") }
        static var chicken: Sample { Sample(name: T("seed.chicken"), net: 4, protein: 38, fat: 32, confidence: "high", photo: "demo-chicken") }
        static var salad: Sample { Sample(name: T("seed.salad"), net: 9, protein: 20, fat: 15, confidence: "high", photo: "demo-salat") }
        static var tofu: Sample { Sample(name: T("seed.tofu"), net: 11, protein: 24, fat: 30, confidence: "high", photo: "demo-tofu") }
        static var pasta: Sample { Sample(name: T("seed.pasta"), net: 46, protein: 20, fat: 15, confidence: "medium", photo: "demo-scan") }
        static var coffee: Sample { Sample(name: T("seed.coffee"), net: 2, protein: 1, fat: 6, confidence: "manual", photo: nil) }
    }

    /// `-seedDemo YES`: Beispielplan. Eigener Schritt, weil die Plan-Seite (`-shotStage 1`) vor dem Hauptbereich kommt.
    static func seedPlanIfRequested(_ planStore: PlanStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        let calendar = Calendar.current
        let year = calendar.component(.year, from: .now) - 38
        var answers = [
            "goal": "lose", "style": "standard", "sex": "female", "birthYear": String(year), "height": "168",
            "weight": "79", "activity": "medium", "sglt2": "no", "insulin": "no", "pressure": "no", "kidney": "no", "pregnant": "no", "edHistory": "no"
        ].merging(planAnswers) { $1 }
        let seed = UserDefaults.standard.string(forKey: "seedPlan")
        if seed == "oldmeds" { ["insulin", "pressure"].forEach { answers[$0] = nil } }
        if seed == "nobody" { KetoPlan.bodyQuestions.forEach { answers[$0] = nil } }
        var plan = KetoPlan.make(
            from: OnboardingAnswers(values: answers),
            now: calendar.date(byAdding: .day, value: -9, to: .now) ?? .now
        )
        if seed == "practice" { plan.practiceLimit = 120 }
        planStore.plan = nil
        planStore.plan = plan
    }

    /// `-seedDemo YES`: Plan und Mahlzeiten einer Beispielwoche. Ersetzt vorhandene Einträge.
    /// `-seedDay before|full|over|parts|empty|none`: Stand des heutigen Tages (`none` = noch nie etwas eingetragen,
    /// `parts` = getauschte Mahlzeit ohne passendes Foto).
    static func seedIfRequested(context: ModelContext, planStore: PlanStore, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        for meal in (try? context.fetch(FetchDescriptor<KetoMeal>())) ?? [] { context.delete(meal) }
        badges.reset()
        seedPlanIfRequested(planStore)
        let day = UserDefaults.standard.string(forKey: "seedDay") ?? "before"
        if day != "none" {
            // Tag zurück: Mahlzeiten in der Reihenfolge des Tages (8:10, 12:30, 19:10).
            let past: [(Int, [Sample])] = [
                (6, [.salad, .tofu]), (5, [.eggs, .pasta]), (4, [.eggs, .chicken, .tofu]), (3, [.coffee, .salad, .tofu]),
                (2, [.eggs, .chicken, .salad]), (1, [.eggs, .tofu, .chicken])
            ]
            for (back, meals) in past { insert(meals, daysAgo: back, context: context) }
        }
        switch day {
        case "before": insert([.eggs, .chicken], daysAgo: 0, context: context)
        case "over": insert([.eggs, .chicken, .pasta], daysAgo: 0, context: context)
        case "full":
            insert([.eggs, .tofu], daysAgo: 0, context: context)
            insertSwappedPasta(context: context)
        case "parts":
            insert([.eggs, .chicken], daysAgo: 0, context: context)
            insertBowlWithoutPhoto(context: context)
        default: break
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, planStore: planStore)
        badges.justUnlocked = nil
    }

    private static func insert(_ samples: [Sample], daysAgo: Int, context: ModelContext) {
        let times = samples.count == 2 ? [(8, 10), (daysAgo == 0 && samples[1].net < 20 ? 12 : 19, 30)] : [(8, 10), (12, 30), (19, 10)]
        for (sample, time) in zip(samples, times) {
            let kcal = sample.net * 4 + sample.protein * 4 + sample.fat * 9
            let macros = KetoMacros(netCarbs: sample.net, fiber: 4, protein: sample.protein, fat: sample.fat, kcal: kcal)
            context.insert(KetoMeal(date: date(daysAgo, time.0, time.1), name: sample.name, macros: macros, confidence: sample.confidence,
                                    photo: sample.photo.flatMap { demoPhoto($0) }))
        }
    }

    /// Die Spaghetti aus dem Beispiel-Ergebnis, getauscht gegen den Grünkohlsalat mit Ei.
    private static func insertSwappedPasta(context: ModelContext) {
        guard let data = DemoResult.sample(),
              let dish = try? JSONDecoder().decode(KetoAnalysis.self, from: data) else { return }
        context.insert(KetoMeal(date: date(0, 18, 5), name: T("seed.salad"), macros: dish.adjustedTotal(applying: [0], portion: 1),
                                confidence: dish.confidence, swapsUsed: 1, carbsSaved: dish.carbsSaved(applying: [0], portion: 1),
                                photo: demoPhoto("demo-salat"), photoShowsSwap: true, items: dish.adjustedItems(applying: [0], portion: 1)))
    }

    /// So sieht ein Tausch ohne passendes Foto aus: ein Fach mit den Bestandteilen.
    private static func insertBowlWithoutPhoto(context: ModelContext) {
        func part(_ name: String, _ grams: Double, _ net: Double) -> KetoItem {
            KetoItem(name: name, grams: grams, netCarbs: net, fiber: 2, protein: 6, fat: 8, kcal: 110, mainCarbSource: false)
        }
        let items = [part(T("seed.part.halloumi"), 120, 5), part(T("seed.part.greens"), 90, 2), part(T("seed.part.tomato"), 60, 2),
                     part(T("seed.part.chickpeas"), 40, 7)]
        let macros = KetoMacros(netCarbs: 16, fiber: 8, protein: 24, fat: 32, kcal: 440)
        context.insert(KetoMeal(date: date(0, 18, 5), name: T("seed.bowl"), macros: macros, confidence: "medium",
                                swapsUsed: 1, carbsSaved: 45, photoIsOutdated: true, items: items))
    }

    private static func date(_ daysAgo: Int, _ hour: Int, _ minute: Int) -> Date {
        let calendar = Calendar.current
        let day = calendar.date(byAdding: .day, value: -daysAgo, to: .now) ?? .now
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day) ?? day
    }

    private static func demoPhoto(_ name: String) -> Data? {
        MealPhotos.sample(name).flatMap { ImagePrep.thumbnailJPEG($0) }
    }
}

/// Beispiel-Ergebnis für Bildschirmfotos, in der Sprache der App.
enum DemoResult {
    static let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    static func sample(language: String = Bundle.main.preferredLocalizations.first ?? "de") -> Data? {
        let code = String(language.prefix(2))
        let url = Bundle.main.url(forResource: "DemoKeto.\(code)", withExtension: "json") ?? Bundle.main.url(forResource: "DemoKeto", withExtension: "json")
        return url.flatMap { try? Data(contentsOf: $0) }
    }

    /// `-shotResult question|label|grams|unreadable|conflict`: andere Beispiele als das Gericht mit Tausch.
    static func data() -> Data? {
        guard let kind = UserDefaults.standard.string(forKey: "shotResult"), let data = sample(),
              var json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any],
              var item = (json["items"] as? [[String: Any]])?.first else { return sample() }
        var net = 9.0
        if kind != "question" {
            // Zuckerfreie Schokolade: 26 g Kohlenhydrate, davon 23 g Maltit.
            net = 14.5
            json["from_label"] = true
            json["label_kind"] = "available"
            json["hidden_question"] = ""
            item["label"] = kind == "unreadable" ? "unreadable" : "read"
            item["portion_from"] = kind == "grams" ? "guess" : "package"
            // „conflict“: 2,6 statt 26 g gelesen.
            item["label_carbs_g"] = kind == "conflict" ? 1.3 : 26
            item["label_sugar_alcohols_g"] = 23
            item["sugar_alcohol_name"] = T("demo.maltitol")
            item["grams"] = 50
        }
        let name = kind == "question" ? T("seed.salad") : T("demo.choc")
        json["meal_name"] = name
        json["confidence"] = "high"
        json["swaps"] = [[String: Any]]()
        json["hidden_carbs"] = [String]()
        for (key, value) in ["net_carbs_g": net, "fiber_g": 2, "protein_g": 4, "fat_g": 12, "kcal": 180] { item[key] = value }
        item["name"] = name
        item["basis"] = ""
        json["items"] = [item]
        json["total"] = ["net_carbs_g": net, "fiber_g": 2, "protein_g": 4, "fat_g": 12, "kcal": 180]
        return try? JSONSerialization.data(withJSONObject: json)
    }
}
