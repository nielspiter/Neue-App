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

    /// Salz, Shampoo und Farbe fragen in jeder Sprache nach (Nachprüfung zu Lauf 6, K2).
    func testSaltShampooAndPaintAsk() {
        let notes = [
            "de": ["leckt Streusalz", "leckt Salz von der Straße", "leckt das Salz von den Pfoten", "Shampoo getrunken beim Baden", "hat Shampoo geschluckt", "Farbe im Maul", "hat Lack im Maul"],
            "en": ["licks road salt", "licked salt off his paws", "drank shampoo", "shampoo swallowed", "paint in his mouth", "he has paint in the mouth"],
            "fr": ["lèche le sel de la route", "il a léché du sel", "a bu du shampoing", "a avalé du shampooing", "peinture dans la gueule"],
            "es": ["lame la sal de la carretera", "ha lamido la sal", "bebió champú", "ha bebido champú", "pintura en la boca"],
            "it": ["lecca il sale della strada", "ha leccato il sale", "ha bevuto lo shampoo", "vernice in bocca"],
            "pt": ["lambe o sal da estrada", "lambeu sal", "bebeu champô", "engoliu champô", "tinta na boca"],
            "nl": ["likt strooizout van zijn poten", "heeft zout gelikt", "heeft shampoo gedronken", "verf in zijn bek"],
            "pl": ["liże sól z ulicy", "lizał sól z łap", "wypił szampon", "farba w pysku", "wypiła szamponu trochę"]
        ]
        for (language, texts) in notes {
            for text in texts {
                let found = read(text, language)
                XCTAssertTrue((found.questions + found.alarms).contains { ["poison", "swallowed"].contains($0) }, "\(language): \(text)")
                XCTAssertFalse(found.isCalm, text)
            }
        }
    }

    // MARK: Wortliste

    /// „seit der Zecke fällt er um“: Zecke, Kralle, Zahn und Fell zählen nur, wenn sie selbst ausfallen (Nachprüfung zu Lauf 7, P1).
    func testFallingAfterATickOrWhileGroomingIsNeverCalm() {
        let falls = [
            "de": ["seit der Zecke fällt er um", "fällt nach der Zecke um", "fällt beim Krallen schneiden um", "fällt um seit der Zecke", "fällt hin wenn ich das Fell bürste", "fällt auf die Zähne", "seit dem Krallen schneiden fällt er oft", "fällt seit der Zecke", "nach dem Haare schneiden fällt sie", "fällt mit Zecke um", "Zecke entfernt fällt oft", "Fell stumpf fällt um", "fällt beim Fell bürsten hin", "wenn die Krallen lang sind fällt er", "er fällt weil die Krallen lang sind", "Zecke am Ohr fällt um"],
            "en": ["since the tick he falls over", "falls over after the tick", "he falls when I cut his nails", "falls when I brush his fur", "falls on his teeth", "falls a lot since the tick", "tick removed falls over", "falls off when I brush his fur", "long nails falls a lot", "after the tick she keeps falling"],
            "fr": ["il tombe depuis la tique", "elle tombe après la tique", "il tombe quand on coupe ses griffes", "il est tombé sur ses dents", "tombe depuis la tique", "tombe quand je brosse son poil", "tique enlevée tombe souvent", "tombe avec ses griffes longues", "ses griffes sont longues il tombe", "tombe sur les dents", "il tombe à cause de ses griffes"],
            "es": ["se cae desde la garrapata", "se cae cuando le cepillo el pelo", "cae desde la garrapata", "se cae al cortar las uñas", "se cae sobre los dientes", "se cae mucho desde la garrapata", "después de la garrapata se cae", "cae cuando le corto el pelo", "se cae con el pelo largo"],
            "it": ["cade dopo la zecca", "cade quando taglio le unghie", "cade da quando ha la zecca", "cade sui denti", "cade quando spazzolo il pelo", "dopo la zecca cade spesso", "cade con il pelo lungo", "zecca tolta cade spesso"],
            "pt": ["cai desde a carraça", "cai quando corto as unhas", "cai sobre os dentes", "cai quando escovo o pelo", "depois da carraça cai muito", "cai depois da carraça", "cai com as unhas compridas"],
            "nl": ["valt om sinds de teek", "valt bij het nagels knippen", "valt om na de teek", "valt op zijn tanden", "valt als ik zijn vacht borstel", "sinds de teek valt hij vaak", "valt vaak sinds de teek", "teek verwijderd valt vaak", "valt uit de mand sinds de teek"],
            "pl": ["upada od czasu kleszcza", "od kleszcza wypada", "przewraca się po kleszczu", "wypada przy obcinaniu pazurów", "przewraca się przy czesaniu sierści", "pada od kleszcza", "wypada po kleszczu z legowiska"]
        ]
        let sheds = [
            "de": ["Fell fällt aus", "seine Haare fallen aus", "am Rücken fällt Fell aus", "seit zwei Wochen fällt Fell aus", "die Kralle fällt ab", "ihm fallen viele Haare aus", "das Fell fällt büschelweise aus"],
            "en": ["his hair falls out", "fur falls out in clumps", "her fur falls out a lot"],
            "fr": ["son poil tombe", "ses poils tombent beaucoup", "ses dents de lait tombent", "son poil tombe depuis une semaine"],
            "es": ["se le cae el pelo", "se le cae mucho pelo", "se le caen los dientes de leche"],
            "it": ["gli cade il pelo", "cadono i denti da latte", "il pelo cade"],
            "pt": ["cai o pelo", "caem os dentes de leite", "o pelo cai muito"],
            "nl": ["haar valt uit", "zijn vacht valt uit", "haren vallen in plukken uit"],
            "pl": ["sierść wypada kępkami", "wypadają zęby mleczne", "sierść wypada"]
        ]
        for (language, texts) in falls {
            for text in texts {
                for note in [text] + (occasions[language] ?? []).prefix(2).flatMap({ ["\($0), \(text)", "\(text). \($0)"] }) {
                    XCTAssertFalse(CalmNote.isUnderstood(note) && read(note, language).isCalm, "\(language): \(note)")
                }
            }
        }
        for (language, texts) in sheds { for text in texts { XCTAssertTrue(CalmNote.isUnderstood(text) && read(text, language).isCalm, "\(language): \(text)") } }
    }

    /// „il est tombé“ sieht ohne Akzent aus wie „son poil tombe“: Umfallen ist nie ruhig, Ausfallen von Fell und Zähnen schon (Nachprüfung zu Lauf 6, K1).
    func testFallingOverIsNotShedding() {
        let falls = [
            "de": ["ist heute Morgen zweimal gefallen", "fällt um", "fällt immer wieder", "Beim Laufen fällt er um", "fällt hin", "fällt auf die Seite", "fällt vom Sofa", "verliert Haare und fällt um", "fällt um, Haare fallen aus"],
            "en": ["he falls over", "fell twice this morning", "she falls to the side", "falls off the couch", "keeps falling", "he falls and gets up again", "loses hair and falls over", "falls down a lot"],
            "fr": ["il est tombé deux fois ce matin", "elle tombe sur le côté", "il tombe souvent", "est tombé du canapé", "ses pattes tombent", "tombe en marchant", "son poil tombe et il tombe", "elle est tombée hier", "il tombe", "la chienne tombe depuis hier"],
            "es": ["se cae", "se cae de lado", "se ha caído dos veces esta mañana", "se cae al caminar", "cae del sofá", "se cae mucho", "le cae el pelo y se cae", "se cae desde ayer"],
            "it": ["cade", "cade di lato", "è caduto due volte stamattina", "cade spesso", "cade una volta al giorno", "cade quando cammina", "perde pelo e cade", "cade da ieri", "perde l’equilibrio"],
            "pt": ["cai", "cai de lado", "caiu duas vezes esta manhã", "cai muito", "cai quando anda", "cai do sofá", "perde pelo e cai", "cai desde ontem"],
            "nl": ["valt om", "valt op haar zij", "is vanmorgen twee keer gevallen", "valt vaak", "valt van de bank", "haar haren vallen uit en ze valt om", "hij valt", "valt op haar poot", "valt sinds gisteren"],
            "pl": ["upada", "przewraca się", "upadł dwa razy dziś rano", "wypadł z okna", "spadł z kanapy", "sierść wypada i pada", "pada na bok", "wypada"]
        ]
        let sheds = [
            "de": ["Fell fällt aus", "Haare fallen büschelweise aus", "Zecke entfernt, eine Kruste fällt ab"],
            "en": ["fur falls out in clumps"],
            "fr": ["son poil tombe", "ses poils tombent beaucoup", "ses dents de lait tombent"],
            "es": ["se le cae el pelo", "se le caen los dientes de leche", "se le cae mucho pelo"],
            "it": ["gli cade il pelo", "cadono i denti da latte"],
            "pt": ["cai o pelo", "caem os dentes de leite"],
            "nl": ["haar valt uit", "zijn vacht valt uit", "haren vallen in plukken uit"],
            "pl": ["sierść wypada kępkami", "wypadają zęby mleczne"]
        ]
        for (language, texts) in falls {
            for text in texts {
                for note in [text] + (occasions[language] ?? []).prefix(2).flatMap({ ["\($0), \(text)", "\(text). \($0)"] }) {
                    XCTAssertFalse(CalmNote.isUnderstood(note) && read(note, language).isCalm, "\(language): \(note)")
                }
            }
        }
        for (language, texts) in sheds { for text in texts { XCTAssertTrue(CalmNote.isUnderstood(text) && read(text, language).isCalm, "\(language): \(text)") } }
    }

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

    // MARK: Kern-Pakete

    func testDatesAndNumbersFollowTheTexts() {
        let swedish = Locale(identifier: "sv_SE"), austrian = Locale(identifier: "de_AT")
        XCTAssertEqual(AppLang.locale(isChosen: false, language: "en", device: swedish).identifier, "en_GB")
        XCTAssertEqual(AppLang.locale(isChosen: false, language: "de", device: austrian).identifier, "de_AT")
        XCTAssertEqual(AppLang.locale(isChosen: true, language: "fr", device: austrian).identifier, "fr")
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
