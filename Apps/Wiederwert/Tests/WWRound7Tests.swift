import XCTest
import SwiftData
import UIKit
import PhotoCore
@testable import Wiederwert

/// Runde 7 (26.12.2026): ein Preis in Feld und Text (P1, P2), Verkauf erst mit „Verkauft“ (P3), nach dem Kauf weiter mit dem Gewählten (P4),
/// sichtbare Fehlermeldung (P5), eine Frage zur Zeit und Fotos ohne Anschnitt.
@MainActor
final class WWRound7Tests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_798_000_000)

    private func item(price: Double = 30, kind: PriceKind? = nil) throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        PriceStep.apply(PriceDecision(askingPrice: price, origin: .own, kind: kind), to: item)
        return item
    }

    private func value(_ field: BoerseField, _ item: ClosetItem, _ id: Boerse.ID) -> String? {
        Video12Offer.steps(for: item, boerse: id, showPrice: true).first { $0.field == field }?.value
    }

    private func own(_ field: BoerseField, _ text: String, _ item: ClosetItem, _ id: Boerse.ID) {
        let base = BoerseDrafts.proposal(for: item, boerse: Boerse.find(id), setup: BoerseSetup.load(), preferences: BoersePreferences.load(for: id),
                                         showPrice: true, confirmed: item.confirmedFacts)
        item.setDraft(BoerseDrafts.overriding(item.draft(on: id), field: field, value: text, proposal: base), on: id, now: now)
    }

    private func lines(_ text: String?) -> [String] { (text ?? "").components(separatedBy: "\n") }

    // MARK: P1

    func testFieldAndTextNameTheSameCents() throws {
        for amount in [12.5, 7.5, 19.99, 0.5, 30] {
            for kind in [nil, PriceKind.fixed, .negotiable] {
                let item = try item(price: amount, kind: kind)
                for id in Boerse.ID.allCases {
                    let field = try XCTUnwrap(value(.price, item, id).flatMap { Selling.parsePrice($0) }, id.rawValue)
                    XCTAssertEqual(field, amount, accuracy: 0.001, id.rawValue)
                    let text = value(.description, item, id)
                    XCTAssertTrue(lines(text).contains { $0.contains(Money.exact(amount)) }, "\(id) \(amount): \(text ?? "")")
                    XCTAssertNotNil(PriceLine.find(in: text ?? "", price: amount), "\(id) \(amount)")
                }
            }
        }
    }

    // MARK: P2

    func testOwnPriceOfAMarketIsInItsTextToo() throws {
        for id in Boerse.ID.allCases {
            let item = try item(price: 30, kind: .negotiable)
            own(.price, "28", item, id)
            let text = value(.description, item, id) ?? ""
            XCTAssertEqual(value(.price, item, id).flatMap { Selling.parsePrice($0) }, 28)
            XCTAssertFalse(text.contains(Money.exact(30)), "\(id): \(text)")
            XCTAssertTrue(text.contains(Money.exact(28)), "\(id): \(text)")
            // Die übrigen Börsen behalten den gemeinsamen Preis, und zurückgesetzt gilt er wieder.
            if let other = Boerse.ID.allCases.first(where: { $0 != id }) { XCTAssertTrue(value(.description, item, other)?.contains(Money.exact(30)) == true) }
            own(.price, "", item, id)
            XCTAssertTrue(value(.description, item, id)?.contains(Money.exact(30)) == true, id.rawValue)
        }
    }

    /// Neue Oberfläche: Bei Kleinanzeigen nennt der Text auch die Preisart; sie folgt der eigenen dieser Börse.
    func testOwnPriceKindIsInTheTextToo() throws {
        let item = try item(price: 30, kind: .negotiable)
        let market = Boerse.find(.kleinanzeigen)
        let base = BoerseDrafts.proposal(for: item, boerse: market, setup: BoerseSetup.load(), preferences: BoersePreferences.load(for: .kleinanzeigen),
                                         showPrice: true, confirmed: [], newSurface: true)
        func text(_ steps: [BoerseStep]) -> [String] { lines(steps.first { $0.field == .description }?.value) }
        XCTAssertTrue(text(base).contains(T("listing.f.price.negotiable", Money.exact(30))))
        let fixed = market.words.priceWord(.fixed) ?? PriceKind.fixed.label
        let draft = BoerseDrafts.overriding(nil, field: .priceKind, value: fixed, proposal: base)
        let shown = text(BoerseDrafts.applying(base, draft: draft, boerse: market))
        XCTAssertTrue(shown.contains(T("listing.f.price.fixed", Money.exact(30))), shown.joined(separator: "|"))
        XCTAssertFalse(shown.contains(T("listing.f.price.negotiable", Money.exact(30))), shown.joined(separator: "|"))
        // Dazu ein eigener Preis: beides zugleich.
        let both = BoerseDrafts.overriding(draft, field: .price, value: "28", proposal: base)
        XCTAssertTrue(text(BoerseDrafts.applying(base, draft: both, boerse: market)).contains(T("listing.f.price.fixed", Money.exact(28))))
    }

    /// Eigener Text: Die Zeile von Etikami zieht weiter mit, was der Nutzer selbst schreibt, bleibt.
    func testOwnTextKeepsThePriceLineUpToDate() throws {
        let item = try item(price: 30)
        let before = try XCTUnwrap(value(.description, item, .vinted))
        own(.description, "Mein Zusatz.\n" + before, item, .vinted)
        XCTAssertEqual(value(.description, item, .vinted), "Mein Zusatz.\n" + before, "genau so zu sehen, wie er getippt wurde")
        own(.price, "28", item, .vinted)
        let text = value(.description, item, .vinted) ?? ""
        XCTAssertTrue(text.hasPrefix("Mein Zusatz."))
        XCTAssertTrue(text.contains(Money.exact(28)) && !text.contains(Money.exact(30)), text)
        XCTAssertFalse(text.contains(PriceLine.placeholder))
        // Der unveränderte Text zählt nicht als eigener.
        own(.description, value(.description, item, .vinted)?.replacingOccurrences(of: "Mein Zusatz.\n", with: "") ?? "", item, .vinted)
        XCTAssertNil(item.draft(on: .vinted)?.overrides[BoerseField.description.rawValue])
        // Hat der Nutzer die Zeile gelöscht, kommt sie nicht zurück.
        own(.description, "Nur mein Text.", item, .vinted)
        XCTAssertEqual(value(.description, item, .vinted), "Nur mein Text.")
    }

    func testFormOfTheWindowGetsBothValuesAlike() throws {
        let item = try item(price: 30)
        own(.price, "27,50", item, .vinted)
        let payload = MarketWindow.payload(steps: Video12Offer.steps(for: item, boerse: .vinted, showPrice: true), photos: [], boerse: .vinted)
        XCTAssertEqual(payload.price, "27,50")
        XCTAssertTrue(payload.description.contains(Money.exact(27.5)), payload.description)
        XCTAssertFalse(payload.description.contains(Money.exact(30)), payload.description)
    }

    // MARK: P3

    func testCancellingASaleLeavesTheItemWhereItWas() throws {
        let container = try ModelContainer(for: ClosetItem.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let item = try item()
        context.insert(item)
        Video12Offer.create(on: item, boersen: [.vinted], now: now)
        markListed(item, on: .vinted, context: context, now: now)
        markNotOnline(item, on: .vinted, context: context, now: now)
        XCTAssertLessThan(item.stage, .listed)
        XCTAssertTrue(SellPlanView.canRecordSale(item.stage), "der Verkauf lässt sich trotzdem eintragen, ohne es vorher online zu nennen")
        XCTAssertFalse(SellPlanView.canRecordSale(.sold))
        // Das Menü öffnet nur noch das Blatt.
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        if let text = try? String(contentsOf: app.appendingPathComponent("Sources/Views/StackView.swift"), encoding: .utf8) {
            XCTAssertFalse(text.contains("markOnline(item, context: context); toPlan"))
        }
    }

    func testTakingBackASaleNeverClaimsOnline() throws {
        let item = try item()
        item.stage = .sold
        if NewSurface.isOn { XCTAssertEqual(SellPlanView.previousStage(of: item), .priced, "war nirgends online") }
        item.listedAt = now
        XCTAssertEqual(SellPlanView.previousStage(of: item), .listed)
        item.stage = .priced
        XCTAssertEqual(SellPlanView.previousStage(of: item), .valued)
    }

    // MARK: P4

    func testAfterBuyingItGoesOnWithTheChosenPhotos() {
        let first = PhotoStack.Entry(id: UUID(), photos: [Data([1])], uncertain: false)
        let second = PhotoStack.Entry(id: UUID(), photos: [Data([2])], uncertain: false)
        let entries = [first, second]
        XCTAssertEqual(PaidWay.entry(second.id, all: false).resumed(canScan: true, entries: entries), .entry(second.id, all: false))
        XCTAssertEqual(PaidWay.entry(first.id, all: true).resumed(canScan: true, entries: entries), .entry(first.id, all: true), "die Folge läuft weiter")
        XCTAssertEqual(PaidWay.entry(second.id, all: true).resumed(canScan: true, entries: entries), .entry(second.id, all: false))
        XCTAssertEqual(PaidWay.entry(UUID(), all: false).resumed(canScan: true, entries: entries), .scan, "inzwischen gelöscht")
        XCTAssertEqual(PaidWay.bargain.resumed(canScan: true, entries: []), .bargain)
        XCTAssertNil(PaidWay.entry(first.id, all: true).resumed(canScan: false, entries: entries), "ohne Kauf: nichts öffnet sich")
    }

    // MARK: P5

    func testAFailedOpeningIsVisible() {
        XCTAssertTrue(Video12Offer.saysFailure(.failed, status: .handedOver, doubt: false), "„Noch nicht abgeschickt“ verdeckt die Meldung nicht mehr")
        XCTAssertTrue(Video12Offer.saysFailure(.failed, status: .prepared, doubt: false))
        XCTAssertFalse(Video12Offer.saysFailure(.failed, status: .handedOver, doubt: true), "dort steht beides")
        XCTAssertFalse(Video12Offer.saysFailure(.app, status: .handedOver, doubt: false))
        XCTAssertFalse(Video12Offer.saysFailure(nil, status: .prepared, doubt: false))
    }

    // MARK: Eine Frage zur Zeit

    func testTheListShowsWhatIsAskedAndWhatIsKnown() throws {
        let item = try item()
        let analysis = try XCTUnwrap(item.analysis)
        let questions = MissingFlow.questionsBefore(analysis, confirmed: [], shipping: item.shippingSelection,
                                                    decision: PriceDecision(askingPrice: 30, origin: .own), boersen: [.kleinanzeigen, .vinted, .ebay], showPrice: true)
        let asks = DraftAsk.list(questions, analysis: analysis, confirmed: [])
        XCTAssertEqual(asks.map(\.field), questions.map(\.field))
        XCTAssertGreaterThan(asks.count, 2)
        if let parcel = asks.first(where: { $0.field == .parcelSize }) {
            let size = Selling.suggestedParcel(for: analysis, profile: Selling.shipping)
            XCTAssertEqual(parcel.value, size == .unset ? "" : size.title)
        }
        let last = try XCTUnwrap(questions.last?.field)
        let turned = MissingFlow.starting(with: last, questions)
        XCTAssertEqual(turned.first?.field, last, "angetippt: Damit geht es los")
        XCTAssertEqual(Set(turned.map(\.id)), Set(questions.map(\.id)), "keine geht verloren")
        XCTAssertEqual(MissingFlow.starting(with: nil, questions), questions)
    }

    func testReasonAndNames() {
        XCTAssertEqual(DraftAsk.why([]), T("show.ask.why.buyers"))
        XCTAssertEqual(DraftAsk.why([.vinted]), T("show.ask.why.one", Boerse.find(.vinted).name))
        XCTAssertTrue(DraftAsk.why([.vinted, .ebay]).contains(Boerse.find(.ebay).name))
        XCTAssertEqual(DraftAsk.why(Boerse.ID.allCases), T("show.ask.why.many", T("show.markets.count", Boerse.ID.allCases.count)))
        let names = MissingNamesLine.text([.category, .brand, .size, .shipping, .location])
        XCTAssertTrue(names.contains(BoerseAssistant.fieldName(.size)) && names.hasSuffix("+ 2"), names)
        XCTAssertFalse(MissingNamesLine.text([.category, .brand]).contains("+"))
        XCTAssertTrue(MissingNamesLine.text([.category, .brand, .size], most: 1).hasSuffix("+ 2"))
        XCTAssertTrue(MissingNamesLine.text([.category, .brand, .size, .location], all: true).contains(BoerseAssistant.fieldName(.location)))
    }

    // MARK: Fotos

    func testFurnitureIsShownWholeWithThePriceBeside() {
        let chair = CGSize(width: 640, height: 960)
        XCTAssertTrue(PhotoCorner.standsBeside(photo: chair, frame: CGSize(width: 369, height: 256), label: "25 €", kind: .hero))
        XCTAssertTrue(PhotoCorner.standsBeside(photo: chair, frame: CGSize(width: 180, height: 158), label: "25 €", kind: .tile))
        XCTAssertFalse(PhotoCorner.standsBeside(photo: chair, frame: CGSize(width: 180, height: 158), label: "1.250,50 €", kind: .tile), "kein Platz für den Betrag")
        XCTAssertFalse(PhotoCorner.standsBeside(photo: CGSize(width: 960, height: 640), frame: CGSize(width: 369, height: 256), label: "25 €", kind: .hero))
        XCTAssertFalse(PhotoCorner.standsBeside(photo: chair, frame: .zero, label: "25 €", kind: .hero))
    }

    func testTheCropStartsAboveTheWare() {
        let side = PhotoMap.side, frame = CGSize(width: 351, height: 200), photo = CGSize(width: 960, height: 1073)
        func map(from row: Int) -> PhotoMap {
            let ware = (0..<side * side).map { $0 / side >= row && $0 % side > 2 && $0 % side < 29 }
            return PhotoMap(luma: ware.map { $0 ? 0.2 : 0.8 }, ware: ware)
        }
        let collar = PhotoCornerRule.start(frame: frame, photo: photo, map: map(from: 1))
        XCTAssertLessThan(collar.y, 0.01, "der Kragen beginnt fast am Rand und bleibt im Bild")
        XCTAssertEqual(PhotoCornerRule.start(frame: frame, photo: photo, map: map(from: 16)), PhotoCornerRule.standard)
        XCTAssertEqual(PhotoCornerRule.start(frame: frame, photo: photo, map: nil), PhotoCornerRule.standard)
        XCTAssertEqual(map(from: 4).wareTop, 4 / CGFloat(side))
        let place = PhotoCornerRule.place("30 €", kind: .hero, frame: frame, photo: photo, map: map(from: 1))
        XCTAssertLessThan(place.focus.y, 0.01)
    }
}
