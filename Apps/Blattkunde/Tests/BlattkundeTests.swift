import XCTest
@testable import Blattkunde

final class BlattkundeTests: XCTestCase {
    private func demoData() throws -> Data {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoPlant", withExtension: "json"))
        return try Data(contentsOf: url)
    }

    func testDemoDecodesAsIdentification() throws {
        let plant = try JSONDecoder().decode(PlantID.self, from: demoData())
        XCTAssertTrue(plant.isUsable)
        XCTAssertEqual(plant.botanicalName, "Monstera deliciosa")
        XCTAssertEqual(plant.confidenceLevel, 3)
        XCTAssertEqual(plant.toxicity.cats, .toxic)
        XCTAssertEqual(plant.care.waterEveryDays, 7)
        XCTAssertFalse(plant.asksForMorePhotos)
    }

    func testDemoDecodesAsDiagnosis() throws {
        let diagnosis = try JSONDecoder().decode(Diagnosis.self, from: demoData())
        XCTAssertTrue(diagnosis.isUsable)
        XCTAssertEqual(diagnosis.causes.count, 3)
        XCTAssertEqual(diagnosis.causes.first?.likelihood, "high")
        XCTAssertEqual(diagnosis.recheckDays, 14)
    }

    /// Soll X2/X3: Pilze und Nicht-Pflanzen zählen nie als Bestimmung.
    func testFungusAndNonPlantAreNotUsable() throws {
        let fungus = try JSONDecoder().decode(PlantID.self, from: Data(#"{"is_plant": false, "is_fungus": true, "common_name": ""}"#.utf8))
        XCTAssertFalse(fungus.isUsable)
        let chair = try JSONDecoder().decode(PlantID.self, from: Data(#"{"is_plant": false}"#.utf8))
        XCTAssertFalse(chair.isUsable)
        XCTAssertEqual(chair.toxicity.humans, .unknown)
    }

    /// Unbekannte Gift-Werte dürfen nie als „ungiftig“ gelesen werden.
    func testUnknownToxicityNeverSafe() throws {
        let tox = try JSONDecoder().decode(Toxicity.self, from: Data(#"{"humans": "maybe", "dogs": "safe"}"#.utf8))
        XCTAssertEqual(tox.humans, .unknown)
        XCTAssertEqual(tox.cats, .unknown)
        XCTAssertTrue(tox.humans.warns)
        XCTAssertFalse(tox.dogs.warns)
    }

    /// Soll V1: unter „sicher“ gezielte Foto-Bitte.
    func testUnsureAsksForSpecificPart() {
        let plant = PlantID(isPlant: true, commonName: "Ahorn", botanicalName: "Acer sp.", confidence: "medium", needMore: "fruit")
        XCTAssertTrue(plant.asksForMorePhotos)
        XCTAssertEqual(plant.confidenceLevel, 2)
    }

    func testHouseholdRisk() {
        let tox = Toxicity(humans: .safe, dogs: .toxic, cats: .safe, note: "", source: "")
        XCTAssertTrue(Household.isRisk(tox, members: ["dog"]))
        XCTAssertFalse(Household.isRisk(tox, members: ["cat", "kids"]))
        XCTAssertFalse(Household.isRisk(tox, members: []))
    }

    func testWateringDueAndWeek() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Vienna")!
        // Mittwoch, 16.12.2026
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 16, hour: 10))!
        let watered = calendar.date(byAdding: .day, value: -2, to: now)!
        XCTAssertEqual(Watering.daysUntilDue(lastWatered: watered, everyDays: 3, now: now, calendar: calendar), 1)
        XCTAssertEqual(Watering.daysUntilDue(lastWatered: watered, everyDays: 2, now: now, calendar: calendar), 0)
        XCTAssertNil(Watering.daysUntilDue(lastWatered: watered, everyDays: 0, now: now, calendar: calendar))
        let week = Watering.week(lastWatered: watered, everyDays: 3, now: now, calendar: calendar)
        XCTAssertEqual(week.count, 7)
        // Mo 14. gegossen, dann Do 17. und So 20.
        XCTAssertEqual(week, [true, false, false, true, false, false, true])
        XCTAssertEqual(Watering.weekDays(now: now, calendar: calendar).first.map { calendar.component(.day, from: $0) }, 14)
    }

    func testLedgerNumbers() {
        XCTAssertEqual(Ledger.format(42), "0042")
        XCTAssertEqual(Ledger.nextNumber(existing: []), 1)
        XCTAssertEqual(Ledger.nextNumber(existing: [3, 41, 7]), 42)
    }

    func testDiagnosisClampsAndSorts() throws {
        let json = #"{"is_plant": true, "causes": [{"title": "a", "likelihood": "low", "check": ""}, {"title": "b", "likelihood": "high", "check": ""}], "recheck_days": 90}"#
        let diagnosis = try JSONDecoder().decode(Diagnosis.self, from: Data(json.utf8))
        XCTAssertEqual(diagnosis.causes.first?.title, "b")
        XCTAssertEqual(diagnosis.recheckDays, 30)
    }

    func testLightMath() {
        // Blende 1,8, 1/60 s, ISO 100 → etwa 490 lx (Schatten)
        let lux = LightMath.lux(aperture: 1.8, seconds: 1.0 / 60.0, iso: 100)
        XCTAssertEqual(lux, 486, accuracy: 2)
        XCTAssertEqual(LightMath.level(lux: lux), 1)
        XCTAssertEqual(LightMath.level(lux: 50), 0)
        XCTAssertEqual(LightMath.level(lux: 3_000), 2)
        XCTAssertEqual(LightMath.level(lux: 12_000), 3)
        XCTAssertEqual(LightMath.level(lux: 60_000), 4)
        XCTAssertEqual(LightMath.lux(aperture: 0, seconds: 1, iso: 100), 0)
        XCTAssertEqual(LightMath.rounded(486), 500)
        XCTAssertEqual(LightMath.rounded(12_345), 12_000)
    }
}
