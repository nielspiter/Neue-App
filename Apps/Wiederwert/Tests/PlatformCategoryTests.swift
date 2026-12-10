import XCTest
import PhotoCore
@testable import Wiederwert

/// Paket WW-0011: Kategoriepfad je Teil für Kleinanzeigen und Vinted (nahe Fassung, hinter `NewSurface`).
/// Zuordnung aus `item.category` und `item.audience`; unbekannt heißt „bitte wählen“, nie geraten.
final class PlatformCategoryTests: XCTestCase {
    override func setUp() {
        super.setUp()
        PlatformCategory.checkedForTests = true  // WW-0273: Pfad-Regeln wie nach der Prüfung
    }

    override func tearDown() {
        PlatformCategory.checkedForTests = false
        super.tearDown()
    }

    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    /// Demo-Teil als Damen-Jeans.
    private func womensJeans() throws -> ResaleAnalysis {
        var analysis = try demo()
        analysis.item.category = "Jeans"
        analysis.item.audience = "women"
        return analysis
    }

    // MARK: Zuordnung

    /// Das Wort der KI ergibt die Art, auch bei zusammengesetzten Wörtern; die Reihenfolge der Regeln entscheidet.
    func testKindFromCategoryWord() {
        let cases: [(String, PlatformCategory.Kind)] = [
            ("Jeans", .jeans), ("Bootcut-Jeans", .jeans), ("Baggy Jeans", .jeans),
            ("Jeansjacke", .jacketCoat), ("Jeansrock", .skirt), ("Jeanshemd", .shirtBlouse),
            ("Strickjacke", .knit), ("Sweatshirt", .knit), ("Strickpullover", .knit), ("Hoodie", .knit),
            ("T-Shirt", .top), ("Bluse", .shirtBlouse), ("Kleid", .dress), ("Blazer", .blazerSuit),
            ("Wintermantel", .jacketCoat), ("Daunenweste", .jacketCoat), ("Down jacket", .jacketCoat),
            ("Leggings", .trousers), ("skirt", .skirt), ("Trainingsjacke", .sportswear),
            ("Chelsea Boots", .boots), ("Sneaker", .sneakers), ("Halbschuhe", .shoes),
            ("Handschuhe", .accessory), ("Seidentuch", .accessory), ("Handtasche", .bag), ("Sporttasche", .bag)
        ]
        for (word, kind) in cases {
            XCTAssertEqual(PlatformCategory.suggestedKind(category: word), kind, word)
        }
    }

    /// Damen-Jeans: Pfad je Plattform aus der Tabelle.
    func testPathsPerPlatform() throws {
        let analysis = try womensJeans()
        XCTAssertEqual(PlatformCategory.path(analysis, confirmed: [], platform: .kleinanzeigen),
                       "Mode & Beauty > Damenbekleidung > Jeans")
        XCTAssertEqual(PlatformCategory.path(analysis, confirmed: [], platform: .vinted), "Damen > Kleidung > Jeans")
        XCTAssertNil(PlatformCategory.path(analysis, confirmed: [], platform: .ebay), "eBay gehört nicht zu WW-0011")
        XCTAssertFalse(PlatformCategory.supports(.ebay))
    }

    /// Herren-Schuhe und Taschen: Taschen brauchen bei Kleinanzeigen keinen Bereich, bei Vinted schon.
    func testShoesAndBags() {
        XCTAssertEqual(PlatformCategory.path(kind: .sneakers, audience: .men, platform: .vinted), "Herren > Schuhe > Sneaker")
        XCTAssertEqual(PlatformCategory.path(kind: .boots, audience: .women, platform: .kleinanzeigen), "Mode & Beauty > Damenschuhe")
        XCTAssertEqual(PlatformCategory.path(kind: .bag, audience: nil, platform: .kleinanzeigen), "Mode & Beauty > Taschen & Accessoires")
        XCTAssertNil(PlatformCategory.path(kind: .bag, audience: nil, platform: .vinted))
    }

    /// Kinder: Mädchen oder Jungen wählt der Verkäufer; „kids“ allein legt nichts fest.
    func testKids() {
        XCTAssertNil(PlatformCategory.suggestedAudience("kids"))
        XCTAssertEqual(PlatformCategory.path(kind: .dress, audience: .girls, platform: .vinted), "Kinder > Mädchen")
        XCTAssertEqual(PlatformCategory.path(kind: .jeans, audience: .boys, platform: .kleinanzeigen),
                       "Familie, Kind & Baby > Baby- & Kinderkleidung")
        XCTAssertNil(PlatformCategory.path(kind: .dress, audience: .boys, platform: .vinted))
    }

    /// Jeder Pfad, den die Tabelle liefert, ist nicht leer und beginnt mit dem obersten Bereich der Plattform.
    func testEveryPathStartsAtTop() {
        for kind in PlatformCategory.Kind.allCases {
            for audience in PlatformCategory.Audience.allCases {
                if let path = PlatformCategory.path(kind: kind, audience: audience, platform: .kleinanzeigen) {
                    XCTAssertTrue(path.hasPrefix("Mode & Beauty > ") || path.hasPrefix("Familie, Kind & Baby > "), path)
                }
                if let path = PlatformCategory.path(kind: kind, audience: audience, platform: .vinted) {
                    XCTAssertTrue(["Damen", "Herren", "Kinder"].contains { path.hasPrefix($0 + " > ") }, path)
                }
            }
        }
    }

    // MARK: Unbekannt: „bitte wählen“, nie geraten

    /// Unbekanntes oder leeres Wort, bewusst offene Wörter (Jumpsuit, Badeanzug): keine Art, kein Pfad, keine Zeile im Text.
    func testUnknownCategoryShowsChoose() throws {
        for word in ["Lampe", "", "  ", "Jumpsuit", "Badeanzug", "Kinderkleidung"] {
            XCTAssertNil(PlatformCategory.suggestedKind(category: word), word)
            var analysis = try womensJeans()
            analysis.item.category = word
            for platform in [ListingPlatform.kleinanzeigen, .vinted] {
                let row = PlatformCategory.row(analysis, confirmed: [], platform: platform)
                XCTAssertNil(row.value, word)
                XCTAssertFalse(row.isChosen)
                XCTAssertEqual(row.shownValue, T("pick.choose"))
                XCTAssertNil(PlatformCategory.listingLine(analysis, confirmed: [], platform: platform), word)
            }
        }
    }

    /// Art bekannt, Bereich offen (Demo-Teil: Strickpullover, „unisex“): Kleidung bleibt „bitte wählen“.
    func testUnknownAudienceShowsChoose() throws {
        let analysis = try demo()
        XCTAssertEqual(PlatformCategory.kind(analysis, confirmed: []), .knit)
        XCTAssertNil(PlatformCategory.audience(analysis, confirmed: []))
        XCTAssertNil(PlatformCategory.row(analysis, confirmed: [], platform: .vinted).value)
        XCTAssertNil(PlatformCategory.row(analysis, confirmed: [], platform: .kleinanzeigen).value)
    }

    /// Herren-Kleid gibt es in der Tabelle nicht: kein erfundener Pfad.
    func testMissingCombinationShowsChoose() throws {
        var analysis = try demo()
        analysis.item.category = "Kleid"
        analysis.item.audience = "men"
        XCTAssertNil(PlatformCategory.path(analysis, confirmed: [], platform: .vinted))
        XCTAssertNil(PlatformCategory.path(analysis, confirmed: [], platform: .kleinanzeigen))
    }

    // MARK: Auswahlzeile

    /// Der Verkäufer wählt den Bereich: Aus „bitte wählen“ wird ein Pfad mit Haken; andere Bestätigungen bleiben.
    func testChoosingAudienceFillsRow() throws {
        let analysis = try demo()
        let options = PlatformCategory.options(analysis, confirmed: ["brand"], platform: .vinted)
        XCTAssertTrue(options.contains(.audience(.women)))
        XCTAssertFalse(options.contains(.suggestion), "ohne eigene Wahl nichts zurückzusetzen")
        let confirmed = PlatformCategory.applying(.audience(.women), to: ["brand"])
        XCTAssertEqual(confirmed, ["brand", "pcat.for.women"])
        let row = PlatformCategory.row(analysis, confirmed: confirmed, platform: .vinted)
        XCTAssertEqual(row.value, "Damen > Kleidung > Pullover & Sweatshirts")
        XCTAssertTrue(row.isChosen)
        XCTAssertEqual(row.label, T("pcat.label", "Vinted"))
    }

    /// Eine neue Art ersetzt die alte; „Vorschlag der App nehmen“ verwirft nur die eigene Wahl.
    func testChoosingKindAndReset() throws {
        let analysis = try womensJeans()
        var confirmed = PlatformCategory.applying(.kind(.skirt), to: ["size"])
        confirmed = PlatformCategory.applying(.kind(.dress), to: confirmed)
        XCTAssertEqual(PlatformCategory.chosenKind(confirmed), .dress)
        XCTAssertEqual(confirmed.filter { $0.hasPrefix(PlatformCategory.kindPrefix) }.count, 1)
        XCTAssertEqual(PlatformCategory.path(analysis, confirmed: confirmed, platform: .kleinanzeigen),
                       "Mode & Beauty > Damenbekleidung > Kleider")
        XCTAssertTrue(PlatformCategory.options(analysis, confirmed: confirmed, platform: .kleinanzeigen).contains(.suggestion))
        let reset = PlatformCategory.applying(.suggestion, to: confirmed)
        XCTAssertEqual(reset, ["size"])
        XCTAssertEqual(PlatformCategory.path(analysis, confirmed: reset, platform: .kleinanzeigen),
                       "Mode & Beauty > Damenbekleidung > Jeans")
    }

    /// Mit Bereich Herren bietet die Auswahl keine Art an, die es dort nicht gibt (Kleider, Röcke).
    func testOptionsOnlyOfferExistingKinds() throws {
        var analysis = try womensJeans()
        analysis.item.audience = "men"
        let options = PlatformCategory.options(analysis, confirmed: [], platform: .vinted)
        XCTAssertFalse(options.contains(.kind(.dress)))
        XCTAssertFalse(options.contains(.kind(.skirt)))
        XCTAssertFalse(options.contains(.kind(.jeans)), "die aktuelle Art steht nicht noch einmal da")
        XCTAssertTrue(options.contains(.kind(.trousers)))
        XCTAssertTrue(PlatformCategory.options(analysis, confirmed: [], platform: .ebay).isEmpty)
        for option in options {
            XCTAssertFalse(PlatformCategory.title(option).isEmpty)
        }
    }

    // MARK: Übergabetext

    /// Mit Schalter nennt der Übergabetext die Kategorie der gewählten Plattform; ohne Schalter bleibt er wie bisher.
    func testHandoverTextNamesCategory() throws {
        let item = ClosetItem(analysis: try womensJeans(), photo: Data([1]), strategy: .fair)
        let kleinanzeigen = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .kleinanzeigen, shipping: .unset, newSurface: true))
        XCTAssertTrue(kleinanzeigen.text.contains(T("listing.f.category", "Mode & Beauty > Damenbekleidung > Jeans")), kleinanzeigen.text)
        let vinted = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .vinted, shipping: .unset, newSurface: true))
        XCTAssertTrue(vinted.text.contains(T("listing.f.category", "Damen > Kleidung > Jeans")), vinted.text)
        for platform in ListingPlatform.allCases {
            let off = try XCTUnwrap(Selling.handoverPayload(for: item, platform: platform, shipping: .unset, newSurface: false))
            XCTAssertFalse(off.text.contains(T("listing.f.category", "")), "ohne Schalter wie bisher: \(platform.name)")
        }
        let ebay = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .ebay, shipping: .unset, newSurface: true))
        XCTAssertFalse(ebay.text.contains(T("listing.f.category", "")))
    }

    /// Die Wahl am Teil (gespeicherte Bestätigungen) gilt auch in der Übergabe aus dem Stapel.
    func testHandoverUsesStoredChoice() throws {
        let item = ClosetItem(analysis: try demo(), photo: Data([1]), strategy: .fair)
        let before = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .vinted, shipping: .unset, newSurface: true))
        XCTAssertFalse(before.text.contains(T("listing.f.category", "")), "Bereich offen: keine Zeile")
        item.confirmedFacts = PlatformCategory.applying(.audience(.men), to: item.confirmedFacts)
        let after = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .vinted, shipping: .unset, newSurface: true))
        XCTAssertTrue(after.text.contains(T("listing.f.category", "Herren > Kleidung > Pullover & Sweatshirts")), after.text)
    }
}
