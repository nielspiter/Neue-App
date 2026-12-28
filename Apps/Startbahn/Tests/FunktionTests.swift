import XCTest
@testable import Startbahn

/// Vorausgefüllte Nummer und Live-Aktivität am Flugtag (28.12.2026).
@MainActor
final class FunktionTests: XCTestCase {
    private func wien(_ day: Int, _ hour: Int, _ minute: Int) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return cal.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func flug(_ number: String, _ dep: Date, source: FlightSource = .user) -> Flight {
        let f = Flight(number: number, origin: "VIE", destination: "FRA", scheduledDeparture: dep, scheduledArrival: dep.addingTimeInterval(85 * 60), source: source)
        f.seat = "14A"
        f.gate = "F 27"
        f.boardingAt = dep.addingTimeInterval(-40 * 60)
        return f
    }

    // MARK: Nummer schon einmal eingetragen

    /// Beim zweiten Mal steht alles Nötige da: Nur „Speichern“ fehlt. Es gilt der letzte Flug mit dieser Nummer.
    func testKnownNumberIsPrefilled() throws {
        let alt = flug("OS123", wien(1, 7, 10)), neu = flug("OS123", wien(8, 6, 50))
        var d = FlightDraft(number: "OS 123", day: wien(29, 12, 0), known: [neu, alt, flug("OS111", wien(20, 9, 0))])
        XCTAssertEqual([d.from, d.to, d.depText, d.arrText], ["VIE", "FRA", "06:50", "08:15"])
        XCTAssertTrue(d.isValid)
        XCTAssertNotNil(d.takenFrom)
        XCTAssertEqual([d.seat, d.gate, d.boardingText, d.bookingCode], ["", "", "", ""], "gehört nur zu dem einen Flug")
        XCTAssertEqual(d.flight()?.scheduledDeparture, wien(29, 6, 50), "der neue Tag gilt")
        d.depText = "07:05"
        XCTAssertEqual(d.flight()?.scheduledDeparture, wien(29, 7, 5), "änderbar")
        XCTAssertEqual(neu.scheduledDeparture, wien(8, 6, 50), "der alte Flug bleibt")
    }

    func testUnknownNumberStaysEmpty() {
        for known in [[], [flug("OS111", wien(1, 7, 0))], [flug("OS123", wien(1, 7, 0), source: .sample)]] {
            let d = FlightDraft(number: "OS 123", day: wien(29, 12, 0), known: known)
            XCTAssertEqual([d.from, d.to, d.depText, d.arrText], ["", "", "", ""])
            XCTAssertNil(d.takenFrom)
        }
    }

    // MARK: Live-Aktivität

    /// Zeiten und Zähler sind genau die eingetragenen, und die Quelle steht dabei.
    func testCountdownUsesTheEnteredTimes() throws {
        let f = flug("OS123", wien(29, 6, 50))
        let plan = try XCTUnwrap(LiveCountdown.plan(flights: [f], now: wien(29, 4, 0)))
        XCTAssertEqual(plan.flight, f.uuid)
        XCTAssertEqual(plan.state.departure, wien(29, 6, 50))
        XCTAssertEqual(plan.state.boarding, wien(29, 6, 10))
        XCTAssertTrue(plan.state.departureText.hasSuffix("06:50"))
        XCTAssertTrue(plan.state.boardingText.hasSuffix("06:10"))
        XCTAssertEqual(plan.state.note, T("live.note"))
        // Neuer Abflug: Der Zähler folgt, Boarding rückt mit.
        f.setNewDeparture(wien(29, 7, 50))
        XCTAssertEqual(LiveCountdown.plan(flights: [f], now: wien(29, 4, 0))?.state.boarding, wien(29, 7, 10))
        XCTAssertNotEqual(LiveCountdown.plan(flights: [f], now: wien(29, 4, 0))?.key, plan.key)
        f.boardingAt = nil
        XCTAssertNil(try XCTUnwrap(LiveCountdown.plan(flights: [f], now: wien(29, 4, 0))).state.boarding, "nie ein geschätztes Boarding")
    }

    /// Nur am Flugtag, nur für eigene Flüge, in denen man sitzen wird; der nächste zuerst.
    func testCountdownOnlyForTheNextOwnFlight() {
        let a = flug("OS123", wien(29, 6, 50)), b = flug("OS125", wien(29, 9, 50))
        XCTAssertEqual(LiveCountdown.plan(flights: [b, a], now: wien(29, 4, 0))?.flight, a.uuid)
        XCTAssertNil(LiveCountdown.plan(flights: [a], now: wien(28, 22, 0)), "mehr als acht Stunden vorher")
        XCTAssertNil(LiveCountdown.plan(flights: [a], now: wien(29, 6, 51)), "schon weg")
        XCTAssertNil(LiveCountdown.plan(flights: [flug("OS123", wien(29, 6, 50), source: .sample)], now: wien(29, 4, 0)), "Beispiel")
        a.disruption = .cancellation
        XCTAssertNil(LiveCountdown.plan(flights: [a], now: wien(29, 4, 0)), "annulliert")
    }

    /// In jeder Sprache steht dabei, dass die Zeit eingetragen ist.
    func testTheNoteIsTranslated() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { if let before { UserDefaults.standard.set(before, forKey: AppLang.key) } else { UserDefaults.standard.removeObject(forKey: AppLang.key) } }
        var notes: Set<String> = []
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            notes.insert(T("live.note"))
            notes.insert(T("live.over"))
        }
        XCTAssertEqual(notes.count, 2 * AppLang.codes.count)
        XCTAssertFalse(notes.contains("live.note") || notes.contains("live.over"))
    }
}
