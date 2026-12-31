import CoreGraphics
import PhotoCore
import XCTest
@testable import Formwerk

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, was auf der Figur stehen darf, und ihre Maße.
@MainActor
final class LookVariantTests: XCTestCase {
    private typealias Change = OutlineComparison.Change

    private func reading(_ shoulders: Change?, _ waist: Change?, issues: [AlignmentIssue] = [], isProtected: Bool = false,
                         hidesNumbers: Bool = false) -> BoldHomeReading {
        let comparison = OutlineComparison(issues: issues, shoulders: shoulders, waist: waist)
        return BoldHomeReading(comparison: comparison, isProtected: isProtected, hidesNumbers: hidesNumbers, photos: 3)
    }

    private let unsure = Change(percent: 0, isOpen: true)
    private let same = Change(percent: 0)

    // MARK: Schalter

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    // MARK: Schutz und Ehrlichkeit

    func testProtectionShowsNoNumberNoRulerNoNote() {
        let shown = reading(Change(percent: 4), Change(percent: -5), isProtected: true)
        XCTAssertNil(shown.shoulders)
        XCTAssertNil(shown.waist)
        XCTAssertNil(shown.note)
        XCTAssertFalse(shown.hasValues)
        XCTAssertNil(BoldHomeReading(comparison: nil, isProtected: true, hidesNumbers: true, photos: 1).note)
    }

    func testHiddenNumbersStayHidden() {
        let shown = reading(Change(percent: 4), Change(percent: -5), hidesNumbers: true)
        XCTAssertNil(shown.shoulders)
        XCTAssertNil(shown.waist)
        XCTAssertEqual(shown.note, .hidden)
        XCTAssertFalse(shown.hasValues)
    }

    func testMeasuredValues() {
        let shown = reading(Change(percent: 4), Change(percent: -5))
        XCTAssertEqual(shown.shoulders?.percent, 4)
        XCTAssertEqual(shown.waist?.percent, -5)
        XCTAssertNil(shown.note)
        XCTAssertTrue(shown.hasValues)
        XCTAssertTrue(reading(same, same).hasValues)
        XCTAssertNil(reading(same, same).note)
    }

    func testUnsureIsSaidOnce() {
        let both = reading(unsure, unsure)
        XCTAssertEqual(both.shoulders, unsure)
        XCTAssertNil(both.waist)
        XCTAssertEqual(both.note, .nextPhoto, "in der Figur steht es schon")
        XCTAssertNotEqual(T("measure.waiting.next"), T("measure.waiting"))
        XCTAssertTrue(T("measure.waiting").hasSuffix(T("measure.waiting.next")))
        XCTAssertFalse(both.hasValues)
        XCTAssertEqual(reading(same, unsure).note, .unsure)
        XCTAssertNil(reading(Change(percent: 4), unsure).note, "neben einem belegten Wert kein Satz, es habe sich nichts gezeigt")
    }

    func testWithoutAComparisonTheReasonIsNamed() {
        XCTAssertEqual(BoldHomeReading(comparison: nil, isProtected: false, hidesNumbers: false, photos: 1).note, .onePhoto)
        XCTAssertNil(BoldHomeReading(comparison: nil, isProtected: false, hidesNumbers: false, photos: 0).note)
        let other = reading(nil, nil, issues: [.clothes])
        XCTAssertEqual(other.note, .notComparable)
        XCTAssertNil(other.shoulders)
    }

    // MARK: Maße

    func testBothArmsStayOnTheScreen() {
        let points = ExampleBody.curve(.init(shoulders: 0.0078))
        for width in [375, 393, 420] as [CGFloat] {
            for height in [200, 215, 255, 300, 380, 440] as [CGFloat] {
                let place = BoldHomeMath.place(points: points, size: CGSize(width: width, height: height))
                let seen: [CGPoint] = points.map(place.point).filter { $0.y > 0 && $0.y < height }
                XCTAssertGreaterThan(seen.map(\.x).min() ?? 0, 6, "\(width) \(height)")
                XCTAssertLessThan(seen.map(\.x).max() ?? width, width - 6, "\(width) \(height)")
                XCTAssertLessThan(place.point(CGPoint(x: 0, y: BoldHomeMath.waistRow)).y, height - BoldHomeMath.fade, "Taille über dem Auslauf")
                XCTAssertGreaterThan(place.height, min(width * 1.9, height * 2.5), "die Figur bleibt groß")
            }
        }
    }

    func testRulerEndsOnTodaysLine() throws {
        let newest = ExampleBody.curve(.init(shoulders: 0.0078))
        let place = BoldHomeMath.place(points: newest, size: CGSize(width: 393, height: 340))
        let ends = try XCTUnwrap(BoldHomeMath.ruler(newest, place: place))
        let old = try XCTUnwrap(BoldHomeMath.ruler(ExampleBody.curve(), place: place))
        let edge = try XCTUnwrap(LineGap.edge(newest, part: .shoulders, right: true, at: BoldHomeMath.shoulderRow))
        XCTAssertEqual(ends.right.x, place.point(edge).x, accuracy: 0.01)
        XCTAssertLessThan(ends.left.x, old.left.x)
        XCTAssertGreaterThan(ends.right.x, old.right.x)
    }

    /// Titel, Zahl und Wort enden über der Taille.
    func testNumberLeavesRoomForTheWaist() {
        let points = ExampleBody.curve()
        for height in [200, 215, 235, 255, 300, 330, 380, 440] as [CGFloat] {
            let place = BoldHomeMath.place(points: points, size: CGSize(width: 375, height: height))
            let room: CGFloat = CGFloat(BoldHomeMath.waistRow - BoldHomeMath.shoulderRow) * place.height
            XCTAssertLessThan(8 + BoldHomeMath.numberSize(place) * 1.2 + 26, room - 14 + 1)
        }
    }

    /// Die Lupe bleibt im Bild und berührt weder Körperlinie noch Messlinie.
    func testLoupeStaysInTheFreeCorner() {
        let points = ExampleBody.curve(.init(shoulders: 0.0095))
        for width in [375, 393, 420, 440] as [CGFloat] {
            for height in [200, 235, 300, 440] as [CGFloat] {
                let place = BoldHomeMath.place(points: points, size: CGSize(width: width, height: height))
                let loupe = BoldHomeMath.loupe(points, place: place, width: width, headroom: 44)
                let radius: CGFloat = loupe.diameter / 2
                XCTAssertLessThanOrEqual(loupe.center.x + radius, width - BoldHomeMath.loupeMargin + 0.01)
                XCTAssertGreaterThanOrEqual(loupe.center.y - radius, -44.01)
                for point in points.map(place.point) where point.y > 0 {
                    let dx: CGFloat = point.x - loupe.center.x
                    let dy: CGFloat = point.y - loupe.center.y
                    XCTAssertGreaterThan((dx * dx + dy * dy).squareRoot(), radius + 2, "\(width) \(height)")
                }
                let row: Double = BoldHomeMath.loupeRow(place, diameter: loupe.diameter)
                let ring: CGFloat = loupe.diameter / ShoulderLoupe.zoom / 2
                let spot: CGFloat = place.point(CGPoint(x: 0, y: row)).y
                let ruler: CGFloat = place.point(CGPoint(x: 0, y: BoldHomeMath.shoulderRow)).y
                XCTAssertGreaterThan(spot - ring, ruler + BoldHomeMath.tick.height, "der Ring liegt unter Messlinie und Endstrich")
            }
        }
    }

    // MARK: Erstes Bild

    /// Titel, Figur, Zeichenerklärung, Übungen, Training, Hinweis.
    private func homeParts(header: CGFloat, caption: CGFloat, isOpen: Bool = false) -> [StageStack.Part] {
        var parts: [StageStack.Part] = [
            .init(role: .fixed, height: header),
            .init(role: .figure, gap: 22),
            .init(role: .fixed, height: caption, gap: 4),
            .init(role: .extra, height: 44, gap: 8)
        ]
        if isOpen { parts.append(.init(role: .unfolded, height: 90, gap: 8)) }
        parts.append(.init(role: .extra, height: 44, gap: 8))
        parts.append(.init(role: .fixed, height: 36, gap: 12))
        return parts
    }

    func testHealthNoteIsAlwaysOnTheFirstScreen() throws {
        // iPhone SE und iPhone Air: Platz über dem Auslauf der Knöpfe.
        for fold in [466, 629] as [CGFloat] {
            for header in [64, 112, 175, 300] as [CGFloat] {
                for caption in [0, 35, 60, 80] as [CGFloat] {
                    let frames = StageStack.frames(homeParts(header: header, caption: caption), fold: fold, least: 140)
                    let note = try XCTUnwrap(frames.last)
                    XCTAssertLessThanOrEqual(note.bottom, fold, "\(fold) \(header) \(caption)")
                    XCTAssertLessThanOrEqual(frames[2].bottom, note.top, "die Zeichenerklärung steht darüber")
                    for frame in frames {
                        let isCut: Bool = frame.top < fold && frame.bottom > fold
                        XCTAssertFalse(isCut, "nichts ist angeschnitten")
                    }
                }
            }
        }
    }

    func testFigureTakesTheRestOfTheScreen() {
        let small = StageStack.frames(homeParts(header: 98, caption: 35), fold: 466, least: 200)
        XCTAssertEqual(small[5].bottom, 466, accuracy: 0.01, "keine Lücke über den Knöpfen")
        XCTAssertGreaterThanOrEqual(small[1].height, StageStack.comfortable)
        XCTAssertGreaterThan(small[3].top, 466, "Übungen beginnen darunter")
        let large = StageStack.frames(homeParts(header: 112, caption: 35), fold: 629, least: 200)
        XCTAssertLessThan(large[3].bottom, large[5].top, "auf dem großen Gerät bleibt die Reihenfolge")
        XCTAssertLessThan(large[4].bottom, large[5].top)
        XCTAssertGreaterThan(large[1].height, 280)
    }

    /// Ein langer Schutzhinweis auf dem kleinen Gerät: Die Figur weicht, der Gesundheitshinweis bleibt.
    func testFigureStepsBackForALongCareNote() {
        let frames = StageStack.frames(homeParts(header: 330, caption: 0), fold: 466, least: 140)
        XCTAssertLessThanOrEqual(frames[5].bottom, 466)
        XCTAssertGreaterThanOrEqual(frames[1].top, 466 + FoldStack.edge)
    }

    func testUnfoldingExercisesDoesNotMoveTheFigure() {
        let closed = StageStack.frames(homeParts(header: 112, caption: 35), fold: 629, least: 200)
        let open = StageStack.frames(homeParts(header: 112, caption: 35, isOpen: true), fold: 629, least: 200)
        XCTAssertEqual(closed[1], open[1])
        XCTAssertEqual(open[4].top, closed[3].bottom + 8)
        XCTAssertGreaterThan(open[5].top, open[4].bottom)
    }

    // MARK: Unbrauchbares Foto

    /// Der Grund steht zuerst; bei einem Schutzhinweis bleibt die bisherige Seite.
    func testRetakeStepsStartWithTheReason() {
        XCTAssertEqual(RetakeStep.steps(for: "too_dark")?.first, .light)
        XCTAssertEqual(RetakeStep.steps(for: "clothing_hides_body")?.first, .clothes)
        XCTAssertEqual(RetakeStep.steps(for: "several_people")?.first, .alone)
        XCTAssertEqual(RetakeStep.steps(for: "pose_unclear")?.first, .stand)
        XCTAssertEqual(RetakeStep.steps(for: "no_person")?.first, .stand)
        for issue in ["too_dark", "clothing_hides_body", "several_people", "pose_unclear", "no_person", "none"] {
            let steps: [RetakeStep] = RetakeStep.steps(for: issue) ?? []
            XCTAssertEqual(steps.count, 3, issue)
            XCTAssertEqual(Set(steps).count, 3, issue)
        }
        XCTAssertNil(RetakeStep.steps(for: "looks_underage"))
        XCTAssertNil(RetakeStep.steps(for: "pregnancy"))
    }

    // MARK: Vergleich mit einem Foto

    func testEmptyCompareFitsSmallAndLargePhones() {
        XCTAssertEqual(BoldCompareEmpty.figureHeight(page: 596, hasPhoto: true), 206, accuracy: 0.1)
        XCTAssertEqual(BoldCompareEmpty.figureHeight(page: 900, hasPhoto: true), 360, accuracy: 0.1)
        XCTAssertEqual(BoldCompareEmpty.figureHeight(page: 300, hasPhoto: false), 170, accuracy: 0.1)
    }
}
