import XCTest

/// GP-0167 (D313): Das Bau-Rezept `docs/MAC_WERKSTATT.md` bleibt mit dem Code im Gleichschritt.
/// Genannte Prüftests müssen als Datei existieren, genannte Startargumente muss die App lesen,
/// die Bundle-Kennung muss die aus `project.yml` sein.
final class Z2Gp0167MacWorkshopDocTests: XCTestCase {

    /// …/Apps/GainPlate/Tests/<Datei> -> …/Apps/GainPlate
    private var appURL: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    }

    private func read(_ path: String) throws -> String {
        try String(contentsOf: appURL.appendingPathComponent(path), encoding: .utf8)
    }

    private func sourcesText() throws -> String {
        let root = appURL.appendingPathComponent("Sources")
        guard let walker = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil) else {
            XCTFail("Sources nicht lesbar"); return ""
        }
        var all = ""
        for case let url as URL in walker where url.pathExtension == "swift" {
            all += (try? String(contentsOf: url, encoding: .utf8)) ?? ""
        }
        return all
    }

    /// Alle Treffer der ersten Gruppe eines Musters.
    static func matches(_ pattern: String, in text: String) -> [String] {
        guard let re = try? NSRegularExpression(pattern: pattern) else { return [] }
        let range = NSRange(text.startIndex..., in: text)
        return re.matches(in: text, range: range).compactMap { m in
            Range(m.range(at: 1), in: text).map { String(text[$0]) }
        }
    }

    func testNamedGuardTestsExist() throws {
        let doc = try read("docs/MAC_WERKSTATT.md")
        let names = Set(Self.matches("`(Z2Gp[0-9]{4}[A-Za-z]+Tests)`", in: doc))
        XCTAssertGreaterThanOrEqual(names.count, 4, "Rezept nennt zu wenige Prüftests")
        for name in names {
            let path = appURL.appendingPathComponent("Tests/\(name).swift").path
            XCTAssertTrue(FileManager.default.fileExists(atPath: path), "Rezept nennt \(name), die Datei fehlt")
        }
    }

    func testNamedStartArgumentsAreReadByTheApp() throws {
        let doc = try read("docs/MAC_WERKSTATT.md")
        let code = try sourcesText()
        // Nur Argumente der App selbst (shot…, seed…, startTab, newSurface, surfaceStage2), nicht die von UIKit.
        let args = Set(Self.matches("-((?:shot|seed)[A-Za-z0-9]+|startTab|newSurface|surfaceStage2)\\b", in: doc))
        XCTAssertGreaterThanOrEqual(args.count, 10, "Rezept nennt zu wenige Startargumente")
        for arg in args {
            XCTAssertTrue(code.contains("\"\(arg)\""), "Rezept nennt -\(arg), die App liest den Schlüssel nicht")
        }
    }

    func testBundleIdentifierMatchesProject() throws {
        let doc = try read("docs/MAC_WERKSTATT.md")
        let project = try read("project.yml")
        XCTAssertTrue(project.contains("PRODUCT_BUNDLE_IDENTIFIER: com.nielspiter.gainplate\n"))
        XCTAssertTrue(doc.contains("com.nielspiter.gainplate"))
        XCTAssertTrue(doc.contains("-scheme GainPlate"))
    }

    func testMatcherFindsGroups() {
        XCTAssertEqual(Self.matches("-((?:shot|seed)[A-Za-z0-9]+)\\b", in: "a -shotScan YES -seedED YES -x"),
                       ["shotScan", "seedED"])
        XCTAssertEqual(Self.matches("`(Z2Gp[0-9]{4}[A-Za-z]+Tests)`", in: "x `Z2Gp0106UniformityTests` y"),
                       ["Z2Gp0106UniformityTests"])
    }
}
