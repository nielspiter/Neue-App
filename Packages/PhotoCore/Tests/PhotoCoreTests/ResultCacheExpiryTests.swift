import XCTest
@testable import PhotoCore

/// Gespeicherte Antworten verschwinden wirklich: nach 14 Tagen und mit der Zustimmung.
@MainActor
final class ResultCacheExpiryTests: XCTestCase {
    private var folder = URL(fileURLWithPath: "/")

    override func setUp() async throws {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("cache-expiry-\(UUID().uuidString)", isDirectory: true)
    }

    override func tearDown() async throws { ResultCache.clear(in: folder) }

    private func put(_ key: String, age: TimeInterval, in folder: URL) throws -> URL {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent(key + ".json")
        try Data(key.utf8).write(to: url)
        try FileManager.default.setAttributes([.modificationDate: Date().addingTimeInterval(-age)], ofItemAtPath: url.path)
        return url
    }

    private func exists(_ url: URL) -> Bool { FileManager.default.fileExists(atPath: url.path) }

    func testExpiredFilesAreDeletedAndFreshOnesStay() throws {
        let old = try put("old", age: ResultCache.maxAge + 60, in: folder)
        let fresh = try put("fresh", age: ResultCache.maxAge - 3600, in: folder)
        ResultCache.removeExpired(in: folder)
        XCTAssertFalse(exists(old))
        XCTAssertTrue(exists(fresh))
    }

    func testReadingAndStoringDeleteExpiredFilesToo() throws {
        let first = try put("first", age: ResultCache.maxAge + 60, in: folder)
        XCTAssertNil(ResultCache.load("other", in: folder))
        XCTAssertFalse(exists(first))
        let second = try put("second", age: ResultCache.maxAge + 60, in: folder)
        ResultCache.store(Data("x".utf8), for: "new", in: folder)
        XCTAssertFalse(exists(second))
        XCTAssertEqual(ResultCache.load("new", in: folder), Data("x".utf8))
    }

    /// Ein Ordner aus einer älteren Fassung kommt schon beim Aufräumen aus der Sicherung, nicht erst beim nächsten Speichern.
    func testCleaningMarksAnOldFolder() throws {
        _ = try put("fresh", age: 0, in: folder)
        ResultCache.removeExpired(in: folder)
        let again = URL(fileURLWithPath: folder.path, isDirectory: true)
        XCTAssertEqual(try again.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup, true)
    }

    private func services() -> CoreServices {
        let config = AppConfig(
            id: "cache-expiry", displayName: "X", theme: .default,
            subscriptions: SubscriptionConfig(yearlyID: "y"),
            legal: LegalLinks(privacy: URL(string: "https://example.com")!, terms: LegalLinks.appleStandardTerms),
            proxy: ProxyConfig(baseURL: nil, sharedSecret: "")
        )
        return CoreServices(config: config, paywall: PaywallContent(headline: "H", benefits: []))
    }

    func testStartCleansAndWithdrawingConsentEmptiesTheCache() throws {
        let real = try XCTUnwrap(ResultCache.directory)
        let hadConsent = AIConsent.isGiven(for: .openAI)
        defer { if hadConsent { AIConsent.give(for: .openAI) } else { AIConsent.withdraw() } }
        let old = try put("test-old", age: ResultCache.maxAge + 60, in: real)
        let fresh = try put("test-fresh", age: 60, in: real)
        let core = services()
        XCTAssertFalse(exists(old), "beim Start gelöscht")
        XCTAssertTrue(exists(fresh))
        core.giveAIConsent()
        XCTAssertTrue(exists(fresh), "Zustimmen löscht nichts")
        core.withdrawAIConsent()
        XCTAssertFalse(exists(fresh))
    }
}
