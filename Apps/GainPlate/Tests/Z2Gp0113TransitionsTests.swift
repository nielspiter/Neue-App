import XCTest
@testable import GainPlate

/// GP-0113 (D283): Blätter und Karten öffnen in Stufe 2 mit einer gemeinsamen, kurzen Bewegung (Stelle D256, `Z2Motion`);
/// mit „Bewegung reduzieren“ ohne. Keine Stufe-2-Seite hat eigene Animationswerte.
final class Z2Gp0113TransitionsTests: XCTestCase {
    func testOpenIsShortAndOnlyInStage2() {
        XCTAssertNotNil(Z2Motion.open(reduceMotion: false, stage2: true))
        XCTAssertNil(Z2Motion.open(reduceMotion: true, stage2: true))
        XCTAssertNil(Z2Motion.open(reduceMotion: false, stage2: false))
        XCTAssertLessThanOrEqual(Z2Motion.openDuration, 0.3)
        XCTAssertGreaterThan(Z2Motion.openDuration, 0)
    }

    func testOpenFollowsSurfaceStyle() {
        let name = "z2gp0113-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertNotNil(Z2Motion.open(reduceMotion: false, defaults: d))
        XCTAssertNil(Z2Motion.open(reduceMotion: true, defaults: d))
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertNil(Z2Motion.open(reduceMotion: false, defaults: d))
    }

    func testChangeRunsBodyAndReturnsValue() {
        var x = 0
        let r: Int = Z2Motion.change(reduceMotion: true) { x = 1; return 7 }
        XCTAssertEqual(x, 1)
        XCTAssertEqual(r, 7)
    }

    /// Quelltext-Test: in Z2*- und New*-Dateien stehen keine eigenen Animationen; alles läuft über `Z2Motion`.
    func testNoStage2FileHasOwnAnimationValues() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources")
        let walker = try XCTUnwrap(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
        let forbidden = [".animation(", "withAnimation", ".transition(", "Animation.", ".easeInOut", ".easeOut(", ".spring("]
        var checked = 0
        var offenders: [String] = []
        for case let url as URL in walker where url.pathExtension == "swift" {
            let name = url.lastPathComponent
            guard name.hasPrefix("Z2") || name.hasPrefix("New"), name != "Z2Motion.swift" else { continue }
            checked += 1
            let text = try String(contentsOf: url, encoding: .utf8)
            for (i, line) in text.components(separatedBy: "\n").enumerated() {
                let code = line.components(separatedBy: "//").first ?? line
                if forbidden.contains(where: { code.contains($0) }) { offenders.append("\(name):\(i + 1)") }
            }
        }
        XCTAssertGreaterThan(checked, 20, "Stufe-2-Dateien nicht gefunden")
        XCTAssertEqual(offenders, [], "Eigene Animationswerte außerhalb von Z2Motion")
    }
}
