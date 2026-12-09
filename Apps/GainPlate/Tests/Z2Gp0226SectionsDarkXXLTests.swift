import XCTest
@testable import GainPlate

/// GP-0226 (Neubewertung 8.12. 14:00, Top 2; A19, Pflichtfotos 7 und 8): Das ganze Ergebnis in drei Abschnitten
/// (GP-0209) gibt es auch dunkel und in größter Schrift.
final class Z2Gp0226SectionsDarkXXLTests: XCTestCase {
    private struct Shot { let args: String; let dark: Bool }

    private func shots() throws -> [String: Shot] {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("screenshots.txt")
        var dark = false
        var out: [String: Shot] = [:]
        for raw in try String(contentsOf: url, encoding: .utf8).split(separator: "\n") {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || line.hasPrefix("#") { continue }
            if line == "dark" { dark = true; continue }
            if line == "light" { dark = false; continue }
            let parts = line.split(separator: " ", maxSplits: 1)
            out[String(parts[0])] = Shot(args: parts.count > 1 ? String(parts[1]) : "", dark: dark)
        }
        return out
    }

    func testDarkSectionsExistAndScroll() throws {
        let all = try shots()
        let expected: [(String, String?)] = [("privat-s2-foto-ergebnis-s2-dunkel", nil),
                                             ("privat-s2-foto-ergebnis-s2-dunkel-2-posten", "items"),
                                             ("privat-s2-foto-ergebnis-s2-dunkel-3-ende", "end")]
        for (name, target) in expected {
            let shot = try XCTUnwrap(all[name], "\(name) fehlt")
            XCTAssertTrue(shot.dark, "\(name) nicht im Block „dark“")
            XCTAssertTrue(shot.args.contains("-shotScan YES") && shot.args.contains("-surfaceStage2 YES"), name)
            if let target { XCTAssertTrue(shot.args.contains("-shotScrollTo \(target)"), name) }
        }
    }

    func testXXLSectionsExistAndScroll() throws {
        let all = try shots()
        let expected: [(String, String?)] = [("privat-s2-xxl-ergebnis-1-oben", nil),
                                             ("privat-s2-xxl-ergebnis-2-posten", "items"),
                                             ("privat-s2-xxl-ergebnis-3-ende", "end")]
        for (name, target) in expected {
            let shot = try XCTUnwrap(all[name], "\(name) fehlt")
            XCTAssertFalse(shot.dark, name)
            XCTAssertTrue(shot.args.contains("UICTContentSizeCategoryAccessibilityXXXL"), name)
            XCTAssertTrue(shot.args.contains("-shotScan YES") && shot.args.contains("-surfaceStage2 YES"), name)
            if let target { XCTAssertTrue(shot.args.contains("-shotScrollTo \(target)"), name) }
        }
    }

    func testCoveredByThePhotoNumbers() {
        let byNumber = Dictionary(uniqueKeysWithValues: Z2BelegShots.pflichtfotos.map { ($0.nummer, $0.fotos) })
        XCTAssertTrue(byNumber[7]?.contains { "privat-s2-foto-ergebnis-s2-dunkel-2-posten".hasPrefix($0) } == true)
        XCTAssertTrue(byNumber[8]?.contains { "privat-s2-xxl-ergebnis-3-ende".hasPrefix($0) } == true)
    }
}
