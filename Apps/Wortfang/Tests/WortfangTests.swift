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
        let scenes = pack.szenen(lernsprache: "it", muttersprache: "pl", now: date(1))
        XCTAssertEqual(scenes.first?.words.first?.translation, "the coffee")
        XCTAssertTrue(pack.szenen(lernsprache: "xx", muttersprache: "de", now: date(1)).isEmpty)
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
