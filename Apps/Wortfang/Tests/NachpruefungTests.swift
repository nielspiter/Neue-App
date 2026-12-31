import XCTest
import PhotoCore
@testable import Wortfang

/// Ein Test je Punkt der Nachprüfung vom 27.12.2026 (N1, N2, K1 bis K9 und die beiden kleinen Verluste).
final class NachpruefungTests: XCTestCase {
    private func date(_ day: Int, _ hour: Int = 12) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    private func wort(_ lemma: String, _ artikel: String = "il", _ sprache: String = "it", bedeutung: String? = nil,
                      mehrzahl: String = "", geschlecht: String? = nil, satz: String = "") -> WordCard {
        WordCard(language: sprache, lemma: lemma, article: artikel, plural: mehrzahl, example: satz,
                 exampleTranslation: satz.isEmpty ? "" : "Satz", translation: bedeutung ?? "de-\(lemma)", confidence: "high",
                 needsReview: false, due: date(1), gender: geschlecht)
    }

    private func gefangen(_ lemma: String, _ artikel: String, mehrzahl: String = "", geschlecht: String = "", bedeutung: String = "") throws -> CaughtWord {
        let felder = ["lemma": lemma, "article": artikel, "plural": mehrzahl, "gender": geschlecht, "translation": bedeutung, "confidence": "high"]
        return try JSONDecoder().decode(CaughtWord.self, from: JSONSerialization.data(withJSONObject: felder))
    }

    private func speicher() -> (store: WortSpeicher, ordner: URL) {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        return (WortSpeicher(folder: ordner), ordner)
    }

    private func aufgabe(_ word: WordCard, _ art: UebungsArt = .bedeutung, _ optionen: [WordCard] = []) -> Uebung {
        Uebung(art: art, ziel: word, optionen: optionen, loesung: [], kacheln: [], istWiederholung: false)
    }

    // MARK: N1 Ohne Netzdienst kein Beispiel als eigenes Ergebnis

    private func leereEinstellungen() throws -> (UserDefaults, String) {
        let name = "wortfang.test.\(UUID().uuidString)"
        return (try XCTUnwrap(UserDefaults(suiteName: name)), name)
    }

    func testExampleOnlyOnRequest() throws {
        let (defaults, name) = try leereEinstellungen()
        defer { defaults.removePersistentDomain(forName: name) }
        XCTAssertNil(DemoDaten.beispiel(defaults: defaults), "Ohne Verlangen kein Beispiel")
        defaults.set(true, forKey: "shotScan")
        XCTAssertNotNil(DemoDaten.beispiel(defaults: defaults))
    }

    @MainActor
    func testWithoutServiceTheAppSaysSoAndCountsNothing() async throws {
        let (defaults, name) = try leereEinstellungen()
        defer { defaults.removePersistentDomain(forName: name) }
        let client = AnalysisClient(appID: "wortfang", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""),
                                    demoResult: DemoDaten.beispiel(defaults: defaults))
        do {
            let _: CaptureResult = try await client.analyze(CaptureResult.self, imageJPEG: Data([1]))
            XCTFail("Ohne Netzdienst darf kein Ergebnis kommen")
        } catch AnalysisError.notConfigured {
            // Der Kern zählt ein Gratis-Foto erst nach einem Ergebnis; hier gibt es keins.
        }
    }

    // MARK: N2 Datenschutz-Angaben für Apple

    func testPrivacyFileNamesBothReasons() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let inhalt = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let arten = try XCTUnwrap(inhalt["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        var gruende: [String: [String]] = [:]
        for art in arten {
            gruende[art["NSPrivacyAccessedAPIType"] as? String ?? ""] = art["NSPrivacyAccessedAPITypeReasons"] as? [String]
        }
        XCTAssertEqual(gruende["NSPrivacyAccessedAPICategoryUserDefaults"], ["CA92.1", "1C8F.1"])
        XCTAssertEqual(gruende["NSPrivacyAccessedAPICategoryFileTimestamp"], ["C617.1"])
    }

    // MARK: K1 Korrektur ändert alles zusammen

    func testCorrectedArticleChangesGenderPluralAndSentence() {
        let alt = wort("problema", "la", "es", mehrzahl: "las problemas", geschlecht: "f", satz: "La problema es grande.")
        var neu = alt
        neu.article = "el"
        let fertig = neu.berichtigt(aus: alt)
        XCTAssertEqual(Spickzettel.geschlecht(artikel: fertig.article, lemma: fertig.lemma, mehrzahl: fertig.plural, sprache: "es", angabe: fertig.gender), "gender.m")
        XCTAssertNil(fertig.geschlechtKurz, "Kein „f.“ mehr hinter dem Wort")
        XCTAssertEqual(fertig.plural, "los problemas")
        XCTAssertTrue(fertig.example.isEmpty, "Der Satz mit dem falschen Artikel fällt weg")
    }

    func testCorrectionKeepsWhatIsStillTrue() {
        // Nur der Artikel wird verkürzt: Geschlecht, Mehrzahl und Satz bleiben.
        let acqua = wort("acqua", "la", mehrzahl: "le acque", geschlecht: "f", satz: "La acqua è fredda.")
        var kurz = acqua
        kurz.article = "l'"
        let fertig = kurz.berichtigt(aus: acqua)
        XCTAssertEqual(fertig.gender, "f")
        XCTAssertEqual(fertig.plural, "le acque")
        XCTAssertEqual(fertig.example, "L'acqua è fredda.")
        // el agua bleibt weiblich.
        let agua = wort("agua", "la", "es", mehrzahl: "las aguas", geschlecht: "f")
        var el = agua
        el.article = "el"
        XCTAssertEqual(el.berichtigt(aus: agua).gender, "f")
        XCTAssertEqual(el.berichtigt(aus: agua).plural, "las aguas")
        // Eigene Eingaben gehen immer vor.
        var eigen = agua
        eigen.article = "el"
        eigen.plural = "las aguas frías"
        XCTAssertEqual(eigen.berichtigt(aus: agua).plural, "las aguas frías")
        // Anderes Wort: nichts vom alten bleibt.
        var anders = acqua
        anders.lemma = "birra"
        let neu = anders.berichtigt(aus: acqua)
        XCTAssertNil(neu.gender)
        XCTAssertTrue(neu.plural.isEmpty && neu.example.isEmpty && neu.exampleTranslation.isEmpty)
    }

    func testCorrectionReachesTheSameWordInOtherPhotos() throws {
        let (store, ordner) = speicher()
        defer { try? FileManager.default.removeItem(at: ordner) }
        let a = store.addScene(title: "A", language: "es", words: [wort("problema", "la", "es", geschlecht: "f")], image: nil, now: date(2))
        let b = store.addScene(title: "B", language: "es", words: [wort("problema", "la", "es", geschlecht: "f")], image: nil, now: date(2))
        let alt = try XCTUnwrap(a.words.first)
        var neu = alt
        neu.article = "el"
        store.update(neu.berichtigt(aus: alt))
        let andere = try XCTUnwrap(store.scene(id: b.id)?.words.first)
        XCTAssertEqual(andere.display, "el problema")
        XCTAssertNil(andere.gender)
    }

    // MARK: K2 Falsche Artikel fragen nach

    func testContradictionsAskInsteadOfTeaching() throws {
        let falsch: [(String, CaughtWord)] = [
            ("de", try gefangen("Tasse", "der", mehrzahl: "die Tassen")), ("de", try gefangen("Mädchen", "die")),
            ("es", try gefangen("problema", "la")), ("es", try gefangen("agua", "la")), ("nl", try gefangen("huis", "de")),
            ("de", try gefangen("Tasse", "")), ("de", try gefangen("Löffel", "das", geschlecht: "m")),
            ("es", try gefangen("agua", "el", mehrzahl: "los aguas", geschlecht: "f")), ("it", try gefangen("forchetta", "la", mehrzahl: "gli forchette")),
            ("it", try gefangen("forchetta", "", mehrzahl: "forchette")), ("fr", try gefangen("station", "le")), ("nl", try gefangen("kopje", "de"))
        ]
        for (sprache, wort) in falsch {
            XCTAssertTrue(wort.brauchtPruefung(sprache: sprache), "\(sprache) \(wort.display)")
            XCTAssertTrue(wort.card(language: sprache, now: date(1)).needsReview, "\(sprache) \(wort.display)")
        }
        let richtig: [(String, CaughtWord)] = [
            ("de", try gefangen("Tasse", "die", mehrzahl: "die Tassen", geschlecht: "f")), ("de", try gefangen("Kuchen", "der", mehrzahl: "die Kuchen", geschlecht: "m")),
            ("es", try gefangen("agua", "el", mehrzahl: "las aguas", geschlecht: "f")), ("es", try gefangen("mano", "la", mehrzahl: "las manos", geschlecht: "f")),
            ("it", try gefangen("uovo", "l'", mehrzahl: "le uova", geschlecht: "m")), ("it", try gefangen("dito", "il", mehrzahl: "le dita", geschlecht: "m")),
            ("nl", try gefangen("huis", "het", mehrzahl: "de huizen", geschlecht: "n")), ("en", try gefangen("cup", "the", mehrzahl: "cups")),
            ("fr", try gefangen("eau", "l'", mehrzahl: "les eaux", geschlecht: "f")), ("pl", try gefangen("kubek", "", mehrzahl: "kubki", geschlecht: "m")),
            ("es", try gefangen("abierto", "", bedeutung: "geöffnet")), ("de", try gefangen("geöffnet", "")), ("de", try gefangen("Guten Morgen", "")),
            ("de", try gefangen("See", "die", mehrzahl: "die Seen", geschlecht: "f")), ("de", try gefangen("Laptop", "das", geschlecht: "n")),
            ("nl", try gefangen("jacht", "de"))
        ]
        for (sprache, wort) in richtig { XCTAssertFalse(wort.brauchtPruefung(sprache: sprache), "\(sprache) \(wort.display)") }
    }

    func testCheckedWordsRaiseNoAlarm() throws {
        let paket = try XCTUnwrap(Startpaket.laden())
        for sprache in AppSprache.supported {
            let start = paket.szenen(lernsprache: sprache, muttersprache: sprache == "de" ? "en" : "de", now: date(1)).flatMap(\.words)
            let beispiele = BeispielSzenen.alle.flatMap(\.woerter).compactMap { $0.karte(lernsprache: sprache, muttersprache: "de", now: date(1)) }
            XCTAssertFalse(start.isEmpty || beispiele.isEmpty)
            for word in start + beispiele {
                XCTAssertTrue(Artikelpruefung.stimmig(artikel: word.article, lemma: word.lemma, mehrzahl: word.plural, geschlecht: word.gender ?? "",
                                                      uebersetzung: word.translation, sprache: sprache), "\(sprache) \(word.display), \(word.plural), \(word.gender ?? "-")")
            }
        }
        let url = try XCTUnwrap(DemoDaten.ergebnisURL)
        let fang = try JSONDecoder().decode(CaptureResult.self, from: Data(contentsOf: url))
        XCTAssertEqual(fang.items.filter { $0.brauchtPruefung(sprache: DemoDaten.sprache) }.count, 1)
    }

    // MARK: K3 Zwei Wörter bleiben zwei

    func testWordsThatDifferOnlyByAccentOrMeaningAreTwo() {
        let paare = [
            (wort("kat", "", "pl", bedeutung: "der Henker"), wort("kąt", "", "pl", bedeutung: "die Ecke")),
            (wort("papa", "la", "es", bedeutung: "die Kartoffel"), wort("papá", "el", "es", bedeutung: "der Papa")),
            (wort("Bank", "die", "de", bedeutung: "the bench"), wort("Bank", "die", "de", bedeutung: "the bank"))
        ]
        for (a, b) in paare {
            XCTAssertEqual(RundenPlan.auswahl([a, b], now: date(10)).count, 2, a.display)
        }
        XCTAssertEqual(RundenPlan.einmalig([wort("tazza", "la", bedeutung: "die Tasse"), wort("Tazza", "la", bedeutung: "Tasse")]).count, 1,
                       "Dasselbe Wort bleibt eins")
        XCTAssertTrue(Eingabe.stimmt("kat", paare[0].1), "Beim Tippen bleibt die Nachsicht")
    }

    // MARK: K4 Löschen in zwei Fotos

    func testDeletingAWordFromAllPhotosOrOnlyOne() throws {
        let (store, ordner) = speicher()
        defer { try? FileManager.default.removeItem(at: ordner) }
        let a = store.addScene(title: "A", language: "it", words: [wort("piatto"), wort("pane")], image: nil, now: date(2))
        let b = store.addScene(title: "B", language: "it", words: [wort("piatto"), wort("pane")], image: nil, now: date(2))
        XCTAssertEqual(store.kopien(von: a.words[0].id).count, 2)
        store.deleteWord(a.words[0].id, ueberall: true)
        XCTAssertFalse(store.words(language: "it").contains { $0.lemma == "piatto" })
        store.deleteWord(a.words[1].id, ueberall: false)
        XCTAssertEqual(store.words(language: "it").map(\.id), [b.words[1].id])
    }

    // MARK: K5 Antwort zählt sofort

    func testAnswerCountsBeforeContinue() throws {
        let (store, ordner) = speicher()
        defer { try? FileManager.default.removeItem(at: ordner) }
        let szene = store.addScene(title: "A", language: "it", words: ["a", "b", "c", "d"].map { wort($0) }, image: nil, now: date(10))
        var wertung = Rundenwertung()
        wertung.werte(aufgabe(szene.words[0]), Antwort(korrekt: false), store: store, now: date(10))
        // Geschlossen ohne „Weiter“ und neu geöffnet.
        let danach = try XCTUnwrap(WortSpeicher(folder: ordner).scene(id: szene.id)?.words.first)
        XCTAssertEqual(danach.dueDay, "2026-12-11", "Falsch beantwortet: morgen wieder dran")
        XCTAssertEqual(wertung.fehler.map(\.id), [szene.words[0].id])
        // Eine zweite Antwort auf dasselbe Wort ändert nichts.
        wertung.werte(aufgabe(szene.words[0]), Antwort(korrekt: true), store: store, now: date(10))
        XCTAssertEqual(wertung.richtig, 0)
        // Paare: jedes Wort für sich, sobald es zugeordnet ist.
        let paare = aufgabe(szene.words[1], .paare, Array(szene.words[1...3]))
        wertung.werte(paare, Antwort(korrekt: false, falsch: [szene.words[2].id], nur: szene.words[2].id), store: store, now: date(10))
        XCTAssertEqual(wertung.bewertet.count, 2)
        XCTAssertFalse(wertung.erledigt(paare))
        for word in szene.words[1...3] {
            wertung.werte(paare, Antwort(korrekt: word.id != szene.words[2].id, falsch: [szene.words[2].id], nur: word.id), store: store, now: date(10))
        }
        XCTAssertTrue(wertung.erledigt(paare))
        XCTAssertEqual(wertung.richtig, 2)
        XCTAssertEqual(wertung.fehler.count, 2)
    }

    // MARK: K6 Angefangene Runde

    func testInterruptedRoundContinues() throws {
        let (store, ordner) = speicher()
        defer { try? FileManager.default.removeItem(at: ordner) }
        store.addScene(title: "A", language: "it", words: (0..<20).map { wort("wort\($0)") }, image: nil, now: date(10))
        let runde = store.stand(language: "it", minuten: 5, now: date(10)).runde
        XCTAssertEqual(runde.count, 8)
        store.beginneRunde(runde.map(\.id), language: "it", now: date(10))
        XCTAssertEqual(store.stand(language: "it", minuten: 5, now: date(10)).zahl, 8, "Nur geöffnet: nichts ändert sich")
        for word in runde.prefix(7) { store.answer(word.id, correct: true, now: date(10)) }
        for quelle in [store, WortSpeicher(folder: ordner)] {
            let stand = quelle.stand(language: "it", minuten: 5, now: date(10, 18))
            XCTAssertEqual(stand.runde.map(\.id), [runde[7].id], "Nach sieben von acht fehlt eins")
            XCTAssertFalse(stand.fertig)
        }
        XCTAssertEqual(store.stand(language: "it", minuten: 5, now: date(11)).zahl, 8, "Morgen gilt wieder der normale Plan")
        store.answer(runde[7].id, correct: true, now: date(10))
        store.finishRound(language: "it", now: date(10))
        XCTAssertTrue(store.stand(language: "it", minuten: 5, now: date(10)).fertig)
        XCTAssertTrue(store.angefangen.isEmpty)
    }

    // MARK: K7 Runden je Lernsprache

    func testRoundsCountPerLanguage() throws {
        let (store, ordner) = speicher()
        defer { try? FileManager.default.removeItem(at: ordner) }
        for sprache in ["it", "es"] {
            store.addScene(title: sprache, language: sprache, words: (0..<10).map { wort("w\($0)", sprache == "it" ? "il" : "el", sprache) }, image: nil, now: date(10))
        }
        store.finishRound(language: "it", now: date(10))
        for quelle in [store, WortSpeicher(folder: ordner)] {
            XCTAssertTrue(quelle.stand(language: "it", minuten: 5, now: date(10)).fertig)
            XCTAssertFalse(quelle.stand(language: "es", minuten: 5, now: date(10)).fertig, "Spanisch ist noch offen")
            XCTAssertEqual(quelle.roundsToday(now: date(10)), 1, "Serie und Erinnerung zählen gemeinsam")
        }
    }

    func testOldRoundsKeepCounting() throws {
        let (store, ordner) = speicher()
        defer { try? FileManager.default.removeItem(at: ordner) }
        let szene = store.addScene(title: "A", language: "it", words: [wort("piatto")], image: nil, now: date(10))
        store.answer(szene.words[0].id, correct: true, now: date(10))
        store.finishRound(now: date(9))
        store.finishRound(now: date(10))
        // Datei wie in der Fassung davor: ohne Sprache je Runde.
        let datei = ordner.appendingPathComponent("wortfang.json")
        var inhalt = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: datei)) as? [String: Any])
        inhalt["rundenSprachen"] = nil
        inhalt["angefangen"] = nil
        try JSONSerialization.data(withJSONObject: inhalt).write(to: datei)
        let gelesen = WortSpeicher(folder: ordner)
        XCTAssertEqual(gelesen.rundenTage, store.rundenTage, "Keine Runde geht verloren")
        XCTAssertEqual(gelesen.scenes.flatMap(\.words).map(\.box), [1])
        XCTAssertEqual(gelesen.rundenSprachen, ["", "it"], "Am 10. wurde nur Italienisch geübt; der 9. bleibt offen")
        XCTAssertEqual(gelesen.roundsToday(language: "es", now: date(10)), 0)
        XCTAssertEqual(gelesen.roundsToday(language: "es", now: date(9)), 1, "Unbekanntes zählt wie bisher")
    }

    // MARK: K8 Auch richtig

    func testSynonymAndMissingApostropheAreRight() {
        let uovo = wort("uovo", "l'")
        XCTAssertTrue(Eingabe.stimmt("luovo", uovo))
        XCTAssertTrue(Eingabe.stimmt("l uovo", uovo))
        XCTAssertFalse(Eingabe.stimmt("la uovo", uovo))
        let auto = wort("macchina", "la", bedeutung: "das Auto"), wagen = wort("auto", "l'", bedeutung: "das Auto")
        let zug = wort("treno", bedeutung: "der Zug")
        XCTAssertEqual(Eingabe.auchRichtig("l'auto", fuer: auto, vorrat: [auto, wagen, zug])?.id, wagen.id)
        XCTAssertNil(Eingabe.auchRichtig("treno", fuer: auto, vorrat: [auto, wagen, zug]))
        XCTAssertNil(Eingabe.auchRichtig("la caffè", fuer: wort("caffè"), vorrat: [wort("caffè")]))
    }

    // MARK: K9 Datenblatt nennt alles

    func testDatasheetNamesCountryAndAppLanguage() throws {
        let worte = [
            "de": ("Land", "Sprache der App"), "en": ("country", "app language"), "fr": ("pays", "langue de l’app"), "es": ("país", "idioma de la app"),
            "it": ("Paese", "lingua dell’app"), "pt": ("país", "idioma da app"), "nl": ("land", "taal van de app"), "pl": ("kraj", "język aplikacji")
        ]
        for sprache in AppSprache.supported {
            let (land, app) = try XCTUnwrap(worte[sprache])
            let pfad = try XCTUnwrap(Bundle.main.path(forResource: sprache, ofType: "lproj"))
            let texte = try XCTUnwrap(Bundle(path: pfad))
            for key in ["datasheet.leaves.body", "consent.note"] {
                let text = texte.localizedString(forKey: key, value: nil, table: nil)
                XCTAssertTrue(text.contains(land) && text.contains(app), "\(sprache) \(key)")
            }
            XCTAssertTrue(texte.localizedString(forKey: "datasheet.short", value: nil, table: nil).contains(land), sprache)
        }
    }

    // MARK: Kleine Verluste: Wochenzahl und Dauer

    func testWeekNumberCountsEachComingWordOnce() {
        func geuebt(_ lemma: String, _ tage: Int) -> WordCard {
            var word = wort(lemma)
            word.lastSeen = date(9)
            word.box = 1
            word.due = Wiederholung.tage(tage, ab: date(10))
            return word
        }
        let words = [geuebt("a", -1), geuebt("b", 1), geuebt("b", 1), geuebt("c", 7), geuebt("d", 8), wort("neu")]
        let szene = SceneEntry(title: "A", language: "it", date: date(1), symbol: "photo", words: words)
        let stand = Tagesstand.berechne(szenen: [szene], now: date(10), gemacht: 1, ziel: 1)
        XCTAssertEqual(stand.woche, 3)
    }

    func testRoundLengthFollowsTheNumberOfWords() {
        XCTAssertEqual([1, 4, 7, 8, 12].map { Tagesziel.dauer(woerter: $0) }, [1, 3, 5, 5, 5])
    }
}
