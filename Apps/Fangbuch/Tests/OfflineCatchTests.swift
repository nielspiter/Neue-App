import XCTest
import UIKit
import PhotoCore
@testable import Fangbuch

/// „Kein Netz“ und „Kein Fisch erkannt“ in der neuen Gestaltung: Arten, Regeln, neuer Versuch.
@MainActor
final class OfflineCatchTests: XCTestCase {
    private func day(_ d: Int, _ m: Int, _ y: Int = 2027) -> Date {
        RuleCheck.calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 12))!
    }

    private func picture() -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 60, height: 40)).image { $0.fill(CGRect(x: 0, y: 0, width: 60, height: 40)) }
    }

    private func rules(_ species: [FishSpecies] = OfflineRules.usual, region: FishingRegion = .by, date: Date?, now: Date, water: String = "",
                       club: ClubRule? = nil) -> OfflineRules {
        OfflineRules(species: species, region: region, date: date, now: now, water: water) { _ in club }
    }

    func testAlwaysFourChoicesOwnTargetsFirst() {
        XCTAssertEqual(OfflineRules.choices([]), [.pike, .zander, .perch, .brown_trout])
        XCTAssertEqual(OfflineRules.choices([.carp, .zander]), [.carp, .zander, .pike, .perch])
        XCTAssertEqual(OfflineRules.choices([.other, .carp, .carp]), [.carp, .pike, .zander, .perch])
        XCTAssertEqual(OfflineRules.choices(FishSpecies.targets).count, 4)
    }

    /// Bayern, 1. Juli: nichts geschont, alle vier belegt.
    func testSummerInBavaria() {
        let now = day(1, 7)
        let page = rules(date: now, now: now)
        XCTAssertTrue(page.hasRules)
        XCTAssertFalse(page.rows.contains { $0.isClosed })
        XCTAssertEqual(page.rows[0].facts, [T("offline.size", CatchInsights.cm(50).glued)])
        XCTAssertEqual(page.rows[2].facts, [T("verdict.noSize.short")])
        XCTAssertEqual(page.lines, [T("offline.free.today"), T("offline.table", FishingRegion.by.title)])
    }

    /// 1. März: Hecht, Zander und Forelle sind geschont, das steht bei jeder Art und nie „keine Schonzeit“.
    func testClosedSeasonIsSaidPerSpecies() {
        let now = day(1, 3)
        let page = rules(date: now, now: now)
        XCTAssertEqual(page.rows.map(\.isClosed), [true, true, false, true])
        XCTAssertEqual(page.rows[0].facts, [T("verdict.season.today", MonthDay(30, 4).text.glued)])
        XCTAssertFalse(page.lines.contains(T("offline.free.today")))
    }

    /// Es zählt der Fangtag, nicht heute; ohne bekannten Tag wird keine Freiheit von der Schonzeit behauptet.
    func testDayOfTheCatchCounts() {
        let now = day(1, 7)
        XCTAssertTrue(rules(date: day(1, 3), now: now).rows[0].isClosed)
        XCTAssertEqual(rules(date: day(1, 6), now: now).lines.first, T("offline.free.day"))
        let unknown = rules(date: nil, now: now)
        XCTAssertEqual(unknown.lines, [T("offline.table", FishingRegion.by.title)])
    }

    func testUnprovenTableNeverSaysFree() {
        useUnprovenTables()
        let now = day(1, 7)
        let page = rules(date: now, now: now)
        XCTAssertEqual(page.lines, [T("verdict.unproven", FishingRegion.by.title) + ".", T("verdict.noGuarantee")])
    }

    func testRegionWithoutTableAndOtherWaters() {
        let now = day(1, 7)
        let berlin = rules(region: .be, date: now, now: now)
        XCTAssertFalse(berlin.hasRules)
        XCTAssertEqual(berlin.rows[0].facts, [T("verdict.notVerified")])
        XCTAssertEqual(berlin.lines, [T("rules.notVerified", FishingRegion.be.phrase)])
        let lake = rules(date: now, now: now, water: "Bodensee")
        XCTAssertFalse(lake.hasRules)
        XCTAssertEqual(lake.lines, [T("scope.lake.here")])
    }

    /// Gilt das Maß nur in bestimmten Gewässern, steht das dabei; dann gibt es auch keine Entwarnung für alle.
    func testAreaRuleAsksForTheWater() {
        let now = day(1, 7)
        let page = rules([.eel, .pike, .zander, .perch], date: now, now: now)
        XCTAssertTrue(page.rows[0].facts.contains(T("verdict.checkArea")))
        XCTAssertFalse(page.lines.contains(T("offline.free.today")))
    }

    func testStricterOwnRuleIsShown() {
        let now = day(1, 7)
        let page = rules([.pike], date: now, now: now, club: ClubRule(minSizeCm: 60))
        XCTAssertEqual(page.rows[0].facts, [T("offline.size.club", CatchInsights.cm(60).glued)])
        let lower = rules([.pike], date: now, now: now, club: ClubRule(minSizeCm: 40))
        XCTAssertEqual(lower.rows[0].facts, [T("offline.size", CatchInsights.cm(50).glued)])
    }

    /// „Erneut versuchen“: Zeit der Aufnahme bleibt, die Worte gehen genau einmal mit.
    func testRetryKeepsTimeAndWords() {
        let taken = day(30, 4), later = taken.addingTimeInterval(5 * 3600)
        let clock = ShotClock()
        clock.analysisStarts(taken)
        let time = clock.time(of: UUID())
        clock.repeats(time, note: "am Steg")
        let config = AppRecipe.scanConfig(profile: AnglerProfile(region: .by), onStart: { clock.analysisStarts(later) },
                                          note: { clock.takeNote() })
        XCTAssertEqual(config.context()["description"], "am Steg")
        XCTAssertEqual(clock.time(of: UUID()), .at(taken))
        XCTAssertNil(config.context()["description"])
        XCTAssertEqual(clock.time(of: UUID()), .at(later), "das nächste Foto hat seine eigene Zeit")
    }

    func testWordsStayWithTheirPhoto() {
        let photo = picture()
        let scan = OfflineScan(images: [photo], note: "am Steg", capture: UUID(), origin: .camera, shot: nil)
        XCTAssertEqual(OfflineScan.note(typed: "", image: photo, retried: scan), "am Steg")
        XCTAssertEqual(OfflineScan.note(typed: "neu", image: photo, retried: scan), "neu")
        XCTAssertEqual(OfflineScan.note(typed: "", image: picture(), retried: scan), "")
        XCTAssertEqual(OfflineScan.note(typed: "", image: photo, retried: nil), "")
    }

    func testManualEntryTakesTheTappedSpecies() {
        let now = day(1, 7)
        let start = ManualStart(image: picture(), note: "", origin: .camera, now: now, species: .zander)
        XCTAssertEqual(start.species, .zander)
        XCTAssertNil(ManualStart(image: picture(), note: "", origin: .camera, now: now).species, "nie ein Vorschlag")
    }

    /// Foto, Worte, vier Arten und Knöpfe passen auf das kleinste und auf große iPhones.
    func testPageFitsTheScreen() {
        XCTAssertEqual(OfflineLayout.photo(screen: 667, large: false), 122, accuracy: 0.5)
        XCTAssertEqual(OfflineLayout.photo(screen: 912, large: false), 236, accuracy: 0.5)
        XCTAssertEqual(OfflineLayout.row(screen: 667), 69, accuracy: 0.5)
        XCTAssertLessThanOrEqual(OfflineLayout.photo(screen: 912, large: true), 140)
        for figure in FishFigure.allCases {
            for row in [66, 88] as [CGFloat] {
                XCTAssertLessThanOrEqual(OfflineLayout.fish(ratio: figure.ratio, row: row) * figure.ratio, row * 0.64, figure.rawValue)
            }
        }
    }
}
