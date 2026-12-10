import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0261 bis WW-0264 (Bündel O „Einnahmen: eine Zahl, ein Weg“, nur mit `PreviewFlag.earnings`): ein Durchschnitt,
/// eine Rundung und Währung, Inseratspreise mit Stückzahl, Erlös auf der Startseite unabhängig von der Orientierung,
/// nächste Schritte und „Deine Verkäufe in Zahlen“ nur aus vorhandenen Angaben. Feste Zeitzone (Europe/Berlin), nie `Date()`.
final class WW0261EarningsTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }
    private let day: TimeInterval = 86_400
    private let start = Date(timeIntervalSince1970: 1_796_644_800)
    private let suite = "WW0261EarningsTests"

    private func source(_ path: String) throws -> String {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let text = try? String(contentsOf: app.appendingPathComponent(path), encoding: .utf8) else {
            throw XCTSkip("Quelltext nicht lesbar")
        }
        return text
    }

    /// Texte direkt aus der Sprachdatei (der Test kann auf Englisch laufen).
    private func strings(_ lang: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
        let url = URL(fileURLWithPath: path).appendingPathComponent("Localizable.strings")
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], lang)
    }

    // MARK: Schalter

    func testNurMitSchalterUndNeuerOberflaeche() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        XCTAssertFalse(PreviewFlag.earnings.enabled(defaults: defaults, surfaceOn: true), "ab Werk aus")
        defaults.set(true, forKey: PreviewFlag.earnings.rawValue)
        XCTAssertTrue(PreviewFlag.earnings.enabled(defaults: defaults, surfaceOn: true))
        XCTAssertFalse(PreviewFlag.earnings.enabled(defaults: defaults, surfaceOn: false), "nur mit neuer Oberfläche")
        defaults.removePersistentDomain(forName: suite)
    }

    // MARK: WW-0261 (O-1)

    /// Q1: ein Durchschnitt; Kachel und Rechnung nutzen dieselbe Funktion (nur Verkäufe mit Betrag).
    func testEinDurchschnitt() {
        XCTAssertEqual(EarningsOne.averagePerSale([30, 0, 60, -5]), 45)
        XCTAssertNil(EarningsOne.averagePerSale([0, 0]), "nur verschenkt: kein Schnitt")
        XCTAssertNil(EarningsOne.averagePerSale([]))
        let entries = [30.0, 0, 65].map {
            EarningsLedger.Entry(id: UUID(), soldPrice: $0, soldAt: start, listedAt: nil, boerse: "", reportedByBoerse: false)
        }
        let ledger = EarningsLedger.make(entries, calendar: calendar)
        XCTAssertEqual(ledger.averagePerItem, EarningsOne.averagePerSale([30, 0, 65]))
        XCTAssertEqual(ledger.averagePerItem ?? 0, 47.5, accuracy: 0.0001)
    }

    /// Q3/Q5: eine Rundung (mit Cent), eine Währung; ohne Schalter wie bisher (ganze Euro).
    func testRundungUndWaehrung() {
        XCTAssertEqual(EarningsOne.currency(codes: []), .single("EUR"))
        XCTAssertEqual(EarningsOne.currency(codes: ["EUR", "eur", ""]), .single("EUR"))
        let mixed = EarningsOne.currency(codes: ["CHF", "EUR"])
        XCTAssertEqual(mixed, .mixed(["EUR", "CHF"]), "gemischt wird erkannt, nicht still zusammengezählt")
        XCTAssertTrue(mixed.isMixed)
        XCTAssertEqual(mixed.code, "EUR", "Euro vorn, wenn dabei")
        XCTAssertEqual(mixed.codes, ["EUR", "CHF"])
        XCTAssertEqual(EarningsOne.currency(codes: ["CHF", "GBP", "CHF"]).code, "CHF", "sonst die häufigste")
        // Nur Verkäufe zählen: Eine unverkaufte Sache in CHF macht Euro-Einnahmen nicht zu Franken.
        XCTAssertEqual(EarningsOne.currency(entries: [(sold: true, code: "EUR"), (sold: false, code: "CHF")]), .single("EUR"))
        XCTAssertEqual(EarningsOne.currency(entries: [(sold: false, code: "CHF")]), .single("EUR"), "ohne Verkauf Euro wie bisher")
        XCTAssertFalse(EarningsOne.Currency.single("EUR").isMixed)
        XCTAssertEqual(EarningsOne.money(12.5, currency: nil), Money.format(12.5), "Schalter aus: unverändert")
        XCTAssertEqual(EarningsOne.money(12.5, currency: .single("EUR")), Money.format(12.5, currency: "EUR", cents: true))
        XCTAssertEqual(EarningsOne.money(12.5, currency: .single("CHF")), EarningsOne.money(12.5, code: "CHF"))
    }

    /// Q4: Inseratspreise mit Stückzahl (wie die Startseite).
    func testInseratspreiseMitStueckzahl() {
        XCTAssertEqual(EarningsOne.listingValue([(price: 10, units: 3), (price: 5, units: 1)]), 35)
        XCTAssertEqual(EarningsOne.listingValue([(price: 8, units: 0)]), 8, "mindestens ein Stück")
        XCTAssertEqual(EarningsOne.listingValue([]), 0)
    }

    /// Q3: Der Erlös auf der Startkachel hängt nicht an der Preis-Orientierung (nur mit Schalter).
    func testStartkachelVerkauftUnabhaengig() {
        var overview = StandOverview()
        overview.online = .init(count: 3, value: 120, fromBoerse: 0)
        overview.sold = .init(count: 2, value: 85, fromBoerse: 0)
        let off = StartNumbers.tiles(overview, currency: "EUR", showValues: false)
        XCTAssertTrue(off.allSatisfy { $0.value == nil }, "ohne Schalter wie bisher")
        let on = StartNumbers.tiles(overview, currency: "EUR", showValues: false, soldValueAlways: true)
        XCTAssertEqual(on.first { $0.id == "sold" }?.value, Money.format(85, currency: "EUR", cents: true), "Rundung wie die Seite")
        XCTAssertNil(on.first { $0.id == "online" }?.value, "Inseratspreise bleiben an der Orientierung")
    }

    // MARK: WW-0264 (O-4)

    /// Tage nur mit beiden Zeitpunkten; „verkauft“ vor „online“ zählt nicht.
    func testTageZwischenDenEingaben() {
        XCTAssertNil(EarningsOne.entryGap([(listedAt: nil, soldAt: start), (listedAt: start, soldAt: nil)], calendar: calendar))
        let gap = EarningsOne.entryGap([
            (listedAt: start, soldAt: start + 2 * day),
            (listedAt: start, soldAt: start + 5 * day),
            (listedAt: nil, soldAt: start + 1 * day),
            (listedAt: start + 3 * day, soldAt: start),
        ], calendar: calendar)
        XCTAssertEqual(gap, EarningsOne.EntryGap(meanDays: 4, count: 2), "Mittel 3,5 gerundet, aus zwei Verkäufen")
    }

    func testMonateNurMitVerkauf() {
        let months = [MonthEarning(month: start, earned: 0, sold: 0), MonthEarning(month: start + 31 * day, earned: 40, sold: 2),
                      MonthEarning(month: start + 62 * day, earned: 10, sold: 1)]
        XCTAssertEqual(EarningsOne.soldMonths(months).map(\.sold), [1, 2], "neuester zuerst, ohne leere Monate")
    }

    // MARK: Texte

    func testTexteZweisprachigUndEhrlich() throws {
        let keys = ["earn3.mixedCurrency", "earn3.sell", "earn3.sell.lead", "earn3.sell.none", "earn3.title", "earn3.byMonth",
                    "earn3.line", "earn3.gap.title", "earn3.gap", "earn3.note", "flow.stand.sold.open", "done.next"]
        for lang in ["de", "en"] {
            let table = try strings(lang)
            for key in keys { XCTAssertNotNil(table[key], "\(key) \(lang)") }
            let earn3 = keys.compactMap { table[$0] }.joined(separator: " ").lowercased()
            for banned in ["verkaufsdauer", "sale duration", "prognose", "forecast", "durchschnittlich andere", "other sellers"] {
                XCTAssertFalse(earn3.contains(banned), "\(lang): \(banned)")
            }
            let lineFormat = try XCTUnwrap(table["earn3.line"])
            let line = String(format: lineFormat, locale: Locale(identifier: lang), "Vinted", 2, "12,50 €")
            XCTAssertTrue(line.contains("Vinted: 2") && line.contains("12,50 €"), line)
            let gapFormat = try XCTUnwrap(table["earn3.gap"])
            let gap = String(format: gapFormat, locale: Locale(identifier: lang), 4, 2)
            XCTAssertTrue(gap.contains(": 4") && gap.contains(": 2"), "Zahlen nach Doppelpunkt: \(gap)")
        }
        XCTAssertTrue(try strings("de")["earn3.note"]?.contains("eigenen Eingaben") == true)
        XCTAssertTrue(try strings("en")["earn3.note"]?.contains("own entries") == true)
    }

    // MARK: Quelltext: alles hängt am Schalter

    func testEarningsSeiteAmSchalter() throws {
        let earnings = try source("Sources/Views/OtherViews.swift")
        XCTAssertTrue(earnings.contains("let earningsOn = PreviewFlag.earnings.isOn"))
        XCTAssertTrue(earnings.contains("let pageCurrency: EarningsOne.Currency? = earningsOn ? EarningsOne.currency(of: items) : nil"))
        XCTAssertTrue(earnings.contains("let ledger: EarningsLedger? = earningsOn && summary.soldCount > 0 ? EarningsLedger.make(items) : nil"))
        XCTAssertTrue(earnings.contains("let ledgerOnTop = earningsOn && EarningsRing.ledgerOnTop(showsRing: showsRing, choice: ringChoice) && ledger != nil"),
                      "O-2 nur ohne Ziel (WW-0268: ab Werk gleich `!hasGoal`)")
        XCTAssertTrue(earnings.contains("if let average = ledger?.averagePerItem {"), "ein Durchschnitt")
        XCTAssertTrue(earnings.contains("EarningsOne.listingValue(of: items)"), "Stückzahl")
        XCTAssertTrue(earnings.contains("if earningsOn, !EarningsOne.sellable(items).isEmpty {"), "Verkauf eintragen")
        let noSales = try XCTUnwrap(earnings.range(of: "Text(T(\"earn.noSalesYet\"))"))
        let sell = try XCTUnwrap(earnings.range(of: "if earningsOn, !EarningsOne.sellable(items).isEmpty {"))
        XCTAssertTrue(earnings[noSales.upperBound..<sell.lowerBound].contains("                    }\n"), "Knopf auch nach dem ersten Verkauf")
        XCTAssertTrue(earnings.contains("EarningsOne.money(goal - earned)") || earnings.contains("money(goal - earned)"), "Ziel-Satz mit Seitenrundung")
        XCTAssertFalse(try source("Sources/Views/EarningsNumbersCard.swift").contains("perBoerse"), "keine doppelten Summen je Börse")
        XCTAssertTrue(earnings.contains("Text(\"€\")"), "ohne Schalter bleibt die alte Zeile")
        XCTAssertFalse(earnings.contains("items.first { $0.stage.isSold }?.analysis"), "keine zweite Währungsquelle")
        let ledgerCard = try source("Sources/Views/PreviewFlowViews.swift")
        XCTAssertFalse(ledgerCard.contains("T(\"earn2.fastest"), "keine „schnellster Verkauf“-Dauer")
    }

    func testNaechsteSchritteAmSchalter() throws {
        let stack = try source("Sources/Views/StackView.swift")
        XCTAssertTrue(stack.contains("soldValueAlways: PreviewFlag.earnings.isOn"))
        XCTAssertTrue(stack.contains("onSold: PreviewFlag.earnings.isOn ? onEarnings : nil"))
        let root = try source("Sources/Views/RootView.swift")
        XCTAssertTrue(root.contains("ShellTab(id: \"earnings\""))
        // WW-0277 (Video 10.12., D15): nur, solange es den Reiter „Einnahmen“ gibt (Archiv).
        XCTAssertTrue(root.contains("onEarnings: PreviewFlag.earnings.isOn && showsEarningsTab ? { tab = \"earnings\" } : nil"))
        let plan = try source("Sources/Views/SellPlanView.swift")
        XCTAssertTrue(plan.contains("if PreviewFlag.earnings.isOn {\n                if SoldElsewhere.openCount(of: item) > 0 { removeElsewhereCard }"),
                      "offene Löschbitten nach „verschickt“")
        XCTAssertTrue(plan.contains("Label(T(\"done.next\")"))
    }
}
