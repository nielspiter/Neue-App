import XCTest
import PhotoCore
@testable import Leichtraum

/// „Heute“, nur noch eine Zone offen: Sie ist ganz zu sehen, und „Boden, wieder Platz“ liegt auf dem Boden.
final class LastZoneTests: XCTestCase {
    private let photo = CGSize(width: 1024, height: 1250)
    /// Kleinstes iPhone, üblich, groß; Platz für Foto und zwei Fächer.
    private let rooms = [CGSize(width: 375, height: 344), CGSize(width: 393, height: 430), CGSize(width: 420, height: 516)]

    private func zones() throws -> [Zone] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoPlan", withExtension: "json"))
        return try JSONDecoder().decode(DeclutterPlan.self, from: Data(contentsOf: url)).zones
    }

    private func plan(_ near: PhotoBox, _ done: [Zone], _ room: CGSize, isTidy: Bool) -> (last: LastZone, crop: FocusCrop) {
        let nearest = FocusCrop.nearest(pixels: photo.width, width: room.width, display: 3)
        let last = LastZone(photo: photo, near: near, done: done, shelves: 62 * CGFloat(done.count), shelf: 62, room: room, nearest: nearest, isTidy: isTidy)
        let frame = CGSize(width: room.width, height: last.height)
        return (last, FocusCrop(photo: photo, box: last.box, frame: frame, nearest: nearest, showsAll: true))
    }

    /// Der Stuhl samt Beinen, und das Schild auf dem Boden neben ihm.
    func testWholeChairAndFloorLabel() throws {
        let all = try zones()
        let floor = all[0], chair = try XCTUnwrap(all[2].box)
        for room in rooms {
            let (last, crop) = plan(chair, [floor, all[1]], room, isTidy: true)
            let place = crop.rect(of: chair)
            XCTAssertGreaterThanOrEqual(place.minY, 0)
            XCTAssertLessThanOrEqual(place.maxY, last.height)
            let label = try XCTUnwrap(last.label, "\(room)")
            XCTAssertEqual(label.zone, floor.name)
            XCTAssertFalse(label.rect.intersects(place))
            XCTAssertLessThanOrEqual(label.rect.maxY, last.height)
            let whole = CGRect(origin: crop.offset, size: crop.size)
            let area = ZoneShape(zone: floor, whole: whole).path(in: whole)
            XCTAssertTrue(area.contains(CGPoint(x: label.rect.midX, y: label.rect.midY)))
            // Foto und das eine Fach füllen den Platz.
            XCTAssertEqual(last.height + 62, room.height, accuracy: 0.01)
        }
    }

    /// Wenig Platz auf dem kleinsten iPhone: Das Regal ist mit im Bild, das Schild bleibt links davon auf dem Boden.
    func testFloorLabelStaysOffTheShelf() throws {
        let all = try zones()
        let chair = try XCTUnwrap(all[2].box), shelf = try XCTUnwrap(all[1].box)
        for height in [300, 320, 344] as [CGFloat] {
            let (last, crop) = plan(chair, [all[0], all[1]], CGSize(width: 375, height: height), isTidy: true)
            let label = try XCTUnwrap(last.label, "\(height)")
            XCTAssertLessThan(label.rect.maxX, crop.rect(of: shelf).minX, "\(height)")
            XCTAssertFalse(label.rect.intersects(crop.rect(of: chair)), "\(height)")
        }
    }

    /// Eigene Fotos haben keine Umrisse: Alle geschafften Zonen bleiben Fächer.
    func testWithoutOutlineThereIsNoLabel() {
        let near = PhotoBox(left: 0.1, top: 0.35, width: 0.5, height: 0.3)
        let floor = Zone(name: "Boden", box: PhotoBox(left: 0, top: 0.65, width: 1, height: 0.35))
        for room in rooms {
            let (last, crop) = plan(near, [floor], room, isTidy: false)
            XCTAssertNil(last.label)
            XCTAssertEqual(last.box, near)
            XCTAssertLessThanOrEqual(crop.rect(of: near).maxY, last.height)
        }
    }

    /// Eine hohe, schmale Zone ist auch bei wenig Platz ganz zu sehen; dann rollt die Seite.
    func testTallNarrowZoneIsShownWhole() {
        let near = PhotoBox(left: 0.4, top: 0.05, width: 0.08, height: 0.85)
        let (last, crop) = plan(near, [], CGSize(width: 375, height: 200), isTidy: false)
        let place = crop.rect(of: near)
        XCTAssertGreaterThanOrEqual(place.minY, -0.01)
        XCTAssertLessThanOrEqual(place.maxY, last.height + 0.01)
        XCTAssertLessThanOrEqual(last.height, 375 * CGFloat(PhotoCrop.tallest) + 0.01)
    }

    func testBelowMeansTheMiddleLiesLower() {
        let near = PhotoBox(left: 0, top: 0.3, width: 0.3, height: 0.4)
        XCTAssertTrue(LastZone.isBelow(PhotoBox(left: 0, top: 0.6, width: 1, height: 0.4), near))
        XCTAssertFalse(LastZone.isBelow(PhotoBox(left: 0.7, top: 0, width: 0.3, height: 0.6), near))
    }
}
