import XCTest
import PhotoCore
@testable import Haltungscheck

/// Neue Gestaltung: erster Satz ohne altes Gewicht und die Aufnahme-Hilfe nach einem Video, das sich nicht beurteilen ließ.
@MainActor
final class FirstSetTests: XCTestCase {
    private func applies(_ id: String, kind: SetKind = .normal, old: Bool = false, done: Bool = false, bar: Double? = nil) -> Bool {
        FirstSetMath.applies(LiftLibrary.lift(id), kind: kind, hasOldWeight: old, hasDone: done, barKg: bar)
    }

    // MARK: Erster Satz

    func testOnlyBarbellLiftsWithoutAnOldWeight() {
        XCTAssertTrue(applies("front_squat"))
        XCTAssertFalse(applies("front_squat", kind: .warmup))
        XCTAssertFalse(applies("front_squat", old: true))
        XCTAssertFalse(applies("front_squat", done: true))
        XCTAssertTrue(applies("front_squat", done: true, bar: 15), "nur diese Seite kennt die andere Stange")
        for lift in LiftLibrary.all where lift.equipment != .barbell {
            XCTAssertFalse(applies(lift.id), lift.id)
        }
        for id in FirstSetMath.oneSided { XCTAssertFalse(applies(id), id) }
    }

    func testStartsWithTheBarTheAppKnows() {
        let lift = LiftLibrary.lift("front_squat")
        XCTAssertEqual(FirstSetMath.bar(nil, lift: lift, unit: .kg), 20)
        XCTAssertEqual(FirstSetMath.bar(nil, lift: lift, unit: .lb), 45)
        XCTAssertEqual(FirstSetMath.bar(15, lift: lift, unit: .kg), 15)
        XCTAssertEqual(FirstSetMath.stack(load: 20, bar: 20, placed: [], unit: .kg), [])
    }

    func testPlatesStayAsTheyWereTapped() {
        XCTAssertEqual(FirstSetMath.stack(load: 40, bar: 20, placed: [5, 5], unit: .kg), [5, 5])
        XCTAssertEqual(FirstSetMath.stack(load: 70, bar: 20, placed: [5, 20], unit: .kg), [20, 5])
        XCTAssertEqual(FirstSetMath.stack(load: 40, bar: 20, placed: [], unit: .kg), [10], "eingetippt")
        XCTAssertNil(FirstSetMath.stack(load: 15, bar: 20, placed: [], unit: .kg), "leichter als die Stange")
        XCTAssertNil(FirstSetMath.stack(load: 41, bar: 20, placed: [], unit: .kg), "lässt sich nicht laden")
    }

    func testSleeveHasAnEnd() {
        let full = Array(repeating: 20.0, count: LoadBarMath.mostPlates)
        XCTAssertFalse(FirstSetMath.canAdd(2.5, load: 380, stack: full, unit: .kg))
        XCTAssertTrue(FirstSetMath.canAdd(2.5, load: 340, stack: Array(full.dropLast()), unit: .kg))
    }

    /// Die größte Scheibe bleibt ganz im Bild, und links bleibt Platz für die Zahl.
    func testBarFitsBesideTheNumber() {
        for size in [CGSize(width: 375, height: 156), CGSize(width: 393, height: 270), CGSize(width: 440, height: 360)] {
            for stack in [[], [2.5], [20, 5], [20, 20, 20, 20, 10]] as [[Double]] {
                let place = FirstSetMath.place(size: size, stack: stack, unit: .kg, lift: 28)
                let end = LoadEnd(plates: stack.map { LoadPlate($0) }, place: place)
                XCTAssertGreaterThan(end.leftEdge(in: size), size.width * 0.45, "\(size) \(stack)")
                for spot in end.spots(in: size) {
                    XCTAssertGreaterThanOrEqual(spot.front.y - 28 - spot.radius, 0, "\(size) \(stack)")
                }
            }
        }
    }

    /// Alte gespeicherte Trainings kennen die Stange noch nicht.
    func testOldWorkoutsStillOpen() throws {
        let entry = LoggedExercise(liftID: "front_squat", sets: [LoggedSet()])
        let data = try JSONEncoder().encode(entry)
        XCTAssertFalse(String(decoding: data, as: UTF8.self).contains("barKg"))
        XCTAssertNil(try JSONDecoder().decode(LoggedExercise.self, from: data).barKg)
    }

    // MARK: Aufnahme-Hilfe

    func testGuideShowsTheWholeBody() {
        for exercise in Exercise.allCases {
            for size in [CGSize(width: 375, height: 200), CGSize(width: 393, height: 380), CGSize(width: 440, height: 400)] {
                let plan = FilmGuidePlan.make(FilmGuide.figure(exercise), size: size)
                let name = "\(exercise) \(size)"
                XCTAssertGreaterThanOrEqual(plan.frame.minX, 0, name)
                XCTAssertLessThanOrEqual(plan.frame.maxX, size.width, name)
                XCTAssertGreaterThan(plan.hip, plan.frame.minY, name)
                XCTAssertLessThan(plan.hip, plan.floor, name)
                for mark in plan.marks {
                    XCTAssertGreaterThanOrEqual(mark.x - plan.radius, 0, name)
                    XCTAssertLessThanOrEqual(mark.x + plan.radius, size.width, name)
                    XCTAssertLessThanOrEqual(mark.y + plan.radius, size.height, name)
                }
            }
        }
    }

    func testReasonOnlyWhenTheTitleDoesNotSayIt() {
        XCTAssertNil(VideoReportView.failReason(.tooFewFrames, exercise: .squat))
        let reason = VideoReportView.failReason(.unclear, exercise: .pushup) ?? ""
        for key in ["video.fail.unclear.d", "video.fail.pushup", "video.first20"] { XCTAssertTrue(reason.contains(T(key)), key) }
    }
}
