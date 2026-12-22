import XCTest
import PhotoCore
@testable import Wiederwert

/// DA-Z2-0011: Einkaufspreis je Teil (lokal, freiwillig), Gewinn nur mit Einkaufspreis, Zeitraum-Wahl in den Einnahmen.
final class DAZ20011PurchasePeriodTests: XCTestCase {
    private var calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        calendar.firstWeekday = 2 // Montag
        return calendar
    }()

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12, _ min: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min))!
    }

    private typealias Entry = Selling.SaleEntry

    private func sale(_ at: Date?, _ price: Double, cost: Double = 0) -> Entry { (true, at, price, cost) }

    private func earnings(_ entries: [Entry], _ period: EarningsPeriod, now: Date) -> PeriodEarnings {
        Selling.periodEarnings(entries: entries, period: period, now: now, calendar: calendar)
    }

    // MARK: Gewinn nur mit Einkaufspreis

    func testProfitOnlyForItemsWithPurchasePrice() {
        let now = date(2026, 12, 9)
        let entries = [sale(date(2026, 12, 8), 30, cost: 10), sale(date(2026, 12, 8), 20), sale(date(2026, 12, 9), 50, cost: 15.5)]
        let result = earnings(entries, .all, now: now)
        XCTAssertEqual(result.soldCount, 3)
        XCTAssertEqual(result.revenue, 100, accuracy: 0.001)
        XCTAssertEqual(result.profitCount, 2)
        XCTAssertEqual(result.profit, 20 + 34.5, accuracy: 0.001, "nur die zwei Teile mit Einkaufspreis, das dritte wird nicht als Gewinn gerechnet")
        XCTAssertEqual(result.withoutCost, 1)
        XCTAssertTrue(result.hasProfit)
    }

    func testNoPurchasePriceMeansNoProfitAtAll() {
        let result = earnings([sale(date(2026, 12, 8), 30), sale(date(2026, 12, 9), 20)], .all, now: date(2026, 12, 9))
        XCTAssertFalse(result.hasProfit)
        XCTAssertEqual(result.profit, 0)
        XCTAssertEqual(result.profitCount, 0)
        XCTAssertEqual(result.revenue, 50, accuracy: 0.001, "Einnahmen bleiben wie bisher")
    }

    func testLossIsShownHonestlyAsNegative() {
        let result = earnings([sale(date(2026, 12, 8), 10, cost: 25)], .all, now: date(2026, 12, 9))
        XCTAssertEqual(result.profit, -15, accuracy: 0.001)
    }

    func testSaleWithoutSoldPriceIsNotCountedForProfit() {
        let result = earnings([sale(date(2026, 12, 8), 0, cost: 25)], .all, now: date(2026, 12, 9))
        XCTAssertFalse(result.hasProfit, "ohne eingetragenen Verkaufspreis wird kein Verlust erfunden")
    }

    func testUnsoldItemsNeverCount() {
        let open: Entry = (false, nil, 0, 12)
        let result = earnings([open], .all, now: date(2026, 12, 9))
        XCTAssertEqual(result, PeriodEarnings())
    }

    // MARK: Zeitraum-Filter

    func testWeekFilterUsesCalendarWeekMondayToSunday() {
        let now = date(2026, 12, 9) // Mittwoch
        let entries = [sale(date(2026, 12, 6, 23, 59), 1), sale(date(2026, 12, 7, 0, 0), 2), sale(date(2026, 12, 13, 23, 59), 4), sale(date(2026, 12, 14, 0, 0), 8)]
        let result = earnings(entries, .week, now: now)
        XCTAssertEqual(result.soldCount, 2)
        XCTAssertEqual(result.revenue, 6, accuracy: 0.001)
    }

    func testMonthAndYearFilter() {
        let now = date(2026, 12, 9)
        let entries = [sale(date(2025, 12, 31), 1), sale(date(2026, 1, 15), 2), sale(date(2026, 11, 30, 23, 59), 4), sale(date(2026, 12, 1, 0, 0), 8), sale(date(2026, 12, 31, 23, 59), 16)]
        XCTAssertEqual(earnings(entries, .month, now: now).revenue, 24, accuracy: 0.001)
        XCTAssertEqual(earnings(entries, .year, now: now).revenue, 2 + 4 + 8 + 16, accuracy: 0.001)
        XCTAssertEqual(earnings(entries, .all, now: now).revenue, 31, accuracy: 0.001)
    }

    func testMonthAndYearBoundaryAtMidnight() {
        // Kurz nach dem Jahreswechsel: Silvester zählt nicht mehr zu Monat und Jahr, nur noch zu „alles“ und (Woche über den Jahreswechsel) zur Woche.
        let now = date(2027, 1, 1, 0, 30) // Freitag
        let entries = [sale(date(2026, 12, 31, 23, 59), 5, cost: 2), sale(date(2027, 1, 1, 0, 10), 7, cost: 3)]
        let month = earnings(entries, .month, now: now)
        XCTAssertEqual(month.soldCount, 1)
        XCTAssertEqual(month.profit, 4, accuracy: 0.001)
        XCTAssertEqual(earnings(entries, .year, now: now).soldCount, 1)
        XCTAssertEqual(earnings(entries, .all, now: now).soldCount, 2)
        let week = earnings(entries, .week, now: now)
        XCTAssertEqual(week.soldCount, 2, "Woche vom 28.12. bis 3.1.")
        XCTAssertEqual(week.profit, 3 + 4, accuracy: 0.001)
    }

    func testMonthChangeWithinYear() {
        let now = date(2026, 3, 1, 0, 5)
        let entries = [sale(date(2026, 2, 28, 23, 59), 10), sale(date(2026, 3, 1, 0, 1), 20)]
        XCTAssertEqual(earnings(entries, .month, now: now).revenue, 20, accuracy: 0.001)
        XCTAssertEqual(earnings(entries, .year, now: now).revenue, 30, accuracy: 0.001)
    }

    func testSaleWithoutDateCountsOnlyForAll() {
        let now = date(2026, 12, 9)
        let entries = [sale(nil, 9, cost: 4)]
        for period in [EarningsPeriod.week, .month, .year] {
            XCTAssertEqual(earnings(entries, period, now: now).soldCount, 0, "\(period)")
        }
        let all = earnings(entries, .all, now: now)
        XCTAssertEqual(all.soldCount, 1)
        XCTAssertEqual(all.profit, 5, accuracy: 0.001)
    }

    func testEveryPeriodHasGermanAndEnglishLabel() {
        XCTAssertEqual(EarningsPeriod.allCases.map(\.rawValue), ["week", "month", "year", "all"])
        for period in EarningsPeriod.allCases {
            XCTAssertNotEqual(period.label, "earn.period.\(period.rawValue)", "Text für \(period) fehlt")
        }
    }

    // MARK: Einkaufspreis am Teil

    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
    }

    func testItemStartsWithoutPurchasePrice() throws {
        XCTAssertEqual(try item().purchasePrice, 0)
        XCTAssertEqual(StackItemEdit.purchaseText(of: try item()), "")
    }

    func testApplyPurchaseAcceptsCommaAndDotAndRoundsToCents() throws {
        let item = try item()
        XCTAssertTrue(StackItemEdit.applyPurchase("12,50", to: item))
        XCTAssertEqual(item.purchasePrice, 12.5, accuracy: 0.0001)
        XCTAssertTrue(StackItemEdit.applyPurchase("7.99 €", to: item))
        XCTAssertEqual(item.purchasePrice, 7.99, accuracy: 0.0001)
        // Nachprüfung N6: „7.999“ sind 7999 oder ein Tippfehler, aber nie 8,00. Lieber ablehnen oder als Tausender lesen als raten.
        _ = StackItemEdit.applyPurchase("7.999 €", to: item)
        XCTAssertNotEqual(item.purchasePrice, 8.0, accuracy: 0.0001)
    }

    func testApplyPurchaseEmptyRemovesAndInvalidKeepsOldValue() throws {
        let item = try item()
        StackItemEdit.applyPurchase("20", to: item)
        XCTAssertFalse(StackItemEdit.applyPurchase("abc", to: item))
        XCTAssertFalse(StackItemEdit.applyPurchase("0", to: item))
        XCTAssertFalse(StackItemEdit.applyPurchase("999999999", to: item))
        XCTAssertEqual(item.purchasePrice, 20, "Fehleingabe ändert nichts")
        XCTAssertTrue(StackItemEdit.applyPurchase("  ", to: item))
        XCTAssertEqual(item.purchasePrice, 0)
    }

    func testPurchaseTextHasNoThousandsSeparator() throws {
        let item = try item()
        item.purchasePrice = 1250
        let text = StackItemEdit.purchaseText(of: item, locale: Locale(identifier: "de_DE"))
        XCTAssertEqual(text, "1250")
        XCTAssertEqual(StackItemEdit.parsePurchase(text), 1250)
        item.purchasePrice = 12.5
        XCTAssertEqual(StackItemEdit.purchaseText(of: item, locale: Locale(identifier: "de_DE")), "12,5")
    }

    func testPurchasePriceChangesTheFingerprintSoEarningsRefresh() throws {
        let item = try item()
        let before = ItemFingerprint.signature(of: [item], showPrice: true)
        item.purchasePrice = 9
        XCTAssertNotEqual(before, ItemFingerprint.signature(of: [item], showPrice: true))
    }

    func testPeriodEarningsFromItemsUsesStageAndPrices() throws {
        let sold = try item()
        sold.stage = .done
        sold.soldAt = date(2026, 12, 8)
        sold.soldPrice = 40
        sold.purchasePrice = 15
        let open = try item()
        open.purchasePrice = 99
        let result = Selling.periodEarnings([sold, open], period: .month, now: date(2026, 12, 9), calendar: calendar)
        XCTAssertEqual(result.soldCount, 1)
        XCTAssertEqual(result.profit, 25, accuracy: 0.001)
    }

    // MARK: Datenblatt: Einkaufspreis bleibt lokal

    /// Der Einkaufspreis kommt im Code nur dort vor, wo er gespeichert, eingegeben, gerechnet oder gezeigt wird, nie im Netzweg,
    /// im Inserat, in der Übergabe oder in der CSV.
    func testPurchasePriceAppearsOnlyInLocalFiles() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources")
        let allowed: Set<String> = ["Models.swift", "StackDigest.swift", "StackItemEdit.swift", "EarningsPeriods.swift", "PurchasePriceRow.swift",
                                    // WW-0110: Die Sicherung enthält den ganzen Bestand; sie entsteht nur auf Tipp, geht nirgends von selbst hin.
                                    "StackBackup.swift"]
        let walker = try XCTUnwrap(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
        var found: Set<String> = []
        for case let url as URL in walker where url.pathExtension == "swift" {
            let text = try String(contentsOf: url, encoding: .utf8)
            if text.contains("purchasePrice") { found.insert(url.lastPathComponent) }
        }
        XCTAssertTrue(found.isSubset(of: allowed), "Einkaufspreis in unerwarteter Datei: \(found.subtracting(allowed))")
        XCTAssertTrue(found.contains("Models.swift"))
    }

    func testPurchasePriceIsNotInRequestListingHandoverOrCSV() async throws {
        let item = try item()
        item.purchasePrice = 42.37
        let marks = ["42.37", "42,37", "42.4", "purchase"]

        // Anfrage an den Vermittler: abgefangen, nichts verlässt den Simulator.
        DataSheetTests.Recorder.requests = []
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [DataSheetTests.Recorder.self]
        let client = AnalysisClient(appID: "resale",
                                    proxy: ProxyConfig(baseURL: URL(string: "https://vermittler.example")!, sharedSecret: "test-secret"),
                                    session: URLSession(configuration: config))
        var context = AppRecipe.scanConfig(answers: OnboardingAnswers(values: ["markets": "vinted", "goal": "patient"])).context()
        context["description"] = item.title
        _ = try? await client.analyze(ResaleAnalysis.self, imagesJPEG: [Data([1, 2, 3, 4])], context: context)
        let recorded = try XCTUnwrap(DataSheetTests.Recorder.requests.first, "keine Anfrage abgefangen")
        let body = String(decoding: recorded.body, as: UTF8.self)
        for mark in marks { XCTAssertFalse(body.contains(mark), "Anfrage enthält \(mark)") }

        // Übergabe, Inserat und CSV.
        let payload = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .kleinanzeigen, newSurface: true))
        for mark in marks { XCTAssertFalse(payload.shareText.contains(mark), "Übergabe enthält \(mark)") }
        let csv = Selling.csv([item])
        for mark in marks { XCTAssertFalse(csv.contains(mark), "CSV enthält \(mark)") }
    }

    func testDataSheetStatesPurchasePricesStayLocal() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("APP.md")
        let text = try String(contentsOf: url, encoding: .utf8)
        let line = try XCTUnwrap(text.split(separator: "\n").first { $0.hasPrefix("Nicht übertragen:") })
        XCTAssertTrue(line.contains("Kaufpreise"), "Datenblatt nennt Kaufpreise unter „Nicht übertragen“")
    }
}
