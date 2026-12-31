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

    // MARK: Abschrift als Gespräch

    private func talk(_ speakers: [String?]) -> [Segment] {
        speakers.enumerated().map { index, name in
            Segment(start: Double(index) * 10, end: Double(index) * 10 + 9, text: "Satz", speaker: name)
        }
    }

    /// Farbe steht nie allein: Zu zweit sagt es die Seite und die Zeile über den Blasen, sonst der Name in jeder Blase.
    func testNamesStandInEveryBubbleFromThreePeopleOn() {
        XCTAssertFalse(TalkNames(talk(["Dr. Brandt", Speaker.me])).showsInBubbles)
        XCTAssertFalse(TalkNames(talk(["Dr. Brandt"])).showsInBubbles)
        XCTAssertTrue(TalkNames(talk(["A", Speaker.me, "B"])).showsInBubbles)
        XCTAssertTrue(TalkNames(talk(["A", "B"])).showsInBubbles, "zwei andere stehen beide links")
        XCTAssertTrue(TalkNames(talk(["A", nil])).showsInBubbles, "halb benannt")
        XCTAssertFalse(TalkNames(talk([nil, "", nil])).showsInBubbles, "ganz ohne Namen fragt die Zeile darüber")
        XCTAssertFalse(TalkNames([]).hasNames)
    }

    func testEveryPersonHasAnOwnColor() {
        let names = TalkNames(talk(["A", Speaker.me, "B", "C", "A", nil]))
        XCTAssertEqual(names.tone(of: "A"), TalkTone.others[0])
        XCTAssertEqual(names.tone(of: "B"), TalkTone.others[1])
        XCTAssertEqual(names.tone(of: "C"), TalkTone.others[2])
        XCTAssertEqual(names.tone(of: Speaker.me), .me)
        XCTAssertEqual(names.tone(of: nil), .unnamed)
        let many = TalkNames(talk((0..<20).map { "P\($0)" }))
        XCTAssertEqual(many.tone(of: "P19"), TalkTone.others[19 % TalkTone.others.count])
    }

    /// Die Leiste hat keine Splitter: Jedes Stück ist mindestens ein Feld lang, und sie reicht ohne Lücke von Anfang bis Ende.
    func testTrackHasNoSplinters() throws {
        let segments = DemoData.appointment()
        let pieces = TalkPiece.list(segments, duration: DemoData.appointmentLength)
        XCTAssertEqual(try XCTUnwrap(pieces.first).from, 0)
        XCTAssertEqual(try XCTUnwrap(pieces.last).to, 1, accuracy: 0.000_1)
        for piece in pieces { XCTAssertGreaterThanOrEqual(piece.to - piece.from, 1 / Double(TalkPiece.fields) - 0.000_1) }
        for (left, right) in zip(pieces, pieces.dropFirst()) {
            XCTAssertEqual(left.to, right.from, accuracy: 0.000_1)
            XCTAssertNotEqual(left.speaker, right.speaker)
        }
        XCTAssertEqual(Set(pieces.map(\.speaker)).count, 2, "beide Stimmen sind zu sehen")
    }

    /// Wer nur einmal kurz spricht, fehlt nicht; Stille und fehlende Namen sind zu unterscheiden.
    func testTrackShowsEveryoneAndSilence() {
        let segments = [Segment(start: 0, end: 60, text: "Satz", speaker: "A"), Segment(start: 60, end: 61, text: "Ja", speaker: Speaker.me),
                        Segment(start: 61, end: 100, text: "Satz", speaker: "A"), Segment(start: 150, end: 200, text: "Satz")]
        let pieces = TalkPiece.list(segments, duration: 200)
        XCTAssertTrue(pieces.contains { $0.speaker == Speaker.me })
        XCTAssertTrue(pieces.contains { $0.speaker == nil && $0.from <= 0.51 && $0.to >= 0.74 }, "Stille")
        XCTAssertEqual(pieces.last?.speaker, "", "ohne Namen")
        XCTAssertTrue(TalkPiece.list([], duration: 0).isEmpty)
        XCTAssertEqual(TalkPiece.list([], duration: 10), [TalkPiece(from: 0, to: 1, speaker: nil)])
    }

    /// Unten ist keine Zeile halb zu lesen, sehr hohe Blasen bleiben stehen.
    func testBubblesFadeBehindThePlayer() {
        XCTAssertEqual(TalkEdge.opacity(bottom: 500, height: 80, limit: 600), 1)
        XCTAssertEqual(TalkEdge.opacity(bottom: 604, height: 80, limit: 600), 1)
        XCTAssertEqual(TalkEdge.opacity(bottom: 640, height: 80, limit: 600), 0.02, accuracy: 0.001)
        XCTAssertEqual(TalkEdge.opacity(bottom: 640, height: 300, limit: 600), 1)
        XCTAssertEqual(TalkEdge.opacity(bottom: 640, height: 80, limit: .infinity), 1, "noch nicht gemessen")
    }

    @MainActor
    func testHeardBubbleIsOnlyALittleLarger() {
        XCTAssertEqual(TalkRow.textSize(80, isFocus: true), 20)
        XCTAssertEqual(TalkRow.textSize(80, isFocus: false), 17)
        XCTAssertEqual(TalkRow.textSize(400, isFocus: true), 17, "sehr lange Absätze wachsen nicht")
    }

    @MainActor
    func testSpeedKeyGoesThroughAllSpeeds() {
        let player = Player()
        for rate in [Float(1.25), 1.5, 2, 1] {
            player.cycleRate()
            XCTAssertEqual(player.rate, rate)
        }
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
