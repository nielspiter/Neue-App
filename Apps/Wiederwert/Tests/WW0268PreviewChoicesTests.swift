import XCTest
@testable import Wiederwert

/// WW-0268 bis WW-0270: drei offene Entscheidungen zur Wahl in der Vorschau. Ab Werk (leer) und ohne Vorschau-Seite genau
/// wie heute; Monatsvergleich ehrlich bei 0; Empfehlung nur mit Orientierung und ohne den eigenen Preis zu ändern.
final class WW0268PreviewChoicesTests: XCTestCase {
    private func defaults() -> UserDefaults {
        let name = "WW0268-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        d.removePersistentDomain(forName: name)
        return d
    }

    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: 12))!
    }

    private func sale(_ price: Double, _ at: Date?) -> Selling.SaleEntry {
        (isSold: true, soldAt: at, soldPrice: price, purchasePrice: 0)
    }

    private func source(_ path: String) throws -> String {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let text = try? String(contentsOf: app.appendingPathComponent(path), encoding: .utf8) else {
            throw XCTSkip("Quelltext nicht lesbar")
        }
        return text
    }

    private func strings(_ language: String) throws -> String {
        try source("Resources/\(language).lproj/Localizable.strings")
    }

    // MARK: Wahl lesen

    func testAbWerkUndOhneVorschauLeer() {
        let d = defaults()
        XCTAssertNil(EarningsRing.current(defaults: d, available: true))
        XCTAssertNil(PhotoChangeReanalyze.current(defaults: d, available: true))
        XCTAssertNil(PriceRecommendation.current(defaults: d, available: true))
        d.set(EarningsRing.monthCompare.rawValue, forKey: EarningsRing.defaultsKey)
        d.set(PhotoChangeReanalyze.notice.rawValue, forKey: PhotoChangeReanalyze.defaultsKey)
        d.set(PriceRecommendation.show.rawValue, forKey: PriceRecommendation.defaultsKey)
        XCTAssertEqual(EarningsRing.current(defaults: d, available: true), .monthCompare)
        XCTAssertEqual(PhotoChangeReanalyze.current(defaults: d, available: true), .notice)
        XCTAssertEqual(PriceRecommendation.current(defaults: d, available: true), .show)
        // Keine Test-Fassung (App Store): gespeicherte Wahl wirkt nicht.
        XCTAssertNil(EarningsRing.current(defaults: d, available: false))
        XCTAssertNil(PhotoChangeReanalyze.current(defaults: d, available: false))
        XCTAssertNil(PriceRecommendation.current(defaults: d, available: false))
    }

    func testUnbekannteWerteSindAbWerk() {
        XCTAssertNil(EarningsRing.parse(""))
        XCTAssertNil(EarningsRing.parse(nil))
        XCTAssertNil(EarningsRing.parse("ring"))
        XCTAssertEqual(EarningsRing.parse("noRing"), .noRing)
        XCTAssertNil(PhotoChangeReanalyze.parse(""))
        XCTAssertNil(PriceRecommendation.parse("show"))
        XCTAssertEqual(PriceRecommendation.parse("showRecommendation"), .show)
    }

    // MARK: WW-0268 Ring

    func testRingAbWerkGenauWieHeute() {
        for hasGoal in [true, false] {
            XCTAssertEqual(EarningsRing.showsRing(hasGoal: hasGoal, choice: nil), hasGoal)
            XCTAssertEqual(EarningsRing.ledgerOnTop(showsRing: EarningsRing.showsRing(hasGoal: hasGoal, choice: nil), choice: nil),
                           !hasGoal, "Rechnung oben ab Werk genau ohne Ziel")
        }
    }

    func testKeinRingUndMonatsvergleich() {
        XCTAssertFalse(EarningsRing.showsRing(hasGoal: true, choice: .noRing))
        XCTAssertFalse(EarningsRing.showsRing(hasGoal: true, choice: .monthCompare))
        XCTAssertTrue(EarningsRing.ledgerOnTop(showsRing: false, choice: .noRing))
        XCTAssertFalse(EarningsRing.ledgerOnTop(showsRing: false, choice: .monthCompare), "Vergleich behält die Karte")
    }

    func testMonatsvergleichAusDenselbenVerkaeufen() throws {
        let now = date(2026, 12, 10)
        let entries = [sale(30, date(2026, 12, 2)), sale(10, date(2026, 12, 9)), sale(20, date(2026, 11, 30)),
                       sale(99, date(2026, 10, 15)), sale(50, nil)]
        let compare = MonthComparison.make(entries: entries, now: now, calendar: calendar)
        XCTAssertEqual(compare.thisMonth, 40, accuracy: 0.001)
        XCTAssertEqual(compare.lastMonth, 20, accuracy: 0.001)
        XCTAssertEqual(compare.thisMonth,
                       Selling.periodEarnings(entries: entries, period: .month, now: now, calendar: calendar).revenue, accuracy: 0.001)
        XCTAssertEqual(compare.trend, .up)
        XCTAssertEqual(try XCTUnwrap(compare.change), 1.0, accuracy: 0.001)
    }

    func testLetzterMonatNullKeineProzent() throws {
        let zero = MonthComparison(thisMonth: 25, lastMonth: 0)
        XCTAssertNil(zero.change, "keine Teilung durch 0")
        XCTAssertEqual(zero.trend, .up)
        let lines = zero.lines(includeThis: true) { "\(Int($0))" }
        XCTAssertEqual(lines.count, 3)
        XCTAssertFalse(lines.joined().contains("%"), "keine Prozentangabe")
        XCTAssertTrue(lines.joined().contains("0"), "letzter Monat mit 0 genannt")
        let empty = MonthComparison(thisMonth: 0, lastMonth: 0)
        XCTAssertNil(empty.change)
        XCTAssertEqual(empty.trend, .bothEmpty)
        XCTAssertEqual(MonthComparison(thisMonth: 10, lastMonth: 10).trend, .same)
        XCTAssertEqual(MonthComparison(thisMonth: 5, lastMonth: 20).trend, .down)
        XCTAssertEqual(try XCTUnwrap(MonthComparison(thisMonth: 5, lastMonth: 20).change), -0.75, accuracy: 0.001)
        XCTAssertEqual(MonthComparison(thisMonth: 5, lastMonth: 20).lines(includeThis: false) { "\($0)" }.count, 2)
    }

    func testLetzterMonatAmJahreswechsel() {
        let now = date(2027, 1, 1)
        let entries = [sale(12, date(2026, 12, 31)), sale(8, date(2027, 1, 1))]
        let compare = MonthComparison.make(entries: entries, now: now, calendar: calendar)
        XCTAssertEqual(compare.thisMonth, 8, accuracy: 0.001)
        XCTAssertEqual(compare.lastMonth, 12, accuracy: 0.001)
    }

    // MARK: WW-0270 Empfehlung

    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    func testEmpfehlungAbWerkUnveraendert() throws {
        let analysis = try demo()
        XCTAssertEqual(PriceStep.helperLine(analysis, recommend: false), PriceStep.helperLine(analysis))
        let recommended = try XCTUnwrap(PriceRecommendation.text(analysis))
        XCTAssertTrue(PriceStep.helperLine(analysis, recommend: true).hasPrefix(recommended))
        XCTAssertTrue(PriceStep.helperLine(analysis, recommend: true).contains(T("result.orientation.honest")), "ehrlicher Satz bleibt")
    }

    func testEmpfehlungNurMitOrientierung() throws {
        var analysis = try demo()
        analysis.price.high = 0
        analysis.price.low = 0
        analysis.price.typical = 0
        XCTAssertNil(PriceRecommendation.text(analysis))
        XCTAssertEqual(PriceStep.helperLine(analysis, recommend: true), PriceStep.helperLine(analysis))
    }

    // MARK: Texte und Quelltext

    func testTexteInBeidenSprachen() throws {
        let de = try strings("de")
        let en = try strings("en")
        XCTAssertTrue(de.contains("\"earn.compare.last\" = \"Letzter Monat: %@\";"))
        XCTAssertTrue(de.contains("\"price.recommended\" = \"Empfohlen: etwa %@, aus der Orientierung\";"))
        XCTAssertTrue(de.contains("\"labs.ring.monthCompare\" = \"Monatsvergleich statt Ring\";"))
        XCTAssertTrue(en.contains("\"earn.compare.last\" = \"Last month: %@\";"))
        for key in ["labs.choice.asNow", "labs.ring", "labs.ring.note", "labs.ring.noRing", "labs.photoChange", "labs.photoChange.note",
                    "labs.photoChange.noticeAfterPhotoChange", "photos.changed.reanalyze", "labs.recommend", "labs.recommend.note",
                    "labs.recommend.showRecommendation", "earn.compare.this", "earn.compare.up", "earn.compare.up.percent",
                    "earn.compare.down", "earn.compare.down.percent", "earn.compare.same", "earn.compare.none"] {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
    }

    func testQuelltextAngebunden() throws {
        let page = try source("Sources/Views/PreviewPageView.swift")
        XCTAssertTrue(page.contains("@AppStorage(EarningsRing.defaultsKey) private var earningsRing = \"\""))
        XCTAssertTrue(page.contains("@AppStorage(PhotoChangeReanalyze.defaultsKey) private var photoChange = \"\""))
        XCTAssertTrue(page.contains("@AppStorage(PriceRecommendation.defaultsKey) private var recommendation = \"\""))
        let watch = try source("Sources/PreviewPage.swift")
        XCTAssertTrue(watch.contains("@AppStorage(EarningsRing.defaultsKey) private var earningsRing = \"\""))
        XCTAssertTrue(watch.contains("@AppStorage(PriceRecommendation.defaultsKey) private var recommendation = \"\""))
        let choices = try source("Sources/PreviewChoices.swift")
        XCTAssertTrue(choices.contains("guard available else { return \"\" }"), "ohne Vorschau-Seite ab Werk")
        let earnings = try source("Sources/Views/OtherViews.swift")
        XCTAssertTrue(earnings.contains("if ringChoice == .monthCompare {"))
        let photos = try source("Sources/Views/ItemPhotosCard.swift")
        XCTAssertTrue(photos.contains("if photosChangedFor == item.id, PhotoChangeReanalyze.isOn {"))
        let result = try source("Sources/Views/ItemResultView.swift")
        XCTAssertTrue(result.contains("PriceStep.helperLine(current, recommend: PriceRecommendation.isOn)"))
        XCTAssertFalse(choices.contains("setDecision"), "Empfehlung setzt nie den eigenen Preis")
    }
}
