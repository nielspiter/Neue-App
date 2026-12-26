import XCTest
import PhotoCore
@testable import Wiederwert

/// Design „Schaufenster“ (Inhaber-Wahl B, 23.12.2026): Aufbau der Startseite, Preis-Lineal, passende Fragen je Ware, Wortlaut.
@MainActor
final class ShowcaseTests: XCTestCase {
    private func analysis(group: String?, category: String, title: String = "Teil") throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        var value = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        value.itemGroup = group
        value.item.category = category
        value.item.title = title
        return value
    }

    // MARK: Startseite

    func testTilesUpToElevenRowsFromTwelve() {
        XCTAssertEqual(StartLayout.style(count: 1, searching: false, sold: false, height: 852), .tiles)
        XCTAssertEqual(StartLayout.style(count: 11, searching: false, sold: false, height: 852), .tiles)
        XCTAssertEqual(StartLayout.style(count: 12, searching: false, sold: false, height: 852), .rows)
        XCTAssertEqual(StartLayout.style(count: 30, searching: false, sold: false, height: 852), .rows)
        XCTAssertEqual(StartLayout.style(count: 30, searching: false, sold: true, height: 852), .tiles, "Verkauft immer zwei Spalten")
        XCTAssertEqual(StartLayout.style(count: 2, searching: true, sold: false, height: 852), .rows)
    }

    /// Niedrige iPhones: Zeilen statt Kacheln und ein kleineres Foto, damit keine Zahl in der Ausblendung liegt.
    func testShortPhonesShowRowsAndASmallerPhoto() {
        XCTAssertEqual(StartLayout.style(count: 3, searching: false, sold: false, height: 667), .rows)
        XCTAssertEqual(StartLayout.style(count: 3, searching: false, sold: true, height: 667), .tiles)
        XCTAssertEqual(StartLayout.heroHeight(count: 3, size: CGSize(width: 393, height: 852)), 256)
        XCTAssertEqual(StartLayout.heroHeight(count: 1, size: CGSize(width: 393, height: 852)), 420, "ein Teil füllt die Seite")
        XCTAssertEqual(StartLayout.heroHeight(count: 3, size: CGSize(width: 375, height: 667)), 200)
        XCTAssertEqual(StartLayout.heroHeight(count: 30, size: CGSize(width: 375, height: 667)), 200)
        XCTAssertEqual(StartLayout.heroHeight(count: 3, size: CGSize(width: 320, height: 568)), 120)
        XCTAssertEqual(StartLayout.exampleHeight(CGSize(width: 393, height: 852)), 470)
    }

    func testOnlyOneItemIsLarge() {
        XCTAssertEqual(StartLayout.hero([1, 2, 3, 4], showsAll: true) { $0 % 2 == 0 }, 1, "das erste, das etwas braucht")
        XCTAssertNil(StartLayout.hero([1, 3], showsAll: true) { $0 % 2 == 0 }, "braucht nichts etwas, ist nichts groß")
        XCTAssertEqual(StartLayout.hero([1], showsAll: true) { _ in false }, 0, "ein einziges Teil")
        XCTAssertNil(StartLayout.hero([2], showsAll: false) { _ in true }, "nur in der Gesamtansicht")
        XCTAssertNil(StartLayout.hero([Int](), showsAll: true) { _ in true })
    }

    /// Kurze Wörter in der Zeile; der volle Wortlaut des Inhabers bleibt Überschrift der Gruppe und Ansage.
    func testOwnerWordingStaysReachable() throws {
        // Wortlaut im Deutschen, unabhängig von der Sprache des Test-iPhones.
        let german = try XCTUnwrap(Bundle(path: try XCTUnwrap(Bundle.main.path(forResource: "de", ofType: "lproj"))))
        func de(_ key: String) -> String { german.localizedString(forKey: key, value: "__fehlt__", table: nil) }
        let rest = ["stack.filter.ready", "stack.filter.online", "stack.filter.sold"]
        let short = ["show.filter.check"] + rest
        let full = [Video12Overview.prepareKey] + rest
        XCTAssertEqual(short.map(de), ["Prüfen", "Begonnen", "Online", "Verkauft"])
        XCTAssertEqual(full.map(de), ["Inserat prüfen und einstellen", "Begonnen", "Online", "Verkauft"])
        // Genau diese Texte zeigt die App.
        XCTAssertEqual(StackFilter.heroFilters.map(StatusFilterRow.short), short.map { T($0) })
        XCTAssertEqual(StackFilter.heroFilters.map { $0.tileLabel(merged: true) }, full.map { T($0) })
        XCTAssertEqual(StackFilter.toCheck.accessibilityLabel(count: 2, merged: true),
                       T("stack.filter.a11y.many", T(Video12Overview.prepareKey), 2))
    }

    /// Zahlen am Lineal wie im Entwurf: 20, 25, 30, 35, 40; bei großen Beträgen weniger, nie am Rand.
    func testRulerNumbers() throws {
        let small = try XCTUnwrap(PriceScale(low: 22, high: 40, value: 30))
        XCTAssertEqual(small.labels.filter { $0 >= 20 && $0 <= 40 }, [20, 25, 30, 35, 40])
        let large = try XCTUnwrap(PriceScale(low: 900, high: 1600, value: 1200))
        XCTAssertFalse(large.labels.isEmpty)
        XCTAssertLessThanOrEqual(large.labels.count, 5)
    }

    func testMissingSizeIsSaidPlainly() throws {
        let item = ClosetItem(analysis: try analysis(group: "knitwear", category: "Pullover"), photo: nil, strategy: .fair)
        // Runde 8: Die Zeile nennt dieselbe Zahl wie das Teil und die Inserate; die Größe ist darin enthalten.
        let line = WareLine.make(StackRowContent(item: item, showPrice: true), item: item)
        let missing = MissingFlow.open(item, showPrice: true)
        XCTAssertTrue(missing.contains { $0.field == .size }, "Beispiel ohne Größe erwartet")
        XCTAssertEqual(line.text, MissingNamesLine.count(missing.count))
        XCTAssertTrue(line.open)
    }

    func testLineUnderAnItem() throws {
        let item = ClosetItem(analysis: try analysis(group: "bag", category: "Tasche"), photo: nil, strategy: .fair)
        PriceStep.apply(PriceDecision(askingPrice: 40, origin: .own), to: item)
        XCTAssertTrue(WareLine.make(StackRowContent(item: item, showPrice: true), item: item).open, "noch zu prüfen")
        item.confirmedFacts = Selling.bulkConfirm(try XCTUnwrap(item.analysis), alreadyConfirmed: [])
        item.listingReadyAt = .now
        item.recordListed(.vinted, listed: true, now: .now)
        item.stage = .listed
        let line = WareLine.make(StackRowContent(item: item, showPrice: true), item: item)
        XCTAssertFalse(line.open)
        XCTAssertEqual(line.text, "Online, Vinted")
        item.stage = .done
        item.soldPlatformRaw = "vinted"
        item.soldAt = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 12))
        XCTAssertTrue(WareLine.soldText(item).hasPrefix("Vinted, "))
        XCTAssertTrue(WareLine.soldText(item).contains("12"))
    }

    // MARK: Preis

    func testScaleShowsTheEstimateAndTheChosenPrice() throws {
        let scale = try XCTUnwrap(PriceScale(low: 22, high: 40, value: 30))
        XCTAssertEqual(scale.step, 1)
        XCTAssertLessThan(scale.start, 22)
        XCTAssertGreaterThan(scale.end, 40)
        XCTAssertEqual(scale.value(at: scale.position(30)), 30)
        XCTAssertEqual(scale.value(at: 0), scale.start)
        XCTAssertLessThanOrEqual(scale.ticks.count, 36)
        let wide = try XCTUnwrap(PriceScale(low: 300, high: 900, value: 1200))
        XCTAssertGreaterThanOrEqual(wide.end, 1200, "eigener Preis außerhalb der Schätzung bleibt auf dem Lineal")
        XCTAssertLessThanOrEqual(wide.ticks.count, 37)
        XCTAssertGreaterThanOrEqual(try XCTUnwrap(PriceScale(low: 1, high: 3, value: 1)).value(at: 0), 1, "nie unter 1")
        XCTAssertNil(PriceScale(low: 0, high: 0, value: 10), "ohne Schätzung kein Lineal")
    }

    func testOriginOfTheTakenPrice() {
        XCTAssertEqual(PricePage.origin(of: 30, suggestion: 30, lastSale: nil), .chosen)
        XCTAssertEqual(PricePage.origin(of: 28, suggestion: 30, lastSale: 28), .lastSale)
        XCTAssertEqual(PricePage.origin(of: 33, suggestion: 30, lastSale: 28), .own)
    }

    // MARK: Passende Frage je Ware

    func testShapeAndMissingField() throws {
        XCTAssertEqual(ItemShape.of(group: "knitwear", category: "Strickpullover", title: ""), .wearable)
        XCTAssertEqual(ItemShape.of(group: "other", category: "Stuhl", title: "Küchenstuhl"), .furniture)
        XCTAssertEqual(ItemShape.of(group: "other", category: "Kleingerät", title: "Toaster"), .device)
        XCTAssertEqual(ItemShape.of(group: "bag", category: "Tasche", title: "Handytasche"), .wearable)
        XCTAssertEqual(ItemShape.of(group: "other", category: "Buch", title: "Roman"), .other)

        XCTAssertEqual(MissingField.of(try analysis(group: "knitwear", category: "Strickpullover"), facts: [], dimensions: nil), .size(shoes: false))
        XCTAssertEqual(MissingField.of(try analysis(group: "sneakers_shoes", category: "Sneaker"), facts: [], dimensions: nil), .size(shoes: true))
        XCTAssertEqual(MissingField.of(try analysis(group: "other", category: "Stuhl"), facts: [], dimensions: nil), .dimensions(""))
        XCTAssertEqual(MissingField.of(try analysis(group: "other", category: "Toaster"), facts: [], dimensions: nil), .works(nil))
        let sized = PriceStep.withSize(try analysis(group: "knitwear", category: "Strickpullover"), size: "M")
        XCTAssertNil(MissingField.of(sized, facts: [], dimensions: nil), "Größe eingetragen: keine Frage mehr")
    }

    /// „Funktioniert es?“ steht im Inserat, sobald der Verkäufer antwortet, und nur dann.
    func testFunctionReachesTheListing() throws {
        let item = ClosetItem(analysis: try analysis(group: "other", category: "Toaster", title: "Toaster"), photo: nil, strategy: .fair)
        XCTAssertFalse(try XCTUnwrap(Selling.handoverPayload(for: item, platform: .kleinanzeigen, newSurface: true)).text.contains("Funktion:"))
        item.confirmedFacts = ItemFunction.set(.no, in: ItemFunction.set(.yes, in: item.confirmedFacts))
        XCTAssertEqual(ItemFunction.read(item.confirmedFacts), .no, "die letzte Antwort gilt")
        let text = try XCTUnwrap(Selling.handoverPayload(for: item, platform: .kleinanzeigen, newSurface: true)).text
        XCTAssertTrue(text.contains(T("show.listing.works.no")))
        item.lengthCm = 30
        XCTAssertEqual(ItemDimensions.listingLine(of: item, facts: item.confirmedFacts)?.components(separatedBy: "\n").count, 2)
    }

    // MARK: Verkauft

    func testSoldCaptionNamesThePeriod() throws {
        let day = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 23)))
        XCTAssertTrue(SoldHeader.caption(.month, now: day).contains(day.formatted(.dateTime.month(.wide).locale(AppLanguage.locale))))
        XCTAssertEqual(Set(EarningsPeriod.allCases.map { SoldHeader.caption($0, now: day) }).count, EarningsPeriod.allCases.count)
    }

    func testTextsInAllLanguages() throws {
        let keys = ["show.filter.check", "show.price.take", "show.price.negotiable", "show.works.title", "show.photo.retake", "show.sold.button"]
        for code in AppLanguage.codes {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in keys { XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "?", table: nil), "?", "\(code) \(key)") }
        }
    }

    /// Alte Oberfläche und App Store unverändert: Freigabe aus, alte Zeilen und Leiste noch im Quelltext.
    func testOldSurfaceStays() throws {
        XCTAssertFalse(NewSurface.released)
        let parts = try String(contentsOf: URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Showcase/ShowcaseParts.swift"), encoding: .utf8)
        XCTAssertTrue(parts.contains("TabShell(tabs: tabs, selection: $selection"))
        XCTAssertTrue(parts.contains("PhotoCore.Card(padding: padding) { content }"))
        XCTAssertTrue(parts.contains("content.screenBackground()"))
    }
}
