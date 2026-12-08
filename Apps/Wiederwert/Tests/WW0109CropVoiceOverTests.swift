import XCTest
@testable import Wiederwert

/// WW-0109: Zuschnitt ohne Ziehen bedienbar (VoiceOver): größer/kleiner, verschieben, Ecken benannt. Reine Regeln.
final class WW0109CropVoiceOverTests: XCTestCase {
    private let accuracy: CGFloat = 0.0001

    func testVerschiebenHaeltAmRand() {
        let r = CGRect(x: 0.2, y: 0.2, width: 0.5, height: 0.5)
        XCTAssertEqual(PhotoCrop.nudged(r, .right).minX, 0.25, accuracy: accuracy)
        XCTAssertEqual(PhotoCrop.nudged(r, .up).minY, 0.15, accuracy: accuracy)
        let edge = CGRect(x: 0, y: 0, width: 0.5, height: 0.5)
        XCTAssertEqual(PhotoCrop.nudged(edge, .left), edge, "der Bildrand hält auf")
        XCTAssertEqual(PhotoCrop.nudged(r, .down).size, r.size, "Größe bleibt")
    }

    func testGroesserKleinerMitteUndFormatBleiben() {
        let square = CGRect(x: 0.3, y: 0.3, width: 0.4, height: 0.4)
        let bigger = PhotoCrop.scaled(square, grow: true)
        XCTAssertGreaterThan(bigger.width, square.width)
        XCTAssertEqual(bigger.width / bigger.height, 1, accuracy: accuracy, "Seitenverhältnis bleibt")
        XCTAssertEqual(bigger.midX, square.midX, accuracy: accuracy)
        let smaller = PhotoCrop.scaled(square, grow: false)
        XCTAssertLessThan(smaller.width, square.width)
        XCTAssertEqual(smaller.midY, square.midY, accuracy: accuracy)
    }

    func testGrenzen() {
        var r = CGRect(x: 0.3, y: 0.3, width: 0.4, height: 0.2)
        for _ in 0..<40 { r = PhotoCrop.scaled(r, grow: false) }
        XCTAssertGreaterThanOrEqual(min(r.width, r.height), PhotoCrop.minSide - accuracy, "nie kleiner als die Mindestgröße")
        XCTAssertEqual(r.width / r.height, 2, accuracy: 0.001)
        for _ in 0..<40 { r = PhotoCrop.scaled(r, grow: true) }
        XCTAssertLessThanOrEqual(max(r.width, r.height), 1 + accuracy, "nie größer als das Bild")
        XCTAssertGreaterThanOrEqual(r.minX, -accuracy)
        XCTAssertLessThanOrEqual(r.maxX, 1 + accuracy)
    }

    func testEckenUndWertBenannt() {
        let names = Set(PhotoCrop.Corner.allCases.map { T(PhotoCrop.cornerKey($0)) })
        XCTAssertEqual(names.count, 4, "vier verschiedene Namen")
        let value = PhotoCrop.percentText(CGRect(x: 0, y: 0, width: 0.8, height: 0.6))
        XCTAssertTrue(value.contains("80") && value.contains("60"), value)
        XCTAssertFalse(value.contains("%%"))
    }

    func testTexteZweisprachig() throws {
        let keys = ["crop.area.value", "crop.area.hint", "crop.move.up", "crop.move.down", "crop.move.left", "crop.move.right",
                    "crop.reset.area"] + PhotoCrop.Corner.allCases.map(PhotoCrop.cornerKey)
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in keys {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
