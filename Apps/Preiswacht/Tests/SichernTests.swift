import XCTest
import SwiftData
import PhotoCore
@testable import Preiswacht

/// Nichts geht still verloren: Rückgängig, Speicher voll, geteilte Links, begonnene Eingaben, fremder Kalender.
@MainActor
final class SichernTests: XCTestCase {
    private struct Voll: Error {}

    private func container() throws -> ModelContainer {
        try ModelContainer(for: Watch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func alle(_ context: ModelContext) throws -> [Watch] { try context.fetch(FetchDescriptor<Watch>()) }

    private func kauf(_ jetzt: Date) -> Watch {
        let w = Watch(title: "Staubsauger", shop: "a.example", urlString: "https://a.example/p", currency: "CHF", price: 399, source: .web,
                      targetPrice: 350, shipping: 4.9, now: jetzt.addingTimeInterval(-90_000))
        w.add(price: 369, source: .web, at: jetzt)
        w.shippingFromShop = true
        w.lastCheck = jetzt
        w.lastError = "noPrice"
        w.notifiedPrice = 369
        w.purchasedAt = jetzt.addingTimeInterval(-3600)
        w.purchasePrice = 399
        w.deadline = Watch.deadline(from: jetzt, days: 14)
        w.purchaseZone = "Europe/Vienna"
        return w
    }

    /// Eine gelöschte Wache kommt mit allem zurück, was sie hatte, und nur einmal.
    func testDeletedWatchComesBackComplete() throws {
        let c = try container(), context = c.mainContext, jetzt = Date()
        let w = kauf(jetzt)
        context.insert(w)
        try context.save()
        let id = w.uuid, stand = w.jetzigerStand, angelegt = w.createdAt, gekauft = w.purchasedAt, frist = w.deadline
        let angebot = try XCTUnwrap(Entfernen.loesche(w, aus: context))
        XCTAssertEqual(try alle(context).count, 0)
        XCTAssertTrue(angebot.text.contains("Staubsauger"))
        XCTAssertTrue(angebot.zurueck())
        XCTAssertTrue(angebot.zurueck(), "ein zweiter Tipp")
        let da = try alle(context)
        XCTAssertEqual(da.count, 1)
        let neu = try XCTUnwrap(da.first)
        XCTAssertEqual(neu.uuid, id)
        XCTAssertEqual(neu.jetzigerStand, stand)
        XCTAssertEqual(neu.createdAt, angelegt, "derselbe Platz in der Liste")
        XCTAssertEqual(neu.purchasedAt, gekauft)
        XCTAssertEqual(neu.purchasePrice, 399)
        XCTAssertEqual(neu.deadline, frist)
        XCTAssertEqual(neu.purchaseZone, "Europe/Vienna")
        XCTAssertEqual(neu.lastError, "noPrice")
        XCTAssertFalse(neu.archived)
    }

    func testDonePurchaseComesBack() throws {
        let c = try container(), context = c.mainContext
        let w = kauf(Date())
        context.insert(w)
        let angebot = try XCTUnwrap(Entfernen.legeAb(w, in: context))
        XCTAssertTrue(w.archived)
        XCTAssertTrue(angebot.zurueck())
        XCTAssertFalse(w.archived)
    }

    /// Ein entfernter Shop kommt zurück; was seither gemessen wurde, bleibt stehen.
    func testRemovedShopComesBackWithoutLosingNewMarks() throws {
        let c = try container(), context = c.mainContext, jetzt = Date()
        let w = Watch(title: "Lampe", shop: "a.example", urlString: "https://a.example/p", price: 80, source: .web, now: jetzt)
        w.addLink("https://b.example/p")
        context.insert(w)
        try context.save()
        let vorher = w.jetzigerStand
        let erster = try XCTUnwrap(w.links.first)
        let angebot = try XCTUnwrap(Entfernen.loescheShop(erster, von: w, in: context, now: jetzt))
        XCTAssertEqual(w.links.map(\.displayShop), ["b.example"])
        XCTAssertTrue(angebot.zurueck())
        XCTAssertEqual(w.jetzigerStand, vorher)

        let nochmal = try XCTUnwrap(Entfernen.loescheShop(erster, von: w, in: context, now: jetzt))
        w.add(price: 70, source: .manual, at: jetzt.addingTimeInterval(60))
        XCTAssertTrue(nochmal.zurueck())
        XCTAssertEqual(Set(w.links.map(\.displayShop)), ["a.example", "b.example"])
        XCTAssertTrue(w.marks.contains { $0.price == 70 })
    }

    /// Speicher voll: Nichts sieht gesichert aus, und die App sagt es.
    func testFailedSaveRollsBackAndTells() throws {
        let c = try container(), context = c.mainContext
        let w = Watch(title: "Lampe", shop: "", price: 80, source: .manual)
        context.insert(w)
        try context.save()
        Sicherung.shared.gescheitert = false
        defer { Sicherung.shared.gescheitert = false }
        context.insert(Watch(title: "Neu", shop: "", price: 10, source: .manual))
        XCTAssertFalse(context.halteFest(sagt: false) { _ in throw Voll() })
        XCTAssertFalse(Sicherung.shared.gescheitert, "das Blatt sagt es selbst")
        XCTAssertEqual(try alle(context).map(\.title), ["Lampe"])
        XCTAssertFalse(context.halteFest { _ in throw Voll() })
        XCTAssertTrue(Sicherung.shared.gescheitert)
        XCTAssertTrue(context.halteFest())
    }

    /// Speicher voll beim Teilen: Der Link gilt nicht als erledigt, und keine Wache sieht angelegt aus.
    func testSharedLinkStaysWaitingWhenItCannotBeSaved() async throws {
        let c = try container(), context = c.mainContext
        Sicherung.shared.gescheitert = false
        defer { Sicherung.shared.gescheitert = false }
        let link = "https://a.example/p"
        let offen = await WatchService.adoptShared([link], context: context, hasAccess: true) { _ in throw Voll() }
        XCTAssertEqual(offen, [link])
        XCTAssertEqual(try alle(context).count, 0)
        XCTAssertTrue(Sicherung.shared.gescheitert)
    }

    /// Dasselbe bei einem weiteren Shop: Die Wache bleibt, wie sie war, und es heißt nicht „dazugekommen“.
    func testFoundShopIsNotReportedWhenItCannotBeSaved() async throws {
        let c = try container(), context = c.mainContext
        let w = Watch(title: "Lampe", shop: "a.example", urlString: "https://a.example/p", price: 80, source: .web)
        context.insert(w)
        try context.save()
        Sicherung.shared.gescheitert = false
        defer { Sicherung.shared.gescheitert = false }
        let neu = await WatchService.adoptFound(["https://b.example/x"], for: w, context: context) { _ in throw Voll() }
        XCTAssertTrue(neu.isEmpty)
        XCTAssertTrue(Sicherung.shared.gescheitert)
    }

    /// Geteilte Links stehen auf der Liste, bis sie eine Wache sind, auch wenn iOS die App beim Laden beendet.
    func testSharedLinksWaitUntilTheyAreDone() throws {
        let suite = "test.warteliste.\(UUID().uuidString)"
        let store = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { store.removePersistentDomain(forName: suite) }
        Warteliste.merke(["a", "b"], store)
        Warteliste.merke(["b", "c"], store)
        XCTAssertEqual(Warteliste.links(store), ["a", "b", "c"], "jeder nur einmal")
        Warteliste.merke(["spaeter"], store)
        Warteliste.erledigt(["a", "b", "c"], ohnePlatz: ["b"], store)
        XCTAssertEqual(Warteliste.links(store), ["b", "spaeter"], "ohne Platz und inzwischen dazugekommen")
    }

    func testStartedFormIsNotEmpty() {
        XCTAssertFalse(Eingabe().begonnen)
        var f = Eingabe()
        f.link = "  "
        XCTAssertFalse(f.begonnen)
        f.price = "12"
        XCTAssertTrue(f.begonnen)
        var g = Eingabe()
        g.setzeWunsch("50")
        XCTAssertTrue(g.begonnen)
    }

    /// Region Saudi-Arabien: gleicher Tag, gleiches Jahr wie in der übrigen App.
    func testDatesAreGregorian() throws {
        XCTAssertEqual(Date.FormatStyle.appDateTime.calendar.identifier, .gregorian)
        let fremd = TextLanguage.calendar(device: Calendar(identifier: .islamicUmmAlQura))
        let tag = try XCTUnwrap(fremd.date(from: DateComponents(year: 2026, month: 12, day: 30, hour: 12)))
        let ende = try XCTUnwrap(ChartRange.month1.start(now: tag, calendar: fremd))
        let teile = fremd.dateComponents([.year, .month, .day], from: ende)
        XCTAssertEqual([teile.year, teile.month, teile.day], [2026, 11, 30])
        XCTAssertTrue(tag.tagMitJahr.contains("2026"), tag.tagMitJahr)
    }

    /// „Alle Daten löschen“ nimmt auch die gemerkte Fassung des Rezepts mit.
    func testRecipeVersionIsErased() { XCTAssertTrue(Prefs.erased.contains("core.recipe." + AppRecipe.appID)) }

    // MARK: Sehr große Schrift

    /// Einstieg: Das Bild endet nie unter dem sichtbaren Ausschnitt, sonst fehlt der Wunschpreis.
    @MainActor
    func testWelcomePictureStaysInTheFirstView() {
        XCTAssertEqual(Einstieg.bildHoehe(sichtbar: 600, titel: 96, satz: 190), 272, "Alles passt")
        XCTAssertEqual(Einstieg.bildHoehe(sichtbar: 400, titel: 96, satz: 190), 288, "Satz beginnt beim Rollen")
        XCTAssertEqual(WholeBlocks.tops([96, 304, 216], viewport: 400).tops, [0, 96, 400])
        XCTAssertEqual(WholeBlocks.tops([400, 60, 60, 80], viewport: 500).tops, [0, 400, 500, 560], "Kein Block ist angeschnitten")
    }

    /// Bezahlseite: Der Gratis-Test steht beim Tarif, solange ihn der Knopf nicht nennt.
    @MainActor
    func testShortPlanLineNamesTheTrialOnce() {
        let jahr = Tarif(id: "j", titel: "Jahr", preis: "20 €", zeitraum: "Jahr", testTage: 7, guenstiger: true, proMonat: "1,67 €", product: nil)
        XCTAssertTrue(Bezahlseite.kurz(jahr, an: false).contains(T("pay.trial.note", 7)))
        XCTAssertTrue(Bezahlseite.kurz(jahr, an: true).contains("1,67 €"))
        let monat = Tarif(id: "m", titel: "Monat", preis: "3 €", zeitraum: "Monat", testTage: 0, guenstiger: false, product: nil)
        XCTAssertEqual(Bezahlseite.kurz(monat, an: true), "Monat")
    }
}
