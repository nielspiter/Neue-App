import XCTest
import PhotoCore
@testable import Wiederwert

/// Paket WW-0004 (Bauplan WW-3): Marke, Größe, Zustand als Auswahlzeilen (nahe Fassung, hinter `NewSurface`).
/// Belegregel: ohne Beleg oder Bestätigung „bitte wählen“, nie ein erfundener Wert. Zustand als feste Liste.
final class FactPickTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    private func row(_ field: FactPick.Field, _ analysis: ResaleAnalysis, confirmed: Set<String> = []) throws -> FactPick.Row {
        try XCTUnwrap(FactPick.rows(analysis, confirmed: confirmed).first { $0.field == field })
    }

    /// Immer drei Zeilen in fester Reihenfolge.
    func testRowsOrder() throws {
        XCTAssertEqual(FactPick.rows(try demo(), confirmed: []).map(\.field), [.brand, .size, .condition])
    }

    // MARK: „bitte wählen“ ohne Beleg

    /// Marke ohne Fundstelle im Foto und ohne Bestätigung: „bitte wählen“, der Markenname steht nirgends in der Zeile.
    func testBrandWithoutProofShowsChoose() throws {
        var analysis = try demo()
        analysis.evidence?.brand = ""
        let brand = try row(.brand, analysis)
        XCTAssertNil(brand.value)
        XCTAssertFalse(brand.isConfirmed)
        XCTAssertEqual(brand.shownValue, T("pick.choose"))
        XCTAssertFalse(brand.shownValue.contains("Lindholm"))
    }

    /// Marke mit Fundstelle, aber unsicher erkannt: ebenfalls „bitte wählen“.
    func testLowConfidenceBrandShowsChoose() throws {
        var analysis = try demo()
        analysis.brandConfidence = "low"
        XCTAssertNil(try row(.brand, analysis).value)
    }

    /// Keine Größe erkannt (Demo-Teil): „bitte wählen“.
    func testMissingSizeShowsChoose() throws {
        let size = try row(.size, try demo())
        XCTAssertNil(size.value)
        XCTAssertEqual(size.shownValue, T("pick.choose"))
    }

    /// Größe ohne Fundstelle („nicht erkennbar“): „bitte wählen“, nicht der Wert der KI.
    func testUnprovenSizeShowsChoose() throws {
        var analysis = try demo()
        analysis.item.size = "M"
        analysis.evidence?.size = ""
        XCTAssertNil(try row(.size, analysis).value)
    }

    /// Belegte Marke steht als Wert da, ist aber erst nach dem Antippen bzw. dem Sammel-Knopf bestätigt.
    func testProvenBrandShowsValue() throws {
        let brand = try row(.brand, try demo())
        XCTAssertEqual(brand.value, "Lindholm Strick")
        XCTAssertFalse(brand.isConfirmed)
        XCTAssertTrue(try row(.brand, try demo(), confirmed: ["brand"]).isConfirmed)
    }

    /// Eine unbelegte Marke erscheint erst, wenn der Verkäufer sie übernimmt.
    func testConfirmingUnprovenBrandShowsIt() throws {
        var analysis = try demo()
        analysis.evidence?.brand = ""
        let options = FactPick.options(.brand, analysis: analysis, confirmed: [], canCorrect: false)
        XCTAssertTrue(options.contains(.confirm("Lindholm Strick")))
        let confirmed = FactPick.applying(.confirm("Lindholm Strick"), field: .brand, to: [])
        XCTAssertEqual(confirmed, ["brand"])
        let brand = try row(.brand, analysis, confirmed: confirmed)
        XCTAssertEqual(brand.value, "Lindholm Strick")
        XCTAssertTrue(brand.isConfirmed)
    }

    /// Selbst eingetippte Größe (Rückfrage „Größe fehlt“) gilt als Beleg und steht als Wert da.
    func testTypedSizeShowsValue() throws {
        let analysis = PriceStep.withSize(try demo(), size: "L")
        XCTAssertEqual(try row(.size, analysis).value, "L")
    }

    // MARK: Ohne Marke / ohne Größe

    /// Ohne erkannte Marke: „Ohne Marke“ wählbar; danach steht das in der Zeile, und nichts wird als Marke bestätigt.
    func testWithoutBrand() throws {
        var analysis = try demo()
        analysis.item.brand = ""
        let options = FactPick.options(.brand, analysis: analysis, confirmed: [], canCorrect: true)
        XCTAssertEqual(options, [.withoutValue, .change])
        let confirmed = FactPick.applying(.withoutValue, field: .brand, to: [])
        XCTAssertFalse(confirmed.contains("brand"))
        let brand = try row(.brand, analysis, confirmed: confirmed)
        XCTAssertEqual(brand.value, T("pick.brand.none"))
        XCTAssertTrue(brand.isConfirmed)
        XCTAssertFalse(Selling.backing(analysis, confirmed: confirmed).brand)
    }

    /// Eine im Foto belegte Marke lässt sich ändern, aber nicht einfach weglassen; ohne neue Auswertung kein „Ändern“.
    func testProvenBrandOptions() throws {
        let analysis = try demo()
        XCTAssertEqual(FactPick.options(.brand, analysis: analysis, confirmed: [], canCorrect: true),
                       [.confirm("Lindholm Strick"), .change])
        XCTAssertEqual(FactPick.options(.brand, analysis: analysis, confirmed: ["brand"], canCorrect: false), [.unconfirm])
        XCTAssertEqual(FactPick.applying(.unconfirm, field: .brand, to: ["brand", "condition"]), ["condition"])
    }

    // MARK: Zustand als feste Liste

    /// Die Stufen sind fest, von neu bis stark getragen, und genau die Wahl im Menü.
    func testConditionIsFixedList() throws {
        XCTAssertEqual(FactPick.grades, ["new_with_tags", "very_good", "good", "fair", "poor"])
        let options = FactPick.options(.condition, analysis: try demo(), confirmed: [], canCorrect: true)
        XCTAssertEqual(options, FactPick.grades.map { FactPick.Option.grade($0) })
        let titles = FactPick.grades.map { FactPick.title(.grade($0), field: .condition) }
        XCTAssertFalse(titles.contains(""))
        XCTAssertEqual(Set(titles).count, titles.count)
    }

    /// Zustand der Auswertung steht als Wert da; eine unbekannte Stufe wird nicht zu „Gut“, sondern bleibt „bitte wählen“.
    func testConditionValue() throws {
        var analysis = try demo()
        XCTAssertEqual(try row(.condition, analysis).value, T("condition.very_good"))
        analysis.condition.grade = "excellent"
        XCTAssertNil(try row(.condition, analysis).value)
    }

    /// Eine Stufe wählen bestätigt den Zustand und geht so ins Inserat.
    func testPickingGrade() throws {
        let analysis = try demo()
        let confirmed = FactPick.applying(.grade("good"), field: .condition, to: [])
        XCTAssertEqual(confirmed, ["condition"])
        let changed = FactPick.withCondition(analysis, grade: "good")
        XCTAssertEqual(changed.condition.grade, "good")
        XCTAssertEqual(changed.condition.flaws, analysis.condition.flaws)
        XCTAssertEqual(try row(.condition, changed, confirmed: confirmed).value, T("condition.good"))
        let text = Selling.listing(changed, for: .vinted, price: nil, confirmed: confirmed).text
        XCTAssertTrue(text.contains(T("condition.good")))
    }

    // MARK: Schalter aus

    /// Ohne Wahl (immer so bei ausgeschaltetem Schalter) bleibt die Auswertung gleich, und damit Entwurf und Angaben.
    func testNoChoiceLeavesAnalysisUnchanged() throws {
        let analysis = try demo()
        XCTAssertEqual(FactPick.withCondition(analysis, grade: nil), analysis)
        XCTAssertEqual(FactPick.withCondition(analysis, grade: "excellent"), analysis)
        for platform in ListingPlatform.allCases {
            let before = Selling.listing(analysis, for: platform, price: 30)
            let after = Selling.listing(FactPick.withCondition(analysis, grade: nil), for: platform, price: 30)
            XCTAssertEqual(before.title, after.title)
            XCTAssertEqual(before.text, after.text)
        }
        XCTAssertEqual(Selling.factsToConfirm(FactPick.withCondition(analysis, grade: nil)), Selling.factsToConfirm(analysis))
        // „Ändern oder ergänzen“ öffnet nur das Blatt und ändert keine Bestätigung.
        XCTAssertEqual(FactPick.applying(.change, field: .size, to: ["kind"]), ["kind"])
    }

    /// WW-0273 (Stufe A): Ab Werk ist der Schalter an, die Auswahlzeilen der nahen Fassung erscheinen für alle;
    /// ohne Freigabe (Rückweg) wieder aus.
    func testSwitchOnByDefaultAfterRelease() throws {
        let suite = "FactPickTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        XCTAssertTrue(NewSurface.isOn(defaults: defaults))
        XCTAssertFalse(NewSurface.isOn(defaults: defaults, released: false))
    }
}
