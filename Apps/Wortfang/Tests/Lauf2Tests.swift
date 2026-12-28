import XCTest
import PhotoCore
@testable import Wortfang

/// Lauf 2 vom 28.12.2026: ein Test je Punkt der Entwurfsprüfung (E1 bis E6) und der offenen Reste k1 bis k4.
final class Lauf2Tests: XCTestCase {
    private func date(_ day: Int, _ hour: Int = 12) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    private func gefangen(_ lemma: String, _ artikel: String, mehrzahl: String = "", geschlecht: String = "", bedeutung: String = "",
                          sicher: String = "high") throws -> CaughtWord {
        let felder = ["lemma": lemma, "article": artikel, "plural": mehrzahl, "gender": geschlecht, "translation": bedeutung, "confidence": sicher]
        return try JSONDecoder().decode(CaughtWord.self, from: JSONSerialization.data(withJSONObject: felder))
    }

    private func ersterTag(_ sprache: String) throws -> [SceneEntry] {
        try XCTUnwrap(Startpaket.laden()).szenen(lernsprache: sprache, muttersprache: sprache == "de" ? "en" : "de", now: date(28))
    }

    // MARK: E1 Ergebnis

    func testSaveButtonCountsOnlyWordsThatJoinTheRound() throws {
        let url = try XCTUnwrap(DemoDaten.ergebnisURL)
        var words = try JSONDecoder().decode(CaptureResult.self, from: Data(contentsOf: url)).items
        XCTAssertEqual(words.count, 6)
        XCTAssertEqual(CaughtWord.bereit(words, sprache: DemoDaten.sprache), 5, "Eines ist noch offen")
        XCTAssertEqual(words.map { $0.card(language: DemoDaten.sprache, now: date(1)) }.filter(\.wiederholbar).count, 5, "Dieselbe Zahl kommt in die Runde")
        let offen = try XCTUnwrap(words.firstIndex { $0.brauchtPruefung(sprache: DemoDaten.sprache) })
        words[offen] = words[offen].bestaetigt(sprache: DemoDaten.sprache)
        XCTAssertEqual(CaughtWord.bereit(words, sprache: DemoDaten.sprache), 6)
        XCTAssertTrue(SchildZustand.frage.gefragt && !SchildZustand.frage.rot, "Hervorgehoben, aber nicht rot")
    }

    // MARK: FM1 Größeres Startpaket

    private func speicher(_ folder: URL) -> WortSpeicher { WortSpeicher(folder: folder) }

    private func ordner() -> URL { FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString) }

    /// Eine gespeicherte Datei aus der Zeit vor FM1: 12 Szenen mit den ersten sechs Wörtern, ohne Angabe, was geliefert ist.
    private func alteDatei(_ folder: URL) throws {
        let pack = try XCTUnwrap(Startpaket.laden())
        let erste = Set(pack.scenes.flatMap(\.words).filter { $0.ab == nil }.map(\.id))
        XCTAssertEqual(erste.count, 72)
        speicher(folder).ensureStarterPack(language: "it", native: "de", now: date(1))
        let datei = folder.appendingPathComponent("wortfang.json")
        var inhalt = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: datei)) as? [String: Any])
        inhalt["geliefert"] = nil
        let szenen = try XCTUnwrap(inhalt["scenes"] as? [[String: Any]])
        inhalt["scenes"] = szenen.map { szene -> [String: Any] in
            var szene = szene
            let words = szene["words"] as? [[String: Any]] ?? []
            szene["words"] = words.filter { erste.contains($0["starterID"] as? String ?? "") }
            return szene
        }
        try JSONSerialization.data(withJSONObject: inhalt).write(to: datei)
    }

    private func wort(_ id: String, in store: WortSpeicher) -> WordCard? { store.words(language: "it").first { $0.starterID == id } }

    /// Bestehende Nutzer bekommen die neuen Wörter; ihr Lernstand bleibt, Gelöschtes kommt nicht zurück.
    func testExistingUsersGetNewWordsAndKeepProgress() throws {
        let folder = ordner()
        defer { try? FileManager.default.removeItem(at: folder) }
        try alteDatei(folder)
        let store = speicher(folder)
        XCTAssertEqual(store.words(language: "it").count, 72)
        let kaffee = try XCTUnwrap(wort("cafe.kaffee", in: store))
        store.answer(kaffee.id, correct: true, now: date(2))
        let gelernt = try XCTUnwrap(wort("cafe.kaffee", in: store))
        store.deleteWord(try XCTUnwrap(wort("cafe.zucker", in: store)).id, ueberall: true)
        store.deleteScene(try XCTUnwrap(store.sceneList(language: "it").first { $0.starterID == "zeit" }).id)

        store.ensureStarterPack(language: "it", native: "de", now: date(3))
        XCTAssertEqual(wort("cafe.kaffee", in: store), gelernt, "Lernstand unverändert")
        XCTAssertNotNil(wort("cafe.stuhl", in: store))
        XCTAssertNil(wort("cafe.zucker", in: store), "Gelöschtes Wort bleibt weg")
        XCTAssertFalse(store.sceneList(language: "it").contains { $0.starterID == "zeit" }, "Gelöschte Szene bleibt weg")
        XCTAssertEqual(store.words(language: "it").count, 11 * 8 - 1)

        // Auch nach dem Neustart und beim nächsten Mal ändert sich nichts mehr.
        store.deleteWord(try XCTUnwrap(wort("cafe.stuhl", in: store)).id, ueberall: true)
        let neu = speicher(folder)
        neu.ensureStarterPack(language: "it", native: "de", now: date(4))
        XCTAssertNil(wort("cafe.stuhl", in: neu))
        XCTAssertNil(wort("cafe.zucker", in: neu))
        XCTAssertEqual(neu.words(language: "it").count, 11 * 8 - 2)
        XCTAssertEqual(wort("cafe.kaffee", in: neu)?.box, gelernt.box)
    }

    func testLevelDecidesWhichScenesComeFirst() throws {
        let pack = try XCTUnwrap(Startpaket.laden())
        for (niveau, anzahl) in [("beginner", 12), ("basics", 4), ("good", 4)] {
            let folder = ordner()
            defer { try? FileManager.default.removeItem(at: folder) }
            let store = speicher(folder)
            store.ensureStarterPack(language: "it", native: "de", niveau: niveau, now: date(1))
            let ids = Set(store.sceneList(language: "it").compactMap(\.starterID))
            XCTAssertEqual(ids.count, anzahl, niveau)
            XCTAssertEqual(ids, Set(pack.scenes.filter { ($0.stufe ?? 1) == Startpaket.stufe(niveau: niveau) }.map(\.id)), niveau)
            XCTAssertEqual(store.ausstehend(language: "it"), 20 - anzahl, niveau)
            XCTAssertEqual(Set(pack.reihenfolge(niveau: niveau)).count, 20, "Keine Szene geht verloren")
        }
    }

    /// Nachschub: von selbst, wenn die meisten Wörter geübt sind, und auf Wunsch gleich.
    func testMoreScenesArriveWhenMostWordsArePractised() {
        let folder = ordner()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = speicher(folder)
        store.ensureStarterPack(language: "it", native: "de", now: date(1))
        XCTAssertEqual(store.words(language: "it").count, 96)
        for word in store.words(language: "it").prefix(72) { store.answer(word.id, correct: true, now: date(1)) }
        store.ensureStarterPack(language: "it", native: "de", now: date(1))
        XCTAssertEqual(store.sceneList(language: "it").count, 12, "24 neue Wörter reichen noch")
        if let naechstes = store.words(language: "it").first(where: \.isNew) { store.answer(naechstes.id, correct: true, now: date(1)) }
        store.ensureStarterPack(language: "it", native: "de", now: date(1))
        XCTAssertEqual(store.sceneList(language: "it").count, 16)
        store.holeWeitere(language: "it", native: "de", niveau: "beginner", now: date(1))
        XCTAssertEqual(store.sceneList(language: "it").count, 20)
        XCTAssertEqual(store.ausstehend(language: "it"), 0)
        store.holeWeitere(language: "it", native: "de", niveau: "beginner", now: date(1))
        XCTAssertEqual(store.sceneList(language: "it").count, 20, "Nichts doppelt")
    }

    /// Acht Wörter je Szene, trotzdem zeigt die erste Runde zwei Fotos.
    func testFirstRoundStillShowsTwoPhotos() throws {
        let words = try ersterTag("it").flatMap(\.words)
        let runde = RundenPlan.auswahl(words, now: date(28), limit: 8)
        let szenen = runde.compactMap { $0.starterID?.split(separator: ".").first.map(String.init) }
        XCTAssertEqual(szenen.count, 8)
        XCTAssertEqual(Set(szenen), ["cafe", "bahnhof"])
        XCTAssertEqual(szenen.filter { $0 == "cafe" }.count, RundenPlan.neuJeSzene)
    }

    /// Kein Wort steht zweimal im Paket, und neue Szenen zeigen mindestens sechs ihrer Wörter im Foto.
    func testStarterPackHasNoWordTwice() throws {
        let pack = try XCTUnwrap(Startpaket.laden())
        for sprache in AppSprache.supported {
            let words = pack.scenes.flatMap(\.words).compactMap { $0.f[sprache] }.map { $0[0] + " " + $0[1].lowercased() }
            XCTAssertEqual(words.count, 160, sprache)
            XCTAssertEqual(Set(words).count, words.count, sprache)
        }
        for szene in pack.scenes where szene.stufe != nil {
            XCTAssertGreaterThanOrEqual(szene.words.filter { StartBild.lage($0.id) != nil }.count, 6, szene.id)
        }
    }

    // MARK: E2 Erster Tag

    func testFirstDayShowsAtMostThreeRedLabels() throws {
        for szene in try ersterTag("es") {
            let teile = Schild.begrenzt(Schild.aus(szene.words) { _ in .leer })
            // Wörter ohne Ding im Bild („morgen“) zählt das Foto als „+1 außerhalb“.
            let imBild = szene.words.filter { $0.lage != nil }.count
            XCTAssertEqual(teile.filter { $0.zustand == .leer }.count, min(imBild, 3), szene.starterID ?? "")
            XCTAssertEqual(teile.filter { $0.zustand.rot }.count, imBild, "Jede Lücke bleibt rot: Schild oder Punkt")
        }
    }

    func testFirstDayThreadsAreShortAndDoNotCross() throws {
        let bild = CGSize(width: 1365, height: 1024)
        for sprache in AppSprache.supported {
            let cafe = try XCTUnwrap(try ersterTag(sprache).first { $0.starterID == "cafe" })
            let teile = Schild.begrenzt(Schild.aus(cafe.words) { _ in .leer })
            for breite in [CGFloat(375), 402, 440] {
                let rahmen = CGSize(width: breite, height: breite * bild.height / bild.width)
                let feld = Ausschnitt.alle.feld(bild: bild, rahmen: rahmen, schilder: teile)
                let dinge = try teile.map { teil -> Schilder.Ding in
                    let sicht = try XCTUnwrap(Bildfeld.sicht(teil.lage, teil.umfang, in: feld, rahmen: rahmen))
                    // Breite wie in der App: je Buchstabe etwa 9 Punkte bei Schrift 16.
                    let schild = teil.zustand == .leer ? CGSize(width: CGFloat(teil.text.count) * 9 + 24, height: 32) : nil
                    return Schilder.Ding(punkt: sicht.punkt, groesse: sicht.groesse, schild: schild, gefragt: true)
                }
                let plaetze = Schilder.anordnen(dinge, rahmen: rahmen)
                var faeden: [(CGPoint, CGPoint)] = []
                for (ding, platz) in zip(dinge, plaetze) where ding.schild != nil {
                    let platz = try XCTUnwrap(platz, "\(sprache) \(breite)")
                    let ende = Schilder.ansatz(ding.punkt, platz)
                    XCTAssertLessThanOrEqual(hypot(ende.x - ding.punkt.x, ende.y - ding.punkt.y), 60, "\(sprache) \(breite)")
                    for punkt in dinge.map(\.punkt) { XCTAssertFalse(platz.contains(punkt), "Kein Schild auf einem Punkt") }
                    faeden.append((ding.punkt, ende))
                }
                XCTAssertEqual(faeden.count, 3)
                for a in faeden.indices {
                    for b in faeden.indices where b > a { XCTAssertFalse(kreuzen(faeden[a], faeden[b]), "\(sprache) \(breite)") }
                }
            }
        }
    }

    private func kreuzen(_ a: (CGPoint, CGPoint), _ b: (CGPoint, CGPoint)) -> Bool {
        func seite(_ p: CGPoint, _ q: CGPoint, _ r: CGPoint) -> CGFloat { (q.x - p.x) * (r.y - p.y) - (q.y - p.y) * (r.x - p.x) }
        let trenntB = seite(a.0, a.1, b.0) * seite(a.0, a.1, b.1), trenntA = seite(b.0, b.1, a.0) * seite(b.0, b.1, a.1)
        return trenntB < 0 && trenntA < 0
    }

    func testTablePointLiesOnFreeTable() throws {
        let tisch = try XCTUnwrap(StartBild.lage("cafe.tisch"))
        for (name, werte) in StartBild.lagen where name.hasPrefix("cafe.") && name != "cafe.tisch" {
            let ding = CGRect(x: werte[0] - werte[2] / 2, y: werte[1] - werte[3] / 2, width: werte[2], height: werte[3])
            XCTAssertFalse(ding.contains(tisch), name)
            // 40 Punkte Abstand bei 390 Breite, damit der Punkt nicht zum Nachbarn gehört.
            XCTAssertGreaterThan(hypot((werte[0] - tisch.x) * 390, (werte[1] - tisch.y) * 292), 40, name)
        }
    }

    // MARK: E4 Größte Schrift

    func testSmallPhotoLeavesRoomAndKeepsItsLabelWhole() throws {
        XCTAssertEqual(Bildfeld.aufgabe(seite: 341, wahl: false, bedienhilfe: true, schreibt: false), 120, "Tippen mit Tastatur")
        XCTAssertEqual(Bildfeld.aufgabe(seite: 640, wahl: false, bedienhilfe: true, schreibt: false), 160, "Satz ohne Tastatur")
        XCTAssertEqual(Bildfeld.aufgabe(seite: 640, wahl: false, bedienhilfe: false, schreibt: false), 640 * 0.34, "Normale Schrift bleibt")
        let rahmen = CGSize(width: 402, height: 120)
        for szene in BeispielSzenen.alle {
            let bild = try XCTUnwrap(BeispielSzenen.foto(szene)).size
            for wort in szene.woerter {
                let karte = try XCTUnwrap(wort.karte(lernsprache: "it", muttersprache: "de", now: date(1)))
                let lage = try XCTUnwrap(karte.lage)
                let sicht = Schilder.nahsicht(bild: bild, rahmen: rahmen, lage: lage, umfang: karte.umfang, nachbarn: [], schriften: [24, 17]) {
                    [SzenenFoto.mass(karte.display, extra: 0, schrift: $0)]
                }
                let teil = try XCTUnwrap(Bildfeld.sicht(lage, karte.umfang, in: sicht.feld, rahmen: rahmen))
                let platz = [CGFloat(24), 17].lazy.compactMap { schrift -> CGRect? in
                    let schild = SzenenFoto.mass(karte.display, extra: 0, schrift: schrift)
                    return Schilder.anordnen([Schilder.Ding(punkt: teil.punkt, groesse: teil.groesse, schild: schild, gefragt: true)], rahmen: rahmen)[0]
                }.first
                let ganz = CGRect(origin: .zero, size: rahmen).insetBy(dx: 7.9, dy: 7.9)
                XCTAssertTrue(ganz.contains(try XCTUnwrap(platz, wort.id)), "\(wort.id): Schild ganz im Foto, 8 Punkte vom Rand")
            }
        }
    }

    // MARK: E5 Serie

    func testStreakShowsTheLastSevenDays() {
        // Montag, 28.12.2026: In der Kalenderwoche lag noch kein einziger geübter Tag.
        let montag = date(28)
        let runden = (22...27).map { date($0) }
        let felder = Serie.letzteSieben(runden: runden, heute: montag)
        XCTAssertEqual(felder.map(\.status), [.geuebt, .geuebt, .geuebt, .geuebt, .geuebt, .geuebt, .heute])
        XCTAssertEqual(felder.filter { $0.status == .geuebt }.count, Serie.laenge(runden: runden, heute: montag), "Felder und Zahl passen zusammen")
        XCTAssertEqual(felder.map { Calendar.current.component(.day, from: $0.tag) }, Array(22...28))
        XCTAssertEqual(Serie.letzteSieben(runden: runden + [montag], heute: montag).last?.status, .geuebt)
        XCTAssertEqual(Serie.letzteSieben(runden: [date(24), date(26)], heute: montag).map(\.status),
                       [.offen, .offen, .geuebt, .frei, .geuebt, .offen, .heute])
        XCTAssertEqual(Serie.letzteSieben(runden: [], heute: montag).filter { $0.status == .offen }.count, 6)
    }

    // MARK: E6 Fotos

    func testPhotoStatusIsWrittenOut() {
        func wort(_ lemma: String, stufe: Int, tage: Int) -> WordCard {
            var word = WordCard(language: "it", lemma: lemma, article: "il", plural: "", example: "", exampleTranslation: "", translation: "de-\(lemma)",
                                confidence: "high", needsReview: false, due: Wiederholung.tage(tage, ab: date(10)))
            word.box = stufe
            word.lastSeen = date(1)
            return word
        }
        let offen = SceneEntry(title: "A", language: "it", date: date(1), symbol: "photo", words: ["a", "b", "c", "d"].map { wort($0, stufe: 1, tage: 0) })
        let sitzt = SceneEntry(title: "B", language: "it", date: date(1), symbol: "photo",
                               words: [wort("e", stufe: 4, tage: 9), wort("f", stufe: 5, tage: 9), wort("g", stufe: 1, tage: 2)])
        let neu = SceneEntry(title: "C", language: "it", date: date(1), symbol: "photo", words: [wort("h", stufe: 1, tage: 2), wort("i", stufe: 1, tage: 2)])
        let stand = Tagesstand.berechne(szenen: [offen, sitzt, neu], now: date(10), gemacht: 0, ziel: 1)
        XCTAssertEqual(stand.text(zu: offen), TN("scene.missing", 4))
        XCTAssertEqual(stand.text(zu: sitzt), T("scene.known", 2, 3))
        XCTAssertEqual(stand.text(zu: neu), TN("scene.words", 2))
        XCTAssertTrue(stand.text(zu: sitzt).contains("2") && stand.text(zu: sitzt).contains("3"))
    }

    // MARK: k1 Geschlecht nach dem OK

    func testConfirmingClearsAContradictingGender() throws {
        XCTAssertEqual(try gefangen("Löffel", "der", geschlecht: "n").bestaetigt(sprache: "de").gender, "")
        XCTAssertEqual(try gefangen("agua", "el", geschlecht: "m").bestaetigt(sprache: "es").gender, "f", "Sicher bekannt")
        XCTAssertEqual(try gefangen("Löffel", "der", geschlecht: "m").bestaetigt(sprache: "de").gender, "m", "Stimmiges bleibt")
        XCTAssertEqual(try gefangen("acqua", "l'", geschlecht: "f").bestaetigt(sprache: "it").gender, "f")
        // Korrektur: la uovo mit „f“ wird l'uovo.
        let alt = try gefangen("uovo", "la", mehrzahl: "le uova", geschlecht: "f")
        var neu = alt
        neu.article = "l'"
        XCTAssertEqual(neu.berichtigt(aus: alt, sprache: "it").gender, "m")
        // „Stimmt so“ in der Wörterliste.
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ordner) }
        let store = WortSpeicher(folder: ordner)
        let karte = try gefangen("Löffel", "der", geschlecht: "n").card(language: "de", now: date(1))
        XCTAssertTrue(karte.needsReview)
        let szene = store.addScene(title: "A", language: "de", words: [karte], image: nil, now: date(1))
        store.bestaetige(szene.words[0].id)
        let danach = try XCTUnwrap(store.scene(id: szene.id)?.words.first)
        XCTAssertNil(danach.gender)
        XCTAssertFalse(danach.needsReview)
    }

    // MARK: k2 l'uovo

    func testUovoWithWrongGenderAsks() throws {
        for (lemma, mehrzahl) in [("uovo", "le uova"), ("orecchio", "le orecchie")] {
            XCTAssertTrue(try gefangen(lemma, "l'", mehrzahl: mehrzahl, geschlecht: "f").brauchtPruefung(sprache: "it"), lemma)
            XCTAssertFalse(try gefangen(lemma, "l'", mehrzahl: mehrzahl, geschlecht: "m").brauchtPruefung(sprache: "it"), lemma)
        }
        XCTAssertTrue(try gefangen("osso", "l'", mehrzahl: "le ossa", geschlecht: "f").brauchtPruefung(sprache: "it"), "Auch ohne Eintrag in der Liste")
    }

    // MARK: k3 Unnötige Rückfragen

    func testCorrectWordsAreNotQuestioned() throws {
        let richtig: [(String, CaughtWord)] = [
            ("it", try gefangen("chef", "lo", geschlecht: "m")), ("it", try gefangen("chalet", "lo")), ("it", try gefangen("champagne", "lo")),
            ("it", try gefangen("champignon", "lo")), ("it", try gefangen("pneumatico", "lo", mehrzahl: "gli pneumatici", geschlecht: "m")),
            ("it", try gefangen("pneumatico", "il")), ("it", try gefangen("yogurt", "lo")), ("it", try gefangen("yogurt", "il")), ("it", try gefangen("iogurt", "lo")),
            ("de", try gefangen("Möbel", "die", mehrzahl: "die Möbel", geschlecht: "n")), ("de", try gefangen("Schuhe", "die", mehrzahl: "die Schuhe", geschlecht: "m")),
            ("de", try gefangen("Kirschen", "die", mehrzahl: "die Kirschen", geschlecht: "f")), ("de", try gefangen("Maultaschen", "die", mehrzahl: "die Maultaschen")),
            ("de", try gefangen("Prost", "")), ("de", try gefangen("Mahlzeit", "")), ("de", try gefangen("Montag", "", geschlecht: "m")), ("de", try gefangen("Deutsch", "")),
            ("pt", try gefangen("calção", "o", mehrzahl: "os calções", geschlecht: "m")), ("pt", try gefangen("cação", "o", geschlecht: "m")),
            ("pt", try gefangen("caixa", "o", geschlecht: "m")), ("pt", try gefangen("caixa", "a", geschlecht: "f")),
            ("es", try gefangen("arte", "el", mehrzahl: "las artes", geschlecht: "m")), ("fr", try gefangen("yeuse", "l'", geschlecht: "f")), ("fr", try gefangen("onze", "le"))
        ]
        for (sprache, wort) in richtig { XCTAssertFalse(wort.brauchtPruefung(sprache: sprache), "\(sprache) \(wort.display)") }
        let falsch: [(String, CaughtWord)] = [
            ("it", try gefangen("chiave", "lo")), ("it", try gefangen("zaino", "il")), ("it", try gefangen("uovo", "lo")), ("fr", try gefangen("eau", "la")),
            ("de", try gefangen("Mädchen", "die", mehrzahl: "die Mädchen")), ("de", try gefangen("Häuschen", "der")), ("pt", try gefangen("estação", "o"))
        ]
        for (sprache, wort) in falsch { XCTAssertTrue(wort.brauchtPruefung(sprache: sprache), "\(sprache) \(wort.display)") }
    }

    // MARK: k4 Kennst du schon?

    func testKnownWordWithOtherTranslationCanKeepItsProgress() throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ordner) }
        let store = WortSpeicher(folder: ordner)
        let erstes = try gefangen("tazza", "la", bedeutung: "die Tasse").card(language: "it", now: date(1))
        let szene = store.addScene(title: "A", language: "it", words: [erstes], image: nil, now: date(1))
        var zweites = try gefangen("tazza", "la", bedeutung: "die Kaffeetasse")
        func bekannt() -> WordCard? { Eingabe.bekanntAls(zweites.display, uebersetzung: zweites.translation, vorrat: store.words(language: "it")) }
        XCTAssertNil(bekannt(), "Noch nie geübt: Es geht kein Stand verloren")
        store.answer(szene.words[0].id, correct: true, now: date(1))
        XCTAssertEqual(bekannt()?.translation, "die Tasse")
        // „Ja, dasselbe Wort“: gleiche Übersetzung, gleicher Stand, keine Frage mehr.
        zweites.translation = try XCTUnwrap(bekannt()).translation
        XCTAssertNil(bekannt())
        let neu = store.addScene(title: "B", language: "it", words: [zweites.card(language: "it", now: date(2))], image: nil, now: date(2))
        XCTAssertEqual(neu.words[0].box, 1)
        XCTAssertEqual(store.kopien(von: neu.words[0].id).count, 2)
    }

    // MARK: E3 Zweite Frage

    func testReasonHasItsOwnPageAndIsAskedOnce() {
        XCTAssertEqual(AppRecipe.gruende.map(\.id), ["travel", "move", "partner", "job", "fun"])
        XCTAssertTrue(AppRecipe.gruende.allSatisfy { $0.systemImage != nil && !$0.title.isEmpty })
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["level", "minutes"], "Den Grund fragt die App vorher selbst")
        XCTAssertTrue(GrundFrageView.storageKey.hasPrefix("learn."), "„Alle Daten löschen“ nimmt ihn mit")
    }

    // MARK: Datenschutz-Angaben

    func testPrivacyFileNamesThePhotoAndTheDeviceID() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let inhalt = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let daten = try XCTUnwrap(inhalt["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        XCTAssertEqual(Set(daten.compactMap { $0["NSPrivacyCollectedDataType"] as? String }),
                       ["NSPrivacyCollectedDataTypePhotosorVideos", "NSPrivacyCollectedDataTypeDeviceID"])
        for eintrag in daten {
            XCTAssertEqual(eintrag["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
            XCTAssertEqual(eintrag["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
        }
    }
}
