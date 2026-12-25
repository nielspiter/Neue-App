import XCTest
@testable import Pendelplan

/// Feiertage, Saldo, Kalenderdatei, Bericht, Datensicherung, Foto-Auswertung, Speicher.
final class RecordsTests: XCTestCase {
    // MARK: Feiertage 2027

    func testEaster() {
        XCTAssertEqual(PublicHolidays.easterSunday(2027), CivilDay(2027, 3, 28))
        XCTAssertEqual(PublicHolidays.easterSunday(2026), CivilDay(2026, 4, 5))
        XCTAssertEqual(PublicHolidays.easterSunday(2024), CivilDay(2024, 3, 31))
    }

    private func day(_ key: String, _ list: [PublicHoliday]) -> CivilDay? { list.first { $0.key == key }?.day }

    func testNationwideHolidays2027() {
        let list = PublicHolidays.list(year: 2027, state: nil)
        XCTAssertEqual(list.count, 9)
        XCTAssertEqual(day("good_friday", list), CivilDay(2027, 3, 26))
        XCTAssertEqual(day("easter_monday", list), CivilDay(2027, 3, 29))
        XCTAssertEqual(day("ascension", list), CivilDay(2027, 5, 6))
        XCTAssertEqual(day("whit_monday", list), CivilDay(2027, 5, 17))
        XCTAssertEqual(day("unity_day", list), CivilDay(2027, 10, 3))
        XCTAssertNil(day("corpus_christi", list))
    }

    func testStateHolidays2027() {
        let bavaria = PublicHolidays.list(year: 2027, state: .BY)
        XCTAssertEqual(day("corpus_christi", bavaria), CivilDay(2027, 5, 27))
        XCTAssertEqual(day("epiphany", bavaria), CivilDay(2027, 1, 6))
        XCTAssertEqual(day("all_saints", bavaria), CivilDay(2027, 11, 1))
        XCTAssertNil(day("reformation", bavaria))

        let berlin = PublicHolidays.list(year: 2027, state: .BE)
        XCTAssertEqual(day("womens_day", berlin), CivilDay(2027, 3, 8))
        XCTAssertNil(day("corpus_christi", berlin))

        let saxony = PublicHolidays.list(year: 2027, state: .SN)
        XCTAssertEqual(day("repentance", saxony), CivilDay(2027, 11, 17))
        XCTAssertEqual(day("reformation", saxony), CivilDay(2027, 10, 31))

        let brandenburg = PublicHolidays.list(year: 2027, state: .BB)
        XCTAssertEqual(day("easter_sunday", brandenburg), CivilDay(2027, 3, 28))
        XCTAssertEqual(day("whit_sunday", brandenburg), CivilDay(2027, 5, 16))

        XCTAssertEqual(day("childrens_day", PublicHolidays.list(year: 2027, state: .TH)), CivilDay(2027, 9, 20))
        XCTAssertEqual(day("assumption", PublicHolidays.list(year: 2027, state: .SL)), CivilDay(2027, 8, 15))
        XCTAssertEqual(PublicHolidays.holiday(on: CivilDay(2027, 5, 27), state: .NW)?.key, "corpus_christi")
    }

    func testSchoolHolidayFileLoads() throws {
        let file = try XCTUnwrap(SchoolHolidayFile.load())
        XCTAssertEqual(file.year, 2027)
        XCTAssertTrue(file.source.contains("KMK"))
        XCTAssertEqual(file.coveredStates.count, 16)
        XCTAssertEqual(file.coversUntil.flatMap { CivilDay(iso: $0) }, CivilDay(2028, 9, 11))
        // Jede eingetragene Zeit ist ein gültiger Bereich im Jahr 2026/2027/2028.
        for state in file.coveredStates {
            for period in file.periods(for: state) {
                let range = try XCTUnwrap(period.range, "\(state) \(period.from)")
                XCTAssertTrue((2026...2028).contains(range.start.year))
            }
        }
    }

    // MARK: Saldo

    func testBalance() {
        let today = CivilDay(2027, 3, 1)
        let expenses = [
            Expense(title: "Jacke", amountCents: 5990, day: today, category: .clothing, myShare: 50, paidBy: .me),       // +29,95
            Expense(title: "Kita", amountCents: 18200, day: today, category: .childcare, myShare: 50, paidBy: .other),   // −91,00
            Expense(title: "Brille", amountCents: 12000, day: today, category: .health, myShare: 60, paidBy: .me),       // +48,00
            Expense(title: "Abgelehnt", amountCents: 10000, day: today, category: .other, myShare: 0, paidBy: .me, status: .declined),
            Expense(title: "Bezahlt", amountCents: 7000, day: today, category: .other, myShare: 50, paidBy: .other, status: .paid)
        ]
        let balance = ExpenseBalance(expenses)
        XCTAssertEqual(balance.cents, 2995 - 9100 + 4800)
        XCTAssertEqual(balance.cents, -1305)
        XCTAssertEqual(balance.debtor, .me)
        XCTAssertEqual(balance.openCount, 3)

        XCTAssertEqual(ExpenseBalance([expenses[0], expenses[2]]).debtor, .other)
        XCTAssertNil(ExpenseBalance([]).debtor)
        // Kaufmännisch auf Cent: 9,99 € zur Hälfte = 5,00 €.
        XCTAssertEqual(Money2.percent(999, 50), 500)
        XCTAssertEqual(Money2.parse("59,90"), 5990)
        XCTAssertEqual(Money2.parse("1.234,50 €"), 123_450)
        XCTAssertEqual(Money2.parse("12.5"), 1250)
        XCTAssertNil(Money2.parse("abc"))
    }

    // MARK: Kalenderdatei

    func testICSContainsHandovers() {
        let plan = CarePlan(model: .twoTwoFiveFive, start: CivilDay(2027, 3, 1), starter: .me, handoverMinutes: 16 * 60 + 30)
        let changes = PlanCalculator(plan: plan).changeovers(in: .month(2027, 3))
        let ics = CalendarExport.ics(changeovers: changes, names: ParentNames(me: "ich", other: "Jana"),
                                     place: "Kita Sonnenblume, Eingang", stamp: Date(timeIntervalSince1970: 0))
        XCTAssertTrue(ics.hasPrefix("BEGIN:VCALENDAR\r\n"))
        XCTAssertTrue(ics.hasSuffix("END:VCALENDAR\r\n"))
        XCTAssertEqual(ics.components(separatedBy: "BEGIN:VEVENT").count - 1, changes.count)
        XCTAssertEqual(changes.count, 9)
        XCTAssertTrue(ics.contains("DTSTART:20270303T163000"))
        XCTAssertTrue(ics.contains("DTEND:20270303T170000"))
        XCTAssertTrue(ics.contains("Jana"))
        XCTAssertTrue(ics.contains("LOCATION:Kita Sonnenblume\\, Eingang"))
        XCTAssertTrue(ics.contains("DTSTAMP:19700101T000000Z"))
    }

    // MARK: Bericht

    func testReportChecksumPerPage() {
        var data = AppData()
        data.otherParentName = "Jana"
        data.plan = CarePlan(model: .weekly, start: CivilDay(2027, 1, 4), starter: .me, handoverMinutes: 17 * 60)
        data.expenses = (1...60).map { index in
            Expense(title: "Posten \(index)", amountCents: 1000 + index, day: CivilDay(2027, 1, 1 + index % 28), category: .school)
        }
        let calculator = PlanCalculator(plan: data.plan!)
        let report = CareReport(range: .month(2027, 1), sections: Set(CareReport.Section.allCases), data: data,
                                calculator: calculator, names: ParentNames(me: "ich", other: "Jana"))
        let pages = CareReport.paginate(report.lines())
        XCTAssertGreaterThan(pages.count, 1, "60 Posten brauchen mehr als eine Seite")
        let sums = pages.map(CareReport.checksum)
        XCTAssertTrue(sums.allSatisfy { $0.count == 64 && $0.allSatisfy(\.isHexDigit) })
        XCTAssertEqual(Set(sums).count, sums.count)
        XCTAssertEqual(CareReport.checksum(pages[0]), sums[0], "gleicher Text, gleiche Prüfsumme")
        let pdf = report.pdf()
        XCTAssertEqual(String(decoding: pdf.prefix(4), as: UTF8.self), "%PDF")
    }

    // MARK: Datensicherung

    func testBackupRoundTripAndWrongPassword() throws {
        var data = AppData()
        data.otherParentName = "Jana"
        data.children = [Child(name: "Mia")]
        let sealed = try Backup.seal(data, password: "geheim123")
        XCTAssertFalse(String(decoding: sealed, as: UTF8.self).contains("Mia"), "Inhalt ist verschlüsselt")
        let opened = try Backup.open(sealed, password: "geheim123")
        XCTAssertEqual(opened.otherParentName, "Jana")
        XCTAssertEqual(opened.children.first?.name, "Mia")
        XCTAssertThrowsError(try Backup.open(sealed, password: "falsch")) { error in
            XCTAssertEqual(error as? Backup.Failure, .wrongPassword)
        }
    }

    // MARK: Foto-Auswertung

    func testDemoDocumentDecodes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoDocument", withExtension: "json"))
        let analysis = try JSONDecoder().decode(DocumentAnalysis.self, from: Data(contentsOf: url))
        XCTAssertTrue(analysis.isUsable)
        XCTAssertEqual(analysis.events.count, 3)
        XCTAssertEqual(analysis.events.map(\.day), [CivilDay(2027, 3, 16), CivilDay(2027, 3, 18), CivilDay(2027, 3, 19)])
        XCTAssertEqual(analysis.events[1].startMinutes, 19 * 60)
        XCTAssertEqual(analysis.events.map(\.uncertain), [false, true, false])
        XCTAssertNil(analysis.events[2].startMinutes, "ganztägig")
        XCTAssertNil(analysis.proposedExpense(children: [], today: .today))
    }

    func testReceiptBecomesExpense() throws {
        let json = """
        {"document_kind":"receipt","title":"Kassenbon","events":[],"note":"",
         "expense":{"present":true,"merchant":"Sport Huber","date":"2026-12-10","total":59.9,"currency":"EUR",
         "category":"clothing","items":[{"label":"Winterjacke","amount":59.9}],"child_hint":"Leo","uncertain":false,"uncertain_reason":""}}
        """
        let analysis = try JSONDecoder().decode(DocumentAnalysis.self, from: Data(json.utf8))
        let leo = Child(name: "Leo")
        let expense = try XCTUnwrap(analysis.proposedExpense(children: [leo], today: CivilDay(2026, 12, 14)))
        XCTAssertEqual(expense.amountCents, 5990)
        XCTAssertEqual(expense.day, CivilDay(2026, 12, 10))
        XCTAssertEqual(expense.category, .clothing)
        XCTAssertEqual(expense.childIDs, [leo.id])
        XCTAssertEqual(expense.status, .open)
    }

    // MARK: Speicher

    @MainActor
    func testStoreSavesLocallyWithProtection() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let store = DataStore(folder: folder, holidayFile: nil)
        store.update {
            $0.otherParentName = "Jana"
            $0.plan = CarePlan(model: .weekly, start: CivilDay(2027, 3, 1), starter: .me, handoverMinutes: 990)
        }
        let reloaded = DataStore(folder: folder, holidayFile: nil)
        XCTAssertEqual(reloaded.data.otherParentName, "Jana")
        XCTAssertEqual(reloaded.data.plan?.model, .weekly)
        let values = try folder.resourceValues(forKeys: [.isExcludedFromBackupKey])
        XCTAssertEqual(values.isExcludedFromBackup, true, "kein iCloud-Backup des Datenordners")
        reloaded.deleteAll()
        XCTAssertNil(DataStore(folder: folder, holidayFile: nil).data.plan)
    }
}
