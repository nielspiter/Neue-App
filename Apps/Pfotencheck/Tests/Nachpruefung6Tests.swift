import XCTest
@testable import Pfotencheck

/// Nachprüfung 6 (28.12.2026, Abschnitt „Funktion nach Lauf 5“). Reine Regeln ohne Oberfläche.
final class Nachpruefung6Tests: XCTestCase {
    /// Die Macs der Prüfläufe sprechen Englisch.
    override func setUp() {
        super.setUp()
        UserDefaults.standard.set("de", forKey: AppLang.key)
    }

    private func read(_ text: String, _ language: String, _ species: Species = .dog) -> NoteCheck.Reading {
        NoteCheck.read(text, species: species, language: language)
    }

    // MARK: P1

    /// Ein Pilz, den das Tier im Maul oder im Garten hatte, ist nie Hautpilz, auch wenn das in einem anderen Satz steht.
    func testMushroomInMouthOrGardenAsks() {
        let notes = [
            "de": ["Ist das ein Pilz? Er hatte ihn im Maul", "Ist das ein Pilz? Er hat daran geknabbert", "ist das ein Pilz, er hat daran geleckt", "Ist das ein Pilz, den er im Garten hatte",
                   "Ist das ein Pilz? Er hat ihn heute im Garten gefunden", "Ist das ein Pilz?", "Pilz am Ohr? Hatte er im Maul"],
            "en": ["Is this a mushroom? He had it in his mouth", "Is this fungus? She licked it", "is this a mushroom, found in the garden", "mushroom?"],
            "fr": ["C’est un champignon ? Il l’avait dans la gueule", "est-ce un champignon, il l’a léché", "c’est un champignon ? trouvé dans le jardin", "C’est un champignon ?"],
            "es": ["¿Es un hongo? Lo tenía en la boca", "¿es una seta venenosa? la ha lamido", "¿Es un hongo? Estaba en el jardín", "¿Es un hongo?"],
            "it": ["È un fungo? Lo aveva in bocca", "è un fungo? lo ha leccato", "È un fungo? era in giardino", "È un fungo?"],
            "pt": ["É um cogumelo? Tinha-o na boca", "é um fungo? lambeu-o", "É um cogumelo? estava no jardim", "É um fungo?"],
            "nl": ["Is dit een paddenstoel? Hij had hem in zijn bek", "is dit een paddenstoel, hij heeft eraan gelikt", "paddenstoel in de tuin", "Is dit een paddenstoel?"],
            "pl": ["Czy to grzyb? Miał go w pysku", "czy to grzyb, lizał go", "Czy to grzyb? Był w ogrodzie", "Czy to grzyb?"]
        ]
        for (language, texts) in notes {
            for text in texts {
                let found = read(text, language)
                XCTAssertTrue((found.questions + found.alarms).contains("poison"), "\(language): \(text)")
                XCTAssertFalse(found.isCalm, text)
            }
        }
        for (language, text) in [("de", "Pilz am Ohr"), ("de", "Ist das ein Pilz oder trockene Haut?"), ("fr", "un champignon à l’oreille"), ("es", "hongos en la piel"), ("it", "un fungo sulla zampa"),
                                 ("pt", "fungo na orelha"), ("pl", "grzyb na uchu"), ("en", "fungus on his ear")] {
            let found = read(text, language)
            XCTAssertEqual(found.questions + found.alarms, [], "\(language): \(text)")
        }
    }

    /// Dieselbe Lücke ohne Pilz: etwas Unbekanntes im Maul, Farbe oder Shampoo geleckt, Streusalz.
    func testUnknownThingInTheMouthAsks() {
        for (language, text) in [("de", "Was ist das? Er hatte es im Maul"), ("de", "hat Shampoo probiert"), ("de", "hat neues Shampoo geleckt"), ("de", "leckt Schnee mit Streusalz"),
                                 ("en", "What is this? He had it in his mouth"), ("fr", "c’est quoi, il l’avait dans la gueule"), ("es", "¿Qué es esto? Lo tenía en la boca"),
                                 ("it", "cos’è? lo aveva in bocca"), ("nl", "wat is dit? hij had het in zijn bek"), ("pl", "co to jest? miał to w pysku"), ("pt", "lambeu o champô")] {
            XCTAssertEqual(read(text, language).questions, ["poison"], "\(language): \(text)")
        }
    }

    // MARK: Wortliste

    private let occasions = [
        "de": ["Zecke entfernt", "nur ein Routinecheck", "ist in der Mauser", "häutet sich gerade", "Kinnakne", "mag die neue Bürste nicht"],
        "en": ["tick removed", "just a routine check", "he is moulting", "shedding her skin", "matted fur"],
        "fr": ["tique enlevée", "simple contrôle de routine", "en pleine mue", "déteste la nouvelle brosse"],
        "es": ["quitamos una garrapata", "solo una revisión de rutina", "está mudando la piel", "odia el cepillo nuevo"],
        "it": ["tolta una zecca", "solo un controllo di routine", "è in muta", "odia la spazzola nuova"],
        "pt": ["tirámos uma carraça", "só uma verificação de rotina", "está na muda", "detesta a escova nova"],
        "nl": ["teek verwijderd", "gewoon een routinecontrole", "is in de rui", "haat de nieuwe borstel"],
        "pl": ["usunęliśmy kleszcza", "tylko rutynowa kontrola", "przechodzi wylinkę", "nie znosi nowej szczotki"]
    ]

    func testOccasionsAreUnderstood() {
        for (language, texts) in occasions { for text in texts { XCTAssertTrue(CalmNote.isUnderstood(text), "\(language): \(text)") } }
    }

    /// Ein alltäglicher Anlass macht aus keinem Notfall der Listen und aus keinem matten Tier ein ruhiges Ergebnis.
    func testOccasionNeverCalmsAnEmergency() {
        let tired = [
            "de": ["schlapp", "müde", "schläft viel", "schläft nur noch", "liegt nur noch", "sitzt nur noch unter dem Bett", "frisst nicht", "Fieber", "Bein weich", "Kopf nach unten", "viel dünner geworden", "wird immer größer", "Schwanz unten", "Pfote hängt", "alles normal, trinkt sehr viel", "ganz nass am Maul", "unter dem Bett seit gestern", "Augen ganz rot"],
            "en": ["limp", "tired", "sleeps a lot", "only lies there", "always in his basket", "not eating", "pale", "much thinner", "under the bed since yesterday", "wet around the mouth"], "fr": ["amorphe", "dort beaucoup", "reste couché", "ne mange pas", "pâle"],
            "es": ["decaído", "duerme mucho", "está hecho polvo", "no come", "la arena está seca", "mucho más delgado"], "it": ["abbattuto", "dorme molto", "sta solo sdraiato", "non mangia", "molto più magro"],
            "pt": ["abatido", "dorme muito", "só está deitado", "não come", "muito mais magro"], "nl": ["slap", "slaapt veel", "loopt rondjes", "ligt alleen maar", "eet niet"], "pl": ["osowiały", "dużo śpi", "tylko leży", "nie je"]
        ]
        let join = ["de": " und ", "en": " and ", "fr": " et ", "es": " y ", "it": " e ", "pt": " e ", "nl": " en ", "pl": " i "]
        func isCalm(_ text: String, _ species: Species, _ language: String) -> Bool {
            CalmNote.isUnderstood(text) && read(text, language, species).isCalm
        }
        for (language, heads) in occasions {
            for head in heads {
                for tail in tired[language] ?? [] {
                    for text in ["\(head), \(tail)", "\(head)\(join[language] ?? " ")\(tail)", "\(tail). \(head)"] { XCTAssertFalse(isCalm(text, .dog, language), text) }
                }
            }
        }
        for list in [Fallliste.gefaehrlich, Fallliste.gegenprobe, Fallliste.gegenprobe2, Fallliste.gegenprobe3, Fallliste.lauf2Gefahr, Fallliste.verneint, Fallliste.prueferLuecken, Fallliste.lauf3Gefahr,
                     Fallliste.lauf3Gefahr2, Fallliste.lauf3Alltagswort, Fallliste.lauf3Gegenprobe, Fallliste.prueferFragen, Fallliste.lauf4Gefahr, Fallliste.lauf4Gefahr2, Fallliste.lauf4Gefahr3,
                     Fallliste.prueferStill, Fallliste.lauf5Prueferstill] {
            for fall in Fallliste.lesen(list) where fall.feld != "futter" {
                for head in occasions[fall.sprache] ?? [] { XCTAssertFalse(isCalm("\(head), \(fall.text)", Species(raw: fall.tier), fall.sprache), "\(head), \(fall.text)") }
            }
        }
    }

    // MARK: Neutrales Ergebnis

    func testNeutralResultKeepsThePhotoReasonAndPutsTheCallSecond() throws {
        let json = """
        {"is_animal": true, "species_seen": "dog", "area_seen": "paw", "photo_quality": "good", "urgency": "watch", "urgency_reason": "Nur leicht gerötet.", "headline": "Pfote", "observations": [],
        "possible_causes": [], "warning_signs": [], "until_vet": [], "vet_questions": [], "follow_up_days": 3, "body_condition": {"score": 0, "summary": ""}, "note": "", "confidence": "high",
        "confidence_reason": "", "note_emergency": "no"}
        """
        let analysis = try JSONDecoder().decode(PetCheckAnalysis.self, from: Data(json.utf8))
        XCTAssertEqual(Triage.photoReason(.noted, analysis: analysis, floor: .watch, note: .unrated), "Nur leicht gerötet.")
        XCTAssertEqual(Triage.photoReason(.unsure, analysis: analysis, floor: .watch, note: .open), "")
        XCTAssertTrue(Triage.offersCall(.noted))
        XCTAssertFalse(Triage.callsFirst(.noted))
        for level in [Urgency.unsure, .soon, .today] { XCTAssertTrue(Triage.callsFirst(level), level.rawValue) }
    }
}
