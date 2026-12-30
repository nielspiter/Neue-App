import XCTest
import UIKit
@testable import Wortfang

/// Spitzenplan 30.12.2026: gregorianische Daten, stiller Speicherfehler beim Foto, Rückgängig nach dem Wischen.
final class SpitzenplanTests: XCTestCase {
    private func ordner() -> URL { FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString) }

    private func wort(_ lemma: String) -> WordCard {
        WordCard(language: "it", lemma: lemma, article: "il", plural: "", example: "", exampleTranslation: "",
                 translation: lemma + " de", confidence: "high", needsReview: false, due: Date())
    }

    func testDateStaysGregorianOnDeviceWithIslamicCalendar() {
        let tag = Date(timeIntervalSince1970: 1_797_000_000)
        let saudi = Locale(identifier: "en_SA@calendar=islamic-umalqura")
        XCTAssertTrue(tag.local(.dateTime.year(), locale: saudi).contains("2026"))
    }

    func testPhotoThatCannotBeWrittenIsReported() throws {
        let folder = ordner()
        let store = WortSpeicher(folder: folder)
        // Eine Datei dort, wo der Foto-Ordner hingehört: Das Foto lässt sich nicht schreiben, die Wörter schon.
        try Data("x".utf8).write(to: folder.appendingPathComponent("Fotos"))
        let bild = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        }
        let szene = store.addScene(title: "Küche", language: "it", words: [wort("piatto")], image: bild)
        XCTAssertNil(szene.photoFile)
        XCTAssertTrue(store.speicherfehler)
    }

    func testSwipedWordComesBackToItsPlace() throws {
        let folder = ordner()
        let store = WortSpeicher(folder: folder)
        let szene = store.addScene(title: "Küche", language: "it", words: [wort("piatto"), wort("uovo"), wort("libro")], image: nil)
        let mitte = try XCTUnwrap(store.scene(id: szene.id)?.words[1])
        let weg = try XCTUnwrap(store.loescheMitRueckweg(mitte.id))
        XCTAssertEqual(store.scene(id: szene.id)?.words.map(\.lemma), ["piatto", "libro"])
        store.holeZurueck(weg)
        store.holeZurueck(weg)
        XCTAssertEqual(WortSpeicher(folder: folder).scene(id: szene.id)?.words.map(\.lemma), ["piatto", "uovo", "libro"])
    }
}
