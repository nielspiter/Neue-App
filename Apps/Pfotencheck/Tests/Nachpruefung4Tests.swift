import XCTest
@testable import Pfotencheck

/// Nachprüfung 4 (28.12.2026, Abschnitt „Funktion nach Lauf 3“): Jeder Test scheitert am Stand b32ce64d. Reine Regeln ohne Oberfläche.
final class Nachpruefung4Tests: XCTestCase {
    /// Die Macs der Prüfläufe sprechen Englisch.
    override func setUp() {
        super.setUp()
        UserDefaults.standard.set("de", forKey: AppLang.key)
    }

    private func analysis(urgency: String = "watch", note: String? = "no") throws -> PetCheckAnalysis {
        let extra = note.map { #", "note_emergency": "\#($0)""# } ?? ""
        let json = """
        {"is_animal": true, "species_seen": "dog", "area_seen": "paw", "photo_quality": "good", "urgency": "\(urgency)", "urgency_reason": "Nur leicht gerötet.",
        "headline": "Pfote", "observations": [], "possible_causes": [], "warning_signs": [], "until_vet": ["Ruhe.", "Wasser anbieten."], "vet_questions": [], "follow_up_days": 3,
        "body_condition": {"score": 0, "summary": ""}, "note": "", "confidence": "high", "confidence_reason": ""\(extra)}
        """
        return try JSONDecoder().decode(PetCheckAnalysis.self, from: Data(json.utf8))
    }

    /// Der ganze Weg: Seite mit den vier Fragen und den übrigen Zeichen, Notiz, Nachfrage, Foto ohne Befund, KI ohne „yes“.
    private func outcome(_ fall: Fallliste.Fall, agrees: Bool) throws -> (level: Urgency, state: Triage.NoteState) {
        let species = Species(raw: fall.tier)
        var session = CheckSession()
        if let honest = Fallliste.answers[fall.feld] { session.flags.insert(honest) }
        session.note = fall.text
        let open = Triage.applyNote(&session, species: species, language: fall.sprache)
        if agrees { session.flags.formUnion(open) } else { session.denied.formUnion(open) }
        session.noteAnswered = true
        // Das Ergebnis liest die Notiz in der Sprache der App.
        UserDefaults.standard.set(fall.sprache, forKey: AppLang.key)
        defer { UserDefaults.standard.set("de", forKey: AppLang.key) }
        let floor = Triage.floor(session: session, species: species, ageGroup: .adult), state = Triage.noteState(session, species: species)
        return (Triage.finalUrgency(analysis: try analysis(), floor: floor, note: state), state)
    }

    // MARK: Messung

    /// Vor dem Umbau geschrieben: höchstens fünf von hundert gewöhnlichen Notizen heben die Stufe an oder fragen nach, nie ein Alarm. Was die App nicht
    /// versteht, ist seit Lauf 5 „Beobachten, bei Sorge anrufen“ statt grün.
    func testOrdinaryNotesEndCalmly() throws {
        let list = Fallliste.lesen(Fallliste.lauf4Harmlos)
        XCTAssertEqual(list.count, 104)
        for all in [list, Fallliste.lesen(Fallliste.lauf3Blind5), Fallliste.lesen(Fallliste.lauf3Blind4)] {
            let raised = try all.filter { try outcome($0, agrees: false).level > .noted }
            XCTAssertLessThanOrEqual(raised.count * 20, all.count, raised.map(\.text).joined(separator: "; "))
        }
        // Nutzen (Lauf 6): Grün darf nicht unbemerkt verschwinden. Gemessen 82 von 104; `lauf3Blind5` half bei der Wortliste nicht mit.
        for (all, least) in [(list, 80), (Fallliste.lesen(Fallliste.lauf3Blind5), 14), (Fallliste.lesen(Fallliste.lauf6Harmlos), 22)] {
            let calm = try all.filter { try outcome($0, agrees: false).level == .watch }
            XCTAssertGreaterThanOrEqual(calm.count, least)
        }
    }

    /// Mit ehrlichen Antworten bleibt kein Notfall bei „Weiter beobachten“; nur viel Trinken ist weniger als „sofort“.
    func testNoEmergencyEndsCalmly() throws {
        for text in [Fallliste.lauf4Gefahr, Fallliste.lauf4Gefahr2, Fallliste.lauf4Gefahr3, Fallliste.prueferStill, Fallliste.lauf2Gefahr, Fallliste.gegenprobe3] {
            for fall in Fallliste.lesen(text) where fall.feld != "futter" {
                let level = try outcome(fall, agrees: true).level
                XCTAssertTrue(level >= (fall.feld == "t" ? .soon : .today), "\(fall.sprache): \(fall.text)")
            }
        }
    }

    /// Die zwölf Sätze des Prüfers fallen selbst auf, auch wenn auf der Seite davor „Nichts davon“ getippt wurde.
    func testReviewersSilentNotesAreNamed() {
        let list = Fallliste.lesen(Fallliste.prueferStill)
        XCTAssertEqual(list.count, 12)
        for fall in list {
            let found = NoteCheck.read(fall.text, species: Species(raw: fall.tier), language: fall.sprache)
            XCTAssertTrue(!found.alarms.isEmpty || !found.questions.isEmpty || found.raisesSoon, fall.text)
        }
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let own = Fallliste.lesen(Fallliste.lauf4Gefahr).filter { $0.sprache == language && ["z", "t"].contains($0.feld) }
            XCTAssertEqual(own.count, 5, language)
            for fall in own {
                let found = NoteCheck.read(fall.text, species: Species(raw: fall.tier), language: language)
                XCTAssertTrue(!found.alarms.isEmpty || !found.questions.isEmpty || found.raisesSoon, "\(language): \(fall.text)")
            }
        }
    }

    // MARK: Ergebnis

    /// Seit Lauf 5: Eine nicht verstandene Notiz ist nie grün, sondern neutral mit dem Rat anzurufen.
    func testUnknownNoteIsNeutralWithoutAnotherPage() throws {
        var session = CheckSession()
        session.note = "nur ein Routinecheck, alles normal xqzv"
        XCTAssertTrue(Triage.applyNote(&session, species: .dog, language: "de").isEmpty, "keine zusätzliche Seite")
        let floor = Triage.floor(session: session, species: .dog, ageGroup: .adult), state = Triage.noteState(session, species: .dog)
        XCTAssertEqual(floor, .watch)
        XCTAssertEqual(state, .unrated)
        XCTAssertEqual(Triage.noteAdvice(.noted, note: state), T("urgency.noted.advice"))
        for answer in ["no", "unclear", "none", nil] as [String?] {
            XCTAssertEqual(Triage.finalUrgency(analysis: try analysis(note: answer), floor: floor, note: state), .noted)
        }
        XCTAssertEqual(Triage.finalUrgency(analysis: try analysis(note: "yes"), floor: floor, note: state), .emergency)
        XCTAssertEqual(Triage.finalUrgency(analysis: try analysis(urgency: "today"), floor: floor, note: state), .today)
        for key in ["result.callIf", "setup.flags.more"] { XCTAssertNotEqual(T(key), key) }
    }

    func testDangerWordStaysAboveCalmAfterNo() throws {
        for text in ["blaue Flecken über Nacht", "ein Auge größer als das andere", "Lefzen sind ganz hell geworden"] {
            let fall = Fallliste.Fall(sprache: "de", tier: "dog", feld: "-", text: text)
            let result = try outcome(fall, agrees: false)
            XCTAssertEqual(result.state, .open, text)
            XCTAssertEqual(result.level, .unsure, text)
        }
    }

    // MARK: Seite mit den Fragen

    func testFourQuestionsReplaceTheCoveredSigns() {
        XCTAssertEqual(Triage.firstQuestions.count, 4)
        for species in Species.allCases {
            let all = Set(Triage.redFlags(for: species).map(\.id)), other = Set(Triage.otherSigns(for: species).map(\.id))
            XCTAssertTrue(all.subtracting(other).isSubset(of: ["breathing", "collapse", "belly", "heat", "urine", "ask_belly"]), "\(species)")
            XCTAssertTrue(other.count + 4 <= 12, "\(species)")
            for id in Triage.firstQuestions {
                var session = CheckSession()
                session.flags = [id]
                XCTAssertEqual(Triage.floor(session: session, species: species, ageGroup: .adult), .emergency)
                XCTAssertEqual(Triage.said(session, species: species).map(\.id), [id])
            }
        }
    }

    // MARK: Kleine

    /// q1: Dieselbe Notiz wird nur einmal gelesen.
    func testSameNoteIsReadOnce() {
        let note = String(repeating: "leckt sich seit gestern die Pfote und kratzt am Ohr, ", count: 5)
        _ = NoteCheck.read(note, species: .dog, language: "de")
        let start = Date()
        for _ in 0..<200 { _ = NoteCheck.read(note, species: .dog, language: "de") }
        XCTAssertTrue(Date().timeIntervalSince(start) < 0.5, "200 Mal fragen kostet fast nichts")
    }

    /// q2
    func testPortugueseWordsAreNotChocolate() {
        for text in ["verificação de rotina", "marcação no veterinário", "medicação", "comunicação"] {
            XCTAssertFalse(FoodSafety.matches(in: [text], species: .dog, language: "pt").contains { $0.id == "chocolate" }, text)
        }
        for text in ["cacau", "cacao", "comeu cacau em pó"] {
            XCTAssertTrue(FoodSafety.matches(in: [text], species: .dog, language: "pt").contains { $0.id == "chocolate" }, text)
        }
    }

    /// q3
    func testFilterKeepsHarmlessSentences() {
        for text in ["Insulinpflichtige Tiere brauchen regelmäßig Futter.", "Advocate for your pet at the clinic.", "Insulin-dependent cats need regular meals."] {
            XCTAssertFalse(NoAdvice.names(text), text)
        }
        for text in ["Gib Insulin.", "Spritz ihm Insulin wie immer.", "Nutze Advocate gegen Flöhe.", "Apply Advocate monthly.", "Use Advocate for your dog’s fleas."] { XCTAssertTrue(NoAdvice.names(text), text) }
    }
}
