import SwiftUI
import SwiftData
import PhotoCore

/// Bildschirmfotos für Welle 3 (Tagebuch, Hilfe). Nur mit Startargumenten, im normalen Betrieb ohne Wirkung.
extension ScreenshotSupport {
    /// `-diaryPlanned YES`: Tagebuch zeigt morgen mit vorgeplanten Einträgen und einer Tagesnotiz.
    static var diaryShowsPlanned: Bool { UserDefaults.standard.bool(forKey: "diaryPlanned") }
    /// `-diarySelect YES`: Tagebuch im Auswahl-Modus mit zwei Einträgen von heute.
    static var diarySelects: Bool { UserDefaults.standard.bool(forKey: "diarySelect") }
    /// `-diaryPaste YES`: heutiger Tag ist kopiert, das Blatt „Einfügen“ ist offen.
    static var diaryPastes: Bool { UserDefaults.standard.bool(forKey: "diaryPaste") }
    /// `-showHelpCenter YES`: im Profil ist „Hilfe und Kontakt“ gleich offen.
    static var showsHelpCenter: Bool { UserDefaults.standard.bool(forKey: "showHelpCenter") }

    /// Geplante Einträge für morgen und eine Notiz (nur mit `-diaryPlanned YES`, nur einmal).
    static func seedDiaryPlanning(context: ModelContext) {
        guard diaryShowsPlanned,
              ((try? context.fetchCount(FetchDescriptor<PlannedMeal>())) ?? 0) == 0 else { return }
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: .now)) ?? .now
        let samples: [(Int, String, Double, Double, Meal.Origin)] = [
            (8, "Haferflocken mit Banane und Erdnussbutter", 640, 22, .own),
            (13, "Hähnchen mit Reis und Brokkoli", 720, 52, .text),
            (16, "Skyr mit Beeren", 260, 24, .package)
        ]
        for sample in samples {
            let date = calendar.date(bySettingHour: sample.0, minute: 0, second: 0, of: tomorrow) ?? tomorrow
            let range = sample.4 == .text ? MealEstimate.range(kcal: sample.2, confidence: Confidence("medium"), mixedDish: false) : (low: 0.0, high: 0.0)
            let meal = Meal(date: date, name: sample.1, kcal: sample.2, protein: sample.3, carbs: sample.2 * 0.12, fat: sample.2 * 0.03,
                            confidence: sample.4 == .text ? "medium" : "manual", origin: sample.4, kcalLow: range.low, kcalHigh: range.high)
            context.insert(PlannedMeal(values: MealValues(meal), date: date))
        }
        let defaults = UserDefaults.standard
        let raw = defaults.string(forKey: DayNotes.storageKey) ?? ""
        defaults.set(DayNotes.setting(T("plan3.shot.note"), for: tomorrow, in: raw), forKey: DayNotes.storageKey)
        try? context.save()
    }
}
