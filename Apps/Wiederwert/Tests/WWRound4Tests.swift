import XCTest
import UIKit
import PhotoCore
@testable import Wiederwert

/// Runde 4 (Nachprüfung 23.12.2026): zurück ins Fenster (F1), Preis beim Erstellen (F2), „Selbst ausfüllen“ (F3), Löschen (F8),
/// Zeichen der Inserate und Rechnungen der Einnahmen (D2, D4).
@MainActor
final class WWRound4Tests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_798_000_000)
    private static let appURL = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()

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

    // MARK: F1

    func testNotYetSentLeadsBackIntoTheWindow() throws {
        let suite = "WWRound4-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let item = try item()
        Video12Offer.create(on: item, boersen: [.vinted, .willhaben], now: now)
        XCTAssertTrue(Video12Offer.resumable(item).isEmpty)
        BoerseSafety.giveConsent(.vinted, now: now, defaults: defaults)
        let steps = Video12Offer.steps(for: item, boerse: .vinted, showPrice: true)

        Video12Offer.finishWindow(item, boerse: .vinted, sent: false, steps: steps, now: now, defaults: defaults)
        let status = item.listing(on: .vinted)?.status
        XCTAssertEqual(status, .handedOver)
        XCTAssertEqual(Video12Offer.publishSteps(status: status, window: true, direct: false, viaApp: false).first, .continueWindow)
        XCTAssertEqual(Video12Offer.resumable(item), [BoardCell(itemID: item.id, boerse: .vinted)])
        XCTAssertEqual(BoerseSafety.count(.vinted, on: now, defaults: defaults), 0, "nicht abgeschickt zählt nicht für die Tagesgrenze")
        XCTAssertEqual(BoerseSafety.check(.vinted, itemID: item.id, listed: false, now: now, again: true, defaults: defaults), .allowed)

        Video12Offer.finishWindow(item, boerse: .vinted, sent: true, steps: steps, now: now, defaults: defaults)
        XCTAssertEqual(Video12Offer.publishSteps(status: item.listing(on: .vinted)?.status, window: true, direct: false, viaApp: false), [.next])
        XCTAssertTrue(Video12Offer.resumable(item).isEmpty)
        XCTAssertEqual(BoerseSafety.count(.vinted, on: now, defaults: defaults), 1)
    }

    func testStepsPerState() {
        XCTAssertEqual(Video12Offer.publishSteps(status: .prepared, window: true, direct: false, viaApp: false), [.window, .handOver])
        XCTAssertEqual(Video12Offer.publishSteps(status: nil, window: false, direct: false, viaApp: false), [.handOver])
        XCTAssertEqual(Video12Offer.publishSteps(status: .handedOver, window: true, direct: false, viaApp: true).first, .online)
        XCTAssertEqual(Video12Offer.publishSteps(status: .handedOver, window: true, direct: false, viaApp: true), [.online, .notYet])
        XCTAssertFalse(Video12Offer.publishSteps(status: .handedOver, window: false, direct: false, viaApp: false).contains(.continueWindow))
        XCTAssertEqual(Video12Offer.publishSteps(status: .prepared, window: true, direct: true, viaApp: false), [.next])
    }

    // MARK: F2

    func testCreateTakesTheShownPriceIntoTheForm() throws {
        let item = try item()
        let price = try XCTUnwrap(Video12Offer.suggestedPrice(of: item, showPrice: true))
        XCTAssertNil(Video12Offer.suggestedPrice(of: item, showPrice: false), "Preisanzeige aus: kein Betrag")
        XCTAssertTrue(Video12Offer.windowPayload(for: item, boerse: .vinted, showPrice: true, photos: []).priceOpen)

        Video12Offer.takeSuggestedPrice(item, showPrice: true)
        XCTAssertEqual(Selling.stackPrice(of: item)?.price, price)
        XCTAssertNil(Video12Offer.suggestedPrice(of: item, showPrice: true), "schon entschieden")
        for boerse in Boerse.all {
            let payload = Video12Offer.windowPayload(for: item, boerse: boerse.id, showPrice: true, photos: [])
            XCTAssertEqual(payload.price, BoerseAssistant.priceCopyText(price), boerse.name)
            XCTAssertFalse(payload.priceOpen, boerse.name)
        }
    }

    func testMissingPriceIsNamedUnlessWanted() throws {
        let open = try item()
        let payload = Video12Offer.windowPayload(for: open, boerse: .vinted, showPrice: true, photos: [])
        XCTAssertEqual(payload.price, "")
        XCTAssertTrue(MarketWindow.wanted(payload).contains("price"))
        let text = MarketWindow.resultText("title,description", boerse: Boerse.find(.vinted), payload: payload)
        XCTAssertTrue(text.contains(T("ww.window.missing", T("ww.window.field.price"))), text)

        let without = try item()
        PriceStep.apply(PriceDecision(askingPrice: 0, origin: PriceOrigin.none), to: without)
        let gift = try item()
        PriceStep.apply(PriceDecision(askingPrice: 0, origin: PriceOrigin.none, kind: .giveaway), to: gift)
        for item in [without, gift] {
            XCTAssertNil(Video12Offer.suggestedPrice(of: item, showPrice: true))
            let payload = Video12Offer.windowPayload(for: item, boerse: .vinted, showPrice: true, photos: [])
            XCTAssertFalse(payload.priceOpen, "bewusst ohne Preis")
            XCTAssertFalse(MarketWindow.wanted(payload).contains("price"))
        }
    }

    /// Runde 6: Der Betrag steht in der Ecke; der Knopf nennt, wie viele Angaben danach noch fehlen.
    func testButtonNamesWhatIsMissing() {
        XCTAssertEqual(Video12Offer.createTitle(missing: 0, next: false), T("ww277.offer.create"))
        XCTAssertEqual(Video12Offer.createTitle(missing: 1, next: false), T("missing.next"))
        XCTAssertEqual(Video12Offer.createTitle(missing: 6, next: false), T("missing.next"), "was fehlt, steht in der Liste, nicht im Knopf")
        XCTAssertEqual(Video12Offer.createTitle(missing: 6, next: true), T("ww277.offer.createNext"))
    }

    // MARK: F3

    private var picture: UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 40, height: 40)).image { context in
            UIColor.gray.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 40, height: 40))
        }
    }

    func testManualItemNamesWhatIsMissing() {
        var draft = ManualItem()
        XCTAssertTrue(draft.isEmpty)
        XCTAssertEqual(draft.missing, [.photo, .title, .condition, .price])
        XCTAssertNil(draft.makeItem(country: .de))
        draft.photos = [picture]
        draft.title = "  "
        draft.grade = "good"
        draft.price = "abc"
        XCTAssertEqual(draft.missing, [.title, .price], "der Text darf fehlen, der Preis nicht")
        XCTAssertFalse(draft.isEmpty)
    }

    func testManualItemGoesTheSameWay() throws {
        let draft = ManualItem(photos: [picture], title: "Lederschuhe", text: "Kaum getragen, neue Sohle.", grade: "good", price: "30")
        let item = try XCTUnwrap(draft.makeItem(country: .de))
        let analysis = try XCTUnwrap(item.analysis)
        XCTAssertTrue(analysis.isOwnEntry)
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(Selling.safeTitle(of: item), "Lederschuhe", "eigener Titel, kein geratener Zusatz")
        XCTAssertEqual(Selling.stackPrice(of: item)?.price, 30)
        XCTAssertFalse(item.boersePhotos(fresh: []).isEmpty)
        for boerse in Boerse.all {
            Video12Offer.create(on: item, boersen: [boerse.id], now: now)
            let payload = Video12Offer.windowPayload(for: item, boerse: boerse.id, showPrice: true, photos: item.boersePhotos(fresh: []))
            XCTAssertEqual(payload.title, "Lederschuhe", boerse.name)
            XCTAssertTrue(payload.description.contains("Kaum getragen, neue Sohle."), "\(boerse.name): \(payload.description)")
            XCTAssertEqual(payload.price, "30", boerse.name)
            XCTAssertEqual(payload.photos.count, 1, boerse.name)
        }
        XCTAssertEqual(draft.makeItem(country: .ch)?.analysis?.price.currency, "CHF")
    }

    // MARK: F6, F8

    func testDeleteAndTrialTextsSayItBefore() throws {
        let texts = AppRecipe.config.texts
        XCTAssertEqual(texts["settings.delete.message"],
                       MarketWindow.available ? T("core.settings.delete.message.window") : T("core.settings.delete.message"))
        XCTAssertEqual(texts["trial.notification"], T("core.trial.notification"))
        XCTAssertTrue(try source("Sources/Views/OtherViews.swift").contains("MarketWebData.clear()"), "„Alle Daten löschen“ löscht auch die Webdaten")
        let german = try XCTUnwrap(Bundle.main.path(forResource: "de", ofType: "lproj").flatMap(Bundle.init(path:)))
        func de(_ key: String) -> String { german.localizedString(forKey: key, value: "", table: nil) }
        XCTAssertTrue(de("core.settings.delete.message.window").contains("Anmeldungen bei den Börsen"))
        for key in ["core.paywall.calm.cancel", "core.trial.notification"] {
            XCTAssertTrue(de(key).contains("iPhone-Einstellungen, dein Name, Abonnements"), "\(key): Weg zum Kündigen")
        }
    }

    // MARK: D2, D4

    func testCheckMarkMeansDone() {
        func mark(_ status: BoerseListing.Status?, selected: Bool = true, missing: Int = 0, maybe: Bool = false) -> OfferMark {
            OfferMark.of(status, selected: selected, missing: missing, mayBeOnline: maybe)
        }
        XCTAssertEqual(mark(.prepared), .ready)
        XCTAssertEqual(mark(.prepared, missing: 2), .incomplete)
        XCTAssertEqual(mark(.prepared, selected: false), .off)
        XCTAssertEqual(mark(.prepared, maybe: true), .notOnline, "zurückgenommen, dort kann noch etwas stehen")
        XCTAssertEqual(mark(.handedOver, maybe: true), .asks)
        XCTAssertEqual(mark(.handedOver), .unsent)
        XCTAssertEqual(mark(.listed, selected: false), .online)
        for done in [OfferMark.ready, .online] { XCTAssertEqual(done.symbol, "checkmark") }
        for open in [OfferMark.incomplete, .off, .asks, .unsent, .notOnline] { XCTAssertNil(open.symbol, "\(open): kein Zeichen, das wie fertig aussieht") }
    }

    func testSoldMomentCountsToTheExactAmount() {
        XCTAssertEqual(SoldMoment.values(from: 24, to: 20, steps: 4), [23, 22, 21, 20])
        XCTAssertEqual(SoldMoment.values(from: 30, to: 27.5).last, 27.5)
        XCTAssertEqual(SoldMoment.values(from: 20, to: 20), [20])
        XCTAssertEqual(SoldMoment.caption(title: "Pullover", market: ""), "Pullover")
        XCTAssertTrue(SoldMoment.caption(title: "Pullover", market: "Vinted").contains("Vinted"))
    }

    func testSalesOfThePeriodNewestFirst() throws {
        let calendar = Calendar.current
        let day = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 12)))
        func sold(_ days: Int) throws -> ClosetItem {
            let item = try item()
            item.stage = .sold
            item.soldAt = calendar.date(byAdding: .day, value: -days, to: day)
            item.soldPrice = 10
            return item
        }
        let old = try sold(60), first = try sold(5), last = try sold(1), open = try item()
        let all = [old, first, open, last]
        XCTAssertEqual(ShowcaseEarnings.sales(all, period: .month, now: day).map(\.id), [last.id, first.id])
        XCTAssertEqual(ShowcaseEarnings.sales(all, period: .all, now: day).map(\.id), [last.id, first.id, old.id])
        XCTAssertEqual(ShowcaseEarnings.goalText(earned: 150, goal: 150, currency: "EUR"), T("show.goal.done", Money.format(150, currency: "EUR")))
        XCTAssertTrue(ShowcaseEarnings.goalText(earned: 83, goal: 150, currency: "EUR").contains(Money.format(67, currency: "EUR")))
    }

    // MARK: Texte

    func testTextsInAllLanguages() throws {
        let keys = ["ww.window.offline.title", "ww.window.offline.body", "ww.window.failed.title", "ww.window.failed.body", "ww.window.loadAgain",
                    "ww.window.trouble", "ww.window.photosPart", "show.ask.why.many", "show.ask.why.one", "show.offer.notready",
                    "show.offer.missing.one", "show.offer.missing.many", "show.publish.unsent", "show.publish.continue",
                    "show.publish.continue.many", "show.goal.left", "show.sold.at", "manual.title", "manual.note", "manual.save",
                    "safety.point.data", "core.settings.delete.message.window", "core.settings.privacy.window", "core.paywall.calm.cancel",
                    "core.trial.notification", "boerse.setup.lead.window"]
        func marks(_ text: String) -> [Int] { ["%@", "%d", "$@", "$d"].map { text.components(separatedBy: $0).count } }
        let german = try XCTUnwrap(Bundle.main.path(forResource: "de", ofType: "lproj").flatMap(Bundle.init(path:)))
        for code in AppLanguage.codes {
            let bundle = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:)))
            for key in keys {
                let text = bundle.localizedString(forKey: key, value: "?", table: nil)
                XCTAssertNotEqual(text, "?", "\(code) \(key)")
                XCTAssertEqual(marks(text), marks(german.localizedString(forKey: key, value: "", table: nil)), "\(code) \(key)")
            }
        }
    }
}
