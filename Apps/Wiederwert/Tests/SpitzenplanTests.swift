import XCTest
import SwiftData
import PhotoCore
@testable import Wiederwert

/// Spitzenplan 30.12.2026: je behobenem Fehler ein Test.
@MainActor
final class SpitzenplanTests: XCTestCase {
    private let suite = "SpitzenplanTests"
    private struct DiskFull: Error {}

    override func setUp() async throws {
        UserDefaults.standard.removePersistentDomain(forName: suite)
    }

    override func tearDown() async throws {
        UserDefaults.standard.removePersistentDomain(forName: suite)
        UserDefaults.standard.removeObject(forKey: AppLanguage.key)
        AppRecipe.speak("")
        SaveState.shared.note(failed: false)
        SaveState.shared.note(queueFailed: false)
    }

    /// Eintrag nur in unserem Bereich, ohne die Sprachen des iPhones.
    private var ownLanguages: [String]? {
        UserDefaults.standard.persistentDomain(forName: suite)?["AppleLanguages"] as? [String]
    }

    private func sources() throws -> [(name: String, text: String)] {
        let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources")
        let files = try XCTUnwrap(FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil))
        var result: [(name: String, text: String)] = []
        for case let url as URL in files where url.pathExtension == "swift" {
            result.append((name: url.lastPathComponent, text: try String(contentsOf: url, encoding: .utf8)))
        }
        XCTAssertGreaterThan(result.count, 50)
        return result
    }

    // MARK: Sichern

    /// Speicher voll: Die App merkt sich, dass etwas nicht gesichert ist, bis es klappt; das Teil bleibt da.
    func testFailedSaveIsShownUntilItWorks() throws {
        let container = try ModelContainer(for: ClosetItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        context.insert(ClosetItem(restoringID: UUID()))
        let failed = context.keep(by: { _ in throw DiskFull() })
        XCTAssertFalse(failed)
        XCTAssertTrue(SaveState.shared.failed)
        XCTAssertTrue(context.hasChanges, "Nichts verworfen: Der nächste Versuch nimmt es mit.")
        XCTAssertTrue(context.keep())
        XCTAssertFalse(SaveState.shared.failed)
        XCTAssertEqual(try ModelContext(container).fetchCount(FetchDescriptor<ClosetItem>()), 1)
    }

    /// „Fotos sortieren“: Lässt sich die Warteschlange nicht schreiben, meldet sie es. Eine beschädigte Datei wird beiseitegelegt.
    func testPhotoQueueTellsAndKeepsADamagedFile() async throws {
        let base = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: base) }
        let list = [PhotoStack.Entry(id: UUID(), photos: [Data([1])], uncertain: false)]
        // Statt des Ordners liegt eine Datei da: Schreiben geht nicht.
        try Data([0]).write(to: base)
        XCTAssertFalse(PhotoStackStore.save(list, base: base))
        let inBackground = await PhotoStackStore.saveInBackground(list, base: base)
        XCTAssertFalse(inBackground)
        try FileManager.default.removeItem(at: base)

        try FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        let damaged = Data("kaputt".utf8)
        try damaged.write(to: PhotoStackStore.url(base: base))
        XCTAssertEqual(PhotoStackStore.load(base: base), [])
        XCTAssertTrue(PhotoStackStore.save(list, base: base))
        XCTAssertEqual(PhotoStackStore.load(base: base), list)
        XCTAssertEqual(try Data(contentsOf: PhotoStackStore.damagedURL(base: base)), damaged)

        SaveState.shared.note(queueFailed: true)
        let before = SaveState.shared.queueAttempt
        SaveState.shared.retryQueue()
        XCTAssertEqual(SaveState.shared.queueAttempt, before + 1)
    }

    /// Kein stilles Sichern mehr, außer in den Bildfolgen für Entwickler.
    func testNoSilentSave() throws {
        let allowed: Set<String> = ["TaskScreenshots.swift", "QAReset.swift"]
        for file in try sources() where !allowed.contains(file.name) {
            XCTAssertFalse(file.text.contains("try? context.save()"), file.name)
        }
    }

    // MARK: Kalender

    /// iPhone mit islamischem Kalender (Region Saudi-Arabien): Monate, Fristen und Datumstexte zählen trotzdem gregorianisch.
    func testDatesAreAlwaysGregorian() throws {
        XCTAssertEqual(Calendar.app.identifier, .gregorian)
        for file in try sources() {
            XCTAssertFalse(file.text.contains("Calendar.current"), file.name)
            XCTAssertFalse(file.text.contains("calendar: Calendar = .current"), file.name)
            XCTAssertFalse(file.text.contains(".formatted(.dateTime"), file.name)
        }
    }

    func testDateTextFollowsChosenLanguage() throws {
        let day = try XCTUnwrap(Calendar.app.date(from: DateComponents(year: 2026, month: 12, day: 30, hour: 12)))
        UserDefaults.standard.set("de", forKey: AppLanguage.key)
        XCTAssertEqual(day.local(.dateTime.month(.wide)), "Dezember")
        UserDefaults.standard.set("fr", forKey: AppLanguage.key)
        XCTAssertEqual(day.local(.dateTime.month(.wide)), "décembre")
    }

    // MARK: Sprache

    /// Die Wahl gilt ab dem nächsten Start auch für iOS und für die Sprache, in der die KI schreibt.
    func testChosenLanguageReachesTheSystem() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.set("fr", forKey: AppLanguage.key)
        AppLanguage.applyToSystem(defaults)
        XCTAssertEqual(ownLanguages, ["fr"])
        defaults.set("", forKey: AppLanguage.key)
        AppLanguage.applyToSystem(defaults)
        XCTAssertNil(ownLanguages, "„Wie das iPhone“ nimmt den Eintrag zurück.")
    }

    /// In den iPhone-Einstellungen gewählte Sprache bleibt.
    func testLanguageFromIPhoneSettingsStays() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.set(["es"], forKey: "AppleLanguages")
        AppLanguage.applyToSystem(defaults)
        DataReset.clearStored(defaults)
        XCTAssertEqual(ownLanguages, ["es"])
    }

    func testDeletingAllDataForgetsOwnLanguageEntry() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.set("pl", forKey: AppLanguage.key)
        AppLanguage.applyToSystem(defaults)
        DataReset.clearStored(defaults)
        XCTAssertNil(ownLanguages)
    }

    /// Kamera, Zustimmung und Bezahlseite sprechen sofort die gewählte Sprache, nicht erst nach dem Neustart.
    func testCoreSpeaksChosenLanguageAtOnce() {
        UserDefaults.standard.set("de", forKey: AppLanguage.key)
        AppRecipe.speak("de")
        XCTAssertEqual(CoreText.current("common.close"), "Schließen")
        let german = AppRecipe.paywall.headline
        let retry = CoreText.current("common.retry")
        UserDefaults.standard.set("fr", forKey: AppLanguage.key)
        AppRecipe.speak("fr")
        XCTAssertEqual(CoreText.current("common.close"), "Fermer")
        XCTAssertNotEqual(AppRecipe.paywall.headline, german)
        XCTAssertNotEqual(CoreText.current("common.retry"), retry, "eigener Wortlaut geht mit")
    }

    // MARK: Bezahlseite

    /// Ohne Verbindung darf nicht „kein Abo gefunden“ stehen.
    func testRestoreSaysOnlyWhatIsKnown() {
        XCTAssertNil(Bezahlseite.restoreNote(.restored))
        XCTAssertNil(Bezahlseite.restoreNote(.cancelled))
        XCTAssertEqual(Bezahlseite.restoreNote(.notFound)?.text, T("pay.restore.none.message"))
        let offline = Bezahlseite.restoreNote(.unreachable)
        XCTAssertNotNil(offline)
        XCTAssertNotEqual(offline?.title, T("pay.restore.none.title"))
        XCTAssertNotEqual(offline?.text, T("pay.restore.none.message"))
    }

    /// Nach „Alle Daten löschen“ beginnt der Fragebogen leer: Er liest den gespeicherten Stand, nicht den beim Start gemerkten.
    func testQuestionnaireStartsFromStoredAnswers() throws {
        let page = try XCTUnwrap(try sources().first { $0.name == "Bezahlseite.swift" })
        XCTAssertTrue(page.text.contains("initial: OnboardingStore.load()"))
    }

    // MARK: Warten

    /// Die Warteseite ist hell oder dunkel wie die App: feste weiße Schrift wäre hell nicht zu lesen.
    func testBuildUpHasNoFixedWhite() throws {
        let card = try XCTUnwrap(try sources().first { $0.name == "ListingBuildUp.swift" })
        XCTAssertFalse(card.text.contains(".white"))
    }
}
