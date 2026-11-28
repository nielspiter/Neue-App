import SwiftUI
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (Startargumente, z. B. `-seedDemo YES -startTab progress`).
/// Im normalen Betrieb ohne Wirkung.
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    static func seedIfRequested(context: ModelContext, planStore: PlanStore, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        let existing = (try? context.fetchCount(FetchDescriptor<CheckIn>())) ?? 0
        guard existing == 0 else { return }
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -44, to: .now) ?? .now
        let year = calendar.component(.year, from: .now) - 29
        planStore.plan = BodyPlan.make(
            from: OnboardingAnswers(values: [
                "goal": "recomp", "sex": "male", "birthYear": String(year), "height": "181", "weight": "82",
                "experience": "intermediate", "trainingDays": "4", "focusWish": "shoulders,back",
                "rhythm": "2", "bodyFeel": "good", "numbers": "show"
            ]),
            now: start
        )
        // Drei Check-ins mit sichtbarer, realistischer Entwicklung.
        let steps: [(days: Int, low: Double, high: Double, shoulders: Double, chest: Double, arms: Double, core: Double, legs: Double, width: CGFloat, weight: Double)] = [
            (-44, 19, 23, 5, 6, 5, 4, 6, 0.0, 82.0),
            (-30, 18, 22, 5.5, 6, 5.5, 4.5, 6, 0.04, 81.4),
            (-2, 16, 20, 6.5, 6.5, 6, 5.5, 6.5, 0.1, 80.6)
        ]
        for (index, step) in steps.enumerated() {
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
                posture: "", changeVsPrevious: index > 0 ? T("demo.change") : "",
                wellbeingFlag: false, note: ""
            )
            let date = calendar.date(byAdding: .day, value: step.days, to: .now) ?? .now
            let photo = DemoArt.figure(shoulder: step.width).jpegData(compressionQuality: 0.8)
            context.insert(CheckIn(date: date, photo: photo, analysis: analysis, weightKg: step.weight))
        }
        for day in [-1, -3, -5, -8, -9, -11, -12, -15] {
            context.insert(Workout(date: calendar.date(byAdding: .day, value: day, to: .now) ?? .now, focus: ["shoulders"]))
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, plan: planStore.plan)
        badges.justUnlocked = nil
    }
}

/// Gezeichnete, neutrale Figur als Platzhalter-Foto für Bildschirmfotos (keine echten Körperbilder im Repo).
enum DemoArt {
    static func figure(shoulder extra: CGFloat, size: CGSize = CGSize(width: 600, height: 800)) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let cg = context.cgContext
            let colors = [UIColor(red: 0.06, green: 0.36, blue: 0.40, alpha: 1).cgColor,
                          UIColor(red: 0.16, green: 0.19, blue: 0.42, alpha: 1).cgColor] as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) {
                cg.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
            }
            UIColor.white.withAlphaComponent(0.85).setFill()
            let w = size.width, h = size.height
            let shoulderHalf = w * (0.22 + extra)
            let waistHalf = w * (0.15 - extra * 0.3)
            cg.fillEllipse(in: CGRect(x: w / 2 - w * 0.08, y: h * 0.08, width: w * 0.16, height: w * 0.19))
            let torso = UIBezierPath()
            torso.move(to: CGPoint(x: w / 2 - shoulderHalf, y: h * 0.27))
            torso.addLine(to: CGPoint(x: w / 2 + shoulderHalf, y: h * 0.27))
            torso.addLine(to: CGPoint(x: w / 2 + waistHalf, y: h * 0.55))
            torso.addLine(to: CGPoint(x: w / 2 - waistHalf, y: h * 0.55))
            torso.close()
            torso.fill()
            for side: CGFloat in [-1, 1] {
                let arm = UIBezierPath(roundedRect: CGRect(x: w / 2 + side * (shoulderHalf + w * 0.01) - (side < 0 ? w * 0.08 : 0),
                                                           y: h * 0.28, width: w * 0.08, height: h * 0.3), cornerRadius: w * 0.04)
                arm.fill()
                let leg = UIBezierPath(roundedRect: CGRect(x: w / 2 + (side < 0 ? -waistHalf : waistHalf - w * 0.12),
                                                           y: h * 0.56, width: w * 0.12, height: h * 0.38), cornerRadius: w * 0.05)
                leg.fill()
            }
        }
    }
}
