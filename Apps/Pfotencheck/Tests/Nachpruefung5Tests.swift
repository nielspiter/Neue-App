import XCTest
@testable import Pfotencheck

/// Nachprüfung 5 (28.12.2026, Abschnitt „Funktion nach Lauf 4“): Jeder Test scheitert am Stand 47d1568a. Reine Regeln ohne Oberfläche.
final class Nachpruefung5Tests: XCTestCase {
    /// Die Macs der Prüfläufe sprechen Englisch.
    override func setUp() {
        super.setUp()
        UserDefaults.standard.set("de", forKey: AppLang.key)
    }

    private let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    private func analysis(urgency: String = "watch", quality: String = "good", confidence: String = "high") throws -> PetCheckAnalysis {
        let json = """
        {"is_animal": true, "species_seen": "dog", "area_seen": "paw", "photo_quality": "\(quality)", "urgency": "\(urgency)", "urgency_reason": "Nur leicht gerötet.",
        "headline": "Pfote", "observations": [], "possible_causes": [], "warning_signs": [], "until_vet": ["Ruhe."], "vet_questions": [], "follow_up_days": 3,
        "body_condition": {"score": 0, "summary": ""}, "note": "", "confidence": "\(confidence)", "confidence_reason": "", "note_emergency": "no"}
        """
        return try JSONDecoder().decode(PetCheckAnalysis.self, from: Data(json.utf8))
    }

    private func inLanguage(_ code: String, _ work: () throws -> Void) rethrows {
        UserDefaults.standard.set(code, forKey: AppLang.key)
        defer { UserDefaults.standard.set("de", forKey: AppLang.key) }
        try work()
    }

    /// Alles „Nein“: Seite, Nachfragen, Foto ohne Befund.
    private func result(_ note: String, species: Species = .dog, language: String = "de", photo: PetCheckAnalysis? = nil) throws -> (level: Urgency, advice: String?) {
        var session = CheckSession()
        session.note = note
        session.denied.formUnion(Triage.applyNote(&session, species: species, language: language))
        session.noteAnswered = true
        let answer = try photo ?? analysis()
        let state = Triage.noteState(session, species: species)
        let level = Triage.finalUrgency(analysis: answer, floor: Triage.floor(session: session, species: species, ageGroup: .adult), note: state)
        return (level, Triage.noteAdvice(level, note: state))
    }

    // MARK: R1

    /// Die 14 stillen Notfälle und fünf Auslegungsfälle: nie grün, immer der Satz mit dem Knopf zum Anrufen, oder mindestens „heute“.
    func testReviewersSilentEmergenciesSayWhenToCall() throws {
        let list = Fallliste.lesen(Fallliste.lauf5Prueferstill)
        XCTAssertEqual(list.count, 19)
        for fall in list {
            try inLanguage(fall.sprache) {
                let found = try result(fall.text, species: Species(raw: fall.tier), language: fall.sprache)
                XCTAssertTrue(found.level >= .today || (found.advice == T("urgency.noted.advice") && Triage.offersCall(found.level)), fall.text)
            }
        }
        for text in ["säuft den Napf dreimal am Tag leer", "hängt immer am Wassernapf, muss nachts raus"] {
            XCTAssertTrue(try result(text).level >= .soon, text)
        }
        XCTAssertTrue(try result("frisst den Napf morgens leer").level < .soon, "guter Appetit ist kein Durst")
    }

    func testTheSentenceIsFixed() {
        XCTAssertEqual(T("urgency.noted.advice"),
                       "Deine Notiz hat die App nicht bewertet. Ist das neu, wird es schlimmer oder macht es dir Sorgen, ruf heute in der Praxis an.")
        for language in languages {
            inLanguage(language) {
                XCTAssertFalse(T("urgency.noted.advice").hasPrefix("urgency."), language)
                XCTAssertNotEqual(T("urgency.noted"), T("urgency.watch"), language)
            }
        }
        XCTAssertNil(Triage.noteAdvice(.emergency, note: .unrated), "„heute“ schwächt „sofort“ nicht ab")
        XCTAssertFalse(Triage.offersCall(.watch))
    }

    /// Ruhig bleibt es ohne Notiz und mit verstandener harmloser Notiz, und jede höhere Stufe bleibt, wie sie ist.
    func testOnlyUnreadNotesLeaveTheCalmResult() throws {
        for text in ["", "leckt sich die Pfote", "kein Durchfall"] {
            let found = try result(text)
            XCTAssertEqual(found.level, .watch, text)
            XCTAssertNil(found.advice, text)
        }
        XCTAssertEqual(try result("xqzv").level, .noted)
        XCTAssertTrue(Urgency.noted > .watch && Urgency.noted < .unsure)
        for level in [Urgency.soon, .today, .emergency] { XCTAssertEqual(try result("xqzv", photo: try analysis(urgency: level.rawValue)).level, level) }
        XCTAssertEqual(try result("xqzv", photo: try analysis(quality: "poor")).level, .soon)
        XCTAssertNotNil(try result("xqzv", photo: try analysis(confidence: "low")).advice)
    }

    // MARK: Zeilen

    private func line(_ id: String, _ species: Species) -> String {
        (Triage.questions(for: species) + Triage.otherSigns(for: species)).first { $0.id == id }?.title ?? ""
    }

    func testLinesNameWhatWasMissing() {
        for species in Species.allCases {
            XCTAssertTrue(line("poison", species).contains("eingeatmet"), "\(species)")
            XCTAssertTrue(line("eye_injury", species).contains("sieht nichts mehr"), "\(species)")
            XCTAssertTrue(line("bleeding", species).contains("Maden"), "\(species)")
            XCTAssertTrue(line("birth", species).contains("hängt aus"), "\(species)")
        }
        XCTAssertTrue(line("poison", .dog).contains("Fell") && line("poison", .dog).contains("falsches Flohmittel"))
        XCTAssertTrue(line("poison", .cat).contains("Flohmittel für Hunde"))
        XCTAssertTrue(line("poison", .dog).contains("Pilze") && line("poison", .cat).contains("Pilze"))
        XCTAssertTrue(line("other_food", .other).contains("Frisst"), "Reptilien und andere")
        XCTAssertTrue(line("poison", .bird).contains("Teflon"))
        XCTAssertTrue(line("birth", .dog).contains("Geburt stockt"))
        for species in [Species.rabbit, .small_pet] { XCTAssertTrue(line("rabbit_food", species).contains("kleinen oder keinen Kot")) }
        XCTAssertTrue(line("ask_event", .dog).contains("sabbert"), "bleibt auf der Seite, nur an anderer Stelle")
        XCTAssertFalse(line("vomit", .dog).contains("abber"))
        XCTAssertFalse(line("blood", .dog).contains("Scheide"))
    }

    /// Nur, was zum Tier passt.
    func testLinesFitTheAnimal() {
        for species in Species.allCases where species != .bird {
            XCTAssertFalse(line("poison", species).contains("Teflon"), "\(species)")
            XCTAssertFalse(line("ask_breath", species).contains("Schnabel"), "\(species)")
        }
        let bird = (Triage.questions(for: .bird) + Triage.redFlags(for: .bird)).map(\.title).joined(separator: " ")
        for word in ["Geburt", "Scheide", "Fell", "Zahnfleisch", "Floh", "keinen Urin", "kein Urin"] { XCTAssertFalse(bird.contains(word), word) }
        XCTAssertTrue(bird.contains("kein Ei") && bird.contains("Flügel"))
        for species in [Species.rabbit, .small_pet] {
            XCTAssertFalse(line("vomit", species).contains("Erbrechen"), "können nicht erbrechen")
            XCTAssertFalse(line("ask_belly", species).contains("würgt"))
        }
        var session = CheckSession()
        session.flags = ["ask_belly", "poison"]
        XCTAssertEqual(Triage.said(session, species: .bird).map(\.id), ["ask_belly", "poison"], "nichts doppelt")
        XCTAssertTrue(Triage.answersText(since: "days", general: "normal", flags: "birth", species: .bird).contains("Kloake"))
    }

    /// Wörter der ganzen Seite (Kopf, Zeilen, Knopf) am Stand 47d1568a je Tier und Sprache: überall kürzer als damals, trotz der neuen Zeilen.
    /// Nur „Andere“ darf um die Länge der ganz neuen Fress-Zeile wachsen (Lauf 6).
    func testPageIsShorterThanBefore() {
        let dog = [157, 166, 173, 164, 159, 158, 163, 146]
        let before: [Species: [Int]] = [
            .dog: dog, .other: dog, .cat: [164, 174, 181, 173, 167, 166, 171, 152], .rabbit: [166, 174, 185, 173, 167, 166, 171, 155],
            .small_pet: [166, 174, 185, 173, 167, 166, 171, 155], .bird: [165, 177, 184, 176, 169, 169, 172, 154]
        ]
        for language in languages {
            inLanguage(language) {
                for species in Species.allCases {
                    let rows = (Triage.questions(for: species) + Triage.otherSigns(for: species)).map(\.title)
                    let text = ([T("setup.flags.title"), T("setup.flags.sub"), T("setup.flags.more"), T("setup.flags.none")] + rows).joined(separator: " ")
                    let added = species == .other ? T("flag.other_food").split(separator: " ").count : 0
                    XCTAssertTrue(text.split(separator: " ").count - added < before[species]![languages.firstIndex(of: language)!], "\(language) \(species)")
                    if language == "de" { XCTAssertTrue(rows.joined(separator: " ").split(separator: " ").count <= 128, "\(species)") }
                }
            }
        }
    }

    func testKeyWordsStandInTheirLines() {
        for language in languages {
            inLanguage(language) {
                for species in Species.allCases {
                    for flag in Triage.redFlags(for: species) where flag.id != "ask_belly" { XCTAssertTrue(flag.title.contains(flag.key), "\(language) \(species) \(flag.key)") }
                }
            }
        }
    }

    // MARK: Kleine

    func testBeerAndSkinFungusAreNoPoison() throws {
        for text in ["wir wollen ein neues Shampoo ausprobieren", "Ist das ein Pilz oder trockene Haut?", "Pilz am Ohr"] {
            XCTAssertEqual(NoteCheck.read(text, species: .dog, language: "de").questions, [], text)
            XCTAssertEqual(try result(text).level, .watch, text)
        }
        for text in ["hat Pilz gefressen", "hat Bier getrunken", "hat Weizenbier getrunken", "hat Altbier getrunken", "hat Craftbier getrunken"] {
            XCTAssertEqual(NoteCheck.read(text, species: .dog, language: "de").alarms, ["poison"], text)
        }
        XCTAssertEqual(NoteCheck.read("a bu de la bière", species: .dog, language: "fr").alarms, ["poison"])
        for text in ["hatte einen Pilz im Maul", "ein Pilz im Maul", "Pilze im Garten", "Fliegenpilz", "kaut auf einem Pilz", "Pilz ausgespuckt", "Ist das ein Pilz?"] {
            XCTAssertEqual(NoteCheck.read(text, species: .dog, language: "de").questions, ["poison"], text)
        }
        XCTAssertFalse(FoodSafety.matches(in: ["ausprobieren"], species: .dog, language: "de").contains { $0.id == "alcohol" })
    }

    /// „Hat einen Hitzschlag verschluckt“ stand da auf Italienisch und Französisch.
    func testHeatIsNotSwallowed() {
        for (language, heat, swallowed) in [("it", "Colpo di calore", "ingoiato"), ("fr", "Coup de chaleur", "avalé"), ("es", "Golpe de calor", "tragado"), ("pt", "Golpe de calor", "engolido")] {
            inLanguage(language) {
                let text = T("flag.ask_event")
                XCTAssertTrue(text.hasPrefix(heat) && text.contains(swallowed), text)
            }
        }
        inLanguage("nl") { XCTAssertTrue(T("setup.flags.sub").contains("Is niets van toepassing")) }
    }
}
