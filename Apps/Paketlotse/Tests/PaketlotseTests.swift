import XCTest
import SwiftData
@testable import Paketlotse

final class CarrierTests: XCTestCase {
    func testUniquePatterns() {
        XCTAssertEqual(Carriers.detect("1Z999AA10123456784").map(\.id), ["ups"])
        XCTAssertEqual(Carriers.detect("TBA123456789012").map(\.id), ["amazon"])
        XCTAssertEqual(Carriers.detect("JJD000390007786561239").map(\.id), ["dhl"])
        XCTAssertEqual(Carriers.detect("00340434161234567890").map(\.id), ["dhl"])
        XCTAssertEqual(Carriers.detect("99.60.123456.12345678").map(\.id), ["postch"])
        XCTAssertEqual(Carriers.detect("1234567890123456789012").map(\.id), ["postat"])
    }

    func testUPUPostalNumbers() {
        XCTAssertEqual(Carriers.detect("RR123456785DE").first?.id, "dpag")
        XCTAssertEqual(Carriers.detect("RR123456785AT").map(\.id), ["postat"])
        XCTAssertEqual(Carriers.detect("LX123456785CN").map(\.id), ["other"])
    }

    /// Freigabetest: Bei Überschneidung mehrere Kandidaten, nie still ein falscher Dienst.
    func testAmbiguousNumbersAskUser() {
        XCTAssertGreaterThan(Carriers.detect("01234567890123").count, 1)
        XCTAssertGreaterThan(Carriers.detect("123456789012").count, 1)
        XCTAssertFalse(Carriers.isCertain("123456789012"))
        XCTAssertTrue(Carriers.detect("abc").isEmpty)
    }

    func testNormalizeAndExtract() {
        XCTAssertEqual(Carriers.normalize(" 1z 999-aa1.0123456784 "), "1Z999AA10123456784")
        let mail = "Hallo! Deine Bestellung 4711 ist unterwegs. Sendungsnummer: 0034 0434 1612 3456 7890. Viele Grüße"
        XCTAssertEqual(Carriers.extractNumber(from: mail), "00340434161234567890")
        XCTAssertEqual(Carriers.extractNumber(from: "Tracking: 1Z999AA10123456784"), "1Z999AA10123456784")
    }

    func testTrackingURLContainsNumber() {
        for c in Carriers.all {
            let url = c.trackingURL(for: "1Z999AA10123456784")
            XCTAssertNotNil(url, c.id)
            XCTAssertTrue(url!.absoluteString.contains("1Z999AA10123456784"), c.id)
            XCTAssertTrue(url!.absoluteString.hasPrefix("https://"), c.id)
        }
    }
}

final class LedgerTests: XCTestCase {
    func testOpenSumCountsOnlyUnrefunded() {
        let a = ReturnCase(title: "Kleid", amount: 49.95)
        let b = ReturnCase(title: "Stiefel", amount: 34.95)
        b.sentAt = .now
        let c = ReturnCase(title: "Hemd", amount: 19.99)
        c.sentAt = .now
        c.refundedAt = .now
        XCTAssertEqual(Ledger.openSum([a, b, c]), 84.90, accuracy: 0.001)
        XCTAssertEqual(a.phase, .toSend)
        XCTAssertEqual(b.phase, .waitingRefund)
        XCTAssertEqual(c.phase, .done)
    }

    func testTwoSumsAndNextStep() {
        let a = ReturnCase(title: "Kleid", amount: 49.95, returnBy: Calendar.current.date(byAdding: .day, value: 5, to: .now))
        let b = ReturnCase(title: "Stiefel", amount: 34.95)
        b.sentAt = .now
        b.refundBy = Calendar.current.date(byAdding: .day, value: -1, to: .now)
        XCTAssertEqual(Ledger.toSendSum([a, b]), 49.95, accuracy: 0.001)
        XCTAssertEqual(Ledger.refundPendingSum([a, b]), 34.95, accuracy: 0.001)
        if case .sendBy(_) = Ledger.nextStep(a) {} else { XCTFail("sendBy erwartet") }
        XCTAssertEqual(Ledger.nextStep(b), .refundLate)
        XCTAssertEqual(Ledger.nextStep(ReturnCase(title: "x")), .setDeadline)
    }

    func testDefaultRefundIsFourteenDays() {
        let cal = Calendar(identifier: .gregorian)
        let sent = cal.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 15))!
        let by = Ledger.defaultRefundBy(sentAt: sent, calendar: cal)
        XCTAssertEqual(cal.dateComponents([.day], from: cal.startOfDay(for: sent), to: by).day, 14)
    }

    func testFreeLimit() {
        XCTAssertTrue(Ledger.canAdd(openCount: 4, hasAccess: false))
        XCTAssertFalse(Ledger.canAdd(openCount: 5, hasAccess: false))
        XCTAssertTrue(Ledger.canAdd(openCount: 50, hasAccess: true))
        XCTAssertFalse(Ledger.canAddReturn(openCount: 2, hasAccess: false))
    }

    func testDeliveredGoesToArchive() {
        let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups")
        XCTAssertTrue(s.isOpen)
        s.record(.inTransit)
        s.record(.delivered)
        XCTAssertFalse(s.isOpen)
        XCTAssertEqual(s.events.count, 3)
        XCTAssertEqual(s.events.last?.source, .user)
    }

    func testGrouping() {
        let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups")
        s.expectedDate = Date()
        XCTAssertEqual(Ledger.group(of: s), .today)
        s.record(.pickupReady)
        XCTAssertEqual(Ledger.group(of: s), .pickup)
        s.record(.problem)
        XCTAssertEqual(Ledger.group(of: s), .problem)
        s.pickupCode = ""
        s.record(.attempted)
        XCTAssertEqual(Ledger.group(of: s), .problem)
    }
}

final class ReminderTests: XCTestCase {
    /// Erinnerung an Abholfrist am Vortag, an Rücksendefrist zwei Tage vorher; nichts für Erledigtes.
    func testPlans() {
        let cal = Calendar(identifier: .gregorian)
        let s = Shipment(number: "01234567890123", carrierID: "dpd")
        s.record(.pickupReady)
        s.pickupCode = "123"
        s.pickupDeadline = cal.date(byAdding: .day, value: 5, to: .now)
        let r = ReturnCase(title: "Kleid", amount: 10, returnBy: cal.date(byAdding: .day, value: 10, to: .now))
        let done = ReturnCase(title: "Hemd", amount: 5)
        done.sentAt = .now
        done.refundedAt = .now
        let plans = ReminderPlanner.plans(shipments: [s], returns: [r, done], calendar: cal)
        XCTAssertEqual(plans.count, 2)
        XCTAssertTrue(plans.contains { $0.id.hasPrefix("paket.pick.") })
        XCTAssertTrue(plans.contains { $0.id.hasPrefix("paket.ret.") })
        let onlyPickup = ReminderPlanner.plans(shipments: [s], returns: [r, done], calendar: cal, enabled: [.pickup])
        XCTAssertEqual(onlyPickup.map { String($0.id.prefix(10)) }, ["paket.pick"])
    }
}

private actor FakeCenter: ReminderCenter {
    private var allowed: Bool
    private(set) var planned: [String] = []
    init(allowed: Bool) { self.allowed = allowed }
    func isAuthorized() async -> Bool { allowed }
    func ask() async -> Bool { allowed = true; return true }
    func schedule(id: String, at date: Date, title: String, body: String) async { planned.append(id) }
    func removePending(prefix: String) async { planned.removeAll { $0.hasPrefix(prefix) } }
}

@MainActor
final class WirkungTests: XCTestCase {
    override func setUp() async throws {
        UserDefaults.standard.removeObject(forKey: Prefs.remindersKey)
        for k in ReminderPlanner.Kind.allCases { UserDefaults.standard.removeObject(forKey: k.key) }
    }

    private func day(_ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: .now) ?? .now }

    /// P1: Neuinstallation, erste Rücksendung mit Frist in 10 Tagen, erlauben → genau eine geplante Mitteilung.
    func testFirstReturnIsPlannedAfterPermission() async throws {
        let container = try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let center = FakeCenter(allowed: false)
        context.insert(ReturnCase(title: "Kleid", amount: 50, returnBy: day(10)))
        try context.save()
        await ReminderPlanner.askAndRefresh(context, center: center)
        let planned = await center.planned
        XCTAssertEqual(planned.count, 1)
        XCTAssertTrue(planned.first?.hasPrefix("paket.ret.") ?? false)
        withExtendedLifetime(container) {}
    }

    /// P1: Jede Angabe, die eine Erinnerung ändert, ändert auch den Vergleichswert der Startansicht.
    func testEveryRelevantChangeTriggersReplanning() {
        let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups")
        let r = ReturnCase(title: "Kleid", amount: 50)
        r.sentAt = .now
        r.refundBy = day(14)
        func plans() -> [ReminderPlanner.Plan] { ReminderPlanner.plans(shipments: [s], returns: [r]) }
        var last = plans()
        func changed(_ what: String, _ change: () -> Void) {
            change()
            XCTAssertNotEqual(plans(), last, what)
            last = plans()
        }
        changed("Liefertag") { s.expectedDate = day(3) }
        XCTAssertTrue(last.contains { $0.id.hasPrefix("paket.exp.") })
        changed("Name") { s.title = "Schuhe" }
        changed("Betrag") { r.amount = 60 }
        s.pickupDeadline = day(5)
        changed("Abholcode") { s.pickupCode = "123" }
        XCTAssertTrue(last.contains { $0.id.hasPrefix("paket.pick.") })
    }

    /// P2: Eine Telefonnummer wird nie ohne Tippen übernommen.
    func testPhoneNumberIsNeverTakenAutomatically() {
        XCTAssertFalse(Carriers.isCertain("0171 2345678"))
        XCTAssertNil(Carriers.autoPick("Tel. 0171 2345678", isBarcode: false))
        XCTAssertFalse(Carriers.isCertain("123456789012345"))
        XCTAssertFalse(Carriers.isCertain("12345678901234567890"))
        XCTAssertTrue(Carriers.isCertain("00340434161234567890"))
        XCTAssertEqual(Carriers.autoPick("1Z999AA10123456784", isBarcode: false), "1Z999AA10123456784")
        XCTAssertEqual(Carriers.autoPick("12345678901", isBarcode: true), "12345678901")
    }

    /// P3
    func testMoreNumberFormats() {
        XCTAssertEqual(Carriers.detect("H1001234567890123456").map(\.id), ["hermes"])
        XCTAssertTrue(Carriers.isCertain("H1001234567890123456"))
        XCTAssertEqual(Carriers.detect("DE1234567890").map(\.id), ["amazon"])
        XCTAssertEqual(Carriers.detect("ZT4X1A2B").map(\.id), ["gls"])
        XCTAssertFalse(Carriers.isCertain("ZT4X1A2B"))
    }

    /// N2: Heute als „In Zustellung“ eingetragen → heute, auch wenn der erwartete Tag gestern war. Ein alter Eintrag bleibt überfällig.
    func testOutForDeliveryTodayBeatsOldDate() {
        let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups")
        s.expectedDate = day(-1)
        XCTAssertEqual(Ledger.group(of: s), .overdue)
        s.record(.outForDelivery)
        XCTAssertEqual(Ledger.group(of: s), .today)
        s.expectedDate = nil
        XCTAssertEqual(Ledger.group(of: s), .today)

        let old = Shipment(number: "1Z999AA10123456784", carrierID: "ups")
        old.expectedDate = day(-1)
        old.record(.outForDelivery, at: day(-1))
        XCTAssertEqual(Ledger.group(of: old), .overdue)
    }

    /// N1: Nummern mit Leerzeichen, wie sie auf Etiketten und in Mails stehen.
    func testSpacedNumbersAreFoundWhole() {
        func check(_ text: String, _ number: String, _ service: String, line: UInt = #line) {
            XCTAssertEqual(Carriers.fieldText(from: text), number, line: line)
            XCTAssertEqual(Carriers.detect(Carriers.fieldText(from: text)).first?.id, service, line: line)
        }
        check("1Z 999 AA1 01 2345 6784", "1Z999AA10123456784", "ups")
        check("Dein Paket 1Z 999 AA1 01 2345 6784 ist unterwegs", "1Z999AA10123456784", "ups")
        check("RR 123 456 785 DE", "RR123456785DE", "dpag")
        check("Lieferung am 21.12.2026 0034 0434 1612 3456 7890", "00340434161234567890", "dhl")
        check("21.12.2026, 14:30 Uhr: JJD 0003 9000 7786 5612 39", "JJD000390007786561239", "dhl")
        // Kein Muster: der ganze Text bleibt stehen, kein Bruchstück.
        XCTAssertEqual(Carriers.fieldText(from: "  Bestellung AB-7  "), "Bestellung AB-7")
        XCTAssertNil(Carriers.extractNumber(from: "Lieferung am 21.12.2026"))
    }

    /// M1: Aus Adressen, Telefon-, Konto- und Umsatzsteuernummern wird nie von selbst eine Sendung.
    func testAddressLinesAreNeverTaken() {
        for line in ["HAUPTSTRASSE 3 STIEGE 2 TOP 14", "3 STUTTGART WEST", "WEG 3 SALZBURG 5020 TOP 12", "1 ZIMMERMANNSTRASSE 12",
                     "HAUS 1Z WOHNUNG 12 3456 789", "TOP 3S 12 34 56 78 90 12", "99084 ERFURT 0361 1234567", "DE 10115 BERLIN",
                     "AT-1010 WIEN STIEGE 3 TOP 12", "UST DE 811128135 HR 1234", "IBAN DE12 3456 7890", "H 12 GARTENHAUS 3",
                     "NR 123456789 DE", "99 STUFEN 1234 5678 9012 3456 78", "30 SEESTRASSE 3 SEEBACH 77889 12345"] {
            XCTAssertNil(Carriers.autoPick(line, isBarcode: false), line)
        }
        for line in ["HAUPTSTRASSE 3 STIEGE 2 TOP 14", "3 STUTTGART WEST"] { XCTAssertNil(Carriers.extractNumber(from: line), line) }
    }

    /// M1: Das Wort davor klebt nicht mehr an der Nummer; je Dienst eine Nummer mit Text davor.
    func testLabelWordsAreSeparatedFromTheNumber() {
        let cases: [(String, String, String)] = [
            ("Sendungsnummer 0123 4567 8901 23", "01234567890123", "dpd"),
            ("Paketnummer 0034 0434 1612 3456 7890", "00340434161234567890", "dhl"),
            ("Sendung RR 123 456 785 DE", "RR123456785DE", "dpag"),
            ("Hermes H 1001 2345 6789 0123 456", "H1001234567890123456", "hermes"),
            ("GLS Track ID ZT4X1A2B", "ZT4X1A2B", "gls"),
            ("UPS 1Z 999 AA1 01 2345 6784", "1Z999AA10123456784", "ups"),
            ("FedEx 1234 5678 9012 345", "123456789012345", "fedex"),
            ("Amazon TBA 123 456 789 012", "TBA123456789012", "amazon"),
            ("Post RR123456785AT", "RR123456785AT", "postat"),
            ("Die Post 99.60.123456.12345678", "996012345612345678", "postch"),
            ("PostNL 3S ABCD 123 456 789", "3SABCD123456789", "postnl"),
            ("Tracking LX123456785CN", "LX123456785CN", "other")]
        for (text, number, service) in cases {
            XCTAssertEqual(Carriers.extractNumber(from: text), number, text)
            XCTAssertEqual(Carriers.detect(number).first?.id, service, text)
        }
        XCTAssertTrue(Carriers.isCertain("3SABCD123456789"))
        XCTAssertFalse(Carriers.isCertain("3SDEVC1234567"))
        XCTAssertTrue(Carriers.hasValidS10Check("RR123456785DE"))
        XCTAssertFalse(Carriers.hasValidS10Check("RR123456789DE"))
    }

    /// M2: Ein neuer Termin geht einem alten „In Zustellung“ vor.
    func testNewDateBeatsOldOutForDelivery() {
        let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups")
        s.record(.outForDelivery, at: day(-1))
        XCTAssertEqual(Ledger.group(of: s), .overdue)
        s.expectedDate = day(0)
        XCTAssertEqual(Ledger.group(of: s), .today)
        s.expectedDate = day(1)
        XCTAssertEqual(Ledger.group(of: s), .onTheWay)
        s.expectedDate = day(-1)
        XCTAssertEqual(Ledger.group(of: s), .overdue)
    }

    /// M4: „Alle Daten löschen“ setzt auch die Einstellungen zurück.
    func testDeleteAllResetsSettings() throws {
        let suite = "test.reset.\(UUID().uuidString)"
        let store = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { store.removePersistentDomain(forName: suite) }
        let keys = [AppLang.key, Prefs.appearanceKey, Prefs.remindersKey] + ReminderPlanner.Kind.allCases.map(\.key)
        for key in keys { store.set("x", forKey: key) }
        Ledger.resetSettings(store)
        for key in keys { XCTAssertNil(store.object(forKey: key), key) }
    }

    /// N3: Frist morgen, jetzt 15 Uhr: Die Vortags-Erinnerung um 9 Uhr ist vorbei, es bleibt genau eine in der Zukunft.
    func testShortDeadlineStillGetsReminder() throws {
        let cal = Calendar.current
        let now = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 21, hour: 15)))
        let tomorrow = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 22, hour: 12)))
        let s = Shipment(number: "01234567890123", carrierID: "dpd")
        s.record(.pickupReady, at: now)
        s.pickupCode = "123"
        s.pickupDeadline = tomorrow
        let plans = ReminderPlanner.plans(shipments: [s], returns: [], calendar: cal, now: now)
        XCTAssertEqual(plans.count, 1)
        XCTAssertEqual(plans.first?.date, cal.date(from: DateComponents(year: 2026, month: 12, day: 22, hour: 9)))
        XCTAssertEqual(plans.first?.body, T("remind.pickup.today", tomorrow.shortDay))

        let r = ReturnCase(title: "Kleid", amount: 10, returnBy: tomorrow)
        let back = ReminderPlanner.plans(shipments: [], returns: [r], calendar: cal, now: now)
        XCTAssertEqual(back.map(\.date), [cal.date(from: DateComponents(year: 2026, month: 12, day: 21, hour: 18))])

        // Frist heute, 19 Uhr: Es gibt keinen Zeitpunkt mehr, die App sagt das statt still nichts zu tun.
        let late = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 22, hour: 19)))
        XCTAssertNil(ReminderPlanner.pickupDate(tomorrow, now: late, calendar: cal))
        XCTAssertTrue(ReminderPlanner.plans(shipments: [s], returns: [r], calendar: cal, now: late).isEmpty)
    }

    /// „Alle Daten löschen“ lässt keine Sendung und keine Rücksendung übrig.
    func testDeleteAllLeavesNothing() throws {
        let container = try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        DemoData.seed(into: container.mainContext)
        XCTAssertEqual(try container.mainContext.fetchCount(FetchDescriptor<Shipment>()), 5)
        Ledger.deleteAll(in: container.mainContext)
        XCTAssertEqual(try container.mainContext.fetchCount(FetchDescriptor<Shipment>()), 0)
        XCTAssertEqual(try container.mainContext.fetchCount(FetchDescriptor<ReturnCase>()), 0)
    }

    /// N5: Der Betrag gilt so, wie er im Feld steht.
    func testAmountInput() {
        XCTAssertEqual(MoneyInput.value("49,95"), 49.95)
        XCTAssertEqual(MoneyInput.value("49.95"), 49.95)
        XCTAssertEqual(MoneyInput.value("1.299,00 €"), 1299)
        XCTAssertEqual(MoneyInput.value("1,299.00"), 1299)
        XCTAssertEqual(MoneyInput.value("1.299"), 1299)
        XCTAssertEqual(MoneyInput.value("20"), 20)
        XCTAssertNil(MoneyInput.value(""))
        XCTAssertEqual(MoneyInput.value(MoneyInput.text(49.95)), 49.95)
    }

    /// D3: Sätze statt Zähler, Einzahl und Mehrzahl.
    func testHeadlineSentences() {
        let shoes = Shipment(number: "1Z999AA10123456784", carrierID: "ups", title: "Laufschuhe")
        shoes.expectedDate = .now
        let jacket = Shipment(number: "01234567890123", carrierID: "dpd", title: "Jacke")
        jacket.record(.pickupReady)
        jacket.pickupCode = "1"
        jacket.pickupDeadline = day(6)
        XCTAssertEqual(HeadlineText.make(open: [shoes, jacket]).title, T("head.today.one", "Laufschuhe"))
        XCTAssertEqual(HeadlineText.make(open: [shoes, jacket]).second, T("head.pickup.days", "Jacke", 6))
        jacket.pickupDeadline = day(1)
        XCTAssertEqual(HeadlineText.make(open: [jacket]).second, T("head.pickup.day", "Jacke"))
        let book = Shipment(number: "1Z999AA10123456785", carrierID: "ups", title: "Buch")
        book.expectedDate = .now
        XCTAssertEqual(HeadlineText.make(open: [shoes, book]).title, T("head.today.many", 2))
        XCTAssertEqual(HeadlineText.make(open: []).title, T("head.none"))
    }

    /// O1: Gestern im Wagen, nicht gekommen, heute wieder unterwegs: ein Tipp schreibt einen zweiten Eintrag für heute.
    func testOutForDeliveryCanBeRecordedAgainToday() {
        let s = Shipment(number: "00340434161234567890", carrierID: "dhl", createdAt: day(-3))
        s.expectedDate = day(-1)
        s.record(.outForDelivery, at: day(-1))
        XCTAssertEqual(Ledger.group(of: s), .overdue)
        XCTAssertTrue(s.canRepeatDelivery())
        // Genau das tut die Taste „Heute wieder in Zustellung“.
        s.record(.outForDelivery)
        XCTAssertEqual(Ledger.group(of: s), .today)
        XCTAssertEqual(s.events.filter { $0.status == .outForDelivery }.count, 2)
        XCTAssertFalse(s.canRepeatDelivery(), "heute schon eingetragen")
        s.record(.delivered)
        XCTAssertFalse(s.canRepeatDelivery())
    }

    func testRepeatIsOnlyOfferedForDelivery() {
        let s = Shipment(number: "00340434161234567890", carrierID: "dhl", createdAt: day(-3))
        s.record(.inTransit, at: day(-1))
        XCTAssertFalse(s.canRepeatDelivery())
        s.record(.pickupReady, at: day(-1))
        XCTAssertFalse(s.canRepeatDelivery())
    }

    /// D2: Bei „Noch 6 Tage“ sind genau sechs Löcher gefüllt.
    func testHolesCountTheDays() {
        XCTAssertEqual(DayHoles.make(start: day(-1), deadline: day(6)), DayHoles(total: 7, left: 6))
        XCTAssertEqual(DayHoles.make(start: day(-7), deadline: day(0)), DayHoles(total: 7, left: 1))
        XCTAssertEqual(DayHoles.make(start: day(0), deadline: day(14)), DayHoles(total: 14, left: 14))
        XCTAssertNil(DayHoles.make(start: nil, deadline: day(6)))
        XCTAssertNil(DayHoles.make(start: day(-3), deadline: nil))
        XCTAssertNil(DayHoles.make(start: day(-8), deadline: day(-1)), "Frist vorbei")
        XCTAssertNil(DayHoles.make(start: day(0), deadline: day(30)), "zu viele zum Zählen")
        // Mit den Werten, die die App selbst setzt.
        let s = Shipment(number: "01234567890123", carrierID: "dpd", createdAt: day(-4))
        s.record(.pickupReady, at: day(-1))
        s.pickupDeadline = day(6)
        XCTAssertEqual(s.pickupHoles(), DayHoles(total: 7, left: 6))
        XCTAssertTrue(s.deadlineLine().contains(T("slip.days", 6)))
    }

    /// D5: Die Hausnummer steht nie allein in einer Zeile.
    func testHouseNumberStaysWithTheStreet() {
        let s = Shipment(number: "01234567890123", carrierID: "dpd")
        s.pickupAddress = "Packstation 127, Lindenstraße 4"
        XCTAssertEqual(s.placeText, "Packstation\u{00A0}127, Lindenstraße\u{00A0}4")
    }

    /// Ein Stand heißt überall gleich.
    func testStatusHasOneName() { XCTAssertEqual(T("route.out"), T("status.outForDelivery")) }

    /// D3: „Packstation“ steht nur einmal, auch wenn die Adresse schon damit beginnt.
    func testPlaceIsNamedOnce() {
        let s = Shipment(number: "01234567890123", carrierID: "dpd")
        s.pickupPlace = .packstation
        s.pickupAddress = T("place.packstation") + " 127"
        XCTAssertEqual(s.placeLine, T("place.packstation") + " 127")
        s.pickupAddress = "Lindenstraße 4"
        XCTAssertEqual(s.placeLine, T("place.packstation") + " · Lindenstraße 4")
        s.pickupAddress = ""
        XCTAssertEqual(s.placeLine, T("place.packstation"))
    }

    /// D5: Der nächste Schritt nennt genau ein Datum.
    func testReturnRowNamesOneStep() {
        let by = day(9)
        XCTAssertEqual(ReturnRow.text(ReturnCase(title: "Kleid", amount: 10, returnBy: by)), T("returns.next.send", by.shortDay))
        let sent = ReturnCase(title: "Stiefel", amount: 10, returnBy: by)
        sent.sentAt = day(-4)
        sent.refundBy = day(10)
        XCTAssertEqual(ReturnRow.text(sent), T("returns.next.refund", day(10).shortDay))
    }

    /// P6
    func testFreeFeaturesAreMarkedFree() {
        let rows = AppRecipe.paywall.benefits
        for key in ["paywall.b.reminders", "paywall.b.noads"] {
            XCTAssertEqual(rows.first { $0.text == T(key) }?.freeValue, "✓", key)
        }
    }
}
