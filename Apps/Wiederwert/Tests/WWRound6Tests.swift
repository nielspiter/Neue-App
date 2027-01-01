import XCTest
import SwiftData
import SwiftUI
import UserNotifications
import PhotoCore
@testable import Wiederwert

/// Runde 6 (25.12.2026): Tafel mit Warnung und eigenem Preis (H1), online und eine weitere Börse (H2), „Doch nicht online“ (H3), ein Fokus
/// je Feld (H4), Cent überall (H5), eigene Bezahlseite (H6), eine Zahl fehlender Angaben, Namen unter ihren Balken, Wortlaut.
@MainActor
final class WWRound6Tests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_798_000_000)
    private var suite = ""
    private var defaults = UserDefaults.standard

    override func setUp() async throws {
        suite = "WWRound6-\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
    }

    override func tearDown() async throws { defaults.removePersistentDomain(forName: suite) }

    private func item(sized: Bool = false) throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return ClosetItem(analysis: sized ? PriceStep.withSize(analysis, size: "M") : analysis, photo: nil, strategy: .fair)
    }

    private func source(_ path: String) throws -> String {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let text = try? String(contentsOf: app.appendingPathComponent(path), encoding: .utf8) else { throw XCTSkip("Quelltext nicht lesbar: \(path)") }
        return text
    }

    private func strings(_ code: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
        return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
    }

    // MARK: H1

    func testBoardLeavesOutWhatMayAlreadyBeThere() throws {
        let item = try item()
        let boersen: [Boerse.ID] = [.kleinanzeigen, .vinted, .ebay]
        Video12Offer.create(on: item, boersen: [.vinted], now: now)
        item.recordHandedOver(.vinted, now: now, via: .app)
        XCTAssertTrue(Video12Offer.mayBeOnline(item, on: .vinted))
        let cells = BoerseBoard.preselected(items: [item], boersen: boersen)
        XCTAssertFalse(cells.contains(BoardCell(itemID: item.id, boerse: .vinted)), "an die App gegeben: nicht vorausgewählt")
        XCTAssertEqual(cells.count, 2)
        // Bewusst angewählt bleibt es in der Reihe.
        XCTAssertEqual(BoerseBoard.queue(cells.union([BoardCell(itemID: item.id, boerse: .vinted)]), items: [item], boersen: boersen).count, 3)
        // Die ganze Zeile an und aus fasst es nicht an.
        XCTAssertFalse(BoerseBoard.toggledRow([], item: item, boersen: boersen).contains(BoardCell(itemID: item.id, boerse: .vinted)))
    }

    func testBoardKeepsOwnPricesAndTakesTheSuggestion() throws {
        let item = try item()
        var draft = BoerseDraft()
        draft.overrides[BoerseField.price.rawValue] = "28"
        item.setDraft(draft, on: .vinted, now: now)
        let queue = [BoardCell(itemID: item.id, boerse: .kleinanzeigen), BoardCell(itemID: item.id, boerse: .vinted)]
        let suggested = Video12Offer.suggestedPrice(of: item, showPrice: true)
        BoerseBoard.prepare(queue, items: [item], showPrice: true, now: now)
        XCTAssertEqual(Video12Offer.cells(items: [item]).count, 2, "fehlendes Inserat angelegt")
        XCTAssertEqual(item.ownPrice(on: .vinted), 28, "eigener Preis bei Vinted bleibt")
        XCTAssertNil(item.ownPrice(on: .kleinanzeigen))
        XCTAssertNotNil(suggested)
        XCTAssertEqual(Selling.stackPrice(of: item)?.price, suggested)
        XCTAssertEqual(Video12Offer.steps(for: item, boerse: .vinted, showPrice: true).first { $0.field == .price }.flatMap { Selling.parsePrice($0.value) }, 28)
    }

    // MARK: H2

    func testAnotherMarketWinsOverSelling() {
        XCTAssertEqual(StackItemView.mainStep(stage: .listed, create: true, action: .nothing, waiting: 0, ready: true), .create)
        XCTAssertEqual(StackItemView.mainStep(stage: .listed, create: false, action: .nothing, waiting: 0, ready: true), .sell)
        XCTAssertEqual(StackItemView.mainStep(stage: .listed, create: false, action: .publish(1), waiting: 0, ready: true), .publish)
        XCTAssertEqual(StackItemView.mainStep(stage: .priced, create: false, action: .complete, waiting: 0, ready: false), .complete)
        XCTAssertEqual(StackItemView.mainStep(stage: .priced, create: false, action: .nothing, waiting: 2, ready: true), .resume)
        XCTAssertEqual(StackItemView.mainStep(stage: .sold, create: true, action: .nothing, waiting: 0, ready: true), .ship)
    }

    // MARK: H3

    func testNotOnlineAfterAllAndBack() throws {
        let container = try ModelContainer(for: ClosetItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let item = try item(sized: true)
        context.insert(item)
        Video12Offer.create(on: item, boersen: [.vinted, .ebay], now: now)
        markListed(item, on: .vinted, context: context, now: now)
        markListed(item, on: .ebay, context: context, now: now)
        XCTAssertEqual(item.stage, .listed)

        markNotOnline(item, on: .vinted, context: context, now: now)
        XCTAssertFalse(item.isListed(on: .vinted))
        XCTAssertEqual(item.listing(on: .vinted)?.status, .prepared, "wieder vorbereitet, die Angaben bleiben")
        XCTAssertNotNil(item.draft(on: .vinted))
        XCTAssertEqual(item.stage, .listed, "bei eBay steht es noch")
        XCTAssertTrue(Video12Offer.mayBeOnline(item, on: .vinted), "dort kann noch eine alte Anzeige stehen: vor dem Formular warnen")

        markNotOnline(item, on: .ebay, context: context, now: now)
        XCTAssertLessThan(item.stage, .listed, "nirgends mehr online")
        XCTAssertNil(item.listedAt)
        XCTAssertFalse(Video12Offer.isOnlineSomewhere(item))

        markListed(item, on: .vinted, context: context, now: now)
        XCTAssertEqual(item.stage, .listed, "„Ja“ holt es zurück")
        XCTAssertEqual(item.listing(on: .vinted)?.status, .listed)
    }

    func testNotYetOpensWithoutWarning() throws {
        let item = try item()
        Video12Offer.create(on: item, boersen: [.vinted], now: now)
        item.recordHandedOver(.vinted, now: now, via: .app)
        XCTAssertTrue(Video12Offer.mayBeOnline(item, on: .vinted, defaults: defaults))
        Video12Offer.notYet(item, on: .vinted)
        XCTAssertFalse(Video12Offer.mayBeOnline(item, on: .vinted, defaults: defaults), "gerade verneint")
        XCTAssertEqual(item.listing(on: .vinted)?.status, .handedOver, "bleibt begonnen")
    }

    /// Nie mehr als zwei Knöpfe, und alles, was früher ein Knopf war, steht im Menü.
    func testAtMostTwoButtonsAndNothingIsLost() {
        let states: [BoerseListing.Status?] = [nil, .prepared, .handedOver, .listed, .sold, .removed]
        for status in states {
            for window in [true, false] {
                for doubt in [true, false] {
                    let steps = Video12Offer.publishSteps(status: status, window: window, direct: false, viaApp: doubt)
                    let menu = Video12Offer.publishMenu(status: status, window: window, direct: false, viaApp: doubt, last: false)
                    XCTAssertFalse(steps.isEmpty)
                    XCTAssertLessThanOrEqual(steps.count, 2, "\(String(describing: status))")
                    XCTAssertTrue((steps + menu).contains(.next), "weiter geht es immer")
                    if status == .handedOver {
                        XCTAssertTrue(steps.contains(.online))
                        if window { XCTAssertTrue((steps + menu).contains(.handOver), "der Weg über die App bleibt erreichbar") }
                    }
                    XCTAssertEqual(menu.contains(.undo), status == .listed)
                }
            }
        }
        XCTAssertEqual(Video12Offer.publishSteps(status: .handedOver, window: true, direct: false, viaApp: true).first, .online, "wo gefragt wird, ist „Ja“ der Hauptknopf")
        XCTAssertFalse(Video12Offer.publishMenu(status: .prepared, window: true, direct: false, viaApp: false, last: true).contains(.next), "am Ende schließt das X")
    }

    // MARK: H4

    func testEveryPriceFieldHasItsOwnFocus() throws {
        let code = try source("Sources/Views/BargainView.swift")
        XCTAssertTrue(code.contains(".focused($entry, equals: .asking)"))
        XCTAssertTrue(code.contains(".focused($entry, equals: .comparison)"))
        XCTAssertTrue(code.contains(".onTapGesture { entry = .comparison }"), "ein Tipp irgendwo in der Zeile")
        XCTAssertEqual(CornerEntry.label("", symbol: "€"), "0 €")
        XCTAssertEqual(CornerEntry.label("45", symbol: "€"), "45 €")
    }

    // MARK: H5

    func testCentsAreNeverLost() throws {
        XCTAssertEqual(Money.exact(83.5), Money.format(83.5, currency: "EUR", cents: true))
        XCTAssertEqual(Money.exact(83), Money.format(83, currency: "EUR"))
        XCTAssertEqual(Money.exact(27.999999), Money.format(28, currency: "EUR"), "Rechenrest ist kein Cent")
        let item = try item()
        item.stage = .sold
        item.soldPrice = 28.5
        XCTAssertEqual(StackRowContent(item: item, showPrice: true).price, Money.exact(28.5))
        XCTAssertTrue(ShowcaseEarnings.goalText(earned: 83.5, goal: 150, currency: "EUR").contains(Money.exact(66.5)))
        XCTAssertTrue(Selling.bargainDelta(asking: 45, comparison: 42.5).contains(Money.exact(2.5)))
        XCTAssertTrue(Selling.bargainDelta(asking: 45, comparison: 44.6).contains(Money.exact(0.4)), "nicht „genau“, wenn es 40 Cent sind")
        XCTAssertEqual(Selling.bargainDelta(asking: 45, comparison: 45), T("bargain.delta.same"))
        // Auf den neuen Seiten steht kein Betrag mehr ohne den Helfer.
        for file in ["Sources/Showcase/ShowcaseSale.swift", "Sources/Showcase/ShowcaseEarnings.swift", "Sources/Views/BargainView.swift"] {
            let calls = try source(file).components(separatedBy: "Money.format(").dropFirst().filter { !$0.hasPrefix("45") && !$0.hasPrefix("$0,") }
            XCTAssertTrue(calls.isEmpty, "\(file): \(calls.first?.prefix(40) ?? "")")
        }
    }

    /// Der eigene Preis 12,50 € stand in der Antwort an Käufer und in der Aufgabenzeile als 12 €.
    func testOwnPriceKeepsItsCentsEverywhere() {
        let exact = Money.exact(12.5)
        XCTAssertTrue(BuyerReplies.priceText(price: 12.5, kind: .fixed, currency: "EUR").contains(exact))
        XCTAssertEqual(Selling.priceText(12.5, confirmed: true), exact)
        XCTAssertTrue(Selling.haggleText(ownPrice: 12.5)?.contains(exact) == true)
    }

    // MARK: Tabelle

    /// Im deutschen Excel wurde aus 12.05 der 12. Mai, Umlaute waren zerstört und ein Name mit „=“ am Anfang eine Formel.
    func testTableOpensInExcel() throws {
        let item = try self.item()
        item.stage = .done
        item.soldPrice = 12.05
        let german = Selling.csv([item], locale: Locale(identifier: "de_DE"))
        XCTAssertTrue(german.contains(";12,05;"), german)
        XCTAssertFalse(german.contains("12.05;"), german)
        XCTAssertEqual(Array(StackTable(text: german).data.prefix(3)), [0xEF, 0xBB, 0xBF])
        XCTAssertEqual(Selling.csvField("=1+1"), "'=1+1")
        XCTAssertEqual(Selling.csvField("-20 %; \"neu\""), "\"'-20 %; \"\"neu\"\"\"")
        XCTAssertEqual(Selling.csvField("Mütze"), "Mütze")
    }

    // MARK: H6

    func testPayPlanSaysWhatIsCharged() throws {
        let day = try XCTUnwrap(Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 12, day: 24, hour: 12)))
        let plans = PayPlan.samples(AppRecipe.config.subscriptions)
        XCTAssertEqual(plans.map(\.yearly), [true, false])
        let year = try XCTUnwrap(plans.first), month = try XCTUnwrap(plans.last)
        XCTAssertTrue(year.buttonDetail.contains(year.price), "unter dem Knopf steht der abgebuchte Betrag")
        XCTAssertTrue(year.terms(today: day).contains(year.price))
        XCTAssertTrue(year.terms(today: day).contains(T("pay.cancel")))
        XCTAssertEqual(Calendar.current.dateComponents([.day], from: day, to: year.firstCharge(from: day)).day, year.trialDays)
        XCTAssertEqual(month.trialDays, 0)
        XCTAssertNil(month.reminderDay, "ohne Test nichts zu erinnern")
        XCTAssertEqual(month.buttonTitle, T("pay.cta.start"))
        XCTAssertTrue(month.terms(today: day).contains(T("pay.line.now", month.price)))
        // Jahresabo ohne Anspruch auf den Test: kein Wort vom Test.
        let plain = PayPlan(id: "y", yearly: true, price: "39,99 €", trialDays: 0, product: nil)
        XCTAssertEqual(plain.buttonTitle, T("pay.cta.plain"))
        XCTAssertTrue(plain.terms(today: day).contains(T("pay.line.nowYear", "39,99 €")))
        XCTAssertNil(plain.reminderDay)
    }

    func testOwnPaywallOnlyWhereTheCoreOneDoesNotFit() throws {
        let page = try source("Sources/Showcase/Bezahlseite.swift")
        XCTAssertTrue(page.contains("NewSurface.isOn || PhoneSize.isShort || typeSize.isAccessibilitySize"))
        XCTAssertTrue(page.contains("PaywallView(content: core.paywall"), "die alte Oberfläche behält auf großen iPhones die Seite des Kerns")
        XCTAssertFalse(NewSurface.released)
    }

    /// Sehr große Schrift: Preis und Zeitraum in einer Zeile, darunter Name und nur beim Jahresabo die Gratis-Tage.
    func testLargePlanLinesNamePriceAndTrial() throws {
        let plans = PayPlan.samples(AppRecipe.config.subscriptions)
        let year = try XCTUnwrap(plans.first), month = try XCTUnwrap(plans.last)
        XCTAssertEqual(year.priceLine, year.price + " " + T("pay.peryear"))
        XCTAssertTrue(year.shortDetail.contains(T("pay.trialdays", year.trialDays)))
        XCTAssertEqual(month.shortDetail, T("pay.month"))
    }

    /// Kleines iPhone: Was über dem festen Knopf nicht mehr ganz passt, beginnt erst darunter.
    func testNoBlockIsCutAboveTheFixedButton() {
        XCTAssertEqual(WholeBlocks.tops([400, 60, 60, 80], viewport: 500).tops, [0, 400, 500, 560])
        XCTAssertEqual(WholeBlocks.tops([300, 200], viewport: 500).tops, [0, 300], "passt genau")
        XCTAssertEqual(WholeBlocks.tops([300, 900], viewport: 500).tops, [0, 300], "höher als der Ausschnitt")
    }

    /// Der Merker für die laufende Frage heißt wie im Kern, sonst käme die Begrüßung mitten im Fragebogen wieder.
    func testQuestionKeyMatchesTheCore() throws {
        let core = try source("../../Packages/PhotoCore/Sources/PhotoCore/Onboarding/OnboardingModel.swift")
        XCTAssertTrue(core.contains("indexKey = \"\(DataReset.questionOfCore)\""))
    }

    // MARK: Eine Zahl fehlender Angaben

    func testTheSameNumberBeforeAndAfterCreating() throws {
        let standard = UserDefaults.standard
        let keys = [BoersePreferences.key, BoersePreferences.ownKey]
        let saved = keys.map { standard.object(forKey: $0) }
        keys.forEach { standard.removeObject(forKey: $0) }
        defer { for (key, value) in zip(keys, saved) { standard.set(value, forKey: key) } }

        let boersen: [Boerse.ID] = [.kleinanzeigen, .vinted, .ebay]
        let item = try item()
        let price = try XCTUnwrap(Video12Offer.suggestedPrice(of: item, showPrice: true))
        let asked = MissingFlow.questionsBefore(try XCTUnwrap(item.analysis), confirmed: item.confirmedFacts, shipping: item.shippingSelection,
                                                decision: PriceDecision(askingPrice: price, origin: .chosen, kind: item.priceKind), boersen: boersen, showPrice: true)
        let before = asked.count
        Video12Offer.takeSuggestedPrice(item, showPrice: true)
        let cells = Video12Offer.create(on: item, boersen: boersen, now: now)
        let questions = MissingFlow.questions(cells, items: [item], showPrice: true)
        XCTAssertGreaterThan(before, 0)
        XCTAssertEqual(before, questions.count, "die Liste nennt so viele Angaben, wie danach gefragt werden")
        XCTAssertEqual(asked.map(\.field), questions.map(\.field), "und dieselben in derselben Reihenfolge")
        XCTAssertEqual(MissingFlow.count(cells, items: [item], showPrice: true), questions.count)
        XCTAssertEqual(Set(questions.map(\.field)).count, questions.count, "jede Angabe zählt einmal, auch wenn sie mehreren Börsen fehlt")
        // Nach jeder Antwort eine weniger.
        let size = try XCTUnwrap(questions.first { $0.field == .size })
        MissingFlow.save(.size("M"), for: size, item: item, showPrice: true, now: now)
        XCTAssertEqual(MissingFlow.count(cells, items: [item], showPrice: true), questions.count - 1)
    }

    // MARK: Aufbau

    func testNamesStandUnderTheirBars() {
        XCTAssertEqual(BarNames.x(0, columns: 3, total: 353), 0)
        XCTAssertEqual(BarNames.x(1, columns: 3, total: 353), 119.67, accuracy: 0.1)
        XCTAssertEqual(BarNames.x(2, columns: 3, total: 353), 239.33, accuracy: 0.1)
        XCTAssertEqual(BarNames.width(of: 353, columns: 1), 353)
    }

    /// Die Liste zeigt den Preis mit Währung, ins Formular kommt weiter die bloße Zahl.
    func testPriceInTheFieldListHasItsCurrency() {
        let step = BoerseStep(field: .price, value: "30,50", source: .appText, copies: true)
        XCTAssertEqual(AdFieldList.shownValue(step, boerse: Boerse.find(.kleinanzeigen)), Money.exact(30.5, currency: "EUR"))
        XCTAssertEqual(AdFieldList.shownValue(step, boerse: Boerse.find(.ricardo), currency: "CHF"), Money.exact(30.5, currency: "CHF"))
        let title = BoerseStep(field: .title, value: "Hemd 30", source: .appText, copies: true)
        XCTAssertEqual(AdFieldList.shownValue(title, boerse: Boerse.find(.kleinanzeigen)), "Hemd 30")
    }

    /// Kleine Fotos der Bezahlseite haben alle dieselbe Höhe: Die Ecke fällt dort nie unter das Foto.
    func testPayPhotosAlwaysKeepTheirCorner() {
        let ware = PhotoMap(luma: Array(repeating: 0.2, count: PhotoMap.side * PhotoMap.side), ware: Array(repeating: true, count: PhotoMap.side * PhotoMap.side))
        let place = PhotoCornerRule.place("35 €", kind: .pay, frame: CGSize(width: 118, height: 90), photo: CGSize(width: 900, height: 600), map: ware)
        XCTAssertNotNil(place.cut)
    }

    func testPhotoFillsThePageButNeverPushesTheContent() {
        XCTAssertEqual(FoldLayout.photoHeight(available: 695, content: 323, range: 190...420), 372)
        XCTAssertEqual(FoldLayout.photoHeight(available: 900, content: 100, range: 190...420), 420)
        XCTAssertEqual(FoldLayout.photoHeight(available: 400, content: 380, range: 190...420), 190, "dann rollt die Seite")
        func whole(_ available: CGFloat, _ next: [CGFloat]) -> CGFloat {
            FoldLayout.wholeHeight(available: available, content: 300, next: next, range: 190...380)
        }
        XCTAssertEqual(whole(600, [70, 500]), 300, "füllt die Seite genau")
        XCTAssertEqual(whole(734, [70, 500]), 354, "die Börse kommt ganz dazu")
        XCTAssertEqual(whole(734, [260, 500]), 434, "passt sie nicht, füllt das Bild den Rest")
        XCTAssertEqual(whole(734, [1, 500]), 423, "ohne Börsen ebenso")
        XCTAssertEqual(whole(400, [70, 500]), 190, "dann rollt die Seite")
        XCTAssertEqual(whole(900, [20]), 380, "alles zu sehen")
    }

    func testSizesFitInOneRow() {
        XCTAssertEqual(SizeChips.columns(MissingField.letterSizes.count, large: false), 6)
        XCTAssertEqual(SizeChips.columns(MissingField.shoeSizes.count, large: false), 7)
        XCTAssertEqual(SizeChips.columns(6, large: true), 3)
    }

    func testMarketsAreGroupedByCountry() {
        let groups = BoerseSetupView.groups(Boerse.all, country: .de)
        XCTAssertEqual(groups.first?.country, .de)
        let ids = groups.flatMap { $0.boersen.map(\.id) }
        XCTAssertEqual(ids.count, Boerse.all.count, "keine fehlt")
        XCTAssertEqual(Set(ids).count, ids.count, "keine steht doppelt")
    }

    func testWindowLineSaysWhatIsLeft() {
        let kleinanzeigen = Boerse.find(.kleinanzeigen)
        var payload = MarketWindow.Payload(title: "Pullover", description: "Text", price: "30", photos: ["x"], photoTotal: 1)
        payload.priceOpen = false
        let report = MarketWindow.report(done: ["title", "description", "price", "photos"], boerse: kleinanzeigen, payload: payload)
        XCTAssertEqual(report?.filled?.contains(T("ww.window.field.title")), true)
        if kleinanzeigen.fields.contains(.category) {
            XCTAssertEqual(report?.next, T("ww.window.next", BoerseAssistant.fieldName(.category)), "die Kategorie wählt immer der Nutzer")
        }
        XCTAssertNil(MarketWindow.report(done: [], boerse: kleinanzeigen, payload: payload), "nichts eingetragen: der bisherige Hinweis gilt")
    }

    // MARK: Wortlaut

    /// „Angebot“ ist nur noch eine fremde Anzeige, die man vor dem Kauf prüft; „übergeben“ und „VB“ stehen nicht mehr auf der Oberfläche.
    func testOneWordPerThing() throws {
        let banned: [String: [String]] = ["de": ["angebot", "übergeb", "vb"], "en": ["offer"], "fr": ["offre"], "es": ["oferta"], "it": ["offerta"],
                                          "pt": ["oferta"], "nl": ["aanbod", "aanbieding"], "pl": ["ofert"]]
        XCTAssertEqual(Set(banned.keys), Set(AppLanguage.codes))
        for (code, words) in banned {
            for (key, text) in try strings(code) where key.hasPrefix("ww277.offer.") || key.hasPrefix("show.offer.") || key.hasPrefix("show.publish.")
                || ["show.haggle", "result.haggle", "stack.filter.ready", "stack.status.ready.new", "show.state.started"].contains(key) {
                for word in words { XCTAssertFalse(text.lowercased().contains(word), "\(code) \(key): \(text)") }
            }
        }
        XCTAssertEqual(PriceKind.fixed.shownLabel, PriceKind.fixed.label)
    }

    func testDueReminderShowsWhileAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate === OpenAppReminders.shared)
    }

    func testNewTextsInAllLanguages() throws {
        let german = try strings("de")
        let keys = german.keys.filter { $0.hasPrefix("pay.") || $0.hasPrefix("show.") || $0.hasPrefix("corner.") || $0.hasPrefix("facts.") || $0.hasPrefix("setup.") }
            + ["ww.window.next", "online.undo", "earn3.which", "earn3.online", "core.settings.privacy.body.short", "core.settings.cancel.helpFree"]
        XCTAssertGreaterThan(keys.count, 120)
        func marks(_ text: String) -> [Int] { ["%@", "%d", "$@", "$d"].map { text.components(separatedBy: $0).count } }
        for code in AppLanguage.codes {
            let table = try strings(code)
            for key in keys {
                XCTAssertNotNil(table[key], "\(code) \(key)")
                XCTAssertEqual(marks(table[key] ?? ""), marks(german[key] ?? ""), "\(code) \(key)")
            }
        }
    }
}
