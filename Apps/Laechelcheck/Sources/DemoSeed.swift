import SwiftData
import SwiftUI
import PhotoCore

/// Nur für automatische Bildschirmfotos (Startargumente, siehe screenshots.txt). `-seedDemo YES` und `-seedEmpty YES`
/// ersetzen, was da ist: gleiche Bilder, egal was vorher auf dem Gerät lag.
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    /// Unterseite in „Ich“ (`ProfileRoute`) oder im Verlauf (`compare`, `photo`).
    static var startPage: String? { UserDefaults.standard.string(forKey: "startPage") }
    nonisolated static var skipsWelcome: Bool {
        UserDefaults.standard.bool(forKey: "shotSkipWelcome") || UserDefaults.standard.integer(forKey: "shotQuestion") > 0
    }

    /// `-shotQuestion` springt in den Fragebogen, `-shotSkipWelcome` allein zeigt die Ziel-Seite.
    nonisolated static var skipsGoal: Bool { UserDefaults.standard.integer(forKey: "shotQuestion") > 0 }
    nonisolated static var showsGoal: Bool { UserDefaults.standard.bool(forKey: "shotSkipWelcome") }

    private static var isSeeded = false

    nonisolated static func seedAnswersIfRequested() {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        OnboardingStore.save(OnboardingAnswers(values: [
            "goal": "whitening", "habits": "coffee,tea", "whitening": "dentist_home", "dentist": "recent", "birthYear": "1992"
        ]))
    }

    /// Beispiel-Antwort der KI; `-shotLamp YES` nimmt die bei Lampenlicht.
    nonisolated static func demoData() -> Data? {
        let name = UserDefaults.standard.bool(forKey: "shotLamp") ? "DemoSmileLamp" : "DemoSmile"
        return Bundle.main.url(forResource: name, withExtension: "json").flatMap { try? Data(contentsOf: $0) }
    }

    static func seedIfRequested(context: ModelContext, badges: BadgeStore) {
        let defaults = UserDefaults.standard
        let isEmpty = defaults.bool(forKey: "seedEmpty")
        guard !isSeeded, isEmpty || defaults.bool(forKey: "seedDemo") else { return }
        isSeeded = true
        AppReset.wipe(context: context, badges: badges)
        guard !isEmpty else { return }

        let calendar = Calendar.current
        func daysAgo(_ days: Int, hour: Int = 10) -> Date {
            let day = calendar.date(byAdding: .day, value: -days, to: .now) ?? .now
            let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) ?? day
            return min(date, .now)
        }

        WhiteningPlan.method = .dentistHome
        WhiteningPlan.start = daysAgo(28)
        PhotoRhythm.intervalDays = 7
        DentistPlan.intervalMonths = 6
        DentistPlan.lastVisit = calendar.date(byAdding: DateComponents(month: -5, day: -3), to: .now)

        let count = defaults.bool(forKey: "seedOne") ? 1 : (defaults.bool(forKey: "seedToday") ? 5 : 4)
        for check in DemoSeries.checks(date: { daysAgo($0) }).prefix(count) { context.insert(check) }

        // Tagebuch der letzten sieben Tage: 6 Kaffee, 2 Tee, 1 Rotwein, 1 Cola.
        let diary: [(Int, StainKind)] = [(6, .cola), (5, .coffee), (4, .tea), (3, .coffee), (2, .coffee), (2, .redWine),
                                         (1, .coffee), (1, .tea), (0, .coffee), (0, .coffee)]
        for (index, item) in diary.enumerated() {
            let date = daysAgo(item.0, hour: 9).addingTimeInterval(Double(index))
            context.insert(StainEntry(kind: item.1, date: min(date, .now)))
        }
        for days in 1...9 {
            for slot in BrushLog.Slot.allCases { BrushLog.toggle(slot, on: daysAgo(days)) }
        }
        BrushLog.toggle(.morning)

        try? context.save()
        let checks = (try? context.fetch(FetchDescriptor<SmileCheck>())) ?? []
        let entries = (try? context.fetch(FetchDescriptor<StainEntry>())) ?? []
        Achievements.evaluate(checks: checks, diary: entries, badges: badges)
        badges.justUnlocked = nil
    }
}

/// Die Fotoreihe der Bildschirmfotos: fünf Samstage, einer davon bei Lampenlicht. Nachgestellte Bilder, siehe BILDNACHWEISE.md.
/// Die Stufen sind an den Schneidezähnen der Bilder gemessen (Farbe gegen die Farbleiste der App): rund 8, 9, 6 und 6, alle in der gezeigten Spanne.
enum DemoSeries {
    struct Item {
        let days: Int
        let nearest: String
        let low: String
        let high: String
        let isLamplit: Bool
        let sample: Sample
    }

    static let items = [
        Item(days: 28, nearest: "A3", low: "D4", high: "D3", isLamplit: false, sample: .first),
        Item(days: 21, nearest: "A3", low: "A3", high: "B3", isLamplit: false, sample: .second),
        Item(days: 14, nearest: "B3", low: "A3", high: "B4", isLamplit: true, sample: .lamplit),
        Item(days: 7, nearest: "C1", low: "A2", high: "C2", isLamplit: false, sample: .fourth),
        Item(days: 0, nearest: "C1", low: "A2", high: "C2", isLamplit: false, sample: .today)
    ]

    @MainActor
    static func checks(date: (Int) -> Date) -> [SmileCheck] {
        guard let url = Bundle.main.url(forResource: "DemoSmile", withExtension: "json"), let data = try? Data(contentsOf: url),
              let demo = try? JSONDecoder().decode(SmileAnalysis.self, from: data) else { return [] }
        return items.map { item in
            var analysis = demo
            analysis.shade.nearest = item.nearest
            analysis.shade.lighterBound = item.low
            analysis.shade.darkerBound = item.high
            if item.isLamplit { analysis.photo.lighting = "too_warm" }
            return SmileCheck(analysis: analysis, photo: item.sample.data, date: date(item.days), whitening: .dentistHome)
        }
    }
}

/// Alles löschen, was die App selbst gespeichert hat.
@MainActor
enum AppReset {
    static func wipe(context: ModelContext, badges: BadgeStore) {
        // Einzeln statt `delete(model:)`: Offene Listen (`@Query`) sehen die Löschung so sofort.
        for check in (try? context.fetch(FetchDescriptor<SmileCheck>())) ?? [] { context.delete(check) }
        for entry in (try? context.fetch(FetchDescriptor<StainEntry>())) ?? [] { context.delete(entry) }
        try? context.save()
        badges.reset()
        BrushLog.reset()
        DentistPlan.reset()
        WhiteningPlan.reset()
        PhotoRhythm.reset()
        WindowReminder.cancel()
        Reminders.cancel(BrushLog.reminderIDs)
        UserDefaults.standard.set(false, forKey: BrushLog.remindersKey)
        SmileAlbum.clear()
    }
}
