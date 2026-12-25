import XCTest
@testable import GainPlate

/// GP-0073 (D243): Jede Seite der Gesamtliste hat ein Bildpaar Stufe 1 / Stufe 2 (wo es Stufe 1 gibt), je hell und dunkel.
final class Z2Gp0073GesamtBildpaareTests: XCTestCase {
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

    func testEveryPairExistsLightAndDarkInTheRightStage() throws {
        let all = try shots()
        XCTAssertGreaterThanOrEqual(Z2GesamtBildpaare.paare.count, 12)
        for paar in Z2GesamtBildpaare.paare {
            for (name, stage2) in [(paar.s1, false), (Optional(paar.s2), true)] {
                guard let name else { continue }
                let hell = try XCTUnwrap(all[name + "-hell"], "\(paar.seite): \(name)-hell fehlt")
                let dunkel = try XCTUnwrap(all[name + "-dunkel"], "\(paar.seite): \(name)-dunkel fehlt")
                XCTAssertFalse(hell.dark, "\(name)-hell steht im Block „dark“")
                XCTAssertTrue(dunkel.dark, "\(name)-dunkel steht nicht im Block „dark“")
                for shot in [hell, dunkel] {
                    XCTAssertTrue(shot.args.contains("-newSurface YES"), name)
                    XCTAssertEqual(shot.args.contains("-surfaceStage2 YES"), stage2, "\(name): Stufe stimmt nicht")
                }
            }
        }
    }

    func testSelectionAndOpenPoints() {
        XCTAssertTrue(Z2GesamtBildpaare.fotoAuswahl.contains("privat-s2-fotoseite-s2-"))
        XCTAssertEqual(Set(Z2GesamtBildpaare.fotoAuswahl).count, Z2GesamtBildpaare.fotoAuswahl.count)
        XCTAssertFalse(Z2GesamtBildpaare.nichtAnsteuerbar.isEmpty)
    }

    /// Jede Zeile „…-dunkel…“ steht im Block „dark“, jede „…-hell…“ nicht (8.12.: Wasser und BMI dunkel wurden hell
    /// aufgenommen). Ausnahme mit Grund: die App wählt dort selbst „Dunkel“, der Simulator bleibt hell (GP-0063).
    func testEveryNamedAppearanceMatchesItsBlock() throws {
        let exceptions: Set<String> = ["privat-z2-erscheinung-dunkel-gewaehlt"]
        for (name, shot) in try shots() where !exceptions.contains(name) {
            if name.hasSuffix("-dunkel") || name.contains("-dunkel-") {
                XCTAssertTrue(shot.dark, "\(name) wird hell aufgenommen (fehlt „dark“ davor?)")
            }
            if name.hasSuffix("-hell") || name.contains("-hell-") {
                XCTAssertFalse(shot.dark, "\(name) wird dunkel aufgenommen")
            }
        }
    }
}
