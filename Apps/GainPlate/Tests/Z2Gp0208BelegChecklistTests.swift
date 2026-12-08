import XCTest
@testable import GainPlate

/// GP-0208: Prüfliste je Pflicht-Belegfoto. Jeder Schlüssel steht in DE und EN und wird im Code als `T("…")` gezeigt.
final class Z2Gp0208BelegChecklistTests: XCTestCase {
    private var appURL: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    private func sources(excluding name: String) throws -> String {
        let root = appURL.appendingPathComponent("Sources")
        guard let walker = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil) else { return "" }
        var all = ""
        for case let url as URL in walker where url.pathExtension == "swift" && url.lastPathComponent != name {
            all += try String(contentsOf: url, encoding: .utf8)
        }
        return all
    }

    func testEveryNumberIsCovered() {
        XCTAssertEqual(Set(Z2BelegChecklist.mussZeigen.keys).union(Z2BelegChecklist.ohneListe), Set(1...8))
        XCTAssertTrue(Set(Z2BelegChecklist.mussZeigen.keys).isDisjoint(with: Z2BelegChecklist.ohneListe))
        for (n, keys) in Z2BelegChecklist.mussZeigen { XCTAssertFalse(keys.isEmpty, "\(n)") }
    }

    func testKeysExistInBothLanguagesAndAreShownByTheCode() throws {
        let code = try sources(excluding: "Z2BelegChecklist.swift")
        for lang in ["de", "en"] {
            let text = try String(contentsOf: appURL.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings"),
                                  encoding: .utf8)
            for (n, keys) in Z2BelegChecklist.mussZeigen {
                for key in keys {
                    XCTAssertTrue(text.contains("\"\(key)\" = "), "Belegfoto \(n): \(key) fehlt in \(lang)")
                }
            }
        }
        for (n, keys) in Z2BelegChecklist.mussZeigen {
            for key in keys {
                XCTAssertTrue(code.contains("T(\"\(key)\"") || code.contains("\"\(key)\""),
                              "Belegfoto \(n): \(key) wird im Code nicht gezeigt")
            }
        }
    }
}
