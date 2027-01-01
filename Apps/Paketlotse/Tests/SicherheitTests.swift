import XCTest
import SwiftData
import UserNotifications
import PhotoCore
import PhotoCoreShared
@testable import Paketlotse

/// Nichts geht verloren, nichts steht doppelt da, und was nicht geklappt hat, wird gesagt.
@MainActor
final class SicherheitTests: XCTestCase {
    private struct Voll: Error {}
    private var container: ModelContainer!

    override func setUp() async throws {
        container = try ModelContainer(for: Shipment.self, ReturnCase.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        SicherHinweis.shared.offen = false
        UserDefaults.standard.removeObject(forKey: Prefs.remindersKey)
        for k in ReminderPlanner.Kind.allCases { UserDefaults.standard.removeObject(forKey: k.key) }
    }

    override func tearDown() async throws {
        SicherHinweis.shared.offen = false
        container = nil
    }

    private func tag(_ n: Int) -> Date { Calendar.current.date(byAdding: .day, value: n, to: .now) ?? .now }

    private func abholung() -> Shipment {
        let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups", title: "Winterjacke", createdAt: tag(-4))
        s.record(.pickupReady, note: "Zettel im Briefkasten", at: tag(-1))
        s.pickupCode = "482913"
        s.pickupPlace = .parcelShop
        s.pickupAddress = "Kiosk am Markt"
        s.pickupDeadline = tag(5)
        s.expectedDate = tag(-1)
        s.note = "Ausweis mitnehmen"
        return s
    }

    // MARK: Löschen

    func testDeletedShipmentComesBackWithEverything() throws {
        let context = container.mainContext, s = abholung(), nav = AppNav()
        context.insert(s)
        try context.save()
        let id = s.uuid, verlauf = s.events, frist = s.pickupDeadline, erwartet = s.expectedDate, angelegt = s.createdAt
        nav.loeschen(s, in: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Shipment>()), 0)
        XCTAssertEqual(nav.undo?.ganz, T("undo.deleted").replacingOccurrences(of: "%@", with: "Winterjacke"))
        nav.zuruecknehmen()
        let alle = try context.fetch(FetchDescriptor<Shipment>())
        XCTAssertEqual(alle.count, 1)
        let da = try XCTUnwrap(alle.first)
        XCTAssertEqual(da.uuid, id)
        XCTAssertEqual(da.number, "1Z999AA10123456784")
        XCTAssertEqual(da.carrierID, "ups")
        XCTAssertEqual(da.title, "Winterjacke")
        XCTAssertEqual(da.createdAt, angelegt)
        XCTAssertEqual(da.events, verlauf)
        XCTAssertEqual(da.status, .pickupReady)
        XCTAssertEqual(da.pickupCode, "482913")
        XCTAssertEqual(da.pickupPlace, .parcelShop)
        XCTAssertEqual(da.pickupAddress, "Kiosk am Markt")
        XCTAssertEqual(da.pickupDeadline, frist)
        XCTAssertEqual(da.expectedDate, erwartet)
        XCTAssertEqual(da.note, "Ausweis mitnehmen")
        XCTAssertNil(nav.undo)
    }

    func testDeletedReturnComesBackWithEverything() throws {
        let context = container.mainContext, nav = AppNav()
        let r = ReturnCase(title: "Kleid", shop: "Modehaus Lindner", amount: 49.95, returnBy: tag(2))
        r.sentAt = tag(-1)
        r.refundBy = tag(9)
        r.number = "TBA123456789012"
        r.carrierID = "amazon"
        context.insert(r)
        try context.save()
        let id = r.uuid, geld = r.refundBy, weg = r.sentAt, bis = r.returnBy
        nav.loeschen(r, in: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ReturnCase>()), 0)
        nav.zuruecknehmen()
        let da = try XCTUnwrap(try context.fetch(FetchDescriptor<ReturnCase>()).first)
        XCTAssertEqual(da.uuid, id)
        XCTAssertEqual(da.ladenUndBetrag, "Modehaus Lindner · " + 49.95.money())
        XCTAssertEqual(da.refundBy, geld)
        XCTAssertEqual(da.sentAt, weg)
        XCTAssertEqual(da.returnBy, bis)
        XCTAssertEqual(da.number, "TBA123456789012")
        XCTAssertEqual(da.carrierID, "amazon")
        XCTAssertEqual(da.phase, .waitingRefund)
    }

    // MARK: Speicher voll

    /// Ließ es sich nicht sichern, sagt die App es und bietet kein „Rückgängig“ für etwas an, das gar nicht geschehen ist.
    func testFailedSaveIsToldAndNothingIsClaimed() throws {
        let context = container.mainContext, s = abholung(), nav = AppNav()
        context.insert(s)
        try context.save()
        nav.schreiben = { _ in throw Voll() }

        XCTAssertFalse(nav.angekommen(s, in: context))
        XCTAssertNil(nav.undo)
        XCTAssertTrue(SicherHinweis.shared.offen)

        SicherHinweis.shared.offen = false
        nav.loeschen(s, in: context)
        XCTAssertNil(nav.undo)
        XCTAssertTrue(SicherHinweis.shared.offen)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Shipment>()), 1)

        // Das Blatt „Angaben ändern“ bleibt offen und sagt es selbst.
        SicherHinweis.shared.offen = false
        let da = try XCTUnwrap(try context.fetch(FetchDescriptor<Shipment>()).first)
        XCTAssertFalse(nav.sichere(Abholangaben(da), fuer: da, bereit: true, in: context))
        XCTAssertFalse(SicherHinweis.shared.offen)
    }

    func testFailedDeleteAllKeepsTheData() throws {
        let context = container.mainContext
        context.insert(abholung())
        try context.save()
        XCTAssertFalse(Ledger.deleteAll(in: context, durch: { _ in throw Voll() }))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Shipment>()), 1)
        XCTAssertTrue(Ledger.deleteAll(in: context))
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Shipment>()), 0)
    }

    // MARK: Doppelte Nummern

    func testSameNumberIsFoundOnlyWhileOpen() {
        let s = abholung()
        XCTAssertEqual(Ledger.schonOffen("1z 999 AA1 01 2345 6784", in: [s])?.uuid, s.uuid)
        XCTAssertNil(Ledger.schonOffen("1Z999AA10123456785", in: [s]))
        XCTAssertNil(Ledger.schonOffen("", in: [Shipment(number: "", carrierID: "other")]))
        s.record(.delivered)
        XCTAssertNil(Ledger.schonOffen("1Z999AA10123456784", in: [s]), "im Archiv darf dieselbe Nummer wiederkommen")
    }

    // MARK: Erinnerungen

    /// Langsame Mitteilungszentrale: Jeder Schritt lässt anderen Vortritt.
    private actor Langsam: ReminderCenter {
        private(set) var geplant: [String] = []
        private(set) var gefragt = 0
        func isAuthorized() async -> Bool { await warten(); return true }
        func ask() async -> Bool { gefragt += 1; return true }
        func schedule(id: String, at date: Date, title: String, body: String) async { await warten(); geplant.append(id) }
        func removePending(prefix: String) async { geplant.removeAll { $0.hasPrefix(prefix) } }
        func removeDelivered(prefix: String) async {}
        private func warten() async { try? await Task.sleep(for: .milliseconds(20)) }
    }

    /// Zwei Änderungen kurz nacheinander: Die ältere Planung darf die neuere nicht überschreiben.
    func testPickedUpParcelIsNotRemindedByAnOlderRun() async throws {
        let center = Langsam(), s = abholung()
        container.mainContext.insert(s)
        let erste = Task { await ReminderPlanner.refresh(shipments: [s], returns: [], center: center) }
        try await Task.sleep(for: .milliseconds(5))
        s.record(.delivered)
        await ReminderPlanner.refresh(shipments: [s], returns: [], center: center)
        await erste.value
        let geplant = await center.geplant
        XCTAssertTrue(geplant.isEmpty, "\(geplant)")
    }

    /// Ohne Tag gibt es nichts zu erinnern, also fragt iOS auch nicht.
    func testPermissionIsAskedOnlyWithADay() async throws {
        let center = Langsam(), context = container.mainContext
        let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups")
        context.insert(s)
        try context.save()
        await ReminderPlanner.askAndRefresh(context, center: center)
        var gefragt = await center.gefragt
        XCTAssertEqual(gefragt, 0)
        s.expectedDate = tag(3)
        try context.save()
        await ReminderPlanner.askAndRefresh(context, center: center)
        gefragt = await center.gefragt
        XCTAssertEqual(gefragt, 1)
        let geplant = await center.geplant
        XCTAssertEqual(geplant.count, 1)
    }

    // MARK: Datum, Kauf

    func testDatesCountGregorianOnEveryIPhone() throws {
        var arabisch = Calendar(identifier: .islamicUmmAlQura)
        arabisch.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Riyadh"))
        XCTAssertEqual(TextLanguage.calendar(device: arabisch).identifier, .gregorian)
        let stil = Date.FormatStyle.appDatum
        XCTAssertEqual(stil.calendar.identifier, .gregorian)
        // Nur gregorianisch beginnt der Archivmonat am 1. Dezember.
        var kalender = TextLanguage.calendar(device: arabisch)
        kalender.timeZone = arabisch.timeZone
        let ende = try XCTUnwrap(kalender.date(from: DateComponents(year: 2026, month: 12, day: 30, hour: 12)))
        let s = Shipment(number: "1Z999AA10123456784", carrierID: "ups", createdAt: ende)
        s.record(.delivered, at: ende)
        let monat = try XCTUnwrap(ArchivMonat.make([s], calendar: kalender).first)
        XCTAssertEqual(kalender.component(.day, from: monat.id), 1)
        XCTAssertEqual(kalender.component(.month, from: monat.id), 12)
    }

    /// Ohne Netz heißt es nicht „kein Abo gefunden“.
    func testRestoreTellsOfflineFromNothingFound() {
        XCTAssertNil(Bezahlseite.ergebnis(.restored)?.titel)
        XCTAssertNil(Bezahlseite.ergebnis(.cancelled)?.titel)
        XCTAssertEqual(Bezahlseite.ergebnis(.notFound)?.titel, T("pay.restore.none.title"))
        XCTAssertEqual(Bezahlseite.ergebnis(.unreachable)?.titel, T("pay.restore.offline.title"))
        XCTAssertNotEqual(T("pay.restore.offline.title"), T("pay.restore.none.title"))
    }

    /// Zweimal schnell auf „Löschen“ getippt: Der zweite Tipp trifft nichts mehr, und „Rückgängig“ holt genau eine zurück.
    func testSecondTapOnDeleteIsHarmless() throws {
        let context = container.mainContext, s = abholung(), r = ReturnCase(title: "Schuhe"), nav = AppNav()
        context.insert(s)
        context.insert(r)
        try context.save()
        nav.loeschen(s, in: context)
        let angebot = nav.undo?.id
        nav.loeschen(s, in: context)
        XCTAssertEqual(nav.undo?.id, angebot, "kein zweites Angebot")
        nav.zuruecknehmen()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Shipment>()), 1)
        nav.loeschen(r, in: context)
        nav.loeschen(r, in: context)
        nav.zuruecknehmen()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ReturnCase>()), 1)
    }

    /// Auch bei offener App erscheint die Erinnerung.
    func testRemindersShowWhileTheAppIsOpen() {
        XCTAssertTrue(UNUserNotificationCenter.current().delegate is AlertPresenter)
    }
}
