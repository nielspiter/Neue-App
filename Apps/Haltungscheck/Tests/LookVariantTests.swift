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
        XCTAssertEqual(look.radius, 252, accuracy: 0.5)
        XCTAssertEqual(look.y, 324, accuracy: 0.5)
        XCTAssertEqual(look.number, 158, accuracy: 0.5)
        let bar = BoldBar.make([LoadPlate(20), LoadPlate(2.5)], width: 420, y: look.y, radius: look.radius)
        XCTAssertEqual(bar.radius, 252, accuracy: 0.5, "ohne Not wird nichts kleiner")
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

    func testThenNamesTheNextTwoLifts() {
        XCTAssertNil(TrainingScreen.thenText([]))
        XCTAssertEqual(TrainingScreen.thenText(["A"]), T("focus.after", "A"))
        XCTAssertEqual(TrainingScreen.thenText(["A", "B"]), T("focus.after", "A, B"))
        XCTAssertEqual(TrainingScreen.thenText(["A", "B", "C"]), T("focus.after", "A, B, …"))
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
                XCTAssertGreaterThan(place.front - look.radius * BoldStack.lean, 0, "\(value) auf \(width)")
                XCTAssertLessThanOrEqual(place.right, width - 36)
            }
        }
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

    /// Die Ziellinie beginnt am Rand des Gelenkpunkts, auch wenn das Glied nur wenige Grad danebenliegt.
    func testGoalLineStartsAtTheJoint() {
        let limb = BoldPoseLines.Limb(pivot: CGPoint(x: 100, y: 100), now: CGPoint(x: 0, y: 95), end: CGPoint(x: 0, y: 100),
                                      reference: CGPoint(x: 100, y: 200))
        let start = limb.start(to: limb.far(share: 1))
        XCTAssertEqual(start.x, 90, accuracy: 0.01)
        XCTAssertEqual(start.y, 100, accuracy: 0.01)
        XCTAssertEqual(limb.start(to: limb.pivot), limb.pivot)
    }

    func testNumberStandsBesideTheBody() {
        let limbs = [(CGPoint(x: 90, y: 340), CGPoint(x: 190, y: 420)), (CGPoint(x: 190, y: 420), CGPoint(x: 135, y: 580))]
        XCTAssertEqual(BoldStageMath.spot(limbs: limbs, from: 316, width: 420, thick: 55, goalOnLeft: true), .right(175))
        XCTAssertEqual(BoldStageMath.spot(limbs: limbs, from: 316, width: 300, thick: 55, goalOnLeft: true), .corner)
        XCTAssertEqual(BoldStageMath.spot(limbs: limbs, from: 316, width: 420, thick: 55, goalOnLeft: false), .corner)
    }
}
