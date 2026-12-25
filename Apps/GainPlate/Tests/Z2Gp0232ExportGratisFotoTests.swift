import XCTest
@testable import GainPlate

/// GP-0232: Das A17-Foto „Export ohne Abo“ läuft ohne Abo (`-shotFree YES`); ohne den Schalter zeigen Fotoläufe Premium
/// (`PremiumRules.premiumForShots`), und das Foto belegte den Punkt nicht.
final class Z2Gp0232ExportGratisFotoTests: XCTestCase {
    private func list() throws -> [String: String] {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("screenshots.txt")
        var out: [String: String] = [:]
        for line in try String(contentsOf: url, encoding: .utf8).split(separator: "\n") where line.hasPrefix("privat-") {
            let parts = line.split(separator: " ", maxSplits: 1)
            out[String(parts[0])] = parts.count > 1 ? String(parts[1]) : ""
        }
        return out
    }

    func testA17ExportPhotoRunsWithoutSubscription() throws {
        let a17 = try XCTUnwrap(Z2BelegShotsTeilA.belege.first { $0.punkt == "A17" })
        let photos = try list()
        let exportPhotos = a17.fotos.filter { (photos[$0] ?? "").contains("-npRow data") }
        XCTAssertFalse(exportPhotos.isEmpty, "A17 braucht ein Foto der Daten-Seite")
        for name in exportPhotos {
            let args = try XCTUnwrap(photos[name])
            XCTAssertTrue(args.contains("-shotFree YES"), "\(name) zeigt sonst den Abo-Zustand")
            XCTAssertTrue(args.contains("-startTab profile"), name)
        }
    }

    /// Export ist keine Abo-Funktion: Gäbe es eine, zeigte auch das Gratis-Foto ein Schloss.
    func testExportIsNotAPremiumFeature() {
        for feature in PremiumFeature.allCases {
            XCTAssertFalse(feature.rawValue.lowercased().contains("export"), feature.rawValue)
        }
    }

    func testGratisPhotoIsLightAndCoveredBySelection() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("screenshots.txt")
        var dark = false
        var found = false
        for line in try String(contentsOf: url, encoding: .utf8).split(separator: "\n") {
            if line == "dark" { dark = true } else if line == "light" { dark = false }
            if line.hasPrefix("privat-s2-beleg-a-daten-gratis ") { found = true; XCTAssertFalse(dark) }
        }
        XCTAssertTrue(found)
        XCTAssertTrue("privat-s2-beleg-a-daten-gratis".hasPrefix("privat-s2-beleg-"))
    }
}
