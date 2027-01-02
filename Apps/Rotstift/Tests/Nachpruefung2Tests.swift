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
            // Richtig und als richtig gewertet: bleibt unangetastet, auch bei „6 : 1/2“.
            let fresh = try task(row.question, read: row.right, right: row.right, verdict: "correct")
            let good = try checked(fresh)
            XCTAssertEqual(good, fresh, name)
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

    /// P6: falsche Antwort, die KI sagt „richtig“. Unbemerkt bleiben nur die zwei letzten; die fünf davor sind richtig gerundet,
    /// nur gröber als die Lösung (Q2: zulassen).
    func testWrongTicksAreNoticed() throws {
        let missed = try (RechenListe.pruefer + RechenListe.brueche).filter {
            try !checked(task($0.question, read: $0.wrong, right: $0.right, verdict: "correct")).needsCheck
        }
        XCTAssertEqual(missed.map(\.question), ["5 : 6 =", "10 : 6 =", "2 : 3 =", "1 : 3 =", "11 : 12 =", "12:30 − 1:30 =", "x² = 49"])
    }

    // MARK: P1 – Brüche

    func testFractionsKeepAnswerAndSolution() throws {
        for (question, right) in [("2 1/2 · 2 =", "5"), ("1 1/2 + 1/2 =", "2"), ("5 1/2 + 2 1/2 =", "8"), ("3 1/2 − 1/2 =", "3"),
                                  ("3/4 − 1/4 =", "1/2"), ("35 000 : 7 =", "5 000"), ("6 : ½ =", "12"), ("(1/2 + 1/4) · 2 =", "1 1/2")] {
            let fresh = try task(question, read: right, right: right, verdict: "correct")
            XCTAssertEqual(try checked(fresh), fresh, question)
        }
        let two = try task("6 : 1/2 =", read: "12", right: "12", verdict: "correct", note: "12 oder 17?")
        XCTAssertEqual(ReadingChoice.options(for: two), ["12", "17"])
        XCTAssertEqual(chosen(two, "12").verdict, .correct)
        XCTAssertEqual(chosen(two, "12").correctAnswer, "12")
        XCTAssertEqual(chosen(two, "17").verdict, .wrong)
        XCTAssertEqual(chosen(two, "17").correctAnswer, "12")
    }

    /// „6 : 1/2“ hat eine übliche Lesart (12) und eine andere (6 : 1 : 2 = 3): alle Aufgaben beider Listen, bei denen das so ist.
    func testUsualReadingOfFractionsCounts() throws {
        let others = [
            "1/2 : 1/4 =": "1/8", "3/4 : 1/2 =": "3/8", "3/4 : 3/8 =": "1/32", "6 : 1/2 =": "3", "4 : 1/4 =": "1", "1 : 1/2 =": "1/2",
            "2 : 2/5 =": "1/5", "10 : 2/5 =": "1", "1/2 : 1/8 =": "1/16", "4/5 : 2/5 =": "2/25", "9/10 : 3/10 =": "3/100", "8 : 4/5 =": "2/5",
            "6 : 1/3 =": "2", "2/3 : 1/6 =": "1/9", "12 / 3/4 =": "1"
        ]
        let rows = (RechenListe.pruefer + RechenListe.brueche).filter { SumTask($0.question, answer: "")?.hasOneReading == false }
        XCTAssertEqual(Set(rows.map(\.question)), Set(others.keys))
        for row in rows {
            let other = try XCTUnwrap(others[row.question])
            let name = row.question
            func doubt(_ read: String, _ right: String, _ verdict: String) throws -> TaskResult.Doubt {
                try checked(task(row.question, read: read, right: right, verdict: verdict)).doubt
            }
            // Richtig: einig bleibt unangetastet, ein Kreuz wird offen.
            XCTAssertEqual(try doubt(row.right, row.right, "correct"), .none, name)
            XCTAssertEqual(try doubt(row.right, row.right, "wrong"), .computed, name)
            // Falsch in jeder Lesart: Haken wird offen, Kreuz bleibt.
            XCTAssertEqual(try doubt("99", row.right, "correct"), .computed, name)
            XCTAssertEqual(try doubt("99", row.right, "wrong"), .none, name)
            // Nur in der anderen Lesart richtig: offen, egal wie die KI urteilt.
            for (read, right) in [(other, row.right), (row.right, other), (other, other)] {
                for verdict in ["correct", "wrong"] { XCTAssertEqual(try doubt(read, right, verdict), .unclear, "\(name) \(read) \(right)") }
            }
            // Entschieden: nichts wird ersetzt, kein Eingabefeld, das nur eine Lesart annimmt.
            let after = decided(try checked(task(row.question, read: row.right, right: other, verdict: "wrong")), correct: true)
            XCTAssertEqual([after.studentAnswer, after.correctAnswer], [row.right, other], name)
            XCTAssertNil(AnswerCheck.expected(for: try task(row.question, read: other, right: row.right, verdict: "wrong")), name)
        }
        // Ohne übliche Lesart bleibt die Aufgabe offen.
        XCTAssertEqual(try checked(task("8 : 4 / 2 =", read: "1", right: "1", verdict: "correct")).doubtText, T("open.doubt.unclear"))
    }

    /// Größen und Prozent, wo es eindeutig ist: Eine falsche Lösung der KI ergibt kein Kreuz an einer richtigen Antwort.
    func testSimpleUnitsAndPercentAreChecked() throws {
        for (question, right, wrong) in [
            ("3 m =", "300 cm", "30 cm"), ("3 m = __ cm", "300", "30"), ("1,5 kg =", "1500 g", "150 g"), ("60 min =", "1 h", "6 h"),
            ("3 m + 45 cm =", "345 cm", "48 cm"), ("3 € + 2,50 € =", "5,50 €", "5 €"), ("250 ml · 4 =", "1 l", "10 l"),
            ("2 h 15 min + 50 min =", "3 h 5 min", "2 h 50 min"), ("20 % von 50 =", "10", "20"), ("20 % von 50", "10", "20"),
            ("10 % von 45 € =", "4,50 €", "45 €"), ("50% · 80 =", "40", "4000"), ("1/4 =", "25 %", "4 %"), ("12 : 48 =", "25 %", "4 %"),
            ("1 : 3 =", "33 %", "30 %"), ("100 min =", "1,67 h", "1,4 h")
        ] {
            let fresh = try task(question, read: right, right: right, verdict: "correct")
            XCTAssertEqual(try checked(fresh), fresh, question)
            XCTAssertEqual(try checked(task(question, read: right, right: wrong, verdict: "wrong")).doubt, .computed, question)
            XCTAssertEqual(try checked(task(question, read: wrong, right: right, verdict: "correct")).doubt, .computed, question)
        }
        // Nicht eindeutig: nichts behauptet.
        for (question, right, wrong) in [("7 cm · 4 cm =", "28 cm²", "22 cm²"), ("80 − 25 % =", "60", "55"), ("8:30 + 0:45 =", "9:15", "8:75"),
                                         ("3 m + 5 kg =", "8", "9"), ("3 m =", "3", "4")] {
            XCTAssertEqual(try checked(task(question, read: right, right: wrong, verdict: "wrong")).doubt, .none, question)
        }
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
        let percent = try checked(task("200 + 10% =", read: "210", right: "220", verdict: "correct"))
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

    // MARK: Nachprüfung nach Lauf 2 (Q1 bis Q6)

    /// Q1: Gefragt war eine Form, nur sie fehlt: Das „falsch“ der KI bleibt, mit dem Grund.
    func testMissingFormKeepsTheVerdictAndSaysWhy() throws {
        let cases: [(String, String, String, RequiredForm)] = [
            ("Kürze 12/18", "6/9", "2/3", .reduced), ("Simplify 6/8", "6/8", "3/4", .reduced), ("Simplifie 6/8", "6/8", "3/4", .reduced),
            ("Skróć ułamek 6/8", "6/8", "3/4", .reduced), ("Kürze 6/8", "0,75", "3/4", .reduced),
            ("Berechne und kürze: 1/4 + 1/4 =", "2/4", "1/2", .reduced),
            ("Schreibe als Dezimalzahl: 3/4", "3/4", "0,75", .decimal), ("Write 3/4 as a decimal", "3/4", "0.75", .decimal),
            ("Escribe 3/4 como número decimal", "3/4", "0,75", .decimal), ("Schrijf 3/4 als een kommagetal", "3/4", "0,75", .decimal),
            ("Schreibe als gemischte Zahl: 7/2", "3,5", "3 1/2", .mixed), ("Write 7/2 as a mixed number", "7/2", "3 1/2", .mixed),
            ("Schreibe die Dezimalzahl als Bruch: 0,5", "0,5", "1/2", .fraction),
            ("Gib 3 m in cm an", "3 m", "300 cm", .unit("cm")), ("3 m = __ cm", "3 m", "300 cm", .unit("cm"))
        ]
        for (question, read, right, form) in cases {
            let fresh = try task(question, read: read, right: right, verdict: "wrong")
            let shown = try checked(fresh)
            XCTAssertEqual(shown, fresh, question)
            XCTAssertEqual(MarginSign.of(shown), .again, question)
            XCTAssertEqual(shown.remarks, [form.note], question)
            XCTAssertTrue(sheet(shown).contains(form.note), question)
            // Auch von Hand als falsch gewertet nur der Grund, nie „stimmt nicht“.
            let unsure = try task(question, read: read, right: right, verdict: "wrong", certainty: "check")
            XCTAssertEqual(decided(unsure, correct: false).remarks, [form.note], question)
            XCTAssertEqual(decided(unsure, correct: true).remarks, [T("remark.right")], question)
            // In der verlangten Form ist es ein Zweifel wie immer.
            XCTAssertTrue(try checked(task(question, read: right, right: right, verdict: "wrong")).needsCheck, question)
        }
    }

    /// Q1: Keine Form genannt: Rückfrage, mit neutralem Text.
    func testSameValueInAnotherWritingAsksNeutrally() throws {
        for (question, read, right) in [("2/8 + 4/8 =", "6/8", "3/4"), ("Welcher Teil ist gefärbt?", "2/4", "1/2"), ("17 : 5 =", "3,4", "3 Rest 2")] {
            let open = try checked(task(question, read: read, right: right, verdict: "wrong"))
            XCTAssertEqual(open.doubt, .sameValue, question)
            XCTAssertEqual(open.doubtText, T("open.doubt.sameValue"))
            XCTAssertEqual(decided(open, correct: false).remarks, [T("remark.wrong")])
        }
        XCTAssertEqual(try checked(task("Die Hälfte von 5", read: "2,5", right: "2.5", verdict: "wrong")).doubt, .same)
        XCTAssertEqual(try checked(task("Ergebnis", read: "56", right: "56", verdict: "wrong")).doubt, .same)
        XCTAssertEqual(RequiredForm.all(in: "Die kürzeste Strecke in der Zeichnung"), [])
        XCTAssertEqual(RequiredForm.all(in: "Miss in Minuten"), [.unit("min")])
    }

    /// Q2: Zwei zulässige Zahlen werden nicht beanstandet.
    func testRoundedMeasuredAndExampleAnswersAreLeftAlone() throws {
        for (question, read, right) in [("2 : 3 =", "0,67", "2/3"), ("Anteil", "67 %", "66,7 %"), ("Miss die Strecke", "4,9 cm", "5 cm"),
                                        ("Kreisumfang", "18,84 cm", "18,85 cm"), ("Nenne eine gerade Zahl", "8", "4")] {
            XCTAssertEqual(try checked(task(question, read: read, right: right, verdict: "correct")).doubt, .none, question)
        }
        for (question, read, right) in [("Miss die Strecke", "4 cm", "5 cm"), ("Preis", "4,99 €", "5 €"), ("Anteil", "60 %", "66,7 %"),
                                        ("Ergebnis", "0,68", "0,67"), ("3/8 =", "0,38", "0,375")] {
            XCTAssertTrue(try checked(task(question, read: read, right: right, verdict: "correct")).needsCheck, question)
        }
    }

    /// Q4
    func testClockWithPointAndNumbersAreLeftAlone() throws {
        for (question, answer) in [("8.30 + 0.45 =", "9.15"), ("23 h 30 min + 45 min =", "0 h 15 min"), ("3: 7 · 8 =", "56")] {
            XCTAssertEqual(try checked(task(question, read: answer, right: answer, verdict: "correct")).doubt, .none, question)
        }
        XCTAssertEqual(try checked(task("7 : 2 =", read: "3", right: "3", verdict: "correct")).doubt, .computed)
        XCTAssertEqual(try checked(task("3: 7 · 8 =", read: "54", right: "56", verdict: "correct")).doubt, .computed)
        XCTAssertEqual(try checked(task("8.30 + 0.45 =", read: "8.75", right: "8.75", verdict: "correct")).doubt, .none)
    }

    /// Q5
    func testSingleDigitInsideANumberCanBeChosen() throws {
        let open = try task("Umfang", read: "24 cm", right: "28 cm", verdict: "wrong", note: "4 oder 8?")
        XCTAssertEqual(ReadingChoice.options(for: open), ["4", "8"])
        XCTAssertEqual(chosen(open, "8").studentAnswer, "28 cm")
        XCTAssertEqual(chosen(open, "8").verdict, .correct)
        XCTAssertEqual(chosen(open, "4").verdict, .wrong)
        // Die Rückfrage nennt die ganze Antwort; selbst eingetippt zählt sie ganz, nicht nur als Ziffer.
        XCTAssertEqual(ReadingChoice.read(for: open), "24 cm")
        XCTAssertEqual(chosen(open, "28 cm").studentAnswer, "28 cm")
        XCTAssertEqual(chosen(open, "24 cm").studentAnswer, "24 cm")
        XCTAssertNil(ReadingChoice.options(for: try task("Umfang", read: "244 cm", right: "284 cm", verdict: "wrong", note: "4 oder 8?")))
        XCTAssertNil(ReadingChoice.options(for: try task("Umfang", read: "17 cm", right: "11 cm", verdict: "wrong", note: "7 oder 1?")))
    }

    // MARK: R1 bis R5

    /// R1: Ein vergessener Rest bekommt nie still einen Haken.
    func testForgottenRemainderIsAsked() throws {
        for (question, read, right) in [("50 : 6 =", "8", "8"), ("17 : 5 =", "3", "3"), ("10 : 3 =", "3", "3"), ("50 : 6 =", "8", "8 Rest 2"),
                                        ("Rechne mit Rest: 50 : 6 =", "8", "8 Rest 2"), ("Rechne mit Rest: 50 : 6 =", "8", "8"),
                                        ("Divide with remainder: 50 ÷ 6 =", "8", "8 R 2"), ("Calcule avec reste : 50 : 6 =", "8", "8 reste 2"),
                                        ("50 Bonbons für 6 Kinder", "8", "8 Rest 2"), ("Rechne mit Rest: 17 : 5 =", "3,4", "3 Rest 2")] {
            XCTAssertTrue(try checked(task(question, read: read, right: right, verdict: "correct")).needsCheck, question + " " + read)
        }
        for (question, read, right) in [("50 : 6 ≈", "8", "8"), ("Rechne ungefähr: 50 : 6", "8", "8"), ("50 : 6 =", "8 Rest 2", "8 R 2"),
                                        ("Rechne mit Rest: 48 : 6 =", "8", "8 Rest 0"), ("Rechne mit Rest: 50 : 6 =", "8 Rest 2", "8 Rest 2"), ("17 : 5 =", "3,4", "3 Rest 2"),
                                        ("80 : 9 =", "8,89", "8 Rest 8"), ("80 : 9 ≈", "9", "8,9"), ("24:6", "4", "4")] {
            XCTAssertEqual(try checked(task(question, read: read, right: right, verdict: "correct")).doubt, .none, question)
        }
        for (question, read, right) in [("24:5", "4", "4"), ("50 : 6 =", "8 R", "8 Rest 2"), ("80 : 9 ≈", "50", "8,9"), ("22 : 7 ≈", "3,41", "3,14"), ("398 + 203 ≈", "660", "600")] {
            XCTAssertTrue(try checked(task(question, read: read, right: right, verdict: "correct")).needsCheck, question)
        }
    }

    /// R2 bis R4: Spielraum nur, wo er hingehört.
    func testToleranceNeedsAReason() throws {
        for (question, read, right) in [("Runde auf zwei Stellen: 2 : 3", "0,7", "0,67"), ("Runde 3,14159 auf zwei Stellen", "3,1", "3,14"), ("Ergebnis", "5,6", "5,64"),
                                        ("2 : 3 = (auf Hundertstel)", "0,7", "0,67"), ("Round 2/3 to two decimal places", "0.7", "0.67"),
                                        ("Wie weit fährt der Zug?", "98 km", "100 km"), ("Umfang des Rechtecks", "82 cm", "80 cm"), ("Wie viel Wasser?", "40 l", "41 l"),
                                        ("Where do the trains meet?", "98 km", "100 km"), ("Umfang des Kreises", "19,2 cm", "18,85 cm"),
                                        ("Finde einen gemeinsamen Nenner von 1/4 und 1/6", "10", "12"), ("Find a number that is half of 18", "8", "9"),
                                        ("Nenne die gerade Zahl zwischen 5 und 7", "8", "6"),
                                        ("Miss den Winkel", "40°", "45°"), ("Berechne den Winkel", "44°", "45°"), ("Fläche des Rechtecks", "27 cm²", "28 cm²"),
                                        ("Nenne das kleinste Vielfache von 7", "14", "7")] {
            XCTAssertTrue(try checked(task(question, read: read, right: right, verdict: "correct")).needsCheck, question)
        }
        for (question, read, right) in [("a) Miss die Strecke", "4,9 cm", "5 cm"), ("Zeichne und miss", "7,1 cm", "7 cm"), ("Umfang des Kreises", "18,84 cm", "18,85 cm"),
                                        ("Name an even number", "8", "4"), ("Nenne ein Beispiel für eine Primzahl", "7", "3"), ("Nomme un nombre pair", "8", "4"),
                                        ("2 : 3 =", "0,7", "0,67"), ("Anteil", "0,33", "1/3"),
                                        ("Nenne ein Vielfaches von 7", "21", "14"), ("Nenne einen Teiler von 12", "4", "3"), ("Nenne eine Zahl größer als 50", "60", "51"),
                                        ("Name a multiple of 7", "21", "14"), ("Bitte miss die Strecke", "4,9 cm", "5 cm"), ("Wie lang ist die Strecke? Miss nach", "4,9 cm", "5 cm"),
                                        ("Miss den Winkel", "44°", "45°"), ("Fläche des Kreises", "78,5 cm²", "78,54 cm²")] {
            XCTAssertEqual(try checked(task(question, read: read, right: right, verdict: "correct")).doubt, .none, question)
        }
    }

    /// R5: Ausgeschriebene Einheiten, Prozent, „Vereinfache“, unechter Bruch; ohne verlangte Einheit eine Rückfrage.
    func testMoreRequiredForms() throws {
        let cases: [(String, String, String, RequiredForm)] = [
            ("Gib in Metern an", "250 cm", "2,5 m", .unit("m")), ("Schreibe in Minuten", "2 h", "120 min", .unit("min")), ("Rechne um in Euro", "350 ct", "3,50 €", .unit("€")),
            ("Wie viele Minuten sind 2 h?", "2 h", "120 min", .unit("min")), ("Write in metres", "250 cm", "2.5 m", .unit("m")), ("Podaj w metrach", "250 cm", "2,5 m", .unit("m")),
            ("Schreibe in Prozent: 1/2", "0,5", "50 %", .percent), ("Écris en pourcentage", "1/2", "50 %", .percent),
            ("Vereinfache 6/8", "6/8", "3/4", .reduced), ("Schreibe als unechten Bruch: 3 1/2", "3 1/2", "7/2", .improper), ("Dezimalzahl: 1/2", "1/2", "0,5", .decimal)
        ]
        for (question, read, right, form) in cases {
            let shown = try checked(task(question, read: read, right: right, verdict: "wrong"))
            XCTAssertFalse(shown.needsCheck, question)
            XCTAssertEqual(shown.remarks, [form.note], question)
            XCTAssertEqual(try checked(task(question, read: right, right: right, verdict: "correct")).doubt, .none, question)
        }
        XCTAssertEqual(try checked(task("Länge", read: "2 m", right: "200 cm", verdict: "wrong")).doubt, .sameValue)
        XCTAssertEqual(try checked(task("Länge", read: "2 m", right: "20 cm", verdict: "wrong")).doubt, .none)
    }

    /// Hochzahl, Pfund, „por“ und eine Teilung ohne „=“, die aufgeht.
    func testMoreWaysToWriteASum() throws {
        for (question, right, wrong) in [("7² =", "49", "14"), ("2 · 3² =", "18", "36"), ("2³ + 1 =", "9", "7"), ("£5.20 + £3 =", "£8.20", "£8"), ("$12 · 3 =", "$36", "$35"),
                                         ("7 por 8 =", "56", "54"), ("24:6", "4", "3")] {
            for verdict in ["correct", "wrong"] {
                // Antwort und Lösung mit demselben Fehler; richtige Antwort als falsch gewertet.
                XCTAssertEqual(try checked(task(question, read: wrong, right: wrong, verdict: verdict)).doubt, .computed, question)
            }
            XCTAssertEqual(try checked(task(question, read: right, right: right, verdict: "correct")).doubt, .none, question)
        }
        for question in ["(3 + 4)² =", "10:30", "5 cm² ="] {
            XCTAssertEqual(try checked(task(question, read: "1", right: "1", verdict: "correct")).doubt, .none, question)
        }
    }

    /// Q6: Der Satz unter dem Lösungsweg in jeder Sprache.
    func testWayNamesThatTheAppCanBeWrong() throws {
        for language in AppSprache.supported {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: language))
            let texts = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
            XCTAssertFalse((texts["child.way.doubt"] ?? "").isEmpty, language)
        }
    }
}
