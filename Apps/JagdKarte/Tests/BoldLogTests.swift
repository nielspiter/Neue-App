import MapKit
import XCTest
import PhotoCore
@testable import JagdKarte

/// Die Strecke in der neuen Gestaltung: Ausschnitt, Zusammenfassen, Fahne, Beschriftung und Zeilen.
@MainActor
final class BoldLogTests: XCTestCase {
    private let border = [Coord(lat: 50.51, lon: 9.22), Coord(lat: 50.515, lon: 9.25), Coord(lat: 50.495, lon: 9.255), Coord(lat: 50.49, lon: 9.225)]
    private let size = CGSize(width: 393, height: 340)

    private func ground() throws -> LogGround { try XCTUnwrap(LogGround(border, size: size)) }

    /// Der Ort, der im Bild um so viele Punkte neben der Mitte des Reviers liegt.
    private func place(_ dx: CGFloat, _ dy: CGFloat, on ground: LogGround) -> Coord {
        let middle = MKMapPoint(Coord(lat: 50.5025, lon: 9.2375).clCoordinate)
        let c = MKMapPoint(x: middle.x + Double(dx) / ground.scale, y: middle.y + Double(dy) / ground.scale).coordinate
        return Coord(lat: c.latitude, lon: c.longitude)
    }

    func testWholeBorderStaysClearOfApplesNotice() throws {
        let ground = try self.ground()
        for corner in border {
            let p = ground.point(corner)
            XCTAssertTrue((LogGround.side - 0.5...size.width - LogGround.side + 0.5).contains(p.x))
            XCTAssertGreaterThan(p.y, 10)
            XCTAssertLessThanOrEqual(p.y, size.height - LogGround.cap - 36 + 0.5)
        }
        // Der Ausschnitt füllt genau die freie Fläche: Zeichnung und Karte liegen gleich.
        XCTAssertEqual(ground.rect.width * ground.scale, Double(size.width - 2 * LogGround.side), accuracy: 0.01)
        XCTAssertEqual(ground.rect.height * ground.scale, Double(size.height - LogGround.cap), accuracy: 0.01)
    }

    func testNoPictureWithoutBorderOrRoom() {
        XCTAssertNil(LogGround([], size: size))
        XCTAssertNil(LogGround(Array(border.prefix(2)), size: size))
        XCTAssertNil(LogGround(border, size: .zero))
    }

    func testFewEntriesGetALargerMap() {
        for page in [640, 760, 870] as [CGFloat] {
            let one = LogGround.height(page: page, entries: 1, isLarge: false), two = LogGround.height(page: page, entries: 2, isLarge: false)
            let many = LogGround.height(page: page, entries: 8, isLarge: false)
            XCTAssertGreaterThan(one, two)
            XCTAssertGreaterThan(two, many)
            XCTAssertLessThan(one, page * 0.65)
        }
        XCTAssertEqual(LogGround.height(page: 100, entries: 8, isLarge: false), 220)
    }

    func testEntriesWithoutPlaceStayOffTheMap() throws {
        let ground = try self.ground()
        let entries = [LogMark.Entry(coord: Coord(lat: 0, lon: 0), species: .reh), LogMark.Entry(coord: Coord(lat: 48, lon: 11), species: .reh),
                       LogMark.Entry(coord: place(0, 0, on: ground), species: .fuchs)]
        let marks = LogMark.layout(entries, on: ground, radius: 15)
        XCTAssertEqual(marks.map(\.id), [2])
        // Schwarz ist nur das wirklich jüngste Stück, nicht das jüngste mit Ort.
        XCTAssertEqual(marks.first?.isLatest, false)
        XCTAssertTrue(LogMark.layout([], on: ground, radius: 15).isEmpty)
    }

    func testCloseEntriesAreJoined() throws {
        let ground = try self.ground()
        let near = [LogMark.Entry(coord: place(0, 0, on: ground), species: .reh), LogMark.Entry(coord: place(4, 0, on: ground), species: .reh),
                    LogMark.Entry(coord: place(90, 0, on: ground), species: .fuchs), LogMark.Entry(coord: place(93, 2, on: ground), species: .reh, count: 3)]
        let marks = LogMark.layout(near, on: ground, radius: 15)
        XCTAssertEqual(marks.count, 2)
        XCTAssertEqual(marks[0].count, 2)
        XCTAssertEqual(marks[0].species, .reh)
        XCTAssertTrue(marks[0].isLatest)
        XCTAssertEqual(marks[1].count, 4)
        XCTAssertNil(marks[1].species, "Verschiedene Arten: nur die Zahl")
    }

    /// Auch bei vielen Stücken fehlt keines, und kein Zeichen liegt auf Apples Hinweis.
    func testNothingGetsLostInACrowd() throws {
        let ground = try self.ground()
        var entries: [LogMark.Entry] = []
        for i in 0..<120 {
            let x: CGFloat = CGFloat(i % 12) * 9 - 50
            let y: CGFloat = CGFloat(i / 12) * 9 - 45
            let isFox: Bool = i % 3 == 0
            entries.append(LogMark.Entry(coord: place(x, y, on: ground), species: isFox ? .fuchs : .reh))
        }
        let marks = LogMark.layout(entries, on: ground, radius: 15)
        XCTAssertEqual(marks.reduce(0) { $0 + $1.count }, 120)
        XCTAssertLessThan(marks.count, 41)
        for mark in marks { XCTAssertTrue(ground.room().insetBy(dx: -0.5, dy: -0.5).contains(mark.box(on: ground))) }
    }

    /// Am Sitz selbst eingetragen: Sitz und Stück sind beide zu sehen.
    func testPieceAtTheSeatMovesBesideIt() throws {
        let ground = try self.ground(), seat = place(0, 0, on: ground)
        let marks = LogMark.layout([LogMark.Entry(coord: seat, species: .reh)], on: ground, radius: 15, seat: ground.point(seat), seatRadius: 14)
        let p = try XCTUnwrap(marks.first).place(on: ground), q = ground.point(seat)
        XCTAssertGreaterThan(hypot(p.x - q.x, p.y - q.y), 28)
    }

    func testFlagNeedsSeatAndWind() {
        let seat = Facility(name: "Eichenkanzel", kind: .pulpit, at: Coord(lat: 50.5, lon: 9.24), goodWinds: [.w])
        let feeder = Facility(name: "Kirrung", kind: .bait, at: Coord(lat: 50.5, lon: 9.24))
        let harvest = Harvest(species: .reh, sex: .male, age: .adult, date: .now, at: Coord(lat: 50.501, lon: 9.24))
        XCTAssertNil(LogSeat(harvest, facilities: [seat]), "kein Sitz eingetragen")
        XCTAssertNil(LogSeat(nil, facilities: [seat]))
        harvest.facilityID = seat.id
        XCTAssertNil(LogSeat(harvest, facilities: []), "Sitz gelöscht")
        XCTAssertNotNil(LogSeat(harvest, facilities: [seat]))
        XCTAssertNil(LogSeat(harvest, facilities: [seat])?.wind)
        harvest.wind = .w
        XCTAssertEqual(LogSeat(harvest, facilities: [seat])?.wind, .w)
        XCTAssertEqual(LogSeat(harvest, facilities: [seat])?.fit, .good)
        harvest.facilityID = feeder.id
        XCTAssertNil(LogSeat(harvest, facilities: [feeder]))
    }

    func testSceneDrawsFlagOnlyWithWind() throws {
        let ground = try self.ground()
        let seat = Facility(name: "Eichenkanzel", kind: .pulpit, at: place(0, 0, on: ground))
        let harvest = Harvest(species: .reh, sex: .male, age: .adult, date: .now, at: place(-40, 0, on: ground))
        harvest.facilityID = seat.id
        let entries = [LogMark.Entry(coord: harvest.coord, species: harvest.species)]
        let calm = LogScene(entries: entries, seat: LogSeat(harvest, facilities: [seat]), ground: ground, isLarge: false)
        XCTAssertNotNil(calm.seat?.nameAt)
        XCTAssertNil(calm.seat?.plume)
        XCTAssertNil(calm.seat?.scentAt)
        harvest.wind = .w
        let windy = LogScene(entries: entries, seat: LogSeat(harvest, facilities: [seat]), ground: ground, isLarge: false)
        XCTAssertGreaterThan(windy.seat?.plume?.dx ?? 0, 0, "Westwind trägt nach Osten")
        XCTAssertNil(LogScene(entries: entries, seat: nil, ground: ground, isLarge: false).seat)
    }

    func testCaptionAvoidsMarks() throws {
        let room = CGRect(x: 0, y: 0, width: 300, height: 300), label = CGSize(width: 80, height: 18), seat = CGPoint(x: 150, y: 150)
        let free = try XCTUnwrap(LogCaption.name(label, at: seat, radius: 14, avoiding: [], in: room))
        XCTAssertGreaterThan(free.y, 0)
        let block = CGRect(x: 60, y: 165, width: 180, height: 40)
        let moved = try XCTUnwrap(LogCaption.name(label, at: seat, radius: 14, avoiding: [block], in: room))
        XCTAssertFalse(LogCaption.box(label, seat, moved).intersects(block))
        XCTAssertNil(LogCaption.name(CGSize(width: 400, height: 18), at: seat, radius: 14, avoiding: [], in: room))
        XCTAssertNil(LogCaption.scent(label, at: seat, reach: CGVector(dx: 120, dy: 0), avoiding: [], in: room), "ragt hinaus")
        XCTAssertNotNil(LogCaption.scent(label, at: seat, reach: CGVector(dx: 40, dy: 0), avoiding: [], in: room))
    }

    func testRowText() {
        let day = Date(timeIntervalSince1970: 1_797_600_000)
        let seat = BoldLogRow.detail(date: day, seat: "Eichenkanzel", now: day.addingTimeInterval(5 * 86_400))
        XCTAssertEqual(seat, day.shortDay + ", " + day.clock + ", Eichenkanzel")
        XCTAssertEqual(BoldLogRow.detail(date: day, seat: nil, now: day), T("sit.day.today") + ", " + day.clock)
    }
}
