import XCTest
@testable import PhotoCore

/// Eine Antwort nach einem alten Rezept kommt nicht wieder; bei Gesundheit und Sicherheit wird immer neu gefragt.
@MainActor
final class ResultCacheVersionTests: XCTestCase {
    final class Service: URLProtocol {
        static var recipe: String? = "x@1"
        static var calls = 0
        override class func canInit(with request: URLRequest) -> Bool { true }
        override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
        override func startLoading() {
            Self.calls += 1
            let meta = Self.recipe.map { #","meta":{"provider":"p","recipe":"\#($0)"}"# } ?? ""
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Data(#"{"result":{"number":\#(Self.calls)}\#(meta)}"#.utf8))
            client?.urlProtocolDidFinishLoading(self)
        }
        override func stopLoading() {}
    }

    struct Answer: Decodable { let number: Int }

    private let appID = "cache-version-\(UUID().uuidString)"

    override func setUp() async throws {
        Service.calls = 0
        Service.recipe = "x@1"
    }

    override func tearDown() async throws { UserDefaults.standard.removeObject(forKey: "core.recipe." + appID) }

    private func ask(_ photo: UInt8, build: String = "1", reuses: Bool = true) async throws -> (number: Int, fromCache: Bool) {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [Service.self]
        var client = AnalysisClient(appID: appID, proxy: ProxyConfig(baseURL: URL(string: "https://proxy.invalid"), sharedSecret: "x"),
                                    reusesAnswers: reuses, session: URLSession(configuration: configuration))
        client.build = build
        let answer = try await client.analyzeDetailed(Answer.self, imagesJPEG: [Data([photo])])
        return (answer.output.number, answer.fromCache)
    }

    func testSamePhotoIsAnsweredFromTheCache() async throws {
        let first = try await ask(1), again = try await ask(1)
        XCTAssertFalse(first.fromCache)
        XCTAssertTrue(again.fromCache)
        XCTAssertEqual(again.number, first.number)
        XCTAssertEqual(Service.calls, 1)
    }

    func testNewBuildAsksAgain() async throws {
        _ = try await ask(1, build: "1")
        let updated = try await ask(1, build: "2")
        XCTAssertFalse(updated.fromCache)
    }

    /// Das Rezept ändert sich ohne Update der App: Sobald eine Antwort die neue Fassung nennt, gelten die alten nicht mehr.
    func testNewRecipeEndsOldAnswers() async throws {
        _ = try await ask(1)
        Service.recipe = "x@2"
        _ = try await ask(2)
        let first = try await ask(1), second = try await ask(2)
        XCTAssertFalse(first.fromCache)
        XCTAssertTrue(second.fromCache, "nach dem neuen Rezept entstanden")
    }

    func testServiceWithoutRecipeVersionStillWorks() async throws {
        Service.recipe = nil
        _ = try await ask(1)
        let again = try await ask(1)
        XCTAssertTrue(again.fromCache)
    }

    func testHealthAppsAlwaysAskAgain() async throws {
        _ = try await ask(1)
        let first = try await ask(1, reuses: false), again = try await ask(1, reuses: false)
        XCTAssertFalse(first.fromCache, "auch keine Antwort, die schon da war")
        XCTAssertFalse(again.fromCache)
        XCTAssertEqual(Service.calls, 3)
    }

    private func config(medical: Bool = false, eating: Bool = false, reuses: Bool? = nil) -> AppConfig {
        AppConfig(
            id: "cache-version", displayName: "X", theme: .default,
            subscriptions: SubscriptionConfig(yearlyID: "y"),
            legal: LegalLinks(privacy: URL(string: "https://example.com")!, terms: LegalLinks.appleStandardTerms),
            showsEatingDisorderHelp: eating, showsMedicalDisclaimer: medical,
            proxy: ProxyConfig(baseURL: nil, sharedSecret: ""), reusesAnswers: reuses
        )
    }

    func testHealthNoticeTurnsReuseOff() throws {
        XCTAssertTrue(config().reusesAnswers)
        XCTAssertFalse(config(medical: true).reusesAnswers)
        XCTAssertFalse(config(eating: true).reusesAnswers)
        XCTAssertFalse(config(reuses: false).reusesAnswers)
        let folder = try XCTUnwrap(ResultCache.directory)
        ResultCache.store(Data("x".utf8), for: "old-health")
        let core = CoreServices(config: config(medical: true), paywall: PaywallContent(headline: "H", benefits: []))
        XCTAssertFalse(core.analysis.reusesAnswers)
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.appendingPathComponent("old-health.json").path), "alte Antworten beim Start gelöscht")
    }
}
