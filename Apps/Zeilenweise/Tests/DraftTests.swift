import PhotoCore
import SwiftData
import XCTest
@testable import Zeilenweise

/// Funde der Prüfung vom 28.12.2026 (Q4, Q7, Q9, K4, K6): Nichts geht verloren, nichts Fremdes erscheint, nichts bleibt heimlich liegen.
@MainActor
final class DraftTests: XCTestCase {
    private let folder = FileManager.default.temporaryDirectory.appendingPathComponent("entwurf-\(UUID().uuidString)", isDirectory: true)

    private func demo() throws -> HandwritingReading {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoReading", withExtension: "json"))
        return try JSONDecoder().decode(HandwritingReading.self, from: Data(contentsOf: url))
    }

    private var photo: UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 60, height: 80)).image { context in UIColor.white.setFill(); context.fill(CGRect(x: 0, y: 0, width: 60, height: 80)) }
    }

    // MARK: Q9 – Entwurf

    func testDraftSurvivesARestartWithAllChanges() async throws {
        defer { DraftStore.clear(in: folder) }
        let reading = try demo()
        let line = reading.lines[7]
        XCTAssertNil(DraftStore.load(in: folder))
        await DraftStore.begin(reading: reading, language: "en", images: [photo, photo], in: folder)
        var page = PageText(reading, baseLanguage: "en")
        page.choose("Meister", line: line, word: line.uncertainWords[0])
        page.correct(reading.lines[0], original: "Liebster Wilhelm", modern: "Liebster Wilhelm", translation: "Dearest Wilhelm", language: "en")
        DraftStore.update(page.edits, in: folder)
        // „Neustart“: nur, was auf dem iPhone liegt.
        let found = try XCTUnwrap(DraftStore.load(in: folder))
        XCTAssertEqual(found.edits, page.edits)
        XCTAssertEqual(found.language, "en")
        XCTAssertEqual(found.pages.count, 2)
        XCTAssertNotNil(found.pages.first.flatMap(UIImage.init(data:)))
        let again = PageText(found.reading, edits: found.edits, baseLanguage: found.language)
        XCTAssertEqual(again.reading.lines.map(again.modern), reading.lines.map(page.modern))
        XCTAssertEqual(again.line(line, language: "en"), page.line(line, language: "en"))
        XCTAssertTrue(again.openWords(line).isEmpty)
        XCTAssertEqual(again.reading.fingerprint, reading.fingerprint, "Zählt nicht noch einmal")
    }

    func testDraftDisappearsWhenItIsNoLongerNeeded() async throws {
        await DraftStore.begin(reading: try demo(), language: "en", images: [], in: folder)
        XCTAssertNotNil(DraftStore.load(in: folder))
        DraftStore.clear(in: folder)
        XCTAssertNil(DraftStore.load(in: folder))
        DraftStore.update(PageEdits(), in: folder)
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.path), "Ohne Entwurf entsteht auch durch Ändern keiner")
    }

    func testDeletingAllDataRemovesTheDraft() async throws {
        let container = try ModelContainer(for: SavedDocument.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let name = "zeilenweise.test.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        await DraftStore.begin(reading: try demo(), language: "en", images: [])
        XCTAssertNotNil(DraftStore.load())
        AppData.deleteAll(context: container.mainContext, badges: BadgeStore(badges: AppRecipe.badges), defaults: defaults)
        XCTAssertNil(DraftStore.load())
    }

    /// R3: Kann das iPhone den Entwurf nicht sichern, sagt es das der Ansicht. Ein fehlendes Foto wird beim Weiterlesen genannt.
    func testFailedDraftIsReported() async throws {
        defer { DraftStore.clear(in: folder) }
        // Wo der Ordner hin soll, liegt schon eine Datei: Sichern ist unmöglich.
        try Data("x".utf8).write(to: folder)
        let blocked = folder.appendingPathComponent("entwurf", isDirectory: true)
        let failed = await DraftStore.begin(reading: try demo(), language: "en", images: [photo], in: blocked)
        XCTAssertFalse(failed)
        try FileManager.default.removeItem(at: folder)
        let done = await DraftStore.begin(reading: try demo(), language: "en", images: [photo, photo], in: folder)
        XCTAssertTrue(done)
        XCTAssertTrue(DraftStore.update(PageEdits(), in: folder))
        XCTAssertEqual(DraftStore.load(in: folder)?.missing, 0)
        try FileManager.default.removeItem(at: folder.appendingPathComponent("foto-2.jpg"))
        XCTAssertEqual(DraftStore.load(in: folder)?.missing, 1)
        for key in ["draft.failed.title", "draft.failed.text", "draft.missing"] { XCTAssertNotEqual(T(key), key) }
    }

    /// Eine Seite löschen: Eintrag, zwischengespeicherte Lesung und nachträgliche Übersetzungen gehen, andere Seiten bleiben.
    func testDeletingAPageTakesEverythingWithIt() throws {
        defer { DraftStore.clear(in: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let container = try ModelContainer(for: SavedDocument.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let reading = try demo(), other = try XCTUnwrap(Samples.reading("aarau"))
        func store(_ name: String, _ body: Data) throws -> URL {
            let url = folder.appendingPathComponent(name + ".json")
            try (Data(#"{"result":"#.utf8) + body + Data("}".utf8)).write(to: url)
            return url
        }
        let own = try store("a", JSONEncoder().encode(reading)), stays = try store("b", JSONEncoder().encode(other))
        let translation = try store("c", Data(#"{"lines":[{"key":"z1","translation":"Dear Wilhelm"}]}"#.utf8))
        try Data("x".utf8).write(to: XCTUnwrap(ExportFolder.file(named: "rest.pdf")))
        let page = SavedDocument(reading: reading, pages: [], targetLanguage: "en"), second = SavedDocument(reading: other, pages: [], targetLanguage: "en")
        context.insert(page); context.insert(second)
        try context.save()
        page.remove(from: context, answers: folder)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<SavedDocument>()), 1)
        for url in [own, translation, ExportFolder.url] { XCTAssertFalse(FileManager.default.fileExists(atPath: url.path), url.lastPathComponent) }
        XCTAssertTrue(FileManager.default.fileExists(atPath: stays.path))
    }

    func testRotateButtonIsSwitchedOn() { XCTAssertTrue(AppRecipe.scanConfig().offersRotation) }

    // MARK: K6 – Ablegen scheitert

    func testFailedSavingKeepsTheDraftAndLeavesNoHalfPage() async throws {
        struct Full: Error {}
        defer { DraftStore.clear() }
        let container = try ModelContainer(for: SavedDocument.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let reading = try demo()
        await DraftStore.begin(reading: reading, language: "en", images: [])
        XCTAssertFalse(SavedDocument(reading: reading, pages: [], targetLanguage: "en").file(in: context) { _ in throw Full() })
        XCTAssertNotNil(DraftStore.load())
        try context.save()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<SavedDocument>()), 0)
        XCTAssertTrue(SavedDocument(reading: reading, pages: [], targetLanguage: "en").file(in: context))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<SavedDocument>()), 1)
        XCTAssertNil(DraftStore.load(), "In der Mappe: kein Entwurf mehr")
    }

    // MARK: K4 – gelöschte Seite

    func testDeletedPageLeavesNoCachedAnswer() throws {
        defer { DraftStore.clear(in: folder) }
        let manager = FileManager.default
        try manager.createDirectory(at: folder, withIntermediateDirectories: true)
        func answer(_ name: String, _ reading: HandwritingReading, age: TimeInterval = 0) throws -> URL {
            let url = folder.appendingPathComponent(name + ".json")
            try (Data(#"{"result":"#.utf8) + JSONEncoder().encode(reading) + Data("}".utf8)).write(to: url)
            try manager.setAttributes([.modificationDate: Date.now.addingTimeInterval(-age)], ofItemAtPath: url.path)
            return url
        }
        let reading = try demo()
        let own = try answer("a", reading), other = try answer("b", XCTUnwrap(Samples.reading("aarau")))
        let expired = try answer("c", XCTUnwrap(Samples.reading("humboldt")), age: AnswerCache.maxAge + 60)
        // So, wie die Mappe die Lesung wieder herausgibt.
        let saved = SavedDocument(reading: reading, pages: [], targetLanguage: "en").reading
        AnswerCache.remove(saved, in: folder)
        XCTAssertFalse(manager.fileExists(atPath: own.path))
        XCTAssertFalse(manager.fileExists(atPath: expired.path))
        XCTAssertTrue(manager.fileExists(atPath: other.path), "Andere Seiten bleiben")
    }

    // MARK: Q4, Q7 – was zählt und was erscheint

    func testUnreadablePageDoesNotCountAndSaysSo() throws {
        let gaps = try JSONDecoder().decode(HandwritingReading.self, from: Data(#"{"lines":[{"page":1,"line":1,"original":"[...]","modern":"[...]","legibility":"illegible"}],"note":"x"}"#.utf8))
        XCTAssertFalse(AppRecipe.counts(gaps, isDemo: false))
        XCTAssertEqual(AppRecipe.rejection(of: gaps)?.title, T("result.unreadable.title"))
        let nothing = try JSONDecoder().decode(HandwritingReading.self, from: Data("{}".utf8))
        XCTAssertEqual(AppRecipe.rejection(of: nothing)?.title, T("result.none.title"))
        XCTAssertTrue(AppRecipe.counts(try demo(), isDemo: false))
        XCTAssertNil(AppRecipe.rejection(of: try demo()))
    }

    /// Ohne Adresse der Auswertung: ein ehrlicher Fehler, kein Beispiel.
    func testWithoutAnAddressNoSampleAppearsAsTheResult() async throws {
        XCTAssertNil(ZeilenweiseApp.demoResult(isShot: false))
        XCTAssertNotNil(ZeilenweiseApp.demoResult(isShot: true))
        let client = AnalysisClient(appID: AppRecipe.appID, proxy: ProxyConfig(baseURL: nil, sharedSecret: ""), demoResult: ZeilenweiseApp.demoResult(isShot: false))
        XCTAssertFalse(client.isDemo)
        do {
            _ = try await client.analyze(HandwritingReading.self, imageJPEG: Data([1]))
            XCTFail("Es darf kein Ergebnis geben")
        } catch {
            XCTAssertEqual(error as? AnalysisError, .notConfigured)
        }
        XCTAssertEqual(CoreWording.texts(for: AppLang.effective)["error.notConfigured"], T("core.error.notConfigured"))
    }
}
