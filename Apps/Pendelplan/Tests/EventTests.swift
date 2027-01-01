import XCTest
@testable import Pendelplan

/// Termine der Kinder: Erinnerung am Vorabend, Kalenderdatei, Wiederholung.
final class EventTests: XCTestCase {
    /// Dienstag, 2. März 2027.
    private let tuesday = CivilDay(2027, 3, 2)

    private func gym(weeks: Int = 1) -> FamilyEvent {
        var event = FamilyEvent(title: "Turnen Leo", day: tuesday, startMinutes: 15 * 60)
        event.repeatWeeks = weeks
        return event
    }

    private func days(_ event: FamilyEvent, _ span: DayRange) -> [Int] { event.occurrences(in: span).map(\.day.day) }

    // MARK: Erinnerung

    @MainActor
    func testEventTomorrowIsAnnouncedWithoutNames() {
        var event = FamilyEvent(title: "Zahnarzt Leo", day: tuesday, startMinutes: 15 * 60)
        event.bring = ["Versichertenkarte", "Leos Zahnspange"]
        let items = HandoverReminders.eventItems([event], names: ["Leo", "Jana", ""], today: tuesday.adding(days: -1), nowMinutes: 600)
        XCTAssertEqual(items.map(\.day), [tuesday.adding(days: -1)])
        XCTAssertEqual(items.first?.bring, ["Versichertenkarte"])
        for item in items {
            let text = HandoverReminders.title(item) + " " + HandoverReminders.body(item)
            XCTAssertTrue(text.contains("Versichertenkarte"))
            XCTAssertTrue(text.contains(Fmt.time(15 * 60)))
            for secret in ["Leo", "Zahn", "Jana"] { XCTAssertFalse(text.contains(secret), text) }
        }
        XCTAssertTrue(HandoverReminders.eventItems([event], names: [], today: tuesday.adding(days: -1), nowMinutes: 1081).isEmpty, "nach 18 Uhr zu spät")
        XCTAssertTrue(HandoverReminders.eventItems([event], names: [], today: tuesday, nowMinutes: 0).isEmpty, "der Tag selbst hat keinen Vorabend mehr")
    }

    @MainActor
    func testDeletedEventIsNoLongerPlanned() {
        var data = AppData()
        data.events = [gym(), FamilyEvent(title: "Ausflug", day: tuesday)]
        let before = tuesday.adding(days: -1)
        let both = HandoverReminders.eventItems(data.events, names: [], today: before, nowMinutes: 0)
        XCTAssertEqual(both.first?.count, 2, "ein Tag, eine Mitteilung")
        data.removeEvent(data.events[1])
        XCTAssertEqual(HandoverReminders.eventItems(data.events, names: [], today: before, nowMinutes: 0).first?.count, 1)
        data.removeEvent(data.events[0])
        XCTAssertEqual(HandoverReminders.eventItems(data.events, names: [], today: before, nowMinutes: 0).first?.day, tuesday.adding(days: 6))
    }

    @MainActor
    func testStaysBelowTheLimitOfIOS() {
        let items = HandoverReminders.eventItems([gym()], names: [], today: tuesday, nowMinutes: 0)
        XCTAssertEqual(items.count, HandoverReminders.limit)
        let ids = HandoverReminders.ids + HandoverReminders.eventIDs
        XCTAssertEqual(Set(ids).count, ids.count)
        XCTAssertLessThan(ids.count, 60)
    }

    // MARK: Kalenderdatei

    func testCalendarFileContainsEvents() {
        var letter = FamilyEvent(title: "Schulfrei, alle", day: CivilDay(2027, 2, 27))
        letter.endDay = CivilDay(2027, 3, 1)
        letter.note = "GEHEIM"
        letter.bring = ["GEHEIM"]
        var evening = FamilyEvent(title: "Elternabend", day: tuesday, startMinutes: 19 * 60)
        evening.endMinutes = 20 * 60 + 30
        let late = FamilyEvent(title: "Abholen", day: tuesday, startMinutes: 23 * 60 + 30)
        let text = CalendarExport.ics(changeovers: [], names: ParentNames(me: "Alex", other: "Jana"), place: "", events: [letter, evening, late])
        XCTAssertEqual(text.components(separatedBy: "BEGIN:VEVENT").count, 4)
        XCTAssertTrue(text.contains("DTSTART;VALUE=DATE:20270227\r\nDTEND;VALUE=DATE:20270302\r\nSUMMARY:Schulfrei\\, alle"))
        XCTAssertTrue(text.contains("DTSTART:20270302T190000\r\nDTEND:20270302T203000\r\nSUMMARY:Elternabend"))
        XCTAssertTrue(text.contains("DTSTART:20270302T233000\r\nDTEND:20270303T003000"))
        XCTAssertFalse(text.contains("GEHEIM"))
    }

    /// Klassenfahrt Mo 14:00 bis Mi 12:00: Die Endzeit bleibt und steht so in der Kalenderdatei, nicht 23:59.
    func testLongEventKeepsItsEarlierEnd() {
        var draft = EventDraft(title: "Klassenfahrt", day: tuesday, hasTime: true, minutes: 14 * 60, endMinutes: 12 * 60, bring: [],
                               quote: "", uncertainReason: nil)
        XCTAssertNil(draft.event.endMinutes, "am selben Tag läge das Ende vor dem Beginn")
        draft.endDay = tuesday.adding(days: 2)
        XCTAssertEqual(draft.event.endMinutes, 12 * 60)
        let text = CalendarExport.ics(changeovers: [], names: ParentNames(me: "Alex", other: "Jana"), place: "", events: [draft.event])
        XCTAssertTrue(text.contains("DTSTART:20270302T140000\r\nDTEND:20270304T120000"))
        XCTAssertNil(FamilyEvent.validEnd(12 * 60, start: nil, isLong: true), "ganztägig")
    }

    // MARK: Wiederholung

    func testWeeklyAndBiweekly() {
        XCTAssertEqual(days(gym(), .month(2027, 3)), [2, 9, 16, 23, 30])
        XCTAssertEqual(days(gym(weeks: 2), .month(2027, 3)), [2, 16, 30])
        XCTAssertTrue(gym().occurrences(in: .month(2027, 2)).isEmpty, "nichts vor dem ersten Tag")
        XCTAssertEqual(gym().next(from: CivilDay(2027, 3, 10))?.day, CivilDay(2027, 3, 16))
        XCTAssertEqual(gym().next(from: CivilDay(2027, 3, 9))?.day, CivilDay(2027, 3, 9))
        var camp = gym(weeks: 2)
        camp.endDay = tuesday.adding(days: 2)
        XCTAssertEqual(camp.occurrences(in: DayRange(CivilDay(2027, 3, 18), CivilDay(2027, 3, 18))).map(\.range),
                       [DayRange(CivilDay(2027, 3, 16), CivilDay(2027, 3, 18))])
    }

    func testSingleDayAndFollowingCanBeDeleted() {
        var data = AppData()
        data.events = [gym()]
        data.removeEvent(data.events[0].moved(to: CivilDay(2027, 3, 16)))
        XCTAssertEqual(days(data.events[0], .month(2027, 3)), [2, 9, 23, 30])
        data.endSeries(at: data.events[0].moved(to: CivilDay(2027, 3, 23)))
        XCTAssertEqual(days(data.events[0], .month(2027, 3)), [2, 9])
        data.endSeries(at: data.events[0])
        XCTAssertTrue(data.events.isEmpty)
    }

    func testChangeKeepsThePast() {
        var data = AppData()
        data.events = [gym()]
        var changed = data.events[0].moved(to: CivilDay(2027, 3, 16))
        data.saveEvent(changed, opened: changed.day)
        XCTAssertEqual(data.events, [gym(like: data.events[0])], "ohne Änderung bleibt eine Reihe")
        changed.day = CivilDay(2027, 3, 17)
        changed.startMinutes = 16 * 60
        data.saveEvent(changed, opened: CivilDay(2027, 3, 16))
        XCTAssertEqual(data.events.count, 2)
        XCTAssertEqual(days(data.events[0], .month(2027, 3)), [2, 9])
        XCTAssertEqual(days(data.events[1], .month(2027, 3)), [17, 24, 31])
        XCTAssertEqual(Set(data.events.map(\.id)).count, 2)
        XCTAssertEqual(data.events[0].startMinutes, 15 * 60)
    }

    private func gym(like event: FamilyEvent) -> FamilyEvent {
        var copy = gym()
        copy.id = event.id
        return copy
    }

    func testOldDataStillLoads() throws {
        let old = """
        {"id":"7B0C4A52-0B1E-4B7B-8B0A-0E3B1F1C2D3E","title":"Ausflug","day":{"year":2027,"month":3,"day":9},"bring":[],"note":""}
        """
        let event = try JSONDecoder.store.decode(FamilyEvent.self, from: Data(old.utf8))
        XCTAssertFalse(event.isSeries)
        XCTAssertEqual(event.occurrences(in: .month(2027, 3)), [event])
        let saved = try JSONDecoder.store.decode(FamilyEvent.self, from: JSONEncoder.store.encode(gym()))
        XCTAssertEqual(saved.repeatWeeks, 1)
    }

    @MainActor
    func testStoreShowsSeriesOnEveryDay() {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = DataStore(folder: folder, holidayFile: nil)
        store.freeze(at: CivilDay(2027, 3, 10).date(minutes: 600))
        store.update { $0.events = [gym()] }
        XCTAssertEqual(store.events(on: CivilDay(2027, 6, 1)).map(\.title), ["Turnen Leo"])
        XCTAssertTrue(store.events(on: CivilDay(2027, 6, 2)).isEmpty)
        XCTAssertEqual(store.upcomingEvents.map(\.day), [CivilDay(2027, 3, 16)])
        XCTAssertEqual(MonthMarks(month: CivilDay(2027, 3, 1), store: store).events.count, 5)
    }
}
