import XCTest
import SwiftData
import PhotoCore
@testable import Habgut

final class HabgutTests: XCTestCase {
    private func demo() throws -> InventoryAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoInventory", withExtension: "json"))
        return try JSONDecoder().decode(InventoryAnalysis.self, from: Data(contentsOf: url))
    }

    @MainActor
    private func container() throws -> ModelContainer {
        try ModelContainer(for: Room.self, Item.self, ItemPhoto.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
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

        // Paket HG-0005: „unsicher geschätzt“ – ein bestätigter Eintrag und einer mit Eigenwert fallen heraus.
        let sure = Item(name: "Vase", category: .decor)
        sure.aiLow = 50; sure.aiHigh = 80; sure.aiConfidence = "high"
        context.insert(sure); sure.room = office
        let withUnsure = all + [sure]
        XCTAssertTrue(ring.isUnsureEstimate)
        XCTAssertFalse(sure.isUnsureEstimate)
        XCTAssertEqual(ItemSearch.results(withUnsure, query: "", filter: .unsure), [ring])
        XCTAssertFalse(ItemFilter.menuCases(newSurface: false).contains(.unsure))
        XCTAssertTrue(ItemFilter.menuCases(newSurface: true).contains(.unsure))
        XCTAssertEqual(ItemFilter.menuCases(newSurface: false), [.all, .noReceipt, .valuables, .noValue, .warranty])
    }

    /// Paket HG-0004: Die Suche auf der Raum-Seite findet nur Einträge dieses Raums, nie die eines anderen.
    @MainActor
    func testRoomSearchFindsOnlyItemsOfThisRoom() throws {
        let context = ModelContext(try container())
        let living = Room(kind: .living, name: "Wohnzimmer")
        let kitchen = Room(kind: .kitchen, name: "Küche")
        context.insert(living)
        context.insert(kitchen)
        let lamp = Item(name: "Lampe", category: .decor)
        let sofa = Item(name: "Sofa", category: .furniture)
        let kitchenLamp = Item(name: "Lampe", category: .decor)
        let kettle = Item(name: "Wasserkocher", category: .electronics)
        for item in [lamp, sofa] { context.insert(item); item.room = living }
        for item in [kitchenLamp, kettle] { context.insert(item); item.room = kitchen }
        try context.save()

        XCTAssertEqual(ItemSearch.results(in: living, query: "lampe"), [lamp])
        XCTAssertEqual(ItemSearch.results(in: kitchen, query: "lampe"), [kitchenLamp])
        XCTAssertTrue(ItemSearch.results(in: living, query: "wasserkocher").isEmpty)
        XCTAssertTrue(ItemSearch.results(in: living, query: "küche").isEmpty)
        XCTAssertEqual(Set(ItemSearch.results(in: living, query: "").map(\.id)), Set([lamp.id, sofa.id]))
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
}
