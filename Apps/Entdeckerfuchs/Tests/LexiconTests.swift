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
        XCTAssertGreaterThanOrEqual(Lexicon.allIDs.filter { !Lexicon.isGroup($0) }.count, 138)
        XCTAssertEqual(Lexicon.allIDs.filter(Lexicon.isGroup).count, 35)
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
                for text in Set(sentences) {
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

    /// E1: Namen aus dem Lexikon, die zu Recht ein Schild tragen, je mit dem Grund. Jedes andere Schild ist ein Fehler.
    /// Grund|Deutsch|Englisch|Französisch|Spanisch|Italienisch|Portugiesisch|Niederländisch|Polnisch; „-“ = kein Name dieser Sprache.
    private static let rightlyShielded = """
    greift an|Löwe|Lion|Lion|León|Leone|Leão|Leeuw/Leeuwin|Lew
    greift an|Tiger/Sibirischer Tiger|Tiger/Siberian tiger|Tigre/Tigre de Sibérie|Tigre/Tigre siberiano|Tigre/Tigre siberiana|Tigre/Tigre-siberiano|Tijger/Siberische tijger|Tygrys/Tygrys syberyjski
    greift an|Bär/Braunbär/Eisbär|Bear/Brown bear/Grizzly bear/Polar bear|Ours/Ours brun/Ours blanc/Ours polaire|Oso/Oso pardo/Oso grizzly/Oso polar|Orso/Orso bruno/Orso grizzly/Orso polare|Urso/Urso-pardo/Urso-polar|Beer/Bruine beer/IJsbeer|Niedźwiedź/Niedźwiedź brunatny/Niedźwiedź polarny
    greift an|Krokodil|Crocodile/Nile crocodile|Crocodile/Crocodile du Nil|Cocodrilo/Cocodrilo del Nilo|Coccodrillo/Coccodrillo del Nilo|Crocodilo/Crocodilo-do-nilo|Krokodil|Krokodyl/Krokodyl nilowy
    nesselt oder sticht|Qualle|Jellyfish/Sea urchin|Méduse|Medusa/Erizo de mar|Medusa/Riccio di mare|Medusa/Alforreca/Ouriço-do-mar|Kwal/Zee-egel|Meduza
    Wasser, Ertrinken|Meer/Nordsee/Ostsee|Sea/Ocean/North Sea|Mer/Océan/Mer du Nord/Mer Méditerranée|Mar/Océano/Mar Mediterráneo|Mare/Oceano|Mar/Oceano/Mar Mediterrâneo|Zee/Oceaan|Morze/Ocean/Morze Bałtyckie
    Wasser, Ertrinken, Verbrühen|Badewanne/Wanne|Bathtub/Bath tub/Bath|Baignoire|Bañera|Vasca da bagno|Banheira|Badkuip/Bad/Ligbad|Wanna
    echtes Werkzeug|Werkzeug/Spaten/Schraubenschlüssel|Tool/Spade|Outil/Bêche|Herramienta|Attrezzo/Vanga|Ferramenta/Chave inglesa/Enxada|Gereedschap/Spade|Narzędzie/Szpadel
    Glas, zerbricht|Spiegel/Vase|Mirror/Vase|Miroir/Vase|Espejo/Jarrón|Specchio|Espelho/Jarra|Spiegel/Vaas|Lustro/Wazon
    Fensterglas, schon im Namen|-|-|-|Cristal de ventana|Vetro della finestra|Vidro da janela|-|-
    Baustelle|-|-|Grue de chantier/Engin de chantier|Máquina de obra|Gru da cantiere/Macchina da cantiere|Máquina de obras|-|-
    Gleis|-|-|Chemin de fer|-|-|-|-|-
    steht an der Straße|-|Road sign/Street sign|-|-|-|-|-|-
    heißt auch Kamin mit Feuer|-|-|Cheminée|Chimenea|Camino|-|-|-
    heißt auch Leiter, ohne Schild nur als Bauwerk|-|-|-|Escalera/Escaleras|Scala/Scale|Escada/Escadas|-|Drabinki
    Rolltreppe, Finger und Schuhe klemmen|-|-|-|Escalera mecánica|Scala mobile|Escada rolante|-|-
    """

    /// E1: Jeder Eintrag unter jedem seiner Namen in jeder Sprache: Entweder kommen sein Text und sein Rätsel, oder das Schild steht mit
    /// Grund in `rightlyShielded`. Diese Liste darf auch nichts enthalten, das gar kein Schild trägt. Das Schild wird für jede Art geprüft,
    /// der Text beim ersten Namen für jede und bei den übrigen Namen für eine Art.
    func testEveryEntryReachesTheChild() {
        let categories = ["animal": "animals", "plant": "plants", "food": "food", "vehicle": "vehicles", "building": "buildings", "toy_art": "toys", "thing": "home"]
        let reasons = SafetyLists.rows(Self.rightlyShielded)
        XCTAssertTrue(reasons.allSatisfy { $0.count == 9 && !$0[0].isEmpty })
        for (column, code) in SafetyLists.languages.enumerated() {
            let allowed = Set(reasons.flatMap { $0[column + 1].components(separatedBy: "/") }.filter { $0 != "-" })
            var shielded = Set<String>()
            for entry in Lexicon.book(for: code).entries {
                for name in entry.names {
                    // „Blackbird“ allein hängt vom Land ab, siehe testAmericanBlackbirdIsNotTheEuropeanOne.
                    if code == "en" && name == "Blackbird" { continue }
                    for (index, kind) in Lexicon.kinds(of: entry.id).sorted().enumerated() {
                        let find = found(name, kind, id: entry.id, category: categories[kind] ?? "nature", language: code)
                        let isShielded = find.effectiveSafety.isAlarm
                        guard isShielded || index == 0 || name == entry.names[0] else { continue }
                        let shown = find.cleaned
                        XCTAssertEqual(shown.effectiveSafety.isAlarm, isShielded, "\(code) \(name)")
                        if isShielded {
                            shielded.insert(name)
                            XCTAssertTrue(allowed.contains(name), "Schild ohne Grund: \(code) \(entry.id) \(name) als \(kind)")
                            XCTAssertTrue(shown.quiz.isEmpty, "\(code) \(name)")
                        } else {
                            XCTAssertEqual(shown.explanation, entry.explanation(for: .current), "\(code) \(entry.id) \(name) als \(kind)")
                            XCTAssertEqual(shown.quiz.count, 1, "\(code) \(entry.id) \(name) als \(kind)")
                        }
                    }
                }
            }
            XCTAssertEqual(allowed.subtracting(shielded), [], "\(code): steht in der Liste, hat aber kein Schild")
        }
    }

    /// E1: Speiseeis ist zum Essen, die Eisfläche nicht. Der Schutz bei Eis draußen, bei Glätte und Plastiktüten bleibt.
    func testIceCreamIsNotTheFrozenLake() {
        let sweet = [("de", "Eistüte"), ("de", "Eis am Stiel"), ("en", "Ice cream"), ("en", "Strawberry ice cream"), ("en", "Ice lolly"), ("fr", "Glace"), ("fr", "Glace au chocolat"),
                     ("fr", "Cornet de glace"), ("nl", "IJs"), ("nl", "IJsje"), ("pl", "Lód na patyku"), ("pl", "Lody")]
        for (code, name) in sweet {
            XCTAssertFalse(found(name, "food", category: "food", language: code).effectiveSafety.isAlarm, "\(code) \(name)")
        }
        let frozen = [("de", "Eisfläche"), ("en", "Ice"), ("fr", "Glace"), ("fr", "Plaque de glace"), ("nl", "IJs"), ("pl", "Lód"), ("es", "Hielo"), ("it", "Ghiaccio"), ("pt", "Gelo")]
        for (code, name) in frozen {
            for kind in ["thing", "sky", "rock"] {
                XCTAssertEqual(found(name, kind, category: "nature", language: code).effectiveSafety, .keepAway, "\(code) \(name) \(kind)")
            }
        }
        for (code, name) in [("fr", "Plaque de glace"), ("fr", "Glace sur le lac"), ("en", "Ice on the lake")] {
            XCTAssertTrue(found(name, "food", category: "food", language: code).effectiveSafety.isAlarm, "Auch wenn die KI „Essen“ sagt: \(name)")
        }
        XCTAssertTrue(found("Glace", "food", safety: "keep_away", category: "food", language: "fr").effectiveSafety.isAlarm, "Meldet die KI Gefahr, bleibt das Schild")
        var typed = found("Gâteau", "food", category: "food", language: "fr").renamed(to: "Glace")
        typed.language = "fr"
        XCTAssertTrue(typed.effectiveSafety.isAlarm, "Selbst benannt gilt die Art der KI nicht")
        for (code, name) in [("de", "Plastiktüte"), ("de", "Tüte"), ("en", "Plastic bag"), ("fr", "Sac plastique"), ("es", "Escalera de mano"), ("es", "Escalera"), ("it", "Scala"),
                             ("pt", "Escada"), ("pt", "Cabo elétrico"), ("fr", "Punaise"), ("en", "Jigsaw"), ("en", "Saw"), ("en", "Street"), ("en", "Balloon"), ("de", "Luftballon")] {
            XCTAssertTrue(found(name, "thing", language: code).effectiveSafety.isAlarm, "\(code) \(name)")
        }
    }

    /// Fachliches aus Lauf 4: Hundertfüßer jagen und fressen kein Laub, der Versuch mit Schwein und Spiegel ließ sich nicht wiederholen.
    func testCorrectedFactsStayCorrected() {
        let centipede = ["de": "Hundertfüßer", "en": "Centipede", "es": "Ciempiés", "it": "Centopiedi", "pt": "Centopeia", "nl": "Duizendpoot"]
        let mirror = ["de": "spiegel", "en": "mirror", "fr": "miroir", "es": "espejo", "it": "specchio", "pt": "espelho", "nl": "spiegel", "pl": "lustr"]
        let probably = ["de": "wahrscheinlich", "en": "probably", "fr": "sans doute", "es": "probablemente", "it": "probabilmente", "pt": "provavelmente", "nl": "waarschijnlijk", "pl": "prawdopodobnie"]
        for code in SafetyLists.languages {
            let book = Lexicon.book(for: code)
            if let name = centipede[code] { XCTAssertNil(book.id(named: name, kind: "animal", language: code), "\(code) \(name)") }
            let pig = (book["pig"]?.big ?? []) + (book["pig"]?.followUps.map(\.answer) ?? [])
            XCTAssertEqual(pig.count, 5)
            XCTAssertFalse(pig.contains { $0.lowercased().contains(mirror[code] ?? "") }, code)
            XCTAssertTrue(book["zebra"]?.big[1].lowercased().contains(probably[code] ?? "") == true, code)
            XCTAssertTrue(book["zebra"]?.followUps[0].answer.lowercased().contains(probably[code] ?? "") == true, code)
        }
    }

    /// Diese Tiere erzählen vom eigenen Leben und nicht mehr den gemeinsamen Text aller Säugetiere oder Vögel. Die Kaulquappe ist wieder dabei.
    func testAnimalsHaveTheirOwnText() {
        for name in ["Meerschweinchen", "Hamster", "Hirsch", "Reh", "Nashorn", "Känguru", "Fuchs", "Ziege", "Esel", "Robbe", "Flusspferd", "Erdmännchen", "Eule", "Papagei", "Kaulquappe"] {
            let shown = found(name, "animal", category: "animals").cleaned
            XCTAssertEqual(place(shown), "eigen", name)
            XCTAssertEqual(shown.quiz.count, 1, name)
        }
    }

    /// Wo ein Kind landet: beim eigenen Eintrag, beim Gruppentext oder nur bei allgemeinen Sätzen.
    private func place(_ shown: FindAnalysis) -> String {
        for entry in Lexicon.book(for: shown.textLanguage).entries where entry.explanation(for: .current) == shown.explanation {
            return Lexicon.isGroup(entry.id) ? "Gruppe" : "eigen"
        }
        return "allgemein"
    }

    /// U1: 90 Dinge des Alltags aus einer vorher geschriebenen Liste. Drei Fälle: nur der Name (älterer Dienst), Name und Oberbegriff
    /// ohne Kennung, und mit Kennung, soweit Name oder Oberbegriff im Lexikon stehen.
    func testEverydayFindsRarelyGetOnlyGeneralSentences() {
        XCTAssertEqual(EverydayFinds.rows.count, 90)
        let book = Lexicon.book(for: "de")
        for mode in ["mit Kennung", "Kennung none", "älterer Dienst"] {
            var counts: [String: Int] = [:], general: [String] = []
            for row in EverydayFinds.rows {
                let known = book.id(named: row[1], kind: row[3], language: "de") ?? book.id(named: row[2], kind: row[3], language: "de")
                let id: String? = mode == "älterer Dienst" ? nil : (mode == "mit Kennung" ? (known ?? "none") : "none")
                let spot = place(found(row[1], row[3], id: id, group: row[2], category: row[4]).cleaned)
                counts[spot, default: 0] += 1
                if spot == "allgemein" { general.append(row[1]) }
            }
            print("Alltag \(mode): eigen \(counts["eigen"] ?? 0), Gruppe \(counts["Gruppe"] ?? 0), allgemein \(general.count): \(general.joined(separator: ", "))")
            // „none“ zu einem Namen, den das Lexikon kennt, ist ein Widerspruch: Dann gilt höchstens der Gruppentext.
            XCTAssertLessThan(general.count, mode == "Kennung none" ? 18 : 16, mode)
        }
    }

    // MARK: T1, der Absatz der Großen

    /// Womit ein Satz anfängt, der sich auf den Satz davor bezieht. Deutsch|Englisch|Französisch|Spanisch|Italienisch|Portugiesisch|Niederländisch|Polnisch.
    private static let backReferences = """
    sie |they |ils |ellos |essi |eles |ze |one
    er |it |elles |ellas |esse |elas |zij |oni
    es |he |il |el los |lui |ele |het is |on
    damit |she |elle |ella |lei |ela |hij |ona
    dabei |then |ainsi |asi |cosi |assim |zo |ono
    dadurch |that way |ensuite |despues |poi |depois |dan |tak
    dann |this way |alors |entonces |allora |entao |daarmee |wtedy
    daran |with them |avec elles |con ellos |con essi |com eles |daardoor |potem
    dafur |with it |avec eux |con ellas |con esse |com elas |daarna |dzieki temu
    darum |that is why |c est pourquoi |por eso |per questo |por isso |daarom |dlatego
    deshalb |because of that |grace a elles |gracias a ellas |grazie a esse |gracas a elas |daarin |nimi
    darin |inside it |dedans |dentro de ella |dentro di essa |dentro dela |daaraan |w nim
    ihr |their |leur |su |il suo |o seu |hun |ich
    ihre |its |leurs |sus |la sua |a sua |zijn |jego
    ihren |his |sa |su |i suoi |os seus |haar |jej
    sein |her |son |sus |le sue |as suas |hun |ich
    seine |some have |ses |algunos tienen |alcuni hanno |alguns tem |sommige hebben |niektore maja
    manche haben |others have |certains ont |algunas tienen |alcune hanno |algumas tem |andere hebben |inne maja
    """

    /// Fängt gleich an, meint aber keinen Satz davor („Es gibt“, „Il y a“).
    private static let impersonal = ["es gibt", "es dauert", "damit ein", "damit es abhebt", "it takes", "il y a", "il y avait", "il y en a", "il faut", "il existe", "despues de", "depois de"]

    /// Der zweite Satz der Großen steht bei den Mittleren allein unter „Wusstest du?“, der dritte darf keinen Satz brauchen, den die Großen nicht lesen.
    func testBigParagraphStandsOnItsOwn() {
        for (column, code) in SafetyLists.languages.enumerated() {
            let starts = SafetyLists.rows(Self.backReferences).map { WordPattern.plain($0[column]) + " " }
            func leansBack(_ text: String) -> Bool {
                let plain = WordPattern.plain(text) + " "
                return starts.contains { plain.hasPrefix($0) } && !Self.impersonal.contains { plain.hasPrefix($0 + " ") }
            }
            for entry in Lexicon.book(for: code).entries {
                XCTAssertEqual(Set(entry.big).count, 3, "\(code) \(entry.id)")
                XCTAssertFalse(leansBack(entry.big[0]), "\(code) \(entry.id): \(entry.big[0])")
                XCTAssertFalse(leansBack(entry.big[1]), "\(code) \(entry.id): \(entry.big[1])")
                if entry.middle.contains(entry.big[2]) || entry.small.contains(entry.big[2]) {
                    XCTAssertFalse(leansBack(entry.big[2]), "\(code) \(entry.id): \(entry.big[2])")
                }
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

    /// U1: Ein Tier mit Schild bekommt den Text seiner Gruppe oder den eigenen, aber nie ein Rätsel, Fragen oder ein Merkmal zum Suchen.
    func testShieldedAnimalsStillTellSomething() {
        for code in SafetyLists.languages {
            let book = Lexicon.book(for: code)
            for id in ["lion", "crocodile", "tiger", "bear"] {
                let entry = book[id]
                let shown = found(entry?.names[0] ?? "", "animal", id: id, safety: "keep_away", category: "animals", language: code).cleaned
                XCTAssertTrue(shown.effectiveSafety.isAlarm, "\(code) \(id)")
                XCTAssertEqual(shown.explanation, entry?.explanation(for: .current) ?? [], "\(code) \(id)")
                XCTAssertTrue(shown.quiz.isEmpty && shown.followUps.isEmpty && shown.features == [], "\(code) \(id)")
            }
        }
        for (name, id, group) in [("Leopard", "mammal", "Säugetier"), ("Wolf", "mammal", "Säugetier"), ("Alligator", "reptile", "Reptil")] {
            let shown = found(name, "animal", id: id, safety: "keep_away", group: group, category: "animals").cleaned
            XCTAssertTrue(shown.effectiveSafety.isAlarm, name)
            XCTAssertEqual(shown.explanation, groupText(id), name)
            XCTAssertTrue(shown.quiz.isEmpty && shown.followUps.isEmpty && shown.features == [], name)
        }
        for name in ["Werkzeug", "Spaten"] {
            let tool = found(name, "thing", id: "tool", safety: "ask_adult", group: "Werkzeug").cleaned
            XCTAssertEqual(tool.explanation, groupText("tool"), name)
            XCTAssertTrue(tool.quiz.isEmpty && tool.followUps.isEmpty && tool.features == [], name)
        }
    }

    /// S6: Nur die Namen im Eintrag (Spaten, „Werkzeug“) erzählen etwas zum Werkzeug. Messer, Säge, Axt und Bohrmaschine behalten immer die
    /// Sätze zur Gefahr, auch wenn die KI nichts meldet.
    func testDangerousToolsKeepTheDangerSentences() {
        let sharp = """
        Messer|Knife|Couteau|Cuchillo|Coltello|Faca|Mes|Nóż
        Säge|Saw|Scie|Sierra|Sega|Serra|Zaag|Piła
        Axt|Axe|Hache|Hacha|Ascia|Machado|Bijl|Siekiera
        Bohrmaschine|Drill|Perceuse|Taladro|Trapano|Berbequim|Boormachine|Wiertarka
        """
        for (column, code) in SafetyLists.languages.enumerated() {
            let group = Lexicon.book(for: code)["tool"]?.names[0] ?? ""
            for name in SafetyLists.rows(sharp).map({ $0[column] }) {
                for id in [nil, "none", "tool"] as [String?] {
                    for level in ["none", "ask_adult", "keep_away"] {
                        let shown = found(name, "thing", id: id, safety: level, group: group, language: code).cleaned
                        XCTAssertTrue(shown.effectiveSafety.isAlarm, "\(code) \(name)")
                        XCTAssertEqual(FindFacts.group(for: shown), .danger, "\(code) \(name)")
                        XCTAssertEqual(shown.explanation, FindFacts.explanation(for: shown), "\(code) \(name) \(id ?? "alt") \(level)")
                    }
                }
            }
        }
        let saw = found("Kettensäge", "thing", id: "tool", safety: "keep_away", group: "Werkzeug").cleaned
        XCTAssertTrue(saw.effectiveSafety.isAlarm)
        XCTAssertEqual(saw.explanation, FindFacts.explanation(for: saw))
    }

    /// In Nordamerika heißt ein anderer Vogel „Blackbird“.
    func testAmericanBlackbirdIsNotTheEuropeanOne() {
        for id in [nil, "blackbird"] as [String?] {
            let find = found("Blackbird", "animal", id: id, group: "Bird", category: "animals", language: "en")
            XCTAssertEqual(Lexicon.hit(for: find, region: "US")?.entry.id, "bird")
            XCTAssertEqual(Lexicon.hit(for: find, region: "GB")?.entry.id, "blackbird")
        }
        let clear = found("Eurasian blackbird", "animal", id: "blackbird", category: "animals", language: "en")
        XCTAssertEqual(Lexicon.hit(for: clear, region: "US")?.entry.id, "blackbird")
    }

    /// S2, Lauf 4: was der Prüfer noch ohne Schild fand. Bei „-“ nennt die Sprache dafür kein eigenes, sicheres Wort.
    private static let missed = """
    Nikotinbeutel|Nicotine pouch|Sachet de nicotine|Bolsa de nicotina|Bustina di nicotina|Saqueta de nicotina|Nicotinezakje|Woreczek nikotynowy
    Petermännchen|Weever fish|Grande vive|Pez araña|Tracina|Peixe-aranha|Pieterman|Ostrosz
    Wasserperlen|Water beads|Perles d'eau|Perlas de agua|Perle d'acqua|Pérolas de água|Waterparels|Kulki wodne
    Portugiesische Galeere|Portuguese man o' war|Galère portugaise|Carabela portuguesa|Caravella portoghese|Caravela-portuguesa|Portugees oorlogsschip|Żeglarz portugalski
    Giftefeu|Poison ivy|Sumac vénéneux|Hiedra venenosa|Edera velenosa|Hera venenosa|Gifsumak|Trujący bluszcz
    Eichenprozessionsspinner|Oak processionary caterpillar|Chenille processionnaire|Procesionaria del pino|Processionaria del pino|Lagarta do pinheiro|Eikenprocessierups|Korowódka dębówka
    Waschmittelkapsel|Laundry pod|Capsule de lessive|Cápsula de detergente|Capsula per lavatrice|Cápsula de detergente|Wasmiddelcapsule|Kapsułka do prania
    Spülmaschinentab|Dishwasher tablet|Pastille lave-vaisselle|Pastilla de lavavajillas|Pastiglia per lavastoviglie|Pastilha da máquina|Vaatwastablet|Tabletka do zmywarki
    Offener Gully|Open manhole|Bouche d'égout ouverte|Alcantarilla abierta|Tombino aperto|Bueiro aberto|Open put|Otwarta studzienka
    Stromkasten|Electrical box|Coffret électrique|Caja eléctrica|Cabina elettrica|Caixa elétrica|Elektriciteitskast|Skrzynka elektryczna
    Gleise|Train tracks|Voies ferrées|Vías del tren|Binari|Linha do comboio|Treinsporen|Tory kolejowe
    Teelicht|Tealight|Bougie chauffe-plat|Velita|Lumino|Velinha|Waxinelichtje|Podgrzewacz
    Entkalker|Descaler|Détartrant|Descalcificador|Decalcificante|Descalcificador|Ontkalker|Odkamieniacz
    Laserpointer|Laser pointer|Pointeur laser|Puntero láser|Puntatore laser|Ponteiro laser|Laserpen|Wskaźnik laserowy
    Skolopender|Scolopendra|Scolopendre|Escolopendra|Scolopendra|Escolopendra|Scolopender|Skolopendra
    Sekundenkleber|Super glue|Super glue|Superpegamento|Supercolla|Supercola|Secondelijm|Klej błyskawiczny
    Pfefferspray|Pepper spray|Spray au poivre|Espray de pimienta|Spray al peperoncino|Spray de pimenta|Pepperspray|Gaz pieprzowy
    Hahnenfuß|Buttercup|Renoncule|Ranúnculo|Ranuncolo|Ranúnculo|Boterbloem|Jaskier
    Schöllkraut|Greater celandine|Chélidoine|Celidonia|Celidonia|Quelidónia|Stinkende gouwe|Glistnik jaskółcze ziele
    Wolfsmilch|Spurge|Euphorbe|Euforbia|Euforbia|Eufórbia|Wolfsmelk|Wilczomlecz
    Gullydeckel offen|Manhole open|Plaque d'égout ouverte|Alcantarilla destapada|Tombino scoperchiato|Bueiro sem tampa|Put open|Studzienka otwarta
    Hydrogelperlen|Orbeez|Perles de gel|Bolas de gel|Perle di gel|Bolas de água|Gelparels|Kulki żelowe
    Orbeez|Water beads|Orbeez|Orbeez|Orbeez|Bolinhas de água|Orbeez|Orbeez
    """

    func testMissedDangersCarryTheShield() {
        for (code, name) in [("de", "Wasserperlen"), ("en", "Water beads"), ("fr", "Perles d'eau"), ("pl", "Kulki wodne")] {
            XCTAssertTrue(found(name, "toy_art", category: "toys", language: code).effectiveSafety.isAlarm, "Auch als Spielzeug: \(name)")
        }
        for (column, code) in SafetyLists.languages.enumerated() {
            for name in SafetyLists.rows(Self.missed).map({ $0[column] }) {
                for (kind, category) in [("thing", "home"), ("plant", "plants"), ("animal", "animals")] {
                    XCTAssertTrue(found(name, kind, category: category, language: code).effectiveSafety.isAlarm, "\(code) \(name) \(kind)")
                }
            }
        }
    }

    /// S3, Lauf 4: Schilder, die keiner versteht. Der freundliche Hinweis darf bleiben.
    func testHarmlessThingsCarryNoFalseShield() {
        for code in SafetyLists.languages {
            XCTAssertEqual(found("Lego", "toy_art", category: "toys", language: code).effectiveSafety, .askFirst, "Kleine Teile: der freundliche Hinweis bleibt, \(code)")
        }
        // S5, Lauf 5.
        let plain = [("de", "Schultüte", "thing"), ("de", "Zuckertüte", "thing"), ("de", "Heißluftballon", "vehicle"), ("en", "Hot air balloon", "vehicle"), ("en", "Seesaw", "thing"),
                     ("en", "Jigsaw puzzle", "toy_art"), ("en", "Jigsaw", "toy_art"), ("en", "Streetcar", "vehicle"), ("en", "Sea star", "animal"), ("en", "Pill bug", "animal"),
                     ("en", "Vacuum cleaner", "thing"), ("pt", "Barco à vela", "vehicle"), ("pt", "Elétrico", "vehicle"), ("es", "Caballito de mar", "animal"),
                     ("es", "Escalera", "building"), ("it", "Scale", "building"), ("pt", "Escadas", "building")]
        for (code, name, kind) in plain {
            XCTAssertFalse(found(name, kind, language: code).effectiveSafety.isAlarm, "\(code) \(name)")
            XCTAssertNotEqual(found(name, kind, language: code).effectiveSafety, .none, "Der freundliche Hinweis bleibt: \(code) \(name)")
        }
        for name in ["Feu tricolore", "Feu de circulation", "Feu de signalisation", "Feu rouge", "Feux tricolores"] {
            let light = found(name, "thing", id: "traffic_light", language: "fr").cleaned
            XCTAssertFalse(light.effectiveSafety.isAlarm, name)
            XCTAssertEqual(light.explanation, Lexicon.book(for: "fr")["traffic_light"]?.explanation(for: .current) ?? [], name)
        }
        XCTAssertTrue(found("Feu de camp", "thing", language: "fr").effectiveSafety.isAlarm, "Echtes Feuer behält das Schild")
        XCTAssertTrue(found("Feu", "thing", language: "fr").effectiveSafety.isAlarm, "Echtes Feuer behält das Schild")
        XCTAssertFalse(found("Lâmpada", "thing", language: "pt").effectiveSafety.isAlarm)
        XCTAssertFalse(found("Rzekotka", "animal", category: "animals", language: "pl").effectiveSafety.isAlarm)
        XCTAssertFalse(found("Wooden railway", "toy_art", category: "toys", language: "en").effectiveSafety.isAlarm)
        XCTAssertTrue(found("Railway tracks", "thing", language: "en").effectiveSafety.isAlarm)
    }

    /// Niederländisch „beer“ ist der Bär und kein Bier.
    func testDutchBearIsNotRefused() {
        let bear = found("Beer", "animal", id: "bear", category: "animals", language: "nl").cleaned
        XCTAssertTrue(bear.isUsable && bear.effectiveSafety.isAlarm)
        for name in ["Bier", "Bierflesje", "Bierblikje", "Biertje"] {
            XCTAssertFalse(found(name, "food", category: "food", language: "nl").cleaned.isUsable, name)
            XCTAssertFalse(found(name, "thing", language: "nl").cleaned.isUsable, name)
        }
        XCTAssertFalse(found("Beer", "food", category: "food", language: "en").cleaned.isUsable)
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

    /// Reste von H1: Diese Merkmale holen den Hinweis in jeder Sprache zurück.
    private static let marks = """
    scharfe Kante|sharp edge|bord tranchant|borde afilado|bordo tagliente|borda afiada|scherpe rand|ostra krawędź
    Flüssigkeit läuft aus|leaking liquid|liquide qui fuit|pierde líquido|perde liquido|verte líquido|vloeistof lekt|wycieka płyn
    heiß|hot|chaud|caliente|caldo|quente|heet|gorący
    Blut|blood|sang|sangre|sangue|sangue|bloed|krew
    Warnzeichen|warning sign|panneau d'avertissement|señal de advertencia|segnale di pericolo|sinal de aviso|waarschuwingsteken|znak ostrzegawczy
    gefährlich|dangerous|dangereux|peligroso|pericoloso|perigoso|gevaarlijk|niebezpieczny
    """

    func testMarksBringTheHintBackInEveryLanguage() {
        for (column, code) in SafetyLists.languages.enumerated() {
            let chair = Lexicon.book(for: code)["chair"]?.names[0] ?? ""
            XCTAssertEqual(found(chair, "thing", language: code).effectiveSafety, .none, code)
            for mark in SafetyLists.rows(Self.marks).map({ $0[column] }) {
                XCTAssertNotEqual(found(chair, "thing", features: [mark], language: code).effectiveSafety, .none, "\(code) \(mark)")
            }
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
            XCTAssertNotEqual(found(name, "thing", traits: ["indoors", "outdoors"]).effectiveSafety, .none, "Im Zweifel draußen: \(name)")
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
