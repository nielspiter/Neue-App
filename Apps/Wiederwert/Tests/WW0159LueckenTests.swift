import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0159: Lücken der Bewertung 16:03 (Kamera-Satz Datenblatt-genau, Grund bei unbekanntem Material, Neuladen nach
/// dem Einlesen, Belege-Zeile, Währung am Feld).
final class WW0159LueckenTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    private func source(_ path: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent(path)
        return try String(contentsOf: url, encoding: .utf8)
    }

    func testKameraSatzWieDatenblatt() throws {
        for (lang, parts) in [("de", ["zur Auswertung", "Marktplätzen und Ziel"]), ("en", ["for analysis", "marketplaces and goal"])] {
            let bundle = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))))
            let line = bundle.localizedString(forKey: "capture.privacy.ww", value: "", table: nil)
            for part in parts { XCTAssertTrue(line.contains(part), "\(lang): \(part)") }
        }
    }

    func testGrundBeiUnbekanntemMaterial() throws {
        var analysis = try demo()
        analysis.luxurySuspected = false
        analysis.note = ""
        analysis.price.low = 20; analysis.price.typical = 24; analysis.price.high = 28
        analysis.brandConfidence = "high"
        analysis.materialBasis = "unknown"
        analysis.brandClues = []
        XCTAssertEqual(Selling.priceConfidence(of: analysis).1, T("confidence.reason.material"))
    }

    func testNeuladenUndAnzeige() throws {
        // WW-0161: kein Neuaufbau der ganzen Stapel-Ansicht (verlor offenes Teil, Eingaben, Filter); Gerätetest-Punkt in APP.md.
        XCTAssertFalse(try source("Sources/Views/RootView.swift").contains(".id(stackGeneration)"))
        XCTAssertTrue(try source("APP.md").contains("WW-0161 hat das zurückgenommen"))
        XCTAssertTrue(try source("Sources/Views/ListingCheckCard.swift").contains("T(\"check.proofs.done\") : T(\"check.proofs.open\")"))
        for key in ["confidence.reason.material", "check.proofs.done", "check.proofs.open"] { XCTAssertNotEqual(T(key), key, key) }
    }

    /// WW-0161: Bestimmt die Marke die Stufe, nennt der Grund die Marke, nicht das Material.
    func testMarkeVorMaterial() throws {
        var analysis = try demo()
        analysis.luxurySuspected = false
        analysis.note = ""
        analysis.price.low = 20; analysis.price.typical = 24; analysis.price.high = 28
        analysis.materialBasis = "unknown"
        analysis.brandClues = []
        analysis.brandConfidence = "low"
        XCTAssertEqual(Selling.priceConfidence(of: analysis).1, Selling.confidenceReason(of: analysis))
    }
}
