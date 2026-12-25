import XCTest
import PhotoCore
@testable import Fangbuch

/// Rechnungen hinter dem Bild „Die Wasserlinie ist das Maßband“: Maßstab, Fischzeichnungen, Schwarm, Rekord-Vergleich und Texte.
@MainActor
final class WasserlinieTests: XCTestCase {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }()

    private func entry(_ species: FishSpecies, _ length: Double, water: String = "", released: Bool = true,
                       date: Date = Date(timeIntervalSince1970: 1_780_000_000)) -> Catch {
        ManualEntryView.makeCatch(species: species, region: .by, lengthCm: length, bait: .worm, rig: "", water: water, note: "",
                                  released: released, photo: nil, date: date)
    }

    private func date(hour: Int, minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 6, day: 12, hour: hour, minute: minute))!
    }

    // MARK: Zeichnungen

    /// Jede Art hat eine Zeichnung, die genau so lang ist wie das Maß: Maul bei 0, Schwanz bei 100.
    func testEveryFigureFillsItsLength() {
        for figure in FishFigure.allCases {
            let drawing = figure.drawing
            let bounds = drawing.body.boundingRect.union(drawing.fins.boundingRect)
            XCTAssertEqual(bounds.minX, 0, accuracy: 0.6, figure.rawValue)
            XCTAssertEqual(bounds.maxX, 100, accuracy: 0.6, figure.rawValue)
            XCTAssertGreaterThan(drawing.ratio, 0.05, figure.rawValue)
            XCTAssertLessThan(drawing.ratio, 0.6, figure.rawValue)
            XCTAssertTrue(drawing.body.contains(drawing.eye), figure.rawValue)
            XCTAssertFalse(drawing.marks.isEmpty, figure.rawValue)
        }
        XCTAssertEqual(FishFigure.of(.pike), .pike)
        XCTAssertEqual(FishFigure.of(.eel), .eel)
    }

    func testFishPathReadsCommands() {
        let box = FishPath.path("M0 0 L10 0 L10 5 Z").boundingRect
        XCTAssertEqual(box, CGRect(x: 0, y: 0, width: 10, height: 5))
        XCTAssertTrue(FishPath.path("").isEmpty)
        XCTAssertEqual(FishPath.points("34,-4 x 40,1.5"), [CGPoint(x: 34, y: -4), CGPoint(x: 40, y: 1.5)])
    }

    // MARK: Maßband

    func testHeroTapeKeepsSmallFishVisible() {
        XCTAssertEqual(TapeMath.heroMax(length: 31), 50)
        XCTAssertEqual(TapeMath.heroMax(length: 31, minSize: 45), 100)
        XCTAssertEqual(TapeMath.heroMax(length: 38, range: 35...41), 100)
        XCTAssertEqual(TapeMath.heroMax(length: 78), 100)
        XCTAssertEqual(TapeMath.heroMax(length: 120), 150)
        XCTAssertEqual(TapeMath.heroMax(length: 0), 100)
    }

    func testStepButtonsMoveHalfCentimetres() {
        XCTAssertEqual(LengthEntry.stepped(63.5, up: true), 64)
        XCTAssertEqual(LengthEntry.stepped(63.5, up: false), 63)
        XCTAssertEqual(LengthEntry.stepped(63.2, up: true), 63.5)
        XCTAssertEqual(LengthEntry.stepped(0.5, up: false), 0.5)
        XCTAssertEqual(LengthEntry.stepped(250, up: true), 250)
    }

    // MARK: Schwarm

    func testShoalShowsLongestFirstAndCountsTheRest() {
        let catches = [entry(.perch, 31), entry(.pike, 78), entry(.roach, 0), entry(.perch, 20)]
        let shoal = Shoal.fish(catches, limit: 2)
        XCTAssertEqual(shoal.shown.map(\.lengthCm), [78, 31])
        XCTAssertEqual(shoal.shown.first?.species, .pike)
        XCTAssertEqual(shoal.hidden, 2)
        XCTAssertEqual(Shoal.pointsPerCm(longest: 78), 2.2, accuracy: 0.0001)
        XCTAssertEqual(Shoal.pointsPerCm(longest: 220) * 220, 330, accuracy: 0.001)
    }

    func testShoalRowsWrapAndStayInside() {
        let sizes = [CGSize(width: 100, height: 20), CGSize(width: 60, height: 40), CGSize(width: 100, height: 10)]
        let result = ShoalLayout.arrange(sizes, width: 200, spacing: 10, rowSpacing: 5)
        XCTAssertEqual(result.frames.count, 3)
        XCTAssertEqual(result.frames[0].minY, 10)
        XCTAssertEqual(result.frames[1].origin, CGPoint(x: 110, y: 0))
        XCTAssertEqual(result.frames[2].origin, CGPoint(x: 0, y: 45))
        XCTAssertEqual(result.height, 55)
        XCTAssertEqual(ShoalLayout.arrange([], width: 200, spacing: 10, rowSpacing: 5).height, 0)
    }

    func testBiteShoalKeepsNeighboursApart() {
        XCTAssertEqual(BiteShoal.rows([6, 6, 7, 8, 20]), [0, 1, 2, 0, 0])
        XCTAssertEqual(BiteShoal.rows([]), [])
        let fish = BiteShoal.fish([entry(.pike, 78, date: date(hour: 19)), entry(.perch, 31, date: date(hour: 6))], calendar: calendar)
        XCTAssertEqual(fish.map(\.hour), [6, 19])
        XCTAssertEqual(fish.map(\.species), [.perch, .pike])
    }

    // MARK: Texte

    func testRowTextsStayTogetherAndSkipEmptyParts() {
        XCTAssertEqual("78 cm".glued, "78\u{00A0}cm")
        let noon = date(hour: 12)
        let full = CatchTable.detail(date: noon, water: " Ammersee ", released: true)
        XCTAssertEqual(full, CatchTable.dayText(noon) + " · Ammersee · " + T("table.released"))
        XCTAssertEqual(CatchTable.detail(date: noon, water: "", released: false), CatchTable.dayText(noon))
        XCTAssertFalse(CatchTable.dayText(noon).contains(" "))
    }

    func testWhenAndWhereNamesTodayOnlyToday() {
        let item = entry(.pike, 78, water: "Ammersee", date: date(hour: 6))
        let today = item.whenAndWhere(now: date(hour: 20), calendar: calendar)
        XCTAssertEqual(today, T("calendar.today", CatchTable.timeText(item.date)).glued + " · Ammersee · " + T("table.released"))
        let later = item.whenAndWhere(now: date(hour: 20).addingTimeInterval(3 * 86_400), calendar: calendar)
        XCTAssertTrue(later.hasPrefix(CatchTable.dayText(item.date)))
    }

    func testDeletionAsksWithNameOfTheCatch() {
        var request = DeletionRequest()
        let item = entry(.pike, 78, water: "Ammersee")
        request.ask(item)
        XCTAssertEqual(request.name, item.displaySpecies)
        XCTAssertTrue(request.info.contains("Ammersee"))
        request.cancel()
        XCTAssertFalse(request.isAsking)
    }

    // MARK: Rekord, Ziele, Bezahlseite

    func testPreviousRecordComesFromMeasuredCatchesOnly() {
        XCTAssertNil(SavedMoment.previousRecord(of: FishSpecies.pike.title, in: []))
        let old = [entry(.pike, 78), entry(.pike, 64), entry(.perch, 31)]
        XCTAssertEqual(SavedMoment.previousRecord(of: FishSpecies.pike.title, in: old)?.longestCm, 78)
        XCTAssertNil(SavedMoment.previousRecord(of: FishSpecies.eel.title, in: old))
        XCTAssertNil(SavedMoment.previousRecord(of: FishSpecies.pike.title, in: [entry(.pike, 0)]))
    }

    func testPanoramaShowsEstimateOnlyWithoutMeasurement() {
        let measured = SpeciesRecord(key: "a", name: "A", count: 2, longestCm: 60, longestDate: .now, longestMeasured: true,
                                     averageCm: 60, estimatedCm: 80)
        XCTAssertEqual(RecordPanorama.shown(measured).cm, 60)
        XCTAssertTrue(RecordPanorama.shown(measured).measured)
        let guessed = SpeciesRecord(key: "b", name: "B", count: 1, longestCm: 0, longestDate: .now, longestMeasured: false,
                                    averageCm: 0, estimatedCm: 48)
        XCTAssertEqual(RecordPanorama.shown(guessed).cm, 48)
        XCTAssertFalse(RecordPanorama.shown(guessed).measured)
    }

    func testGoalListHasEveryGoalOnce() {
        let empty = GoalLine.all(catches: [], unlocked: [])
        XCTAssertEqual(Set(empty.map(\.id)).count, empty.count)
        XCTAssertFalse(empty.contains(where: \.done))
        XCTAssertFalse(empty.contains { $0.title.hasPrefix("goal.") })
        let ten = (0..<10).map { _ in entry(.perch, 30) }
        let lines = GoalLine.all(catches: ten, unlocked: ["record"])
        XCTAssertEqual(lines.first { $0.id == "release" }?.done, true)
        XCTAssertEqual(lines.first { $0.id == "record" }?.done, true)
        XCTAssertEqual(lines.first { $0.id == "catches" }?.done, false)
    }

    func testPaywallShowsOwnLongestCatch() {
        XCTAssertNil(PaywallHero.longest([]))
        XCTAssertNil(PaywallHero.longest([entry(.pike, 0)]))
        XCTAssertEqual(PaywallHero.longest([entry(.perch, 31), entry(.pike, 78)])?.lengthCm, 78)
    }

    func testPaywallIsPlainAndHonest() {
        let content = AppRecipe.paywall
        XCTAssertTrue(content.plain)
        XCTAssertEqual(content.benefits.count, 3)
        XCTAssertEqual(content.freeNote, T("paywall.freeNote"))
        XCTAssertEqual(content.monthlyPriceFormat?.contains("%@"), true)
    }
}
