import SwiftUI
import UIKit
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

    // MARK: Zusammenfassung mit dem gesprochenen Satz

    private func line(_ text: String, _ isTask: Bool) -> SummaryLine { SummaryLine(text: text, isTask: isTask) }

    func testNextOpenTaskStandsOnTop() {
        let lines: [SummaryLine] = [line("Punkt 1", false), line("Punkt 2", false), line("A", true), line("B", true), line("C", true)]
        let open = SummaryPlan(lines, done: ["A"])
        XCTAssertEqual(open.lead, "B")
        XCTAssertTrue(open.leadIsTask)
        XCTAssertEqual(open.moreOpen, ["C"])
        XCTAssertEqual(open.done, ["A"])
        XCTAssertEqual(open.points, ["Punkt 1", "Punkt 2"])
        XCTAssertFalse(open.isAllDone)

        let finished = SummaryPlan(lines, done: ["A", "B", "C"])
        XCTAssertNil(finished.lead)
        XCTAssertTrue(finished.isAllDone)
        XCTAssertEqual(finished.done, ["A", "B", "C"])
        XCTAssertEqual(finished.points.count, 2)

        let none = SummaryPlan(Array(lines.prefix(2)), done: [])
        XCTAssertEqual(none.lead, "Punkt 1")
        XCTAssertFalse(none.leadIsTask)
        XCTAssertFalse(none.isAllDone, "ohne Aufgaben ist nichts „erledigt“")
        XCTAssertEqual(none.points, ["Punkt 2"], "der erste steht schon oben")
    }

    /// In jeder Sprache steht in der Blase genau der Absatz der Abschrift, von der richtigen Person und Zeit.
    func testQuoteIsTheTranscriptWordForWord() throws {
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            let segments: [Segment] = DemoData.appointment()
            let task: String = try XCTUnwrap(SummaryLine.parse(T("demo.1.summary")).first(where: \.isTask)?.text, code)
            let quote: SummaryQuote = try XCTUnwrap(SummaryQuote.find(task, in: segments), code)
            XCTAssertEqual(quote.segment, segments[26], code)
            XCTAssertEqual(quote.text, segments[26].text, code)
        }
    }

    /// „Alles erledigt“: In jeder Sprache hat jede Aufgabe des Beispiels ihren Satz darunter, kurz und wörtlich.
    func testEveryDoneTaskHasItsSentence() throws {
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            let segments: [Segment] = DemoData.appointment()
            let lines: [SummaryLine] = SummaryLine.parse(T("demo.1.summary"))
            let plan = SummaryPlan(lines, done: lines.filter(\.isTask).map(\.text))
            XCTAssertTrue(plan.isAllDone, code)
            let quotes: [SummaryQuote] = plan.done.compactMap { SummaryQuote.find($0, in: segments, limit: SummaryQuote.narrowLimit) }
            XCTAssertFalse(quotes.isEmpty, code)
            for quote in quotes {
                let shown: String = quote.text.replacingOccurrences(of: " …", with: "")
                XCTAssertTrue(quote.whole.contains(shown), "\(code): \(quote.text)")
                XCTAssertLessThanOrEqual(quote.text.count, SummaryQuote.wholeLimit, "\(code): \(quote.text)")
            }
        }
    }

    /// Nur die Stelle, die gerade läuft, zeigt das Pausenzeichen, nicht alle Zeitknöpfe der Seite.
    func testOnlyThePlayingPassageShowsPause() {
        XCTAssertTrue(PassageKey.isOn(playsPassage: true, at: 366, start: 366, end: 392))
        XCTAssertTrue(PassageKey.isOn(playsPassage: true, at: 391, start: 366, end: 392))
        XCTAssertFalse(PassageKey.isOn(playsPassage: true, at: 392, start: 366, end: 392))
        XCTAssertFalse(PassageKey.isOn(playsPassage: true, at: 67, start: 366, end: 392))
        XCTAssertFalse(PassageKey.isOn(playsPassage: false, at: 370, start: 366, end: 392), "das ganze Gespräch läuft")
    }

    func testNoQuoteWithoutOneClearPlace() {
        let place = Segment(start: 9, end: 20, text: "Den Eisenwert kontrollieren wir im Januar noch einmal.")
        let twin = Segment(start: 30, end: 40, text: place.text)
        XCTAssertNotNil(SummaryQuote.find("Eisenwert im Januar kontrollieren", in: [place]))
        XCTAssertNil(SummaryQuote.find("Eisenwert im Januar kontrollieren", in: [place, twin]), "zwei gleich gute Stellen")
        XCTAssertNil(SummaryQuote.find("Zahnarzt anrufen", in: [place]))
        XCTAssertNil(SummaryQuote.find("Eisenwert im Januar kontrollieren", in: []))
    }

    /// Aus einem langen Absatz stehen die passenden Sätze da, wörtlich und ab einem Satzanfang; fehlt dahinter etwas, ist es gezeigt.
    func testLongQuoteKeepsTheMatchingSentence() {
        let filler: String = Array(repeating: "Das Blut braucht seine Zeit und ein wenig Geduld.", count: 8).joined(separator: " ")
        let wanted = "Machen Sie vorn bitte einen Termin in drei Monaten."
        let task = "Termin in drei Monaten vereinbaren"
        let middle: String = SummaryQuote.excerpt(filler + " " + wanted + " " + filler, about: task, limit: 180)
        XCTAssertTrue(middle.contains(wanted), middle)
        XCTAssertTrue(middle.hasPrefix(wanted) && middle.hasSuffix(" …"), middle)
        XCTAssertLessThanOrEqual(middle.count, 184)
        XCTAssertTrue((filler + " " + wanted + " " + filler).contains(String(middle.dropLast(2))), "nichts umformuliert")
        let start: String = SummaryQuote.excerpt(wanted + " " + filler, about: task, limit: 180)
        XCTAssertTrue(start.hasPrefix(wanted) && start.hasSuffix(" …"), start)
        let end: String = SummaryQuote.excerpt(filler + " " + wanted, about: task, limit: 180)
        XCTAssertEqual(end, wanted)
        // Auch wenn nur davor etwas fehlt, ist der Rest auf Tipp zu lesen.
        let place = Segment(start: 9, end: 60, text: filler + " " + wanted, speaker: "Dr. Brandt")
        let quote = SummaryQuote.find(task, in: [place])
        XCTAssertEqual(quote?.isExcerpt, true)
        XCTAssertEqual(quote?.whole, place.text)
    }

    /// Das lange Beispiel: höchstens etwa vier Zeilen, auf schmalen iPhones zwei bis drei; nur Sätze dieser Person, am Satzanfang beginnend.
    func testLongQuoteIsShortAndStartsWithASentence() throws {
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            var segments: [Segment] = DemoData.appointment()
            let wanted: String = segments[26].text
            segments[26].text = [20, 22, 26].map { segments[$0].text }.joined(separator: " ")
            let task: String = try XCTUnwrap(SummaryLine.parse(T("demo.1.summary")).first(where: \.isTask)?.text, code)
            for limit in [SummaryQuote.limit, SummaryQuote.narrowLimit] {
                let quote: SummaryQuote = try XCTUnwrap(SummaryQuote.find(task, in: segments, limit: limit), code)
                XCTAssertTrue(quote.isExcerpt, code)
                XCTAssertLessThanOrEqual(quote.text.count, limit * 5 / 4 + 4, "\(code): \(quote.text)")
                XCTAssertTrue(wanted.hasPrefix(String(quote.text.prefix(20))), "\(code): \(quote.text)")
                XCTAssertEqual(quote.whole, segments[26].text, code)
            }
        }
    }

    /// Unter einem Namen steht nie ein Wort einer anderen Person: weder der Absatz danach noch, was beim Abschreiben in denselben Absatz geriet.
    func testQuoteHoldsOnlyTheWordsOfItsSpeaker() throws {
        for code in AppLanguageChoice.codes {
            UserDefaults.standard.set(code, forKey: AppLanguageChoice.storageKey)
            let segments: [Segment] = DemoData.appointment()
            for line in SummaryLine.parse(T("demo.1.summary")) {
                for limit in [SummaryQuote.limit, SummaryQuote.narrowLimit] {
                    guard let quote = SummaryQuote.find(line.text, in: segments, limit: limit) else { continue }
                    XCTAssertTrue(quote.segment.text.contains(quote.text.replacingOccurrences(of: " …", with: "")), "\(code): \(quote.text)")
                    for other in segments where other.speaker != quote.segment.speaker {
                        XCTAssertFalse(quote.text.contains(other.text), "\(code): \(quote.text)")
                    }
                }
            }
        }
        // Mehrere Stimmen in einem Absatz: Nur der passende Satz steht da, nicht die Antwort dahinter.
        let wanted = "Machen Sie vorn bitte einen Termin in drei Monaten."
        let mixed: String = "Das Blut braucht seine Zeit und ein wenig Geduld. " + wanted + " Gern, das mache ich gleich. Dann sehen wir uns im März."
        let place = Segment(start: 9, end: 40, text: mixed, speaker: "Dr. Brandt")
        let quote: SummaryQuote = try XCTUnwrap(SummaryQuote.find("Termin in drei Monaten vereinbaren", in: [place]))
        XCTAssertEqual(quote.text, wanted + " …")
    }

    /// Kleine Zeilen: mindestens 7 : 1 auf dem Seitengrund, hell und dunkel.
    @MainActor
    func testSmallLinesAreEasyToRead() {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            let text: CGFloat = luminance(UIColor(AppRecipe.Palette.small).resolvedColor(with: traits))
            let ground: CGFloat = luminance(UIColor(AppRecipe.Palette.paper).resolvedColor(with: traits))
            XCTAssertGreaterThanOrEqual((max(text, ground) + 0.05) / (min(text, ground) + 0.05), 7)
        }
    }

    private func luminance(_ color: UIColor) -> CGFloat {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        func linear(_ value: CGFloat) -> CGFloat { value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4) }
        let r: CGFloat = 0.2126 * linear(red)
        let g: CGFloat = 0.7152 * linear(green)
        let b: CGFloat = 0.0722 * linear(blue)
        return r + g + b
    }

    /// Ohne jedes Satzende bleibt ein Stück um die Stelle, an Wortgrenzen.
    func testEndlessParagraphIsCutAtWords() {
        let filler: String = Array(repeating: "und dann noch", count: 60).joined(separator: " ")
        let whole: String = filler + " einen Termin in drei Monaten " + filler
        let text: String = SummaryQuote.excerpt(whole, about: "Termin in drei Monaten vereinbaren", limit: 180)
        XCTAssertTrue(text.contains("Termin in drei Monaten"), text)
        XCTAssertLessThanOrEqual(text.count, 184)
        let words = Set(whole.split(separator: " "))
        XCTAssertTrue(text.split(separator: " ").allSatisfy { $0 == "…" || words.contains($0) }, text)
    }

    /// Wie in der Abschrift: „Ich“ rechts, alle anderen links; die Spitze reicht unter die Blase und bleibt in ihrer Breite.
    func testQuoteTailStandsOnTheSideOfTheSpeaker() {
        let size = CGSize(width: 353, height: 150)
        let other: CGPoint = SpokenQuote.tip(isMe: false, size: size)
        let me: CGPoint = SpokenQuote.tip(isMe: true, size: size)
        XCTAssertLessThan(other.x, size.width / 2)
        XCTAssertEqual(me.x, size.width - other.x, accuracy: 0.01)
        XCTAssertEqual(other.y, size.height + SpokenQuote.tail, accuracy: 0.01)
        XCTAssertEqual(me.y, other.y, accuracy: 0.01)
    }

    func testLongTasksStandSmaller() {
        XCTAssertEqual(SummaryTitle.size(34, isNarrow: false), 31)
        XCTAssertEqual(SummaryTitle.size(34, isNarrow: true), 28)
        XCTAssertLessThan(SummaryTitle.size(80, isNarrow: false), 31)
        XCTAssertLessThan(SummaryTitle.size(200, isNarrow: false), SummaryTitle.size(80, isNarrow: false))
    }

    /// Ohne Ton läuft nichts, also auch keine einzelne Stelle.
    @MainActor
    func testPassageNeedsSound() {
        let player = Player()
        player.play(from: 3, until: 9)
        XCTAssertFalse(player.playsPassage)
    }

    /// Eine Datei, die beim Auswählen nicht ankommt, wird gemeldet; selbst abbrechen nicht.
    @MainActor
    func testFailedPickIsReported() {
        XCTAssertTrue(RootView.reportsPick(CocoaError(.fileReadNoPermission)))
        XCTAssertFalse(RootView.reportsPick(CocoaError(.userCancelled)))
    }
}
