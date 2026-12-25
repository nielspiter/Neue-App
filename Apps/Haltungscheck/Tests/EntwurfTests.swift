import XCTest
import PhotoCore
@testable import Haltungscheck

/// Neue Fassung 12/2026: Zahlen, Sätze und Zeichnungen, die auf mehreren Seiten dasselbe sagen müssen.
@MainActor
final class EntwurfTests: XCTestCase {
    private func workout(_ start: Date, _ lines: [(String, Double?, Int)]) -> Workout {
        let entries = lines.map { LoggedExercise(liftID: $0.0, sets: [LoggedSet(kg: $0.1, reps: $0.2, done: true)]) }
        return Workout(start: start, end: start.addingTimeInterval(3_000), title: "T", entries: entries)
    }

    private func day(_ days: Double) -> Date { Date.now.addingTimeInterval(-days * 86_400) }

    private func angle(_ joint: Joint, _ degrees: Double, _ exercise: Exercise = .squat) -> AngleResult {
        AngleResult(joint: joint, degrees: degrees, measured: true, check: exercise.check(for: joint), comment: "")
    }

    // MARK: Summen

    func testMovedWeightAddsUpEverywhere() {
        // Je Training gerundet: 487,5 + 487,5 ergibt überall 976, nie einmal 975.
        let all = [workout(day(1), [("squat", 48.75, 10)]), workout(day(3), [("squat", 48.75, 10)])]
        XCTAssertEqual(WeightUnit.kg.moved(all), 976)
        let weeks = LogMath.weeklyMetric(all, metric: .volume, weeks: 3, unit: .kg)
        XCTAssertEqual(weeks.reduce(0.0) { $0 + $1.value }, 976)
    }

    func testDemoNumbersMatchOnEveryPage() {
        let all = DemoLog.workouts(withToday: true)
        XCTAssertEqual(WeightUnit.kg.moved(all), 25_659)
        XCTAssertEqual(all.map { WeightUnit.kg.moved($0.volume) }.suffix(2), [3_640, 4_140])
        XCTAssertNil(MeScreen.total([], unit: .kg))
        XCTAssertTrue(MeScreen.total(all, unit: .kg)?.contains("7") ?? false)
    }

    func testBestsAndLatest() {
        let all = [workout(day(9), [("squat", 60, 8), ("bench_press", 50, 8)]), workout(day(5), [("squat", 65, 8)]), workout(day(1), [("squat", 62.5, 8), ("plank", nil, 30)])]
        let best = LiftLoad.bests(all)
        XCTAssertEqual(best.map(\.liftID), ["squat", "bench_press"])
        XCTAssertEqual(best.first?.kg, 65)
        XCTAssertEqual(best.first?.before, 60)
        XCTAssertEqual(LiftLoad.latest(all).map(\.liftID), ["squat", "bench_press"], "ohne Gewicht keine Stange")
        XCTAssertEqual(LiftLoad.latest(all).first?.kg, 62.5)
    }

    func testRecordsOfThisWeekCountEveryHeavierLift() throws {
        let calendar = Calendar.current
        let week = try XCTUnwrap(calendar.dateInterval(of: .weekOfYear, for: .now))
        let before = workout(week.start.addingTimeInterval(-3 * 86_400), [("squat", 60, 8), ("bench_press", 50, 8), ("deadlift", 80, 5)])
        let now = workout(week.start.addingTimeInterval(3_600), [("squat", 65, 8), ("bench_press", 52.5, 8), ("deadlift", 80, 5)])
        XCTAssertEqual(LiftLoad.bestsThisWeek([now, before]), 2)
        XCTAssertEqual(LiftLoad.main(LiftLoad.byWorkout([now, before])[now.id] ?? [])?.liftID, "squat")
    }

    func testOrangeOnlyWhenThisWeekIsMore() {
        XCTAssertEqual(WeekDiscs.gain([6_000, 7_500]), 0.2, accuracy: 0.0001)
        XCTAssertEqual(WeekDiscs.gain([7_500, 6_000]), 0)
        XCTAssertEqual(WeekDiscs.gain([0, 6_000]), 0)
        XCTAssertEqual(WeekDiscs.gain([]), 0)
        XCTAssertEqual(StatsPeriod.months3.weeks(first: nil), 13)
        XCTAssertEqual(StatsPeriod.all.weeks(first: day(100)), 15)
    }

    // MARK: Training

    func testSideLoadNamesRealPlates() {
        XCTAssertEqual(SideLoad.of(kg: 70, previous: 65, equipment: .barbell, unit: .kg)?.base, [LogMath.kg(20), LogMath.kg(2.5)])
        XCTAssertEqual(SideLoad.of(kg: 70, previous: 65, equipment: .barbell, unit: .kg)?.added, [LogMath.kg(2.5)])
        XCTAssertNil(SideLoad.of(kg: 71, previous: nil, equipment: .barbell, unit: .kg), "geht nicht auf, also keine falsche Angabe")
        XCTAssertNil(SideLoad.of(kg: 20, previous: nil, equipment: .barbell, unit: .kg))
        XCTAssertNil(SideLoad.of(kg: 24, previous: nil, equipment: .dumbbell, unit: .kg))
    }

    func testAdviceOffersTheWayBack() {
        let last = [LoggedSet(kg: 65, reps: 8, done: true)]
        let offer = AdviceOffer(.increase(from: 65, step: 5, sets: 1, reps: 8), measure: .weightReps, previous: last, unit: .kg)
        XCTAssertEqual(offer?.kg, 70)
        XCTAssertEqual(offer?.stayKg, 65)
        XCTAssertTrue(offer?.stayTitle.contains("65") ?? false)
    }

    func testStreakIsASentence() {
        XCTAssertNil(StreakBand.streak(1))
        XCTAssertTrue(StreakBand.streak(4)?.contains(T("streak.nth.4")) ?? false)
        XCTAssertTrue(StreakBand.streak(12)?.contains("12") ?? false)
        XCTAssertEqual(StreakBand.left(done: 2, goal: 3), T("me.goal.left.one"))
        XCTAssertEqual(StreakBand.left(done: 3, goal: 3), T("me.goal.done"))
        for week in 2...10 { XCTAssertNotEqual(T("streak.nth.\(week)"), "streak.nth.\(week)") }
    }

    // MARK: Fragebogen

    func testBarShowsExactlyTheChosenNumber() {
        XCTAssertTrue(QuestionsView.plates(OnboardingAnswers()).isEmpty)
        XCTAssertEqual(QuestionsView.plates(OnboardingAnswers(values: ["sessions": "3"])).count, 3)
        XCTAssertTrue(QuestionsView.plates(OnboardingAnswers(values: ["sessions": "5"])).allSatisfy { $0.tone == .base })
        XCTAssertEqual(QuestionsView.plates(4).count, 4)
        XCTAssertEqual(QuestionsView.plates(12).count, 7)
    }

    func testAgeLimitCannotBePassed() throws {
        let birth = try XCTUnwrap(AppRecipe.questions.first { $0.id == "birthYear" })
        let year = Calendar.current.component(.year, from: .now)
        XCTAssertFalse(QuestionsView.canContinue(birth, answers: OnboardingAnswers()))
        let young = OnboardingAnswers(values: ["birthYear": String(year - 14)])
        XCTAssertTrue(QuestionsView.isTooYoung(birth, answers: young, minimumAge: 16))
        let adult = OnboardingAnswers(values: ["birthYear": String(year - 30)])
        XCTAssertFalse(QuestionsView.isTooYoung(birth, answers: adult, minimumAge: 16))
        XCTAssertTrue(QuestionsView.years(including: 1_900).contains(1_900))
        XCTAssertTrue(AppSettings.keys.contains(QuestionsView.indexKey))
        XCTAssertEqual(AppRecipe.config.minimumAge, 16)
    }

    // MARK: Technik

    func testShownAngleNeverSlipsIntoTheTarget() {
        XCTAssertEqual(AngleText.shown(angle(.knee, 102)), 105)
        XCTAssertEqual(AngleText.missing(angle(.knee, 110)), 10)
        XCTAssertEqual(AngleText.missing(angle(.knee, 80)), 0)
    }

    /// Text, Zahl und Zeichnung reden vom selben Gelenk.
    func testSquatVerdictAndPictureAgree() {
        let results = [angle(.knee, 110), angle(.hip, 95), angle(.trunkLean, 40)]
        XCTAssertEqual(AngleVerdict.title(exercise: .squat, results: results), T("verdict.depth.almost"))
        XCTAssertEqual(AngleVerdict.advice(exercise: .squat, results: results), T("verdict.deeper", 10))
        XCTAssertEqual(AngleVerdict.mostImportant(results)?.joint, .knee)
        XCTAssertEqual(AngleVerdict.goalLabel(exercise: .squat, result: results[0]), T("verdict.goal.deeper", 10))
        XCTAssertNil(AngleVerdict.advice(exercise: .squat, results: [angle(.knee, 90)]))
    }

    func testDottedLimbReachesTheTarget() throws {
        let pose = DemoArt.pose(BodyFigure.squat(kneeAngle: 110))
        let measured = AngleMath.measure(pose, aspect: DemoArt.aspect)
        XCTAssertEqual(try XCTUnwrap(measured[.knee]), 110, accuracy: 1)
        let limb = try XCTUnwrap(TargetLimb.points(for: angle(.knee, 110), pose: pose, aspect: DemoArt.aspect))
        let ankle = try XCTUnwrap(pose.ankle)
        XCTAssertEqual(AngleMath.angle(at: limb.pivot, limb.end, ankle, aspect: DemoArt.aspect), 100, accuracy: 0.5)
        XCTAssertGreaterThan(limb.end.y, try XCTUnwrap(pose.hip).y, "tiefer heißt im Bild weiter unten")
        XCTAssertNil(TargetLimb.points(for: angle(.knee, 90), pose: pose, aspect: DemoArt.aspect))
    }

    /// Ein kleiner Körper im hohen Video rückt heran, bleibt aber von Kopf bis Fuß im Bild.
    func testStageMovesCloserToTheBody() {
        let size = CGSize(width: 393, height: 220)
        let whole = StageFrame.rect(in: size, aspect: 0.75, pose: nil)
        XCTAssertEqual(whole.height, 220, accuracy: 0.01)
        XCTAssertEqual(whole.midX, size.width / 2, accuracy: 0.01)
        let pose = BodyPose(head: PosePoint(x: 0.5, y: 0.45), hip: PosePoint(x: 0.45, y: 0.7), ankle: PosePoint(x: 0.5, y: 0.95))
        let near = StageFrame.rect(in: size, aspect: 0.75, pose: pose)
        XCTAssertGreaterThan(near.height, whole.height)
        XCTAssertGreaterThanOrEqual(near.minY + 0.45 * near.height, 0)
        XCTAssertLessThanOrEqual(near.minY + 0.95 * near.height, size.height)
        XCTAssertGreaterThanOrEqual(near.maxY, size.height - 0.01, "keine Lücke unter dem Bild")
    }

    /// Der Fächer am Gelenk geht auf dem kurzen Weg vom jetzigen Glied zum Ziel, auch über die Achse hinweg.
    func testArcTakesTheShortWay() throws {
        let center = CGPoint(x: 50, y: 50)
        let points = TargetLimb.arc(center: center, from: CGPoint(x: 0, y: 45), to: CGPoint(x: 0, y: 55), radius: 20)
        XCTAssertEqual(points.count, 13)
        XCTAssertTrue(points.allSatisfy { $0.x < center.x }, "nie außen herum")
        XCTAssertEqual(try XCTUnwrap(points.first).y, 48, accuracy: 0.1)
        XCTAssertEqual(try XCTUnwrap(points.last).y, 52, accuracy: 0.1)
    }

    /// „kg“ steht auch bei größter Schrift neben der Zahl, nur lange Wörter darunter.
    func testShortUnitsStayBesideTheNumber() {
        XCTAssertFalse(BigNumber.unitBelow("kg", largeType: true))
        XCTAssertFalse(BigNumber.unitBelow("lb", largeType: true))
        XCTAssertTrue(BigNumber.unitBelow(T("set.reps"), largeType: true))
        XCTAssertFalse(BigNumber.unitBelow(T("set.reps"), largeType: false))
    }

    /// Die Hände liegen in jeder Übung an der Stange, an der Hantel oder am Boden.
    func testHandsHoldTheLoad() {
        for exercise in Exercise.allCases {
            let figure = BodyFigure.standard(exercise)
            let hand = figure.hand ?? figure.wrist
            if figure.load == .none {
                XCTAssertLessThan(hand.y, 0.05, "\(exercise): Hand am Boden")
            } else {
                XCTAssertLessThan(hand.distance(figure.grip), 0.04, "\(exercise): Hand an der Stange")
            }
            XCTAssertEqual(figure.hip.distance(figure.shoulder), BodyFigure.trunk, accuracy: 0.001)
            XCTAssertEqual(figure.knee.distance(figure.hip), BodyFigure.thigh, accuracy: 0.001)
        }
    }

    // MARK: Runde 2

    /// Unter der Skala steht der Zielbereich, an den Enden der Skala nur die eine Grenze.
    func testGoalUnderTheScale() {
        XCTAssertEqual(AngleText.goal(50...100), T("angle.range", 50, 100))
        XCTAssertEqual(AngleText.goal(160...180), T("angle.from", 160).firstUppercased)
        XCTAssertEqual(AngleText.goal(0...45), T("angle.upto", 45).firstUppercased)
        XCTAssertNil(AngleText.goal(0...180))
    }

    func testScaleLabelStaysInside() {
        XCTAssertEqual(CenteredAt.start(share: 0.5, length: 60, room: 300), 120, accuracy: 0.01)
        XCTAssertEqual(CenteredAt.start(share: 0.02, length: 60, room: 300), 0, accuracy: 0.01)
        XCTAssertEqual(CenteredAt.start(share: 0.98, length: 60, room: 300), 240, accuracy: 0.01)
        XCTAssertEqual(CenteredAt.start(share: 0.1, length: 90, room: 360, overhang: 12), -9, accuracy: 0.01)
        XCTAssertEqual(CenteredAt.start(share: 0.9, length: 130, room: 360, overhang: 12), 242, accuracy: 0.01)
    }

    /// Die Ziellinie behält ihre Richtung und bleibt im Bild.
    func testGoalLineReachesBeyondTheLimb() {
        let far = TargetLimb.beyond(PosePoint(x: 0.4, y: 0.6), from: PosePoint(x: 0.6, y: 0.7), by: 1.5)
        XCTAssertEqual(far.x, 0.3, accuracy: 0.001)
        XCTAssertEqual(far.y, 0.55, accuracy: 0.001)
        XCTAssertEqual(TargetLimb.beyond(PosePoint(x: 0.1, y: 0.5), from: PosePoint(x: 0.9, y: 0.5), by: 2).x, 0, accuracy: 0.001)
    }

    /// Links sehr leicht, rechts sehr schwer; das Wort der Wahl steht unter ihrer Scheibe, dasselbe Wort nie zweimal.
    func testEffortScaleRunsFromEasyToHard() throws {
        XCTAssertEqual(Feeling.scale, [5, 4, 3, 2, 1])
        XCTAssertEqual(Set(Feeling.scale.map(Feeling.label)).count, 5)
        XCTAssertNil(FeelingPicker.share(0), "ohne Wahl kein Wort")
        XCTAssertEqual(try XCTUnwrap(FeelingPicker.share(5)), 0.1, accuracy: 0.0001)
        XCTAssertEqual(try XCTUnwrap(FeelingPicker.share(2)), 0.7, accuracy: 0.0001, "„Schwer“ ist die vierte Scheibe")
        XCTAssertEqual(try XCTUnwrap(FeelingPicker.share(1)), 0.9, accuracy: 0.0001)
        XCTAssertTrue(FeelingPicker.showsEnd(5, feeling: 2))
        XCTAssertFalse(FeelingPicker.showsEnd(5, feeling: 5))
        XCTAssertFalse(FeelingPicker.showsEnd(1, feeling: 1))
    }

    // MARK: Runde 3

    /// Der Weg zum Rekord steigt immer und endet heute; schwächere Tage dazwischen fallen weg.
    func testClimbOnlyRises() {
        XCTAssertEqual(WorkoutSummaryView.climb([60, 60, 65], today: 70), [60, 65, 70])
        XCTAssertEqual(WorkoutSummaryView.climb([50, 60, 65, 62.5], today: 70), [60, 65, 70])
        XCTAssertEqual(WorkoutSummaryView.climb([0, 65], today: 70), [65, 70])
        XCTAssertEqual(WorkoutSummaryView.climb([], today: 70), [70])
    }

    /// Im Verlauf steht die Stange nur beim Bestwert, der noch gilt, nicht bei jedem früheren.
    func testBarOnlyForTheStandingBest() throws {
        let all = [workout(day(9), [("squat", 60, 8)]), workout(day(5), [("squat", 65, 8)]), workout(day(1), [("squat", 70, 8)])]
        let lifted = LiftLoad.byWorkout(all)
        let bests = LiftLoad.bests(all)
        let shown = try all.map { LiftLoad.isStillBest(try XCTUnwrap(lifted[$0.id]?.first), in: bests) }
        XCTAssertEqual(shown, [false, false, true])
    }

    func testLeadIsTheLatestGain() {
        let all = [workout(day(9), [("squat", 60, 8), ("bench_press", 50, 8)]), workout(day(1), [("squat", 60, 8), ("bench_press", 55, 8)])]
        XCTAssertEqual(LiftLoad.lead(LiftLoad.latest(all))?.liftID, "bench_press")
        XCTAssertEqual(LiftLoad.lead(LiftLoad.latest([all[0]]))?.liftID, "squat")
        XCTAssertNil(LiftLoad.lead([]))
    }

    /// „Beenden“ ist nie gesperrt; ohne einen Satz fragt es nach dem Verwerfen statt nach dem Speichern.
    func testNothingToSave() {
        var current = ActiveWorkout(title: "A", entries: [LoggedExercise(liftID: "squat", sets: [LoggedSet(kg: 70)])])
        XCTAssertTrue(current.hasNothingToSave)
        current.entries[0].sets[0].reps = 8
        XCTAssertFalse(current.hasNothingToSave)
        current.entries[0].sets[0].done = true
        XCTAssertFalse(current.hasNothingToSave)
    }
}
