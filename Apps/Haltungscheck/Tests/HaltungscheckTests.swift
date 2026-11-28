import XCTest
import SwiftData
import PhotoCore
@testable import Haltungscheck

@MainActor
final class HaltungscheckTests: XCTestCase {
    /// SwiftData-Objekte brauchen einen Speicher; im Test nur im Arbeitsspeicher.
    private lazy var container: ModelContainer = {
        try! ModelContainer(for: TechniqueCheck.self, DrillLog.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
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
                                              why: "", cue: "", drill: ""))
        XCTAssertEqual(analysis.sortedFaults.map(\.code), ["rounded_back", "knees_cave_in", "heels_lift"])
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

    func testCombinePrefersMeasuredOnlyFromSide() throws {
        var analysis = try demo()
        let measured: [Joint: Double] = [.knee: 120.4]
        let side = TechniqueMath.combine(analysis: analysis, measured: measured, exercise: .squat)
        XCTAssertEqual(side.first { $0.joint == .knee }?.degrees, 120)
        XCTAssertEqual(side.first { $0.joint == .knee }?.measured, true)
        XCTAssertEqual(side.first { $0.joint == .hip }?.measured, false)

        analysis.view = "front"
        let front = TechniqueMath.combine(analysis: analysis, measured: measured, exercise: .squat)
        XCTAssertEqual(front.first { $0.joint == .knee }?.degrees, 85)
        XCTAssertEqual(front.first { $0.joint == .knee }?.measured, false)
        XCTAssertEqual(TechniqueMath.hits(front).inside, 3)
        XCTAssertEqual(TechniqueMath.hits(front).total, 3)
    }

    func testGrades() {
        XCTAssertEqual(TechniqueMath.gradeKey(95), "grade.clean")
        XCTAssertEqual(TechniqueMath.gradeKey(78), "grade.good")
        XCTAssertEqual(TechniqueMath.gradeKey(60), "grade.faults")
        XCTAssertEqual(TechniqueMath.gradeKey(30), "grade.basics")
    }

    private func check(_ exercise: String, daysAgo: Int, score: Int, faults: [String]) -> TechniqueCheck {
        let analysis = TechniqueAnalysis(
            usable: true, issue: "none", exercise: exercise, view: "side", phase: "bottom", score: score,
            confidence: "medium", summary: "", angles: [],
            faults: faults.map { TechniqueFault(code: $0, title: $0, severity: "medium", bodyPart: "", why: "", cue: "", drill: "") },
            strengths: [], mainCue: "", changeVsPrevious: "", painFlag: false, safetyNote: ""
        )
        let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: .now)!
        let check = TechniqueCheck(date: date, exercise: exercise, photo: nil, analysis: analysis)
        container.mainContext.insert(check)
        return check
    }

    func testProgressStatsAndFixedFaults() {
        let checks = [
            check("squat", daysAgo: 20, score: 58, faults: ["knees_cave_in", "heels_lift"]),
            check("squat", daysAgo: 2, score: 80, faults: ["knees_cave_in"]),
            check("pushup", daysAgo: 5, score: 70, faults: ["hips_sag"])
        ]
        let stats = ProgressMath.stats(for: "squat", in: checks)
        XCTAssertEqual(stats?.count, 2)
        XCTAssertEqual(stats?.delta, 22)
        XCTAssertEqual(stats?.best, 80)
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
            check("squat", daysAgo: 20, score: 58, faults: ["heels_lift"]),
            check("squat", daysAgo: 2, score: 80, faults: []),
            check("pushup", daysAgo: 5, score: 70, faults: [])
        ]
        let drills = (0..<4).map { _ in DrillLog(exercise: "squat", faultCode: "heels_lift") }
        drills.forEach { container.mainContext.insert($0) }
        let flags = PlanProgress.flags(plan: plan, checks: checks, drills: drills)
        XCTAssertEqual(flags, PlanProgress.Flags(baselineDone: true, drillsDone: true, recheckDone: true, faultFixed: true, blockDone: true))
    }

    func testContextForAI() {
        let previous = check("squat", daysAgo: 7, score: 64, faults: ["knees_cave_in"])
        let context = AppRecipe.analysisContext(exercise: .squat, plan: nil, previous: previous)
        XCTAssertEqual(context["exercise"], "squat")
        XCTAssertEqual(context["previous_score"], "64")
        XCTAssertEqual(context["previous_faults"], "knees_cave_in")
        XCTAssertEqual(context["previous_days_ago"], "7")
        // Eine Aufnahme einer anderen Übung wird nicht als Vergleich mitgeschickt.
        XCTAssertNil(AppRecipe.analysisContext(exercise: .pushup, plan: nil, previous: previous)["previous_score"])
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
        // Knie knapp daneben (halb), Hüfte im Ziel, Oberkörper knapp daneben (halb): 2 von 3.
        XCTAssertEqual(MotionRules.score(exercise: .squat, key: key), 67)
        XCTAssertEqual(MotionRules.range(samples, joint: .knee), 112...170)
    }

    func testSaggingPlankFoundAnywhereInVideo() {
        let samples = (0..<6).map { sample(Double($0), [.bodyLine: $0 == 3 ? 148 : 175, .shoulder: 90]) }
        let key = samples[0]
        let findings = MotionRules.findings(exercise: .plank, key: MotionRules.keyIndex(samples, exercise: .plank).map { samples[$0] } ?? key,
                                            samples: samples)
        XCTAssertEqual(findings.map(\.code), ["angle_body_line_low"])
        XCTAssertFalse(MotionRules.isUsable(Array(samples.prefix(4)), exercise: .plank))
    }
}
