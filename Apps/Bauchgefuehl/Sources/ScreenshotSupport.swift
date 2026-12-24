import SwiftUI
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES -startTab tools`).
/// Im normalen Betrieb ohne Wirkung.
enum ScreenshotSupport {
    static var isActive: Bool {
        let defaults = UserDefaults.standard
        return defaults.bool(forKey: "seedDemo") || defaults.bool(forKey: "shotScan")
    }

    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    /// `-shotTool contractions` öffnet im Reiter Werkzeuge gleich dieses Werkzeug.
    static var startPath: [Tool] { UserDefaults.standard.string(forKey: "shotTool").flatMap(Tool.init(rawValue:)).map { [$0] } ?? [] }

    /// `-shotSheet urgent|end|due` zeigt diese Seite.
    static var sheet: String? { UserDefaults.standard.string(forKey: "shotSheet") }

    /// `-bauch.phase loss -shotClosedSettings YES` öffnet die Einstellungen nach dem Ende.
    static var showsClosedSettings: Bool { UserDefaults.standard.bool(forKey: "shotClosedSettings") }

    /// `-bauch.phase loss -shotClosedSupport YES` öffnet „Wer dir hilft“ nach dem Ende.
    static var showsClosedSupport: Bool { UserDefaults.standard.bool(forKey: "shotClosedSupport") }

    /// Gemeinfreies Beispielfoto aus `Resources/DemoPhotos` (Herkunft in LIZENZEN.md). Nur für Beispielbilder.
    static func photo(_ name: String) -> UIImage? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg") else { return nil }
        return UIImage(contentsOfFile: url.path)
    }

    static func photoData(_ name: String) -> Data? {
        photo(name).flatMap { ImagePrep.thumbnailJPEG($0) }
    }

    /// Termin und Folsäure-Tage für Beispielbilder (Woche 23+4 oder `-shotWeek 36 -shotDay 3`, Serie von 12 Tagen).
    static func prepareDefaults() {
        guard isActive else { return }
        let defaults = UserDefaults.standard
        let calendar = CalendarDay.calendar
        let week = defaults.integer(forKey: "shotWeek")
        if let due = DueInput.week(week > 0 ? week : 23, defaults.object(forKey: "shotDay") == nil ? 4 : defaults.integer(forKey: "shotDay")).due() { Pregnancy.setDue(due) }
        defaults.set("mixed", forKey: Pregnancy.dietKey)
        defaults.set("us1,us2", forKey: CareStep.doneKey)
        defaults.set("measure,kicks", forKey: RecentTools.key)
        if SupplementLog.days(defaults).isEmpty {
            let days = (1...12).compactMap { calendar.date(byAdding: .day, value: -$0, to: .now) }.map { SupplementLog.dayString($0) }
            defaults.set(days, forKey: SupplementLog.key)
        }
    }

    static func demoAnalysis() -> FoodCheckAnalysis? {
        guard let url = Bundle.main.url(forResource: "DemoCheck", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(FoodCheckAnalysis.self, from: data)
    }

    @MainActor
    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"),
              ((try? context.fetchCount(FetchDescriptor<FoodCheck>())) ?? 0) == 0,
              let demo = demoAnalysis() else { return }
        let calendar = Calendar.current
        func ago(_ days: Int, hour: Int) -> Date {
            let day = calendar.date(byAdding: .day, value: -days, to: .now) ?? .now
            return calendar.date(bySettingHour: hour, minute: 15, second: 0, of: day) ?? day
        }

        // (Schlüssel, Ampel, Tage zurück, Uhrzeit, Art, Risiko)
        let samples: [(String, Verdict, Int, Int, String, String)] = [
            ("salad", .ok, 0, 7, "dish", "none"),
            ("toast", .ok, 1, 8, "dish", "none"),
            ("sushi", .avoid, 1, 19, "menu", "listeria"),
            ("cheese", .caution, 2, 12, "label", "listeria"),
            ("tiramisu", .caution, 5, 20, "dish", "raw_egg")
        ]
        context.insert(FoodCheck(date: ago(0, hour: 8), analysis: demo, verdict: SafetyRules.finalVerdict(demo), week: 23,
                                 photo: photoData("demo-pasta")))
        let photos = ["salad": "demo-salat", "toast": "demo-fruehstueck"]
        for sample in samples {
            var analysis = demo
            analysis.dishName = T("demo.s.\(sample.0)")
            analysis.verdict = sample.1.rawValue
            analysis.verdictReason = T("demo.s.\(sample.0).r")
            analysis.photoKind = sample.4
            analysis.labelText = ""
            analysis.caffeineMg = 0
            analysis.makeItSafe = []
            analysis.checkYourself = []
            analysis.goodForYou = []
            analysis.note = ""
            analysis.items = [FoodItem(name: analysis.dishName, status: sample.1.rawValue, risk: sample.5,
                                       reason: analysis.verdictReason, saferOption: "", question: "",
                                       ifYes: sample.1.rawValue, ifNo: sample.1.rawValue)]
            let check = FoodCheck(date: ago(sample.2, hour: sample.3), analysis: analysis, verdict: sample.1, week: 23,
                                  photo: photos[sample.0].flatMap { photoData($0) })
            context.insert(check)
        }
        // Koffein heute: Cappuccino am Morgen und ein Tee.
        context.insert(CaffeineEntry(date: ago(0, hour: 8), mg: Caffeine.Drink.cappuccino.mg, kind: Caffeine.Drink.cappuccino.rawValue))
        context.insert(CaffeineEntry(date: ago(0, hour: 11), mg: Caffeine.Drink.blackTea.mg, kind: Caffeine.Drink.blackTea.rawValue))
        for day in 1...7 {
            context.insert(CaffeineEntry(date: ago(day, hour: 9), mg: Caffeine.Drink.coffee.mg, kind: Caffeine.Drink.coffee.rawValue))
        }
        // Fassung 2: Werte, Tritte, Termin, Kliniktasche (Beispiele).
        for (i, kg) in [61.2, 62.0, 62.9, 63.8, 64.8].enumerated() {
            context.insert(HealthValue(date: ago(28 - i * 7, hour: 7), kind: .weight, value: kg))
        }
        context.insert(HealthValue(date: ago(3, hour: 9), kind: .bloodPressure, value: 112, value2: 71))
        context.insert(KickSession(start: ago(0, hour: 7), end: ago(0, hour: 7).addingTimeInterval(38 * 60), count: 10))
        context.insert(KickSession(start: ago(1, hour: 21), end: ago(1, hour: 21).addingTimeInterval(52 * 60), count: 10))
        let visit = calendar.date(bySettingHour: 9, minute: 30, second: 0, of: calendar.date(byAdding: .day, value: 3, to: .now) ?? .now) ?? .now
        context.insert(Appointment(date: visit, kind: "checkup", note: "", remind: false))
        // Wehen der letzten halben Stunde für das Bild des Wehen-Timers.
        for (minutes, seconds) in [(29.0, 48.0), (22.0, 52.0), (15.0, 55.0), (8.0, 50.0)] {
            let start = Date.now.addingTimeInterval(-minutes * 60)
            context.insert(Contraction(start: start, end: start.addingTimeInterval(seconds)))
        }
        context.insert(SymptomLog(date: ago(1, hour: 20), symptoms: ["back", "heartburn"], mood: 4, note: ""))
        try? context.save()
        Checklists.seedIfNeeded(context: context)
        // Eine beantwortete Frage im Geburtsplan.
        if let question = (try? context.fetch(FetchDescriptor<ListItem>()))?.first(where: { $0.key == "plan.1" }) {
            question.custom = "Jonas"
            question.done = true
            try? context.save()
        }
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }
}
