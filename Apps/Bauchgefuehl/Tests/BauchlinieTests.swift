import XCTest
import SwiftUI
@testable import Bauchgefuehl

/// Meisterentwurf „Bauchlinie“ (25.12.2026): Urteil, Beispiel, Essen, Bezahlseite.
@MainActor
final class BauchlinieTests: XCTestCase {
    private var savedLanguage: String?

    override func setUp() async throws { savedLanguage = UserDefaults.standard.string(forKey: AppLanguage.storageKey) }

    override func tearDown() async throws {
        if let savedLanguage {
            UserDefaults.standard.set(savedLanguage, forKey: AppLanguage.storageKey)
        } else {
            UserDefaults.standard.removeObject(forKey: AppLanguage.storageKey)
        }
    }

    private func inEveryLanguage(_ check: (String) throws -> Void) rethrows {
        for code in AppLanguage.supported {
            UserDefaults.standard.set(code, forKey: AppLanguage.storageKey)
            try check(code)
        }
    }

    // MARK: Urteil

    /// Solange die Frage zum Ei offen ist, steht „Noch nicht essen“ da, in jeder Sprache; erst die Antwort entscheidet.
    func testExampleWaitsForTheAnswer() throws {
        try inEveryLanguage { code in
            let toast = DemoCheck.toast()
            XCTAssertEqual(SafetyRules.finalVerdict(toast), .caution, code)
            XCTAssertEqual(ResultHeadline.key(toast, verdict: .caution), "act.wait", code)
            let question = try XCTUnwrap(SafetyRules.openQuestion(toast), code)
            XCTAssertEqual(question.text, T("lexq.friedegg"), code)
            XCTAssertEqual(RiskName.text(question.item.risk), T("risk.salmonella"), code)
            XCTAssertEqual(SafetyRules.finalVerdict(toast, answers: [question.key: true]), .ok, code)
            XCTAssertEqual(SafetyRules.finalVerdict(toast, answers: [question.key: false]), .avoid, code)
            // Die vier anderen Zutaten passen.
            XCTAssertEqual(SafetyRules.sortedItems(toast).filter { SafetyRules.itemVerdict($0) == .ok }.count, 4, code)
            XCTAssertTrue(toast.items.contains { Produce.isEatenRaw($0.name) }, code)
        }
    }

    /// Beantwortet mit „nein“: „Essen“ zeigt den kurzen Grund neben „Lieber nicht“. Ohne Antwort steht keiner da.
    func testAnsweredQuestionNamesItsReason() {
        inEveryLanguage { code in
            let toast = DemoCheck.toast()
            let key: String = T("lex.friedegg")
            XCTAssertEqual(AnsweredReason.text(toast, answers: [key: false]), T("food.yolk"), code)
            XCTAssertNil(AnsweredReason.text(toast, answers: [key: true]), code)
            XCTAssertNil(AnsweredReason.text(toast, answers: [:]), code)
        }
    }

    /// Eine Linie mit Kontur beginnt und endet an ihr; gleiche Rundung ergibt keine Linie.
    func testLineEndsAtTheContour() {
        let rect = CGRect(x: 0, y: 0, width: 393, height: 600)
        let line = BellyLine(girth: 1, apexY: 300, unit: 4, isFilled: false, contour: 0.5)
        let whole = BellyLine(girth: 1, apexY: 300, unit: 4, isFilled: false)
        XCTAssertFalse(line.path(in: rect).isEmpty)
        XCTAssertLessThan(line.path(in: rect).boundingRect.height, whole.path(in: rect).boundingRect.height)
        XCTAssertTrue(BellyLine(girth: 0.5, apexY: 300, unit: 4, isFilled: false, contour: 0.5).path(in: rect).isEmpty)
    }

    func testOtherExamplesHaveTheVerdictTheyShow() {
        inEveryLanguage { code in
            for key in ["tofu", "falafel", "curry", "oats"] {
                XCTAssertEqual(SafetyRules.finalVerdict(DemoCheck.fine(key)), .ok, "\(code) \(key)")
            }
            XCTAssertEqual(SafetyRules.finalVerdict(DemoCheck.bolognese()), .caution, code)
        }
    }

    func testThreeVerdictsHaveTheirOwnSignAndWord() {
        let levels: [Verdict] = [.ok, .caution, .avoid]
        XCTAssertEqual(Set(levels.map(\.symbol)).count, 3)
        inEveryLanguage { code in XCTAssertEqual(Set(levels.map(\.title)).count, 3, code) }
    }

    func testFriedEggAsksAndRunnyYolkIsRed() {
        XCTAssertEqual(Lexicon.match("Spiegelei")?.id, "friedegg")
        XCTAssertEqual(Lexicon.match("Spiegelei flüssig")?.id, "softegg", "der strengere Eintrag gewinnt")
        XCTAssertEqual(Lexicon.match("jajko sadzone")?.id, "friedegg")
    }

    func testWashingHintOnlyForProduce() {
        for name in ["Tomate", "Kirschtomaten", "Grüne Paprika", "Kräuter", "Erdbeeren", "Zioła", "Fresas"] { XCTAssertTrue(Produce.isEatenRaw(name), name) }
        for name in ["Toastbrot", "Tofu", "Reis", "Pasta", "Aardappel"] { XCTAssertFalse(Produce.isEatenRaw(name), name) }
    }

    // MARK: Essen

    func testWhatFitsLiesInTheBelly() {
        func check(_ verdict: Verdict) -> FoodCheck { FoodCheck(analysis: DemoCheck.fine("tofu"), verdict: verdict, week: 23, photo: nil) }
        let shown = FoodView.sorted([check(.ok), check(.avoid), check(.caution), check(.unclear), check(.ok), check(.ok), check(.ok), check(.ok)])
        XCTAssertEqual(shown.inside.map(\.verdict), [.ok, .ok, .ok, .ok])
        XCTAssertEqual(shown.outside.map(\.verdict), [.avoid, .caution])
    }

    func testKickStatusSaysTodayOrYesterday() {
        let calendar = Calendar(identifier: .gregorian)
        let now = calendar.date(from: DateComponents(year: 2027, month: 3, day: 10, hour: 12))!
        let yesterday = KickSession(start: now.addingTimeInterval(-15 * 3600), end: now.addingTimeInterval(-14 * 3600), count: 10)
        let today = KickSession(start: now.addingTimeInterval(-3600), count: 7)
        let old = KickSession(start: now.addingTimeInterval(-80 * 3600), end: now.addingTimeInterval(-79 * 3600), count: 5)
        XCTAssertEqual(ToolStatus.kicks([yesterday, today, old], now: now, calendar: calendar), T("status.today", 7))
        XCTAssertEqual(ToolStatus.kicks([yesterday, old], now: now, calendar: calendar), T("status.yesterday", 10))
        XCTAssertEqual(ToolStatus.kicks([old], now: now, calendar: calendar), "")
    }

    /// Der Warntext wird nur anders gesetzt, nie gekürzt.
    func testWarningKeepsEveryWord() {
        inEveryLanguage { code in
            for key in ["kick.footer", "ctr.safety"] {
                let parts = WarningText.split(T(key))
                XCTAssertEqual(parts.first + parts.rest, T(key), "\(code) \(key)")
                XCTAssertFalse(parts.first.isEmpty, "\(code) \(key)")
            }
        }
    }

    // MARK: Bezahlseite

    func testTermsNameAmountAndDay() {
        let calendar = Calendar.current
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 25, hour: 12))!
        inEveryLanguage { code in
            let yearly = TrinotaPaywall.Offer(id: "y", isYearly: true, price: "29,99 €", perMonth: "2,50 €", trialDays: 7)
            let terms = yearly.terms(now: now)
            XCTAssertTrue(terms.contains("29,99 €") && terms.contains("2027") && terms.contains("24"), "\(code): \(terms)")
            XCTAssertFalse(terms.contains("2,50 €"), "\(code): abgebucht wird der Jahresbetrag")
            let monthly = TrinotaPaywall.Offer(id: "m", isYearly: false, price: "5,99 €", perMonth: nil, trialDays: 0)
            XCTAssertTrue(monthly.terms(now: now).contains("5,99 €"), code)
            XCTAssertTrue(monthly.renewalLine.contains("5,99 €"), "Betrag und Verlängerung stehen fest am Knopf")
            XCTAssertNotEqual(monthly.renewalLine, T("paywall.renewsLine"))
            XCTAssertFalse(monthly.terms(now: now).contains("2027"), code)
        }
        XCTAssertEqual(TrinotaPaywall.freeDays(1), T("paywall.trial.one"))
    }
}
