import XCTest
import SwiftUI
import SwiftData
@testable import Bauchgefuehl

/// Je geänderter Funktion der Runde vom 24.12.2026 ein Test.
@MainActor
final class Runde24DezemberTests: XCTestCase {
    private func text(_ code: String, _ key: String) throws -> String {
        let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), code)
        let value = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: key, value: nil, table: nil)
        XCTAssertNotEqual(value, key, "\(code): \(key) fehlt")
        return value
    }

    // MARK: Warnseite

    func testAustriaCallsTheAmbulanceNotThePolice() {
        XCTAssertEqual(Warning.emergencyNumber(region: "AT"), "144")
        XCTAssertEqual(Warning.emergencyNumber(region: "at"), "144")
    }

    func testTalkLineOnlyWhereASourceExists() throws {
        XCTAssertEqual(Warning.talkLine(region: "DE")?.number, "0800 1110111")
        XCTAssertEqual(Warning.talkLine(region: "AT")?.number, "142")
        XCTAssertEqual(Warning.talkLine(region: "CH")?.number, "143")
        XCTAssertNil(Warning.talkLine(region: "FR"))
        for region in ["DE", "AT", "CH", "LI"] {
            XCTAssertNotNil(Warning.telURL(try XCTUnwrap(Warning.talkLine(region: region)).number), region)
        }
        for code in AppLanguage.supported { XCTAssertTrue(try text(code, "support.phone.other").contains("%@"), code) }
    }

    // MARK: Tritte und Wehen

    func testYesterdaysKickRoundIsNotContinued() {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let old = KickSession(start: now.addingTimeInterval(-14 * 3600), count: 4)
        old.last = old.start.addingTimeInterval(600)
        let fresh = KickSession(start: now.addingTimeInterval(-3 * 3600), count: 6)
        fresh.last = now.addingTimeInterval(-300)
        XCTAssertTrue(KickRules.closeForgotten([old, fresh], now: now))
        XCTAssertEqual(old.end, old.last)
        XCTAssertEqual(old.duration, 600, accuracy: 0.5)
        XCTAssertNil(fresh.end, "Der letzte Tipp war gerade erst")
        XCTAssertFalse(KickRules.closeForgotten([old, fresh], now: now))
    }

    func testOneKickIsSingular() {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let one = KickRules.text(KickSession(start: start, end: start.addingTimeInterval(60), count: 1))
        XCTAssertEqual(one, T("kick.row.one", DurationText.clock(60)))
        let two = KickRules.text(KickSession(start: start, end: start.addingTimeInterval(60), count: 2))
        XCTAssertEqual(two, T("kick.row", 2, DurationText.clock(60)))
    }

    func testForgottenContractionHasNoDuration() throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let late = Contraction(start: now.addingTimeInterval(-7200))
        ContractionMath.finish(late, now: now)
        XCTAssertNotNil(late.end)
        XCTAssertNil(late.duration, "Zwei Stunden sind keine Wehe")

        let normal = Contraction(start: now.addingTimeInterval(-60))
        XCTAssertFalse(ContractionMath.closeForgotten([normal], now: now))
        ContractionMath.finish(normal, now: now)
        XCTAssertEqual(try XCTUnwrap(normal.duration), 60, accuracy: 0.5)
        XCTAssertEqual(try XCTUnwrap(ContractionMath.averageDuration([late, normal])), 60, accuracy: 0.5)

        let open = Contraction(start: now.addingTimeInterval(-3600))
        XCTAssertTrue(ContractionMath.closeForgotten([open], now: now))
        XCTAssertNotNil(open.end)
    }

    // MARK: Geburtsplan

    func testBirthPlanKeepsAnswers() {
        let question = ListItem(list: "plan", key: "plan.1", custom: "Meine Schwester")
        XCTAssertTrue(Checklists.isQuestion(question))
        XCTAssertFalse(Checklists.isQuestion(ListItem(list: "plan", custom: "Musik")))
        XCTAssertFalse(Checklists.isQuestion(ListItem(list: "bag", key: "bag.1")))
        XCTAssertEqual(question.title, T("plan.1"), "Die Antwort ersetzt nicht die Frage")
        XCTAssertTrue(Checklists.shareLine(question).contains("Meine Schwester"))
        XCTAssertTrue(Checklists.hasOwnEntries([question], list: "plan"))
        XCTAssertEqual(Checklists.shown([question, ListItem(list: "plan", key: "plan.2")], list: "plan", closed: true).count, 1)
        XCTAssertFalse(Checklists.isAnswered(" \n"))
    }

    // MARK: Verlauf, Bericht, Werte

    func testHistoryNeverPraisesARedDish() throws {
        let wine = FoodItem(name: "Rotwein", status: "ok", risk: "none", reason: "", saferOption: "", question: "", ifYes: "ok", ifNo: "ok")
        let analysis = FoodCheckAnalysis(isFood: true, photoKind: "dish", photoQuality: "good", dishName: "Abendessen", verdict: "ok",
                                         verdictReason: "Passt gut.", confidence: "high", labelText: "", items: [wine], caffeineMg: 0,
                                         containsAlcohol: false, makeItSafe: [], checkYourself: [], goodForYou: [], note: "")
        let verdict = SafetyRules.finalVerdict(analysis)
        XCTAssertEqual(verdict, .avoid)
        let check = FoodCheck(analysis: analysis, verdict: verdict, week: 20, photo: nil)
        XCTAssertFalse(ShareSummary.history([check]).contains("Passt gut."))
    }

    func testOneCheckIsSingular() {
        XCTAssertEqual(HistoryView.weekText(1), T("history.week.one"))
        XCTAssertEqual(HistoryView.weekText(0), T("history.week", 0))
    }

    func testReportNamesMoodAndASingleLeftOutEntry() {
        let now = Date.now
        let rounds = (0..<(ReportBuilder.limit + 1)).map {
            KickSession(start: now.addingTimeInterval(-Double($0 + 1) * 600), end: now, count: 10)
        }
        let mood = SymptomLog(date: now, symptoms: [], mood: 4, note: "")
        let forgotten = Contraction(start: now.addingTimeInterval(-3600))
        ContractionMath.finish(forgotten, now: now)
        let input = ReportBuilder.Input(due: nil, values: [], kicks: rounds, contractions: [forgotten], symptoms: [mood], appointments: [])
        let lines = ReportBuilder.lines(input, now: now).map(\.text)
        XCTAssertTrue(lines.contains(T("report.more.one")))
        XCTAssertTrue(lines.contains { $0.contains(T("sym.mood") + ": " + T("mood.4")) })
        XCTAssertTrue(lines.contains { $0.contains(T("ctr.row.duration", "–")) })
    }

    func testGlucoseIsPlottedInOneUnit() {
        XCTAssertEqual(MeasureRules.plotted(90, unit: "mg/dl", as: "mmol/l"), 5.0, accuracy: 0.01)
        XCTAssertEqual(MeasureRules.plotted(5, unit: "mmol/l", as: "mg/dl"), 90.08, accuracy: 0.01)
        XCTAssertEqual(MeasureRules.plotted(64, unit: "kg", as: "kg"), 64)
    }

    // MARK: Lebensmittel und Wochen

    func testNewFoodEntries() {
        XCTAssertEqual(Lexicon.match("Fencheltee")?.id, "fenneltea")
        XCTAssertEqual(Lexicon.match("Fencheltee")?.verdict, .avoid)
        XCTAssertEqual(Lexicon.match("Tisana al finocchio")?.id, "fenneltea")
        XCTAssertEqual(Lexicon.match("Mohnkuchen")?.id, "poppy")
        XCTAssertEqual(Lexicon.match("Makowiec")?.verdict, .caution)
        XCTAssertEqual(Lexicon.match("Heilbutt")?.verdict, .avoid)
        XCTAssertNil(Lexicon.match("Fenchel gedünstet"), "Das Gemüse ist nicht gemeint")
        for entry in Lexicon.entries { XCTAssertFalse(entry.sourceText.hasPrefix("source."), entry.id) }
    }

    func testNewTextsExistInEveryLanguage() throws {
        let keys = ["lex.fenneltea", "lex.fenneltea.d", "lex.poppy", "lex.poppy.d", "source.vz", "source.bund", "plan.answer",
                    "ctr.clear.last", "ctr.forgotten", "history.week.one", "kick.row.one", "report.more.one", "wk.35.baby"]
        for code in AppLanguage.supported {
            for key in keys { XCTAssertFalse(try text(code, key).isEmpty) }
        }
        XCTAssertTrue(try text("de", "wk.35.baby").contains("nicht weniger"))
    }

    // MARK: Sprache und Aussehen

    func testDatesFollowTheCountryOfThePhone() {
        XCTAssertEqual(AppLanguage.locale(code: "en", region: "AT").region?.identifier, "AT")
        XCTAssertEqual(AppLanguage.locale(code: "en", region: nil).region?.identifier, "GB")
        XCTAssertEqual(AppLanguage.locale(code: "pt", region: "").region?.identifier, "PT")
        XCTAssertEqual(AppLanguage.locale(code: "de", region: nil).language.languageCode?.identifier, "de")
    }

    func testCorePagesUseTheSameGround() {
        XCTAssertNotNil(AppRecipe.theme.page)
        XCTAssertNotNil(AppRecipe.theme.accentInk)
    }
}
