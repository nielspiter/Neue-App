import XCTest
import PhotoCore
@testable import Rotstift

/// Nachprüfung vom 28.12.2026: je Punkt (P1 bis P9) mindestens eine Prüfung.
@MainActor
final class Nachpruefung2Tests: XCTestCase {
    private func task(_ question: String, read: String, right: String, verdict: String, note: String = "", certainty: String = "sure",
                      points: Double? = nil) throws -> TaskResult {
        let values: [String: Any] = [
            "number": "a", "question": question, "student_answer": read, "correct_answer": right, "verdict": verdict,
            "points_awarded": points ?? (verdict == "correct" ? 2 : 0), "points_max": 2, "error_type": "calculation",
            "explanation_child": "Alte Erklärung", "reading_note": note, "certainty": certainty
        ]
        return try JSONDecoder().decode(TaskResult.self, from: JSONSerialization.data(withJSONObject: values))
    }

    private func load(_ name: String) throws -> CorrectionAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "json"))
        return try JSONDecoder().decode(CorrectionAnalysis.self, from: Data(contentsOf: url))
    }

    /// Wie im neuen Ergebnis: mit der eigenen Prüfung.
    private func checked(_ task: TaskResult) throws -> TaskResult {
        var analysis = try load("DemoRechnen")
        analysis.tasks = [task]
        return try XCTUnwrap(analysis.rechecked().tasks.first)
    }

    private func decided(_ task: TaskResult, correct: Bool) -> TaskResult {
        var copy = task
        copy.decide(correct: correct)
        return copy
    }

    private func chosen(_ task: TaskResult, _ reading: String) -> TaskResult {
        var copy = task
        copy.decide(reading: reading)
        return copy
    }

    /// Alle Zeilen unter der Aufgabe im Korrekturbogen (PDF).
    private func sheet(_ task: TaskResult) -> [String] { CorrectionSheetPage.lines(task).map(\.text) }

    // MARK: Feste Liste (P1, P5, P6)

    func testNoRightResultIsMarkedWrongOrReplaced() throws {
        XCTAssertEqual(RechenListe.pruefer.count, 277)
        XCTAssertGreaterThanOrEqual(RechenListe.brueche.count, 60)
        for row in RechenListe.pruefer + RechenListe.brueche {
            let name = "\(row.group): \(row.question) \(row.right)"
            // Richtig und als richtig gewertet: nie beanstandet; offen nur, wo die Schreibweise verschieden gelesen werden kann.
            let good = try checked(task(row.question, read: row.right, right: row.right, verdict: "correct"))
            XCTAssertTrue([.none, .unclear].contains(good.doubt), name)
            // Richtig, aber als falsch gewertet: kein Kreuz, wartet auf einen Menschen.
            let crossed = try checked(task(row.question, read: row.right, right: row.right, verdict: "wrong"))
            XCTAssertEqual(MarginSign.of(crossed), .open, name)
            for open in [good, crossed] {
                let right = decided(open, correct: true)
                XCTAssertEqual(right.studentAnswer, row.right, name)
                XCTAssertEqual(right.correctAnswer, row.right, name)
                XCTAssertEqual(MarginSign.of(right), .right, name)
                XCTAssertEqual(right.remarks, [], name)
            }
            // Auch bei falscher Entscheidung oder falscher Lösung schreibt die App nie eine eigene Zahl hinein.
            let wrong = try checked(task(row.question, read: row.right, right: row.wrong, verdict: "wrong"))
            for correct in [true, false] {
                let after = decided(wrong, correct: correct)
                XCTAssertEqual(after.studentAnswer, row.right, name)
                XCTAssertEqual(after.correctAnswer, row.wrong, name)
            }
            // Das Eingabefeld des Kindes nimmt die richtige Antwort und nicht die falsche.
            let field = try task(row.question, read: row.wrong, right: row.right, verdict: "wrong")
            if AnswerCheck.expected(for: field) != nil {
                XCTAssertTrue(AnswerCheck.isRight(row.right, for: field), name)
                XCTAssertFalse(AnswerCheck.isRight(row.wrong, for: field), name)
            }
        }
    }

    /// P6: falsche Antwort, die KI sagt „richtig“. Unbemerkt bleiben nur die zwei genannten.
    func testWrongTicksAreNoticed() throws {
        let missed = try (RechenListe.pruefer + RechenListe.brueche).filter {
            try !checked(task($0.question, read: $0.wrong, right: $0.right, verdict: "correct")).needsCheck
        }
        XCTAssertEqual(missed.map(\.question), ["12:30 − 1:30 =", "x² = 49"])
    }

    // MARK: P1 – Brüche

    func testFractionsKeepAnswerAndSolution() throws {
        for (question, right) in [("2 1/2 · 2 =", "5"), ("1 1/2 + 1/2 =", "2"), ("5 1/2 + 2 1/2 =", "8"), ("3 1/2 − 1/2 =", "3"),
                                  ("3/4 − 1/4 =", "1/2"), ("35 000 : 7 =", "5 000"), ("6 : ½ =", "12"), ("(1/2 + 1/4) · 2 =", "1 1/2")] {
            let fresh = try task(question, read: right, right: right, verdict: "correct")
            XCTAssertEqual(try checked(fresh), fresh, question)
        }
        // „/“ hinter „:“ lässt sich verschieden lesen: nicht gerechnet, offen, nichts behauptet.
        for (question, right) in [("6 : 1/2 =", "12"), ("1/2 : 1/4 =", "2"), ("3/4 : 3/8 =", "2"), ("4 : 1/4 =", "16")] {
            let open = try checked(task(question, read: right, right: right, verdict: "correct"))
            XCTAssertEqual(open.doubt, .unclear, question)
            XCTAssertEqual(open.doubtText, T("open.doubt.unclear"))
            XCTAssertNil(AnswerCheck.expected(for: open), "kein Eingabefeld, das 3 statt 12 annimmt")
            let after = decided(open, correct: true)
            XCTAssertEqual([after.studentAnswer, after.correctAnswer], [right, right])
        }
        let two = try task("6 : 1/2 =", read: "12", right: "12", verdict: "correct", note: "12 oder 17?")
        XCTAssertEqual(ReadingChoice.options(for: two), ["12", "17"])
        XCTAssertEqual(chosen(two, "12").verdict, .correct)
        XCTAssertEqual(chosen(two, "12").correctAnswer, "12")
        XCTAssertEqual(chosen(two, "17").verdict, .wrong)
        XCTAssertEqual(chosen(two, "17").correctAnswer, "12")
    }

    /// Widerspricht die Lösung der KI der Rechnung, steht sie nirgends als richtig da und wird nicht ersetzt.
    func testContradictedSolutionIsNamedNotReplaced() throws {
        let wrong = decided(try checked(task("7 · 8 =", read: "54", right: "54", verdict: "correct")), correct: false)
        XCTAssertEqual(wrong.correctAnswer, "54")
        XCTAssertEqual(wrong.solutionText, T("remark.solution", "54"))
        XCTAssertTrue(sheet(wrong).contains(T("remark.solution", "54")))
        XCTAssertFalse(sheet(wrong).contains(T("sheet.correct", "54")))
        XCTAssertEqual(Solved.answer(wrong), "")
        var analysis = try load("DemoRechnen")
        analysis.tasks = [wrong]
        analysis.practice = []
        XCTAssertEqual(PracticeSheet.items(from: [analysis]).map(\.answer), [""], "keine falsche Lösung auf dem Übungsblatt")
    }

    // MARK: P2 – Text und Zeichen widersprechen sich nicht

    func testReadingInsideASentenceIsReplacedInPlace() throws {
        let open = try task("Diktat", read: "Dort ligt ein Stein.", right: "Dort liegt ein Stein.", verdict: "wrong", note: "'ligt' oder 'liegt'?")
        XCTAssertEqual(ReadingChoice.options(for: open), ["liegt", "ligt"])
        for right in [chosen(open, "liegt"), decided(open, correct: true)] {
            XCTAssertEqual(right.studentAnswer, "Dort liegt ein Stein.")
            XCTAssertEqual(MarginSign.of(right), .right)
            XCTAssertEqual(sheet(right), [T("sheet.answer", "Dort liegt ein Stein.")])
        }
        let wrong = chosen(open, "ligt")
        XCTAssertEqual(wrong.studentAnswer, "Dort ligt ein Stein.")
        XCTAssertEqual(MarginSign.of(wrong), .again)
        // Teil einer Gleichung und Zahl mit Einheit.
        let x = try task("x + 5 = 12", read: "x = 1", right: "x = 7", verdict: "wrong", note: "1 oder 7?")
        XCTAssertEqual(chosen(x, "7").studentAnswer, "x = 7")
        XCTAssertEqual(chosen(x, "7").verdict, .correct)
        let length = try task("Umfang", read: "24 cm", right: "28 cm", verdict: "wrong", note: "24 oder 28?")
        XCTAssertEqual(chosen(length, "28").studentAnswer, "28 cm")
    }

    func testReadingThatCannotBePlacedStaysOpenAndVisible() throws {
        let open = try task("Diktat", read: "das sah das Kind", right: "Ich sah das Kind", verdict: "wrong", note: "das oder dass?")
        let stays = chosen(open, "dass")
        XCTAssertEqual(MarginSign.of(stays), .open, "kein Haken")
        XCTAssertEqual(stays.studentAnswer, "das sah das Kind")
        XCTAssertEqual(stays.remarks, [T("reading.chosen", "dass")])
        XCTAssertTrue(sheet(stays).contains(T("reading.chosen", "dass")))
        XCTAssertNil(ReadingChoice.options(for: stays), "danach entscheidet „richtig“ oder „falsch“")
        XCTAssertTrue(ReadingFlow.staysOpen(stays))
        XCTAssertFalse(ReadingFlow.staysOpen(decided(stays, correct: false)))
        XCTAssertEqual(try JSONDecoder().decode(TaskResult.self, from: JSONEncoder().encode(stays)), stays)
        // Eingesetzt, aber nicht zu beurteilen: ebenso offen.
        let other = try task("Satz", read: "Der Hund rent weg.", right: "Der Hund läuft weg.", verdict: "wrong", note: "rent oder rennt?")
        XCTAssertEqual(chosen(other, "rennt").studentAnswer, "Der Hund rennt weg.")
        XCTAssertTrue(chosen(other, "rennt").needsCheck)
    }

    func testDecisionAgainstTheReadTextIsNoted() throws {
        // B: als richtig bestätigt, gelesen wurde etwas anderes.
        for (question, read, right) in [("5 + __ = 12", "1", "7"), ("x + 5 = 12", "x = 1", "x = 7"), ("Umfang", "24 cm", "28 cm"),
                                        ("Diktat", "Dort ligt ein Stein.", "Dort liegt ein Stein.")] {
            let after = decided(try task(question, read: read, right: right, verdict: "wrong", certainty: "check"), correct: true)
            XCTAssertEqual(after.studentAnswer, read)
            XCTAssertEqual(after.remarks, [T("remark.right")], question)
            XCTAssertEqual(sheet(after), [T("sheet.answer", read), T("remark.right")])
        }
        // C: das Richtige gelesen, auf dem Blatt steht es falsch.
        let text = "Dort liegt ein Stein."
        let wrong = decided(try task("Diktat", read: text, right: text, verdict: "correct", certainty: "check"), correct: false)
        XCTAssertEqual(wrong.remarks, [T("remark.wrong")])
        XCTAssertEqual(Array(sheet(wrong).prefix(2)), [T("sheet.answer", text), T("remark.wrong")])
        // Ohne Widerspruch kein Vermerk; ältere Arbeiten laden ohne die neuen Felder.
        XCTAssertEqual(decided(try task("7 · 8 =", read: "56", right: "56", verdict: "correct", certainty: "check"), correct: true).remarks, [])
        XCTAssertEqual(try task("7 · 8 =", read: "54", right: "56", verdict: "wrong").remarks, [])
    }

    // MARK: P3 – Fehlersammlung

    func testCollectionShowsTextSolutionsOnlyOnTap() throws {
        let review = try XCTUnwrap(try load("DemoText").shownTextReview)
        let card = MistakeCollectionView.textCard(review)
        XCTAssertTrue(card.forChild && card.onlyMistakes)
        XCTAssertTrue(card.versions.isEmpty)
        for (index, item) in review.corrections.enumerated() {
            let hint = card.hint(item, index: index)
            XCTAssertTrue(hint.hasPrefix(item.errorKind.title))
            XCTAssertFalse(review.revealsSolution(hint), hint)
            XCTAssertFalse(hint.contains("went"), hint)
        }
        XCTAssertFalse(String(card.marked.characters).contains("went"))
    }

    // MARK: P4 und P5

    func testReadAnswerIsNeverLost() throws {
        let sum = decided(try checked(task("7 · 8 =", read: "56", right: "56", verdict: "wrong")), correct: false)
        XCTAssertEqual(sum.studentAnswer, "56")
        XCTAssertEqual(sum.remarks, [T("remark.wrong")])
        let rest = try checked(task("17 : 5 =", read: "3,4", right: "3 Rest 2", verdict: "wrong"))
        XCTAssertTrue(rest.needsCheck, "3,4 ist mathematisch richtig")
        for correct in [true, false] {
            XCTAssertEqual(decided(rest, correct: correct).studentAnswer, "3,4")
            XCTAssertEqual(decided(rest, correct: correct).correctAnswer, "3 Rest 2")
        }
    }

    func testRoundedAndEstimatedAnswersStay() throws {
        for (question, answer) in [("7 : 8 =", "0,88"), ("398 + 204 =", "600")] {
            let after = decided(try checked(task(question, read: answer, right: answer, verdict: "correct")), correct: true)
            XCTAssertEqual([after.studentAnswer, after.correctAnswer], [answer, answer])
            XCTAssertEqual(after.verdict, .correct)
        }
        XCTAssertEqual(try checked(task("7 : 8 =", read: "0,88", right: "0,88", verdict: "correct")).doubt, .none, "richtig gerundet")
    }

    // MARK: P6 – Schreibweisen

    func testSumsWithoutPlainEqualsSignAreChecked() throws {
        for question in ["7 · 8", "7 · 8 = __", "7 · 8 = …", "7 · 8 = □", "a) 7 · 8 =", "7•8 =", "Berechne 7 · 8", "7 mal 8", "7 · 8 = 54"] {
            XCTAssertEqual(try checked(task(question, read: "54", right: "56", verdict: "correct")).doubt, .computed, question)
        }
        XCTAssertEqual(try checked(task("1.200 + 300 =", read: "1.400", right: "1.500", verdict: "correct")).doubt, .computed)
        XCTAssertEqual(try checked(task("5 + __ = 12", read: "8", right: "7", verdict: "correct")).doubt, .computed)
        // Nicht nachgerechnet, aber Antwort und Lösung der KI sind verschieden.
        let percent = try checked(task("20 % von 50 =", read: "20", right: "10", verdict: "correct"))
        XCTAssertEqual(percent.doubt, .differs)
        XCTAssertEqual(percent.doubtText, T("open.doubt.differs"))
        // Was nur so aussieht oder dasselbe anders sagt, bleibt in Ruhe.
        for (question, read, right) in [("1914-1918", "Erster Weltkrieg", "Erster Weltkrieg"), ("8:30 + 0:45 =", "9:15", "9:15"),
                                        ("5 + __ = 12", "5 + 7 = 12", "7"), ("Zerlege 14", "8 + 6", "7 + 7"), ("60 min =", "1 h", "60 min"),
                                        ("Lösungen", "3 und 5", "5 und 3"), ("0,5 =", "1/2", "0,5")] {
            XCTAssertEqual(try checked(task(question, read: read, right: right, verdict: "correct")).doubt, .none, question)
        }
    }

    // MARK: P7 bis P9

    func testRepeatedMistakeIsFixedEverywhereInTheSentence() throws {
        var text = try load("DemoText")
        text.practice = []
        text.textReview = TextReview(present: true, language: "", originalText: "Mein hund ist ein guter hund.",
                                     correctedText: "Mein Hund ist ein guter Hund.", improvedText: "",
                                     corrections: [TextCorrection(original: "hund", corrected: "Hund", kind: "spelling", explanation: "", rule: "")],
                                     levelFeedback: "")
        XCTAssertEqual(PracticeSheet.items(from: [text]).map(\.answer), ["Mein Hund ist ein guter Hund."])
    }

    func testSpanishQuestionMarksAreNotPartOfTheReading() throws {
        let before = UserDefaults.standard.string(forKey: AppSprache.key)
        defer { UserDefaults.standard.set(before, forKey: AppSprache.key) }
        UserDefaults.standard.set("es", forKey: AppSprache.key)
        for read in ["124", "144"] {
            XCTAssertEqual(ReadingChoice.options(for: try task("12 × 12 =", read: read, right: "144", verdict: "correct", note: "¿124 o 144?")),
                           ["124", "144"])
        }
    }

    func testPartialPointsAreAThirdChoice() throws {
        let open = try checked(task("Textaufgabe", read: "15", right: "15", verdict: "partly", points: 1))
        XCTAssertTrue(open.needsCheck && open.isPartlyOpen)
        XCTAssertTrue(open.partlyTitle.contains(pointsText(1, 2)))
        var after = open
        after.decidePartly()
        XCTAssertFalse(after.needsCheck)
        XCTAssertEqual(after.verdict, .partly)
        XCTAssertEqual(after.pointsAwarded, 1)
        XCTAssertFalse(try checked(task("7 · 8 =", read: "56", right: "56", verdict: "wrong")).isPartlyOpen)
    }
}
