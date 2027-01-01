import XCTest
import SwiftData
import SwiftUI
import UIKit
import PhotoCoreShared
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
    /// Oben steht nur Geld, das wirklich noch kommt: abgeschickt und nicht erstattet. Es ist die Summe der halbfetten Beträge.
    func testSumCountsOnlySentAndUnrefunded() {
        let a = ReturnCase(title: "Kleid", amount: 49.95)
        let b = ReturnCase(title: "Stiefel", amount: 34.95)
        b.sentAt = .now
        let c = ReturnCase(title: "Hemd", amount: 19.99)
        c.sentAt = .now
        c.refundedAt = .now
        XCTAssertEqual(Ledger.refundPendingSum([a, b, c]), 34.95, accuracy: 0.001)
        XCTAssertEqual(a.phase, .toSend)
        XCTAssertEqual(b.phase, .waitingRefund)
        XCTAssertEqual(c.phase, .done)
    }

    func testSumAndNextStep() {
        let a = ReturnCase(title: "Kleid", amount: 49.95, returnBy: Calendar.current.date(byAdding: .day, value: 5, to: .now))
        let b = ReturnCase(title: "Stiefel", amount: 34.95)
        b.sentAt = .now
        b.refundBy = Calendar.current.date(byAdding: .day, value: -1, to: .now)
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
    /// In der Mitteilungszentrale zu sehen.
    private(set) var delivered: [String] = []
    init(allowed: Bool) { self.allowed = allowed }
    func isAuthorized() async -> Bool { allowed }
    func ask() async -> Bool { allowed = true; return true }
    func schedule(id: String, at date: Date, title: String, body: String) async { planned.append(id) }
    func removePending(prefix: String) async { planned.removeAll { $0.hasPrefix(prefix) } }
    func removeDelivered(prefix: String) async { delivered.removeAll { $0.hasPrefix(prefix) } }
    /// Die Uhrzeit ist da: Alles Geplante ist zugestellt.
    func zustellen() { delivered += planned; planned = [] }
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
        let keys = [AppLang.key, Prefs.appearanceKey, Prefs.remindersKey, Prefs.bandGesehenKey] + ReminderPlanner.Kind.allCases.map(\.key)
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
        XCTAssertEqual(try container.mainContext.fetchCount(FetchDescriptor<Shipment>()), 11)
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

    /// D5: Die Hausnummer steht nie allein in einer Zeile.
    func testHouseNumberStaysWithTheStreet() {
        let s = Shipment(number: "01234567890123", carrierID: "dpd")
        s.pickupAddress = "Packstation 127, Lindenstraße 4"
        XCTAssertEqual(s.placeText, "Packstation\u{00A0}127, Lindenstraße\u{00A0}4")
    }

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
        let schritt = RetourenSchritt(ReturnCase(title: "Kleid", amount: 10, returnBy: by))
        XCTAssertEqual(schritt.lage.text, T("returns.next.send", by.shortDay))
        XCTAssertEqual(schritt.zeile.text, T("returns.step.by") + " " + by.shortDay)
        let sent = ReturnCase(title: "Stiefel", amount: 10, returnBy: by)
        sent.sentAt = day(-4)
        sent.refundBy = day(10)
        // Vierzehn Tage nach dem Abschicken hat die App gerechnet, ein anderer Tag stammt vom Nutzer.
        XCTAssertEqual(RetourenSchritt(sent).zeile.text, T("returns.refund.about", day(10).dayMonth))
        sent.refundBy = day(7)
        XCTAssertEqual(RetourenSchritt(sent).lage.text, T("returns.refund.by", day(7).shortDay))
        XCTAssertEqual(RetourenSchritt(sent).zeile.text, T("returns.refund.by", day(7).shortDay))
    }

    /// P6, D6: Was gratis ist, steht nicht als Vorteil von Plus in der Tabelle, sondern im Satz darunter. Jede Zeile zeigt einen echten Unterschied.
    func testFreeFeaturesAreMarkedFree() {
        let seite = AppRecipe.paywall
        XCTAssertEqual(seite.benefits.map(\.text), [T("paywall.b.unlimited"), T("paywall.b.returns")])
        for zeile in seite.benefits { XCTAssertNotEqual(zeile.freeValue, zeile.premiumValue, zeile.text) }
        XCTAssertEqual(seite.freeNote, T("paywall.free"))
    }
}

/// Was auf Start, Abholen, Retouren und im Archiv steht.
@MainActor
final class AnzeigeTests: XCTestCase {
    private func day(_ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: .now) ?? .now }

    private func sendung(_ name: String, _ stand: ShipmentStatus = .added, erwartet: Int? = nil, seit: Int = 1) -> Shipment {
        let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups", title: name, createdAt: day(-seit))
        if stand != .added { s.record(stand, at: stand == .outForDelivery ? .now : day(-seit)) }
        s.expectedDate = erwartet.map { day($0) }
        return s
    }

    private func abholung(_ name: String, frist: Int?, code: String = "482913") -> Shipment {
        let s = sendung(name, .pickupReady)
        s.pickupCode = code
        s.pickupDeadline = frist.map { day($0) }
        return s
    }

    private func start(_ liste: [Shipment]) -> StartInhalt { StartInhalt.make(open: liste) }

    // MARK: Blickfang

    /// Heute geht vor Abholen, Abholen vor Problem, Problem vor der bloßen Zahl.
    func testHeadFollowsTheRules() {
        let heute = sendung("Schuhe", .outForDelivery), jacke = abholung("Jacke", frist: 6)
        let problem = sendung("Bett", .problem), rest = sendung("Kabel")
        XCTAssertEqual(start([rest, problem, jacke, heute]).kopf, .heute([heute]))
        XCTAssertEqual(start([rest, problem, jacke]).kopf, .abholen(jacke))
        XCTAssertEqual(start([rest, problem]).kopf, .ausnahme(problem))
        XCTAssertEqual(start([rest]).kopf, .offen(1))
        XCTAssertEqual(start([]).kopf, .leer)
    }

    func testSeveralParcelsTodayShareOneHead() {
        let a = sendung("A", .outForDelivery, seit: 3), b = sendung("B", erwartet: 0, seit: 2)
        let inhalt = start([b, a])
        XCTAssertEqual(inhalt.kopf, .heute([a, b]))
        XCTAssertTrue(inhalt.unterwegs.isEmpty)
    }

    /// Unter mehreren Ausnahmen gehört der Kopf der ältesten, auch wenn sie „nur“ überfällig ist.
    func testOldestExceptionLeads() {
        let neu = sendung("Neu", .problem, seit: 1), alt = sendung("Alt", .added, erwartet: -4, seit: 9)
        XCTAssertEqual(start([neu, alt]).kopf, .ausnahme(alt))
        XCTAssertEqual(start([neu, alt]).ausnahmen, [neu])
    }

    /// Was im Kopf steht, steht nicht noch einmal in der Liste; jede offene Sendung ist genau einmal da.
    func testNothingIsShownTwiceOrLost() {
        let alle = [sendung("Schuhe", .outForDelivery), abholung("Jacke", frist: 6), abholung("Kaffee", frist: 2), abholung("Tinte", frist: nil),
                    sendung("Bett", .problem), sendung("Spiel", .delayed), sendung("Buch", erwartet: 1), sendung("Kabel")]
        for liste in [alle, Array(alle.dropFirst()), Array(alle.dropFirst(4)), Array(alle.suffix(2))] {
            let i = start(liste)
            let imKopf: Int
            switch i.kopf {
            case .heute(let h): imKopf = h.count
            case .abholen, .ausnahme: imKopf = 1
            case .offen, .leer: imKopf = 0
            }
            XCTAssertEqual(imKopf + (i.abholung == nil ? 0 : 1) + i.weitereAbholungen + i.ausnahmen.count + i.unterwegs.count, liste.count)
        }
    }

    // MARK: Reihenfolge und Fristen

    /// Nur die nächste Abholung zeigt auf dem Start ihren Code, die übrigen sind „weitere“.
    func testOnlyTheNextPickupIsListed() {
        let spaet = abholung("Spät", frist: 9), bald = abholung("Bald", frist: 2), ohne = abholung("Ohne", frist: nil)
        let mitHeute = start([sendung("Schuhe", .outForDelivery), spaet, ohne, bald])
        XCTAssertEqual(mitHeute.abholung, bald)
        XCTAssertEqual(mitHeute.weitereAbholungen, 2)
        let ohneHeute = start([spaet, ohne, bald])
        XCTAssertEqual(ohneHeute.kopf, .abholen(bald))
        XCTAssertNil(ohneHeute.abholung)
        XCTAssertEqual(ohneHeute.weitereAbholungen, 2)
    }

    func testPickupOrder() {
        let vorbei = abholung("Vorbei", frist: -1), ohne = abholung("Ohne", frist: nil), spaet = abholung("Spät", frist: 9), heute = abholung("Heute", frist: 0)
        XCTAssertEqual(Ledger.abholfolge([vorbei, ohne, spaet, heute]).map(\.title), ["Heute", "Spät", "Ohne", "Vorbei"])
    }

    /// Probleme oben, dann mit Tag aufsteigend, dann ohne Tag, neueste zuerst.
    func testListOrder() {
        let i = start([sendung("Schuhe", .outForDelivery), sendung("alt", seit: 8), sendung("neu", seit: 1), sendung("Montag", erwartet: 5),
                       sendung("morgen", erwartet: 1), sendung("überfällig", erwartet: -2), sendung("Versuch", .attempted), sendung("verzögert", .delayed),
                       sendung("Problem", .problem)])
        XCTAssertEqual(i.ausnahmen.map(\.title), ["Problem", "verzögert", "Versuch", "überfällig"])
        XCTAssertEqual(i.unterwegs.map(\.title), ["morgen", "Montag", "neu", "alt"])
    }

    func testDeadlineStates() {
        XCTAssertEqual(Frist(nil), .keine)
        XCTAssertEqual(Frist(day(6)), .laeuft(6))
        XCTAssertEqual(Frist(day(0)), .letzterTag)
        XCTAssertEqual(Frist(day(-1)), .vorbei)
        XCTAssertFalse(Frist(day(3)).knapp)
        XCTAssertTrue(Frist(day(2)).knapp)
        XCTAssertTrue(Frist(day(0)).knapp)
        XCTAssertFalse(Frist(nil).knapp)
    }

    /// Ein Feld je Tag von heute bis zur Frist; über acht nur zwei Beschriftungen, über vierzehn kein Band.
    func testBandHasOneFieldPerDay() {
        XCTAssertEqual(FristBand.make(bis: day(6))?.tage.count, 7)
        XCTAssertEqual(FristBand.make(bis: day(0))?.tage.count, 1)
        XCTAssertEqual(FristBand.make(bis: day(6))?.jederTagBeschriftet, true)
        XCTAssertEqual(FristBand.make(bis: day(7))?.jederTagBeschriftet, true)
        XCTAssertEqual(FristBand.make(bis: day(8))?.jederTagBeschriftet, false)
        XCTAssertEqual(FristBand.make(bis: day(13))?.tage.count, 14)
        XCTAssertNil(FristBand.make(bis: day(14)))
        XCTAssertNil(FristBand.make(bis: day(-1)))
        let band = FristBand.make(bis: day(6))
        XCTAssertTrue(band?.tage.last.map { Calendar.current.isDate($0, inSameDayAs: day(6)) } ?? false)
    }

    // MARK: Fehlende Daten

    /// Ohne eingetragenen Tag gibt es weder Fristsatz noch Band, und nichts davon wird vorgelesen.
    func testMissingDeadlineIsNeverInvented() {
        let s = abholung("Jacke", frist: nil, code: "")
        XCTAssertNil(s.fristSatz())
        XCTAssertNil(s.fristKurz())
        XCTAssertNil(FristBand.make(bis: s.pickupDeadline))
        XCTAssertEqual(s.vorlesenAbholung(), ["Jacke", T("ticket.noCode"), T("place.packstation")].joined(separator: ", "))
        XCTAssertTrue(ReminderPlanner.plans(shipments: [s], returns: []).isEmpty)
        XCTAssertNil(s.pickupDeadline)
    }

    /// Das Wort links sagt, wann etwas kommt oder was damit ist, in fester Folge; ohne Tag steht nie „kein Termin“ da.
    func testRowTextNamesWhatIsKnown() {
        XCTAssertEqual(sendung("a", .inTransit).wann(), .unterwegs)
        XCTAssertEqual(sendung("a").wann(), .neu)
        XCTAssertEqual(sendung("a", .inTransit, erwartet: 1).wann(), .morgen)
        XCTAssertEqual(sendung("a", .inTransit, erwartet: 5).wann().text, day(5).shortDay)
        XCTAssertEqual(sendung("a", erwartet: 0).wann(), .heute)
        XCTAssertEqual(sendung("a", .delayed, erwartet: 5).wann(), .klaeren)
        XCTAssertEqual(sendung("a", .delayed, erwartet: 5).ausnahmeWort(), T("status.delayed"))
        XCTAssertEqual(sendung("a", erwartet: -1).wann(), .klaeren)
        XCTAssertEqual(sendung("a", erwartet: -1).ausnahmeWort(), T("start.overdue"))
        XCTAssertEqual(sendung("a", .inTransit).ausnahmeWort(), "")
        let ohneName = sendung("", .inTransit)
        XCTAssertEqual(ohneName.displayTitle, "UPS ···6784")
        XCTAssertEqual(ohneName.vorlesen(), T("status.inTransit") + ", UPS ···6784")
        XCTAssertEqual(sendung("Kinderbett", .problem).vorlesen(), T("start.when.check") + ", Kinderbett, UPS, " + T("status.problem") + ", " + T("row.look", "UPS"))
        XCTAssertEqual(sendung("Buch", .inTransit, erwartet: 1).vorlesen(), T("day.tomorrow").grossAmAnfang + ", Buch, UPS")
        XCTAssertTrue(abholung("Jacke", frist: 3).vorlesen().hasPrefix(T("tab.pickup") + ", Jacke, "))
    }

    func testPickupIsReadAloudCompletely() {
        let s = abholung("Jacke", frist: 6)
        s.pickupAddress = "Packstation 127, Lindenstraße 4"
        XCTAssertEqual(s.vorlesenAbholung(), ["Jacke", T("pickup.code.spoken", "4 8 2 9 1 3"), "Packstation 127, Lindenstraße 4",
                                              T("pickup.by", day(6).fullDay), T("slip.days", 6)].joined(separator: ", "))
        XCTAssertEqual(s.placeShort, "Packstation 127")
        s.pickupAddress = ""
        XCTAssertEqual(s.placeShort, T("place.packstation"))
    }

    func testCodeIsGroupedOnlyForSixDigits() {
        func code(_ t: String) -> String { abholung("a", frist: 1, code: t).codeText }
        XCTAssertEqual(code("482913"), "482 913")
        XCTAssertEqual(code(" 482 913 "), "482 913")
        XCTAssertEqual(code("7 041 556"), "7 041 556")
        XCTAssertEqual(code("GX4 92K"), "GX4 92K")
        XCTAssertEqual(code("  "), "")
    }

    /// Der aktuelle Stand steht oben, der Verlauf zeigt nur, was davor war.
    func testHistoryLeavesOutTheCurrentState() {
        let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups", createdAt: day(-3))
        XCTAssertTrue(s.frueher.isEmpty)
        s.record(.inTransit, at: day(-2))
        s.record(.outForDelivery)
        XCTAssertEqual(s.frueher.map(\.status), [.inTransit, .added])
    }

    /// Eine Schreibweise überall: UPS wie auf dem Etikett, Weltpost in Dreiern, alle anderen in Vierern. Gespeichert wird ohne Leerzeichen.
    func testNumberIsGroupedForReadingOnly() {
        XCTAssertEqual(Carriers.grouped("1Z999AA10123456784"), "1Z 999 AA1 01 2345 6784")
        XCTAssertEqual(Carriers.grouped("1Z999AA10123456784", dienst: "ups"), "1Z 999 AA1 01 2345 6784")
        XCTAssertEqual(Carriers.grouped("RR123456785DE", dienst: "dpag"), "RR 123 456 785 DE")
        XCTAssertEqual(Carriers.grouped("01505012345678", dienst: "dpd"), "0150 5012 3456 78")
        XCTAssertEqual(Carriers.grouped("00340434161234564418", dienst: "dhl"), "0034 0434 1612 3456 4418")
        for nummer in ["1Z999AA10123456784", "RR123456785DE", "01505012345678", "H1001234567890123456"] {
            XCTAssertEqual(Carriers.normalize(Carriers.grouped(nummer)), nummer)
            XCTAssertEqual(Shipment(number: Carriers.grouped(nummer), carrierID: "ups").number, nummer)
        }
        XCTAssertEqual(Carriers.grouped(""), "")
    }

    // MARK: Retouren

    /// Die Summe zählt nur Abgeschicktes. Sie steht oben, wenn nichts anderes zu tun ist, sonst ab zwei abgeschickten unter den Zeilen.
    func testReturnsHeadShowsOnlyMoneyOnItsWay() {
        let kleid = ReturnCase(title: "Kleid", amount: 49.95, returnBy: day(5))
        let stiefel = ReturnCase(title: "Stiefel", amount: 89.95), hoerer = ReturnCase(title: "Kopfhörer", amount: 79.90)
        for r in [stiefel, hoerer] {
            r.sentAt = day(-1)
            r.refundBy = day(10)
        }
        let hemd = ReturnCase(title: "Hemd", amount: 19.99)
        hemd.sentAt = day(-9)
        hemd.refundedAt = day(-2)
        XCTAssertEqual(RetourenKopf.make([kleid, stiefel, hemd]), .schicken(kleid))
        XCTAssertNil(RetourenKopf.summenZeile([kleid, stiefel, hemd]), "eine einzelne steht schon mit ihrem Betrag da")
        XCTAssertEqual(RetourenKopf.summenZeile([kleid, stiefel, hoerer, hemd]), 169.85.money())
        guard case .summe(let betrag, let anzahl) = RetourenKopf.make([stiefel, hoerer, hemd]) else { return XCTFail("Summe erwartet") }
        XCTAssertEqual(betrag, 169.85, accuracy: 0.001)
        XCTAssertEqual(anzahl, 2)
        XCTAssertNil(RetourenKopf.summenZeile([stiefel, hoerer, hemd]), "steht schon oben")
        XCTAssertEqual(RetourenKopf.make([hemd]), .leer)
        XCTAssertEqual(RetourenKopf.make([]), .leer)
        // Abgeschickt, aber ohne Betrag: keine Summe von null.
        stiefel.amount = 0
        hoerer.amount = 0
        XCTAssertNil(RetourenKopf.summenZeile([kleid, stiefel, hoerer]))
        XCTAssertEqual(stiefel.amountText, "")
        XCTAssertEqual(stiefel.ladenUndBetrag, "")
    }

    func testReturnOrderAndUrgency() {
        let spaet = ReturnCase(title: "spät", returnBy: day(9)), bald = ReturnCase(title: "bald", returnBy: day(2)), ohne = ReturnCase(title: "ohne")
        let weg = ReturnCase(title: "weg", returnBy: day(1))
        weg.sentAt = .now
        weg.refundBy = day(-1)
        XCTAssertEqual(RetourenKopf.reihenfolge([weg, ohne, spaet, bald]).map(\.title), ["bald", "spät", "ohne", "weg"])
        XCTAssertEqual(RetourenSchritt(bald).lage.ton, .knapp)
        XCTAssertEqual(RetourenSchritt(spaet).lage.ton, .normal)
        XCTAssertEqual(RetourenSchritt(ohne).lage.text, T("returns.next.setDeadline"))
        // Rot nennt nur die Tatsache mit ihrem Tag; der Rat steht getrennt.
        let zuSpaet = RetourenSchritt(ReturnCase(title: "zu spät", returnBy: day(-1)))
        XCTAssertEqual(RetourenSchritt(weg).lage.text, T("returns.lage.moneyLate", day(-1).shortDay))
        XCTAssertEqual(zuSpaet.lage.text, T("returns.lage.missed", day(-1).shortDay))
        for schritt in [RetourenSchritt(weg), zuSpaet] {
            XCTAssertEqual(schritt.lage.ton, .warnt)
            XCTAssertEqual(schritt.zeile, schritt.lage)
            XCTAssertEqual(schritt.rat, T("returns.advice"))
        }
    }

    // MARK: Archiv

    func testArchiveIsGroupedByMonthOfDelivery() {
        let cal = Calendar.current
        func am(_ monat: Int, _ tag: Int) -> Shipment {
            let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups", title: "\(monat).\(tag)")
            s.record(.delivered, at: cal.date(from: DateComponents(year: 2026, month: monat, day: tag, hour: 12)) ?? .now)
            return s
        }
        let monate = ArchivMonat.make([am(11, 12), am(12, 1), am(12, 22), am(11, 27)])
        XCTAssertEqual(monate.map { $0.sendungen.map(\.title) }, [["12.22", "12.1"], ["11.27", "11.12"]])
    }

    // MARK: Rückgängig

    func testUndoRestoresExactlyTheOldState() throws {
        let container = try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let s = abholung("Jacke", frist: 6)
        context.insert(s)
        let vorher = s.events
        let nav = AppNav()
        nav.angekommen(s, in: context)
        XCTAssertFalse(s.isOpen)
        XCTAssertNotNil(nav.undo)
        nav.zuruecknehmen()
        XCTAssertTrue(s.needsPickup)
        XCTAssertEqual(s.status, .pickupReady)
        XCTAssertEqual(s.events, vorher)
        XCTAssertNotNil(s.pickupDeadline)
        XCTAssertNil(nav.undo)
    }

    func testUndoAfterDeletingDoesNothing() throws {
        let container = try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let s = sendung("Schuhe", .outForDelivery)
        context.insert(s)
        try context.save()
        let nav = AppNav()
        nav.angekommen(s, in: context)
        Ledger.deleteAll(in: context)
        nav.zuruecknehmen()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Shipment>()), 0)
    }

    /// Das Plus legt an, was zum Reiter passt, und öffnet bei vollen Gratis-Plätzen die Bezahlseite.
    func testPlusFitsTheTabAndRespectsTheLimit() {
        let nav = AppNav()
        defer { Kasse.shared.offen = false }
        nav.anlegen(shipments: [], returns: [], plus: false)
        XCTAssertEqual(nav.blatt, .sendung)
        nav.tab = .returns
        nav.anlegen(shipments: [], returns: [], plus: false)
        XCTAssertEqual(nav.blatt, .retoure)
        nav.blatt = nil
        nav.anlegen(shipments: [], returns: [ReturnCase(title: "a"), ReturnCase(title: "b")], plus: false)
        XCTAssertNil(nav.blatt)
        XCTAssertTrue(Kasse.shared.offen)
        nav.anlegen(shipments: [], returns: [ReturnCase(title: "a"), ReturnCase(title: "b")], plus: true)
        XCTAssertEqual(nav.blatt, .retoure)
    }

    // MARK: Alte Daten

    /// Frühere Fassungen setzten beim Öffnen „in sieben Tagen“. Genau das verschwindet einmal; Eingetragenes bleibt.
    func testAssumedDeadlinesAreDroppedOnce() throws {
        let container = try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let suite = "test.frist.\(UUID().uuidString)"
        let store = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { store.removePersistentDomain(forName: suite) }
        let geraten = abholung("geraten", frist: nil), eingetragen = abholung("eingetragen", frist: nil)
        let bereit = try XCTUnwrap(geraten.events.last?.date)
        geraten.pickupDeadline = Calendar.current.date(byAdding: .day, value: 7, to: bereit.addingTimeInterval(0.4))
        eingetragen.pickupDeadline = Calendar.current.date(byAdding: .day, value: 5, to: bereit)
        context.insert(geraten)
        context.insert(eingetragen)
        Ledger.dropAssumedDeadlines(in: context, defaults: store)
        XCTAssertNil(geraten.pickupDeadline)
        XCTAssertNotNil(eingetragen.pickupDeadline)
        // Danach zählt jede Eingabe, auch „in sieben Tagen“.
        geraten.pickupDeadline = Calendar.current.date(byAdding: .day, value: 7, to: bereit)
        Ledger.dropAssumedDeadlines(in: context, defaults: store)
        XCTAssertNotNil(geraten.pickupDeadline)
    }

    /// So liegen Sendungen früherer Fassungen auf dem iPhone: Verlauf ohne neue Felder, Code mit Leerzeichen, unbekannter Dienst.
    func testOldRecordsAreStillReadable() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("alt-\(UUID().uuidString).store")
        defer { for ende in ["", "-shm", "-wal"] { try? FileManager.default.removeItem(at: URL(fileURLWithPath: url.path + ende)) } }
        let alt = #"[{"id":"6F9619FF-8B86-D011-B42D-00CF4FC964FF","date":788000000,"status":"added","note":"","source":"user"},"#
            + #"{"id":"7F9619FF-8B86-D011-B42D-00CF4FC964FF","date":788086400,"status":"pickupReady","note":"Zettel","source":"carrier"}]"#
        do {
            let container = try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(url: url))
            let s = Shipment(number: "01234567890123", carrierID: "gibtesnicht", title: "Jacke")
            s.eventsData = Data(alt.utf8)
            s.statusRaw = "pickupReady"
            s.pickupCode = "482 913"
            s.note = "Hof"
            container.mainContext.insert(s)
            container.mainContext.insert(ReturnCase(title: "Kleid", shop: "Modehaus", amount: 49.95, returnBy: day(3)))
            try container.mainContext.save()
        }
        let container = try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(url: url))
        let s = try XCTUnwrap(container.mainContext.fetch(FetchDescriptor<Shipment>()).first)
        XCTAssertEqual(s.events.map(\.status), [.added, .pickupReady])
        XCTAssertEqual(s.events.last?.source, .carrier)
        XCTAssertTrue(s.needsPickup)
        XCTAssertEqual(s.codeText, "482 913")
        XCTAssertEqual(s.note, "Hof")
        XCTAssertEqual(s.carrier, Carriers.other)
        XCTAssertEqual(try container.mainContext.fetch(FetchDescriptor<ReturnCase>()).first?.amount, 49.95)
    }

    // MARK: Paketbild und Preis

    /// Dieselbe Sendung hat immer dieselbe Form; alle sechs kommen vor.
    func testParcelShapeIsStable() {
        func id(_ letztes: UInt8) -> UUID { UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, letztes)) }
        XCTAssertEqual((0..<6).map { PaketForm(id($0)) },
                       [PaketForm(.breit), PaketForm(.gleich), PaketForm(.hoch),
                        PaketForm(.breit, gespiegelt: true), PaketForm(.gleich, gespiegelt: true), PaketForm(.hoch, gespiegelt: true)])
        XCTAssertEqual(PaketForm(id(255)), PaketForm(.breit, gespiegelt: true))
    }

    /// Der Monatswert kommt aus dem Jahrespreis des Shops, in seiner Währung.
    func testMonthlyValueIsCalculatedFromTheShopPrice() {
        let euro = Decimal.FormatStyle.Currency(code: "EUR", locale: Locale(identifier: "de_DE"))
        let dollar = Decimal.FormatStyle.Currency(code: "USD", locale: Locale(identifier: "en_US"))
        XCTAssertEqual(Tarif.proMonat(Decimal(string: "9.99") ?? 0, euro, locale: Locale(identifier: "de_DE")).filter { $0.isNumber || $0 == "," }, "0,83")
        XCTAssertEqual(Tarif.proMonat(12, dollar, locale: Locale(identifier: "en_US")), "$1.00")
    }
}

/// „Heute“ über Mitternacht, Zeitumstellung und Zeitzonen hinweg.
@MainActor
final class TagTests: XCTestCase {
    private func kalender(_ zone: String) throws -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = try XCTUnwrap(TimeZone(identifier: zone))
        return c
    }

    private func zeit(_ c: Calendar, _ monat: Int, _ tag: Int, _ stunde: Int, _ minute: Int = 0) throws -> Date {
        try XCTUnwrap(c.date(from: DateComponents(year: 2026, month: monat, day: tag, hour: stunde, minute: minute)))
    }

    /// Q1: Eine Minute nach Mitternacht gilt der neue Tag, in Satz, Band, Vorlesetext und bei Retouren.
    func testDeadlineSwitchesAtMidnight() throws {
        let c = Calendar.current
        let s = Shipment(number: "01234567890123", carrierID: "dpd", title: "Jacke")
        s.record(.pickupReady)
        s.pickupCode = "482913"
        s.pickupDeadline = try zeit(c, 12, 29, 12)
        let vorher = try zeit(c, 12, 28, 23, 59), nachher = try zeit(c, 12, 29, 0, 1), danach = try zeit(c, 12, 30, 0, 1)
        XCTAssertEqual(Frist(s.pickupDeadline, now: vorher), .laeuft(1))
        XCTAssertEqual(Frist(s.pickupDeadline, now: nachher), .letzterTag)
        XCTAssertEqual(Frist(s.pickupDeadline, now: danach), .vorbei)
        XCTAssertEqual(FristBand.make(bis: s.pickupDeadline, now: vorher)?.tage.count, 2)
        XCTAssertEqual(FristBand.make(bis: s.pickupDeadline, now: nachher)?.tage.count, 1)
        XCTAssertNil(FristBand.make(bis: s.pickupDeadline, now: danach))
        XCTAssertNotEqual(s.fristSatz(now: vorher)?.text, T("slip.today"))
        XCTAssertEqual(s.fristSatz(now: nachher)?.text, T("slip.today"))
        XCTAssertTrue(s.vorlesenAbholung(now: vorher).contains(T("slip.day")))
        XCTAssertTrue(s.vorlesenAbholung(now: nachher).contains(T("slip.today")))
        let r = ReturnCase(title: "Kleid", amount: 10, returnBy: try zeit(c, 12, 29, 12))
        XCTAssertEqual(RetourenSchritt(r, now: nachher).lage.text, T("returns.next.send", r.returnBy?.shortDay ?? ""))
        XCTAssertEqual(RetourenSchritt(r, now: danach).lage.text, T("returns.lage.missed", r.returnBy?.shortDay ?? ""))
    }

    /// Q1, Q9: Alle Seiten lesen `heute`; eine Änderung wird ihnen gemeldet. Am neuen Tag steht wieder die dringendste Abholung oben.
    func testNewDayReachesThePages() throws {
        let nav = AppNav(), gewaehlt = UUID()
        let abend = try zeit(.current, 12, 28, 23, 58)
        nav.neuerTag(abend)
        nav.pickupID = gewaehlt
        nav.neuerTag(abend.addingTimeInterval(60))
        XCTAssertEqual(nav.pickupID, gewaehlt, "gleicher Tag: Der Tausch bleibt")
        let gemeldet = expectation(description: "Seiten zeichnen neu")
        withObservationTracking { _ = nav.heute } onChange: { gemeldet.fulfill() }
        nav.neuerTag(abend.addingTimeInterval(180))
        wait(for: [gemeldet], timeout: 1)
        XCTAssertEqual(nav.heute, abend.addingTimeInterval(180))
        XCTAssertNil(nav.pickupID)
        nav.pickupID = gewaehlt
        nav.waehle(.returns)
        XCTAssertEqual(nav.pickupID, gewaehlt)
        nav.waehle(.pickup)
        XCTAssertNil(nav.pickupID)
        XCTAssertEqual(nav.tab, .pickup)
    }

    /// Tage mit 23 und 25 Stunden zählen als ein Tag; in Chile beginnt der Tag der Umstellung erst um 1 Uhr.
    func testClockChangeCountsWholeDays() throws {
        for (zone, monat, tag) in [("Europe/Berlin", 3, 29), ("Europe/Berlin", 10, 25), ("America/Santiago", 9, 6), ("America/New_York", 3, 8)] {
            let c = try kalender(zone)
            let frist = Ledger.noon(try zeit(c, monat, tag + 2, 9), calendar: c)
            for (vor, tage) in [(1, 3), (0, 2), (-1, 1), (-2, 0)] {
                for (stunde, minute) in [(1, 5), (12, 0), (23, 55)] {
                    let jetzt = try zeit(c, monat, tag - vor, stunde, minute)
                    XCTAssertEqual(Ledger.daysUntil(frist, from: jetzt, calendar: c), tage, "\(zone) \(jetzt)")
                    let band = try XCTUnwrap(FristBand.make(bis: frist, now: jetzt, calendar: c))
                    XCTAssertEqual(band.tage.map { c.component(.day, from: $0) }, Array((tag - vor)...(tag + 2)), "\(zone) \(jetzt)")
                }
            }
        }
    }

    /// Q1, Q7: In Berlin eingetragen, in New York oder Tokio gelesen: Es bleibt derselbe Kalendertag.
    func testTimeZoneChangeKeepsTheDay() throws {
        let berlin = try kalender("Europe/Berlin")
        let frist = Ledger.noon(try zeit(berlin, 12, 29, 20), calendar: berlin)
        let geld = Ledger.defaultRefundBy(sentAt: try zeit(berlin, 12, 15, 20), calendar: berlin)
        for zone in ["Europe/Berlin", "America/New_York", "America/Los_Angeles", "Asia/Tokyo"] {
            let c = try kalender(zone)
            for tag in [frist, geld] {
                XCTAssertEqual(c.component(.day, from: tag), 29, zone)
                XCTAssertEqual(Frist(tag, now: try zeit(c, 12, 28, 23, 59), calendar: c), .laeuft(1), zone)
                XCTAssertEqual(Frist(tag, now: try zeit(c, 12, 29, 0, 1), calendar: c), .letzterTag, zone)
                XCTAssertEqual(Frist(tag, now: try zeit(c, 12, 30, 0, 1), calendar: c), .vorbei, zone)
            }
        }
    }

    // MARK: Klebeband

    /// D1: Ein Tag ist bei jeder Frist bis sieben Tage gleich lang, auf jedem iPhone; das Band wird also jeden Tag kürzer.
    func testOneDayIsAlwaysTheSameLength() {
        func band(_ tage: Int) -> FristBand { FristBand(tage: Array(repeating: .now, count: tage)) }
        for breite: CGFloat in [272, 327, 345, 354, 392] {
            let felder = (1...7).map { band($0).feldBreite(in: breite) }
            XCTAssertEqual(Set(felder).count, 1, "\(breite)")
            XCTAssertLessThanOrEqual(felder[0], 52)
            // Darüber teilen sich die Tage die ganze Zeile und passen immer hinein.
            for tage in 8...14 { XCTAssertEqual(band(tage).feldBreite(in: breite) * CGFloat(tage), breite, accuracy: 0.01) }
        }
        XCTAssertEqual(band(1).feldBreite(in: 392), 52)
    }

    /// Wochentag und Zahl passen in allen acht Sprachen unter ihr Feld, auch auf dem schmalsten iPhone, mit Abstand zum Nachbarn.
    func testDayNamesNeverTouch() throws {
        let stufe = UITraitCollection(preferredContentSizeCategory: .extraLarge)
        let name = UIFont.preferredFont(forTextStyle: .footnote, compatibleWith: stufe)
        let zahl = UIFont.systemFont(ofSize: UIFont.preferredFont(forTextStyle: .body, compatibleWith: stufe).pointSize, weight: .semibold)
        let montag = try zeit(.current, 12, 21, 12)
        let tage = (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: montag) }
        let feld = min(FristBand(tage: tage).feldBreite(in: 320 - 48), FristBand(tage: tage + tage.prefix(1)).feldBreite(in: 327))
        XCTAssertLessThan(("28" as NSString).size(withAttributes: [.font: zahl]).width + 4, feld)
        for sprache in AppLang.codes {
            for tag in tage {
                let wort = FristBand.tagName(tag, locale: Locale(identifier: sprache))
                XCTAssertFalse(wort.isEmpty)
                XCTAssertLessThan((wort as NSString).size(withAttributes: [.font: name]).width + 4, feld, "\(sprache) \(wort)")
            }
        }
    }

    /// Das Feld von gestern reißt nur beim ersten Blick an einem neuen Tag ab, und nur bei einer Abholung, deren Band schon zu sehen war.
    func testYesterdaysFieldTearsOffOnce() throws {
        let suite = "test.band.\(UUID().uuidString)"
        let store = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { store.removePersistentDomain(forName: suite) }
        let jacke = UUID(), kaffee = UUID()
        let abend = try zeit(.current, 12, 28, 23), morgen = try zeit(.current, 12, 29, 7)
        XCTAssertFalse(BandMerker.istNeuerTag(jacke, now: abend, defaults: store))
        BandMerker.merke(jacke, offen: [jacke, kaffee], now: abend, defaults: store)
        XCTAssertFalse(BandMerker.istNeuerTag(jacke, now: abend.addingTimeInterval(60), defaults: store))
        XCTAssertTrue(BandMerker.istNeuerTag(jacke, now: morgen, defaults: store))
        XCTAssertFalse(BandMerker.istNeuerTag(kaffee, now: morgen, defaults: store))
        BandMerker.merke(jacke, offen: [jacke, kaffee], now: morgen, defaults: store)
        XCTAssertFalse(BandMerker.istNeuerTag(jacke, now: morgen, defaults: store))
        // Abgeholtes wird vergessen.
        BandMerker.merke(kaffee, offen: [kaffee], now: morgen, defaults: store)
        XCTAssertEqual(store.dictionary(forKey: Prefs.bandGesehenKey)?.count, 1)
    }
}

/// Nachprüfung 6: Rückgängig, Test-Erinnerung, fehlender Code, lange Namen.
@MainActor
final class NachpruefungTests: XCTestCase {
    private func sendung(_ name: String) -> Shipment { Shipment(number: "1Z999AA10123456784", carrierID: "ups", title: name) }

    /// Q3, Q8: Ein neuerer Eintrag derselben Sendung lässt „Rückgängig“ verfallen, der einer anderen nicht.
    func testUndoNeverRemovesNewerEntries() throws {
        let container = try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let a = sendung("A"), b = sendung("B")
        context.insert(a)
        context.insert(b)
        let nav = AppNav()

        nav.angekommen(a, in: context)
        nav.eintragen(.problem, fuer: a, in: context)
        XCTAssertNil(nav.undo)
        nav.zuruecknehmen()
        XCTAssertEqual(a.status, .problem)
        XCTAssertTrue(a.isOpen)

        nav.angekommen(a, in: context)
        nav.wiederherstellen(a, in: context)
        XCTAssertNil(nav.undo)
        nav.zuruecknehmen()
        XCTAssertEqual(a.status, .problem, "der letzte Stand vor „Zugestellt“")

        nav.angekommen(a, in: context)
        nav.eintragen(.delayed, fuer: b, in: context)
        XCTAssertNotNil(nav.undo, "B geht das Rückgängig von A nichts an")
        nav.zuruecknehmen()
        XCTAssertTrue(a.isOpen)
        nav.loeschen(b, in: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Shipment>()), 1)
    }

    /// Nach „Rückgängig“ ist die Erinnerung an die Abholfrist wieder geplant.
    func testUndoBringsTheReminderBack() throws {
        let container = try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let s = sendung("Jacke")
        s.record(.pickupReady)
        s.pickupCode = "482913"
        s.pickupDeadline = Calendar.current.date(byAdding: .day, value: 5, to: .now)
        container.mainContext.insert(s)
        let vorher = ReminderPlanner.plans(shipments: [s], returns: [])
        XCTAssertEqual(vorher.count, 1)
        let nav = AppNav()
        nav.angekommen(s, in: container.mainContext)
        XCTAssertTrue(ReminderPlanner.plans(shipments: [s], returns: []).isEmpty)
        nav.zuruecknehmen()
        XCTAssertEqual(ReminderPlanner.plans(shipments: [s], returns: []), vorher)
    }

    /// Q2: Satz und Mitteilung nennen denselben Tag, und es bleiben mehr als 24 Stunden zum Kündigen.
    func testTrialReminderMatchesTheSentence() throws {
        let kauf = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 21, minute: 30)))
        let jahr = try XCTUnwrap(Tarif.muster(AppRecipe.config.subscriptions).first)
        XCTAssertEqual(jahr.testTage, 7)
        let tag = try XCTUnwrap(jahr.erinnerungsTag), wann = try XCTUnwrap(jahr.erinnerung(ab: kauf))
        XCTAssertEqual(tag, 5)
        XCTAssertEqual(Calendar.current.dateComponents([.day], from: kauf, to: wann).day, tag)
        XCTAssertGreaterThan(jahr.ersteAbbuchung(ab: kauf).timeIntervalSince(wann), 24 * 3600)
        XCTAssertTrue(T("pay.reminder", tag).contains("5"))
        let text = jahr.mitteilung(ab: kauf)
        for teil in [jahr.ersteAbbuchung(ab: kauf).ganzesDatum, T("tab.me"), T("ich.manage")] { XCTAssertTrue(text.contains(teil), text) }
        XCTAssertNil(Tarif.muster(AppRecipe.config.subscriptions).last?.erinnerungsTag, "ohne Test keine Erinnerung")
    }

    /// D2: Ohne Code ist der Code der nächste Schritt; beim Nachbarn braucht es keinen.
    func testMissingCodeIsTheNextStep() {
        let s = sendung("Jacke")
        s.record(.pickupReady)
        XCTAssertTrue(s.codeNoetig)
        s.pickupPlace = .neighbour
        XCTAssertFalse(s.codeNoetig)
        s.pickupPlace = .packstation
        s.pickupCode = "482913"
        XCTAssertFalse(s.codeNoetig)
        XCTAssertEqual(s.codeGesprochen, T("pickup.code.spoken", "4 8 2 9 1 3"))
    }

    // MARK: Silben

    /// D3: Passt ein Wort nicht in die Zeile, wird es an einer echten Silbe nahe der Mitte getrennt; der Text selbst bleibt gleich.
    func testLongWordsAreHyphenated() throws {
        let kurz: (String) -> Bool = { $0.count <= 12 }
        let geschenk = "Weihnachtsgeschenk für Tante Ingeborg"
        let getrennt = try XCTUnwrap(Silben.getrennt(geschenk, sprache: "de", passt: kurz))
        print("Getrennt: " + getrennt.replacingOccurrences(of: Silben.weich, with: "|"))
        XCTAssertTrue(getrennt.contains(Silben.weich))
        XCTAssertTrue(getrennt.hasSuffix(" für Tante Ingeborg"), "Kurze Wörter bleiben ganz")
        XCTAssertEqual(getrennt.replacingOccurrences(of: Silben.weich, with: ""), geschenk)
        XCTAssertEqual(Silben.getrennt("Kinderbett", sprache: "de", passt: kurz), "Kinderbett")
        XCTAssertEqual(Silben.getrennt("Winterreifen-Taschen", sprache: "de") { $0.count <= 13 }, "Winterreifen-Taschen")
        XCTAssertNil(Silben.getrennt("123456789012345678901234", sprache: "de", passt: kurz), "nichts zu trennen: Die Schrift gibt nach")
        for sprache in AppLang.codes {
            print("Silbenverzeichnis \(sprache): \(Silben.verzeichnis(sprache) != nil)")
            let wort = "Internationalisation"
            if let t = Silben.getrennt(wort, sprache: sprache, passt: kurz) {
                XCTAssertEqual(t.replacingOccurrences(of: Silben.weich, with: ""), wort)
                XCTAssertTrue(t.components(separatedBy: Silben.weich).allSatisfy { $0.count <= 12 }, t)
            }
        }
    }

    /// D3: Bei größter Schrift passt danach jede Zeile, gemessen mit der Schrift der Titel auf einem 375 breiten iPhone.
    func testLargestTitleFitsAfterHyphenation() throws {
        let schrift = Stil.titel.gemessen(.accessibility5)
        let groesse = try XCTUnwrap(schrift[.font] as? UIFont).pointSize
        let zeile = try XCTUnwrap(Stil.text.gemessen(.accessibility5)[.font] as? UIFont).pointSize
        XCTAssertGreaterThanOrEqual(groesse, zeile, "Titel nie kleiner als Listenzeilen")
        func breite(_ t: String) -> CGFloat { (t as NSString).size(withAttributes: schrift).width }
        let name = try XCTUnwrap(Silben.getrennt("Weihnachtsgeschenk für Tante Ingeborg", sprache: "de") { breite($0) <= 327 })
        for wort in name.components(separatedBy: " ") {
            let teile = wort.components(separatedBy: Silben.weich)
            for (i, teil) in teile.enumerated() { XCTAssertLessThanOrEqual(breite(i < teile.count - 1 ? teil + "-" : teil), 327, teil) }
        }
    }
}

/// Runde 7: Pakete im Kopf, Bezahlseite, Einfügen, der Weg von „Nichts abzuholen“ zum Code.
@MainActor
final class RundeSiebenTests: XCTestCase {
    private var sprache: String?

    override func setUp() async throws { sprache = UserDefaults.standard.string(forKey: AppLang.key) }

    override func tearDown() async throws { UserDefaults.standard.set(sprache, forKey: AppLang.key) }

    private func inAllenSprachen(_ pruefe: (String) throws -> Void) rethrows {
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            try pruefe(code)
        }
    }

    private func sendung(_ name: String, _ stand: ShipmentStatus = .added) -> Shipment {
        let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups", title: name)
        if stand != .added { s.record(stand) }
        return s
    }

    private func speicher() throws -> ModelContainer {
        try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func imKopf(_ context: ModelContext) throws -> [String] {
        let offen = try context.fetch(FetchDescriptor<Shipment>()).filter(\.isOpen)
        guard case .heute(let liste) = StartInhalt.make(open: offen).kopf else { return [] }
        return liste.map(\.title)
    }

    // MARK: D1

    /// Eins ist sein eigenes Paket, zwei sind ein Stapel aus zwei, drei und mehr einer aus drei.
    func testHeadDrawsAsManyParcelsAsComeToday() {
        XCTAssertEqual((1...5).map { StapelRiss.gezeichnet($0) }, [2, 2, 3, 3, 3])
        let a = sendung("A", .outForDelivery), b = sendung("B", .outForDelivery)
        XCTAssertEqual(KopfMotiv([a]), .paket(PaketForm(a.uuid)))
        XCTAssertEqual(KopfMotiv([a, b]), .stapel(2))
    }

    /// Der Stapel hält seine Maße ein, und jede Zeichnung liegt samt Strich ganz in ihrem Rahmen.
    func testParcelPileFitsItsFrame() {
        for anzahl in 2...4 {
            for (breite, hoehe) in [(140, 80), (132, 74), (132, 84), (72, 68)] as [(CGFloat, CGFloat)] {
                let r = StapelRiss(anzahl: anzahl, breite: breite, hoehe: hoehe)
                XCTAssertLessThanOrEqual(r.groesse.width, breite + 0.01)
                XCTAssertLessThanOrEqual(r.groesse.height, hoehe + 0.01)
                for s in r.stuecke {
                    let g = PaketBild(form: s.form, breite: s.breite, strich: StapelBild.strich).groesse
                    XCTAssertGreaterThanOrEqual(s.ecke.x, -0.01)
                    XCTAssertGreaterThanOrEqual(s.ecke.y, -0.01)
                    XCTAssertLessThanOrEqual(s.ecke.x + g.width, r.groesse.width + 0.1)
                    XCTAssertLessThanOrEqual(s.ecke.y + g.height, r.groesse.height + 0.1)
                }
            }
        }
    }

    /// Von fünf bis null: Nach jeder Ankunft stimmt die Zahl, nach „Rückgängig“ steht das Paket wieder da.
    func testParcelsInTheHeadFollowArrivalAndUndo() throws {
        let container = try speicher()
        let context = container.mainContext
        for name in ["A", "B", "C", "D", "E"] { context.insert(sendung(name, .outForDelivery)) }
        context.insert(sendung("unterwegs", .inTransit))
        try context.save()
        let nav = AppNav()
        for rest in (0..<5).reversed() {
            let vorher = try imKopf(context)
            XCTAssertEqual(vorher.count, rest + 1)
            let alle = try context.fetch(FetchDescriptor<Shipment>())
            let naechste = try XCTUnwrap(alle.first { $0.title == vorher[0] })
            nav.angekommen(naechste, in: context)
            XCTAssertEqual(try imKopf(context), Array(vorher.dropFirst()))
            nav.zuruecknehmen()
            XCTAssertEqual(try imKopf(context), vorher, "Rückgängig")
            nav.angekommen(naechste, in: context)
            XCTAssertEqual(try imKopf(context).count, rest)
        }
    }

    /// VoiceOver liest den Kopf als einen Satz ohne Umbrüche, die Lage mit.
    func testHeadIsReadAsOneSentence() {
        let lage = Lage(text: "Kommt heute")
        XCTAssertEqual(KopfWorte.satz(titel: "Heute:\nLaufschuhe", unter: "DPD"), "Heute: Laufschuhe, DPD")
        XCTAssertEqual(KopfWorte.satz(titel: "Laufschuhe", lage: lage), "Laufschuhe, Kommt heute")
        XCTAssertEqual(KopfWorte.satz(titel: "Kleid", lage: lage, unter: "Laden", rat: T("returns.advice")), "Kleid, Kommt heute, Laden, " + T("returns.advice"))
    }

    // MARK: D4, R1

    /// Direkt am Knopf stehen in jeder Sprache Testdauer, erste Abbuchung, Preis, Zeitraum und Verlängerung, beim Monatsabo ohne Testsätze.
    func testTermsStandAtTheBuyButton() throws {
        let kauf = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 12)))
        try inAllenSprachen { code in
            let tarife = Tarif.muster(AppRecipe.config.subscriptions)
            let jahr = try XCTUnwrap(tarife.first), monat = try XCTUnwrap(tarife.last)
            XCTAssertTrue(jahr.knopf.contains("7"), code)
            let amJahr = jahr.abbuchung(ab: kauf)
            for teil in ["30", "2026", jahr.preis, jahr.zeitraum] { XCTAssertTrue(amJahr.contains(teil), "\(code): \(amJahr)") }
            XCTAssertTrue(T("pay.renews").contains("24"), code)
            let amMonat = monat.abbuchung(ab: kauf)
            for teil in [monat.preis, monat.zeitraum] { XCTAssertTrue(amMonat.contains(teil), "\(code): \(amMonat)") }
            XCTAssertFalse(amMonat.contains("2026"), code)
            XCTAssertEqual(monat.knopf, T("pay.cta.start"))
        }
    }

    /// R1: In keiner Sprache und keinem Monat endet eine Mitteilung auf zwei Punkte.
    func testNotificationsHaveNoDoubleDots() throws {
        try inAllenSprachen { code in
            let jahr = try XCTUnwrap(Tarif.muster(AppRecipe.config.subscriptions).first)
            for monat in 1...12 {
                let tag = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2027, month: monat, day: 12, hour: 12)))
                let frueher = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -10, to: tag))
                let s = sendung("Jacke", .pickupReady)
                s.pickupDeadline = tag
                let plaene = ReminderPlanner.plans(shipments: [s], returns: [ReturnCase(title: "Kleid", amount: 10, returnBy: tag)], now: frueher)
                XCTAssertEqual(plaene.count, 2)
                for text in plaene.map(\.body) + [jahr.mitteilung(ab: tag)] { XCTAssertFalse(text.contains(".."), "\(code): \(text)") }
            }
        }
    }

    // MARK: D5

    /// „Einfügen“ nimmt Text an, sonst nichts, und reicht ihn ungekürzt weiter; daraus wird die Nummer.
    func testPasteButtonDeliversTheNumber() throws {
        let host = PasteBar.Host()
        XCTAssertFalse(host.canPaste([NSItemProvider(object: UIImage())]))
        let mail = NSItemProvider(object: "Dein Paket 1Z 999 AA1 01 2345 6784 ist unterwegs" as NSString)
        XCTAssertTrue(host.canPaste([mail]))
        let da = expectation(description: "Text kommt an")
        var text = ""
        host.onText = {
            text = $0
            da.fulfill()
        }
        host.paste(itemProviders: [mail])
        wait(for: [da], timeout: 5)
        XCTAssertEqual(Carriers.fieldText(from: text), "1Z999AA10123456784")
    }

    /// Lässt sich das Eingefügte nicht laden, kommt es leer an, und das Blatt sagt, dass keine Nummer da war.
    func testUnreadablePasteIsNotSilent() {
        let host = PasteBar.Host()
        let kaputt = NSItemProvider()
        kaputt.registerDataRepresentation(forTypeIdentifier: "public.utf8-plain-text", visibility: .all) { fertig in
            fertig(nil, CocoaError(.fileReadUnknown))
            return nil
        }
        XCTAssertTrue(host.canPaste([kaputt]))
        let da = expectation(description: "Meldung möglich")
        host.onText = {
            XCTAssertEqual(Carriers.fieldText(from: $0), "")
            da.fulfill()
        }
        host.paste(itemProviders: [kaputt])
        wait(for: [da], timeout: 5)
    }

    // MARK: D6

    /// Paket auswählen, Code eintragen, speichern: Danach steht genau diese Abholung mit ihrem Code oben. Vorher ändert sich nichts.
    func testChoosingAParcelLeadsToTheSavedCode() throws {
        let container = try speicher()
        let context = container.mainContext
        let buch = sendung("Buch", .inTransit), bett = sendung("Bett", .attempted), weg = sendung("Weg", .delivered)
        for s in [buch, bett, weg] { context.insert(s) }
        XCTAssertEqual(Set(Ledger.zurAuswahl([buch, bett, weg]).map(\.title)), ["Buch", "Bett"], "nur Offenes, nichts doppelt")
        XCTAssertEqual(Ledger.zurAuswahl([buch, bett, weg]).count, 2)

        for (s, name) in [(buch, "Buch"), (bett, "Bett")] {
            let nav = AppNav()
            var angaben = Abholangaben(s)
            angaben.code = " 482913 "
            XCTAssertFalse(s.needsPickup, name)
            nav.sichere(angaben, fuer: s, bereit: true, in: context)
            let neu = try XCTUnwrap(context.fetch(FetchDescriptor<Shipment>()).first { $0.title == name })
            XCTAssertEqual(neu.codeText, "482 913")
            XCTAssertEqual(neu.status, .pickupReady)
            XCTAssertEqual(neu.events.last?.status, .pickupReady, "steht im Verlauf")
            XCTAssertEqual(Ledger.group(of: neu), .pickup)
            XCTAssertEqual(nav.pickupID, neu.uuid)
        }
        XCTAssertTrue(Ledger.zurAuswahl([buch, bett, weg]).isEmpty)
    }

    /// Ohne Code gespeichert ist es trotzdem eine Abholung: „Code eintragen“ bleibt der nächste Schritt, beim Nachbarn „Abgeholt“.
    func testSavingWithoutCodeStillMakesAPickup() throws {
        let container = try speicher()
        let s = sendung("Buch", .inTransit)
        container.mainContext.insert(s)
        let nav = AppNav()
        nav.sichere(Abholangaben(s), fuer: s, bereit: true, in: container.mainContext)
        XCTAssertTrue(s.needsPickup)
        XCTAssertTrue(s.codeNoetig)
        let eintraege = s.events.count
        // „Angaben ändern“ schreibt danach keinen zweiten Eintrag in den Verlauf.
        nav.sichere(Abholangaben(s), fuer: s, bereit: true, in: container.mainContext)
        XCTAssertEqual(s.events.count, eintraege)
        // Und das gewöhnliche „Angaben ändern“ macht aus einer Sendung unterwegs keine Abholung.
        let andere = sendung("Kabel", .inTransit)
        container.mainContext.insert(andere)
        nav.sichere(Abholangaben(andere), fuer: andere, bereit: false, in: container.mainContext)
        XCTAssertEqual(andere.status, .inTransit)
    }

    /// Nichts unterwegs: „Sendung hinzufügen“ führt nach dem Speichern zurück zu „Abholen“ und dort zum Codefeld. Das Plus nicht.
    func testAddingFromTheEmptyPickupPageAsksForTheCode() {
        let nav = AppNav(), s = sendung("Buch")
        nav.waehle(.pickup)
        nav.anlegenZumAbholen(shipments: [], plus: false)
        XCTAssertEqual(nav.blatt, .sendung)
        nav.angelegt(s)
        XCTAssertNil(nav.codeFuer, "erst wenn das erste Blatt zu ist")
        nav.blatt = nil
        nav.blattGeschlossen()
        XCTAssertEqual(nav.tab, .pickup)
        XCTAssertEqual(nav.codeFuer, s.uuid)

        nav.codeFuer = nil
        nav.anlegenZumAbholen(shipments: [], plus: false)
        nav.blatt = nil
        nav.blattGeschlossen()
        XCTAssertNil(nav.codeFuer, "abgebrochen")

        nav.anlegen(shipments: [], returns: [], plus: false)
        nav.angelegt(s)
        nav.blattGeschlossen()
        XCTAssertNil(nav.codeFuer)
        XCTAssertEqual(nav.tab, .shipments)
    }

    // MARK: R3

    /// Während das Feld von gestern abreißt, bleibt das volle Band in der Zeile.
    func testTapeNeverLeavesTheRow() {
        let zeile = CGRect(x: 0, y: 0, width: 327, height: 20)
        for tage in 7...13 {
            for versatz: CGFloat in [0, 0.01, 0.3, 0.7, 1] {
                for (von, bis) in [(0, 1), (1, tage)] {
                    let stueck = BandStueck(felder: tage, von: von, bis: bis, gezackt: von == 0, ende: true, versatz: versatz).path(in: zeile)
                    if !stueck.isEmpty { XCTAssertLessThanOrEqual(stueck.boundingRect.maxX, 327.01, "\(tage) \(versatz)") }
                }
                let striche = BandTrennung(felder: tage, bis: tage, versatz: versatz).path(in: zeile)
                XCTAssertLessThanOrEqual(striche.boundingRect.maxX, 327.01)
            }
        }
        // In Ruhe endet es genau am Rand.
        XCTAssertEqual(BandStueck(felder: 7, von: 1, bis: 7, ende: true).path(in: zeile).boundingRect.maxX, 327, accuracy: 0.01)
    }
}

/// Runde 8: Abholung zurücknehmen, Plätze nach dem Ende von Plus, leere Abholseite, Einfügen ohne Nummer, Klebeband überall gleich.
@MainActor
final class RundeAchtTests: XCTestCase {
    private var sprache: String?

    override func setUp() async throws { sprache = UserDefaults.standard.string(forKey: AppLang.key) }

    override func tearDown() async throws { UserDefaults.standard.set(sprache, forKey: AppLang.key) }

    private func inAllenSprachen(_ pruefe: (String) throws -> Void) rethrows {
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            try pruefe(code)
        }
    }

    private func day(_ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: .now) ?? .now }

    private func speicher() throws -> ModelContainer {
        try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func abholung(frist: Int?, code: String = "482913") -> Shipment {
        let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups", title: "Jacke", createdAt: day(-3))
        s.record(.pickupReady, at: day(-1))
        s.pickupCode = code
        s.pickupDeadline = frist.map { day($0) }
        return s
    }

    // MARK: S1

    /// Falsches Paket gewählt: Zurück auf „Unterwegs“ oder „In Zustellung“ ist es keine Abholung mehr; „Rückgängig“ holt Code und Frist zurück.
    func testTakingBackAPickupClearsCodeAndDeadline() throws {
        let container = try speicher()
        let context = container.mainContext
        for neu in [ShipmentStatus.inTransit, .outForDelivery] {
            let s = abholung(frist: 5)
            context.insert(s)
            let vorher = s.events, frist = s.pickupDeadline
            let nav = AppNav()
            nav.waehleStand(neu, fuer: s, in: context)
            XCTAssertFalse(s.needsPickup)
            XCTAssertEqual(s.status, neu)
            XCTAssertEqual(s.pickupCode, "")
            XCTAssertNil(s.pickupDeadline)
            XCTAssertNotEqual(Ledger.group(of: s), .pickup)
            XCTAssertFalse(ReminderPlanner.plans(shipments: [s], returns: []).contains { $0.id.hasPrefix("paket.pick.") })

            nav.zuruecknehmen()
            XCTAssertTrue(s.needsPickup)
            XCTAssertEqual(s.status, .pickupReady)
            XCTAssertEqual(s.pickupCode, "482913")
            XCTAssertEqual(s.pickupDeadline, frist)
            XCTAssertEqual(s.events, vorher)
        }
    }

    /// Andere Stände lassen den Code stehen, ebenso das Wiederherstellen aus dem Archiv.
    func testOtherStatesKeepTheCode() throws {
        let container = try speicher()
        let context = container.mainContext
        let nav = AppNav()
        for neu in [ShipmentStatus.problem, .delayed, .attempted] {
            let s = abholung(frist: 5)
            context.insert(s)
            nav.waehleStand(neu, fuer: s, in: context)
            XCTAssertEqual(s.pickupCode, "482913", neu.rawValue)
            XCTAssertNotNil(s.pickupDeadline, neu.rawValue)
            XCTAssertNil(nav.undo, "nichts verloren, nichts anzubieten")
        }
        let s = abholung(frist: 5)
        context.insert(s)
        nav.angekommen(s, in: context)
        nav.wiederherstellen(s, in: context)
        XCTAssertEqual(s.pickupCode, "482913")
        XCTAssertNotNil(s.pickupDeadline)
    }

    // MARK: S2

    /// Der Satz stimmt mit der Grenze überein: Eine Ankunft macht genau bis fünf offene Sendungen einen Platz frei.
    func testSlotSentenceMatchesTheLimit() {
        inAllenSprachen { code in
            for offen in 1...12 {
                let platzNachEinerAnkunft = Ledger.canAdd(openCount: offen - 1, hasAccess: false)
                XCTAssertEqual(Ledger.platzSatz(offen: offen) == T("me.plan.free"), platzNachEinerAnkunft, "\(code) \(offen)")
            }
            XCTAssertTrue(Ledger.platzSatz(offen: 7).contains("5"), code)
        }
    }

    // MARK: S4

    /// Nichts unterwegs: Satz und Knopf sprechen beide vom Hinzufügen, sonst beide vom Auswählen.
    func testEmptyPickupPageSaysWhatTheButtonDoes() {
        inAllenSprachen { code in
            let nichts = Ledger.abholLeer(unterwegs: false), etwas = Ledger.abholLeer(unterwegs: true)
            XCTAssertEqual(nichts.knopf, T("add.title"), code)
            XCTAssertEqual(etwas.knopf, T("pickup.choose"), code)
            XCTAssertEqual(etwas.satz, T("pickup.empty.text"), code)
            XCTAssertNotEqual(nichts.satz, etwas.satz, code)
            XCTAssertNotEqual(nichts.satz, "pickup.empty.none", code)
        }
    }

    // MARK: S5

    /// Langer Text ohne Nummer kommt nicht ins Feld; kurze Eingaben und jede Nummer im langen Text schon.
    func testLongTextWithoutANumberIsNotTaken() {
        XCTAssertEqual(Carriers.fieldText(from: "https://www.beispielshop.de/konto/bestellungen/uebersicht"), "")
        XCTAssertEqual(Carriers.fieldText(from: "Hallo, vielen Dank für deine Bestellung. Wir melden uns bald."), "")
        let genau = String(repeating: "x", count: Carriers.laengsteNummer)
        XCTAssertEqual(Carriers.fieldText(from: "  " + genau + "\n"), genau)
        XCTAssertEqual(Carriers.fieldText(from: genau + "x"), "")
        XCTAssertEqual(Carriers.fieldText(from: "Bestellung AB-7"), "Bestellung AB-7")
        XCTAssertEqual(Carriers.fieldText(from: "Hallo! Deine Bestellung ist unterwegs. Sendungsnummer: 0034 0434 1612 3456 7890. Viele Grüße"),
                       "00340434161234567890")
    }

    // MARK: D1

    /// Dasselbe Bauteil für Start, Abholen, Einzelansicht und die nächste Retoure: Band bis vierzehn Tage, danach, nach Ablauf und ohne Tag nichts.
    func testDeadlineTapeRules() throws {
        let container = try speicher()
        func hoehe(_ frist: Int?, _ stufe: DynamicTypeSize = .large) -> CGFloat {
            let ansicht = FristGross(bis: frist.map { day($0) }).environment(AppNav()).environment(\.dynamicTypeSize, stufe).modelContainer(container)
            return UIHostingController(rootView: ansicht).sizeThatFits(in: CGSize(width: 327, height: 2000)).height
        }
        for frist in [14, 30, -1, nil] as [Int?] { XCTAssertLessThan(hoehe(frist), 1, "\(String(describing: frist))") }
        // Band 16, Abstand 8, Wochentag 18, Zahl 22: So rechnet auch die Seite, ob zwei Codezeilen passen.
        for frist in [0, 1, 6, 7, 13] {
            XCTAssertEqual(hoehe(frist), 64, accuracy: 1.5, "\(frist)")
            XCTAssertEqual(FristGross.hoehe(day(frist), now: .now, stufe: .large), 64, accuracy: 1.5)
        }
        XCTAssertEqual(FristGross.hoehe(day(14), now: .now, stufe: .large), 0)
        XCTAssertEqual(hoehe(6, .accessibility5), 20, accuracy: 0.5, "sehr große Schrift: Band ohne Beschriftung")
        withExtendedLifetime(container) {}
    }

    /// Was das Band zeigt, wird mitgelesen: Tag und verbleibende Tage, am Ende die Worte dafür.
    func testDeadlineIsSpoken() {
        XCTAssertEqual(abholung(frist: 6).fristGesprochen(), [T("pickup.by", day(6).fullDay), T("slip.days", 6)])
        XCTAssertEqual(abholung(frist: 0).fristGesprochen(), [T("slip.today")])
        XCTAssertEqual(abholung(frist: -2).fristGesprochen(), [T("pickup.overdue", day(-2).fullDay)])
        XCTAssertTrue(abholung(frist: nil).fristGesprochen().isEmpty)
    }

    // MARK: D2

    /// „Überfällig seit …“ nennt immer den Tag; heute eingetragen heißt es „Kommt heute“.
    func testOldDeliveryNamesItsDay() {
        inAllenSprachen { code in
            let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups", createdAt: day(-5))
            s.record(.outForDelivery, at: day(-3))
            XCTAssertEqual(s.lage(), Lage(text: T("detail.since", T("start.overdue"), day(-3).shortDay), datum: day(-3).shortDay, ton: .warnt), code)
            s.record(.outForDelivery)
            XCTAssertEqual(s.lage(), Lage(text: T("detail.comes", T("day.today"))), code)
            s.record(.problem, at: day(-1))
            XCTAssertEqual(s.lage().text, T("detail.since", T("status.problem"), day(-1).shortDay), code)
            XCTAssertEqual(s.lage().ton, .warnt)
        }
        XCTAssertEqual(abholung(frist: 5).lage().text, T("pickup.by", day(5).shortDay))
        XCTAssertEqual(abholung(frist: nil).lage().text, T("status.pickupReady"))
    }
}

/// Runde 9: Archiv und Code, Beträge, „Alle Daten löschen“, Band bei Retouren, Knopf bei Problemen, Name im „Rückgängig“.
@MainActor
final class RundeNeunTests: XCTestCase {
    private var sprache: String?

    override func setUp() async throws { sprache = UserDefaults.standard.string(forKey: AppLang.key) }

    override func tearDown() async throws { UserDefaults.standard.set(sprache, forKey: AppLang.key) }

    private func inAllenSprachen(_ pruefe: (String) throws -> Void) rethrows {
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            try pruefe(code)
        }
    }

    private func day(_ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: .now) ?? .now }

    private func speicher() throws -> ModelContainer {
        try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func sendung(_ stand: ShipmentStatus, vor tagen: Int = 1, name: String = "Jacke") -> Shipment {
        let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups", title: name, createdAt: day(-9))
        if stand != .added { s.record(stand, at: day(-tagen)) }
        return s
    }

    private func abholung(frist: Int?) -> Shipment {
        let s = sendung(.pickupReady)
        s.pickupCode = "482913"
        s.pickupDeadline = frist.map { day($0) }
        return s
    }

    // MARK: T1

    /// Der Kern liest Zeitstempel von Dateien; die Angabe dazu liegt der App bei.
    func testPrivacyManifestNamesTheFileTimestamps() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let inhalt = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let arten = try XCTUnwrap(inhalt["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        var gruende: [String: [String]] = [:]
        for art in arten {
            if let name = art["NSPrivacyAccessedAPIType"] as? String { gruende[name] = art["NSPrivacyAccessedAPITypeReasons"] as? [String] }
        }
        XCTAssertEqual(gruende["NSPrivacyAccessedAPICategoryFileTimestamp"], ["C617.1"])
        XCTAssertEqual(gruende["NSPrivacyAccessedAPICategoryUserDefaults"], ["CA92.1", "1C8F.1"])
    }

    // MARK: T2

    /// Zugestellt mit altem Code, dann „Unterwegs“ gewählt: keine Abholung mehr. „Rückgängig“ legt es samt Code zurück ins Archiv.
    func testDeliveredPickupSetBackIsNoPickup() throws {
        let container = try speicher()
        for neu in [ShipmentStatus.inTransit, .outForDelivery] {
            let s = abholung(frist: 5)
            container.mainContext.insert(s)
            let nav = AppNav(), frist = s.pickupDeadline
            nav.angekommen(s, in: container.mainContext)
            let zugestellt = s.events
            nav.waehleStand(neu, fuer: s, in: container.mainContext)
            XCTAssertTrue(s.isOpen)
            XCTAssertFalse(s.needsPickup, neu.rawValue)
            XCTAssertEqual(s.pickupCode, "")
            XCTAssertNil(s.pickupDeadline)
            nav.zuruecknehmen()
            XCTAssertFalse(s.isOpen)
            XCTAssertEqual(s.status, .delivered)
            XCTAssertEqual(s.events, zugestellt)
            XCTAssertEqual(s.pickupCode, "482913")
            XCTAssertEqual(s.pickupDeadline, frist)
        }
    }

    /// „Wiederherstellen“ führt zum letzten Stand vor „Zugestellt“, mit seinem Tag: Was gestern in Zustellung war, steht nicht unter „Heute“.
    func testRestoreGoesBackToTheStateBeforeDelivery() throws {
        let container = try speicher()
        for stand in ShipmentStatus.allCases where stand != .delivered {
            let s = sendung(stand)
            container.mainContext.insert(s)
            let nav = AppNav(), gruppe = Ledger.group(of: s), tag = s.events.last?.date
            nav.angekommen(s, in: container.mainContext)
            nav.wiederherstellen(s, in: container.mainContext)
            XCTAssertTrue(s.isOpen, stand.rawValue)
            XCTAssertEqual(s.status, stand)
            XCTAssertEqual(s.events.last?.date, tag, stand.rawValue)
            XCTAssertEqual(Ledger.group(of: s), gruppe, stand.rawValue)
            XCTAssertTrue(s.events.contains { $0.status == .delivered }, "bleibt im Verlauf")
            XCTAssertNil(nav.undo)
        }
        let jacke = abholung(frist: 5)
        container.mainContext.insert(jacke)
        let nav = AppNav()
        nav.angekommen(jacke, in: container.mainContext)
        nav.wiederherstellen(jacke, in: container.mainContext)
        XCTAssertEqual(jacke.status, .pickupReady)
        XCTAssertEqual(jacke.codeText, "482 913")
        // Ganz ohne Verlauf (alte oder beschädigte Daten): unterwegs.
        jacke.events = []
        nav.wiederherstellen(jacke, in: container.mainContext)
        XCTAssertEqual(jacke.status, .inTransit)
    }

    // MARK: T3

    /// Was sich nicht eindeutig lesen lässt, wird nie zu null: Es ist nicht lesbar und lässt sich nicht speichern.
    func testUnreadableAmountIsNeverZero() {
        for text in ["49,95,", "49,,95", "49..95", "1.2.3", "12.34.567", "1,2.3", "1.299.5,0,0", "abc", "12a", "-5", ",", ".", "4 5", "20 5,00", "1.000.000",
                     // U1: mehr als zwei Nachkommastellen sind kein Betrag, da fehlt ein Komma.
                     "0,125", "1.29900", "1,29900", "49.9500", "1.299,005", ",-", "-"] {
            XCTAssertNil(MoneyInput.value(text), text)
            XCTAssertFalse(MoneyInput.lesbar(text), text)
        }
        for text in ["", " ", "\u{00A0}"] {
            XCTAssertTrue(MoneyInput.lesbar(text), "leer heißt: kein Betrag")
            XCTAssertNil(MoneyInput.value(text))
        }
        let gut: [(String, Double)] = [("1,299", 1299), ("1.299", 1299), ("0", 0), ("0,12", 0.12), ("0,00", 0), ("49,", 49), (",50", 0.5), ("1’299.50", 1299.5),
                             ("1'299.50", 1299.5), ("1 299,50", 1299.5), ("1\u{202F}299,50\u{00A0}€", 1299.5), ("EUR 20", 20), ("12.345,6", 12345.6),
                             ("12,345.67", 12345.67), ("999.999,99", 999_999.99),
                             ("1´299.50", 1299.5), ("49,-", 49), ("49,–", 49), ("49.-", 49), ("1.299,- €", 1299), ("49,950", 49950)]
        for (text, wert) in gut {
            XCTAssertEqual(MoneyInput.value(text) ?? -1, wert, accuracy: 0.0001, text)
            XCTAssertTrue(MoneyInput.lesbar(text), text)
        }
    }

    /// Hin und zurück: So wie die App den Betrag ins Feld schreibt, liest sie ihn wieder, auch mit Tausendertrenner der Sprache.
    func testAmountSurvivesEveryLanguage() {
        let werte: [Double] = [0.01, 0.5, 5, 49.95, 100, 1000, 1299, 1299.5, 12345.67, 999_999.99]
        for kennung in AppLang.codes + ["de_DE", "de_CH", "de_AT", "fr_CH", "pt_PT", "en_GB", "es_ES", "it_CH", "pl_PL", "nl_NL"] {
            let locale = Locale(identifier: kennung)
            for wert in werte {
                let feld = MoneyInput.text(wert, locale: locale)
                XCTAssertEqual(MoneyInput.value(feld) ?? -1, wert, accuracy: 0.0001, "\(kennung) \(feld)")
                let getrennt = wert.formatted(.number.precision(.fractionLength(2)).grouping(.automatic).locale(locale))
                XCTAssertEqual(MoneyInput.value(getrennt) ?? -1, wert, accuracy: 0.0001, "\(kennung) \(getrennt)")
                let euro = wert.formatted(.currency(code: "EUR").locale(locale))
                XCTAssertEqual(MoneyInput.value(euro) ?? -1, wert, accuracy: 0.0001, "\(kennung) \(euro)")
            }
        }
        inAllenSprachen { code in
            XCTAssertEqual(MoneyInput.value(MoneyInput.zero), 0, code)
            XCTAssertTrue(T("returns.amount.invalid", MoneyInput.text(49.95)).contains(MoneyInput.text(49.95)), code)
        }
    }

    // MARK: T4

    /// Alles, was die App in den Einstellungen ablegt, ist nach „Alle Daten löschen“ weg; übrig bleibt nur der innere Merker ohne Nutzerdaten.
    func testDeleteAllLeavesNoStoredKey() throws {
        let suite = "test.alles.\(UUID().uuidString)"
        let store = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { store.removePersistentDomain(forName: suite) }
        let container = try speicher()
        store.set("fr", forKey: AppLang.key)
        store.set(2, forKey: Prefs.appearanceKey)
        store.set(false, forKey: Prefs.remindersKey)
        for art in ReminderPlanner.Kind.allCases { store.set(false, forKey: art.key) }
        let id = UUID()
        BandMerker.merke(id, offen: [id], defaults: store)
        Ledger.dropAssumedDeadlines(in: container.mainContext, defaults: store)
        XCTAssertEqual(store.persistentDomain(forName: suite)?.count, Prefs.vomNutzer.count + 1, "jeder Schlüssel der App ist hier gesetzt")
        Ledger.resetSettings(store)
        XCTAssertEqual(store.persistentDomain(forName: suite)?.keys.sorted() ?? [], [Prefs.deadlinesCheckedKey])
        withExtendedLifetime(container) {}
    }

    /// Alle vier Arten von Mitteilungen verschwinden, geplante und schon zugestellte; die Erinnerung ans Testende bleibt.
    func testDeleteAllClearsTheNotificationCentre() async throws {
        let center = FakeCenter(allowed: true)
        let erwartet = sendung(.inTransit)
        erwartet.expectedDate = day(3)
        let zurueck = ReturnCase(title: "Kleid", amount: 50, returnBy: day(10)), geld = ReturnCase(title: "Stiefel", amount: 90)
        geld.sentAt = .now
        geld.refundBy = day(14)
        let alles = [erwartet, abholung(frist: 5)]
        await ReminderPlanner.refresh(shipments: alles, returns: [zurueck, geld], center: center)
        await center.schedule(id: "core.trial", at: day(5), title: "", body: "")
        await center.zustellen()
        await ReminderPlanner.refresh(shipments: alles, returns: [zurueck, geld], center: center)
        var geplant = await center.planned, zugestellt = await center.delivered
        XCTAssertEqual(Set(geplant.map { $0.components(separatedBy: ".")[1] }), ["exp", "pick", "ret", "ref"])
        XCTAssertEqual(zugestellt.count, 5)
        await ReminderPlanner.loescheAlles(center: center)
        geplant = await center.planned
        zugestellt = await center.delivered
        XCTAssertTrue(geplant.isEmpty)
        XCTAssertEqual(zugestellt, ["core.trial"])
    }

    // MARK: D1

    /// Oben steht genau eine: die nächste mit laufender Frist, sonst eine verpasste, sonst überfälliges Geld, sonst eine ohne Frist, sonst die Summe.
    func testOnlyTheNextReturnLeads() {
        let spaet = ReturnCase(title: "spät", returnBy: day(9)), bald = ReturnCase(title: "bald", returnBy: day(3)), ohne = ReturnCase(title: "ohne")
        let vorbei = ReturnCase(title: "vorbei", returnBy: day(-2)), weg = ReturnCase(title: "weg", amount: 5, returnBy: day(1)), geld = ReturnCase(title: "geld", amount: 7)
        weg.sentAt = .now
        geld.sentAt = day(-20)
        geld.refundBy = day(-3)
        XCTAssertEqual(RetourenKopf.make([spaet, weg, ohne, vorbei, bald, geld]), .schicken(bald))
        XCTAssertEqual(RetourenKopf.make([weg, ohne, vorbei, geld]), .verpasst(vorbei))
        XCTAssertEqual(RetourenKopf.make([weg, ohne, geld]), .geldFehlt(geld))
        XCTAssertEqual(RetourenKopf.make([weg, ohne]), .ohneFrist(ohne))
        XCTAssertEqual(RetourenKopf.make([weg]), .summe(betrag: 5, anzahl: 1))
        XCTAssertEqual(RetourenKopf.make([weg, geld]).retoure?.uuid, geld.uuid)
        XCTAssertEqual(RetourenKopf.summenZeile([weg, geld]), 12.0.money(), "überfälliges Geld zählt mit")
    }

    // MARK: D2

    /// Ein Knopf nur bei überfällig, „Problem“ und gescheitertem Zustellversuch; er öffnet dieselbe Seite wie die Einzelansicht.
    func testProblemButtonOnlyWhereItHelps() {
        let ueberfaellig = sendung(.inTransit)
        ueberfaellig.expectedDate = day(-1)
        inAllenSprachen { code in
            for s in [ueberfaellig, sendung(.outForDelivery), sendung(.problem), sendung(.attempted)] {
                XCTAssertEqual(s.problemSchritt(), ProblemSchritt(titel: T("detail.open", "UPS"), seite: Carriers.ups.trackingURL(for: s.number)), "\(code) \(s.status)")
            }
        }
        for stand in [ShipmentStatus.added, .inTransit, .delayed, .pickupReady, .delivered] { XCTAssertNil(sendung(stand).problemSchritt(), stand.rawValue) }
        XCTAssertNil(sendung(.outForDelivery, vor: 0).problemSchritt(), "kommt heute")
        let kommtNoch = sendung(.inTransit)
        kommtNoch.expectedDate = day(2)
        XCTAssertNil(kommtNoch.problemSchritt())
    }

    /// Ohne Nummer gibt es beim Dienst nichts zu sehen: Der Knopf öffnet die Sendung und sagt das auch.
    func testProblemButtonWithoutACarrierPageOpensTheShipment() {
        let s = Shipment(number: "", carrierID: "dhl", title: "Bett")
        s.record(.problem)
        inAllenSprachen { code in
            XCTAssertNil(s.problemSchritt()?.seite, code)
            XCTAssertEqual(s.problemSchritt()?.titel, T("start.openShipment"), code)
            XCTAssertNotEqual(T("start.openShipment"), "start.openShipment", code)
        }
    }

    // MARK: D3

    /// In jeder Sprache steht der Name des Erledigten da, dazu was geschehen ist.
    func testUndoNamesTheParcel() throws {
        let container = try speicher()
        inAllenSprachen { code in
            let s = abholung(frist: 5), nav = AppNav()
            s.title = "Kaffeebohnen"
            container.mainContext.insert(s)
            nav.angekommen(s, in: container.mainContext)
            XCTAssertEqual(nav.undo?.ganz, T("undo.pickedUp").replacingOccurrences(of: "%@", with: "Kaffeebohnen"), code)
            for schluessel in ["undo.pickedUp", "undo.sent", "undo.money"] {
                nav.anbieten(T(schluessel), name: "Kleid") {}
                let u = nav.undo
                XCTAssertGreaterThan(u?.ganz.count ?? 0, "Kleid".count + 3, "\(code) \(schluessel)")
            }
        }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        let nav = AppNav()
        nav.anbieten(T("undo.pickedUp"), name: "Kaffeebohnen") {}
        XCTAssertEqual(nav.undo?.ganz, "Kaffeebohnen abgeholt")
        nav.anbieten(T("undo.money"), name: "Stiefel") {}
        XCTAssertEqual(nav.undo?.ganz, "Geld für Stiefel ist da")
        // Ohne eigenen Namen: Dienst und letzte Ziffern.
        let ohne = Shipment(number: "1Z999AA10123456784", carrierID: "ups")
        container.mainContext.insert(ohne)
        nav.angekommen(ohne, in: container.mainContext)
        XCTAssertEqual(nav.undo?.ganz, "UPS ···6784 zugestellt")
        withExtendedLifetime(container) {}
    }

    // MARK: D5

    /// Zeichen wachsen nur bei sehr großer Schrift mit, höchstens auf 28.
    func testSymbolsGrowWithTheLargestText() {
        XCTAssertEqual(Zeichen.punkte(15, .large), 15)
        XCTAssertEqual(Zeichen.punkte(15, .xxxLarge), 15)
        XCTAssertGreaterThan(Zeichen.punkte(15, .accessibility1), 15)
        XCTAssertEqual(Zeichen.punkte(15, .accessibility5), 28)
        XCTAssertLessThanOrEqual(Zeichen.punkte(13, .accessibility5), 28)
    }

    // MARK: D6

    /// Der Tag der Zustellung ist da, solange das Paket zugestellt ist, und derselbe wie im Archiv.
    func testDeliveredParcelKnowsItsDay() {
        let s = sendung(.inTransit, vor: 4)
        XCTAssertNil(s.zugestelltAm)
        s.record(.delivered, at: day(-1))
        XCTAssertEqual(s.zugestelltAm?.shortDay, day(-1).shortDay)
        XCTAssertEqual(s.frueher.map(\.status), [.inTransit, .added], "steht nicht doppelt im Verlauf")
    }

    // MARK: Beim Nachbarn

    /// Ein Nachbar verlangt keinen Code: Dann heißt es nirgends „Code fehlt“, auch nicht für VoiceOver.
    func testNeighbourNeedsNoCode() {
        let s = sendung(.pickupReady)
        XCTAssertTrue(s.vorlesenAbholung().contains(T("ticket.noCode")))
        s.pickupPlace = .neighbour
        XCTAssertEqual(s.codeGesprochen, "")
        XCTAssertEqual(s.vorlesenAbholung(), "Jacke, " + T("place.neighbour"))
        s.pickupCode = "12"
        XCTAssertEqual(s.codeGesprochen, T("pickup.code.spoken", "1 2"))
    }
}

/// Runde 10: Oberfläche „Aushang“ (Kopf, großer Code, Nebenzeilen), Knöpfe bei Retouren und die Punkte U1, U2.
@MainActor
final class RundeZehnTests: XCTestCase {
    private var sprache: String?

    override func setUp() async throws { sprache = UserDefaults.standard.string(forKey: AppLang.key) }

    override func tearDown() async throws { UserDefaults.standard.set(sprache, forKey: AppLang.key) }

    private func inAllenSprachen(_ pruefe: (String) throws -> Void) rethrows {
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            try pruefe(code)
        }
    }

    private func day(_ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: .now) ?? .now }

    private func speicher() throws -> ModelContainer {
        try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func abholung(_ code: String, frist: Int? = 6, name: String = "Winterjacke") -> Shipment {
        let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups", title: name, createdAt: day(-3))
        s.record(.pickupReady, at: day(-1))
        s.pickupCode = code
        s.pickupDeadline = frist.map { day($0) }
        s.pickupAddress = "Packstation 127, Lindenstraße 4"
        return s
    }

    // MARK: Code

    /// Zweizeilig nur bei genau sechs reinen Ziffern.
    func testOnlySixPlainDigitsGetTwoLines() {
        for code in ["482913", "482 913", " 482913 ", "4 8 2 9 1 3"] { XCTAssertTrue(abholung(code).codeInZweiZeilen, code) }
        for code in ["4829", "48291", "4829137", "4829 1376", "GX4 92K", "482-913", "48291A", "٤٨٢٩١٣", ""] { XCTAssertFalse(abholung(code).codeInZweiZeilen, code) }
    }

    /// Zwei Zeilen, an der echten Schrift gemessen: Die Tinte füllt die Zeile, die Kanten stehen höchstens vier auseinander, die Mitte genau.
    func testTwoLineCodeFillsTheRow() throws {
        for breite: CGFloat in [327, 345, 354, 392] {
            for code in ["482 913", "111 111", "147 741", "000 000", "911 119", "777 444"] {
                let satz = try XCTUnwrap(CodeSatz.make(code, breite: breite, zweizeilig: true))
                XCTAssertEqual(satz.zeilen.map(\.count), [3, 3])
                let (a, b) = (satz.zeilen[0], satz.zeilen[1])
                XCTAssertLessThanOrEqual(abs(a[0].links - b[0].links), 4.01, code)
                XCTAssertLessThanOrEqual(abs(a[2].rechts - b[2].rechts), 4.01, code)
                XCTAssertEqual(a[1].mitte, b[1].mitte, accuracy: 0.01, code)
                if satz.groesse < 259 { XCTAssertEqual(satz.tinte, breite, accuracy: 0.6, code) }
                XCTAssertEqual(satz.hoehe, 2 * satz.versal + 20, accuracy: 0.01)
                // Die Ziffern einer Zeile berühren sich nie.
                for zeile in satz.zeilen { for (l, r) in zip(zeile, zeile.dropFirst()) { XCTAssertGreaterThan(r.links - l.rechts, 4, code) } }
                print("Code zweizeilig \(code) in \(breite): \(satz.groesse) pt, Höhe \(satz.hoehe), Tinte \(satz.tinte)")
            }
        }
    }

    /// Eine Zeile: füllt die Breite, höchstens 160 groß, Gruppen als Gruppen zu sehen, aber nicht als zwei Nummern.
    func testOneLineCodeFillsTheRow() throws {
        for breite: CGFloat in [327, 345] {
            for code in ["4829", "48291", "482 913", "4829 1376", "GX4 92K", "482-913", "7 041 556", "12"] {
                let satz = try XCTUnwrap(CodeSatz.make(code, breite: breite, zweizeilig: false), code)
                XCTAssertEqual(satz.zeilen.count, 1)
                XCTAssertLessThanOrEqual(satz.groesse, 160.01)
                XCTAssertLessThanOrEqual(satz.tinte, breite + 0.6, code)
                if satz.groesse < 109 || (satz.groesse > 111 && satz.groesse < 159) { XCTAssertEqual(satz.tinte, breite, accuracy: 0.6, code) }
                XCTAssertEqual(satz.staerke, satz.groesse >= 110 ? .regular : .medium, "\(code) \(satz.groesse)")
                print("Code einzeilig \(code) in \(breite): \(satz.groesse) pt, Tinte \(satz.tinte)")
            }
            let z = try XCTUnwrap(CodeSatz.make("482 913", breite: breite, zweizeilig: false)).zeilen[0]
            let luecken = zip(z, z.dropFirst()).map { $1.links - $0.rechts }
            print("Lücken 482 913 in \(breite): \(luecken)")
            for i in [0, 1, 3, 4] { XCTAssertLessThanOrEqual(luecken[i], 16) }
            XCTAssertGreaterThanOrEqual(luecken[2], 24)
        }
    }

    /// Sehr lange Codes bekommen eine feste Größe und brechen nur hinter Bindestrich oder Leerzeichen um. Kopiert wird das Eingegebene.
    func testVeryLongCodeWraps() {
        let lang = "7041556-2291-KX-88034"
        XCTAssertNil(CodeSatz.make(lang, breite: 345, zweizeilig: false))
        XCTAssertEqual(CodeSatz.langeGroesse(lang, breite: 345), 40)
        XCTAssertLessThan(CodeSatz.langeGroesse(lang + "-" + lang + "-" + lang, breite: 327), 40)
        XCTAssertEqual(CodeSatz.mitTrennstellen(lang).replacingOccurrences(of: "\u{200B}", with: ""), lang)
        XCTAssertNil(CodeSatz.make("", breite: 345, zweizeilig: false))
    }

    /// VoiceOver liest eine Nummer, nie zwei Zeilen; gespeichert bleibt, was eingegeben wurde.
    func testCodeIsSpokenAsOneNumber() {
        let s = abholung("482913")
        XCTAssertEqual(s.codeGesprochen, T("pickup.code.spoken", "4 8 2 9 1 3"))
        XCTAssertFalse(s.vorlesenAbholung().contains("\n"))
        XCTAssertEqual(s.pickupCode, "482913")
        XCTAssertFalse(s.codeText.contains("\n"))
        // Kopiert wird eine einzige Zeichenfolge, egal wie der Code dasteht.
        XCTAssertEqual(s.codeZumKopieren, "482913")
        XCTAssertEqual(abholung(" 482 913 ").codeZumKopieren, "482913")
        XCTAssertEqual(abholung("7041556-2291-KX-88034").codeZumKopieren, "7041556-2291-KX-88034")
    }

    // MARK: Kopf

    /// Das Bild ist so hoch wie der Text daneben, und nichts stößt daran: gemessen mit der echten Schrift, groß und klein.
    func testHeadGeometry() {
        for breite: CGFloat in [327, 345, 354] {
            let jacke = KopfMotiv.paket(PaketForm(.hoch), etikett: true), schuhe = KopfMotiv.paket(PaketForm(.breit))
            let eine = KopfSatz(titel: "Winterjacke", lage: abholung("482913").abholLage(), unter: "Packstation 127", motiv: jacke, breite: breite)
            XCTAssertEqual(eine.titelZeilen, 1)
            XCTAssertTrue(eine.lageNeben)
            XCTAssertEqual(eine.bildHoehe, 74)
            XCTAssertEqual(eine.hoehe, 96, accuracy: 2)
            let heute = KopfSatz(titel: "Heute:\nLaufschuhe", lage: nil, unter: "DPD", motiv: schuhe, breite: breite)
            XCTAssertEqual(heute.titelZeilen, 2)
            XCTAssertEqual(heute.stil, .titel)
            XCTAssertEqual(heute.bildHoehe, 80)
            let lang = KopfSatz(titel: "Weihnachtsgeschenk für Tante Ingeborg", lage: nil, motiv: .paket(PaketForm(.gleich, gespiegelt: true)), breite: breite, sprache: "de")
            XCTAssertEqual(lang.stil, .titelKlein)
            XCTAssertEqual(lang.bildHoehe, 68)
            XCTAssertLessThanOrEqual(lang.titelZeilen, 3)
            XCTAssertFalse(lang.titel.contains(Silben.weich), "passt ungetrennt: \(breite)")
            for s in [eine, heute, lang] {
                XCTAssertGreaterThanOrEqual(s.bildBreite, 48)
                XCTAssertLessThanOrEqual(s.platz + KopfSatz.abstand, breite)
                for wort in s.titel.components(separatedBy: CharacterSet(charactersIn: " \n")) { XCTAssertLessThanOrEqual(s.stil.breite(wort, .large), s.platz + 1, wort) }
                if s.lageNeben { for teil in s.lage.components(separatedBy: "\n") { XCTAssertLessThanOrEqual(Stil.lage.breite(teil, .large), s.platz + 1, teil) } }
                print("Kopf \(breite) \(s.titel.replacingOccurrences(of: "\n", with: "|")): \(s.stil) \(s.titelZeilen) Zeilen, Bild \(s.bildBreite)x\(s.bildHoehe), Platz \(s.platz), Höhe \(s.hoehe)")
            }
        }
    }

    /// Bricht die Lagezeile um, bleibt das Datum mit seinem Wort zusammen.
    func testStatusLineBreaksBeforeTheDate() {
        XCTAssertEqual(Lage(text: "Geld überfällig seit So. 20. Dez.", datum: "So. 20. Dez.").mitUmbruch("de"), "Geld überfällig\nseit So. 20. Dez.")
        XCTAssertEqual(Lage(text: "À retirer jusqu’au mer. 30 déc.", datum: "mer. 30 déc.").mitUmbruch("fr"), "À retirer jusqu’au\nmer. 30 déc.")
        XCTAssertEqual(Lage(text: "Recoger hasta el mié 30 dic", datum: "mié 30 dic").mitUmbruch("es"), "Recoger\nhasta el mié 30 dic")
        XCTAssertEqual(Lage(text: "Heute letzter Tag").mitUmbruch("de"), "Heute letzter Tag")
    }

    func testTitleBreaks() {
        XCTAssertEqual("Heute: 3 Pakete".nachDoppelpunkt, "Heute:\n3 Pakete")
        XCTAssertEqual("Winterjacke abholen".nachDoppelpunkt, "Winterjacke abholen")
        XCTAssertEqual("Keine Retoure offen".zweizeilig, "Keine\nRetoure offen")
        XCTAssertEqual("Rozpoznano: UPS".zweizeilig, "Rozpoznano:\nUPS")
        XCTAssertEqual("Kleid, Größe 38".zahlBleibt, "Kleid, Größe\u{00A0}38")
        XCTAssertEqual("Heute: 3 Pakete".zahlBleibt, "Heute: 3 Pakete")
    }

    /// Titel 72 oder 112 vom oberen Rand, auf dem kleinen iPhone 30 und 78.
    func testTitlesStartAtTheSameHeight() {
        for leiste: CGFloat in [59, 62] {
            XCTAssertEqual(leiste + Mass.obenBei(leiste), 72)
            XCTAssertEqual(leiste + 44 + Mass.unterKopfBei(leiste), 112)
        }
        XCTAssertEqual(20 + Mass.obenBei(20), 30)
        // Dort beginnt die Kopfzeile vier unter der Statusleiste.
        XCTAssertEqual(20 + 4 + 44 + Mass.unterKopfBei(20), 78)
    }

    // MARK: Startliste

    /// Feste Folge der Gruppen, jede offene Sendung genau einmal.
    func testStartGroupsKeepTheirOrder() {
        func sendung(_ name: String, _ stand: ShipmentStatus, erwartet: Int? = nil) -> Shipment {
            let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups", title: name, createdAt: day(-4))
            if stand != .added { s.record(stand, at: stand == .outForDelivery ? .now : day(-1)) }
            s.expectedDate = erwartet.map { day($0) }
            return s
        }
        let alle = [sendung("neu", .added), sendung("unterwegs", .inTransit), sendung("später", .inTransit, erwartet: 5), sendung("auch später", .inTransit, erwartet: 5),
                    sendung("morgen", .inTransit, erwartet: 1), sendung("Problem", .problem), abholung("1"), abholung("2"), abholung("3"),
                    sendung("heute", .outForDelivery), sendung("auch heute", .outForDelivery)]
        let gruppen = StartInhalt.make(open: alle).gruppen()
        XCTAssertEqual(gruppen.map(\.wann.text), [T("day.today").grossAmAnfang, T("tab.pickup"), T("start.when.check"), T("day.tomorrow").grossAmAnfang, day(5).shortDay,
                                                  T("status.inTransit"), T("start.when.new")])
        XCTAssertEqual(gruppen.reduce(0) { $0 + $1.sendungen.count + $1.weitere }, alle.count)
        XCTAssertEqual(gruppen[1].weitere, 2)
        // Nur eine heute: Sie steht im Kopf und nicht noch einmal in der Liste.
        XCTAssertFalse(StartInhalt.make(open: [alle[9], alle[0]]).gruppen().contains { $0.wann == .heute })
    }

    /// Zwischen Wann-Wort und Inhalt bleiben in jeder Sprache 16 frei, ohne Umbruch.
    func testFirstColumnNeverTouchesTheContent() {
        inAllenSprachen { code in
            var worte: [(String, String?)] = [.heute, .abholen, .klaeren, .morgen, .unterwegs, .neu].map { (w: Wann) in (w.text, nil) }
            worte += (0..<366).map { let w = Wann.tag(day($0)); return (w.text, w.kurz) }
            worte.append((T("detail.numberShort"), nil))
            worte.append((T("day.yesterday").grossAmAnfang, nil))
            for stufe: DynamicTypeSize in [.large, .xxxLarge] {
                for (wort, kurz) in worte {
                    let s = WannSatz(wort, kurz: kurz, stufe: stufe)
                    let breite = (s.text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: s.groesse, weight: .medium)]).width
                    XCTAssertLessThanOrEqual(breite, Mass.spalte - 16, "\(code) \(s.text)")
                    if stufe == .large { XCTAssertGreaterThanOrEqual(s.groesse, 12, "\(code) \(s.text)") }
                }
            }
        }
    }

    // MARK: Nebenzeilen

    /// Text und Knopf kommen sich in keiner Sprache nahe, auch nicht auf dem kleinen iPhone; Code und Betrag bleiben ganz.
    func testSideRowsKeepTheirDistance() {
        inAllenSprachen { code in
            for breite: CGFloat in [327, 345] {
                for schluessel in ["pickup.done.short", "returns.done.sent.short", "returns.done.money"] {
                    let m = NebenMass(knopf: T(schluessel), daneben: "Schuhhaus Bremer · 1.289,95 €", breite: breite, stufe: .large)
                    XCTAssertFalse(m.darunter, "\(code) \(schluessel) \(breite)")
                    XCTAssertGreaterThanOrEqual(m.platz, NebenMass.mindestens)
                    XCTAssertLessThanOrEqual(m.platz + NebenMass.luecke + Stil.knopf.breite(T(schluessel), .large) + 2 * m.rand, breite + 0.01)
                    // Vom Laden bleiben mindestens ein paar Buchstaben, der Betrag steht immer ganz da.
                    XCTAssertGreaterThanOrEqual(m.platz - Stil.neben.breite(" · " + 1289.95.money(), .large), 30, "\(code) \(schluessel) \(breite)")
                }
                let platz = NebenMass(knopf: T("pickup.done.short"), daneben: "", breite: breite, stufe: .large).platz
                for abholcode in ["7 041 556", "GX4 92K", "4829 1376"] { XCTAssertLessThanOrEqual(Stil.code.breite(abholcode, .large), platz, "\(code) \(abholcode)") }
            }
        }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        XCTAssertTrue(NebenMass(knopf: "Ein sehr langes Wort für einen Knopf", daneben: "", breite: 327, stufe: .large).darunter)
    }

    /// Jeder große Knopf passt in jeder Sprache in eine Zeile: Nur so sind alle gleich hoch.
    func testMainButtonsStayOnOneLine() {
        inAllenSprachen { code in
            for schluessel in ["pickup.done.long", "returns.done.sent", "returns.done.money", "detail.arrived", "pickup.enterCode", "start.openShipment"] {
                XCTAssertLessThanOrEqual(Stil.knopf.breite(T(schluessel), .large), 327 - 40, "\(code) \(schluessel)")
            }
        }
    }

    // MARK: Retouren

    /// „Ich hab’s abgeschickt“ und „Geld ist da“ tragen heute ein, rechnen den Geldtag wie das Blatt und lassen sich zurücknehmen.
    func testReturnButtonsRecordTodayAndCanBeUndone() throws {
        let container = try speicher()
        let context = container.mainContext
        let r = ReturnCase(title: "Kleid", amount: 49.95, returnBy: day(3))
        context.insert(r)
        let nav = AppNav()
        nav.abgeschickt(r, in: context)
        XCTAssertEqual(r.phase, .waitingRefund)
        let gesendet = try XCTUnwrap(r.sentAt)
        XCTAssertEqual(Ledger.daysUntil(gesendet), 0)
        XCTAssertEqual(r.refundBy, Ledger.defaultRefundBy(sentAt: gesendet))
        XCTAssertEqual(nav.undo?.ganz, T("undo.sent").replacingOccurrences(of: "%@", with: "Kleid"))
        nav.zuruecknehmen()
        XCTAssertEqual(r.phase, .toSend)
        XCTAssertNil(r.sentAt)
        XCTAssertNil(r.refundBy)

        nav.abgeschickt(r, in: context)
        nav.geldIstDa(r, in: context)
        XCTAssertEqual(r.phase, .done)
        XCTAssertEqual(Ledger.refundPendingSum([r]), 0)
        nav.zuruecknehmen()
        XCTAssertEqual(r.phase, .waitingRefund)
        XCTAssertNotNil(r.sentAt, "nur der letzte Schritt")

        // Gelöscht: „Rückgängig“ gilt jetzt dem Löschen, nicht mehr dem Geld.
        nav.geldIstDa(r, in: context)
        nav.loeschen(r, in: context)
        XCTAssertEqual(nav.undo?.vorlage, T("undo.deleted"))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ReturnCase>()), 0)
    }

    // MARK: U2

    /// Abgeholt, dann als Problem gemeldet: Der alte Code ist verbraucht, es ist keine Abholung mehr. „Rückgängig“ holt alles zurück.
    func testDeliveredPickupWithAProblemIsNoPickup() throws {
        let container = try speicher()
        let context = container.mainContext
        for neu in [ShipmentStatus.problem, .delayed, .attempted, .inTransit, .outForDelivery] {
            let s = abholung("482913")
            context.insert(s)
            let nav = AppNav(), frist = s.pickupDeadline
            nav.angekommen(s, in: context)
            nav.waehleStand(neu, fuer: s, in: context)
            XCTAssertEqual(s.status, neu)
            XCTAssertFalse(s.needsPickup, neu.rawValue)
            XCTAssertTrue(ReminderPlanner.plans(shipments: [s], returns: []).allSatisfy { !$0.id.hasPrefix("paket.pick.") }, neu.rawValue)
            nav.zuruecknehmen()
            XCTAssertEqual(s.status, .delivered)
            XCTAssertEqual(s.pickupCode, "482913")
            XCTAssertEqual(s.pickupDeadline, frist)
        }
        // „Liegt zur Abholung“ behält ihn: Dann liegt es wirklich noch da.
        let s = abholung("482913")
        context.insert(s)
        let nav = AppNav()
        nav.angekommen(s, in: context)
        nav.waehleStand(.pickupReady, fuer: s, in: context)
        XCTAssertTrue(s.needsPickup)
        XCTAssertEqual(s.pickupCode, "482913")
    }

    // MARK: Lage, Ich

    func testPickupStatusLine() {
        XCTAssertEqual(abholung("482913", frist: 6).abholLage(), Lage(text: T("pickup.by", day(6).shortDay), datum: day(6).shortDay))
        XCTAssertEqual(abholung("482913", frist: 2).abholLage().ton, .knapp)
        XCTAssertEqual(abholung("482913", frist: 0).abholLage(), Lage(text: T("slip.today"), ton: .knapp))
        XCTAssertEqual(abholung("482913", frist: -1).abholLage().ton, .warnt)
        // Ohne Code ist das die Lage, eine bekannte Frist rückt vor den Ort.
        let ohne = abholung("")
        XCTAssertEqual(ohne.abholLage(), Lage(text: T("ticket.noCode")))
        XCTAssertTrue(ohne.abholUnterzeile().hasPrefix(T("pickup.by", day(6).shortDay) + "\n"))
        XCTAssertEqual(abholung("", frist: nil).abholUnterzeile(), abholung("").placeText)
        let zugestellt = abholung("482913")
        zugestellt.record(.delivered, at: day(-1))
        XCTAssertEqual(zugestellt.lage().text, T("detail.delivered.on", day(-1).shortDay))
    }

    func testMePageNamesTheSlots() {
        inAllenSprachen { code in
            for (sendungen, retouren) in [(0, 0), (1, 1), (5, 2), (7, 3)] {
                let s = ProfileView.stand(sendungen: sendungen, retouren: retouren, plus: false)
                XCTAssertTrue(s.lage.text.contains("\(sendungen)") && s.lage.text.contains("5"), "\(code) \(s.lage.text)")
                XCTAssertTrue(s.satz.hasSuffix(Ledger.platzSatz(offen: sendungen)), code)
                XCTAssertFalse(s.lage.haken)
            }
            let plus = ProfileView.stand(sendungen: 9, retouren: 4, plus: true)
            XCTAssertEqual(plus.lage.text, T("ich.plusActive"))
            XCTAssertTrue(plus.satz.contains("9") && plus.satz.contains("4"), code)
        }
    }

    /// Zwei Fälle, zwei Sätze: nichts in der Zwischenablage oder etwas anderes angetippt.
    func testPasteAndTapHaveTheirOwnMessage() {
        inAllenSprachen { code in
            let a = AddShipmentView.Herkunft.einsetzen.meldung, b = AddShipmentView.Herkunft.antippen.meldung
            XCTAssertNotEqual(a, b, code)
            XCTAssertNotEqual(a, "add.paste.none", code)
        }
    }

    /// Alle Beispieldaten für die Bildschirmfotos lassen sich anlegen.
    func testDemoDataForEveryPhoto() throws {
        for art in ["", "heute3", "fuenf", "abholung", "zweiabholen", "drei", "lang", "ohne", "problem", "problemname", "frist", "ohnefrist", "nachbar", "letzter",
                    "langername", "tage3", "tage14"] {
            let container = try speicher()
            DemoData.seed(into: container.mainContext, art: art)
            let alle = try container.mainContext.fetch(FetchDescriptor<Shipment>())
            XCTAssertGreaterThan(alle.count, 6, art)
            XCTAssertEqual(Set(alle.map(\.uuid)).count, alle.count, art)
            withExtendedLifetime(container) {}
        }
        let container = try speicher()
        DemoData.seed(into: container.mainContext, art: "problem", retouren: "weg", code: "")
        let offen = try container.mainContext.fetch(FetchDescriptor<Shipment>()).filter(\.isOpen)
        guard case .ausnahme(let s) = StartInhalt.make(open: offen).kopf else { return XCTFail("Problem im Kopf erwartet") }
        XCTAssertEqual(s.title, T("demo.gift"))
        withExtendedLifetime(container) {}
    }
}

/// Runde 11: Punkte V1 bis V6 der Funktionsprüfung und der Feinschliff aus drei Design-Prüfungen.
@MainActor
final class RundeElfTests: XCTestCase {
    private var sprache: String?

    override func setUp() async throws { sprache = UserDefaults.standard.string(forKey: AppLang.key) }

    override func tearDown() async throws { UserDefaults.standard.set(sprache, forKey: AppLang.key) }

    private func inAllenSprachen(_ pruefe: (String) throws -> Void) rethrows {
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            try pruefe(code)
        }
    }

    private func day(_ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: .now) ?? .now }

    private func abholung(_ code: String, frist: Int?) -> Shipment {
        let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups", title: "Winterjacke", createdAt: day(-3))
        s.record(.pickupReady, at: day(-1))
        s.pickupCode = code
        s.pickupDeadline = frist.map { day($0) }
        s.pickupAddress = "Packstation 127, Lindenstraße 4"
        return s
    }

    /// V1: Den Geldtag hat die App gerechnet. Das steht dabei, und danach wird nichts rot. Rot nur bei einem Tag, den der Nutzer selbst eingetragen hat.
    func testEstimatedMoneyDayIsNeverRed() {
        inAllenSprachen { code in
            for vor in 0...40 {
                let r = ReturnCase(title: "Stiefel", amount: 89.95, returnBy: day(3))
                r.sentAt = day(-vor)
                r.refundBy = Ledger.defaultRefundBy(sentAt: day(-vor))
                XCTAssertTrue(r.geldtagGeschaetzt, "\(code) \(vor)")
                let schritt = RetourenSchritt(r)
                XCTAssertEqual(schritt.lage.ton, .normal, "\(code) \(vor)")
                XCTAssertEqual(schritt.zeile.ton, .normal, "\(code) \(vor)")
                XCTAssertEqual(schritt.schaetzung, T("returns.estimate"))
                XCTAssertTrue(schritt.schaetzung.contains("14"), code)
                XCTAssertTrue(r.vorlesen().hasSuffix(T("returns.estimate")), code)
                if vor <= 14 {
                    XCTAssertEqual(schritt.zeile.text, T("returns.refund.about", day(14 - vor).dayMonth), "\(code) \(vor)")
                } else {
                    XCTAssertEqual(schritt.lage.text, T("returns.refund.amount", 89.95.money()), "\(code) \(vor)")
                    XCTAssertEqual(schritt.zusatz, T("returns.estimated"), "\(code) \(vor)")
                    XCTAssertEqual(schritt.rat, "", "kein Vorwurf an den Laden")
                }
                // Ein eigener Tag: vorher als Erwartung, danach rot mit seinem Datum.
                r.refundBy = Ledger.noon(day(13 - vor))
                XCTAssertFalse(r.geldtagGeschaetzt, "\(code) \(vor)")
                let eigener = RetourenSchritt(r)
                XCTAssertEqual(eigener.schaetzung, "")
                XCTAssertEqual(eigener.lage.ton, vor > 13 ? .warnt : .normal, "\(code) \(vor)")
            }
        }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        let r = ReturnCase(title: "Kleid")
        r.sentAt = .now
        r.refundBy = Ledger.defaultRefundBy(sentAt: .now)
        let satz = RetourenSchritt(r).zeile.text.replacingOccurrences(of: "\u{00A0}", with: " ")
        XCTAssertTrue(satz.hasPrefix("Geld erwartet bis etwa "), satz)
        XCTAssertEqual(RetourenSchritt(r).schaetzung.replacingOccurrences(of: "\u{00A0}", with: " "), "Schätzung: 14 Tage")
    }

    /// Die Sätze zum Geldtag stehen unter dem Knopf in einer Zeile, auch auf dem kleinen iPhone.
    func testMoneyLinesFitOneLine() {
        inAllenSprachen { code in
            for tag in stride(from: 0, to: 366, by: 5) {
                for satz in [T("returns.refund.about", day(tag).dayMonth), T("returns.refund.by", day(tag).shortDay), T("returns.refund.due.row")] {
                    XCTAssertLessThanOrEqual(Stil.neben.breite(satz, .large), 327, "\(code) \(satz)")
                }
                XCTAssertLessThanOrEqual(Stil.nebenStark.breite(T("returns.lage.moneyLate", day(tag).shortDay), .large), 327, code)
            }
        }
    }

    /// V2: Die Einzelansicht liest Code, Ort und Frist mit, auch bei einem Problem; eine abgelaufene Frist steht dort als Satz.
    func testDetailReadsCodeAndDeadline() {
        inAllenSprachen { code in
            let s = abholung("482913", frist: 5)
            for teil in [s.codeGesprochen, s.placeLine] + s.fristGesprochen() { XCTAssertTrue(s.vorlesenEinzeln().contains(teil), "\(code) \(teil)") }
            XCTAssertNil(s.fristNebenProblem())
            s.record(.problem)
            for teil in [s.lage().text, s.codeGesprochen] + s.fristGesprochen() { XCTAssertTrue(s.vorlesenEinzeln().contains(teil), "\(code) \(teil)") }
            XCTAssertNil(s.fristNebenProblem(), "das Band zeigt sie")
            s.pickupDeadline = day(-2)
            XCTAssertEqual(s.fristNebenProblem()?.text, T("pickup.overdue", day(-2).shortDay), code)
            XCTAssertTrue(s.vorlesenEinzeln().contains(T("pickup.overdue", day(-2).fullDay)), code)
        }
        XCTAssertNil(abholung("482913", frist: -2).fristNebenProblem(), "steht schon in der Lagezeile")
    }

    /// V3: Ohne Code gibt es nichts zu kopieren.
    func testNothingToCopyWithoutACode() {
        XCTAssertTrue(abholung("  ", frist: 3).codeZumKopieren.isEmpty)
        XCTAssertFalse(abholung("482 913", frist: 3).codeZumKopieren.isEmpty)
    }

    /// V4, W5: Ein zweiter Tipp innerhalb von 0,6 Sekunden zählt nicht; nach einer Bewegung ist die Pause kürzer.
    func testQuickSecondTapIsIgnored() {
        let nav = AppNav(), jetzt = Date.now
        XCTAssertTrue(nav.tippFrei(jetzt))
        XCTAssertFalse(nav.tippFrei(jetzt.addingTimeInterval(0.2)))
        XCTAssertFalse(nav.tippFrei(jetzt.addingTimeInterval(0.59)))
        XCTAssertTrue(nav.tippFrei(jetzt.addingTimeInterval(0.7)))
        nav.tippPauseNeu(jetzt.addingTimeInterval(1.5))
        XCTAssertFalse(nav.tippFrei(jetzt.addingTimeInterval(1.8)))
        XCTAssertTrue(nav.tippFrei(jetzt.addingTimeInterval(1.9)))
        // Während Band und Karton sich bewegen, zählt gar keiner.
        XCTAssertTrue(nav.tippFrei(jetzt.addingTimeInterval(10), dauer: AppNav.bewegungsPause))
        XCTAssertFalse(nav.tippFrei(jetzt.addingTimeInterval(11.4)))
        // Uhr zurückgestellt: nicht für immer gesperrt.
        XCTAssertTrue(nav.tippFrei(jetzt.addingTimeInterval(-3600)))
    }

    /// V5: Ein eingetragener Tag heißt „erwartet“ und zeigt, dass er sich ändern lässt. „Kommt“ heißt es nur, wenn es im Wagen ist.
    func testExpectedDayIsCalledExpected() {
        inAllenSprachen { code in
            let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups", title: "Buch", createdAt: day(-3))
            s.record(.inTransit, at: day(-1))
            XCTAssertEqual(s.lage(), Lage(text: T("status.inTransit"), pfeil: true), code)
            s.expectedDate = day(5)
            XCTAssertEqual(s.lage(), Lage(text: T("detail.expects.on", day(5).shortDay), datum: day(5).shortDay, pfeil: true), code)
            s.expectedDate = day(1)
            XCTAssertEqual(s.lage(), Lage(text: T("detail.expects", T("day.tomorrow")), pfeil: true), code)
            s.expectedDate = .now
            XCTAssertEqual(s.lage(), Lage(text: T("detail.expects", T("day.today")), pfeil: true), code)
            XCTAssertTrue(s.kommtHeute())
            s.record(.outForDelivery)
            XCTAssertEqual(s.lage(), Lage(text: T("detail.comes", T("day.today"))), code)
            XCTAssertTrue(s.kommtHeute())
            s.record(.problem)
            XCTAssertFalse(s.kommtHeute(), "bei einem Problem führt der Hauptknopf zum Dienst")
        }
    }

    /// V6: Ohne Betrag fragt die Erinnerung nach dem Geld, nie nach 0,00 €.
    func testReminderWithoutAnAmountNamesTheItem() {
        inAllenSprachen { code in
            let r = ReturnCase(title: "Kleid")
            r.sentAt = .now
            r.refundBy = day(14)
            func text() -> String { ReminderPlanner.plans(shipments: [], returns: [r]).first?.body ?? "" }
            XCTAssertEqual(text(), T("remind.refund.none", "Kleid"), code)
            XCTAssertFalse(text().contains("0"), code)
            r.amount = 49.95
            XCTAssertEqual(text(), T("remind.refund", 49.95.money()), code)
        }
    }

    /// Im Titel steht nie eine Zahl allein: Doppelpunkt, Umbruch, dann Zahl und Wort zusammen. Polnisch gebeugt.
    func testNumberStaysWithItsWord() {
        inAllenSprachen { code in
            for n in 2...30 {
                let zeilen = Mehrzahl("start.today", n).nachDoppelpunkt.zahlMitWort.components(separatedBy: "\n")
                XCTAssertEqual(zeilen.count, 2, code)
                XCTAssertTrue(zeilen[1].hasPrefix("\(n)\u{00A0}"), "\(code) \(zeilen)")
                XCTAssertGreaterThan(zeilen[1].count, 4, code)
            }
            for n in 1...30 {
                for zeile in Mehrzahl("start.open", n).zahlMitWort.zweizeilig.components(separatedBy: "\n") { XCTAssertNil(Int(zeile), "\(code) \(zeile)") }
            }
        }
        UserDefaults.standard.set("pl", forKey: AppLang.key)
        XCTAssertEqual([2, 4, 5, 12, 14, 22, 25].map { Mehrzahl("start.today", $0) },
                       ["Dziś: 2 przesyłki", "Dziś: 4 przesyłki", "Dziś: 5 przesyłek", "Dziś: 12 przesyłek", "Dziś: 14 przesyłek", "Dziś: 22 przesyłki", "Dziś: 25 przesyłek"])
    }

    /// Die Zeile „Rückgängig“ zeigt den ganzen Namen oder keinen, nie einen halben. Ein Bandrest klebt dort nur nach dem Abholen und Abschicken.
    func testUndoNeverCutsAName() throws {
        let container = try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let nav = AppNav()
        inAllenSprachen { code in
            // Auch jeder Stand, den man von Hand wählt, kann in der Zeile stehen.
            for vorlage in ["undo.pickedUp", "undo.sent", "undo.money"].map({ T($0) }) + ShipmentStatus.allCases.map({ AppNav.vorlage($0) }) {
                for name in ["Tee", T("demo.sparepart"), T("demo.gift")] {
                    nav.anbieten(vorlage, name: name, band: true) {}
                    guard let u = nav.undo else { return XCTFail(code) }
                    XCTAssertFalse(u.kurz.isEmpty, code)
                    for breite: CGFloat in [327, 345] {
                        for stufe: DynamicTypeSize in [.large, .accessibility5] {
                            let text = UndoSatz.text(u, breite: breite, stufe: stufe)
                            XCTAssertTrue([u.ganz, u.kurz].contains(text), code)
                            let gilt = min(stufe, .accessibility1), platz = breite - (gilt.isAccessibilitySize ? 8 : 54) - Stil.stark.breite(T("action.undo"), gilt)
                            XCTAssertLessThanOrEqual(Stil.text.zeilen(text, in: platz, gilt), gilt.isAccessibilitySize ? 2 : 1, "\(code) \(breite) \(text)")
                            for wort in text.components(separatedBy: " ") { XCTAssertLessThanOrEqual(Stil.text.breite(wort, gilt), platz, "\(code) \(breite) \(wort)") }
                        }
                    }
                }
            }
        }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        nav.anbieten(T("undo.pickedUp"), name: "Ersatzteil Spülmaschine", band: true) {}
        XCTAssertEqual(try UndoSatz.text(XCTUnwrap(nav.undo), breite: 345, stufe: .large), "Abgeholt")
        nav.anbieten(T("undo.pickedUp"), name: "Kaffeebohnen", band: true) {}
        XCTAssertEqual(try UndoSatz.text(XCTUnwrap(nav.undo), breite: 345, stufe: .large), "Kaffeebohnen abgeholt")

        let r = ReturnCase(title: "Kleid", amount: 5, returnBy: day(3))
        container.mainContext.insert(r)
        nav.abgeschickt(r, in: container.mainContext)
        XCTAssertEqual(nav.undo?.band, true)
        nav.geldIstDa(r, in: container.mainContext)
        XCTAssertEqual(nav.undo?.band, false)
        withExtendedLifetime(container) {}
    }

    /// Das Band reißt von links nach rechts ab, am Ende ist nichts mehr da. Der Rest hat an beiden Enden Zacken.
    func testTapeTearsFromLeftToRight() {
        let zeile = CGRect(x: 0, y: 0, width: 345, height: 16)
        var links: CGFloat = -1
        for riss: CGFloat in [0, 0.25, 0.5, 0.75] {
            let form = BandStueck(felder: 7, von: 0, bis: 7, gezackt: true, ende: true, riss: riss).path(in: zeile).boundingRect
            XCTAssertEqual(form.maxX, 345, accuracy: 0.01)
            XCTAssertEqual(form.minX, 345 * riss, accuracy: 0.01)
            XCTAssertGreaterThan(form.minX, links)
            links = form.minX
        }
        XCTAssertTrue(BandStueck(felder: 7, von: 0, bis: 7, gezackt: true, ende: true, riss: 1).path(in: zeile).isEmpty)
        let rest = BandRest().path(in: CGRect(x: 0, y: 0, width: 28, height: 12))
        XCTAssertEqual(rest.boundingRect, CGRect(x: 0, y: 0, width: 28, height: 12))
        XCTAssertTrue(rest.contains(CGPoint(x: 14, y: 6)))
        XCTAssertFalse(rest.contains(CGPoint(x: 0.5, y: 2)) || rest.contains(CGPoint(x: 27.5, y: 2)), "Zacken")
    }
}

/// Runde 12: Frist als Text in den Zeilen, ein Hauptknopf überall, Grund bei „Klären“, Uhrzeit im Verlauf, Geld mit Betrag, W1 bis W5.
@MainActor
final class RundeZwoelfTests: XCTestCase {
    private var sprache: String?

    override func setUp() async throws { sprache = UserDefaults.standard.string(forKey: AppLang.key) }

    override func tearDown() async throws { UserDefaults.standard.set(sprache, forKey: AppLang.key) }

    private func inAllenSprachen(_ pruefe: (String) throws -> Void) rethrows {
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            try pruefe(code)
        }
    }

    private func day(_ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: .now) ?? .now }

    private func sendung(_ stand: ShipmentStatus, vor tagen: Int = 1, grund: String = "") -> Shipment {
        let s = Shipment(number: "H1001234567890123456", carrierID: "hermes", title: "Kinderbett", createdAt: day(-9))
        if stand != .added { s.record(stand, note: grund, at: day(-tagen)) }
        return s
    }

    private func gemessen(_ zeile: FristZeile, _ stufe: DynamicTypeSize = .large) -> CGFloat {
        Stil.nebenStark.breite(zeile.stark, stufe) + Stil.neben.breite(zeile.rest, stufe)
    }

    // MARK: Fristzeile

    /// Jeder Tag bis zur Frist hat seinen Satz: Zahl und Tag, „morgen“, „heute“; knapp nach derselben Regel wie im Kopf.
    func testDeadlineRowNamesDaysAndDate() {
        inAllenSprachen { code in
            for n in 2...40 {
                let z = FristZeile.make(day(n))
                XCTAssertEqual(z?.stark, T("row.days", n), code)
                XCTAssertTrue(z?.stark.contains("\(n)") ?? false, code)
                XCTAssertEqual(z?.rest, ", " + T("ticket.until", day(n).shortDay), code)
                XCTAssertEqual(z?.ton, Frist(day(n)).knapp ? .knapp : .normal, "\(code) \(n)")
            }
            XCTAssertEqual(FristZeile.make(day(1)), FristZeile(stark: T("row.tomorrow"), rest: ", " + day(1).shortDay, ton: .knapp), code)
            XCTAssertEqual(FristZeile.make(day(0)), FristZeile(stark: T("slip.today").kleinAmAnfang, ton: .knapp), code)
            XCTAssertNil(FristZeile.make(day(-1)), code)
            XCTAssertNil(FristZeile.make(nil), code)
            let s = sendung(.pickupReady)
            XCTAssertNil(s.fristZeile(), code)
            s.pickupDeadline = day(-1)
            XCTAssertEqual(s.fristZeile(), FristZeile(stark: T("pickup.overdue", day(-1).shortDay), ton: .warnt), code)
        }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        XCTAssertTrue(FristZeile.make(day(7))?.text.hasPrefix("noch 7 Tage, bis ") ?? false)
        XCTAssertTrue(FristZeile.make(day(1))?.text.hasPrefix("noch bis morgen, ") ?? false)
        XCTAssertEqual(FristZeile.make(day(0))?.text, "heute letzter Tag")
        UserDefaults.standard.set("pl", forKey: AppLang.key)
        for n in [2, 5, 22] { XCTAssertEqual(FristZeile.make(day(n))?.stark, "jeszcze \(n) dni") }
    }

    /// Unter dem Knopf eine Zeile, in der schmaleren Spalte des Starts höchstens zwei: Umbruch nur nach dem Komma.
    func testDeadlineRowFitsItsColumn() {
        inAllenSprachen { code in
            for n in stride(from: 1, to: 366, by: 4) {
                guard let z = FristZeile.make(day(n))?.gebunden else { return XCTFail(code) }
                XCTAssertLessThanOrEqual(gemessen(z), 327, "\(code) \(z.text)")
                XCTAssertEqual(z.text.filter { $0 == " " }.count, 1, "\(code) \(z.text)")
                // Sehr große Schrift: Der Tag beginnt eine neue Zeile, kein Wort ist breiter als das kleine iPhone.
                let gross = FristZeile.make(day(n))?.untereinander.text ?? ""
                XCTAssertEqual(gross.components(separatedBy: "\n").count, 2, "\(code) \(gross)")
                for wort in gross.components(separatedBy: CharacterSet(charactersIn: " \n")) {
                    XCTAssertLessThanOrEqual(Stil.nebenStark.breite(wort, .accessibility5), 327, "\(code) \(wort)")
                }
                let spalte = 327 - Mass.spalte
                XCTAssertLessThanOrEqual(Stil.nebenStark.breite(z.stark, .large) + 6, spalte, code)
                XCTAssertLessThanOrEqual(Stil.neben.breite(z.rest, .large), spalte, code)
            }
        }
    }

    // MARK: Ein Hauptknopf

    /// Gemessen: Knopf 56, Abstand, „Ändern“, so hoch wie die Seite rechnet, und immer über die ganze Breite.
    func testMainButtonIsAlwaysFullWidth() {
        inAllenSprachen { code in
            for schluessel in ["pickup.done.long", "returns.done.sent", "returns.done.money"] {
                let zeile = KnopfZeile(knopf: T(schluessel), name: "Jacke", kennung: "x", aendern: {}, erledigen: {}).environment(AppNav())
                let groesse = UIHostingController(rootView: zeile).sizeThatFits(in: CGSize(width: 327, height: 2000))
                XCTAssertEqual(groesse.width, 327, accuracy: 0.5, "\(code) \(schluessel)")
                XCTAssertEqual(groesse.height, KnopfZeile.hoehe(.large), accuracy: 1.5, "\(code) \(schluessel)")
            }
        }
    }

    // MARK: Klären

    /// Nur was bekannt ist: gespeicherter Grund, überschrittener Tag, Stand; sonst der Weg zum Dienst. „Problem“ allein steht nirgends.
    func testCheckRowNamesTheReason() {
        inAllenSprachen { code in
            let ohne = sendung(.problem)
            XCTAssertEqual(ohne.ausnahmeGrund(), T("row.look", "Hermes"), code)
            XCTAssertTrue(ohne.vorlesen().contains(T("status.problem")), "VoiceOver hört auch den Stand")
            XCTAssertEqual(sendung(.problem, grund: "Adresse unklar").ausnahmeGrund(), "Adresse unklar", code)
            XCTAssertEqual(sendung(.problem, grund: "  ").ausnahmeGrund(), T("row.look", "Hermes"), code)
            let zuSpaet = sendung(.problem)
            zuSpaet.expectedDate = day(-2)
            XCTAssertEqual(zuSpaet.ausnahmeGrund(), T("detail.since", T("start.overdue"), day(-2).shortDay), code)
            zuSpaet.expectedDate = day(2)
            XCTAssertEqual(zuSpaet.ausnahmeGrund(), T("row.look", "Hermes"), "\(code): Der Tag ist noch nicht vorbei")
            XCTAssertEqual(sendung(.delayed).ausnahmeGrund(), T("status.delayed"), code)
            XCTAssertEqual(sendung(.attempted).ausnahmeGrund(), T("status.attempted"), code)
            let alt = sendung(.inTransit)
            alt.expectedDate = day(-3)
            XCTAssertEqual(alt.ausnahmeGrund(), T("detail.since", T("start.overdue"), day(-3).shortDay), code)
            XCTAssertEqual(sendung(.outForDelivery, vor: 2).ausnahmeGrund(), T("detail.since", T("start.overdue"), day(-2).shortDay), code)
            XCTAssertEqual(sendung(.inTransit).ausnahmeGrund(), "", code)
            for s in [ohne, zuSpaet, alt] { XCTAssertNotEqual(s.ausnahmeGrund(), T("status.problem"), code) }
        }
        let ohneNummer = Shipment(number: "", carrierID: "dhl", title: "Bett")
        ohneNummer.record(.problem)
        XCTAssertEqual(ohneNummer.ausnahmeGrund(), T("start.openShipment"))
    }

    // MARK: Verlauf

    /// Eine Uhrzeit gibt es nur am Stand von heute.
    func testOnlyTodayShowsATime() {
        inAllenSprachen { code in
            XCTAssertEqual(VerlaufTag(tag: .now).uhrzeit(), Date.now.uhrzeit, code)
            for n in [-1, -2, -30] { XCTAssertEqual(VerlaufTag(tag: day(n)).uhrzeit(), "", code) }
        }
    }

    /// Auf den Fotos ist es 9:41: Kein Eintrag von heute darf später sein, und der Verlauf läuft vorwärts.
    func testDemoTimesAreBeforeTheClockOnThePhotos() throws {
        for art in ["", "heute3", "abholung", "drei", "problem", "problemname", "lang", "fuenf"] {
            let container = try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
            DemoData.seed(into: container.mainContext, art: art)
            for s in try container.mainContext.fetch(FetchDescriptor<Shipment>()) {
                let zeiten = s.events.map(\.date)
                XCTAssertEqual(zeiten, zeiten.sorted(), "\(art) \(s.title)")
                for zeit in zeiten {
                    let t = Calendar.current.dateComponents([.hour, .minute], from: zeit)
                    XCTAssertLessThan((t.hour ?? 24) * 60 + (t.minute ?? 0), 9 * 60 + 41, "\(art) \(s.title)")
                }
            }
            withExtendedLifetime(container) {}
        }
    }

    // MARK: Retouren

    /// Überfälliges Geld führt mit dem Betrag: geschätzt in Schwarz und mit dem Wort, ein eigener Tag in Rot und mit seinem Datum.
    func testLateMoneyLeadsWithTheAmount() {
        inAllenSprachen { code in
            let r = ReturnCase(title: "Stiefel", shop: "Schuhhaus Bremer", amount: 89.95)
            r.sentAt = day(-18)
            r.refundBy = Ledger.defaultRefundBy(sentAt: day(-18))
            var schritt = RetourenSchritt(r)
            XCTAssertEqual(schritt.lage, Lage(text: T("returns.refund.amount", 89.95.money())), code)
            XCTAssertTrue(schritt.lage.text.contains(89.95.money()), code)
            XCTAssertEqual(schritt.unter, "Schuhhaus Bremer\n" + T("returns.estimated"), code)
            XCTAssertTrue(schritt.zusatz.contains("14"), code)
            r.refundBy = Ledger.noon(day(-3))
            schritt = RetourenSchritt(r)
            XCTAssertEqual(schritt.lage, Lage(text: T("returns.refund.amount", 89.95.money()), ton: .warnt), code)
            XCTAssertTrue(schritt.unter.contains(day(-3).shortDay), code)
            XCTAssertEqual(schritt.zeile.ton, .warnt, code)
            // Ohne Betrag wird keiner behauptet.
            r.amount = 0
            XCTAssertEqual(RetourenSchritt(r).lage.text, T("returns.lage.moneyLate", day(-3).shortDay), code)
            XCTAssertEqual(RetourenSchritt(r).unter, "Schuhhaus Bremer", code)
        }
    }

    /// Eine Nebenzeile bleibt bei drei Textzeilen, auch mit langem Namen und langem Laden: gemessen so hoch wie eine kurze.
    func testReturnRowStaysAtThreeLines() {
        func hoehe(_ laden: String, _ breite: CGFloat) -> CGFloat {
            UIHostingController(rootView: LadenZeile(laden: laden, betrag: "1.289,95 €")).sizeThatFits(in: CGSize(width: breite, height: 500)).height
        }
        XCTAssertEqual(hoehe("Sehr langes Schuhhaus Bremer und Söhne", 160), hoehe("Otto", 160), accuracy: 0.5)
        XCTAssertLessThan(hoehe("Otto", 160), 26)
    }

    // MARK: Karton

    /// Aufgeklappt bleibt der Platz auf der Seite gleich; nichts springt im Kopf.
    func testOpeningTheParcelKeepsItsPlace() {
        for mass in [PaketForm.Mass.breit, .gleich, .hoch] {
            let zu = PaketBild(form: PaketForm(mass), etikett: true, breite: 132, hoehe: 74)
            for auf in [0.01, 0.5, 0.99, 1.0] {
                let offen = PaketBild(form: PaketForm(mass), etikett: true, breite: 132, hoehe: 74, auf: auf)
                let gemessen = UIHostingController(rootView: offen).sizeThatFits(in: CGSize(width: 400, height: 400))
                XCTAssertEqual(gemessen.width, zu.groesse.width, accuracy: 0.6, "\(mass) \(auf)")
                XCTAssertEqual(gemessen.height, zu.groesse.height, accuracy: 0.6, "\(mass) \(auf)")
            }
        }
    }

    // MARK: W1, W2, W4

    /// W1: Der zweite Tipp auf „Heute wieder in Zustellung“ trifft „Ist angekommen“ nicht mehr.
    func testDoubleTapOnAgainTodayDoesNotDeliver() throws {
        let container = try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let s = sendung(.outForDelivery), nav = AppNav(), jetzt = Date.now
        container.mainContext.insert(s)
        XCTAssertTrue(s.canRepeatDelivery())
        nav.tippe(jetzt) { nav.waehleStand(.outForDelivery, fuer: s, in: container.mainContext) }
        XCTAssertTrue(nav.blass, "Die Knöpfe stehen so lange blass da")
        nav.tippe(jetzt.addingTimeInterval(0.25)) { nav.angekommen(s, in: container.mainContext) }
        XCTAssertTrue(s.isOpen)
        XCTAssertEqual(s.status, .outForDelivery)
        nav.tippe(jetzt.addingTimeInterval(0.8)) { nav.angekommen(s, in: container.mainContext) }
        XCTAssertFalse(s.isOpen, "ein gewollter Tipp danach zählt")
        withExtendedLifetime(container) {}
    }

    /// W5: Danach sind die Knöpfe von selbst wieder da.
    func testButtonsComeBackAfterThePause() async throws {
        let nav = AppNav()
        XCTAssertFalse(nav.blass)
        XCTAssertTrue(nav.tippFrei(dauer: 5))
        XCTAssertTrue(nav.blass)
        nav.tippPauseNeu()
        try await Task.sleep(for: .seconds(1.5))
        XCTAssertFalse(nav.blass)
        XCTAssertTrue(nav.tippFrei())
    }

    /// W2: Gestern im Wagen, heute bloß erwartet: „Erwartet heute“, nicht „Kommt heute“.
    func testOldDeliveryExpectedTodayIsOnlyExpected() {
        inAllenSprachen { code in
            let s = sendung(.outForDelivery)
            s.expectedDate = .now
            XCTAssertEqual(s.lage(), Lage(text: T("detail.expects", T("day.today")), pfeil: true), code)
            s.record(.outForDelivery)
            XCTAssertEqual(s.lage(), Lage(text: T("detail.comes", T("day.today"))), code)
        }
    }

    /// W4: Ein neuer Absendetag rechnet nur die Schätzung neu. Den Tag, den der Nutzer selbst eingetragen hat, überschreibt er nicht.
    func testNewSendDayKeepsTheUsersMoneyDay() {
        let alt = day(-4), neu = day(-1), eigener = Ledger.noon(day(20))
        XCTAssertEqual(Ledger.refundBy(bisher: Ledger.defaultRefundBy(sentAt: alt), alterVersand: alt, neuerVersand: neu), Ledger.defaultRefundBy(sentAt: neu))
        XCTAssertEqual(Ledger.refundBy(bisher: eigener, alterVersand: alt, neuerVersand: neu), eigener)
    }
}

/// „Teilen“ aus Mail und Safari, „Einfügen“ auf dem Start (28.12.2026).
@MainActor
final class TeilenTests: XCTestCase {
    private var gruppe = ""
    private var store: SharedSnapshot { SharedSnapshot(appGroup: gruppe) }

    override func setUp() async throws { gruppe = "test.teilen.\(UUID().uuidString)" }

    override func tearDown() async throws { UserDefaults.standard.removePersistentDomain(forName: gruppe) }

    private func speicher() throws -> ModelContainer {
        try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func offene(_ context: ModelContext) throws -> [Shipment] {
        try context.fetch(FetchDescriptor<Shipment>()).filter(\.isOpen)
    }

    /// Markierte Zeile aus der Versandmail: Danach steht die Sendung mit erkanntem Dienst in der Liste, genau einmal.
    func testSharedMailLineBecomesAShipment() throws {
        let zeile = "Dein Paket ist unterwegs, Sendungsnummer 1Z 999 AA1 01 2345 6784."
        let nummer = try XCTUnwrap(Carriers.extractNumber(from: zeile))
        XCTAssertTrue(Carriers.isCertain(nummer))
        let dienst = try XCTUnwrap(Carriers.detect(nummer).first)
        Eingang.ablegen(GeteilteNummer(number: nummer, carrierID: dienst.id), store)
        Eingang.ablegen(GeteilteNummer(number: nummer, carrierID: dienst.id), store)
        XCTAssertEqual(Eingang.lesen(store).count, 1, "zweimal geteilt, einmal da")

        let container = try speicher()
        XCTAssertEqual(Ledger.uebernimmGeteiltes(in: container.mainContext, plus: false, store: store).map(\.carrierID), ["ups"])
        XCTAssertEqual(try offene(container.mainContext).map(\.number), ["1Z999AA10123456784"])
        XCTAssertTrue(Eingang.lesen(store).isEmpty)

        Eingang.ablegen(GeteilteNummer(number: nummer, carrierID: dienst.id), store)
        XCTAssertTrue(Ledger.uebernimmGeteiltes(in: container.mainContext, plus: false, store: store).isEmpty, "steht schon in der Liste")
        XCTAssertTrue(Eingang.lesen(store).isEmpty)
        XCTAssertEqual(try offene(container.mainContext).count, 1)
    }

    /// Link zur Verfolgungsseite: Die Nummer steckt in der Adresse.
    func testSharedLinkContainsTheNumber() {
        XCTAssertEqual(Carriers.extractNumber(from: Carriers.dhl.trackingURL(for: "00340434161234567890")?.absoluteString ?? ""), "00340434161234567890")
        XCTAssertNil(Carriers.extractNumber(from: "https://www.beispielshop.de/konto/bestellungen"))
    }

    /// Fünf Gratis-Plätze gelten auch für Geteiltes; was nicht hineinpasst, geht nicht verloren.
    func testSharingRespectsTheFreeLimit() throws {
        let container = try speicher(), context = container.mainContext
        for i in 0..<4 { context.insert(Shipment(number: "JJD00039000778656123\(i)", carrierID: "dhl")) }
        Eingang.melden(frei: Ledger.freiePlaetze(offen: 4, plus: false), sprache: "fr", store)
        XCTAssertEqual(Eingang.sprache(store), "fr")
        XCTAssertTrue(Eingang.hatPlatz(store))
        Eingang.ablegen(GeteilteNummer(number: "1Z999AA10123456784", carrierID: "ups"), store)
        XCTAssertFalse(Eingang.hatPlatz(store), "der letzte Platz ist vergeben")
        Eingang.ablegen(GeteilteNummer(number: "TBA123456789012", carrierID: "amazon"), store)

        XCTAssertEqual(Ledger.uebernimmGeteiltes(in: context, plus: false, store: store).count, 1)
        XCTAssertEqual(try offene(context).count, Ledger.freeOpenShipments)
        XCTAssertEqual(Eingang.lesen(store).map(\.carrierID), ["amazon"])
        XCTAssertEqual(Ledger.uebernimmGeteiltes(in: context, plus: true, store: store).count, 1)

        Eingang.melden(frei: Ledger.freiePlaetze(offen: 6, plus: true), sprache: "", store)
        XCTAssertTrue(Eingang.hatPlatz(store), "mit Plus ohne Grenze")
    }

    /// „Alle Daten löschen“ leert auch die Ablage zwischen „Teilen“ und App.
    func testDeletingClearsTheInbox() {
        Eingang.ablegen(GeteilteNummer(number: "1Z999AA10123456784", carrierID: "ups"), store)
        Eingang.melden(frei: 0, sprache: "pl", store)
        Eingang.leeren(store)
        XCTAssertTrue(Eingang.lesen(store).isEmpty)
        XCTAssertTrue(Eingang.hatPlatz(store))
        XCTAssertEqual(Eingang.sprache(store), "")
    }

    /// „Einfügen“ auf dem Start öffnet das Blatt mit dem Text: danach fehlt nur noch „Speichern“ (zwei Tipps statt drei).
    func testPastingOnTheStartPageOpensTheFilledForm() {
        let nav = AppNav()
        defer { Kasse.shared.offen = false }
        nav.anlegen(shipments: [], returns: [], plus: false, text: "1Z999AA10123456784")
        XCTAssertEqual(nav.blatt, .sendung)
        XCTAssertEqual(nav.nimmEingesetztes(), "1Z999AA10123456784")
        XCTAssertNil(nav.nimmEingesetztes(), "nur einmal")
        nav.anlegen(shipments: [], returns: [], plus: false, text: "x")
        nav.anlegen(shipments: [], returns: [], plus: false)
        XCTAssertNil(nav.nimmEingesetztes(), "das Plus öffnet leer")
        let voll = (0..<5).map { Shipment(number: "JJD00039000778656123\($0)", carrierID: "dhl") }
        nav.blatt = nil
        nav.anlegen(shipments: voll, returns: [], plus: false, text: "1Z999AA10123456784")
        XCTAssertNil(nav.blatt)
        XCTAssertNil(nav.nimmEingesetztes())
    }
}
