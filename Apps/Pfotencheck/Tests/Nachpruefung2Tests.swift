import XCTest
@testable import Pfotencheck

/// Nachprüfung 2 (28.12.2026, Abschnitt „Funktion nach Lauf 1“): Jeder Test scheitert am Stand de3a4dfb. Reine Regeln ohne Oberfläche.
final class Nachpruefung2Tests: XCTestCase {
    /// Die Macs der Prüfläufe sprechen Englisch.
    override func setUp() {
        super.setUp()
        UserDefaults.standard.set("de", forKey: AppLang.key)
    }

    private let day: TimeInterval = 86_400

    private func analysis(urgency: String = "watch", note: String?) throws -> PetCheckAnalysis {
        let extra = note.map { #", "note_emergency": "\#($0)""# } ?? ""
        let json = """
        {"is_animal": true, "species_seen": "dog", "area_seen": "paw", "photo_quality": "good", "urgency": "\(urgency)", "urgency_reason": "",
        "headline": "Pfote", "observations": [], "possible_causes": [], "warning_signs": [], "until_vet": [], "vet_questions": [], "follow_up_days": 3,
        "body_condition": {"score": 0, "summary": ""}, "note": "", "confidence": "high", "confidence_reason": ""\(extra)}
        """
        return try JSONDecoder().decode(PetCheckAnalysis.self, from: Data(json.utf8))
    }

    private func reading(_ fall: Fallliste.Fall) -> NoteCheck.Reading {
        NoteCheck.read(fall.text, species: Species(raw: fall.tier), language: fall.sprache)
    }

    private func notes(_ list: String) -> [Fallliste.Fall] { Fallliste.lesen(list).filter { $0.feld == "notiz" } }

    // MARK: Grundsatz, nur Verstandenes bleibt ruhig

    /// Kein gefährlicher Satz gilt als alltäglich. Auf der Seite davor wurde ungelesen „Nichts davon“ getippt, jede Nachfrage verneint, die KI sieht nichts:
    /// Trotzdem heißt es mindestens „heute“, oder es steht genau der Satz mit dem Rat anzurufen da, mit dem Knopf dazu. Die Buchstaben der Listen zählen nicht.
    func testNoDangerousNoteStaysQuiet() throws {
        let photo = try analysis(note: "no")
        for list in [Fallliste.gefaehrlich, Fallliste.gegenprobe, Fallliste.gegenprobe2, Fallliste.gegenprobe3, Fallliste.lauf2Gefahr, Fallliste.verneint, Fallliste.prueferLuecken,
                     Fallliste.lauf3Gefahr, Fallliste.lauf3Gefahr2, Fallliste.lauf3Alltagswort, Fallliste.lauf3Gegenprobe, Fallliste.prueferFragen, Fallliste.lauf4Gefahr,
                     Fallliste.lauf4Gefahr2, Fallliste.lauf4Gefahr3, Fallliste.prueferStill, Fallliste.lauf5Prueferstill] {
            for fall in Fallliste.lesen(list) where fall.feld != "futter" {
                let species = Species(raw: fall.tier)
                XCTAssertFalse(reading(fall).isCalm, "\(fall.sprache): \(fall.text)")
                var session = CheckSession()
                session.note = fall.text
                session.denied.formUnion(Triage.applyNote(&session, species: species, language: fall.sprache))
                session.noteAnswered = true
                // Das Ergebnis liest die Notiz in der Sprache der App.
                UserDefaults.standard.set(fall.sprache, forKey: AppLang.key)
                defer { UserDefaults.standard.set("de", forKey: AppLang.key) }
                let state = Triage.noteState(session, species: species)
                let level = Triage.finalUrgency(analysis: photo, floor: Triage.floor(session: session, species: species, ageGroup: .adult), note: state)
                let calls = Triage.noteAdvice(level, note: state) == T("urgency.noted.advice") && Triage.offersCall(level)
                XCTAssertTrue(level >= .today || calls, "\(fall.sprache): \(fall.text)")
            }
        }
    }

    func testOrdinaryNotesStayQuiet() {
        for list in [Fallliste.harmlos, Fallliste.lauf2Harmlos] {
            for fall in notes(list) { XCTAssertTrue(reading(fall).isCalm, "\(fall.sprache): \(fall.text)") }
        }
        // In den Gegenproben darf nachgefragt werden, aber höchstens bei jedem vierten Satz, und nie ein Alarm.
        let probes = notes(Fallliste.gegenprobe3Harmlos) + notes(Fallliste.gegenprobe4Harmlos) + notes(Fallliste.gegenprobeHarmlos)
        XCTAssertLessThanOrEqual(probes.filter { !reading($0).isCalm }.count * 4, probes.count)
        for fall in probes { XCTAssertTrue(reading(fall).alarms.isEmpty, fall.text) }
    }

    func testUnknownWordsAreNeverCalm() {
        for text in ["xqzv", "🤮", "Лапа болит", "Pfote xqzv", "Bauch ist größer", "verliert ein Auge", "frisst", "atmet seit gestern", "leckt sich 40", "Auge größer"] {
            XCTAssertFalse(CalmNote.isUnderstood(text), text)
        }
    }

    func testOpenNoteIsNeverJustWatch() throws {
        var session = CheckSession()
        session.note = "blutet an der Pfote"
        XCTAssertEqual(Triage.applyNote(&session, species: .dog, language: "de"), ["bleeding"])
        XCTAssertEqual(Triage.floor(session: session, species: .dog, ageGroup: .adult), .today, "bis zur Antwort")
        session.noteAnswered = true
        XCTAssertTrue(Triage.applyNote(&session, species: .dog, language: "de").isEmpty)
        let floor = Triage.floor(session: session, species: .dog, ageGroup: .adult), state = Triage.noteState(session, species: .dog)
        XCTAssertEqual(state, .open, "der Satz „im Zweifel anrufen“ bleibt stehen")
        for answer in ["no", "unclear", "none", nil] as [String?] {
            XCTAssertEqual(Triage.finalUrgency(analysis: try analysis(note: answer), floor: floor, note: state), .unsure, answer ?? "fehlt")
        }
        XCTAssertEqual(Triage.finalUrgency(analysis: try analysis(note: "yes"), floor: floor, note: state), .emergency)
        XCTAssertTrue(Triage.raisedByAnswers(analysis: try analysis(note: "yes"), floor: floor, note: state))
        XCTAssertEqual(Triage.finalUrgency(analysis: try analysis(note: "yes"), floor: .watch), .watch, "ohne Notiz zählt das Feld nicht")
        for key in ["setup.ask.title", "setup.ask.sub", "flag.ask_breath", "flag.ask_worse", "flag.ask_event", "flag.ask_belly", "urgency.noted.advice", "flag.maggots"] {
            XCTAssertNotEqual(T(key), key)
        }
    }

    func testExtraSignsAreAskedToo() {
        var session = CheckSession()
        session.note = "blutet an der Pfote"
        XCTAssertEqual(Triage.applyNote(&session, species: .dog, language: "de"), ["bleeding"])
    }

    /// k1: „Trifft nicht zu“ nimmt den Alarm zurück; das Gefahrenwort bleibt, also nie „Weiter beobachten“.
    func testAlarmFromTheNoteCanBeDenied() {
        var session = CheckSession()
        session.note = "Hat gerade Rattengift gefressen"
        XCTAssertTrue(Triage.applyNote(&session, species: .dog, language: "de").isEmpty)
        session.denied = session.flags
        session.flags = []
        XCTAssertTrue(Triage.applyNote(&session, species: .dog, language: "de").isEmpty)
        XCTAssertEqual(Triage.noteState(session, species: .dog), .open)
        XCTAssertTrue(session.flags.isEmpty)
        XCTAssertEqual(Triage.floor(session: session, species: .dog, ageGroup: .adult), .today)
    }

    // MARK: M1, Verneinung

    func testReviewedDenialsAreCaught() {
        XCTAssertEqual(notes(Fallliste.verneint).count, 25)
        for fall in notes(Fallliste.verneint) {
            let result = reading(fall)
            XCTAssertTrue(!result.alarms.isEmpty || !result.questions.isEmpty, "\(fall.sprache): \(fall.text)")
        }
    }

    /// Alle klaren Notfälle mit üblichen Verneinungen im selben Satz: Der Alarm bleibt derselbe.
    func testDenialNeverHidesAnEmergency() {
        let before: [String: [String]] = [
            "de": ["es geht ihm nicht gut und", "frisst nicht und", "kein Durchfall und", "hört nicht,", "will nicht spielen und"],
            "en": ["he is not well and", "not eating and", "no diarrhea and", "does not listen and", "never did this before and"],
            "fr": ["il ne va pas bien et", "ne mange pas et", "pas de diarrhée et", "il ne joue pas et"],
            "es": ["no está bien y", "no come y", "sin diarrea y", "no juega y"],
            "it": ["non sta bene e", "non mangia e", "senza diarrea e", "non gioca e"],
            "pt": ["não está bem e", "não come e", "sem diarreia e", "não brinca e"],
            "nl": ["het gaat niet goed en", "eet niet en", "geen diarree en", "speelt niet en"],
            "pl": ["nie czuje się dobrze i", "nie je i", "bez biegunki i", "nie bawi się i"]
        ]
        let after = ["de": "und hört nicht", "en": "and does not listen", "fr": "et ne joue pas", "es": "y no juega", "it": "e non gioca", "pt": "e não brinca", "nl": "en speelt niet", "pl": "i nie bawi się"]
        var count = 0
        for fall in notes(Fallliste.gefaehrlich) + notes(Fallliste.verneint) {
            let plain = reading(fall).alarms
            guard !plain.isEmpty else { continue }
            let sentences = (before[fall.sprache] ?? []).map { "\($0) \(fall.text)" } + [fall.text + " " + (after[fall.sprache] ?? "")]
            for text in sentences {
                count += 1
                let found = NoteCheck.read(text, species: Species(raw: fall.tier), language: fall.sprache)
                XCTAssertTrue(!found.alarms.isEmpty, "\(fall.sprache): \(text)")
            }
        }
        XCTAssertGreaterThanOrEqual(count, 500)
    }

    func testRealDenialsStayQuiet() {
        for (language, texts) in [
            "de": ["kein Durchfall, kein Erbrechen", "kein Fieber oder Erbrechen", "blutet nicht", "hat keine Krämpfe"], "en": ["no vomiting or diarrhea", "not bleeding"],
            "fr": ["pas de vomissements"], "es": ["no sangra", "sin vómitos ni diarrea"], "it": ["non ha vomitato"], "pt": ["sem vómitos"], "nl": ["geen diarree"], "pl": ["nie wymiotuje"]
        ] {
            for text in texts { XCTAssertTrue(NoteCheck.read(text, species: .dog, language: language).isCalm, text) }
        }
    }

    // MARK: M2 und k1

    func testReviewedGapsAreRecognised() {
        XCTAssertEqual(notes(Fallliste.prueferLuecken).count, 12)
        for fall in notes(Fallliste.prueferLuecken) {
            let result = reading(fall)
            XCTAssertTrue(!result.alarms.isEmpty || !result.questions.isEmpty, fall.text)
        }
    }

    func testReviewedFalseAlarmsOnlyAsk() {
        for fall in notes(Fallliste.prueferFalschalarm) { XCTAssertEqual(reading(fall).alarms, [], fall.text) }
        XCTAssertTrue(NoteCheck.read("hat Karotten gefressen", species: .dog, language: "de").isCalm)
        XCTAssertEqual(NoteCheck.read("trägt ein Tuch mit Schlangenmuster", species: .dog, language: "de").alarms, [])
        XCTAssertEqual(NoteCheck.read("frisst nicht so gern Paprika", species: .rabbit, language: "de").alarms, [])
    }

    // MARK: M3

    func testAustriaHasNoHumanPoisonLine() {
        XCTAssertNil(PoisonHelp.current("AT"), "Die Stelle berät Menschen; für Tiere ist nichts belegt.")
        XCTAssertEqual(PoisonHelp.all.map(\.region), ["FR", "GB", "US"])
    }

    // MARK: M4 und k4, Gewicht

    private func series(_ kilos: [Double], every days: Double = 30) -> [CheckIn] {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        return kilos.enumerated().map {
            CheckIn(date: start.addingTimeInterval(Double($0.offset) * days * day), appetite: "normal", drinking: "normal", energy: "normal", weightKg: $0.element)
        }
    }

    func testGrowingAnimalsAreNotJudgedByGain() {
        let puppy = Pet(name: "Mia", species: .dog, ageGroup: .young), grown = Pet(name: "Mia", species: .dog, ageGroup: .adult)
        XCTAssertEqual(puppy.findings(series([5, 7])), [])
        XCTAssertEqual(puppy.findings(series([5, 7, 9.5, 12])), [])
        XCTAssertEqual(puppy.findings(series([5, 4.4])), ["checkin.find.weightDown"])
        XCTAssertEqual(puppy.findings(series([5, 7, 6.2])), ["checkin.find.weightDown"])
        XCTAssertEqual(grown.findings(series([5, 5.6])), ["checkin.find.weightUp"])
        XCTAssertEqual(puppy.findings(series([5, 5])), ["checkin.find.youngFlat"], "ausbleibende Zunahme wird gemeldet")
        XCTAssertEqual(puppy.findings(series([5, 5], every: 7)), [], "nach einer Woche noch nicht")
        XCTAssertEqual(puppy.findings(series([5, 7, 9, 11, 12, 13, 13, 13])), [], "später vielleicht ausgewachsen")
        let hamster = Pet(name: "Mo", species: .small_pet, ageGroup: .young)
        XCTAssertEqual(hamster.findings(series([0.1, 0.1])), [], "mit wenigen Monaten ausgewachsen")
        XCTAssertEqual(puppy.findings(series(Array(repeating: 12, count: 14) + [14])), ["checkin.find.weightUp"], "nach einem Jahr gilt es als erwachsen")
    }

    /// Eigene Zufallsreihen: gesunde Tiere mit gleichem Gewicht, sieben Wägungen in einem halben Jahr. Weniger als jedes zwanzigste bekommt je den Rat
    /// anzurufen, und weniger als jede zwanzigste Wägung bittet ums Nachwiegen (Lauf 3: 7 Prozent werden benannt).
    func testStableWeightStaysQuiet() {
        var state: UInt64 = 20_261_228
        func random() -> Double {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return (Double(state >> 11) + 0.5) / 9_007_199_254_740_992
        }
        func noise(_ share: Double) -> Double { 1 + share * (-2 * log(random())).squareRoot() * cos(2 * .pi * random()) }
        for (kilos, share) in [(5.0, 0.01), (5.0, 0.02), (5.0, 0.03), (0.04, 0.05)] {
            var called = 0, hints = 0
            for _ in 0..<1000 {
                let all = series((0..<7).map { _ in kilos * noise(share) })
                let found = (2...7).map { MonthlyCheck.findings(Array(all.prefix($0))) }
                if found.contains(where: { !Set($0).isSubset(of: MonthlyCheck.mild) }) { called += 1 }
                hints += found.filter { !$0.isEmpty }.count
            }
            XCTAssertLessThanOrEqual(called, 49, "\(kilos) kg, \(share)")
            XCTAssertLessThanOrEqual(hints, 299, "\(kilos) kg, \(share)")
        }
        // Echter Verlust fällt trotz Schwankung auf: 4 Prozent im Monat innerhalb eines halben Jahres.
        var found = 0
        for _ in 0..<500 {
            let all = series((0..<7).map { 5 * pow(0.96, Double($0)) * noise(0.02) })
            if (2...7).contains(where: { MonthlyCheck.findings(Array(all.prefix($0))).contains("checkin.find.weightDown") }) { found += 1 }
        }
        XCTAssertGreaterThanOrEqual(found, 475)
    }

    // MARK: k2, k3, k5

    func testKompottIsNotCompost() {
        for (language, text) in [("de", "Apfelkompott"), ("de", "Kompott"), ("en", "apple compote"), ("es", "compota de manzana"), ("it", "composta di mele"), ("pt", "compota de maçã"), ("pl", "kompot z jabłek"),
                                 ("de", "Haschee"), ("en", "champignon")] {
            XCTAssertEqual(FoodSafety.matches(in: [text], species: .dog, language: language).map(\.id), [], text)
        }
        XCTAssertEqual(FoodSafety.matches(in: ["Kompost"], species: .dog, language: "de").map(\.id), ["fertilizer"])
        XCTAssertEqual(FoodSafety.matches(in: ["Haschkeks"], species: .dog, language: "de").map(\.id), ["cannabis"])
    }

    func testEverydayNamesOfPoisonsAreKnown() {
        for (text, id) in [("Rosienen", "grapes"), ("choclate", "chocolate"), ("Knobi", "onion"), ("Rumkugeln", "chocolate"), ("M&Ms", "chocolate"), ("Zartbitter", "chocolate"), ("Trockenfrüchte", "grapes"),
                           ("Guacamole", "onion"), ("Weihnachtsstern", "plant"), ("Kartoffelkraut", "plant"), ("3 Ibus", "painkiller")] {
            XCTAssertTrue(FoodSafety.matches(in: [text], species: .dog, language: "de").contains { $0.id == id }, text)
        }
    }

    func testWarningsStayAndAdviceGoes() {
        for text in ["Gib keine Schmerzmittel für Menschen.", "Hat Schmerzmittel gefressen: Das kann die Nieren schädigen.", "Vergiftung durch Schmerzmittel", "2 Tropfen Blut im Urin.",
                     "Löse kein Erbrechen aus.", "Never give human painkillers.", "Do not induce vomiting.", "Ne donnez jamais d’antidouleur.", "No le des analgésicos.",
                     "Non dare mai antidolorifici.", "Geef nooit pijnstillers.", "Frisst gern Kohlenhydrate."] {
            XCTAssertFalse(NoAdvice.names(text), text)
        }
        for text in ["Gib ihm Kohletabletten.", "Trag Zinkoxid auf.", "Mach Erbrechen mit Salz.", "Gib Aspirin, wenn es nicht besser wird.", "Zögere nicht Ibuprofen zu geben.",
                     "Keine Salbe, sondern Aspirin.", "Bei Vergiftung hilft Aktivkohle.", "Gib nicht mehr als 5 mg.", "Induce vomiting with salt.", "Faites vomir le chien."] {
            XCTAssertTrue(NoAdvice.names(text), text)
        }
    }
}
