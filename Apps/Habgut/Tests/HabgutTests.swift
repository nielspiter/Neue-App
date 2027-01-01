import XCTest
import SwiftData
import UIKit
import PhotoCore
@testable import Habgut

final class HabgutTests: XCTestCase {
    private func demo() throws -> InventoryAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoInventory", withExtension: "json"))
        return try JSONDecoder().decode(InventoryAnalysis.self, from: Data(contentsOf: url))
    }

    @MainActor
    private func container() throws -> ModelContainer {
        try ModelContainer(for: Room.self, Item.self, ItemPhoto.self, RoomPhoto.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    func testDemoDecodes() throws {
        let analysis = try demo()
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.room, .living)
        XCTAssertGreaterThanOrEqual(analysis.items.count, 5)
        // Bücher: 60 Stück zu 10–18 € = 600–1.080 €.
        let books = try XCTUnwrap(analysis.items.first { $0.kind == .booksMedia })
        XCTAssertEqual(books.range, ValueRange(low: 600, high: 1_080))
    }

    func testNotUsableWithoutItems() throws {
        var analysis = try demo()
        analysis.items = []
        XCTAssertFalse(analysis.isUsable)
        analysis = try demo()
        analysis.isHousehold = false
        XCTAssertFalse(analysis.isUsable)
    }

    /// Heutiger Wert: eigene Angabe vor KI-Schätzung vor Kaufpreis. Kaufpreis und Beleg bleiben getrennt sichtbar.
    func testValueSourceOrder() {
        let item = Item(name: "TV", category: .electronics)
        XCTAssertEqual(item.valueSource, .none)
        item.purchasePrice = 650
        XCTAssertEqual(item.valueSource, .purchase, "Nur Kaufpreis bekannt: zählt, aber als Kaufpreis gekennzeichnet")
        item.aiLow = 500; item.aiHigh = 800
        item.receipt = Data([1])
        XCTAssertEqual(item.valueSource, .estimated, "Kaufpreis und Beleg ersetzen den heutigen Wert nicht")
        XCTAssertEqual(item.unitRange, ValueRange(low: 500, high: 800))
        XCTAssertEqual(item.purchaseTotal, 650)
        item.ownNewValue = 700
        item.quantity = 2
        XCTAssertEqual(item.valueSource, .own)
        XCTAssertEqual(item.totalRange, ValueRange(low: 1_400, high: 1_400))
        XCTAssertEqual(item.purchaseTotal, 1_300)
    }

    /// Gesamtsumme bleibt eine Spanne, solange geschätzte Werte darin sind; Kaufpreise werden getrennt gezählt.
    func testTotalsSplitOwnEstimatedAndPurchases() {
        let a = Item(name: "Sofa", category: .furniture)
        a.aiLow = 900; a.aiHigh = 1_400
        a.purchasePrice = 1_100
        a.receipt = Data([1])
        let b = Item(name: "Laptop", category: .electronics)
        b.ownNewValue = 1_200
        let lamp = Item(name: "Lampe", category: .decor)
        lamp.purchasePrice = 80
        let ring = Item(name: "Ring", category: .jewelryWatches)
        ring.aiLow = 300; ring.aiHigh = 600
        let totals = Totals(items: [a, b, lamp, ring])
        XCTAssertEqual(totals.all, ValueRange(low: 2_480, high: 3_280))
        XCTAssertFalse(totals.all.isExact)
        XCTAssertEqual(totals.own, 1_200)
        XCTAssertEqual(totals.estimated, ValueRange(low: 1_200, high: 2_000))
        XCTAssertEqual(totals.purchaseOnly, 80)
        XCTAssertEqual(totals.purchaseSum, 1_180)
        XCTAssertEqual(totals.purchaseCount, 2)
        XCTAssertEqual(totals.valuables, ValueRange(low: 300, high: 600))
        XCTAssertEqual(totals.receiptCount, 1)
    }

    /// Messlatte Nr. 37, fester Testfall: Eine unsichere KI-Schätzung bleibt in Summe, Versicherung, Schadensliste,
    /// Tabelle und PDF offen; bestätigt der Nutzer den Wert, ist sie überall bestätigt, nimmt er ihn zurück, wieder offen.
    func testOpenEstimateStaysOpenEverywhere() {
        let tv = Item(name: "Fernseher", category: .electronics)
        tv.aiLow = 600; tv.aiHigh = 900; tv.aiConfidence = "low"
        let chair = Item(name: "Stuhl", category: .furniture)
        let lamp = Item(name: "Lampe", category: .decor)
        lamp.ownNewValue = 120
        let items = [tv, chair, lamp]
        let section = Export.Section(title: "Wohnzimmer", items: items)

        func assertOpen(_ open: Bool, line: UInt = #line) {
            let totals = Totals(items: items)
            let room = Totals(items: section.items)
            let check = SumComparison(totals: totals, insuredSum: 50_000)
            XCTAssertEqual(totals.isConfirmed, false, line: line) // der Stuhl hat noch keinen Wert
            XCTAssertEqual(totals.unsureCount, open ? 1 : 0, line: line)
            XCTAssertEqual(room.unsureCount, totals.unsureCount, line: line)
            XCTAssertEqual(check.totals.unsureCount, totals.unsureCount, line: line)
            XCTAssertEqual(totals.withoutValue, 1, line: line)
            XCTAssertNotNil(totals.openNote, line: line)
            XCTAssertEqual(tv.isValueConfirmed, !open, line: line)
            XCTAssertEqual(tv.isUnsureEstimate, open, line: line)
            let csv = Export.csv(sections: [section])
            let tvRow = csv.components(separatedBy: "\r\n").first { $0.contains("Fernseher") } ?? ""
            XCTAssertEqual(tvRow.contains(T("source.estimated.unsure")), open, line: line)
            XCTAssertEqual(tvRow.contains(T("source.own")), !open, line: line)
        }

        assertOpen(true)
        tv.ownNewValue = 750          // bestätigt
        assertOpen(false)
        XCTAssertEqual(Totals(items: items).own, 870)
        tv.ownNewValue = nil          // zurückgenommen: wieder offen
        assertOpen(true)
        XCTAssertEqual(Totals(items: items).estimated, ValueRange(low: 600, high: 900))

        chair.ownNewValue = 80
        tv.ownNewValue = 750
        XCTAssertTrue(Totals(items: items).isConfirmed)
        XCTAssertNil(Totals(items: items).openNote)

        // Wertsache nur auf KI-Hinweis bleibt als Hinweis markiert, Schmuck ist bestätigt.
        let silver = Item(name: "Silberbesteck", category: .kitchenware)
        silver.aiValuable = true; silver.aiLow = 400; silver.aiHigh = 700; silver.aiConfidence = "high"
        let ring = Item(name: "Ring", category: .jewelryWatches)
        XCTAssertTrue(silver.isValuableByHintOnly)
        XCTAssertFalse(ring.isValuableByHintOnly)
        XCTAssertEqual(Totals(items: [silver, ring]).valuableHints, 1)
        XCTAssertFalse(silver.isUnsureEstimate)
    }

    /// Messlatte Nr. 38: Summen mit Schätzanteil gerundet und mit „etwa“, genau nur bei eigener Angabe und Kaufpreis;
    /// aus dem Foto gezählte Mengen sind „etwa“, bis der Nutzer sie bestätigt.
    func testNoFalsePrecision() throws {
        XCTAssertEqual(ValueRange(low: 4_719, high: 7_459).rounded, ValueRange(low: 4_700, high: 7_500))
        XCTAssertEqual(ValueRange(low: 63, high: 87).rounded, ValueRange(low: 65, high: 85))
        XCTAssertEqual(ValueRange(low: 444, high: 676).rounded, ValueRange(low: 440, high: 680))
        let approx = ValueRange(low: 4_719, high: 7_459).text
        XCTAssertTrue(approx.hasPrefix(T("approx.label")), approx)
        XCTAssertFalse(approx.contains("4.719") || approx.contains("4,719"), approx)
        XCTAssertEqual(ValueRange(low: 1_199, high: 1_199).text, Euro.euro(1_199), "Eigene Angabe bleibt genau")

        let laptop = Item(name: "Laptop", category: .electronics)
        laptop.ownNewValue = 1_199
        let sofa = Item(name: "Sofa", category: .furniture)
        sofa.aiLow = 913; sofa.aiHigh = 1_377; sofa.aiConfidence = "high"
        XCTAssertFalse(Totals(items: [laptop]).isApproximate)
        XCTAssertEqual(Totals(items: [laptop]).allText, Euro.euro(1_199))
        let mixed = Totals(items: [laptop, sofa])
        XCTAssertTrue(mixed.isApproximate)
        XCTAssertTrue(mixed.allText.hasPrefix(T("approx.label")), mixed.allText)
        XCTAssertFalse(mixed.allText.contains(Euro.number(2_112)), mixed.allText)
        XCTAssertEqual(laptop.valueText, Euro.euro(1_199))
        XCTAssertTrue(sofa.valueText.hasPrefix(T("approx.label")))

        // „60 × Bücher“ aus dem Foto: etwa, im PDF und in der Tabelle geschätzt, bis bestätigt.
        let sample = try demo()
        let detected = try XCTUnwrap(sample.items.first { $0.quantity == 60 })
        let books = Item(detected: detected, photo: nil)
        XCTAssertTrue(books.isCountEstimated)
        XCTAssertTrue(books.titleWithCount("Bücher").hasPrefix(T("approx.label")))
        XCTAssertTrue(Totals(items: [books]).openNote != nil)
        let section = Export.Section(title: "Wohnzimmer", items: [books])
        XCTAssertTrue(Export.csv(sections: [section]).contains(T("qty.about.cell", "60")))
        books.quantityConfirmed = true
        XCTAssertEqual(books.titleWithCount("Bücher"), "60 × Bücher")
        XCTAssertFalse(Export.csv(sections: [section]).contains(T("qty.about.cell", "60")))
        let single = Item(detected: try XCTUnwrap(sample.items.first { $0.quantity == 1 }), photo: nil)
        XCTAssertFalse(single.isCountEstimated)
        // Die geschätzte Anzahl übersteht die Sicherung.
        books.quantityConfirmed = false
        let record = BackupFile.ItemRecord(books)
        let copy = Item(name: "", category: .other)
        record.apply(to: copy)
        XCTAssertTrue(copy.isCountEstimated)
    }

    /// Eine Raumsumme ist genau die Summe der Werte, die in den Zeilen darunter stehen: oben und unten, nie einseitig gerundet.
    func testRoomSumMatchesTheRowsBelow() throws {
        let items = try demo().items.map { Item(detected: $0, photo: nil) }
        let low = items.reduce(0.0) { $0 + $1.shownRange.low }
        let high = items.reduce(0.0) { $0 + $1.shownRange.high }
        let totals = Totals(items: items)
        XCTAssertEqual(totals.all, ValueRange(low: low, high: high))
        XCTAssertEqual(totals.all, ValueRange(low: 2_540, high: 4_360))
        XCTAssertTrue(totals.sumText.contains(Euro.number(2_540)), totals.sumText)
        XCTAssertTrue(totals.sumText.contains(Euro.number(4_360)), totals.sumText)
        XCTAssertTrue(totals.headline.contains(Euro.number(4_360)), totals.headline)
        for item in items {
            XCTAssertTrue(item.valueLine.contains(Euro.number(item.shownRange.high)), item.valueLine)
        }
        // Mit „etwa“ davor: beide Grenzen auf den nächsten Zehner, auch nach oben.
        XCTAssertEqual(ValueRange(low: 2_109, high: 2_576).nearestTen, ValueRange(low: 2_110, high: 2_580))
        // Ohne Schätzung bleibt alles genau.
        let laptop = Item(name: "Laptop", category: .electronics)
        laptop.ownNewValue = 1_199
        XCTAssertEqual(Totals(items: [laptop]).headline, Euro.euro(1_199))
        XCTAssertEqual(Totals(items: [laptop]).sumText, Euro.euro(1_199))
    }

    /// Zwei Sachen zu 12,50 € ergeben 25 €: Genaue Beträge zeigen ihre Cent, sonst stünde „12 €“ und „12 €“ über „25 €“.
    func testExactCentsAddUp() {
        func item(_ value: Double) -> Item {
            let item = Item(name: "Lampe", category: .decor)
            item.ownNewValue = value
            return item
        }
        XCTAssertEqual(item(12.5).valueText, Euro.exact(12.5))
        XCTAssertNotEqual(item(12.5).valueText, Euro.euro(12.5))
        XCTAssertEqual(Totals(items: [item(12.5), item(12.5)]).allText, Euro.euro(25))
        let odd = Totals(items: [item(12.5), item(99.99)])
        for text in [odd.allText, odd.headline, odd.sumText] { XCTAssertEqual(text, Euro.exact(112.49)) }
    }

    /// Das Modell zeigt die Farben des Beispielfotos, in jeder Sprache: blauer Teppich, weißer Lampenschirm, weiße Regale.
    func testDemoRoomLooksLikeItsPhoto() throws {
        let wanted: [(Int, PieceColor)] = [(1, .grey), (3, .white), (5, .wood), (6, .white), (7, .blue)]
        let sample = try demo()
        for code in AppLang.codes {
            let bundle = AppLang.bundle(for: code)
            for (number, color) in wanted {
                let name = bundle.localizedString(forKey: "demo.item.\(number)", value: nil, table: nil)
                let kind = try XCTUnwrap(sample.items[number - 1].shape.flatMap(Furniture.init(rawValue:)))
                XCTAssertEqual(PieceColor.of(name, kind: kind), color, "\(code): \(name)")
            }
        }
    }

    /// Ein Bildausschnitt liegt eng um die Sache und wird nie größer gerechnet als im Foto.
    func testCropStaysTightAndSharp() throws {
        let size = CGSize(width: 1_000, height: 800)
        let books = Photo.cropRect(size: size, spotX: 500, spotY: 500, share: Furniture.books.photoShare)
        let shelf = Photo.cropRect(size: size, spotX: 500, spotY: 500, share: Furniture.shelf.photoShare)
        XCTAssertLessThan(books.width, shelf.width)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let photo = UIGraphicsImageRenderer(size: size, format: format).image { $0.fill(CGRect(origin: .zero, size: size)) }
        let data = try XCTUnwrap(Photo.crop(photo, spotX: 500, spotY: 500, share: Furniture.books.photoShare))
        let cut = try XCTUnwrap(UIImage(data: data))
        XCTAssertLessThanOrEqual(cut.size.width, books.width + 0.5)
        // Quer bleibt die Sache in der Mitte und der Ausschnitt im Bild.
        let wide = Photo.wideRect(size: size, spotX: 300, spotY: 500, share: Furniture.books.photoShare)
        XCTAssertGreaterThan(wide.width, wide.height)
        XCTAssertEqual(wide.midX, 300, accuracy: 0.5)
        XCTAssertTrue(CGRect(origin: .zero, size: size).contains(wide))
    }

    /// Messlatte Nr. 37, Muster Wiederwert: Nach dem Foto ist nur „sicher erkannt“ angehakt.
    /// „Recht sicher“ und „unsicher“ kommen nie ungefragt in die Liste und zählen bis dahin in keine Summe.
    func testBulkConfirmNeverTakesUnsureItemsIntoList() throws {
        let sample = try demo()
        let initial = ResultSelection.initial(sample.items)
        XCTAssertFalse(initial.isEmpty)
        for index in sample.items.indices {
            XCTAssertEqual(initial.contains(index), sample.items[index].level == .high, sample.items[index].name)
        }
        XCTAssertTrue(sample.items.contains { $0.level != .high }, "Beispiel braucht auch unsichere Vorschläge")
        let unsure = ResultSelection.initial([
            DetectedItem(name: "Bild", category: "art_collectibles", brandModel: "", quantity: 1, condition: "good",
                         newValueLow: 100, newValueHigh: 900, confidence: "low", reason: "", valuable: true, serialHint: ""),
            DetectedItem(name: "Sessel", category: "furniture", brandModel: "", quantity: 1, condition: "good",
                         newValueLow: 200, newValueHigh: 400, confidence: "medium", reason: "", valuable: false, serialHint: "")
        ])
        XCTAssertTrue(unsure.isEmpty)
    }

    /// Der Knopf sagt genau, was übernommen wird.
    func testSaveButtonSaysWhatItDoes() {
        XCTAssertEqual(ResultSelection.saveTitle(selected: 0, of: 7), T("result.save.none"))
        XCTAssertEqual(ResultSelection.saveTitle(selected: 7, of: 7), T("result.save.all", 7))
        let some = ResultSelection.saveTitle(selected: 3, of: 7)
        XCTAssertTrue(some.contains("3") && some.contains("7"), some)
        XCTAssertNotEqual(some, T("result.save.all", 7))
    }

    /// Das Beispiel spricht die Sprache der App; Zahlen, Orte und Formen bleiben dieselben.
    func testDemoFollowsTheLanguage() throws {
        let raw = try demo()
        let shown = try XCTUnwrap(DemoInventory.analysis())
        XCTAssertEqual(shown.items.map(\.range), raw.items.map(\.range))
        XCTAssertEqual(shown.items.map(\.shape), raw.items.map(\.shape))
        XCTAssertFalse(shown.items.contains { $0.name.hasPrefix("demo.") || $0.reason.hasPrefix("demo.") })
        let sent = try JSONDecoder().decode(InventoryAnalysis.self, from: try XCTUnwrap(DemoInventory.data()))
        XCTAssertEqual(sent, shown)
        for (index, item) in raw.items.enumerated() {
            XCTAssertEqual(AppLang.bundle(for: "de").localizedString(forKey: "demo.item.\(index + 1)", value: nil, table: nil), item.name)
        }
        XCTAssertEqual(AppRecipe.example?.count, raw.items.count)
    }

    /// Die Begrüßung kommt genau einmal und nie mitten in der App.
    func testWelcomeOnlyOnce() {
        XCTAssertTrue(WelcomeView.isDue(stage: 0, seen: false))
        XCTAssertFalse(WelcomeView.isDue(stage: 0, seen: true))
        XCTAssertFalse(WelcomeView.isDue(stage: 2, seen: false))
    }

    /// Ein Jahresabo mit Gratis-Tagen nennt Betrag und Tag der ersten Abbuchung, ohne Gratis-Tage den Betrag ab heute.
    func testPaywallTermsNamePriceAndDay() throws {
        let now = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 25, hour: 12)))
        let trial = HabgutPaywall.Offer(id: "y", yearly: true, price: "35,99 €", perMonth: "3,00 €", trialDays: 7)
        let day = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: 7, to: now)).longText.replacingOccurrences(of: " ", with: "\u{00A0}")
        XCTAssertTrue(trial.terms(now: now).contains("35,99 €"))
        XCTAssertTrue(trial.renewalLine.contains("35,99 €"), "Betrag und Verlängerung stehen fest am Knopf")
        XCTAssertNotEqual(trial.renewalLine, T("paywall.renewsLine"))
        XCTAssertTrue(trial.terms(now: now).contains(day), trial.terms(now: now))
        let plain = HabgutPaywall.Offer(id: "m", yearly: false, price: "4,99 €", perMonth: nil, trialDays: 0)
        XCTAssertEqual(plain.terms(now: now), T("paywall.plain.month", "4,99 €"))
    }

    /// ZIP mit Fotos und Belegen: lesbarer Aufbau, ein Eintrag je Datei, Prüfsumme stimmt.
    func testPhotoArchive() {
        XCTAssertEqual(ZipArchive.crc32(Data("123456789".utf8)), 0xCBF43926)
        let sofa = Item(name: "Sofa/grau", category: .furniture)
        sofa.photo = Data([1, 2, 3])
        sofa.receipt = Data([4, 5])
        let lamp = Item(name: "Lampe", category: .decor)
        lamp.photo = Data([6])
        let data = Export.photoArchive(sections: [Export.Section(title: "Wohnzimmer", items: [sofa, lamp])])
        // Anfang: Eintrag, Ende: Inhaltsverzeichnis mit 4 Dateien (2 Fotos, 1 Beleg, Tabelle).
        XCTAssertEqual(Array(data.prefix(4)), [0x50, 0x4B, 0x03, 0x04])
        let end = data.suffix(22)
        XCTAssertEqual(Array(end.prefix(4)), [0x50, 0x4B, 0x05, 0x06])
        let entries = Int(end[end.startIndex + 10]) | Int(end[end.startIndex + 11]) << 8
        XCTAssertEqual(entries, 4)
        let text = String(decoding: data, as: UTF8.self)
        XCTAssertTrue(text.contains("Wohnzimmer/01 Sofa-grau.jpg"))
    }

    func testValuablesRule() {
        XCTAssertTrue(Valuables.isValuable(category: .artCollectibles, flaggedByAI: false, unitHigh: 50))
        XCTAssertTrue(Valuables.isValuable(category: .kitchenware, flaggedByAI: true, unitHigh: 400))
        // Teure Möbel und Technik sind keine Wertsachen im Sinne der Versicherung.
        XCTAssertFalse(Valuables.isValuable(category: .electronics, flaggedByAI: false, unitHigh: 1_500))
        XCTAssertFalse(Valuables.isValuable(category: .furniture, flaggedByAI: true, unitHigh: 2_000))
    }

    /// Liste neben der Summe, ohne Urteil.
    func testSumComparison() {
        var totals = Totals()
        totals.all = ValueRange(low: 40_000, high: 52_000)
        totals.valuables = ValueRange(low: 8_000, high: 11_000)
        let unknown = SumComparison(totals: totals, insuredSum: 0)
        XCTAssertFalse(unknown.isAvailable)
        XCTAssertEqual(unknown.coverage, 0)
        let known = SumComparison(totals: totals, insuredSum: 65_000)
        XCTAssertTrue(known.isAvailable)
        XCTAssertEqual(known.coverage, 0.8, accuracy: 0.0001)
        XCTAssertEqual(known.valuablesShare, 11_000 / 65_000, accuracy: 0.0001)
    }

    func testPriceParsing() {
        XCTAssertEqual(Amount.parse("1.299"), 1_299)
        XCTAssertEqual(Amount.parse("1.299,50"), 1_299.5)
        XCTAssertEqual(Amount.parse("12.5"), 12.5)
        XCTAssertEqual(Amount.parse("849 €"), 849)
        XCTAssertNil(Amount.parse(""))
        XCTAssertNil(Amount.parse("0"))
    }

    func testCSVEscapesAndDefusesFormulas() {
        XCTAssertEqual(Export.cell("Sofa"), "Sofa")
        XCTAssertEqual(Export.cell("Regal; weiß"), "\"Regal; weiß\"")
        XCTAssertEqual(Export.cell("Er sagte \"neu\""), "\"Er sagte \"\"neu\"\"\"")
        XCTAssertEqual(Export.cell("=HYPERLINK(1)"), "\"'=HYPERLINK(1)\"")
    }

    @MainActor
    func testNextStepOrder() throws {
        let context = ModelContext(try container())
        let living = Room(kind: .living)
        let kitchen = Room(kind: .kitchen)
        kitchen.createdAt = living.createdAt.addingTimeInterval(1)
        context.insert(living)
        context.insert(kitchen)
        XCTAssertEqual(NextStep.compute(rooms: [living, kitchen], lastBackup: nil, insuredSum: 0), .scanRoom(living.id, living.name))

        let tv = Item(name: "TV", category: .electronics)
        tv.aiLow = 500; tv.aiHigh = 800
        context.insert(tv); tv.room = living
        let pot = Item(name: "Topf", category: .kitchenware)
        pot.aiLow = 20; pot.aiHigh = 40
        context.insert(pot); pot.room = kitchen
        // Nach dem ersten Raum: erst sichern.
        XCTAssertEqual(NextStep.compute(rooms: [living, kitchen], lastBackup: nil, insuredSum: 0), .backup)
        XCTAssertEqual(NextStep.compute(rooms: [living, kitchen], lastBackup: .now, insuredSum: 0), .addReceipts(["TV"]))

        tv.receipt = Data([1]); tv.purchasePrice = 600
        let old = Date.now.addingTimeInterval(-40 * 86_400)
        XCTAssertEqual(NextStep.compute(rooms: [living, kitchen], lastBackup: old, insuredSum: 0), .backup)
        XCTAssertEqual(NextStep.compute(rooms: [living, kitchen], lastBackup: .now, insuredSum: 0), .check)
        XCTAssertEqual(NextStep.compute(rooms: [living, kitchen], lastBackup: .now, insuredSum: 40_000), .done)
    }

    /// Beweis für den Kernnutzen: Die berichtigte Liste samt Fotos und Belegen wird als Datei gesichert und auf
    /// einem zweiten Gerät (eigener, leerer Speicher) vollständig wieder geöffnet, Feld für Feld gleich.
    @MainActor
    func testCorrectedListOpensCompletelyOnSecondDevice() throws {
        // Gerät 1: zwei Räume, KI-Eintrag berichtigt, Eintrag von Hand, Beleg und Foto.
        let phone = ModelContext(try container())
        let living = Room(kind: .living, name: "Wohnzimmer")
        let office = Room(kind: .office, name: "Arbeitszimmer oben")
        phone.insert(living); phone.insert(office)
        let detected = DetectedItem(name: "Sofa", category: "furniture", brandModel: "", quantity: 1, condition: "good",
                                    newValueLow: 900, newValueHigh: 1_400, confidence: "medium", reason: "Stoffsofa",
                                    valuable: false, serialHint: "")
        let sofa = Item(detected: detected, photo: Data(repeating: 7, count: 2_048))
        sofa.name = "Ecksofa, grau"          // berichtigt
        sofa.brandModel = "Modell Nordby"    // ergänzt
        sofa.ownNewValue = 1_250             // eigener heutiger Neuwert
        sofa.purchasePrice = 1_100
        sofa.purchaseDate = Date(timeIntervalSince1970: 1_650_000_000)
        sofa.receipt = Data(repeating: 9, count: 4_096)
        sofa.note = "Bezug 2024 erneuert"
        phone.insert(sofa); sofa.room = living
        for (index, byte) in [UInt8(3), 4].enumerated() {
            let extra = ItemPhoto(data: Data(repeating: byte, count: 512))
            extra.createdAt = sofa.createdAt.addingTimeInterval(Double(index + 1))
            phone.insert(extra); extra.item = sofa
        }
        let laptop = Item(name: "Laptop", category: .electronics)
        laptop.serial = "ABC123"
        laptop.quantity = 2
        laptop.conditionRaw = ItemCondition.asNew.rawValue
        laptop.purchasePrice = 1_249
        laptop.warrantyUntil = Date(timeIntervalSince1970: 1_800_000_000)
        laptop.receipt = Data([1, 2, 3])
        phone.insert(laptop); laptop.room = office
        try phone.save()

        // Sichern: Datei wirklich auf die Platte schreiben und wieder lesen.
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("habgut-test.\(BackupFile.fileExtension)")
        try BackupFile.make(rooms: [living, office], livingArea: 0, insuredSum: 45_000).encoded().write(to: url)
        let file = try BackupFile.decode(Data(contentsOf: url))

        // Gerät 2: leerer Speicher.
        let second = ModelContext(try container())
        let result = file.restore(into: second, existing: [])
        XCTAssertEqual(result.added, 2)
        XCTAssertEqual(result.updated, 0)
        let rooms = try second.fetch(FetchDescriptor<Room>(sortBy: [SortDescriptor(\.createdAt)]))
        XCTAssertEqual(rooms.map(\.name).sorted(), ["Arbeitszimmer oben", "Wohnzimmer"])

        // Vollständig: Jeder Raum und jeder Eintrag ist Feld für Feld gleich (inkl. Foto- und Beleg-Bytes).
        let reopened = BackupFile.make(rooms: rooms, livingArea: 0, insuredSum: 45_000)
        func byID(_ f: BackupFile) -> [UUID: BackupFile.RoomRecord] { Dictionary(uniqueKeysWithValues: f.rooms.map { ($0.id, $0) }) }
        XCTAssertEqual(byID(reopened), byID(file))
        let restoredSofa = try XCTUnwrap(rooms.flatMap(\.items).first { $0.id == sofa.id })
        XCTAssertEqual(restoredSofa.name, "Ecksofa, grau")
        XCTAssertEqual(restoredSofa.valueSource, .own)
        XCTAssertEqual(restoredSofa.purchaseTotal, 1_100)
        XCTAssertEqual(restoredSofa.receipt?.count, 4_096)
        XCTAssertEqual(restoredSofa.photo?.count, 2_048)
        XCTAssertEqual(restoredSofa.morePhotos, [Data(repeating: 3, count: 512), Data(repeating: 4, count: 512)])
        XCTAssertEqual(Totals(items: rooms.flatMap(\.items)), Totals(items: [sofa, laptop]))

        // Zweites Einlesen legt nichts doppelt an; eine spätere Berichtigung kommt an.
        XCTAssertEqual(file.restore(into: second, existing: rooms).added, 0)
        sofa.note = "Bezug 2025 erneuert"
        let corrected = try BackupFile.decode(BackupFile.make(rooms: [living, office], livingArea: 0, insuredSum: 45_000).encoded())
        let again = corrected.restore(into: second, existing: rooms)
        XCTAssertEqual(again.added, 0)
        XCTAssertEqual(again.updated, 1)
        XCTAssertEqual(try second.fetch(FetchDescriptor<Item>()).count, 2)
        XCTAssertEqual(restoredSofa.note, "Bezug 2025 erneuert")

        // Neuere Fassung wird abgewiesen statt halb gelesen.
        var newer = file
        newer.version = BackupFile.currentVersion + 1
        XCTAssertThrowsError(try BackupFile.decode(try newer.encoded()))
    }

    /// Eine Datei, die sich gar nicht öffnen lässt (etwa noch in iCloud), heißt nicht „beschädigt“.
    func testUnopenedBackupIsNotCalledDamaged() {
        let gone = FileManager.default.temporaryDirectory.appendingPathComponent("gibt-es-nicht-\(UUID().uuidString)")
        XCTAssertThrowsError(try BackupFile.open(gone)) { XCTAssertEqual(BackupFile.message(for: $0), T("file.unopened")) }
        XCTAssertEqual(BackupFile.message(for: BackupFile.Failure.unreadable), T("export.restore.failed"))
        XCTAssertEqual(BackupFile.message(for: BackupFile.Failure.newerVersion), T("export.restore.newer"))
    }

    /// Fotos, die sich nicht laden ließen, werden genannt; sind alle da, kommt kein Hinweis.
    func testMissingPhotosAreReported() {
        XCTAssertNil(ItemEditView.loadNote(missing: 0, of: 3))
        XCTAssertEqual(ItemEditView.loadNote(missing: 1, of: 1), T("photo.load.failed"))
        XCTAssertEqual(ItemEditView.loadNote(missing: 2, of: 5), T("photos.load.failed", "2", "5"))
    }

    /// Format der Sicherung bleibt lesbar: eine fest gespeicherte Fassung 1 muss sich immer einlesen lassen.
    func testBackupVersionOneStaysReadable() throws {
        let json = """
        {"createdAt":"2026-11-28T10:00:00Z","insuredSum":45000,"livingArea":78,"rooms":[{"createdAt":"2026-11-28T10:00:00Z","id":"6F1D3C2A-0000-4000-8000-000000000001","items":[{"aiConfidence":"medium","aiHigh":1400,"aiLow":900,"aiReason":"","aiValuable":false,"brandModel":"","category":"furniture","condition":"good","createdAt":"2026-11-28T10:00:00Z","id":"6F1D3C2A-0000-4000-8000-000000000002","name":"Sofa","note":"","quantity":1,"serial":"","serialHint":""}],"kind":"living","name":"Wohnzimmer"}],"version":1}
        """
        let file = try BackupFile.decode(Data(json.utf8))
        XCTAssertEqual(file.rooms.first?.items.first?.name, "Sofa")
        XCTAssertEqual(file.rooms.first?.items.first?.aiHigh, 1_400)
    }

    func testReceiptParsing() {
        let calendar = Calendar(identifier: .gregorian)
        let now = calendar.date(from: DateComponents(year: 2026, month: 11, day: 28))!
        let lines = ["Elektromarkt GmbH", "Datum: 14.03.2025 10:12", "Fernseher 55\" 649,00", "Kabel 19,99", "SUMME EUR 668,99", "Gegeben 700,00"]
        let suggestion = ReceiptReader.parse(lines: lines, now: now)
        XCTAssertEqual(suggestion.amount, 668.99)
        XCTAssertEqual(suggestion.date, calendar.date(from: DateComponents(year: 2025, month: 3, day: 14)))
        // Ohne Summen-Zeile: größter Betrag; Datum in der Zukunft wird ignoriert.
        let other = ReceiptReader.parse(lines: ["31.12.2030", "Lampe 1.249,00", "MwSt 199,42"], now: now)
        XCTAssertEqual(other.amount, 1_249)
        XCTAssertNil(other.date)
        XCTAssertTrue(ReceiptReader.parse(lines: ["Danke für Ihren Einkauf"], now: now).isEmpty)
        XCTAssertEqual(suggestion.merchant, "Elektromarkt GmbH")
        XCTAssertNil(other.merchant)
        XCTAssertNil(ReceiptReader.merchant(in: ["RECHNUNG", "Filiale 0815", "12345 Berlin"]))
    }

    /// Bericht einstellbar: nach Raum, Warengruppe oder Wert; mit großen und allen Fotos.
    @MainActor
    func testReportGrouping() throws {
        let context = ModelContext(try container())
        let living = Room(kind: .living, name: "Wohnzimmer")
        let office = Room(kind: .office, name: "Büro")
        context.insert(living); context.insert(office)
        let sofa = Item(name: "Sofa", category: .furniture); sofa.ownNewValue = 1_000
        let desk = Item(name: "Tisch", category: .furniture); desk.ownNewValue = 300
        let tv = Item(name: "TV", category: .electronics); tv.ownNewValue = 700
        context.insert(sofa); sofa.room = living
        context.insert(tv); tv.room = living
        context.insert(desk); desk.room = office
        XCTAssertEqual(Export.sections(rooms: [living, office], grouping: .room).map(\.title), ["Wohnzimmer", "Büro"])
        let byCategory = Export.sections(rooms: [living, office], grouping: .category)
        XCTAssertEqual(byCategory.map { $0.items.count }, [2, 1])
        XCTAssertEqual(byCategory.first?.title, ItemCategory.furniture.title)
        let byValue = Export.sections(rooms: [living, office], grouping: .value)
        XCTAssertEqual(byValue.first?.items.map(\.name), ["Sofa", "TV", "Tisch"])
        var options = Export.Options()
        options.largePhotos = true; options.allPhotos = true; options.receipts = false
        let data = Export.pdfData(kind: .inventory, sections: byValue, check: nil, options: options)
        XCTAssertEqual(String(data: data.prefix(4), encoding: .ascii), "%PDF")
    }

    func testPDFIsCreated() {
        let data = Export.pdfData(kind: .claim(date: .now), sections: [], check: nil)
        XCTAssertGreaterThan(data.count, 500)
        XCTAssertEqual(String(data: data.prefix(4), encoding: .ascii), "%PDF")
    }

    /// Suche über Name, Marke, Seriennummer, Notiz und Raum; Filter wie "ohne Beleg" und "Wertsachen".
    @MainActor
    func testSearchAndFilters() throws {
        let context = ModelContext(try container())
        let office = Room(kind: .office, name: "Arbeitszimmer")
        context.insert(office)
        let laptop = Item(name: "Laptop", category: .electronics)
        laptop.brandModel = "ThinkBook 14"; laptop.serial = "SN-77"; laptop.ownNewValue = 900
        laptop.receipt = Data([1])
        let ring = Item(name: "Ring", category: .jewelryWatches)
        ring.aiLow = 300; ring.aiHigh = 600
        let lamp = Item(name: "Lampe", category: .decor)
        lamp.note = "Geschenk von Oma"
        for item in [laptop, ring, lamp] { context.insert(item); item.room = office }
        let all = [laptop, ring, lamp]
        XCTAssertEqual(ItemSearch.results(all, query: "thinkbook", filter: .all), [laptop])
        XCTAssertEqual(ItemSearch.results(all, query: "sn-77", filter: .all), [laptop])
        XCTAssertEqual(ItemSearch.results(all, query: "oma", filter: .all), [lamp])
        XCTAssertEqual(ItemSearch.results(all, query: "arbeitszimmer laptop", filter: .all), [laptop])
        XCTAssertEqual(ItemSearch.results(all, query: "", filter: .noReceipt), [ring, lamp])
        XCTAssertEqual(ItemSearch.results(all, query: "", filter: .valuables), [ring])
        XCTAssertEqual(ItemSearch.results(all, query: "", filter: .noValue), [lamp])
        XCTAssertTrue(ItemSearch.results(all, query: "sofa", filter: .all).isEmpty)
    }

    /// Garantie: Erinnerung 30 Tage vorher um 18 Uhr, Liste der bald endenden Garantien.
    func testWarranty() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let now = calendar.date(from: DateComponents(year: 2026, month: 11, day: 28, hour: 12))!
        let until = calendar.date(from: DateComponents(year: 2027, month: 1, day: 15))!
        XCTAssertEqual(WarrantyReminder.remindDate(until: until, now: now, calendar: calendar),
                       calendar.date(from: DateComponents(year: 2026, month: 12, day: 16, hour: 18)))
        let soon = calendar.date(from: DateComponents(year: 2026, month: 12, day: 10))!
        XCTAssertNil(WarrantyReminder.remindDate(until: soon, now: now, calendar: calendar), "Erinnerung läge in der Vergangenheit")

        let a = Item(name: "Kaffeemaschine", category: .appliance); a.warrantyUntil = soon
        let b = Item(name: "TV", category: .electronics); b.warrantyUntil = until
        let c = Item(name: "Alt", category: .electronics); c.warrantyUntil = calendar.date(byAdding: .day, value: -1, to: now)
        XCTAssertEqual(WarrantyReminder.endingSoon([b, c, a], within: 60, now: now, calendar: calendar), [a, b])
        XCTAssertEqual(WarrantyReminder.endingSoon([b, c, a], within: 20, now: now, calendar: calendar), [a])
        XCTAssertTrue(ItemFilter.warranty.matches(b, now: now))
        XCTAssertFalse(ItemFilter.warranty.matches(c, now: now))
    }

    func testCategoryBreakdown() {
        let sofa = Item(name: "Sofa", category: .furniture); sofa.ownNewValue = 1_000
        let shelf = Item(name: "Regal", category: .furniture); shelf.ownNewValue = 200
        let tv = Item(name: "TV", category: .electronics); tv.aiLow = 500; tv.aiHigh = 800
        let empty = Item(name: "Kiste", category: .other)
        let groups = CategoryBreakdown.make([sofa, shelf, tv, empty])
        XCTAssertEqual(groups.map(\.category), [.furniture, .electronics])
        XCTAssertEqual(groups.first?.range, ValueRange(low: 1_200, high: 1_200))
        XCTAssertEqual(groups.first?.share ?? 0, 1_200.0 / 2_000.0, accuracy: 0.0001)
    }

    private func temporaryDefaults(_ name: String = #function) throws -> UserDefaults {
        let suite = "habgut.test.\(name)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    // MARK: Beträge

    /// Die Versicherungssumme kommt so zurück, wie jede Sprache sie anzeigt (früher wurden aus 45,000 € nur 45 €).
    func testAmountsInEveryLanguage() {
        XCTAssertEqual(Amount.parse("45,000"), 45_000)
        XCTAssertEqual(Amount.parse("45.000"), 45_000)
        XCTAssertEqual(Amount.parse("45 000"), 45_000)
        XCTAssertEqual(Amount.parse("45\u{202F}000 €"), 45_000)
        XCTAssertEqual(Amount.parse("1'299.90"), 1_299.9)
        XCTAssertEqual(Amount.parse("1,299.50"), 1_299.5)
        XCTAssertEqual(Amount.parse("1.234.567"), 1_234_567)
        XCTAssertEqual(Amount.parse("0,5"), 0.5)
        XCTAssertNil(Amount.parse("abc"))
        for code in ["de", "en_GB", "fr", "es", "it", "pt", "nl", "pl"] {
            let shown = 45_000.0.formatted(.number.precision(.fractionLength(0)).locale(Locale(identifier: code)))
            XCTAssertEqual(Amount.parse(shown), 45_000, code)
        }
    }

    // MARK: Beleg lesen

    func testReceiptJoinsPiecesOnOneLine() {
        let pieces = [
            ReceiptReader.Piece(text: "668,99", x: 0.8, midY: 0.301, height: 0.02),
            ReceiptReader.Piece(text: "Fernseher", x: 0.1, midY: 0.5, height: 0.02),
            ReceiptReader.Piece(text: "Summe", x: 0.1, midY: 0.3, height: 0.02),
            ReceiptReader.Piece(text: "649,00", x: 0.8, midY: 0.5, height: 0.02)
        ]
        XCTAssertEqual(ReceiptReader.rows(pieces), ["Fernseher 649,00", "Summe 668,99"])
    }

    func testReceiptInOtherLanguagesAndWithoutTraps() {
        XCTAssertEqual(ReceiptReader.amount(in: ["TV 1,299.00", "Subtotal 1,299.00", "Total 1,299.00", "Cash 1,300.00", "Change 1.00"]), 1_299)
        XCTAssertEqual(ReceiptReader.amount(in: ["Canapé 1 299,00", "TVA 216,50", "TOTAL TTC 1 299,00"]), 1_299)
        XCTAssertEqual(ReceiptReader.amount(in: ["Sofa 899,00", "PTU 168,10", "DO ZAPŁATY 899,00", "Gotówka 1000,00", "Reszta 101,00"]), 899)
        XCTAssertEqual(ReceiptReader.amount(in: ["Zwischensumme 700,00", "Summe 649,00", "Gegeben 700,00", "Rückgeld 51,00"]), 649)
        XCTAssertNil(ReceiptReader.amount(in: ["Kunden-Nr. 4711", "14.03.2025"]))
    }

    // MARK: Sicherung

    /// Raumfotos und Schadensakte gehören zur Sicherung; „nur Neues“ lässt Geändertes auf dem iPhone in Ruhe.
    @MainActor
    func testRestoreKeepsLocalChangesAndMergesEmptyRooms() throws {
        let phone = ModelContext(try container())
        let living = Room(kind: .living, name: "Wohnzimmer")
        phone.insert(living)
        let sofa = Item(name: "Sofa", category: .furniture)
        phone.insert(sofa)
        sofa.room = living
        let overview = RoomPhoto(data: Data([9, 9]))
        phone.insert(overview)
        overview.room = living
        var claim = ClaimDraft()
        claim.setCause(.water)
        claim.toggle(sofa.id)
        let file = try BackupFile.decode(BackupFile.make(rooms: [living], livingArea: 0, insuredSum: 0, claim: claim).encoded())
        XCTAssertEqual(file.claim?.cause, .water)
        XCTAssertEqual(file.claim?.damage(of: sofa.id), .damaged)

        // Neues iPhone: Die leeren Räume aus der Begrüßung werden gefüllt, nicht verdoppelt.
        let second = ModelContext(try container())
        let empty = Room(kind: .living)
        second.insert(empty)
        XCTAssertEqual(file.preview(existing: [empty]).added, 1)
        XCTAssertEqual(file.restore(into: second, existing: [empty]).added, 1)
        let rooms = try second.fetch(FetchDescriptor<Room>())
        XCTAssertEqual(rooms.count, 1)
        XCTAssertEqual(rooms.first?.id, living.id)
        XCTAssertEqual(rooms.first?.overviewPhotos, [Data([9, 9])])

        // Auf dem iPhone geändert: „nur Neues“ überschreibt nichts, „alles“ schon.
        let copy = try XCTUnwrap(rooms.first?.items.first)
        copy.name = "Ecksofa"
        XCTAssertEqual(file.preview(existing: rooms).updated, 1)
        XCTAssertEqual(file.restore(into: second, existing: rooms, overwriting: false).updated, 0)
        XCTAssertEqual(copy.name, "Ecksofa")
        XCTAssertEqual(file.restore(into: second, existing: rooms, overwriting: true).updated, 1)
        XCTAssertEqual(copy.name, "Sofa")
    }

    @MainActor
    func testWarrantyReminderCanBeSwitchedOffPerItem() {
        let until = Date.now.addingTimeInterval(400 * 86_400)
        let item = Item(name: "TV", category: .electronics)
        item.warrantyUntil = until
        XCTAssertEqual(WarrantyReminder.plans([item]).count, 1)
        item.warrantyReminderOff = true
        XCTAssertTrue(WarrantyReminder.plans([item]).isEmpty)
        XCTAssertEqual(item.warrantyUntil, until)
        let copy = Item(name: "", category: .other)
        BackupFile.ItemRecord(item).apply(to: copy)
        XCTAssertTrue(copy.warrantyReminderOff)
    }

    func testTappedReminderNamesItsItem() {
        let id = UUID()
        XCTAssertEqual(WarrantyReminder.itemID(from: WarrantyReminder.id(id)), id)
        XCTAssertNil(WarrantyReminder.itemID(from: "core.trial"))
    }

    func testBrandSuggestionsComeFromEarlierEntries() {
        let brands = ["Bosch", "Sony", "sony", "", "Miele"]
        XCTAssertEqual(BrandSuggestions.make(typed: "", brands: brands), ["Sony", "Bosch", "Miele"])
        XCTAssertEqual(BrandSuggestions.make(typed: "mie", brands: brands), ["Miele"])
        XCTAssertTrue(BrandSuggestions.make(typed: "Miele", brands: brands).isEmpty)
    }

    /// Eine Datei aus einer neueren Fassung wird als solche erkannt, auch wenn ihr Inhalt unbekannt ist.
    func testNewerBackupIsNamedAsSuch() {
        let json = "{\"version\":\(BackupFile.currentVersion + 1),\"etwas\":true}"
        XCTAssertThrowsError(try BackupFile.decode(Data(json.utf8))) { error in
            XCTAssertEqual(error as? BackupFile.Failure, .newerVersion)
        }
        XCTAssertThrowsError(try BackupFile.decode(Data("kein json".utf8))) { error in
            XCTAssertEqual(error as? BackupFile.Failure, .unreadable)
        }
    }

    // MARK: Schadensakte

    func testClaimDraftFollowsCauseAndKeepsManualChoices() {
        let sofa = Item(name: "Sofa", category: .furniture)
        let tv = Item(name: "TV", category: .electronics)
        var draft = ClaimDraft()
        XCTAssertTrue(draft.isEmpty)
        draft.setCause(.burglary)
        XCTAssertEqual(draft.steps.first, .police)
        draft.toggle(tv.id)
        XCTAssertEqual(draft.damage(of: tv.id), .stolen)
        draft.toggle(sofa.id)
        draft.affected[sofa.id.uuidString] = .destroyed
        draft.setCause(.fire)
        XCTAssertEqual(draft.damage(of: tv.id), .damaged, "Vorgabe zieht mit der Ursache mit")
        XCTAssertEqual(draft.damage(of: sofa.id), .destroyed, "Von Hand Gewähltes bleibt")
        XCTAssertEqual(draft.steps.first, .limit)
        XCTAssertFalse(draft.steps.contains(.police))
        XCTAssertTrue(draft.extent(of: [sofa, tv]) == .all)
        draft.toggle(tv.id)
        XCTAssertTrue(draft.extent(of: [sofa, tv]) == .some)
        draft.toggleRoom([sofa, tv])
        XCTAssertTrue(draft.extent(of: [sofa, tv]) == .none)
        draft.toggleRoom([sofa, tv])
        XCTAssertTrue(draft.extent(of: [sofa, tv]) == .all)
        let open = draft.openSteps
        draft.done.insert(.insurer)
        XCTAssertEqual(draft.openSteps, open - 1)
    }

    /// Die Akte übersteht einen Neustart; eine leere wird gar nicht erst gespeichert.
    func testClaimDraftSurvivesRestart() throws {
        let defaults = try temporaryDefaults()
        var draft = ClaimDraft()
        draft.setCause(.storm)
        draft.claimNumber = "S-1"
        draft.done = [.limit]
        ClaimBook.store(draft, defaults)
        let loaded = try XCTUnwrap(ClaimBook.load(defaults))
        XCTAssertEqual(loaded.cause, .storm)
        XCTAssertEqual(loaded.claimNumber, "S-1")
        XCTAssertEqual(loaded.done, [.limit])
        ClaimBook.store(ClaimDraft(), defaults)
        XCTAssertNil(ClaimBook.load(defaults))
    }

    func testDamagePDF() {
        let sofa = Item(name: "Sofa", category: .furniture)
        sofa.ownNewValue = 900
        var draft = ClaimDraft()
        draft.setCause(.burglary)
        draft.toggle(sofa.id)
        let data = Export.pdfData(kind: .damage(draft), sections: [Export.Section(title: "Wohnzimmer", items: [sofa])], check: nil)
        XCTAssertEqual(String(data: data.prefix(4), encoding: .ascii), "%PDF")
    }

    /// „Ganzer Raum“ lässt schon Gewähltes stehen; der nächste Schritt ist immer der erste offene.
    func testClaimWholeRoomAndNextStep() throws {
        let sofa = Item(name: "Sofa", category: .furniture)
        let tv = Item(name: "TV", category: .electronics)
        var draft = ClaimDraft()
        draft.setCause(.burglary)
        XCTAssertTrue(draft.isGone)
        draft.affected[sofa.id.uuidString] = .destroyed
        draft.setRoom([sofa, tv], affected: true)
        XCTAssertEqual(draft.damage(of: sofa.id), .destroyed)
        XCTAssertEqual(draft.damage(of: tv.id), .stolen)
        draft.setRoom([sofa, tv], affected: false)
        XCTAssertTrue(draft.affected.isEmpty)

        let first = try XCTUnwrap(draft.nextStep)
        XCTAssertEqual(first.step, draft.steps.first)
        XCTAssertEqual(first.number, 1)
        draft.done.insert(first.step)
        XCTAssertEqual(draft.nextStep?.number, 2)
        draft.done = Set(draft.steps)
        XCTAssertNil(draft.nextStep)
        draft.setCause(.fire)
        XCTAssertFalse(draft.isGone)
    }

    // MARK: Nächster Schritt und Erinnerungen

    @MainActor
    func testNextStepDoesNotGetStuckOnLostReceipts() throws {
        let context = ModelContext(try container())
        let living = Room(kind: .living)
        context.insert(living)
        let tv = Item(name: "TV", category: .electronics)
        tv.ownNewValue = 900
        context.insert(tv)
        tv.room = living
        XCTAssertEqual(NextStep.compute(rooms: [living], lastBackup: .now, insuredSum: 40_000), .addReceipts(["TV"]))
        tv.receiptUnavailable = true
        XCTAssertEqual(NextStep.compute(rooms: [living], lastBackup: .now, insuredSum: 40_000), .done)
        XCTAssertEqual(NextStep.compute(rooms: [living], lastBackup: .now, insuredSum: 40_000, yearlyAsked: false), .yearly)
        // Vor 40 Tagen gesichert, danach ein Eintrag geändert: wieder sichern.
        let old = Date.now.addingTimeInterval(-40 * 86_400)
        tv.createdAt = old.addingTimeInterval(-86_400)
        XCTAssertEqual(NextStep.compute(rooms: [living], lastBackup: old, insuredSum: 40_000), .done)
        XCTAssertEqual(NextStep.compute(rooms: [living], lastBackup: old, insuredSum: 40_000, lastChange: .now), .backup)
    }

    /// Nur künftige Garantien, die nächsten zuerst und nie mehr, als iOS sich merkt.
    func testWarrantyPlans() {
        let calendar = Calendar.current
        var items: [Item] = []
        for index in 0..<50 {
            let item = Item(name: "Gerät \(index)", category: .appliance)
            item.warrantyUntil = calendar.date(byAdding: .day, value: 400 - index, to: .now)
            items.append(item)
        }
        let past = Item(name: "Alt", category: .appliance)
        past.warrantyUntil = calendar.date(byAdding: .day, value: 5, to: .now)
        let plans = WarrantyReminder.plans(items + [past])
        XCTAssertEqual(plans.count, WarrantyReminder.maxPending)
        XCTAssertEqual(plans.first?.name, "Gerät 49")
        XCTAssertFalse(plans.contains { $0.name == "Alt" })
        XCTAssertTrue(plans.allSatisfy { $0.id.hasPrefix(WarrantyReminder.prefix) })
    }

    // MARK: Grundriss und Fotos

    /// Jede Zusammenstellung von Räumen füllt die Breite, ohne dass sich Räume oder ihre Beschriftung überschneiden.
    func testFloorPlanFillsTheWidthWithoutOverlap() {
        let all = RoomKind.allCases
        let width: CGFloat = 353
        for count in 1...all.count {
            let kinds = Array(all.prefix(count))
            let plan = PlanLayout.drawing(kinds, width: width)
            XCTAssertEqual(plan.rooms.count, count)
            for row in PlanLayout.rows(kinds.map(PlanLayout.weight)) {
                let used = row.reduce(CGFloat(0)) { $0 + plan.rooms[$1].width }
                XCTAssertEqual(used + PlanLayout.wall * CGFloat(row.count + 1), width, accuracy: 0.5, "\(count) Räume")
            }
            for (index, cell) in plan.cells.enumerated() {
                XCTAssertGreaterThan(plan.rooms[index].width, 60)
                XCTAssertGreaterThanOrEqual(cell.height, 44)
                XCTAssertLessThanOrEqual(cell.maxY, plan.height + 0.5)
                for other in plan.cells.dropFirst(index + 1) {
                    XCTAssertFalse(cell.insetBy(dx: 0.5, dy: 0.5).intersects(other.insetBy(dx: 0.5, dy: 0.5)))
                }
            }
        }
        XCTAssertTrue(PlanLayout.drawing([], width: width).rooms.isEmpty)
        XCTAssertLessThan(PlanLayout.drawing([.living, .kitchen], width: width, labels: false).height,
                          PlanLayout.drawing([.living, .kitchen], width: width).height)
    }

    /// Die wertvollsten Sachen stehen im Raum, ohne Angabe der KI jede Form nur einmal; Bücher gehören ins Regal.
    func testRoomShowsTheMostValuableThings() {
        let sofa = Item(name: "Sofa", category: .furniture); sofa.ownNewValue = 1_000
        let chair = Item(name: "Sessel", category: .furniture); chair.ownNewValue = 900
        let tv = Item(name: "TV", category: .electronics); tv.ownNewValue = 800
        let books = Item(name: "Bücher", category: .booksMedia); books.ownNewValue = 300
        let lamp = Item(name: "Lampe", category: .decor); lamp.ownNewValue = 50
        let all = [lamp, books, tv, chair, sofa]
        XCTAssertEqual(RoomPiece.list(all, in: .living).map(\.kind), [.sofa, .tv, .books, .lamp])
        let shelf = Item(name: "Regal", category: .furniture); shelf.ownNewValue = 200
        shelf.shapeRaw = "shelf"
        shelf.quantity = 2
        XCTAssertEqual(RoomPiece.list(all + [shelf], in: .living).map(\.kind), [.sofa, .tv, .shelf, .shelf, .lamp])
        XCTAssertEqual(Furniture.of(.furniture, in: .bedroom), .bed)
        XCTAssertTrue(RoomPiece.list([], in: .living).isEmpty)
    }

    /// Auf der Seite einer Sache steht sie immer in ihrem Raum, auch wenn der voll ist, und nie als rote Lücke.
    func testItemPageAlwaysShowsItsPlace() throws {
        let shapes: [Furniture] = [.sofa, .armchair, .shelf, .wardrobe, .dresser, .desk, .diningTable, .table]
        var items: [Item] = []
        for (index, shape) in shapes.enumerated() {
            let item = Item(name: shape.rawValue, category: .furniture)
            item.shapeRaw = shape.rawValue
            item.ownNewValue = Double(1_000 - index)
            items.append(item)
        }
        let lamp = Item(name: "Lampe", category: .decor); lamp.ownNewValue = 5
        lamp.shapeRaw = "lamp"
        let pieces = RoomPiece.list(around: lamp, among: items + [lamp], in: .living)
        XCTAssertTrue(pieces.allSatisfy { !$0.isHit })
        let placed = RoomPlacement.place(pieces, width: 6.4)
        let mine = try XCTUnwrap(placed.first { $0.piece.belongs(to: lamp) })
        XCTAssertEqual(placed.filter { $0.piece.belongs(to: lamp) }.count, 1)
        // Antippen trifft das Stück an seinem Platz, die leere Ecke vorn links trifft nichts.
        let foot = CGPoint(x: mine.x, y: Projection.frameWall * Projection.height + mine.depth * Projection.depth - 0.1)
        XCTAssertEqual(RoomPlacement.piece(at: foot, in: [mine], wallHeight: Projection.frameWall)?.id, mine.id)
        XCTAssertNil(RoomPlacement.piece(at: CGPoint(x: 0, y: 3.5), in: [mine], wallHeight: Projection.frameWall))
    }

    /// Im Schadensfall fehlt keine Lücke: Betroffenes ist auch im vollen Raum zu sehen, auch Bücher neben einem Regal.
    func testMissingThingsAreAlwaysVisible() {
        var items: [Item] = []
        let shapes: [Furniture] = [.sofa, .armchair, .shelf, .wardrobe, .dresser, .desk, .diningTable, .table, .lamp]
        for (index, shape) in shapes.enumerated() {
            let item = Item(name: shape.rawValue, category: .furniture)
            item.shapeRaw = shape.rawValue
            item.ownNewValue = Double(1_000 - index)
            items.append(item)
        }
        let books = Item(name: "Bücher", category: .booksMedia); books.ownNewValue = 5
        let laptop = Item(name: "Laptop", category: .electronics); laptop.ownNewValue = 4
        laptop.shapeRaw = "laptop"
        items += [books, laptop]
        XCTAssertFalse(RoomPiece.list(items, in: .living).contains { $0.kind == .books || $0.kind == .laptop })
        let pieces = RoomPiece.list(items, in: .living, hit: [books.id, laptop.id])
        XCTAssertEqual(pieces.count, RoomPiece.limit)
        XCTAssertEqual(pieces.filter(\.isHit).map(\.kind), [.books, .laptop])
        let placed = RoomPlacement.place(pieces, width: PlanLayout.width(.living))
        XCTAssertEqual(placed.filter(\.piece.isHit).count, 2)
        // Enger Flur: Fällt die Kommode weg, steht der fehlende Laptop selbst da.
        let narrow = [
            RoomPiece(id: "l", kind: .laptop, isHit: true), RoomPiece(id: "w", kind: .wardrobe),
            RoomPiece(id: "s", kind: .shelf), RoomPiece(id: "d", kind: .dresser)
        ]
        let hall = RoomPlacement.place(narrow, width: PlanLayout.width(.hallway))
        XCTAssertEqual(hall.filter(\.piece.isHit).count, 1)
    }

    /// Gleich, was in einem Raum steht: Alles bleibt zwischen den Wänden, und in einer Reihe überschneidet sich nichts.
    func testFurnitureStaysInsideAndApart() {
        var seed: UInt64 = 7
        func random(_ below: Int) -> Int {
            seed = seed &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Int((seed >> 33) % UInt64(below))
        }
        for round in 0..<600 {
            let kind = RoomKind.allCases[random(RoomKind.allCases.count)]
            let width = PlanLayout.width(kind)
            let pieces = (0...random(RoomPiece.limit)).map { index in
                RoomPiece(id: "\(index)", kind: Furniture.allCases[random(Furniture.allCases.count)], spotX: random(3) == 0 ? nil : random(1_001))
            }
            let placed = RoomPlacement.place(pieces, width: width)
            XCTAssertFalse(placed.isEmpty, "\(round)")
            XCTAssertEqual(Set(placed.map(\.id)).count, placed.count, "\(round)")
            let standing = placed.filter { $0.height == 0 && $0.piece.kind != .tv && $0.piece.kind != .rug }
            for (index, piece) in standing.enumerated() {
                XCTAssertGreaterThanOrEqual(piece.left, -0.01, "\(round) \(piece.piece.kind)")
                XCTAssertLessThanOrEqual(piece.right, width + 0.01, "\(round) \(piece.piece.kind)")
                for other in standing.dropFirst(index + 1) where (piece.depth < 1.5) == (other.depth < 1.5) {
                    XCTAssertTrue(piece.right <= other.left + 0.01 || other.right <= piece.left + 0.01, "\(round) \(piece.piece.kind) \(other.piece.kind)")
                }
            }
        }
    }

    /// Jede Form hat ihr Bild, mit Schatten und frei; die Rohwerte sind die aus dem Proxy.
    func testEveryShapeHasItsPicture() {
        for shape in Furniture.allCases {
            for copy in 0...1 {
                XCTAssertNotNil(UIImage(named: shape.asset(copy: copy)), shape.rawValue)
                XCTAssertNotNil(UIImage(named: "\(shape.asset(copy: copy))-frei"), shape.rawValue)
            }
        }
        XCTAssertNotNil(UIImage(named: "m-tuer"))
        XCTAssertEqual(Furniture.allCases.map(\.rawValue), [
            "sofa", "armchair", "table", "dining_table", "shelf", "tv", "lamp", "rug", "bed", "wardrobe", "desk", "laptop",
            "dresser", "stove", "washer", "jewelry", "books", "other"
        ])
    }

    /// Farbe nur, wenn die Bezeichnung sie nennt, in allen acht Sprachen; sonst neutral. Jede färbbare Form hat ihre Fläche.
    func testFurnitureShowsOnlyNamedColors() {
        for name in ["Sofa, 2-Sitzer, Stoff grau", "Sofa, 2-seater, grey fabric", "Canapé, 2 places, tissu gris", "Sofá, 2 plazas, tela gris",
                     "Divano, 2 posti, tessuto grigio", "Sofá, 2 lugares, tecido cinzento", "Bank, 2-zits, grijze stof", "Sofa, 2-osobowa, szara tkanina"] {
            XCTAssertEqual(PieceColor.of(name, kind: .sofa), .grey, name)
        }
        for name in ["Bücherregal, weiß", "Bookcase, white", "Bibliothèque, blanche", "Estantería, blanca", "Libreria, bianca", "Estante branca",
                     "Boekenkast, wit", "Regał na książki, biały"] {
            XCTAssertEqual(PieceColor.of(name, kind: .shelf), .white, name)
        }
        XCTAssertEqual(PieceColor.of("Couchtisch, Holz", kind: .table), .wood)
        XCTAssertEqual(PieceColor.of("Couchtisch, Holz, schwarz", kind: .table), .black)
        XCTAssertEqual(PieceColor.of("Sofa mit Holz", kind: .sofa), .neutral, "Holzfüße machen kein Holzsofa")
        XCTAssertEqual(PieceColor.of("Sessel dunkelgrün", kind: .armchair), .green)
        for name in ["Stehlampe", "Teppich, etwa 160 × 230 cm", "Radio Blaupunkt", "Table with drawers", ""] {
            XCTAssertEqual(PieceColor.of(name, kind: .other), .neutral, name)
        }
        for shape in Furniture.allCases where shape.takesColor {
            for copy in 0...1 { XCTAssertNotNil(UIImage(named: "\(shape.asset(copy: copy))-farbe"), shape.rawValue) }
        }
    }

    /// Ein Prüfstatus: Ergebnis, Liste, Filter und Summe zählen dieselben Sachen.
    func testOneCheckCountEverywhere() throws {
        let sample = try demo()
        let items = sample.items.map { Item(detected: $0, photo: nil) }
        let count = Totals(items: items).checkCount
        XCTAssertEqual(count, 3, "Bücher und Teppich unsicher, Regale nur gezählt")
        XCTAssertEqual(ItemSearch.results(items, query: "", filter: .check).count, count)
        XCTAssertEqual(sample.items.filter { $0.needsCheck(countConfirmed: false) }.count, count)
        XCTAssertEqual(Totals(items: items).openNote, T("open.note", T("n.things", count)))
    }

    /// Statt „prüfen“ steht die konkrete Frage da, und nur dort, wo etwas offen ist.
    func testCheckAsksAConcreteQuestion() throws {
        let sample = try demo()
        for entry in sample.items {
            XCTAssertEqual(entry.checkQuestion(countConfirmed: false) != nil, entry.needsCheck(countConfirmed: false), entry.name)
            let item = Item(detected: entry, photo: nil)
            XCTAssertEqual(item.checkQuestion, entry.checkQuestion(countConfirmed: false), entry.name)
        }
        XCTAssertEqual(CheckStatus.question(name: "Bücher", hasValue: true, isUnsure: true, isCountOpen: true), T("ask.count"))
        XCTAssertEqual(CheckStatus.question(name: "Teppich, 160 × 230 cm", hasValue: true, isUnsure: true, isCountOpen: false), T("ask.size"))
        XCTAssertEqual(CheckStatus.question(name: "Ring", hasValue: true, isUnsure: true, isCountOpen: false), T("ask.price"))
        XCTAssertEqual(CheckStatus.question(name: "Ring", hasValue: false, isUnsure: false, isCountOpen: false), T("ask.value"))
    }

    /// Kissen und Bücher in den Farben des Beispielfotos trägt nur das Beispiel, nie eine eigene Sache.
    func testSampleColorsStayWithTheSample() {
        let own = Item(name: "Sofa, Stoff grau", category: .furniture)
        own.shapeRaw = "sofa"
        XCTAssertEqual(RoomPiece.list([own], in: .living).first?.isSample, false)
        own.aiReason = T("demo.reason.1")
        XCTAssertEqual(RoomPiece.list([own], in: .living).first?.isSample, true)
        for name in ["m-sofa", "m-regal", "m-regal2", "m-tisch"] { XCTAssertNotNil(UIImage(named: "\(name)-beispiel"), name) }
    }

    /// Bei großer Schrift stehen höchstens zwei Räume nebeneinander.
    func testLargePlanKeepsRoomsWide() {
        let all = RoomKind.allCases
        XCTAssertTrue(PlanLayout.rows(all.map(PlanLayout.weight), most: 2).allSatisfy { $0.count <= 2 })
        let plan = PlanLayout.drawing(all, width: 353, large: true)
        XCTAssertTrue(plan.rooms.allSatisfy { $0.width > 100 })
    }

    /// Die Form der KI ist freiwillig, übersteht die Sicherung und verschwindet, wenn der Nutzer die Art ändert.
    func testShapeIsOptionalAndKept() throws {
        let old = """
        {"name":"Sofa","category":"furniture","brand_model":"","quantity":1,"condition":"good","new_value_low":900,"new_value_high":1400,"confidence":"high","reason":"","valuable":false,"serial_hint":"","spot_x":-1,"spot_y":-1}
        """
        let plain = Item(detected: try JSONDecoder().decode(DetectedItem.self, from: Data(old.utf8)), photo: nil)
        XCTAssertNil(plain.shape)
        XCTAssertNil(plain.spotX, "Ort unbekannt")
        XCTAssertEqual(Furniture.of(plain, in: .living), .sofa)

        let sample = try demo()
        XCTAssertTrue(sample.items.allSatisfy { $0.shape.flatMap(Furniture.init(rawValue:)) != nil })
        let item = Item(detected: sample.items[0], photo: nil)
        XCTAssertEqual(item.shape, .sofa)
        let copy = Item(name: "", category: .other)
        BackupFile.ItemRecord(item).apply(to: copy)
        XCTAssertEqual(copy.shape, .sofa)
        XCTAssertEqual(copy.spotX, item.spotX)
        copy.category = copy.category
        XCTAssertEqual(copy.shape, .sofa, "gleiche Art: Form bleibt")
        copy.category = .appliance
        XCTAssertNil(copy.shape)

        var unknown = sample.items[0]
        unknown.shape = "piano"
        XCTAssertNil(Item(detected: unknown, photo: nil).shape)
    }

    func testPhotoSpots() throws {
        let rect = Photo.cropRect(size: CGSize(width: 1_200, height: 900), spotX: 0, spotY: 1_000)
        XCTAssertTrue(CGRect(x: 0, y: 0, width: 1_200, height: 900).insetBy(dx: -0.01, dy: -0.01).contains(rect), "Ausschnitt bleibt im Bild")
        let image = CGSize(width: 1_200, height: 900)
        let area = CGSize(width: 300, height: 300)
        let middle = try XCTUnwrap(Photo.place(spotX: 500, spotY: 500, image: image, in: area))
        XCTAssertEqual(middle.x, 150, accuracy: 0.1)
        XCTAssertEqual(middle.y, 150, accuracy: 0.1)
        XCTAssertNil(Photo.place(spotX: 10, spotY: 500, image: image, in: area), "am Rand abgeschnitten")
        XCTAssertNil(Photo.place(spotX: -1, spotY: -1, image: image, in: area), "Ort unbekannt")
        // Das Beispiel nennt für jede Sache einen Ort; ältere Antworten ohne Ort bleiben lesbar.
        let sample = try demo()
        XCTAssertTrue(sample.items.allSatisfy { $0.spotX != nil && $0.spotY != nil })
    }

    @MainActor
    func testRoomChoiceNeverPutsThingsIntoTheWrongRoom() throws {
        let context = ModelContext(try container())
        let kitchen = Room(kind: .kitchen)
        context.insert(kitchen)
        XCTAssertEqual(RoomChoice.suggested(rooms: [kitchen], target: nil, guess: .kitchen), .existing(kitchen.id))
        XCTAssertEqual(RoomChoice.suggested(rooms: [kitchen], target: nil, guess: .bathroom), .new(.bathroom))
        XCTAssertEqual(RoomChoice.suggested(rooms: [kitchen], target: kitchen, guess: .bathroom), .existing(kitchen.id))
    }

    // MARK: Räume

    @MainActor
    func testRoomSetupAddsOnlyWhatIsMissing() throws {
        let defaults = try temporaryDefaults()
        let context = ModelContext(try container())
        RoomSetup.ensureRooms(context: context, kinds: [.living, .kitchen], defaults: defaults)
        XCTAssertEqual(RoomSetup.all(context).map(\.kind), [.living, .kitchen])
        RoomSetup.addMissing(context: context, kinds: [.living, .office], defaults: defaults)
        XCTAssertEqual(RoomSetup.all(context).count, 3)
        // Gelöschte Räume kommen beim nächsten Start nicht zurück.
        for room in RoomSetup.all(context) { context.delete(room) }
        try context.save()
        RoomSetup.ensureRooms(context: context, kinds: [.living], defaults: defaults)
        XCTAssertTrue(RoomSetup.all(context).isEmpty)
        let first = RoomSetup.add(.bathroom, to: [], context: context)
        let second = RoomSetup.add(.bathroom, to: [first], context: context)
        XCTAssertEqual(second.name, "\(RoomKind.bathroom.title) 2")
    }

    // MARK: Sprachen

    func testLanguageChoice() {
        XCTAssertEqual(AppLang.resolve(choice: "pl", preferred: ["de-DE"]), "pl")
        XCTAssertEqual(AppLang.resolve(choice: "", preferred: ["sv-SE", "fr-CA"]), "fr")
        XCTAssertEqual(AppLang.resolve(choice: "", preferred: ["ja-JP"]), "en")
        XCTAssertEqual(AppLang.pluralSuffix(1, language: "de"), ".one")
        XCTAssertNil(AppLang.pluralSuffix(2, language: "de"))
        XCTAssertEqual(AppLang.pluralSuffix(3, language: "pl"), ".few")
        XCTAssertEqual(AppLang.pluralSuffix(23, language: "pl"), ".few")
        XCTAssertNil(AppLang.pluralSuffix(12, language: "pl"))
        XCTAssertNil(AppLang.pluralSuffix(5, language: "pl"))
        XCTAssertEqual(AppLang.nativeName("fr"), "Français")
    }

    /// Räume, Arten, Schritte: Alle zusammengesetzten Schlüssel gibt es in allen acht Sprachen.
    func testEveryLanguageHasEveryBuiltKey() {
        var keys = RoomKind.allCases.map { "room.\($0.rawValue)" }
        keys += ItemCategory.allCases.map { "cat.\($0.rawValue)" }
        keys += ItemCondition.allCases.map { "cond.\($0.rawValue)" }
        keys += Certainty.allCases.map { "conf.\($0.rawValue)" }
        keys += ItemFilter.allCases.map { "filter.\($0.rawValue)" }
        keys += Export.Options.Grouping.allCases.map { "report.group.\($0.rawValue)" }
        keys += ClaimDraft.Cause.allCases.map { "claim.cause.\($0.rawValue)" }
        keys += ClaimDraft.Damage.allCases.map { "claim.damage.\($0.rawValue)" }
        keys += ClaimDraft.Step.allCases.flatMap { ["claim.step.\($0.rawValue)", "claim.step.\($0.rawValue).d"] }
        keys += ["own", "estimated", "purchase", "none"].map { "source.\($0)" }
        keys += (1...7).flatMap { ["demo.item.\($0)", "demo.reason.\($0)"] }
        for code in AppLang.codes {
            let bundle = AppLang.bundle(for: code)
            XCTAssertNotEqual(bundle, .main, code)
            for key in keys {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: nil, table: nil), key, "\(code): \(key)")
            }
            XCTAssertFalse(KernTexts.own(language: code).isEmpty, code)
        }
    }

    func testRoomNamesFollowTheLanguage() {
        XCTAssertEqual(RoomSetup.translated("Küche", kind: .kitchen, to: "en"), "Kitchen")
        XCTAssertEqual(RoomSetup.translated("Kitchen 2", kind: .kitchen, to: "de"), "Küche 2")
        XCTAssertNil(RoomSetup.translated("Omas Küche", kind: .kitchen, to: "en"), "eigene Namen bleiben")
    }

    /// „Alle Daten löschen“ erfasst jeden Schlüssel, unter dem Habgut etwas ablegt.
    func testDeleteAllKnowsEveryKey() {
        for key in [Household.insuredKey, Household.areaKey, BackupFile.lastBackupKey, ClaimBook.key, ClaimBook.brokenKey, ChangeLog.key,
                    RoomSetup.createdKey, Yearly.key, Yearly.askedKey, AutoBackup.lastKey, WelcomeView.seenKey] {
            XCTAssertTrue(DataWipe.keys.contains(key), key)
        }
    }
}
