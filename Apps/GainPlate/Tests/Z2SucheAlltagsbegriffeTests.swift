import XCTest
@testable import GainPlate

/// Paket GP-0044 (D182): Die Suche der neuen Oberfläche (`NewSearchLogic.basicSearch`, Stufe 1 und 2 gleich) nutzt die
/// Grundlebensmittel-Liste (`Resources/grundlebensmittel.json`): zehn Alltagsbegriffe finden das Grundlebensmittel auf Platz 1.
final class Z2SucheAlltagsbegriffeTests: XCTestCase {

    private func bundleData(_ name: String) throws -> Data {
        let url = Bundle(for: PlanStore.self).url(forResource: name, withExtension: "json")
            ?? Bundle.main.url(forResource: name, withExtension: "json")
        return try Data(contentsOf: try XCTUnwrap(url, "\(name).json fehlt im App-Paket"))
    }

    private func liste() throws -> [Grundlebensmittel] { try Grundlebensmittel.laden(aus: try bundleData(Grundlebensmittel.dateiname)) }
    private func foods() throws -> [BasicFood] { BasicFoods.decode(try bundleData(BasicFoods.resourceName)) }

    private let erwartet: [(String, String)] = [
        ("Milch", "Vollmilch"), ("Brot", "Roggenbrot"), ("Apfel", "Apfel"), ("Reis", "Reis, weiß, gekocht"),
        ("Ei", "Ei, roh"), ("Butter", "Butter, gesalzen"), ("Kartoffel", "Kartoffel, roh"), ("Banane", "Banane"),
        ("Joghurt", "Joghurt natur, 3,5 %"), ("Hähnchen", "Hähnchenbrust, roh")
    ]

    func testZehnAlltagsbegriffeFindenDasGrundlebensmittelAufPlatzEins() throws {
        let all = try foods()
        let l = try liste()
        XCTAssertEqual(erwartet.count, 10)
        for (begriff, name) in erwartet {
            let treffer = NewSearchLogic.basicSearch(begriff, in: all, language: "de", list: l).map { $0.de }
            XCTAssertEqual(treffer.first, name, "„\(begriff)“: \(treffer)")
        }
    }

    func testSuchwortMitLeerraumUndGrossKleinBleibtGleich() throws {
        let all = try foods()
        let l = try liste()
        XCTAssertEqual(NewSearchLogic.basicSearch("  BUTTER ", in: all, language: "de", list: l).first?.de, "Butter, gesalzen")
    }

    func testOhneListeBleibtDieAlteReihenfolge() throws {
        let all = try foods()
        XCTAssertEqual(NewSearchLogic.basicSearch("Butter", in: all, language: "de", list: []).map { $0.id },
                       BasicFoods.search("Butter", in: all, language: "de", limit: 10).map { $0.id })
    }

    func testListeBringtKeineNeuenTreffer() throws {
        let all = try foods()
        let l = try liste()
        for (begriff, _) in erwartet {
            let mit = Set(BasicFoods.search(begriff, in: all, language: "de", limit: 1000, grundlebensmittel: l).map { $0.id })
            let ohne = Set(BasicFoods.search(begriff, in: all, language: "de", limit: 1000).map { $0.id })
            XCTAssertEqual(mit, ohne, begriff)
        }
    }

    func testMitgelieferteListeLaedtUeberDieStatischeAbkuerzung() {
        XCTAssertGreaterThanOrEqual(Grundlebensmittel.alle.count, 250)
    }
}
