import ImageIO
import SwiftUI
import UniformTypeIdentifiers
import XCTest
@testable import PhotoCore

/// Aufnahmezeit: aus dem Foto gelesen, an die App gereicht, nie verschickt.
final class CaptureDateTests: XCTestCase {
    private let vienna = TimeZone(secondsFromGMT: 3600)!

    func testReadsTimeWithTheZoneOfThePhoto() {
        // 2026-05-03 12:07:09 UTC
        let moment = Date(timeIntervalSince1970: 1_777_810_029)
        XCTAssertEqual(CaptureDate.parse(original: "2026:05:03 14:07:09", offset: "+02:00", fallback: vienna), moment)
        XCTAssertEqual(CaptureDate.parse(original: "2026:05:03 08:37:09", offset: "-03:30", fallback: vienna), moment)
        XCTAssertEqual(CaptureDate.parse(original: "2026:05:03 12:07:09", offset: "Z", fallback: vienna), moment)
        // Ohne (lesbare) Zeitzone gilt die Uhrzeit in der Zeitzone des iPhones.
        for offset in [nil, "", "   :  ", "+2", "+99:00"] {
            XCTAssertEqual(CaptureDate.parse(original: "2026:05:03 13:07:09", offset: offset, fallback: vienna), moment)
        }
    }

    func testNothingIsGuessed() {
        for text in [nil, "", "0000:00:00 00:00:00", "    :  :     :  :  ", "2026:05:03", "2026:02:31 10:00:00", "2026:13:01 10:00:00", "2026:05:03 25:00:00", "2026:05:+3 10:00:00", "gestern"] {
            XCTAssertNil(CaptureDate.parse(original: text, offset: "+02:00", fallback: vienna), text ?? "nil")
        }
    }

    /// Falsch gestellte Kamera: Eine Aufnahme aus der Zukunft gibt es nicht.
    func testFutureCountsAsNoDate() throws {
        let moment = Date(timeIntervalSince1970: 1_777_810_029)
        func parse(_ now: Date) -> Date? { CaptureDate.parse(original: "2026:05:03 14:07:09", offset: "+02:00", now: now) }
        XCTAssertEqual(parse(moment), moment)
        XCTAssertEqual(parse(moment.addingTimeInterval(-120)), moment)
        XCTAssertNil(parse(moment.addingTimeInterval(-600)))
        XCTAssertNil(CaptureDate.parse(original: "2999:01:01 10:00:00", offset: nil))
    }

    /// Foto mit Kameradaten wie aus der Mediathek.
    private func photo(_ properties: [CFString: Any]) throws -> Data {
        let image = try XCTUnwrap(ImagePrep.placeholder(color: .gray, size: CGSize(width: 60, height: 80)).cgImage)
        let data = NSMutableData()
        let destination = try XCTUnwrap(CGImageDestinationCreateWithData(data, UTType.jpeg.identifier as CFString, 1, nil))
        CGImageDestinationAddImage(destination, image, properties as CFDictionary)
        XCTAssertTrue(CGImageDestinationFinalize(destination))
        return data as Data
    }

    private func datedPhoto() throws -> Data {
        try photo([kCGImagePropertyExifDictionary: [
            kCGImagePropertyExifDateTimeOriginal: "2026:05:03 14:07:09", kCGImagePropertyExifOffsetTimeOriginal: "+02:00"
        ]])
    }

    func testPhotoFile() throws {
        XCTAssertEqual(ImagePrep.captureDate(data: try datedPhoto(), fallback: vienna), Date(timeIntervalSince1970: 1_777_810_029))
        XCTAssertNil(ImagePrep.captureDate(data: try photo([:])))
        XCTAssertNil(ImagePrep.captureDate(data: try datedPhoto(), now: Date(timeIntervalSince1970: 1_700_000_000)))
        // Zeitpunkt der letzten Bearbeitung ist keine Aufnahmezeit.
        XCTAssertNil(ImagePrep.captureDate(data: try photo([kCGImagePropertyTIFFDictionary: [kCGImagePropertyTIFFDateTime: "2026:05:03 14:07:09"]])))
        XCTAssertNil(ImagePrep.captureDate(data: Data([1, 2, 3])))
    }

    @MainActor
    func testPendingScanCarriesTheDateAndOldCallsStayValid() {
        let date = Date(timeIntervalSince1970: 1_777_810_029)
        XCTAssertEqual(PendingScan<Int>(id: UUID(), images: [], capturedAt: date) { .done(1) }.capturedAt, date)
        XCTAssertEqual(PendingScan<Int>.restored(id: UUID(), images: [], capturedAt: date, started: .now, output: 1).capturedAt, date)
        // Sicherung aus einer älteren Fassung: ohne Aufnahmezeit.
        XCTAssertNil(PendingScan<Int>.restored(id: UUID(), images: [], started: .now, output: 1).capturedAt)
    }

    final class BodyRecorder: URLProtocol {
        static var sent: [(headers: [String: String], url: String, body: Data)] = []
        override class func canInit(with request: URLRequest) -> Bool { true }
        override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
        override func startLoading() {
            var body = request.httpBody ?? Data()
            if let stream = request.httpBodyStream {
                stream.open()
                var buffer = [UInt8](repeating: 0, count: 65_536)
                while true {
                    let count = stream.read(&buffer, maxLength: buffer.count)
                    guard count > 0 else { break }
                    body.append(contentsOf: buffer[0..<count])
                }
                stream.close()
            }
            Self.sent.append((request.allHTTPHeaderFields ?? [:], request.url?.absoluteString ?? "", body))
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Data(#"{"result":{"ok":true}}"#.utf8))
            client?.urlProtocolDidFinishLoading(self)
        }
        override func stopLoading() {}
    }

    struct Answer: Decodable { let ok: Bool }

    /// Ein Ablauf, der die Aufnahmezeit kennt, sendet sie weder als Angabe noch im Foto.
    @MainActor
    func testDateIsInNoRequest() async throws {
        let library = try datedPhoto()
        let date = try XCTUnwrap(ImagePrep.captureDate(data: library))
        let picked = try XCTUnwrap(ImagePrep.downsampled(data: library))
        // Kamerafotos kommen mit ihren Kameradaten an.
        let camera = try XCTUnwrap(UIImage(data: library))
        let scan = PendingScan<Answer>.restored(id: UUID(), images: [picked, camera], capturedAt: date, started: .now, output: Answer(ok: true))
        let flow = ScanFlowView<Answer, EmptyView>(
            config: ScanFlowConfig(title: "", tips: [], analyzingSteps: [], context: { ["goal": "test"] }),
            resuming: scan, onClose: {}, result: { _ in EmptyView() }
        )
        let context = flow.analysisContext()
        XCTAssertEqual(context, ["goal": "test"])

        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [BodyRecorder.self]
        let client = AnalysisClient(
            appID: "capturedate-\(UUID().uuidString)", proxy: ProxyConfig(baseURL: URL(string: "https://proxy.invalid"), sharedSecret: "x"),
            session: URLSession(configuration: configuration)
        )
        BodyRecorder.sent = []
        for fine in [false, true] {
            let jpegs = scan.images.compactMap { ImagePrep.uploadJPEG($0, fine: fine) }
            XCTAssertEqual(jpegs.count, 2)
            _ = try await client.analyze(Answer.self, imagesJPEG: jpegs, context: context.merging(["fine": "\(fine)"]) { old, _ in old })
        }
        XCTAssertEqual(BodyRecorder.sent.count, 2)
        for request in BodyRecorder.sent {
            let body = try XCTUnwrap(JSONSerialization.jsonObject(with: request.body) as? [String: Any])
            XCTAssertTrue(Set(body.keys).isSubset(of: ["app", "locale", "region", "context", "images", "services"]), "\(body.keys)")
            XCTAssertEqual(Set((body["context"] as? [String: String] ?? [:]).keys), ["goal", "fine"])
            let images = try XCTUnwrap(body["images"] as? [String])
            XCTAssertEqual(images.count, 2)
            for image in images {
                let data = try XCTUnwrap(Data(base64Encoded: image))
                XCTAssertNil(ImagePrep.captureDate(data: data))
                XCTAssertNil(data.range(of: Data("2026:05:03".utf8)))
            }
            let rest = request.url + request.headers.map { $0.key + $0.value }.joined()
            for trace in ["1777810029", "2026-05-03", "2026:05:03"] { XCTAssertFalse(rest.contains(trace)) }
        }
    }
}
