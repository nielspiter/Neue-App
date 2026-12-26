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

    /// Im Verlauf liegen die Fotos der Beispielperson (`-seedDemo YES`): Dann steht „Beispielperson“ darunter.
    static var showsExamples: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }

    /// Leerer Raum anstelle des Kamerabilds.
    static let room: UIImage = ExampleBody.room()
    /// Das „gerade gemachte“ Foto: die Beispielperson heute, dazu ihre Linie.
    static let livePicture: UIImage = ExampleCheckIn.now.picture?.image ?? room
    static let liveOutline: BodyOutline? = ExampleCheckIn.now.picture?.outline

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
        // Die Beispieltexte liegen im Verlauf: Bei einer anderen Sprache, einer neuen Fassung der Beispiele oder an einem
        // anderen Tag neu anlegen, statt alte Einträge stehen zu lassen.
        let mark = "v4 \(FormLanguage.effective) \(Calendar.current.startOfDay(for: .now).timeIntervalSince1970)"
        let seeded = UserDefaults.standard.string(forKey: "formwerk.seed")
        guard existing != 3 || seeded != mark else { return }
        CheckInStore.deleteEverything(in: context)
        UserDefaults.standard.set(mark, forKey: "formwerk.seed")
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -44, to: .now) ?? .now
        let year = calendar.component(.year, from: .now) - 45
        planStore.plan = BodyPlan.make(
            from: OnboardingAnswers(values: [
                "goal": "recomp", "sex": "male", "birthYear": String(year), "height": "181", "weight": "92.4",
                "experience": "intermediate", "trainingDays": "4", "focusWish": "shoulders,back",
                "rhythm": "2", "bodyFeel": "good", "numbers": "show"
            ]),
            now: start
        )
        // Drei Fotos derselben Person: das zweite gleicht dem ersten und ist ohne KI gespeichert, beim dritten ist die Taille 3 % schmaler.
        // Die Schultern sind auf den Fotos 1,8 % breiter, das liegt unter der Messgrenze und heißt überall „gleich“.
        struct Step {
            let days: Int
            let photo: ExampleCheckIn
            let weight: Double
            var low = 0.0, high = 0.0
            /// Schultern, Brust, Arme, Rumpf, Beine. Leer = ohne KI.
            var scores: [Double] = []
        }
        let steps = [
            Step(days: -44, photo: .first, weight: 92.4, low: 26, high: 30, scores: [3.5, 6.5, 6, 2.5, 7.5]),
            Step(days: -30, photo: .first, weight: 0),
            Step(days: -2, photo: .now, weight: 90.6, low: 25, high: 29, scores: [3.5, 6.5, 6, 3.5, 7.5])
        ]
        for step in steps {
            let regions = zip(["shoulders", "chest", "arms", "core", "legs"], step.scores).map { RegionRating(region: $0, score: $1, comment: "") }
            let analysis = regions.isEmpty ? nil : PhysiqueAnalysis(
                usable: true, issue: "none",
                bodyFat: BodyFatRange(low: step.low, high: step.high),
                confidence: "medium",
                summary: T("demo.summary"),
                regions: regions,
                strengths: [T("demo.strength")],
                focus: [
                    FocusArea(region: "shoulders", why: T("demo.focus.shoulders"), exercises: [T("demo.ex.lateral"), T("demo.ex.press")]),
                    FocusArea(region: "core", why: T("demo.focus.core"), exercises: [T("demo.ex.plank"), T("demo.ex.legraise")])
                ],
                posture: "", changeVsPrevious: "",
                wellbeingFlag: false, note: ""
            )
            let date = calendar.date(byAdding: .day, value: step.days, to: .now) ?? .now
            guard let picture = step.photo.picture else { continue }
            try? CheckInStore.add(images: [picture.image], date: date, outline: picture.outline, analysis: analysis,
                                  weightKg: step.weight, in: context)
        }
        for (day, waist) in [(-43, 101.0), (-29, 100.5), (-2, 98.0)] {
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
