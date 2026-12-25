import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0257 bis WW-0260 (Bündel N „Verkauf ehrlich und vollständig“, Auftrag „Verkauft und danach“ vom 10.12. auf cznay1):
/// alles nur mit der Vorschau „Nach dem Übergeben“ (`PreviewFlag.after`); ab Werk unverändert.
final class WW0257SaleHonestTests: XCTestCase {
    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
    }

    private func source(_ path: String) throws -> String {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let text = try? String(contentsOf: app.appendingPathComponent(path), encoding: .utf8) else {
            throw XCTSkip("Quelltext nicht lesbar")
        }
        return text
    }

    /// Texte direkt aus der Sprachdatei (die Testsprache kann Englisch sein).
    private func strings(_ lang: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
        let url = URL(fileURLWithPath: path).appendingPathComponent("Localizable.strings")
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], lang)
    }

    private var utc: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    // MARK: N-1: Ladenhüter mit echten Tagen

    func testMitteilungAbDemTagOnline() throws {
        let calendar = utc
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 9)))
        let listed = try XCTUnwrap(calendar.date(byAdding: .day, value: -3, to: now))
        let date = try XCTUnwrap(Selling.staleReminderDate(listedAt: listed, now: now, calendar: calendar))
        XCTAssertEqual(calendar.dateComponents([.day], from: calendar.startOfDay(for: listed), to: calendar.startOfDay(for: date)).day,
                       Selling.staleDays, "14 Tage nach „online“, nicht nach dem letzten Tippen")
        XCTAssertEqual(calendar.component(.hour, from: date), 18)
        let old = try XCTUnwrap(calendar.date(byAdding: .day, value: -20, to: now))
        XCTAssertNil(Selling.staleReminderDate(listedAt: old, now: now, calendar: calendar), "vorbei: keine Mitteilung")
        XCTAssertNil(Selling.staleReminderDate(listedAt: nil, now: now, calendar: calendar))
        XCTAssertEqual(Selling.staleDaysOnline(listedAt: old, now: now, calendar: calendar), 20)
    }

    func testHinweisNenntEchteTage() throws {
        let notice = try XCTUnwrap(QuietNotice.stale(title: "Jacke", suggestion: 35, currency: "EUR", wanted: true, showPrice: true,
                                                     withAction: false, days: 23))
        XCTAssertTrue(notice.body.contains("23"), notice.body)
        XCTAssertFalse(notice.body.contains("14"), notice.body)
        let plain = try XCTUnwrap(QuietNotice.stale(title: "Jacke", suggestion: 35, currency: "EUR", wanted: true, showPrice: true,
                                                    withAction: false))
        XCTAssertEqual(plain.body, T("stale.body", "Jacke", Money.format(35, currency: "EUR")), "ohne Tage wie bisher")
    }

    // MARK: N-2: Verkaufs-Blatt

    func testAbgespaltenesStueckBehaeltBoerseUndAnteil() throws {
        let item = try item()
        item.stage = .listed
        item.quantity = 3
        item.purchasePrice = 30
        let sold = try XCTUnwrap(ItemQuantity.splitSold(from: item, price: 12, newSurface: true,
                                                        soldPlatformRaw: ListingPlatform.kleinanzeigen.rawValue, sharesPurchase: true))
        XCTAssertEqual(sold.soldPlatformRaw, ListingPlatform.kleinanzeigen.rawValue)
        XCTAssertEqual(sold.onlinePlatformsRaw, "", "keine Löschbitte: die Anzeige gilt weiter für die übrigen Stücke")
        XCTAssertEqual(sold.purchasePrice, 10, accuracy: 0.001)
        XCTAssertEqual(item.purchasePrice, 20, accuracy: 0.001)
        XCTAssertEqual(item.quantity, 2)
        XCTAssertEqual(StackItemEdit.purchaseShare(10, units: 3), 3.33, accuracy: 0.0001)
    }

    func testAbWerkUnveraendertBeimAbspalten() throws {
        let item = try item()
        item.stage = .listed
        item.quantity = 2
        item.purchasePrice = 30
        let sold = try XCTUnwrap(ItemQuantity.splitSold(from: item, price: 12, newSurface: true))
        XCTAssertEqual(sold.soldPlatformRaw, "")
        XCTAssertEqual(sold.purchasePrice, 0)
        XCTAssertEqual(item.purchasePrice, 30)
    }

    func testGrundAmGesperrtenKnopf() {
        XCTAssertEqual(SaleHonest.soldPriceProblem(""), .empty)
        XCTAssertEqual(SaleHonest.soldPriceProblem("  "), .empty)
        XCTAssertEqual(SaleHonest.soldPriceProblem("abc"), .notNumber)
        XCTAssertEqual(SaleHonest.soldPriceProblem("-3"), .notNumber)
        XCTAssertEqual(SaleHonest.soldPriceProblem("100000"), .tooLarge)
        XCTAssertNil(SaleHonest.soldPriceProblem("12,50"))
        XCTAssertNil(SaleHonest.soldPriceProblem("0"))
        for problem in [SaleHonest.PriceProblem.empty, .notNumber, .tooLarge] {
            XCTAssertFalse(problem.text.hasPrefix("sold.reason"), "Übersetzung fehlt")
        }
    }

    func testVerschenktNurMitSchalter() {
        XCTAssertTrue(SaleHonest.isGiveaway(soldPrice: 0, on: true))
        XCTAssertFalse(SaleHonest.isGiveaway(soldPrice: 0, on: false))
        XCTAssertFalse(SaleHonest.isGiveaway(soldPrice: 5, on: true))
        XCTAssertTrue(SaleHonest.hidesStillOnline(perPiece: true, on: true))
        XCTAssertFalse(SaleHonest.hidesStillOnline(perPiece: true, on: false))
    }

    /// „Andere Börse / nicht angeben“: leere Börse; die Löschbitte nennt alle gewählten Börsen, auch den Marktplatz.
    func testNichtAngegebeneBoerse() throws {
        let sold = try item()
        sold.marketplace = "vinted"
        sold.stage = .sold
        sold.soldPlatformRaw = ""
        sold.onlinePlatformsRaw = SoldElsewhere.raw([.vinted, .ebay])
        XCTAssertEqual(SoldElsewhere.others(of: sold, openSale: true), [.vinted, .ebay])
        XCTAssertEqual(SoldElsewhere.others(of: sold, openSale: false), [.ebay], "ab Werk wie bisher")
    }

    // MARK: N-3: Verkauf zurücknehmen

    func testZuruecknehmenNurAusVerkauft() {
        XCTAssertTrue(SaleHonest.asksBeforeUnsell(stage: .sold, on: true))
        XCTAssertFalse(SaleHonest.asksBeforeUnsell(stage: .sold, on: false))
        XCTAssertFalse(SaleHonest.asksBeforeUnsell(stage: .done, on: true), "nach „verschickt“ unverändert (Entscheidung 4)")
        XCTAssertFalse(SaleHonest.asksBeforeUnsell(stage: .listed, on: true))
    }

    func testZuruecknehmenLeertAlteWerte() throws {
        let item = try item()
        item.soldPlatformRaw = ListingPlatform.ebay.rawValue
        item.onlinePlatformsRaw = SoldElsewhere.raw([.vinted])
        SaleHonest.clearSale(item)
        XCTAssertEqual(item.soldPlatformRaw, "")
        XCTAssertEqual(item.onlinePlatformsRaw, "")
    }

    /// Prüfung N: Eine fest gespeicherte Anzeige „verkauft“ wird beim Zurücknehmen wieder „online“.
    func testZuruecknehmenSetztVerkauftAnzeigeZurueck() throws {
        let item = try item()
        item.listings = [BoerseListing(boerse: .vinted, status: .sold), BoerseListing(boerse: .ebay, status: .listed)]
        SaleHonest.clearSale(item)
        XCTAssertEqual(item.listing(on: .vinted)?.status, .listed)
        XCTAssertEqual(item.listing(on: .ebay)?.status, .listed)
    }

    // MARK: N-4: Antworten, Löschbitte, Knopf

    func testAntwortenNurBisVerkauft() {
        XCTAssertTrue(SaleHonest.showsReplies(stage: .listed, on: true))
        XCTAssertTrue(SaleHonest.showsReplies(stage: .priced, on: true))
        XCTAssertFalse(SaleHonest.showsReplies(stage: .sold, on: true))
        XCTAssertFalse(SaleHonest.showsReplies(stage: .done, on: true))
        XCTAssertTrue(SaleHonest.showsReplies(stage: .sold, on: false), "ab Werk wie bisher")
    }

    func testPreisUeberschriftUndLoeschbitte() {
        XCTAssertEqual(BuyerReplies.priceTitle(kind: nil, plain: true), T("reply.price.title.plain"))
        XCTAssertEqual(BuyerReplies.priceTitle(kind: nil, plain: false), T("reply.price.title"))
        XCTAssertEqual(BuyerReplies.priceTitle(kind: .giveaway, plain: true), T("reply.price.title.giveaway"))
        XCTAssertEqual(SaleHonest.deleteText(kind: .handedOver, name: "eBay", on: true), T("after.sold.deleteIfThere", "eBay"))
        XCTAssertEqual(SaleHonest.deleteText(kind: .online, name: "eBay", on: true), T("after.sold.delete", "eBay"))
        XCTAssertEqual(SaleHonest.deleteText(kind: .handedOver, name: "eBay", on: false), T("after.sold.delete", "eBay"))
    }

    func testTexteDeutschUndEnglisch() throws {
        let de = try strings("de")
        let en = try strings("en")
        let keys = ["stale.body.days", "sold.soldOn.other", "sold.soldOn.other.note", "sold.reason.empty", "sold.reason.notNumber",
                    "sold.reason.tooLarge", "plan.header.given", "done.body.given", "a11y.given", "plan.unsell", "plan.unsell.confirm",
                    "plan.unsell.note", "a11y.unsold", "reply.price.title.plain", "after.sold.deleteIfThere", "sold.remove.openPage"]
        for key in keys {
            let german = try XCTUnwrap(de[key], "de: \(key)")
            let english = try XCTUnwrap(en[key], "en: \(key)")
            XCTAssertFalse(german.isEmpty, key)
            XCTAssertFalse(english.isEmpty, key)
            for mark in ["%1$@", "%2$d", "%3$@", "%@"] {
                XCTAssertEqual(german.components(separatedBy: mark).count, english.components(separatedBy: mark).count, "\(key) \(mark)")
            }
        }
        XCTAssertEqual(de["reply.price.title.plain"], "Preis")
        XCTAssertTrue(de["after.sold.deleteIfThere"]?.contains("Falls die Anzeige bei %@ steht") == true)
        XCTAssertEqual(de["sold.remove.openPage"], "Seite von %@ öffnen")
        XCTAssertEqual(de["plan.unsell"], "Verkauf zurücknehmen")
        XCTAssertFalse(de["plan.header.given"]?.contains("%") == true, "verschenkt ohne Betrag")
    }

    // MARK: Schaltung (Quelltext)

    func testAllesHinterDemSchalter() throws {
        XCTAssertFalse(PreviewFlag.after.enabled(defaults: UserDefaults(suiteName: "ww0257-\(UUID())")!, surfaceOn: true), "ab Werk aus")
        let plan = try source("Sources/Views/SellPlanView.swift")
        for pin in ["if SaleHonest.asksBeforeUnsell(stage: item.stage, on: PreviewFlag.after.isOn) {",
                    "Announce.sayAfterTransition(T(\"a11y.unsold\"))",
                    "if PreviewFlag.after.isOn { SaleHonest.clearSale(item) }",
                    "if PreviewFlag.after.isOn, previous == .listed { scheduleStaleReminder(item) }",
                    "if PreviewFlag.after.isOn, let problem = SaleHonest.soldPriceProblem(soldPriceText) {",
                    "if SaleHonest.isGiveaway(soldPrice: item.soldPrice, on: PreviewFlag.after.isOn) { return T(\"plan.header.given\") }",
                    "QuietPill(label: T(\"sold.remove.open\"), spoken: T(\"sold.remove.open.a11y\", platform.name))",
                    "let honest = PreviewFlag.after.isOn",
                    "private var soldOnOpen: Bool { PreviewFlag.after.isOn && soldOnUnspecified }",
                    "if PreviewFlag.after.isOn {\n            // WW-0258 (N-2): vier Wahlen"] {
            XCTAssertTrue(plan.contains(pin), pin)
        }
        let stack = try source("Sources/Views/StackView.swift")
        XCTAssertTrue(stack.contains("if PreviewFlag.after.isOn { scheduleStaleReminder(item); return }"))
        // Beide Stellen nach der Rückfrage prüfen zuerst, ob das Objekt noch lebt (markOnline und scheduleStaleReminder).
        XCTAssertEqual(stack.components(separatedBy: "guard item.modelContext != nil, !item.isDeleted, item.stage == .listed else { return }").count, 3)
        XCTAssertFalse(stack.contains("guard item.stage == .listed else { return }"))
        XCTAssertTrue(stack.contains("if NewSurface.isOn, SaleHonest.showsReplies(stage: item.stage, on: PreviewFlag.after.isOn) {"))
        XCTAssertTrue(try source("Sources/Views/PreviewFlowViews.swift")
            .contains("SaleHonest.deleteText(kind: kind, name: row.name, on: PreviewFlag.after.isOn)"))
        XCTAssertTrue(try source("Sources/QuietStates.swift").contains("realDays: Bool = PreviewFlag.after.isOn"))
        XCTAssertTrue(try source("Sources/BuyerReplies.swift").contains("plain: Bool = PreviewFlag.after.isOn"))
        XCTAssertTrue(try source("Sources/SoldElsewhere.swift").contains("openSale: Bool = PreviewFlag.after.isOn"))
    }

    // MARK: Koordination: letztes Stück, Einkaufspreis für alle Stück

    /// Beim letzten Stück (Menge 1, auch nach dem Abspalten) kommen „Noch online auf“ und die Löschbitte wieder.
    func testLetztesStueckFragtWiederNachNochOnline() throws {
        let item = try item()
        item.stage = .listed
        item.quantity = 3
        XCTAssertTrue(SaleHonest.hidesStillOnline(perPiece: ItemQuantity.sellsPerPiece(item, newSurface: true), on: true))
        XCTAssertNotNil(ItemQuantity.splitSold(from: item, price: 5, newSurface: true))
        XCTAssertNotNil(ItemQuantity.splitSold(from: item, price: 5, newSurface: true))
        XCTAssertEqual(item.quantity, 1)
        XCTAssertFalse(ItemQuantity.sellsPerPiece(item, newSurface: true))
        XCTAssertFalse(SaleHonest.hidesStillOnline(perPiece: ItemQuantity.sellsPerPiece(item, newSurface: true), on: true),
                       "letztes Stück: Frage wieder da")
        // Verkauf des letzten Stücks wie in `markSold`: Börse und „noch online auf“ werden gespeichert, die Löschbitte nennt sie.
        item.stage = .sold
        item.soldPlatformRaw = ListingPlatform.vinted.rawValue
        item.onlinePlatformsRaw = SoldElsewhere.raw(SoldElsewhere.others(online: [.ebay, .kleinanzeigen], soldOn: .vinted))
        XCTAssertEqual(SoldElsewhere.others(of: item, openSale: true), [.kleinanzeigen, .ebay])
        XCTAssertEqual(SoldElsewhere.openCount(of: item), 2)

        let single = try self.item()
        single.stage = .listed
        XCTAssertFalse(SaleHonest.hidesStillOnline(perPiece: ItemQuantity.sellsPerPiece(single, newSurface: true), on: true))
        single.stage = .sold
        single.soldPlatformRaw = ListingPlatform.ebay.rawValue
        single.onlinePlatformsRaw = SoldElsewhere.raw([.vinted])
        XCTAssertEqual(SoldElsewhere.others(of: single, openSale: true), [.vinted])
        XCTAssertEqual(SoldElsewhere.openCount(of: single), 1)
    }

    /// Der Einkaufspreis gilt bei mehreren Stück für alle zusammen; das steht am Feld (kein Gewinn aus stiller Annahme).
    func testEinkaufspreisFuerAlleStueckSichtbar() throws {
        XCTAssertNil(SaleHonest.purchaseTotalNote(units: 1, on: true))
        XCTAssertNil(SaleHonest.purchaseTotalNote(units: 3, on: false))
        XCTAssertTrue(try XCTUnwrap(SaleHonest.purchaseTotalNote(units: 3, on: true)).contains("3"))
        for lang in ["de", "en"] {
            let format = try XCTUnwrap(try strings(lang)["purchase.forAll"], lang)
            XCTAssertEqual(format.components(separatedBy: "%d").count - 1, 1, lang)
            for count in [2, 12, 99] {
                let text = String(format: format, count)
                XCTAssertLessThanOrEqual(text.count, 32, "\(lang): \(text)")
            }
        }
        XCTAssertTrue(try source("Sources/Views/PurchasePriceRow.swift")
            .contains("SaleHonest.purchaseTotalNote(units: ItemQuantity.units(of: item), on: PreviewFlag.after.isOn)"))
    }
}
