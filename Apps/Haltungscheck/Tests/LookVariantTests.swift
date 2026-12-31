import XCTest
import PhotoCore
@testable import Haltungscheck

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Rechnung hinter den drei Motiven.
@MainActor
final class LookVariantTests: XCTestCase {
    private func planned(_ liftID: String, kg: Double?) -> PlannedLift {
        PlannedLift(id: UUID(), name: "T", lift: LiftLibrary.lift(liftID), todayKg: kg, number: "0", unit: "kg", sets: "3 × 8",
                    offer: "Vorschlag", note: nil)
    }

    // MARK: Schalter

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: nil, debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
        XCTAssertTrue(AppSettings.keys.contains(LookVariant.storageKey))
    }

    // MARK: Training

    /// Vor dem Annehmen des Vorschlags liegt nichts Oranges auf der Stange.
    func testNothingOrangeBeforeTheOfferIsAccepted() {
        for kg in stride(from: 22.5, through: 300, by: 2.5) {
            let plates = BoldTrainingLook.plates(planned("squat", kg: kg), unit: .kg)
            XCTAssertFalse(plates.isEmpty)
            XCTAssertTrue(plates.allSatisfy { $0.fresh == 0 }, "\(kg)")
        }
    }

    func testOnlyLiftsWithTheirOwnPictureUseTheNewPage() {
        XCTAssertTrue(BoldTrainingLook.fits(planned("squat", kg: 65), unit: .kg))
        XCTAssertFalse(BoldTrainingLook.fits(planned("squat", kg: 20), unit: .kg), "nur die leere Stange")
        XCTAssertFalse(BoldTrainingLook.fits(planned("squat", kg: nil), unit: .kg), "erstes Mal ohne Gewicht")
        XCTAssertFalse(BoldTrainingLook.fits(planned("push_up", kg: nil), unit: .kg))
        XCTAssertTrue(BoldTrainingLook.fits(planned("lat_pulldown", kg: 40), unit: .kg), "eigenes Gerätebild")
    }

    /// Große Scheiben lassen links Platz für Titel und Zahl, die Hülse bleibt im Bild, und jede Scheibe ist zu sehen.
    func testEveryLoadFitsEveryPhone() {
        for (width, height) in [(CGFloat(375), CGFloat(611)), (393, 761), (402, 783), (420, 828), (440, 872)] {
            let look = BoldTrainingLook.of(width: width, height: height)
            for kg in stride(from: 22.5, through: 480, by: 2.5) {
                let plates = BoldTrainingLook.plates(planned("squat", kg: kg), unit: .kg)
                let bar = BoldBar.make(plates, width: width, y: look.y, radius: look.radius)
                XCTAssertEqual(bar.spots.count, plates.count)
                XCTAssertGreaterThanOrEqual(bar.tip, 15, "\(kg) auf \(width)")
                for spot in bar.spots {
                    XCTAssertGreaterThan(spot.width, 1.5)
                    if spot.radius > bar.radius * 0.5 {
                        XCTAssertGreaterThanOrEqual(spot.left, width * BoldBar.clear - 1, "\(kg) auf \(width)")
                    }
                }
                for (inner, outer) in zip(bar.spots, bar.spots.dropFirst()) {
                    XCTAssertLessThan(outer.back, inner.front, "Scheiben überlappen nicht")
                }
            }
        }
    }

    /// Die Vorlage: 20 und 2,5 kg auf dem großen iPhone.
    func testExampleMatchesTheDesign() {
        let look = BoldTrainingLook.of(width: 420, height: 828)
        XCTAssertEqual(look.radius, 200, accuracy: 0.5)
        XCTAssertEqual(look.y, 258, accuracy: 0.5)
        XCTAssertEqual(look.number, 124, accuracy: 0.5)
        let bar = BoldBar.make([LoadPlate(20), LoadPlate(2.5)], width: 420, y: look.y, radius: look.radius)
        XCTAssertEqual(bar.radius, 200, accuracy: 0.5, "ohne Not wird nichts kleiner")
        XCTAssertEqual(bar.collar, 352, accuracy: 0.5)
        XCTAssertTrue(BoldBar.showsNumber(radius: 252, next: 106))
        XCTAssertFalse(BoldBar.showsNumber(radius: 106, next: 106), "sonst läse man eine angeschnittene Zahl")
        XCTAssertFalse(BoldBar.showsNumber(radius: 63, next: nil), "zu klein zum Lesen")
    }

    /// Titel und Unterzeile enden links von jeder Scheibe, auf jedem iPhone und mit jeder Beladung.
    func testHeadNeverTouchesThePlates() {
        for (width, height, inset) in [(CGFloat(375), CGFloat(613), CGFloat(20)), (393, 761, 59), (420, 828, 59), (440, 872, 62)] {
            let look = BoldTrainingLook.of(width: width, height: height)
            let top = inset + (look.isSmall ? 6 : 10)
            let line: CGFloat = look.isSmall ? 36 : 43
            for kg in stride(from: 22.5, through: 300, by: 2.5) {
                let plates = BoldTrainingLook.plates(planned("squat", kg: kg), unit: .kg)
                let bar = BoldBar.make(plates, width: width, y: look.y, radius: look.radius)
                let room = BoldHeadRoom.of(bar: bar, width: width, top: top, line: line, noteLine: 22)
                XCTAssertGreaterThanOrEqual(room.one, room.two)
                for (part, bottom) in [(room.one, top + line), (room.two, top + 2 * line), (room.note, top + 2 * line + 44)] {
                    XCTAssertGreaterThan(part, 100, "\(kg) auf \(width)")
                    guard let edge = bar.left(above: bottom) else { continue }
                    XCTAssertLessThanOrEqual(BoldHeadRoom.left + part, edge - BoldHeadRoom.gap + 0.01, "\(kg) auf \(width)")
                }
            }
        }
    }

    /// Der erste Ausschnitt endet immer zwischen zwei Zeilen, und das Gewicht rückt nie in die Scheibe.
    func testListShowsOnlyWholeRows() {
        let short = BoldFold.tops([100, 170, 40, 40], viewport: 600, start: 260)
        XCTAssertEqual(short.tops, [0, 326, 496, 548], "alles passt, die Zeilen werden luftiger und enden unten bündig")
        XCTAssertEqual(short.extra, BoldFold.most)
        XCTAssertEqual(short.total, 600)
        let long = BoldFold.tops([100, 170, 40, 40, 40, 40, 40], viewport: 600, start: 260)
        XCTAssertEqual(long.tops, [0, 260, 430, 472.5, 515, 557.5, 600], "die fünfte beginnt genau unter dem Ausschnitt")
        XCTAssertEqual(long.total, 642.5)
        XCTAssertEqual(BoldFold.tops([300, 400, 40], viewport: 500, start: 260).tops, [0, 308, 708], "große Schrift: nichts überlappt")
        XCTAssertEqual(BoldFold.tops([], viewport: 500, start: 260).total, 0)
    }

    /// Der Text steht nie auf Scheibe oder Hülse, und die Liste beginnt erst unter der Scheibe.
    func testLoadTextStandsClearOfThePlates() {
        for (width, height, top) in [(CGFloat(375), CGFloat(618), CGFloat(20)), (393, 769, 59), (420, 828, 68), (440, 872, 62)] {
            for kg in stride(from: 22.5, through: 300, by: 2.5) {
                let text = kg == kg.rounded() ? String(Int(kg)) : String(Int(kg)) + ",5"
                let item = PlannedLift(id: UUID(), name: "T", lift: LiftLibrary.lift("squat"), todayKg: kg, number: text, unit: "kg", sets: "3 × 8",
                                       offer: "Heute 70 kg probieren", note: nil)
                let base = BoldTrainingLook.of(width: width, height: height)
                let look = base.grown(item, width: width, top: top, viewport: height - top - 128, rows: 4, scale: 1, unit: .kg)
                XCTAssertGreaterThanOrEqual(look.radius, base.radius)
                XCTAssertEqual(look.y - look.radius, base.y - base.radius, accuracy: 0.01, "oben endet die Scheibe an derselben Stelle")
                let bar = BoldBar.make(BoldTrainingLook.plates(item, unit: .kg), width: width, y: look.y, radius: look.radius)
                let place = look.loadPlace(item, bar: bar, width: width, scale: 1)
                XCTAssertLessThanOrEqual(place.top, look.loadTop + 0.01)
                let size = BoldNumber.fit(text, unit: "kg", room: place.room, largest: look.number)
                XCTAssertGreaterThan(size, 40, "\(kg) auf \(width)")
                let digits = place.top + look.nameLine * 1.26 + size * 0.15
                let end = BoldHeadRoom.left + (BoldNumber.breadth(text) + 0.06) * size + BoldNumber.breadth("kg") * BoldNumber.unitSize(size, share: 0.24)
                if let edge = bar.left(from: digits, to: digits + size * 0.7) { XCTAssertLessThanOrEqual(end, edge, "\(kg) auf \(width)") }
            }
        }
    }

    /// 65 kg und vier weitere Übungen: Das Gewicht rückt näher an den Kopf, und die Scheibe wird größer.
    func testFreeRoomGoesToThePlate() {
        let item = PlannedLift(id: UUID(), name: "T", lift: LiftLibrary.lift("squat"), todayKg: 65, number: "65", unit: "kg", sets: "3 × 8",
                               offer: "Heute 70 kg probieren", note: nil)
        let base = BoldTrainingLook.of(width: 420, height: 828)
        let look = base.grown(item, width: 420, top: 68, viewport: 632, rows: 4, scale: 1, unit: .kg)
        XCTAssertGreaterThan(look.radius, base.radius)
        let bar = BoldBar.make(BoldTrainingLook.plates(item, unit: .kg), width: 420, y: look.y, radius: look.radius)
        XCTAssertLessThan(look.loadPlace(item, bar: bar, width: 420, scale: 1).top, base.loadTop - 30)
    }

    /// Vier weitere Übungen passen samt Sätzen und Gewicht über die Tasten, vom iPhone SE an.
    func testFourRowsFitAboveTheButtons() {
        let item = PlannedLift(id: UUID(), name: "T", lift: LiftLibrary.lift("squat"), todayKg: 65, number: "65", unit: "kg", sets: "3 × 8",
                               offer: "Heute 70 kg probieren", note: nil)
        for (width, height, top) in [(CGFloat(375), CGFloat(618), CGFloat(20)), (393, 769, 59), (420, 828, 68)] {
            let viewport = height - top - 128
            let look = BoldTrainingLook.of(width: width, height: height).grown(item, width: width, top: top, viewport: viewport, rows: 4, scale: 1, unit: .kg)
            let bar = BoldBar.make(BoldTrainingLook.plates(item, unit: .kg), width: width, y: look.y, radius: look.radius)
            let start = look.loadPlace(item, bar: bar, width: width, scale: 1).top - top
            XCTAssertLessThanOrEqual(start + look.loadHeight(number: look.number, scale: 1) + 4 * BoldTrainingLook.row, viewport, "\(width)")
        }
    }

    func testNumberFitsItsRoom() {
        for value in ["70", "102,5", "1.234.567", "8"] {
            let size = BoldNumber.fit(value, unit: "kg", room: 210, largest: 158)
            XCTAssertLessThanOrEqual(size, 158)
            let unit = BoldNumber.unitSize(size, share: 0.24)
            XCTAssertLessThanOrEqual((BoldNumber.breadth(value) + 0.06) * size + BoldNumber.breadth("kg") * unit, 211, value)
        }
        XCTAssertGreaterThan(BoldNumber.fit("70", unit: "kg", room: 235, largest: 158), 140)
    }

    // MARK: Verlauf und Bezahlseite

    /// Nur das neueste Training steht groß, und nur in der neuen Gestaltung.
    func testOnlyTheLatestWorkoutLeads() {
        XCTAssertEqual(TimelineRow.Style.of(isBold: false, isLatest: true), .even)
        XCTAssertEqual(TimelineRow.Style.of(isBold: true, isLatest: true), .latest)
        XCTAssertEqual(TimelineRow.Style.of(isBold: true, isLatest: false), .older)
        let lifted = ["squat", "barbell_row", "plank"].map { LiftLoad.Lifted(liftID: $0, kg: 60, before: nil) }
        XCTAssertEqual(TimelineRow.lines(lifted, style: .latest).map(\.liftID), ["squat", "barbell_row"])
        XCTAssertEqual(TimelineRow.lines(lifted, style: .even).map(\.liftID), ["squat", "barbell_row"])
        XCTAssertEqual(TimelineRow.lines(lifted, style: .older).map(\.liftID), ["squat"], "Ältere stehen kompakt")
        XCTAssertTrue(TimelineRow.lines([], style: .older).isEmpty)
    }

    /// Es führt der größte Zuwachs, bei Gleichstand die frühere Übung, ohne Zuwachs die erste. Der Rest wird gezählt.
    func testTheLargestGainLeadsTheWorkout() {
        let row = LiftLoad.Lifted(liftID: "barbell_row", kg: 50, before: 47.5)
        let squat = LiftLoad.Lifted(liftID: "squat", kg: 70, before: 65)
        let bench = LiftLoad.Lifted(liftID: "bench_press", kg: 55, before: 50)
        let plank = LiftLoad.Lifted(liftID: "plank", kg: nil, before: nil)
        XCTAssertEqual(TimelineRow.lead([plank, row, squat, bench])?.liftID, "squat")
        XCTAssertEqual(TimelineRow.lead([plank])?.liftID, "plank")
        XCTAssertNil(TimelineRow.lead([]))
        XCTAssertEqual(TimelineRow.lines([row, squat, plank], style: .latest).map(\.liftID), ["squat", "barbell_row"])
        XCTAssertEqual(TimelineRow.lines([row, squat, plank], style: .older).map(\.liftID), ["squat"])
        XCTAssertNil(TimelineRow.more(0))
        XCTAssertEqual(TimelineRow.more(1), T("history.more.one"))
        XCTAssertEqual(TimelineRow.more(2), T("history.more.other", 2))
        let all = DemoLog.workouts(withToday: true)
        let lifted = LiftLoad.byWorkout(all)
        for workout in all {
            let list = lifted[workout.id] ?? []
            for style in [TimelineRow.Style.latest, .older] {
                let lines = TimelineRow.lines(list, style: style)
                let rest = TimelineRow.others(workout.entries, lifted: list, lines: lines)
                XCTAssertEqual(lines.count + rest.count, list.count, "Jede Übung steht da oder ist mitgezählt")
                XCTAssertTrue(Set(lines.map(\.liftID)).isDisjoint(with: rest))
            }
        }
    }

    /// Stange und Scheiben im Bild ergeben genau die Zahl daneben; sonst steht keine Hantel da.
    func testLatestPictureMatchesTheWeight() {
        let squat = LiftLibrary.lift("squat")
        for kg in [40.0, 62.5, 70, 90, 140, 182.5] {
            let item = LiftLoad.Lifted(liftID: "squat", kg: kg, before: kg - 5)
            guard case .bar(let plates) = LatestPicture.of(item, lift: squat, unit: .kg) else {
                XCTFail("Bild fehlt bei \(kg)")
                continue
            }
            let side = plates.reduce(0.0) { $0 + $1.weight }
            XCTAssertEqual(20 + 2 * side, kg, accuracy: 0.01)
            let fresh = plates.filter { $0.fresh > 0 }.reduce(0.0) { $0 + $1.weight }
            XCTAssertEqual(2 * fresh, 5, accuracy: 0.01)
            for width in [CGFloat(320), 375, 393, 440] {
                let bar = LatestPicture.fitted(plates, width: width, y: 120)
                XCTAssertGreaterThanOrEqual(LatestPicture.left(bar), width - LatestPicture.room - 0.01, "\(kg) kg bei \(width)")
            }
        }
        let odd = LiftLoad.Lifted(liftID: "squat", kg: 71, before: 70)
        XCTAssertEqual(LatestPicture.of(odd, lift: squat, unit: .kg), .empty)
        let plank = LiftLoad.Lifted(liftID: "plank", kg: nil, before: nil)
        XCTAssertEqual(LatestPicture.of(plank, lift: LiftLibrary.lift("plank"), unit: .kg), .empty)
        let own = Lift(id: "custom.x", name: "Curls", muscle: .fullBody, equipment: .dumbbell, measure: .weightReps, technique: nil)
        let curls = LiftLoad.Lifted(liftID: "custom.x", kg: 12, before: 10)
        XCTAssertEqual(LatestPicture.of(curls, lift: own, unit: .kg), .gear(curls, own))
    }

    /// Der Stapel zeigt „beliebig viele“: Die letzte Scheibe liegt ganz außerhalb des Bildes, die gratis Scheiben bleiben zu zählen.
    func testPaywallStackRunsOutOfThePicture() throws {
        for width in [CGFloat(320), 375, 393, 440] {
            let fronts = RoutineBar.fronts(width: width, extra: RoutineBar.endless, step: RoutineBar.endlessStep)
            XCTAssertEqual(fronts.filter(\.isFree).count, FreeLimits.routines)
            let last = try XCTUnwrap(fronts.last)
            XCTAssertGreaterThan(last.x, width + 196 * 0.455 * LoadEnd.lean)
            // Keine Nabe ist am Rand angeschnitten.
            let hub = width * 0.23 * RoutineBar.hubShare
            for front in fronts { XCTAssertGreaterThan(abs(front.x - width), hub, "\(width)") }
        }
    }

    // MARK: Ich

    func testStackStepsStayCountable() {
        XCTAssertNil(BoldStack.of(0))
        XCTAssertNil(BoldStack.of(-5))
        XCTAssertEqual(BoldStack.of(300)?.step, 100)
        XCTAssertEqual(BoldStack.of(1_000), BoldStack(step: 1_000, count: 1, last: 1))
        let example = BoldStack.of(25_658)
        XCTAssertEqual(example?.step, 1_000)
        XCTAssertEqual(example?.count, 26)
        XCTAssertEqual(example?.last ?? 0, 0.658, accuracy: 0.001)
        XCTAssertEqual(BoldStack.of(30_000)?.count, 30)
        XCTAssertEqual(BoldStack.of(30_001)?.step, 5_000, "ab 30 Scheiben gröber")
        XCTAssertEqual(BoldStack.of(150_001)?.step, 10_000)
        XCTAssertEqual(BoldStack.of(300_001)?.step, 50_000)
        for value in [1.0, 99, 100, 999, 1_000, 29_999, 31_000, 149_000, 2_000_000, 98_765_432] {
            guard let stack = BoldStack.of(value) else { return XCTFail("\(value)") }
            XCTAssertLessThanOrEqual(stack.count, BoldStack.most)
            XCTAssertEqual((Double(stack.count - 1) + stack.last) * stack.step, value, accuracy: 0.01 * stack.step)
        }
    }

    func testStackStaysInThePicture() {
        for width in [CGFloat(375), 393, 420, 440] {
            let look = BoldMeLook.of(width: width, height: width * 1.9)
            for value in stride(from: 100.0, through: 200_000, by: 900) {
                guard let stack = BoldStack.of(value) else { return XCTFail("\(value)") }
                let place = stack.place(width: width, radius: look.radius)
                XCTAssertGreaterThanOrEqual(place.front - look.radius * BoldStack.lean, BoldStack.margin, "\(value) auf \(width)")
                XCTAssertLessThanOrEqual(place.right + look.radius * BoldStack.lean, width - BoldStack.margin)
            }
        }
    }

    /// Der Stapel nimmt samt Schatten 28 bis 30 % der Bildschirmhöhe; `height` ist ohne Menüleiste, `screen` mit.
    func testStackIsTheLargestThingOnThePage() {
        for (width, height, screen) in [(CGFloat(375), CGFloat(618), CGFloat(667)), (393, 769, 852), (420, 828, 912), (440, 872, 956)] {
            let look = BoldMeLook.of(width: width, height: height)
            let share = (2 * look.radius + 24) / screen
            XCTAssertGreaterThanOrEqual(share, 0.275, "\(width)")
            XCTAssertLessThanOrEqual(share, 0.305, "\(width)")
        }
        XCTAssertLessThan(BoldMeLook.of(width: 420, height: 828, isLargeType: true).radius, 60)
    }

    func testGoalText() {
        XCTAssertEqual(MeScreen.goalText(left: 0), T("me.goal.short.done"))
        XCTAssertEqual(MeScreen.goalText(left: -2), T("me.goal.short.done"))
        XCTAssertEqual(MeScreen.goalText(left: 1), T("me.goal.short.one"))
        XCTAssertTrue(MeScreen.goalText(left: 3).contains("3"))
    }

    // MARK: Technik-Check

    private let standing = BodyPose(head: PosePoint(x: 0.5, y: 0.15), shoulder: PosePoint(x: 0.5, y: 0.25), hip: PosePoint(x: 0.45, y: 0.5),
                                    knee: PosePoint(x: 0.5, y: 0.7), ankle: PosePoint(x: 0.48, y: 0.88))
    private let lying = BodyPose(head: PosePoint(x: 0.9, y: 0.45), shoulder: PosePoint(x: 0.8, y: 0.5), hip: PosePoint(x: 0.5, y: 0.55),
                                 knee: PosePoint(x: 0.3, y: 0.6), ankle: PosePoint(x: 0.1, y: 0.62))

    /// Hochkant und quer: Der erkannte Körper bleibt ganz im Bild und unter der Uhr.
    func testPhotoKeepsTheWholeBody() {
        for size in [CGSize(width: 375, height: 400), CGSize(width: 393, height: 560), CGSize(width: 440, height: 640)] {
            for (pose, aspect) in [(standing, CGFloat(9.0 / 16)), (standing, 16.0 / 9), (lying, 16.0 / 9), (lying, 9.0 / 16)] {
                let rect = BoldStageMath.photoRect(in: size, top: 50, aspect: aspect, pose: pose)
                XCTAssertEqual(rect.width / rect.height, aspect, accuracy: 0.01, "nie verzerrt")
                for joint in [pose.head, pose.shoulder, pose.hip, pose.knee, pose.ankle].compactMap({ $0 }) {
                    let x = rect.minX + CGFloat(joint.x) * rect.width
                    let y = rect.minY + CGFloat(joint.y) * rect.height
                    XCTAssertTrue(x >= 0 && x <= size.width, "\(size) \(aspect)")
                    XCTAssertTrue(y >= 50 && y <= size.height, "\(size) \(aspect)")
                }
            }
        }
    }

    func testWedgeAndTurnTakeTheShortWay() {
        XCTAssertEqual(BoldStageMath.turn(from: 3, to: -3), 2 * .pi - 6, accuracy: 0.001)
        let pivot = CGPoint(x: 100, y: 100)
        let wedge = BoldStageMath.wedge(at: pivot, from: CGPoint(x: 0, y: 100), to: CGPoint(x: 100, y: 200), radius: 50)
        XCTAssertTrue(wedge.contains(CGPoint(x: 80, y: 120)))
        XCTAssertFalse(wedge.contains(CGPoint(x: 120, y: 80)))
        let end = CGPoint(x: 100, y: 0)
        let half = BoldStageMath.turned(CGPoint(x: 0, y: 100), around: pivot, to: end, share: 1)
        XCTAssertEqual(half.x, end.x, accuracy: 0.01)
        XCTAssertEqual(half.y, end.y, accuracy: 0.01)
    }

    /// Die Ziellinie beginnt erst, wo sie frei von der roten ist, und endet auf dem Körper.
    func testGoalLineKeepsClearOfTheRedOne() {
        let limb = BoldPoseLines.Limb(pivot: CGPoint(x: 100, y: 100), now: CGPoint(x: 0, y: 95), end: CGPoint(x: 0, y: 100),
                                      reference: CGPoint(x: 100, y: 200))
        let start = limb.start(to: limb.far(share: 1))
        XCTAssertEqual(start.x, 40, accuracy: 0.01, "nur wenige Grad daneben: spätestens auf halbem Weg")
        XCTAssertEqual(start.y, 100, accuracy: 0.01)
        XCTAssertEqual(limb.start(to: limb.pivot), limb.pivot)
        let wide = BoldPoseLines.Limb(pivot: .zero, now: CGPoint(x: -100, y: 0), end: CGPoint(x: -94, y: 34), reference: CGPoint(x: 0, y: 100))
        let first = wide.start(to: wide.far(share: 1))
        XCTAssertEqual(BoldStageMath.distance(first, from: wide.pivot, to: wide.now), BoldPoseLines.Limb.gap, accuracy: 0.05)
        XCTAssertEqual(hypot(wide.far(share: 1).x, wide.far(share: 1).y), 100 * BoldPoseLines.Limb.reach, accuracy: 0.1)
    }

    /// Die Winkelfläche bleibt am Gelenk, auch wenn eines der Glieder kurz ist.
    func testWedgeStaysAtTheJoint() {
        let long = BoldPoseLines.Limb(pivot: .zero, now: CGPoint(x: -300, y: 0), end: CGPoint(x: -290, y: 40), reference: CGPoint(x: 0, y: 300))
        XCTAssertEqual(long.wedgeRadius, 40, accuracy: 0.01)
        let short = BoldPoseLines.Limb(pivot: .zero, now: CGPoint(x: -100, y: 0), end: CGPoint(x: -95, y: 20), reference: CGPoint(x: 0, y: 50))
        XCTAssertEqual(short.wedgeRadius, 17, accuracy: 0.01)
    }

    /// „Ziel“ steht frei neben dem Körper, nicht auf der Hose, auch wenn am Bildrand kein Platz in der Verlängerung ist.
    func testGoalLabelStandsClearOfTheBody() {
        let label = CGSize(width: 56, height: 26)
        let room = CGRect(x: 8, y: 113, width: 404, height: 390)
        for shift in [CGFloat(0), 40, 160] {
            let pivot = CGPoint(x: 175 + shift, y: 338)
            let now = CGPoint(x: 94 + shift, y: 272)
            let end = CGPoint(x: 83 + shift, y: 289)
            let bones = [[CGPoint(x: 133 + shift, y: 465), pivot, now, CGPoint(x: 197 + shift, y: 148)]]
            let place = BoldStageMath.goalPlace(pivot: pivot, now: now, end: end, bones: bones, head: CGPoint(x: 267 + shift, y: 120), thick: 44,
                                                label: label, room: room, blocked: nil)
            let frame = CGRect(x: place.center.x - 28, y: place.center.y - 13, width: 56, height: 26)
            XCTAssertTrue(room.contains(frame), "\(shift)")
            for (a, b) in zip(bones[0], bones[0].dropFirst()) {
                XCTAssertGreaterThanOrEqual(BoldStageMath.distance(place.center, from: a, to: b), 58, "\(shift)")
            }
            XCTAssertEqual(place.isOnLine, shift > 0, "\(shift)")
        }
    }

    /// Das Beispielbild ist groß, bleibt ganz im Bild und unter dem Namen der Übung: Er verdeckt weder Kopf noch Scheibe.
    func testExampleFillsTheStage() {
        for (size, top) in [(CGSize(width: 375, height: 368), CGFloat(20)), (CGSize(width: 393, height: 519), 59), (CGSize(width: 420, height: 579), 68),
                            (CGSize(width: 440, height: 623), 62)] {
            let rect = BoldStageMath.artRect(in: size, top: top)
            XCTAssertGreaterThanOrEqual(rect.minY + rect.height * BoldStageMath.artHead, top + BoldStageMath.bar)
            XCTAssertGreaterThan(rect.height * 0.838, (size.height - top) * 0.74, "groß")
            XCTAssertLessThanOrEqual(rect.minY + rect.height * 0.958, size.height)
            XCTAssertGreaterThanOrEqual(rect.minX, 0)
            XCTAssertLessThanOrEqual(rect.minX + rect.width * BoldStageMath.artFace, size.width - 60)
        }
    }

    func testNumberStandsBesideTheBody() {
        let limbs = [(CGPoint(x: 90, y: 340), CGPoint(x: 190, y: 420)), (CGPoint(x: 190, y: 420), CGPoint(x: 135, y: 580))]
        XCTAssertEqual(BoldStageMath.spot(limbs: limbs, from: 316, width: 420, thick: 55, goalOnLeft: true), .right(175))
        XCTAssertEqual(BoldStageMath.spot(limbs: limbs, from: 316, width: 300, thick: 55, goalOnLeft: true), .corner)
        XCTAssertEqual(BoldStageMath.spot(limbs: limbs, from: 316, width: 420, thick: 55, goalOnLeft: false), .corner)
    }
}
