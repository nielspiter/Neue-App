import SwiftUI
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (Startargumente, z. B. `-seedDemo YES -startTab progress`).
/// Im normalen Betrieb ohne Wirkung.
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    static var compareMode: CompareView.Mode? {
        UserDefaults.standard.string(forKey: "shotCompare").flatMap(CompareView.Mode.init(rawValue:))
    }

    /// Kamera mit Beispielbild statt Kamerabild (`-shotCameraPreview YES`).
    static var showsCamera: Bool { UserDefaults.standard.bool(forKey: "shotCameraPreview") }
    /// Gleich die Auswertung zeigen (`-shotScan YES`, mit `-shotConsent YES` die Zustimmung davor).
    static var opensAnalysis: Bool { UserDefaults.standard.bool(forKey: "shotScan") }

    /// Übersicht nach dem ersten Foto (`-shotReview YES` zusammen mit `-shotCameraPreview YES`).
    static var showsReview: Bool { UserDefaults.standard.bool(forKey: "shotReview") }
    /// Stand des Punkts auf der Zeitleiste im Vergleich, 0 bis 1 (`-shotTimeline 0.5`).
    static var timeline: Double? { UserDefaults.standard.string(forKey: "shotTimeline").flatMap(Double.init) }

    /// Neutrale Fläche statt eines Körperfotos, dazu die passende Linie.
    private static let today = ExampleBody.Variation(shoulders: 0.0045)
    static let livePicture: UIImage = ExampleBody.picture(today)
    static let liveOutline: BodyOutline? = BodyOutline.trace(ExampleBody.mask(variation: today))

    /// `-shotScrollEnd YES`: ans Ende der Seite scrollen (letzte Zeilen im Profil).
    @MainActor
    static func scrollIfRequested() async {
        guard UserDefaults.standard.bool(forKey: "shotScrollEnd") else { return }
        // Mehrmals: Eine Liste kennt ihre volle Höhe erst, wenn die unteren Zeilen einmal da waren.
        for _ in 0..<8 {
            try? await Task.sleep(nanoseconds: 200_000_000)
            let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
            for view in windows.compactMap({ tallestScrollView(in: $0) }) {
                let end = view.contentSize.height + view.adjustedContentInset.bottom - view.bounds.height
                if end > 0 { view.setContentOffset(CGPoint(x: view.contentOffset.x, y: end), animated: false) }
            }
        }
    }

    @MainActor
    private static func tallestScrollView(in root: UIView) -> UIScrollView? {
        var best = root as? UIScrollView
        for child in root.subviews {
            if let found = tallestScrollView(in: child), found.contentSize.height > (best?.contentSize.height ?? 0) { best = found }
        }
        return best
    }

    @MainActor
    static func seedIfRequested(context: ModelContext, planStore: PlanStore, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        let existing = (try? context.fetchCount(FetchDescriptor<CheckIn>())) ?? 0
        // Die Beispieltexte liegen im Verlauf: Bei einer anderen Sprache neu anlegen.
        let seeded = UserDefaults.standard.string(forKey: "formwerk.seedLanguage")
        guard existing == 0 || seeded != FormLanguage.effective else { return }
        if existing > 0 { CheckInStore.deleteEverything(in: context) }
        UserDefaults.standard.set(FormLanguage.effective, forKey: "formwerk.seedLanguage")
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -44, to: .now) ?? .now
        let year = calendar.component(.year, from: .now) - 29
        planStore.plan = BodyPlan.make(
            from: OnboardingAnswers(values: [
                "goal": "recomp", "sex": "male", "birthYear": String(year), "height": "181", "weight": "84.2",
                "experience": "intermediate", "trainingDays": "4", "focusWish": "shoulders,back",
                "rhythm": "2", "bodyFeel": "good", "numbers": "show"
            ]),
            now: start
        )
        // Drei Check-ins mit sichtbarer, realistischer Entwicklung.
        let steps: [(days: Int, low: Double, high: Double, shoulders: Double, chest: Double, arms: Double, core: Double, legs: Double, line: ExampleBody.Variation, weight: Double)] = [
            (-44, 19, 23, 5, 6, 5, 4, 6, .init(waist: 0.0055, arms: 0.008), 84.2),
            (-30, 18, 22, 5.5, 6, 5.5, 4.5, 6, .init(shoulders: 0.002, waist: 0.003, arms: -0.004, lean: 0.3), 83.0),
            (-2, 16, 20, 6.5, 6.5, 6, 5.5, 6.5, today, 81.1)
        ]
        for step in steps {
            let analysis = PhysiqueAnalysis(
                usable: true, issue: "none",
                bodyFat: BodyFatRange(low: step.low, high: step.high),
                confidence: "medium",
                summary: T("demo.summary"),
                regions: [
                    RegionRating(region: "shoulders", score: step.shoulders, comment: ""),
                    RegionRating(region: "chest", score: step.chest, comment: ""),
                    RegionRating(region: "arms", score: step.arms, comment: ""),
                    RegionRating(region: "core", score: step.core, comment: ""),
                    RegionRating(region: "legs", score: step.legs, comment: "")
                ],
                strengths: [T("demo.strength")],
                focus: [
                    FocusArea(region: "shoulders", why: T("demo.focus.shoulders"), exercises: [T("demo.ex.press"), T("demo.ex.lateral")]),
                    FocusArea(region: "core", why: T("demo.focus.core"), exercises: [T("demo.ex.plank"), T("demo.ex.legraise")])
                ],
                posture: "", changeVsPrevious: "",
                wellbeingFlag: false, note: ""
            )
            let date = calendar.date(byAdding: .day, value: step.days, to: .now) ?? .now
            let outline = BodyOutline.trace(ExampleBody.mask(variation: step.line))
            try? CheckInStore.add(images: [ExampleBody.picture(step.line)], date: date, outline: outline, analysis: analysis,
                                  weightKg: step.weight, in: context)
        }
        for (day, waist) in [(-43, 90.0), (-29, 87.5), (-2, 85.0)] {
            context.insert(BodyMeasure(date: calendar.date(byAdding: .day, value: day, to: .now) ?? .now, waistCm: waist))
        }
        for day in [-1, -3, -5, -8, -9, -11, -12, -15] {
            context.insert(Workout(date: calendar.date(byAdding: .day, value: day, to: .now) ?? .now, focus: ["shoulders"]))
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        badges.justUnlocked = nil
    }
}
