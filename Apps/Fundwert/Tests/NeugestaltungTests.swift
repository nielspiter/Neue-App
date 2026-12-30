import XCTest
import SwiftData
import SwiftUI
import PhotoCore
@testable import Fundwert

/// Prüft die Wirkung der Aufgaben P1 bis P8 (22.12.2026).
@MainActor
final class NeugestaltungTests: XCTestCase {
    override func tearDown() async throws {
        UserDefaults.standard.removeObject(forKey: FundLanguage.key)
        // Texte des Kerns wieder in der Sprache des Geräts.
        _ = AppRecipe.makeCore()
    }

    private func demo() throws -> AntiqueAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        return try JSONDecoder().decode(AntiqueAnalysis.self, from: Data(contentsOf: url))
    }

    // MARK: P1 Preise eingeben

    func testPriceEntryUnderstandsThousandsAndCents() {
        XCTAssertEqual(SoldItems.parse("1.250"), 1250)
        XCTAssertEqual(SoldItems.parse("1,250"), 1250)
        XCTAssertEqual(SoldItems.parse("1250,50"), 1250.5)
        XCTAssertEqual(SoldItems.parse("1.250,50 €"), 1250.5)
        XCTAssertEqual(SoldItems.parse("1,250.50"), 1250.5)
        XCTAssertEqual(SoldItems.parse("12.500.000"), 12_500_000)
        XCTAssertEqual(SoldItems.parse("45"), 45)
        XCTAssertEqual(SoldItems.parse("Unsinn"), 0)
        XCTAssertEqual(SoldItems.parse(""), 0)
    }

    // MARK: P2 Ehrliche Grenze

    func testPaywallNamesDailyAndMonthlyLimitInAllLanguages() {
        for option in FundLanguage.options {
            UserDefaults.standard.set(option.id, forKey: FundLanguage.key)
            let text = AppRecipe.paywall.benefits.map(\.text).joined(separator: " ")
            XCTAssertTrue(text.contains("10") && text.contains("100"), "\(option.id): \(text)")
            XCTAssertTrue(AppRecipe.paywall.freeNote?.contains("3") ?? false, option.id)
            let today = AppRecipe.config.texts["trial.today.detail"] ?? ""
            XCTAssertTrue(today.contains("10") && today.contains("100"), "\(option.id): \(today)")
        }
    }

    func testLimitStopsAfterTenADayAndHundredAMonth() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "fundwert.test.limit"))
        defaults.removePersistentDomain(forName: "fundwert.test.limit")
        let start = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 10, day: 1, hour: 12)))
        for day in 0..<10 {
            let date = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: day, to: start))
            XCTAssertEqual(FairUse.limit(now: date, defaults: defaults), .none)
            for _ in 0..<10 { FairUse.record(now: date, defaults: defaults) }
            XCTAssertEqual(FairUse.limit(now: date, defaults: defaults), day == 9 ? .month : .day)
        }
    }

    // MARK: P3 Daten sicher

    /// Speichern, Datei schließen, neu öffnen: Alles ist noch da.
    func testCollectionSurvivesReopeningTheStore() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appendingPathComponent("test.store")
        let id: UUID
        do {
            let container = try ModelContainer(for: Find.self, Piece.self, Heir.self, configurations: ModelConfiguration(url: url))
            let context = ModelContext(container)
            let find = Find(analysis: try demo(), photo: Data([1, 2, 3]))
            find.shelf = "Dachboden"
            find.valueFeedback = "no"
            find.checkedValue = 180
            find.questions = [PieceQuestion(question: "Wie alt?", answer: "Um 1880.", date: .now)]
            id = find.id
            context.insert(find)
            try context.save()
        }
        let container = try ModelContainer(for: Find.self, Piece.self, Heir.self, configurations: ModelConfiguration(url: url))
        let loaded = try XCTUnwrap(ModelContext(container).fetch(FetchDescriptor<Find>()).first)
        XCTAssertEqual(loaded.id, id)
        XCTAssertEqual(loaded.photo, Data([1, 2, 3]))
        XCTAssertEqual(loaded.shelf, "Dachboden")
        XCTAssertEqual(loaded.valueFeedback, "no")
        XCTAssertEqual(loaded.checkedValue, 180)
        XCTAssertEqual(loaded.questions.first?.answer, "Um 1880.")
        XCTAssertEqual(loaded.analysis?.visibleSpots.count, 2)
    }

    func testBackupKeepsOwnFeedback() throws {
        let find = Find(analysis: try demo(), photo: nil)
        find.valueFeedback = "yes"
        let file = try Backup.decode(try Backup.encode([find]))
        let container = try ModelContainer(for: Find.self, Piece.self, Heir.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        XCTAssertEqual(Backup.restore(file, existing: [], into: context), 1)
        try context.save()
        XCTAssertEqual(try context.fetch(FetchDescriptor<Find>()).first?.valueFeedback, "yes")
    }

    func testDeleteAllRemovesDataSettingsAndFiles() throws {
        let container = try ModelContainer(for: Find.self, Piece.self, Heir.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = ModelContext(container)
        context.insert(Find(analysis: try demo(), photo: nil))
        context.insert(Heir(name: "Anna"))
        try context.save()
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "fundwert.test.delete"))
        Loeschen.ownKeys.forEach { defaults.set("x", forKey: $0) }
        let badges = BadgeStore(badges: AppRecipe.badges, storageKey: "fundwert.test.badges")
        badges.evaluate("first_find", when: true)
        let copy = try Ablage.file("Sammlung.csv")
        try "a;b".write(to: copy, atomically: true, encoding: .utf8)

        try Loeschen.alles(context: context, badges: badges, defaults: defaults)

        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Find>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Heir>()), 0)
        XCTAssertFalse(badges.isUnlocked("first_find"))
        XCTAssertFalse(FileManager.default.fileExists(atPath: copy.path))
        for key in Loeschen.ownKeys { XCTAssertNil(defaults.object(forKey: key), key) }
    }

    // MARK: Erstangebot und Suchwörter

    func testFirstOfferComesOnceAfterASavedResult() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "erstangebot"))
        defaults.removePersistentDomain(forName: "erstangebot")
        XCTAssertFalse(Erstangebot.faellig(gesichert: false, hatZugang: false, defaults: defaults))
        XCTAssertFalse(Erstangebot.faellig(gesichert: true, hatZugang: true, defaults: defaults))
        XCTAssertTrue(Erstangebot.faellig(gesichert: true, hatZugang: false, defaults: defaults))
        XCTAssertFalse(Erstangebot.faellig(gesichert: true, hatZugang: false, defaults: defaults))
        defaults.removePersistentDomain(forName: "erstangebot")
    }

    func testShownSearchWordsAreTheOnesSent() throws {
        let analysis = try demo()
        let url = try XCTUnwrap(SoldItems.url(for: analysis, region: "DE"))
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
        XCTAssertEqual(items?.first { $0.name == "_nkw" }?.value, SoldItems.query(for: analysis))
    }

    // MARK: P4 eBay im eigenen Land

    func testSoldItemsOpenTheCountrySite() throws {
        let expected = ["DE": "www.ebay.de", "AT": "www.ebay.at", "FR": "www.ebay.fr", "US": "www.ebay.com",
                        "GB": "www.ebay.co.uk", "PL": "www.ebay.pl", "SE": "www.ebay.com"]
        for (region, host) in expected {
            XCTAssertEqual(SoldItems.url(for: try demo(), region: region)?.host, host, region)
            XCTAssertEqual(SaleChannel.find("ebay")?.searchURL(for: "Teak Sideboard", region: region)?.host, host, region)
            XCTAssertEqual(SaleChannel.find("ebay")?.sellLink(region: region)?.host, host, region)
        }
    }

    // MARK: P5 Sprachwechsel

    func testLanguageSwitchReachesPaywallBadgesAndCoreTexts() {
        UserDefaults.standard.set("de", forKey: FundLanguage.key)
        _ = AppRecipe.makeCore()
        let german = (AppRecipe.paywall.headline, AppRecipe.badges[0].title, FurnitureRecipe.badges[0].title)
        XCTAssertEqual(CoreText.current("paywall.restore"), "Wiederherstellen")
        XCTAssertEqual(CoreText.current("paywall.terms"), "Nutzungsbedingungen")
        UserDefaults.standard.set("fr", forKey: FundLanguage.key)
        let core = AppRecipe.makeCore()
        XCTAssertNotEqual(core.paywall.headline, german.0)
        XCTAssertNotEqual(AppRecipe.badges[0].title, german.1)
        XCTAssertNotEqual(FurnitureRecipe.badges[0].title, german.2)
        // Eigener Wortlaut und reiner Kern-Text wechseln beide.
        XCTAssertEqual(CoreText.current("paywall.restore"), "Restaurer")
        XCTAssertEqual(CoreText.current("paywall.terms"), "Conditions d'utilisation")
        XCTAssertEqual(CoreText.current("settings.delete.message"), T("core.delete.message"))
    }

    func testCoreTextsLoadForEveryLanguage() {
        for option in FundLanguage.options {
            XCTAssertGreaterThan(CoreTexts.table(option.id).count, 100, option.id)
        }
    }

    /// Eigene Wortlaute haben dieselben Platzhalter wie der Kern-Text, sonst stünde „%@“ auf dem Bildschirm.
    func testOwnCoreTextsKeepThePlaceholders() throws {
        let german = CoreTexts.table("de")
        UserDefaults.standard.set("de", forKey: FundLanguage.key)
        for (key, own) in AppRecipe.ownTexts {
            // Die faire Grenze steht hier als fertige Zahl.
            let core = try XCTUnwrap(german[key], key)
            XCTAssertEqual(own.components(separatedBy: "%").count, core.components(separatedBy: "%").count, key)
        }
    }

    // MARK: P6 Marke ohne Wert

    func testMarkWithoutValueIsAResultWithoutPrice() throws {
        var analysis = try demo()
        analysis.value = PriceEstimate(low: 0, typical: 0, high: 0, currency: "EUR")
        XCTAssertFalse(analysis.isShowable)
        analysis.marks = [Mark(name: "Gekreuzte Schwerter", location: "Boden", meaning: "Ähnelt der Marke von Meissen")]
        XCTAssertTrue(analysis.isMarkOnly)
        XCTAssertTrue(analysis.isShowable)
        XCTAssertFalse(analysis.isUsable)
        XCTAssertTrue(Valuation.isUndetermined(analysis))
        XCTAssertEqual(Valuation.totals(of: [Find(analysis: analysis, photo: nil)]).count, 0)
    }

    // MARK: P7 Jede Frage wirkt

    func testEveryWelcomeQuestionChangesTheRequest() {
        for question in AppRecipe.questions {
            guard case .choice(let options) = question.kind else { continue }
            let sent = options.map { option in
                AppRecipe.scanConfig(answers: OnboardingAnswers(values: [question.id: option.id])).context()
            }
            XCTAssertEqual(Set(sent).count, options.count, question.id)
        }
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["situation"])
    }

    // MARK: P8 Seltenheit und Schadstelle

    func testRarityAndDamageSpotAreOptional() throws {
        let with = try demo()
        XCTAssertEqual(with.rarityTitle, T("rarity.uncommon"))
        XCTAssertEqual(with.visibleSpots.count, 2, "Abplatzung und Kratzer")
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoFind", withExtension: "json"))
        var json = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
        json["rarity"] = nil
        json["damage_spots"] = nil
        let without = try JSONDecoder().decode(AntiqueAnalysis.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertNil(without.rarityTitle)
        XCTAssertTrue(without.visibleSpots.isEmpty)
        var unknown = with
        unknown.rarity = "unknown"
        unknown.damageSpots = [DamageSpot(label: "x", x: 1.4, y: 0.2)]
        XCTAssertNil(unknown.rarityTitle)
        XCTAssertTrue(unknown.visibleSpots.isEmpty)
    }

    /// Der Punkt sitzt auch auf dem freigestellten Ausschnitt an derselben Stelle.
    func testDamageSpotMovesWithTheCutout() throws {
        let box = CGRect(x: 0.25, y: 0.1, width: 0.5, height: 0.8)
        let point = try XCTUnwrap(Freisteller.place(DamageSpot(label: "Chip", x: 0.5, y: 0.5), in: box))
        XCTAssertEqual(point.x, 0.5, accuracy: 0.001)
        XCTAssertEqual(point.y, 0.5, accuracy: 0.001)
        XCTAssertNil(Freisteller.place(DamageSpot(label: "Chip", x: 0.05, y: 0.5), in: box))
    }

    func testCutoutFindsTheVisiblePiece() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: CGSize(width: 200, height: 200), format: format).image { context in
            UIColor.blue.setFill()
            context.fill(CGRect(x: 50, y: 20, width: 100, height: 60))
        }
        let box = try XCTUnwrap(Freisteller.visibleBox(try XCTUnwrap(image.cgImage)))
        XCTAssertEqual(box.minX, 0.25, accuracy: 0.02)
        XCTAssertEqual(box.minY, 0.1, accuracy: 0.02)
        XCTAssertEqual(box.height, 0.3, accuracy: 0.02)
    }

    // MARK: Wert je Zustand

    func testConditionStageMovesPriceButNotTheScale() throws {
        let analysis = try demo()
        XCTAssertTrue(Valuation.hasStages(analysis))
        let own = Valuation.conditionStage(analysis.condition)
        XCTAssertEqual(Valuation.range(for: analysis, stage: own), analysis.value.normalized)
        let damaged = Valuation.range(for: analysis, stage: "damaged")
        let best = Valuation.range(for: analysis, stage: "very_good")
        XCTAssertLessThan(damaged.high, best.high)
        XCTAssertLessThanOrEqual(best.high, Valuation.scaleMax(for: analysis))
        XCTAssertEqual(Valuation.scaleMax(for: analysis), 600)
        XCTAssertGreaterThan(Valuation.scaleMax(for: analysis, asking: 2000), 2000)
    }

    func testControlIsHiddenWithoutThreeRanges() throws {
        var analysis = try demo()
        analysis.valueByCondition = nil
        XCTAssertFalse(Valuation.hasStages(analysis))
        XCTAssertEqual(Valuation.range(for: analysis, stage: "damaged"), analysis.value.normalized)
    }

    func testScaleEndsOnARoundNumber() {
        XCTAssertEqual(Valuation.niceMax(480), 500)
        XCTAssertEqual(Valuation.niceMax(720), 800)
        XCTAssertEqual(Valuation.niceMax(1300), 2000)
        XCTAssertEqual(Valuation.niceMax(520), 600)
        XCTAssertEqual(Valuation.niceMax(210), 300)
        XCTAssertEqual(Valuation.niceMax(0), 10)
        XCTAssertEqual(Valuation.niceMax(.nan), 10)
    }

    // MARK: D4 und D6

    func testRowsUnderTheResultHaveAtMostTwoSentences() {
        XCTAssertEqual(Valuation.sentences("Eins ist da. Zwei ist da. Drei ist da."), "Eins ist da. Zwei ist da.")
        XCTAssertEqual(Valuation.sentences("Ohne Punkt"), "Ohne Punkt")
        XCTAssertEqual(Valuation.sentences(""), "")
    }

    func testFleaHeadlineNamesTheLimit() throws {
        let analysis = try demo()
        XCTAssertEqual(Valuation.fleaLimit(analysis.value, asking: 45), 150)
        XCTAssertEqual(Valuation.fleaLimit(analysis.value, asking: 200), 250)
        XCTAssertEqual(Valuation.fleaHeadline(for: analysis, asking: 45, call: .worth), T("flea.limit", Geld.format(150, currency: "EUR")))
        XCTAssertEqual(Valuation.offer(asking: 45, value: analysis.value), 35)
    }

    func testFleaDealNamesPriceAndOffer() throws {
        let analysis = try demo()
        let euro = { (value: Double) in Geld.format(value, currency: "EUR") }
        XCTAssertEqual(Valuation.fleaDeal(for: analysis, asking: 45, call: .worthIfGenuine), T("flea.deal", euro(45), euro(35)))
        // Zu teuer, unklar oder so billig, dass Handeln nichts bringt: kein Gebot.
        XCTAssertNil(Valuation.fleaOffer(for: analysis, asking: 900, call: .leave))
        XCTAssertNil(Valuation.fleaOffer(for: analysis, asking: 45, call: .unclear))
        XCTAssertNil(Valuation.fleaOffer(for: analysis, asking: 1, call: .worth))
        XCTAssertEqual(Valuation.fleaDeal(for: analysis, asking: 900, call: .leave), T("flea.max", euro(250)))
    }

    /// Derselbe Stuhl kostet überall dasselbe, und sein Stil passt zum Namen.
    func testSampleChairHasOnePrice() throws {
        for option in FundLanguage.options {
            UserDefaults.standard.set(option.id, forKey: FundLanguage.key)
            let url = try XCTUnwrap(FundLanguage.resource("DemoPiece", "json"), option.id)
            let piece = try JSONDecoder().decode(FurnitureAppraisal.self, from: Data(contentsOf: url))
            XCTAssertEqual(piece.value.asIs, Beispielstueck.stuhl.spanne, option.id)
            XCTAssertEqual(piece.piece.title, T("mw.seed.chair"), option.id)
        }
    }

    func testCountNeverStandsAlone() {
        UserDefaults.standard.set("de", forKey: FundLanguage.key)
        XCTAssertEqual(Valuation.sumTitle(3), "Alle 3\u{00A0}zusammen")
        XCTAssertEqual(Valuation.sumTitle(1), "1 Stück")
    }
}
