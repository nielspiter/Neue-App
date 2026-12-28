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
        var line = try XCTUnwrap(BodyOutline.trace(ExampleBody.mask(variation: variation, scale: scale, center: center)))
        // Wie mit der Kamera der App: gleiche Neigung, gleiche Kleidung.
        line.capture = CaptureInfo(pitch: 0, outfit: "a")
        return line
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
        XCTAssertEqual(shoulders.width / line.bodyHeight, 0.266, accuracy: 0.005)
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
        let comparison = OutlineComparison(before: try outline(.init(waist: 0.0055)), after: try outline(.init(shoulders: 0.0078)))
        XCTAssertTrue(comparison.isComparable)
        XCTAssertEqual(comparison.shoulders?.percent ?? 0, 4, accuracy: 1)
        XCTAssertEqual(comparison.waist?.percent ?? 0, -6, accuracy: 1)
        XCTAssertEqual(comparison.shoulders?.text.hasPrefix("+"), true)
        XCTAssertEqual(comparison.waist?.text.hasPrefix("−"), true)
        // Neben „schmaler“ steht die Zahl ohne Vorzeichen.
        XCTAssertEqual(comparison.waist?.phrase(.waist).contains("−"), false)
        XCTAssertEqual(comparison.waist?.phrase(.waist).hasSuffix(T("change.waist.narrower")), true)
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
            let frame = AlignedPhoto.frame(for: line, in: size), place = AlignedPhoto.place(in: size)
            // Scheitel, Fußsohle und Körpermitte stehen bei jedem Foto an derselben Stelle, genau unter der gezeichneten Linie.
            XCTAssertEqual(frame.minY + CGFloat(line.top) * frame.height, place.crownY, accuracy: 0.5)
            XCTAssertEqual(frame.minY + CGFloat(line.bottom) * frame.height, place.crownY + place.height, accuracy: 0.5)
            XCTAssertEqual(frame.minX + CGFloat(line.axis) * frame.height, 100, accuracy: 0.5)
        }
    }

    func testSoftEdgesGiveFinerPoints() {
        // Rand bei x = 50 halb grau: Der Körper endet zwischen zwei Bildpunkten, nicht auf einem.
        var mask = rectangleMask(x: 20..<50, y: 40..<60)
        for row in 40..<60 { mask.pixels[row * 100 + 50] = 100 }
        let refined = mask.refined([CGPoint(x: 49.5, y: 50.5)])
        XCTAssertGreaterThan(refined[0].x, 49.6)
        XCTAssertLessThan(refined[0].x, 50.5)
        XCTAssertEqual(refined[0].y, 50.5, accuracy: 0.001)
    }

    // MARK: Der blaue Spalt

    private func makeStory(_ first: ExampleBody.Variation, _ newest: ExampleBody.Variation, scale: Double = 0.86) throws -> LineStory {
        let old = try outline(first, scale: scale), new = try outline(newest)
        return LineStory(newest: new, first: (date: Date(timeIntervalSince1970: 0), outline: old), comparison: OutlineComparison(before: old, after: new))
    }

    private func gap(_ story: LineStory) -> [[CGPoint]] {
        LineGap.pieces(from: story.first, to: story.newest, sides: story.sides)
    }

    func testMeasuredChangeIsBlueOnBothSides() throws {
        let story = try makeStory(.init(waist: 0.0055), .init(shoulders: 0.0078))
        XCTAssertEqual(story.sides, LineGap.Sides(shoulders: .wider, waist: .narrower))
        XCTAssertTrue(story.showsGap)
        // Schulter links und rechts, Taille links und rechts.
        XCTAssertEqual(gap(story).count, 4)
        // Die neue Schulter liegt außen, die neue Taille innen.
        let old = try XCTUnwrap(LineGap.edge(story.first, part: .shoulders, right: true, at: 0.215))
        let new = try XCTUnwrap(LineGap.edge(story.newest, part: .shoulders, right: true, at: 0.215))
        XCTAssertGreaterThan(new.x, old.x)
        let oldWaist = try XCTUnwrap(LineGap.edge(story.first, part: .waist, right: false, at: 0.378))
        let newWaist = try XCTUnwrap(LineGap.edge(story.newest, part: .waist, right: false, at: 0.378))
        XCTAssertGreaterThan(newWaist.x, oldWaist.x)
    }

    func testWiderAndNarrowerHaveTheirOwnSign() throws {
        let sides = try makeStory(.init(waist: 0.0055), .init(shoulders: 0.0078)).sides
        XCTAssertEqual(sides.only(.wider), LineGap.Sides(shoulders: .wider))
        XCTAssertEqual(sides.only(.narrower), LineGap.Sides(waist: .narrower))
        let change = OutlineComparison.Change(percent: -6)
        XCTAssertEqual(change.word(.waist), T("change.waist.narrower"))
        XCTAssertEqual(OutlineComparison.Change(percent: 3).word(.shoulders), T("change.shoulders.wider"))
        XCTAssertEqual(OutlineComparison.Change(percent: 0).word(.waist), "")
        // Die Schraffur steht nur dort, wo wirklich ein Abstand ist.
        let edge = [CGPoint(x: 10, y: 0), CGPoint(x: 10, y: 40)], inner = [CGPoint(x: 4, y: 0), CGPoint(x: 4, y: 40)]
        XCTAssertFalse(Hatch.path(edge, inner).isEmpty)
        XCTAssertTrue(Hatch.path(edge, edge).isEmpty)
    }

    func testSmallChangeStaysWithoutBlue() throws {
        let story = try makeStory(.init(), .init(shoulders: 0.001, waist: 0.0006))
        XCTAssertFalse(story.showsGap)
        XCTAssertTrue(gap(story).isEmpty)
    }

    func testMovedArmsAreNoChange() throws {
        let story = try makeStory(.init(), .init(arms: 0.02))
        XCTAssertFalse(story.showsGap)
        XCTAssertTrue(gap(story).isEmpty)
    }

    func testUnequalPhotosShowNoFirstLine() throws {
        let story = try makeStory(.init(waist: 0.0055), .init(shoulders: 0.0045), scale: 0.6)
        XCTAssertTrue(story.first.isEmpty)
        XCTAssertFalse(story.showsGap)
        XCTAssertNil(story.comparison?.shoulders)
    }

    func testEveryPhotoIsComparedWithTheFirst() throws {
        func checkIn(_ day: Double, _ line: BodyOutline?) -> CheckIn {
            CheckIn(date: Date(timeIntervalSince1970: day * 86_400), outline: line, analysis: nil)
        }
        let cut = try outline(scale: 1.1)
        let list = [checkIn(0, cut), checkIn(1, try outline(.init(waist: 0.0055))), checkIn(15, nil),
                    checkIn(29, try outline(.init(shoulders: 0.0075))), checkIn(43, try outline(.init(shoulders: 0.0078)))]
        let story = try XCTUnwrap(LineStory(list))
        // Das abgeschnittene erste Foto zählt nicht als Anfang.
        XCTAssertEqual(story.since, list[1].date)
        XCTAssertTrue(story.showsGap)
        XCTAssertNil(LineStory([checkIn(0, nil)]))
        let lines = HistoryLines(list).lines
        XCTAssertEqual(lines.map(\.isStart), [false, true, false, false, false])
        XCTAssertNil(lines[0].story)
        XCTAssertEqual(HistoryLines(list).latest?.shoulders?.percent, 4)
    }

    // MARK: Kleidung

    /// Die ungeglättete Linie des Beispielfotos: ein Mann im T-Shirt.
    private func rawShirtLine(_ name: String = "beispiel-anfang") throws -> BodyOutline {
        let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"))
        return try JSONDecoder().decode(BodyOutline.self, from: Data(contentsOf: url))
    }

    /// Größter Rücksprung nach innen an der Außenseite des Oberarms auf kurzer Höhe.
    private func sleeveStep(_ line: BodyOutline, right: Bool) -> CGFloat {
        let edge = LineGap.edge(line.points.map(line.inBody), part: .shoulders, right: right, rows: 0.25...0.345).compactMap { $0 }
        var deepest: CGFloat = 0
        for (index, point) in edge.enumerated() {
            for next in edge.dropFirst(index + 1).prefix(3) { deepest = max(deepest, abs(point.x) - abs(next.x)) }
        }
        return deepest
    }

    func testSleevesLeaveNoStepOnTheArm() throws {
        let raw = try rawShirtLine()
        let clean = raw.withoutSleeves()
        XCTAssertEqual(clean.points.count, raw.points.count)
        for right in [false, true] {
            XCTAssertGreaterThan(sleeveStep(raw, right: right), 0.004)
            XCTAssertLessThan(sleeveStep(clean, right: right), 0.002)
        }
    }

    /// Direkt auf dem Foto läuft die Linie um die Ärmel herum; alle Maße bleiben dieselben.
    func testLineOnPhotoKeepsTheSleeves() throws {
        let clean = try rawShirtLine().withoutSleeves()
        let shown = clean.onPhoto
        XCTAssertEqual(shown.points.count, clean.points.count)
        XCTAssertEqual(shown.shoulders, clean.shoulders)
        for right in [false, true] { XCTAssertGreaterThan(sleeveStep(shown, right: right), 0.004) }
        // Ältere Einträge kennen diese Linie nicht.
        var old = clean
        old.photoPoints = nil
        XCTAssertEqual(old.onPhoto.points, old.points)
    }

    /// Glätten ändert keine Zahl: weder die gespeicherten Maße noch die Linie dort, wo gemessen wird.
    func testSmoothingSleevesKeepsTheMeasures() throws {
        for name in ["beispiel-anfang", "beispiel-heute"] {
            let raw = try rawShirtLine(name)
            let clean = raw.withoutSleeves()
            XCTAssertEqual(clean.shoulders, raw.shoulders)
            XCTAssertEqual(clean.waist, raw.waist)
            XCTAssertEqual(clean.bodyHeight, raw.bodyHeight)
            let old = raw.points.map(raw.inBody), new = clean.points.map(clean.inBody)
            for right in [false, true] {
                let shoulder = try XCTUnwrap(LineGap.edge(old, part: .shoulders, right: right, at: 0.2))
                let sameShoulder = try XCTUnwrap(LineGap.edge(new, part: .shoulders, right: right, at: 0.2))
                XCTAssertEqual(shoulder.x, sameShoulder.x, accuracy: 0.0003)
                let waist = try XCTUnwrap(LineGap.edge(old, part: .waist, right: right, at: 0.375))
                let sameWaist = try XCTUnwrap(LineGap.edge(new, part: .waist, right: right, at: 0.375))
                XCTAssertEqual(waist.x, sameWaist.x, accuracy: 0.0015)
            }
        }
    }

    /// Ohne Ärmel bleibt der Oberarm genau, wie er ist.
    func testBareArmsStayUntouched() {
        let body = ExampleBody.curve(.init(shoulders: 0.0052), steps: 2)
        let smooth = SleeveLine.smoothed(body)
        XCTAssertEqual(smooth.count, body.count)
        for right in [false, true] {
            let before = LineGap.edge(body, part: .shoulders, right: right), after = LineGap.edge(smooth, part: .shoulders, right: right)
            for (a, b) in zip(before, after) { XCTAssertEqual(a?.x ?? 0, b?.x ?? 0, accuracy: 0.0001) }
        }
    }

    /// Unter einem weiten Ärmel liegt die Achsel tiefer. Der Spalt beginnt erst darunter und springt nie quer über den Arm.
    func testGapNeverCrossesTheArm() throws {
        let old = try rawShirtLine().withoutSleeves(), new = try rawShirtLine("beispiel-heute").withoutSleeves()
        // Die Beispielfotos unterscheiden sich um rund 3 % und gelten damit als gleich; hier zählt nur die Form des Spalts.
        let change = OutlineComparison(issues: [], shoulders: .init(percent: 0), waist: .init(percent: -5))
        let story = LineStory(newest: new, first: (date: Date(timeIntervalSince1970: 0), outline: old), comparison: change)
        XCTAssertEqual(story.sides, LineGap.Sides(waist: .narrower))
        let pieces = gap(story)
        XCTAssertEqual(pieces.count, 2)
        for piece in pieces {
            for (a, b) in zip(piece, piece.dropFirst()) { XCTAssertLessThan(abs(a.x - b.x), 0.02) }
        }
    }

    func testOutlineSurvivesStorage() throws {
        let line = try outline()
        XCTAssertEqual(try JSONDecoder().decode(BodyOutline.self, from: JSONEncoder().encode(line)), line)
    }
}
