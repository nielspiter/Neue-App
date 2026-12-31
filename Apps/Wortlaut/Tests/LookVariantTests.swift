import XCTest
import PhotoCore
@testable import Wortlaut

/// Neue Gestaltung (`LookVariant.bold`): der Schalter und die Beispiele auf der Bezahlseite.
final class LookVariantTests: XCTestCase {
    private var savedLanguage: String?

    override func setUp() {
        super.setUp()
        savedLanguage = UserDefaults.standard.string(forKey: AppLanguageChoice.storageKey)
    }

    override func tearDown() {
        UserDefaults.standard.set(savedLanguage, forKey: AppLanguageChoice.storageKey)
        super.tearDown()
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

    /// Bezahlseite: In jeder Sprache steht in der Blase genau der eine Satz, aus dem die Aufgabe entsteht, mit Name und richtiger Zeit.
    @MainActor
    func testBubbleQuotesTheSentenceBehindTheTask() throws {
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            let sample: [Segment] = DemoData.appointment()
            let task: String = try XCTUnwrap(SummaryLine.parse(T("demo.1.summary")).first(where: \.isTask)?.text, code)
            for wanted in [task, nil] {
                let source: Segment = try XCTUnwrap(PlusView.source(of: wanted, in: sample), code)
                XCTAssertEqual(TimeText.clock(source.start), "06:06", code)
                XCTAssertNotNil(source.speaker, code)
                let quote: String = TranscriptSearch.firstSentence(source.text)
                XCTAssertTrue(source.text.hasPrefix(quote) && quote.count < source.text.count, "\(code): \(quote)")
                XCTAssertTrue(quote.hasSuffix("."), "\(code): \(quote)")
                XCTAssertFalse(quote.contains("…"), "\(code): \(quote)")
            }
        }
        XCTAssertNil(PlusView.source(of: nil, in: []))
    }

    /// Betrag, Zeitraum und Verlängerung stehen zusammen; das Kleingedruckte nennt nur noch die Kündigung.
    func testRenewalIsNamedOnce() {
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            for days in [0, 7] {
                for isYearly in [true, false] {
                    let line: String = PlusPlan.dueRenews(isYearly: isYearly, price: "4,99", trialDays: days)
                    let small: String = PlusPlan.cancel(trialDays: days)
                    XCTAssertTrue(line.contains(T(isYearly ? "plus.perYear" : "plus.perMonth", "4,99")), "\(code): \(line)")
                    XCTAssertTrue(line.hasSuffix(T("paywall.renewsLine", "")), "\(code): \(line)")
                    XCTAssertFalse(line.contains("%"), "\(code): \(line)")
                    XCTAssertTrue(small.contains("24") && small.contains("Apple"), "\(code): \(small)")
                    let full: String = PlusPlan.renewal(isYearly: isYearly, trialDays: days)
                    XCTAssertTrue(full.hasSuffix(small) && full.count > small.count, "\(code): \(small)")
                }
            }
        }
        UserDefaults.standard.set("de", forKey: AppLanguageChoice.storageKey)
        XCTAssertEqual(PlusPlan.dueRenews(isYearly: true, price: "29,99 €", trialDays: 7), "Danach 29,99 € pro Jahr, verlängert sich")
        XCTAssertFalse(PlusPlan.cancel(trialDays: 7).lowercased().contains("verlängert"))
    }

    /// „markiert“ steht nur an einer markierten Stelle.
    @MainActor
    func testCaptionSaysMarkedOnlyWhenTrue() {
        UserDefaults.standard.set("de", forKey: AppLanguageChoice.storageKey)
        let marked = Highlight(time: 130, speaker: "Dr. Brandt", text: "Satz", isMarked: true)
        XCTAssertEqual(ConversationsView.caption(of: marked, clock: "02:06"), "Dr. Brandt, 02:06, markiert")
        let plain = Highlight(time: 5, speaker: nil, text: "Satz", isMarked: false)
        XCTAssertEqual(ConversationsView.caption(of: plain, clock: "00:00"), "Noch ohne Namen, 00:00")
        XCTAssertEqual(ConversationsView.caption(of: plain, clock: nil), "Noch ohne Namen")
    }

    /// In der Blase endet kein Satz mit „…“, auch kein langer.
    func testLongSentencesStayWhole() {
        XCTAssertEqual(TranscriptSearch.firstSentence("Dr. Brandt kommt heute später. Bitte warten."), "Dr. Brandt kommt heute später.")
        XCTAssertEqual(TranscriptSearch.firstSentence("Ohne Punkt"), "Ohne Punkt")
        XCTAssertEqual(TranscriptSearch.firstSentence(""), "")
        let long: String = Array(repeating: "Wort", count: 40).joined(separator: " ") + "."
        XCTAssertGreaterThan(long.count, 140)
        XCTAssertTrue(TranscriptSearch.sentences(long, limit: 140).hasSuffix("…"))
        XCTAssertEqual(TranscriptSearch.wholeSentences(long + " Und noch einer.", limit: 140), long)
        XCTAssertEqual(TranscriptSearch.wholeSentences("Kurz. Und gut.", limit: 140), "Kurz. Und gut.")
        // Ohne jedes Satzende füllte ein Absatz sonst mehrere Bildschirme.
        let endless: String = Array(repeating: "Wort", count: 200).joined(separator: " ")
        XCTAssertLessThanOrEqual(TranscriptSearch.wholeSentences(endless, limit: 140).count, 402)
    }

    /// An der Spitze der Blase steht kein Fähnchen, alle anderen bleiben.
    @MainActor
    func testOnlyTheFlagAtTheTipIsLeftOut() {
        let spans = [Band.Span(start: 0, end: 10, voice: .first), Band.Span(start: 10, end: 20, voice: .me), Band.Span(start: 20, end: 40, voice: .first)]
        let band = Band(spans: spans, marks: [10, 20], duration: 40)
        XCTAssertEqual(BubbleOverBand.withoutFlag(at: 15, in: band).marks, [20])
        XCTAssertEqual(BubbleOverBand.withoutFlag(at: 5, in: band).marks, [10, 20])
        XCTAssertEqual(BubbleOverBand.withoutFlag(at: 15, in: band).spans, spans)
    }

    /// Der Ansatz der Spitze bleibt auch ganz links und rechts zwischen den runden Ecken.
    func testTailStaysBetweenTheCorners() {
        for tip: CGFloat in [0, 29, 160, 334] {
            let start: CGFloat = BubbleShape.tailStart(tip: tip, width: 335, corner: 20)
            XCTAssertGreaterThanOrEqual(start, 20)
            XCTAssertLessThanOrEqual(start + 2 * BubbleShape.spread, 315)
        }
        XCTAssertEqual(BubbleShape.tailStart(tip: 160, width: 335, corner: 20), 160 - BubbleShape.spread)
    }

    @MainActor
    func testTaskBoxIsSmallerThanARealOne() {
        XCTAssertEqual(BubbleToTask.side(.large), 22)
        XCTAssertLessThan(BubbleToTask.side(.accessibility5), TaskBox.side(.accessibility5))
    }

    /// Ohne Zusammenfassung stehen wirklich vier Gespräche da, jedes mit denselben zwei Reihen.
    func testWeekShowsFourConversations() {
        let week = DemoData.week()
        XCTAssertEqual(week.count, 4, "wie im Text darüber")
        XCTAssertGreaterThan(week.count, Allowance.freePerWeek, "mehr als ohne Abo")
        for talk in week {
            XCTAssertFalse(talk.band.spans.isEmpty, talk.title)
            XCTAssertFalse(talk.title.isEmpty)
            XCTAssertFalse(talk.day.isEmpty, talk.title)
            XCTAssertEqual(Set(talk.band.spans.map(\.voice)), [.first, .me], "zwei Stimmen: " + talk.title)
            let mine: Double = talk.band.spans.filter { $0.voice == .me }.reduce(0) { $0 + $1.end - $1.start }
            XCTAssertGreaterThan(mine / talk.band.duration, 0.08, "„Ich“ ist zu sehen: " + talk.title)
            XCTAssertEqual(BandRows(talk.band, lane: 10).voices, [.first, .me], talk.title)
        }
    }
}
