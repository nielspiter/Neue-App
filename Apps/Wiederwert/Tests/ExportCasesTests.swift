import XCTest
import PhotoCore
@testable import Wiederwert

/// Gemeinsame Fälle für den Export-Text (Belegregel, Prüfzeile W-11): `export-faelle.json` liegt neben dieser Datei.
/// Dieselbe Datei prüft der Vermittler (proxy/test/resale.test.ts) und der Prüf-Strang, damit die Regel in der App
/// und im Vermittler nicht auseinanderläuft. Das Format steht im Feld `_format` der Datei.
final class ExportCasesTests: XCTestCase {
    private struct ExportCase {
        let name: String
        let analysis: ResaleAnalysis
        let confirmed: Set<String>
        let platform: ListingPlatform
        let price: Double?
        let shipping: ShippingChoice
        let title: String?
        let text: String?
        let textDE: String?
        let contains: [String]
        let notContains: [String]
    }

    /// Die Datei aus dem Test-Bundle; falls sie dort fehlt, direkt aus dem Ordner dieser Quelldatei.
    private func caseFile() throws -> Data {
        if let url = Bundle(for: ExportCasesTests.self).url(forResource: "export-faelle", withExtension: "json") {
            return try Data(contentsOf: url)
        }
        let beside = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("export-faelle.json")
        return try Data(contentsOf: beside)
    }

    private func loadCases() throws -> [ExportCase] {
        let root = try XCTUnwrap(JSONSerialization.jsonObject(with: caseFile()) as? [String: Any])
        let list = try XCTUnwrap(root["faelle"] as? [[String: Any]])
        return try list.map { raw in
            let name = try XCTUnwrap(raw["name"] as? String)
            let analysisObject = try XCTUnwrap(raw["analysis"] as? [String: Any], name)
            let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: JSONSerialization.data(withJSONObject: analysisObject))
            let platform = try XCTUnwrap(ListingPlatform(rawValue: (raw["platform"] as? String) ?? ""), name)
            let shipping = try XCTUnwrap(ShippingChoice(rawValue: (raw["shipping"] as? String) ?? ""), name)
            let expect = try XCTUnwrap(raw["expect"] as? [String: Any], name)
            return ExportCase(
                name: name,
                analysis: analysis,
                confirmed: Set((raw["confirmed"] as? [String]) ?? []),
                platform: platform,
                price: (raw["price"] as? NSNumber)?.doubleValue,
                shipping: shipping,
                title: expect["title"] as? String,
                text: expect["text"] as? String,
                textDE: expect["text_de"] as? String,
                contains: (expect["contains"] as? [String]) ?? [],
                notContains: (expect["not_contains"] as? [String]) ?? []
            )
        }
    }

    /// Löst die Platzhalter auf: `{{schlüssel}}`, `{{schlüssel|wert}}`, `{{schlüssel|@anderer.schlüssel}}`, `{{schlüssel|@price}}`.
    private func resolve(_ template: String, _ item: ExportCase) -> String {
        let pieces = template.components(separatedBy: "{{")
        var out = pieces.first ?? ""
        for piece in pieces.dropFirst() {
            guard let end = piece.range(of: "}}") else {
                out += "{{" + piece
                continue
            }
            let inner = String(piece[..<end.lowerBound])
            let rest = String(piece[end.upperBound...])
            let parts = inner.split(separator: "|", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
            let key = parts.first ?? ""
            if parts.count < 2 {
                out += T(key)
            } else {
                let argument = parts[1]
                let value: String
                if argument == "@price" {
                    value = Money.format(item.price ?? 0, currency: item.analysis.price.normalized.currency)
                } else if argument.hasPrefix("@") {
                    value = T(String(argument.dropFirst()))
                } else {
                    value = argument
                }
                out += T(key, value)
            }
            out += rest
        }
        return out
    }

    func testPlaceholdersResolveToTheAppTexts() throws {
        let item = try XCTUnwrap(loadCases().first)
        XCTAssertEqual(resolve("{{listing.f.kind|Schuhe}}", item), T("listing.f.kind", "Schuhe"))
        XCTAssertEqual(resolve("a\n{{listing.f.condition|@condition.good}}\nb", item), "a\n" + T("listing.f.condition", T("condition.good")) + "\nb")
        XCTAssertEqual(resolve("{{listing.f.shipping.ship}}", item), T("listing.f.shipping.ship"))
        XCTAssertEqual(resolve("{{listing.f.brand|}}", item), T("listing.f.brand", ""))
        XCTAssertEqual(resolve("ohne Platzhalter", item), "ohne Platzhalter")
    }

    /// Jeder Fall: genauer Titel, genauer Text, verlangte und verbotene Stellen, kein Mangel geht verloren.
    func testSharedExportCasesMatchListing() throws {
        let cases = try loadCases()
        XCTAssertGreaterThanOrEqual(cases.count, 6)
        let german = T("listing.f.kind", "x") == "Art: x"
        for item in cases {
            let listing = Selling.listing(item.analysis, for: item.platform, price: item.price, shipping: item.shipping, confirmed: item.confirmed)
            if let title = item.title {
                XCTAssertEqual(listing.title, title, item.name)
            }
            if let text = item.text {
                XCTAssertEqual(listing.text, resolve(text, item), item.name)
            }
            // Der fertig aufgelöste deutsche Text gilt nur bei deutscher Gerätesprache; ein Preis hängt zusätzlich von der Region ab.
            if german, item.price == nil, let textDE = item.textDE {
                XCTAssertEqual(listing.text, textDE, item.name)
            }
            for part in item.contains {
                XCTAssertTrue(listing.text.contains(resolve(part, item)), "\(item.name): fehlt \(part) in \(listing.text)")
            }
            for part in item.notContains {
                XCTAssertFalse(listing.text.contains(resolve(part, item)), "\(item.name): enthält \(part) in \(listing.text)")
            }
            for flaw in item.analysis.condition.flaws {
                XCTAssertTrue(listing.text.contains(flaw), "\(item.name): Mangel fehlt")
            }
            // Dieselbe Regel für den Namen am Teil: Was im Inserat-Titel nicht stehen darf, steht auch dort nicht.
            let name = Selling.safeTitle(item.analysis, confirmed: item.confirmed)
            for part in item.notContains where !part.contains("{{") && part != "#" {
                XCTAssertFalse(name.contains(part), "\(item.name): Name enthält \(part): \(name)")
            }
        }
    }

    // MARK: WW-0005 Preisart

    /// Fälle aus `preisart_faelle`: Auswertung, Bestätigungen und Versand aus dem Fall `basis` in `faelle`,
    /// Plattform, Preis und Preisart aus dem Eintrag selbst.
    private func loadPriceKindCases() throws -> [(ExportCase, PriceKind?)] {
        let root = try XCTUnwrap(JSONSerialization.jsonObject(with: caseFile()) as? [String: Any])
        let base = try XCTUnwrap(root["faelle"] as? [[String: Any]])
        let list = try XCTUnwrap(root["preisart_faelle"] as? [[String: Any]])
        return try list.map { raw in
            let name = try XCTUnwrap(raw["name"] as? String)
            let basisName = try XCTUnwrap(raw["basis"] as? String, name)
            let basis = try XCTUnwrap(base.first { ($0["name"] as? String) == basisName }, name)
            let analysisObject = try XCTUnwrap(basis["analysis"] as? [String: Any], name)
            let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: JSONSerialization.data(withJSONObject: analysisObject))
            let platform = try XCTUnwrap(ListingPlatform(rawValue: (raw["platform"] as? String) ?? ""), name)
            let shipping = try XCTUnwrap(ShippingChoice(rawValue: (basis["shipping"] as? String) ?? ""), name)
            let expect = try XCTUnwrap(raw["expect"] as? [String: Any], name)
            let kindRaw = raw["price_type"] as? String
            let kind = kindRaw.flatMap(PriceKind.init(rawValue:))
            XCTAssertEqual(kind?.rawValue, kindRaw, "\(name): unbekannte Preisart")
            let item = ExportCase(
                name: name,
                analysis: analysis,
                confirmed: Set((basis["confirmed"] as? [String]) ?? []),
                platform: platform,
                price: (raw["price"] as? NSNumber)?.doubleValue,
                shipping: shipping,
                title: expect["title"] as? String,
                text: expect["text"] as? String,
                textDE: expect["text_de"] as? String,
                contains: (expect["contains"] as? [String]) ?? [],
                notContains: (expect["not_contains"] as? [String]) ?? []
            )
            return (item, kind)
        }
    }

    /// Preisart je Plattform: Kleinanzeigen nennt Festpreis, VB oder „Zu verschenken“; Vinted und eBay bleiben wie bisher.
    /// Die Fälle in `faelle` (ohne Preisart) bleiben unverändert und laufen oben weiter.
    func testPriceKindCasesMatchListing() throws {
        let cases = try loadPriceKindCases()
        XCTAssertGreaterThanOrEqual(cases.count, 6)
        XCTAssertTrue(cases.contains { $0.1 == nil }, "mindestens ein Fall ohne Preisart")
        let german = T("listing.f.kind", "x") == "Art: x"
        for (item, kind) in cases {
            let listing = Selling.listing(item.analysis, for: item.platform, price: item.price, shipping: item.shipping,
                                          confirmed: item.confirmed, priceKind: kind)
            if let title = item.title {
                XCTAssertEqual(listing.title, title, item.name)
            }
            if let text = item.text {
                XCTAssertEqual(listing.text, resolve(text, item), item.name)
            }
            if german, item.price == nil, let textDE = item.textDE {
                XCTAssertEqual(listing.text, textDE, item.name)
            }
            for part in item.contains {
                XCTAssertTrue(listing.text.contains(resolve(part, item)), "\(item.name): fehlt \(part) in \(listing.text)")
            }
            for part in item.notContains {
                XCTAssertFalse(listing.text.contains(resolve(part, item)), "\(item.name): enthält \(part) in \(listing.text)")
            }
            // Außerhalb von Kleinanzeigen ändert die Preisart nichts am Text (Bauplan, Offene Punkte Nr. 3).
            if !PriceKind.showsInText(on: item.platform) {
                let plain = Selling.listing(item.analysis, for: item.platform, price: item.price, shipping: item.shipping, confirmed: item.confirmed)
                XCTAssertEqual(listing.text, plain.text, item.name)
            }
        }
    }

    /// Eigene Änderungen des Verkäufers am Inserat gehen vor: Die Regel überschreibt sie nicht.
    func testOwnEditsAreNeverRewrittenByTheRule() throws {
        let item = try XCTUnwrap(loadCases().first)
        let draft = Selling.listing(item.analysis, for: item.platform, price: nil, confirmed: item.confirmed)
        let edits = ["\(item.platform.rawValue).title": "Braune Lederschuhe, rahmengenäht", "\(item.platform.rawValue).text": "Echtes Leder, selbst gekauft."]
        let shown = Selling.applying(edits, to: draft, platform: item.platform)
        XCTAssertEqual(shown.title, "Braune Lederschuhe, rahmengenäht")
        XCTAssertEqual(shown.text, "Echtes Leder, selbst gekauft.")
    }
}
