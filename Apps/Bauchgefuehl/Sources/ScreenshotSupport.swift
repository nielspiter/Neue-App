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

    private static var shotTool: Tool? { UserDefaults.standard.string(forKey: "shotTool").flatMap(Tool.init(rawValue:)) }

    /// `-startTab tools -shotTool contractions` öffnet gleich dieses Werkzeug (die Lebensmittel-Liste und „Alle Prüfungen“ mit `-startTab food`).
    static func startPath(in tools: [Tool]) -> [Tool] { shotTool.flatMap { tools.contains($0) ? [$0] : nil } ?? [] }

    /// `-shotPage week|urgent` öffnet diese Seite aus „Heute“.
    static var homePath: [HomeRoute] {
        switch UserDefaults.standard.string(forKey: "shotPage") {
        case "week": return [.week]
        case "urgent": return [.urgent]
        default: return []
        }
    }

    /// `-shotPick 30`: neue Gestaltung mit einer anderen gewählten Woche.
    static var pickedWeek: Int? {
        let week = UserDefaults.standard.integer(forKey: "shotPick")
        return isActive && week > 0 ? week : nil
    }

    /// `-shotSheet urgent|end|due|notice` zeigt diese Seite.
    static var sheet: String? { UserDefaults.standard.string(forKey: "shotSheet") }

    /// `-bauch.phase loss -shotClosedSettings YES` öffnet die Einstellungen nach dem Ende.
    static var showsClosedSettings: Bool { UserDefaults.standard.bool(forKey: "shotClosedSettings") }

    /// `-bauch.phase loss -shotClosedSupport YES` öffnet „Wer dir hilft“ nach dem Ende.
    static var showsClosedSupport: Bool { UserDefaults.standard.bool(forKey: "shotClosedSupport") }

    /// `-shotScan YES -shotUnreadable YES`: das Foto ließ sich nicht lesen. Nur im Entwicklungs-Bau.
    static func shown(_ analysis: FoodCheckAnalysis) -> FoodCheckAnalysis {
        #if DEBUG
        if isActive, UserDefaults.standard.bool(forKey: "shotUnreadable") { return DemoCheck.unreadable() }
        if isActive, let key = UserDefaults.standard.string(forKey: "shotResult"), let result = DemoCheck.result(key) { return result }
        #endif
        return analysis
    }

    /// Das Foto zum gezeigten Ergebnis (`-shotResult ok|avoid|ask|many`, siehe `DemoCheck.result`).
    /// Über die ganze Breite das große Foto vom selben Toast, sonst der Ausschnitt für den Teller.
    static func resultPhoto(isWide: Bool) -> String {
        #if DEBUG
        switch UserDefaults.standard.string(forKey: "shotResult") {
        case "ok": return "demo-falafel"
        case "ask": return "demo-curry"
        default: break
        }
        #endif
        return isWide ? "demo-scan" : "demo-fruehstueck"
    }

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
        // Abgehakt ist nur, was vor der gezeigten Woche lag.
        let visited: [String] = CareStep.all.filter { ["us1", "us2"].contains($0.id) && $0.weeks.upperBound < (week > 0 ? week : 23) }.map(\.id)
        defaults.set(visited.joined(separator: ","), forKey: CareStep.doneKey)
        // Rufnummer aus dem Bereich, den die Bundesnetzagentur für Film und Fernsehen freihält: Dort geht niemand ans Telefon.
        defaults.set("030 23125 014", forKey: Warning.numberKey)
        if SupplementLog.days(defaults).isEmpty {
            let days = (1...12).compactMap { calendar.date(byAdding: .day, value: -$0, to: .now) }.map { SupplementLog.dayString($0) }
            defaults.set(days, forKey: SupplementLog.key)
        }
    }

    @MainActor
    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        // Ältere Beispieldaten ersetzen, sonst zeigen die Bilder einen alten Stand.
        DataEraser.eraseEntries(context: context)
        let calendar = Calendar.current
        func ago(_ days: Int, hour: Int) -> Date {
            let day = calendar.date(byAdding: .day, value: -days, to: .now) ?? .now
            return calendar.date(bySettingHour: hour, minute: 15, second: 0, of: day) ?? day
        }
        func add(_ analysis: FoodCheckAnalysis, _ days: Int, _ hour: Int, _ photo: String, answers: SafetyRules.Answers = [:]) {
            let check = FoodCheck(date: ago(days, hour: hour), analysis: analysis, verdict: SafetyRules.finalVerdict(analysis, answers: answers),
                                  week: 23, photo: photoData(photo))
            check.answers = answers
            context.insert(check)
        }
        add(DemoCheck.fine("tofu"), 0, 7, "demo-tofu")
        // Der Dotter war noch flüssig: beantwortet, darum „Lieber nicht“.
        add(DemoCheck.toast(), 1, 8, "demo-fruehstueck", answers: [T("lex.friedegg"): false])
        add(DemoCheck.fine("curry"), 1, 19, "demo-curry")
        add(DemoCheck.fine("falafel"), 2, 12, "demo-falafel")
        add(DemoCheck.bolognese(), 3, 19, "demo-pasta")
        add(DemoCheck.fine("oats"), 4, 8, "demo-hafer")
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
        context.insert(KickSession(start: ago(1, hour: 21), end: ago(1, hour: 21).addingTimeInterval(52 * 60), count: 10))
        if shotTool == .kicks {
            let running = KickSession(start: Date.now.addingTimeInterval(-24 * 60 - 5), count: 7)
            running.last = Date.now.addingTimeInterval(-60)
            context.insert(running)
        }
        let visit = calendar.date(bySettingHour: 9, minute: 30, second: 0, of: calendar.date(byAdding: .day, value: 3, to: .now) ?? .now) ?? .now
        context.insert(Appointment(date: visit, kind: "checkup", note: "", remind: false))
        // Wehen der letzten halben Stunde für das Bild des Wehen-Timers.
        // `-shotCalm YES`: ohne Wehen, sonst zeigt die neue Gestaltung von „Heute“ vor Woche 37 den Hinweis zum Anrufen.
        let isCalm = UserDefaults.standard.bool(forKey: "shotCalm")
        let timed: [(Double, Double)] = isCalm ? [] : [(29.0, 48.0), (22.0, 52.0), (15.0, 55.0), (8.0, 50.0)]
        for (minutes, seconds) in timed {
            let start = Date.now.addingTimeInterval(-minutes * 60)
            context.insert(Contraction(start: start, end: start.addingTimeInterval(seconds)))
        }
        if shotTool == .contractions { context.insert(Contraction(start: Date.now.addingTimeInterval(-48))) }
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
