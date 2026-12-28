import XCTest
@testable import Pfotencheck

/// Nachprüfung 3 (28.12.2026, Abschnitt „Funktion nach Lauf 2“): Jeder Test scheitert am Stand ee3c8c00. Reine Regeln ohne Oberfläche.
final class Nachpruefung3Tests: XCTestCase {
    /// Die Macs der Prüfläufe sprechen Englisch.
    override func setUp() {
        super.setUp()
        UserDefaults.standard.set("de", forKey: AppLang.key)
    }

    private let day: TimeInterval = 86_400

    private func analysis(urgency: String = "watch", note: String?, confidence: String = "high") throws -> PetCheckAnalysis {
        let extra = note.map { #", "note_emergency": "\#($0)""# } ?? ""
        let json = """
        {"is_animal": true, "species_seen": "dog", "area_seen": "paw", "photo_quality": "good", "urgency": "\(urgency)", "urgency_reason": "",
        "headline": "Pfote", "observations": [], "possible_causes": [], "warning_signs": [], "until_vet": ["Ruhe.", "Wasser anbieten."], "vet_questions": [], "follow_up_days": 3,
        "body_condition": {"score": 0, "summary": ""}, "note": "", "confidence": "\(confidence)", "confidence_reason": ""\(extra)}
        """
        return try JSONDecoder().decode(PetCheckAnalysis.self, from: Data(json.utf8))
    }

    private func reading(_ fall: Fallliste.Fall) -> NoteCheck.Reading {
        NoteCheck.read(fall.text, species: Species(raw: fall.tier), language: fall.sprache)
    }

    /// Ergebnis, wenn die Fragen ehrlich beantwortet werden: ein Buchstabe = Ja auf die passende Frage, `-` = keine davon trifft zu.
    private func outcome(_ fall: Fallliste.Fall) throws -> Urgency {
        let species = Species(raw: fall.tier)
        var session = CheckSession()
        session.note = fall.text
        let open = Triage.applyNote(&session, species: species, language: fall.sprache)
        // Was die Notiz selbst nahelegt, steht als eigene Frage da und trifft dann zu.
        session.flags.formUnion(open)
        if let honest = Fallliste.answers[fall.feld] { session.flags.insert(honest) }
        session.noteAnswered = true
        let floor = Triage.floor(session: session, species: species, ageGroup: .adult)
        return Triage.finalUrgency(analysis: try analysis(note: "no"), floor: floor, note: Triage.noteState(session, species: species))
    }

    // MARK: P1, die KI hebt nur an

    func testAnswerOfTheAIOnlyRaises() throws {
        for level in ["watch", "soon", "today", "emergency"] {
            for floor in Urgency.allCases {
                for state in [Triage.NoteState.none, .calm, .unrated, .open] {
                    let without = Triage.finalUrgency(analysis: try analysis(urgency: level, note: nil), floor: floor, note: state)
                    for answer in ["no", "unclear", "none", "yes"] {
                        XCTAssertTrue(Triage.finalUrgency(analysis: try analysis(urgency: level, note: answer), floor: floor, note: state) >= without, "\(level) \(floor) \(answer)")
                    }
                }
            }
        }
    }

    func testOpenNoteHasItsOwnNeutralHeading() throws {
        var session = CheckSession()
        session.note = "blutet an der Pfote"
        session.noteAnswered = true
        let level = Triage.finalUrgency(analysis: try analysis(note: "no"), floor: Triage.floor(session: session, species: .dog, ageGroup: .adult), note: Triage.noteState(session, species: .dog))
        XCTAssertEqual(level, .unsure)
        XCTAssertTrue(level > .watch)
        XCTAssertTrue(level < .soon, "nicht jede unklare Notiz schickt zum Tierarzt")
        XCTAssertEqual(Triage.finalUrgency(analysis: try analysis(urgency: "soon", note: "no"), floor: .watch, note: .open), .soon)
        for key in ["urgency.unsure", "urgency.unsure.short", "urgency.noted.advice"] { XCTAssertNotEqual(T(key), key) }
        XCTAssertNotEqual(T("urgency.unsure"), T("urgency.watch"))
    }

    // MARK: P1 und P2, Fragen und Zeichen

    /// Elf Sätze des Prüfers und 80 eigene: Mit ehrlichen Antworten heißt es überall mindestens „heute“.
    func testHonestAnswersReachTheVet() throws {
        let list = Fallliste.lesen(Fallliste.lauf3Gefahr)
        XCTAssertEqual(list.count, 80)
        for fall in list + Fallliste.lesen(Fallliste.prueferFragen) {
            XCTAssertTrue(try outcome(fall) >= .today, "\(fall.sprache): \(fall.text)")
        }
    }

    func testFixedQuestionsRepeatNothing() {
        XCTAssertEqual(Triage.firstQuestions, ["ask_breath", "ask_worse", "ask_event", "ask_belly"])
        for species in Species.allCases {
            let listed = Set(Triage.otherSigns(for: species).map(\.id))
            XCTAssertTrue(listed.isDisjoint(with: Triage.firstQuestions))
            XCTAssertTrue(listed.isDisjoint(with: ["breathing", "collapse", "belly", "heat", "urine"]), "steckt schon in den vier Fragen")
        }
        for id in Triage.firstQuestions {
            XCTAssertNotEqual(T("flag.\(id)"), "flag.\(id)")
        }
    }

    /// Von den vor dem Umbau geschriebenen Notizen fragt die App höchstens bei jeder vierten nach, in jeder Sprache, und schlägt nie Alarm.
    func testOrdinaryNotesAreRarelyQuestioned() {
        let list = Fallliste.lesen(Fallliste.lauf3Harmlos)
        XCTAssertEqual(list.count, 80)
        for language in Set(list.map(\.sprache)) {
            let own = list.filter { $0.sprache == language }
            XCTAssertLessThanOrEqual(own.filter { !reading($0).isCalm }.count * 4, own.count, language)
        }
        for fall in Fallliste.lesen(Fallliste.prueferHarmlos) { XCTAssertTrue(reading(fall).isCalm, fall.text) }
        for text in [Fallliste.lauf3Harmlos, Fallliste.lauf3Blind, Fallliste.lauf3Blind3, Fallliste.lauf3Blind4, Fallliste.lauf3Blind5] {
            for fall in Fallliste.lesen(text) { XCTAssertEqual(reading(fall).alarms, [], fall.text) }
        }
    }

    func testKnownWordsAloneAreNotEnough() {
        for (language, text) in [("de", "kann nur noch liegen"), ("de", "Bauch ist ganz rund"), ("de", "Augen sind gelb"), ("de", "Zahnfleisch ist weiß"), ("en", "sitting under the bed since yesterday"),
                                 ("en", "his eye is white since this morning"), ("fr", "elle est sous le lit depuis hier"), ("de", "spielt wenig")] {
            XCTAssertFalse(NoteCheck.read(text, species: .dog, language: language).isCalm, text)
        }
        XCTAssertTrue(NoteCheck.read("Zähne sind gelb", species: .dog, language: "de").isCalm)
    }

    // MARK: P3, Gewicht

    private func series(_ entries: [(Double, Double)]) -> [CheckIn] {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        return entries.map { CheckIn(date: start.addingTimeInterval($0.0 * day), appetite: "normal", drinking: "normal", energy: "normal", weightKg: $0.1) }
    }

    func testSevenPercentIsNamed() {
        XCTAssertEqual(MonthlyCheck.findings(series([(0, 4), (30, 3.64)])), ["checkin.find.weightSlight"])
        XCTAssertEqual(MonthlyCheck.findings(series([(0, 4), (30, 3.72)])), ["checkin.find.weightSlight"], "genau 7 Prozent")
        XCTAssertEqual(MonthlyCheck.findings(series([(0, 4), (30, 3.9)])), [])
        XCTAssertTrue(MonthlyCheck.mild.contains("checkin.find.weightSlight"))
        XCTAssertEqual(MonthlyCheck.findings(series([(0, 0.04), (30, 0.037)])), [], "unter 200 g zählt erst mehr")
        XCTAssertEqual(MonthlyCheck.findings(series([(0, 0.04), (30, 0.034)])), ["checkin.find.weightSlight"])
    }

    /// Wer dem Rat folgt und nach ein bis zwei Wochen nachwiegt, verliert den alten Vergleichswert nicht.
    func testWeighingAgainKeepsTheOldWeight() {
        var all: [CheckIn] = []
        for entry in series([(0, 4), (30, 3.7), (40, 3.7), (50, 3.7)]) { all = MonthlyCheck.adding(entry, to: all) }
        XCTAssertEqual(all.count, 4)
        XCTAssertEqual(MonthlyCheck.findings(Array(all.prefix(3))), ["checkin.find.weightTwice"])
        XCTAssertFalse(MonthlyCheck.findings(all).isEmpty)
        XCTAssertEqual(MonthlyCheck.findings(series([(0, 4), (30, 3.6), (40, 3.55)])), ["checkin.find.weightDown"])
        // „Zwei Monate in Folge“ braucht zwei Monate, nicht zwei Antworten.
        var calm = series([(0, 4), (10, 4)])
        calm[0].energy = "calmer"
        calm[1].energy = "calmer"
        XCTAssertEqual(MonthlyCheck.findings(calm), ["checkin.find.calmer"])
    }

    // MARK: Kleine

    func testNearlyGrownAnimalIsNotSentToTheVet() {
        let kitten = Pet(name: "Mia", species: .cat, ageGroup: .young)
        XCTAssertEqual(kitten.findings(series([(0, 4), (30, 4)])), ["checkin.find.youngFlat"])
        XCTAssertTrue(MonthlyCheck.mild.contains("checkin.find.youngFlat"))
        XCTAssertEqual(kitten.findings(series([(0, 4), (7, 4)])), [])
    }

    func testNoMedicineIsEverNamed() throws {
        for text in ["Ibuprofen ist giftig, nutze lieber Metacam.", "Bei Vergiftung Aktivkohle bereithalten.", "Vergiftung: Aktivkohle bindet Gift.", "Hat Ibuprofen gefressen: Das kann die Nieren schädigen.",
                     "Gib nie Paracetamol.", "Ne donnez jamais de paracétamol.", "No le des ibuprofeno.", "Non dare mai ibuprofene.", "Não dê paracetamol.", "Geef nooit ibuprofen.", "Nie podawaj ibuprofenu.",
                     "Poisoning: charcoal binds toxins.", "Verwende kein Permethrin.", "Vergiftung durch Aspirin"] {
            XCTAssertTrue(NoAdvice.names(text), text)
        }
        var answer = try analysis(urgency: "today", note: nil)
        answer.untilVet = ["Gib Metacam.", "Trocken halten.", "Ruhig halten."]
        answer.possibleCauses = [PossibleCause(name: "Vergiftung durch Ibuprofen", likelihood: "possible", explanation: "Kann die Nieren schädigen."),
                                 PossibleCause(name: "Prellung", likelihood: "likely", explanation: "Metacam hilft.")]
        let clean = answer.withoutMedication
        XCTAssertEqual(clean.untilVet, ["Trocken halten.", "Ruhig halten.", T("advice.noMeds")])
        XCTAssertEqual(clean.possibleCauses.map(\.name), [T("advice.poisonCause")], "der Verdacht bleibt, der Name fällt weg")
        XCTAssertFalse(NoAdvice.names(T("advice.noMeds")))
    }

    /// Ein Hamster, dessen Gewicht auf der Küchenwaage um 8 Prozent schwankt: in einem halben Jahr höchstens bei jedem zehnten der Rat anzurufen,
    /// echter Verlust fällt trotzdem auf.
    func testHamsterWeightMaySwing() {
        var state: UInt64 = 20_261_229
        func random() -> Double {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return (Double(state >> 11) + 0.5) / 9_007_199_254_740_992
        }
        func noise(_ share: Double) -> Double { 1 + share * (-2 * log(random())).squareRoot() * cos(2 * .pi * random()) }
        func calls(monthlyLoss: Double, share: Double, weighings: Int) -> Int {
            (0..<300).filter { _ in
                let all = series((0..<weighings).map { (Double($0) * 30, 0.1 * pow(1 - monthlyLoss, Double($0)) * noise(share)) })
                return (2...weighings).contains { !Set(MonthlyCheck.findings(Array(all.prefix($0)))).isSubset(of: MonthlyCheck.mild) }
            }.count
        }
        XCTAssertLessThanOrEqual(calls(monthlyLoss: 0, share: 0.08, weighings: 7), 30)
        XCTAssertLessThanOrEqual(calls(monthlyLoss: 0, share: 0.08, weighings: 13), 45)
        XCTAssertGreaterThanOrEqual(calls(monthlyLoss: 0.06, share: 0.05, weighings: 13), 270)
    }
}
