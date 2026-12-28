import XCTest
@testable import PhotoCore
@testable import Briefklar

/// Punkte der Nachprüfung vom 28.12.2026, die den Kern benutzen: Dienst ohne Adresse, Schwärzen, Datenblatt, Zwischenspeicher.
@MainActor
final class NachpruefungKernTests: XCTestCase {
    private func emptyDefaults() throws -> UserDefaults {
        let name = "nachpruefung.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        addTeardownBlock { defaults.removePersistentDomain(forName: name) }
        return defaults
    }

    // MARK: N3 Ohne Adresse des Dienstes nie der Beispielbrief

    func testWithoutServiceNoExampleIsShownAsOwnResult() throws {
        let defaults = try emptyDefaults()
        XCTAssertNil(AppRecipe.demoResult(defaults: defaults))
        var config = AppRecipe.config
        config.proxy = ProxyConfig(baseURL: nil, sharedSecret: "")
        let core = AppRecipe.makeCore(defaults: defaults, config: config)
        XCTAssertFalse(core.analysis.isDemo)
        XCTAssertFalse(AppRecipe.canExplain(core), "die Meldung kommt vor der Kamera, nichts wird gezählt")
        config.proxy = ProxyConfig(baseURL: URL(string: "https://example.com"), sharedSecret: "")
        XCTAssertTrue(AppRecipe.canExplain(AppRecipe.makeCore(defaults: defaults, config: config)))
        // Nur die automatischen Bildschirmfotos bekommen das Beispiel.
        defaults.set(true, forKey: "shotScan")
        XCTAssertNotNil(AppRecipe.demoResult(defaults: defaults))
    }

    // MARK: N8 Versicherungsnummern

    func testInsuranceNumbersAreCovered() {
        let config = RedactionConfig(keywords: AppRecipe.redactedWords, searchedTopShare: 1, hint: "")
        let box = CGRect(x: 0.1, y: 0.2, width: 0.5, height: 0.02)
        for line in ["Versicherungsnummer 65 170839 J 003", "Versicherungs-Nr.: 65 170839 J 003", "Vers.-Nr. 65170839J003", "VSNR 65170839J003",
                     "KV-Nr. A123456789", "KVNR: A123456789", "Krankenversichertennummer A123456789", "SV-Nr. 1234 010180", "SVNR 1234 010180",
                     "AHV-Nr. 756.1234.5678.97", "AHV Nr. 756.1234.5678.97", "Versicherten-Nr. A123456789", "geboren am 1.1.1980", "Geburtsdatum: 1.1.1980",
                     "Date de naissance 1.1.1980", "Sozialversicherungsnummer 1234 010180", "Rentenversicherungsnummer 65 170839 J 003"] {
            XCTAssertEqual(Redaction.rects(from: [(line, box)], config: config).count, 1, line)
        }
        for line in ["Aktenzeichen 123/456/7890", "Kundennummer 4711", "IBAN DE89 3704 0044 0532 0130 00", "Sozialversicherungsbeiträge 412,00 €",
                     "Rechtsbehelfsbelehrung", "Bitte zahlen Sie bis 14.12.2026"] {
            XCTAssertTrue(Redaction.rects(from: [(line, box)], config: config).isEmpty, line)
        }
    }

    // MARK: K1 Datenblatt für Apple

    func testPrivacyManifestNamesDeviceIDAndFileTimes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let apis = try XCTUnwrap(plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let reasons = apis.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryFileTimestamp" }
        XCTAssertEqual(reasons?["NSPrivacyAccessedAPITypeReasons"] as? [String], ["C617.1"])
        let data = try XCTUnwrap(plist["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let device = try XCTUnwrap(data.first { $0["NSPrivacyCollectedDataType"] as? String == "NSPrivacyCollectedDataTypeDeviceID" })
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
    }

    // MARK: K12 Löschen nennt, was bleibt

    func testDeleteQuestionNamesWhatStays() {
        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        XCTAssertTrue(T("settings.delete.message").contains("Gerätekennung"))
        XCTAssertTrue(T("settings.delete.message").contains("Gratis-Briefe"))
    }

    // MARK: K13 Zwischenspeicher

    func testOldCachedResultsAreRemovedAtStart() throws {
        XCTAssertEqual(StaleResults.folder, ResultCache.directory)
        XCTAssertEqual(StaleResults.maxAge, ResultCache.maxAge)
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        ResultCache.store(Data("{}".utf8), for: "alt", in: folder)
        ResultCache.store(Data("{}".utf8), for: "neu", in: folder)
        let old = folder.appendingPathComponent("alt.json")
        try FileManager.default.setAttributes([.modificationDate: Date.now.addingTimeInterval(-15 * 24 * 3600)], ofItemAtPath: old.path)
        StaleResults.prune(in: folder)
        XCTAssertFalse(FileManager.default.fileExists(atPath: old.path))
        XCTAssertNotNil(ResultCache.load("neu", in: folder))
    }
}
