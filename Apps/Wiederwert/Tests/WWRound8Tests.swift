import XCTest
import UIKit
import PhotoCore
@testable import Wiederwert

/// Runde 8 (26.12.2026): Die Preiszeile zieht auch in übernommenen und alten Texten mit (Q1, Q2), der Hinweis auf unbestätigte Angaben
/// bleibt (Q3), eine Zählung für alle Seiten, Hochformat ganz im Rahmen, Wörter an der Preisskala, Verkaufs-Blatt und Preisschild.
@MainActor
final class WWRound8Tests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_798_000_000)
    private let settings = [BoersePreferences.key, BoersePreferences.ownKey, BoerseSetup.chosenKey, BoerseSetup.doneKey, BoerseSetup.zipKey,
                            BoerseSetup.negotiableKey, Video12Offer.checkedKey, Selling.shippingKey, Selling.showPriceKey, NewSurface.defaultsKey]
    private var saved: [String: Any] = [:]

    override func setUp() async throws {
        for key in settings {
            saved[key] = UserDefaults.standard.object(forKey: key)
            UserDefaults.standard.removeObject(forKey: key)
        }
        UserDefaults.standard.set(true, forKey: NewSurface.defaultsKey)
    }

    override func tearDown() async throws {
        for key in settings { UserDefaults.standard.set(saved[key], forKey: key) }
        saved = [:]
    }

    private func item(price: Double? = 30, kind: PriceKind? = nil, audience: String? = nil, size: String? = nil) throws -> ClosetItem {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        var analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        if let audience { analysis.item.audience = audience }
        if let size { analysis = PriceStep.withSize(analysis, size: size) }
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        if let price { PriceStep.apply(PriceDecision(askingPrice: price, origin: .own, kind: kind), to: item) }
        return item
    }

    private func steps(_ item: ClosetItem, _ id: Boerse.ID) -> [BoerseStep] { Video12Offer.steps(for: item, boerse: id, showPrice: true) }

    private func text(_ item: ClosetItem, _ id: Boerse.ID) -> String { steps(item, id).first { $0.field == .description }?.value ?? "" }

    private func own(_ field: BoerseField, _ value: String, _ item: ClosetItem, _ id: Boerse.ID) {
        let base = BoerseDrafts.proposal(for: item, boerse: Boerse.find(id), setup: BoerseSetup.load(), preferences: BoersePreferences.load(for: id),
                                         showPrice: true, confirmed: item.confirmedFacts)
        item.setDraft(BoerseDrafts.overriding(item.draft(on: id), field: field, value: value, proposal: base), on: id, now: now)
    }

    /// Wie „Für diese Sache auf allen Börsen übernehmen“ im Blatt „Angaben je Börse“.
    private func forAll(_ value: String, _ item: ClosetItem, from source: Boerse.ID) {
        let shared = BoerseDrafts.shared(AdEdit.value(.description, text: value), field: .description, shown: steps(item, source))
        for id in Boerse.ID.allCases { own(.description, shared, item, id) }
    }

    /// Im Text steht genau eine Preiszeile, mit dem Betrag des Preisfelds, und der eigene Satz des Nutzers ist unberührt.
    private func check(_ item: ClosetItem, _ price: Double, _ id: Boerse.ID, kind: PriceKind?, _ note: String, line: UInt = #line) {
        let steps = self.steps(item, id), text = self.text(item, id)
        XCTAssertEqual(PriceLine.amount(steps) ?? 0, price, accuracy: 0.001, "\(note) \(id): Preisfeld", line: line)
        let found = text.components(separatedBy: "\n").compactMap(PriceLine.read)
        XCTAssertEqual(found.map(\.amount), [price], "\(note) \(id): \(text)", line: line)
        if id != .kleinanzeigen { XCTAssertNil(found.first?.kind, "\(note) \(id)", line: line) } else if let kind { XCTAssertEqual(found.first?.kind, kind, note, line: line) }
        XCTAssertTrue(text.contains("Mein Zusatz.\nNeupreis 80 €\n"), "\(note) \(id): \(text)", line: line)
        XCTAssertFalse(text.contains(PriceLine.placeholder), line: line)
        XCTAssertNil(PriceLine.mismatch(steps), "\(note) \(id): keine falsche Warnung", line: line)
    }

    // MARK: Q1

    /// Abläufe A (eigener Preis bei der Ausgangsbörse) und B (ohne), über alle Börsenpaare und Preisarten; danach Preis senken, danach ein
    /// eigener Preis je Börse.
    func testTextForAllMarketsNeverCarriesAForeignPrice() throws {
        for source in Boerse.ID.allCases {
            for kind in [nil, PriceKind.fixed, .negotiable] {
                for ownPrice in [nil, 28.0] {
                    let item = try item(price: 30, kind: kind)
                    let note = "von \(source), \(kind?.rawValue ?? "ohne Art"), eigener Preis \(ownPrice ?? 0)"
                    if ownPrice != nil { own(.price, "28", item, source) }
                    forAll("Mein Zusatz.\nNeupreis 80 €\n" + text(item, source), item, from: source)
                    for id in Boerse.ID.allCases { check(item, id == source ? ownPrice ?? 30 : 30, id, kind: kind, note) }

                    PriceStep.apply(PriceDecision(askingPrice: 25, origin: .own, kind: kind), to: item)
                    for id in Boerse.ID.allCases { check(item, id == source ? ownPrice ?? 25 : 25, id, kind: kind, note + ", gesenkt") }

                    for (offset, id) in Boerse.ID.allCases.enumerated() { own(.price, BoerseAssistant.priceCopyText(12.5 + Double(offset)), item, id) }
                    for (offset, id) in Boerse.ID.allCases.enumerated() { check(item, 12.5 + Double(offset), id, kind: kind, note + ", je Börse") }
                }
            }
        }
    }

    // MARK: Q2

    /// Ein früher gespeicherter Text mit fester Zeile, in jeder Sprache, mit jeder Preisart und mit Cent.
    func testOldStoredTextFollowsThePriceInEveryLanguage() throws {
        for code in AppLanguage.codes {
            for key in ["listing.f.price", "listing.f.price.fixed", "listing.f.price.negotiable"] {
                for amount in ["12 €", "30 €", "€30", "12,50 €", "€ 12,50", "1.299 €", "1 299,50 zł", "CHF 30", "£1,299.50"] {
                    let row = String(format: try XCTUnwrap(AppLanguage.text(key, in: code), "\(code) \(key)"), amount)
                    XCTAssertNotNil(PriceLine.read(row), row)
                    XCTAssertNotNil(PriceLine.read(row.replacingOccurrences(of: " ", with: "\u{00A0}")), row)
                }
            }
            let item = try item(price: 25)
            var draft = BoerseDraft()
            let old = String(format: try XCTUnwrap(AppLanguage.text("listing.f.price", in: code)), "30 €")
            draft.overrides[BoerseField.description.rawValue] = "Mein Zusatz.\nNeupreis 80 €\n" + old
            for id in Boerse.ID.allCases {
                item.setDraft(draft, on: id, now: now)
                check(item, 25, id, kind: nil, "alt, \(code)")
            }
        }
        XCTAssertEqual(PriceLine.read("Preis: 1.299,50 €")?.amount, 1299.5)
        XCTAssertEqual(PriceLine.read("Price: $1,299")?.amount, 1299)
        XCTAssertEqual(PriceLine.read("Preis: 0,50 € VB")?.kind, .negotiable)
    }

    func testWhatTheUserWritesStays() throws {
        for row in ["Neupreis 80 €", "Neupreis: 80 €", "Preis neu 80 €", "UVP 80 €", "Preis: 30 € inkl. Versand", "Preis 30 €", "preis: 30 €", "Preis: 30", "Versand 5 €"] {
            XCTAssertNil(PriceLine.read(row), row)
        }
        let item = try item(price: 30)
        // Ohne Zeile von Etikami: Der Wortlaut bleibt, auch wenn sich der Preis ändert.
        own(.description, "Nur mein Text. Neupreis 80 €", item, .vinted)
        PriceStep.apply(PriceDecision(askingPrice: 25, origin: .own), to: item)
        XCTAssertEqual(text(item, .vinted), "Nur mein Text. Neupreis 80 €")
        XCTAssertNil(PriceLine.mismatch(steps(item, .vinted)))
        // Zwei Teile in einem Text: Nur die eigene Zeile zieht mit, die andere gehört dem Nutzer.
        own(.description, "Jacke\nPreis: 25 €\nHose\nPreis: 20 €", item, .ebay)
        PriceStep.apply(PriceDecision(askingPrice: 22, origin: .own), to: item)
        let both = text(item, .ebay).components(separatedBy: "\n").compactMap { PriceLine.read($0)?.amount }
        XCTAssertEqual(both, [22, 20])
    }

    /// Selbst umgeschrieben und anders als das Preisfeld: Hinweis vor dem Formular. Sonst keiner.
    func testMismatchIsSaidOnlyWhereThereIsOne() throws {
        let item = try item(price: 30)
        func mismatch(_ value: String) -> PriceLine.Mismatch? {
            own(.description, value, item, .vinted)
            return PriceLine.mismatch(steps(item, .vinted))
        }
        for row in ["Preis 25 €", "Preis: 25 € inkl. Versand", "VB 25 €", "25 € VB", "Festpreis 25 €", "PREIS: 25,-", "Price: €25 firm", "Prix : 25 € ferme et définitif"] {
            XCTAssertEqual(mismatch("Schöner Pullover.\n" + row), PriceLine.Mismatch(inText: 25, inField: 30), row)
        }
        for row in ["Preis 30 €", "VB 30 €", "Neupreis 80 €", "Preis neu 80 €", "Einkaufspreis 80 €", "Der Preis war 80 €", "Versand 5 €", "Neupreis 80 €, jetzt VB 30 €",
                    "Zustand: sehr gut", ""] {
            XCTAssertNil(mismatch("Schöner Pullover.\n" + row), row)
        }
        XCTAssertNil(mismatch("Preis 80 € im Laden\nPreis 30 €"), "der richtige steht da")
        let sentence = T("show.price.conflict", Money.exact(25), Money.exact(30))
        XCTAssertTrue(sentence.contains(Money.exact(25)) && sentence.contains(Money.exact(30)))
    }

    // MARK: Q3

    func testUnconfirmedFactsAreSaidNextToOpenQuestions() {
        for told in [true, false] {
            let open = DraftRow.facts(told: told, confirmed: false, published: false)
            XCTAssertEqual(open.value, T("show.facts.check"), "auch neben offenen Fragen: \(told)")
            XCTAssertTrue(open.open)
            XCTAssertFalse(DraftRow.facts(told: told, confirmed: true, published: false).open)
            XCTAssertFalse(DraftRow.facts(told: told, confirmed: false, published: true).open)
        }
        XCTAssertEqual(DraftRow.facts(told: false, confirmed: true, published: false).value, T("facts.complete"))
    }

    // MARK: Eine Zählung

    func testStartItemListingsAndQuestionsNameTheSameNumber() throws {
        let markets: [Boerse.ID] = [.kleinanzeigen, .vinted, .ebay]
        BoerseSetup(chosen: markets, zip: "", ships: nil, negotiable: nil).save()
        for (audience, size) in [("unisex", nil), ("women", nil), ("women", "M")] as [(String, String?)] {
            let item = try item(price: nil, audience: audience, size: size)
            // Vor dem Anlegen: Start und Teil.
            let page = MissingFlow.before(item, boersen: MissingFlow.firstMarkets(item), showPrice: true)
            XCTAssertGreaterThan(page.count, 0)
            let start = WareLine.make(StackRowContent(item: item, showPrice: true), item: item)
            XCTAssertEqual(start, WareLine(text: MissingNamesLine.count(page.count), open: true), audience)
            // Nach dem Anlegen: Inserate, Teil, Start und „Fehlendes ergänzen“.
            Video12Offer.takeSuggestedPrice(item, showPrice: true)
            let cells = Video12Offer.create(on: item, boersen: markets, now: now)
            let asked = MissingFlow.questions(cells, items: [item], showPrice: true)
            XCTAssertEqual(page.map(\.field), asked.map(\.field), audience)
            XCTAssertEqual(MissingFlow.open(item, showPrice: true), asked)
            XCTAssertEqual(MissingCount.of(item), asked.count)
            // Jede Angabe, die einer Börse fehlt, ist in der Zahl enthalten, und keine gefüllte.
            let perMarket = Set(markets.flatMap { Video12Offer.missing(item, boerse: $0, showPrice: true) })
            XCTAssertEqual(perMarket, Set(asked.map(\.field)))
            for id in markets {
                let filled = Set(steps(item, id).map(\.field))
                XCTAssertTrue(filled.isDisjoint(with: Video12Offer.missing(item, boerse: id, showPrice: true)), "\(id): gefüllt gilt nie als fehlend")
            }
            // Nach einer Antwort überall eine weniger, auch die gemerkte Zahl der Startseite.
            let next = try XCTUnwrap(asked.first { $0.field == .parcelSize })
            MissingFlow.save(.parcel(.medium), for: next, item: item, showPrice: true, now: now)
            XCTAssertEqual(MissingCount.of(item), asked.count - 1)
            XCTAssertEqual(MissingFlow.questions(cells, items: [item], showPrice: true).count, asked.count - 1)
        }
    }

    func testOnlyTheOpenHalfOfTheCategoryIsAsked() throws {
        let markets: [Boerse.ID] = [.kleinanzeigen, .vinted, .ebay]
        let open = try item(audience: "unisex")
        XCTAssertEqual(MissingFlow.categoryPart(open), .who, "Pullover ist bekannt, für wen nicht")
        let asks = DraftAsk.list(MissingFlow.before(open, boersen: markets, showPrice: true), analysis: try XCTUnwrap(open.analysis), confirmed: [])
        let category = try XCTUnwrap(asks.first { $0.field == .category })
        XCTAssertEqual(category.row, T("missing.category.who"))
        for ask in asks where ask.field != .category && ask.value.isEmpty { XCTAssertEqual(ask.row, T("show.field.missing")) }
        XCTAssertTrue(MissingNamesLine.text([.category, .brand], part: .who).contains(T("missing.category.who.name")))
        // Beides bekannt: nirgends offen, auch nicht bei eBay ohne eigenen Pfad.
        let known = try item(audience: "women")
        XCTAssertNil(MissingFlow.categoryPart(known))
        for id in markets { XCTAssertFalse(Video12Offer.missing(known, boerse: id, showPrice: true).contains(.category), id.rawValue) }
        // „Für alle“: beantwortet, ohne Bereich.
        let cells = Video12Offer.create(on: open, boersen: markets, now: now)
        let question = try XCTUnwrap(MissingFlow.questions(cells, items: [open], showPrice: true).first { $0.field == .category })
        MissingFlow.save(.category(.knit, nil), for: question, item: open, showPrice: true, now: now)
        XCTAssertFalse(MissingFlow.questions(cells, items: [open], showPrice: true).contains { $0.field == .category })
        var unknown = try XCTUnwrap(open.analysis)
        unknown.item.category = "Dings"
        unknown.item.audience = "men"
        XCTAssertEqual(MissingFlow.categoryPart(unknown, confirmed: []), .kind)
    }

    // MARK: Hochformat

    func testPortraitStaysWholeInAFullWidthFrameWithThePriceInTheCorner() throws {
        let chair = CGSize(width: 640, height: 960)
        let frames: [(PhotoCornerKind, CGSize)] = [
            (.hero, CGSize(width: 369, height: 256)), (.hero, CGSize(width: 351, height: 200)), (.hero, CGSize(width: 296, height: 120)),
            (.draft, CGSize(width: 369, height: 342)), (.draft, CGSize(width: 351, height: 210)), (.tile, CGSize(width: 180, height: 158)),
            (.sale, CGSize(width: 369, height: 190)), (.price, CGSize(width: 369, height: 440)), (.market, CGSize(width: 369, height: 470)),
            (.moment, CGSize(width: 369, height: 600)),
        ]
        for (kind, frame) in frames {
            XCTAssertTrue(PhotoCornerRule.showsWhole(photo: chair, frame: frame) || kind == .moment, "\(kind) \(frame)")
            for label in kind == .market ? ["Kleinanzeigen", "eBay"] : ["25 €", "120 €", "1.250 €"] {
                let place = PhotoCornerRule.whole(label, kind: kind, frame: frame, photo: chair)
                let rect = try XCTUnwrap(place.whole), cut = try XCTUnwrap(place.cut, "\(kind) \(label)")
                XCTAssertTrue(CGRect(origin: .zero, size: frame).insetBy(dx: -0.5, dy: -0.5).contains(rect), "\(kind) \(label): \(rect)")
                XCTAssertEqual(rect.width / rect.height, chair.width / chair.height, accuracy: 0.001, "unverzerrt")
                let corner = CGRect(x: frame.width - cut.width, y: frame.height - cut.height, width: cut.width, height: cut.height)
                XCTAssertFalse(rect.insetBy(dx: 0.5, dy: 0.5).intersects(corner), "\(kind) \(label): Preis liegt nicht auf der Ware")
            }
        }
        let start = PhotoCornerRule.whole("25 €", kind: .hero, frame: CGSize(width: 369, height: 256), photo: chair)
        XCTAssertEqual(start.whole?.height, 256, "so hoch wie der Rahmen")
        // Neben der Ecke bleibt links nie nur ein schmaler Streifen.
        let part = PhotoCornerRule.whole("25 €", kind: .draft, frame: CGSize(width: 369, height: 335), photo: chair, note: "Verhandelbar", editable: true)
        let left = try XCTUnwrap(part.whole).minX
        XCTAssertTrue(left == 0 || left >= PhotoCornerRule.sliver, "\(left)")
        // Sehr große Schrift: ganz und mittig, der Preis darunter.
        let large = PhotoCornerRule.whole("25 €", kind: .hero, frame: CGSize(width: 369, height: 190), photo: chair, largeType: true)
        XCTAssertNil(large.cut)
        XCTAssertEqual(try XCTUnwrap(large.whole).midX, 184.5, accuracy: 0.5)
        // Querformat füllt den Rahmen wie bisher.
        XCTAssertFalse(PhotoCornerRule.showsWhole(photo: CGSize(width: 960, height: 640), frame: CGSize(width: 369, height: 256)))
        XCTAssertFalse(PhotoCornerRule.showsWhole(photo: chair, frame: .zero))
    }

    // MARK: Preisskala

    func testWordsSitAtTheEndsOfTheSpan() throws {
        XCTAssertEqual(SpanWords.starts([80, 90], span: 60...300, total: 353), [60, 210], "schließen mit dem Band ab")
        let tight = SpanWords.starts([80, 90], span: 150...200, total: 353)
        XCTAssertEqual(tight[1] - tight[0], 80 + SpanWords.gap, accuracy: 0.01, "nie ineinander")
        XCTAssertEqual((tight[0] + tight[1] + 90) / 2, 175, accuracy: 0.01, "gleich weit nach außen")
        for span in [0...20, 330...353, 0...353] as [ClosedRange<CGFloat>] {
            let places = SpanWords.starts([80, 90], span: span, total: 353)
            XCTAssertGreaterThanOrEqual(places[0], 0)
            XCTAssertLessThanOrEqual(places[1] + 90, 353)
            XCTAssertGreaterThanOrEqual(places[1], places[0] + 80)
        }
        XCTAssertEqual(SpanWords.starts([60], span: 100...200, total: 353), [120], "eins steht mittig")
        XCTAssertEqual(SpanWords.starts([60], span: 350...350, total: 353), [293])
        let scale = try XCTUnwrap(ShowcaseVerdict.scale(asking: 45, comparison: 42))
        XCTAssertGreaterThan(scale.x(45, width: 353) - scale.x(42, width: 353), 16, "der Abstand zum Vergleich ist zu sehen")
        XCTAssertTrue(scale.span(width: 353).contains(scale.x(42, width: 353)))
    }

    // MARK: Verkauf

    func testSoldOnShowsTheNearMarketsFirstAndLosesNone() {
        let offered: [Boerse.ID] = [.kleinanzeigen, .vinted, .ebay]
        XCTAssertEqual(Set(SoldElsewhere.near(offered, soldOn: .vinted, all: false)), Set(offered))
        XCTAssertTrue(SoldElsewhere.near(offered, soldOn: .willhaben, all: false).contains(.willhaben), "die gewählte steht immer da")
        XCTAssertEqual(SoldElsewhere.near(offered, soldOn: .vinted, all: true), SoldElsewhere.all, "„Andere“ zeigt alle")
    }

    /// Das gekippte Schild hält überall Abstand zum Rand, auch mit langem Betrag.
    func testPriceTagKeepsItsDistance() {
        for cut in [CGSize(width: 150, height: 60), CGSize(width: 197, height: 71), CGSize(width: 203, height: 45)] {
            let angle = CGFloat(PriceTag.tilt * .pi / 180)
            let corners = [CGPoint(x: PriceTag.right, y: 0), CGPoint(x: PriceTag.right, y: cut.height + PriceTag.below)]
            let edge = corners.map { $0.x * cos(angle) + $0.y * sin(angle) + PriceTag.shift(cut) }.max() ?? 0
            XCTAssertEqual(PriceTag.photoMargin - edge, PriceTag.margin, accuracy: 0.01)
            // Der Faden ist kurz und beginnt im Loch.
            let knot = PriceTag.knot(cut)
            XCTAssertLessThan(hypot(knot.x - PriceTag.hole.x, knot.y - PriceTag.hole.y), 100)
            let rect = CGRect(x: 0, y: 0, width: cut.width + PriceTag.left + PriceTag.right, height: cut.height + PriceTag.below)
            let tag = PriceTag().path(in: rect).cgPath
            XCTAssertFalse(tag.contains(PriceTag.hole, using: .evenOdd), "das Loch ist offen")
            XCTAssertTrue(tag.contains(CGPoint(x: rect.midX, y: rect.midY), using: .evenOdd))
        }
    }

    // MARK: Texte

    func testNewTextsInAllLanguages() throws {
        let keys = ["missing.category.who.name", "missing.category.all", "show.facts.check", "show.price.conflict", "sold.soldOn.more", "sold.stillOnline.ask",
                    "sold.stillOnline.tap", "bargain.scale.compare"]
        for code in AppLanguage.codes {
            for key in keys { XCTAssertNotNil(AppLanguage.text(key, in: code), "\(code) \(key)") }
            XCTAssertNil(AppLanguage.text("show.ask.soon", in: code), "„kommt gleich“ gibt es nicht mehr")
            XCTAssertEqual(AppLanguage.text("show.price.conflict", in: code)?.components(separatedBy: "$@").count, 3, code)
        }
    }
}
