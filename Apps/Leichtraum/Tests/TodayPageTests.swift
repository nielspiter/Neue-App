import PhotoCore
import SwiftUI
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

    /// Die Zone steht nur einmal unter der Überschrift oder im Foto, nie an beiden Stellen und nie an keiner.
    func testZoneIsNamedOnlyOnce() throws {
        let zones = try Fixture.demo("DemoPlan", "de").zones
        XCTAssertTrue(TodayRoom.isNamedInPhoto("Boden", zones: zones, hasPhoto: true))
        XCTAssertFalse(TodayRoom.isNamedInPhoto("Boden", zones: zones, hasPhoto: false), "ohne Foto kein Schild")
        XCTAssertFalse(TodayRoom.isNamedInPhoto("Keller", zones: zones, hasPhoto: true), "Lage unbekannt")
        let free = try XCTUnwrap(zones.first { $0.cutout != nil })
        XCTAssertFalse(TodayRoom.isNamedInPhoto(free.name, zones: zones, hasPhoto: true), "freigestellt, ohne Schild")
    }

    /// Ein Regal am Bildrand ist ringsum eingefasst, auch dort, wo es aus dem Bild läuft.
    func testOutlineStaysInsideThePhoto() {
        let frame = CGSize(width: 393, height: 360)
        let shelf = Path(CGRect(x: 260, y: -80, width: 300, height: 600))
        let box: CGRect = TodayRoom.outline(shelf, frame: frame).boundingRect
        XCTAssertEqual(box.minX, 260, accuracy: 0.5)
        XCTAssertEqual(box.minY, 5, accuracy: 0.5)
        XCTAssertEqual(box.maxX, 388, accuracy: 0.5)
        XCTAssertEqual(box.maxY, 355, accuracy: 0.5)
    }

    /// Das Schild zeigt auf die Zone, liegt ganz im Bild und verdeckt die Stelle nicht, auch am Rand und auf dem kleinsten iPhone.
    func testFlagPointsAtTheSpotAndStaysInside() throws {
        let box = CGSize(width: 140, height: 30)
        for frame in [CGSize(width: 393, height: 360), CGSize(width: 375, height: 150)] {
            let inside = CGRect(origin: .zero, size: frame)
            for x in [CGFloat(0.02), 0.3, 0.5, 0.85, 0.98] {
                for y in [CGFloat(0.35), 0.5, 0.95] {
                    let spot = CGPoint(x: frame.width * x, y: frame.height * y)
                    let flag = TodayRoom.flag(spot, size: box, frame: frame)
                    XCTAssertTrue(inside.contains(flag), "\(spot)")
                    XCTAssertFalse(flag.insetBy(dx: -8, dy: -8).contains(spot), "\(spot)")
                }
            }
        }
        let shelf = try XCTUnwrap(TodayRoom.spot(CGRect(x: 300, y: -50, width: 200, height: 250), frame: CGSize(width: 400, height: 300)))
        XCTAssertEqual(shelf, CGPoint(x: 350, y: 100), "Mitte des sichtbaren Teils")
        XCTAssertNil(TodayRoom.spot(CGRect(x: 500, y: 0, width: 50, height: 50), frame: CGSize(width: 400, height: 300)))
    }

    func testLongTaskGetsASmallerTitle() {
        XCTAssertEqual(TodayRoom.titleSize("Den Kleiderstuhl leeren"), 34)
        XCTAssertEqual(TodayRoom.titleSize("Bücher und Kleidung vom Boden auf vier Stapel legen"), 28)
    }

    /// Der Schatten liegt dort, wo das Ding aufsteht, nicht darüber.
    func testShadowLiesAtTheFeet() throws {
        let size = CGSize(width: 264, height: 400)
        XCTAssertEqual(GroundShadow.wide(size, feet: []).midY, 400, accuracy: 0.01)
        let feet = GroundShadow.feet("zone-stuhl")
        XCTAssertEqual(feet.count, 3)
        XCTAssertTrue(GroundShadow.feet("anderes").isEmpty)
        for foot in feet {
            let spot = GroundShadow.contact(size, foot: foot)
            XCTAssertEqual(spot.midX, foot.x * 264, accuracy: 0.01)
            XCTAssertEqual(spot.midY, foot.y * 400, accuracy: 0.01)
        }
        let wide = GroundShadow.wide(size, feet: feet)
        let front = try XCTUnwrap(feet.map(\.y).max()), back = try XCTUnwrap(feet.map(\.y).min())
        XCTAssertGreaterThan(wide.maxY, front * 400, "bis vor die vorderen Füße")
        XCTAssertGreaterThan(wide.midY, back * 400)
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
