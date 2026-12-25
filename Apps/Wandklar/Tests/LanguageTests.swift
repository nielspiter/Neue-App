import XCTest
import PhotoCore
@testable import Wandklar

/// Sprachwahl in der App: jede der 8 Sprachen ist im Bundle und liefert eigene Texte.
final class LanguageTests: XCTestCase {
    override func tearDown() {
        UserDefaults.standard.removeObject(forKey: Wandklar.AppLanguage.key)
        UserDefaults.standard.removeObject(forKey: "AppleLanguages")
        Wandklar.AppLanguage.applyToCore()
        super.tearDown()
    }

    func testEveryLanguageIsBundled() {
        for code in Wandklar.AppLanguage.codes {
            XCTAssertNotNil(Bundle.main.path(forResource: code, ofType: "lproj"), "fehlt: \(code).lproj")
        }
    }

    func testSwitchingChangesTextsRightAway() {
        UserDefaults.standard.set("de", forKey: Wandklar.AppLanguage.key)
        XCTAssertEqual(T("lang.title"), "Sprache")
        UserDefaults.standard.set("en", forKey: Wandklar.AppLanguage.key)
        XCTAssertEqual(T("lang.title"), "Language")
        UserDefaults.standard.set("fr", forKey: Wandklar.AppLanguage.key)
        XCTAssertNotEqual(T("lang.title"), "lang.title")
        XCTAssertNotEqual(T("lang.title"), "Language")
    }

    /// Ob man eine Stelle selbst entfernen darf, sagt allein der Schritt darunter („Nicht selbst entfernen“).
    /// Die Zeile „Bald handeln“ darf dem in keiner Sprache widersprechen.
    func testActSoonNeverAdvisesRemoval() {
        let words = ["entfern", "remov", "quita", "elimin", "retir", "rimuov", "verwijder", "usuń", "usun"]
        for code in Wandklar.AppLanguage.codes {
            UserDefaults.standard.set(code, forKey: Wandklar.AppLanguage.key)
            let text = T("urg.act_soon.d").lowercased()
            XCTAssertNotEqual(text, "urg.act_soon.d", code)
            for word in words { XCTAssertFalse(text.contains(word), "\(code): \(text)") }
        }
    }

    /// Der freie Kringel bleibt in seiner Fläche und ist ohne Fortschritt leer.
    func testHandRingStaysInsideItsFrame() {
        let rect = CGRect(x: 0, y: 0, width: 300, height: 44)
        let points = HandRing.samples(in: rect, inset: 2.8, fullness: 3.2)
        XCTAssertEqual(points.count, 160)
        XCTAssertTrue(points.allSatisfy { rect.contains($0) })
        XCTAssertTrue(HandRing(part: 0).path(in: rect).isEmpty)
        XCTAssertFalse(HandRing().path(in: rect).isEmpty)
        XCTAssertTrue(HandRing.samples(in: .zero, inset: 2.8, fullness: 2).isEmpty)
    }

    func testUnknownChoiceFallsBackToIPhone() {
        UserDefaults.standard.set("xx", forKey: Wandklar.AppLanguage.key)
        XCTAssertNil(Wandklar.AppLanguage.selected())
        XCTAssertEqual(Wandklar.AppLanguage.nativeName("fr"), "Français")
        XCTAssertEqual(Wandklar.AppLanguage.nativeName("de"), "Deutsch")
    }

    /// Gemeinsame Seiten, ihre eigenen Texte und die Sprache der KI wechseln sofort mit.
    func testCoreFollowsRightAway() {
        Wandklar.AppLanguage.choose("pl")
        XCTAssertEqual(PhotoCore.AppLanguage.current, "pl")
        let polish = CoreText.current("consent.title")
        XCTAssertEqual(polish, T("core.consent.title"))
        Wandklar.AppLanguage.choose("it")
        XCTAssertEqual(PhotoCore.AppLanguage.current, "it")
        XCTAssertNotEqual(CoreText.current("consent.title"), polish)
        // Der Kern erinnert zwei Tage vor Testende: Kein eigener Text darf „morgen“ versprechen.
        XCTAssertFalse(AppRecipe.coreTextKeys.contains { $0.hasPrefix("trial.") || $0.hasPrefix("paywall.trial") })
    }

    /// Die Wahl liegt auch dort, wo iOS sie für Systemfragen liest; „Wie das iPhone“ nimmt sie zurück.
    func testChoiceReachesTheSharedPages() throws {
        let suite = "wandklar.tests.language"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        Wandklar.AppLanguage.choose("pl", defaults: defaults)
        XCTAssertEqual(Wandklar.AppLanguage.selected(defaults: defaults), "pl")
        XCTAssertEqual(defaults.persistentDomain(forName: suite)?["AppleLanguages"] as? [String], ["pl"])
        Wandklar.AppLanguage.choose("", defaults: defaults)
        XCTAssertNil(Wandklar.AppLanguage.selected(defaults: defaults))
        XCTAssertNil(defaults.persistentDomain(forName: suite)?["AppleLanguages"])
    }

    private func texts(_ code: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
        return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
    }

    /// Deutsch duzt durchgehend (Inhaber 23.12.2026, Frage wandklar-ansprache: „du“). Ausnahme: der Brief an den Vermieter
    /// (`letter.*`) bleibt höflich, und „sie“ als „die Stelle“ (`guide.none`) ist keine Anrede.
    func testGermanIsInformal() throws {
        for (key, text) in try texts("de") where !key.hasPrefix("letter.") && key != "guide.none" {
            XCTAssertNil(text.range(of: "\\b(Sie|Ihr|Ihre|Ihren|Ihrem|Ihrer|Ihres|Ihnen)\\b", options: .regularExpression), "\(key): \(text)")
        }
    }

    func testCoreTextsExistInEveryLanguage() throws {
        for code in Wandklar.AppLanguage.codes {
            let all = try texts(code)
            for key in AppRecipe.coreTextKeys {
                XCTAssertFalse((all["core.\(key)"] ?? "").isEmpty, "\(code): core.\(key)")
            }
        }
    }
}
