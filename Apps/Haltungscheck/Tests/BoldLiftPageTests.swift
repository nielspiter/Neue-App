import UIKit
import XCTest
import PhotoCore
@testable import Haltungscheck

/// Neue Übungs-Seite „Die Treppe“: was sie sagt und wo alles steht.
@MainActor
final class BoldLiftPageTests: XCTestCase {
    private func workout(_ days: Double, _ lift: String, kg: Double?, reps: Int = 8, sets: Int = 3, kind: SetKind = .normal) -> Workout {
        let start = Date(timeIntervalSince1970: 1_780_000_000 - days * 86_400)
        let all = (0..<sets).map { _ in LoggedSet(kind: kind, kg: kg, reps: reps, done: true) }
        return Workout(start: start, end: start.addingTimeInterval(3_000), title: "T", entries: [LoggedExercise(liftID: lift, sets: all)])
    }

    private func story(_ weights: [Double]) throws -> BoldLiftStory {
        let all = weights.enumerated().map { workout(Double(weights.count - $0.offset) * 7, "squat", kg: $0.element) }
        return try XCTUnwrap(BoldLiftStory.of(LiftLibrary.lift("squat"), workouts: all.reversed(), unit: .kg))
    }

    func testMoreSameAndLess() throws {
        let more = try story([60, 60, 65, 70])
        XCTAssertTrue(more.isMore)
        XCTAssertEqual(more.lines.more, T("more.by", WeightUnit.kg.format(5)))
        let same = try story([60, 65, 65])
        XCTAssertEqual(same.change, .same)
        XCTAssertNil(same.lines.more)
        let less = try story([60, 70, 65])
        XCTAssertEqual(less.change, .less)
        XCTAssertFalse(less.isMore, "ohne mehr kein Orange")
        XCTAssertNil(less.lines.more)
        XCTAssertTrue(less.lines.note.contains(WeightUnit.kg.format(70)))
    }

    func testOnlyTheLastTrainingsStandOnTheStairs() throws {
        let story = try story([40, 45, 50, 55, 60, 65])
        XCTAssertEqual(story.steps.map(\.value), [50, 55, 60, 65])
        XCTAssertEqual(story.trainings, 6)
    }

    func testFirstEmptyAndWarmup() throws {
        XCTAssertNil(BoldLiftStory.of(LiftLibrary.lift("squat"), workouts: []))
        XCTAssertNil(BoldLiftStory.of(LiftLibrary.lift("squat"), workouts: [workout(1, "squat", kg: 40, kind: .warmup)]))
        let first = try story([60])
        XCTAssertEqual(first.change, .first)
        XCTAssertEqual(first.sets, 3)
        XCTAssertNil(first.lines.more)
    }

    func testRepsAndTimeWithoutWeight() throws {
        let plank = LiftLibrary.lift("plank")
        let held = [workout(7, "plank", kg: nil, reps: 30), workout(1, "plank", kg: nil, reps: 45)]
        let story = try XCTUnwrap(BoldLiftStory.of(plank, workouts: held, unit: .kg))
        XCTAssertNil(story.kg)
        XCTAssertEqual(story.change, .more(SetText.time(15)))
        XCTAssertEqual(story.steps.map(\.value), [30, 45])
    }

    /// Die Vorlage: 60, 60, 65, 70 kg.
    func testHeightsMatchTheDesign() {
        XCTAssertEqual(BoldStairs.heights([60, 60, 65, 70], share: 1), [54, 54, 98, 142])
        XCTAssertEqual(BoldStairs.heights([60, 60, 65, 70], share: 0), [46, 46, 80, 114])
        XCTAssertEqual(BoldStairs.heights([60], share: 1), [142])
    }

    func testStairsGoDownWhenItWasLess() throws {
        let heights = BoldStairs.heights([60, 70, 65], share: 1)
        XCTAssertLessThan(heights[2], heights[1])
        XCTAssertGreaterThan(heights[2], heights[0])
        let last = BoldStairs.heights([70, 60], share: 0)
        XCTAssertGreaterThanOrEqual(last[1], 76, "die Beschriftung braucht Platz")
        XCTAssertGreaterThan(last[0], last[1])
        let tight = BoldStairs.heights([70, 65, 60], share: 0, room: 100)
        XCTAssertLessThanOrEqual(tight[0], 100, "Stufen laufen nicht in den Text darüber")
        XCTAssertGreaterThan(tight[1], tight[2])
        let equal = BoldStairs.heights([60, 60, 60], share: 0.5)
        XCTAssertEqual(Set(equal).count, 1)
    }

    /// Auf jedem iPhone steht jede Figur ganz im Bild, mit den Füßen auf ihrer Stufe, und die Zahl daneben hat Platz.
    func testEveryFigureStandsOnItsStep() throws {
        for id in ["squat", "deadlift", "bench_press", "barbell_row", "overhead_press", "lunge", "push_up", "plank", "lat_pulldown"] {
            let lift = LiftLibrary.lift(id)
            let art = try XCTUnwrap(BodyFigure.key(id)?.art)
            let stand = try XCTUnwrap(BoldStand.all[art], id)
            let image = try XCTUnwrap(UIImage(named: art), id)
            XCTAssertEqual(image.size.width / image.size.height, stand.size.width / stand.size.height, accuracy: 0.01, "Bild getauscht? \(id)")
            let kg: Double? = lift.measure == .weightReps ? 102.5 : nil
            for size in [CGSize(width: 375, height: 285), CGSize(width: 375, height: 354), CGSize(width: 402, height: 463), CGSize(width: 440, height: 560)] {
                for before in [90.0, 110] {
                    let all = [workout(9, id, kg: kg.map { _ in 95 }, reps: 5), workout(6, id, kg: kg.map { _ in before }, reps: Int(before / 10)),
                               workout(1, id, kg: kg, reps: 10)]
                    let story = try XCTUnwrap(BoldLiftStory.of(lift, workouts: all, unit: .kg))
                    let look = BoldLiftLook.of(lift: lift, story: story, size: size)
                    let lead = try XCTUnwrap(look.stairs.lead)
                    XCTAssertGreaterThanOrEqual(look.motif.minX + stand.footLeft * look.motif.width, lead.x, "\(id) \(size)")
                    XCTAssertLessThanOrEqual(look.motif.minX + stand.right * look.motif.width, size.width, "\(id) \(size)")
                    XCTAssertGreaterThanOrEqual(look.motif.minY + stand.top * look.motif.height, -0.5, "\(id) \(size)")
                    XCTAssertEqual(look.motif.minY + stand.bottom * look.motif.height, size.height - lead.height - 4, accuracy: 0.5)
                    XCTAssertEqual(look.stairs.boxes.first?.x ?? -1, lead.x / 3, accuracy: 0.5, "drei Trainings lassen links eine Stufe frei")
                    XCTAssertGreaterThanOrEqual(look.number, 34, "\(id) \(size)")
                }
            }
        }
    }

    func testGearStandsOnTheStep() {
        let size = CGSize(width: 180, height: 140)
        for id in ["front_squat", "goblet_squat", "leg_press", "pull_up"] {
            let bottom = BoldGearStand.bottom(lift: LiftLibrary.lift(id), kg: 40, size: size)
            XCTAssertGreaterThan(bottom, 70, id)
            XCTAssertLessThanOrEqual(bottom, 141, id)
        }
    }

    func testSceneTakesWhatIsLeft() {
        XCTAssertEqual(BoldLiftFold.scene(viewport: 700, others: 260), 440)
        XCTAssertEqual(BoldLiftFold.scene(viewport: 500, others: 300), BoldLiftScene.least)
        XCTAssertEqual(BoldLiftFold.scene(viewport: 1_200, others: 260), BoldLiftScene.most)
    }

    func testShotVariants() {
        let all = DemoLog.workouts(withToday: true)
        XCTAssertEqual(DemoLog.varied(all, keep: 0, lighter: false, asLift: nil).count, 7)
        let one = DemoLog.varied(DemoLog.workouts(withToday: true), keep: 1, lighter: true, asLift: "front_squat")
        XCTAssertEqual(one.count, 1)
        XCTAssertEqual(one.first?.entries.first?.liftID, "front_squat")
        XCTAssertEqual(one.first?.entries.first?.sets.first?.kg, 60)
    }
}
