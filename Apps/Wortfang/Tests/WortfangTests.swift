import XCTest
import PhotoCore
@testable import Wortfang

final class WortfangTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        calendar.firstWeekday = 2
        return calendar
    }

    private func date(_ day: Int, _ hour: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    private func card(_ lemma: String, translation: String? = nil, box: Int = 0, due: Date? = nil) -> WordCard {
        WordCard(language: "it", lemma: lemma, article: "il", plural: "", example: "Il \(lemma) è qui.",
                 exampleTranslation: "", translation: translation ?? "de-\(lemma)", confidence: "high",
                 needsReview: false, box: box, due: due ?? date(1))
    }

    // MARK: Proxy-Antwort und Beispieldaten

    func testDemoResultDecodes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFang", withExtension: "json"))
        let result = try JSONDecoder().decode(CaptureResult.self, from: Data(contentsOf: url))
        XCTAssertTrue(result.hasWords)
        XCTAssertEqual(result.items.count, 6)
        XCTAssertEqual(result.items.first?.display, "la tazza")
        XCTAssertTrue(result.items.contains { $0.trust == .low })
        // Je Erklärsprache dasselbe Ergebnis, nur Übersetzungen und Szenenname übersetzt.
        for code in ["en", "fr", "es", "pt", "nl", "pl"] {
            let other = try XCTUnwrap(Bundle.main.url(forResource: "DemoFang-\(code)", withExtension: "json"), code)
            let local = try JSONDecoder().decode(CaptureResult.self, from: Data(contentsOf: other))
            XCTAssertEqual(local.items.map(\.lemma), result.items.map(\.lemma), code)
            XCTAssertFalse(local.items.contains { $0.translation.isEmpty }, code)
            XCTAssertNotEqual(local.sceneTitle, result.sceneTitle, code)
        }
    }

    func testLenientDecodingAndReviewFlag() throws {
        let json = #"{"is_usable": true, "items": [{"lemma": "uscita", "article": "l'", "confidence": "medium"}]}"#
        let result = try JSONDecoder().decode(CaptureResult.self, from: Data(json.utf8))
        XCTAssertEqual(result.items.first?.display, "l'uscita")
        XCTAssertTrue(result.lines.isEmpty)
        let saved = try XCTUnwrap(result.items.first).card(language: "it", now: date(1))
        XCTAssertTrue(saved.needsReview, "Unsichere Wörter bleiben „bitte prüfen“")
        XCTAssertEqual(saved.box, 0)
    }

    func testUnusablePhotoHasNoWords() throws {
        let json = #"{"is_usable": false, "kind": "unusable", "scene_title": "", "items": [], "lines": [], "tip": "Mehr Licht"}"#
        let result = try JSONDecoder().decode(CaptureResult.self, from: Data(json.utf8))
        XCTAssertFalse(result.hasWords)
    }

    // MARK: Startpaket

    func testStarterPackHas12ScenesWith6WordsForItalian() throws {
        let pack = try XCTUnwrap(Startpaket.laden())
        XCTAssertEqual(pack.scenes.count, 12)
        let scenes = pack.szenen(lernsprache: "it", muttersprache: "de", now: date(1))
        XCTAssertEqual(scenes.count, 12)
        XCTAssertTrue(scenes.allSatisfy { $0.words.count == 6 })
        let cafe = try XCTUnwrap(scenes.first { $0.starterID == "cafe" })
        XCTAssertEqual(cafe.words.first?.display, "il caffè")
        XCTAssertEqual(cafe.words.first?.translation, "der Kaffee")
        // Jede Szene hat einen übersetzten Titel.
        for scene in scenes { XCTAssertNotEqual(scene.displayTitle, "starter.\(scene.starterID ?? "")") }
    }

    func testStarterPackFallsBackToEnglishTranslation() throws {
        let pack = try XCTUnwrap(Startpaket.laden())
        let scenes = pack.szenen(lernsprache: "it", muttersprache: "xx", now: date(1))
        XCTAssertEqual(scenes.first?.words.first?.translation, "the coffee")
        let polish = pack.szenen(lernsprache: "it", muttersprache: "pl", now: date(1))
        XCTAssertEqual(polish.first?.words.first?.translation, "kawa")
        XCTAssertTrue(pack.szenen(lernsprache: "xx", muttersprache: "de", now: date(1)).isEmpty)
    }

    func testStarterPackIsCompleteForAll8Languages() throws {
        let pack = try XCTUnwrap(Startpaket.laden())
        XCTAssertEqual(Set(pack.languages), Set(AppSprache.supported))
        // Erlaubte bestimmte Artikel je Sprache (Einzahl; „i/le/os/as“ für Wörter, die es nur in der Mehrzahl gibt).
        let artikel: [String: Set<String>] = [
            "de": ["der", "die", "das", ""], "en": ["the", ""], "fr": ["le", "la", "l'", ""],
            "es": ["el", "la", ""], "it": ["il", "lo", "la", "l'", "i", ""], "pt": ["o", "a", "os", "as", ""],
            "nl": ["de", "het", ""], "pl": [""]
        ]
        for language in AppSprache.supported {
            let scenes = pack.szenen(lernsprache: language, muttersprache: "de", now: date(1))
            XCTAssertEqual(scenes.count, 12, language)
            for scene in scenes {
                XCTAssertEqual(scene.words.count, 6, "\(language) \(scene.starterID ?? "")")
                for word in scene.words {
                    XCTAssertFalse(word.lemma.isEmpty, "\(language) \(word.starterID ?? "")")
                    XCTAssertFalse(word.example.isEmpty, "\(language) \(word.starterID ?? "")")
                    XCTAssertTrue(artikel[language]?.contains(word.article) ?? false, "\(language): \(word.article) \(word.lemma)")
                    // Mehrzahl mit Artikel beginnt nie mit dem Artikel der Einzahl im Polnischen (es gibt keinen).
                    if language == "pl" { XCTAssertTrue(word.article.isEmpty) }
                }
            }
        }
        let pt = pack.szenen(lernsprache: "pt", muttersprache: "de", now: date(1))
        XCTAssertEqual(pt.first { $0.starterID == "bahnhof" }?.words.first?.display, "o comboio")
        let nl = pack.szenen(lernsprache: "nl", muttersprache: "de", now: date(1))
        XCTAssertEqual(nl.first { $0.starterID == "cafe" }?.words.first { $0.starterID == "cafe.tasse" }?.display, "het kopje")
    }

    // MARK: Merktreppe und Plan

    func testMerktreppeCountsWordsPerStep() {
        let boxes = [0, 0, 1, 4, 4, 4, 7, -1]
        let words = boxes.map { card("w\($0)", box: $0) }
        XCTAssertEqual(Merktreppe.stufen(words), [3, 1, 0, 0, 4])
        XCTAssertEqual(Merktreppe.stufen([]), [0, 0, 0, 0, 0])
        XCTAssertEqual(Merktreppe.stufen(words).reduce(0, +), words.count, "Jedes Wort liegt auf genau einer Stufe")
        XCTAssertEqual((0..<5).map { Merktreppe.tage(stufe: $0) }, [1, 3, 7, 14, 30])
        XCTAssertEqual(card("a", box: 7).stufe, 5)
        XCTAssertEqual(card("a", box: 0).stufe, 1)
        // Ein richtiges Wort steigt eine Stufe, ein falsches fällt eine zurück.
        let up = Wiederholung.richtig(card("b", box: 1), now: date(10), calendar: calendar)
        XCTAssertEqual(Merktreppe.stufen([up]), [0, 0, 1, 0, 0])
    }

    func testPlanPreviewTodayTomorrowWeek() {
        let now = date(14, 10)
        let words = [
            card("a", due: date(13)), card("b", due: date(14, 0)), card("c", due: date(14, 23)),
            card("d", due: date(15, 0)), card("e", due: date(15, 18)),
            card("f", due: date(20, 0)), card("g", due: date(21, 0)), card("h", due: date(30))
        ]
        let plan = Planvorschau.zaehle(words, now: now, calendar: calendar)
        XCTAssertEqual(plan.heute, 3)
        XCTAssertEqual(plan.morgen, 2)
        XCTAssertEqual(plan.woche, 6, "Heute bis einschließlich 20.12.")
    }

    func testWeekShowsFreeDayAndToday() {
        // Mo 14.12. geübt, Di 15. ausgelassen (freier Tag), heute Mi 16.
        let week = Serie.woche(runden: [date(13), date(14)], heute: date(16), calendar: calendar)
        XCTAssertEqual(week, [.geuebt, .frei, .heute, .kommt, .kommt, .kommt, .kommt])
        // Zweite Lücke in derselben Woche ist nicht mehr frei.
        let twice = Serie.woche(runden: [date(13), date(14)], heute: date(17), calendar: calendar)
        XCTAssertEqual(twice, [.geuebt, .frei, .offen, .heute, .kommt, .kommt, .kommt])
        XCTAssertEqual(Serie.woche(runden: [], heute: date(16), calendar: calendar).count, 7)
    }

    // MARK: Tippen, Sprechen, Spickzettel, Reise

    func testTypedAndSpokenAnswers() {
        let caffe = WordCard(language: "it", lemma: "caffè", article: "il", plural: "i caffè", example: "", exampleTranslation: "",
                             translation: "der Kaffee", confidence: "high", needsReview: false, due: date(1))
        XCTAssertTrue(Eingabe.stimmt("caffè", caffe))
        XCTAssertTrue(Eingabe.stimmt("  Caffe ", caffe), "Akzente und Groß/Klein egal")
        XCTAssertTrue(Eingabe.stimmt("il caffè", caffe))
        XCTAssertFalse(Eingabe.stimmt("la caffè", caffe), "Falscher Artikel zählt nicht")
        XCTAssertFalse(Eingabe.stimmt("", caffe))
        XCTAssertTrue(Eingabe.gesagt("Un caffè, per favore", caffe))
        XCTAssertFalse(Eingabe.gesagt("Un cappuccino", caffe))
        let uscita = WordCard(language: "it", lemma: "uscita", article: "l'", plural: "le uscite", example: "", exampleTranslation: "",
                              translation: "der Ausgang", confidence: "high", needsReview: false, due: date(1))
        XCTAssertTrue(Eingabe.stimmt("l’uscita", uscita))
        XCTAssertTrue(Eingabe.gesagt("l'uscita", uscita))
    }

    func testCheatSheetGender() {
        XCTAssertEqual(Spickzettel.geschlecht(artikel: "la", sprache: "it"), "gender.f")
        XCTAssertEqual(Spickzettel.geschlecht(artikel: "het", sprache: "nl"), "gender.n")
        XCTAssertEqual(Spickzettel.geschlecht(artikel: "de", sprache: "nl"), "gender.c")
        XCTAssertEqual(Spickzettel.geschlecht(artikel: "Der", sprache: "de"), "gender.m")
        XCTAssertNil(Spickzettel.geschlecht(artikel: "l'", sprache: "it"))
        XCTAssertNil(Spickzettel.geschlecht(artikel: "", sprache: "pl"))
        for language in AppSprache.supported {
            XCTAssertNotEqual(T(Spickzettel.regel(language)), Spickzettel.regel(language), "Regel für \(language) übersetzt")
        }
    }

    func testTripDaysLeft() {
        XCTAssertEqual(Reise.tageBis(date(24), now: date(14, 20), calendar: calendar), 10)
        XCTAssertEqual(Reise.tageBis(date(10), now: date(14), calendar: calendar), 0)
    }

    func testCaughtWordPositionIsKeptOnSave() throws {
        let json = #"{"is_usable": true, "items": [{"lemma": "tazza", "article": "la", "confidence": "high", "x": 0.25, "y": 0.6},"#
            + #"{"lemma": "piatto", "article": "il", "confidence": "high", "x": 3}]}"#
        let result = try JSONDecoder().decode(CaptureResult.self, from: Data(json.utf8))
        let first = try XCTUnwrap(result.items.first).card(language: "it", now: date(1))
        XCTAssertEqual(first.lage?.x ?? 0, 0.25, accuracy: 0.001)
        XCTAssertEqual(first.lage?.y ?? 0, 0.6, accuracy: 0.001)
        XCTAssertNil(result.items[1].lage, "Unbrauchbare Lage wird nicht übernommen")
    }

    // MARK: Wiederholung nach Plan

    func testCorrectAnswersFollow1_3_7_14_30() {
        var word = card("treno")
        var gaps: [Int] = []
        var now = date(1)
        for _ in 0..<6 {
            word = Wiederholung.richtig(word, now: now, calendar: calendar)
            gaps.append(calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: word.due).day ?? -1)
            now = word.due
        }
        XCTAssertEqual(gaps, [1, 3, 7, 14, 30, 30])
        XCTAssertEqual(word.box, Wiederholung.letztesFach)
    }

    func testMistakeOnlyShortensNeverBlocks() {
        let word = card("treno", box: 3)
        let after = Wiederholung.falsch(word, now: date(10), calendar: calendar)
        XCTAssertEqual(after.box, 2)
        XCTAssertEqual(after.due, calendar.startOfDay(for: date(11)))
        let fresh = Wiederholung.falsch(card("tavolo"), now: date(10), calendar: calendar)
        XCTAssertEqual(fresh.box, 0)
        XCTAssertEqual(fresh.wrong, 1)
    }

    // MARK: Serie mit freiem Tag

    func testStreakCountsDaysAndAllowsOneFreeDayPerWeek() {
        // 14.12.2026 ist ein Montag. Runden am Mi, Do, Sa, So der Vorwoche (Fr frei) → 4.
        let rounds = [date(9), date(10), date(12), date(13)]
        XCTAssertEqual(Serie.laenge(runden: rounds, heute: date(14), calendar: calendar), 4)
        // Zwei Lücken in derselben Woche (Do und Fr) → Serie reißt nach der zweiten.
        let twoGaps = [date(9), date(12), date(13)]
        XCTAssertEqual(Serie.laenge(runden: twoGaps, heute: date(14), calendar: calendar), 2)
        // Heute noch offen zählt nicht als Lücke.
        XCTAssertEqual(Serie.laenge(runden: [date(13)], heute: date(14), calendar: calendar), 1)
        XCTAssertEqual(Serie.laenge(runden: [date(13), date(14, 8)], heute: date(14), calendar: calendar), 2)
        XCTAssertEqual(Serie.laenge(runden: [], heute: date(14), calendar: calendar), 0)
    }

    // MARK: Tagesrunde

    func testRoundHas10To15TasksAndDueWordsFirst() {
        let now = date(10)
        let due = (0..<14).map { card("d\($0)", due: date(9)) }
        let later = (0..<10).map { card("l\($0)", due: date(20)) }
        var rng = FesterZufall(seed: 7)
        let tasks = RundenPlan.baue(words: due + later, alle: due + later, now: now, rng: &rng)
        XCTAssertTrue((10...15).contains(tasks.count), "\(tasks.count) Aufgaben")
        let practiced = Set(tasks.filter { $0.art != .paare }.map(\.ziel.lemma))
        XCTAssertTrue(practiced.allSatisfy { $0.hasPrefix("d") }, "Fällige Wörter zuerst")
        XCTAssertTrue(tasks.contains { $0.art == .paare })
        XCTAssertTrue(tasks.contains { $0.art == .hoeren })
        XCTAssertTrue(tasks.contains { $0.art == .tippen })
        XCTAssertTrue(tasks.contains { $0.art == .sprechen })
        var rng2 = FesterZufall(seed: 7)
        let silent = RundenPlan.baue(words: due + later, alle: due + later, now: now, sprechen: false, rng: &rng2)
        XCTAssertFalse(silent.contains { $0.art == .sprechen }, "Ohne Spracherkennung keine Sprech-Aufgabe")
        for task in tasks where task.art == .bedeutung || task.art == .hoeren {
            XCTAssertEqual(task.optionen.filter { $0.id == task.ziel.id }.count, 1)
            XCTAssertEqual(Set(task.optionen.map(\.display)).count, task.optionen.count, "Keine doppelten Antworten")
        }
    }

    func testRoundFillsWithNewWordsWhenLittleIsDue() {
        let now = date(10)
        let words = [card("a", due: date(9))] + (0..<20).map { card("n\($0)", due: date(30)) }
        let picked = RundenPlan.auswahl(words, now: now)
        XCTAssertEqual(picked.first?.lemma, "a")
        XCTAssertEqual(picked.count, RundenPlan.minAufgaben - 2)
    }

    func testMarkersFollowCroppedPhoto() {
        // Hochformat 3:4 füllend in einem breiten Feld 300×100: Mitte bleibt Mitte, oben/unten wird beschnitten.
        let mitte = SzenenFoto.punkt(CGPoint(x: 0.5, y: 0.5), rahmen: CGSize(width: 300, height: 100), bild: CGSize(width: 300, height: 400))
        XCTAssertEqual(mitte.x, 150, accuracy: 0.01)
        XCTAssertEqual(mitte.y, 50, accuracy: 0.01)
        let oben = SzenenFoto.punkt(CGPoint(x: 0.2, y: 0.4), rahmen: CGSize(width: 300, height: 100), bild: CGSize(width: 300, height: 400))
        XCTAssertEqual(oben.x, 60, accuracy: 0.01)
        XCTAssertEqual(oben.y, -150 + 160, accuracy: 0.01)
        let ohne = SzenenFoto.punkt(CGPoint(x: 0.2, y: 0.4), rahmen: CGSize(width: 300, height: 100), bild: nil)
        XCTAssertEqual(ohne.y, 40, accuracy: 0.01)
    }

    func testArticleCheckFlagsClearMistakes() {
        XCTAssertTrue(Artikelpruefung.passt(artikel: "la", lemma: "tazza", sprache: "it"))
        XCTAssertTrue(Artikelpruefung.passt(artikel: "lo", lemma: "zucchero", sprache: "it"))
        XCTAssertTrue(Artikelpruefung.passt(artikel: "l'", lemma: "orario", sprache: "it"))
        XCTAssertFalse(Artikelpruefung.passt(artikel: "il", lemma: "orario", sprache: "it"), "Elision fehlt")
        XCTAssertFalse(Artikelpruefung.passt(artikel: "il", lemma: "specchio", sprache: "it"), "lo vor s+Konsonant")
        XCTAssertFalse(Artikelpruefung.passt(artikel: "lo", lemma: "tavolo", sprache: "it"))
        XCTAssertTrue(Artikelpruefung.passt(artikel: "l'", lemma: "heure", sprache: "fr"))
        XCTAssertFalse(Artikelpruefung.passt(artikel: "la", lemma: "addition", sprache: "fr"))
        XCTAssertFalse(Artikelpruefung.passt(artikel: "der", lemma: "tisch", sprache: "de"), "Hauptwort groß")
        XCTAssertFalse(Artikelpruefung.passt(artikel: "le", lemma: "mesa", sprache: "es"))
        XCTAssertTrue(Artikelpruefung.passt(artikel: "het", lemma: "kopje", sprache: "nl"))
        XCTAssertFalse(Artikelpruefung.passt(artikel: "ten", lemma: "stół", sprache: "pl"), "Polnisch ohne Artikel")
        XCTAssertTrue(Artikelpruefung.passt(artikel: "", lemma: "stół", sprache: "pl"))
        let falsch = CaughtWord(lemma: "orario", article: "il", plural: "gli orari", example: "", exampleTranslation: "",
                                translation: "Fahrplan", confidence: "high", note: "")
        XCTAssertTrue(falsch.card(language: "it", now: date(1)).needsReview, "Verdächtiger Artikel → bitte prüfen")
    }

    func testTripModePrefersTripWords() {
        let now = date(10)
        let normal = (0..<6).map { card("n\($0)", due: date(5)) }
        let reise = card("zz", due: date(9))
        let words = normal + [reise]
        XCTAssertNotEqual(RundenPlan.auswahl(words, now: now).first?.lemma, "zz")
        XCTAssertEqual(RundenPlan.auswahl(words, now: now, vorrang: [reise.id]).first?.lemma, "zz", "Reise-Wörter zuerst")
        XCTAssertTrue(Reise.aktiv(datum: date(20), now: now))
        XCTAssertFalse(Reise.aktiv(datum: date(9), now: now), "Reise vorbei")
        XCTAssertFalse(Reise.aktiv(datum: date(200), now: now), "Reise zu weit weg")
        XCTAssertFalse(Reise.aktiv(datum: nil, now: now))
    }

    func testSentenceTilesKeepPunctuationAndCheckOrder() {
        XCTAssertEqual(Satzkacheln.zerlege("Cette table est libre ?"), ["Cette", "table", "est", "libre ?"])
        XCTAssertEqual(Satzkacheln.zerlege("Un caffè, per favore."), ["Un", "caffè,", "per", "favore."])
        var rng = FesterZufall(seed: 3)
        let parts = ["Il", "treno", "è", "in", "ritardo."]
        let mixed = Satzkacheln.mische(parts, rng: &rng)
        XCTAssertNotEqual(mixed, parts)
        XCTAssertEqual(mixed.sorted(), parts.sorted())
        XCTAssertTrue(Satzkacheln.stimmt(["il", "treno", "è", "in", "ritardo."], parts))
        XCTAssertFalse(Satzkacheln.stimmt(["treno", "il", "è", "in", "ritardo."], parts))
    }

    // MARK: Speicher

    func testStoreSavesScenesAndAnswersOnDevice() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = WortSpeicher(folder: folder)
        store.ensureStarterPack(language: "it", native: "de", now: date(1))
        XCTAssertEqual(store.sceneList(language: "it").count, 12)
        store.ensureStarterPack(language: "it", native: "de", now: date(1))
        XCTAssertEqual(store.sceneList(language: "it").count, 12, "Startpaket nur einmal")
        let scene = store.addScene(title: "Küche", language: "it", words: [card("bollitore")], image: nil, now: date(2))
        XCTAssertEqual(store.sceneList(language: "it").first?.id, scene.id, "Eigene Szenen zuerst")
        let word = try XCTUnwrap(scene.words.first)
        store.answer(word.id, correct: true, now: date(2))
        store.finishRound(now: date(2))

        let reloaded = WortSpeicher(folder: folder)
        XCTAssertEqual(reloaded.scenes.count, 13)
        XCTAssertEqual(reloaded.scene(containing: word.id)?.words.first?.box, 1)
        XCTAssertEqual(reloaded.rounds.count, 1)
        reloaded.deleteAll()
        XCTAssertTrue(WortSpeicher(folder: folder).scenes.isEmpty)
    }

    func testWordDisplayJoinsElidedArticle() {
        XCTAssertEqual(WordCard.join("l'", "uscita"), "l'uscita")
        XCTAssertEqual(WordCard.join("", "dritto"), "dritto")
        XCTAssertEqual(WordCard.join("der", "Zug"), "der Zug")
    }

    // MARK: Bau Runde 2 – Astra P0 und neue Bildschirme

    private func pruefWort(_ lemma: String, due: Date) -> WordCard {
        WordCard(language: "it", lemma: lemma, article: "il", plural: "", example: "", exampleTranslation: "",
                 translation: "de-\(lemma)", confidence: "medium", needsReview: true, due: due)
    }

    func testRoundSizeAndDueWordsAreCountedSeparately() {
        let now = date(10)
        let due = (0..<30).map { card("d\($0)", due: date(9)) }
        let umfang = RundenPlan.umfang(due, now: now)
        // 12 Wörter + 3 Paar-Aufgaben = 15 Aufgaben; 30 fällig, 18 bleiben danach fällig.
        XCTAssertEqual(umfang.aufgaben, 15)
        XCTAssertEqual(umfang.faellig, 30)
        XCTAssertEqual(umfang.faelligDanach, 18)
        XCTAssertEqual(umfang.wartenAufPruefung, 0)
        let wenig = RundenPlan.umfang((0..<5).map { card("w\($0)", due: date(9)) }, now: now)
        XCTAssertEqual(wenig.faellig, 5)
        XCTAssertEqual(wenig.faelligDanach, 0, "Alle fälligen Wörter passen in die Runde")
    }

    func testUnsureSuggestionsWaitForConfirmation() throws {
        let now = date(10)
        let words = [card("a", due: date(9)), pruefWort("b", due: date(9))]
        XCTAssertEqual(RundenPlan.faelligeZahl(words, now: now), 1)
        XCTAssertFalse(RundenPlan.auswahl(words, now: now).contains { $0.lemma == "b" }, "Ungeprüft nicht in die Runde")
        XCTAssertEqual(RundenPlan.umfang(words, now: now).wartenAufPruefung, 1)
        // Gefangen mit mittlerer Sicherheit: bitte prüfen; nach dem Prüfen im Ergebnis: geprüft.
        let json = #"{"is_usable": true, "items": [{"lemma": "tazza", "article": "la", "confidence": "medium"}]}"#
        var caught = try XCTUnwrap(try JSONDecoder().decode(CaptureResult.self, from: Data(json.utf8)).items.first)
        XCTAssertTrue(caught.card(language: "it", now: now).needsReview)
        XCTAssertFalse(caught.card(language: "it", now: now).istGeprueft, "Ein Vorschlag ist nicht geprüft")
        caught.geprueft = true
        let saved = caught.card(language: "it", now: now)
        XCTAssertFalse(saved.needsReview)
        XCTAssertTrue(saved.istGeprueft)
        // Startpaket gilt als geprüft, ein sicherer KI-Vorschlag nicht.
        var starter = card("s")
        starter.starterID = "cafe.kaffee"
        XCTAssertTrue(starter.istGeprueft)
        XCTAssertFalse(card("k").istGeprueft)
    }

    func testMistakesGoToAnOptionalExtraBlock() {
        let a = card("a")
        let b = card("b")
        var fehler: [WordCard] = []
        fehler = RundenPlan.merkeFehler(fehler, a, art: .tippen)
        fehler = RundenPlan.merkeFehler(fehler, a, art: .bedeutung)
        fehler = RundenPlan.merkeFehler(fehler, b, art: .paare)
        XCTAssertEqual(fehler.map(\.lemma), ["a"], "Jedes Wort einmal, Paare nie")
        fehler = RundenPlan.merkeFehler(fehler, b, art: .hoeren)
        var rng = FesterZufall(seed: 5)
        let vorrat = ["a", "b", "c", "d", "e"].map { card($0) }
        let block = RundenPlan.extraBlock(fehler: fehler, vorrat: vorrat, rng: &rng)
        XCTAssertEqual(block.count, 2)
        XCTAssertTrue(block.allSatisfy { $0.istWiederholung && $0.art == .bedeutung })
        let einzel = RundenPlan.einzel(card("treno"), vorrat: vorrat, rng: &rng)
        XCTAssertEqual(einzel.map(\.art), [.bedeutung, .hoeren, .tippen, .satz])
    }

    func testExplanationLanguageIsSeparateFromAppLanguage() throws {
        XCTAssertNotEqual(Erklaersprache.key, AppSprache.key)
        XCTAssertEqual(Erklaersprache.aufloesen(gewaehlt: "", bevorzugt: ["fr-FR"]), "fr", "Standard: Sprache des iPhones")
        XCTAssertEqual(Erklaersprache.aufloesen(gewaehlt: "pl", bevorzugt: ["fr-FR"]), "pl")
        XCTAssertEqual(Erklaersprache.aufloesen(gewaehlt: "xx", bevorzugt: ["de-AT"]), "de")
        let defaults = UserDefaults.standard
        let altApp = defaults.string(forKey: AppSprache.key)
        let altNative = defaults.string(forKey: Erklaersprache.key)
        defer {
            defaults.set(altApp, forKey: AppSprache.key)
            defaults.set(altNative, forKey: Erklaersprache.key)
        }
        defaults.set("en", forKey: AppSprache.key)
        defaults.set("pl", forKey: Erklaersprache.key)
        XCTAssertEqual(AppSprache.code, "en")
        XCTAssertEqual(Erklaersprache.code, "pl")
        XCTAssertEqual(AppRecipe.scanConfig().context()["native_language"], "pl", "Die KI erklärt in der Erklärsprache")
        defaults.set("", forKey: Erklaersprache.key)
        XCTAssertEqual(Erklaersprache.code, Erklaersprache.aufloesen(gewaehlt: "", bevorzugt: Locale.preferredLanguages),
                       "Ohne Wahl folgt die Erklärsprache dem iPhone, nicht der App-Sprache")
    }

    func testOccasionIndexGroupsStarterAndOwnScenes() throws {
        let pack = try XCTUnwrap(Startpaket.laden())
        let starter = pack.szenen(lernsprache: "it", muttersprache: "de", now: date(1))
        let cafe = try XCTUnwrap(starter.first { $0.starterID == "cafe" })
        XCTAssertEqual(Anlass.fuer(cafe, startszenen: starter), "essen")
        let kaffee = try XCTUnwrap(cafe.words.first).lemma
        var bar = SceneEntry(title: "Bar Centrale", language: "it", date: date(2), symbol: "photo", words: [card(kaffee)])
        XCTAssertEqual(Anlass.fuer(bar, startszenen: starter), "essen", "Eigenes Foto nach gleichen Wörtern im Startpaket")
        let fremd = SceneEntry(title: "Garten", language: "it", date: date(2), symbol: "photo", words: [card("rastrello")])
        XCTAssertEqual(Anlass.fuer(fremd, startszenen: starter), "andere")
        bar.anlass = "zuhause"
        XCTAssertEqual(Anlass.fuer(bar, startszenen: starter), "zuhause", "Eigene Wahl gilt")
        let gruppen = Anlass.gruppen(starter + [bar, fremd], startszenen: starter)
        XCTAssertEqual(gruppen.map(\.code), Anlass.reihenfolge)
        XCTAssertEqual(gruppen.map(\.nummer), Array(1...gruppen.count))
        XCTAssertEqual(gruppen.reduce(0) { $0 + $1.szenen.count }, 14)
        XCTAssertEqual(Anlass.gruppen([fremd], startszenen: starter).first?.nummer, 1, "Leere Anlässe fallen weg")
    }

    func testRegisterGroupsAlphabeticallyIgnoringAccents() {
        let words = ["finestra", "cucchiaio", "bicchiere", "écharpe", "cornetto"].map { card($0) }
        let gruppen = Register.gruppen(words)
        XCTAssertEqual(gruppen.map(\.id), ["B", "C", "E", "F"])
        XCTAssertEqual(gruppen[1].woerter.map(\.lemma), ["cornetto", "cucchiaio"])
        XCTAssertEqual(Register.buchstabe("Ühr"), "U")
        XCTAssertEqual(Register.buchstabe("3 euro"), "E")
    }

    func testStoreConfirmsOccasionAndRetranslatesStarterPack() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = WortSpeicher(folder: folder)
        store.ensureStarterPack(language: "it", native: "de", now: date(1))
        let scene = store.addScene(title: "Küche", language: "it", words: [pruefWort("bollitore", due: date(1))], image: nil, now: date(2))
        let word = try XCTUnwrap(scene.words.first)
        store.bestaetige(word.id)
        store.setAnlass(scene.id, "zuhause")
        let kaffee = try XCTUnwrap(store.sceneList(language: "it").first { $0.starterID == "cafe" }?.words.first)
        store.answer(kaffee.id, correct: true, now: date(2))
        store.uebersetzeStartpaket(native: "en")

        let reloaded = WortSpeicher(folder: folder)
        let geprueft = try XCTUnwrap(reloaded.scene(containing: word.id)?.words.first)
        XCTAssertFalse(geprueft.needsReview)
        XCTAssertEqual(geprueft.confirmed, true)
        XCTAssertEqual(reloaded.scene(id: scene.id)?.anlass, "zuhause")
        let neu = try XCTUnwrap(reloaded.scene(containing: kaffee.id)?.words.first { $0.id == kaffee.id })
        XCTAssertEqual(neu.translation, "the coffee", "Neue Erklärsprache")
        XCTAssertEqual(neu.box, 1, "Lernstand bleibt")
    }
}

/// Fester Zufall für wiederholbare Tests (SplitMix64).
struct FesterZufall: RandomNumberGenerator {
    var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}
