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

    func testProtectionShowsNoNumberNoNote() {
        let shown = reading(Change(percent: 4), Change(percent: -5), isProtected: true)
        XCTAssertNil(shown.shoulders)
        XCTAssertNil(shown.waist)
        XCTAssertNil(shown.note)
        XCTAssertEqual(title(shown), .days(12))
        XCTAssertNil(BoldHomeReading(comparison: nil, isProtected: true, hidesNumbers: true, photos: 1).note)
    }

    func testHiddenNumbersStayHidden() {
        let shown = reading(Change(percent: 4), Change(percent: -5), hidesNumbers: true)
        XCTAssertNil(shown.shoulders)
        XCTAssertNil(shown.waist)
        XCTAssertEqual(shown.note, .hidden)
        XCTAssertEqual(title(shown), .days(12))
        // Das Blau bleibt wie bisher sichtbar und erklärt, aber ohne Zahl.
        let facts = BoldHomeFacts(reading: shown, sides: .init(shoulders: .wider), title: title(shown))
        XCTAssertNil(facts.change)
        XCTAssertEqual(facts.legend, .wider)
        XCTAssertNil(facts.amount, "ausgeblendet heißt auch neben der Figur ausgeblendet")
        XCTAssertFalse(facts.namesValue)
    }

    func testMeasuredValues() {
        let shown = reading(Change(percent: 4), Change(percent: -5))
        XCTAssertEqual(shown.shoulders?.percent, 4)
        XCTAssertEqual(shown.waist?.percent, -5)
        XCTAssertNil(shown.note)
        XCTAssertNil(reading(same, same).note)
    }

    func testUnsureIsSaidOnce() {
        let both = reading(unsure, unsure)
        XCTAssertEqual(both.shoulders, unsure)
        XCTAssertNil(both.waist)
        XCTAssertEqual(both.note, .nextPhoto, "in der Figur steht es schon")
        XCTAssertNotEqual(T("measure.waiting.next"), T("measure.waiting"))
        XCTAssertTrue(T("measure.waiting").hasSuffix(T("measure.waiting.next")))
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

    // MARK: Überschrift

    private func title(_ reading: BoldHomeReading, days: Int = 12) -> BoldHomeTitle {
        BoldHomeTitle(hasPhoto: true, days: days, reading: reading)
    }

    func testOnlyAConfirmedChangeOfTheShouldersBecomesTheTitle() {
        XCTAssertEqual(title(reading(Change(percent: 4), Change(percent: -5))), .shoulders(4))
        XCTAssertFalse(title(reading(Change(percent: -4), nil)).namesChange, "schmaler nie als Überschrift")
        XCTAssertEqual(title(reading(same, same)), .days(12))
        XCTAssertEqual(title(reading(unsure, unsure)), .days(12))
        XCTAssertEqual(title(reading(nil, nil, issues: [.clothes])), .days(12))
        XCTAssertEqual(title(reading(same, Change(percent: -9))), .days(12), "die Taille ist nie die Überschrift")
        XCTAssertEqual(title(reading(unsure, Change(percent: 9))), .days(12))
    }

    func testDuePhotoAndFirstPhotoComeBeforeTheNumber() {
        let change: BoldHomeReading = reading(Change(percent: 4), nil)
        XCTAssertEqual(title(change, days: 0), .due)
        XCTAssertEqual(title(change, days: -3), .due)
        XCTAssertEqual(BoldHomeTitle(hasPhoto: false, days: 0, reading: change), .first)
        // Dann steht die Zahl an der Schulter.
        let facts = BoldHomeFacts(reading: change, sides: .init(shoulders: .wider), title: .due)
        XCTAssertEqual(facts.change?.percent, 4)
        XCTAssertEqual(facts.legend, .same)
        XCTAssertTrue(facts.namesSince)
    }

    func testNumberIsNotSaidTwice() {
        let change: BoldHomeReading = reading(Change(percent: 4), nil)
        let facts = BoldHomeFacts(reading: change, sides: .init(shoulders: .wider), title: title(change))
        XCTAssertNil(facts.change)
        XCTAssertEqual(facts.legend, .wider, "das Blau ist an der Figur erklärt")
        XCTAssertTrue(facts.namesSince, "der Vergleichstag steht an der Figur")
        XCTAssertEqual(facts.amount?.percent, 4, "neben der Figur steht, was die Überschrift nennt")
        XCTAssertTrue(facts.namesValue)
        let quiet: BoldHomeReading = reading(same, Change(percent: -5))
        XCTAssertNil(BoldHomeFacts(reading: quiet, sides: .init(waist: .narrower), title: title(quiet)).amount, "ohne Veränderung der Schultern keine Zahl")
        XCTAssertEqual(BoldHomeFacts(reading: quiet, sides: .init(waist: .narrower), title: title(quiet)).change, same)
        let open: BoldHomeReading = reading(unsure, Change(percent: -5))
        XCTAssertTrue(BoldHomeFacts(reading: open, sides: .init(waist: .narrower), title: title(open)).namesSince, "die Taille ist belegt")
        let nothing: BoldHomeReading = reading(unsure, unsure)
        XCTAssertFalse(BoldHomeFacts(reading: nothing, sides: .init(), title: title(nothing)).namesSince, "noch nichts verglichen")
    }

    func testTitleTexts() {
        XCTAssertTrue(BoldHomeTitle.shoulders(4).text.contains("4"))
        XCTAssertFalse(BoldHomeTitle.shoulders(4).oneLine.contains("\n"))
        XCTAssertEqual(BoldHomeTitle.days(1).text, T("home.next.one"))
        XCTAssertNil(BoldHomeTitle.days(12).detail)
        XCTAssertEqual(BoldHomeTitle.due.detail, T("home.due.d"))
    }

    // MARK: Maße

    private var stages: [CGSize] {
        let widths: [CGFloat] = [375, 393, 420, 440], heights: [CGFloat] = [184, 200, 222, 260, 300, 390, 520]
        var sizes: [CGSize] = []
        for width in widths {
            for height in heights { sizes.append(CGSize(width: width, height: height)) }
        }
        return sizes
    }

    /// Kopf, beide Schultern und beide Hände stehen ganz im Bild, die Körpermitte in der Mitte.
    func testWholeUpperBodyIsVisibleAndCentered() {
        let newest = ExampleBody.curve(.init(shoulders: 0.0095))
        for size in stages {
            let place = BoldHomeMath.place(size: size)
            XCTAssertEqual(place.axisX, size.width / 2, accuracy: 0.01)
            let seen: [CGPoint] = newest.filter { $0.y < 0.545 }.map(place.point)
            XCTAssertGreaterThan(seen.map(\.y).min() ?? 0, 1, "\(size)")
            XCTAssertLessThanOrEqual(seen.map(\.y).max() ?? .infinity, size.height, "\(size)")
            XCTAssertGreaterThan(seen.map(\.x).min() ?? 0, 2, "\(size)")
            XCTAssertLessThan(seen.map(\.x).max() ?? .infinity, size.width - 2, "\(size)")
        }
    }

    /// Der Strich endet auf der Linie, die Beschriftung steht darüber neben Kopf und Hals.
    func testLabelPointsAtTheShoulderAndStaysClearOfTheHead() {
        let newest = ExampleBody.curve(.init(shoulders: 0.0095)), first = ExampleBody.curve()
        for size in stages {
            let place = BoldHomeMath.place(size: size)
            let anchor: CGPoint = BoldHomeMath.anchor(newest, place: place)
            let distances: [CGFloat] = newest.map { body in
                let point: CGPoint = place.point(body)
                return hypot(point.x - anchor.x, point.y - anchor.y)
            }
            let nearest: CGFloat = distances.min() ?? .infinity
            XCTAssertLessThan(nearest, 5, "\(size)")
            let left: CGFloat = BoldHomeMath.labelLeft(lines: [newest, first], place: place, anchor: anchor)
            let bottom: CGFloat = BoldHomeMath.arc(newest, place: place).y - BoldHomeMath.stroke(place)
            XCTAssertLessThan(left, anchor.x)
            XCTAssertGreaterThan(size.width - 24 - left, 105, "Platz für ein langes Wort: \(size)")
            XCTAssertGreaterThan(bottom, 40, "Platz für zwei Zeilen: \(size)")
            let near: [CGPoint] = newest.map(place.point).filter { $0.y > bottom - 42 && $0.y < bottom && $0.x > place.axisX }
            XCTAssertGreaterThan(left, near.map(\.x).max() ?? 0, "\(size)")
        }
    }

    /// Hände und Hüfte enden über der Trennlinie.
    func testFigureStaysClearOfTheDivider() {
        for size in stages {
            let place = BoldHomeMath.place(size: size)
            XCTAssertLessThanOrEqual(place.point(CGPoint(x: 0, y: BoldHomeMath.bottom)).y, size.height - BoldHomeMath.foot + 0.01, "\(size)")
        }
    }

    /// Die Figur ist groß und endet an der Hüfte: Von der ganzen Höhe bleibt nur der schmale Abstand zur Trennlinie frei.
    func testFigureFillsItsPlaceDownToTheHip() {
        for size in [CGSize(width: 420, height: 390), CGSize(width: 375, height: 235)] {
            let place = BoldHomeMath.place(size: size)
            XCTAssertEqual(place.point(CGPoint(x: 0, y: BoldHomeMath.bottom)).y, size.height - BoldHomeMath.foot, accuracy: 0.5, "\(size)")
        }
        XCTAssertLessThanOrEqual(BoldHomeMath.foot, 12)
    }

    /// „Schmaler“ ist so gut zu sehen wie „breiter“: kräftige Schraffur, der Strich endet außen an ihr. Eine Überschrift wird daraus nie.
    func testNarrowerIsAsReadableAsWiderButNeverTheTitle() {
        XCTAssertGreaterThan(BoldHomeMath.hatchWidth, Hatch.width)
        XCTAssertLessThan(BoldHomeMath.hatchWidth, BoldHomeMath.hatchSpacing / 2, "zwischen den hellen Streifen bleibt mehr Schriftfarbe")
        let first = ExampleBody.curve(.init(shoulders: 0.0095)), newest = ExampleBody.curve()
        for size in stages {
            let place = BoldHomeMath.place(size: size)
            let outer: CGPoint = BoldHomeMath.anchor(first, at: BoldHomeMath.gapRow, place: place)
            XCTAssertGreaterThan(outer.x, BoldHomeMath.anchor(newest, at: BoldHomeMath.gapRow, place: place).x, "\(size)")
        }
        let less: BoldHomeReading = reading(OutlineComparison.Change(percent: -5), nil)
        XCTAssertEqual(title(less), .days(12))
        let facts = BoldHomeFacts(reading: less, sides: .init(shoulders: .narrower), title: title(less))
        XCTAssertEqual(facts.change?.percent, -5)
        XCTAssertEqual(facts.legend, .narrower, "die Streifen sind am Strich erklärt")
        XCTAssertNil(facts.amount, "keine Zahl wie bei „breiter“ in der Überschrift")
    }

    /// Zahl und Erklärung stehen neben Kopf und Hals über der Schulter, nie auf dem Körper.
    func testLabelNeverLiesOnTheBody() {
        let newest = ExampleBody.curve(.init(shoulders: 0.0095)), first = ExampleBody.curve()
        for size in stages {
            let place = BoldHomeMath.place(size: size)
            let left: CGFloat = BoldHomeMath.labelLeft(lines: [newest, first], place: place, anchor: BoldHomeMath.anchor(newest, place: place))
            let bottom: CGFloat = BoldHomeMath.arc(newest, place: place).y - BoldHomeMath.stroke(place)
            let covered: [CGPoint] = newest.map(place.point).filter { $0.x > left && $0.y < bottom }
            XCTAssertTrue(covered.isEmpty, "\(size)")
        }
        let both = BoldHomeLabel(change: nil, legend: .wider, amount: OutlineComparison.Change(percent: 4))
        XCTAssertFalse(both.isEmpty)
        XCTAssertTrue(BoldHomeLabel(change: nil, legend: .same).isEmpty)
    }

    /// Das kräftige Blau liegt auf der neuesten Linie und nur dort, wo sie weiter außen ist.
    func testWiderEdgeLiesOnTheNewestLine() {
        let first = ExampleBody.curve(), newest = ExampleBody.curve(.init(shoulders: 0.0095))
        let edges: [[CGPoint]] = LineGap.widerEdges(from: first, to: newest)
        XCTAssertEqual(edges.count, 2)
        for point in edges.joined() {
            let right: Bool = point.x > 0, height = Double(point.y)
            let now: CGFloat = LineGap.edge(newest, part: .shoulders, right: right, at: height)?.x ?? 0
            let before: CGFloat = LineGap.edge(first, part: .shoulders, right: right, at: height)?.x ?? 0
            XCTAssertEqual(now, point.x, accuracy: 0.0005)
            XCTAssertGreaterThan(abs(now), abs(before))
        }
        XCTAssertTrue(LineGap.widerEdges(from: newest, to: first).isEmpty, "schmaler ist nie blau")
        XCTAssertTrue(LineGap.widerEdges(from: [], to: newest).isEmpty)
    }

    /// Das Blau läuft an beiden Enden in den Umriss aus und ist nirgends dicker als vorgesehen.
    func testWiderBandTapersIntoTheOutline() throws {
        let first = ExampleBody.curve(), newest = ExampleBody.curve(.init(shoulders: 0.0095))
        let place = BoldHomeMath.place(size: CGSize(width: 420, height: 390))
        for edge in LineGap.widerEdges(from: first, to: newest) {
            let band: [CGPoint] = BoldHomeMath.band(edge.map(place.point), width: 3, extra: 3)
            XCTAssertEqual(band.count, edge.count * 2)
            let widths: [CGFloat] = edge.indices.map { index in
                let a: CGPoint = band[index], b: CGPoint = band[band.count - 1 - index]
                return hypot(a.x - b.x, a.y - b.y)
            }
            XCTAssertEqual(try XCTUnwrap(widths.first), 3, accuracy: 0.01)
            XCTAssertEqual(try XCTUnwrap(widths.last), 3, accuracy: 0.01)
            XCTAssertLessThanOrEqual(widths.max() ?? .infinity, 6.01)
        }
        XCTAssertTrue(BoldHomeMath.band([], width: 3, extra: 3).isEmpty)
    }

    /// Der Strich zeigt in den kräftigen Teil des Blaus, nicht auf sein auslaufendes Ende.
    func testPointerMeetsTheStrongPartOfTheBlue() throws {
        let first = ExampleBody.curve(), newest = ExampleBody.curve(.init(shoulders: 0.0095))
        let right: [CGPoint] = try XCTUnwrap(LineGap.widerEdges(from: first, to: newest).last)
        let above: Int = right.filter { Double($0.y) < BoldHomeMath.gapRow }.count
        XCTAssertGreaterThanOrEqual(above, 3)
        XCTAssertLessThan(above, right.count / 2)
    }

    /// iPhone SE und Air: Die Beschriftungen halten Abstand zum Kopf.
    func testLabelsKeepTheirDistanceFromTheHead() {
        let line = ExampleBody.curve()
        for size in [CGSize(width: 375, height: 235), CGSize(width: 420, height: 390)] {
            let place = BoldHomeMath.place(size: size)
            let head: [CGFloat] = line.filter { $0.y < 0.142 }.map { place.point($0).x }
            let left: CGFloat = BoldHomeMath.labelRight(lines: [line], place: place)
            let right: CGFloat = BoldHomeMath.labelLeft(lines: [line], place: place, anchor: BoldHomeMath.anchor(line, place: place))
            XCTAssertGreaterThanOrEqual((head.min() ?? 0) - left, 18, "\(size)")
            XCTAssertGreaterThanOrEqual(right - (head.max() ?? .infinity), 15, "\(size)")
        }
    }

    func testLabelWithoutAnOutlineStaysOnTheFigure() {
        let place = BoldHomeMath.place(size: CGSize(width: 420, height: 390))
        XCTAssertEqual(BoldHomeMath.anchor([], place: place).x, place.axisX + 0.134 * place.height, accuracy: 0.01)
    }

    /// Die Messlinie liegt dort, wo gemessen wird: außen an beiden Schultern, auf einer Höhe.
    func testMeasuringLineRunsFromShoulderToShoulder() {
        let line = ExampleBody.curve()
        for size in stages {
            let place = BoldHomeMath.place(size: size)
            let left: CGPoint = BoldHomeMath.anchor(line, right: false, place: place)
            let right: CGPoint = BoldHomeMath.anchor(line, place: place)
            XCTAssertEqual(left.y, right.y, accuracy: 0.01)
            XCTAssertEqual(right.y, place.point(CGPoint(x: 0, y: 0.2)).y, accuracy: 0.01)
            XCTAssertEqual((left.x + right.x) / 2, place.axisX, accuracy: place.height * 0.01)
            XCTAssertLessThan(BoldHomeMath.arc(line, place: place).y, right.y)
            let edge: CGFloat = BoldHomeMath.labelRight(lines: [line], place: place)
            XCTAssertLessThan(edge, place.axisX)
            XCTAssertGreaterThan(edge - 24, 95, "Platz für ein langes Datum: \(size)")
        }
    }

    func testFigureNamesTheComparedPhotoOrItsOwnDay() {
        let newest = Date(timeIntervalSinceReferenceDate: 800_000_000), since = newest.addingTimeInterval(-42 * 86_400)
        XCTAssertEqual(BoldLineDate(newest: newest, since: since, namesSince: true, isProtected: false), .compared(since))
        XCTAssertEqual(BoldLineDate(newest: newest, since: since, namesSince: false, isProtected: false), .own(newest), "noch unsicher")
        XCTAssertEqual(BoldLineDate(newest: newest, since: nil, namesSince: false, isProtected: false), .own(newest))
        XCTAssertEqual(BoldLineDate.compared(since).title, T("home.figure.compared"))
        XCTAssertEqual(BoldLineDate.own(newest).title, T("home.figure.line"))
        XCTAssertNil(BoldLineDate(newest: newest, since: since, namesSince: true, isProtected: true), "beim Schutzhinweis ohne Aussage")
        XCTAssertNil(BoldLineDate(newest: nil, since: nil, namesSince: false, isProtected: false))
    }

    /// Der Beispiel-Verlauf der Bildschirmfotos zeigt belegte Werte: Das mittlere Foto bestätigt beide.
    func testExampleStoryIsConfirmed() throws {
        let lines = [ScreenshotSupport.beginning, ScreenshotSupport.between, ScreenshotSupport.today]
        let now = Date(timeIntervalSinceReferenceDate: 800_000_000)
        let photos: [BodyPhoto] = zip([-44.0, -16, -2], lines).map { days, line in
            BodyPhoto(date: now.addingTimeInterval(days * 86_400), outline: ScreenshotSupport.line(line))
        }
        let found = try XCTUnwrap(LineStory(PhotoSeries(photos: photos))?.comparison)
        XCTAssertEqual(found.shoulders?.percent, 4)
        XCTAssertEqual(found.waist?.percent, -5)
        XCTAssertFalse(found.isOpen)
    }

    // MARK: Erstes Bild

    /// Titel mit Datum und Satz, Figur, Taille, Training, aufgeklappte Übungen, Gesundheitshinweis.
    private func homeParts(header: CGFloat, isOpen: Bool = false) -> [StageStack.Part] {
        var parts: [StageStack.Part] = [
            .init(role: .fixed, height: header),
            .init(role: .figure, gap: 8),
            .init(role: .extra, height: 48),
            .init(role: .extra, height: 64, gap: 12)
        ]
        if isOpen { parts.append(.init(role: .unfolded, height: 150, gap: 8)) }
        parts.append(.init(role: .fixed, height: 36, gap: 12))
        return parts
    }

    /// iPhone SE und iPhone Air: Platz über den Knöpfen.
    func testNothingIsCutAtTheLowerEdge() {
        for fold in [420, 508, 667] as [CGFloat] {
            for header in [68, 128, 175, 300] as [CGFloat] {
                for note in [0, 44, 64, 90] as [CGFloat] {
                    for yields in [false, true] {
                        let frames = StageStack.frames(homeParts(header: header + note), fold: fold, least: 200, yields: yields)
                        for frame in frames {
                            let isCut: Bool = frame.top < fold - 0.01 && frame.bottom > fold + 0.01
                            XCTAssertFalse(isCut, "\(fold) \(header) \(note)")
                        }
                    }
                }
            }
        }
    }

    func testEverythingFitsOnSmallAndLargePhones() {
        let small = StageStack.frames(homeParts(header: 96), fold: 496, least: 200)
        XCTAssertEqual(small[4].bottom, 496, accuracy: 0.01, "keine Lücke über den Knöpfen")
        XCTAssertGreaterThan(small[1].height, 210)
        let large = StageStack.frames(homeParts(header: 150), fold: 667, least: 200)
        XCTAssertEqual(large[4].bottom, 667, accuracy: 0.01)
        XCTAssertGreaterThan(large[1].height, 330)
    }

    /// Ein langer Schutzhinweis auf dem kleinen Gerät: Die Figur weicht, Training und Gesundheitshinweis bleiben im Bild.
    func testFigureStepsBackForALongCareNote() {
        let frames = StageStack.frames(homeParts(header: 300), fold: 508, least: 200, yields: true)
        XCTAssertLessThanOrEqual(frames[4].bottom, 508)
        XCTAssertGreaterThanOrEqual(frames[1].top, 508 + FoldStack.edge)
    }

    func testUnfoldingExercisesDoesNotMoveTheFigure() {
        let closed = StageStack.frames(homeParts(header: 82), fold: 667, least: 200)
        let open = StageStack.frames(homeParts(header: 82, isOpen: true), fold: 667, least: 200)
        XCTAssertEqual(closed[1], open[1])
        XCTAssertEqual(open[4].top, closed[3].bottom + 8)
        XCTAssertEqual(open[5].top, open[4].bottom + 12, "der Gesundheitshinweis folgt darunter")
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
