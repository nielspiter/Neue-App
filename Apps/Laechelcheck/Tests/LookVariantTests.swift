import SwiftData
import SwiftUI
import UIKit
import XCTest
import PhotoCore
@testable import Laechelcheck

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, Größen, Texte unter der Farbleiste und was dasteht, wenn das neueste Foto nicht zählt.
@MainActor
final class LookVariantTests: XCTestCase {
    private func check(lighting: String = "daylight", paper: Bool = true, light: LightCheck.Result? = nil) throws -> SmileCheck {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoSmile", withExtension: "json"))
        var analysis = try JSONDecoder().decode(SmileAnalysis.self, from: Data(contentsOf: url))
        analysis.photo.lighting = lighting
        analysis.photo.whiteReference = paper ? "paper_visible" : "none"
        return SmileCheck(analysis: analysis, photo: nil, light: light)
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeleteAllResetsTheLook() throws {
        let old = UserDefaults.standard.string(forKey: LookVariant.storageKey)
        defer { UserDefaults.standard.set(old, forKey: LookVariant.storageKey) }
        let container = try ModelContainer(for: SmileCheck.self, StainEntry.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        UserDefaults.standard.set("bold", forKey: LookVariant.storageKey)
        AppReset.wipe(context: container.mainContext, badges: BadgeStore(badges: AppRecipe.badges))
        XCTAssertNil(UserDefaults.standard.object(forKey: LookVariant.storageKey))
    }

    /// Titel, Leiste und Text brauchen den Rest: Auf keinem iPhone wird das Foto winzig oder verdrängt sie.
    func testPhotosFitSmallAndLargePhones() {
        XCTAssertEqual(TodaySize.photo(screen: 457, hasRow: false, isComparing: false), 142, "iPhone SE")
        XCTAssertEqual(TodaySize.photo(screen: 457, hasRow: true, isComparing: false), 96)
        XCTAssertEqual(TodaySize.photo(screen: 457, hasRow: false, isComparing: true), 159)
        XCTAssertEqual(TodaySize.photo(screen: 620, hasRow: false, isComparing: false), 249, "iPhone Air")
        XCTAssertEqual(TodaySize.photo(screen: 620, hasRow: false, isComparing: true), 282)
        XCTAssertEqual(TodaySize.photo(screen: 0, hasRow: false, isComparing: false), 96, "noch nicht gemessen")
        XCTAssertTrue(TodaySize.isTight(597), "iPhone SE mit größter Schrift")
        XCTAssertFalse(TodaySize.isTight(770), "iPhone Air mit größter Schrift")
        XCTAssertFalse(TodaySize.isTight(0), "noch nicht gemessen")
        XCTAssertEqual(TodaySize.pair(screen: 482, hasRow: false), 134)
        XCTAssertEqual(TodaySize.pair(screen: 900, hasRow: false), 214)
        XCTAssertEqual(TodaySize.pair(screen: 0, hasRow: true), 104)
        XCTAssertLessThan(TodaySize.photo(screen: 590, hasRow: true, isComparing: false),
                          TodaySize.photo(screen: 590, hasRow: false, isComparing: false))
    }

    /// Der Knopf nennt nur ein Foto, das heute wirklich dran ist.
    func testButtonNamesThePhotoThatIsDue() throws {
        XCTAssertEqual(TodayNext.dueNumber(counting: 3, newestCounts: true, nextDay: nil), 4)
        XCTAssertNil(TodayNext.dueNumber(counting: 3, newestCounts: true, nextDay: .now), "heute ist keines dran")
        XCTAssertNil(TodayNext.dueNumber(counting: 3, newestCounts: false, nextDay: nil), "das neueste zählt nicht")
        XCTAssertNil(TodayNext.dueNumber(counting: 4, newestCounts: true, nextDay: nil), "es wird schon verglichen")
        let good = try check(light: LightCheck.Result(warmth: 0, cast: .neutral))
        XCTAssertEqual(TodayResult<EmptyView>.dueNumber([good], comparable: [good], nextDay: nil), 2)
        XCTAssertTrue(T("scan.button.number", 4).contains("4"))
    }

    /// Kurz nach Neujahr bleibt „24. Dez.“ kurz; ein Foto von vor über elf Monaten nennt sein Jahr.
    func testMiniDateNamesTheYearOnlyWhenNeeded() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let old: Date = now.addingTimeInterval(-400 * 86_400)
        XCTAssertEqual(Day.mini(old, now: now), Day.short(old, now: now))
        let recent: Date = now.addingTimeInterval(-30 * 86_400)
        XCTAssertFalse(Day.mini(recent, now: now).contains("20"))
    }

    func testNextPhotoBeforeTheComparison() {
        let due = TodayNext.make(counting: 3, all: 3, nextDay: nil, comparison: nil)
        XCTAssertEqual(due, TodayNext(title: T("today.next.number", 4), detail: T("today.compare.from", 4), done: 3, due: nil))
        let day = Date(timeIntervalSince1970: 1_800_000_000)
        let later = TodayNext.make(counting: 1, all: 1, nextDay: day, comparison: nil)
        XCTAssertEqual(later.title, T("today.photo.nextTitle", Day.long(day)), "heute ist keines dran")
        XCTAssertEqual(later.done, 1)
    }

    /// Zählt ein früheres Foto nicht, sagt die Zeile, welche Fotos gemeint sind.
    func testUncountedPhotosAreExplained() {
        let next = TodayNext.make(counting: 3, all: 4, nextDay: nil, comparison: nil)
        XCTAssertEqual(next.detail, T("today.compare.fromCounting", 4))
        XCTAssertNotEqual(next.detail, T("today.compare.from", 4))
    }

    func testComparisonReplacesTheDots() {
        let story = SmileStory(title: "Titel", detail: "Zeile")
        let next = TodayNext.make(counting: 4, all: 5, nextDay: nil, comparison: story)
        XCTAssertEqual(next, TodayNext(title: "Titel", detail: "Zeile", done: nil, due: T("today.photo.due")))
        let early = TodayNext.make(counting: 2, all: 2, nextDay: nil, comparison: story)
        XCTAssertEqual(early.done, 2, "zu früh für einen Vergleich")
    }

    func testTitleIsTheEstimatedRange() throws {
        let photo = try check()
        photo.stage = 8
        photo.lowStage = 7
        photo.highStage = 9
        XCTAssertEqual(SmileStory.todayShade(photo), SmileStory(title: T("today.shade", T("group.2"), 7, 9), detail: T("today.shade.sub")))
        photo.lowStage = 8
        photo.highStage = 8
        XCTAssertEqual(SmileStory.todayShade(photo).title, T("today.shade.one", T("group.2"), 8))
    }

    func testPhotoWithoutPaperIsCalledLessExact() throws {
        XCTAssertEqual(SmileStory.todayShade(try check(paper: false)).detail, T("today.shade.noPaper"))
    }

    func testPoorPhotoNamesItsDayAndGivesNoWrongAdvice() throws {
        let lamp = try check(lighting: "too_warm")
        XCTAssertEqual(SmileStory.todayPoor(lamp), SmileStory(title: T("today.poor.today"), detail: T("today.nonePoor.body")))
        lamp.date = Date(timeIntervalSince1970: 1_700_000_000)
        XCTAssertEqual(SmileStory.todayPoor(lamp).title, T("today.poor.day", Day.long(lamp.date)))
        let bright = try check(lighting: "too_bright")
        XCTAssertEqual(SmileStory.todayPoor(bright).detail, T("poor.why"), "zu hell: nicht noch näher ans Fenster")
    }

    /// Neben dem gelben Blatt soll möglichst ein weißes stehen.
    func testPairPrefersAPhotoWithPaper() throws {
        let bare = try check(paper: false)
        let good = try check()
        XCTAssertEqual(TodayResult<EmptyView>.reference([bare, good])?.id, good.id)
        XCTAssertEqual(TodayResult<EmptyView>.reference([bare])?.id, bare.id)
        XCTAssertNil(TodayResult<EmptyView>.reference([]))
    }

    /// Zählt das neueste Foto nicht, ist ein neues sofort dran, egal wann das nächste geplant ist.
    func testPoorPhotoMakesTheButtonTheMainThing() throws {
        let later = Date.now.addingTimeInterval(3 * 86_400)
        let good = try check(light: LightCheck.Result(warmth: 0, cast: .neutral))
        XCTAssertFalse(TodayResult<EmptyView>.isDue([good], nextDay: later))
        XCTAssertTrue(TodayResult<EmptyView>.isDue([good], nextDay: nil))
        XCTAssertTrue(TodayResult<EmptyView>.isDue([try check(lighting: "too_warm"), good], nextDay: later))
    }

    func testNewestPoorPhotoLeadsThePage() throws {
        XCTAssertNil(SmileStory.newestPoor(nil))
        XCTAssertNil(SmileStory.newestPoor(try check(light: LightCheck.Result(warmth: 0, cast: .neutral))))
        let lamp = try check(lighting: "too_warm", light: LightCheck.Result(warmth: 0.3, cast: .warm))
        let story = try XCTUnwrap(SmileStory.newestPoor(lamp))
        XCTAssertEqual(story.title, T("poor.light"))
        XCTAssertEqual(story.detail, T("poor.paper.warm"))
        XCTAssertEqual(SmileStory.poorReason(lamp.analysis?.conditions, light: lamp.light), T("reason.too_warm"))
    }
}
