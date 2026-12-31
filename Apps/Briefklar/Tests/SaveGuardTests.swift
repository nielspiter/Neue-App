import SwiftData
import XCTest
import PhotoCore
@testable import Briefklar

/// Voller Speicher: Nichts sieht gesichert oder gelöscht aus, was es nicht ist.
@MainActor
final class SaveGuardTests: XCTestCase {
    private var box: ModelContainer!
    private var context: ModelContext { box.mainContext }
    private let full: SaveAction.Save = { _ in throw CocoaError(.fileWriteOutOfSpace) }

    override func setUp() async throws {
        box = try ModelContainer(for: LetterCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        context.autosaveEnabled = false
    }

    override func tearDown() async throws { box = nil }

    private func savedLetter() throws -> LetterCase {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoLetter", withExtension: "json"))
        let analysis = try JSONDecoder().decode(LetterAnalysis.self, from: Data(contentsOf: url))
        let item = LetterCase(analysis: analysis, pages: [])
        context.insert(item)
        try context.save()
        return item
    }

    private var count: Int { (try? context.fetchCount(FetchDescriptor<LetterCase>())) ?? -1 }

    func testFailedSavingIsToldAndKeepsTheInput() throws {
        let item = try savedLetter()
        var told: [SaveAction.Problem] = []
        let keep = SaveAction(report: { told.append($0) })
        item.notes = "Am 3.12. angerufen"
        XCTAssertFalse(keep(context, save: full))
        XCTAssertEqual(told, [.change])
        XCTAssertEqual(item.notes, "Am 3.12. angerufen", "Das Getippte bleibt für den nächsten Versuch")
        XCTAssertTrue(keep(context))
        XCTAssertEqual(told, [.change])
        let fresh = ModelContext(box)
        XCTAssertEqual(try fresh.fetch(FetchDescriptor<LetterCase>()).first?.notes, "Am 3.12. angerufen")
    }

    func testFailedDeletionKeepsTheLetter() throws {
        let item = try savedLetter()
        var saves = 0
        // Das erste Sichern (noch Offenes) gelingt, das Löschen danach nicht.
        let removed = SaveAction.remove([item], from: context) { context in
            saves += 1
            if saves == 2 { throw CocoaError(.fileWriteOutOfSpace) }
            try context.save()
        }
        XCTAssertFalse(removed)
        XCTAssertEqual(count, 1)
    }

    func testDeletionNeverRollsBackUnsavedNotes() throws {
        let item = try savedLetter()
        item.notes = "noch nicht gesichert"
        XCTAssertFalse(SaveAction.remove([item], from: context, save: full))
        XCTAssertEqual(count, 1)
        XCTAssertEqual(item.notes, "noch nicht gesichert")
        XCTAssertTrue(SaveAction.remove([item], from: context))
        XCTAssertEqual(count, 0)
    }

    func testFailedDeleteAllKeepsTheRest() throws {
        _ = try savedLetter()
        let defaults = UserDefaults.standard
        defaults.set("Erika Beispiel", forKey: SenderProfile.nameKey)
        defer { defaults.removeObject(forKey: SenderProfile.nameKey) }
        XCTAssertFalse(AllData.delete(in: context, save: full))
        XCTAssertEqual(count, 1)
        XCTAssertEqual(defaults.string(forKey: SenderProfile.nameKey), "Erika Beispiel")
        XCTAssertTrue(AllData.delete(in: context))
        XCTAssertEqual(count, 0)
        XCTAssertNil(defaults.string(forKey: SenderProfile.nameKey))
    }

    func testTextsExistInEveryLanguage() {
        for language in AppLang.options.map(\.id) {
            let bundle = BundleCache.shared.bundle(for: language)
            for key in ["save.failed", "delete.failed", "delete.failed.body"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: nil, table: nil), key, "\(language) \(key)")
            }
        }
    }
}
