import XCTest
@testable import GainPlate

/// Paket GP-0008: Die Grundlebensmittel-Liste lädt, ist groß genug, hat keine Doppelten und deckt die Suchbegriffe
/// der Gruppe „grund“ im Prüfsatz (Apps/GainPlate/docs/suche-pruefsatz.json) ab.
final class GrundlebensmittelTests: XCTestCase {

    private func liste() throws -> [Grundlebensmittel] {
        let url = Bundle(for: PlanStore.self).url(forResource: Grundlebensmittel.dateiname, withExtension: "json")
            ?? Bundle.main.url(forResource: Grundlebensmittel.dateiname, withExtension: "json")
        let data = try Data(contentsOf: try XCTUnwrap(url, "grundlebensmittel.json fehlt im App-Paket"))
        return try Grundlebensmittel.laden(aus: data)
    }

    func testLaedtMitMindestensZweihundertfuenfzigEintraegen() throws {
        let l = try liste()
        XCTAssertGreaterThanOrEqual(l.count, 250)
        for e in l {
            XCTAssertFalse(e.name.trimmingCharacters(in: .whitespaces).isEmpty)
            XCTAssertFalse(e.synonyme.contains { $0.trimmingCharacters(in: .whitespaces).isEmpty })
        }
    }

    func testKeineDoppeltenNamenOderSynonyme() throws {
        var gesehen: [String: String] = [:]
        for e in try liste() {
            for text in [e.name] + e.synonyme {
                let k = Grundlebensmittel.schluessel(text)
                if let vorher = gesehen[k] {
                    XCTFail("Doppelt: „\(text)“ bei „\(e.name)“ und schon bei „\(vorher)“")
                }
                gesehen[k] = e.name
            }
        }
    }

    func testDecktPruefsatzBegriffeAb() throws {
        let alle = Set(try liste().flatMap { $0.alleSchluessel })
        let begriffe = ["Apfel", "Banane", "Kartoffel", "Reis", "Nudeln", "Brot", "Milch", "Ei", "Quark", "Butter",
                        "Käse", "Haferflocken", "Hähnchenbrust", "Lachs", "Thunfisch", "Tomate", "Gurke", "Karotte",
                        "Zwiebel", "Linsen", "Joghurt", "Mehl", "Spinat", "Brokkoli", "Avocado", "Mandeln",
                        "Olivenöl", "Hackfleisch", "Honig", "Zucker", "Salz", "Mais", "Paprika", "Spargel", "Tofu",
                        "Vollmilch", "Magerquark", "Vollkornbrot"]
        for b in begriffe {
            XCTAssertTrue(alle.contains(Grundlebensmittel.schluessel(b)), "Nicht abgedeckt: \(b)")
        }
    }
}
