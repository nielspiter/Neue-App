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
        XCTAssertEqual(LoadBarMath.plates(load: 100, previous: 95, bar: 20), [LoadPlate(25), LoadPlate(10), LoadPlate(2.5), LoadPlate(2.5, fresh: 1)],
                       "keine orange 20er bei 5 kg mehr")
        XCTAssertEqual(LoadBarMath.plates(load: 90, previous: 85, bar: 20), [LoadPlate(25), LoadPlate(5), LoadPlate(2.5), LoadPlate(2.5, fresh: 1)])
        XCTAssertEqual(LoadBarMath.plates(load: 85, previous: 65, bar: 20), [LoadPlate(20), LoadPlate(10, fresh: 1), LoadPlate(2.5)], "innen die schwerste")
        XCTAssertEqual(LoadBarMath.plates(load: 90, previous: nil, bar: 20), [LoadPlate(25), LoadPlate(10)], "ohne letztes Mal nichts Neues")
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
        let places: [LoadPlace] = [.welcome, .today, .set, .largeType, .alone, .spread, .row, .slot]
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

    /// Größte Schrift: Am festen Kaufknopf stehen Betrag, Zeitraum und Verlängerung.
    func testBuyButtonNamesPriceAndRenewal() {
        for days in [0, 7] {
            let offer = SetPaywall.Offer(id: "y", isYearly: true, price: "21,99 €", perMonth: nil, trialDays: days)
            let line = offer.renewalLine
            XCTAssertTrue(line.contains("21,99\u{00A0}€") && line.contains(offer.period), line)
            XCTAssertTrue(line.hasSuffix(T("paywall.renewsLine", "")), line)
            XCTAssertFalse(line.contains("%"), line)
        }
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

    /// Bezahlseite: so viele volle Scheiben, wie Routinen gratis sind, danach drei umrandete, alle im Bild.
    func testPaywallBarCountsTheFreeRoutines() throws {
        XCTAssertEqual(FreeLimits.routines, 3)
        XCTAssertTrue(T("paywall.bar.free", FreeLimits.routines).contains("3"))
        for width in [375.0, 393, 440] {
            let fronts = RoutineBar.fronts(width: CGFloat(width))
            XCTAssertEqual(fronts.map(\.isFree), [true, true, true, false, false, false])
            XCTAssertEqual(fronts.map(\.x), fronts.map(\.x).sorted())
            // Die vorderste Scheibe ist so schräg gesehen höchstens halb so breit wie ihr Radius und bleibt im Bild.
            let radius = CGFloat(width) * 0.255
            XCTAssertLessThan(try XCTUnwrap(fronts.last).x + radius * LoadEnd.lean, CGFloat(width))
        }
        XCTAssertEqual(RoutineBar.fronts(width: 393, free: 5).filter(\.isFree).count, 5)
    }

    /// Statistik: Eine Scheibe steht immer für dieselbe runde Menge, höchstens acht je Woche; orange beginnt genau bei der Vorwoche.
    func testWeekStackCountsPlates() {
        XCTAssertEqual(WeekStack.step(7_780), 1_000, accuracy: 0.001)
        XCTAssertEqual(WeekStack.step(8_000), 1_000, accuracy: 0.001)
        XCTAssertEqual(WeekStack.step(8_001), 2_000, accuracy: 0.001)
        XCTAssertEqual(WeekStack.step(300), 50, accuracy: 0.001)
        XCTAssertEqual(WeekStack.step(0), 1)
        let more = WeekStack.slabs(3_500, before: 2_400, step: 1_000)
        XCTAssertEqual(more.map(\.upTo), [1_000, 2_000, 2_400, 3_000, 3_500])
        XCTAssertEqual(more.map(\.isNew), [false, false, false, true, true])
        XCTAssertTrue(WeekStack.slabs(2_000, before: 2_400, step: 1_000).allSatisfy { !$0.isNew })
        XCTAssertEqual(WeekStack.slabs(2_000, before: 0, step: 1_000).count, 2)
        XCTAssertTrue(WeekStack.slabs(0, before: 2_400, step: 1_000).isEmpty)
    }

    /// Der Satz unter der großen Zahl nennt den gewählten Zeitraum.
    func testStatsNameTheirPeriod() {
        for metric in LogMath.WeeklyMetric.allCases {
            let texts = StatsPeriod.allCases.map { metric.sum($0) }
            XCTAssertEqual(Set(texts).count, texts.count)
            for (period, text) in zip(StatsPeriod.allCases, texts) { XCTAssertTrue(text.contains(period.phrase)) }
        }
    }

    /// Pause: Der Ring wird vom Start an kürzer, und die Zeit passt in die Vertiefung der Scheibe, auch „10:00“.
    func testRestPlateShowsWhatIsLeft() {
        let start = Date(timeIntervalSinceReferenceDate: 1_000)
        let end = start.addingTimeInterval(90)
        XCTAssertEqual(MotionArc.progress(end: end, total: 90, now: start), 0, accuracy: 0.001)
        XCTAssertEqual(MotionArc.progress(end: end, total: 90, now: start.addingTimeInterval(18)), 0.2, accuracy: 0.001)
        XCTAssertEqual(MotionArc.progress(end: end, total: 90, now: end), 1, accuracy: 0.001)
        for diameter in [220.0, 250, 300, 345] {
            let well = 2 * 126.5 / 313 * diameter
            // Breite von vier und fünf Zeichen in Outfit Light: gut zwei und zweieinhalb Schriftgrößen.
            XCTAssertLessThan(2.05 * Double(RestPlate.timeSize(diameter: CGFloat(diameter), total: 90)), well)
            XCTAssertLessThan(2.6 * Double(RestPlate.timeSize(diameter: CGFloat(diameter), total: 600)), well)
        }
        XCTAssertEqual(NumberUnit.shift("1:12"), -0.06)
        XCTAssertEqual(NumberUnit.shift("0:42"), 0)
    }

    /// Im Verlauf liegen alle großen Scheiben auf einer Achse, egal wie viele davor stecken.
    func testHistoryPlatesShareOneAxis() {
        let spots = [60.0, 70, 90, 145].compactMap { load in
            LoadEnd(plates: LoadBarMath.plates(load: load, previous: nil, bar: 20), place: .row).spots(in: LoadPlace.row.size).first
        }
        XCTAssertEqual(spots.count, 4)
        XCTAssertTrue(spots.allSatisfy { abs($0.front.x - spots[0].front.x) < 0.01 })
    }

    /// Im Satz endet „20 + 2,5 kg“ vor der Scheibe: Keine Scheibe ragt weiter nach links, und links bleibt Platz für die Zahlen.
    func testSetNumbersEndBeforeThePlates() {
        for size in [CGSize(width: 375, height: 150), CGSize(width: 402, height: 276), CGSize(width: 440, height: 276)] {
            for load in [20.0, 65, 100, 200, 300] {
                let end = LoadEnd(plates: LoadBarMath.plates(load: load, previous: nil, bar: 20), place: .set)
                let edge = end.leftEdge(in: size)
                XCTAssertGreaterThan(edge, size.width * 0.3, "\(load)")
                XCTAssertLessThan(edge, size.width, "\(load)")
                for spot in end.spots(in: size) {
                    XCTAssertLessThanOrEqual(edge, spot.front.x - spot.radius * LoadEnd.lean + 0.01, "\(load)")
                }
            }
        }
    }
}
