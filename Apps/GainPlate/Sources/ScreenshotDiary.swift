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
    /// Bilder 13a–13k (F6/F7): `-shotDiary status|dayEdit|planEditor|planRow|addSlot|summary|fixed|tomorrow|editEntry|layout`
    /// öffnet im Tagebuch das passende Blatt.
    nonisolated static var diaryShot: String? { UserDefaults.standard.string(forKey: "shotDiary") }
    /// `-shotCalendarList YES`: Kalender startet in der Tagesliste.
    nonisolated static var calendarList: Bool { UserDefaults.standard.bool(forKey: "shotCalendarList") }
    /// `-shotBoost YES`: Foto-Ergebnis zeigt „Teller aufwerten“ gleich offen (sonst erst über „…“).
    nonisolated static var showsBoost: Bool { UserDefaults.standard.bool(forKey: "shotBoost") }
    /// `-shotCamOff YES` / `-shotLimit YES`: Sonderzustand „Kamera ist aus“ bzw. Zustand K gleich offen.
    nonisolated static var showsCameraOff: Bool { UserDefaults.standard.bool(forKey: "shotCamOff") }
    /// `-shotCameraPreview YES` (Schalter des Kerns): Kamera gleich offen, mit Beispielfoto. Zählt nur zusammen mit `-shotStage`,
    /// also nie im normalen Betrieb; Premium-Prüfung und Tagesgrenze der Nutzer bleiben unberührt.
    nonisolated static var showsCameraPreview: Bool { showsCameraPreview(defaults: .standard) }
    nonisolated static func showsCameraPreview(defaults: UserDefaults) -> Bool {
        defaults.bool(forKey: "shotCameraPreview") && defaults.object(forKey: "shotStage") != nil
    }
    nonisolated static var showsPhotoLimit: Bool { UserDefaults.standard.bool(forKey: "shotLimit") }

    /// GP-0370: `-shotPlannedToday YES` plant ein Abendessen für heute („Geplant“ auf der neuen Seite „Heute“).
    private static func seedPlannedToday(context: ModelContext) {
        guard UserDefaults.standard.bool(forKey: "shotPlannedToday") else { return }
        let existing = (try? context.fetch(FetchDescriptor<PlannedMeal>())) ?? []
        guard existing.isEmpty else { return }
        let date = Calendar.current.date(bySettingHour: 19, minute: 0, second: 0, of: .now) ?? .now
        let meal = Meal(date: date, name: T("gp385.shot.salmon"), kcal: 940, protein: 46, carbs: 100, fat: 39, confidence: "medium",
                        photo: Bundle.main.url(forResource: "essen-salmon", withExtension: "jpg").flatMap { try? Data(contentsOf: $0) },
                        origin: .photo, kcalLow: 720, kcalHigh: 1_160)
        context.insert(PlannedMeal(values: MealValues(meal), date: date))
        try? context.save()
    }

    /// Geplante Einträge für morgen, eine Notiz und eine wöchentliche Planposition „Restaurant“ (nur mit
    /// `-diaryPlanned YES`, je nur einmal).
    static func seedDiaryPlanning(context: ModelContext) {
        seedPlannedToday(context: context)
        guard diaryShowsPlanned else { return }
        let existing = (try? context.fetch(FetchDescriptor<PlannedMeal>())) ?? []
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: .now)) ?? .now
        if existing.isEmpty {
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
        }
        // Aufgabe d: „Restaurant“ jede Woche am Abend, ohne Werte; seit gestern, damit die Planzeile „Gegessen eintragen /
        // Entfällt“ zu sehen ist (zählt nie mit).
        if !existing.contains(where: { $0.repeatsWeekly }) {
            let yesterday = calendar.date(byAdding: .day, value: -1, to: calendar.startOfDay(for: .now)) ?? .now
            let dinner = MealSlots.slot(id: "dinner", in: MealSlots.load()) ?? MealSlots.standard[0]
            context.insert(DiaryPlanning.makeItem(name: T("book4.shot.restaurant"), values: nil, day: yesterday, slot: dinner, weekly: true))
        }
        try? context.save()
    }
}
