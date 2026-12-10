import XCTest
import PhotoCore
@testable import Wiederwert

/// Paket WW-0027: Randfälle des Inserat-Texts der neuen Oberfläche, je Plattform (Kleinanzeigen, Vinted, eBay).
/// Geprüft wird die reine Übergabe (`Selling.handoverPayload` mit `newSurface: true`), ohne Oberfläche und ohne den Schalter zu lesen.
/// Fälle: ohne Preis, „zu verschenken“, Preis ausgeblendet, eigene Textänderung plus Mängel, Kategorie ohne Pfad.
final class WW0027ListingEdgeCaseTests: XCTestCase {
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

    /// Ein Teil mit Preis (oder ohne), Preisart und Bestätigungen. Standard: Damen-Jeans, damit es Kategoriepfade gibt.
    private func item(price: Double = 0, origin: PriceOrigin = .none, kind: PriceKind? = nil, confirmed: Set<String> = [],
                      category: String = "Jeans", audience: String = "women") throws -> ClosetItem {
        var analysis = try demo()
        analysis.item.category = category
        analysis.item.audience = audience
        let item = ClosetItem(analysis: analysis, photo: Data([1, 2, 3]), strategy: .fair)
        item.askingPrice = price
        item.priceOrigin = origin.rawValue
        item.priceKind = kind
        item.confirmedFacts = confirmed
        if price > 0 { item.stage = .priced }
        return item
    }

    private func payload(_ item: ClosetItem, _ platform: ListingPlatform, showPrice: Bool = true,
                         edits: [String: String] = [:], newSurface: Bool = true) throws -> HandoverPayload {
        try XCTUnwrap(Selling.handoverPayload(for: item, platform: platform, showPrice: showPrice, edits: edits,
                                              editsOwner: item.id, shipping: .unset, newSurface: newSurface))
    }

    private var amount: String { Money.format(37, currency: "EUR") }
    /// Der Anfang jeder Preiszeile („Preis: “), egal ob Festpreis oder VB.
    private var pricePrefix: String { T("listing.f.price", "") }
    private var categoryPrefix: String { T("listing.f.category", "") }

    // MARK: Ohne Preis

    /// Bewusst ohne Preis: auf jeder Plattform keine Preiszeile und kein Betrag, die Lücke „Preis“ bleibt offen.
    func testNoPriceOnEveryPlatform() throws {
        for platform in ListingPlatform.allCases {
            for stored in [nil, PriceKind.fixed, .negotiable] as [PriceKind?] {
                let result = try payload(try item(kind: stored), platform)
                XCTAssertFalse(result.text.contains(pricePrefix), "\(platform.name) \(String(describing: stored)): \(result.text)")
                XCTAssertFalse(result.text.contains(T("listing.f.giveaway")), "\(platform.name): \(result.text)")
                XCTAssertTrue(result.gaps.contains(.price), "\(platform.name): Preis fehlt weiter")
            }
        }
    }

    /// Nur übernommene Orientierung ist kein Preis: kein Betrag im Text, Preis bleibt offen.
    func testOrientationOnlyIsNoPrice() throws {
        for platform in ListingPlatform.allCases {
            let result = try payload(try item(price: 37, origin: .orientation, kind: .fixed), platform)
            XCTAssertFalse(result.text.contains(pricePrefix), "\(platform.name): \(result.text)")
            XCTAssertFalse(result.text.contains(amount), "\(platform.name): \(result.text)")
            XCTAssertTrue(result.gaps.contains(.price), platform.name)
        }
    }

    // MARK: Zu verschenken

    /// Nur Kleinanzeigen schreibt „Zu verschenken“ (ohne Betrag) und hat dann keine Lücke beim Preis;
    /// Vinted und eBay lassen die Zeile weg, dort fehlt der Preis weiter.
    func testGiveawayPerPlatform() throws {
        let giveaway = try item(origin: .none, kind: .giveaway)
        let ka = try payload(giveaway, .kleinanzeigen)
        XCTAssertTrue(ka.text.contains(T("listing.f.giveaway")), ka.text)
        XCTAssertFalse(ka.text.contains(pricePrefix), ka.text)
        XCTAssertFalse(ka.gaps.contains(.price))
        for platform in [ListingPlatform.vinted, .ebay] {
            let result = try payload(giveaway, platform)
            XCTAssertFalse(result.text.contains(T("listing.f.giveaway")), "\(platform.name): \(result.text)")
            XCTAssertFalse(result.text.contains(pricePrefix), "\(platform.name): \(result.text)")
            XCTAssertTrue(result.gaps.contains(.price), platform.name)
        }
    }

    /// Setzt der Verkäufer später doch einen Preis, gilt das alte „zu verschenken“ nicht mehr: normale Preiszeile, überall.
    func testGiveawayIsDroppedWhenAPriceIsSetLater() throws {
        for platform in ListingPlatform.allCases {
            let result = try payload(try item(price: 37, origin: .own, kind: .giveaway), platform)
            XCTAssertFalse(result.text.contains(T("listing.f.giveaway")), "\(platform.name): \(result.text)")
            XCTAssertTrue(result.text.contains(T("listing.f.price", amount)), "\(platform.name): \(result.text)")
            XCTAssertFalse(result.gaps.contains(.price), platform.name)
        }
    }

    /// Alte Oberfläche: die gespeicherte Preisart zählt nicht, „zu verschenken“ schreibt nichts.
    func testGiveawayIsIgnoredWithoutNewSurface() throws {
        for platform in ListingPlatform.allCases {
            let result = try payload(try item(kind: .giveaway), platform, newSurface: false)
            XCTAssertFalse(result.text.contains(T("listing.f.giveaway")), "\(platform.name): \(result.text)")
        }
    }

    // MARK: Preis ausgeblendet

    /// Preisanzeige aus: der Preis bleibt am Teil, steht aber in keinem Text, auch nicht als Festpreis, VB oder „zu verschenken“.
    func testHiddenPriceIsNeverInTheText() throws {
        for platform in ListingPlatform.allCases {
            for kind in [PriceKind.fixed, .negotiable] {
                let result = try payload(try item(price: 37, origin: .own, kind: kind), platform, showPrice: false)
                XCTAssertFalse(result.text.contains(amount), "\(platform.name) \(kind): \(result.text)")
                XCTAssertFalse(result.text.contains(pricePrefix), "\(platform.name) \(kind): \(result.text)")
                XCTAssertTrue(result.gaps.contains(.price), "\(platform.name): ohne Preis im Text fehlt er")
            }
            let giveaway = try payload(try item(kind: .giveaway), platform, showPrice: false)
            XCTAssertFalse(giveaway.text.contains(T("listing.f.giveaway")), "\(platform.name): \(giveaway.text)")
            // Wieder einschalten: der Preis ist zurück (nichts wurde gelöscht).
            let shown = try payload(try item(price: 37, origin: .own, kind: .fixed), platform)
            XCTAssertTrue(shown.text.contains(amount), "\(platform.name): \(shown.text)")
        }
    }

    // MARK: Eigene Textänderung plus Mängel

    /// Eigener Text ohne die Mängel: genau eine Zeile „Mängel: …“ kommt dazu, sonst bleibt der eigene Text, je Plattform.
    /// Auch Preiszeile und Kategorie des Entwurfs kommen nicht zurück (der eigene Text ersetzt alles).
    func testOwnTextGetsFlawsAppended() throws {
        let flaws = try demo().condition.flaws.joined(separator: ", ")
        for platform in ListingPlatform.allCases {
            let item = try item(price: 37, origin: .own, kind: .negotiable, confirmed: ["condition"])
            let edits = ["\(platform.rawValue).text": "Mein eigener Text."]
            let result = try payload(item, platform, edits: edits)
            XCTAssertEqual(result.text, "Mein eigener Text.\n" + T("listing.f.flaws", flaws), platform.name)
            // Ein Entwurf einer anderen Plattform ändert nichts.
            let other = ListingPlatform.allCases.first { $0 != platform }!
            let foreign = try payload(item, platform, edits: ["\(other.rawValue).text": "Fremder Text."])
            XCTAssertFalse(foreign.text.contains("Fremder Text."), platform.name)
        }
    }

    /// Eigener Text, der den Mangel schon nennt (auch in anderer Schreibweise), bleibt unverändert; leerer eigener Text ergibt nur die Mängelzeile.
    func testOwnTextWithFlawsAndEmptyOwnText() throws {
        let flaws = try demo().condition.flaws.joined(separator: ", ")
        for platform in ListingPlatform.allCases {
            let item = try item(confirmed: ["condition"])
            let key = "\(platform.rawValue).text"
            let named = try payload(item, platform, edits: [key: "Mit LEICHTE KNÖTCHEN an den Ärmeln."])
            XCTAssertEqual(named.text, "Mit LEICHTE KNÖTCHEN an den Ärmeln.", platform.name)
            let empty = try payload(item, platform, edits: [key: ""])
            XCTAssertEqual(empty.text, T("listing.f.flaws", flaws), platform.name)
        }
    }

    /// Eigener Text, Preis ausgeblendet und „zu verschenken“ zusammen: nur der eigene Text plus Mängel, kein Preis.
    func testOwnTextWithHiddenPriceAndFlaws() throws {
        let flaws = try demo().condition.flaws.joined(separator: ", ")
        for platform in ListingPlatform.allCases {
            let item = try item(price: 37, origin: .own, kind: .fixed, confirmed: ["condition"])
            let result = try payload(item, platform, showPrice: false, edits: ["\(platform.rawValue).text": "Kurz und knapp."])
            XCTAssertEqual(result.text, "Kurz und knapp.\n" + T("listing.f.flaws", flaws), platform.name)
        }
    }

    /// Ohne bestätigten Zustand oder mit alter Oberfläche ergänzt die App nichts am eigenen Text.
    func testOwnTextUntouchedWithoutConfirmationOrSwitch() throws {
        for platform in ListingPlatform.allCases {
            let key = "\(platform.rawValue).text"
            let unconfirmed = try payload(try item(confirmed: ["kind"]), platform, edits: [key: "Nur mein Text."])
            XCTAssertEqual(unconfirmed.text, "Nur mein Text.", platform.name)
            let old = try payload(try item(confirmed: ["condition"]), platform, edits: [key: "Nur mein Text."], newSurface: false)
            XCTAssertEqual(old.text, "Nur mein Text.", platform.name)
        }
    }

    /// Eigener Titel bleibt, wie er ist; Mängel gehören nur in den Text.
    func testOwnTitleStaysUntouched() throws {
        for platform in ListingPlatform.allCases {
            let item = try item(confirmed: ["condition"])
            let result = try payload(item, platform, edits: ["\(platform.rawValue).title": "Mein Titel"])
            XCTAssertEqual(result.title, "Mein Titel", platform.name)
        }
    }

    // MARK: Kategorie ohne Pfad

    /// Mit Pfad (Gegenprobe): Kleinanzeigen und Vinted haben die Zeile, eBay nie.
    func testCategoryLineOnlyWithPath() throws {
        let jeans = try item()
        let ka = try payload(jeans, .kleinanzeigen).text
        let vinted = try payload(jeans, .vinted).text
        let ebay = try payload(jeans, .ebay).text
        XCTAssertTrue(ka.contains(T("listing.f.category", "Mode & Beauty > Damenbekleidung > Jeans")), ka)
        XCTAssertTrue(vinted.contains(T("listing.f.category", "Damen > Kleidung > Jeans")), vinted)
        XCTAssertFalse(ebay.contains(categoryPrefix), ebay)
    }

    /// Unbekannte Art oder offener Bereich: auf keiner Plattform eine Kategorie-Zeile (nie geraten), der übrige Text bleibt vollständig.
    func testNoCategoryLineWithoutPath() throws {
        let conditionLine = T("listing.f.condition", try demo().condition.title)
        let cases: [(String, String)] = [("Gizmo", "women"), ("", "women"), ("Jeans", "unisex"), ("Jeans", ""), ("Strickpullover", "unisex")]
        for (category, audience) in cases {
            let item = try item(price: 37, origin: .own, category: category, audience: audience)
            for platform in ListingPlatform.allCases {
                let result = try payload(item, platform)
                XCTAssertFalse(result.text.contains(categoryPrefix), "\(platform.name) \(category)/\(audience): \(result.text)")
                XCTAssertTrue(result.text.contains(conditionLine), platform.name)
                XCTAssertTrue(result.text.contains(T("listing.f.price", amount)), platform.name)
            }
        }
    }

    /// Eine Kategorie ohne Pfad ändert sonst nichts: Der Text ist derselbe wie mit der alten Oberfläche (hier ohne Preisart und Mängelbestätigung).
    func testNoPathMeansSameTextAsOldSurface() throws {
        let item = try item(price: 37, origin: .own, category: "Gizmo")
        for platform in ListingPlatform.allCases {
            let new = try payload(item, platform)
            let old = try payload(item, platform, newSurface: false)
            XCTAssertEqual(new.text, old.text, platform.name)
        }
    }

    /// eBay hat nie einen Pfad: Text mit neuer Oberfläche gleich dem der alten (ohne Preisart, ohne bestätigten Zustand).
    func testEbayHasNoCategoryEvenWithKnownKind() throws {
        let item = try item(price: 37, origin: .own)
        let new = try payload(item, .ebay).text
        let old = try payload(item, .ebay, newSurface: false).text
        XCTAssertEqual(new, old)
    }
}
