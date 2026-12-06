import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0057 (D227): Stufe 2 im Schutzfall. Keine Restzahlen, keine Serie, keine Ziel-Ringe, keine Zielwerte.
/// Je Neuerung ein Test auf Logik-Ebene; die Ansichten fragen genau diese Regeln.
final class Z2Gp0057SchutzfallTests: XCTestCase {
    private func plan(ed: Bool = false, lowBMI: Bool = false) -> GainPlan {
        let year = Calendar.current.component(.year, from: .now) - 30
        var p = GainPlan.make(from: OnboardingAnswers(values: [
            "goal": "maintain", "sex": "male", "birthYear": String(year), "height": "180", "weight": "80",
            "activity": "medium", "trainingDays": "3", "edHistory": "no"
        ]))
        p.edCaution = ed
        p.lowBMI = lowBMI
        return p
    }

    // MARK: Behebung 1: Plan-Satz (D209) ohne Tagesziel im Schutzfall

    func testPlanSentenceHiddenInProtection() {
        XCTAssertNil(Z2PlanSentence.text(plan: plan(ed: true)))
        XCTAssertNil(Z2PlanSentence.text(plan: plan(lowBMI: true)))
        // Die Art bleibt „neutral“ (keine Richtung), es wird nur kein Satz mehr gezeigt.
        XCTAssertEqual(Z2PlanSentence.kind(plan: plan(ed: true)), .neutral)
    }

    func testPlanSentenceUnchangedWithoutProtection() {
        let p = plan()
        let text = Z2PlanSentence.text(plan: p) ?? ""
        XCTAssertTrue(text.contains(p.kcalTarget.whole), text)
    }

    // MARK: Behebung 2: Strichcode „Je 100 g“ / „Deine Menge“ nicht im Schutzfall

    func testBarcodeCompareColumnsHiddenInProtection() {
        XCTAssertFalse(NewBarcodeLogic.showsCompareColumns(stage2: true, gate: .protectionCase))
        for state in GateState.allCombinations where state.protection {
            XCTAssertFalse(NewBarcodeLogic.showsCompareColumns(stage2: true, gate: state), state.refreshKey)
        }
    }

    func testBarcodeCompareColumnsOnlyStage2WithoutProtection() {
        XCTAssertTrue(NewBarcodeLogic.showsCompareColumns(stage2: true, gate: .normal))
        // Zahlenarm wie die Werte im geöffneten Eintrag: sichtbar (Stufe 2 bisher gleich).
        XCTAssertTrue(NewBarcodeLogic.showsCompareColumns(stage2: true, gate: .fewNumbersOnly))
        // Stufe 1 bleibt ohne die Spalten.
        for state in GateState.fourStates {
            XCTAssertFalse(NewBarcodeLogic.showsCompareColumns(stage2: false, gate: state))
        }
    }

    // MARK: Prüfung ohne Änderung (D196, D211, D219, D220 und Heute)

    /// Heute: große Zahl „übrig“, Kalorien-Ring, Nährwert-Ringe, Tagesring der Wochenleiste und weitere Nährwerte
    /// (D219, liegen in den Wisch-Karten) hängen alle an `.todayDayCard`; Gruppen-Summen (D205) an `EntryNumbers.inRows`.
    func testTodayHasNoRemainingNoRingsInProtection() {
        for state in GateState.allCombinations where state.protection {
            XCTAssertFalse(ProtectionGate.display(.todayDayCard, state).showsNumbers, state.refreshKey)
            XCTAssertFalse(EntryNumbers.inRows(state), state.refreshKey)
            XCTAssertFalse(ProtectionGate.shows(.nutrients, state), state.refreshKey)
        }
    }

    /// D220: Tagesübersicht nennt Ziele und wird im Schutzfall gar nicht angeboten.
    func testDaySheetNotAvailableInProtection() {
        let shows = ProtectionGate.display(.todayDayCard, .protectionCase).showsNumbers
        XCTAssertFalse(NewDayStatus.isAvailable(showsNumbers: shows))
    }

    /// D196: „Tage mit Einträgen“ und die Serie fehlen im Schutzfall.
    func testNoStreakAndNoEntryDaysInProtection() {
        let meal = Meal(date: .now, name: "Test", kcal: 500, protein: 20, carbs: 50, fat: 10)
        let s = NewProgressSummary.make(plan: plan(ed: true), weights: [], meals: [meal], gate: .protectionCase)
        XCTAssertNil(s.recentEntryDays)
        XCTAssertNil(s.streak)
        XCTAssertFalse(s.showsWeekCard)
        XCTAssertNil(s.goalProgress)
        XCTAssertFalse(ProtectionGate.shows(.streaks, .protectionCase))
    }

    /// D211: Wochenrückblick im Schutzfall nur ein ruhiger Satz ohne Zahl.
    func testWeekReviewWithoutNumbersInProtection() {
        let meals = [Meal(date: .now.addingTimeInterval(-86_400 * 2), name: "M", kcal: 2000, protein: 80)]
        let c = WeekReview.content(meals: meals, weights: [], plan: plan(ed: true), state: .protectionCase, now: .now)
        XCTAssertFalse(c.showsNumbers)
        XCTAssertFalse(c.sentence.contains(where: \.isNumber))
    }

    /// D197: Spanne im Foto-Ergebnis steht in der Zahl-Zeile, die im Schutzfall fehlt.
    func testPhotoRangeBehindPhotoNumbers() {
        XCTAssertFalse(ProtectionGate.showsNumbers(.photoResult, .protectionCase))
        XCTAssertEqual(ResultWording.savedStatusKey(showsNumbers: false, stage2: true), "astra1.result.loggedIn")
    }
}
