import SwiftUI
import SwiftData
import PhotoCore

/// Text zu einem zusammengesetzten Schlüssel (z. B. Beispiel-Fehler je Kennung).
func localized(_ key: String) -> String {
    T(key)
}

/// Nur für automatische Bildschirmfotos in der CI (Startargumente, z. B. `-seedDemo YES -startTab progress`).
/// Im normalen Betrieb ohne Wirkung.
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }
    /// Einzelne Ansicht für Bildschirmfotos (`-shotView notjudge|figure|pain|timer`).
    static var shotView: String? { UserDefaults.standard.string(forKey: "shotView") }
    /// Belegfoto eines Bildschirms, der sonst nur über mehrere Tipps erreichbar ist (`-shotScreen stats|measures|lifts|
    /// liftpage:<übung>[:overview|history|technique|records]|finish|summary|settings|faults|calendar|language`).
    static var shotScreen: String? { UserDefaults.standard.string(forKey: "shotScreen") }
    /// Video-Bericht mit Beispielwerten statt eines echten Videos (`-shotVideo deviation|clean|unrecognised`).
    static var shotVideo: String? { UserDefaults.standard.string(forKey: "shotVideo") }
    /// Laufendes Training mit laufender Pausen-Uhr (`-shotWorkout YES -shotRest YES`).
    static var shotRest: Bool { UserDefaults.standard.bool(forKey: "shotRest") }
    /// Filter der Übungs-Liste (`-shotScreen lifts -shotFilter chest:barbell`), Muskel und Gerät wie im Code benannt.
    static var shotFilter: (muscle: MuscleGroup?, equipment: Equipment?) {
        let parts = (UserDefaults.standard.string(forKey: "shotFilter") ?? "").split(separator: ":").map(String.init)
        let muscle = parts.first.flatMap(MuscleGroup.init(rawValue:))
        let equipment = parts.count > 1 ? Equipment(rawValue: parts[1]) : nil
        return (muscle, equipment)
    }

    /// Für das Foto der Fehlerbilder-Seite nach einem Video (`-shotScreen faults`): eine Video-Aufnahme der Kniebeuge
    /// mit einer geschätzten Abweichung, wie sie `VideoReportView` speichert. Nur einmal angelegt.
    static func addDemoVideoCheck(context: ModelContext) {
        let all = (try? context.fetch(FetchDescriptor<TechniqueCheck>())) ?? []
        // Schon vorhanden (z. B. aus den Video-Beispieldaten von `seedIfRequested`): nichts doppelt anlegen.
        guard !all.contains(where: { $0.source == VideoHonesty.videoSource && Calendar.current.isDateInToday($0.date) }) else { return }
        context.insert(demoVideoCheck(.squat, date: .now, angles: [(.knee, 118)], hits: (2, 3)))
        try? context.save()
    }

    /// Beispiel-Aufnahme aus dem Video, so gespeichert wie in `VideoReportView.save`: Quelle „video“, Sicherheit „geschätzt“,
    /// Abweichungen nur aus Winkeln außerhalb des Zielbereichs (wie `MotionRules.findings`).
    static func demoVideoCheck(_ exercise: Exercise, date: Date, angles: [(Joint, Double)], hits: (inside: Int, total: Int)) -> TechniqueCheck {
        var faults: [TechniqueFault] = []
        for (joint, degrees) in angles {
            guard let check = exercise.check(for: joint) else { continue }
            let status = check.status(for: degrees)
            guard status != .ok else { continue }
            let above = degrees > check.target.upperBound
            let range = TechniqueMath.displayRange(degrees)
            faults.append(TechniqueFault(
                code: "angle_\(joint.rawValue)_\(above ? "high" : "low")",
                title: T(above ? "video.finding.high" : "video.finding.low", joint.title),
                severity: status == .fix ? "medium" : "low", bodyPart: "",
                why: T("video.finding.d", range.low, range.high, Int(check.target.lowerBound), Int(min(check.target.upperBound, 180))),
                cue: "", drill: "", confidence: VideoHonesty.estimateConfidence))
        }
        let analysis = TechniqueAnalysis(
            usable: true, issue: "none", exercise: exercise.rawValue, view: "side", phase: "video",
            confidence: VideoHonesty.estimateConfidence, summary: T("video.summary"),
            angles: angles.map { AngleReading(joint: $0.0.rawValue, degrees: $0.1, comment: "") },
            faults: faults, strengths: [], mainCue: "", changeVsPrevious: "", painFlag: false, safetyNote: ""
        )
        let pose = DemoArt.pose(for: exercise)
        let check = TechniqueCheck(date: date, exercise: exercise.rawValue, photo: DemoArt.image(pose: pose).jpegData(compressionQuality: 0.8),
                                   analysis: analysis, pose: pose, poseAspect: DemoArt.aspect, hits: hits)
        check.source = VideoHonesty.videoSource
        return check
    }

    /// `freshPlan`: Plan-Seite direkt nach dem Fragebogen, der Plan beginnt heute (sonst vor knapp zwei Wochen).
    static func seedIfRequested(context: ModelContext, planStore: PlanStore, badges: BadgeStore, freshPlan: Bool = false) {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        DemoLog.seed(context: context)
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

        // Version 1.0 ohne KI-Foto-Prüfung (`Features`): Beispieldaten nur aus dem Video, damit kein Belegfoto eine
        // Foto-Prüfung oder „Sicher gesehen“ zeigt (Freigabe-Befunde V1 und Nr. 37, vierte Runde).
        if !Features.aiPhotoCheck {
            let videoEntries: [(exercise: Exercise, days: Int, angles: [(Joint, Double)], inside: Int, total: Int)] = [
                (.squat, -12, [(.knee, 118), (.hip, 96), (.trunkLean, 58)], 1, 3),
                (.squat, -6, [(.knee, 108), (.hip, 88), (.trunkLean, 44)], 2, 3),
                (.squat, -1, [(.knee, 86), (.hip, 80), (.trunkLean, 35)], 3, 3),
                (.pushup, -11, [(.elbow, 118), (.bodyLine, 150)], 0, 2),
                (.pushup, -3, [(.elbow, 112), (.bodyLine, 172)], 1, 2),
                (.plank, -8, [(.bodyLine, 158), (.shoulder, 90)], 1, 2)
            ]
            for entry in videoEntries {
                let date = calendar.date(byAdding: .day, value: entry.days, to: .now) ?? .now
                context.insert(demoVideoCheck(entry.exercise, date: date, angles: entry.angles, hits: (entry.inside, entry.total)))
            }
            let videoDrills: [(Int, String, String)] = [
                (-12, "squat", "angle_knee_high"), (-10, "pushup", "angle_elbow_high"), (-9, "squat", "angle_knee_high"),
                (-7, "pushup", "angle_body_line_low"), (-5, "squat", "angle_knee_high"), (-4, "pushup", "angle_elbow_high"),
                (0, "pushup", "angle_elbow_high")
            ]
            for (day, exercise, code) in videoDrills {
                context.insert(DrillLog(date: calendar.date(byAdding: .day, value: day, to: .now) ?? .now, exercise: exercise, faultCode: code))
            }
        } else {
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

    /// Beispielbild im Stil eines Fotos (Wand, Boden, Person in Sportkleidung), damit die Strichfigur
    /// sichtbar über einem „eigenen Foto“ liegt. Gezeichnet, keine echte Person.
    static func image(pose: BodyPose) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let cg = context.cgContext
            let w = size.width, h = size.height
            func point(_ p: PosePoint) -> CGPoint { CGPoint(x: p.x * w, y: p.y * h) }
            let floorY = max(pose.ankle?.y ?? 0.86, pose.wrist?.y ?? 0) * h + 18
            // Kühles, einfarbiges Studio: Wand und Boden ohne Verlauf
            UIColor(red: 0.89, green: 0.91, blue: 0.93, alpha: 1).setFill()
            cg.fill(CGRect(x: 0, y: 0, width: w, height: floorY))
            UIColor(red: 0.78, green: 0.81, blue: 0.84, alpha: 1).setFill()
            cg.fill(CGRect(x: 0, y: floorY, width: w, height: h - floorY))
            // Schatten unter der Person
            UIColor.black.withAlphaComponent(0.18).setFill()
            let footX = (pose.ankle?.x ?? 0.5) * w
            cg.fillEllipse(in: CGRect(x: footX - 120, y: floorY - 10, width: 240, height: 22))
            // Person: Hose dunkel, Shirt farbig, Haut an Unterarm und Kopf
            cg.setLineCap(.round)
            cg.setLineJoin(.round)
            func limb(_ a: PosePoint?, _ b: PosePoint?, _ color: UIColor, _ width: CGFloat) {
                guard let a, let b else { return }
                cg.setStrokeColor(color.cgColor)
                cg.setLineWidth(width)
                cg.move(to: point(a))
                cg.addLine(to: point(b))
                cg.strokePath()
            }
            let pants = UIColor(red: 0.16, green: 0.18, blue: 0.24, alpha: 1)
            let shirt = UIColor(red: 0.20, green: 0.42, blue: 0.62, alpha: 1)
            let skin = UIColor(red: 0.87, green: 0.69, blue: 0.56, alpha: 1)
            limb(pose.knee, pose.ankle, pants, 50)
            limb(pose.hip, pose.knee, pants, 62)
            limb(pose.shoulder, pose.hip, shirt, 78)
            limb(pose.shoulder, pose.elbow, shirt, 40)
            limb(pose.elbow, pose.wrist, skin, 32)
            if let ankle = pose.ankle {
                let c = point(ankle)
                UIColor(white: 0.95, alpha: 1).setFill()
                cg.fill(CGRect(x: c.x - 22, y: c.y - 8, width: 66, height: 26))
            }
            if let head = pose.head {
                let c = point(head)
                skin.setFill()
                cg.fillEllipse(in: CGRect(x: c.x - 38, y: c.y - 40, width: 76, height: 82))
                UIColor(red: 0.30, green: 0.20, blue: 0.14, alpha: 1).setFill()
                cg.fillEllipse(in: CGRect(x: c.x - 40, y: c.y - 44, width: 80, height: 44))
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
                Color(white: 0.24)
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

/// Video-Bericht für Bildschirmfotos (`-shotVideo`): gerechnete Beispielwerte einer Kniebeuge über zwei Wiederholungen,
/// kein echtes Video, keine Person. Ausgewertet wird mit denselben Regeln wie echte Videos (`MotionRules`).
enum DemoVideo {
    static func phase(_ kind: String) -> VideoReportView.Phase {
        if kind == "unrecognised" { return .failed(.tooFewFrames) }
        let deviation = kind != "clean"
        // Tiefster Punkt: mit Abweichung Knie 118° (über dem Ziel 50–100°) und Oberkörper 58° (knapp über 15–50°),
        // ohne Abweichung alle Winkel im Zielbereich.
        let bottoms: [Double] = deviation ? [120, 118] : [88, 86]
        let hipBottom: Double = deviation ? 96 : 80
        let trunkBottom: Double = deviation ? 58 : 35
        let top: Double = 168
        var knees: [Double] = [top]
        for bottom in bottoms {
            knees += [150, 132, bottom + 8, bottom, bottom + 10, 135, 155, top]
        }
        let lowest = bottoms.min() ?? top
        let samples: [FrameSample] = knees.enumerated().map { index, knee in
            let depth = max(0, min(1, (top - knee) / max(top - lowest, 1)))
            return FrameSample(time: Double(index) * 0.25, pose: pose(depth: depth), angles: [
                .knee: knee,
                .hip: 172 - depth * (172 - hipBottom),
                .trunkLean: 8 + depth * (trunkBottom - 8)
            ])
        }
        let key = samples.min { ($0.angles[.knee] ?? top) < ($1.angles[.knee] ?? top) } ?? samples[0]
        return .done(VideoAnalyzer.Output(samples: samples, keySample: key, keyImage: DemoArt.image(pose: key.pose),
                                          aspect: DemoArt.aspect, startSample: nil, startImage: nil))
    }
}

extension DemoVideo {
    /// Zwischenstand der Beispiel-Figur: 0 = stehend, 1 = tiefster Punkt. So hat der gezeichnete Hüft-Weg eine echte Form.
    static func pose(depth: Double) -> BodyPose {
        let low = DemoArt.pose(for: .squat)
        func p(_ x: Double, _ y: Double) -> PosePoint { PosePoint(x: x, y: y) }
        let top = BodyPose(head: p(0.50, 0.10), shoulder: p(0.49, 0.20), elbow: p(0.56, 0.30), wrist: p(0.66, 0.30),
                           hip: p(0.48, 0.45), knee: p(0.51, 0.65), ankle: p(0.52, 0.86))
        func mix(_ a: PosePoint?, _ b: PosePoint?, bow: Double = 0) -> PosePoint? {
            guard let a, let b else { return nil }
            // Die Hüfte wandert beim Absenken in einem leichten Bogen nach hinten.
            let bend = bow * depth * (1 - depth)
            return PosePoint(x: a.x + (b.x - a.x) * depth - bend, y: a.y + (b.y - a.y) * depth)
        }
        return BodyPose(head: mix(top.head, low.head), shoulder: mix(top.shoulder, low.shoulder), elbow: mix(top.elbow, low.elbow),
                        wrist: mix(top.wrist, low.wrist), hip: mix(top.hip, low.hip, bow: 0.12), knee: mix(top.knee, low.knee),
                        ankle: mix(top.ankle, low.ankle))
    }
}

/// Bildschirme für Belegfotos (`-shotScreen`), über die Hauptansicht gelegt. Im normalen Betrieb nie gezeigt.
struct ScreenshotScreen: View {
    let kind: String
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]

    var body: some View {
        ZStack {
            Color(uiColor: .systemBackground).ignoresSafeArea()
            content
        }
    }

    private var parts: [String] { kind.split(separator: ":").map(String.init) }

    @ViewBuilder
    private var content: some View {
        switch parts.first ?? "" {
        case "stats":
            NavigationStack { StatsScreen() }
        case "measures":
            NavigationStack { MeasuresScreen() }
        case "lifts":
            LiftPickerSheet(initialMuscle: ScreenshotSupport.shotFilter.muscle,
                            initialEquipment: ScreenshotSupport.shotFilter.equipment) { _ in }
        case "liftpage":
            NavigationStack {
                LiftDetailView(liftID: parts.count > 1 ? parts[1] : "squat",
                               startPage: parts.count > 2 ? LiftDetailView.Page(rawValue: parts[2]) : nil)
            }
        case "finish":
            FinishWorkoutSheet(onSave: { _, _, _ in })
        case "summary":
            if let latest = workouts.first {
                WorkoutSummaryView(workoutID: latest.id, onClose: {})
            }
        case "settings":
            ProfileScreen()
        case "history":
            NavigationStack { if let latest = workouts.first { WorkoutDetailView(workout: latest) } }
        case "edit":
            if let latest = workouts.first { WorkoutEditor(workout: latest) }
        case "calendar":
            NavigationStack { CalendarScreen() }
        case "language":
            NavigationStack { LanguageScreen() }
        case "backup":
            NavigationStack { BackupScreen() }
        case "faults":
            FaultsView(onCheck: { _ in })
        default:
            EmptyView()
        }
    }
}
