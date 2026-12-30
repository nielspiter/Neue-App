import XCTest
import SwiftData
@testable import Wortlaut

final class WortlautTests: XCTestCase {
    func testParagraphsSplitAfterPause() {
        let words = [
            Word(text: "Guten", start: 0, end: 0.4), Word(text: "Morgen.", start: 0.5, end: 1.0),
            Word(text: "Hallo", start: 3.0, end: 3.4), Word(text: "zusammen.", start: 3.5, end: 4.0)
        ]
        let paragraphs = Paragraphs.build(words)
        XCTAssertEqual(paragraphs.count, 2)
        XCTAssertEqual(paragraphs[0].text, "Guten Morgen.")
        XCTAssertEqual(paragraphs[1].start, 3.0)
        XCTAssertEqual(paragraphs[1].end, 4.0)
    }

    func testParagraphsSplitWhenTooLong() {
        let words = (0..<150).map { Word(text: "w\($0)", start: Double($0) * 0.3, end: Double($0) * 0.3 + 0.2) }
        let paragraphs = Paragraphs.build(words, maxWords: 70)
        XCTAssertEqual(paragraphs.count, 3)
    }

    func testCarryOverKeepsSpeakerAndMark() {
        let old = [Segment(start: 0, end: 5, text: "a", speaker: "Frau Berger", marked: true)]
        let new = [Segment(start: 1, end: 4, text: "a b")]
        let result = Paragraphs.carryOver(from: old, to: new)
        XCTAssertEqual(result[0].speaker, "Frau Berger")
        XCTAssertTrue(result[0].marked)
    }

    func testTimeText() {
        XCTAssertEqual(TimeText.clock(722), "12:02")
        XCTAssertEqual(TimeText.clock(5480), "1:31:20")
        XCTAssertEqual(TimeText.srt(62.5), "00:01:02,500")
    }

    /// Dauern in Worten werden überall gleich gerundet: 02:46 sind 3 Minuten, in jeder Sprache.
    func testDurationIsRoundedTheSameInEveryLanguage() {
        let saved = UserDefaults.standard.string(forKey: AppLanguageChoice.storageKey)
        defer { UserDefaults.standard.set(saved, forKey: AppLanguageChoice.storageKey) }
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            XCTAssertTrue(DurationText.full(166).hasPrefix("3"), code)
            XCTAssertTrue(DurationText.full(149).hasPrefix("2"), code)
        }
    }

    func testSearchFindsSnippetAndTime() {
        let source = TranscriptSearch.Source(id: UUID(), title: "Hausarzt", segments: [
            Segment(start: 10, end: 20, text: "Wir starten mit Physio, zweimal die Woche."),
            Segment(start: 30, end: 40, text: "Nichts Besonderes.")
        ])
        let hits = TranscriptSearch.run("physio", in: [source])
        XCTAssertEqual(hits.count, 1)
        XCTAssertEqual(hits[0].time, 10)
        XCTAssertTrue(hits[0].snippet.contains("Physio"))
        XCTAssertTrue(TranscriptSearch.run("p", in: [source]).isEmpty)
    }

    func testAllowance() {
        let calendar = Calendar(identifier: .iso8601)
        let now = Date(timeIntervalSince1970: 1_797_000_000)
        XCTAssertTrue(Allowance.canRecord(dates: [], hasAccess: false, now: now, calendar: calendar))
        let three = [now, now.addingTimeInterval(-60), now.addingTimeInterval(-120)]
        XCTAssertFalse(Allowance.canRecord(dates: three, hasAccess: false, now: now, calendar: calendar))
        XCTAssertTrue(Allowance.canRecord(dates: three, hasAccess: true, now: now, calendar: calendar))
        let old = three.map { $0.addingTimeInterval(-8 * 86_400) }
        XCTAssertTrue(Allowance.canRecord(dates: old, hasAccess: false, now: now, calendar: calendar))
        XCTAssertEqual(Allowance.leftThisWeek(dates: [now], now: now, calendar: calendar), 2)
    }

    func testExportTextAndSubtitles() {
        let segments = [Segment(start: 0, end: 2, text: "Hallo.", speaker: "Ich"), Segment(start: 2, end: 2, text: "Ja.")]
        // „Ich“ folgt der Sprache der App, nicht der des Rechners, auf dem der Test läuft.
        let saved = UserDefaults.standard.string(forKey: AppLanguageChoice.storageKey)
        defer { UserDefaults.standard.set(saved, forKey: AppLanguageChoice.storageKey) }
        for (code, me) in ["de": "Ich", "en": "Me"] {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            let text = Exporter.plainText(title: "T", date: "D", segments: segments, options: ExportOptions(speakers: true, timestamps: true))
            XCTAssertTrue(text.contains(me + " · 00:00: Hallo."), text)
            XCTAssertTrue(text.contains("00:02: Ja."), text)
        }
        let srt = Exporter.srt(segments: segments, options: ExportOptions(speakers: false, timestamps: false))
        XCTAssertTrue(srt.hasPrefix("1\n00:00:00,000 --> 00:00:02,000\nHallo.\n"))
        // Ein Absatz ohne Dauer bekommt mindestens eine halbe Sekunde.
        XCTAssertTrue(srt.contains("00:00:02,000 --> 00:00:02,500"))
    }

    /// Die Kauf-Prüfung braucht ein Programm, das Apples Laden vorher nicht gefragt hat.
    @MainActor
    func testUnitTestsRunWithoutTheRealApp() {
        XCTAssertTrue(Launch.isUnitTest)
        XCTAssertFalse(WortlautApp.didStart)
    }

    func testRecentSearchesKeepsFiveNewestWithoutDuplicates() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "wortlaut.tests.recent"))
        defaults.removePersistentDomain(forName: "wortlaut.tests.recent")
        var list: [String] = []
        for term in ["eins", "zwei", "drei", "vier", "fünf", "sechs"] {
            list = RecentSearches.add(term, to: list, defaults: defaults)
        }
        XCTAssertEqual(list, ["sechs", "fünf", "vier", "drei", "zwei"])
        list = RecentSearches.add("  DREI ", to: list, defaults: defaults)
        XCTAssertEqual(list, ["DREI", "sechs", "fünf", "vier", "zwei"])
        XCTAssertEqual(RecentSearches.add("x", to: list, defaults: defaults), list)
        XCTAssertEqual(RecentSearches.load(defaults: defaults), list)
    }

    func testFileName() {
        XCTAssertEqual(Exporter.fileName("Arzt/Termin: Knie"), "Arzt-Termin- Knie")
        XCTAssertEqual(Exporter.fileName("///"), "---")
        XCTAssertEqual(Exporter.fileName("  "), "Fonotinta")
    }

    func testSegmentsRoundTrip() throws {
        let container = try ModelContainer(for: Conversation.self, Folder.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        defer { _ = container }
        let conversation = Conversation(title: "T", segments: [Segment(start: 1, end: 2, text: "a", speaker: "Ich", marked: true)])
        XCTAssertEqual(conversation.segments.first?.speaker, Speaker.me, "„Ich“ wird unabhängig von der Sprache gespeichert")
        XCTAssertEqual(conversation.markedCount, 1)
    }
}

final class VorteileTests: XCTestCase {
    func testGermanIPhoneGetsGermanWithoutAnySetting() {
        XCTAssertEqual(Recorder.language(saved: nil, device: "de_DE"), "de-DE")
        XCTAssertEqual(Recorder.language(saved: "", device: "de_AT"), "de-AT")
        XCTAssertEqual(Recorder.language(saved: "fr-FR", device: "de_DE"), "fr-FR")
    }

    @MainActor
    func testOfferNamesTheFreeLimitWithAndWithoutSummary() {
        let limit = T("plus.f.talks.week", Allowance.freePerWeek)
        XCTAssertTrue(PlusView.advantages(canSummarize: true).contains(limit))
        XCTAssertTrue(PlusView.advantages(canSummarize: false).contains(limit))
    }
}
