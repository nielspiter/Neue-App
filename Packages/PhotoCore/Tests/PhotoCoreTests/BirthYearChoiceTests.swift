import XCTest
@testable import PhotoCore

/// Altersgrenze im Fragebogen: Ein vorbelegtes Jahr zählt nie als Antwort; „Weiter“ erst mit gewähltem Jahr.
final class BirthYearChoiceTests: XCTestCase {
    private let question = OnboardingQuestion(id: "birthYear", title: "Geburtsjahr", kind: .birthYear)

    /// Dieselbe Regel wie der Knopf „Weiter“ im Fragebogen (`OnboardingFlow.footer`).
    private func continueDisabled(_ answers: OnboardingAnswers) -> Bool {
        question.needsAnswer && answers[question.id] == nil
    }

    func testWithoutChoiceNoAnswerAndContinueLocked() {
        XCTAssertNil(BirthYearChoice.answer(for: nil))
        var answers = OnboardingAnswers()
        answers[question.id] = BirthYearChoice.answer(for: nil)
        XCTAssertNil(answers.int(question.id))
        XCTAssertTrue(continueDisabled(answers))
    }

    func testWithChoiceAnswerAsBeforeAndContinueOpen() {
        var answers = OnboardingAnswers()
        answers[question.id] = BirthYearChoice.answer(for: 1990)
        XCTAssertEqual(answers.int(question.id), 1990)
        XCTAssertFalse(continueDisabled(answers))
        // Zurück auf „Bitte wählen“ nimmt die Antwort wieder weg.
        answers[question.id] = BirthYearChoice.answer(for: nil)
        XCTAssertTrue(continueDisabled(answers))
    }

    func testYearsUnchangedRange() {
        let now = DateComponents(calendar: Calendar(identifier: .gregorian), year: 2026, month: 12, day: 10).date!
        let years = BirthYearChoice.years(now: now, calendar: Calendar(identifier: .gregorian))
        XCTAssertEqual(years.first, 2016)
        XCTAssertEqual(years.last, 1936)
        XCTAssertEqual(years.count, 81)
    }

    func testSavedYearOutsideRangeIsStillShown() {
        let calendar = Calendar(identifier: .gregorian)
        let now = DateComponents(calendar: calendar, year: 2026, month: 12, day: 10).date!
        let years = BirthYearChoice.years(including: 1930, now: now, calendar: calendar)
        XCTAssertEqual(years.last, 1930)
        XCTAssertEqual(years.count, 82)
        XCTAssertEqual(BirthYearChoice.years(including: 1990, now: now, calendar: calendar).count, 81)
    }

    func testTooYoungStillBlockedAsBefore() {
        let thisYear = Calendar.current.component(.year, from: .now)
        XCTAssertFalse(AgeGate.isOldEnough(birthYear: thisYear - 15, minimumAge: 18))
        XCTAssertTrue(AgeGate.isOldEnough(birthYear: thisYear - 30, minimumAge: 18))
    }

    /// Region Saudi-Arabien oder Thailand: Alter immer nach dem gregorianischen Jahr, sonst käme ein Kind durch die Altersprüfung.
    func testAgeStaysGregorianOnForeignCalendars() {
        let day = Date(timeIntervalSince1970: 1_798_632_000) // 30.12.2026
        for identifier in [Calendar.Identifier.islamicUmmAlQura, .buddhist, .japanese, .persian] {
            let calendar = TextLanguage.calendar(device: Calendar(identifier: identifier))
            XCTAssertEqual(AgeGate.age(birthYear: 1999, now: day, calendar: calendar), 27)
            XCTAssertEqual(AgeGate.age(birthYear: 2012, now: day, calendar: calendar), 14)
        }
    }
}
