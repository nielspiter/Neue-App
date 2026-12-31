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
        // Dann steht die Zahl in der Schulter.
        let facts = BoldHomeFacts(reading: change, sides: .init(shoulders: .wider), title: .due)
        XCTAssertEqual(facts.change?.percent, 4)
        XCTAssertEqual(facts.legend, .same)
        XCTAssertTrue(facts.namesSince)
    }

    func testNumberIsNotSaidTwice() {
        let change: BoldHomeReading = reading(Change(percent: 4), nil)
        let facts = BoldHomeFacts(reading: change, sides: .init(shoulders: .wider), title: title(change))
        XCTAssertNil(facts.change)
        XCTAssertEqual(facts.legend, .wider)
        XCTAssertTrue(facts.namesSince)
        let quiet: BoldHomeReading = reading(same, Change(percent: -5))
        XCTAssertEqual(BoldHomeFacts(reading: quiet, sides: .init(waist: .narrower), title: title(quiet)).change, same)
        let open: BoldHomeReading = reading(unsure, Change(percent: -5))
        XCTAssertFalse(BoldHomeFacts(reading: open, sides: .init(waist: .narrower), title: title(open)).namesSince, "der Zeitraum steht dann bei der Taille")
    }

    func testTitleTexts() {
        XCTAssertTrue(BoldHomeTitle.shoulders(4).text.contains("4"))
        XCTAssertFalse(BoldHomeTitle.shoulders(4).oneLine.contains("\n"))
        XCTAssertEqual(BoldHomeTitle.days(1).text, T("home.next.one"))
        XCTAssertNil(BoldHomeTitle.days(12).detail)
        XCTAssertEqual(BoldHomeTitle.due.detail, T("home.due.d"))
    }

    // MARK: Maße

    func testShoulderFillsTheScreenAndKeepsItsEdge() {
        let newest = ExampleBody.curve(.init(shoulders: 0.0078)), first = ExampleBody.curve()
        for width in [375, 393, 420, 440] as [CGFloat] {
            for height in [140, 180, 244, 300, 390, 520] as [CGFloat] {
                let place = BoldHomeMath.place(lines: [newest, first], size: CGSize(width: width, height: height))
                let seen: [CGPoint] = newest.map(place.point).filter { $0.y > 0 && $0.y < height }
                XCTAssertEqual(seen.map(\.x).max() ?? 0, width - BoldHomeMath.edgeGap, accuracy: 0.5, "\(width) \(height)")
                // Achsel und Rumpf liegen unter dem Bildrand: Hier geht es nur um die Schulter.
                XCTAssertGreaterThan(place.point(CGPoint(x: 0, y: 0.248)).y, height - 0.5)
            }
        }
    }

    /// Die Beschriftung steht ganz auf der Fläche und berührt keine der beiden Linien.
    func testLabelStaysInsideTheShoulder() {
        let wide = ExampleBody.curve(.init(shoulders: 0.0095)), slim = ExampleBody.curve()
        for lines in [[wide, slim], [slim, wide]] {
            for width in [375, 393, 420, 440] as [CGFloat] {
                for height in [180, 244, 300, 390, 520] as [CGFloat] {
                    let room: CGFloat = 92
                    let place = BoldHomeMath.place(lines: lines, size: CGSize(width: width, height: height))
                    let top: CGFloat = BoldHomeMath.labelTop(height: height, room: room)
                    let right: CGFloat = BoldHomeMath.labelRight(lines: lines, place: place, top: top, room: room)
                    XCTAssertLessThanOrEqual(top + room, height, "\(width) \(height)")
                    XCTAssertGreaterThan(right - 24, 180, "Platz für ein langes Datum: \(width) \(height)")
                    let near: [CGPoint] = lines.joined().map(place.point).filter { $0.y > top && $0.y < top + room && $0.x > place.axisX }
                    XCTAssertGreaterThan(near.map(\.x).min() ?? width, right + 6, "\(width) \(height)")
                }
            }
        }
    }

    // MARK: Erstes Bild

    /// Titel, Schulter, Satz, Taille, nächstes Foto, Training, aufgeklappte Übungen.
    private func homeParts(header: CGFloat, note: CGFloat = 0, isOpen: Bool = false) -> [StageStack.Part] {
        var parts: [StageStack.Part] = [
            .init(role: .fixed, height: header),
            .init(role: .figure, gap: 4),
            .init(role: .fixed, height: note),
            .init(role: .extra, height: 48),
            .init(role: .extra, height: 48),
            .init(role: .extra, height: 54)
        ]
        if isOpen { parts.append(.init(role: .unfolded, height: 150, gap: 8)) }
        return parts
    }

    /// iPhone SE und iPhone Air: Platz über Knopf und Gesundheitshinweis.
    func testNothingIsCutAtTheLowerEdge() {
        for fold in [380, 468, 627] as [CGFloat] {
            for header in [68, 128, 175, 300] as [CGFloat] {
                for note in [0, 44, 64] as [CGFloat] {
                    for yields in [false, true] {
                        let frames = StageStack.frames(homeParts(header: header, note: note), fold: fold, least: 140, yields: yields)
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
        let small = StageStack.frames(homeParts(header: 68), fold: 468, least: 140)
        XCTAssertEqual(small[5].bottom, 468, accuracy: 0.01, "keine Lücke über dem Knopf")
        XCTAssertGreaterThan(small[1].height, 235)
        let large = StageStack.frames(homeParts(header: 82), fold: 627, least: 140)
        XCTAssertEqual(large[5].bottom, 627, accuracy: 0.01)
        XCTAssertGreaterThan(large[1].height, 380)
    }

    /// Ein langer Schutzhinweis auf dem kleinen Gerät: Die Figur weicht, Foto und Training bleiben erreichbar.
    func testFigureStepsBackForALongCareNote() {
        let frames = StageStack.frames(homeParts(header: 300), fold: 468, least: 140, yields: true)
        XCTAssertLessThanOrEqual(frames[5].bottom, 468)
        XCTAssertGreaterThanOrEqual(frames[1].top, 468 + FoldStack.edge)
    }

    func testUnfoldingExercisesDoesNotMoveTheFigure() {
        let closed = StageStack.frames(homeParts(header: 82), fold: 627, least: 140)
        let open = StageStack.frames(homeParts(header: 82, isOpen: true), fold: 627, least: 140)
        XCTAssertEqual(closed[1], open[1])
        XCTAssertEqual(open[6].top, closed[5].bottom + 8)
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
