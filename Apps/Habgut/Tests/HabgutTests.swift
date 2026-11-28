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
        try ModelContainer(for: Room.self, Item.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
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

    /// Eigene Angabe vor Beleg vor Schätzung; Beleg zählt nur mit Kaufpreis.
    func testValueSourceOrder() {
        let item = Item(name: "TV", category: .electronics)
        XCTAssertEqual(item.valueSource, .none)
        item.aiLow = 500; item.aiHigh = 800
        XCTAssertEqual(item.valueSource, .estimated)
        XCTAssertEqual(item.unitRange, ValueRange(low: 500, high: 800))
        item.receipt = Data([1])
        XCTAssertEqual(item.valueSource, .estimated, "Beleg ohne Kaufpreis ersetzt die Schätzung nicht")
        item.purchasePrice = 650
        XCTAssertEqual(item.valueSource, .receipt)
        XCTAssertTrue(item.unitRange.isExact)
        item.ownNewValue = 700
        item.quantity = 2
        XCTAssertEqual(item.valueSource, .own)
        XCTAssertEqual(item.totalRange, ValueRange(low: 1_400, high: 1_400))
    }

    /// Gesamtsumme bleibt eine Spanne, solange geschätzte Werte darin sind (keine Scheingenauigkeit).
    func testTotalsSplitFixedAndEstimated() {
        let a = Item(name: "Sofa", category: .furniture)
        a.aiLow = 900; a.aiHigh = 1_400
        let b = Item(name: "Laptop", category: .electronics)
        b.ownNewValue = 1_200
        b.receipt = Data([1])
        let ring = Item(name: "Ring", category: .jewelryWatches)
        ring.aiLow = 300; ring.aiHigh = 600
        let totals = Totals(items: [a, b, ring])
        XCTAssertEqual(totals.all, ValueRange(low: 2_400, high: 3_200))
        XCTAssertFalse(totals.all.isExact)
        XCTAssertEqual(totals.fixed, 1_200)
        XCTAssertEqual(totals.estimated, ValueRange(low: 1_200, high: 2_000))
        XCTAssertEqual(totals.valuables, ValueRange(low: 300, high: 600))
        XCTAssertEqual(totals.receiptCount, 1)
    }

    func testValuablesRule() {
        XCTAssertTrue(Valuables.isValuable(category: .artCollectibles, flaggedByAI: false, unitHigh: 50))
        XCTAssertTrue(Valuables.isValuable(category: .kitchenware, flaggedByAI: true, unitHigh: 400))
        // Teure Möbel und Technik sind keine Wertsachen im Sinne der Versicherung.
        XCTAssertFalse(Valuables.isValuable(category: .electronics, flaggedByAI: false, unitHigh: 1_500))
        XCTAssertFalse(Valuables.isValuable(category: .furniture, flaggedByAI: true, unitHigh: 2_000))
    }

    func testInsuranceCheck() {
        var totals = Totals()
        totals.all = ValueRange(low: 40_000, high: 52_000)
        totals.valuables = ValueRange(low: 8_000, high: 11_000)
        let unknown = InsuranceCheck(totals: totals, insuredSum: 0, livingArea: 80)
        XCTAssertEqual(unknown.status, .unknown)
        XCTAssertEqual(unknown.flatRate, 52_000)

        let tight = InsuranceCheck(totals: totals, insuredSum: 45_000, livingArea: 80)
        XCTAssertEqual(tight.status, .borderline)
        XCTAssertTrue(tight.belowFlatRate)
        XCTAssertTrue(tight.valuablesOverLimit) // 11.000 > 9.000
        XCTAssertEqual(tight.payout(), (1_000 * 45_000 / 46_000.0).rounded())
        XCTAssertEqual(tight.suggestedSum, 52_000)

        let under = InsuranceCheck(totals: totals, insuredSum: 30_000, livingArea: 0)
        XCTAssertEqual(under.status, .under)
        let ok = InsuranceCheck(totals: totals, insuredSum: 60_000, livingArea: 80)
        XCTAssertEqual(ok.status, .ok)
        XCTAssertNil(ok.payout())
        XCTAssertFalse(ok.valuablesOverLimit)
    }

    func testClaimDeadline() {
        let calendar = Calendar(identifier: .gregorian)
        let damage = calendar.date(from: DateComponents(year: 2026, month: 11, day: 1))!
        let now = calendar.date(from: DateComponents(year: 2026, month: 11, day: 5))!
        XCTAssertEqual(Claim.daysLeft(from: damage, now: now, calendar: calendar), 10)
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

    /// Sicherung: alles hin und zurück, ohne Doppelte beim zweiten Einlesen; neuere Fassungen werden abgewiesen.
    @MainActor
    func testBackupRoundTrip() throws {
        let source = ModelContext(try container())
        let room = Room(kind: .office, name: "Büro")
        source.insert(room)
        let item = Item(name: "Laptop", category: .electronics)
        item.serial = "ABC123"
        item.purchasePrice = 1_249
        item.purchaseDate = Date(timeIntervalSince1970: 1_700_000_000)
        item.receipt = Data([9, 9, 9])
        item.quantity = 1
        source.insert(item)
        item.room = room
        try source.save()

        let file = BackupFile.make(rooms: [room], livingArea: 70, insuredSum: 40_000)
        let decoded = try BackupFile.decode(try file.encoded())
        XCTAssertEqual(decoded.rooms.count, 1)
        XCTAssertEqual(decoded.rooms.first?.items.first?.purchasePrice, 1_249)
        XCTAssertEqual(decoded.insuredSum, 40_000)

        let target = ModelContext(try container())
        XCTAssertEqual(decoded.restore(into: target, existing: []), 1)
        let rooms = try target.fetch(FetchDescriptor<Room>())
        XCTAssertEqual(rooms.count, 1)
        let restored = try XCTUnwrap(rooms.first?.items.first)
        XCTAssertEqual(restored.serial, "ABC123")
        XCTAssertEqual(restored.receipt, Data([9, 9, 9]))
        XCTAssertEqual(restored.valueSource, .receipt)
        XCTAssertEqual(decoded.restore(into: target, existing: rooms), 0)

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
    }

    func testPDFIsCreated() {
        let data = Export.pdfData(kind: .claim(date: .now), sections: [], check: nil)
        XCTAssertGreaterThan(data.count, 500)
        XCTAssertEqual(String(data: data.prefix(4), encoding: .ascii), "%PDF")
    }
}
