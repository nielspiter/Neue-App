import CoreGraphics
import XCTest
import PhotoCore
@testable import Habgut

/// Schilder auf dem Foto (neue Gestaltung): nie übereinander, nie außerhalb, und keine Sache geht verloren.
@MainActor
final class SignPlacementTests: XCTestCase {
    private let areas: [CGSize] = [CGSize(width: 420, height: 396), CGSize(width: 393, height: 340), CGSize(width: 375, height: 250),
                                   CGSize(width: 375, height: 225)]

    private func check(_ placed: [Int: CGRect], _ signs: [SignMath.Sign], _ area: CGSize, _ note: String) {
        let inside: CGRect = CGRect(origin: .zero, size: area).insetBy(dx: SignMath.inset - 0.01, dy: SignMath.inset - 0.01)
        let rects: [(Int, CGRect)] = placed.sorted { $0.key < $1.key }.map { ($0.key, $0.value) }
        var covered: CGFloat = 0
        for (position, entry) in rects.enumerated() {
            let rect: CGRect = entry.1
            XCTAssertTrue(inside.contains(rect), "\(note): außerhalb \(rect)")
            covered += rect.width * rect.height
            guard let sign = signs.first(where: { $0.id == entry.0 }) else { XCTFail("\(note): unbekannt"); continue }
            XCTAssertEqual(rect.size, sign.size, note)
            XCTAssertLessThanOrEqual(SignMath.distance(sign.point, rect), SignMath.reach, "\(note): zu weit weg")
            for other in signs where other.id != sign.id && rect.contains(other.point) {
                XCTAssertTrue(rect.contains(sign.point), "\(note): steht an der falschen Sache")
            }
            for later in rects.dropFirst(position + 1) {
                XCTAssertFalse(rect.insetBy(dx: -SignMath.gap + 0.01, dy: -SignMath.gap + 0.01).intersects(later.1), "\(note): überlappt")
            }
        }
        XCTAssertLessThanOrEqual(covered, area.width * area.height * SignMath.mostCovered + 0.5, note)
    }

    /// Wenige bis 25 Sachen, kleine bis große Schilder, auch dicht beieinander und genau am Rand.
    func testSignsNeverOverlapOrLeaveThePhoto() {
        var seed: UInt64 = 19
        func next() -> CGFloat {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return CGFloat((seed >> 33) % 1_001) / 1_000
        }
        for area in areas {
            for count in [1, 3, 7, 12, 25] {
                for scale in [1, 1.4, 2] as [CGFloat] {
                    let signs: [SignMath.Sign] = (0..<count).map { id in
                        let point = CGPoint(x: next() * area.width, y: next() * area.height)
                        let size = CGSize(width: (90 + next() * 80) * scale, height: 44 * scale)
                        return SignMath.Sign(id: id, point: point, size: size)
                    }
                    let placed: [Int: CGRect] = SignMath.place(signs, in: area)
                    XCTAssertFalse(placed.isEmpty, "mindestens ein Schild findet Platz")
                    check(placed, signs, area, "\(area) \(count) \(scale)")
                    XCTAssertEqual(placed, SignMath.place(signs, in: area), "immer dieselben Plätze")
                }
            }
        }
    }

    func testTooLargeOrNoSigns() {
        let area = CGSize(width: 375, height: 250)
        XCTAssertTrue(SignMath.place([], in: area).isEmpty)
        let wide = SignMath.Sign(id: 0, point: CGPoint(x: 180, y: 120), size: CGSize(width: 370, height: 44))
        XCTAssertTrue(SignMath.place([wide], in: area).isEmpty, "kommt als Zeile unter das Foto")
        let one = SignMath.Sign(id: 0, point: .zero, size: CGSize(width: 100, height: 44))
        XCTAssertEqual(SignMath.place([one], in: area)[0], CGRect(x: 8, y: 8, width: 100, height: 44), "am Rand ganz im Bild")
        // Zwei Sachen an derselben Stelle: Beide Schilder oder eins, aber nie übereinander.
        let two = [one, SignMath.Sign(id: 1, point: .zero, size: CGSize(width: 100, height: 44))]
        check(SignMath.place(two, in: area), two, area, "gleiche Stelle")
    }

    /// Beispielzimmer: Auf großen iPhones stehen alle sieben Schilder, auf dem kleinen mindestens fünf.
    func testDemoRoomKeepsItsSigns() throws {
        let demo = try XCTUnwrap(DemoInventory.analysis())
        let spots: [CGPoint] = demo.items.map { CGPoint(x: CGFloat($0.spotX ?? 0) / 1000, y: CGFloat($0.spotY ?? 0) / 1000) }
        let shape = SignMath.Shape(image: CGSize(width: 1_600, height: 1_280), spots: spots)
        for (width, room, least) in [(420, 396, 7), (393, 340, 7), (375, 250, 5)] as [(CGFloat, CGFloat, Int)] {
            let area = CGSize(width: width, height: SignMath.height([shape], width: width, room: room))
            let drawn: CGRect = SignMath.drawn(shape, in: area)
            let signs: [SignMath.Sign] = spots.enumerated().map { id, spot in
                let point = CGPoint(x: drawn.minX + spot.x * drawn.width, y: drawn.minY + spot.y * drawn.height)
                XCTAssertTrue(CGRect(origin: .zero, size: area).contains(point), "Sache \(id) ist zu sehen")
                return SignMath.Sign(id: id, point: point, size: CGSize(width: id == 3 ? 150 : 116, height: id == 2 ? 57 : 44))
            }
            let placed: [Int: CGRect] = SignMath.place(signs, in: area)
            check(placed, signs, area, "\(width)")
            XCTAssertGreaterThanOrEqual(placed.count, least, "\(width)")
        }
    }

    /// Das Foto füllt die Fläche immer ganz und wird für keine Sache zu eng beschnitten, wenn es sich vermeiden lässt.
    func testPhotoFillsItsArea() {
        let images = [CGSize(width: 1_600, height: 1_280), CGSize(width: 1_200, height: 1_600), CGSize(width: 1_600, height: 900)]
        let sets: [[CGPoint]] = [[], [CGPoint(x: 0.5, y: 0.5)], [CGPoint(x: 0.02, y: 0.1), CGPoint(x: 0.98, y: 0.6)], [CGPoint(x: 1, y: 1)]]
        for image in images {
            for spots in sets {
                for room in [-200, 250, 400] as [CGFloat] {
                    let shape = SignMath.Shape(image: image, spots: spots)
                    let height: CGFloat = SignMath.height([shape], width: 393, room: room)
                    XCTAssertGreaterThanOrEqual(height, 200)
                    XCTAssertLessThanOrEqual(height, 620)
                    let area = CGSize(width: 393, height: height)
                    let drawn: CGRect = SignMath.drawn(shape, in: area)
                    XCTAssertTrue(drawn.insetBy(dx: -0.01, dy: -0.01).contains(CGRect(origin: .zero, size: area)), "\(image) \(spots) \(room)")
                    if image.width > image.height, height >= 393 * image.height / image.width - 0.01 {
                        for spot in spots {
                            let x: CGFloat = drawn.minX + spot.x * drawn.width
                            XCTAssertTrue((-0.01...393.01).contains(x), "seitlich abgeschnitten")
                        }
                    }
                }
            }
        }
        XCTAssertEqual(SignMath.drawn(SignMath.Shape(image: .zero, spots: []), in: CGSize(width: 393, height: 300)), .zero)
    }

    // MARK: Text der Schilder

    private func label(_ title: String, _ value: String = "60–120 €", maxText: CGFloat = 130) -> SignLabel? {
        SignLabel.make(title: title, value: value, points: 13, lineHeight: 16, maxText: maxText,
                       bold: { CGFloat($0.count) * 7.3 }, plain: { CGFloat($0.count) * 7 })
    }

    func testLabelsBreakOnlyBetweenWords() throws {
        let short = try XCTUnwrap(label("Sofa"))
        XCTAssertEqual(short.lines, ["Sofa"])
        XCTAssertGreaterThanOrEqual(short.size.height, 44)
        let two = try XCTUnwrap(label("etwa 2 × Bücherregal"))
        XCTAssertEqual(two.lines, ["etwa 2 ×", "Bücherregal"])
        XCTAssertGreaterThan(two.size.height, short.size.height)
        XCTAssertNil(label("Geschirrspülmaschinenbesteckkorb"), "zu langes Wort: Zeile unter dem Foto statt abgeschnitten")
        XCTAssertNil(label("Kaffeevollautomat mit Milchaufschäumer und Tassenwärmer"))
        XCTAssertNil(label(""))
    }

    // MARK: Zahl darüber

    func testSumCountsOnlyWhatIsNew() throws {
        let items: [DetectedItem] = try XCTUnwrap(DemoInventory.analysis()).items
        let all = FoundSum(items, free: Set(items.indices))
        XCTAssertEqual(all.count, 7)
        XCTAssertEqual(all.range, ValueRange(low: 2_540, high: 4_360))
        XCTAssertFalse(all.leavesOut)
        XCTAssertEqual(all.above, T("result.found", 7))
        let some = FoundSum(items, free: Set(items.indices.dropFirst()))
        XCTAssertEqual(some.range, ValueRange(low: 1_640, high: 2_960), "das Sofa steht vielleicht schon in der Liste")
        XCTAssertEqual(some.above, T("result.found.some", 6))
        var worthless: DetectedItem = items[0]
        worthless.newValueLow = 0
        worthless.newValueHigh = 0
        XCTAssertNil(FoundSum([worthless], free: [0]).number, "ohne Wert keine erfundene Zahl")
    }

    // MARK: Beispiele für die Bildschirmfotos

    func testShotVariants() throws {
        let demo = try XCTUnwrap(DemoInventory.analysis())
        XCTAssertEqual(ScreenshotSupport.varied(demo, as: "one").items.count, 1)
        XCTAssertTrue(ResultPick(ScreenshotSupport.varied(demo, as: "unsure").items).selected.isEmpty, "Unsicheres bleibt ohne Haken")
        XCTAssertEqual(ScreenshotSupport.varied(demo, as: "many").items.count, 25)
        let photos: [DetectedItem] = ScreenshotSupport.varied(demo, as: "photos").items
        XCTAssertEqual(ResultPick.findTwins(photos, listed: [], photos: 2)[7], .suggested(0))
        XCTAssertEqual(ScreenshotSupport.varied(demo, as: "sonst"), demo)
    }
}
