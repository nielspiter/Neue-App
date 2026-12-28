import PhotoCore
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
        for notiz in ["Allergie gegen Quitte", "fındık alerjim var", "Histamin geht gar nicht", "Ich vertrage keinen Rhabarber", "Reizdarm", "Allergiker am Tisch", "meine Tochter darf das nicht: Fruktose", "Heute gern Fisch", "花生过敏"] {
            let analysis = menu(["Tagesgericht"], note: notiz)
            let person = leer.fuer(analysis)
            pruefeVorsicht(person, T("ask.note"))
            let card = Visit(analysis: analysis, goal: .balanced, photo: nil, askedAllergies: []).orderCard(for: analysis.top[0], profile: leer)
            XCTAssertTrue(card.weitereFragen.contains { $0.text.contains(notiz) && $0.own?.contains(notiz) == true }, notiz)
            // Ein Wunsch wird nie zum Verbot: Fisch fliegt nur bei einer Allergie heraus.
            XCTAssertFalse(person.restrictions.contains(.seafood), notiz)
        }
        XCTAssertTrue(leer.fuer(menu(["Reis"], note: "Allergien habe ich nicht, aber meine Frau: Schalentiere", check: NoteCheck(health: "no"))).mustAsk)
        // Der KI-Dienst darf nur verschärfen (ABLAUF Nr. 23): Versteht das iPhone die Notiz nicht, beruhigt sein „nur ein Wunsch“ nie.
        let wunsch = NoteCheck(health: "no")
        XCTAssertTrue(leer.fuer(menu(["Reis"], note: "Heute gern Fisch", check: wunsch)).mustAsk)
        XCTAssertTrue(leer.fuer(menu(["Reis"], note: "Romantischer Jahrestag", check: wunsch)).mustAsk)
        XCTAssertFalse(leer.fuer(menu(["Reis"], note: "Nur Vorspeisen", check: wunsch)).mustAsk)
        XCTAssertTrue(leer.fuer(menu(["Reis"], note: "Nur Vorspeisen", check: NoteCheck(health: "unsure"))).mustAsk, "verschärfen darf er")
        XCTAssertTrue(leer.fuer(menu(["Reis"], note: "Kiwiallergie", check: wunsch)).mustAsk)
        XCTAssertTrue(leer.fuer(menu(["Reis"], note: "Romantischer Jahrestag", check: NoteCheck(health: "unsure"))).mustAsk)
    }

    // MARK: Lauf 3, die Notiz direkt vom iPhone

    /// Der Dienst hat noch die alte Fassung: weder `user_note` noch `note_check`. Die Notiz zählt trotzdem, auch am Ende von 350 Zeichen.
    func testNoteCountsWithoutTheService() throws {
        let alt = #"{"is_menu":true,"restaurant":{"name":"","cuisine":"","menu_language":"it"},"allergy_question":"","top":[{"rank":1,"dish":"Trofie al pesto","original_name":"Trofie al pesto","fit_score":95},{"rank":2,"dish":"Tagesgericht","original_name":"Tagesgericht","fit_score":80}]}"#
        let antwort = try JSONDecoder().decode(MenuAnalysis.self, from: Data(alt.utf8))
        XCTAssertNil(antwort.userNote)
        XCTAssertNil(antwort.noteCheck)
        let lang = String(repeating: "Wir teilen gern Vorspeisen. ", count: 12) + "Meine Tochter hat eine Nussallergie"
        XCTAssertGreaterThanOrEqual(lang.count, 350)
        for notiz in ["Meine Tochter hat eine Nussallergie", lang] {
            // Auch wenn der Dienst nur den Anfang gesehen hat und „harmlos“ meldet.
            var beruhigt = antwort
            beruhigt.userNote = String(notiz.prefix(300))
            beruhigt.noteCheck = NoteCheck(health: "no")
            for roh in [antwort, beruhigt] {
                let analysis = roh.mitNotiz(notiz).respecting(leer)
                XCTAssertEqual(analysis.top.map(\.dish), ["Tagesgericht"])
                let person = leer.fuer(analysis)
                pruefeVorsicht(person, Restriction.nuts.short)
                XCTAssertTrue(person.fragtAmKnopf)
                XCTAssertEqual(person.notizZuLang, notiz.count > 300)
                let card = Visit(analysis: analysis.fuerVerlauf, goal: .balanced, photo: nil, askedAllergies: []).orderCard(for: analysis.top[0], profile: leer)
                XCTAssertEqual(card.allergies, [.nuts])
                XCTAssertGreaterThan(card.spoken.count, 1)
            }
        }
        // Ohne Notiz vom iPhone gilt weiter, was der Dienst zurückgibt.
        XCTAssertEqual(leer.fuer(menu(["Reis"], note: "Sesamallergie").mitNotiz(nil)).restrictions, [.sesame])
        // Unverstandenes hinter Zeichen 300 beruhigt der Dienst nicht.
        XCTAssertTrue(leer.fuer(menu(["Reis"], check: NoteCheck(health: "no")).mitNotiz(String(repeating: "Romantischer Jahrestag. ", count: 14))).mustAsk)
    }

    /// Gespeichert wird, was die Notiz ergeben hat; der Wortlaut nur, wenn er auf der Karte steht.
    func testHistoryStoresOnlyWhatIsNeeded() {
        let verstanden = menu(["Reis"], note: "Meine Tochter hat eine Nussallergie").fuerVerlauf
        XCTAssertEqual(verstanden.userNote, "")
        XCTAssertEqual(leer.fuer(verstanden).restrictions, [.nuts])
        let offen = menu(["Reis"], note: "Reizdarm").fuerVerlauf
        XCTAssertEqual(offen.userNote, "Reizdarm")
        XCTAssertTrue(leer.fuer(offen).mustAsk)
        let harmlos = menu(["Reis"], note: "Nur Vorspeisen").fuerVerlauf
        XCTAssertEqual(harmlos.userNote, "")
        XCTAssertFalse(leer.fuer(harmlos).mustAsk)
        for eine in Restriction.allCases { XCTAssertEqual(Notiz.einschraenkung(eine.kennung), eine) }
        XCTAssertEqual(leer.fuer(menu(["Reis"], note: "Kiwiallergie, meine Frau ist schwanger").fuerVerlauf).otherAllergies.map { $0.lowercased() }, ["kiwi"])
        XCTAssertTrue(leer.fuer(menu(["Reis"], note: "Kiwiallergie, meine Frau ist schwanger").fuerVerlauf).schwanger)
    }

    /// „Reagiert auf“ ist ein Allergiewort.
    func testReactionIsAnAllergyWord() {
        let faelle: [(String, Restriction)] = [("Kind reagiert auf Ei", .egg), ("My son reacts to nuts", .nuts), ("Ma fille réagit aux noix", .nuts), ("Mi hijo reacciona al huevo", .egg),
                                               ("Mio figlio reagisce alle noci", .nuts), ("O meu filho reage a nozes", .nuts), ("Mijn zoon reageert op melk", .lactose), ("Syn reaguje na mleko", .lactose),
                                               ("Bekommt Ausschlag von Nüssen", .nuts)]
        for (notiz, soll) in faelle {
            for check in [nil, NoteCheck(health: "no")] {
                let person = leer.fuer(menu(["Tagesgericht"], note: notiz, check: check))
                XCTAssertEqual(person.restrictions, [soll], notiz)
                pruefeVorsicht(person, soll.short)
            }
        }
    }

    /// Bekannte Zutat: beim Namen genannt, am Gerät gesucht und auf der Karte in der Sprache des Lokals. Alles andere steht als Wortlaut da.
    func testKnownIngredientsAreTranslatedAndTheRestIsMarked() throws {
        for (notiz, wort, italienisch, gericht) in [("Allergie gegen Kiwi", "Kiwi", "kiwi", "Crostata al kiwi"), ("Ich vertrage keinen Knoblauch", "Knoblauch", "aglio", "Spaghetti aglio e olio"), ("Erdbeerallergie", "Erdbeere", "fragola", "Coppa di fragole")] {
            let analysis = menu([gericht, "Tagesgericht"], note: notiz)
            let person = leer.fuer(analysis), eigenes = try XCTUnwrap(Zutat.zu(wort)).name(AppLanguageChoice.current)
            XCTAssertEqual(person.otherAllergies, [eigenes], notiz)
            pruefeVorsicht(person, eigenes)
            XCTAssertEqual(analysis.respecting(leer).top.map(\.dish), ["Tagesgericht"], notiz)
            let card = Visit(analysis: analysis, goal: .balanced, photo: nil, askedAllergies: []).orderCard(for: analysis.top[1], profile: leer)
            XCTAssertTrue(try XCTUnwrap(card.fixedQuestion).contains(italienisch), card.fixedQuestion ?? "")
            XCTAssertEqual(card.unuebersetzt, "")
        }
        let eigene = DinerProfile(goal: .balanced, restrictions: [], otherAllergies: ["Knoblauch", "Quitte"])
        let analysis = menu(["Tagesgericht"], note: "Reizdarm")
        let card = Visit(analysis: analysis, goal: .balanced, photo: nil, askedAllergies: []).orderCard(for: analysis.top[0], profile: eigene)
        XCTAssertTrue(try XCTUnwrap(card.fixedQuestion).contains("aglio, Quitte"))
        XCTAssertEqual(card.unuebersetzt, "Quitte")
        let wortlaut = try XCTUnwrap(card.weitereFragen.last)
        XCTAssertEqual(wortlaut.text, AppLanguageChoice.text("waiter.note", language: "it", "Reizdarm"))
        XCTAssertEqual(wortlaut.own, T("waiter.note.own", "Reizdarm"))
        for zutat in Zutat.alle {
            XCTAssertEqual(zutat.namen.count, sprachen.count, zutat.namen[0])
            for name in zutat.namen { XCTAssertEqual(Zutat.zu(name), zutat, name) }
        }
        // „Ohne Zwiebeln“ kann ein Wunsch sein, darum steht es im Wortlaut da und nicht als Allergie.
        XCTAssertTrue(leer.fuer(menu(["Reis"], note: "ohne Zwiebeln")).otherAllergies.isEmpty)
    }

    /// Nennt die Karte das Gericht vegan, muss danach niemand fragen. Eine Allergie erledigt das nie.
    func testCardsOwnWordCountsForDietOnly() throws {
        let vegan = DinerProfile(goal: .balanced, restrictions: [.vegan]), vegetarisch = DinerProfile(goal: .balanced, restrictions: [.vegetarian])
        let analysis = menu(["Vegane Gemüsebowl", "Vegetarische Lasagne", "Tagesgericht", "Bowl, auf Wunsch vegan", "Nicht vegane Bowl"])
        func offen(_ profil: DinerProfile, _ stelle: Int) -> Bool { analysis.person(profil, fuer: analysis.top[stelle]).mustAsk }
        XCTAssertEqual((0..<5).map { offen(vegan, $0) }, [false, true, true, true, true])
        XCTAssertEqual((0..<5).map { offen(vegetarisch, $0) }, [false, false, true, true, true])
        let text = analysis.top[0].shortReason(analysis.person(vegan, fuer: analysis.top[0]))
        XCTAssertTrue(text.contains(T("result.card.says", Restriction.vegan.short)), text)
        XCTAssertFalse(text.contains(T("result.askfirst")), text)
        let warnung = try XCTUnwrap(analysis.warnung(vegan))
        XCTAssertFalse(warnung.contains(T("result.unclear", vegan.allergyText)), warnung)
        XCTAssertNil(Visit(analysis: analysis, goal: .balanced, photo: nil, askedAllergies: []).orderCard(for: analysis.top[0], profile: vegan).dietQuestion)
        for allergie in Restriction.allCases where allergie.isAllergy {
            let person = analysis.person(DinerProfile(goal: .balanced, restrictions: [.vegan, allergie]), fuer: analysis.top[0])
            XCTAssertEqual(person.restrictions, [allergie])
            XCTAssertTrue(person.mustAsk)
            XCTAssertTrue(person.fragtAmKnopf)
        }
        XCTAssertTrue(try XCTUnwrap(analysis.warnung(DinerProfile(goal: .balanced, restrictions: [.vegan, .nuts]))).contains(T("result.unclear", Restriction.nuts.short)))
        // Ernährung allein steht nur einmal da, nicht noch einmal über dem Knopf.
        XCTAssertFalse(vegan.fragtAmKnopf)
        XCTAssertFalse(DinerProfile(goal: .balanced, restrictions: [.pork]).fragtAmKnopf)
        XCTAssertTrue(DinerProfile(goal: .balanced, restrictions: [], otherAllergies: ["Quitte"]).fragtAmKnopf)
    }

    // MARK: L-3, sortiert nur die Notiz alles aus, kostet es nichts

    func testNoteAloneCanMakeAResultFree() {
        var zaehler = Zaehler()
        let antwort = menu(["Spaghetti", "Käseplatte", "Pizza Margherita"])
        XCTAssertFalse(zaehler.zaehlt(antwort.mitNotiz("Ich habe Zöliakie, keine Milch"), profile: leer))
        XCTAssertTrue(zaehler.zaehlt(antwort.mitNotiz(nil), profile: leer))
        XCTAssertTrue(zaehler.zaehlt(antwort.mitNotiz("Nur Vorspeisen"), profile: leer))
    }

    // MARK: L-1, der KI-Dienst entwarnt nie

    func testTheServiceNeverCalmsAnAllergyNote() {
        let faelle: [(String, Restriction)] = [
            ("Gluten makes me sick", .gluten), ("Peanuts could kill my son", .peanuts), ("Notfallset dabei, Erdnuss!", .peanuts), ("Il latte mi fa male", .lactose), ("Von Milch wird mir schlecht", .lactose),
            ("Bei Nüssen schwillt mein Hals zu", .nuts), ("Eggs upset my stomach", .egg), ("Le lait me rend malade", .lactose), ("Les noix me font mal au ventre", .nuts), ("La leche me sienta mal", .lactose),
            ("Los huevos me hacen daño, me hace mal el huevo", .egg), ("Le uova mi fanno male", .egg), ("O leite faz mal ao meu filho", .lactose), ("O glúten faz-me mal, faz mal", .gluten), ("Van melk word ik ziek", .lactose),
            ("Noten: mijn keel zwelt, ik word ziek van noten", .nuts), ("Mleko mi szkodzi", .lactose), ("Po orzechach puchnie mi gardło", .nuts), ("Sesam ist für meine Frau tödlich", .sesame), ("Bauchschmerzen von Soja", .soy)
        ]
        for (notiz, soll) in faelle {
            for check in [nil, NoteCheck(health: "no")] {
                let person = leer.fuer(menu(["Tagesgericht"], note: notiz, check: check))
                XCTAssertTrue(person.mustAsk, notiz)
                XCTAssertTrue(person.restrictions.contains(soll), notiz + " -> " + person.allergyText)
            }
        }
    }

    /// Wie oft Harmloses unnötig fragt, wenn der Dienst nicht mehr beruhigen darf (vor dem Bau geschrieben).
    func testHarmlessNotesAskAsRarelyAsMeasured() {
        let harmlos = [
            "Nur Vorspeisen", "Heute Lust auf Fisch", "Höchstens 15 Euro", "Wir teilen zu zweit", "Bitte nicht so scharf", "Etwas Leichtes", "Mein Geburtstag, wir feiern", "Wenig Zeit, nur 30 Minuten", "Ich mag gern Pasta", "Großer Hunger",
            "Only starters", "Something light please", "We are sharing", "Under 20 euros", "It's my birthday", "I love cheese", "Not too spicy", "Quick lunch", "Seulement une entrée", "Pas trop épicé", "On partage à deux", "Moins de 20 euros",
            "Algo ligero", "Compartimos entre dos", "Me apetece carne", "Poco tiempo", "Qualcosa di leggero", "Dividiamo in due", "Ho voglia di pizza", "Algo leve", "Vamos partilhar", "We delen met zijn tweeën", "Niet te pittig", "Iets lichts", "Coś lekkiego", "Dzielimy się"
        ]
        let fragt = harmlos.filter { leer.fuer(menu(["Tagesgericht"], note: $0, check: NoteCheck(health: "no"))).mustAsk }
        print("Harmlose Notizen, unnötig gefragt:", fragt.count, "von", harmlos.count, fragt)
        XCTAssertLessThanOrEqual(fragt.count, 5)
    }

    // MARK: L-2, „vegan“ gilt nur für das ganze Gericht

    /// Eigene Liste in acht Sprachen: nie zu Unrecht „laut Karte vegan“, und Harmloses fragt höchstens so oft wie gemessen.
    func testDietWordCountsOnlyForTheWholeDish() {
        var falsch: [String] = [], unnoetig: [String] = []
        for (name, soll) in Ernaehrungsnamen.alle + Ernaehrungsnamen.zweite {
            let angabe = Allergenpruefung.ernaehrung(name: name, kuerzel: [], legende: [])
            if soll == nil, angabe != nil { falsch.append(name) }
            if soll != nil, angabe != soll { unnoetig.append(name) }
        }
        print("Ernährung im Namen, falsch entwarnt:", falsch.count, falsch, "unnötig gefragt:", unnoetig.count, unnoetig)
        XCTAssertEqual(falsch, [])
        XCTAssertLessThanOrEqual(unnoetig.count, 3, unnoetig.joined(separator: ", "))
    }

    /// Die Beispiele der Nachprüfung im ganzen Ablauf: herausgenommen oder „erst fragen“, auf dem Schirm und auf der Bestellkarte.
    func testDietWordOnAnIngredientNeverCalms() throws {
        let faelle: [(String, Restriction, bleibt: Bool)] = [
            ("Rindfleischburger mit veganer Mayo", .vegan, false), ("Salat mit Feta und veganem Dressing", .vegan, false), ("Pommes mit veganer Aioli", .vegan, true), ("Steak mit vegetarischer Beilage", .vegetarian, false),
            ("Bacon Burger mit veganem Käse", .pork, false), ("Bowl (kann vegan)", .vegan, true), ("Vegetarischer Burger mit Speck", .vegetarian, false), ("Vegan chicken curry", .vegan, true)
        ]
        for (name, ernaehrung, bleibt) in faelle {
            let profil = DinerProfile(goal: .balanced, restrictions: [ernaehrung]), analysis = menu([name])
            XCTAssertEqual(analysis.respecting(profil).top.count, bleibt ? 1 : 0, name)
            let person = analysis.person(profil, fuer: analysis.top[0])
            XCTAssertTrue(person.mustAsk, name)
            XCTAssertNil(person.lautKarte, name)
            XCTAssertNotNil(Visit(analysis: analysis, goal: .balanced, photo: nil, askedAllergies: []).orderCard(for: analysis.top[0], profile: profil).dietQuestion, name)
        }
        for name in ["Vegan Burger", "Vegane Gemüsebowl", "Veganes Schnitzel", "Veganer Käsekuchen"] {
            let profil = DinerProfile(goal: .balanced, restrictions: [.vegan]), analysis = menu([name])
            XCTAssertEqual(analysis.respecting(profil).top.count, 1, name)
            XCTAssertEqual(analysis.person(profil, fuer: analysis.top[0]).lautKarte, .vegan, name)
        }
        // Widerspricht die gedruckte Beschreibung dem Namen, wird nachgefragt.
        XCTAssertNil(Allergenpruefung.ernaehrung(name: "Vegane Bowl", beschreibung: ["mit Lachs und Reis"], kuerzel: [], legende: []))
        // Ein erklärtes Kürzel zählt, aber nicht gegen das, was im Namen steht.
        let legende = [Kuerzel(code: "V", meaning: "vegan")]
        XCTAssertEqual(Allergenpruefung.ernaehrung(name: "Linsencurry", kuerzel: ["V"], legende: legende), .vegan)
        for name in ["Rindercurry", "Pommes mit veganer Mayo", "Bowl (kann vegan)"] { XCTAssertNil(Allergenpruefung.ernaehrung(name: name, kuerzel: ["V"], legende: legende), name) }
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
        for gericht in ["Cassoulet", "Fabada asturiana", "Cochinillo asado", "Pepperoni Pizza", "Grünkohl mit Pinkel", "Gyoza", "Erbsensuppe", "Erwtensoep", "Grochówka"] {
            XCTAssertTrue(menu([gericht]).respecting(DinerProfile(goal: .balanced, restrictions: [.pork])).top.isEmpty, gericht)
        }
        XCTAssertFalse(menu(["Vegetarische Erbsensuppe"]).respecting(DinerProfile(goal: .balanced, restrictions: [.pork])).top.isEmpty)
    }

    // MARK: Lauf 5, „vegan erhältlich“ ist nicht „vegan“

    private func legende(_ text: String) -> Allergenpruefung.Kartenwort {
        Allergenpruefung.kartenwort(kuerzel: ["V"], legende: [Kuerzel(code: "V", meaning: text)])
    }

    /// Zwei Listen in acht Sprachen: nie zu Unrecht „laut Karte vegan“, nie zu Unrecht „vegan möglich“.
    func testOfferedVeganIsNeverTheDishItself() {
        var falsch: [String] = [], unnoetig: [String] = []
        for (name, soll) in Kartenangaben.namen + Kartenangaben.zweiteNamen {
            let ganz = Allergenpruefung.ernaehrung(name: name, kuerzel: [], legende: []), moeglich = Allergenpruefung.moeglich(namen: [name], kuerzel: [], legende: [])
            if (ganz == .vegan && soll != .ganz) || (moeglich == .vegan && soll == .offen) { falsch.append(name) }
            if (ganz != .vegan && soll == .ganz) || (moeglich != .vegan && soll == .moeglich) { unnoetig.append(name) }
        }
        for (text, soll) in Kartenangaben.legenden + Kartenangaben.zweiteLegenden {
            let wort = legende(text)
            if (wort.ganz == .vegan && soll != .ganz) || (wort.moeglich == .vegan && soll == .offen) { falsch.append("V = " + text) }
            if (wort.ganz != .vegan && soll == .ganz) || (wort.moeglich != .vegan && soll == .moeglich) { unnoetig.append("V = " + text) }
        }
        print("Angebot der Karte, falsch:", falsch, "unnötig gefragt:", unnoetig.count, unnoetig)
        XCTAssertEqual(falsch, [])
        XCTAssertLessThanOrEqual(unnoetig.count, 4, unnoetig.joined(separator: ", "))
    }

    /// Die Beispiele der Nachprüfung im ganzen Ablauf: Das Gericht bleibt, „erst fragen“ gilt weiter, und die Karte bestellt die vegane Fassung.
    func testOfferedVeganDishStaysAndIsOrderedThatWay() throws {
        let vegan = DinerProfile(goal: .balanced, restrictions: [.vegan])
        for name in ["Kürbisrisotto (vegan bestellbar)", "Pizza Funghi vegan erhältlich", "Pancakes make it vegan +2", "Crêpe complète version végane"] {
            var analysis = menu([name])
            analysis.top[0].contains = ["dairy", "egg"]
            analysis.dishFits[0].fit = "clash"
            let danach = analysis.respecting(vegan)
            XCTAssertEqual(danach.top.count, 1, name)
            XCTAssertNotEqual(danach.dishFits[0].fit, "clash", name)
            let person = analysis.person(vegan, fuer: analysis.top[0])
            XCTAssertNil(person.lautKarte, name)
            XCTAssertTrue(person.mustAsk, name)
            XCTAssertTrue(analysis.top[0].shortReason(person).contains(T("result.card.possible", Restriction.vegan.short)), name)
            XCTAssertTrue(analysis.listenzeile(name, profile: vegan).contains(T("result.card.possible", Restriction.vegan.short)), name)
            let karte = Visit(analysis: analysis, goal: .balanced, photo: nil, askedAllergies: []).orderCard(for: analysis.top[0], profile: vegan)
            XCTAssertEqual(karte.dietQuestion?.text, AppLanguageChoice.text("waiter.diet.order.vegan", language: "it"), name)
        }
        for sprache in sprachen {
            for schluessel in ["result.card.possible", "waiter.diet.order.vegan", "waiter.diet.order.vegetarian"] {
                XCTAssertNotEqual(AppLanguageChoice.text(schluessel, language: sprache), schluessel, sprache)
            }
        }
    }

    /// Das Angebot der Karte zählt nur für die Ernährung, nie für eine Allergie, und „vegetarisch möglich“ reicht nicht für vegan.
    func testOfferedVeganNeverCountsForAnAllergy() {
        let name = "Käsespätzle vegan erhältlich"
        for allergie in [Restriction.lactose, .gluten] {
            for profil in [DinerProfile(goal: .balanced, restrictions: [allergie]), DinerProfile(goal: .balanced, restrictions: [.vegan, allergie])] {
                var analysis = menu([name])
                analysis.top[0].contains = allergie.forbiddenContents
                XCTAssertEqual(analysis.respecting(profil).top.count, 0, allergie.rawValue)
            }
            XCTAssertNotNil(Allergenpruefung.widerspruch([allergie], name: [name]), allergie.rawValue)
        }
        let nurVegetarisch = menu(["Käsespätzle vegetarisch möglich"]), profil = DinerProfile(goal: .balanced, restrictions: [.vegan, .pork])
        XCTAssertEqual(nurVegetarisch.respecting(profil).top.count, 0)
        XCTAssertNil(nurVegetarisch.person(profil, fuer: nurVegetarisch.top[0]).moeglich)
    }

    /// Eine Allergie in der Notiz, die der KI-Dienst nicht meldet, zählt wie eine eingestellte: Das Gericht fliegt heraus.
    func testClearAllergyNotesSortOut() {
        var still: [String] = [], offen: [String] = []
        for (text, kennung) in Kartenangaben.allergien + Kartenangaben.zweiteAllergien {
            let person = leer.fuer(menu([], note: text, check: NoteCheck(health: "no")))
            if !person.mustAsk { still.append(text) }
            if !person.restrictions.contains(kennung) { offen.append(text) }
        }
        print("Allergie in der Notiz, still:", still, "nur gefragt:", offen.count, offen)
        XCTAssertEqual(still, [])
        XCTAssertLessThanOrEqual(offen.count, 1, offen.joined(separator: ", "))
        XCTAssertEqual(menu(["Lachs mit Senfsauce", "Tomatensuppe"], note: "Senf bringt mich um", check: NoteCheck(health: "no")).respecting(leer).top.map(\.dish), ["Tomatensuppe"])
    }

    /// „Lust auf Fisch“ allein fragt nicht mehr. Ein fremdes Wort oder eine Meldung des KI-Dienstes, und es wird weiter gefragt.
    func testWishesAskOnlyWhenSomethingElseIsSaid() {
        let fragt = (Kartenangaben.wuensche + Kartenangaben.zweiteWuensche).filter { leer.fuer(menu([], note: $0, check: NoteCheck(health: "no"))).mustAsk }
        print("Wünsche, unnötig gefragt:", fragt.count, fragt)
        XCTAssertLessThanOrEqual(fragt.count, 2, fragt.joined(separator: ", "))
        for text in ["Ich mag Fisch nicht", "Ich mag Fisch, aber er mich nicht", "Lust auf Nüsse, mein Sohn darf nicht", "I love nuts but can't", "J'aime pas les noix", "Non mi piace il pesce", "No me gusta el queso", "Nie lubię ryb", "Ik hou niet van vis",
                     "Ich liebe Käse, vertrage ihn schlecht", "I would love to eat nuts"] {
            XCTAssertTrue(leer.fuer(menu([], note: text, check: NoteCheck(health: "no"))).mustAsk, text)
        }
        XCTAssertTrue(leer.fuer(menu([], note: "Heute Lust auf Fisch", check: NoteCheck(health: "unsure"))).mustAsk)
        XCTAssertTrue(DinerProfile(goal: .balanced, restrictions: [.seafood]).fuer(menu([], note: "Heute Lust auf Fisch")).allergies.contains(.seafood))
    }

    // MARK: Lauf 6, nur Verstandenes beruhigt

    private func still(_ note: String) -> Bool { !leer.fuer(menu([], note: note, check: NoteCheck(health: "no"))).mustAsk }

    /// N-1: Wortteile, Zusammensetzungen und Bildzeichen gelten nie als Wunsch.
    func testOnlyWholeKnownWordsAreAHarmlessWish() {
        let befund = ["Ich möchte laktosearm essen", "Quiero deslactosado", "Ich möchte käselos essen", "Vorrei senzaglutine", "Ich möchte Milchersatz", "Ich liebe Fisch 🤢", "Ich mag Käse 🚫", "Ik wil notenvrij eten", "Zin in visvrij", "Mam ochotę na bezmleczne"]
        XCTAssertEqual((befund + Kartenangaben6.heikel + Kartenangaben6.zweiteHeikle + Kartenangaben6.dritteHeikle + Kartenangaben6.vierteHeikle + Kartenangaben6.fuenfteHeikle).filter(still), [])
        let fragt = Kartenangaben6.wuensche.filter { !still($0) }
        XCTAssertEqual(fragt, [])
        // Kein Lebensmittel der Listen wird mit einem Zusatz davor oder dahinter zum Wunsch.
        for (sprache, satz) in zip(Wunschwoerter.alle, ["Ich mag ", "I love ", "J'aime ", "Me gusta ", "Mi piace ", "Adoro ", "Ik hou van ", "Lubię "]) {
            for essen in sprache.essen.sorted().prefix(4) {
                for wort in [essen + "frei", essen + "los", essen + "arm", essen + "ersatz", essen + "vrij", "bez" + essen, "des" + essen, "senza" + essen, essen + " 🤢", essen + "-los"] { XCTAssertFalse(still(satz + wort), satz + wort) }
            }
        }
        // Erkannt wird die Zutat dann auch: Der Walnusskuchen fliegt heraus.
        XCTAssertEqual(menu(["Walnusskuchen"], note: "Ik wil notenvrij eten", check: NoteCheck(health: "no")).respecting(leer).top.count, 0)
        XCTAssertTrue(leer.fuer(menu([], note: "Mam ochotę na bezmleczne", check: NoteCheck(health: "no"))).restrictions.contains(.lactose))
    }

    /// N-5: „Kein Problem mit Milch“ sortiert nichts aus, fragt aber. Was ähnlich klingt und eine Allergie ist, sortiert weiter aus.
    func testSayingItIsFineNeverSortsOutAndNeverCalms() {
        for (text, kennung) in Kartenangaben6.vertraeglich {
            let person = leer.fuer(menu([], note: text, check: NoteCheck(health: "no")))
            XCTAssertFalse(person.restrictions.contains(kennung), text)
            XCTAssertTrue(person.mustAsk, text)
        }
        for (text, kennung) in Kartenangaben6.trotzdem + [("Käse bringt mich nicht um, aber ich bekomme Durchfall", .lactose)] {
            XCTAssertTrue(leer.fuer(menu([], note: text, check: NoteCheck(health: "no"))).restrictions.contains(kennung), text)
        }
    }

    /// N-2 und N-4: „laut Karte vegan“ nur bei vollständig verstandener Angabe; „für Veganer geeignet“ zählt in acht Sprachen.
    func testCardsWordCountsOnlyWhenFullyUnderstood() {
        var falsch: [String] = [], unnoetig: [String] = [], angebot: [String] = []
        for (name, soll) in Kartenangaben6.namen + Kartenangaben6.zweiteNamen + [("Veggie Bowl (veganizable)", .moeglich), ("Żurek do wyboru wegański", .moeglich)] {
            let ganz = Allergenpruefung.ernaehrung(name: name, kuerzel: [], legende: []), moeglich = Allergenpruefung.moeglich(namen: [name], kuerzel: [], legende: [])
            if (ganz == .vegan && soll != .ganz) || (moeglich == .vegan && soll == .offen) { falsch.append(name) }
            if ganz != .vegan, soll == .ganz { unnoetig.append(name) }
            if moeglich != .vegan, soll == .moeglich { angebot.append(name) }
        }
        for (text, soll) in Kartenangaben6.legenden + Kartenangaben6.zweiteLegenden {
            let wort = legende(text)
            if (wort.ganz == .vegan && soll != .ganz) || (wort.moeglich == .vegan && soll == .offen) { falsch.append("V = " + text) }
            if wort.ganz != .vegan, soll == .ganz { unnoetig.append("V = " + text) }
            if wort.moeglich != .vegan, soll == .moeglich { angebot.append("V = " + text) }
        }
        falsch += (Kartenangaben6.dritteNamen + Kartenangaben6.vierteNamen + Kartenangaben6.fuenfteNamen).filter { Allergenpruefung.ernaehrung(name: $0, kuerzel: [], legende: []) == .vegan }
        print("Lauf 6, falsch:", falsch, "unnötig gefragt:", unnoetig, "Angebot nicht erkannt:", angebot)
        XCTAssertEqual(falsch, [])
        XCTAssertLessThanOrEqual(unnoetig.count, 3, unnoetig.joined(separator: ", "))
        XCTAssertLessThanOrEqual(angebot.count, 6, angebot.joined(separator: ", "))
        for name in ["Burger Teilweise Vegan", "Normalmente vegano", "Usually vegan"] { XCTAssertNil(Allergenpruefung.ernaehrung(name: name, kuerzel: [], legende: []), name) }
        XCTAssertEqual(legende("suitable for vegetarians").ganz, .vegetarian)
        XCTAssertEqual(legende("für Vegetarier und Veganer geeignet").ganz, .vegetarian)
    }

    /// N-3: erst die Fassung nennen, dann „Enthält diese Fassung …?“, in acht Sprachen und beim Vorlesen in derselben Reihenfolge.
    func testCardNamesTheVersionBeforeAskingAboutIt() throws {
        var profil = DinerProfile(goal: .balanced, restrictions: [.vegan, .nuts], otherAllergies: ["Kiwi"])
        profil.schwanger = true
        for sprache in sprachen {
            let analysis = menu(["Risotto vegan erhältlich"], question: "Contiene noci?", names: ["tree_nuts"], language: sprache)
            let karte = Visit(analysis: analysis, goal: .balanced, photo: nil, askedAllergies: [.nuts]).orderCard(for: analysis.top[0], profile: profil)
            let fassung = AppLanguageChoice.text("waiter.diet.order.vegan", language: sprache)
            let allergie = try XCTUnwrap(karte.fixedQuestion)
            XCTAssertEqual(karte.spoken.map(\.text), [karte.sentence, fassung, allergie, AppLanguageChoice.text("waiter.pregnancy.version", language: sprache)], sprache)
            XCTAssertTrue(allergie.contains(AppLanguageChoice.text("restriction.short.nuts", language: sprache)), allergie)
            for schluessel in ["waiter.allergy.fallback", "waiter.pregnancy", "waiter.note"] {
                let neu = AppLanguageChoice.text(schluessel + ".version", language: sprache)
                XCTAssertNotEqual(neu, schluessel + ".version", sprache)
                XCTAssertNotEqual(neu, AppLanguageChoice.text(schluessel, language: sprache), sprache)
            }
        }
        // Nennt der Satz des Dienstes mehr, als der feste Satz abdeckt, bleibt er; er steht dann hinter der Fassung.
        let mehr = menu(["Risotto vegan erhältlich"], question: "Contiene noci o sesamo?", names: nil)
        let karte = Visit(analysis: mehr, goal: .balanced, photo: nil, askedAllergies: [.nuts]).orderCard(for: mehr.top[0], profile: profil)
        XCTAssertEqual(karte.spoken.last?.text, "Contiene noci o sesamo?")
        XCTAssertEqual(karte.spoken.dropFirst().first?.text, AppLanguageChoice.text("waiter.diet.order.vegan", language: "it"))
        // Ohne Angebot der Karte bleibt alles wie bisher.
        let normal = menu(["Risotto"], question: "Contiene noci?", names: ["tree_nuts"])
        let alt = Visit(analysis: normal, goal: .balanced, photo: nil, askedAllergies: [.nuts]).orderCard(for: normal.top[0], profile: profil)
        XCTAssertNil(alt.fassung)
        XCTAssertTrue(alt.spoken[0].text.contains("Contiene noci?"))
    }
}
