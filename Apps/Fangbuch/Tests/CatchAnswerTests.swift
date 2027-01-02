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
                        now: Date? = nil, spot: CatchAnswer.Day = .hidden) -> CatchAnswer {
        let outcome = RuleCheck.evaluate(species: species, confidence: confidence, alternatives: [], region: .by, date: date, length: length)
        let text = VerdictText(outcome: outcome, species: species, region: .by, length: length, date: date, now: now ?? date)
        return CatchAnswer(text: text, outcome: outcome, species: species, region: .by, length: length, date: date, now: now ?? date, day: spot)
    }

    private var least: String { T("verdict.size.d", CatchInsights.cm(26).glued, FishingRegion.by.title) }

    func testEveryStateNamesTheMinimumSize() {
        let june = day(13, 6), november = day(10, 11)
        let guess = LengthInfo.estimated(low: 49, mid: 52, high: 55)
        let states: [CatchAnswer] = [answer(june, .measured(52)), answer(june, .measured(23)), answer(june, guess), answer(november, guess),
                                     answer(june, .estimated(low: 24, mid: 26, high: 28)), answer(june, guess, confidence: "high")]
        for state in states {
            XCTAssertFalse(state.title.isEmpty)
            XCTAssertTrue(state.lines.contains { $0.hasPrefix(least) }, "\(state)")
        }
    }

    func testTitles() {
        let june = day(13, 6), november = day(10, 11)
        XCTAssertEqual(answer(june, .measured(52)).title, T("verdict.reached"))
        XCTAssertEqual(answer(june, .measured(23)).title, T("result.short", CatchInsights.cm(3).glued))
        XCTAssertEqual(answer(june, .estimated(low: 24, mid: 26, high: 28)).title, Verdict.borderline.title)
        XCTAssertEqual(answer(november, .measured(52)).title, T("verdict.season.today", MonthDay(15, 3).text.glued))
        let both = answer(november, .measured(23))
        XCTAssertEqual(both.title, T("verdict.season.today", MonthDay(15, 3).text.glued))
        XCTAssertEqual(both.strong, T("result.short", CatchInsights.cm(3).glued), "zu kurz und Schonzeit: beides steht da")
        XCTAssertEqual(both.lines, [T("result.short", CatchInsights.cm(3).glued), least])
    }

    /// „Maß erreicht“ nie aus einer Schätzung, nie vor der Bestätigung der Art, nie ohne Beleg und nie mit „heute“ an einem anderen Tag.
    func testNeverPromisesTooMuch() {
        let june = day(13, 6)
        let reached = T("verdict.reached")
        let guess = LengthInfo.estimated(low: 49, mid: 52, high: 55)
        XCTAssertNotEqual(answer(june, guess).title, reached)
        XCTAssertEqual(answer(june, guess).strong, T("verdict.guess.note"))
        XCTAssertNotEqual(answer(june, .measured(52), confidence: "high").title, reached)
        XCTAssertNotEqual(answer(june, .measured(52), now: day(14, 6)).title, reached)
        XCTAssertNotEqual(answer(june, .measured(70), of: .eel).title, reached, "ohne Beleg")
        XCTAssertNotEqual(answer(june, .estimated(low: 20, mid: 22, high: 24)).title, T("result.short", CatchInsights.cm(2).glued),
                          "aus einer Schätzung keine genaue Zahl")
    }

    /// Art noch offen: Der Kopf sagt trotzdem, was für sie heute gälte, aber nie als Entwarnung. Kann es eine geschonte sein, steht das zuerst.
    func testOpenSpeciesSaysWhatWouldApply() {
        let june = day(13, 6), november = day(10, 11)
        let guess = LengthInfo.estimated(low: 49, mid: 52, high: 55)
        let trout = FishSpecies.brown_trout.title
        let open = answer(june, guess, confidence: "high")
        XCTAssertEqual(open.title, Verdict.confirmSpecies.title)
        XCTAssertEqual(open.lines, [T("verdict.as.free.today", trout), least])
        XCTAssertEqual(answer(june, guess, confidence: "high", now: day(14, 6)).lines.first, T("verdict.as.free.day", trout))
        let closed = answer(november, guess, confidence: "high")
        XCTAssertEqual(closed.title, T("verdict.season.today", MonthDay(15, 3).text.glued), "das Strengere zuerst")
        XCTAssertEqual(closed.lines, [least, T("verdict.as.open", trout)])
        XCTAssertEqual(answer(june, .estimated(low: 18, mid: 20, high: 22), confidence: "high").lines, [least, T("verdict.as.open", trout)])
        XCTAssertFalse(answer(november, guess).lines.contains(T("verdict.as.open", trout)), "bestätigt")
    }

    /// Dasselbe Foto am 13. Juni und am 10. November: einmal keine Schonzeit, einmal Schonzeit. Oben steht „heute“; das Datum kommt
    /// höchstens einmal dazu, an einem anderen Tag als heute genau einmal. Oben und unten sagen dasselbe.
    func testTheDayOfTheCatchIsNamedOnce() throws {
        let june = day(13, 6), november = day(10, 11)
        let juneText = MonthDay(13, 6).text.glued, novemberText = MonthDay(10, 11).text.glued
        let guess = LengthInfo.estimated(low: 49, mid: 52, high: 55)
        for spot in [CatchAnswer.Day.lead, .facts] {
            let open = answer(june, guess, confidence: "high", spot: spot)
            let all: String = (open.lines + [open.season ?? ""]).joined(separator: " | ")
            XCTAssertEqual(all.components(separatedBy: juneText).count, spot == .lead ? 2 : 1, all)
            XCTAssertTrue(try XCTUnwrap(open.lines.first).hasPrefix(T("verdict.as.free.today", FishSpecies.brown_trout.title)))
            XCTAssertTrue(try XCTUnwrap(open.season).contains(MonthDay(15, 3).text), "der ganze Zeitraum bleibt")
            let short = answer(june, .measured(23), spot: spot)
            XCTAssertFalse(try XCTUnwrap(short.season).contains(juneText), "heute")
            let later = answer(june, .measured(23), now: day(14, 6), spot: spot)
            XCTAssertTrue(try XCTUnwrap(later.season).hasPrefix(T("verdict.day", juneText)), later.season ?? "")
            let closed = answer(november, guess, confidence: "high", spot: spot)
            XCTAssertEqual(closed.title, T("verdict.season.today", MonthDay(15, 3).text.glued))
            XCTAssertNil(closed.season, "„Heute Schonzeit“ steht schon oben")
            let past = answer(november, guess, confidence: "high", now: day(11, 11), spot: spot)
            XCTAssertEqual(past.season, T("verdict.day", novemberText))
        }
        XCTAssertNil(answer(november, guess, confidence: "high").season, "Foto aus der Mediathek: Der Tag steht schon in seiner eigenen Zeile")
    }

    /// Kopf und Zeitraum widersprechen sich an keinem Tag des Jahres.
    func testTheAnswerMatchesTheSeasonOnEveryDay() throws {
        let guess = LengthInfo.estimated(low: 49, mid: 52, high: 55)
        for month in 1...12 {
            for number in [1, 15, 16, 28] {
                let date = day(number, month), own = MonthDay(number, month)
                let isClosed: Bool = own >= MonthDay(1, 10) || own <= MonthDay(15, 3)
                let found = answer(date, guess, confidence: "high")
                let isFree: Bool = found.lines.first == T("verdict.as.free.today", FishSpecies.brown_trout.title)
                XCTAssertEqual(isFree, !isClosed, "\(number).\(month).")
                XCTAssertEqual(found.title == T("verdict.season.today", MonthDay(15, 3).text.glued), isClosed, "\(number).\(month).")
            }
        }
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
