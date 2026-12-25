import XCTest
import UIKit
@testable import Wiederwert

/// Design „Schaufenster“ (Inhaber-Wahl B, 23.12.2026): die Preis-Ecke im Foto. Geprüft wird die Rechnung, die auch die Ansicht nutzt.
final class PhotoCornerTests: XCTestCase {
    private let hero = CGSize(width: 369, height: 290)
    private let tile = CGSize(width: 180, height: 180)
    private let side = PhotoMap.side

    /// Karte, in der die Ware genau `rect` füllt (Einheiten 0 bis 1).
    private func map(ware rect: CGRect) -> PhotoMap {
        let mask = (0..<side * side).map { index in
            rect.contains(CGPoint(x: (CGFloat(index % side) + 0.5) / CGFloat(side), y: (CGFloat(index / side) + 0.5) / CGFloat(side)))
        }
        return PhotoMap(luma: mask.map { $0 ? 0.2 : 0.8 }, ware: mask)
    }

    /// Runde 6: Mit der zweiten Zeile und größeren Ziffern höchstens gut die halbe Breite; ein kurzer Betrag bleibt weit darunter.
    func testCutStaysWithinItsLimit() throws {
        for (kind, frame) in [(PhotoCornerKind.hero, hero), (.tile, tile), (.draft, CGSize(width: 369, height: 414)), (.price, CGSize(width: 369, height: 420))] {
            let cut = try XCTUnwrap(PhotoCornerRule.cut("30 €", kind: kind, frame: frame, note: "Vorschlag", editable: true), "\(kind)")
            XCTAssertLessThanOrEqual(cut.size.width, frame.width * 0.55)
            XCTAssertLessThanOrEqual(cut.size.height, frame.height * 0.45)
            let plain = try XCTUnwrap(PhotoCornerRule.cut("30 €", kind: kind, frame: frame))
            XCTAssertEqual(cut.size.height - plain.size.height, PhotoCornerRule.noteGap + PhotoCornerRule.noteHeight, accuracy: 0.5, "zweite Zeile darunter")
        }
        // Lange Beträge werden kleiner gesetzt, bis sie passen.
        let long = try XCTUnwrap(PhotoCornerRule.cut("12.990 €", kind: .draft, frame: CGSize(width: 320, height: 200)))
        XCTAssertLessThan(long.font, 44)
        XCTAssertLessThanOrEqual(long.size.width, 320 * 0.55)
    }

    func testLongPriceGoesBelowThePhoto() {
        // Runde 6: Kleinere Ziffern lassen auch „12.499,50 €“ in die Ecke; was selbst dann nicht passt, steht darunter.
        let small = PhotoCornerRule.place("12.499,50 €", kind: .tile, frame: tile, photo: nil, map: nil)
        XCTAssertLessThanOrEqual(small.cut?.width ?? 0, tile.width * PhotoCornerKind.tile.limit.width)
        let place = PhotoCornerRule.place("1.234.567,50 €", kind: .tile, frame: tile, photo: nil, map: nil)
        XCTAssertNil(place.cut)
        XCTAssertNotNil(PhotoCornerRule.place("30 €", kind: .tile, frame: tile, photo: nil, map: nil).cut)
    }

    func testLargeTypeAndMissingPriceKeepTheWholePhoto() {
        XCTAssertNil(PhotoCornerRule.place("30 €", kind: .hero, frame: hero, photo: nil, map: nil, largeType: true).cut)
        XCTAssertNil(PhotoCornerRule.place(nil, kind: .hero, frame: hero, photo: nil, map: nil).cut)
    }

    /// Ware unten rechts, ganz im Bild, kein Platz zum Schieben (Fehler im Entwurf: Schuh unter dem Preis): Preis darunter.
    func testWareUnderTheCornerMovesThePriceBelow() {
        let place = PhotoCornerRule.place("24 €", kind: .hero, frame: hero, photo: CGSize(width: 369, height: 290),
                                          map: map(ware: CGRect(x: 0.45, y: 0.55, width: 0.5, height: 0.4)))
        XCTAssertNil(place.cut)
    }

    /// Lässt sich der Ausschnitt so schieben, dass die Ecke frei wird, bleibt sie; die Ware bleibt dabei im Bild.
    func testCropShiftsAwayFromTheWare() throws {
        let photo = CGSize(width: 369, height: 480)
        let ware = map(ware: CGRect(x: 0.2, y: 0.25, width: 0.6, height: 0.3))
        let place = PhotoCornerRule.place("24 €", kind: .hero, frame: hero, photo: photo, map: ware)
        let cut = try XCTUnwrap(place.cut)
        let seen = PhotoCornerRule.visible(frame: hero, photo: photo, focus: place.focus, zoom: place.zoom)
        let zone = CGRect(x: seen.maxX - (cut.width + 12) / hero.width * seen.width, y: seen.maxY - (cut.height + 12) / hero.height * seen.height,
                          width: (cut.width + 12) / hero.width * seen.width, height: (cut.height + 12) / hero.height * seen.height)
        XCTAssertLessThanOrEqual(ware.wareShare(in: zone), 0.08, "mindestens 12 pt Abstand zur Ware")
        XCTAssertGreaterThanOrEqual(ware.wareKept(in: seen), 0.85)
    }

    /// Ein Pullover, der unten breit aus dem Bild läuft, behält die Ecke: Sie schneidet nur Stoff an, keinen Umriss.
    func testGarmentRunningOutOfThePictureKeepsTheCorner() {
        let place = PhotoCornerRule.place("30 €", kind: .hero, frame: hero, photo: CGSize(width: 960, height: 1073),
                                          map: map(ware: CGRect(x: 0.05, y: 0.05, width: 0.9, height: 0.95)))
        XCTAssertNotNil(place.cut)
    }

    func testFurnitureAlwaysKeepsTheCornerBecauseThePhotoSitsAboveIt() {
        let place = PhotoCornerRule.place("25 €", kind: .hero, frame: hero, photo: CGSize(width: 640, height: 960),
                                          map: map(ware: CGRect(x: 0, y: 0, width: 1, height: 1)), whole: true)
        XCTAssertNotNil(place.cut)
        XCTAssertEqual(place.zoom, 1)
    }

    func testShapeLeavesTheCornerFree() {
        let shape = PhotoCornerShape(cut: CGSize(width: 120, height: 56), outer: 32, inner: 24)
        let path = shape.path(in: CGRect(origin: .zero, size: hero))
        XCTAssertFalse(path.contains(CGPoint(x: hero.width - 40, y: hero.height - 20)), "Ecke ausgespart")
        XCTAssertTrue(path.contains(CGPoint(x: hero.width / 2, y: hero.height - 20)))
        XCTAssertTrue(path.contains(CGPoint(x: hero.width - 40, y: hero.height - 90)))
        XCTAssertTrue(PhotoCornerShape(outer: 32, inner: 24).path(in: CGRect(origin: .zero, size: hero))
            .contains(CGPoint(x: hero.width - 40, y: hero.height - 20)))
    }

    // MARK: Schwache Fotos

    func testBrighteningIsGentleAndOnlyForDarkPhotos() {
        XCTAssertEqual(PhotoLook.exposure(luma: Array(repeating: 0.6, count: 100)), 0)
        let dark = PhotoLook.exposure(luma: Array(repeating: 0.2, count: 100))
        XCTAssertGreaterThan(dark, 0.2)
        XCTAssertLessThanOrEqual(dark, 0.55)
        // Helle Stellen reißen nicht aus: dunkles Bild mit hellem Fenster wird kaum heller.
        let window = Array(repeating: 0.15, count: 80) + Array(repeating: 0.95, count: 20)
        XCTAssertLessThan(PhotoLook.exposure(luma: window), 0.1)
    }

    func testWeakPhotosAreNamed() {
        XCTAssertEqual(PhotoWeakness.of(meanLuma: 0.1, issue: nil), .dark)
        XCTAssertEqual(PhotoWeakness.of(meanLuma: 0.5, issue: .tooBlurry), .blurry)
        XCTAssertNil(PhotoWeakness.of(meanLuma: 0.5, issue: nil))
    }

    /// Einmal der echte Weg mit einem gezeichneten Foto: Karte findet die Ware, das Original bleibt unberührt.
    func testLookFromPhotoData() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: CGSize(width: 600, height: 600), format: format).image { canvas in
            UIColor(white: 0.9, alpha: 1).setFill()
            canvas.fill(CGRect(x: 0, y: 0, width: 600, height: 600))
            UIColor(red: 0.1, green: 0.3, blue: 0.2, alpha: 1).setFill()
            canvas.fill(CGRect(x: 60, y: 60, width: 240, height: 240))
        }
        let data = try XCTUnwrap(image.jpegData(compressionQuality: 0.9))
        let look = try XCTUnwrap(PhotoLook.make(data, points: 200))
        XCTAssertGreaterThan(look.map.wareShare(in: CGRect(x: 0.15, y: 0.15, width: 0.3, height: 0.3)), 0.9, "Ware oben links")
        XCTAssertLessThan(look.map.wareShare(in: CGRect(x: 0.6, y: 0.6, width: 0.4, height: 0.4)), 0.1, "unten rechts frei")
        XCTAssertNil(look.weakness)
    }
}
