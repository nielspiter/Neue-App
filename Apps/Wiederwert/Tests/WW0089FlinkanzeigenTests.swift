import XCTest
@testable import Wiederwert

/// WW-0089: Flinkanzeigen als Börse (DE). Wählbar, nicht vorausgewählt; alles Unbelegte als unbelegt markiert, keine
/// erfundenen Börsen-Wörter, nur feste Adressen. Reine Daten, keine Uhr beteiligt.
final class WW0089FlinkanzeigenTests: XCTestCase {
    private let boerse = Boerse.flinkanzeigen

    func testDatenEhrlich() {
        XCTAssertEqual(boerse.id, .flinkanzeigen)
        XCTAssertEqual(boerse.name, "Flinkanzeigen")
        XCTAssertEqual(boerse.countries, [.de])
        XCTAssertNil(boerse.platform, "keine Plattform mit Gebühren/Porto: neutraler Text")
        XCTAssertEqual(boerse.words, BoerseWords(), "keine erfundenen Wörter")
        XCTAssertTrue(boerse.unverified.isSuperset(of: [.fieldOrder, .conditionWords, .shippingWords, .priceWords, .appLink]))
        XCTAssertEqual(boerse.webLink.host, "www.flinkanzeigen.de")
        XCTAssertNil(boerse.webLink.query, "keine Daten in der Adresse")
        XCTAssertTrue(boerse.fields.contains(.location))
    }

    func testWaehlbarAberNichtVorausgewaehlt() {
        XCTAssertEqual(Boerse.preselected(for: .de), [.kleinanzeigen, .vinted, .ebay], "Vorauswahl unverändert")
        XCTAssertTrue(Boerse.offered(for: .de).map(\.id).contains(.flinkanzeigen))
        XCTAssertEqual(Boerse.all.map(\.id), Boerse.ID.allCases)
        XCTAssertEqual(Boerse.find(.flinkanzeigen), boerse)
    }

    func testAssistentZeigtEigenenText() {
        let facts = BoerseItemFacts(title: "Federmäppchen blau", description: "Gut erhalten.", conditionGrade: "good",
                                    conditionText: "Gut", categoryPath: nil, price: 8, priceKind: .negotiable, ships: true,
                                    parcel: "Päckchen S", zip: "10115")
        let steps = BoerseAssistant.steps(for: boerse, facts: facts)
        XCTAssertFalse(steps.isEmpty)
        XCTAssertFalse(steps.contains { $0.source == .boerseWord }, "unbelegt: nie als belegtes Börsen-Wort")
        XCTAssertEqual(steps.first { $0.field == .title }?.value, "Federmäppchen blau")
    }

    func testGespeicherteWahlBleibtLesbar() {
        XCTAssertEqual(BoerseListed.ids("flinkanzeigen,ebay"), [.ebay, .flinkanzeigen])
    }
}
