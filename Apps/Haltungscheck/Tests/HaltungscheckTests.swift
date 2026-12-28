import XCTest
import SwiftData
import PhotoCore
@testable import Haltungscheck

@MainActor
final class HaltungscheckTests: XCTestCase {
    /// SwiftData-Objekte brauchen einen Speicher; im Test nur im Arbeitsspeicher.
    private lazy var container: ModelContainer = {
        try! ModelContainer(for: TechniqueCheck.self, DrillLog.self, Workout.self, Routine.self, CustomLift.self, BodyMeasure.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }()

    private func demo() throws -> TechniqueAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoTechnique", withExtension: "json"))
        return try JSONDecoder().decode(TechniqueAnalysis.self, from: Data(contentsOf: url))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.exercise, "squat")
        XCTAssertEqual(analysis.faults.count, 2)
        XCTAssertEqual(analysis.sortedFaults.first?.code, "knees_cave_in")
        XCTAssertEqual(analysis.aiAngle(.knee)?.degrees, 85)
    }

    func testUnusable() throws {
        var analysis = try demo()
        analysis.issue = "body_cut_off"
        XCTAssertFalse(analysis.isUsable)
        analysis.issue = "none"
        analysis.usable = false
        XCTAssertFalse(analysis.isUsable)
    }

    func testFaultsSortedBySeverity() throws {
        var analysis = try demo()
        analysis.faults.append(TechniqueFault(code: "rounded_back", title: "Rücken rund", severity: "high", bodyPart: "",
                                              why: "", cue: "", drill: "", confidence: "high"))
        XCTAssertEqual(analysis.sortedFaults.map(\.code), ["rounded_back", "knees_cave_in", "heels_lift"])
        XCTAssertEqual(analysis.faults.first?.confidence, "high")
        // Höchstens drei Fehlerbilder: lieber wenige klare Hinweise.
        analysis.faults.append(TechniqueFault(code: "extra", title: "", severity: "low", bodyPart: "", why: "", cue: "", drill: "", confidence: "low"))
        XCTAssertEqual(analysis.sortedFaults.count, 3)
    }

    func testAngleMathRightAngle() {
        let vertex = PosePoint(x: 0.5, y: 0.5)
        let a = PosePoint(x: 0.5, y: 0.2)
        let c = PosePoint(x: 0.8, y: 0.5)
        XCTAssertEqual(AngleMath.angle(at: vertex, a, c), 90, accuracy: 0.001)
        // Gerade Linie = 180 Grad.
        XCTAssertEqual(AngleMath.angle(at: vertex, a, PosePoint(x: 0.5, y: 0.8)), 180, accuracy: 0.001)
    }

    func testAspectCorrection() {
        // Im Hochformat (Breite/Höhe = 0,5) ist ein Schritt in x nur halb so lang wie derselbe in y.
        let vertex = PosePoint(x: 0, y: 0)
        let a = PosePoint(x: 1, y: 0)
        let c = PosePoint(x: 1, y: 0.5)
        XCTAssertEqual(AngleMath.angle(at: vertex, a, c, aspect: 0.5), 45, accuracy: 0.001)
    }

    func testLeanFromVertical() {
        let hip = PosePoint(x: 0.5, y: 0.6)
        XCTAssertEqual(AngleMath.leanFromVertical(hip: hip, shoulder: PosePoint(x: 0.5, y: 0.3)), 0, accuracy: 0.001)
        XCTAssertEqual(AngleMath.leanFromVertical(hip: hip, shoulder: PosePoint(x: 0.8, y: 0.3)), 45, accuracy: 0.001)
    }

    func testDemoSquatPoseIsInTargetRange() {
        let measured = AngleMath.measure(DemoArt.pose(for: .squat), aspect: DemoArt.aspect)
        for check in Exercise.squat.checks {
            let value = try? XCTUnwrap(measured[check.joint])
            XCTAssertEqual(value.map(check.status(for:)), .ok, "\(check.joint) = \(value ?? -1)")
        }
    }

    func testStatusTolerance() {
        let check = AngleCheck(joint: .knee, target: 50...100)
        XCTAssertEqual(check.status(for: 80), .ok)
        XCTAssertEqual(check.status(for: 110), .watch)
        XCTAssertEqual(check.status(for: 125), .fix)
        XCTAssertEqual(check.status(for: 40), .watch)
    }

    func testCombineShowsOnlyMeasuredAnglesFromSide() throws {
        var analysis = try demo()
        let measured: [Joint: Double] = [.knee: 120.4]
        let side = TechniqueMath.combine(analysis: analysis, measured: measured, exercise: .squat)
        XCTAssertEqual(side.map(\.joint), [.knee])
        XCTAssertEqual(side.first?.degrees, 120)
        XCTAssertEqual(side.first?.measured, true)
        // Ohne Messung keine Gradzahl, von vorn gar keine.
        analysis.view = "front"
        XCTAssertTrue(TechniqueMath.combine(analysis: analysis, measured: measured, exercise: .squat).isEmpty)
    }

    func testAnglesShownAsRoundedRange() {
        XCTAssertEqual(TechniqueMath.displayRange(87.3).low, 80)
        XCTAssertEqual(TechniqueMath.displayRange(87.3).high, 90)
        XCTAssertEqual(TechniqueMath.displayRange(178).high, 180)
        XCTAssertEqual(TechniqueMath.displayRange(2).low, 0)
        let result = AngleResult(joint: .knee, degrees: 92, measured: true, check: nil, comment: "")
        XCTAssertEqual(result.rangeText, "85–95°")
    }

    func testExportCSV() throws {
        let first = check("squat", daysAgo: 3, faults: ["knees_cave_in"])
        first.note = "schwer; aber gut"
        first.load = "60 kg × 5"
        let csv = ExportFile.csv([first])
        let lines = csv.split(separator: "\n")
        XCTAssertEqual(lines.count, 2)
        XCTAssertTrue(lines[1].contains("60 kg × 5"))
        // Semikolon im Text wird in Anführungszeichen gesetzt.
        XCTAssertTrue(lines[1].contains("\"schwer; aber gut\""))
        XCTAssertNil(ExportFile.writeCSV([]))
        let analysis = try demo()
        XCTAssertTrue(ExportFile.summary(exercise: .squat, analysis: analysis).contains("1. "))
    }

    /// Messlatte Nr. 37: Ein unsicheres Fehlerbild erscheint in Teilen und Export nie als sicher.
    func testUncertainFaultStaysUncertainEverywhere() throws {
        var analysis = try demo()
        analysis.faults[0].confidence = "low"
        let label = ExportFile.label(analysis.faults[0])
        XCTAssertNotEqual(label, analysis.faults[0].title)
        XCTAssertTrue(ExportFile.summary(exercise: .squat, analysis: analysis).contains(label))
        let saved = TechniqueCheck(exercise: "squat", photo: nil, analysis: analysis)
        container.mainContext.insert(saved)
        XCTAssertTrue(ExportFile.csv([saved]).contains(label))
    }

    func testSquatDepthLine() {
        XCTAssertEqual(TechniqueMath.squatDepth(knee: 85), .yes)
        XCTAssertEqual(TechniqueMath.squatDepth(knee: 110), .almost)
        XCTAssertEqual(TechniqueMath.squatDepth(knee: 140), .no)
        XCTAssertNil(TechniqueMath.squatDepth(knee: nil))
    }

    func testDemoPosesForAllExercises() {
        // Jede Übung hat eine Skizze, die zur eigenen Position passt.
        for exercise in [Exercise.squat, .deadlift, .lunge, .overheadPress] {
            let measured = AngleMath.measure(DemoArt.pose(for: exercise), aspect: DemoArt.aspect)
            for check in exercise.checks {
                let value = measured[check.joint]
                XCTAssertNotNil(value, "\(exercise) \(check.joint)")
                XCTAssertNotEqual(value.map(check.status(for:)), .fix, "\(exercise) \(check.joint) = \(value ?? -1)")
            }
        }
    }

    private func check(_ exercise: String, daysAgo: Int, faults: [String]) -> TechniqueCheck {
        let analysis = TechniqueAnalysis(
            usable: true, issue: "none", exercise: exercise, view: "side", phase: "bottom",
            confidence: "medium", summary: "", angles: [],
            faults: faults.map { TechniqueFault(code: $0, title: $0, severity: "medium", bodyPart: "", why: "", cue: "", drill: "", confidence: "medium") },
            strengths: [], mainCue: "", changeVsPrevious: "", painFlag: false, safetyNote: ""
        )
        let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now)!
        let check = TechniqueCheck(date: date, exercise: exercise, photo: nil, analysis: analysis)
        container.mainContext.insert(check)
        return check
    }

    func testProgressStatsAndFixedFaults() {
        let checks = [
            check("squat", daysAgo: 20, faults: ["knees_cave_in", "heels_lift"]),
            check("squat", daysAgo: 2, faults: ["knees_cave_in"]),
            check("pushup", daysAgo: 5, faults: ["hips_sag"])
        ]
        let stats = ProgressMath.stats(for: "squat", in: checks)
        XCTAssertEqual(stats?.count, 2)
        XCTAssertEqual(stats?.first, 2)
        XCTAssertEqual(stats?.last, 1)
        XCTAssertEqual(stats?.fewest, 1)
        XCTAssertEqual(stats?.fewerThanStart, 1)
        XCTAssertNil(ProgressMath.stats(for: "plank", in: checks))

        XCTAssertEqual(ProgressMath.fixedFaults(checks).map(\.fault.code), ["heels_lift"])
        let open = ProgressMath.openFaults(checks)
        XCTAssertEqual(Set(open.map(\.fault.code)), ["knees_cave_in", "hips_sag"])
        XCTAssertEqual(open.first { $0.fault.code == "knees_cave_in" }?.seen, 2)
    }

    func testPlanFromAnswers() {
        let plan = TechniquePlan.make(from: OnboardingAnswers(values: [
            "goal": "comeback", "equipment": "gym", "exercises": "deadlift,squat", "sessions": "4", "pain": "sometimes"
        ]))
        XCTAssertEqual(plan.goal, .comeback)
        XCTAssertEqual(plan.exercises, [.deadlift, .squat])
        XCTAssertEqual(plan.weeklyDrillGoal, 4)
        XCTAssertEqual(plan.drillGoal, 8)
        XCTAssertTrue(plan.painCaution)

        let fallback = TechniquePlan.make(from: OnboardingAnswers(values: ["equipment": "home", "pain": "no"]))
        XCTAssertEqual(fallback.exercises, [.squat, .pushup, .plank])
        XCTAssertFalse(fallback.painCaution)
    }

    func testRoadmapStates() {
        XCTAssertEqual(PlanProgress.states([true, false, false]), [.done, .current, .upcoming])
        XCTAssertEqual(PlanProgress.states([true, false, true, false]), [.done, .current, .done, .upcoming])
    }

    func testRoadmapFlags() {
        let plan = TechniquePlan.make(from: OnboardingAnswers(values: ["exercises": "squat,pushup", "sessions": "2"]),
                                      now: Calendar.current.date(byAdding: .day, value: -30, to: .now)!)
        let checks = [
            check("squat", daysAgo: 20, faults: ["heels_lift"]),
            check("squat", daysAgo: 2, faults: []),
            check("pushup", daysAgo: 5, faults: [])
        ]
        let drills = (0..<4).map { _ in DrillLog(exercise: "squat", faultCode: "heels_lift") }
        drills.forEach { container.mainContext.insert($0) }
        let flags = PlanProgress.flags(plan: plan, checks: checks, drills: drills)
        XCTAssertEqual(flags, PlanProgress.Flags(baselineDone: true, drillsDone: true, recheckDone: true, faultFixed: true, blockDone: true))
    }

    func testContextForAI() {
        let previous = check("squat", daysAgo: 7, faults: ["knees_cave_in"])
        let context = AppRecipe.analysisContext(exercise: .squat, plan: nil, previous: previous)
        XCTAssertEqual(context["exercise"], "squat")
        XCTAssertNil(context["previous_score"])
        // Frühere Fehler färben das Urteil und gehen deshalb nicht mit (Messlatte 3.0, Datenblatt).
        XCTAssertNil(context["previous_faults"])
        XCTAssertNil(context["previous_days_ago"])
        // Eine Aufnahme einer anderen Übung wird nicht als Vergleich mitgeschickt.
        XCTAssertNil(AppRecipe.analysisContext(exercise: .pushup, plan: nil, previous: previous)["previous_faults"])
    }

    // MARK: Video-Regeln

    private func sample(_ time: Double, _ angles: [Joint: Double]) -> FrameSample {
        FrameSample(time: time, pose: BodyPose(), angles: angles)
    }

    func testRepCounting() {
        // Zwei Kniebeugen: oben 170, unten 80.
        let values: [Double] = [170, 150, 110, 85, 80, 100, 140, 168, 172, 130, 90, 82, 120, 165]
        XCTAssertEqual(MotionRules.reps(values, smallest: true), 2)
        // Kaum Bewegung: keine Wiederholung.
        XCTAssertEqual(MotionRules.reps([170, 168, 165, 169], smallest: true), 0)
        // Endet unten: die letzte zählt mit.
        XCTAssertEqual(MotionRules.reps([170, 120, 80], smallest: true), 1)
    }

    func testKeyFrameAndFindings() {
        let samples = [
            sample(0.0, [.knee: 170, .hip: 170, .trunkLean: 5]),
            sample(0.5, [.knee: 120, .hip: 110, .trunkLean: 30]),
            sample(1.0, [.knee: 112, .hip: 95, .trunkLean: 58]),
            sample(1.5, [.knee: 140, .hip: 130, .trunkLean: 25]),
            sample(2.0, [.knee: 168, .hip: 168, .trunkLean: 6])
        ]
        XCTAssertTrue(MotionRules.isUsable(samples, exercise: .squat))
        let index = MotionRules.keyIndex(samples, exercise: .squat)
        XCTAssertEqual(index, 2)
        let key = samples[2]
        let findings = MotionRules.findings(exercise: .squat, key: key, samples: samples)
        XCTAssertEqual(Set(findings.map(\.code)), ["angle_knee_high", "angle_trunk_lean_high"])
        XCTAssertEqual(findings.first { $0.joint == .knee }?.status, .watch)
        // Startposition: das Standbild vor dem tiefsten Punkt, das am weitesten davon weg ist.
        XCTAssertEqual(MotionRules.startIndex(samples, exercise: .squat, keyIndex: 2), 0)
        XCTAssertNil(MotionRules.startIndex(samples, exercise: .squat, keyIndex: 0))
        XCTAssertEqual(MotionRules.range(samples, joint: .knee), 112...170)
    }

    func testSaggingPlankFoundAnywhereInVideo() {
        func codes(_ samples: [FrameSample]) -> [String] {
            let key = MotionRules.keyIndex(samples, exercise: .plank).map { samples[$0] } ?? samples[0]
            return MotionRules.findings(exercise: .plank, key: key, samples: samples).map(\.code)
        }
        let samples = (0..<8).map { sample(Double($0), [.bodyLine: (3...5).contains($0) ? 148 : 175, .shoulder: 90]) }
        XCTAssertEqual(codes(samples), ["angle_body_line_low"])
        XCTAssertEqual(MotionRules.part(samples, exercise: .plank)?.findings.map(\.code), ["angle_body_line_low"])
        // Ein einziges Bild ist ein Messfehler, kein Durchhängen.
        XCTAssertEqual(codes((0..<8).map { sample(Double($0), [.bodyLine: $0 == 3 ? 148 : 175, .shoulder: 90]) }), [])
        XCTAssertFalse(MotionRules.isUsable(Array(samples.prefix(4)), exercise: .plank))
    }

    // MARK: Urteil Runde 1

    /// Nr. 1: Gradzahlen nur aus Gelenkpunkten, die das iPhone erkannt hat. KI-Schätzungen erscheinen nie als Zahl,
    /// auch nicht beim Teilen; wenn das iPhone gemessen hat, steht die Herkunft dabei.
    func testDegreesOnlyFromJointPointsWithOrigin() throws {
        let analysis = try demo()
        XCTAssertNotNil(analysis.aiAngle(.knee))
        XCTAssertTrue(TechniqueMath.combine(analysis: analysis, measured: [:], exercise: .squat).isEmpty)
        let measured = TechniqueMath.combine(analysis: analysis, measured: [.knee: 88], exercise: .squat)
        XCTAssertEqual(measured.map(\.joint), [.knee])
        XCTAssertTrue(measured.allSatisfy(\.measured))
        let plain = ExportFile.summary(exercise: .squat, analysis: analysis)
        XCTAssertFalse(plain.contains("°"))
        XCTAssertFalse(plain.contains(T("share.angles", 0, 0)))
        let withHits = ExportFile.summary(exercise: .squat, analysis: analysis, hits: (1, 1))
        XCTAssertTrue(withHits.contains(T("share.angles", 1, 1)))
        XCTAssertTrue(ExportFile.csv([]).contains(T("export.anglesInside")))
    }

    /// Nr. 2: Nicht beurteilbar ist ein eigenes Ergebnis, zählt nicht als Aufnahme und nennt keine Fehler.
    func testNotJudgeableIsOwnResult() throws {
        var analysis = try demo()
        analysis.usable = false
        analysis.issue = "loose_clothing"
        XCTAssertEqual(analysis.notJudgeableReason, "loose_clothing")
        XCTAssertEqual(analysis.verdict, .notJudgeable("loose_clothing"))
        XCTAssertFalse(analysis.countsAsCheck)
        let shared = ExportFile.summary(exercise: .squat, analysis: analysis)
        XCTAssertFalse(shared.contains(analysis.faults[0].title))
        XCTAssertTrue(shared.contains(T("notjudge.title")))

        // Unklare Sicht ohne Fehlerbild wäre eine falsche Beruhigung: ebenfalls nicht beurteilbar.
        var unclear = try demo()
        unclear.confidence = "low"
        unclear.faults = []
        XCTAssertEqual(unclear.notJudgeableReason, "view_unclear")
        XCTAssertFalse(unclear.countsAsCheck)

        // Keine Person: unbrauchbar, aber kein Fall für „so fotografierst du es neu“.
        var nobody = try demo()
        nobody.usable = false
        nobody.issue = "no_person"
        XCTAssertNil(nobody.notJudgeableReason)
        XCTAssertFalse(nobody.countsAsCheck)

        // Für jeden Grund gibt es Titel und Tipp in den Texten.
        for reason in TechniqueAnalysis.retakeIssues {
            XCTAssertNotEqual(localized("notjudge.\(reason)"), "notjudge.\(reason)")
            XCTAssertNotEqual(localized("notjudge.\(reason).tip"), "notjudge.\(reason).tip")
        }
    }

    /// Nr. 3: Ohne Fehlerbild nie „alles sauber“, nur „in diesem Moment nichts Auffälliges“.
    func testNoGreenVerdictFromOnePhoto() throws {
        var analysis = try demo()
        analysis.faults = []
        XCTAssertEqual(analysis.verdict, .nothingSeen)
        XCTAssertTrue(analysis.countsAsCheck)
        XCTAssertEqual(try demo().verdict, .faults(2))
    }

    /// Nr. 8: Zwei Stufen. Nur „high“ ist „sicher gesehen“, alles andere „bitte neu prüfen“, auch im Export.
    func testTwoConfidenceWords() throws {
        var analysis = try demo()
        analysis.faults[0].confidence = "medium"
        XCTAssertFalse(analysis.faults[0].isSure)
        XCTAssertEqual(ExportFile.label(analysis.faults[0]), T("fault.uncertain", analysis.faults[0].title))
        analysis.faults[0].confidence = "high"
        XCTAssertEqual(ExportFile.label(analysis.faults[0]), analysis.faults[0].title)
    }
}
