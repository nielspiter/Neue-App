import XCTest
import PhotoCore
@testable import Rezeptheft

/// Teilen-Menü → App-Gruppe → Plus-Blatt.
final class TeilenTests: XCTestCase {
    private var suite = ""
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suite = "rezeptheft.share.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        super.tearDown()
    }

    /// Die Erweiterung legt ab, die App (eigene Ablage-Instanz) holt ab: das Älteste zuerst, jeder Eintrag einmal.
    func testLinkReachesTheApp() throws {
        XCTAssertTrue(SharedInbox(defaults: defaults).add(link: " https://kochseite.de/risotto ", text: nil))
        XCTAssertTrue(SharedInbox(defaults: defaults).add(link: "https://kochseite.de/suppe", text: nil))
        XCTAssertTrue(SharedInbox(defaults: defaults).add(link: "https://kochseite.de/suppe", text: nil))
        let app = SharedInbox(defaults: defaults)
        XCTAssertEqual(app.items.count, 2)
        let first = try XCTUnwrap(app.next(canImport: true))
        XCTAssertEqual(Importer.shared(first), .link("https://kochseite.de/risotto"))
        app.remove(first.id)
        XCTAssertEqual(app.next(canImport: true)?.link, "https://kochseite.de/suppe")
    }

    func testNothingUsableIsRefused() {
        XCTAssertFalse(SharedInbox(defaults: defaults).add(link: nil, text: "  \n"))
        XCTAssertFalse(SharedInbox(defaults: nil).add(link: "https://kochseite.de", text: nil))
        XCTAssertTrue(SharedInbox(defaults: defaults).items.isEmpty)
    }

    /// Link im Begleittext wird geholt; ein ganzes Rezept als Text wird gelesen, auch wenn ein Link darin steht.
    func testLinkInTextAndWholeRecipe() {
        let chat = SharedItem(link: nil, text: "Schau mal: https://www.tiktok.com/@koch/video/1", date: .now)
        XCTAssertEqual(Importer.shared(chat), .link("https://www.tiktok.com/@koch/video/1"))
        let recipe = "Pfannkuchen\nZutaten\n200 g Mehl\n2 Eier\n300 ml Milch\nZubereitung\nAlles verrühren und in der Pfanne ausbacken.\nhttps://kochseite.de/a"
        XCTAssertEqual(Importer.shared(SharedItem(link: nil, text: recipe, date: .now)), .text(recipe))
    }

    /// Ohne freien Import erscheint der Link genau einmal und wartet dann, bis wieder einer frei ist.
    func testFreeLimitKeepsTheLink() throws {
        let inbox = SharedInbox(defaults: defaults)
        inbox.add(link: "https://kochseite.de/a", text: nil)
        let item = try XCTUnwrap(inbox.next(canImport: false))
        inbox.markShown(item.id)
        XCTAssertNil(inbox.next(canImport: false))
        XCTAssertEqual(inbox.next(canImport: true)?.id, item.id)
    }

    /// Gelesen und geschlossen: weg. Ohne Netz oder als offener Entwurf: bleibt.
    func testClosingTheSheet() throws {
        let inbox = SharedInbox(defaults: defaults)
        inbox.add(link: "https://kochseite.de/a", text: nil)
        let id = try XCTUnwrap(inbox.items.first).id
        let flow = AddFlow()
        flow.sharedID = id
        flow.sharedWaits = true
        flow.screen = .link
        flow.sheetClosed(inbox)
        XCTAssertEqual(inbox.items.count, 1)
        XCTAssertNil(flow.sharedID)

        flow.sharedID = id
        flow.screen = .review
        flow.sheetClosed(inbox)
        XCTAssertEqual(inbox.items.count, 1)
        flow.screen = .link
        flow.sheetClosed(inbox)
        XCTAssertTrue(inbox.items.isEmpty)
    }

    // MARK: Nachprüfung

    /// Ein Link, der sich nie laden lässt, öffnet sich einmal von selbst und hält den nächsten nicht auf. Er bleibt zum Antippen da.
    func testDeadLinkDoesNotBlockTheNext() throws {
        for failure in [Importer.Failure.unreachable, .network] {
            let inbox = SharedInbox(defaults: defaults)
            inbox.clear()
            inbox.add(link: "https://tot.example/a", text: nil)
            inbox.add(link: "https://kochseite.de/b", text: nil)
            let dead = try XCTUnwrap(inbox.next(canImport: true))
            let flow = AddFlow()
            flow.openShared(dead, as: Importer.shared(dead), inbox: inbox)
            XCTAssertEqual(flow.linkText, "https://tot.example/a")
            flow.importFailed(failure, inbox: inbox)
            XCTAssertEqual(flow.error, Importer.message(failure))
            // Ohne Netz scheiterte der nächste gleich mit; sonst darf er sofort kommen.
            XCTAssertEqual(flow.queuePaused, failure == .network)
            flow.sheetClosed(inbox)

            XCTAssertEqual(flow.screen, .choose)
            XCTAssertEqual(flow.linkText, "")
            let following = try XCTUnwrap(SharedInbox(defaults: defaults).next(canImport: true))
            XCTAssertEqual(following.link, "https://kochseite.de/b")
            inbox.remove(following.id)
            XCTAssertNil(inbox.next(canImport: true), "Drängt sich nicht bei jedem Öffnen auf")
            XCTAssertEqual(inbox.waiting.map(\.id), [dead.id])
        }
    }

    /// Eine Seite ohne Rezept ist gelesen: Sie wartet nicht und verschwindet mit dem Schließen.
    func testReadPageWithoutRecipeIsDone() throws {
        let inbox = SharedInbox(defaults: defaults)
        inbox.add(link: "https://kochseite.de/a", text: nil)
        let item = try XCTUnwrap(inbox.items.first)
        let flow = AddFlow()
        flow.openShared(item, as: Importer.shared(item), inbox: inbox)
        flow.importFailed(.noRecipe, inbox: inbox)
        XCTAssertFalse(flow.sharedWaits)
        flow.sheetClosed(inbox)
        XCTAssertTrue(inbox.items.isEmpty)
    }

    /// „Abbrechen“ während des Ladens behält den Link, „Verwerfen“ löscht ihn.
    func testCancelKeepsAndDiscardRemoves() throws {
        let inbox = SharedInbox(defaults: defaults)
        inbox.add(link: "https://tot.example/a", text: nil)
        let item = try XCTUnwrap(inbox.items.first)
        let flow = AddFlow()
        flow.openShared(item, as: Importer.shared(item), inbox: inbox)
        flow.importCancelled(inbox)
        XCTAssertNil(flow.error)
        XCTAssertTrue(flow.sharedWaits)
        XCTAssertEqual(inbox.waiting.map(\.id), [item.id])
        flow.discardShared(inbox)
        XCTAssertTrue(inbox.items.isEmpty)
        XCTAssertNil(flow.sharedID)
        XCTAssertEqual(flow.screen, .choose)
        XCTAssertEqual(flow.linkText, "")
    }

    /// A ohne Netz geöffnet, dann im selben Blatt ein anderes Rezept geholt und gesichert: A bleibt liegen.
    func testAnotherRecipeDoesNotDeleteTheWaitingLink() throws {
        let inbox = SharedInbox(defaults: defaults)
        inbox.add(link: "https://kochseite.de/a", text: nil)
        let item = try XCTUnwrap(inbox.items.first)

        // Zurück und „Text einfügen“.
        let flow = AddFlow()
        flow.openShared(item, as: Importer.shared(item), inbox: inbox)
        flow.importFailed(.network, inbox: inbox)
        flow.leaveShared(inbox)
        XCTAssertNil(flow.sharedID)
        flow.sharedWaits = false  // so wie nach jedem gelungenen Import
        flow.reset()
        flow.finishShared(inbox)
        XCTAssertEqual(inbox.items.map(\.id), [item.id])

        // Im Link-Feld einen anderen Link eingetragen.
        flow.openShared(item, as: Importer.shared(item), inbox: inbox)
        flow.importFailed(.network, inbox: inbox)
        flow.releaseShared(ifChanged: " https://kochseite.de/a ", inbox: inbox)
        XCTAssertEqual(flow.sharedID, item.id, "derselbe Link, nur noch einmal versucht")
        flow.releaseShared(ifChanged: "https://kochseite.de/b", inbox: inbox)
        XCTAssertNil(flow.sharedID)
        flow.sharedWaits = false
        flow.reset()
        flow.finishShared(inbox)
        XCTAssertEqual(inbox.items.map(\.id), [item.id])
    }

    /// Getippter Text überlebt ein geteiltes Rezept und steht danach wieder im Feld.
    func testSharedTextKeepsWhatWasTyped() throws {
        let inbox = SharedInbox(defaults: defaults)
        inbox.add(link: nil, text: "Pfannkuchen\n200 g Mehl")
        let item = try XCTUnwrap(inbox.items.first)
        let flow = AddFlow()
        flow.screen = .text
        flow.pasteText = "Omas Kuchen, halb getippt"
        flow.openShared(item, as: .text("Pfannkuchen\n200 g Mehl"), inbox: inbox)
        XCTAssertEqual(flow.pasteText, "Pfannkuchen\n200 g Mehl")
        // Gelesen und gesichert.
        flow.sharedWaits = false
        flow.screen = .review
        flow.reset()
        flow.finishShared(inbox)
        XCTAssertTrue(inbox.items.isEmpty)
        XCTAssertEqual(flow.screen, .text)
        XCTAssertEqual(flow.pasteText, "Omas Kuchen, halb getippt")

        // Ohne eigenen Text kehrt nichts zurück.
        flow.reset()
        flow.openShared(item, as: .text("Suppe"), inbox: inbox)
        flow.sharedWaits = false
        flow.reset()
        flow.finishShared(inbox)
        XCTAssertEqual(flow.pasteText, "")
        XCTAssertEqual(flow.screen, .choose)
    }

    /// Am Netz liegt es nur bei Netzfehlern; alles andere liegt an der Seite.
    func testFailureNamesNetworkOrPage() {
        XCTAssertEqual(Importer.failure(for: URLError(.notConnectedToInternet)), .network)
        XCTAssertEqual(Importer.failure(for: URLError(.timedOut)), .network)
        XCTAssertEqual(Importer.failure(for: URLError(.cannotFindHost)), .unreachable)
        XCTAssertEqual(Importer.failure(for: URLError(.secureConnectionFailed)), .unreachable)
        XCTAssertNotEqual(Importer.message(.unreachable), "import.error.unreachable")
        XCTAssertNotEqual(Importer.message(.unreachable), Importer.message(.network))
    }

    /// Schon Abgelegtes ohne das neue Feld lädt weiter; die Liste zeigt kurze Namen.
    func testOldEntriesLoadAndHaveShortNames() throws {
        let old = #"[{"id":"6F9619FF-8B86-D011-B42D-00CF4FC964FF","link":"https://www.kochseite.de/risotto?utm_source=x","date":0,"shown":false}]"#
        defaults.set(Data(old.utf8), forKey: SharedInbox.key)
        let item = try XCTUnwrap(SharedInbox(defaults: defaults).next(canImport: true))
        XCTAssertEqual(Importer.label(item), "kochseite.de/risotto")
        XCTAssertEqual(Importer.label(SharedItem(link: nil, text: "Pfannkuchen\n200 g Mehl", date: .now)), "Pfannkuchen")
        XCTAssertEqual(Importer.label(SharedItem(link: "https://kochseite.de/" + String(repeating: "a", count: 90), text: nil, date: .now)).count, 60)
    }

    func testDeleteAllEmptiesTheInbox() {
        let inbox = SharedInbox(defaults: defaults)
        inbox.add(link: "https://kochseite.de/a", text: nil)
        AppReset.clearDefaults(defaults, inbox: inbox)
        XCTAssertTrue(inbox.items.isEmpty)
    }

    func testInboxStaysSmall() {
        let inbox = SharedInbox(defaults: defaults)
        for i in 0..<30 { inbox.add(link: "https://kochseite.de/\(i)", text: nil) }
        XCTAssertEqual(inbox.items.count, SharedInbox.limit)
        XCTAssertEqual(inbox.items.last?.link, "https://kochseite.de/29")
    }

    /// Die Erweiterung steckt in der App, nimmt Links und Text und spricht alle Sprachen der App.
    func testExtensionIsEmbedded() throws {
        let folder = try XCTUnwrap(Bundle.main.builtInPlugInsURL)
        let bundle = try XCTUnwrap(Bundle(url: folder.appendingPathComponent("RezeptheftShare.appex")))
        let info = try XCTUnwrap(bundle.object(forInfoDictionaryKey: "NSExtension") as? [String: Any])
        XCTAssertEqual(info["NSExtensionPointIdentifier"] as? String, "com.apple.share-services")
        let rule = try XCTUnwrap((info["NSExtensionAttributes"] as? [String: Any])?["NSExtensionActivationRule"] as? [String: Any])
        XCTAssertEqual(rule["NSExtensionActivationSupportsWebURLWithMaxCount"] as? Int, 1)
        XCTAssertEqual(rule["NSExtensionActivationSupportsText"] as? Bool, true)
        for language in AppLanguage.codes {
            let path = try XCTUnwrap(bundle.path(forResource: language, ofType: "lproj"), language)
            let words = try XCTUnwrap(Bundle(path: path), language)
            for key in ["share.saved.title", "share.saved.text", "share.empty.title", "share.empty.text", "share.failed.title", "share.failed.text", "share.close"] {
                XCTAssertNotEqual(words.localizedString(forKey: key, value: nil, table: nil), key, language)
            }
        }
    }
}

/// Einstieg: eine Frage, keine Zwischenseite.
final class EinstiegTests: XCTestCase {
    func testOnlyTheUnitsAreAsked() {
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["units"])
        XCTAssertEqual(AppRecipe.theme.layout.entry, .straightToScan)
    }

    /// Antworten aus früheren Fassungen (mit Haushalt und Herkunft) laden weiter.
    func testOldAnswersStillApply() {
        let d = UserDefaults.standard
        let before = (d.object(forKey: Prefs.householdKey), d.object(forKey: Prefs.unitsKey))
        defer {
            d.set(before.0, forKey: Prefs.householdKey)
            d.set(before.1, forKey: Prefs.unitsKey)
        }
        d.removeObject(forKey: Prefs.householdKey)
        AppRecipe.apply(OnboardingAnswers(values: ["units": "us"]))
        XCTAssertEqual(Prefs.units, .us)
        XCTAssertEqual(Prefs.household, 2)
        AppRecipe.apply(OnboardingAnswers(values: ["household": "4", "source": "web", "units": "metric"]))
        XCTAssertEqual(Prefs.household, 4)
        XCTAssertEqual(Prefs.units, .metric)
    }
}
