import XCTest
import UIKit
@testable import Wiederwert

/// Paket WW-0074: Karte „Bei den Börsen einstellen“ auf der Ergebnisseite. Reine Regeln, ohne Uhr und ohne Mediathek.
@MainActor
final class WW0074BoerseKarteErgebnisTests: XCTestCase {
    private func image(_ side: CGFloat) -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: side, height: side)).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: side, height: side))
        }
    }

    func testKarteNurMitNeuerOberflaecheUndGespeichertemTeil() {
        XCTAssertTrue(BoerseResultCard.shows(surfaceOn: true, usable: true, saved: true, stage: .valued))
        XCTAssertFalse(BoerseResultCard.shows(surfaceOn: false, usable: true, saved: true, stage: .valued), "alte Oberfläche unverändert")
        XCTAssertFalse(BoerseResultCard.shows(surfaceOn: true, usable: true, saved: false, stage: nil), "noch nicht gespeichert")
        XCTAssertFalse(BoerseResultCard.shows(surfaceOn: true, usable: true, saved: true, stage: nil))
        XCTAssertFalse(BoerseResultCard.shows(surfaceOn: true, usable: false, saved: true, stage: .valued), "nicht erkannt")
    }

    func testKarteNichtBeiVerkauftemTeil() {
        XCTAssertTrue(BoerseResultCard.shows(surfaceOn: true, usable: true, saved: true, stage: .listed))
        XCTAssertFalse(BoerseResultCard.shows(surfaceOn: true, usable: true, saved: true, stage: .sold))
    }

    func testWeitereFotosOhneHauptfoto() {
        let all = [image(10), image(12), image(14)]
        let more = BoerseResultCard.extraPhotos(from: all, surfaceOn: true)
        XCTAssertEqual(more.count, 2, "das Hauptfoto liegt schon als Übergabefoto vorn")
        XCTAssertEqual(more, BoersePhotoHook.moreData(from: all))
    }

    func testEinFotoOderLeerGibtKeineWeiteren() {
        XCTAssertTrue(BoerseResultCard.extraPhotos(from: [image(10)], surfaceOn: true).isEmpty)
        XCTAssertTrue(BoerseResultCard.extraPhotos(from: [], surfaceOn: true).isEmpty)
    }

    func testAlteOberflaecheLegtKeineWeiterenFotosBereit() {
        XCTAssertTrue(BoerseResultCard.extraPhotos(from: [image(10), image(12)], surfaceOn: false).isEmpty)
    }
}
