import XCTest
import PhotoCore
@testable import Haltungscheck

/// Die Bilder zum Gewicht (`LoadDrawing`) und alles, was sie rechnet: gezeichnet wird die echte Beladung, orange ist der Zuwachs.
@MainActor
final class LoadBarTests: XCTestCase {
    private func workout(daysAgo: Double, _ liftID: String, kg: Double?, reps: Int = 8) -> Workout {
        let start = Date.now.addingTimeInterval(-daysAgo * 86_400)
        let sets = [LoggedSet(kg: kg, reps: reps, done: true)]
        return Workout(start: start, end: start.addingTimeInterval(3_600), title: "T", entries: [LoggedExercise(liftID: liftID, sets: sets)])
    }

    /// Die übliche größte Scheibe zuerst. Kommt für zwei kleine eine größere drauf, ist nur ihr Anteil orange.
    func testPlatesAreTheRealLoadAndOrangeIsTheGain() {
        XCTAssertEqual(LoadBarMath.plates(load: 65, previous: 60, bar: 20), [LoadPlate(20), LoadPlate(2.5, fresh: 1)])
        XCTAssertEqual(LoadBarMath.plates(load: 70, previous: 65, bar: 20), [LoadPlate(20), LoadPlate(5, fresh: 0.5)])
        XCTAssertEqual(LoadBarMath.plates(load: 100, previous: 95, bar: 20), [LoadPlate(20), LoadPlate(20, fresh: 0.125)])
        XCTAssertEqual(LoadBarMath.plates(load: 90, previous: nil, bar: 20), [LoadPlate(20), LoadPlate(15)], "ohne letztes Mal nichts Neues")
        XCTAssertTrue(LoadBarMath.plates(load: 0, previous: nil, bar: 20).isEmpty)
    }

    /// Scheiben und Zahl sagen dasselbe: Zusammen ergeben sie das Gewicht je Seite, das Orange genau den Zuwachs je Seite.
    func testOrangeAddsUpToTheGain() {
        for load in stride(from: 22.5, through: 300, by: 2.5) {
            for step in [2.5, 5, 10, 20] where load - step >= 20 {
                let plates = LoadBarMath.plates(load: load, previous: load - step, bar: 20)
                XCTAssertEqual(plates.reduce(0.0) { $0 + $1.weight }, (load - 20) / 2, accuracy: 0.001, "\(load)")
                XCTAssertEqual(plates.reduce(0.0) { $0 + $1.weight * $1.fresh }, step / 2, accuracy: 0.001, "\(load) nach \(load - step)")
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
        let places: [LoadPlace] = [.welcome, .today, .set, .offer, .largeType, .alone, .step, .row, .slot]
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

    func testBendGrowsWithWeightAndStops() {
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

    func testRepRowOffersNeighboursOfLastTime() {
        XCTAssertEqual(AmountRow.values(around: 8, step: 1), [6, 7, 8, 9, 10])
        XCTAssertEqual(AmountRow.values(around: 1, step: 1), [1, 2, 3, 4, 5])
        XCTAssertTrue(AmountRow.shown(value: 20, anchor: 8, step: 1).contains(20))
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

    /// Bezahlseite: alle eigenen Routinen, freie Plätze offen benannt und genau ein Beispiel, das es noch nicht gibt.
    func testPaywallShowsOwnRoutinesAndOneMore() {
        func routine(_ plan: StarterPlan) -> Routine { Routine(name: plan.title, items: plan.items) }
        XCTAssertEqual(FreeLimits.routines, 3, "der Text der Bezahlseite nennt drei")
        let fresh = SetPaywall.Shelf(own: [])
        XCTAssertEqual(fresh.places.count, 3)
        XCTAssertTrue(fresh.places.allSatisfy { $0 == nil })
        XCTAssertEqual(fresh.next?.id, "full_a")

        let three = SetPaywall.Shelf(own: StarterPlan.all.prefix(3).map(routine))
        XCTAssertEqual(three.places.compactMap { $0?.name }, StarterPlan.all.prefix(3).map(\.title))
        XCTAssertEqual(three.next?.id, "lower", "der nächste Plan mit der Langhantel")
        XCTAssertTrue(three.isFourth)
        XCTAssertEqual(three.more.count, 3, "drei umrandete Scheiben")
        XCTAssertEqual(three.more.first?.id, three.next?.id)
        XCTAssertTrue(Set(three.more.map(\.id)).isDisjoint(with: StarterPlan.all.prefix(3).map(\.id)))

        let many = SetPaywall.Shelf(own: StarterPlan.all.map(routine))
        XCTAssertEqual(many.places.count, 3)
        XCTAssertFalse(many.isFourth)
        XCTAssertNil(many.next, "kein Beispiel für etwas, das es schon gibt")
    }

    /// Das Beispiel nennt die Langhantel-Übung zuerst und zeigt dazu eine Scheibe je Seite, ohne Zuwachs.
    func testPaywallExampleMatchesItsPicture() throws {
        let plan = try XCTUnwrap(StarterPlan.all.first { $0.id == "lower" })
        let lift = try XCTUnwrap(plan.barbellLift)
        XCTAssertEqual(lift.id, "romanian_deadlift")
        XCTAssertTrue(plan.liftNames().hasPrefix(lift.name))
        for unit in WeightUnit.allCases {
            let plates = LiftLoad.plates(kg: SetPaywall.onePlate(unit: unit), previous: nil, equipment: .barbell, unit: unit)
            XCTAssertEqual(plates.map(\.weight), [unit.plates.max() ?? 0])
            XCTAssertEqual(plates.first?.fresh, 0)
        }
    }
}
