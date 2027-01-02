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

    func testOnlyLargeCutoutsReplaceThePhoto() {
        XCTAssertTrue(HeroFit.isLarge(CGSize(width: 595, height: 901), display: 3))
        XCTAssertFalse(HeroFit.isLarge(CGSize(width: 60, height: 90), display: 3))
        // Was in der größten Fläche reicht, reicht auch auf dem kleinsten iPhone.
        XCTAssertTrue(HeroFit.isLarge(CGSize(width: 200, height: 100), display: 3))
        XCTAssertNotNil(HeroFit.size(pixels: CGSize(width: 200, height: 100), room: CGSize(width: 335, height: 160), display: 3))
    }

    // MARK: Foto mit Rahmen

    private struct Case {
        let photo: CGSize
        let frame: CGSize
        let top: CGFloat
    }

    /// Hochformat, Querformat und Quadrat auf großem und kleinstem iPhone.
    private let cases: [Case] = [
        Case(photo: CGSize(width: 1024, height: 1250), frame: CGSize(width: 393, height: 480), top: 59),
        Case(photo: CGSize(width: 1050, height: 1400), frame: CGSize(width: 440, height: 560), top: 62),
        Case(photo: CGSize(width: 1400, height: 1050), frame: CGSize(width: 393, height: 480), top: 59),
        Case(photo: CGSize(width: 1400, height: 1050), frame: CGSize(width: 375, height: 300), top: 20),
        Case(photo: CGSize(width: 1000, height: 1000), frame: CGSize(width: 375, height: 200), top: 20),
    ]

    private let places: [PhotoBox] = [
        PhotoBox(left: 0.69, top: 0, width: 0.31, height: 0.66),
        PhotoBox(left: 0, top: 0.63, width: 1, height: 0.37),
        PhotoBox(left: 0.195, top: 0.34, width: 0.295, height: 0.37),
        PhotoBox(left: 0.4, top: 0, width: 0.2, height: 0.08),
        PhotoBox(left: 0.9, top: 0.93, width: 0.1, height: 0.07),
        PhotoBox(left: 0, top: 0.4, width: 0.03, height: 0.03),
    ]

    private func made(_ one: Case, _ place: PhotoBox?) -> PhotoStage {
        PhotoStage(photo: one.photo, zone: place, frame: one.frame, top: one.top, nearest: 2.5)
    }

    /// Der Rahmen ist rundum im Bild: unter der Uhr, über der Karte, innerhalb der Ränder.
    func testFrameIsAlwaysClosedAndBelowTheClock() throws {
        for one in cases {
            for place in places {
                let stage = made(one, place)
                let mark = try XCTUnwrap(stage.mark)
                let hint = "\(one.photo) \(one.frame) \(place)"
                XCTAssertGreaterThanOrEqual(mark.minY, one.top + 7.9, hint)
                XCTAssertLessThanOrEqual(mark.maxY, one.frame.height - PhotoStage.overlap - PhotoStage.side + 0.1, hint)
                XCTAssertGreaterThanOrEqual(mark.minX, PhotoStage.side - 0.1, hint)
                XCTAssertLessThanOrEqual(mark.maxX, one.frame.width - PhotoStage.side + 0.1, hint)
                XCTAssertGreaterThanOrEqual(min(mark.width, mark.height), 43.9, hint)
            }
        }
    }

    /// Das Foto reicht an beide Seiten und behält seine Form. Oben und unten bleibt nur dann ein Streifen frei, wenn die Zone sonst verdeckt wäre.
    func testPhotoFillsTheStage() {
        for one in cases {
            var all: [PhotoBox?] = places
            all.append(nil)
            for place in all {
                let stage = made(one, place)
                let hint = "\(one.photo) \(one.frame) \(String(describing: place))"
                XCTAssertEqual(stage.size.height / stage.size.width, one.photo.height / one.photo.width, accuracy: 0.001, hint)
                XCTAssertLessThanOrEqual(stage.offset.x, 0.01, hint)
                XCTAssertGreaterThanOrEqual(stage.offset.x + stage.size.width, one.frame.width - 0.01, hint)
                XCTAssertLessThanOrEqual(stage.offset.y, one.top + 0.01, hint)
                XCTAssertGreaterThanOrEqual(stage.offset.y + stage.size.height, one.frame.height - PhotoStage.overlap - 0.01, hint)
            }
        }
        let shelf = made(cases[0], places[0])
        XCTAssertLessThanOrEqual(shelf.offset.y, 0, "randlos bis unter die Uhr")
        XCTAssertEqual(shelf.size.width, 393, accuracy: 1, "der ganze Raum bleibt zu sehen")
    }

    /// Ein Fach ganz oben im Foto läge hinter der Uhr: Dann rückt das Foto darunter.
    func testZoneBehindTheClockMovesIntoView() {
        let one = cases[0]
        let stage = made(one, PhotoBox(left: 0, top: 0, width: 1, height: 0.1))
        XCTAssertEqual(stage.offset.y, one.top, accuracy: 0.01)
    }

    /// Das Schild berührt den Rahmen und liegt ganz im Bild.
    func testTagTouchesTheFrameAndStaysInside() throws {
        for one in cases {
            for place in places {
                let stage = made(one, place)
                let mark = try XCTUnwrap(stage.mark)
                let tag = PhotoStage.tag(CGSize(width: 170, height: 33), mark: mark, window: stage.window)
                let hint = "\(one.frame) \(place)"
                XCTAssertTrue(tag.intersects(mark), hint)
                XCTAssertGreaterThanOrEqual(tag.minX, PhotoStage.side - 0.1, hint)
                XCTAssertLessThanOrEqual(tag.maxX, one.frame.width - PhotoStage.side + 0.1, hint)
                XCTAssertGreaterThanOrEqual(tag.minY, one.top, hint)
                XCTAssertLessThanOrEqual(tag.maxY, one.frame.height - PhotoStage.overlap, hint)
            }
        }
        // Regal: das Schild hängt unter dem Rahmen und verdeckt nichts davon.
        let shelf = made(cases[0], places[0])
        let mark = try XCTUnwrap(shelf.mark)
        XCTAssertEqual(PhotoStage.tag(CGSize(width: 90, height: 33), mark: mark, window: shelf.window).minY, mark.maxY - 2, accuracy: 0.01)
    }

    func testCardGetsWhatItNeedsAndThePhotoTheRest() {
        let usual = StageStack.split(page: 760, card: 290, least: 219, most: 900, overlap: 26)
        XCTAssertEqual(usual.stage, 496)
        XCTAssertEqual(usual.card, 290)
        // Querformat: Das Foto bleibt flacher, die Karte reicht bis unten.
        let wide = StageStack.split(page: 760, card: 290, least: 219, most: 380, overlap: 26)
        XCTAssertEqual(wide.stage, 380)
        XCTAssertEqual(wide.stage + wide.card - 26, 760)
        // Große Schrift auf dem kleinsten iPhone: Das Foto behält sein Mindestmaß, die Seite rollt.
        let small = StageStack.split(page: 610, card: 560, least: 180, most: 458, overlap: 26)
        XCTAssertEqual(small.stage, 180)
        XCTAssertEqual(small.card, 560)
    }

    func testLandscapePhotoIsNotStretchedToAStrip() {
        let page = CGSize(width: 393, height: 760)
        let wide = CGSize(width: 1600, height: 1200)
        XCTAssertEqual(PhotoStage.tallest(photo: wide, zone: places[1], page: page), 380, accuracy: 0.01)
        XCTAssertGreaterThan(PhotoStage.tallest(photo: wide, zone: zone, page: page), 760)
        XCTAssertEqual(PhotoStage.tallest(photo: CGSize(width: 1024, height: 1250), zone: nil, page: page), 479.7, accuracy: 0.1)
        XCTAssertEqual(PhotoStage.tallest(photo: .zero, zone: nil, page: page), 760)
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

    /// Freigestellt steht nur die letzte offene Zone; vorher zeigt das Foto, welche Ecke gemeint ist.
    func testOnlyTheLastZoneStandsFree() {
        let shelf = PlanTask(title: "Regal", zone: "Regal"), chair = PlanTask(title: "Stuhl leeren", zone: "Stuhl")
        let wipe = PlanTask(title: "Stuhl wischen", zone: "Stuhl"), done = PlanTask(title: "Boden", zone: "Boden", isDone: true)
        XCTAssertFalse(TodayRoom.isLastZone([shelf, chair]))
        XCTAssertTrue(TodayRoom.isLastZone([done, chair, wipe]))
        XCTAssertFalse(TodayRoom.isLastZone([done]))
    }

    func testLongTaskGetsASmallerTitle() {
        XCTAssertEqual(TodayRoom.titleSize("Den Kleiderstuhl leeren"), 31)
        XCTAssertEqual(TodayRoom.titleSize("Bücher und Kleidung vom Boden auf vier Stapel legen"), 27)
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
