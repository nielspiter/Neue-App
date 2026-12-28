import XCTest
import SwiftData
import UIKit
import PDFKit
import PhotoCore
@testable import Habgut

/// Mängel N1 bis N8 und K1 bis K8 der Nachprüfung vom 28.12.
@MainActor
final class NachpruefungTests: XCTestCase {
    private func container() throws -> ModelContainer {
        try ModelContainer(for: Room.self, Item.self, ItemPhoto.self, RoomPhoto.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func defaults() throws -> UserDefaults {
        let name = "habgut.test.\(UUID().uuidString)"
        let store = try XCTUnwrap(UserDefaults(suiteName: name))
        addTeardownBlock { UserDefaults().removePersistentDomain(forName: name) }
        return store
    }

    private func item(_ name: String, _ category: ItemCategory = .furniture, low: Double = 0, high: Double = 0, in room: Room, _ context: ModelContext) -> Item {
        let new = Item(name: name, category: category)
        new.aiLow = low
        new.aiHigh = high
        new.aiConfidence = "high"
        context.insert(new)
        new.room = room
        return new
    }

    private func found(_ name: String, _ category: String = "furniture", brand: String = "", confidence: String = "high", photo: Int? = nil,
                       x: Int? = 500, label: Int? = nil, shape: String? = nil) -> DetectedItem {
        DetectedItem(name: name, category: category, brandModel: brand, quantity: 1, condition: "good", newValueLow: 100, newValueHigh: 200,
                     confidence: confidence, reason: "", valuable: false, serialHint: "", spotX: x, spotY: x, spotPhoto: photo, labelPhoto: label, shape: shape)
    }

    private func picture(_ color: UIColor, _ size: CGSize = CGSize(width: 80, height: 60)) -> UIImage {
        UIGraphicsImageRenderer(size: size).image { ctx in
            color.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
        }
    }

    // MARK: N1

    /// Beim Eintippen von „1250“ darf nach keiner Ziffer eine andere Sache geändert werden, egal mit welcher man anfängt.
    func testTypingAValueAlwaysChangesTheOpenItem() throws {
        for name in ["Sofa", "Fernseher", "Regal"] {
            let context = ModelContext(try container())
            let room = Room(kind: .living)
            context.insert(room)
            _ = item("Sofa", low: 900, high: 1_400, in: room, context)
            _ = item("Fernseher", .electronics, low: 500, high: 800, in: room, context)
            _ = item("Regal", low: 60, high: 150, in: room, context)
            let open = try XCTUnwrap(room.items.first { $0.name == name })
            let others = room.items.filter { $0.id != open.id }
            let before = room.sortedItems.map(\.id)
            let walk = ItemWalk(items: room.sortedItems, start: open)
            let draft = AmountDraft()
            draft.fill(from: open)
            for text in ["1", "12", "125", "1250"] {
                draft.own = text
                XCTAssertEqual(walk.current?.id, open.id)
                XCTAssertNil(open.ownNewValue, "Während des Tippens gilt noch nichts")
                XCTAssertEqual(room.sortedItems.map(\.id), before, "und nichts ordnet sich um")
            }
            draft.commit(to: try XCTUnwrap(walk.current))
            XCTAssertEqual(open.ownNewValue, 1_250)
            XCTAssertTrue(others.allSatisfy { $0.ownNewValue == nil })
            XCTAssertEqual(walk.current?.id, open.id, "Auch nach dem Umsortieren bleibt das Blatt bei derselben Sache")
        }
    }

    /// Blättern geht in der Reihenfolge vom Öffnen weiter und lässt Gelöschtes aus.
    func testPagingKeepsItsOrderAndSkipsDeletedItems() throws {
        let context = ModelContext(try container())
        let room = Room(kind: .living)
        context.insert(room)
        let sofa = item("Sofa", low: 900, high: 1_400, in: room, context)
        let tv = item("Fernseher", .electronics, low: 500, high: 800, in: room, context)
        let shelf = item("Regal", low: 60, high: 150, in: room, context)
        try context.save()
        var walk = ItemWalk(items: room.sortedItems, start: sofa)
        sofa.ownNewValue = 1
        XCTAssertEqual(walk.position, 1)
        XCTAssertFalse(walk.canStep(-1))
        walk.step(1)
        XCTAssertEqual(walk.current?.id, tv.id)
        context.delete(shelf)
        try context.save()
        XCTAssertFalse(walk.canStep(1))
        walk.step(1)
        XCTAssertEqual(walk.current?.id, tv.id)
        walk.step(-1)
        XCTAssertEqual(walk.current?.id, sofa.id)
        // Aus einem Filter geöffnet, in dem die Sache nicht (mehr) steht: Sie wird trotzdem gezeigt.
        XCTAssertEqual(ItemWalk(items: [tv], start: sofa).current?.id, sofa.id)
    }

    func testUntouchedAmountKeepsItsExactValue() {
        let chair = Item(name: "Stuhl", category: .furniture)
        chair.purchasePrice = 100.0 / 3
        chair.priceFromReceipt = true
        let draft = AmountDraft()
        draft.fill(from: chair)
        draft.commit(to: chair)
        XCTAssertEqual(chair.purchasePrice, 100.0 / 3)
        XCTAssertTrue(chair.priceFromReceipt)
        draft.price = ""
        draft.commit(to: chair)
        XCTAssertNil(chair.purchasePrice)
    }

    // MARK: N2

    /// Ohne eingerichteten Dienst gibt es kein Beispiel als Ergebnis, sondern eine Meldung.
    func testNoSampleWithoutService() async throws {
        let store = try defaults()
        XCTAssertNil(AppRecipe.sampleResult(store))
        store.set(true, forKey: "shotScan")
        XCTAssertNotNil(AppRecipe.sampleResult(store), "nur für Bildschirmfotos")
        store.set(true, forKey: "shotNoService")
        XCTAssertNil(AppRecipe.sampleResult(store))
        for language in AppLang.codes {
            let text = try XCTUnwrap(KernTexts.own(language: language)["error.notConfigured"], language)
            XCTAssertGreaterThan(text.count, 40, language)
        }
    }

    // MARK: N3

    func testDuplicatesAreFound() {
        func same(_ a: String, _ b: String, _ c: ItemCategory = .furniture, _ d: ItemCategory = .furniture) -> Bool {
            Duplicates.mayBeSame(.init(name: a, category: c), .init(name: b, category: d))
        }
        XCTAssertTrue(same("Ecksofa, 3-Sitzer, Stoff grau", "Sofa, grau"))
        XCTAssertTrue(same("Stuhl", "Stühle, Holz"))
        XCTAssertTrue(same("Graues Sofa", "Sofa"))
        XCTAssertTrue(same("Regał, biały", "regal"))
        XCTAssertTrue(same("Canapé 3 places", "Canapé 3 places, tissu gris"))
        XCTAssertFalse(same("Couchtisch, Eiche", "Esstisch, Eiche"))
        XCTAssertFalse(same("Sofa", "Sessel"))
        XCTAssertFalse(same("", "Sofa"))
        XCTAssertFalse(same("Bücherregal", "Bücher", .furniture, .booksMedia))
        // Ganz anderer Name, aber dieselbe Form; und zwei lesbare Marken.
        XCTAssertTrue(Duplicates.mayBeSame(.init(name: "Couch", category: .furniture, shape: "sofa"), .init(name: "Sofa", category: .furniture, shape: "sofa")))
        XCTAssertFalse(Duplicates.mayBeSame(.init(name: "Couch", category: .furniture, shape: "shelf"), .init(name: "Regal", category: .furniture, shape: "shelf")))
        XCTAssertFalse(Duplicates.mayBeSame(.init(name: "Fernseher", category: .electronics, brand: "Samsung"),
                                            .init(name: "Fernseher", category: .electronics, brand: "LG")))
    }

    /// Mögliche Doppelte sind nie vorab angehakt, auch nicht mit „Alle“; erst die Antwort entscheidet.
    func testPossibleDuplicatesWaitForAnAnswer() {
        let items = [found("Sofa, grau"), found("Stehlampe", "decor"), found("Sessel", confidence: "low")]
        let known = UUID()
        var pick = ResultPick(items)
        XCTAssertEqual(pick.selected, [0, 1])
        let twins = ResultPick.findTwins(items, listed: [(known, .init(name: "Ecksofa", category: .furniture))], photos: 1)
        XCTAssertEqual(twins, [0: .listed(known)])
        pick.setTwins(twins)
        XCTAssertEqual(pick.selected, [1])
        XCTAssertFalse(pick.toggle(0))
        pick.toggleAll()
        XCTAssertEqual(pick.selected, [1, 2])
        XCTAssertTrue(pick.hasAll)
        pick.answer(0, isSame: true)
        XCTAssertEqual(pick.selected, [1, 2])
        XCTAssertFalse(pick.isOpen(0))
        pick.answer(0, isSame: false)
        XCTAssertEqual(pick.selected, [0, 1, 2])
        // Anderer Raum gewählt: Dort gibt es kein Sofa, also keine Frage und wieder die normale Vorauswahl.
        pick.setTwins([:])
        XCTAssertTrue(pick.selected.contains(0))
        XCTAssertFalse(pick.isOpen(0))
    }

    /// Dasselbe Sofa auf zwei Fotos wird gefragt; zwei Sessel auf einem Foto sind zwei Sessel.
    func testSameThingOnTwoPhotos() {
        let two = [found("Sofa", photo: 1), found("Sofa, grau", photo: 2)]
        XCTAssertEqual(ResultPick.findTwins(two, listed: [], photos: 2), [1: .suggested(0)])
        let chairs = [found("Sessel, rot", photo: 1), found("Sessel, blau", photo: 1)]
        XCTAssertEqual(ResultPick.findTwins(chairs, listed: [], photos: 2), [:])
        XCTAssertEqual(ResultPick.findTwins(two, listed: [], photos: 1), [:])
    }

    func testKnownItemsAreWholeNames() throws {
        let context = ModelContext(try container())
        let room = Room(kind: .living)
        context.insert(room)
        for number in 0..<30 { _ = item("Sehr langer Gegenstand Nummer \(number), mit Zusatz", low: 10, high: Double(1_000 - number), in: room, context) }
        let text = AppRecipe.knownItems(room.sortedItems)
        XCTAssertLessThanOrEqual(text.utf16.count, 280)
        let all = Set(room.items.map(\.shortName))
        let sent = text.components(separatedBy: ", ")
        XCTAssertTrue(sent.allSatisfy(all.contains), text)
        XCTAssertGreaterThan(sent.count, 5)
    }

    // MARK: N4

    func testUnsavedWorkComesFirst() throws {
        let context = ModelContext(try container())
        let living = Room(kind: .living)
        let kitchen = Room(kind: .kitchen)
        kitchen.createdAt = living.createdAt.addingTimeInterval(1)
        context.insert(living)
        context.insert(kitchen)
        let day = 86_400.0
        let now = Date.now
        func step(saved days: Double, changed: Date? = nil) -> NextStep {
            NextStep.compute(rooms: [living, kitchen], lastBackup: now.addingTimeInterval(-days * day), insuredSum: 0, lastChange: changed, now: now)
        }
        let sofa = item("Sofa", low: 900, high: 1_400, in: living, context)
        sofa.createdAt = now.addingTimeInterval(-30 * day)
        // Alles gesichert: Es geht mit dem leeren Raum weiter.
        XCTAssertEqual(step(saved: 20), .scanRoom(kitchen.id, kitchen.name))
        // Kleine Änderung, gestern gesichert: Der leere Raum geht noch vor. Nach einer Woche nicht mehr.
        XCTAssertEqual(step(saved: 2, changed: now), .scanRoom(kitchen.id, kitchen.name))
        XCTAssertEqual(step(saved: 8, changed: now), .backup)
        // Ein ganzer neuer Raum: sofort, auch wenn erst heute gesichert wurde.
        let pots = (0..<3).map { item("Topf \($0)", .kitchenware, low: 10, high: 20, in: kitchen, context) }
        for pot in pots { pot.createdAt = now }
        XCTAssertEqual(step(saved: 0.1), .backup)
        let need = BackupNeed(rooms: [living, kitchen], lastBackup: now.addingTimeInterval(-0.1 * day), lastChange: nil, now: now)
        XCTAssertEqual(need.newItems, 3)
        XCTAssertTrue(need.detail.contains("3"))
        // Zehn neue Sachen in einem schon gesicherten Raum: ebenso.
        for pot in pots { pot.createdAt = now.addingTimeInterval(-30 * day) }
        for number in 0..<10 { item("Glas \(number)", .kitchenware, low: 1, high: 2, in: kitchen, context).createdAt = now }
        XCTAssertEqual(step(saved: 0.1), .backup)
    }

    func testClaimChangesCountAsUnsaved() {
        let old = ChangeLog.last
        let oldClaim = ClaimBook.load()
        defer {
            UserDefaults.standard.set(old, forKey: ChangeLog.key)
            ClaimBook.store(oldClaim)
        }
        UserDefaults.standard.removeObject(forKey: ChangeLog.key)
        let book = ClaimBook()
        var draft = ClaimDraft()
        draft.setCause(.fire)
        draft.claimNumber = UUID().uuidString
        book.set(draft)
        XCTAssertNotNil(ChangeLog.last)
    }

    // MARK: N5

    /// Zwei von vier Stühlen: App, PDF, Polizeiliste und Summe zählen zwei.
    func testPartOfAQuantityIsClaimed() throws {
        let chairs = Item(name: "Stuhl", category: .furniture)
        chairs.quantity = 4
        chairs.ownNewValue = 50
        chairs.purchasePrice = 40
        chairs.receipt = Data([1])
        chairs.priceFromReceipt = true
        var draft = ClaimDraft()
        draft.setCause(.burglary)
        draft.setCount(2, of: chairs)
        XCTAssertNil(draft.counts, "Nur für Betroffenes")
        draft.toggle(chairs.id)
        XCTAssertEqual(draft.portion(of: chairs).count, 4)
        draft.setCount(2, of: chairs)
        let part = draft.portion(of: chairs)
        XCTAssertEqual(part.count, 2)
        XCTAssertEqual(Totals(portions: [part]).all, ValueRange(low: 100, high: 100))
        XCTAssertEqual(Totals(portions: [part]).pieceCount, 2)
        XCTAssertEqual(Totals(portions: [part]).purchaseSum, 80)
        XCTAssertEqual(chairs.totalRange.high, 200, "Die Liste selbst bleibt")
        let kind = Export.Kind.damage(draft)
        XCTAssertEqual(Export.policeLines([Export.portion(chairs, in: kind)]), ["1. 2 × Stuhl"])
        let facts = Export.facts(Export.portion(chairs, in: kind), receiptsAttached: true)
        XCTAssertEqual(facts.first, T("pdf.part", "2", "4"))
        XCTAssertTrue(facts.contains { $0.contains(T("pdf.origin.receipt.part")) })

        let data = Export.pdfData(kind: kind, sections: [Export.Section(title: "Küche", items: [chairs])], check: nil)
        let text = try XCTUnwrap(PDFDocument(data: data)?.string)
        XCTAssertTrue(text.contains("2 × Stuhl"))
        XCTAssertFalse(text.contains("4 × Stuhl"))

        // Übersteht Neustart und alte Akten; die Liste wird kleiner; abgewählt ist die Anzahl weg.
        XCTAssertEqual(try JSONDecoder().decode(ClaimDraft.self, from: JSONEncoder().encode(draft)), draft)
        chairs.quantity = 1
        XCTAssertEqual(draft.portion(of: chairs).count, 1)
        chairs.quantity = 4
        draft.setCount(4, of: chairs)
        XCTAssertNil(draft.counts)
        draft.setCount(1, of: chairs)
        draft.toggle(chairs.id)
        XCTAssertNil(draft.counts)
    }

    /// Eigene Zufallslisten: Die Summe der Akte ist genau die Summe ihrer Zeilen, und nie mehr als die ganze Liste.
    func testRandomClaimsAddUp() {
        for _ in 0..<300 {
            var draft = ClaimDraft()
            draft.setCause(.water)
            var items: [Item] = []
            for number in 0..<Int.random(in: 1...15) {
                let new = Item(name: "S\(number)", category: .decor)
                new.quantity = Int.random(in: 1...9)
                if Bool.random() { new.ownNewValue = Double(Int.random(in: 1...90_000)) / 100 } else {
                    new.aiLow = Double(Int.random(in: 1...500))
                    new.aiHigh = new.aiLow + Double(Int.random(in: 0...500))
                }
                items.append(new)
                draft.toggle(new.id)
                draft.setCount(Int.random(in: 1...9), of: new)
            }
            let portions = items.map { draft.portion(of: $0) }
            let sum = Totals(portions: portions)
            XCTAssertEqual(sum.all.high, portions.reduce(0) { $0 + $1.shownRange.high }, accuracy: 0.001)
            XCTAssertEqual(sum.pieceCount, portions.reduce(0) { $0 + $1.count })
            for portion in portions {
                XCTAssertTrue((1...portion.item.count).contains(portion.count))
                XCTAssertEqual(portion.totalRange.high, portion.item.unitRange.high * Double(portion.count), accuracy: 0.001)
            }
        }
    }

    // MARK: N6

    func testEveryPhotoFindsItsPlace() {
        let second = found("Kommode", photo: 2)
        XCTAssertEqual(PhotoFiling.spot(of: second, photos: 3), 1)
        XCTAssertNil(PhotoFiling.spot(of: second, photos: 1), "Dieses Foto gibt es nicht")
        XCTAssertEqual(PhotoFiling.spot(of: found("Sofa"), photos: 1), 0, "Ältere Antworten meinen das erste Foto")
        XCTAssertNil(PhotoFiling.spot(of: found("Sofa", photo: 0, x: -1), photos: 2))
        let tv = found("Fernseher", "electronics", photo: 1, label: 3)
        XCTAssertEqual(PhotoFiling.label(of: tv, photos: 3), 2)
        XCTAssertNil(PhotoFiling.label(of: second, photos: 3))
        XCTAssertEqual(PhotoFiling.room(chosen: [tv, second], photos: 3), [0, 1])
        XCTAssertEqual(PhotoFiling.room(chosen: [second], photos: 3), [0, 1, 2], "Ohne den Fernseher bleibt sein Schild beim Raum")
        // Die Lage im Modell der Wohnung kommt nur vom ersten Foto.
        XCTAssertNil(Item(detected: second, photo: nil).spotX)
        XCTAssertEqual(Item(detected: tv, photo: nil).spotX, 500)
    }

    // MARK: N7

    func testPDFInvoiceBecomesReadablePages() throws {
        let page = CGRect(x: 0, y: 0, width: 595, height: 842)
        let pdf = UIGraphicsPDFRenderer(bounds: page).pdfData { context in
            for number in 1...7 {
                context.beginPage()
                ("Seite \(number)" as NSString).draw(at: CGPoint(x: 60, y: 60), withAttributes: [.font: UIFont.systemFont(ofSize: 30)])
            }
        }
        let file = try ReceiptFile.load(pdf)
        XCTAssertTrue(file.isDocument)
        XCTAssertEqual(file.pages.count, ReceiptFile.maxPages)
        XCTAssertEqual(file.pageCount, 7)
        XCTAssertTrue(file.isCut)
        let first = try XCTUnwrap(UIImage(data: file.pages[0]))
        XCTAssertGreaterThan(first.size.height, 1_500, "groß genug zum Lesen")
        XCTAssertGreaterThan(first.size.height, first.size.width)

        let laptop = Item(name: "Laptop", category: .electronics)
        laptop.setReceipt(file.pages, isDocument: true)
        XCTAssertEqual(laptop.receiptPages, file.pages)
        // Alle Seiten im Anhang des PDF: eine Seite Liste, danach je Seite der Rechnung eine.
        let report = Export.pdfData(kind: .inventory, sections: [Export.Section(title: "Büro", items: [laptop])], check: nil)
        XCTAssertGreaterThanOrEqual(try XCTUnwrap(PDFDocument(data: report)).pageCount, 1 + ReceiptFile.maxPages)
        laptop.setReceipt([])
        XCTAssertFalse(laptop.hasReceipt)
        XCTAssertTrue(laptop.receiptPages.isEmpty)

        XCTAssertThrowsError(try ReceiptFile.load(Data("kein Bild".utf8)))
        let photo = try ReceiptFile.load(XCTUnwrap(picture(.red).pngData()))
        XCTAssertFalse(photo.isDocument)
        XCTAssertEqual(photo.pages.count, 1)
    }

    func testLockedPDFIsNamedAsSuch() throws {
        let page = CGRect(x: 0, y: 0, width: 200, height: 200)
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [kCGPDFContextUserPassword as String: "geheim", kCGPDFContextOwnerPassword as String: "geheim"]
        let pdf = UIGraphicsPDFRenderer(bounds: page, format: format).pdfData { $0.beginPage() }
        XCTAssertThrowsError(try ReceiptFile.load(pdf)) { error in
            guard case ReceiptFile.Failure.locked = error else { return XCTFail("\(error)") }
        }
    }

    // MARK: N8

    func testForeignCurrencyIsNeverEuro() {
        func read(_ lines: [String], region: String? = "DE") -> ReceiptReader.Suggestion { ReceiptReader.parse(lines: lines, region: region) }
        XCTAssertEqual(read(["DO ZAPŁATY 1 299,00 zł"]).currency, .foreign("zł"))
        XCTAssertEqual(read(["DO ZAPŁATY 1 299,00 zł"]).amount, 1_299)
        XCTAssertEqual(read(["SUMA PLN 1 299,00"]).currency, .foreign("zł"))
        XCTAssertEqual(read(["Total CHF 1'299.00"]).currency, .foreign("CHF"))
        XCTAssertEqual(read(["Total CHF 1’299.00"]).amount, 1_299)
        XCTAssertEqual(read(["Total Fr. 89.90"]).currency, .foreign("CHF"))
        XCTAssertEqual(read(["TOTAL £499.00"]).currency, .foreign("£"))
        XCTAssertEqual(read(["Total 4 990,00 Kč"]).currency, .foreign("Kč"))
        XCTAssertEqual(read(["Total 1 499,00 kr"]).currency, .foreign("kr"))
        XCTAssertEqual(read(["Ceny w PLN", "SUMA 1 299,00"]).currency, .foreign("zł"), "Kürzel steht woanders")
        // Euro bleibt Euro.
        XCTAssertEqual(read(["SUMME EUR 668,99"], region: "CH").currency, .euro)
        XCTAssertEqual(read(["Summe 668,99 €"], region: "PL").currency, .euro)
        XCTAssertEqual(read(["Fr. 13.02.2026 10:12", "Summe 668,99"]).currency, .euro, "Freitag ist kein Franken")
        XCTAssertEqual(read(["Summe 668,99"]).currency, .euro)
        // Keine Währung zu lesen und kein Euro-Land, oder zwei verschiedene: nachfragen.
        XCTAssertEqual(read(["Summe 668,99"], region: "CH").currency, .unknown)
        XCTAssertEqual(read(["Summe 668,99"], region: nil).currency, .unknown)
        XCTAssertEqual(read(["Kurs 1 EUR = 0,95 CHF", "Summe 668,99"]).currency, .unknown)
        // Zwei Währungen in der Summenzeile: lieber kein Betrag als ein falscher.
        XCTAssertNil(read(["Total CHF 95.00 EUR 100.00"]).amount)
    }

    func testForeignPriceStaysOutOfTheSums() throws {
        let tv = Item(name: "Fernseher", category: .electronics)
        tv.receipt = Data([1])
        var suggestion = ReceiptReader.parse(lines: ["DO ZAPŁATY 1 299,00 zł"], region: "PL")
        tv.take(suggestion)
        XCTAssertNil(tv.purchasePrice)
        XCTAssertFalse(tv.priceFromReceipt)
        XCTAssertEqual(tv.valueSource, .none)
        XCTAssertEqual(Totals(items: [tv]).purchaseSum, 0)
        XCTAssertTrue(try XCTUnwrap(tv.foreignPriceText).hasSuffix("zł"))
        XCTAssertTrue(Export.facts(Portion(tv), receiptsAttached: true).contains { $0.contains("zł") && $0.contains(T("pdf.origin.foreign")) })
        XCTAssertTrue(Export.csv(sections: [Export.Section(title: "A", items: [tv])]).contains("zł"))
        // Ungeklärt übernommen: Es kommt kein Betrag an.
        let lamp = Item(name: "Lampe", category: .decor)
        suggestion.currency = .unknown
        lamp.take(suggestion)
        XCTAssertNil(lamp.purchasePrice)
        XCTAssertNil(lamp.foreignPrice)
    }

    // MARK: K1 bis K8

    func testPrivacyManifestNamesWhatTheAppUses() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let root = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let apis = try XCTUnwrap(root["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let files = try XCTUnwrap(apis.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryFileTimestamp" })
        XCTAssertEqual(files["NSPrivacyAccessedAPITypeReasons"] as? [String], ["C617.1"])
        let data = try XCTUnwrap(root["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let device = try XCTUnwrap(data.first { $0["NSPrivacyCollectedDataType"] as? String == "NSPrivacyCollectedDataTypeDeviceID" })
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
        XCTAssertEqual(device["NSPrivacyCollectedDataTypePurposes"] as? [String], ["NSPrivacyCollectedDataTypePurposeAppFunctionality"])
    }

    /// „Laut Beleg“ nur, wenn der Preis vom Beleg übernommen und danach nicht geändert wurde.
    func testPriceOriginIsHonest() {
        let sofa = Item(name: "Sofa", category: .furniture)
        sofa.purchasePrice = 900
        XCTAssertEqual(Export.priceOrigin(Portion(sofa)), T("pdf.origin.own"))
        sofa.setReceipt([Data([1])])
        XCTAssertEqual(Export.priceOrigin(Portion(sofa)), T("pdf.origin.own.receipt"))
        sofa.take(ReceiptReader.Suggestion(amount: 899))
        XCTAssertEqual(sofa.purchasePrice, 899)
        XCTAssertEqual(Export.priceOrigin(Portion(sofa)), T("pdf.origin.receipt"))
        let draft = AmountDraft()
        draft.fill(from: sofa)
        draft.price = "950"
        draft.commit(to: sofa)
        XCTAssertEqual(Export.priceOrigin(Portion(sofa)), T("pdf.origin.own.receipt"))
    }

    /// Alles auf den Stand der Sicherung: auch Raumfotos, Raumname, Summe, neue Felder; und die Vorschau sagt es vorher.
    func testRestoreCoversEverything() throws {
        let (area, sum) = (Household.area, Household.insured)
        defer {
            Household.area = area
            Household.insured = sum
        }
        let phone = ModelContext(try container())
        let living = Room(kind: .living, name: "Wohnzimmer")
        living.createdAt = Date(timeIntervalSince1970: 1_700_000_000)
        phone.insert(living)
        let tv = item("Fernseher", .electronics, in: living, phone)
        tv.setReceipt([Data([1]), Data([2])], isDocument: true)
        tv.foreignPrice = 1_299
        tv.foreignCurrency = "zł"
        tv.warrantyUntil = Date(timeIntervalSince1970: 1_800_000_000)
        tv.warrantySuggested = true
        for (index, byte) in [UInt8(7), 8].enumerated() {
            let photo = RoomPhoto(data: Data([byte]))
            photo.createdAt = Date(timeIntervalSince1970: 1_700_000_500 + Double(index) / 1_000)
            phone.insert(photo)
            photo.room = living
        }
        let file = try BackupFile.decode(BackupFile.make(rooms: [living], livingArea: 0, insuredSum: 45_000).encoded())

        let second = ModelContext(try container())
        let empty = Room(kind: .living)
        second.insert(empty)
        XCTAssertTrue(file.restore(into: second, existing: [empty]).saved)
        let rooms = try second.fetch(FetchDescriptor<Room>())
        let room = try XCTUnwrap(rooms.first)
        XCTAssertEqual(room.createdAt, living.createdAt, "Reihenfolge der Räume kommt mit")
        XCTAssertEqual(room.overviewPhotos, [Data([7]), Data([8])])
        XCTAssertEqual(try XCTUnwrap(room.orderedPhotos.first).createdAt.timeIntervalSince1970, 1_700_000_500, accuracy: 1)
        let copy = try XCTUnwrap(room.items.first)
        XCTAssertEqual(copy.receiptPages, [Data([1]), Data([2])])
        XCTAssertEqual(copy.foreignPriceText, tv.foreignPriceText)
        XCTAssertTrue(copy.warrantySuggested)
        XCTAssertTrue(file.preview(existing: rooms, insured: 45_000, claim: nil) == (0, 0, false))

        // Auf dem iPhone geändert, ohne eine Sache anzufassen.
        room.name = "Stube"
        for old in room.photos { second.delete(old) }
        room.photos = []
        let other = RoomPhoto(data: Data([9]))
        second.insert(other)
        other.room = room
        Household.insured = 60_000
        XCTAssertTrue(file.preview(existing: rooms, claim: nil).other)
        _ = file.restore(into: second, existing: rooms, overwriting: false)
        XCTAssertEqual(room.name, "Stube")
        XCTAssertEqual(Household.insured, 60_000)
        _ = file.restore(into: second, existing: rooms, overwriting: true)
        XCTAssertEqual(room.name, "Wohnzimmer")
        XCTAssertEqual(room.overviewPhotos, [Data([7]), Data([8])])
        XCTAssertEqual(Household.insured, 45_000)
    }

    /// Neues iPhone: Sicherung gleich auf der ersten Seite, danach sind Räume und Liste da und keine leeren Räume kommen dazu.
    func testRestoreOnTheWelcomePage() throws {
        let store = try defaults()
        let phone = ModelContext(try container())
        let office = Room(kind: .office, name: "Büro")
        phone.insert(office)
        _ = item("Laptop", .electronics, in: office, phone)
        let file = try BackupFile.decode(BackupFile.make(rooms: [office], livingArea: 0, insuredSum: 0).encoded())
        let second = ModelContext(try container())
        XCTAssertTrue(WelcomeView.restore(file, context: second, claim: ClaimBook(), defaults: store))
        RoomSetup.ensureRooms(context: second, kinds: [.living, .kitchen], defaults: store)
        XCTAssertEqual(RoomSetup.all(second).map(\.name), ["Büro"])
        XCTAssertEqual(RoomSetup.all(second).first?.items.map(\.name), ["Laptop"])
    }

    func testAutoBackupOnlyAfterChanges() {
        let now = Date.now
        XCTAssertTrue(AutoBackup.isDue(last: nil, change: nil, exists: false, now: now))
        XCTAssertTrue(AutoBackup.isDue(last: now, change: nil, exists: false, now: now))
        XCTAssertFalse(AutoBackup.isDue(last: now.addingTimeInterval(-60), change: now.addingTimeInterval(-120), exists: true, now: now))
        XCTAssertTrue(AutoBackup.isDue(last: now.addingTimeInterval(-60), change: now, exists: true, now: now))
        XCTAssertTrue(AutoBackup.isDue(last: now.addingTimeInterval(-90_000), change: nil, exists: true, now: now))
    }

    func testListUsesSmallPictures() throws {
        let large = try XCTUnwrap(picture(.blue, CGSize(width: 1_400, height: 900)).jpegData(compressionQuality: 0.8))
        let small = try XCTUnwrap(Thumbs.image(large))
        XCTAssertLessThanOrEqual(max(small.size.width, small.size.height), CGFloat(Thumbs.maxPixel))
        XCTAssertTrue(Thumbs.image(large) === small, "nur einmal verkleinert")
    }

    func testSuggestedWarrantyFollowsThePurchaseDate() throws {
        let calendar = Calendar.current
        let bought = try XCTUnwrap(calendar.date(from: DateComponents(year: 2025, month: 3, day: 14, hour: 12)))
        let tv = Item(name: "TV", category: .electronics)
        tv.warrantyUntil = Item.suggestedWarranty(from: .now)
        tv.warrantySuggested = true
        tv.setPurchaseDate(bought)
        XCTAssertEqual(calendar.dateComponents([.year, .month, .day], from: try XCTUnwrap(tv.warrantyUntil)), DateComponents(year: 2027, month: 3, day: 14))
        // Von Hand geändert: bleibt stehen.
        tv.warrantySuggested = false
        let own = try XCTUnwrap(calendar.date(from: DateComponents(year: 2030, month: 1, day: 1, hour: 12)))
        tv.warrantyUntil = own
        tv.setPurchaseDate(.now)
        XCTAssertEqual(tv.warrantyUntil, own)
    }

    /// Kein Wert ist leer, nicht 0; ein Kaufpreis steht nur in seiner eigenen Spalte.
    func testCSVLeavesUnknownValuesEmpty() {
        let blank = Item(name: "Bild", category: .decor)
        let bought = Item(name: "Lampe", category: .decor)
        bought.purchasePrice = 80
        let rows = Export.csv(sections: [Export.Section(title: "Flur", items: [blank, bought])]).components(separatedBy: "\r\n")
        let first = rows[1].components(separatedBy: ";")
        XCTAssertEqual(Array(first[7...9]), ["", "", ""])
        let second = rows[2].components(separatedBy: ";")
        XCTAssertEqual(Array(second[7...9]), [Euro.plain(80), "", ""])
    }
}
