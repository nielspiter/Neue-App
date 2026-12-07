import XCTest
import SwiftUI
@testable import Wiederwert

/// DA-Z2-0014 (Lücke L9): nach dem Verkauf nur die ANDEREN Plattformen, je Plattform abhakbar, alles lokal.
final class SoldElsewhereTests: XCTestCase {
    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
    }

    func testAltesTeilHatKeineAnderenPlattformen() throws {
        let old = try item()
        XCTAssertEqual(old.onlinePlatformsRaw, "")
        XCTAssertEqual(SoldElsewhere.others(of: old), [])
        XCTAssertEqual(SoldElsewhere.openCount(of: old), 0)
    }

    func testListeNenntNurAnderePlattformenNieDieVerkaufte() throws {
        let sold = try item()
        sold.onlinePlatformsRaw = SoldElsewhere.raw([.vinted, .ebay, .kleinanzeigen])
        sold.soldPlatformRaw = ListingPlatform.ebay.rawValue
        XCTAssertEqual(SoldElsewhere.others(of: sold), [.vinted, .kleinanzeigen])
        XCTAssertFalse(SoldElsewhere.others(of: sold).contains(.ebay))
    }

    func testOhneVerkaufsPlattformGiltDerMarktplatzDesTeils() throws {
        let sold = try item()
        sold.marketplace = "vinted"
        sold.onlinePlatformsRaw = "vinted,ebay"
        XCTAssertEqual(SoldElsewhere.soldPlatform(sold), .vinted)
        XCTAssertEqual(SoldElsewhere.others(of: sold), [.ebay])
    }

    func testUnbekannteKennungenUndDoppelteWerdenIgnoriert() {
        XCTAssertEqual(SoldElsewhere.platforms("ebay,xyz,ebay,,vinted"), [.vinted, .ebay])
        XCTAssertEqual(SoldElsewhere.raw([.ebay, .ebay]), "ebay")
    }

    func testAbhakenZaehltOffeneRunterUndLaesstSichZuruecknehmen() throws {
        let sold = try item()
        sold.soldPlatformRaw = "vinted"
        sold.onlinePlatformsRaw = "ebay,kleinanzeigen"
        XCTAssertEqual(SoldElsewhere.openCount(of: sold), 2)
        sold.removedPlatformsRaw = SoldElsewhere.toggled(sold.removedPlatformsRaw, .ebay)
        XCTAssertTrue(SoldElsewhere.isRemoved(.ebay, of: sold))
        XCTAssertFalse(SoldElsewhere.isRemoved(.kleinanzeigen, of: sold))
        XCTAssertEqual(SoldElsewhere.openCount(of: sold), 1)
        sold.removedPlatformsRaw = SoldElsewhere.toggled(sold.removedPlatformsRaw, .ebay)
        XCTAssertEqual(SoldElsewhere.openCount(of: sold), 2)
    }

    func testTextePlatzhalterUndAdressenSindFestUndOhneDaten() {
        for platform in ListingPlatform.allCases {
            XCTAssertEqual(platform.sellURL.scheme, "https")
            XCTAssertNil(platform.sellURL.query, "keine Daten in der Adresse")
        }
        XCTAssertTrue(T("sold.remove.open.a11y", "eBay").contains("eBay"))
        XCTAssertNotEqual(T("sold.remove.open"), "sold.remove.open")
    }
}

/// WW-0063: Bedienhilfen für „Verkauft, noch online woanders“: Beschriftungen mit Plattformname, Anordnung bei großer Schrift.
final class WW0063SoldElsewhereA11yTests: XCTestCase {
    private func text(_ key: String, _ lang: String, _ args: [CVarArg] = []) throws -> String {
        let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
        let bundle = try XCTUnwrap(Bundle(path: path), lang)
        let format = bundle.localizedString(forKey: key, value: "__fehlt__", table: nil)
        XCTAssertNotEqual(format, "__fehlt__", "\(key) fehlt in \(lang)")
        return args.isEmpty ? format : String(format: format, arguments: args)
    }

    func testBeschriftungenNennenDiePlattformInBeidenSprachen() throws {
        for lang in ["de", "en"] {
            for platform in ListingPlatform.allCases {
                for key in ["sold.stillOnline.a11y", "sold.remove.open.a11y", "sold.remove.done.a11y"] {
                    XCTAssertTrue(try text(key, lang, [platform.name]).contains(platform.name), "\(key) \(lang) \(platform.name)")
                }
            }
            XCTAssertFalse(try text("sold.remove.open.hint", lang).isEmpty, lang)
        }
    }

    func testOeffnenUndAbhakenKlingenVerschieden() throws {
        for lang in ["de", "en"] {
            XCTAssertNotEqual(try text("sold.remove.open.a11y", lang, ["eBay"]), try text("sold.remove.done.a11y", lang, ["eBay"]), lang)
            XCTAssertNotEqual(try text("sold.stillOnline.a11y", lang, ["eBay"]), try text("sold.remove.done.a11y", lang, ["eBay"]), lang)
        }
    }

    func testHinweisNenntKeinNurAufDemIPhone() throws {
        for lang in ["de", "en"] {
            XCTAssertFalse(try text("sold.remove.open.hint", lang).lowercased().contains("nur auf dem iphone"), lang)
        }
    }

    func testUntereinanderNurNeueOberflaecheUndBedienungshilfenGroesse() {
        for size in DynamicTypeSize.allCases {
            XCTAssertFalse(SoldElsewhere.stacks(on: false, size: size), "aus: nie (\(size))")
            XCTAssertEqual(SoldElsewhere.stacks(on: true, size: size), size.isAccessibilitySize, "\(size)")
        }
        XCTAssertFalse(SoldElsewhere.stacks(on: true, size: .xxxLarge))
        XCTAssertTrue(SoldElsewhere.stacks(on: true, size: .accessibility3))
    }
}
