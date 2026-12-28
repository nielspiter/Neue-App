import XCTest
@testable import Menuewahl

/// Nachprüfung vom 28.12.2026: Die Notiz an der Kamera zählt für diesen Besuch wie das Profil (M1), und für jede Einschränkung gilt dieselbe Regel (M2).
final class NotizTests: XCTestCase {
    private let sprachen = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]
    private let leer = DinerProfile(goal: .balanced, restrictions: [])

    private func dish(_ name: String, rank: Int = 1, fit: Int = 90) -> TopDish {
        TopDish(rank: rank, dish: name, originalName: name, price: 9.5, fitScore: fit, why: "", tags: [], kcalLow: 400, kcalHigh: 600, protein: "high",
                orderTips: [], orderPhrase: "", orderPhraseTranslation: "", watchOut: [])
    }

    private func menu(_ gerichte: [String], note: String? = nil, check: NoteCheck? = nil, question: String = "", names: [String]? = nil, language: String = "it") -> MenuAnalysis {
        MenuAnalysis(isMenu: true, restaurant: RestaurantInfo(name: "A", cuisine: "", menuLanguage: language), currency: "EUR",
                     top: gerichte.enumerated().map { dish($1, rank: $0 + 1) }, avoid: [], allergenNote: "", tip: "",
                     dishesRead: gerichte, allergyQuestion: question, dishFits: gerichte.map { DishFit(name: $0, fit: "good") },
                     allergyQuestionNames: names, userNote: note, noteCheck: check)
    }

    /// „Passt“ steht nirgends allein, und die Warnung nennt den Grund.
    private func pruefeVorsicht(_ person: DinerProfile, _ grund: String, zeile: UInt = #line) {
        XCTAssertTrue(person.mustAsk, grund, line: zeile)
        XCTAssertTrue(person.allergyText.contains(grund), person.allergyText + " ohne " + grund, line: zeile)
        let gericht = dish("Tagesgericht")
        XCTAssertTrue(gericht.verdict(asking: person.zuFragen, and: person.weiteresZuFragen).contains(grund), line: zeile)
        for text in [gericht.shortReason(asking: person.mustAsk), gericht.summary(asking: person.mustAsk), DishFit.Group.good.title(asking: person.mustAsk)] {
            XCTAssertTrue(text.contains(T("result.askfirst")), text, line: zeile)
        }
    }

    // MARK: M1, die Notiz am Gerät gelesen (der KI-Dienst meldet nichts)

    func testNotesNameAllergiesInEightLanguages() {
        let faelle: [(String, [Restriction])] = [
            ("Meine Tochter hat eine Nussallergie", [.nuts]), ("Mein Mann verträgt keine Milch", [.lactose]), ("Zöliakie!", [.gluten]), ("bitte ohne Erdnüsse", [.peanuts]),
            ("Ich bin allergisch gegen Nüsse, Milch und Sesam", [.lactose, .nuts, .sesame]), ("Keine Allergien außer Nüsse", [.nuts]), ("Nüsse: Allergie", [.nuts]),
            ("My daughter has a nut allergy", [.nuts]), ("I can't eat eggs", [.egg]), ("coeliac", [.gluten]), ("No nuts allergic!", [.nuts]), ("My son is allergic to shellfish", [.seafood]),
            ("Ma fille est allergique aux noix", [.nuts]), ("mon mari est intolérant au lactose", [.lactose]), ("sans gluten s'il vous plaît", [.gluten]),
            ("Mi hija es alérgica a las nueces", [.nuts]), ("soy celíaco", [.gluten]), ("sin huevo por favor", [.egg]),
            ("Mia figlia è allergica alle noci", [.nuts]), ("mio marito è intollerante al lattosio", [.lactose]), ("sono celiaca", [.gluten]),
            ("A minha filha é alérgica a nozes", [.nuts]), ("sou intolerante à lactose", [.lactose]), ("sem marisco", [.seafood]),
            ("Mijn dochter heeft een notenallergie", [.nuts]), ("ik ben allergisch voor pinda", [.peanuts]), ("geen melk graag", [.lactose]),
            ("Moja córka ma alergię na orzechy", [.nuts]), ("mam nietolerancję laktozy", [.lactose]), ("jestem uczulona na sezam", [.sesame]),
            ("Ich habe keine Allergien, aber mein Sohn verträgt kein Ei", [.egg]), ("Eiallergie", [.egg]), ("soy allergy", [.soy]), ("soy alérgico al huevo", [.egg]), ("Heute vegetarisch bitte", [.vegetarian]), ("ohne Schwein", [.pork]), ("no pork please", [.pork])
        ]
        for (notiz, soll) in faelle {
            let person = leer.fuer(menu(["Tagesgericht"], note: notiz))
            XCTAssertEqual(Set(person.restrictions), Set(soll), notiz)
            for eine in soll { pruefeVorsicht(person, eine.short) }
        }
    }

    func testPregnancyInEightLanguages() throws {
        for notiz in ["Meine Frau ist schwanger", "I'm pregnant", "Ma femme est enceinte", "Mi mujer está embarazada", "Mia moglie è incinta", "A minha mulher está grávida", "Mijn vrouw is zwanger", "Moja żona jest w ciąży"] {
            let analysis = menu(["Sushi", "Carpaccio", "Gemüseteller"], note: notiz)
            let person = leer.fuer(analysis)
            XCTAssertTrue(person.schwanger, notiz)
            pruefeVorsicht(person, T("ask.pregnancy"))
            XCTAssertEqual(analysis.respecting(leer).top.map(\.dish), ["Gemüseteller"], notiz)
            let card = Visit(analysis: analysis, goal: .balanced, photo: nil, askedAllergies: []).orderCard(for: analysis.top[2], profile: leer)
            XCTAssertTrue(card.spoken.contains { $0.text == AppLanguageChoice.text("waiter.pregnancy", language: "it") }, notiz)
        }
        XCTAssertFalse(leer.fuer(menu(["Sushi"], note: "Ich bin nicht schwanger")).mustAsk)
    }

    /// Verneint oder ein reiner Wunsch: keine Warnung, auch ohne Meldung des KI-Dienstes.
    func testNegationAndPlainWishesStayQuiet() {
        for notiz in ["Keine Allergien", "Ich habe keine Allergien.", "Allergien: keine", "keine Nussallergie", "Meine Tochter hat keine Allergien", "nicht allergisch", "Keine Unverträglichkeiten",
                      "No allergies", "no nut allergy", "I don't have any allergies", "Allergies: none", "Pas d'allergie", "Je n'ai pas d'allergies", "aucune allergie", "Sin alergias", "No tengo alergias",
                      "Nessuna allergia", "Non ho allergie", "Sem alergias", "Não tenho alergias", "Geen allergieën", "Ik heb geen allergieën", "Bez alergii", "Nie mam żadnych alergii", "Moja córka nie ma alergii",
                      "Nur Vorspeisen", "Ich teile mit jemandem", "Only starters", "Seulement des entrées", "Solo entrantes", "Solo antipasti", "Só entradas", "Alleen voorgerechten", "Tylko przystawki", "nicht so scharf", ""] {
            let person = leer.fuer(menu(["Tagesgericht"], note: notiz))
            XCTAssertFalse(person.mustAsk, notiz + " -> " + person.allergyText)
        }
        // „Keine Allergien“ nimmt dem Profil nichts weg.
        XCTAssertEqual(DinerProfile(goal: .balanced, restrictions: [.nuts]).fuer(menu(["Reis"], note: "Keine Allergien")).allergies, [.nuts])
    }

    /// Nicht sicher verstanden: vorsichtige Fassung, und die Notiz steht im Wortlaut auf der Karte.
    func testUnclearNotesAreCautious() throws {
        for notiz in ["Allergie gegen Kiwi", "fındık alerjim var", "Histamin geht gar nicht", "Ich vertrage keinen Knoblauch", "Reizdarm", "Allergiker am Tisch", "meine Tochter darf das nicht: Fruktose", "Heute gern Fisch", "花生过敏"] {
            let analysis = menu(["Tagesgericht"], note: notiz)
            let person = leer.fuer(analysis)
            pruefeVorsicht(person, T("ask.note"))
            let card = Visit(analysis: analysis, goal: .balanced, photo: nil, askedAllergies: []).orderCard(for: analysis.top[0], profile: leer)
            XCTAssertTrue(card.weitereFragen.contains { $0.text.contains(notiz) && $0.own?.contains(notiz) == true }, notiz)
            // Ein Wunsch wird nie zum Verbot: Fisch fliegt nur bei einer Allergie heraus.
            XCTAssertFalse(person.restrictions.contains(.seafood), notiz)
        }
        XCTAssertTrue(leer.fuer(menu(["Reis"], note: "Allergien habe ich nicht, aber meine Frau: Schalentiere", check: NoteCheck(health: "no"))).mustAsk)
        // Sagt der KI-Dienst „nur ein Wunsch“ und am Gerät spricht nichts dagegen, bleibt es ruhig; bei einem Allergiewort nie.
        let wunsch = NoteCheck(health: "no")
        XCTAssertFalse(leer.fuer(menu(["Reis"], note: "Heute gern Fisch", check: wunsch)).mustAsk)
        XCTAssertFalse(leer.fuer(menu(["Reis"], note: "Romantischer Jahrestag", check: wunsch)).mustAsk)
        XCTAssertTrue(leer.fuer(menu(["Reis"], note: "Kiwiallergie", check: wunsch)).mustAsk)
        XCTAssertTrue(leer.fuer(menu(["Reis"], note: "Romantischer Jahrestag", check: NoteCheck(health: "unsure"))).mustAsk)
    }

    // MARK: M1, Meldung und Rückfrage des KI-Dienstes

    /// Der Fall der Nachprüfung: leeres Profil, Rückfrage mit `tree_nuts`.
    func testQuestionOfTheServiceIsNeverDropped() throws {
        let frage = "Mia figlia è allergica alla frutta a guscio."
        for note in [nil, "Meine Tochter hat eine Nussallergie"] {
            let roh = menu(["Trofie al pesto", "Tagesgericht"], note: note, question: frage, names: ["tree_nuts"])
            let analysis = roh.respecting(leer)
            XCTAssertEqual(analysis.top.map(\.dish), ["Tagesgericht"])
            pruefeVorsicht(leer.fuer(analysis, damals: []), Restriction.nuts.short)
            let card = Visit(analysis: analysis, goal: .balanced, photo: nil, askedAllergies: []).orderCard(for: analysis.top[0], profile: leer)
            XCTAssertEqual(card.question, frage)
            XCTAssertTrue(card.uncovered.isEmpty, "der Satz nennt sie schon")
        }
        // Rückfrage ohne Angabe, wonach; auch neben einer Ernährung.
        for profil in [leer, DinerProfile(goal: .balanced, restrictions: [.vegetarian])] {
            let offen = menu(["Tagesgericht"], question: "Contiene kiwi?", names: [])
            pruefeVorsicht(profil.fuer(offen, damals: []), T("ask.allergies"))
            XCTAssertEqual(Visit(analysis: offen, goal: .balanced, photo: nil, askedAllergies: []).orderCard(for: offen.top[0], profile: profil).question, "Contiene kiwi?")
        }
    }

    func testReportOfTheServiceCounts() throws {
        let check = NoteCheck(health: "yes", needs: ["tree_nuts", "vegan"], other: ["Kiwi", "Milch"], pregnant: true)
        let person = leer.fuer(menu(["Reis"], note: "xyz", check: check))
        XCTAssertEqual(Set(person.restrictions), [.nuts, .vegan, .lactose])
        XCTAssertEqual(person.otherAllergies, ["Kiwi"])
        XCTAssertTrue(person.schwanger)
        XCTAssertTrue(menu(["Pavlova mit Kiwi"], note: "xyz", check: NoteCheck(health: "yes", other: ["Kiwi"])).respecting(leer).top.isEmpty)
        // Neue Felder kommen aus der Antwort und bleiben im gespeicherten Besuch; ohne sie bleibt die Antwort lesbar.
        let json = #"{"is_menu":true,"restaurant":{"name":"","cuisine":"","menu_language":"it"},"top":[],"user_note":"Sesam","note_check":{"health":"yes","needs":["sesame"],"other":[],"pregnant":false}}"#
        let gelesen = try JSONDecoder().decode(MenuAnalysis.self, from: Data(json.utf8))
        XCTAssertEqual(leer.fuer(try JSONDecoder().decode(MenuAnalysis.self, from: JSONEncoder().encode(gelesen))).restrictions, [.sesame])
        XCTAssertNil(try JSONDecoder().decode(MenuAnalysis.self, from: Data(#"{"is_menu":true,"restaurant":{"name":"","cuisine":"","menu_language":"it"}}"#.utf8)).noteCheck)
    }

    /// Im Verlauf fragt die Karte weiter nach der Notiz von damals, aber nicht nach einer Allergie, die inzwischen aus dem Profil ist.
    func testHistoryKeepsTheNote() {
        let analysis = menu(["Tagesgericht"], note: "Meine Tochter hat eine Nussallergie", question: "?", names: ["tree_nuts", "sesame"])
        let visit = Visit(analysis: analysis, goal: .balanced, photo: nil, askedAllergies: [.sesame])
        XCTAssertEqual(visit.person(leer).restrictions, [.nuts])
        XCTAssertEqual(visit.orderCard(for: analysis.top[0], profile: leer).allergies, [.nuts])
    }

    /// Ins Profil kommt nur, was man selbst übernimmt.
    func testNoteIsOfferedForTheProfileButNeverSavedSilently() throws {
        let profil = DinerProfile(goal: .muscle, restrictions: [.gluten], dislikes: ["Pilze"], otherAllergies: ["Mais"])
        let person = profil.fuer(menu(["Reis"], note: "Meine Tochter hat eine Nussallergie", check: NoteCheck(health: "yes", needs: ["tree_nuts"], other: ["Kiwi"], pregnant: true)))
        var answers = OnboardingAnswers()
        person.apply(to: &answers)
        XCTAssertFalse(answers.values.values.contains { $0.contains(T("ask.pregnancy")) })
        let neu = try XCTUnwrap(profil.neu(aus: person))
        XCTAssertEqual(neu.restrictions, [.nuts])
        XCTAssertEqual(neu.otherAllergies, ["Kiwi"])
        let danach = profil.uebernommen(neu)
        XCTAssertEqual(danach.restrictions, [.gluten, .nuts])
        XCTAssertEqual(danach.otherAllergies, ["Mais", "Kiwi"])
        XCTAssertEqual(danach.dislikes, ["Pilze"])
        XCTAssertNil(danach.neu(aus: person), "danach wird nichts mehr angeboten")
        XCTAssertNil(profil.neu(aus: profil.fuer(menu(["Reis"], note: "Nur Vorspeisen"))))
    }

    // MARK: M2

    /// Eine Regel für alles: Bekanntes Gericht fliegt heraus, unbekanntes heißt „erst fragen“, auf dem Schirm und auf der Bestellkarte.
    func testOneRuleForEveryRestriction() throws {
        let bekannt: [Restriction: String] = [
            .vegetarian: "Schweinebraten", .vegan: "Omelett", .gluten: "Spaghetti", .lactose: "Käseplatte", .nuts: "Trofie al pesto", .peanuts: "Pad Thai", .seafood: "Garnelenspieß",
            .egg: "Rührei", .soy: "Tofu", .sesame: "Hummus", .celery: "Selleriesuppe", .mustard: "Eier in Senfsoße", .lupin: "Lupinenbratling", .sulphites: "Fondue", .pork: "Schinkenbrot"
        ]
        var personen: [(DinerProfile, String, String)] = Restriction.allCases.map { (DinerProfile(goal: .balanced, restrictions: [$0]), bekannt[$0] ?? "", $0.short) }
        personen.append((DinerProfile(goal: .balanced, restrictions: [], otherAllergies: ["Rind"]), "Rindersteak", "Rind"))
        var schwanger = leer
        schwanger.schwanger = true
        personen.append((schwanger, "Sushi", T("ask.pregnancy")))
        for (person, name, grund) in personen {
            XCTAssertTrue(menu([name]).respecting(person).top.isEmpty, "bekannt: " + name + " bei " + grund)
            let unbekannt = menu(["Tagesgericht nach Art des Hauses"]).respecting(person)
            XCTAssertEqual(unbekannt.top.count, 1, grund)
            pruefeVorsicht(person, grund)
            for sprache in ["it", "tr"] {
                var karte = unbekannt
                karte.restaurant.menuLanguage = sprache
                let card = OrderCard(dish: karte.top[0], language: sprache, question: "", questionTranslation: "", askedAllergies: person.allergies, allergies: person.allergies,
                                     otherAllergies: person.otherAllergies, diet: person.diet, schwanger: person.schwanger)
                XCTAssertGreaterThan(card.spoken.count, 1, "keine Frage auf der Karte: " + grund + " " + sprache)
            }
        }
        XCTAssertFalse(leer.mustAsk)
        XCTAssertFalse(DinerProfile(goal: .balanced, restrictions: [], dislikes: ["Pilze"]).mustAsk, "nur ein Wunsch")
    }

    func testPorkQuestionInEveryLanguage() throws {
        let worte = ["de": "Schwein", "en": "pork", "fr": "porc", "es": "cerdo", "it": "maiale", "pt": "porco", "nl": "varkensvlees", "pl": "wieprzowin"]
        for sprache in sprachen {
            let card = OrderCard(dish: dish("Tagesgericht"), language: sprache, question: "", questionTranslation: "", askedAllergies: [], allergies: [], diet: DinerProfile(goal: .balanced, restrictions: [.pork]).diet)
            let frage = try XCTUnwrap(card.dietQuestion).text
            XCTAssertTrue(frage.contains(worte[sprache]!), sprache + ": " + frage)
        }
        XCTAssertEqual(DinerProfile(goal: .balanced, restrictions: [.pork, .vegetarian]).diet, .vegetarian)
        for gericht in ["Cassoulet", "Fabada asturiana", "Cochinillo asado", "Pepperoni Pizza", "Grünkohl mit Pinkel", "Gyoza"] {
            XCTAssertTrue(menu([gericht]).respecting(DinerProfile(goal: .balanced, restrictions: [.pork])).top.isEmpty, gericht)
        }
    }
}
