import XCTest
import ImageIO
import UniformTypeIdentifiers
import PhotoCore
@testable import Menuewahl

/// Prüft das Datenblatt (APP.md) am gebauten Stand: Die Anfrage wird abgefangen statt gesendet und Feld für Feld verglichen.
final class DatenblattTests: XCTestCase {
    /// Fängt Anfragen ab und antwortet mit einer festen Antwort.
    final class Recorder: URLProtocol {
        static var requests: [(request: URLRequest, body: Data)] = []
        static var answer = Data("{}".utf8)
        static var status = 400

        override class func canInit(with request: URLRequest) -> Bool { true }
        override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

        override func startLoading() {
            Self.requests.append((request, Self.readBody(request)))
            let response = HTTPURLResponse(url: request.url!, statusCode: Self.status, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Self.answer)
            client?.urlProtocolDidFinishLoading(self)
        }

        override func stopLoading() {}

        static func readBody(_ request: URLRequest) -> Data {
            if let body = request.httpBody { return body }
            guard let stream = request.httpBodyStream else { return Data() }
            stream.open()
            defer { stream.close() }
            var data = Data()
            var buffer = [UInt8](repeating: 0, count: 16_384)
            while stream.hasBytesAvailable {
                let n = stream.read(&buffer, maxLength: buffer.count)
                if n <= 0 { break }
                data.append(buffer, count: n)
            }
            return data
        }
    }

    override func setUp() {
        super.setUp()
        Recorder.requests = []
    }

    func testOnlyListedFieldsAreSent() async throws {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [Recorder.self]
        let client = AnalysisClient(appID: AppRecipe.appID, proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                                    session: URLSession(configuration: config))
        let answers = OnboardingAnswers(values: ["goal": "lighter", "restrictions": "vegan,nuts", "dislikes": "Oliven", "otherAllergies": "Kiwi"])
        var context = AppRecipe.scanConfig(answers: answers, hunger: .big, taste: ["liked_before": "Suppe", "not_liked_before": "Risotto"]).context()
        context["description"] = "Ich vertrage keinen Knoblauch"
        // Zufallsbild, damit kein gemerktes Ergebnis greift.
        let image = Data((0..<64).map { _ in UInt8.random(in: 0...255) })
        _ = try? await client.analyze(MenuAnalysis.self, imagesJPEG: [image], context: context)

        let recorded = try XCTUnwrap(Recorder.requests.first, "keine Anfrage abgefangen")
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: recorded.body) as? [String: Any])
        XCTAssertEqual(Set(json.keys), ["app", "locale", "region", "context", "images"])
        let sent = try XCTUnwrap(json["context"] as? [String: String])
        XCTAssertEqual(Set(sent.keys), ["goal", "restrictions", "allergies", "dislikes", "hunger", "description", "liked_before", "not_liked_before"])
        XCTAssertTrue(sent["allergies"]?.contains("Kiwi") == true)
        let general: Set<String> = ["Accept", "Accept-Language", "Accept-Encoding", "User-Agent", "Content-Length"]
        let headers = Set((recorded.request.allHTTPHeaderFields ?? [:]).keys).subtracting(general)
        XCTAssertTrue(headers.isSubset(of: ["Content-Type", "X-App-Secret", "X-Device-Id"]), "\(headers)")
    }

    /// Ort und Kameradaten eines Fotos gehen nicht mit; für kleine Kürzel wird das Foto groß genug geschickt.
    func testPhotoIsLargeEnoughAndHasNoLocation() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let bild = UIGraphicsImageRenderer(size: CGSize(width: 1500, height: 3000), format: format).image { UIColor.white.setFill(); $0.fill(CGRect(x: 0, y: 0, width: 1500, height: 3000)) }
        let data = NSMutableData()
        let ziel = try XCTUnwrap(CGImageDestinationCreateWithData(data, UTType.jpeg.identifier as CFString, 1, nil))
        let ort: [CFString: Any] = [kCGImagePropertyGPSDictionary: [kCGImagePropertyGPSLatitude: 48.2, kCGImagePropertyGPSLatitudeRef: "N", kCGImagePropertyGPSLongitude: 16.4, kCGImagePropertyGPSLongitudeRef: "E"]]
        CGImageDestinationAddImage(ziel, try XCTUnwrap(bild.cgImage), ort as CFDictionary)
        XCTAssertTrue(CGImageDestinationFinalize(ziel))
        XCTAssertNotNil(try eigenschaften(data as Data)[kCGImagePropertyGPSDictionary], "das Testfoto hat einen Ort")

        let foto = try XCTUnwrap(UIImage(data: data as Data))
        let gesendet = try eigenschaften(XCTUnwrap(ImagePrep.uploadJPEG(foto, fine: AppRecipe.scanConfig(answers: OnboardingAnswers(), hunger: .normal).sendsFineDetail)))
        XCTAssertNil(gesendet[kCGImagePropertyGPSDictionary])
        XCTAssertEqual(gesendet[kCGImagePropertyPixelHeight] as? Int, 2048)
    }

    private func eigenschaften(_ data: Data) throws -> [CFString: Any] {
        let quelle = try XCTUnwrap(CGImageSourceCreateWithData(data as CFData, nil))
        return try XCTUnwrap(CGImageSourceCopyPropertiesAtIndex(quelle, 0, nil) as? [CFString: Any])
    }
}
