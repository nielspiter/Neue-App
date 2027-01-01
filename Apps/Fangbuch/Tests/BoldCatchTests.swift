import XCTest
import CoreGraphics
import PhotoCore
@testable import Fangbuch

/// Die Fangkarte der neuen Gestaltung: der Balken unter dem Foto, sein Maßstab und die Zeile zur Schonzeit.
@MainActor
final class BoldCatchTests: XCTestCase {
    private let calendar = RuleCheck.calendar
    private let image = CGSize(width: 1536, height: 1024)
    private let guess = LengthInfo.estimated(low: 49, mid: 52, high: 55)

    private func day(_ d: Int, _ m: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: m, day: d, hour: 12))!
    }

    private func outcome(_ species: FishSpecies = .brown_trout, _ length: LengthInfo, region: FishingRegion = .by, date: Date? = nil) -> RuleOutcome {
        RuleCheck.evaluate(species: species, region: region, date: date ?? day(13, 7), length: length, calendar: calendar)
    }

    private func gauge(_ length: LengthInfo, min: Double = 26, max: Double? = nil, club: ClubRule? = nil) -> CatchGauge? {
        let rule = FishRule(minSizeCm: min, minSizeArea: nil, seasons: [], maxSizeCm: max)
        return CatchGauge(outcome: RuleOutcome(verdict: .measure, rule: rule, tableFound: true, areaNote: nil), club: club, length: length)
    }

    // MARK: Balken

    func testStatesAndGaps() throws {
        let cases: [(LengthInfo, CatchGauge.State, Double)] = [
            (.measured(52), .within, 26), (guess, .within, 23), (.measured(26), .within, 0), (.measured(23), .below, 3),
            (.estimated(low: 22, mid: 23, high: 24), .below, 2), (.estimated(low: 24, mid: 26, high: 28), .touches, 0),
            (.estimated(low: 26, mid: 27, high: 28), .within, 0), (.unknown, .none, 0)
        ]
        for (length, state, gap) in cases {
            let value = try XCTUnwrap(gauge(length))
            XCTAssertEqual(value.state, state, "\(length)")
            XCTAssertEqual(value.gap, gap, accuracy: 0.0001, "\(length)")
        }
        let uneven = try XCTUnwrap(gauge(.estimated(low: 30.4, mid: 32, high: 33.6)))
        XCTAssertEqual(uneven.gap, 4, accuracy: 0.0001, "gerechnet wird mit der Zahl, die dasteht")
    }

    /// Eine Spanne, die das Schonmaß schneidet, sagt es in Worten und zeigt im Foto keine Linie.
    func testTouchingSpanStaysCareful() throws {
        let value = try XCTUnwrap(gauge(.estimated(low: 24, mid: 26, high: 28)))
        XCTAssertEqual(value.gapText, T("result.bar.maybeShort"))
        XCTAssertTrue(value.photoLines.isEmpty)
        XCTAssertEqual(value.ticks, [26])
        XCTAssertFalse(value.pieces.contains { $0.kind == .sure })
        XCTAssertEqual(value.pieces.last, CatchGauge.Piece(kind: .guess, from: 24, to: 28))
    }

    func testShortFishShowsWhatIsMissing() throws {
        let value = try XCTUnwrap(gauge(.measured(23)))
        XCTAssertEqual(value.pieces, [CatchGauge.Piece(kind: .zone, from: nil, to: 23), CatchGauge.Piece(kind: .missing, from: 23, to: 26)])
        XCTAssertTrue(value.isOutside)
        XCTAssertEqual(value.photoLines, [26])
    }

    /// Hessen: Im Entnahmefenster steht nie „darüber“, über der Obergrenze warnt der Balken.
    func testWindowNeverReadsAsFree() throws {
        let inside = try XCTUnwrap(gauge(.measured(52), min: 25, max: 60))
        XCTAssertNil(inside.gapText)
        XCTAssertEqual(inside.title, T("result.bar.window"))
        XCTAssertTrue(inside.sizeText(species: "Forelle").contains("60"))
        XCTAssertEqual(try XCTUnwrap(gauge(.estimated(low: 57, mid: 60, high: 63), min: 25, max: 60)).state, .touchesMost)
        let over = try XCTUnwrap(gauge(.measured(65), min: 25, max: 60))
        XCTAssertEqual(over.state, .over)
        XCTAssertEqual(over.gap, 5)
        XCTAssertTrue(over.isOutside)
    }

    func testNoBarWithoutMinimumAndStricterOwnRule() throws {
        XCTAssertNil(CatchGauge(outcome: outcome(.perch, .measured(34)), length: .measured(34)))
        XCTAssertNil(CatchGauge(outcome: outcome(.other, .measured(34)), length: .measured(34)))
        let own = try XCTUnwrap(gauge(.measured(28), club: ClubRule(minSizeCm: 30)))
        XCTAssertEqual(own.least, 30)
        XCTAssertEqual(own.state, .below)
        XCTAssertEqual(own.title, T("result.bar.club"))
        XCTAssertFalse(try XCTUnwrap(gauge(.measured(28), club: ClubRule(minSizeCm: 20))).isOwnRule)
    }

    /// Solange die Art nur vermutet ist, trägt der Balken nie die Farbe „geprüft“: Dafür braucht es den Haken des Urteils.
    func testGuessedSpeciesIsNeverSettled() {
        for length in [guess, LengthInfo.measured(52)] {
            let result = RuleCheck.evaluate(species: .brown_trout, confidence: "high", alternatives: [], region: .by, date: day(13, 7),
                                            length: length, calendar: calendar)
            let text = VerdictText(outcome: result, species: .brown_trout, region: .by, length: length, date: day(13, 7), now: day(13, 7))
            XCTAssertNotEqual(text.mark, .passes)
            XCTAssertTrue(CatchResultView.asksForSpecies(result))
        }
    }

    // MARK: Maßstab

    /// Das Maul ist 0, das Schwanzende die Länge: Linie im Foto und Grenze im Balken liegen übereinander, auch gespiegelt.
    func testBarSharesTheScaleOfThePhoto() throws {
        let ends = try XCTUnwrap(DemoPhoto.ends["demo-forelle"])
        let mirrored = FishEnds(mouthX: 1 - ends.mouthX, mouthY: ends.mouthY, tailX: 1 - ends.tailX, tailY: ends.tailY)
        for screen in [CGSize(width: 375, height: 667), CGSize(width: 393, height: 852), CGSize(width: 440, height: 956)] {
            for value in [ends, mirrored] {
                XCTAssertTrue(BoldPhotoMath.isLevel(image: image, ends: value))
                let reach = try XCTUnwrap(BoldPhotoMath.shown(image: image, ends: value, info: guess, minSize: 26, screen: screen))
                let box = CGSize(width: screen.width, height: 260)
                let frame = BoldPhotoMath.frame(image: image, ends: value, reach: reach, box: box, top: 59)
                let scale = try XCTUnwrap(GaugeScale(ends: value, frame: frame, length: 52, width: screen.width))
                XCTAssertEqual(scale.x(26), BoldPhotoMath.point(value, 0.5, in: frame).x, accuracy: 0.01)
                let pieces = try XCTUnwrap(gauge(guess)).pieces.map { scale.span($0) }
                XCTAssertEqual(pieces.count, 3)
                let isLeft: Bool = value == ends
                XCTAssertEqual(isLeft ? pieces[0].lowerBound : pieces[0].upperBound, isLeft ? 0 : screen.width, "beginnt am Rand")
                XCTAssertEqual(isLeft ? pieces[0].upperBound : pieces[0].lowerBound, scale.x(26), accuracy: 0.01)
                for span in pieces {
                    XCTAssertGreaterThanOrEqual(span.lowerBound, 0)
                    XCTAssertLessThanOrEqual(span.upperBound, screen.width)
                }
            }
        }
        let tilted = FishEnds(mouthX: 0.1, mouthY: 0.3, tailX: 0.9, tailY: 0.7)
        XCTAssertFalse(BoldPhotoMath.isLevel(image: image, ends: tilted), "schräg: kein gemeinsamer Maßstab")
    }

    /// Ohne bekannte Enden hat der Balken einen eigenen Maßstab, in den alles passt.
    func testLooseBarHoldsEverything() throws {
        for length in [guess, .measured(23), .measured(90)] as [LengthInfo] {
            let value = try XCTUnwrap(gauge(length))
            let scale = GaugeScale(reach: value.reach, width: 353)
            XCTAssertLessThan(scale.x(value.reach), 353)
        }
    }

    /// Was in den Balken geschrieben wird, passt mit Luft hinein; sonst steht es darunter. In jeder Sprache.
    func testWordsFitTheirPiece() throws {
        let defaults = UserDefaults.standard, before = defaults.string(forKey: FangLanguage.key)
        defer { defaults.set(before, forKey: FangLanguage.key) }
        let value = try XCTUnwrap(gauge(guess))
        let scale = GaugeScale(reach: value.reach, width: 375)
        for language in FangLanguage.codes {
            defaults.set(language, forKey: FangLanguage.key)
            for species in [FishSpecies.brown_trout, .rainbow_trout] {
                let size = value.sizeText(species: species.title)
                XCTAssertTrue(size.contains(species.title), "das Maß steht nie ohne die Art da")
                let plan = GaugePlan(gauge: value, scale: scale, title: value.title, size: size, canLabel: true)
                let zone: CGFloat = scale.x(26) - GaugePlan.air
                switch plan.label {
                case .oneLine?: XCTAssertLessThanOrEqual(GaugePlan.width(value.title + " " + size, GaugePlan.size), zone)
                case .twoLines?: XCTAssertLessThanOrEqual(GaugePlan.width(size, GaugePlan.small), zone)
                case nil: break
                }
                if plan.gapFits { XCTAssertLessThanOrEqual(GaugePlan.width(value.gapText ?? "", GaugePlan.size), scale.x(49) - scale.x(26)) }
            }
            let large = GaugePlan(gauge: value, scale: scale, title: value.title, size: "x", canLabel: false)
            XCTAssertNil(large.label)
            XCTAssertFalse(large.gapFits)
        }
    }

    // MARK: Schonzeit

    func testSeasonLine() throws {
        func line(_ species: FishSpecies, _ length: LengthInfo, _ date: Date) -> CatchSeasonLine? {
            let result = outcome(species, length, date: date)
            return CatchSeasonLine(outcome: result, text: VerdictText(outcome: result, species: species, region: .by, length: length, date: date, now: date))
        }
        let open = try XCTUnwrap(line(.brown_trout, .measured(52), day(13, 7)))
        XCTAssertNotNil(open.dates)
        XCTAssertFalse(open.isRunning)
        let closed = try XCTUnwrap(line(.brown_trout, .measured(52), day(10, 11)))
        XCTAssertNotNil(closed.dates, "läuft sie, steht der Zeitraum trotzdem da")
        XCTAssertTrue(closed.isRunning)
        XCTAssertTrue(try XCTUnwrap(line(.sturgeon, .unknown, day(13, 7))).isRunning)
        XCTAssertNil(line(.other, .measured(52), day(13, 7)))
    }
}
