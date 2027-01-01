import SwiftData
import XCTest
@testable import MedizinWissen

/// Spitzenplan 30.12.2026: Löschen lässt sich zurücknehmen, Speicherfehler werden gemeldet, Ausschließen hat eine sichtbare Taste.
@MainActor
final class SafetyTests: XCTestCase {
    private func store() throws -> ModelContainer {
        try ModelContainer(for: Deck.self, StudyCard.self, Review.self, ExamRecord.self,
                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    func testADeletedCardComesBackWithEverything() throws {
        let container = try store()
        let context = container.mainContext
        let deck = Deck(title: "Niere", subject: "physiology")
        context.insert(deck)
        let card = StudyCard(front: "Frage?", back: "Antwort")
        card.box = 3
        card.timesRight = 4
        card.lastAnswer = 2
        card.sourceQuote = "Zeile"
        card.placeSearched = true
        card.needsCheck = true
        deck.add(card)
        try context.save()
        let id = card.id
        let backup = try XCTUnwrap(StudyStore.remove(card, in: context))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<StudyCard>()), 0)
        XCTAssertTrue(backup.restore(in: context))
        let back = try XCTUnwrap(context.fetch(FetchDescriptor<StudyCard>()).first)
        XCTAssertEqual(back.id, id)
        XCTAssertEqual(back.deck?.id, deck.id)
        XCTAssertEqual(back.box, 3)
        XCTAssertEqual(back.timesRight, 4)
        XCTAssertEqual(back.lastAnswer, 2)
        XCTAssertEqual(back.sourceQuote, "Zeile")
        XCTAssertTrue(back.placeSearched)
        XCTAssertTrue(back.needsCheck)
    }

    /// Zweimal schnell auf „Karte löschen“ getippt: Der zweite Versuch rührt den gelöschten Datensatz nicht an, „Rückgängig“ geht weiter.
    func testDeletingTwiceIsHarmless() throws {
        let container = try store()
        let context = container.mainContext
        let deck = Deck(title: "Niere", subject: "physiology")
        context.insert(deck)
        let card = StudyCard(front: "Frage?", back: "Antwort")
        deck.add(card)
        try context.save()
        let backup = try XCTUnwrap(StudyStore.remove(card, in: context))
        XCTAssertTrue(card.isGone)
        XCTAssertNil(StudyStore.remove(card, in: context))
        XCTAssertTrue(backup.restore(in: context))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<StudyCard>()), 1)
    }

    func testAFailedSaveIsReported() throws {
        struct Full: Error {}
        let container = try store()
        XCTAssertFalse(StudyStore.keep(container.mainContext) { _ in throw Full() })
        XCTAssertTrue(StudyStore.keep(container.mainContext))
    }

    /// Speicher voll: Nichts sieht gelöscht oder abgegeben aus, was es nicht ist.
    func testAFailedSaveKeepsCardsScriptsAndTheFreeExam() throws {
        struct Full: Error {}
        let full: (ModelContext) throws -> Void = { _ in throw Full() }
        let suite = "test.safety.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let container = try store()
        let context = container.mainContext
        let deck = Deck(title: "Niere", subject: "physiology")
        context.insert(deck)
        let card = StudyCard(front: "Frage?", back: "Antwort")
        deck.add(card)
        try context.save()
        let cache = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: cache, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: cache) }

        XCTAssertNil(StudyStore.remove(card, in: context, saving: full))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<StudyCard>()), 1)
        XCTAssertNil(ExamMode.submit([card], answers: [:], subject: "", startedAt: .now, in: context, defaults: defaults, saving: full))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ExamRecord>()), 0)
        XCTAssertFalse(defaults.bool(forKey: ExamMode.freeUsedKey), "eine nicht gesicherte Prüfung verbraucht nichts")
        XCTAssertFalse(StudyStore.delete(deck, in: context, cache: cache, saving: full))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Deck>()), 1)
        XCTAssertTrue(FileManager.default.fileExists(atPath: cache.path))
    }

    func testRulingOutHasAVisibleWay() {
        XCTAssertEqual(AnswerTap.of(isStruck: false, isStriking: false), .pick)
        XCTAssertEqual(AnswerTap.of(isStruck: false, isStriking: true), .strike)
        XCTAssertEqual(AnswerTap.of(isStruck: true, isStriking: false), .unstrike)
        XCTAssertEqual(AnswerTap.of(isStruck: true, isStriking: true), .unstrike)
        for key in ["strike.mode", "strike.mode.done", "undo.card", "undo.action"] { XCTAssertNotEqual(T(key), key) }
    }

    func testDatesAreGregorianAndTileNamesStayReadable() throws {
        let calendar = Calendar(identifier: .gregorian)
        let date = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 1, day: 5, hour: 12)))
        XCTAssertTrue(date.local(date: .long, time: .omitted).contains("2027"))
        XCTAssertGreaterThanOrEqual(TileTitle.size(["Elektrophysiologie"], width: 60), 11)
    }
}
