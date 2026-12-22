import XCTest
@testable import Formwerk

/// Körperlinie mit künstlichen Masken: bekannte Form hinein, bekannte Kontur und Breiten heraus.
final class OutlineTests: XCTestCase {
    private func rectangleMask(width: Int = 100, height: Int = 100, x: Range<Int>, y: Range<Int>) -> BodyMask {
        var pixels = [UInt8](repeating: 0, count: width * height)
        for row in y { for column in x { pixels[row * width + column] = 255 } }
        return BodyMask(width: width, height: height, pixels: pixels)
    }

    private func outline(_ variation: ExampleBody.Variation = .init(), scale: Double = 0.86, center: Double = 0.5) throws -> BodyOutline {
        try XCTUnwrap(BodyOutline.trace(ExampleBody.mask(variation: variation, scale: scale, center: center)))
    }

    private func area(_ points: [CGPoint]) -> Double {
        var sum = 0.0
        for index in points.indices {
            let a = points[index], b = points[(index + 1) % points.count]
            sum += Double(a.x * b.y - b.x * a.y)
        }
        return abs(sum) / 2
    }

    // MARK: Kontur

    func testRectangleBoundaryIsItsBorder() {
        let points = rectangleMask(x: 20..<50, y: 40..<60).boundary()
        // Rand eines Rechtecks aus 30 × 20 Bildpunkten: 2 × 30 + 2 × 20 − 4.
        XCTAssertEqual(points.count, 96)
        XCTAssertEqual(points.map(\.x).min(), 20.5)
        XCTAssertEqual(points.map(\.x).max(), 49.5)
        XCTAssertEqual(points.map(\.y).min(), 40.5)
        XCTAssertEqual(points.map(\.y).max(), 59.5)
        XCTAssertEqual(area(points), 29 * 19, accuracy: 0.001)
    }

    func testRunsMeasureKnownWidth() throws {
        let run = try XCTUnwrap(rectangleMask(x: 20..<50, y: 40..<60).runs(row: 50).first)
        XCTAssertEqual(run.upperBound - run.lowerBound, 30, accuracy: 1.01)
        XCTAssertTrue(rectangleMask(x: 20..<50, y: 40..<60).runs(row: 10).isEmpty)
    }

    func testEllipseKeepsItsArea() {
        var pixels = [UInt8](repeating: 0, count: 200 * 200)
        for y in 0..<200 {
            for x in 0..<200 {
                let dx = (Double(x) - 99.5) / 40, dy = (Double(y) - 99.5) / 70
                if dx * dx + dy * dy <= 1 { pixels[y * 200 + x] = 255 }
            }
        }
        let raw = BodyMask(width: 200, height: 200, pixels: pixels).boundary()
        XCTAssertEqual(area(raw), Double.pi * 40 * 70, accuracy: Double.pi * 40 * 70 * 0.03)
        let line = BodyOutline.resampled(BodyOutline.smoothed(raw, radius: 2), count: 420)
        XCTAssertEqual(line.count, 420)
        XCTAssertEqual(area(line), area(raw), accuracy: area(raw) * 0.02)
    }

    func testOnlyLargestBodyCounts() throws {
        var mask = rectangleMask(x: 30..<60, y: 20..<80)
        for y in 5..<15 { for x in 80..<90 { mask.pixels[y * 100 + x] = 255 } }
        let body = try XCTUnwrap(mask.largestBody())
        XCTAssertFalse(body.isBody(85, 10))
        XCTAssertTrue(body.isBody(40, 50))
    }

    func testNothingInPictureGivesNoLine() {
        XCTAssertNil(BodyOutline.trace(BodyMask(width: 100, height: 100, pixels: [UInt8](repeating: 0, count: 10_000))))
        // Ein Fleck unter 2 % des Bildes ist kein Mensch.
        XCTAssertNil(BodyOutline.trace(rectangleMask(x: 10..<18, y: 10..<18)))
    }

    // MARK: Bekannte Körperbreiten

    func testKnownWidthsOfExampleBody() throws {
        let line = try outline()
        XCTAssertEqual(line.points.count, BodyOutline.pointCount)
        XCTAssertEqual(line.bodyHeight, 0.86, accuracy: 0.006)
        XCTAssertFalse(line.isCutOff)
        XCTAssertTrue(line.armsAreFree)
        XCTAssertEqual(line.tilt, 0, accuracy: 0.6)
        let shoulders = try XCTUnwrap(line.shoulders), waist = try XCTUnwrap(line.waist)
        XCTAssertEqual(shoulders.width / line.bodyHeight, 0.263, accuracy: 0.005)
        XCTAssertEqual(waist.width / line.bodyHeight, 0.171, accuracy: 0.004)
    }

    func testDistanceAndPositionDoNotChangeProportions() throws {
        let near = try outline(scale: 0.9), far = try outline(scale: 0.8, center: 0.45)
        let comparison = OutlineComparison(before: far, after: near)
        XCTAssertEqual(comparison.issues, [])
        XCTAssertEqual(comparison.shoulders?.isSame, true)
        XCTAssertEqual(comparison.waist?.isSame, true)
        XCTAssertEqual(comparison.waist?.text, T("measure.same"))
    }

    func testKnownChangeIsMeasured() throws {
        let comparison = OutlineComparison(before: try outline(.init(waist: 0.0055)), after: try outline(.init(shoulders: 0.004)))
        XCTAssertTrue(comparison.isComparable)
        XCTAssertEqual(comparison.shoulders?.percent ?? 0, 3, accuracy: 1)
        XCTAssertEqual(comparison.waist?.percent ?? 0, -6, accuracy: 1)
        XCTAssertEqual(comparison.shoulders?.text.hasPrefix("+"), true)
        XCTAssertEqual(comparison.waist?.text.hasPrefix("−"), true)
    }

    // MARK: Keine Maße bei ungleicher Ausrichtung

    private func assertNoNumbers(_ comparison: OutlineComparison, _ issue: AlignmentIssue, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(comparison.issues.contains(issue), "\(comparison.issues)", file: file, line: line)
        XCTAssertFalse(comparison.isComparable, file: file, line: line)
        XCTAssertNil(comparison.shoulders, file: file, line: line)
        XCTAssertNil(comparison.waist, file: file, line: line)
        XCTAssertFalse(issue.hint.isEmpty, file: file, line: line)
    }

    func testMissingLineGivesHint() throws {
        assertNoNumbers(OutlineComparison(before: nil, after: try outline()), .missing)
    }

    func testTiltedPictureGivesHint() throws {
        assertNoNumbers(OutlineComparison(before: try outline(), after: try outline(.init(lean: 4))), .tilt)
    }

    func testDifferentDistanceGivesHint() throws {
        assertNoNumbers(OutlineComparison(before: try outline(scale: 0.6), after: try outline(scale: 0.9)), .distance)
    }

    func testDifferentArmsGiveHint() throws {
        assertNoNumbers(OutlineComparison(before: try outline(), after: try outline(.init(arms: 0.05))), .arms)
    }

    func testTurnedBodyGivesHint() throws {
        assertNoNumbers(OutlineComparison(before: try outline(), after: try outline(.init(shoulders: 0.014))), .turned)
    }

    func testCutOffBodyGivesHint() throws {
        let cut = try outline(scale: 1.1)
        XCTAssertTrue(cut.isCutOff)
        assertNoNumbers(OutlineComparison(before: try outline(), after: cut), .cutOff)
    }

    // MARK: Darstellung

    func testLinesLieOnTopOfEachOther() throws {
        let near = try outline(scale: 0.9), far = try outline(scale: 0.7, center: 0.4)
        for line in [near, far] {
            let inBody = line.points.map(line.inBody)
            XCTAssertEqual(inBody.map(\.y).min() ?? 1, 0, accuracy: 0.01)
            XCTAssertEqual(inBody.map(\.y).max() ?? 0, 1, accuracy: 0.01)
        }
        let size = CGSize(width: 200, height: 300)
        for line in [near, far] {
            let frame = AlignedPhoto.frame(for: line, in: size)
            // Scheitel und Fußsohle stehen bei jedem Foto an derselben Stelle.
            XCTAssertEqual(frame.minY + CGFloat(line.top) * frame.height, 15, accuracy: 0.5)
            XCTAssertEqual(frame.minY + CGFloat(line.bottom) * frame.height, 285, accuracy: 0.5)
        }
    }

    func testOutlineSurvivesStorage() throws {
        let line = try outline()
        XCTAssertEqual(try JSONDecoder().decode(BodyOutline.self, from: JSONEncoder().encode(line)), line)
    }
}
