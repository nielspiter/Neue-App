import SwiftUI
import SwiftData
import PhotoCore

/// Text zu einem zusammengesetzten Schlüssel (z. B. Beispiel-Fehler je Kennung).
func localized(_ key: String) -> String {
    NSLocalizedString(key, comment: "")
}

/// Nur für automatische Bildschirmfotos in der CI (Startargumente, z. B. `-seedDemo YES -startTab progress`).
/// Im normalen Betrieb ohne Wirkung.
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    /// Einzelne Ansicht für Bildschirmfotos (`-shotView notjudge|figure|pain|timer`).
    static var shotView: String? { UserDefaults.standard.string(forKey: "shotView") }

    /// `freshPlan`: Plan-Seite direkt nach dem Fragebogen, der Plan beginnt heute (sonst vor knapp zwei Wochen).
    static func seedIfRequested(context: ModelContext, planStore: PlanStore, badges: BadgeStore, freshPlan: Bool = false) {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        let existing = (try? context.fetchCount(FetchDescriptor<TechniqueCheck>())) ?? 0
        guard existing == 0 else { return }
        let calendar = Calendar.current
        // Plan vor knapp zwei Wochen begonnen, läuft also noch gut zwei Wochen; alle Aufnahmen liegen darin.
        let start = freshPlan ? Date.now : (calendar.date(byAdding: .day, value: -13, to: .now) ?? .now)
        let year = calendar.component(.year, from: .now) - 31
        planStore.plan = TechniquePlan.make(
            from: OnboardingAnswers(values: [
                "goal": "strength", "birthYear": String(year), "experience": "intermediate", "equipment": "both",
                "exercises": "squat,pushup,plank", "sessions": "3", "pain": "no"
            ]),
            now: start
        )

        let entries: [(exercise: Exercise, days: Int, faults: [(String, String)], inside: Int, total: Int)] = [
            (.squat, -12, [("knees_cave_in", "high"), ("heels_lift", "medium"), ("not_deep_enough", "low")], 1, 3),
            (.squat, -6, [("knees_cave_in", "medium"), ("heels_lift", "low")], 2, 3),
            (.squat, -1, [("knees_cave_in", "low")], 3, 3),
            (.pushup, -11, [("hips_sag", "high"), ("elbows_flare", "medium")], 1, 2),
            (.pushup, -3, [("elbows_flare", "medium")], 2, 2),
            (.plank, -8, [("head_drops", "low")], 2, 2)
        ]
        for entry in entries {
            let analysis = DemoData.analysis(exercise: entry.exercise, faults: entry.faults)
            let date = calendar.date(byAdding: .day, value: entry.days, to: .now) ?? .now
            let pose = DemoArt.pose(for: entry.exercise)
            let photo = DemoArt.image(pose: pose).jpegData(compressionQuality: 0.8)
            context.insert(TechniqueCheck(date: date, exercise: entry.exercise.rawValue, photo: photo, analysis: analysis,
                                          pose: pose, poseAspect: DemoArt.aspect, hits: (entry.inside, entry.total)))
        }
        let drillDays: [(Int, String, String)] = [
            (-12, "squat", "knees_cave_in"), (-11, "squat", "heels_lift"), (-10, "pushup", "hips_sag"),
            (-9, "squat", "knees_cave_in"), (-7, "pushup", "hips_sag"), (-5, "squat", "knees_cave_in"),
            (-4, "pushup", "elbows_flare"), (-2, "squat", "knees_cave_in"), (0, "pushup", "elbows_flare")
        ]
        for (day, exercise, code) in drillDays {
            context.insert(DrillLog(date: calendar.date(byAdding: .day, value: day, to: .now) ?? .now, exercise: exercise, faultCode: code))
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        badges.justUnlocked = nil
    }
}

/// Beispiel-Auswertungen für die Bildschirmfotos.
enum DemoData {
    static func analysis(exercise: Exercise, faults: [(String, String)]) -> TechniqueAnalysis {
        TechniqueAnalysis(
            usable: true, issue: "none", exercise: exercise.rawValue, view: "side", phase: exercise == .plank ? "hold" : "bottom",
            confidence: "medium", summary: T("demo.summary"),
            angles: [], faults: faults.map { fault($0) }, strengths: [T("demo.strength")],
            mainCue: faults.first.map { localized("demo.f.\($0.0).cue") } ?? "",
            changeVsPrevious: "", painFlag: false, safetyNote: ""
        )
    }

    static func fault(_ item: (String, String)) -> TechniqueFault {
        let (code, severity) = item
        return TechniqueFault(
            code: code,
            title: localized("demo.f.\(code).title"),
            severity: severity,
            bodyPart: "",
            why: localized("demo.f.\(code).why"),
            cue: localized("demo.f.\(code).cue"),
            drill: localized("demo.f.\(code).drill"),
            confidence: severity == "low" ? "medium" : "high"
        )
    }
}

/// Gezeichnete Linien-Figur als Platzhalter-Foto (keine echten Personenfotos im Repo).
enum DemoArt {
    static let size = CGSize(width: 600, height: 800)
    static var aspect: Double { Double(size.width / size.height) }

    static func pose(for exercise: Exercise) -> BodyPose {
        func p(_ x: Double, _ y: Double) -> PosePoint { PosePoint(x: x, y: y) }
        switch exercise {
        case .pushup:
            return BodyPose(head: p(0.82, 0.60), shoulder: p(0.72, 0.63), elbow: p(0.64, 0.72), wrist: p(0.72, 0.80),
                            hip: p(0.44, 0.665), knee: p(0.28, 0.69), ankle: p(0.12, 0.72))
        case .plank:
            return BodyPose(head: p(0.82, 0.62), shoulder: p(0.72, 0.65), elbow: p(0.72, 0.79), wrist: p(0.86, 0.79),
                            hip: p(0.44, 0.67), knee: p(0.28, 0.70), ankle: p(0.12, 0.73))
        case .deadlift:
            return BodyPose(head: p(0.66, 0.36), shoulder: p(0.58, 0.40), elbow: p(0.58, 0.52), wrist: p(0.58, 0.64),
                            hip: p(0.34, 0.56), knee: p(0.56, 0.70), ankle: p(0.50, 0.86))
        case .lunge:
            return BodyPose(head: p(0.46, 0.20), shoulder: p(0.45, 0.30), elbow: p(0.45, 0.42), wrist: p(0.46, 0.52),
                            hip: p(0.44, 0.54), knee: p(0.62, 0.56), ankle: p(0.62, 0.84))
        case .overheadPress:
            return BodyPose(head: p(0.54, 0.27), shoulder: p(0.50, 0.36), elbow: p(0.52, 0.22), wrist: p(0.53, 0.10),
                            hip: p(0.49, 0.58), knee: p(0.49, 0.72), ankle: p(0.49, 0.88))
        case .squat:
            return BodyPose(head: p(0.50, 0.22), shoulder: p(0.46, 0.32), elbow: p(0.62, 0.40), wrist: p(0.76, 0.40),
                            hip: p(0.32, 0.58), knee: p(0.60, 0.62), ankle: p(0.52, 0.86))
        }
    }

    static func image(pose: BodyPose) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let cg = context.cgContext
            let colors = [UIColor(red: 0.29, green: 0.11, blue: 0.40, alpha: 1).cgColor,
                          UIColor(red: 0.12, green: 0.09, blue: 0.25, alpha: 1).cgColor] as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) {
                cg.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
            }
            let w = size.width, h = size.height
            func point(_ p: PosePoint) -> CGPoint { CGPoint(x: p.x * w, y: p.y * h) }
            // Boden
            UIColor.white.withAlphaComponent(0.25).setFill()
            let floorY = max(pose.ankle?.y ?? 0.86, pose.wrist?.y ?? 0) * h + 14
            cg.fill(CGRect(x: w * 0.06, y: floorY, width: w * 0.88, height: 6))
            // Glieder
            cg.setStrokeColor(UIColor.white.withAlphaComponent(0.88).cgColor)
            cg.setLineWidth(34)
            cg.setLineCap(.round)
            for (a, b) in pose.bones where a != pose.head {
                cg.move(to: point(a))
                cg.addLine(to: point(b))
            }
            cg.strokePath()
            UIColor.white.withAlphaComponent(0.88).setFill()
            if let head = pose.head {
                let c = point(head)
                cg.fillEllipse(in: CGRect(x: c.x - 36, y: c.y - 36, width: 72, height: 72))
            }
        }
    }
}

/// Ansichten, die im normalen Ablauf eine echte Kamera oder ein bestimmtes KI-Ergebnis bräuchten,
/// für die Bildschirmfotos mit Beispieldaten (kein Netz, keine KI).
struct ScreenshotPreview: View {
    let kind: String
    @State private var timer = TimerCameraModel(mode: .photo)

    var body: some View {
        switch kind {
        case "timer":
            ZStack {
                LinearGradient(colors: [Color(white: 0.32), Color(white: 0.18)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                TimerOverlay(model: timer, exercise: .squat)
            }
        default:
            TechniqueResultView(images: [DemoArt.image(pose: DemoArt.pose(for: .squat))], analysis: analysis, chosen: .squat,
                                isDemo: true, onDone: {}, onRetake: {}, startsWithFigureOnly: kind == "figure")
        }
    }

    private var analysis: TechniqueAnalysis {
        var result = DemoData.analysis(exercise: .squat, faults: [("knees_cave_in", "high"), ("heels_lift", "low")])
        result.confidence = "high"
        switch kind {
        case "notjudge":
            result.usable = false
            result.issue = "loose_clothing"
            result.faults = []
        case "pain":
            result.painFlag = true
            result.safetyNote = T("pain.result")
        default:
            break
        }
        return result
    }
}
