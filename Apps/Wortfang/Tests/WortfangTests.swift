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

    private func card(_ lemma: String, translation: String? = nil, box: Int = 0, due: Date? = nil, gesehen: Date? = nil) -> WordCard {
        WordCard(language: "it", lemma: lemma, article: "il", plural: "", example: "Il \(lemma) è qui.",
                 exampleTranslation: "", translation: translation ?? "de-\(lemma)", confidence: "high",
                 needsReview: false, box: box, due: due ?? date(1), lastSeen: gesehen)
    }

    // MARK: Proxy-Antwort und Beispieldaten

    func testDemoResultDecodes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFang", withExtension: "json"))
        let result = try JSONDecoder().decode(CaptureResult.self, from: Data(contentsOf: url))
        XCTAssertTrue(result.hasWords)
        XCTAssertEqual(result.items.count, 6)
        XCTAssertEqual(result.items.first?.display, "la tazza")
        XCTAssertEqual(result.items.filter(\.unsicher).map(\.lemma), ["tovagliolo"], "Genau ein Wort ist unsicher")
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

    func testStarterPackHas20ScenesWith8WordsForItalian() throws {
        let pack = try XCTUnwrap(Startpaket.laden())
        XCTAssertEqual(pack.scenes.count, 20)
        let scenes = pack.szenen(lernsprache: "it", muttersprache: "de", now: date(1))
        XCTAssertEqual(scenes.count, 20)
        XCTAssertTrue(scenes.allSatisfy { $0.words.count == 8 })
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
        // Erlaubte bestimmte Artikel je Sprache (Einzahl; „les/las/i/os/as“ für Wörter, die es nur in der Mehrzahl gibt).
        let artikel: [String: Set<String>] = [
            "de": ["der", "die", "das", ""], "en": ["the", ""], "fr": ["le", "la", "l'", "les", ""],
            "es": ["el", "la", "las", ""], "it": ["il", "lo", "la", "l'", "i", ""], "pt": ["o", "a", "os", "as", ""],
            "nl": ["de", "het", ""], "pl": [""]
        ]
        for language in AppSprache.supported {
            let scenes = pack.szenen(lernsprache: language, muttersprache: "de", now: date(1))
            XCTAssertEqual(scenes.count, 20, language)
            for scene in scenes {
                XCTAssertEqual(scene.words.count, 8, "\(language) \(scene.starterID ?? "")")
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
        let words = boxes.enumerated().map { card("w\($0.offset)", box: $0.element) }
        XCTAssertEqual(Merktreppe.stufen(words), [1, 0, 0, 3, 1], "Neue Wörter stehen noch vor der Treppe")
        XCTAssertEqual(Merktreppe.sitzen(words), 4, "Ab sieben Tagen Pause sitzt ein Wort")
        XCTAssertEqual(Merktreppe.stufen([]), [0, 0, 0, 0, 0])
        XCTAssertEqual((0..<5).map { Merktreppe.tage(stufe: $0) }, [1, 3, 7, 14, 30])
        // Beim ersten Mal daneben: kommt morgen wieder und zählt zur ersten Stufe.
        XCTAssertEqual(Merktreppe.stufen([card("x", box: 0, gesehen: date(9))]), [1, 0, 0, 0, 0])
        // Dasselbe Wort in zwei Fotos zählt einmal.
        XCTAssertEqual(Merktreppe.stufen([card("y", box: 3), card("y", box: 3)]), [0, 0, 1, 0, 0])
        XCTAssertEqual(card("a", box: 7).stufe, 5)
        XCTAssertEqual(card("a", box: 0).stufe, 0)
        // Ein richtiges Wort steigt eine Stufe, ein falsches fällt eine zurück.
        let up = Wiederholung.richtig(card("b", box: 1), now: date(10), calendar: calendar)
        XCTAssertEqual(Merktreppe.stufen([up]), [0, 1, 0, 0, 0])
        // Die Stufe sagt, wie lange das Wort wirklich wartet.
        XCTAssertEqual(up.due, calendar.startOfDay(for: date(13)))
        XCTAssertEqual(up.tageBisDran(now: date(10, 22), calendar: calendar), 3)
        XCTAssertFalse(up.sitzt)
        XCTAssertTrue(card("c", box: 3).sitzt)
    }

    func testOneCalculationForTodayPhotosAndRound() {
        let now = date(14, 10)
        func szene(_ titel: String, _ words: [WordCard]) -> SceneEntry {
            SceneEntry(title: titel, language: "it", date: date(1), symbol: "photo", words: words)
        }
        let szenen = [
            szene("A", [card("a1", box: 1, due: date(14, 0), gesehen: date(13)), card("a2", box: 1, due: date(13), gesehen: date(12)),
                        card("a3", box: 3, due: date(20), gesehen: date(13))]),
            szene("B", [card("b1", box: 2, due: date(15, 0), gesehen: date(12)), card("b2"), card("b3")])
        ]
        let stand = Tagesstand.berechne(szenen: szenen, now: now, gemacht: 0, ziel: 1, calendar: calendar)
        XCTAssertEqual(stand.zahl, 4, "Zwei fällige und zwei neue")
        XCTAssertEqual(szenen.map { stand.fehlen(in: $0) }, [2, 2])
        XCTAssertEqual(szenen.reduce(0) { $0 + stand.fehlen(in: $1) }, stand.zahl, "Die Fotos ergeben zusammen die Zahl im Satz")
        XCTAssertEqual(stand.zustand(szenen[0].words[0]), .leer)
        XCTAssertEqual(stand.zustand(szenen[0].words[2]), .sitzt)
        XCTAssertEqual(stand.zustand(szenen[1].words[0]), .wort)
        // Die Runde übt genau diese Wörter, jedes einmal.
        var rng = FesterZufall(seed: 1)
        let aufgaben = RundenPlan.baue(runde: stand.runde, vorrat: szenen.flatMap(\.words), rng: &rng)
        XCTAssertEqual(Rundenzaehler(aufgaben: aufgaben, index: 0).gesamt, stand.zahl)
        XCTAssertEqual(Set(aufgaben.flatMap { aufgabe in aufgabe.art == .paare ? aufgabe.optionen.map(\.id) : [aufgabe.ziel.id] }), stand.fehlt)
        // Ziel erreicht: Heute fehlt keins mehr, kein Schild ist leer; morgen kommt die nächste Auswahl.
        let danach = Tagesstand.berechne(szenen: szenen, now: now, gemacht: 1, ziel: 1, calendar: calendar)
        XCTAssertTrue(danach.fertig)
        XCTAssertEqual(danach.zahl, 0)
        XCTAssertEqual(danach.warten, 2, "Zwei wären noch fällig, neue zählen nicht als Schuld")
        XCTAssertEqual(danach.morgen, 5)
        // Unter vier Wörtern gibt es keine Runde.
        let wenig = Tagesstand.berechne(szenen: [szene("C", [card("c1"), card("c2")])], now: now, gemacht: 0, ziel: 1, calendar: calendar)
        XCTAssertFalse(wenig.genug)
        XCTAssertFalse(wenig.fertig)
        XCTAssertEqual(wenig.zahl, 0)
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
        XCTAssertEqual(word.box, Wiederholung.hoechsteStufe)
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

    func testRoundTakesDueWordsFirstAndEveryWordOnce() {
        let now = date(10)
        let due = (0..<14).map { card("d\($0)", box: 1, due: date(9), gesehen: date(8)) }
        let later = (0..<10).map { card("l\($0)", box: 1, due: date(20), gesehen: date(8)) }
        let runde = RundenPlan.auswahl(due + later, now: now)
        XCTAssertEqual(runde.count, RundenPlan.maxWoerter)
        XCTAssertTrue(runde.allSatisfy { $0.lemma.hasPrefix("d") }, "Nur Fälliges")
        var rng = FesterZufall(seed: 7)
        let tasks = RundenPlan.baue(runde: runde, vorrat: due + later, rng: &rng)
        XCTAssertEqual(tasks.count, 9, "Eine Paar-Aufgabe ersetzt vier einzelne")
        XCTAssertEqual(tasks.filter { $0.art == .paare }.count, 1)
        XCTAssertTrue(tasks.contains { $0.art == .hoeren })
        XCTAssertTrue(tasks.contains { $0.art == .tippen })
        var rng2 = FesterZufall(seed: 7)
        let silent = RundenPlan.baue(runde: runde, vorrat: due + later, sprechen: false, rng: &rng2)
        XCTAssertFalse(silent.contains { $0.art == .sprechen }, "Ohne Spracherkennung keine Sprech-Aufgabe")
        XCTAssertEqual(RundenPlan.art(index: 6, word: due[0], sprechen: true), .sprechen)
        for task in tasks where task.art == .bedeutung || task.art == .hoeren {
            XCTAssertEqual(task.optionen.filter { $0.id == task.ziel.id }.count, 1)
            XCTAssertEqual(task.optionen.count, 4)
            XCTAssertEqual(Set(task.optionen.map(\.display)).count, task.optionen.count, "Keine doppelten Antworten")
        }
        // Ganz neue Wörter werden nur gewählt.
        XCTAssertTrue((0..<8).allSatisfy { [.bedeutung, .hoeren].contains(RundenPlan.art(index: $0, word: card("neu"), sprechen: true)) })
    }

    func testCounterCountsWordsNotTasks() {
        let runde = (0..<12).map { card("d\($0)", box: 1, due: date(9), gesehen: date(8)) }
        var rng = FesterZufall(seed: 2)
        let aufgaben = RundenPlan.baue(runde: runde, vorrat: runde, rng: &rng)
        XCTAssertEqual(Rundenzaehler(aufgaben: aufgaben, index: 0).stelle, "1")
        let paare = Rundenzaehler(aufgaben: aufgaben, index: 4)
        XCTAssertEqual(paare.stelle, "5–8")
        XCTAssertEqual(paare.davor, 4)
        let letzte = Rundenzaehler(aufgaben: aufgaben, index: aufgaben.count - 1)
        XCTAssertEqual(letzte.stelle, "12")
        XCTAssertEqual(letzte.gesamt, 12)
    }

    func testWrongAnswersComeFromTheSamePhoto() {
        let foto = UUID(), anderes = UUID()
        let hier = ["a", "b", "c", "d", "e"].map { card($0) }
        let dort = ["v", "w", "x", "y", "z"].map { card($0) }
        var orte: [UUID: UUID] = [:]
        for word in hier { orte[word.id] = foto }
        for word in dort { orte[word.id] = anderes }
        var rng = FesterZufall(seed: 4)
        let optionen = RundenPlan.optionen(fuer: hier[0], vorrat: dort + hier, orte: orte, rng: &rng)
        XCTAssertEqual(optionen.count, 4)
        XCTAssertTrue(optionen.allSatisfy { orte[$0.id] == foto })
    }

    /// Bildschirmfotos 03 und 03c: dieselbe Frage mit denselben Antworten in derselben Reihenfolge.
    func testFixedRoundRepeatsTheSameAnswers() {
        let words = (0..<8).map { card("w\($0)") }
        var erster = Rundenzufall(fest: 3), zweiter = Rundenzufall(fest: 3)
        let a = RundenPlan.optionen(fuer: words[2], vorrat: words, rng: &erster)
        let b = RundenPlan.optionen(fuer: words[2], vorrat: words, rng: &zweiter)
        XCTAssertEqual(a.map(\.id), b.map(\.id))
        XCTAssertEqual(a.count, 4)
    }

    func testRoundFillsWithNewWordsWhenLittleIsDue() {
        let now = date(10)
        let words = [card("a", box: 1, due: date(9), gesehen: date(8))] + (0..<20).map { card("n\($0)") }
        let picked = RundenPlan.auswahl(words, now: now)
        XCTAssertEqual(picked.first?.lemma, "a")
        XCTAssertEqual(picked.count, RundenPlan.auffuellenBis)
        // Nichts fällig, nichts neu: Nur eine freiwillige Runde nimmt Wörter vor ihrem Termin.
        let spaeter = (0..<6).map { card("s\($0)", box: 1, due: date(20 + $0), gesehen: date(8)) }
        XCTAssertTrue(RundenPlan.auswahl(spaeter, now: now).isEmpty)
        XCTAssertEqual(RundenPlan.auswahl(spaeter, now: now, freiwillig: true).map(\.lemma), ["s0", "s1", "s2", "s3", "s4", "s5"])
    }

    func testMarkersFollowCroppedPhoto() {
        // Hochformat 3:4 füllend in einem breiten Feld 300×100: Mitte bleibt Mitte, oben/unten wird beschnitten.
        let rahmen = CGSize(width: 300, height: 100), bild = CGSize(width: 300, height: 400)
        let feld = Bildfeld.feld(bild: bild, rahmen: rahmen)
        let mitte = Bildfeld.punkt(CGPoint(x: 0.5, y: 0.5), in: feld)
        XCTAssertEqual(mitte.x, 150, accuracy: 0.01)
        XCTAssertEqual(mitte.y, 50, accuracy: 0.01)
        let oben = Bildfeld.punkt(CGPoint(x: 0.2, y: 0.4), in: feld)
        XCTAssertEqual(oben.x, 60, accuracy: 0.01)
        XCTAssertEqual(oben.y, -150 + 160, accuracy: 0.01)
        let ohne = Bildfeld.punkt(CGPoint(x: 0.2, y: 0.4), in: Bildfeld.feld(bild: .zero, rahmen: rahmen))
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

    func testRoundIsLimitedAndTheRestWaits() {
        let now = date(10)
        let szene = SceneEntry(title: "A", language: "it", date: date(1), symbol: "photo",
                               words: (0..<30).map { card("d\($0)", box: 1, due: date(9), gesehen: date(8)) })
        let stand = Tagesstand.berechne(szenen: [szene], now: now, gemacht: 0, ziel: 2, calendar: calendar)
        XCTAssertEqual(stand.zahl, 12, "Höchstens zwölf Wörter je Runde")
        XCTAssertFalse(Tagesstand.berechne(szenen: [szene], now: now, gemacht: 1, ziel: 2, calendar: calendar).fertig)
        let danach = Tagesstand.berechne(szenen: [szene], now: now, gemacht: 2, ziel: 2, calendar: calendar)
        XCTAssertTrue(danach.fertig)
        XCTAssertEqual(danach.warten, 30)
    }

    func testUnsureSuggestionsWaitForConfirmation() throws {
        let now = date(10)
        let words = [card("a", box: 1, due: date(9), gesehen: date(8)), pruefWort("b", due: date(9))]
        XCTAssertEqual(RundenPlan.faellige(words, now: now).map(\.lemma), ["a"])
        XCTAssertFalse(RundenPlan.auswahl(words, now: now).contains { $0.lemma == "b" }, "Ungeprüft nicht in die Runde")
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
        fehler = RundenPlan.merkeFehler(fehler, a)
        fehler = RundenPlan.merkeFehler(fehler, a)
        XCTAssertEqual(fehler.map(\.lemma), ["a"], "Jedes Wort einmal")
        fehler = RundenPlan.merkeFehler(fehler, b)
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
        XCTAssertEqual(gruppen.reduce(0) { $0 + $1.szenen.count }, 22)
        XCTAssertEqual(Anlass.gruppen([fremd], startszenen: starter).first?.nummer, 1, "Leere Anlässe fallen weg")
    }

    func testWordListIsAlphabeticalIgnoringAccentsAndLeavesOutUnusedStarterWords() {
        let words = ["finestra", "cucchiaio", "bicchiere", "écharpe", "cornetto"].map { card($0) }
        XCTAssertEqual(Register.sortiert(words).map(\.lemma), ["bicchiere", "cornetto", "cucchiaio", "écharpe", "finestra"])
        var start = card("treno")
        start.starterID = "bahnhof.zug"
        var geuebt = card("hotel", box: 1, gesehen: date(8))
        geuebt.starterID = "hotel.hotel"
        XCTAssertEqual(Register.meine(words + [start, geuebt, card("cornetto")]).count, 6, "Eigene und Geübte, jedes Wort einmal")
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
        // Vom Nutzer geänderte Startwörter behalten ihre Übersetzung.
        var tasse = try XCTUnwrap(store.words(language: "it").first { $0.starterID == "cafe.tasse" })
        tasse.translation = "mein Becher"
        tasse.confirmed = true
        store.update(tasse)
        store.uebersetzeStartpaket(native: { _ in "en" })

        let reloaded = WortSpeicher(folder: folder)
        let geprueft = try XCTUnwrap(reloaded.scene(containing: word.id)?.words.first)
        XCTAssertFalse(geprueft.needsReview)
        XCTAssertEqual(geprueft.confirmed, true)
        XCTAssertEqual(reloaded.scene(id: scene.id)?.anlass, "zuhause")
        let neu = try XCTUnwrap(reloaded.scene(containing: kaffee.id)?.words.first { $0.id == kaffee.id })
        XCTAssertEqual(neu.translation, "the coffee", "Neue Erklärsprache")
        XCTAssertEqual(neu.box, 1, "Lernstand bleibt")
        XCTAssertEqual(reloaded.words(language: "it").first { $0.id == tasse.id }?.translation, "mein Becher")
    }

    // MARK: Wiederholungsplan, Tageswechsel, Zeitzonen (24.12.2026)

    private func kalender(_ zone: String) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: zone)!
        return calendar
    }

    private func ordner() -> URL { FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString) }

    func testExtraPracticeDoesNotMoveThePlan() {
        let abend = date(10, 20)
        var word = Wiederholung.richtig(card("treno"), now: abend, calendar: calendar)
        let termin = word.due
        for _ in 0..<5 { word = Wiederholung.richtig(word, now: abend, calendar: calendar) }
        XCTAssertEqual(word.box, 1, "Noch eine Runde am selben Abend lässt das Wort nicht springen")
        XCTAssertEqual(word.due, termin)
        XCTAssertEqual(word.correct, 6)
        word = Wiederholung.richtig(word, now: date(11, 0), calendar: calendar)
        XCTAssertEqual(word.box, 2, "Am Termin zählt es")
        // Ein Fehler holt auch ein lange geplantes Wort auf morgen.
        let falsch = Wiederholung.falsch(word, now: date(11, 9), calendar: calendar)
        XCTAssertEqual(falsch.dueDay, "2026-12-12")
    }

    func testDueDayStaysTheSameDayInAnotherTimeZone() throws {
        let berlin = kalender("Europe/Berlin"), tokio = kalender("Asia/Tokyo"), newYork = kalender("America/New_York")
        let word = Wiederholung.richtig(card("treno"), now: date(10, 22), calendar: berlin)
        XCTAssertEqual(word.dueDay, "2026-12-11")
        for ort in [tokio, newYork] {
            let dort = Wiederholung.amOrt(word, calendar: ort)
            XCTAssertEqual(dort.due, ort.startOfDay(for: try XCTUnwrap(Kalendertag.mittag("2026-12-11", calendar: ort))))
            XCTAssertEqual(Kalendertag.text(dort.due, calendar: ort), "2026-12-11")
        }
        XCTAssertNil(Kalendertag.mittag("Unsinn"))
    }

    func testIntervalsAcrossDaylightSavingChange() throws {
        // Umstellung am 28.3.2027: Der Tag hat 23 Stunden.
        let vorher = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 3, day: 27, hour: 23, minute: 50)))
        let word = Wiederholung.richtig(card("treno"), now: vorher, calendar: calendar)
        XCTAssertEqual(word.dueDay, "2027-03-28")
        let zweites = Wiederholung.richtig(word, now: word.due, calendar: calendar)
        XCTAssertEqual(zweites.dueDay, "2027-03-31")
        let tage = [26, 27, 28, 29].compactMap { calendar.date(from: DateComponents(year: 2027, month: 3, day: $0, hour: 12)) }
        XCTAssertEqual(Serie.laenge(runden: tage, heute: tage[3], calendar: calendar), 4)
    }

    func testStreakAndWeekWithSundayAsFirstWeekday() {
        var us = calendar
        us.firstWeekday = 1
        let runden = [date(14), date(15)]
        XCTAssertEqual(Serie.woche(runden: runden, heute: date(16), calendar: us),
                       [.geuebt, .geuebt, .heute, .kommt, .kommt, .kommt, .kommt], "Immer Montag bis Sonntag")
        // Nach einer langen Pause beginnt die Serie neu und verbraucht keinen freien Tag vor der ersten Runde.
        XCTAssertEqual(Serie.laenge(runden: [date(1), date(16)], heute: date(16), calendar: calendar), 1)
        XCTAssertFalse(Serie.freierTagGenutzt(runden: [date(1), date(16)], heute: date(16), calendar: calendar))
        XCTAssertTrue(Serie.freierTagGenutzt(runden: [date(14)], heute: date(16), calendar: calendar))
    }

    func testRoundStartedBeforeMidnightCountsForThatDay() {
        let folder = ordner()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = WortSpeicher(folder: folder)
        let beginn = Calendar.current.date(bySettingHour: 23, minute: 58, second: 0, of: date(10))!
        let danach = beginn.addingTimeInterval(600)
        store.finishRound(now: beginn)
        XCTAssertEqual(store.roundsToday(now: beginn), 1)
        XCTAssertEqual(store.roundsToday(now: danach), 0, "Der neue Tag hat noch keine Runde")
        store.aktualisiere(now: danach)
        XCTAssertEqual(store.tag, Kalendertag.text(danach), "Der Tageswechsel zeichnet die Ansichten neu")
        XCTAssertEqual(WortSpeicher(folder: folder).rundenTage, store.rundenTage)
    }

    func testDailyGoalFollowsMinutes() {
        XCTAssertEqual([5, 10, 15, 20].map { Tagesziel.runden(minuten: $0) }, [1, 2, 3, 4])
        XCTAssertTrue(Tagesziel.erreicht(gemacht: 0, ziel: 1, offen: 0), "Nichts zu tun: Heute fehlt keins")
        XCTAssertFalse(Tagesziel.erreicht(gemacht: 1, ziel: 2, offen: 5))
        XCTAssertTrue(Tagesziel.erreicht(gemacht: 1, ziel: 2, offen: 0), "Nichts mehr fällig: fertig")
        XCTAssertTrue(Tagesziel.erreicht(gemacht: 2, ziel: 2, offen: 40))
    }

    func testOwnPhotoWordsComeBeforeStarterWordsAndOnlyOnce() {
        let now = date(10)
        var start = (0..<20).map { card("a\($0)", due: date(5)) }
        for i in start.indices { start[i].starterID = "x.\(i)" }
        let eigen = card("zucca", due: date(10, 8))
        var geuebt = card("mela", due: date(9))
        geuebt.lastSeen = date(8)
        let wahl = RundenPlan.auswahl(start + [eigen, card("zucca", due: date(10, 8)), geuebt], now: now)
        XCTAssertEqual(wahl.prefix(3).map(\.lemma), ["mela", "zucca", "a0"], "Fällige, dann eigene neue, dann Startpaket")
        XCTAssertEqual(wahl.filter { $0.lemma == "zucca" }.count, 1)
    }

    func testPairMistakeRatesOnlyTheMissedWord() {
        let vier = ["a", "b", "c", "d"].map { card($0) }
        let paare = Uebung(art: .paare, ziel: vier[0], optionen: vier, loesung: [], kacheln: [], istWiederholung: false)
        let teile = RundenPlan.gewertet(paare, korrekt: false, falsch: [vier[2].id])
        XCTAssertEqual(teile.map(\.korrekt), [true, true, false, true])
        XCTAssertEqual(teile.map(\.word.id), vier.map(\.id))
        let tippen = Uebung(art: .tippen, ziel: vier[1], optionen: [], loesung: [], kacheln: [], istWiederholung: false)
        XCTAssertEqual(RundenPlan.gewertet(tippen, korrekt: false).map(\.word.id), [vier[1].id])
        XCTAssertEqual(RundenPlan.gewertet(tippen, korrekt: false).map(\.korrekt), [false])
    }

    func testSameWordInTwoScenesSharesProgress() throws {
        let folder = ordner()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = WortSpeicher(folder: folder)
        let erste = store.addScene(title: "Küche", language: "it", words: [card("piatto")], image: nil, now: date(2))
        store.answer(try XCTUnwrap(erste.words.first).id, correct: true, now: date(2))
        let zweite = store.addScene(title: "Bar", language: "it", words: [card("piatto")], image: nil, now: date(2))
        XCTAssertEqual(zweite.words.first?.box, 1, "Schon gelerntes Wort beginnt nicht von vorn")
        store.answer(try XCTUnwrap(zweite.words.first).id, correct: true, now: date(4))
        XCTAssertEqual(store.words(language: "it").map(\.box), [2, 2])
    }

    func testOldFileWithDatesIsRead() throws {
        let folder = ordner()
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let json = #"{"scenes": [], "rounds": ["2026-12-10T12:00:00Z", "2026-12-11T12:00:00Z"]}"#
        try Data(json.utf8).write(to: folder.appendingPathComponent("wortfang.json"))
        XCTAssertEqual(WortSpeicher(folder: folder).rundenTage.count, 2)
    }

    func testDamagedFileIsKeptAside() throws {
        let folder = ordner()
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try Data("kaputt".utf8).write(to: folder.appendingPathComponent("wortfang.json"))
        let store = WortSpeicher(folder: folder)
        XCTAssertTrue(store.beschaedigt)
        store.ensureStarterPack(language: "it", native: "de")
        let dateien = try FileManager.default.contentsOfDirectory(atPath: folder.path)
        XCTAssertTrue(dateien.contains { $0.hasPrefix("wortfang-beschaedigt-") }, "Nie überschreiben")
        store.deleteAll()
        XCTAssertTrue(try FileManager.default.contentsOfDirectory(atPath: folder.path).isEmpty, "Löschen nimmt auch die Sicherung mit")
    }

    func testDeleteAllRemovesSettingsAndReminder() throws {
        let folder = ordner()
        defer { try? FileManager.default.removeItem(at: folder) }
        let name = "wortfang.test.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let keys = [Lernsprache.key, AppRecipe.minutesKey, AppRecipe.levelKey, AppRecipe.reasonKey, Erklaersprache.key,
                    AppSprache.key, Reise.ortKey, Reise.datumKey, Erinnerung.enabledKey, Erinnerung.hourKey, Erinnerung.minuteKey]
        for key in keys { defaults.set("1", forKey: key) }
        defaults.set("bleibt", forKey: "core.etwas")
        let store = WortSpeicher(folder: folder)
        store.ensureStarterPack(language: "it", native: "de")
        AppDaten.allesLoeschen(store: store, defaults: defaults)
        AppSprache.anwenden()
        for key in keys { XCTAssertNil(defaults.persistentDomain(forName: name)?[key], key) }
        XCTAssertEqual(defaults.string(forKey: "core.etwas"), "bleibt")
        XCTAssertTrue(store.scenes.isEmpty)
        store.ensureStarterPack(language: "it", native: "de")
        XCTAssertTrue(store.scenes.isEmpty, "Direkt nach dem Löschen entsteht nichts Neues")
        store.hauptbereichOffen()
        store.ensureStarterPack(language: "it", native: "de")
        XCTAssertEqual(store.scenes.count, 12)
    }

    func testReminderDatesSkipPractisedDay() {
        let frueh = Erinnerung.termine(ab: date(14, 10), stunde: 19, minute: 30, geuebtHeute: false, calendar: calendar)
        XCTAssertEqual(frueh.count, 14)
        XCTAssertEqual(frueh.first, date(14, 19).addingTimeInterval(1800))
        let geuebt = Erinnerung.termine(ab: date(14, 10), stunde: 19, minute: 30, geuebtHeute: true, calendar: calendar)
        XCTAssertEqual(geuebt.first, date(15, 19).addingTimeInterval(1800))
        let spaet = Erinnerung.termine(ab: date(14, 21), stunde: 19, minute: 30, geuebtHeute: false, calendar: calendar)
        XCTAssertEqual(spaet.count, 13)
        XCTAssertGreaterThanOrEqual(Erinnerung.ids.count, frueh.count)
    }

    func testTripUsesStarterScenesUnlessSwitchedOff() throws {
        let pack = try XCTUnwrap(Startpaket.laden())
        var szenen = pack.szenen(lernsprache: "it", muttersprache: "de", now: date(1))
        let vorrang = Reise.vorrang(scenes: szenen, datum: date(20), now: date(10), calendar: calendar)
        XCTAssertEqual(vorrang.count, 32, "Bahnhof, Hotel, Restaurant und Weg")
        let hotel = try XCTUnwrap(szenen.firstIndex { $0.starterID == "hotel" })
        szenen[hotel].trip = false
        XCTAssertEqual(Reise.vorrang(scenes: szenen, datum: date(20), now: date(10), calendar: calendar).count, 24)
        XCTAssertTrue(Reise.stehtAn(date(10, 1), now: date(10, 22), calendar: calendar))
        XCTAssertFalse(Reise.stehtAn(date(9), now: date(10), calendar: calendar), "Vorbei: verschwindet von „Heute“")
    }

    // MARK: Sprache

    func testExplanationLanguageIsNeverTheTargetLanguage() {
        XCTAssertEqual(Erklaersprache.aufloesen(gewaehlt: "", bevorzugt: ["it-IT", "de-DE"], lernsprache: "it"), "de")
        XCTAssertEqual(Erklaersprache.aufloesen(gewaehlt: "it", bevorzugt: ["it-IT"], lernsprache: "it"), "en")
        XCTAssertEqual(Erklaersprache.aufloesen(gewaehlt: "", bevorzugt: ["en-US"], lernsprache: "en"), "de")
    }

    func testPluralForms() {
        XCTAssertEqual(Mehrzahl.anhang(1, sprache: "de"), ".one")
        XCTAssertEqual(Mehrzahl.anhang(0, sprache: "de"), "")
        XCTAssertEqual(Mehrzahl.anhang(0, sprache: "fr"), ".one")
        XCTAssertEqual([1, 2, 4, 5, 12, 14, 22, 25].map { Mehrzahl.anhang($0, sprache: "pl") },
                       [".one", ".few", ".few", "", "", "", ".few", ""])
        for key in ["scene.words", "trip.left", "today.streak", "catch.caught", "today.tomorrow", "me.sub.free", "today.missing", "scene.missing",
                    "today.practice", "today.practice.tomorrow", "today.round.all", "today.round.some", "round.part.left",
                    "me.known", "round.done.known", "round.back", "word.plan.in", "words.count", "catch.unsure", "round.extra.link"] {
            XCTAssertNotEqual(TN(key, 1), key + ".one")
            XCTAssertNotEqual(TN(key, 5), key)
        }
    }

    func testLettersMissingOnForeignKeyboards() {
        func wort(_ lemma: String, _ sprache: String) -> WordCard {
            WordCard(language: sprache, lemma: lemma, article: "", plural: "", example: "", exampleTranslation: "",
                     translation: "x", confidence: "high", needsReview: false, due: date(1))
        }
        XCTAssertTrue(Eingabe.stimmt("mleko z maslem", wort("mleko z masłem", "pl")))
        XCTAssertTrue(Eingabe.stimmt("strasse", wort("Straße", "de")))
        XCTAssertTrue(Eingabe.stimmt("oeuf", wort("œuf", "fr")))
        XCTAssertTrue(Eingabe.gesagt("10", wort("dieci", "it")), "Die Erkennung schreibt Zahlen als Ziffern")
        XCTAssertFalse(Eingabe.gesagt("11", wort("dieci", "it")))
        XCTAssertEqual(Register.sortiert([wort("mleko", "pl"), wort("łyżka", "pl")]).map(\.lemma), ["łyżka", "mleko"])
    }

    // MARK: Bilder und Schilder

    func testStarterPicturesAndPositions() throws {
        let pack = try XCTUnwrap(Startpaket.laden())
        let ids = Set(pack.scenes.flatMap { $0.words.map(\.id) })
        for scene in pack.scenes {
            XCTAssertNotNil(StartBild.bild(scene.id), "Bild für \(scene.id)")
            XCTAssertTrue(scene.words.contains { StartBild.lage($0.id) != nil }, "Mindestens ein Schild in \(scene.id)")
        }
        for (id, xy) in StartBild.lagen {
            XCTAssertTrue(ids.contains(id), id)
            XCTAssertTrue(xy.count == 4 && xy.allSatisfy { (0...1).contains($0) }, id)
        }
    }

    /// Rot heißt nur „fehlt“: Nach einem Fehler steht das richtige Wort nicht auf Rot.
    func testRedMeansMissingOnly() {
        XCTAssertTrue(SchildZustand.leer.rot)
        XCTAssertFalse([SchildZustand.falsch, .richtig, .wort, .unsicher, .punkt, .sitzt].contains { $0.rot })
    }

    /// Alle erkannten Dinge des Frühstücks sind im Ergebnis zu sehen; was der Ausschnitt nicht zeigt, zählt als außerhalb.
    func testCropShowsAsManyThingsAsPossible() throws {
        let szene = try XCTUnwrap(BeispielSzenen.szene("fruehstueck"))
        let schilder = BeispielFoto.schilder(szene, zustand: Dictionary(uniqueKeysWithValues: szene.woerter.map { ($0.id, SchildZustand.wort) }), sprache: "it")
        XCTAssertEqual(schilder.count, 6)
        let bild = CGSize(width: 787, height: 960), rahmen = CGSize(width: 390, height: 430)
        let feld = Ausschnitt.alle.feld(bild: bild, rahmen: rahmen, schilder: schilder)
        XCTAssertTrue(schilder.allSatisfy { Bildfeld.sicht($0.lage, $0.umfang, in: feld, rahmen: rahmen) != nil })
        XCTAssertLessThanOrEqual(feld.minY, 0.01)
        XCTAssertGreaterThanOrEqual(feld.maxY, rahmen.height - 0.01)
        XCTAssertNil(Bildfeld.sicht(CGPoint(x: 0.5, y: 0.98), CGSize(width: 0.1, height: 0.04), in: CGRect(x: 0, y: 0, width: 390, height: 900), rahmen: rahmen))
    }

    /// Auch ein schon bekanntes Wort steht neben seinem Ding, wenn dort Platz ist.
    func testLabelStandsBesideItsThing() throws {
        let rahmen = CGSize(width: 393, height: 460)
        let gabel = Schilder.Ding(punkt: CGPoint(x: 336, y: 345), groesse: CGSize(width: 67, height: 165), schild: CGSize(width: 116, height: 32), gefragt: false)
        let platz = try XCTUnwrap(Schilder.anordnen([gabel], rahmen: rahmen)[0])
        XCTAssertFalse(Schilder.stoesst(platz, Schilder.schutz(gabel, rahmen: rahmen)))
    }

    func testLabelsNeverOverlap() {
        let rahmen = CGSize(width: 350, height: 280)
        let punkte = [CGPoint(x: 100, y: 120), CGPoint(x: 120, y: 125), CGPoint(x: 110, y: 140), CGPoint(x: 340, y: 10),
                      CGPoint(x: 10, y: 270), CGPoint(x: 200, y: 140)]
        let dinge = punkte.map {
            Schilder.Ding(punkt: $0, groesse: CGSize(width: 40, height: 40), schild: CGSize(width: 96, height: 32), gefragt: false)
        }
        let plaetze = Schilder.anordnen(dinge, rahmen: rahmen).compactMap { $0 }
        XCTAssertGreaterThanOrEqual(plaetze.count, 5)
        for (i, a) in plaetze.enumerated() {
            XCTAssertTrue(CGRect(origin: .zero, size: rahmen).contains(a), "Im Bild")
            for b in plaetze.dropFirst(i + 1) { XCTAssertFalse(Schilder.stoesst(a, b), "Schilder verdecken sich nicht") }
            for p in punkte { XCTAssertFalse(a.contains(p), "Punkte bleiben frei") }
        }
    }

    /// Das Schild am gefragten Ding verdeckt es nie: jedes Beispielwort, wie „Heute“ und wie die Runde es zeigt.
    func testLabelNeverCoversTheThingAskedFor() {
        XCTAssertEqual(BeispielSzenen.alle.count, 6)
        for szene in BeispielSzenen.alle {
            let bild = BeispielSzenen.foto(szene)?.size ?? CGSize(width: 1000, height: 1333)
            for wort in szene.woerter {
                let lage = CGPoint(x: wort.x, y: wort.y), umfang = CGSize(width: wort.w, height: wort.h)
                for fall in [(rahmen: CGSize(width: 393, height: 466), nah: false, schild: CGSize(width: 118, height: 32)),
                             (rahmen: CGSize(width: 393, height: 384), nah: true, schild: CGSize(width: 180, height: 44))] {
                    let ausschnitt: Ausschnitt = fall.nah ? .ding(lage, umfang) : .mitte(CGPoint(x: 0.5, y: 0.52), zoom: 1)
                    let feld = ausschnitt.feld(bild: bild, rahmen: fall.rahmen)
                    let punkt = Bildfeld.punkt(lage, in: feld)
                    guard CGRect(origin: .zero, size: fall.rahmen).insetBy(dx: 6, dy: 6).contains(punkt) else {
                        XCTAssertFalse(fall.nah, "In der Runde ist das Ding immer im Bild: \(wort.id)")
                        continue
                    }
                    let ding = Schilder.Ding(punkt: punkt, groesse: CGSize(width: umfang.width * feld.width, height: umfang.height * feld.height),
                                             schild: fall.schild, gefragt: true)
                    let platz = Schilder.anordnen([ding], rahmen: fall.rahmen)[0]
                    XCTAssertNotNil(platz, "\(szene.id) \(wort.id)")
                    if let platz { XCTAssertFalse(Schilder.stoesst(platz, Schilder.schutz(ding, rahmen: fall.rahmen)), "\(szene.id) \(wort.id)") }
                }
            }
        }
    }

    /// Alle Beispielfotos: Lage, Größe und Wort je Ding, dazu die Fotos des Startpakets.
    private func fotos(_ language: String) throws -> [(id: String, bild: CGSize, words: [WordCard])] {
        var liste: [(id: String, bild: CGSize, words: [WordCard])] = []
        for szene in BeispielSzenen.alle {
            let bild = try XCTUnwrap(BeispielSzenen.foto(szene)).size
            let words = szene.woerter.compactMap { $0.karte(lernsprache: language, muttersprache: "en", now: date(1)) }
            liste.append((id: szene.id, bild: bild, words: words))
        }
        let pack = try XCTUnwrap(Startpaket.laden())
        for szene in pack.szenen(lernsprache: language, muttersprache: "en", now: date(1)) {
            let id = try XCTUnwrap(szene.starterID)
            let bild = try XCTUnwrap(StartBild.bild(id)).size
            liste.append((id: "start-" + id, bild: bild, words: szene.words.filter { $0.lage != nil }))
        }
        return liste
    }

    private func flaeche(_ word: WordCard) -> CGRect {
        let lage = word.lage ?? .zero, umfang = word.umfang
        return CGRect(x: lage.x - umfang.width / 2, y: lage.y - umfang.height / 2, width: umfang.width, height: umfang.height)
    }

    /// Runde: Das Lückenschild liegt auf keinem anderen benannten Ding, denn das könnte als Antwort dastehen (Apfel und Milch).
    /// Ausgenommen ist nur die Ärztin: Sie füllt mit ihrem Tisch das ganze Foto.
    func testGapNeverCoversAnotherNamedThing() throws {
        let rahmen = CGSize(width: 402, height: 436)
        for language in ["it", "de", "fr", "pl"] {
            for foto in try fotos(language) where foto.id != "start-arzt" {
                for word in foto.words {
                    let lage = try XCTUnwrap(word.lage)
                    let nachbarn = foto.words.filter { $0.id != word.id }.map(flaeche)
                    let text = word.display.gesetzt
                    let schriften: [CGFloat] = text.count > 18 ? [17] : [24, 17]
                    let sicht = Schilder.nahsicht(bild: foto.bild, rahmen: rahmen, lage: lage, umfang: word.umfang, nachbarn: nachbarn, schriften: schriften) { schrift in
                        [SzenenFoto.mass(text, extra: 0, schrift: schrift), SzenenFoto.mass(text, extra: 24, schrift: schrift)]
                    }
                    let name = "\(language) \(foto.id) \(text)"
                    XCTAssertTrue(sicht.frei, name)
                    let teil = try XCTUnwrap(Bildfeld.sicht(lage, word.umfang, in: sicht.feld, rahmen: rahmen), name)
                    let schild = SzenenFoto.mass(text, extra: 0, schrift: sicht.schrift)
                    let ding = Schilder.Ding(punkt: teil.punkt, groesse: teil.groesse, schild: schild, gefragt: true)
                    let andere = Bildfeld.sichtbare(nachbarn, in: sicht.feld, rahmen: rahmen)
                    let platz = try XCTUnwrap(Schilder.anordnen([ding], rahmen: rahmen, andere: andere)[0], name)
                    for feld in andere where !feld.contains(teil.punkt) { XCTAssertFalse(Schilder.stoesst(platz, feld), name) }
                }
            }
        }
    }

    /// Ganzes Beispielfoto mit allen Schildern: Keines liegt auf einem anderen benannten Ding.
    func testLabelsNeverCoverOtherThingsInTheExamplePhotos() throws {
        let rahmen = CGSize(width: 402, height: 496)
        for foto in try fotos("it") where !foto.id.hasPrefix("start-") {
            let schilder = Schild.aus(foto.words) { _ in .wort }
            let feld = Ausschnitt.alle.feld(bild: foto.bild, rahmen: rahmen, schilder: schilder)
            var dinge: [Schilder.Ding] = []
            var andere: [CGRect] = []
            for schild in schilder {
                if let teil = Bildfeld.sicht(schild.lage, schild.umfang, in: feld, rahmen: rahmen) {
                    let mass = SzenenFoto.mass(schild.text, extra: 0, schrift: 16)
                    dinge.append(Schilder.Ding(punkt: teil.punkt, groesse: teil.groesse, schild: mass, gefragt: false))
                } else {
                    andere += Bildfeld.sichtbare([schild.feld], in: feld, rahmen: rahmen)
                }
            }
            let plaetze = Schilder.anordnen(dinge, rahmen: rahmen, andere: andere)
            for i in dinge.indices {
                let platz = try XCTUnwrap(plaetze[i], foto.id)
                for verboten in Schilder.tabu(i, dinge, andere: andere, rahmen: rahmen) {
                    XCTAssertFalse(Schilder.stoesst(platz, verboten), "\(foto.id) \(i)")
                }
            }
        }
    }

    /// „Für heute geschafft“: Der Faden zum Käse läuft nicht hinter dem Schild des Apfels durch, sonst gehörte es scheinbar zu beiden.
    func testNoLineRunsBehindAnotherLabelInTheSupermarket() throws {
        let geuebt: Set<String> = ["supermarkt.apfel", "supermarkt.brot", "supermarkt.kaese"]
        for language in AppSprache.supported {
            let foto = try XCTUnwrap(try fotos(language).first { $0.id == "start-supermarkt" })
            let words = foto.words.filter { geuebt.contains($0.starterID ?? "") }
            XCTAssertEqual(words.count, 3)
            let nachbarn = foto.words.filter { !geuebt.contains($0.starterID ?? "") }.map(flaeche)
            let schilder = Schild.aus(words) { _ in .richtig }
            for breite in [CGFloat(375), 402, 420] {
                for hoehe in stride(from: CGFloat(160), through: 320, by: 20) {
                    let rahmen = CGSize(width: breite, height: hoehe)
                    let feld = Ausschnitt.alle.feld(bild: foto.bild, rahmen: rahmen, schilder: schilder)
                    var dinge: [Schilder.Ding] = []
                    for schild in schilder {
                        let teil = try XCTUnwrap(Bildfeld.sicht(schild.lage, schild.umfang, in: feld, rahmen: rahmen))
                        let mass = SzenenFoto.mass(schild.text, extra: 24, schrift: 15)
                        dinge.append(Schilder.Ding(punkt: teil.punkt, groesse: teil.groesse, schild: mass, gefragt: true, entbehrlich: true))
                    }
                    let andere = Bildfeld.sichtbare(nachbarn, in: feld, rahmen: rahmen)
                    let plaetze = Schilder.anordnen(dinge, rahmen: rahmen, andere: andere)
                    let name = "\(language) \(breite) \(hoehe)"
                    XCTAssertEqual(Schilder.hinterFremden(dinge, plaetze), 0, name)
                    XCTAssertEqual(plaetze.compactMap { $0 }.count, 3, name)
                }
            }
        }
    }

    /// „Für heute geschafft“: Die Fäden kreuzen sich nicht und sind zusammen kurz. „il formaggio“ hängt am Käse, „la mela“ steht über dem Apfel.
    func testLinesInTheSupermarketAreShortAndDoNotCross() throws {
        let geuebt: Set<String> = ["supermarkt.apfel", "supermarkt.brot", "supermarkt.kaese"]
        for language in AppSprache.supported {
            let foto = try XCTUnwrap(try fotos(language).first { $0.id == "start-supermarkt" })
            let words = foto.words.filter { geuebt.contains($0.starterID ?? "") }
            let nachbarn = foto.words.filter { !geuebt.contains($0.starterID ?? "") }.map(flaeche)
            let schilder = Schild.aus(words) { _ in .richtig }
            let apfel = try XCTUnwrap(words.firstIndex { $0.starterID == "supermarkt.apfel" })
            let kaese = try XCTUnwrap(words.firstIndex { $0.starterID == "supermarkt.kaese" })
            for breite in [CGFloat(375), 402, 420] {
                for hoehe in stride(from: CGFloat(160), through: 320, by: 20) {
                    let rahmen = CGSize(width: breite, height: hoehe)
                    let feld = Ausschnitt.alle.feld(bild: foto.bild, rahmen: rahmen, schilder: schilder)
                    var dinge: [Schilder.Ding] = []
                    for schild in schilder {
                        let teil = try XCTUnwrap(Bildfeld.sicht(schild.lage, schild.umfang, in: feld, rahmen: rahmen))
                        let mass = SzenenFoto.mass(schild.text, extra: 24, schrift: 15)
                        dinge.append(Schilder.Ding(punkt: teil.punkt, groesse: teil.groesse, schild: mass, gefragt: true, entbehrlich: true))
                    }
                    let andere = Bildfeld.sichtbare(nachbarn, in: feld, rahmen: rahmen)
                    let plaetze = Schilder.anordnen(dinge, rahmen: rahmen, andere: andere)
                    let name = "\(language) \(breite) \(hoehe)"
                    XCTAssertEqual(Schilder.kreuzungen(dinge, plaetze), 0, name)
                    var laengen: [CGFloat] = []
                    for (ding, platz) in zip(dinge, plaetze) {
                        let ende = Schilder.ansatz(ding.punkt, try XCTUnwrap(platz, name))
                        laengen.append(hypot(ende.x - ding.punkt.x, ende.y - ding.punkt.y))
                    }
                    XCTAssertLessThan(laengen.reduce(0, +), 300, name)
                    guard language == "it", hoehe >= 280 else { continue }
                    let mela = try XCTUnwrap(plaetze[apfel], name)
                    XCTAssertLessThan(mela.maxY, dinge[apfel].punkt.y, name)
                    XCTAssertTrue(mela.minX < dinge[apfel].punkt.x && dinge[apfel].punkt.x < mela.maxX, name)
                    XCTAssertLessThan(laengen[kaese], 60, name)
                }
            }
        }
    }

    func testCrossingLinesAreCounted() {
        let schild = CGSize(width: 40, height: 20)
        let links = Schilder.Ding(punkt: CGPoint(x: 50, y: 200), groesse: schild, schild: schild, gefragt: true)
        let rechts = Schilder.Ding(punkt: CGPoint(x: 250, y: 200), groesse: schild, schild: schild, gefragt: true)
        let obenLinks = CGRect(x: 30, y: 40, width: 40, height: 20), obenRechts = CGRect(x: 230, y: 40, width: 40, height: 20)
        XCTAssertEqual(Schilder.kreuzungen([links, rechts], [obenRechts, obenLinks]), 1)
        XCTAssertEqual(Schilder.kreuzungen([links, rechts], [obenLinks, obenRechts]), 0)
        XCTAssertEqual(Schilder.kreuzungen([links, rechts], [obenLinks, nil]), 0)
    }

    /// Dieselbe Regel für jedes Foto mit allen Wörtern: Eher bleibt nur der Punkt, als dass ein Faden hinter einem fremden Schild läuft.
    func testNoLineRunsBehindAnotherLabelInAnyPhoto() throws {
        for rahmen in [CGSize(width: 402, height: 496), CGSize(width: 375, height: 300)] {
            for foto in try fotos("it") {
                let schilder = Schild.aus(foto.words) { _ in .wort }
                let feld = Ausschnitt.alle.feld(bild: foto.bild, rahmen: rahmen, schilder: schilder)
                var dinge: [Schilder.Ding] = []
                for schild in schilder {
                    guard let teil = Bildfeld.sicht(schild.lage, schild.umfang, in: feld, rahmen: rahmen) else { continue }
                    let mass = SzenenFoto.mass(schild.text, extra: 0, schrift: 16)
                    dinge.append(Schilder.Ding(punkt: teil.punkt, groesse: teil.groesse, schild: mass, gefragt: false))
                }
                let plaetze = Schilder.anordnen(dinge, rahmen: rahmen)
                XCTAssertEqual(Schilder.hinterFremden(dinge, plaetze), 0, "\(foto.id) \(rahmen)")
            }
        }
    }

    func testLineThroughALabelIsFoundExactly() {
        let feld = CGRect(x: 100, y: 100, width: 80, height: 30)
        XCTAssertTrue(Schilder.laeuft(von: CGPoint(x: 0, y: 115), nach: CGPoint(x: 400, y: 115), durch: feld))
        XCTAssertTrue(Schilder.laeuft(von: CGPoint(x: 90, y: 108), nach: CGPoint(x: 108, y: 90), durch: feld.insetBy(dx: -2, dy: -2)), "nur eine Ecke")
        XCTAssertFalse(Schilder.laeuft(von: CGPoint(x: 0, y: 100), nach: CGPoint(x: 400, y: 100), durch: feld), "an der Kante entlang")
        XCTAssertFalse(Schilder.laeuft(von: CGPoint(x: 0, y: 115), nach: CGPoint(x: 90, y: 115), durch: feld), "endet davor")
        XCTAssertFalse(Schilder.laeuft(von: CGPoint(x: 140, y: 0), nach: CGPoint(x: 140, y: 100), durch: feld), "endet am Rand")
    }

    /// Kleine Bilder zeigen das ganze Ding, nicht nur seine Mitte (Mülleimer).
    func testSmallPictureShowsTheWholeThing() throws {
        let seite: CGFloat = 50
        for foto in try fotos("it") {
            for word in foto.words {
                let lage = try XCTUnwrap(word.lage)
                let feld = DingBild.feld(bild: foto.bild, lage: lage, umfang: word.umfang, seite: seite)
                let ganz = flaeche(word).intersection(CGRect(x: 0, y: 0, width: 1, height: 1))
                let links = feld.minX + ganz.minX * feld.width, rechts = feld.minX + ganz.maxX * feld.width
                let oben = feld.minY + ganz.minY * feld.height, unten = feld.minY + ganz.maxY * feld.height
                XCTAssertGreaterThanOrEqual(min(links, oben), -0.5, "\(foto.id) \(word.display)")
                XCTAssertLessThanOrEqual(max(rechts, unten), seite + 0.5, "\(foto.id) \(word.display)")
            }
        }
    }

    /// Ein leerer Himmel steht nie vorn auf einem Stapel, wenn ein anderes Wort etwas zeigt.
    func testStackPictureIsNotAnEmptySurface() throws {
        var bilder: [UUID: UIImage] = [:]
        var words: [String: WordCard] = [:]
        for szene in BeispielSzenen.alle {
            let bild = try XCTUnwrap(BeispielSzenen.foto(szene))
            for wort in szene.woerter {
                let karte = try XCTUnwrap(wort.karte(lernsprache: "it", muttersprache: "de", now: date(1)))
                words[wort.id] = karte
                bilder[karte.id] = bild
            }
        }
        let himmel = try XCTUnwrap(words["cielo"]), butter = try XCTUnwrap(words["burro"])
        XCTAssertEqual(Bildkontrast.vorn([himmel, butter]) { bilder[$0.id] }?.id, butter.id)
        XCTAssertEqual(Bildkontrast.vorn([himmel]) { bilder[$0.id] }?.id, himmel.id, "Lieber dieses Bild als keines")
        XCTAssertNil(Bildkontrast.vorn([]) { bilder[$0.id] })
    }

    /// Abschluss: Das Hundefoto (716 Bildpunkte breit) steht nicht im breiten Feld und wird nicht über seine Schärfe vergrößert.
    func testFinishPicturesStaySharp() {
        let a = card("collare"), b = card("arancia"), c = card("formaggio")
        let breiten: [UUID: CGFloat] = [a.id: 716, b.id: 900, c.id: 1365]
        let sortiert = RundenAbschluss.schaerfstesZuerst([a, b, c]) { breiten[$0.id] ?? 0 }
        XCTAssertEqual(sortiert.map(\.id), [c.id, a.id, b.id])
        let bild = CGSize(width: 716, height: 884), rahmen = CGSize(width: 200, height: 220)
        let grenze = Bildfeld.scharf(bild: bild, rahmen: rahmen)
        let feld = Bildfeld.feld(bild: bild, rahmen: rahmen, auf: CGPoint(x: 0.56, y: 0.349), umfang: CGSize(width: 0.24, height: 0.085), hoechstens: grenze)
        XCTAssertLessThanOrEqual(feld.width * 3 / bild.width, 1.26)
    }

    /// Füllt ein Ding einen flachen Rahmen, gibt es trotzdem ein Schild, und seine Mitte bleibt frei.
    func testHugeThingStillGetsALabel() throws {
        let rahmen = CGSize(width: 393, height: 190)
        let ding = Schilder.Ding(punkt: CGPoint(x: 196, y: 95), groesse: CGSize(width: 300, height: 400), schild: CGSize(width: 120, height: 34), gefragt: true)
        let platz = try XCTUnwrap(Schilder.anordnen([ding], rahmen: rahmen)[0])
        XCTAssertFalse(platz.contains(ding.punkt))
    }

    /// Erster Tag: Jede der sechs Lücken im Café trägt ihr Schild.
    func testEveryGapInTheCafeHasItsLabel() {
        let rahmen = CGSize(width: 393, height: 295)
        let namen = ["kaffee", "tasse", "zucker", "rechnung", "tisch", "croissant"]
        let dinge = namen.compactMap { name -> Schilder.Ding? in
            guard let lage = StartBild.lage("cafe." + name), let umfang = StartBild.umfang("cafe." + name) else { return nil }
            let punkt = CGPoint(x: lage.x * rahmen.width, y: lage.y * rahmen.height)
            let groesse = CGSize(width: umfang.width * rahmen.width, height: umfang.height * rahmen.height)
            return Schilder.Ding(punkt: punkt, groesse: groesse, schild: CGSize(width: 96, height: 32), gefragt: true)
        }
        XCTAssertEqual(dinge.count, 6)
        XCTAssertEqual(Schilder.anordnen(dinge, rahmen: rahmen).compactMap { $0 }.count, 6)
    }

    /// Hundefoto auf „Heute“: alle fünf Schilder, keines auf dem Kopf.
    func testNoLabelOnTheDogsHead() throws {
        let szene = try XCTUnwrap(BeispielSzenen.szene("hund"))
        let kopf = try XCTUnwrap(szene.frei?.first)
        XCTAssertEqual(kopf.count, 4)
        let rahmen = CGSize(width: 402, height: 496)
        let sperre = CGRect(x: kopf[0] * rahmen.width, y: kopf[1] * rahmen.height, width: kopf[2] * rahmen.width, height: kopf[3] * rahmen.height)
        let dinge = szene.woerter.map { wort -> Schilder.Ding in
            let punkt = CGPoint(x: wort.x * rahmen.width, y: wort.y * rahmen.height)
            let groesse = CGSize(width: wort.w * rahmen.width, height: wort.h * rahmen.height)
            return Schilder.Ding(punkt: punkt, groesse: groesse, schild: CGSize(width: 90, height: 32), gefragt: wort.tage <= 0)
        }
        let plaetze = Schilder.anordnen(dinge, rahmen: rahmen, sperre: [sperre]).compactMap { $0 }
        XCTAssertEqual(plaetze.count, 5)
        XCTAssertFalse(plaetze.contains { Schilder.stoesst($0, sperre) })
    }

    /// Fäden laufen genau gerade oder deutlich schräg, nie nur wenige Grad schief: Hund, Frühstück und Ergebnis.
    func testLinesAreStraightOrClearlySlanted() throws {
        let rahmen = CGSize(width: 402, height: 480)
        for foto in try fotos("it") where ["hund", "fruehstueck", "kueche"].contains(foto.id) {
            let feld = Bildfeld.feld(bild: foto.bild, rahmen: rahmen)
            var dinge: [Schilder.Ding] = []
            for word in foto.words {
                let lage = try XCTUnwrap(word.lage)
                guard let teil = Bildfeld.sicht(lage, word.umfang, in: feld, rahmen: rahmen) else { continue }
                let mass = SzenenFoto.mass(word.display.gesetzt, extra: 0, schrift: 16)
                dinge.append(Schilder.Ding(punkt: teil.punkt, groesse: teil.groesse, schild: mass, gefragt: false))
            }
            let plaetze = Schilder.anordnen(dinge, rahmen: rahmen)
            for i in dinge.indices {
                guard let platz = plaetze[i] else { continue }
                let ende = Schilder.ansatz(dinge[i].punkt, platz)
                XCTAssertFalse(Schilder.schief(dinge[i].punkt, ende), "\(foto.id) \(i)")
            }
        }
        XCTAssertTrue(Schilder.schief(.zero, CGPoint(x: 100, y: 5)))
        XCTAssertFalse(Schilder.schief(.zero, CGPoint(x: 100, y: 0)))
        XCTAssertFalse(Schilder.schief(.zero, CGPoint(x: 100, y: 60)))
    }

    /// Runde und Abschluss: Das Schild am Halsband oder an der Nase liegt nicht auf dem Kopf.
    func testNoLabelOnTheDogsHeadInTheCloseUp() throws {
        let szene = try XCTUnwrap(BeispielSzenen.szene("hund"))
        let bild = try XCTUnwrap(BeispielSzenen.foto(szene)).size
        let kopf = try XCTUnwrap(szene.freieStellen.first)
        let rahmen = CGSize(width: 402, height: 436)
        for id in ["naso", "collare"] {
            let wort = try XCTUnwrap(szene.woerter.first { $0.id == id })
            let lage = CGPoint(x: wort.x, y: wort.y), umfang = CGSize(width: wort.w, height: wort.h)
            let mass = SzenenFoto.mass("il " + id, extra: 0, schrift: 24)
            let sicht = Schilder.nahsicht(bild: bild, rahmen: rahmen, lage: lage, umfang: umfang, nachbarn: [], schriften: [24],
                                          gesperrt: szene.freieStellen) { _ in [mass] }
            let teil = try XCTUnwrap(Bildfeld.sicht(lage, umfang, in: sicht.feld, rahmen: rahmen))
            let ding = Schilder.Ding(punkt: teil.punkt, groesse: teil.groesse, schild: mass, gefragt: true)
            let sperre = szene.freieStellen.map { Bildfeld.flaeche($0, in: sicht.feld) }
            let platz = try XCTUnwrap(Schilder.anordnen([ding], rahmen: rahmen, sperre: sperre)[0], id)
            XCTAssertFalse(Schilder.stoesst(platz, Bildfeld.flaeche(kopf, in: sicht.feld)), id)
        }
    }

    /// Ergebnis: Das Schild der Gabel steht neben ihr, kein langer Faden quer über den Teller.
    func testLabelsStayCloseInTheResult() throws {
        let foto = try XCTUnwrap(try fotos("it").first { $0.id == "fruehstueck" })
        let rahmen = CGSize(width: 402, height: 433)
        let feld = Bildfeld.feld(bild: foto.bild, rahmen: rahmen)
        var dinge: [Schilder.Ding] = []
        for word in foto.words {
            let lage = try XCTUnwrap(word.lage)
            guard let teil = Bildfeld.sicht(lage, word.umfang, in: feld, rahmen: rahmen) else { continue }
            let mass = SzenenFoto.mass(word.display.gesetzt, extra: 0, schrift: 16)
            dinge.append(Schilder.Ding(punkt: teil.punkt, groesse: teil.groesse, schild: mass, gefragt: false))
        }
        let plaetze = Schilder.anordnen(dinge, rahmen: rahmen)
        for i in dinge.indices {
            let ende = Schilder.ansatz(dinge[i].punkt, try XCTUnwrap(plaetze[i]))
            XCTAssertLessThan(hypot(ende.x - dinge[i].punkt.x, ende.y - dinge[i].punkt.y), 130, "\(i)")
        }
    }

    /// „Ich“: Die fünf Stapel zeigen fünf verschiedene Fotos.
    func testStacksShowDifferentPhotos() throws {
        var stapel: [[WordCard]] = Array(repeating: [], count: 5)
        var orte: [UUID: UUID] = [:]
        var bilder: [UUID: UIImage] = [:]
        for szene in BeispielSzenen.alle {
            let ort = UUID()
            let bild = try XCTUnwrap(BeispielSzenen.foto(szene))
            for wort in szene.woerter {
                let karte = try XCTUnwrap(wort.karte(lernsprache: "it", muttersprache: "de", now: date(1)))
                stapel[wort.stufe - 1].append(karte)
                orte[karte.id] = ort
                bilder[karte.id] = bild
            }
        }
        let vorne = Bildkontrast.vorne(stapel, ort: { orte[$0.id] }) { bilder[$0.id] }
        XCTAssertEqual(vorne.compactMap { $0 }.count, 5)
        XCTAssertEqual(Set(vorne.compactMap { $0 }.compactMap { orte[$0.id] }).count, 5)
    }

    /// Der Faden setzt nie an einer Ecke des Schilds an: seitlich in der Mitte der Seite, schräg in der Mitte der Kante.
    func testLinesStartInTheMiddleOfTheLabel() {
        let platz = CGRect(x: 100, y: 100, width: 80, height: 32)
        XCTAssertEqual(Schilder.ansatz(CGPoint(x: 260, y: 130), platz), CGPoint(x: 180, y: 116))
        XCTAssertEqual(Schilder.ansatz(CGPoint(x: 20, y: 140), platz), CGPoint(x: 100, y: 116))
        XCTAssertEqual(Schilder.ansatz(CGPoint(x: 190, y: 200), platz), CGPoint(x: 140, y: 132))
        XCTAssertEqual(Schilder.ansatz(CGPoint(x: 140, y: 60), platz), CGPoint(x: 140, y: 100))
    }

    /// Kleines Bild vom Hund: mit Kopf. Die Nase bleibt die Nase.
    func testDogPictureIncludesTheHead() throws {
        let szene = try XCTUnwrap(BeispielSzenen.szene("hund"))
        let bild = try XCTUnwrap(BeispielSzenen.foto(szene)).size
        let kopf = try XCTUnwrap(szene.freieStellen.first)
        func feld(_ id: String) throws -> CGRect {
            let wort = try XCTUnwrap(szene.woerter.first { $0.id == id })
            return CGRect(x: wort.x - wort.w / 2, y: wort.y - wort.h / 2, width: wort.w, height: wort.h)
        }
        let hund = DingBild.mitGesicht(try feld("cane"), frei: szene.freieStellen, bild: bild)
        XCTAssertEqual(hund.minY, kopf.minY, accuracy: 0.001)
        let nase = try feld("naso")
        XCTAssertEqual(DingBild.mitGesicht(nase, frei: szene.freieStellen, bild: bild), nase)
    }

    /// Die Sprachfrage zeigt in jeder Sprache ein Wort für den Apfel; der Kern fragt nicht noch einmal.
    func testLanguageQuestionHasAWordForEveryLanguage() throws {
        let pack = try XCTUnwrap(Startpaket.laden())
        let apfel = try XCTUnwrap(pack.scenes.flatMap(\.words).first { $0.id == "supermarkt.apfel" })
        for code in AppSprache.supported { XCTAssertFalse(SprachFrageView.beispiel(apfel.f[code]).isEmpty, code) }
        XCTAssertFalse(AppRecipe.questions.contains { $0.id == "target" })
    }

    func testLabelsKeepBlockedAreasFree() throws {
        let rahmen = CGSize(width: 393, height: 398)
        let knopf = CGRect(x: 329, y: 58, width: 44, height: 44)
        let ding = Schilder.Ding(punkt: CGPoint(x: 350, y: 130), groesse: CGSize(width: 40, height: 60), schild: CGSize(width: 110, height: 32), gefragt: false)
        let platz = try XCTUnwrap(Schilder.anordnen([ding], rahmen: rahmen, sperre: [knopf])[0])
        XCTAssertFalse(Schilder.stoesst(platz, knopf))
    }

    /// „il fornello“ zeigt auf die Kochplatte, nicht auf den Backofen darunter.
    func testStovePointsAtTheHob() throws {
        let herd = try XCTUnwrap(StartBild.lage("kueche.herd"))
        XCTAssertEqual(herd.y, 0.512, accuracy: 0.02)
    }

    func testCropShowsTheThingWithoutEmptyEdges() {
        let rahmen = CGSize(width: 350, height: 170)
        for lage in [CGPoint(x: 0.5, y: 0.5), CGPoint(x: 0.02, y: 0.98), CGPoint(x: 1, y: 0)] {
            for umfang in [CGSize(width: 0.1, height: 0.1), CGSize(width: 0.9, height: 0.9), .zero] {
                let feld = Bildfeld.feld(bild: CGSize(width: 960, height: 720), rahmen: rahmen, auf: lage, umfang: umfang)
                XCTAssertLessThanOrEqual(feld.minX, 0.01)
                XCTAssertLessThanOrEqual(feld.minY, 0.01)
                XCTAssertGreaterThanOrEqual(feld.maxX, rahmen.width - 0.01)
                XCTAssertGreaterThanOrEqual(feld.maxY, rahmen.height - 0.01)
            }
        }
    }

    // MARK: Meisterentwurf (25.12.2026)

    func testGenderIsShownWhereTheArticleHidesIt() {
        XCTAssertEqual(Spickzettel.geschlecht(artikel: "l'", lemma: "albero", mehrzahl: "gli alberi", sprache: "it", angabe: nil), "gender.m")
        XCTAssertEqual(Spickzettel.geschlecht(artikel: "l'", lemma: "arancia", mehrzahl: "le arance", sprache: "it", angabe: nil), "gender.f")
        XCTAssertNil(Spickzettel.geschlecht(artikel: "l'", lemma: "uovo", mehrzahl: "le uova", sprache: "it", angabe: nil), "Nichts Falsches behaupten")
        XCTAssertEqual(Spickzettel.geschlecht(artikel: "l'", lemma: "uovo", mehrzahl: "le uova", sprache: "it", angabe: "m"), "gender.m")
        XCTAssertNil(Spickzettel.geschlecht(artikel: "l'", lemma: "eau", mehrzahl: "les eaux", sprache: "fr", angabe: nil))
        XCTAssertEqual(Spickzettel.geschlecht(artikel: "l'", lemma: "eau", mehrzahl: "les eaux", sprache: "fr", angabe: "f"), "gender.f")
        XCTAssertEqual(Spickzettel.kurz(artikel: "l'", lemma: "albero", mehrzahl: "gli alberi", sprache: "it", angabe: nil), T("gender.short.m"))
        XCTAssertNil(Spickzettel.kurz(artikel: "la", lemma: "tazza", mehrzahl: "le tazze", sprache: "it", angabe: nil), "„la“ sagt es schon")
        XCTAssertEqual(Spickzettel.kurz(artikel: "el", lemma: "agua", mehrzahl: "las aguas", sprache: "es", angabe: nil), T("gender.short.f"))
    }

    func testStarterAndExampleWordsWithElisionHaveAGender() throws {
        let pack = try XCTUnwrap(Startpaket.laden())
        for language in ["it", "fr"] {
            let start = pack.szenen(lernsprache: language, muttersprache: "de", now: date(1)).flatMap(\.words)
            let beispiele = BeispielSzenen.alle.flatMap(\.woerter).compactMap { $0.karte(lernsprache: language, muttersprache: "de", now: date(1)) }
            for word in start + beispiele where word.article == "l'" {
                XCTAssertNotNil(word.geschlechtKurz, "\(language) \(word.display)")
            }
        }
    }

    func testChoosingTheSecondWordOfAnUnsureSuggestion() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFang", withExtension: "json"))
        let result = try JSONDecoder().decode(CaptureResult.self, from: Data(contentsOf: url))
        let wort = try XCTUnwrap(result.items.first { $0.unsicher })
        XCTAssertTrue(wort.hatAlternative)
        let anders = wort.alsAlternative
        XCTAssertEqual(anders.id, wort.id)
        XCTAssertEqual(anders.display, "la tovaglia")
        XCTAssertTrue(anders.example.isEmpty, "Der Satz gehörte zum ersten Wort")
        XCTAssertFalse(anders.card(language: "it", now: date(1)).needsReview)
        XCTAssertEqual(anders.lage, wort.lage)
        let erstes = wort.alsGeprueft
        XCTAssertEqual(erstes.display, "il tovagliolo")
        XCTAssertFalse(erstes.brauchtPruefung(sprache: "it"))
        XCTAssertTrue(wort.brauchtPruefung(sprache: "it"))
    }

    func testExampleScenesAreCompleteInAllLanguages() {
        for szene in BeispielSzenen.alle {
            XCTAssertNotNil(BeispielSzenen.foto(szene), szene.id)
            XCTAssertEqual(Set(szene.titel.keys), Set(AppSprache.supported), szene.id)
            for wort in szene.woerter {
                for language in AppSprache.supported {
                    guard let karte = wort.karte(lernsprache: language, muttersprache: "de", now: date(1)) else {
                        XCTFail("\(wort.id) \(language)")
                        continue
                    }
                    XCTAssertFalse(karte.lemma.isEmpty || karte.example.isEmpty, "\(wort.id) \(language)")
                    XCTAssertTrue(Artikelpruefung.passt(artikel: karte.article, lemma: karte.lemma, sprache: language), "\(language) \(karte.display)")
                }
            }
        }
    }

    /// Die Zahlen der Bildschirmfotos: 34 Wörter, 8 fehlen (3 + 2 + 3), 16 sitzen; nach der Runde 19, morgen 8.
    func testExampleDayAddsUp() throws {
        let standard = UserDefaults.standard
        let alt = standard.string(forKey: Lernsprache.key)
        standard.set("it", forKey: Lernsprache.key)
        defer { standard.set(alt, forKey: Lernsprache.key) }
        let name = "wortfang.test.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let folder = ordner()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = WortSpeicher(folder: folder)
        let jetzt = CoreClock.now
        store.ensureStarterPack(language: "it", native: "de", now: jetzt)
        DemoDaten.seed(store, now: jetzt, defaults: defaults)
        DemoDaten.seed(store, now: jetzt, defaults: defaults)
        XCTAssertEqual(store.sceneList(language: "it").filter { !$0.isStarter }.count, 6, "Zweimal füllen ersetzt, statt zu verdoppeln")

        let words = store.words(language: "it")
        XCTAssertEqual(Register.meine(words).count, 34)
        XCTAssertEqual(Merktreppe.sitzen(words), 16)
        XCTAssertEqual(Merktreppe.stufen(words).reduce(0, +), 34)
        XCTAssertEqual(store.streak(now: jetzt), 6)
        let stand = store.stand(language: "it", minuten: DemoDaten.minuten, now: jetzt)
        XCTAssertEqual(stand.zahl, 8)
        XCTAssertEqual(store.sceneList(language: "it").map { stand.fehlen(in: $0) }.filter { $0 > 0 }, [3, 2, 3])
        XCTAssertEqual(stand.runde.prefix(4).map(\.lemma), ["collare", "naso", "mela", "arancia"], "Heute, Runde und Tippen zeigen verschiedene Fotos")
        let sitzenGleich = stand.runde.filter { $0.stufe == Merktreppe.sitztAb - 1 }
        XCTAssertEqual(sitzenGleich.map(\.lemma), ["collare", "arancia", "formaggio"])
        XCTAssertEqual(Set(sitzenGleich.compactMap { store.scene(containing: $0.id)?.id }).count, 3, "Der Abschluss zeigt drei Fotos")
        XCTAssertEqual(RundenAbschluss.reihen(sitzenGleich).map(\.count), [1, 2])

        for (index, word) in stand.runde.enumerated() { store.answer(word.id, correct: index != 2, now: jetzt) }
        store.finishRound(now: jetzt)
        let danach = store.stand(language: "it", minuten: DemoDaten.minuten, now: jetzt)
        XCTAssertTrue(danach.fertig)
        XCTAssertEqual(danach.warten, 0)
        XCTAssertEqual(danach.morgen, 8)
        XCTAssertEqual(Merktreppe.sitzen(store.words(language: "it")), 19)
        let fotos = GeuebtesFoto.heute(store.sceneList(language: "it"), tag: Kalendertag.text(jetzt))
        XCTAssertEqual(fotos.map(\.geuebt.count), [3, 2, 3], "„Für heute geschafft“ zeigt alle Fotos der Runde")
    }

    func testIntroOnlyBeforeTheFirstQuestion() {
        XCTAssertTrue(EinstiegView.faellig(stage: 0, gesehen: false))
        XCTAssertFalse(EinstiegView.faellig(stage: 0, gesehen: true))
        XCTAssertFalse(EinstiegView.faellig(stage: 2, gesehen: false), "Wer die App schon nutzt, sieht keinen Einstieg")
    }

    func testPaywallTermsNameDayAndPrice() {
        let mitTest = PictolexPaywall.Angebot(id: "j", jaehrlich: true, preis: "49,99 €", jeMonat: "4,17 €", testTage: 7)
        XCTAssertTrue(mitTest.bedingungen(now: date(25)).contains("49,99 €"))
        let ohneTest = PictolexPaywall.Angebot(id: "j", jaehrlich: true, preis: "49,99 €", jeMonat: nil, testTage: 0)
        XCTAssertEqual(ohneTest.bedingungen(now: date(25)), T("paywall.plain.year", "49,99 €"), "Ohne Gratis-Tage wird heute abgebucht")
        XCTAssertNotEqual(mitTest.bedingungen(now: date(25)), ohneTest.bedingungen(now: date(25)))
    }

    func testReadLinesAreSavedWithTheScene() {
        let folder = ordner()
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = WortSpeicher(folder: folder)
        let zeile = TextLine(original: "Pane e coperto", translation: "Brot und Gedeck")
        let scene = store.addScene(title: "Menü", language: "it", words: [card("pane")], image: nil, zeilen: [zeile], now: date(2))
        XCTAssertEqual(WortSpeicher(folder: folder).scene(id: scene.id)?.zeilen, [zeile])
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
