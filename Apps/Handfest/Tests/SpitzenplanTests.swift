import PhotoCore
import XCTest
@testable import Handfest

/// Spitzenplan 30.12.2026 (SOLL.md): Kalender, Mengen, Fristen, Gratis-Grenze, Rückgängig und vollständige Dateien.
@MainActor
final class SpitzenplanTests: XCTestCase {
    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        var c = DateComponents(); c.year = y; c.month = m; c.day = d; c.hour = 12
        return Calendar(identifier: .gregorian).date(from: c)!
    }

    // MARK: Kalender

    func testForeignCalendarsCountGregorian() {
        for identifier in [Calendar.Identifier.buddhist, .japanese, .islamicUmmAlQura] {
            let calendar = TextLanguage.calendar(device: Calendar(identifier: identifier))
            XCTAssertEqual(calendar.component(.year, from: date(2026, 12, 30)), 2026)
        }
        XCTAssertEqual(Calendar.inApp.identifier, .gregorian)
        XCTAssertEqual(Date.FormatStyle.inApp.calendar.identifier, .gregorian)
        XCTAssertEqual(BillingStore(fileURL: nil).nextNumber(for: .invoice, date: date(2026, 12, 30)), "RE-2026-001")
    }

    /// Nummer, Frist und Anzeige dürfen nirgends den Kalender des Geräts nehmen.
    func testSourcesNeverUseTheDeviceCalendar() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources")
        guard let files = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil) else {
            throw XCTSkip("Quelltext nicht erreichbar")
        }
        var checked = 0
        for case let url as URL in files where url.pathExtension == "swift" {
            let text = try String(contentsOf: url, encoding: .utf8)
            XCTAssertFalse(text.contains("Calendar" + ".current"), url.lastPathComponent)
            XCTAssertFalse(text.contains(".date" + "Time"), url.lastPathComponent)
            checked += 1
        }
        if checked == 0 { throw XCTSkip("Quelltext nicht erreichbar") }
    }

    /// Auch wer schon eine Nummer mit fremdem Jahr hat, bekommt jetzt das richtige Jahr.
    func testNumberAfterForeignYear() {
        let store = BillingStore(fileURL: nil)
        var old = store.draft(.invoice, date: date(2026, 12, 1))
        old.number = "RE-2569-001"
        store.save(old)
        XCTAssertEqual(store.nextNumber(for: .invoice, date: date(2026, 12, 30)), "RE-2026-001")
    }

    // MARK: Mengen

    func testDotWithThreeDigitsSeparatesThousands() {
        XCTAssertEqual(Input.milli("1.500", decimalSeparator: ","), 1_500_000)
        XCTAssertEqual(Input.milli("12.500", decimalSeparator: ","), 12_500_000)
        XCTAssertEqual(Input.milli("1.500,5", decimalSeparator: ","), 1_500_500)
        XCTAssertEqual(Input.milli("1 500", decimalSeparator: ","), 1_500_000)
        XCTAssertEqual(Input.lineNet(quantity: "1.500", price: "2,00", decimalSeparator: ","), 300_000)
    }

    func testDotStaysDecimalWhereItCannotBeThousands() {
        XCTAssertEqual(Input.milli("0.125", decimalSeparator: ","), 125)
        XCTAssertEqual(Input.milli("2.5", decimalSeparator: ","), 2_500)
        XCTAssertEqual(Input.milli("1.25", decimalSeparator: ","), 1_250)
        XCTAssertEqual(Input.milli("1,500", decimalSeparator: ","), 1_500, "das Komma trennt immer die Nachkommastellen")
        XCTAssertEqual(Input.milli("1.500", decimalSeparator: "."), 1_500, "englisches iPhone: Die Tastatur hat nur den Punkt")
        XCTAssertEqual(Input.milli("1.500.000", decimalSeparator: "."), nil, "zu groß")
        XCTAssertEqual(Input.cents("1.234.500"), 123_450_000)
    }

    /// Eine Wand wird nie kilometerlang.
    func testMeasuresReadTheDotAsComma() {
        let wall = SiteMeasurement(parts: [SiteMeasurement.Part(length: "4.805", height: "2.500")])
        XCTAssertEqual(wall.size(of: wall.parts[0])?.length, 4_805)
        XCTAssertEqual(wall.quantityMilli, 12_010)
    }

    // MARK: Rechnungsdatum und Frist

    func testDueDateFollowsTheInvoiceDate() throws {
        let store = BillingStore(fileURL: nil)
        var doc = store.draft(.invoice, date: date(2026, 12, 20))
        XCTAssertEqual(doc.issueDate.days(to: try XCTUnwrap(doc.dueDate)), 14)
        doc.moveDate(to: date(2027, 1, 4), paymentDays: 14)
        XCTAssertEqual(doc.issueDate.days(to: try XCTUnwrap(doc.dueDate)), 14)
        XCTAssertEqual(doc.dueDate.map(DocumentPDF.date), DocumentPDF.date(date(2027, 1, 18)))
        doc.dueDate = doc.issueDate
        doc.moveDate(to: date(2027, 1, 10), paymentDays: 14)
        XCTAssertEqual(doc.issueDate.days(to: try XCTUnwrap(doc.dueDate)), 0, "sofort zahlbar bleibt sofort zahlbar")
        doc.dueDate = nil
        doc.moveDate(to: date(2027, 1, 12), paymentDays: 14)
        XCTAssertNil(doc.dueDate)
    }

    // MARK: Gratis-Grenze

    func testEveryNewDocumentAsksTheSameLimit() {
        XCTAssertTrue(NewDocument.isAllowed(count: 2, hasAccess: false))
        XCTAssertFalse(NewDocument.isAllowed(count: 3, hasAccess: false))
        XCTAssertTrue(NewDocument.isAllowed(count: 30, hasAccess: true))
    }

    // MARK: Rückgängig

    func testDeletedCustomerComesBackOnce() {
        let store = BillingStore(fileURL: nil), navigator = Navigator()
        let customer = Customer(party: Party(name: "Familie Weber"))
        store.saveCustomer(customer)
        navigator.removeCustomer(customer, from: store)
        XCTAssertTrue(store.customers.isEmpty)
        XCTAssertEqual(navigator.removedCustomer, customer)
        navigator.restoreCustomer(in: store)
        store.restoreCustomer(customer)
        XCTAssertEqual(store.customers, [customer])
        XCTAssertNil(navigator.removedCustomer)
    }

    // MARK: Senden

    func testNothingLeavesHalfFinished() {
        let pdf = URL(fileURLWithPath: "/tmp/RE.pdf"), xml = URL(fileURLWithPath: "/tmp/RE.xml")
        XCTAssertTrue(SendFiles.isComplete([pdf], includeXML: false))
        XCTAssertTrue(SendFiles.isComplete([pdf, xml], includeXML: true))
        XCTAssertFalse(SendFiles.isComplete([pdf], includeXML: true))
        XCTAssertFalse(SendFiles.isComplete([], includeXML: false))
    }

    // MARK: Übersicht: eine Skala für das Offene, das Eingegangene daneben ohne

    func testMoneyScaleIsLabeledWithoutGaps() {
        let scale = MoneyScale(open: 282_352, overdue: 134_887, paid: 191_390)
        XCTAssertEqual(scale.total, 282_352, "Überfälliges ist Teil des Offenen, Eingegangenes zählt nicht dazu")
        XCTAssertEqual(scale.step, 100_000)
        XCTAssertEqual(scale.marks, [100_000, 200_000])
        XCTAssertEqual(MoneyScale.label(100_000).filter(\.isNumber), "1000")
        for total in [150, 9_900, 40_000, 777_777, 123_456_789] {
            let marks = MoneyScale(open: total, overdue: 0, paid: 0).marks
            XCTAssertTrue((1...5).contains(marks.count), "\(total): \(marks)")
            XCTAssertLessThanOrEqual(marks.last ?? 0, total)
        }
    }

    func testMoneyScaleGivesEveryAmountItsRoomOrLiesDown() throws {
        let scale = MoneyScale(open: 282_352, overdue: 134_887, paid: 191_390)
        let height = try XCTUnwrap(scale.height)
        XCTAssertLessThanOrEqual(height, MoneyScale.highest)
        XCTAssertGreaterThanOrEqual(height * scale.share(scale.open - scale.overdue), MoneyScale.openRoom - 0.01)
        XCTAssertGreaterThanOrEqual(height * scale.share(scale.overdue), MoneyScale.lateRoom - 0.01)
        XCTAssertNil(MoneyScale(open: 0, overdue: 0, paid: 0).height, "leer")
        XCTAssertNil(MoneyScale(open: 0, overdue: 0, paid: 500).height)
        XCTAssertNil(MoneyScale(open: 100_000, overdue: 500, paid: 50_000).height, "zu klein für seine Zahl")
        XCTAssertNil(MoneyScale(open: 100_000, overdue: 100_000, paid: 50_000).height, "alles überfällig")
        XCTAssertNotNil(MoneyScale(open: 100_000, overdue: 0, paid: 50_000).height)
        XCTAssertNotNil(MoneyScale(open: 100_000, overdue: 0, paid: 0).height)
        XCTAssertEqual(MoneyScale(open: 100, overdue: 300, paid: -5), MoneyScale(open: 100, overdue: 100, paid: 0))
    }

    // MARK: Fehlende Angaben

    /// Ein Tipp auf „Fehlt“ öffnet das Feld direkt; der Text darunter darf nicht mehr auf einen Umweg über „Mehr“ schicken.
    func testMissingDetailsNeverPointToADetour() throws {
        let keys: [ChecklistItem.Key] = [.sellerName, .sellerAddress, .sellerTaxID, .sellerEmail, .sellerContact, .iban, .buyerName]
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
            let bundle = try XCTUnwrap(Bundle(path: path), language)
            for key in keys {
                let name = "check.\(key.rawValue).fix"
                let text = bundle.localizedString(forKey: name, value: "", table: nil)
                XCTAssertFalse(text.isEmpty || text == name, "\(language) \(name)")
                XCTAssertFalse(text.contains("›"), "\(language) \(name): \(text)")
            }
        }
    }
}
