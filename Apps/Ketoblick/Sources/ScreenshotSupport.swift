import SwiftUI
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (Startargumente, z. B. `-seedDemo YES -startTab week`).
/// Im normalen Betrieb ohne Wirkung.
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func seedIfRequested(context: ModelContext, planStore: PlanStore, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        let existing = (try? context.fetchCount(FetchDescriptor<KetoMeal>())) ?? 0
        guard existing == 0 else { return }
        let year = Calendar.current.component(.year, from: .now) - 38
        let plan = KetoPlan.make(
            from: OnboardingAnswers(values: [
                "goal": "lose", "style": "standard", "sex": "female", "birthYear": String(year), "height": "168",
                "weight": "79", "activity": "medium", "meds": "no", "pregnant": "no", "edHistory": "no"
            ]),
            now: Calendar.current.date(byAdding: .day, value: -9, to: .now) ?? .now
        )
        planStore.plan = plan
        let calendar = Calendar.current
        // (Tag zurück, Stunde, Name, Netto-Carbs, Eiweiß, Fett, kcal, Tausche, gespart)
        let samples: [(Int, Int, String, Double, Double, Double, Double, Int, Double)] = [
            (0, 8, T("seed.breakfast"), 3, 21, 28, 350, 0, 0),
            (0, 13, T("seed.lunch3"), 7, 38, 32, 470, 1, 41),
            (1, 9, T("seed.breakfast2"), 5, 18, 30, 360, 0, 0),
            (1, 13, T("seed.lunch2"), 9, 42, 35, 530, 1, 32),
            (1, 19, T("seed.dinner"), 8, 34, 40, 540, 0, 0),
            (2, 12, T("seed.lunch"), 14, 30, 26, 450, 0, 0),
            (2, 19, T("seed.dinner2"), 24, 36, 38, 640, 0, 0),
            (3, 9, T("seed.breakfast"), 3, 21, 28, 350, 0, 0),
            (3, 18, T("seed.dinner3"), 11, 40, 44, 610, 1, 48),
            (4, 13, T("seed.lunch"), 7, 38, 32, 470, 0, 0),
            (4, 19, T("seed.dinner"), 9, 34, 40, 540, 0, 0),
            (5, 13, T("seed.lunch2"), 12, 42, 35, 530, 1, 29),
            (5, 19, T("seed.dinner2"), 13, 36, 38, 640, 0, 0),
            (6, 12, T("seed.lunch3"), 10, 30, 26, 450, 0, 0)
        ]
        // Echte, frei nutzbare Fotos für einige Beispiel-Einträge (Quelle: Resources/DemoPhotos/LIZENZEN.md).
        let photos: [String: Data] = [
            T("seed.lunch3"): demoPhoto("demo-chicken"),
            T("seed.dinner3"): demoPhoto("demo-tofu")
        ].compactMapValues { $0 }
        for sample in samples {
            let day = calendar.date(byAdding: .day, value: -sample.0, to: .now) ?? .now
            let date = calendar.date(bySettingHour: sample.1, minute: 10, second: 0, of: day) ?? day
            let macros = KetoMacros(netCarbs: sample.3, fiber: 6, protein: sample.4, fat: sample.5, kcal: sample.6)
            // Ältere Tage vom Etikett (sicher), jüngere als Foto-Schätzung: die Woche zeigt beide Arten von Tagen.
            context.insert(KetoMeal(date: date, name: sample.2, macros: macros, confidence: sample.0 >= 4 ? "label" : "high",
                                    swapsUsed: sample.7, carbsSaved: sample.8, photo: photos[sample.2]))
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, budget: plan.netCarbBudget)
        badges.justUnlocked = nil
    }

    private static func demoPhoto(_ name: String) -> Data? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg"),
              let image = UIImage(contentsOfFile: url.path) else { return nil }
        return ImagePrep.thumbnailJPEG(image)
    }
}
