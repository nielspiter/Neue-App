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
            for height in [300, 330, 380, 440] as [CGFloat] {
                let place = BoldHomeMath.place(points: points, size: CGSize(width: width, height: height))
                let seen: [CGPoint] = points.map(place.point).filter { $0.y > 0 && $0.y < height }
                XCTAssertGreaterThan(seen.map(\.x).min() ?? 0, 6, "\(width) \(height)")
                XCTAssertLessThan(seen.map(\.x).max() ?? width, width - 6, "\(width) \(height)")
                XCTAssertLessThan(place.point(CGPoint(x: 0, y: BoldHomeMath.waistRow)).y, height - BoldHomeMath.fade, "Taille über dem Auslauf")
                XCTAssertGreaterThan(place.height, width * 1.9, "die Figur bleibt groß")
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
        for height in [300, 330, 380, 440] as [CGFloat] {
            let place = BoldHomeMath.place(points: points, size: CGSize(width: 375, height: height))
            let room: CGFloat = CGFloat(BoldHomeMath.waistRow - BoldHomeMath.shoulderRow) * place.height
            XCTAssertLessThan(8 + BoldHomeMath.numberSize(place) * 1.2 + 26, room - 14 + 1)
        }
    }

    /// Beide Endstriche stehen frei im Körper, auch neben der alten Linie.
    func testBothTicksStandClearOfTheBodyLine() throws {
        let place = BoldHomeMath.place(points: ExampleBody.curve(), size: CGSize(width: 393, height: 330))
        for shoulders in [-0.0078, 0.0078] {
            let old = ExampleBody.curve()
            let new = ExampleBody.curve(.init(shoulders: shoulders))
            let ends = try XCTUnwrap(BoldHomeMath.dimension(new, first: old, place: place))
            for line in [old, new] {
                let edges = try XCTUnwrap(BoldHomeMath.ruler(line, place: place))
                XCTAssertGreaterThanOrEqual(ends.left.x - edges.left.x, BoldHomeMath.tickGap - 0.01)
                XCTAssertGreaterThanOrEqual(edges.right.x - ends.right.x, BoldHomeMath.tickGap - 0.01)
            }
        }
    }

    /// Die Lupe bleibt im Bild und berührt weder Körperlinie noch Messlinie.
    func testLoupeStaysInTheFreeCorner() {
        let points = ExampleBody.curve(.init(shoulders: 0.0095))
        for width in [375, 393, 420, 440] as [CGFloat] {
            for height in [300, 330, 440] as [CGFloat] {
                let place = BoldHomeMath.place(points: points, size: CGSize(width: width, height: height))
                let loupe = BoldHomeMath.loupe(points, place: place, width: width, headroom: 44)
                let radius: CGFloat = loupe.diameter / 2
                XCTAssertLessThanOrEqual(loupe.center.x + radius, width - 15)
                XCTAssertGreaterThanOrEqual(loupe.center.y - radius, -44.01)
                for point in points.map(place.point) where point.y > 0 {
                    let dx: CGFloat = point.x - loupe.center.x
                    let dy: CGFloat = point.y - loupe.center.y
                    XCTAssertGreaterThan((dx * dx + dy * dy).squareRoot(), radius + 2, "\(width) \(height)")
                }
                let ring: CGFloat = loupe.diameter / ShoulderLoupe.zoom / 2
                let spot: CGFloat = place.point(CGPoint(x: 0, y: BoldHomeMath.loupeRow)).y
                let ruler: CGFloat = place.point(CGPoint(x: 0, y: BoldHomeMath.shoulderRow)).y
                XCTAssertGreaterThan(spot - ring, ruler, "der Ring liegt unter der Messlinie")
            }
        }
    }
}
