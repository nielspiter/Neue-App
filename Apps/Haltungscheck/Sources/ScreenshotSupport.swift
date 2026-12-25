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
    /// Belegfoto eines Bildschirms, der sonst nur über mehrere Tipps erreichbar ist (`-shotScreen stats|measures|lifts|liftlist|
    /// liftpage:<übung>[:overview|history|technique|records]|finish|summary|settings|faults|calendar|language`).
    static var shotScreen: String? { UserDefaults.standard.string(forKey: "shotScreen") }
    /// Video-Bericht mit Beispielwerten statt eines echten Videos (`-shotVideo deviation|clean|unrecognised`).
    static var shotVideo: String? { UserDefaults.standard.string(forKey: "shotVideo") }
    /// Laufendes Training mit laufender Pausen-Uhr (`-shotWorkout YES -shotRest YES`).
    static var shotRest: Bool { UserDefaults.standard.bool(forKey: "shotRest") }
    /// Beispiel-Tagebuch mit dem Training von heute (`-shotToday YES`); ohne Angabe steht es noch bevor.
    static var shotToday: Bool { UserDefaults.standard.bool(forKey: "shotToday") }
    /// Leere Seiten vor dem ersten Training (`-shotEmpty YES`).
    static var shotEmpty: Bool { UserDefaults.standard.bool(forKey: "shotEmpty") }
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
        context.insert(demoVideoCheck(.squat, date: .now, angles: [(.knee, 110), (.hip, 95), (.trunkLean, 40)], hits: (2, 3)))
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
        // Nur die Kniebeuge zeigt die Abweichung auch im Bild; die Werte kommen dann aus derselben Haltung.
        let knee = angles.first { $0.0 == .knee }?.1
        let figure = exercise == .squat ? BodyFigure.squat(kneeAngle: knee ?? 95) : BodyFigure.standard(exercise)
        let check = TechniqueCheck(date: date, exercise: exercise.rawValue,
                                   photo: DemoArt.image(figure: figure).jpegData(compressionQuality: 0.85),
                                   analysis: analysis, pose: DemoArt.pose(figure), poseAspect: DemoArt.aspect, hits: hits)
        check.source = VideoHonesty.videoSource
        return check
    }

    private static var seeded = false

    /// `freshPlan`: Plan-Seite direkt nach dem Fragebogen, der Plan beginnt heute (sonst vor knapp zwei Wochen).
    static func seedIfRequested(context: ModelContext, planStore: PlanStore, badges: BadgeStore, freshPlan: Bool = false) {
        guard UserDefaults.standard.bool(forKey: "seedDemo"), !seeded else { return }
        // Je Start genau einmal, dann aber immer von vorn: Kein Foto zeigt Reste eines früheren.
        seeded = true
        DemoLog.seed(context: context, withToday: shotToday, empty: shotEmpty,
                     plans: UserDefaults.standard.bool(forKey: "showPaywall") ? FreeLimits.routines : 2)
        try? context.delete(model: TechniqueCheck.self)
        try? context.delete(model: DrillLog.self)
        guard !shotEmpty else {
            try? context.save()
            return
        }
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
                (.squat, -13, [(.knee, 125), (.hip, 110), (.trunkLean, 40)], 1, 3),
                (.squat, -6, [(.knee, 110), (.hip, 95), (.trunkLean, 40)], 2, 3)
            ]
            for entry in videoEntries {
                let date = calendar.date(byAdding: .day, value: entry.days, to: .now) ?? .now
                context.insert(demoVideoCheck(entry.exercise, date: date, angles: entry.angles, hits: (entry.inside, entry.total)))
            }
            let videoDrills: [(Int, String, String)] = [
                (-13, "squat", "angle_knee_high"), (-9, "squat", "angle_knee_high"), (-2, "squat", "angle_knee_high")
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
                let photo = DemoArt.image(figure: .standard(entry.exercise)).jpegData(compressionQuality: 0.8)
                context.insert(TechniqueCheck(date: date, exercise: entry.exercise.rawValue, photo: photo, analysis: analysis,
                                              pose: DemoArt.pose(for: entry.exercise), poseAspect: DemoArt.aspect, hits: (entry.inside, entry.total)))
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

/// Gezeichnete Figur (`BodyFigure`) als Beispiel statt eines Fotos: keine echten Personenfotos im Repo.
enum DemoArt {
    static let size = CGSize(width: 600, height: 800)
    static var aspect: Double { Double(size.width / size.height) }
    /// Platz der Figur im Bild; darunter bleibt Boden, darüber genug Luft, damit der Kopf nicht am Rand klebt.
    private static let area = CGRect(x: 46, y: 80, width: 508, height: 690)
    /// Höhe des Bodens als Anteil der Bildhöhe.
    static var floor: CGFloat { area.maxY / size.height }

    static func pose(_ figure: BodyFigure) -> BodyPose { figure.pose(in: area, of: size) }

    static func pose(for exercise: Exercise) -> BodyPose { pose(.standard(exercise)) }

    /// Figur auf dem Ruhegrund, in den Farben der gerade gewählten Ansicht (hell oder dunkel).
    /// Ohne eigenen Boden, wenn die Ansicht ihn über die ganze Breite zeichnet.
    static func image(figure: BodyFigure, showsFloor: Bool = true) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let cg = context.cgContext
            UIColor(Brand.calm).setFill()
            cg.fill(CGRect(origin: .zero, size: size))
            if showsFloor {
                UIColor(Brand.oldArc).setFill()
                cg.fill(CGRect(x: 0, y: area.maxY, width: size.width, height: 5))
            }
            let isDark = UITraitCollection.current.userInterfaceStyle == .dark
            let plate = (isDark ? LoadColors.dark : LoadColors.light).plate
            for part in figure.parts(figure.frame(in: area)) {
                let paint = part.paint(in: area, plate: plate)
                let colors = paint.gradient.stops.map { UIColor($0.color).cgColor }
                guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray,
                                                locations: paint.gradient.stops.map(\.location)) else { continue }
                cg.saveGState()
                cg.addPath(part.path.cgPath)
                if let line = part.line {
                    cg.setLineWidth(line)
                    cg.replacePathWithStrokedPath()
                }
                cg.clip()
                cg.drawLinearGradient(gradient, start: CGPoint(x: 0, y: paint.top), end: CGPoint(x: 0, y: paint.bottom),
                                      options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
                cg.restoreGState()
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
            TechniqueResultView(images: [DemoArt.image(figure: .standard(.squat))], analysis: analysis, chosen: .squat,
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
        // Tiefster Punkt: mit Abweichung Knie 110° (über dem Ziel 50 bis 100°), sonst 90° und alles im Zielbereich.
        // Alle Winkel stammen aus der gezeichneten Haltung, damit Bild und Zahlen dasselbe sagen.
        let lowest: Double = kind == "clean" ? 90 : 110
        let depths: [Double] = [0, 0.3, 0.6, 0.9, 1, 0.85, 0.5, 0.2, 0, 0.3, 0.6, 0.9, 0.98, 0.85, 0.5, 0.2, 0]
        let samples: [FrameSample] = depths.enumerated().map { index, depth in
            let pose = DemoArt.pose(figure(depth: depth, lowest: lowest))
            return FrameSample(time: Double(index) * 0.25, pose: pose, angles: AngleMath.measure(pose, aspect: DemoArt.aspect))
        }
        let key = samples[4]
        return .done(VideoAnalyzer.Output(samples: samples, keySample: key,
                                          keyImage: DemoArt.image(figure: figure(depth: 1, lowest: lowest), showsFloor: false),
                                          aspect: DemoArt.aspect, startSample: samples[0],
                                          startImage: DemoArt.image(figure: figure(depth: 0, lowest: lowest))))
    }

    /// Zwischenstand der Kniebeuge: 0 = stehend, 1 = tiefster Punkt.
    static func figure(depth: Double, lowest: Double) -> BodyFigure {
        BodyFigure.squat(kneeAngle: 174 + (lowest - 174) * depth, shank: 86 - 21 * depth, trunk: 84 - 34 * depth)
    }
}

/// Bildschirme für Belegfotos (`-shotScreen`), über die Hauptansicht gelegt. Im normalen Betrieb nie gezeigt.
struct ScreenshotScreen: View {
    /// Unterseiten so öffnen wie in der App, mit Pfeil zurück; als erste Seite fehlte die Leiste, und der Titel stünde zu hoch.
    private struct Pushed<Page: View>: View {
        @ViewBuilder let page: () -> Page
        @State private var path = ["page"]

        var body: some View {
            NavigationStack(path: $path) {
                Color.clear.navigationDestination(for: String.self) { _ in page() }
            }
        }
    }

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
            Pushed { StatsScreen() }
        case "measures":
            Pushed { MeasuresScreen() }
        case "lifts":
            LiftPickerSheet(initialMuscle: ScreenshotSupport.shotFilter.muscle,
                            initialEquipment: ScreenshotSupport.shotFilter.equipment) { _ in }
        case "liftlist":
            Pushed { LiftsListScreen() }
        case "liftpage":
            Pushed {
                LiftDetailView(liftID: parts.count > 1 ? parts[1] : "squat",
                               startPage: parts.count > 2 ? LiftDetailView.Page(rawValue: parts[2]) : nil)
            }
        case "finish":
            FinishWorkoutSheet(onSave: { _, _, _ in }, startFeeling: 2)
        case "summary":
            if let latest = workouts.first {
                WorkoutSummaryView(workoutID: latest.id, onClose: {})
            }
        case "settings":
            ProfileScreen()
        case "history":
            Pushed { if let latest = workouts.first { WorkoutDetailView(workout: latest) } }
        case "edit":
            if let latest = workouts.first { WorkoutEditor(workout: latest) }
        case "calendar":
            Pushed { CalendarScreen() }
        case "language":
            Pushed { LanguageScreen() }
        case "backup":
            Pushed { BackupScreen() }
        case "faults":
            FaultsView(onCheck: { _ in })
        default:
            EmptyView()
        }
    }
}
