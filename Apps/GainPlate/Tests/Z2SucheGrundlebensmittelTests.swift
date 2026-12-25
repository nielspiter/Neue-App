import XCTest
@testable import GainPlate

/// Paket GP-0002: In der deutschen Suche (`GermanFoodSearch`) stehen Grundlebensmittel vor Wortanfang-Treffern.
/// Die 18 „Falle“-Fälle aus `docs/suche-pruefsatz.json` mit erfundenen Einträgen (keine BLS-Daten), gerankt mit der
/// mitgelieferten Grundlebensmittel-Liste (`Resources/grundlebensmittel.json`, GP-0008).
final class Z2SucheGrundlebensmittelTests: XCTestCase {

    private struct Falle {
        let id: String
        let begriff: String
        let erwartet: String
        /// Einträge, die nicht vor `erwartet` stehen dürfen; `true` = im Datensatz als Grundlebensmittel markiert.
        let nichtOben: [(String, Bool)]
    }

    private static let faelle: [Falle] = [
        Falle(id: "s006", begriff: "Brot", erwartet: "Mischbrot, Weizen-Roggen",
              nichtOben: [("Brötchen, Weizen", true), ("Brotaufstrich", false)]),
        Falle(id: "s007", begriff: "Milch", erwartet: "Vollmilch, 3,5 % Fett",
              nichtOben: [("Milchschokolade", false), ("Milchreis", true), ("Kondensmilch, 10 % Fett", true)]),
        Falle(id: "s011", begriff: "Käse", erwartet: "Schnittkäse, Gouda",
              nichtOben: [("Käsekuchen", false), ("Käsespätzle", false), ("Käsesoße", false), ("Hüttenkäse", true)]),
        Falle(id: "s014", begriff: "Lachs", erwartet: "Lachs, roh",
              nichtOben: [("Lachsschinken", false), ("Lachsersatz", false)]),
        Falle(id: "s022", begriff: "Mehl", erwartet: "Weizenmehl, Type 405",
              nichtOben: [("Mehlschwitze", false), ("Mehlspeise", false)]),
        Falle(id: "s057", begriff: "Wasser", erwartet: "Trinkwasser",
              nichtOben: [("Wassermelone", true), ("Tonic Water", false), ("Mineralwasser, still", true)]),
        Falle(id: "s062", begriff: "Tee", erwartet: "Tee, schwarz, Aufguss",
              nichtOben: [("Teewurst", false), ("Eistee", false), ("Teegebäck", false)]),
        Falle(id: "s066", begriff: "Cola", erwartet: "Cola, koffeinhaltig, mit Zucker",
              nichtOben: [("Schokolade", false), ("Cola-Fruchtgummi", false)]),
        Falle(id: "s069", begriff: "Bier", erwartet: "Bier, Vollbier, hell",
              nichtOben: [("Bierschinken", false), ("Biersoße", false)]),
        Falle(id: "s119", begriff: "Nuss", erwartet: "Haselnuss, roh",
              nichtOben: [("Nuss-Nougat-Creme", false), ("Nussecke", false)]),
        Falle(id: "s120", begriff: "Eier", erwartet: "Eier, Huhn, ganz",
              nichtOben: [("Eierlikör", false), ("Eiernudeln", true)]),
        Falle(id: "s131", begriff: "Trauben", erwartet: "Weintrauben, roh",
              nichtOben: [("Traubenzucker", false), ("Traubensaft", true)]),
        Falle(id: "s137", begriff: "Olive", erwartet: "Oliven, grün",
              nichtOben: [("Olivenöl", true)]),
        Falle(id: "s169", begriff: "Semmel", erwartet: "Semmel (Weizenbrötchen)",
              nichtOben: [("Semmelknödel", false), ("Semmelbrösel", true)]),
        Falle(id: "s175", begriff: "Rahm", erwartet: "Rahm, süß (Schlagsahne)",
              nichtOben: [("Rahmspinat", false), ("Sauerrahm", true)]),
        Falle(id: "s227", begriff: "honig", erwartet: "Honig",
              nichtOben: [("Honigmelone", true)]),
        Falle(id: "s228", begriff: "zucker", erwartet: "Haushaltszucker",
              nichtOben: [("Zuckermais", true), ("Zuckerschoten", false)]),
        Falle(id: "s230", begriff: "mais", erwartet: "Zuckermais, roh",
              nichtOben: [("Maiskeimöl", false), ("Maismehl", true)])
    ]

    private func liste() throws -> [Grundlebensmittel] {
        let url = Bundle(for: PlanStore.self).url(forResource: Grundlebensmittel.dateiname, withExtension: "json")
            ?? Bundle.main.url(forResource: Grundlebensmittel.dateiname, withExtension: "json")
        let data = try Data(contentsOf: try XCTUnwrap(url, "grundlebensmittel.json fehlt im App-Paket"))
        return try Grundlebensmittel.laden(aus: data)
    }

    private func eintraege(_ fall: Falle) -> [GermanFood] {
        // Der erwartete Eintrag steht absichtlich nicht als Grundlebensmittel markiert, die Fallen teils schon.
        var foods = [GermanFood(id: "\(fall.id)-0", name: fall.erwartet)]
        for (index, (name, basic)) in fall.nichtOben.enumerated() {
            foods.append(GermanFood(id: "\(fall.id)-\(index + 1)", name: name, isBasic: basic ? true : nil))
        }
        return foods
    }

    func testAlleFallenFaelleSindAbgedeckt() throws {
        struct Satz: Decodable { let faelle: [Fall] }
        struct Fall: Decodable { let id: String; let notiz: String }
        let url = Bundle(for: Z2SucheGrundlebensmittelTests.self).url(forResource: "suche-pruefsatz", withExtension: "json")
        let data = try Data(contentsOf: try XCTUnwrap(url, "suche-pruefsatz.json fehlt im Test-Paket"))
        let fallen = Set(try JSONDecoder().decode(Satz.self, from: data).faelle
            .filter { $0.notiz.contains("Falle") }.map { $0.id })
        XCTAssertEqual(fallen.count, 18)
        XCTAssertEqual(Set(Self.faelle.map { $0.id }), fallen)
    }

    func testGrundlebensmittelVorWortanfangTreffern() throws {
        let l = try liste()
        for fall in Self.faelle {
            let result = GermanFoodSearch.rank(fall.begriff, in: eintraege(fall), grundlebensmittel: l).map { $0.name }
            XCTAssertEqual(result.first, fall.erwartet, "\(fall.id) „\(fall.begriff)“: \(result)")
            guard let erwartet = result.firstIndex(of: fall.erwartet) else { continue }
            for (falle, _) in fall.nichtOben {
                if let index = result.firstIndex(of: falle) {
                    XCTAssertLessThan(erwartet, index, "\(fall.id): „\(falle)“ steht vor „\(fall.erwartet)“")
                }
            }
        }
    }

    func testBeispieleAusDemAuftrag() throws {
        let l = try liste()
        let foods = [GermanFood(id: "1", name: "Mehlschwitze"), GermanFood(id: "2", name: "Weizenmehl"),
                     GermanFood(id: "3", name: "Milchreis", isBasic: true), GermanFood(id: "4", name: "Vollmilch"),
                     GermanFood(id: "5", name: "Honigmelone"), GermanFood(id: "6", name: "Honig")]
        func first(_ q: String) -> String? {
            GermanFoodSearch.rank(q, in: foods, grundlebensmittel: l).first?.name
        }
        XCTAssertEqual(first("mehl"), "Weizenmehl")
        XCTAssertEqual(first("milch"), "Vollmilch")
        XCTAssertEqual(first("honig"), "Honig")
    }

    func testGenauerTrefferBleibtVorn() throws {
        let foods = [GermanFood(id: "1", name: "Vollmilch"), GermanFood(id: "2", name: "Milch"),
                     GermanFood(id: "3", name: "Kuhmilch")]
        let result = GermanFoodSearch.rank("milch", in: foods, grundlebensmittel: try liste()).map { $0.name }
        XCTAssertEqual(result, ["Milch", "Kuhmilch", "Vollmilch"])
    }

    func testListeBringtKeineNeuenTreffer() throws {
        // „Semmel“ ist ein Suchwort von Brötchen, aber „Brötchen“ enthält „semmel“ nicht: kein Treffer (Synonym-Suche
        // ist ein eigenes Paket).
        let foods = [GermanFood(id: "1", name: "Brötchen")]
        XCTAssertTrue(GermanFoodSearch.rank("semmel", in: foods, grundlebensmittel: try liste()).isEmpty)
    }

    func testOhneListeBleibtAlteReihenfolge() {
        let foods = [GermanFood(id: "1", name: "Mehlschwitze"), GermanFood(id: "2", name: "Weizenmehl", isBasic: true)]
        XCTAssertEqual(GermanFoodSearch.rank("mehl", in: foods).map { $0.name }, ["Mehlschwitze", "Weizenmehl"])
        XCTAssertEqual(GermanFoodSearch.rank("mehl", in: foods, grundlebensmittel: []).map { $0.name },
                       ["Mehlschwitze", "Weizenmehl"])
    }

    func testKurzeEingabeOhneWortendeRegel() throws {
        // „tee“ hat nur 3 Zeichen: Eistee wird nicht hochgezogen, nur das gemeinte Grundlebensmittel (Schwarztee).
        let foods = [GermanFood(id: "1", name: "Teewurst"), GermanFood(id: "2", name: "Eistee"),
                     GermanFood(id: "3", name: "Schwarztee")]
        let result = GermanFoodSearch.rank("tee", in: foods, grundlebensmittel: try liste()).map { $0.name }
        XCTAssertEqual(result, ["Schwarztee", "Teewurst", "Eistee"])
    }
}
