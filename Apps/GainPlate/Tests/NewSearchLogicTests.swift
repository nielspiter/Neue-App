import XCTest
@testable import GainPlate

/// Paket P10: Rechenlogik des Suchen-Blatts der neuen Oberfläche (ohne Oberfläche, ohne Ablage).
final class NewSearchLogicTests: XCTestCase {
    private func day(_ offset: Int) -> Date {
        Date(timeIntervalSince1970: 1_700_000_000 + Double(offset) * 3600)
    }

    func testRecentIsNewestFirst() {
        let names = ["Apfel", "Brot", "Käse"]
        let dates = [day(1), day(3), day(2)]
        XCTAssertEqual(NewSearchLogic.recentIndices(names: names, dates: dates), [1, 2, 0])
    }

    func testRecentDeduplicatesByNameKeepingNewest() {
        let names = ["Apfel", "apfel ", "Brot", "APFEL"]
        let dates = [day(1), day(5), day(3), day(2)]
        // Apfel: jüngster Eintrag ist Stelle 1 (Zeit 5), danach Brot.
        XCTAssertEqual(NewSearchLogic.recentIndices(names: names, dates: dates), [1, 2])
    }

    func testRecentSkipsEmptyNamesAndDaySummaries() {
        let names = ["  ", "Tagessumme", "Reis"]
        let dates = [day(9), day(8), day(1)]
        let skip = [false, true, false]
        XCTAssertEqual(NewSearchLogic.recentIndices(names: names, dates: dates, skip: skip), [2])
    }

    func testRecentIsLimitedToTen() {
        let names = (0..<25).map { "Essen \($0)" }
        let dates = (0..<25).map { day($0) }
        let found = NewSearchLogic.recentIndices(names: names, dates: dates)
        XCTAssertEqual(found.count, 10)
        XCTAssertEqual(found.first, 24)
        XCTAssertEqual(found.last, 15)
    }

    func testRecentTieKeepsListOrder() {
        let names = ["A", "B", "C"]
        let dates = [day(1), day(1), day(1)]
        XCTAssertEqual(NewSearchLogic.recentIndices(names: names, dates: dates), [0, 1, 2])
    }

    func testRecentEmptyAndZeroLimit() {
        XCTAssertEqual(NewSearchLogic.recentIndices(names: [], dates: []), [])
        XCTAssertEqual(NewSearchLogic.recentIndices(names: ["A"], dates: [day(1)], limit: 0), [])
    }

    func testSavedIsLimitedKeepingOrder() {
        let items = Array(0..<30)
        let limited = NewSearchLogic.limitedSaved(items)
        XCTAssertEqual(limited.count, NewSearchLogic.savedLimit)
        XCTAssertEqual(limited.first, 0)
    }

    func testIdleSectionsShowOnlyWhatExists() {
        XCTAssertEqual(NewSearchLogic.idleSections(savedCount: 2, recentCount: 3, describeOffered: true),
                       [.saved, .recent, .describe])
        XCTAssertEqual(NewSearchLogic.idleSections(savedCount: 0, recentCount: 3, describeOffered: true),
                       [.recent, .describe])
        XCTAssertEqual(NewSearchLogic.idleSections(savedCount: 2, recentCount: 0, describeOffered: true),
                       [.saved, .describe])
        XCTAssertEqual(NewSearchLogic.idleSections(savedCount: 0, recentCount: 0, describeOffered: true), [.describe])
        XCTAssertEqual(NewSearchLogic.idleSections(savedCount: 1, recentCount: 1, describeOffered: false),
                       [.saved, .recent])
    }

    func testEmptyHintOnlyWithoutSavedAndRecent() {
        XCTAssertTrue(NewSearchLogic.showsEmptyHint(savedCount: 0, recentCount: 0))
        XCTAssertFalse(NewSearchLogic.showsEmptyHint(savedCount: 1, recentCount: 0))
        XCTAssertFalse(NewSearchLogic.showsEmptyHint(savedCount: 0, recentCount: 1))
    }

    func testTypingAndOnlineThreshold() {
        XCTAssertFalse(NewSearchLogic.isTyping(""))
        XCTAssertFalse(NewSearchLogic.isTyping("   "))
        XCTAssertTrue(NewSearchLogic.isTyping("a"))
        XCTAssertFalse(NewSearchLogic.canSearchOnline("a"))
        XCTAssertFalse(NewSearchLogic.canSearchOnline(" a "))
        XCTAssertTrue(NewSearchLogic.canSearchOnline("ei"))
    }

    func testResultsStateOrder() {
        func state(_ q: String, loading: Bool = false, offline: Bool = false, hits: Int = 0) -> NewSearchLogic.ResultsState {
            NewSearchLogic.resultsState(query: q, isLoading: loading, offline: offline, hitCount: hits)
        }
        XCTAssertEqual(state(""), .hidden)
        XCTAssertEqual(state("a"), .tooShort)
        XCTAssertEqual(state("a", hits: 2), .results)
        XCTAssertEqual(state("skyr", loading: true), .loading)
        XCTAssertEqual(state("skyr", loading: true, hits: 1), .results)
        XCTAssertEqual(state("skyr", offline: true), .offline)
        XCTAssertEqual(state("skyr"), .empty)
        XCTAssertEqual(state("skyr", offline: true, hits: 3), .results)
    }

    func testOfflineNoteOnlyWithHitsAndFinishedSearch() {
        XCTAssertTrue(NewSearchLogic.showsOfflineNote(query: "skyr", offline: true, isLoading: false, hitCount: 2))
        XCTAssertFalse(NewSearchLogic.showsOfflineNote(query: "skyr", offline: true, isLoading: false, hitCount: 0))
        XCTAssertFalse(NewSearchLogic.showsOfflineNote(query: "skyr", offline: false, isLoading: false, hitCount: 2))
        XCTAssertFalse(NewSearchLogic.showsOfflineNote(query: "skyr", offline: true, isLoading: true, hitCount: 2))
        XCTAssertFalse(NewSearchLogic.showsOfflineNote(query: "s", offline: true, isLoading: false, hitCount: 2))
    }

    func testDescribeOfferedWhenNothingFound() {
        XCTAssertTrue(NewSearchLogic.offersDescribeInResults(.empty))
        XCTAssertTrue(NewSearchLogic.offersDescribeInResults(.offline))
        XCTAssertFalse(NewSearchLogic.offersDescribeInResults(.results))
        XCTAssertFalse(NewSearchLogic.offersDescribeInResults(.loading))
        XCTAssertFalse(NewSearchLogic.offersDescribeInResults(.hidden))
    }

    func testLocalMatchesUseAllWordsAndLimit() {
        let names = ["Haferflocken Bio", "Hafermilch", "Reis", "Haferbrei", "Hafer Müsli", "Hafer Riegel", "Hafer Keks"]
        let found = NewSearchLogic.localMatches(names: names, query: "hafer")
        XCTAssertEqual(found.count, NewSearchLogic.ownLimit)
        XCTAssertEqual(found.first, 0)
        XCTAssertEqual(NewSearchLogic.localMatches(names: names, query: "hafer bio"), [0])
        XCTAssertEqual(NewSearchLogic.localMatches(names: names, query: "  "), [])
        XCTAssertEqual(NewSearchLogic.localMatches(names: names, query: "xyz"), [])
    }

    func testKeyMatchesFavoritesKey() {
        XCTAssertEqual(NewSearchLogic.key("  Skyr Natur "), Favorites.key("  Skyr Natur "))
        XCTAssertEqual(NewSearchLogic.key("SKYR"), "skyr")
    }

    // Dauer-Vorrat D4: Randfälle der Eingabe.
    func testWhitespaceOnlyIsNotTyping() {
        XCTAssertFalse(NewSearchLogic.isTyping("   \n"))
        XCTAssertFalse(NewSearchLogic.canSearchOnline(" a "))
        XCTAssertTrue(NewSearchLogic.canSearchOnline(" ei "))
        XCTAssertEqual(NewSearchLogic.localMatches(names: ["Ei"], query: "  "), [])
    }

    func testUmlautsAndCaseMatch() {
        let names = ["Käse, Gouda", "Kase-Brot", "Quark"]
        XCTAssertEqual(NewSearchLogic.localMatches(names: names, query: "KÄSE"), [0, 1])
        XCTAssertEqual(NewSearchLogic.localMatches(names: names, query: "gouda käse"), [0])
        XCTAssertEqual(NewSearchLogic.key("  Käse "), "käse")
    }

    /// D21: Knopf nur, wenn mehr als 20 geladen sind; nach dem Tippen weg.
    func testMoreOnlineCount() {
        XCTAssertEqual(NewSearchLogic.moreOnlineCount(total: 12, showsAll: false), 0)
        XCTAssertEqual(NewSearchLogic.moreOnlineCount(total: 20, showsAll: false), 0)
        XCTAssertEqual(NewSearchLogic.moreOnlineCount(total: 47, showsAll: false), 27)
        XCTAssertEqual(NewSearchLogic.moreOnlineCount(total: 47, showsAll: true), 0)
    }

    /// D87: heute ohne Tag, gestern mit „Gestern“, älter mit Datum.
    func testRecentDetailDay() {
        var cal = Calendar(identifier: .gregorian); cal.timeZone = TimeZone(identifier: "UTC")!
        let now = Date(timeIntervalSince1970: 1_796_428_800 + 12 * 3600)
        XCTAssertEqual(NewSearchLogic.recentDetail(values: "x", date: now, now: now, calendar: cal), "x")
        let yesterday = now.addingTimeInterval(-86_400)
        XCTAssertEqual(NewSearchLogic.recentDetail(values: "x", date: yesterday, now: now, calendar: cal),
                       T("ns.search.yesterday") + " · x")
        let older = NewSearchLogic.recentDetail(values: "x", date: now.addingTimeInterval(-4 * 86_400), now: now, calendar: cal)
        XCTAssertTrue(older.hasSuffix(" · x"))
        XCTAssertNotEqual(older, T("ns.search.yesterday") + " · x")
    }
}
