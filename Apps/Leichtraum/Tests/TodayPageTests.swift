import PhotoCore
import UIKit
import XCTest
@testable import Leichtraum

/// „Heute“ in der neuen Gestaltung: wann eine Zone freigestellt gezeigt wird und wie viel Platz sie bekommt.
final class TodayPageTests: XCTestCase {
    private let zone = PhotoBox(left: 0.2, top: 0.34, width: 0.3, height: 0.37)

    func testCleanCutoutOfTheWholeZoneIsShown() {
        XCTAssertTrue(HeroFit.isSafe(PhotoBox(left: 0.21, top: 0.35, width: 0.28, height: 0.35), zone: zone))
    }

    func testSmallOrCutOffCutoutIsNotShown() {
        XCTAssertFalse(HeroFit.isSafe(PhotoBox(left: 0.3, top: 0.4, width: 0.08, height: 0.1), zone: zone), "nur ein Ding daraus")
        XCTAssertFalse(HeroFit.isSafe(PhotoBox(left: 0.21, top: 0.35, width: 0.28, height: 0.1), zone: zone), "nur ein Streifen")
        XCTAssertFalse(HeroFit.isSafe(Cutouts.searchArea(zone), zone: zone), "füllt alles")
        let area = Cutouts.searchArea(zone)
        XCTAssertFalse(HeroFit.isSafe(PhotoBox(left: area.left, top: 0.35, width: 0.3, height: 0.35), zone: zone), "links abgeschnitten")
        let floor = PhotoBox(left: 0, top: 0.63, width: 1, height: 0.37)
        XCTAssertFalse(HeroFit.isSafe(PhotoBox(left: 0, top: 0.65, width: 1, height: 0.3), zone: floor), "über die ganze Breite")
    }

    func testSizeKeepsTheShapeAndNeverGetsBlurry() throws {
        let room = CGSize(width: 353, height: 410)
        let size = try XCTUnwrap(HeroFit.size(pixels: CGSize(width: 595, height: 901), room: room, display: 3))
        XCTAssertEqual(size.height, 410, accuracy: 0.01)
        XCTAssertEqual(size.width / size.height, 595.0 / 901.0, accuracy: 0.001)
        let wide = try XCTUnwrap(HeroFit.size(pixels: CGSize(width: 2000, height: 500), room: room, display: 3))
        XCTAssertEqual(wide.width, 353, accuracy: 0.01)
        XCTAssertNil(HeroFit.size(pixels: CGSize(width: 60, height: 90), room: room, display: 3), "zu wenig Bildpunkte")
        XCTAssertNil(HeroFit.size(pixels: .zero, room: room, display: 3))
    }

    func testCropFillsTheSameAreaWithoutCuttingTheZone() {
        let room = CGSize(width: 393, height: 410)
        XCTAssertEqual(HeroFit.cropHeight(photo: CGSize(width: 1024, height: 1250), zone: zone, room: room), 410)
        // Querformat, Zone über die ganze Breite: Das Foto bleibt ganz, statt an den Seiten zu fehlen.
        let floor = PhotoBox(left: 0, top: 0.6, width: 1, height: 0.4)
        XCTAssertEqual(HeroFit.cropHeight(photo: CGSize(width: 1600, height: 1200), zone: floor, room: room), 294.75, accuracy: 0.01)
        XCTAssertEqual(HeroFit.cropHeight(photo: CGSize(width: 1600, height: 1200), zone: zone, room: room), 410)
        XCTAssertEqual(HeroFit.cropHeight(photo: CGSize(width: 1600, height: 1200), zone: nil, room: room), 294.75, accuracy: 0.01)
    }

    /// Das Beispielbild füllt den freien Platz, statt klein in der Mitte zu stehen.
    func testExampleChairFillsTheRoom() throws {
        let chair = try XCTUnwrap(UIImage(named: "zone-stuhl"))
        let pixels = CGSize(width: chair.size.width * chair.scale, height: chair.size.height * chair.scale)
        let size = try XCTUnwrap(HeroFit.size(pixels: pixels, room: CGSize(width: 353, height: 420), display: 3))
        XCTAssertEqual(size.height, 420, accuracy: 1)
    }

    /// Im Dunkeln: Der Lichtschein umgibt das Ding und endet ohne Kante.
    func testGlowSurroundsTheThingAndFadesOut() throws {
        let room = CGSize(width: 393, height: 440)
        let chair = CGSize(width: 269, height: 408)
        let glow = HeroGlow.size(thing: chair, room: room)
        XCTAssertGreaterThan(glow.width, chair.width)
        XCTAssertGreaterThan(glow.height / 2 - HeroGlow.drop(thing: chair), chair.height / 2, "auch oben")
        XCTAssertGreaterThanOrEqual(HeroGlow.size(thing: CGSize(width: 353, height: 88), room: room).height, 353, "flaches Ding")
        let last = try XCTUnwrap(HeroGlow.fall.last)
        XCTAssertEqual(last.place, 1, accuracy: 0.001)
        XCTAssertEqual(last.opacity, 0, accuracy: 0.001)
        for (inner, outer) in zip(HeroGlow.fall, HeroGlow.fall.dropFirst()) {
            XCTAssertLessThan(inner.place, outer.place)
            XCTAssertGreaterThan(inner.opacity, outer.opacity)
        }
    }

    func testManyDoneZonesStayShort() {
        XCTAssertEqual(TodayRoom.short(["Regal", "Boden"]), "Regal, Boden")
        XCTAssertEqual(TodayRoom.short(["A", "B", "C", "D", "E"]), "A, B, C +2")
    }

    func testLastTaskIsOnlySaidWhenItIsTrue() {
        let done = PlanTask(title: "Regal", zone: "Regal", isDone: true)
        let open = PlanTask(title: "Stuhl leeren", zone: "Stuhl"), more = PlanTask(title: "Stuhl wischen", zone: "Stuhl")
        XCTAssertTrue(TodayRoom.isLast([done, open], othersOpen: false))
        XCTAssertFalse(TodayRoom.isLast([done, open], othersOpen: true), "ein anderer Raum hat noch Aufgaben")
        XCTAssertFalse(TodayRoom.isLast([done, open, more], othersOpen: false))
        XCTAssertFalse(TodayRoom.isLast([open], othersOpen: false), "die erste und einzige")
        XCTAssertFalse(TodayRoom.isLast([done], othersOpen: false))
    }

    func testZoneIsMarkedOnlyWhereItsPlaceIsKnown() throws {
        let zones = try Fixture.demo("DemoPlan", "de").zones
        XCTAssertEqual(TodayRoom.marked("Boden", zones: zones)?.name, "Boden")
        XCTAssertNil(TodayRoom.marked("Keller", zones: zones))
        XCTAssertNil(TodayRoom.marked("A", zones: [Zone(name: "A"), Zone(name: "B")]), "Lage unbekannt")
        XCTAssertNil(TodayRoom.marked("A", zones: [Zone(name: "A", box: PhotoBox(left: 0, top: 0, width: 1, height: 1))]), "das ganze Foto")
    }

    /// Der freigestellte Stuhl gehört nur zum Beispiel und übersteht das Speichern.
    func testExampleChairInEveryLanguage() throws {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let zones = try Fixture.demo("DemoPlan", language).zones
            let named = zones.compactMap(\.cutout)
            XCTAssertEqual(named, ["zone-stuhl"], language)
            let saved = try JSONDecoder().decode([Zone].self, from: JSONEncoder().encode(zones))
            XCTAssertEqual(saved.compactMap(\.cutout), named, language)
        }
        XCTAssertNotNil(UIImage(named: "zone-stuhl"))
        XCTAssertNil(Zone(name: "Stuhl", box: zone).cutout)
    }
}
