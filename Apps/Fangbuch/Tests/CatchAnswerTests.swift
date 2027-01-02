import XCTest
import PhotoCore
@testable import Fangbuch

/// Die Urteilszeile der neuen Gestaltung: Schonmaß und Schonzeit zusammen, nie mehr versprochen als `RuleCheck` hergibt.
final class CatchAnswerTests: XCTestCase {
    override func setUp() {
        super.setUp()
        useProvenTables()
    }

    private func day(_ day: Int, _ month: Int) -> Date {
        RuleCheck.calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12))!
    }

    private func answer(_ date: Date, _ length: LengthInfo, of species: FishSpecies = .brown_trout, confidence: String = "confirmed",
                        others: [FishSpecies] = [], now: Date? = nil, isDoubtful: Bool = false) -> CatchAnswer {
        let outcome = RuleCheck.evaluate(species: species, confidence: confidence, alternatives: others, region: .by, date: date, length: length)
        let text = VerdictText(outcome: outcome, species: species, region: .by, length: length, date: date, now: now ?? date)
        return CatchAnswer(text: text, outcome: outcome, species: species, region: .by, length: length, date: date, isDoubtful: isDoubtful,
                           now: now ?? date)
    }

    private var least: String { T("verdict.size.d", CatchInsights.cm(26).glued, FishingRegion.by.title) }
    private var guess: LengthInfo { .estimated(low: 49, mid: 52, high: 55) }
    private var trout: String { FishSpecies.brown_trout.title }

    func testEveryStateNamesTheMinimumSize() throws {
        let june = day(13, 6), november = day(10, 11)
        let states: [CatchAnswer] = [answer(june, .measured(52)), answer(june, .measured(23)), answer(june, guess), answer(november, guess),
                                     answer(june, .estimated(low: 24, mid: 26, high: 28)), answer(june, guess, confidence: "high")]
        for state in states {
            XCTAssertFalse(state.title.isEmpty)
            let rule: String = try XCTUnwrap(state.rule)
            XCTAssertTrue(rule.contains(CatchAnswer.inline(least)) || rule.contains(least), "\(state)")
            XCTAssertTrue(rule.hasSuffix("."), rule)
        }
    }

    /// Ein Verbot sagt zuerst, was ist, und gleich, was zu tun ist.
    func testTitles() {
        let june = day(13, 6), november = day(10, 11)
        XCTAssertEqual(answer(june, .measured(52)).title, T("verdict.reached"))
        XCTAssertEqual(answer(june, .measured(23)).title, T("result.stop.short", CatchInsights.cm(3).glued))
        XCTAssertEqual(answer(june, .estimated(low: 20, mid: 22, high: 24)).title, T("result.stop.small"), "aus einer Schätzung keine genaue Zahl")
        XCTAssertEqual(answer(june, .estimated(low: 24, mid: 26, high: 28)).title, Verdict.borderline.title)
        XCTAssertEqual(answer(november, .measured(52)).title, T("result.stop.season.today"))
        XCTAssertEqual(answer(november, .measured(52), now: day(11, 11)).title, T("result.stop.season.day", MonthDay(10, 11).text.glued))
        let both = answer(november, .measured(23))
        XCTAssertEqual(both.title, T("result.stop.season.today"))
        XCTAssertEqual(both.strong, T("result.short", CatchInsights.cm(3).glued) + ".", "zu kurz und Schonzeit: beides steht da")
        XCTAssertEqual(both.rule, T("result.season.until", MonthDay(15, 3).text.glued) + ", " + CatchAnswer.inline(least) + ".")
        for ban in [both, answer(june, .measured(23))] {
            XCTAssertTrue(ban.isBan)
            XCTAssertFalse(ban.isQuestion)
        }
    }

    /// „Maß erreicht“ nie aus einer Schätzung, nie vor der Bestätigung der Art, nie ohne Beleg und nie mit „heute“ an einem anderen Tag.
    func testNeverPromisesTooMuch() {
        let june = day(13, 6)
        let reached = T("verdict.reached")
        XCTAssertNotEqual(answer(june, guess).title, reached)
        XCTAssertEqual(answer(june, guess).strong, T("verdict.guess.note"))
        XCTAssertNotEqual(answer(june, .measured(52), confidence: "high").title, reached)
        XCTAssertNotEqual(answer(june, .measured(52), now: day(14, 6)).title, reached)
        XCTAssertNotEqual(answer(june, .measured(70), of: .eel).title, reached, "ohne Beleg")
    }

    /// Art noch offen: Die Überschrift fragt nach ihr, die Regel gilt ausdrücklich nur „als Bachforelle“.
    func testOpenSpeciesAsksAndSaysWhatWouldApply() throws {
        let june = day(13, 6), november = day(10, 11)
        let open = answer(june, guess, confidence: "high")
        XCTAssertEqual(open.title, T("result.is", trout))
        XCTAssertTrue(open.isQuestion)
        let free: String = T("result.free.today", MonthDay(13, 6).text.glued)
        XCTAssertEqual(open.rule, T("verdict.as.rule", trout, CatchAnswer.inline(free) + ", " + CatchAnswer.inline(least) + "."))
        XCTAssertEqual(answer(june, guess, confidence: "high", isDoubtful: true).title, T("species.choice.title"))
        let closed = answer(november, guess, confidence: "high")
        XCTAssertEqual(closed.title, T("result.stop.season.today"), "das Strengere zuerst")
        XCTAssertFalse(closed.isQuestion)
    }

    /// Jede Verwechslungsart, die gerade geschont ist, steht als Hinweis da, und dann gibt es keine Auskunft „keine Schonzeit“.
    func testLookalikesAreNeverLost() {
        for month in 1...12 {
            for number in [5, 20] {
                let date = day(number, month)
                let outcome = RuleCheck.evaluate(species: .rainbow_trout, confidence: "high", alternatives: [], region: .by, date: date, length: guess)
                let found = answer(date, guess, of: .rainbow_trout, confidence: "high")
                let all: String = found.hints.map { $0.strong + " " + $0.rest }.joined(separator: " ")
                for other in outcome.closedInArea { XCTAssertTrue(all.contains(other.title.glued), "\(number).\(month).: \(all)") }
                guard let closed = outcome.mayBeClosed else { continue }
                XCTAssertTrue(all.contains(T("verdict.lookalike.closed", closed.title)), all)
                let free: String = CatchAnswer.inline(T("result.free.today", MonthDay(number, month).text.glued))
                XCTAssertFalse(found.rule?.contains(free) ?? false, found.rule ?? "")
            }
        }
    }

    /// „Heute keine Schonzeit“ steht nie ohne Datum neben dem Zeitraum, und an keinem Tag des Jahres widersprechen sich beide.
    func testTheAnswerMatchesTheSeasonOnEveryDay() {
        for month in 1...12 {
            for number in [1, 15, 16, 28] {
                let date = day(number, month), own = MonthDay(number, month)
                let isClosed: Bool = own >= MonthDay(1, 10) || own <= MonthDay(15, 3)
                let found = answer(date, guess, confidence: "high")
                let free: String = CatchAnswer.inline(T("result.free.today", own.text.glued))
                XCTAssertEqual(found.rule?.contains(free), !isClosed, "\(number).\(month).")
                XCTAssertEqual(found.title == T("result.stop.season.today"), isClosed, "\(number).\(month).")
                XCTAssertEqual(found.season == nil, isClosed, "In der Schonzeit steht oben schon ihr Ende")
            }
        }
        let later = answer(day(13, 6), guess, confidence: "high", now: day(14, 6))
        XCTAssertTrue(later.rule?.contains(CatchAnswer.inline(T("result.free.day", MonthDay(13, 6).text.glued))) ?? false, later.rule ?? "")
    }

    func testTitleBreaksBetweenWords() {
        XCTAssertEqual(CatchAnswer.broken("Heute Schonzeit: zurücksetzen"), "Heute Schonzeit:\nzurücksetzen")
        XCTAssertEqual(CatchAnswer.broken("Regenbogenforelle?"), "Regenbogenforelle?")
        XCTAssertEqual(CatchAnswer.broken("Knapp, bitte nachmessen"), "Knapp, bitte\nnachmessen")
        XCTAssertEqual(CatchAnswer.inline("Mindestens 26 cm", language: "de"), "mindestens 26 cm")
        XCTAssertEqual(CatchAnswer.inline("Entnahmefenster 50 cm", language: "de"), "Entnahmefenster 50 cm")
    }

    /// Hauptknopf: erst die Art, dann die Länge, sonst eintragen; bei einem Verbot immer eintragen als zurückgesetzt.
    func testNextStep() {
        func step(_ date: Date, _ length: LengthInfo, _ confidence: String) -> CatchAnswer.Step {
            let outcome = RuleCheck.evaluate(species: .brown_trout, confidence: confidence, alternatives: [], region: .by, date: date, length: length)
            return CatchAnswer.step(outcome, length: length, isDoubtful: confidence == "medium")
        }
        let june = day(13, 6), november = day(10, 11)
        XCTAssertEqual(step(june, guess, "high"), .confirm)
        XCTAssertEqual(step(june, guess, "medium"), .choose)
        XCTAssertEqual(step(june, .estimated(low: 24, mid: 26, high: 28), "confirmed"), .measure)
        XCTAssertEqual(step(june, .measured(52), "confirmed"), .save)
        XCTAssertEqual(step(june, .measured(23), "confirmed"), .save)
        for confidence in ["high", "medium", "confirmed"] { XCTAssertEqual(step(november, guess, confidence), .save, confidence) }
    }

    /// Gilt schon ein Verbot, führt der Hauptknopf zum Zurücksetzen, sonst zur Art.
    func testMainButtonFollowsTheStricterRule() {
        let guess = LengthInfo.estimated(low: 49, mid: 52, high: 55)
        func outcome(_ date: Date, _ others: [FishSpecies]) -> RuleOutcome {
            RuleCheck.evaluate(species: .brown_trout, confidence: "high", alternatives: others, region: .by, date: date, length: guess)
        }
        XCTAssertTrue(CatchAnswer.leadsWithSpecies(outcome(day(13, 6), [])))
        XCTAssertFalse(CatchAnswer.leadsWithSpecies(outcome(day(10, 11), [])))
        for month in 1...12 {
            let one = outcome(day(5, month), [.huchen, .salmon])
            if one.verdict.suggestsRelease { XCTAssertFalse(CatchAnswer.leadsWithSpecies(one), "\(month)") }
        }
    }

    func testButtonSaysWhatIsLogged() {
        XCTAssertEqual(CatchAnswer.saveTitle(offersBoth: false, released: true), T("result.save.released"))
        XCTAssertEqual(CatchAnswer.saveTitle(offersBoth: false, released: false), T("result.save.kept"), "entnommen heißt nie zurückgesetzt")
        for released in [true, false] { XCTAssertEqual(CatchAnswer.saveTitle(offersBoth: true, released: released), T("result.save.short")) }
    }

    private func offersBoth(_ date: Date, _ length: LengthInfo, confidence: String = "confirmed") -> Bool {
        let outcome = RuleCheck.evaluate(species: .brown_trout, confidence: confidence, alternatives: [], region: .by, date: date, length: length)
        return CatchAnswer.offersBoth(outcome, length: length)
    }

    /// Der Umschalter steht nur, wo nichts dagegen spricht: nicht bei Untermaß, Schonzeit, offener Art und knapper Länge.
    func testSwitchOnlyWhereBothAreAllowed() {
        let june = day(13, 6), november = day(10, 11)
        XCTAssertTrue(offersBoth(june, .measured(52)))
        XCTAssertTrue(offersBoth(june, .estimated(low: 49, mid: 52, high: 55)))
        XCTAssertFalse(offersBoth(june, .measured(23)))
        XCTAssertFalse(offersBoth(november, .measured(52)))
        XCTAssertFalse(offersBoth(june, .estimated(low: 49, mid: 52, high: 55), confidence: "high"))
        XCTAssertFalse(offersBoth(june, .estimated(low: 24, mid: 26, high: 28)))
    }

    /// Die kurze Quelle nennt Verordnung, Tag und „ohne Gewähr“; ohne Beleg bleibt der ganze Vorbehalt.
    func testShortSourceKeepsTheReservation() {
        let length = LengthInfo.measured(52), june = day(13, 6)
        func text(_ species: FishSpecies) -> VerdictText {
            let outcome = RuleCheck.evaluate(species: species, confidence: "confirmed", alternatives: [], region: .by, date: june, length: length)
            return VerdictText(outcome: outcome, species: species, region: .by, length: length, date: june, now: june)
        }
        let proven = text(.brown_trout)
        XCTAssertEqual(proven.sourceShort, T("verdict.source.short", RulesTables.table(for: .by)?.shortSource ?? "", proven.checked ?? ""))
        XCTAssertEqual(text(.eel).sourceShort, text(.eel).source)
        XCTAssertEqual(RulesTables.bavaria.shortSource, "AVBayFiG")
        XCTAssertEqual(RulesTables.lowerSaxony.shortSource, "BiFischO")
        XCTAssertEqual(RulesTables.northRhineWestphalia.shortSource, "LFischVO")
    }
}
