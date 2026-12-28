import XCTest
@testable import SchlafTagebuch

/// Eigene Abend-Notizen: anlegen, wählen, vergleichen, ausgeben.
@MainActor
final class EigeneNotizTests: XCTestCase {
    private func own(_ name: String) throws -> EveningNote { try XCTUnwrap(EveningNote(own: name)) }

    private func date(_ day: Int, _ hour: Int) -> Date { Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))! }

    private func facts(_ feelings: [(Int, Set<EveningNote>)]) -> [NightFacts] {
        feelings.enumerated().map { index, item in
            NightFacts(bedtime: date(2 + index, 23), wakeTime: date(3 + index, 7), feeling: item.0, notes: item.1)
        }
    }

    func testAddKeepsListAndFindsKnown() throws {
        var raw = ""
        let nap = try XCTUnwrap(OwnNotes.add("  Mittagsschlaf,\n 20|Min ", to: &raw))
        XCTAssertEqual(nap.title, "Mittagsschlaf, 20|Min")
        XCTAssertEqual(OwnNotes.add("mittagsschlaf, 20|min", to: &raw), nap, "gibt es schon")
        XCTAssertEqual(OwnNotes.add(EveningNote.sport.title, to: &raw), .sport, "gibt es fest")
        XCTAssertNil(OwnNotes.add("   ", to: &raw))
        XCTAssertEqual(EveningNote.decode(raw), [nap])
        XCTAssertLessThanOrEqual(try own(String(repeating: "x", count: 80)).title.count, EveningNote.maxLength)
        for index in 0..<30 { _ = OwnNotes.add("Notiz \(index)", to: &raw) }
        XCTAssertEqual(EveningNote.decode(raw).count, OwnNotes.limit)
    }

    func testRemovedNoteStaysInItsNight() throws {
        var raw = ""
        let nap = try XCTUnwrap(OwnNotes.add("Mittagsschlaf", to: &raw))
        let night = Night(bedtime: date(2, 23), notes: [.sport, nap])
        OwnNotes.remove(nap, from: &raw)
        XCTAssertEqual(OwnNotes.choices(raw, selected: []), EveningNote.fixed)
        XCTAssertEqual(night.notes.map(\.title), [EveningNote.sport.title, "Mittagsschlaf"])
        XCTAssertEqual(OwnNotes.choices(raw, selected: Set(night.notes)).last, nap, "bleibt in der alten Nacht wählbar")
    }

    func testOldEntriesAreUnchanged() {
        let night = Night(bedtime: date(2, 23))
        night.notesRaw = "coffee,lateMeal,unbekannt"
        XCTAssertEqual(night.notes, [.coffee, .lateMeal])
        night.notes = [.coffee, .lateMeal]
        XCTAssertEqual(night.notesRaw, "coffee,lateMeal")
    }

    func testOwnNoteSurvivesTheEvening() throws {
        let nap = try own("Tee, warm")
        let raw = EveningDraft.encode([nap, .sport], now: date(2, 20))
        XCTAssertEqual(EveningDraft.notes(from: raw, now: date(2, 23)), [.sport, nap])
        XCTAssertTrue(AlarmSettings.all.contains(AlarmSettings.ownNotesKey), "Muss beim Löschen mit weg")
    }

    func testOwnNoteIsInComparisonTableAndProtocol() throws {
        let pill = try own("Medikament")
        let nights = facts([(5, [pill]), (5, [pill]), (1, []), (1, [])])
        let items = SleepMath.comparisons(nights)
        XCTAssertEqual(items.map(\.note), [pill])
        XCTAssertEqual(items.first?.nightsWith, 2)
        XCTAssertTrue(SleepProtocol.rows(nights).contains { $0.last == "Medikament" })
        let night = Night(bedtime: date(2, 23), notes: [pill])
        night.getUp(at: date(3, 7))
        XCTAssertTrue(NightTable.csv([night]).contains("\"Medikament\""))
    }

    /// Kein Satz der App sagt, dass es mit einem Medikament besser oder schlechter ging.
    func testOwnNoteIsNeverTheHeadline() throws {
        let pill = try own("Medikament")
        func item(_ note: EveningNote, _ with: Double) -> SleepMath.NoteComparison {
            SleepMath.NoteComparison(note: note, withNote: with, withoutNote: 3, nightsWith: 4, nightsWithout: 4)
        }
        XCTAssertNil(TrendView.lead([item(pill, 5)]))
        XCTAssertEqual(TrendView.lead([item(pill, 5), item(.sport, 4)])?.note, .sport)
        let listed = TrendView.listed([item(.sport, 5), item(.stress, 1), item(.coffee, 2), item(.alcohol, 2), item(pill, 3.2)], without: .sport)
        XCTAssertEqual(listed.map(\.note), [.stress, .coffee, pill])
    }
}
