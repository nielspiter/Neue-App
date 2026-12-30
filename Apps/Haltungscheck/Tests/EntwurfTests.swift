import UIKit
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
        XCTAssertEqual(WeightUnit.kg.moved(all), 26_239)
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
    }

    func testOrangeOnlyWhenThisWeekIsMore() {
        XCTAssertEqual(WeekBars.gain([6_000, 7_500]), 0.2, accuracy: 0.0001)
        XCTAssertEqual(WeekBars.gain([7_500, 6_000]), 0)
        XCTAssertEqual(WeekBars.gain([0, 6_000]), 0)
        XCTAssertEqual(WeekBars.gain([]), 0)
        XCTAssertEqual(StatsPeriod.months3.weeks(first: nil), 13)
        // 100 Tage berühren je nach Wochentag 15 oder 16 Kalenderwochen; genau und samt Summe in `NachpruefungTests`.
        XCTAssertEqual(StatsPeriod.all.weeks(first: day(100)), LogMath.weekCount(from: day(100), to: .now))
        XCTAssertEqual(StatsPeriod.all.weeks(first: day(98)), 15)
    }

    // MARK: Training

    func testSideLoadNamesRealPlates() {
        XCTAssertEqual(SideLoad.of(kg: 70, previous: 65, equipment: .barbell, unit: .kg), SideLoad(side: 25, plus: 2.5, bar: 20, plates: [LoadPlate(20), LoadPlate(2.5), LoadPlate(2.5, fresh: 1)]))
        XCTAssertEqual(SideLoad.of(kg: 70, previous: nil, equipment: .barbell, unit: .kg)?.plus, 0)
        XCTAssertNil(SideLoad.of(kg: 71, previous: nil, equipment: .barbell, unit: .kg), "geht nicht auf, also keine falsche Angabe")
        XCTAssertNil(SideLoad.of(kg: 20, previous: nil, equipment: .barbell, unit: .kg))
        XCTAssertNil(SideLoad.of(kg: 24, previous: nil, equipment: .dumbbell, unit: .kg))
    }

    /// Überall derselbe Satz mit dem Unterschied je Seite; so viel wiegen auch die orangen Scheiben.
    func testSideTextNamesTheDifference() {
        func text(_ kg: Double, _ previous: Double?, _ equipment: Equipment = .barbell) -> String? {
            SideLoad.moreText(kg: kg, previous: previous, equipment: equipment, unit: .kg)
        }
        XCTAssertEqual(text(70, 65), T("plates.more", WeightUnit.kg.label(LogMath.kg(2.5))), "eine 2,5er kommt dazu")
        XCTAssertEqual(text(30, 15), T("plates.more", WeightUnit.kg.label("5")), "unter der leeren Stange zählt die Stange")
        XCTAssertNil(text(70, 70))
        XCTAssertNil(text(65, 70), "weniger ist nie mehr")
        XCTAssertNil(text(70, nil))
        XCTAssertNil(text(71, 65), "lässt sich nicht laden")
        XCTAssertNil(text(24, 22, .dumbbell))
    }

    /// Unterarmstütz steht in jedem Training A; ein Satz blieb kürzer, also schlägt die Startseite dort keine Steigerung vor.
    func testDemoPlansAreCompleteAndPlankHolds() throws {
        let all = DemoLog.workouts(withToday: false)
        for item in all { XCTAssertEqual(item.entries.count, 4) }
        let plan = try XCTUnwrap(StarterPlan.all.first { $0.id == "full_a" })
        let planned = PlannedLift.list(plan.items, workouts: all, custom: [], unit: .kg)
        XCTAssertEqual(planned.map(\.number), ["65", LogMath.kg(52.5), LogMath.kg(47.5), "30"], "das Gewicht vom letzten Mal")
        XCTAssertEqual(planned.map(\.offer), [T("next.offer", WeightUnit.kg.format(70)), T("next.offer", WeightUnit.kg.format(55)), nil, nil])
        XCTAssertTrue(planned.allSatisfy { $0.note == nil })
    }

    /// In der Pause steht „8 × 70 kg“, ohne Gewicht wie sonst auch.
    func testRestNamesTheLoad() {
        XCTAssertEqual(SetText.load(LoggedSet(kg: 70, reps: 8), measure: .weightReps), T("set.text.repskg", 8, WeightUnit.current.format(70)))
        XCTAssertEqual(SetText.load(LoggedSet(reps: 12), measure: .reps), T("set.text.reps", 12))
        XCTAssertEqual(SetText.load(LoggedSet(reps: 30), measure: .time), T("set.text.time", 30))
    }

    /// Die Stufen stehen bündig: links, mittig, rechts.
    func testClimbAlignsWithBothEdges() {
        XCTAssertEqual((0..<3).map { ClimbRow.side($0, of: 3) }, [.leading, .center, .trailing])
        XCTAssertEqual((0..<2).map { ClimbRow.side($0, of: 2) }, [.leading, .trailing])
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

    /// Das fertige Beispielbild trägt seine Linien genau auf den Gelenken: im Bild gemessen 110°, das Bild so hoch und breit wie sein Platz.
    func testExamplePictureCarriesItsOwnAngles() throws {
        let pose = DemoArt.pose(.example())
        let measured = AngleMath.measure(pose, aspect: DemoArt.aspect)
        XCTAssertEqual(try XCTUnwrap(measured[.knee]), 110, accuracy: 0.5)
        XCTAssertEqual(try XCTUnwrap(measured[.hip]), 88.4, accuracy: 0.5)
        XCTAssertEqual(try XCTUnwrap(measured[.trunkLean]), 40, accuracy: 0.5)
        // Am Bild ausgemessen: Knie und Schulter als Anteil des fertigen Bildes. Die Punkte müssen auch nach dem Einpassen dort liegen.
        let example = BodyFigure.example()
        let area = CGRect(x: 0, y: 0, width: 300, height: 300)
        let place = example.artRect(example.frame(in: area))
        let placed = example.pose(in: area, of: area.size)
        let knee = try XCTUnwrap(placed.knee)
        XCTAssertEqual((CGFloat(knee.x) * 300 - place.minX) / place.width, 0.466, accuracy: 0.0005)
        XCTAssertEqual((CGFloat(knee.y) * 300 - place.minY) / place.height, 0.670, accuracy: 0.0005)
        let shoulder = try XCTUnwrap(placed.shoulder)
        XCTAssertEqual((CGFloat(shoulder.x) * 300 - place.minX) / place.width, 0.527, accuracy: 0.0005)
        XCTAssertEqual((CGFloat(shoulder.y) * 300 - place.minY) / place.height, 0.306, accuracy: 0.0005)
        // Dasselbe gilt für jedes Bild im Technik-Check: Gelenke liegen im Bild, das Bild ist nicht verzerrt.
        for figure in [example, BodyFigure.example(start: true)] + Exercise.allCases.map({ BodyFigure.standard($0) }) {
            let joints = try XCTUnwrap(figure.joints)
            for joint in [joints.head, joints.shoulder, joints.elbow, joints.wrist, joints.hip, joints.knee, joints.ankle] {
                let joint = try XCTUnwrap(joint)
                XCTAssertTrue((0...1).contains(joint.x) && (0...1).contains(joint.y))
            }
            let name = try XCTUnwrap(figure.art)
            let image = try XCTUnwrap(UIImage(named: name), name)
            let place = figure.artRect(figure.frame(in: CGRect(x: 0, y: 0, width: 300, height: 300)))
            XCTAssertEqual(image.size.width / image.size.height, place.width / place.height, accuracy: 0.02, name)
        }
    }

    /// Die Ziellinie beginnt und endet mit einem ganzen Strich.
    func testGoalLineHasWholeDashes() throws {
        let dashes = TargetLimb.dashes(from: .zero, to: CGPoint(x: 100, y: 0), dash: 8, gap: 10)
        XCTAssertEqual(dashes.count, 6)
        XCTAssertEqual(try XCTUnwrap(dashes.first).from.x, 0, accuracy: 0.01)
        XCTAssertEqual(try XCTUnwrap(dashes.last).to.x, 100, accuracy: 0.01)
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
        // Das Beispiel samt Scheitel und Scheibe: Das fertige Bild beginnt über dem Kopf und muss mit Luft in den Platz passen.
        let example = BodyFigure.example()
        // Fläche und Rand wie im Beispielbild (600 × 800).
        let canvas = CGSize(width: 600, height: 800)
        let area = CGRect(x: 46, y: 80, width: 508, height: 690)
        let art = example.artRect(example.frame(in: area))
        let seen = example.pose(in: area, of: canvas)
        for height in [CGFloat(228), 300, 330] {
            let frame = StageFrame.rect(in: CGSize(width: 393, height: height), aspect: 0.75, pose: seen, fill: 0.92)
            // Der Scheitel liegt 12 % unter der Oberkante des Bildes (am Bild gemessen), die Sohle bei 97 %.
            let sole = frame.minY + (art.minY + 0.97 * art.height) / canvas.height * frame.height
            XCTAssertLessThan(sole, height, "Schuhe bleiben im Bild")
            let crown = frame.minY + (art.minY + 0.12 * art.height) / canvas.height * frame.height
            XCTAssertGreaterThan(crown, 10, "Kopf stößt nicht an die Oberkante")
        }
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
            let hand = figure.hand
            if figure.load == .none {
                XCTAssertLessThan(hand.y, 0.05, "\(exercise): Hand am Boden")
            } else {
                XCTAssertLessThan(hand.distance(figure.grip), 0.04, "\(exercise): Hand an der Stange")
            }
            XCTAssertEqual(figure.hip.distance(figure.shoulder), BodyFigure.trunk, accuracy: 0.001)
            XCTAssertEqual(figure.knee.distance(figure.hip), BodyFigure.thigh, accuracy: 0.001)
        }
    }

    /// Jede Übung mit Bewegungsbild gibt es in der Bibliothek, der blaue Muskel ist ihr Hauptmuskel, und die Hände halten die Last.
    func testMotionFitsTheExercise() throws {
        let ids = ["squat", "deadlift", "bench_press", "barbell_row", "overhead_press", "lunge", "push_up", "plank", "lat_pulldown"]
        for id in ids {
            let poses = BodyFigure.motion(id)
            XCTAssertEqual(poses.count, id == "plank" ? 1 : 2, id)
            let lift = try XCTUnwrap(ExerciseLibrary.exercise(id: id), id)
            for pose in poses {
                XCTAssertEqual(pose.muscle, lift.primary, id)
                XCTAssertEqual(pose.hip.distance(pose.knee), BodyFigure.thigh, accuracy: 0.001, id)
                if pose.load == .none {
                    XCTAssertLessThan(pose.hand.y, 0.05, id)
                } else {
                    XCTAssertLessThan(pose.hand.distance(pose.grip), 0.001, id)
                }
            }
        }
        XCTAssertTrue(BodyFigure.motion("leg_press").isEmpty)
        XCTAssertNil(BodyFigure.key("leg_press"))
        XCTAssertNil(BodyFigure.standard(.squat).muscle, "im Technik-Check zählt nur der Winkel")
    }

    /// Zu jeder festen Haltung liegt ein fertiges Bild im Katalog, das genau so breit und hoch ist, wie es gezeigt wird.
    func testEveryPoseHasItsPicture() throws {
        let ids = ["squat", "deadlift", "bench_press", "barbell_row", "overhead_press", "lunge", "push_up", "plank", "lat_pulldown"]
        let figures = ids.flatMap { BodyFigure.motion($0) } + Exercise.allCases.map { BodyFigure.standard($0) }
        for figure in figures {
            let name = try XCTUnwrap(figure.art)
            let image = try XCTUnwrap(UIImage(named: name), name)
            let place = figure.artRect(figure.frame(in: CGRect(x: 0, y: 0, width: 300, height: 300)))
            XCTAssertEqual(image.size.width / image.size.height, place.width / place.height, accuracy: 0.02, name)
        }
        XCTAssertNil(BodyFigure.squat(kneeAngle: 110).art, "gemessene Winkel werden gezeichnet")
    }

    /// Die Muskeltafel hat für jede Gruppe ein Bild; nur Ausdauer zeigt die Uhr.
    func testEveryMuscleHasItsPicture() throws {
        for muscle in MuscleGroup.allCases where muscle != .cardio {
            let name = try XCTUnwrap(MuscleTile.picture(muscle))
            XCTAssertNotNil(UIImage(named: name), name)
        }
        XCTAssertNil(MuscleTile.picture(.cardio))
        XCTAssertNotNil(UIImage(named: "figur-stand"))
    }

    /// Der Monat auf „Ich“: jeder Tag ein Punkt, voll nur die mit Training in diesem Monat.
    func testMonthDotsMarkTrainedDays() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))
        calendar.firstWeekday = 2
        func day(_ month: Int, _ day: Int) throws -> Date {
            try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 18)))
        }
        // Der 1. Dezember 2026 ist ein Dienstag.
        let days = MonthDots.days(try day(12, 25), trained: [try day(12, 1), try day(12, 25), try day(11, 3)], calendar: calendar)
        XCTAssertEqual(days.count, 31)
        XCTAssertEqual(days[0].column, 1)
        XCTAssertEqual(days.enumerated().filter { $0.element.trained }.map { $0.offset + 1 }, [1, 25])
        XCTAssertEqual(days[24].row, 3)
    }

    /// Vier Trainings mit genug Abstand tragen alle ihr Datum, dichter liegende nicht.
    func testChartNamesEveryDayThatFits() {
        let dates = [0, 7, 14, 20].map { Date(timeIntervalSinceReferenceDate: Double($0) * 86_400 + 43_200) }
        XCTAssertEqual(ChartDays.marks(dates, atMost: 4), dates.map { ChartDays.day($0) })
        let close = [0, 1, 14, 20].map { Date(timeIntervalSinceReferenceDate: Double($0) * 86_400 + 43_200) }
        XCTAssertLessThan(ChartDays.marks(close, atMost: 4).count, 4)
    }

    /// Der helle Rand der Ziellinie beginnt erst, wo sie das rote Glied nicht mehr berührt.
    func testGoalLineStaysClearOfTheLimb() {
        let start = TargetLimb.clear(.zero, end: CGPoint(x: 100, y: 0), now: CGPoint(x: 80, y: 60), gap: 6)
        XCTAssertEqual(start.x, 14, accuracy: 0.01)
        let narrow = TargetLimb.clear(.zero, end: CGPoint(x: 100, y: 0), now: CGPoint(x: 100, y: 5), gap: 7)
        XCTAssertEqual(narrow.x, 60, accuracy: 0.01)
    }

    /// Bei wenigen Grad Abstand beginnt die Ziellinie erst hinter dem roten Glied und bleibt vor dem Wort „Ziel“.
    func testGoalLineMayStartBeyondTheLimb() {
        let start = TargetLimb.clear(.zero, end: CGPoint(x: 100, y: 0), now: CGPoint(x: 100, y: 3), gap: 7, most: 1.1)
        XCTAssertEqual(start.x, 110, accuracy: 0.01)
        XCTAssertLessThan(1.1, TargetLimb.lineReach)
    }

    /// Mehr offene Skalen lassen dem Bild weniger Höhe, aber nie zu wenig.
    func testStageLeavesRoomForTheNote() {
        XCTAssertEqual(TechniqueStage.height(room: 600), 246, accuracy: 0.01)
        XCTAssertEqual(TechniqueStage.height(room: 600, scales: 3), 200, accuracy: 0.01)
        XCTAssertEqual(TechniqueStage.height(room: 1_000), 300, accuracy: 0.01)
    }

    /// Der nahe Ausschnitt füllt seine Kachel immer ganz.
    func testMuscleCloseUpLeavesNoGap() {
        for muscle in MuscleGroup.allCases {
            let near = MuscleTile.closeUp(muscle)
            XCTAssertGreaterThanOrEqual(near.zoom, 1)
            for spot in [near.x, near.y] {
                let shift = MuscleTile.shift(spot, zoom: near.zoom, side: 100)
                XCTAssertLessThanOrEqual(shift, 0)
                XCTAssertGreaterThanOrEqual(shift + near.zoom * 100, 99.99)
            }
        }
    }

    func testExampleWeekHasAsManyDaysAsChosen() {
        for times in 0...5 {
            XCTAssertEqual(QuestionsView.exampleWeek(times: times).filter(\.trained).count, times)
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
    }

    /// „Ziel“ steht in der Richtung der Linie und bleibt im Bild.
    func testGoalLineReachesBeyondTheLimb() {
        let far = TargetLimb.beyond(PosePoint(x: 0.4, y: 0.6), from: PosePoint(x: 0.6, y: 0.7), by: 1.5)
        XCTAssertEqual(far.x, 0.3, accuracy: 0.001)
        XCTAssertEqual(far.y, 0.55, accuracy: 0.001)
        XCTAssertEqual(TargetLimb.beyond(PosePoint(x: 0.1, y: 0.5), from: PosePoint(x: 0.9, y: 0.5), by: 2).x, 0, accuracy: 0.001)
        XCTAssertLessThan(TargetLimb.lineReach, TargetLimb.labelReach, "Das Wort steht frei hinter dem Ende der Linie")
    }

    /// Links sehr leicht, rechts sehr schwer, jedes Feld mit eigenem Wort.
    func testEffortScaleRunsFromEasyToHard() {
        XCTAssertEqual(Feeling.scale, [5, 4, 3, 2, 1])
        XCTAssertEqual(Set(Feeling.scale.map(Feeling.label)).count, 5)
    }

    // MARK: Runde 3

    /// Der Weg zum Rekord steigt immer; jede Stufe trägt den Tag, an dem ihr Gewicht zuerst fiel.
    func testClimbOnlyRises() {
        func climb(_ kg: [Double]) -> [WorkoutSummaryView.Step] {
            WorkoutSummaryView.climb(kg.enumerated().map { (date: Date(timeIntervalSinceReferenceDate: Double($0.offset)), kg: $0.element) })
        }
        XCTAssertEqual(climb([60, 60, 65, 70]).map(\.kg), [60, 65, 70])
        XCTAssertEqual(climb([60, 60, 65, 70]).map { $0.date.timeIntervalSinceReferenceDate }, [0, 2, 3])
        XCTAssertEqual(climb([50, 60, 65, 62.5, 70]).map(\.kg), [60, 65, 70])
        XCTAssertEqual(climb([50, 60, 65, 62.5, 70]).map(\.before), [50, 60, 65])
        XCTAssertEqual(climb([70]).map(\.kg), [70])
    }

    /// „So schwer war deine Kniebeuge noch nie“, aber „dein Kreuzheben“; bei eigenen Übungen bleibt das Fürwort weg.
    func testHeaviestSentenceUsesTheRightWord() {
        let own = Lift(id: "custom.x", name: "Zirkel", muscle: .fullBody, equipment: .other, measure: .weightReps, technique: nil)
        XCTAssertEqual(WorkoutSummaryView.neverTitle(LiftLibrary.lift("squat"), language: "de"), T("summary.never.her", LiftLibrary.lift("squat").name))
        XCTAssertEqual(WorkoutSummaryView.neverTitle(LiftLibrary.lift("deadlift"), language: "de"), T("summary.never.his", LiftLibrary.lift("deadlift").name))
        XCTAssertEqual(WorkoutSummaryView.neverTitle(own, language: "de"), T("summary.never", "Zirkel"))
        XCTAssertEqual(WorkoutSummaryView.neverTitle(LiftLibrary.lift("squat"), language: "fr"), T("summary.never", LiftLibrary.lift("squat").name))
    }

    /// Im Verlauf stehen immer die ersten zwei Übungen des Tages, der Rest mit Namen.
    func testHistoryAlwaysShowsTheFirstTwoLifts() {
        let all = DemoLog.workouts(withToday: true)
        let lifted = LiftLoad.byWorkout(all)
        for item in all {
            let list = lifted[item.id] ?? []
            XCTAssertEqual(TimelineRow.picked(list).map(\.liftID), Array(item.entries.map(\.liftID).prefix(2)))
        }
        XCTAssertEqual(TimelineRow.others(all[5].entries, lifted: lifted[all[5].id] ?? []), ["lat_pulldown", "lunge"])
        XCTAssertEqual(TimelineRow.rest(["A", "B", "C"]), T("history.also.more", "A", 2))
        XCTAssertEqual(TimelineRow.rest(["A", "B"]), T("history.also.two", "A", "B"))
        XCTAssertEqual(TimelineRow.rest(["A"]), T("history.also.one", "A"))
        XCTAssertNil(TimelineRow.rest([]))
    }

    /// Ein Bild im Verlauf gibt es nur bei einem neuen Bestgewicht, und nur zu einer Übung, die mit Gewicht dasteht.
    func testHistoryPictureOnlyForARecord() {
        let same = LiftLoad.Lifted(liftID: "squat", kg: 60, before: 60)
        let first = LiftLoad.Lifted(liftID: "bench_press", kg: 50, before: nil)
        let more = LiftLoad.Lifted(liftID: "barbell_row", kg: 50, before: 47.5)
        XCTAssertNil(TimelineRow.pictured([same, first]))
        XCTAssertEqual(TimelineRow.pictured([same, more])?.liftID, "barbell_row")
        XCTAssertNil(TimelineRow.pictured([same, first, more]))
        XCTAssertNil(TimelineRow.pictured([]))
    }

    /// Unter der Linie stehen nur Tage mit einem Punkt, ohne Uhrzeit, damit der Punkt genau über seinem Datum liegt.
    func testChartDatesSitUnderTheirPoints() throws {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date(timeIntervalSinceReferenceDate: 700_000_000))
        func evening(_ days: Int) throws -> Date {
            let day = try XCTUnwrap(calendar.date(byAdding: .day, value: days, to: start))
            return try XCTUnwrap(calendar.date(bySettingHour: 18, minute: 2, second: 0, of: day))
        }
        let dates = try [0, 7, 14, 20].map(evening)
        let days = dates.map { ChartDays.day($0) }
        XCTAssertEqual(ChartDays.marks(dates), [days[0], days[1], days[3]])
        XCTAssertEqual(ChartDays.marks(dates, atMost: 2), [days[0], days[3]])
        XCTAssertEqual(ChartDays.marks(try [0, 1, 20].map(evening)), [days[0], days[3]], "Daten dürfen sich nicht überdecken")
        XCTAssertEqual(ChartDays.marks([dates[0], dates[0]]), [days[0]])
        XCTAssertTrue(ChartDays.marks([]).isEmpty)
    }

    /// Technik-Ergebnis: Offen steht nur, was neben dem Ziel liegt; ohne Abweichung alles.
    func testOnlyTheMissedAngleStaysOpen() {
        let missed = AngleVerdict.split([angle(.knee, 110), angle(.hip, 95), angle(.trunkLean, 40)])
        XCTAssertEqual(missed.open.map(\.joint), [.knee])
        XCTAssertEqual(missed.fine.map(\.joint), [.hip, .trunkLean])
        let clean = AngleVerdict.split([angle(.knee, 90), angle(.hip, 90)])
        XCTAssertEqual(clean.open.count, 2)
        XCTAssertTrue(clean.fine.isEmpty)
    }

    /// Die Bilder im Fragebogen zeigen Geräte, nie eine Beladung, und nur bei der Frage nach dem Ort.
    func testQuestionPicturesShowGearOnly() {
        XCTAssertEqual(QuestionsView.gear(question: "equipment", option: "gym").map { Gear.of($0, kg: nil) }, [.dumbbell])
        XCTAssertEqual(QuestionsView.gear(question: "equipment", option: "home").map { Gear.of($0, kg: nil) }, [.mat])
        XCTAssertEqual(QuestionsView.gear(question: "equipment", option: "both").count, 2)
        XCTAssertTrue(QuestionsView.gear(question: "pain", option: "no").isEmpty)
    }

    /// „Als Routine speichern“ nur nach einem freien Training, zu dem es noch keine gleiche Routine gibt.
    func testKeepAsRoutineOnlyWhenItIsNew() {
        let free = workout(day(0), [("squat", 60, 8), ("plank", nil, 30)])
        XCTAssertTrue(WorkoutSummaryView.canKeep(free, routines: []))
        let same = Routine(name: "A", items: LogMath.routineItems(from: free.entries))
        XCTAssertFalse(WorkoutSummaryView.canKeep(free, routines: [same]))
        let planned = workout(day(0), [("squat", 60, 8)])
        planned.routineID = UUID()
        XCTAssertFalse(WorkoutSummaryView.canKeep(planned, routines: []))
    }

    /// Lange Wörter trennen nur zwischen ihren Teilen, kurze gar nicht.
    func testWordsBreakBetweenTheirParts() {
        XCTAssertEqual("Schulterdrücken".softHyphens, "Schulter\u{00AD}drücken")
        XCTAssertEqual("Rudern vorgebeugt".softHyphens, "Rudern vorgebeugt")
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
