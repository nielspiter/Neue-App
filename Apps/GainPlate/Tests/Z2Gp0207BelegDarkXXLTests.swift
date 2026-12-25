import XCTest
@testable import GainPlate

/// GP-0207 (Neubewertung 8.12., Top 4): Pflichtfotos 7 (dunkel) und 8 (größte Schrift) decken nicht nur Heute und
/// Ergebnis ab, sondern auch Zustimmung, Kamera, Ergebnis, Korrigieren, Abo und Bezahlseite (Belegfotos 1 bis 6).
final class Z2Gp0207BelegDarkXXLTests: XCTestCase {
    private struct Shot { let name: String; let args: String; let dark: Bool }

    /// Liest `screenshots.txt` mit dem Aussehen je Zeile („dark“/„light“ schalten um, wie `scripts/screenshots.sh`).
    private func shots() throws -> [Shot] {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("screenshots.txt")
        var dark = false
        var out: [Shot] = []
        for raw in try String(contentsOf: url, encoding: .utf8).split(separator: "\n") {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || line.hasPrefix("#") { continue }
            if line == "dark" { dark = true; continue }
            if line == "light" { dark = false; continue }
            let parts = line.split(separator: " ", maxSplits: 1)
            out.append(Shot(name: String(parts[0]), args: parts.count > 1 ? String(parts[1]) : "", dark: dark))
        }
        return out
    }

    func testEachNumberHasADarkAndAnXXLShotInStage2() throws {
        let all = try shots()
        for n in Z2BelegShots.alsoDarkAndXXL {
            let dark = all.filter { $0.name.hasPrefix("\(Z2BelegShots.darkPrefix)\(n)-") }
            let xxl = all.filter { $0.name.hasPrefix("\(Z2BelegShots.xxlPrefix)\(n)-") }
            XCTAssertEqual(dark.count, 1, "Belegfoto \(n) dunkel")
            XCTAssertEqual(xxl.count, 1, "Belegfoto \(n) größte Schrift")
            for shot in dark + xxl {
                XCTAssertTrue(shot.args.contains("-newSurface YES") && shot.args.contains("-surfaceStage2 YES"), shot.name)
            }
            XCTAssertTrue(dark.allSatisfy(\.dark), "Belegfoto \(n): dunkle Zeile steht nicht im Block „dark“")
            XCTAssertTrue(xxl.allSatisfy { !$0.dark }, "Belegfoto \(n): XXL-Zeile soll hell sein")
            XCTAssertTrue(xxl.allSatisfy { $0.args.contains("UICTContentSizeCategoryAccessibilityXXXL") }, "\(n)")
        }
    }

    func testDarkAndXXLRepeatTheBrightScreen() throws {
        let all = try shots()
        let bright = Dictionary(uniqueKeysWithValues: all.filter { $0.name.hasPrefix("privat-s2-beleg-") }.map { ($0.name, $0) })
        for (n, suffix) in [(1, "zustimmung"), (2, "kamera"), (4, "korrigieren"), (5, "abo"), (6, "bezahlseite")] {
            let base = try XCTUnwrap(bright["privat-s2-beleg-\(n)-\(suffix)"], "Grundfoto \(n)")
            let dark = try XCTUnwrap(bright["\(Z2BelegShots.darkPrefix)\(n)-\(suffix)"])
            XCTAssertEqual(dark.args, base.args, "dunkel = gleicher Bildschirm (\(n))")
            let xxl = try XCTUnwrap(bright["\(Z2BelegShots.xxlPrefix)\(n)-\(suffix)"])
            XCTAssertTrue(xxl.args.hasPrefix(base.args), "größte Schrift = gleicher Bildschirm (\(n))")
        }
    }

    func testPflichtfotosSevenAndEightNameTheNewPrefixes() {
        let byNumber = Dictionary(uniqueKeysWithValues: Z2BelegShots.pflichtfotos.map { ($0.nummer, $0.fotos) })
        XCTAssertTrue(byNumber[7]?.contains(Z2BelegShots.darkPrefix) == true)
        XCTAssertTrue(byNumber[8]?.contains(Z2BelegShots.xxlPrefix) == true)
    }
}
