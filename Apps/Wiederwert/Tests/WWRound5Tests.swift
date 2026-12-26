import XCTest
import SwiftData
import PhotoCore
@testable import Wiederwert

/// Runde 5 (24.12.2026): nie ohne Warnung zu einem zweiten Inserat (G1, G2), „Alle Daten löschen“ (G3), eigener Preis je Börse (G6),
/// Neuladen im Fenster (G7), Texte (G8), Summe beim Verkauf (D1), Fehlendes ergänzen (D3), Fehlerseite (D4), Monate (D6).
@MainActor
final class WWRound5Tests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_798_000_000)
    private static let appURL = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    private var suite = ""
    private var defaults = UserDefaults.standard

    override func setUp() async throws {
        suite = "WWRound5-\(UUID().uuidString)"
        defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suite)
    }

    private func item() throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        return ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
    }

    private func source(_ path: String) throws -> String {
        guard let text = try? String(contentsOf: Self.appURL.appendingPathComponent(path), encoding: .utf8) else {
            throw XCTSkip("Quelltext nicht lesbar: \(path)")
        }
        return text
    }

    private func bundle(_ code: String) throws -> Bundle {
        try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)))
    }

    private func text(_ key: String, _ code: String = "de") throws -> String {
        try bundle(code).localizedString(forKey: key, value: "?", table: nil)
    }

    private func prepared(_ boersen: [Boerse.ID]) throws -> ClosetItem {
        let item = try item()
        Video12Offer.create(on: item, boersen: boersen, now: now)
        for id in boersen { BoerseSafety.giveConsent(id, now: now, defaults: defaults) }
        return item
    }

    /// Dieselbe Entscheidung wie beim Öffnen des Fensters.
    private func decision(_ item: ClosetItem, _ id: Boerse.ID) -> BoerseSafety.Decision {
        let doubt = Video12Offer.mayBeOnline(item, on: id, defaults: defaults)
        return BoerseSafety.check(id, itemID: item.id, listed: doubt, now: now, again: !doubt, defaults: defaults)
    }

    // MARK: G1

    func testAfterTheMarketAppTheWindowWarnsFirst() throws {
        let item = try prepared([.vinted])
        let steps = Video12Offer.steps(for: item, boerse: .vinted, showPrice: true)
        XCTAssertEqual(decision(item, .vinted), .allowed, "vor der ersten Übergabe keine Warnung")

        Video12Offer.handedToApp(item, boerse: .vinted, steps: steps, now: now, defaults: defaults)
        XCTAssertTrue(Video12Offer.mayBeOnline(item, on: .vinted, defaults: defaults))
        XCTAssertEqual(decision(item, .vinted), .alreadyListed)
        XCTAssertEqual(BoerseSafety.count(.vinted, on: now, defaults: defaults), 0, "übergeben ist noch nicht abgeschickt")
        XCTAssertEqual(Video12Offer.publishSteps(status: item.listing(on: .vinted)?.status, window: true, direct: false, viaApp: true).first, .online,
                       "erst „Ist online“, nicht das leere Formular")
        XCTAssertEqual(Video12Offer.handedKey(mayBeOnline: true), "show.ask.online")

        // Trotzdem geöffnet und dort „Noch nicht“: Das gilt nur für dieses Fenster, der Zweifel bleibt.
        Video12Offer.finishWindow(item, boerse: .vinted, sent: false, steps: steps, now: now, doubt: true, defaults: defaults)
        XCTAssertEqual(decision(item, .vinted), .alreadyListed)
    }

    func testNotYetInTheWindowLeadsBackWithoutWarning() throws {
        let item = try prepared([.vinted])
        let steps = Video12Offer.steps(for: item, boerse: .vinted, showPrice: true)
        // Ab dem Ausfüllen kann abgeschickt werden: Endet die App vor der Antwort, warnt sie beim nächsten Mal.
        Video12Offer.windowFilled(item, boerse: .vinted, steps: steps, now: now, defaults: defaults)
        XCTAssertEqual(decision(item, .vinted), .alreadyListed)
        Video12Offer.finishWindow(item, boerse: .vinted, sent: false, steps: steps, now: now, defaults: defaults)
        XCTAssertFalse(Video12Offer.mayBeOnline(item, on: .vinted, defaults: defaults))
        XCTAssertEqual(decision(item, .vinted), .allowed)
        XCTAssertEqual(Video12Offer.handedKey(mayBeOnline: false), "show.publish.unsent")
        // Danach doch über die App der Börse: wieder offen.
        Video12Offer.handedToApp(item, boerse: .vinted, steps: steps, now: now, defaults: defaults)
        XCTAssertEqual(decision(item, .vinted), .alreadyListed)
        // Abgeschickt: online, und eine zweite Anzeige braucht die Warnung.
        Video12Offer.finishWindow(item, boerse: .vinted, sent: true, steps: steps, now: now, defaults: defaults)
        XCTAssertEqual(item.listing(on: .vinted)?.status, .listed)
        XCTAssertNil(item.listing(on: .vinted)?.via)
        XCTAssertEqual(decision(item, .vinted), .alreadyListed)
    }

    func testStoredListingsWithoutTheWayStayReadableAndWarn() throws {
        let item = try prepared([.vinted])
        item.recordHandedOver(.vinted, now: now, via: .window)
        let data = try JSONEncoder().encode(try XCTUnwrap(item.listing(on: .vinted)))
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertNotNil(object.removeValue(forKey: "via"), "der Weg wird gespeichert")
        let old = try JSONDecoder().decode(BoerseListing.self, from: JSONSerialization.data(withJSONObject: object))
        XCTAssertEqual(old.status, .handedOver)
        XCTAssertNil(old.via)
        XCTAssertTrue(old.mayBeOnline, "ohne Angabe lieber warnen")
        item.listings = [old]
        XCTAssertEqual(decision(item, .vinted), .alreadyListed)
        let copy = try JSONDecoder().decode(BoerseListing.self, from: data)
        XCTAssertFalse(copy.mayBeOnline)
    }

    // MARK: G2

    func testOnlineAppliesToOneMarket() throws {
        let container = try ModelContainer(for: ClosetItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let item = try prepared([.vinted, .kleinanzeigen])
        container.mainContext.insert(item)
        item.recordHandedOver(.vinted, now: now, via: .window)
        XCTAssertEqual(Video12Offer.onlineTarget(item), .vinted)
        item.recordHandedOver(.kleinanzeigen, now: now, via: .window)
        XCTAssertNil(Video12Offer.onlineTarget(item), "bei zweien sagt nur die Zeile, welche gemeint ist")

        markListed(item, on: .vinted, context: container.mainContext, now: now)
        XCTAssertEqual(item.listing(on: .vinted)?.status, .listed)
        XCTAssertTrue(item.isListed(on: .vinted))
        XCTAssertEqual(item.listing(on: .kleinanzeigen)?.status, .handedOver)
        XCTAssertEqual(Video12Offer.onlineTarget(item), .kleinanzeigen)
        XCTAssertTrue(SoldElsewhere.prefill(of: item, soldOn: .kleinanzeigen).contains(.vinted), "beim Verkauf wird an Vinted erinnert")

        markListed(item, on: .kleinanzeigen, context: container.mainContext, now: now)
        XCTAssertTrue(Video12Offer.resumable(item).isEmpty)
        XCTAssertNil(Video12Offer.onlineTarget(item))
        XCTAssertEqual(decision(item, .vinted), .alreadyListed)
    }

    // MARK: G3

    /// Alle Schlüssel aus dem ganzen Quelltext: Jeder wird gelöscht, außer den bewusst ausgenommenen.
    func testEveryStoredKeyIsErasedOrListed() throws {
        let sources = Self.appURL.appendingPathComponent("Sources")
        guard let walker = FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil) else { throw XCTSkip("Quelltext nicht lesbar") }
        let own = try NSRegularExpression(pattern: #""(wiederwert\.[^"\s]*)""#)
        let direct = try NSRegularExpression(pattern: #"(?:@AppStorage\(|forKey: |let (?:key|\w*Key)(?:: String)? = )"([^"\n]+)""#)
        func matches(_ expression: NSRegularExpression, _ text: String) -> [String] {
            expression.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap { Range($0.range(at: 1), in: text).map { String(text[$0]) } }
        }
        var files = 0
        var prefixed: Set<String> = [], others: Set<String> = []
        for case let url as URL in walker where url.pathExtension == "swift" {
            files += 1
            let code = try String(contentsOf: url, encoding: .utf8).components(separatedBy: .newlines)
                .filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }.joined(separator: "\n")
            prefixed.formUnion(matches(own, code))
            others.formUnion(matches(direct, code).filter { !$0.hasPrefix(DataReset.prefix) })
        }
        XCTAssertGreaterThan(files, 100)
        XCTAssertGreaterThan(prefixed.count, 20, "Schlüssel nicht gefunden")
        for key in prefixed { XCTAssertEqual(DataReset.isErased(key), !key.hasPrefix("wiederwert.cap."), key) }
        for key in [Selling.bargainHistoryKey, Video12Offer.checkedKey, BoerseSafety.consentKey(.vinted), BoerseSafety.itemsKey(.vinted),
                    BoersePreferences.key, PhotoPrep.historyKey(itemID: UUID()), Video12Archive.Item.replies.key] {
            XCTAssertTrue(DataReset.isErased(key), key)
        }
        // Ohne den Anfang `wiederwert.`: Startargumente der Belegbilder und Tests, Schalter der Test-Fassungen, die Sprache.
        let arguments: Set<String> = ["seedDemo", "startTab", "taskShot", "qaReset", "showPaywall"]
        let switches = DataReset.testSwitches.union(PreviewFlag.allCases.map(\.rawValue) + [NewSurface.defaultsKey])
        let unknown = try others.filter { key in
            // Schlüssel eines Textes, keiner für die Einstellungen.
            if try text(key) != "?" { return false }
            return !key.hasPrefix("shot") && !arguments.contains(key) && !switches.contains(key) && !DataReset.alsoErased.contains(key)
        }
        XCTAssertEqual(unknown, [], "neuer Schlüssel ohne `wiederwert.`: umbenennen oder in `DataReset` eintragen")
    }

    func testClearingKeepsOnlyTheFreeCounterAndSwitches() throws {
        let erased = [Selling.bargainHistoryKey, BoerseSafety.itemsKey(.vinted), "wiederwert.irgendwas.neues", AppLanguage.key]
        let kept = ["wiederwert.cap.dayCount", "wiederwert.cap.trialCount", "newFlow", PreviewFlag.after.rawValue, "fremd"]
        for key in erased + kept { defaults.set("x", forKey: key) }
        DataReset.clearStored(defaults)
        for key in erased { XCTAssertNil(defaults.object(forKey: key), key) }
        for key in kept { XCTAssertNotNil(defaults.object(forKey: key), key) }
    }

    func testDeleteAllClearsLastAndSaysWhatStays() throws {
        let code = try source("Sources/Views/OtherViews.swift")
        let start = try XCTUnwrap(code.range(of: "private func deleteAll()"))
        let end = try XCTUnwrap(code.range(of: "\n    }\n", range: start.upperBound..<code.endIndex))
        let last = code[start.upperBound..<end.lowerBound].split(separator: "\n").last { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }
        XCTAssertEqual(last?.trimmingCharacters(in: .whitespaces), "DataReset.clearStored()", "sonst schreibt ein späterer Schritt wieder etwas hinein")
        for key in ["core.settings.delete.message", "core.settings.delete.message.window"] {
            XCTAssertTrue(try text(key).contains("Der Zähler deiner Gratis-Teile bleibt"), key)
        }
    }

    // MARK: G6

    func testOwnPriceIsOnlySavedAsARealAmount() {
        let german = Locale(identifier: "de_DE")
        for wrong in ["abc", "12 oder 15", "-5", "0"] {
            XCTAssertFalse(AdEdit.canSave(.price, text: wrong, hasOwn: false, locale: german), wrong)
        }
        XCTAssertTrue(AdEdit.canSave(.price, text: "12,5", hasOwn: false, locale: german))
        XCTAssertFalse(AdEdit.canSave(.price, text: "", hasOwn: false, locale: german))
        XCTAssertTrue(AdEdit.canSave(.price, text: "", hasOwn: true, locale: german), "leer nimmt den eigenen Preis zurück")
        XCTAssertTrue(AdEdit.canSave(.title, text: "abc", hasOwn: false, locale: german))
        XCTAssertEqual(AdEdit.value(.price, text: "12,5", locale: german), BoerseAssistant.priceCopyText(12.5))
        XCTAssertEqual(AdEdit.value(.title, text: "12,5 cm", locale: german), "12,5 cm")
    }

    // MARK: G7

    func testReloadStillAsksWhenClosing() throws {
        let code = try source("Sources/MarketWindow.swift")
        for name in ["func restart()", "private func forgetPage()", "func loadAgain()"] {
            let start = try XCTUnwrap(code.range(of: name), name)
            let end = try XCTUnwrap(code.range(of: "\n    }\n", range: start.upperBound..<code.endIndex))
            XCTAssertFalse(code[start.upperBound..<end.lowerBound].contains("worthAsking"), name)
        }
    }

    // MARK: G8

    func testTrialSentenceOnlyWhereATrialIs() throws {
        for word in ["Test", "gratis"] { XCTAssertFalse(try text("core.paywall.calm.cancel").contains(word), "gilt für jedes Abo: \(word)") }
        XCTAssertTrue(try text("core.paywall.calm.charge").contains("Kündigen kannst du auch in den Testtagen"))
        XCTAssertTrue(try text("core.consent.what.lead").contains("Gerätekennung"))
    }

    // MARK: D1

    private func sold(_ price: Double, on date: Date?) throws -> ClosetItem {
        let item = try item()
        item.stage = .sold
        item.soldAt = date
        item.soldPrice = price
        return item
    }

    func testMonthTotalAtTheMomentOfSale() throws {
        let calendar = Calendar.current
        let day = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 12)))
        let november = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 11, day: 3, hour: 12)))
        func total(_ items: [ClosetItem], _ item: ClosetItem) -> [Double] {
            let total = SaleTotal.of(items, sold: item, now: day)
            return [total.before, total.after]
        }
        let first = try sold(28, on: day)
        XCTAssertEqual(total([first], first), [0, 28], "erster Verkauf")
        XCTAssertEqual(total([], first), [0, 28], "noch nicht in der Liste")
        let second = try sold(12.5, on: day)
        XCTAssertEqual(total([first, second], second), [28, 40.5])
        let gift = try sold(0, on: day)
        XCTAssertEqual(total([first, second, gift], gift), [40.5, 40.5], "verschenkt oder ohne Betrag")
        let back = try sold(9, on: november)
        let all = [first, second, gift, back]
        XCTAssertEqual(total(all, back), [0, 9], "rückdatiert: der Monat des Verkaufs")
        XCTAssertEqual(SaleTotal.of(all, sold: back, now: day).caption, SoldHeader.caption(.month, now: november))
        XCTAssertEqual(total(all, second), [28, 40.5], "der andere Monat zählt nicht mit")
        let open = try item()
        XCTAssertEqual(total(all + [open], first), [12.5, 40.5])
        for (item, sum) in [(second, 40.5), (back, 9.0)] {
            let month = try XCTUnwrap(item.soldAt)
            XCTAssertEqual(SaleTotal.of(all, sold: item, now: day).after, Selling.periodEarnings(all, period: .month, now: month).revenue, "dieselbe Zahl wie über der Liste")
            XCTAssertEqual(SaleTotal.of(all, sold: item, now: day).after, sum)
        }
    }

    /// Runde 6: Der Erlös steht in der Ecke des Fotos, die Zeile darunter ist mit Komma und kurz.
    func testSoldTileShowsTheProceedsAndTheLineFits() throws {
        let day = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 12, hour: 12)))
        let item = try sold(28, on: day)
        item.soldPlatformRaw = Boerse.ID.vinted.rawValue
        XCTAssertEqual(StackRowContent(item: item, showPrice: true).price, Money.format(28, currency: "EUR"))
        let short = WareLine.soldShort(item), tiny = WareLine.soldTiny(item)
        XCTAssertTrue(short.hasPrefix("Vinted, "), short)
        XCTAssertTrue(tiny.hasPrefix("Vinted, "), tiny)
        XCTAssertLessThanOrEqual(tiny.count, short.count)
        XCTAssertGreaterThan(WareLine.soldText(item).count, tiny.count)
        XCTAssertFalse(WareLine.soldLines(item).contains("·"), "kein Punkt am Zeilenende bei sehr großer Schrift")
    }

    // MARK: D2

    func testBargainScaleOnlyWithAComparison() throws {
        let scale = try XCTUnwrap(ShowcaseVerdict.scale(asking: 45, comparison: 30))
        XCTAssertEqual(scale.low, 27, accuracy: 0.001)
        XCTAssertEqual(scale.high, 33, accuracy: 0.001)
        XCTAssertGreaterThanOrEqual(scale.end, 45)
        XCTAssertNil(ShowcaseVerdict.scale(asking: 45, comparison: 0))
    }

    // MARK: D3

    func testOneRuleForButtonAndLine() {
        XCTAssertEqual(OfferAction.of(missing: []), .nothing)
        XCTAssertEqual(OfferAction.of(missing: [0, 2]), .complete)
        XCTAssertEqual(OfferAction.of(missing: [0, 0, 0]), .publish(3))
        XCTAssertEqual(OfferAction.complete.title, T("show.offer.complete"))
        XCTAssertEqual(OfferAction.publish(3).title, T("ww277.offer.publish", 3))

        func line(_ status: BoerseListing.Status?, selected: Bool = true, missing: Int = 0, maybe: Bool = false) -> String {
            OfferMark.of(status, selected: selected, missing: missing, mayBeOnline: maybe).text
        }
        XCTAssertEqual(line(.prepared), T("show.offer.ready"))
        XCTAssertEqual(line(.prepared, missing: 1), T("show.offer.notready"), "die Zahl steht einmal je Teil, nicht in jeder Zeile")
        XCTAssertEqual(line(nil, missing: 3), T("show.offer.notready"))
        XCTAssertEqual(line(.prepared, selected: false, missing: 3), T("show.offer.skipped"))
        XCTAssertEqual(line(.handedOver, maybe: true), T(Video12Offer.stateKey(.handedOver)), "nur, was Etikami weiß; „Ist online“ sagt der Nutzer")
        XCTAssertEqual(line(.handedOver), T("show.publish.unsent"))
        XCTAssertEqual(line(.listed), T(Video12Offer.stateKey(.listed)))
        XCTAssertEqual(line(.prepared, maybe: true), T("show.offer.notonline"))
    }

    /// Angaben je Börse liegen in den echten Einstellungen: davor sichern, danach zurück.
    private func withCleanPreferences(_ body: () throws -> Void) rethrows {
        let standard = UserDefaults.standard
        let keys = [BoersePreferences.key, BoersePreferences.ownKey]
        let saved = keys.map { standard.object(forKey: $0) }
        keys.forEach { standard.removeObject(forKey: $0) }
        defer { for (key, value) in zip(keys, saved) { standard.set(value, forKey: key) } }
        try body()
    }

    private func answer(_ question: MissingQuestion, remember: Bool) throws -> MissingAnswer {
        switch question.field {
        case .category: return .category(try XCTUnwrap(PlatformCategory.Kind.allCases.first), PlatformCategory.Audience.women)
        case .brand: return .text("Lindholm")
        case .size: return .size("M")
        case .condition: return .grade("good")
        case .price: return .price(25, suggested: false)
        case .priceKind: return .kind(.fixed)
        case .shipping: return .shipping(.ship, remember: remember)
        case .parcelSize: return .parcel(try XCTUnwrap(ParcelSize.choices.first { $0 != .unset && $0 != .pickup }))
        case .location: return .zip("10115", remember: remember)
        case .photos, .title, .description, .color: return .text("Grün")
        }
    }

    func testEveryMissingFactIsAskedOnceForAllMarkets() throws {
        try withCleanPreferences {
            for remember in [true, false] {
                let boersen = Boerse.all.map(\.id)
                let item = try prepared(boersen)
                let cells = Video12Offer.cells(items: [item])
                XCTAssertEqual(OfferAction.of(cells, items: [item], showPrice: true), .complete, "Größe und Preis fehlen")
                var asked: Set<String> = []
                var fields: [BoerseField] = []
                while let question = MissingFlow.questions(cells, items: [item], showPrice: true, asked: asked).first {
                    XCTAssertFalse(fields.contains(question.field), "\(question.field) doppelt gefragt")
                    let wanting = boersen.filter { Video12Offer.missing(item, boerse: $0, showPrice: true).contains(question.field) }
                    XCTAssertEqual(Set(question.boersen), Set(wanting), "\(question.field): eine Frage für alle")
                    fields.append(question.field)
                    asked.insert(question.id)
                    MissingFlow.save(try answer(question, remember: remember), for: question, item: item, showPrice: true, now: now)
                }
                XCTAssertTrue(fields.contains(.size))
                XCTAssertTrue(fields.contains(.price))
                for id in boersen { XCTAssertEqual(Video12Offer.missing(item, boerse: id, showPrice: true), [], "\(id), gemerkt: \(remember)") }
                XCTAssertEqual(OfferAction.of(cells, items: [item], showPrice: true), .publish(cells.count))
                XCTAssertEqual(item.analysis?.item.size, "M")
                XCTAssertEqual(Selling.stackPrice(of: item)?.price, 25)
                UserDefaults.standard.removeObject(forKey: BoersePreferences.key)
                UserDefaults.standard.removeObject(forKey: BoersePreferences.ownKey)
            }
        }
    }

    func testSkippedStaysOpenAndPublishingStaysPossible() throws {
        try withCleanPreferences {
            let item = try prepared([.vinted])
            let cells = Video12Offer.cells(items: [item])
            let all = MissingFlow.questions(cells, items: [item], showPrice: true)
            let first = try XCTUnwrap(all.first)
            XCTAssertFalse(MissingFlow.questions(cells, items: [item], showPrice: true, asked: [first.id]).contains(first), "übersprungen kommt nicht wieder")
            XCTAssertTrue(MissingFlow.questions(cells, items: [item], showPrice: true).contains(first), "in der nächsten Runde schon")
            XCTAssertEqual(Video12Offer.publishOrder(cells), cells, "„Trotzdem veröffentlichen“ geht mit denselben Inseraten weiter")
        }
        let code = try source("Sources/Showcase/ShowcaseOffers.swift")
        XCTAssertTrue(code.contains("T(\"show.offer.anyway\")"))
    }

    func testDeliberatelyWithoutIsNotMissing() throws {
        try withCleanPreferences {
            let item = try prepared([.vinted])
            let cells = Video12Offer.cells(items: [item])
            let size = try XCTUnwrap(MissingFlow.questions(cells, items: [item], showPrice: true).first { $0.field == .size })
            MissingFlow.save(.without, for: size, item: item, showPrice: true, now: now)
            XCTAssertFalse(Video12Offer.missing(item, boerse: .vinted, showPrice: true).contains(.size))
            PriceStep.apply(PriceDecision(askingPrice: 0, origin: PriceOrigin.none, kind: .giveaway), to: item)
            XCTAssertFalse(Video12Offer.missing(item, boerse: .vinted, showPrice: true).contains(.price), "verschenken")
        }
    }

    /// Nur gemerkt gilt für die nächsten Teile; sonst nur für dieses Inserat.
    func testRememberingIsAChoice() throws {
        try withCleanPreferences {
            let item = try prepared([.kleinanzeigen])
            let question = MissingQuestion(itemID: item.id, field: .location, boersen: [.kleinanzeigen])
            MissingFlow.save(.zip("10115", remember: false), for: question, item: item, showPrice: true, now: now)
            XCTAssertNotEqual(BoersePreferences.load(for: .kleinanzeigen).zip, "10115")
            XCTAssertEqual(Video12Offer.steps(for: item, boerse: .kleinanzeigen, showPrice: true).first { $0.field == .location }?.value.contains("10115"), true)
            MissingFlow.save(.zip("20095", remember: true), for: question, item: item, showPrice: true, now: now)
            XCTAssertEqual(BoersePreferences.load(for: .kleinanzeigen).zip, "20095")
        }
    }

    // MARK: D4

    func testFailurePageNamesTheReasonAndThatNothingIsUsedUp() {
        let offline = ScanFailedText.body(.analysis(.offline))
        XCTAssertTrue(offline.contains(T("show.failed.offline")), offline)
        XCTAssertEqual(ScanFailedText.title(.analysis(.offline)), T("show.failed.title"))
        let rejection = ScanRejection(title: "Kein Teil zu sehen", tip: "Fotografiere ein einzelnes Teil.")
        XCTAssertEqual(ScanFailedText.title(.rejected(rejection)), "Kein Teil zu sehen")
        XCTAssertTrue(ScanFailedText.body(.rejected(rejection)).contains("Fotografiere ein einzelnes Teil."))
        for reason in [PhotoCore.ScanFailure.Reason.analysis(.offline), .analysis(.server(retryable: true)), .analysis(.unreadable), .rejected(rejection)] {
            XCTAssertTrue(ScanFailedText.body(reason).contains(T("show.failed.free")))
            XCTAssertTrue(ScanFailedText.lines(reason).hasSuffix("\n" + T("show.failed.free")), "jeder Satz in seiner Zeile")
        }
    }

    // MARK: D6

    func testMonthsOnlyWithEnoughSales() {
        func months(_ sold: [Int]) -> [MonthEarning] {
            sold.enumerated().map { MonthEarning(month: Date(timeIntervalSince1970: Double($0.offset) * 2_700_000), earned: Double($0.element) * 10, sold: $0.element) }
        }
        XCTAssertFalse(MonthChart.shows(months([0, 0, 2])))
        XCTAssertFalse(MonthChart.shows(months([0, 0, 6])), "nur ein Monat sagt nichts")
        XCTAssertFalse(MonthChart.shows(months([0, 2, 2])))
        XCTAssertTrue(MonthChart.shows(months([0, 3, 2])))
    }

    func testOneLineAboutTheEstimate() {
        XCTAssertNil(ShowcaseEarnings.noteLine(accuracy: nil, soldCount: 0))
        XCTAssertEqual(ShowcaseEarnings.noteLine(accuracy: nil, soldCount: 1), T("earn.period.profit"))
        XCTAssertEqual(ShowcaseEarnings.noteLine(accuracy: OrientationAccuracy(total: 1, inRange: 1, averageDelta: 0), soldCount: 1), T("accuracy.one.in"))
        XCTAssertEqual(ShowcaseEarnings.noteLine(accuracy: OrientationAccuracy(total: 3, inRange: 2, averageDelta: 0), soldCount: 3), T("accuracy.short", 2, 3))
    }

    // MARK: Texte

    func testTextsInAllLanguages() throws {
        let keys = ["show.expand", "show.collapse", "show.offer.create.short", "show.publish.online.short", "show.publish.app.short", "show.ask.online",
                    "show.offer.notonline", "show.offer.ready", "show.offer.skipped", "show.offer.skip", "show.offer.include", "show.offer.notready",
                    "show.offer.complete", "show.offer.complete.short", "show.offer.anyway", "missing.left.one", "missing.left.many",
                    "missing.for", "missing.next", "missing.skip", "missing.remember", "missing.category.kind", "missing.category.who", "show.failed.title",
                    "show.failed.server", "show.failed.offline", "show.failed.free", "bargain.hint.compare", "bargain.hint.asking", "bargain.keep",
                    "bargain.kept", "bargain.keepWithout", "bargain.next.short", "bargain.sold.short", "bargain.scan.short", "accuracy.short",
                    "core.paywall.calm.cancel", "core.paywall.calm.charge", "core.consent.what.lead", "safety.block.duplicate"]
        func marks(_ text: String) -> [Int] { ["%@", "%d", "$@", "$d"].map { text.components(separatedBy: $0).count } }
        for code in AppLanguage.codes {
            for key in keys {
                let shown = try text(key, code)
                XCTAssertNotEqual(shown, "?", "\(code) \(key)")
                XCTAssertEqual(marks(shown), marks(try text(key)), "\(code) \(key)")
            }
        }
    }
}
