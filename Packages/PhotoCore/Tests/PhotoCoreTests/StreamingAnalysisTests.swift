import XCTest
@testable import PhotoCore

/// Teil-Ergebnisse während des Wartens: Zeilen lesen, Reihenfolge, Rückfall auf die Auswertung am Stück.
final class StreamingAnalysisTests: XCTestCase {
    /// Antwortet der Reihe nach mit den vorbereiteten Antworten und merkt sich, was geschickt wurde.
    final class Replay: URLProtocol {
        struct Reply { let status: Int; let contentType: String; let body: String }
        static var replies: [Reply] = []
        static var bodies: [String] = []

        override class func canInit(with request: URLRequest) -> Bool { true }
        override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
        override func startLoading() {
            Self.bodies.append(Self.read(request))
            let reply = Self.replies.isEmpty ? Reply(status: 500, contentType: "application/json", body: "{}") : Self.replies.removeFirst()
            let response = HTTPURLResponse(url: request.url!, statusCode: reply.status, httpVersion: nil, headerFields: ["Content-Type": reply.contentType])!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Data(reply.body.utf8))
            client?.urlProtocolDidFinishLoading(self)
        }
        override func stopLoading() {}

        static func read(_ request: URLRequest) -> String {
            if let body = request.httpBody { return String(decoding: body, as: UTF8.self) }
            guard let stream = request.httpBodyStream else { return "" }
            stream.open()
            defer { stream.close() }
            var data = Data()
            var buffer = [UInt8](repeating: 0, count: 4096)
            while stream.hasBytesAvailable {
                let read = stream.read(&buffer, maxLength: buffer.count)
                if read <= 0 { break }
                data.append(buffer, count: read)
            }
            return String(decoding: data, as: UTF8.self)
        }
    }

    struct Item: Decodable, Equatable { let title: String }

    final class Seen: @unchecked Sendable { var parts: [PartialAnalysis] = [] }

    private func client() -> AnalysisClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [Replay.self]
        return AnalysisClient(
            appID: "teile-\(UUID().uuidString)",
            proxy: ProxyConfig(baseURL: URL(string: "https://proxy.invalid"), sharedSecret: "x"),
            session: URLSession(configuration: configuration)
        )
    }

    override func setUp() {
        super.setUp()
        Replay.replies = []
        Replay.bodies = []
    }

    private let ndjson = "application/x-ndjson; charset=utf-8"

    // MARK: Zeilen lesen

    func testParsesPartialResultAndErrorLines() throws {
        guard case .partial(let path, let value)? = StreamLine.parse(Data(#"{"type":"partial","path":"listing.title","value":"Levi's 501 Jeans"}"#.utf8)) else {
            return XCTFail("Teil erwartet")
        }
        XCTAssertEqual(path, "listing.title")
        var partial = PartialAnalysis()
        partial.set(path, json: value)
        XCTAssertEqual(partial.string("listing.title"), "Levi's 501 Jeans")

        guard case .partial(_, let object)? = StreamLine.parse(Data(#"{"type":"partial","path":"price","value":{"low":20,"typical":29,"high":38,"currency":"EUR"}}"#.utf8)) else {
            return XCTFail("Teil erwartet")
        }
        struct Price: Decodable { let typical: Double }
        partial.set("price", json: object)
        XCTAssertEqual(partial.decode(Price.self, at: "price")?.typical, 29)
        XCTAssertEqual(partial.paths, ["listing.title", "price"])

        guard case .result? = StreamLine.parse(Data(#"{"type":"result","result":{"title":"x"},"provider":"openai"}"#.utf8)) else {
            return XCTFail("Ergebnis erwartet")
        }
        XCTAssertEqual(StreamLine.parse(Data(#"{"type":"error","status":502,"error":"bad_model_output","retryable":true}"#.utf8)), .error(status: 502, retryable: true))
        XCTAssertNil(StreamLine.parse(Data("kein json".utf8)))
        XCTAssertNil(StreamLine.parse(Data(#"{"type":"partial","value":1}"#.utf8)))
        XCTAssertNil(StreamLine.parse(Data(#"{"type":"result"}"#.utf8)))
    }

    func testPartialKeepsFirstOrderAndIgnoresEmptyText() {
        var partial = PartialAnalysis()
        partial.set("a", json: Data(#""eins""#.utf8))
        partial.set("b", json: Data(#""  ""#.utf8))
        partial.set("a", json: Data(#""zwei""#.utf8))
        XCTAssertEqual(partial.paths, ["a", "b"])
        XCTAssertEqual(partial.string("a"), "zwei")
        XCTAssertNil(partial.string("b"))
        XCTAssertNil(partial.string("fehlt"))
    }

    // MARK: Strom

    func testStreamShowsPartsInOrderAndReturnsFinalResult() async throws {
        Replay.replies = [.init(status: 200, contentType: ndjson, body: [
            #"{"type":"partial","path":"item.category","value":"Jeans"}"#,
            #"{"type":"partial","path":"listing.title","value":"Levi's 501 Jeans W32"}"#,
            #"{"type":"result","result":{"title":"Levi's 501 Jeans"},"provider":"openai","meta":{}}"#,
        ].joined(separator: "\n") + "\n")]
        let seen = Seen()
        let (item, fromCache) = try await client().analyzeStreaming(Item.self, imagesJPEG: [Data([1, 2, 3])]) { seen.parts.append($0) }
        XCTAssertEqual(item, Item(title: "Levi's 501 Jeans"))
        XCTAssertFalse(fromCache)
        XCTAssertEqual(seen.parts.map(\.paths), [["item.category"], ["item.category", "listing.title"]])
        XCTAssertEqual(Replay.bodies.count, 1)
        XCTAssertTrue(Replay.bodies[0].contains(#""stream":true"#))
    }

    func testOlderProxyWithoutStreamAnswersAsBefore() async throws {
        Replay.replies = [.init(status: 200, contentType: "application/json; charset=utf-8", body: #"{"result":{"title":"Am Stück"}}"#)]
        let seen = Seen()
        let (item, _) = try await client().analyzeStreaming(Item.self, imagesJPEG: [Data([4])]) { seen.parts.append($0) }
        XCTAssertEqual(item.title, "Am Stück")
        XCTAssertTrue(seen.parts.isEmpty)
        XCTAssertEqual(Replay.bodies.count, 1)
    }

    func testRetryableErrorInStreamFallsBackToPlainAnalysis() async throws {
        Replay.replies = [
            .init(status: 200, contentType: ndjson, body: #"{"type":"partial","path":"item.category","value":"Jeans"}"# + "\n" +
                  #"{"type":"error","status":503,"error":"openai_stream_failed","retryable":true}"# + "\n"),
            .init(status: 200, contentType: "application/json", body: #"{"result":{"title":"Zweiter Versuch"}}"#),
        ]
        let (item, _) = try await client().analyzeStreaming(Item.self, imagesJPEG: [Data([5])]) { _ in }
        XCTAssertEqual(item.title, "Zweiter Versuch")
        XCTAssertEqual(Replay.bodies.count, 2)
        // Der Rückfall fragt wie bisher, ohne Strom.
        XCTAssertFalse(Replay.bodies[1].contains(#""stream":"#))
    }

    func testStreamWithoutFinalLineFallsBack() async throws {
        Replay.replies = [
            .init(status: 200, contentType: ndjson, body: #"{"type":"partial","path":"item.category","value":"Jeans"}"# + "\n"),
            .init(status: 200, contentType: "application/json", body: #"{"result":{"title":"Rückfall"}}"#),
        ]
        let (item, _) = try await client().analyzeStreaming(Item.self, imagesJPEG: [Data([6])]) { _ in }
        XCTAssertEqual(item.title, "Rückfall")
        XCTAssertEqual(Replay.bodies.count, 2)
    }

    func testFinalErrorsAreNotRetried() async throws {
        Replay.replies = [.init(status: 200, contentType: ndjson, body: #"{"type":"error","status":429,"error":"rate_limited"}"# + "\n")]
        do {
            _ = try await client().analyzeStreaming(Item.self, imagesJPEG: [Data([7])]) { _ in }
            XCTFail("Fehler erwartet")
        } catch let error as AnalysisError {
            XCTAssertEqual(error, .rateLimited)
        }
        Replay.replies = [.init(status: 423, contentType: "application/json", body: #"{"error":"paused"}"#)]
        do {
            _ = try await client().analyzeStreaming(Item.self, imagesJPEG: [Data([8])]) { _ in }
            XCTFail("Fehler erwartet")
        } catch let error as AnalysisError {
            XCTAssertEqual(error, .paused)
        }
        XCTAssertEqual(Replay.bodies.count, 2)
    }

    func testPlainAnalysisStillSendsNoStreamField() async throws {
        Replay.replies = [.init(status: 200, contentType: "application/json", body: #"{"result":{"title":"x"}}"#)]
        _ = try await client().analyze(Item.self, imageJPEG: Data([9]))
        XCTAssertFalse(Replay.bodies[0].contains(#""stream":"#))
    }
}
