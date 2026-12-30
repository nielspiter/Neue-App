import CoreLocation
import SwiftData
import XCTest
@testable import JagdKarte

/// Spitzenplan 30.12.2026: Eingaben nicht still verlieren, gescheitertes Sichern melden, Grenze zurückholen.
@MainActor
final class SpitzenplanTests: XCTestCase {
    private let day = Date(timeIntervalSinceReferenceDate: 800_000_000)
    private let square = [Coord(lat: 50.49, lon: 9.24), Coord(lat: 50.49, lon: 9.26), Coord(lat: 50.51, lon: 9.26), Coord(lat: 50.51, lon: 9.24)]

    private func container() throws -> ModelContainer {
        try ModelContainer(for: Revier.self, Facility.self, Harvest.self, Sighting.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func harvest() -> HarvestInput {
        HarvestInput(species: nil, sex: .unknown, age: .unknown, weight: "", date: day, seat: nil, hunt: .stand, wind: EntryWind(), note: "",
                     photoBytes: nil, place: nil)
    }

    // MARK: Das Kreuz fragt nur, wenn etwas dasteht

    func testUntouchedHarvestIsNoChange() {
        XCTAssertEqual(harvest(), harvest())
    }

    func testEveryHarvestFieldCounts() {
        let changes: [(inout HarvestInput) -> Void] = [
            { $0.species = .reh }, { $0.sex = .female }, { $0.age = .yearling }, { $0.weight = "12" }, { $0.date += 60 }, { $0.seat = UUID() },
            { $0.hunt = .stalk }, { $0.wind.pick(.nw) }, { $0.note = "Notiz" }, { $0.photoBytes = 1 }, { $0.place = Coord(lat: 50, lon: 9) }
        ]
        for (index, change) in changes.enumerated() {
            var input = harvest()
            change(&input)
            XCTAssertNotEqual(input, harvest(), "Feld \(index)")
        }
    }

    func testSightingAndFacilityChangesCount() {
        let sighting = SightingInput(species: nil, count: 1, date: day, seat: nil, note: "", place: nil)
        var more = sighting
        more.count = 5
        XCTAssertNotEqual(more, sighting)

        let facility = FacilityInput(name: "", kind: .highSeat, winds: [], note: "", lastCheck: nil, place: nil)
        var named = facility
        named.name = "Eichenkanzel"
        XCTAssertNotEqual(named, facility)
        var winds = facility
        winds.winds = [.w]
        XCTAssertNotEqual(winds, facility)
    }

    func testDrawingAsksOnlyWhenPointsWouldBeLost() {
        XCTAssertFalse(MapScreen.asksBeforeStopping(points: 0, fromFile: false))
        XCTAssertFalse(MapScreen.asksBeforeStopping(points: 1, fromFile: false))
        XCTAssertTrue(MapScreen.asksBeforeStopping(points: 2, fromFile: false))
        XCTAssertFalse(MapScreen.asksBeforeStopping(points: 300, fromFile: true), "Die Datei ist noch da")
    }

    // MARK: Sichern

    func testSaveOrRestoreReportsSuccess() throws {
        let box = try container()
        box.mainContext.insert(Revier(name: "A", boundary: square))
        XCTAssertTrue(box.mainContext.saveOrRestore())
        XCTAssertEqual(try box.mainContext.fetchCount(FetchDescriptor<Revier>()), 1)
    }

    func testFailureIsReportedOnTheMainPage() async throws {
        let focus = MapFocus()
        XCTAssertFalse(focus.notSaved)
        focus.reportNotSaved()
        var tries = 0
        while !focus.notSaved, tries < 50 {
            tries += 1
            try await Task.sleep(for: .milliseconds(100))
        }
        XCTAssertTrue(focus.notSaved)
    }

    /// Eine fremde Datei und ein voller Speicher sind zwei verschiedene Dinge.
    func testImportNamesTheRealReason() throws {
        let box = try container()
        XCTAssertThrowsError(try Backup.restore(Data("kein JSON".utf8), into: box.mainContext)) { error in
            XCTAssertEqual(Backup.failure(error), T("me.import.fail"))
        }
        XCTAssertEqual(Backup.failure(CocoaError(.fileWriteOutOfSpace)), T("me.import.notSaved"))
    }

    // MARK: Grenze zurückholen

    func testOldBoundaryComesBackWithItsEntries() throws {
        let box = try container()
        let context = box.mainContext
        let small = Array(square.prefix(3))
        let ground = Revier(name: "A", boundary: small)
        let seat = Facility(name: "Kanzel", kind: .pulpit, at: Coord(lat: 50.505, lon: 9.242))
        context.insert(ground)
        context.insert(seat)
        try context.save()
        XCTAssertNil(seat.revierID)

        let before = RevierAssign.Before(ground, facilities: [seat], harvests: [], sightings: [])
        _ = RevierAssign.redraw(ground, to: square, known: [ground], facilities: [seat], harvests: [], sightings: [])
        XCTAssertEqual(seat.revierID, ground.id)
        before.restore()
        XCTAssertEqual(ground.boundary, small)
        XCTAssertNil(seat.revierID)
    }

    // MARK: Standort und Signatur

    func testLocationIsUsedWithoutAskingOnlyWhenAllowed() {
        XCTAssertTrue(LocationProvider.mayResume(.authorizedWhenInUse))
        XCTAssertFalse(LocationProvider.mayResume(.notDetermined), "Dann wird erst gefragt, wenn man etwas einträgt")
        XCTAssertFalse(LocationProvider.mayResume(.denied))
    }

    func testTurningWindIsNoticed() {
        let now = WindSlot(date: day, isNow: true, direction: .sw, strength: 3)
        let same = WindSlot(date: day + 3_600, isNow: false, direction: .sw, strength: 4)
        let turned = WindSlot(date: day + 7_200, isNow: false, direction: .nw, strength: 3)
        XCTAssertFalse(LightBand.turns(from: now, to: same))
        XCTAssertTrue(LightBand.turns(from: same, to: turned))
        XCTAssertFalse(LightBand.turns(from: nil, to: turned))
    }
}
