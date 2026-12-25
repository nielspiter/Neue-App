import XCTest
import PhotoCore
@testable import Haltungscheck

/// Die Bilder zum Gewicht (`LoadDrawing`) und alles, was sie rechnet: was beim letzten Mal auflag, bleibt dunkel, orange kommt der Zuwachs dazu.
@MainActor
final class LoadBarTests: XCTestCase {
    private func workout(daysAgo: Double, _ liftID: String, kg: Double?, reps: Int = 8) -> Workout {
        let start = Date.now.addingTimeInterval(-daysAgo * 86_400)
        let sets = [LoggedSet(kg: kg, reps: reps, done: true)]
        return Workout(start: start, end: start.addingTimeInterval(3_600), title: "T", entries: [LoggedExercise(liftID: liftID, sets: sets)])
    }

    /// Die Beladung vom letzten Mal bleibt liegen, orange ist genau der Zuwachs je Seite, nie eine getauschte Scheibe.
    func testOldPlatesStayAndOnlyTheGainIsOrange() {
        XCTAssertEqual(LoadBarMath.plates(load: 65, previous: 60, bar: 20), [LoadPlate(20), LoadPlate(2.5, fresh: 1)])
        XCTAssertEqual(LoadBarMath.plates(load: 70, previous: 65, bar: 20), [LoadPlate(20), LoadPlate(2.5), LoadPlate(2.5, fresh: 1)])
        XCTAssertEqual(LoadBarMath.plates(load: 100, previous: 95, bar: 20), [LoadPlate(20), LoadPlate(15), LoadPlate(2.5), LoadPlate(2.5, fresh: 1)],
                       "keine orange 20er bei 5 kg mehr")
        XCTAssertEqual(LoadBarMath.plates(load: 90, previous: 85, bar: 20), [LoadPlate(20), LoadPlate(10), LoadPlate(2.5), LoadPlate(2.5, fresh: 1)])
        XCTAssertEqual(LoadBarMath.plates(load: 85, previous: 65, bar: 20), [LoadPlate(20), LoadPlate(10, fresh: 1), LoadPlate(2.5)], "innen die schwerste")
        XCTAssertEqual(LoadBarMath.plates(load: 90, previous: nil, bar: 20), [LoadPlate(20), LoadPlate(15)], "ohne letztes Mal nichts Neues")
        XCTAssertTrue(LoadBarMath.plates(load: 0, previous: nil, bar: 20).isEmpty)
    }

    /// Scheiben und Zahl sagen dasselbe: Zusammen ergeben sie das Gewicht je Seite. Eine Scheibe ist nie nur zum Teil neu, und die
    /// orangen wiegen genau so viel, wie heute je Seite dazukommt.
    func testPlatesAddUpAndSomethingIsNew() {
        for load in stride(from: 22.5, through: 300, by: 2.5) {
            for step in [2.5, 5, 10, 20] where load - step >= 20 {
                let plates = LoadBarMath.plates(load: load, previous: load - step, bar: 20)
                XCTAssertEqual(plates.reduce(0.0) { $0 + $1.weight }, (load - 20) / 2, accuracy: 0.001, "\(load)")
                XCTAssertTrue(plates.allSatisfy { $0.fresh == 0 || $0.fresh == 1 })
                XCTAssertTrue(plates.contains { $0.fresh == 1 }, "\(load) nach \(load - step)")
                let kept = plates.filter { $0.fresh == 0 }.reduce(0.0) { $0 + $1.weight }
                XCTAssertEqual(kept, (load - step - 20) / 2, accuracy: 0.001, "\(load) nach \(load - step)")
                let added = plates.filter { $0.fresh == 1 }.reduce(0.0) { $0 + $1.weight }
                XCTAssertEqual(added, step / 2, accuracy: 0.001, "\(load) nach \(load - step)")
            }
        }
    }

    func testNoInventedPlates() {
        XCTAssertTrue(LoadBarMath.plates(load: 21, previous: 20, bar: 20).isEmpty, "1 kg mehr lässt sich nicht laden")
        XCTAssertEqual(LoadBarMath.plates(load: 61, previous: 60, bar: 20), [LoadPlate(20)])
        XCTAssertTrue(LoadBarMath.plates(load: 65, previous: 70, bar: 20).allSatisfy { $0.fresh == 0 }, "Weniger als letztes Mal ist nie orange")
    }

    func testPoundsUseTheirOwnPlates() {
        let plates = LiftLoad.plates(kg: WeightUnit.lb.kilograms(from: 145), previous: WeightUnit.lb.kilograms(from: 135), equipment: .barbell, unit: .lb)
        XCTAssertEqual(plates.map(\.weight), [45, 5])
        XCTAssertEqual(plates.first?.fresh ?? 1, 0, accuracy: 0.001)
        XCTAssertEqual(plates.last?.fresh ?? 0, 1, accuracy: 0.001)
    }

    func testNeverMorePlatesThanFit() {
        XCTAssertLessThanOrEqual(LoadBarMath.plates(load: 600, previous: 580, bar: 20).count, LoadBarMath.mostPlates)
    }

    /// Kleine wie große Hanteln bleiben ganz im Bild und lassen Platz für die Zahl daneben.
    func testBarbellStaysInsideItsPicture() {
        let places: [LoadPlace] = [.welcome, .today, .set, .largeType, .alone, .spread, .step, .row, .slot]
        for place in places {
            for load in [30.0, 60, 70, 100, 142.5, 180, 300, 340] {
                let spots = LoadEnd(plates: LoadBarMath.plates(load: load, previous: nil, bar: 20), place: place).spots(in: place.size)
                let left = spots.map { $0.front.x - $0.radius * LoadEnd.lean }.min() ?? 0
                let right = spots.map { $0.front.x + $0.radius * LoadEnd.lean }.max() ?? 0
                XCTAssertGreaterThanOrEqual(left, place.clear * place.size.width, "\(place.size) mit \(load)")
                XCTAssertLessThanOrEqual(right, place.size.width, "\(place.size) mit \(load)")
            }
        }
    }

    /// Eine Hantel ohne festen Bund steht mittig, auch wenn nur kleine Scheiben darauf liegen.
    func testSmallBarbellsAreCentred() throws {
        for load in [30.0, 40, 60] {
            let end = LoadEnd(plates: LoadBarMath.plates(load: load, previous: nil, bar: 20), place: .alone)
            let spot = try XCTUnwrap(end.spots(in: LoadPlace.alone.size).first)
            XCTAssertEqual(spot.front.x, LoadPlace.alone.size.width / 2, accuracy: 30, "\(load)")
        }
    }

    /// Eine Langhantel sieht man nur, wo eine bewegt wird.
    func testEveryLiftHasItsOwnPicture() {
        func gear(_ id: String, _ kg: Double?) -> Gear { Gear.of(LiftLibrary.lift(id), kg: kg) }
        XCTAssertEqual(gear("squat", 70), .barbell)
        XCTAssertEqual(gear("squat", nil), .barbell)
        XCTAssertEqual(gear("ez_bar_curl", 30), .barbell)
        XCTAssertEqual(gear("db_bench_press", 20), .dumbbell)
        XCTAssertEqual(gear("kettlebell_swing", 16), .kettlebell)
        XCTAssertEqual(gear("lat_pulldown", 45), .stack)
        XCTAssertEqual(gear("leg_press", 80), .stack)
        XCTAssertEqual(gear("push_up", nil), .mat)
        XCTAssertEqual(gear("plank", nil), .mat)
        XCTAssertEqual(gear("pull_up", 10), .pin)
        XCTAssertEqual(gear("pull_up", 0), .mat)
        XCTAssertEqual(gear("running", nil), .watch)
    }

    func testStackLiftsItsPlates() {
        XCTAssertEqual(StackMath.raised(40), 8)
        XCTAssertEqual(StackMath.raised(5), 1)
        XCTAssertEqual(StackMath.raised(400), StackMath.plates - 1, "eine Platte bleibt immer liegen")
        XCTAssertEqual(StackMath.fresh(45, previous: 40), 1, accuracy: 0.001)
        XCTAssertEqual(StackMath.fresh(40, previous: 45), 0)
        XCTAssertEqual(StackMath.fresh(40, previous: nil), 0)
    }

    /// Die leere Stange ist gerade; ab 120 kg biegt sie sich nicht weiter.
    func testBendGrowsWithWeightAndStops() {
        XCTAssertEqual(LoadBarMath.bend(kg: 0), 0)
        XCTAssertEqual(LoadBarMath.bend(kg: 20), 0)
        XCTAssertEqual(LoadBarMath.bend(kg: 70), 0.5, accuracy: 0.0001)
        XCTAssertEqual(LoadBarMath.bend(kg: 120), 1, accuracy: 0.0001)
        XCTAssertLessThan(LoadBarMath.bend(kg: 40), LoadBarMath.bend(kg: 80))
        XCTAssertEqual(LoadBarMath.bend(kg: 120), LoadBarMath.bend(kg: 300), accuracy: 0.0001)
    }

    func testWorkoutsCompareWithTheBestBefore() {
        let first = workout(daysAgo: 7, "bench_press", kg: 60)
        let second = workout(daysAgo: 1, "bench_press", kg: 65)
        let lifted = LiftLoad.byWorkout([second, first])
        XCTAssertNil(lifted[first.id]?.first?.before)
        XCTAssertEqual(lifted[second.id]?.first?.before, 60)
        XCTAssertEqual(lifted[second.id]?.first?.isMore, true)
        XCTAssertEqual(WorkoutSummaryView.highlight(lifted[second.id] ?? [])?.liftID, "bench_press")
    }

    /// − und + gehen vom letzten Mal aus. Ohne jeden Wert setzt der erste Tipp eine übliche Zahl, statt bei 0 zu beginnen.
    func testRepsStepFromLastTime() {
        XCTAssertEqual(StepMath.next(8, start: 10, steps: 1, step: 1, snap: false), 9)
        XCTAssertEqual(StepMath.next(8, start: 10, steps: -1, step: 1, snap: false), 7)
        XCTAssertEqual(StepMath.next(nil, start: 10, steps: 1, step: 1, snap: false), 10)
        XCTAssertEqual(StepMath.next(nil, start: nil, steps: 1, step: 2.5, snap: false), 2.5)
        XCTAssertEqual(AmountStart.stored(LiftLibrary.lift("squat")), 10)
        XCTAssertEqual(AmountStart.stored(LiftLibrary.lift("plank")), 30)
        XCTAssertEqual(AmountStart.stored(LiftLibrary.lift("running")), 600)
    }

    /// Im Satz steht bis drei Scheiben jede einzeln, darüber das Alte und das Neue als Summe.
    func testSetNamesOldAndNew() throws {
        func parts(_ kg: Double, _ previous: Double?) throws -> [String] {
            let side = try XCTUnwrap(SideLoad.of(kg: kg, previous: previous, equipment: .barbell, unit: .kg))
            return SetLoad.parts(side).map { "\($0.weight)" + ($0.isNew ? " neu" : "") }
        }
        XCTAssertEqual(try parts(70, 65), ["20.0", "2.5", "2.5 neu"])
        XCTAssertEqual(try parts(90, 85), ["32.5", "2.5 neu"])
        XCTAssertEqual(try parts(97.5, nil), ["38.75"])
    }

    /// Eine Scheibe, die für das ganze Gewicht steht, ist nur zum Teil orange.
    func testUnknownLoadShowsOnlyItsShare() throws {
        let own = Lift(id: "custom.y", name: "Schlitten", muscle: .fullBody, equipment: .other, measure: .weightReps, technique: nil)
        let plate = try XCTUnwrap(LiftDrawing(lift: own, kg: 50, previous: 40).end(place: .alone).plates.first)
        XCTAssertEqual(plate.fresh, 0.2, accuracy: 0.001)
    }

    func testAdviceIsAlwaysOneLine() {
        XCTAssertEqual(AdviceText.line(advice: nil, offer: nil, measure: .weightReps, last: nil, easy: false), T("focus.first"))
        let last = LoggedSet(kg: 60, reps: 8, done: true)
        XCTAssertTrue(AdviceText.line(advice: nil, offer: nil, measure: .weightReps, last: last, easy: false).hasPrefix(T("focus.last")))
    }

    func testDatesAndPricesNeverBreak() {
        XCTAssertFalse(Date.now.dayMonth.contains(" "))
        XCTAssertFalse(SetPaywall.keepTogether("21,99 €").contains(" "))
    }

    func testWelcomeShowsOnceAndExplainsBothPlates() {
        XCTAssertTrue(SetfolioRoot.showsWelcome(welcomed: false, shotQuestion: 0))
        XCTAssertFalse(SetfolioRoot.showsWelcome(welcomed: true, shotQuestion: 0))
        XCTAssertTrue(AppSettings.keys.contains(SetfolioRoot.welcomedKey))
        XCTAssertFalse(AppRecipe.questions.contains { $0.id == "welcome" })
        for unit in WeightUnit.allCases {
            // Genau eine Scheibe vom letzten Mal und eine neue, sonst träfen die Beschriftungen nicht.
            let example = WelcomeView.example(unit: unit)
            let plates = LiftLoad.plates(kg: example.kg, previous: example.before, equipment: .barbell, unit: unit)
            XCTAssertEqual(plates.count, 2)
            XCTAssertEqual(plates.first?.fresh ?? 1, 0, accuracy: 0.001)
            XCTAssertEqual(plates.last?.fresh ?? 0, 1, accuracy: 0.001)
        }
    }

    /// Bezahlseite: genau ein Beispiel, das es noch nicht gibt.
    func testPaywallShowsOneMoreRoutine() {
        func routine(_ plan: StarterPlan) -> Routine { Routine(name: plan.title, items: plan.items) }
        XCTAssertEqual(FreeLimits.routines, 3, "der Text der Bezahlseite nennt drei")
        XCTAssertEqual(SetPaywall.Shelf(own: []).next?.id, "full_a")

        let three = SetPaywall.Shelf(own: StarterPlan.all.prefix(3).map(routine))
        XCTAssertEqual(three.next?.id, "lower", "der nächste Plan mit der Langhantel")
        XCTAssertTrue(three.isFourth)

        let many = SetPaywall.Shelf(own: StarterPlan.all.map(routine))
        XCTAssertFalse(many.isFourth)
        XCTAssertNil(many.next, "kein Beispiel für etwas, das es schon gibt")
    }

    /// Bis vier Übungen stehen alle da, sonst drei und die Zahl der übrigen.
    func testPaywallExampleListsItsLifts() throws {
        let lower = try XCTUnwrap(StarterPlan.all.first { $0.id == "lower" })
        let four = SetPaywall.Shelf.lines(lower)
        XCTAssertEqual(four.names, lower.items.map { LiftLibrary.lift($0.liftID).name })
        XCTAssertEqual(four.more, 0)
        XCTAssertEqual(SetPaywall.liftLine(lower), four.names.joined(separator: ", "))

        let upper = try XCTUnwrap(StarterPlan.all.first { $0.id == "upper" })
        let five = SetPaywall.Shelf.lines(upper)
        XCTAssertEqual(five.names.count, 3)
        XCTAssertEqual(five.more, 2)
        XCTAssertTrue(SetPaywall.liftLine(upper).hasSuffix(T("paywall.next.more", 2)))
    }

    /// Über dem Beispiel stehen die eigenen Routinen mit ihrer Nummer; leere Plätze sind als leer benannt, „gratis“ nur die ersten drei.
    func testPaywallCountsTheRoutines() {
        func names(_ count: Int) -> [Routine] { (0..<count).map { Routine(name: "R\($0 + 1)", items: []) } }
        let one = SetPaywall.Shelf(own: names(1))
        XCTAssertEqual(one.slots.map(\.name), ["R1", nil, nil])
        XCTAssertEqual(one.nextNumber, 4)
        let three = SetPaywall.Shelf(own: names(3))
        XCTAssertEqual(three.slots.map(\.number), [1, 2, 3])
        XCTAssertTrue(three.slots.allSatisfy(\.isFree))
        let five = SetPaywall.Shelf(own: names(5))
        XCTAssertEqual(five.slots.map(\.name), ["R3", "R4", "R5"])
        XCTAssertEqual(five.slots.map(\.isFree), [true, false, false])
        XCTAssertEqual(five.nextNumber, 6)
    }

    /// Im Verlauf liegen alle großen Scheiben auf einer Achse, egal wie viele davor stecken.
    func testHistoryPlatesShareOneAxis() {
        let spots = [60.0, 70, 90, 145].compactMap { load in
            LoadEnd(plates: LoadBarMath.plates(load: load, previous: nil, bar: 20), place: .row).spots(in: LoadPlace.row.size).first
        }
        XCTAssertEqual(spots.count, 4)
        XCTAssertTrue(spots.allSatisfy { abs($0.front.x - spots[0].front.x) < 0.01 })
    }
}
