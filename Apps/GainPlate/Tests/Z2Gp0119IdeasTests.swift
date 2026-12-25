import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0119: Ideen-Karte auf „Heute“ der neuen Oberfläche (Stufe 2). Nur die Regel `NewTodayIdeas.state`, keine Ansicht.
final class Z2Gp0119IdeasTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return c
    }

    private var now: Date { Date(timeIntervalSince1970: 1_800_000_000) }

    private let own: [TodayIdeas.Own] = [
        TodayIdeas.Own(id: "fav:porridge", name: "Porridge", kcal: 450, protein: 15),
        TodayIdeas.Own(id: "meal:x", name: "Linsensuppe", kcal: 380, protein: 20),
        TodayIdeas.Own(id: "fav:toast", name: "Toast", kcal: 250, protein: 8)
    ]

    private func state(stage2: Bool = true, isToday: Bool = true, own: [TodayIdeas.Own]? = nil,
                       remainingKcal: Double = 900, paused: Bool = false, skippedDay: String = "",
                       protection: Protection = .none) -> NewTodayIdeas.State {
        NewTodayIdeas.state(stage2: stage2, isToday: isToday, own: own ?? self.own, list: FillUpFood.all,
                            remainingKcal: remainingKcal, withinBudget: false, paused: paused,
                            skippedDay: skippedDay, now: now, protection: protection, calendar: calendar)
    }

    private func ideas(_ state: NewTodayIdeas.State) -> [TodayIdeas.Idea] {
        if case .ideas(let list) = state { return list }
        return []
    }

    func testAtMostTwoIdeas() {
        let shown = ideas(state())
        XCTAssertEqual(shown.count, 2)
        XCTAssertLessThanOrEqual(ideas(state(own: [])).count, TodayIdeas.limit)
        XCTAssertFalse(ideas(state(own: [])).isEmpty, "ohne eigene Speisen kommt die feste Liste")
    }

    func testOwnFoodsComeFirstInTheirOrder() {
        let shown = ideas(state())
        XCTAssertEqual(shown.map(\.name), ["Porridge", "Linsensuppe"])
        XCTAssertTrue(shown.allSatisfy(\.isOwn))
        // Eine eigene Speise, dann die Liste.
        let mixed = ideas(state(own: [own[0]]))
        XCTAssertEqual(mixed.count, 2)
        XCTAssertTrue(mixed[0].isOwn)
        XCTAssertFalse(mixed[1].isOwn)
    }

    func testNeverInProtection() {
        for protection in [Protection.lowBMI, .edCaution, .both] {
            XCTAssertEqual(state(protection: protection), .hidden)
            // Auch keine Pause- oder „Heute nicht“-Zeile im Schutzfall.
            XCTAssertEqual(state(paused: true, protection: protection), .hidden)
            XCTAssertEqual(state(skippedDay: TodayIdeas.dayKey(now, calendar: calendar), protection: protection), .hidden)
        }
    }

    func testSkipTodayHoldsUntilTomorrow() {
        let today = TodayIdeas.dayKey(now, calendar: calendar)
        XCTAssertEqual(state(skippedDay: today), .skipped)
        let yesterday = TodayIdeas.dayKey(now.addingTimeInterval(-86_400), calendar: calendar)
        XCTAssertFalse(ideas(state(skippedDay: yesterday)).isEmpty, "ab dem nächsten Tag wieder Ideen")
    }

    func testPauseStaysUntilTurnedBackOn() {
        XCTAssertEqual(state(paused: true), .paused)
        XCTAssertEqual(state(paused: true, skippedDay: TodayIdeas.dayKey(now, calendar: calendar)), .paused)
    }

    func testOnlyStage2TodayAndWithAGap() {
        XCTAssertEqual(state(stage2: false), .hidden, "Stufe 1 bleibt unverändert")
        XCTAssertEqual(state(isToday: false), .hidden, "nur für heute")
        XCTAssertEqual(state(remainingKcal: 50), .hidden, "ohne offene Lücke keine Karte")
    }

    /// Dieselbe Auswahl wie die alte Tageskarte (eine Wahrheit: `TodayIdeas.pick`).
    func testSameChoiceAsTheOldCard() {
        let old = TodayIdeas.pick(own: own, list: FillUpFood.all, remainingKcal: 900)
        XCTAssertEqual(ideas(state()), old)
    }
}
