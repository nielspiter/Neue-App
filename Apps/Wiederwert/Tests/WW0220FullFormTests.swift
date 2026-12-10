import XCTest
@testable import Wiederwert

/// WW-0220: Anzeige je Börse als volles Formular – fehlende Felder eintragen, nur in dieser Anzeige; Hinweis „bestehende
/// Anzeige öffnen“ bei „Änderung übernehmen“.
final class WW0220FullFormTests: XCTestCase {
    private func step(_ field: BoerseField, _ value: String) -> BoerseStep {
        BoerseStep(field: field, value: value, source: .appText, copies: true)
    }

    func testFehlendesFeldEintragen() {
        let boerse = Boerse.find(.vinted)
        let proposal = [step(.title, "Pullover")].filter { boerse.fields.contains($0.field) }
        XCTAssertTrue(BoerseDrafts.missing(proposal, boerse: boerse).contains(.price) == boerse.fields.contains(.price))
        let draft = BoerseDrafts.overriding(nil, field: .price, value: "25", proposal: proposal)
        XCTAssertEqual(draft.overrides[BoerseField.price.rawValue], "25", "Feld fehlte im Vorschlag: eigener Wert")
        let shown = BoerseDrafts.applying(proposal, draft: draft, boerse: boerse)
        if boerse.fields.contains(.price) {
            XCTAssertEqual(shown.first { $0.field == .price }?.value, "25")
            XCTAssertFalse(BoerseDrafts.missing(shown, boerse: boerse).contains(.price))
            let order = shown.compactMap { boerse.fields.firstIndex(of: $0.field) }
            XCTAssertEqual(order, order.sorted(), "Reihenfolge wie im Formular")
        }
        XCTAssertEqual(BoerseDrafts.applying(proposal, draft: draft), proposal, "ohne Börse wie bisher")
    }

    func testFotosUndFarbeNieAlsFehlend() {
        for id in Boerse.ID.allCases {
            let missing = BoerseDrafts.missing([], boerse: Boerse.find(id))
            XCTAssertFalse(missing.contains(.photos) || missing.contains(.color), "\(id)")
        }
    }

    func testTexteUndEinstiege() throws {
        for key in ["ads.fromPrefs", "ads.missing.header", "ads.missing", "ads.fill", "ads.fill.a11y", "ads.editAll",
                    "assist.existing", "ads.own"] {
            XCTAssertNotEqual(T(key), key, key)
        }
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let views = try? String(contentsOf: app.appendingPathComponent("Sources/Views/PreviewFlowViews.swift"), encoding: .utf8),
              let other = try? String(contentsOf: app.appendingPathComponent("Sources/Views/OtherViews.swift"), encoding: .utf8)
        else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertTrue(views.contains("BoerseDrafts.applying(base, draft: draft, boerse: Boerse.find(id))"))
        XCTAssertTrue(views.contains("let others: [Boerse.ID] = editAll ? editTargets.filter"))
        XCTAssertTrue(views.contains("draft: item.draft(on: id), boerse: Boerse.find(id))"), "Nach dem Übergeben rechnet wie die Einstell-Hilfe")
        XCTAssertFalse(other.contains("currency: \"EUR\")"), "Einnahmen neu in der Währung der Sachen")
    }
}
