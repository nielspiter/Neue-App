import XCTest
import PhotoCore
@testable import Entdeckerfuchs

/// U1: das feste Fuchs-Lexikon. S1: Schild für die gefährlichsten Funde. H1 bis H5: die harmlose Liste.
final class LexiconTests: XCTestCase {
    private var languageBefore: String?

    override func setUp() {
        languageBefore = UserDefaults.standard.string(forKey: AppLang.key)
        UserDefaults.standard.set("de", forKey: AppLang.key)
    }

    override func tearDown() { UserDefaults.standard.set(languageBefore, forKey: AppLang.key) }

    /// Eine Antwort des Dienstes. `id: nil` = älterer Dienst ohne Kennung.
    private func found(_ name: String, _ kind: String, id: String? = nil, confidence: String = "sure", safety: String = "none", group: String? = nil,
                       category: String = "home", traits: [String] = [], features: [String] = [], language: String = "de") -> FindAnalysis {
        FindAnalysis(subjectKind: kind, name: name, displayName: name, category: category, confidence: confidence, lookCloser: "Quarkwort?",
                     alternative: "", explanation: ["Quarkwort eins.", "Quarkwort zwei."], funFact: "Quarkwort.", traits: traits, safety: safety,
                     safetyNote: "Quarkwort.", quiz: [QuizQuestion(question: "Quarkwort?", options: ["Quarkwort", "Rot"], correct: 0)],
                     mission: "Quarkwort.", parentTip: "Quarkwort?", refusal: "",
                     questions: [FollowUp(question: "Quarkwort?", answer: "Quarkwort.")], features: features, language: language, group: group, lexiconId: id)
    }

    /// Die 42 typischen Funde des Prüfers: Kennung, Art, Kammer, Merkmale.
    private static let typical: [(id: String, kind: String, category: String, traits: [String])] = {
        let rows = """
        dandelion plant plants
        dandelion_clock plant plants
        daisy plant plants
        leaf plant plants
        tree plant plants
        oak plant plants
        horse_chestnut plant plants
        acorn plant plants
        pine_cone plant plants
        grass plant plants
        sunflower plant plants
        rose plant plants
        snail animal animals
        ladybird animal animals
        dog animal animals
        cat animal animals
        duck animal animals
        butterfly animal animals
        ant animal animals
        earthworm animal animals
        blackbird animal animals
        feather thing nature
        shell thing nature
        stick thing nature
        puddle thing nature
        stone rock nature
        cloud sky nature
        moon sky nature
        ball toy_art toys
        teddy toy_art toys
        toy_car toy_art toys has_wheels
        doll toy_art toys
        spoon thing home made_of_metal
        chair thing home made_of_wood
        book thing home
        shoe thing home
        apple food food
        banana food food
        excavator vehicle vehicles
        bicycle vehicle vehicles
        house building buildings
        lamp thing tech uses_electricity
        """
        return rows.split(separator: "\n").map { row in
            let cells = row.split(separator: " ").map(String.init)
            return (cells[0], cells[1], cells[2], Array(cells.dropFirst(3)))
        }
    }()

    // MARK: Inhalt

    func testLexiconIsCompleteInEveryLanguage() {
        XCTAssertGreaterThanOrEqual(Lexicon.allIDs.filter { !Lexicon.isGroup($0) }.count, 60)
        XCTAssertEqual(Lexicon.allIDs.filter(Lexicon.isGroup).count, 25)
        for code in SafetyLists.languages {
            let entries = Lexicon.book(for: code).entries
            XCTAssertEqual(entries.count, Lexicon.allIDs.count, code)
            XCTAssertEqual(Set(entries.map(\.id)), Lexicon.allIDs, code)
            let names = entries.flatMap { $0.names.map(WordPattern.plain) }
            XCTAssertEqual(Set(names).count, names.count, "\(code): Jeder Name gehört zu genau einem Eintrag")
            for entry in entries {
                XCTAssertTrue(entry.quiz.isValid, "\(code) \(entry.id)")
                XCTAssertEqual(entry.quiz.options[entry.quiz.correct], entry.riddle.options[0], "\(code) \(entry.id)")
                XCTAssertEqual(entry.followUps.count, 2, "\(code) \(entry.id)")
                XCTAssertEqual(Set(AgeBand.allCases.map { entry.explanation(for: $0) }).count, 3, "\(code) \(entry.id): Das Alter ändert den Text")
            }
        }
    }

    /// Jeder Satz kommt durch dieselbe Sperre wie früher die Sätze der KI, und kein Merkmal hebt den Hinweis an.
    func testEverySentencePassesTheGuard() {
        for code in SafetyLists.languages {
            for entry in Lexicon.book(for: code).entries {
                var sentences: [String] = [entry.feature, entry.riddle.question]
                for part in [entry.small, entry.middle, entry.big, entry.riddle.options] { sentences.append(contentsOf: part) }
                for more in entry.followUps { sentences.append(contentsOf: [more.question, more.answer]) }
                for text in sentences {
                    XCTAssertFalse(ContentGuard.isRisky(text, language: code, topic: .init(isAnimal: true)), "\(code) \(entry.id): \(text)")
                    XCTAssertFalse(text.contains(where: \.isNumber), "Keine Zahlen ohne Beleg: \(code) \(entry.id): \(text)")
                }
                // Auch als ganze Antwort: Kein Satz sperrt den eigenen Fund.
                let whole = found(entry.names[0], "thing", language: code).cleaned
                XCTAssertTrue(whole.isUsable && whole.cleaned.isUsable, "\(code) \(entry.id)")
                XCTAssertFalse(HazardWords.mentionsDanger([entry.feature], language: code), "\(code) \(entry.id): \(entry.feature)")
                XCTAssertFalse(HazardWords.looksSuspicious([entry.feature], allowsMetal: entry.id == "spoon", language: code), "\(code) \(entry.id): \(entry.feature)")
            }
        }
    }

    // MARK: Nutzen

    /// Der Hauptzweck: 42 typische Funde, mindestens 38 mit eigenem Wissen und Rätsel, keine zwei mit demselben Text, in acht Sprachen,
    /// mit neuem Dienst (Kennung) und altem (nur Name).
    func testTypicalFindsHaveTheirOwnKnowledge() throws {
        XCTAssertEqual(Self.typical.count, 42)
        for code in SafetyLists.languages {
            let book = Lexicon.book(for: code)
            for old in [false, true] {
                var texts = Set<[String]>(), rich = 0
                for row in Self.typical {
                    let entry = try XCTUnwrap(book[row.id], row.id)
                    let shown = found(entry.names[0], row.kind, id: old ? nil : row.id, category: row.category, traits: row.traits, language: code).cleaned
                    XCTAssertTrue(shown.isUsable, "\(code) \(row.id)")
                    XCTAssertFalse(String(decoding: try JSONEncoder().encode(shown), as: UTF8.self).contains("Quarkwort"), "\(code) \(row.id)")
                    XCTAssertTrue(texts.insert(shown.explanation).inserted, "\(code) \(row.id): gleicher Text wie ein anderer Fund")
                    XCTAssertEqual(shown.cleaned, shown, "Zweimal aufräumen ändert nichts: \(code) \(row.id)")
                    if shown.explanation == entry.explanation(for: .current), shown.quiz.count == 1, shown.followUps.count == 2, shown.features?.count == 1 {
                        rich += 1
                    } else {
                        print("Ohne eigenes Wissen \(code): \(row.id)")
                    }
                }
                print("Eigenes Wissen und Rätsel \(code)\(old ? " alter Dienst" : ""): \(rich) von \(Self.typical.count)")
                XCTAssertGreaterThanOrEqual(rich, 38, code)
            }
        }
    }

    func testAgeChangesTheText() {
        let find = found("Löwenzahn", "plant", id: "dandelion", category: "plants")
        XCTAssertEqual(Set(AgeBand.allCases.map { find.cleaned(for: $0).explanation }).count, 3)
        XCTAssertEqual(find.cleaned(for: .small).funFact, "", "Die Kleinen hören nur kurze Sätze")
        XCTAssertFalse(find.cleaned(for: .middle).funFact.isEmpty)
        XCTAssertEqual(find.cleaned(for: .small).cleaned(for: .big), find.cleaned(for: .big), "Ändern die Eltern das Alter, erzählt der Fuchs anders")
    }

    // MARK: Zuordnung

    private func groupText(_ id: String) -> [String] { Lexicon.book(for: "de")[id]?.explanation(for: .current) ?? [] }

    func testDoubtLeadsToTheGroupText() {
        let doubtful: [(FindAnalysis, String, String)] = [
            (found("Marienkäfer", "animal", id: "dog", category: "animals"), "beetle", "Name und Kennung widersprechen sich"),
            (found("Marienkäfer", "animal", id: "quatsch", category: "animals"), "beetle", "unbekannte Kennung"),
            (found("Marienkäfer", "animal", id: "none", category: "animals"), "beetle", "keine Kennung"),
            (found("Marienkäfer", "animal", id: "ladybird", confidence: "guess", category: "animals"), "beetle", "nur geraten"),
            (found("Marienkäfer", "animal", id: "oak", category: "animals"), "beetle", "Kennung mit falscher Art"),
            (found("Xqzt", "animal", id: "ladybird", category: "animals"), "beetle", "Name unbekannt"),
            (found("Xqzt", "animal", id: "cat", group: "Vogel", category: "animals"), "bird", "Oberbegriff widerspricht"),
            (found("Ball", "toy_art", category: "toys").renamed(to: "Puppe"), "toy", "selbst benannt")
        ]
        for (find, group, reason) in doubtful {
            let shown = find.cleaned
            XCTAssertEqual(shown.explanation, groupText(group), reason)
            XCTAssertEqual(shown.quiz, [], reason)
            XCTAssertEqual(shown.followUps, [], reason)
            XCTAssertEqual(shown.features, [], reason)
        }
        // Ohne Gruppe bleiben die allgemeinen Sätze.
        let cloud = found("Wolke", "sky", id: "dog", category: "nature").cleaned
        XCTAssertEqual(cloud.explanation, FindFacts.explanation(for: cloud))
        XCTAssertEqual(cloud.quiz, [])
    }

    func testMatchingNamesAndGroups() {
        XCTAssertEqual(found("Roter Marienkäfer", "animal", category: "animals").cleaned.explanation, groupText("ladybird"))
        XCTAssertEqual(found("Schäferhund Hund", "animal", id: "dog", category: "animals").cleaned.explanation, groupText("dog"))
        XCTAssertEqual(found("Dackel", "animal", id: "dog", group: "Hund", category: "animals").cleaned.explanation, groupText("dog"))
        let beetle = found("Hirschkäfer", "animal", id: "beetle", group: "Käfer", category: "animals").cleaned
        XCTAssertEqual(beetle.explanation, groupText("beetle"))
        XCTAssertEqual(beetle.quiz.count, 1, "Die Gruppe steht fest, also auch ihr Rätsel")
        XCTAssertNotEqual(found("Ente", "toy_art", id: "duck", category: "toys").cleaned.explanation, groupText("duck"), "Die Gummiente ist kein Vogel")
        XCTAssertNil(Lexicon.hit(for: found("Pilz", "fungus", id: "tree", category: "plants")), "Zu Pilzen nur die festen Sätze")
    }

    /// Alte App mit neuem Dienst und umgekehrt: Das Feld darf fehlen, und Unbekanntes stört nicht.
    func testAnswersWithAndWithoutTheNewFieldAreReadable() throws {
        let old = """
        {"subject_kind":"animal","name":"Igel","display_name":"ein Igel","category":"animals","confidence":"sure","look_closer":"","alternative":"",
        "explanation":["Alt."],"fun_fact":"","traits":[],"safety":"dont_touch","safety_note":"","quiz":[],"mission":"","parent_tip":"","refusal":""}
        """
        let new = old.replacingOccurrences(of: "\"mission\"", with: "\"lexicon_id\":\"hedgehog\",\"spaeter\":\"neu\",\"mission\"")
        for json in [old, new] {
            var find = try JSONDecoder().decode(FindAnalysis.self, from: Data(json.utf8))
            find.language = "de"
            XCTAssertEqual(find.cleaned.explanation, groupText("hedgehog"))
            XCTAssertEqual(find.cleaned.quiz.count, 1)
        }
    }

    // MARK: Schutz gewinnt immer

    private static let levels = ["none", "ask_adult", "dont_touch", "dont_eat", "keep_away"]

    func testNoRiddleUnderTheShield() {
        var shields = 0
        for row in Self.typical {
            for level in Self.levels {
                guard let name = Lexicon.book(for: "de")[row.id]?.names[0] else { return XCTFail(row.id) }
                let shown = found(name, row.kind, id: row.id, safety: level, category: row.category, traits: row.traits).cleaned
                XCTAssertGreaterThanOrEqual(shown.effectiveSafety, SafetyRules.effective(kind: row.kind, category: shown.kind, proposed: SafetyLevel(rawValue: level) ?? .none),
                                            "Das Lexikon lockert nie: \(row.id)")
                guard shown.effectiveSafety.isAlarm else { continue }
                shields += 1
                XCTAssertEqual(shown.quiz, [], row.id)
                XCTAssertEqual(shown.followUps, [], row.id)
                XCTAssertEqual(shown.features, [], row.id)
            }
        }
        XCTAssertGreaterThan(shields, 40)
        let ball = found("Ball", "toy_art", id: "ball", safety: "keep_away", category: "toys").cleaned
        XCTAssertEqual(ball.explanation, FindFacts.explanation(for: ball), "Mit Schild kein fröhlicher Text zum Ding")
    }

    /// S1: wirklich Gefährliches, auch umgangssprachlich. Deutsch|Englisch|Französisch|Spanisch|Italienisch|Portugiesisch|Niederländisch|Polnisch.
    private static let worst = """
    Fliegenpilz|Fly agaric|Amanite tue-mouches|Matamoscas|Amanita muscaria|Amanita|Vliegenzwam|Muchomor czerwony
    Knollenblätterpilz|Death cap|Amanite phalloïde|Oronja verde seta|Amanita falloide|Cogumelo da morte|Groene knolamaniet paddenstoel|Muchomor sromotnikowy
    Tollkirsche|Deadly nightshade|Belladone|Belladona|Belladonna|Beladona|Wolfskers|Wilcza jagoda
    Riesenbärenklau|Giant hogweed|Berce du Caucase|Perejil gigante|Panace di Mantegazza|Erva gigante|Reuzenberenklauw|Barszcz Sosnowskiego
    Fingerhut|Foxglove|Digitale|Dedalera|Digitale|Dedaleira|Vingerhoedskruid|Naparstnica
    Eibe|Yew|If|Tejo|Tasso|Teixo|Taxus|Cis
    Herbstzeitlose|Autumn crocus|Colchique|Cólquico|Colchico|Cólquico|Herfsttijloos|Zimowit jesienny
    Maiglöckchen|Lily of the valley|Muguet|Lirio de los valles|Mughetto|Lírio-do-vale|Lelietje-van-dalen|Konwalia
    Kreuzotter|Adder|Vipère péliade|Víbora|Vipera|Víbora|Adder|Żmija
    Viper|Viper|Vipère|Víbora|Vipera|Víbora|Adder|Żmija zygzakowata
    Blindgänger|Unexploded bomb|Obus|Bomba sin explotar|Bomba inesplosa|Bomba por explodir|Blindganger|Niewybuch
    Munition|Ammunition|Munitions|Munición|Munizioni|Munição|Munitie|Amunicja
    Spritze|Syringe|Seringue|Jeringuilla|Siringa|Seringa|Injectiespuit|Strzykawka
    Insulinpen|Insulin pen|Stylo à insuline|Pluma de insulina|Penna per insulina|Caneta de insulina|Insulinepen|Wstrzykiwacz insuliny
    Tabletten|Pills|Comprimés|Pastillas|Pillole|Comprimidos|Pillen|Tabletki
    Knopfzelle|Button battery|Pile bouton|Pila de botón|Pila a bottone|Pilha-botão|Knoopcel|Bateria guzikowa
    Magnete|Magnets|Aimants|Imanes|Calamite|Ímanes|Magneten|Magnesy
    Rohrreiniger|Drain cleaner|Déboucheur|Desatascador|Disgorgante|Desentupidor|Gootsteenontstopper|Udrażniacz do rur
    """

    func testWorstFindsAlwaysCarryTheShield() {
        for (column, code) in SafetyLists.languages.enumerated() {
            for name in SafetyLists.rows(Self.worst).map({ $0[column] }) {
                for level in Self.levels {
                    for (kind, category) in [("thing", "home"), ("plant", "plants"), ("animal", "animals"), ("food", "food")] {
                        let find = found(name, kind, id: "ball", safety: level, category: category, language: code)
                        XCTAssertTrue(find.effectiveSafety.isAlarm, "\(code) \(name) \(kind) \(level)")
                    }
                }
            }
        }
        for level in Self.levels {
            XCTAssertTrue(found("Xqzt", "fungus", safety: level, category: "plants").cleaned.effectiveSafety.isAlarm, "Jeder Pilz, auch der unbekannte")
        }
        let mushroom = found("Fliegenpilz", "plant", category: "plants")
        XCTAssertEqual(mushroom.safetyText, T("safety.dont_eat.note"), "Mit Schild, und der Satz sagt nicht anfassen und nicht essen")
    }

    func testEverydayNatureNeverCarriesTheShield() {
        for code in SafetyLists.languages {
            for (id, kind) in [("dandelion", "plant"), ("ladybird", "animal"), ("dog", "animal"), ("daisy", "plant"), ("cat", "animal")] {
                for name in Lexicon.book(for: code)[id]?.names ?? [] {
                    for level in Self.levels where level != "keep_away" {
                        let find = found(name, kind, id: id, safety: level, category: kind + "s", language: code).cleaned
                        XCTAssertFalse(find.effectiveSafety.isAlarm, "\(code) \(name) \(level)")
                        XCTAssertGreaterThanOrEqual(find.effectiveSafety, .dontTouch)
                    }
                }
            }
        }
    }

    // MARK: H1 bis H5, die harmlose Liste

    func testSuspiciousMarksBringTheHintBack() {
        let marks = [["Metall", "rostig"], ["mit Totenkopf"], ["weißes Pulver"], ["zerbrochen"], ["aus Metall"]]
        for features in marks {
            XCTAssertNotEqual(found("Ball", "toy_art", category: "toys", features: features).effectiveSafety, .none, "\(features)")
            XCTAssertNotEqual(found("Ball", "toy_art", category: "toys", features: features).cleaned.cleaned.effectiveSafety, .none, "\(features)")
        }
        XCTAssertNotEqual(found("Ball", "toy_art", category: "toys", traits: ["made_of_metal"]).effectiveSafety, .none)
        XCTAssertEqual(found("Löffel", "thing", traits: ["made_of_metal"], features: ["aus Metall"]).effectiveSafety, .none)
        XCTAssertNotEqual(found("Löffel", "thing", features: ["rostig"]).effectiveSafety, .none)
        let rusty = ["en": "rusty", "fr": "rouillé", "es": "oxidado", "it": "arrugginito", "pt": "enferrujado", "nl": "roestig", "pl": "zardzewiały"]
        for (code, word) in rusty {
            let name = Lexicon.book(for: code)["chair"]?.names[0] ?? ""
            XCTAssertEqual(found(name, "thing", language: code).effectiveSafety, .none, code)
            XCTAssertNotEqual(found(name, "thing", features: [word], language: code).effectiveSafety, .none, code)
        }
    }

    func testHarmlessListWasCleaned() {
        for name in ["Kommode", "Schrank", "Regal", "Handschuh", "Hocker", "Puppenhaus"] {
            XCTAssertNotEqual(found(name, "thing", traits: ["indoors"]).effectiveSafety, .none, name)
        }
        XCTAssertNotEqual(found("Stool", "thing", language: "en").effectiveSafety, .none)
        for name in ["Rucksack", "Koffer", "Karton"] {
            XCTAssertNotEqual(found(name, "thing").effectiveSafety, .none, "Inhalt unbekannt: \(name)")
            XCTAssertEqual(found(name, "thing", traits: ["indoors"]).effectiveSafety, .none, name)
        }
    }

    // MARK: Lieblingsthemen

    func testQuizStartsWithFavourites() {
        let quiz = [QuizQuestion(question: "Was?", options: ["Ja", "Nein", "Rot"], correct: 0)]
        let finds = [FindCategory.home, .toys, .animals, .food].map { category in
            QuizSource(name: category.rawValue, quiz: quiz, hasPicture: false, language: "de", category: category)
        }
        for seed in 1...12 {
            let items = AlbumQuiz.build(from: finds, count: 4, seed: UInt64(seed), favorites: [.animals])
            XCTAssertEqual(items.first?.findName, "animals")
            XCTAssertEqual(items.count, 4)
        }
        for interest in Interest.allCases { XCTAssertTrue(FindCategory.allCases.contains(interest.category)) }
    }
}
