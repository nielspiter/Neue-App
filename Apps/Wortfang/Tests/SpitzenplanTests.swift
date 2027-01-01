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
        // Wieder Platz: Bei der Rückkehr in die App kommt das Foto doch noch dazu.
        try FileManager.default.removeItem(at: folder.appendingPathComponent("Fotos"))
        store.nachholen()
        XCTAssertFalse(store.speicherfehler)
        XCTAssertNotNil(WortSpeicher(folder: folder).scene(id: szene.id)?.photoFile)
    }

    /// Nicht gesicherte Wörter kommen bei der Rückkehr in die App nach, auch wenn der Hinweis schon weggetippt ist.
    func testUnsavedWordsAreSavedOnReturn() throws {
        let folder = ordner()
        defer {
            try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: folder.path)
            try? FileManager.default.removeItem(at: folder)
        }
        let store = WortSpeicher(folder: folder)
        try FileManager.default.setAttributes([.posixPermissions: 0o555], ofItemAtPath: folder.path)
        let szene = store.addScene(title: "Küche", language: "it", words: [wort("piatto")], image: nil)
        XCTAssertTrue(store.speicherfehler)
        store.hinweisGelesen()
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: folder.path)
        store.nachholen()
        XCTAssertFalse(store.speicherfehler)
        XCTAssertNotNil(WortSpeicher(folder: folder).scene(id: szene.id))
    }

    /// Lässt sich das Löschen einer Szene nicht sichern, bleibt ihr Foto liegen.
    func testPhotoStaysWhenDeletingCannotBeSaved() throws {
        let folder = ordner()
        defer {
            try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: folder.path)
            try? FileManager.default.removeItem(at: folder)
        }
        let store = WortSpeicher(folder: folder)
        let bild = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { $0.fill(CGRect(x: 0, y: 0, width: 8, height: 8)) }
        let szene = store.addScene(title: "Küche", language: "it", words: [wort("piatto")], image: bild)
        let foto = folder.appendingPathComponent("Fotos").appendingPathComponent(try XCTUnwrap(szene.photoFile))
        try FileManager.default.setAttributes([.posixPermissions: 0o555], ofItemAtPath: folder.path)
        store.deleteScene(szene.id)
        XCTAssertTrue(store.speicherfehler)
        XCTAssertTrue(FileManager.default.fileExists(atPath: foto.path))
        XCTAssertNotNil(WortSpeicher(folder: folder).scene(id: szene.id))
        // Wieder Platz: Mit dem nachgeholten Sichern geht auch das Foto.
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: folder.path)
        store.nachholen()
        XCTAssertNil(WortSpeicher(folder: folder).scene(id: szene.id))
        XCTAssertFalse(FileManager.default.fileExists(atPath: foto.path))
    }

    /// Gesperrte Datei: Eine Änderung überschreibt nichts und gilt nicht als gesichert.
    func testLockedFileIsNeverOverwritten() throws {
        let folder = ordner()
        let datei = folder.appendingPathComponent("wortfang.json").path
        defer { try? FileManager.default.removeItem(at: folder) }
        let szene = WortSpeicher(folder: folder).addScene(title: "Küche", language: "it", words: [wort("piatto")], image: nil)
        try FileManager.default.setAttributes([.posixPermissions: 0o000], ofItemAtPath: datei)
        let store = WortSpeicher(folder: folder)
        store.addScene(title: "Bad", language: "it", words: [wort("sapone")], image: nil)
        XCTAssertTrue(store.speicherfehler)
        try FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: datei)
        XCTAssertNotNil(WortSpeicher(folder: folder).scene(id: szene.id))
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

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    @MainActor
    func testNoBlockIsCutAboveTheFixedButton() {
        let cut = WholeBlocks.tops([400, 60, 60, 80], viewport: 500)
        XCTAssertEqual(cut.tops, [0, 400, 500, 560])
        XCTAssertEqual(cut.total, 640)
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "Passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "Höher als der Ausschnitt")
        XCTAssertEqual(WholeBlocks.tops([300, 400], viewport: .infinity).tops, [0, 300])
    }
}
