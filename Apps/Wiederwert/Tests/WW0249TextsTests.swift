import XCTest
@testable import Wiederwert

/// WW-0249–0250 (vierte Runde, Texte; Koordination 10.12. 07:48): einheitliche Wörter, keine Versprechen über das, was die
/// App tut, Erklärsatz je Schritt und „So funktioniert Wiederwert“.
final class WW0249TextsTests: XCTestCase {
    private func strings(_ lang: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))
        let url = URL(fileURLWithPath: path).appendingPathComponent("Localizable.strings")
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
    }

    /// Im Englischen des neuen Ablaufs heißt es überall „listing“, nicht „ad“.
    func testEnglischListingStattAd() throws {
        let en = try strings("en")
        let keys = en.keys.filter { $0.hasPrefix("ads.") || $0.hasPrefix("assist.check") || $0.hasPrefix("handover.queue") }
        XCTAssertFalse(keys.isEmpty)
        for key in keys {
            let text = en[key] ?? ""
            XCTAssertNil(text.range(of: #"\bads?\b"#, options: [.regularExpression, .caseInsensitive]), "\(key): \(text)")
        }
    }

    /// „Fotos sortieren“ sagt „Sache“ und „Mediathek“ (nicht „Artikel“, „Galerie“).
    func testSacheUndMediathek() throws {
        let de = try strings("de")
        for (key, text) in de where key.hasPrefix("photoStack.") {
            XCTAssertFalse(text.contains("Artikel"), "\(key): \(text)")
            XCTAssertFalse(text.contains("Galerie"), "\(key): \(text)")
        }
    }

    /// Kein Satz des neuen Ablaufs verspricht, dass Wiederwert selbst bei der Börse etwas tut.
    func testKeinVersprechen() throws {
        for lang in ["de", "en"] {
            let all = try strings(lang)
            for key in ["assign.ok.hint", "profile.boerse.manual.note"] {
                let text = (all[key] ?? "").lowercased()
                XCTAssertFalse(text.isEmpty, "\(key) fehlt")
                for word in ["veröffentlicht", "automatisch", "aktualisieren", "publish", "automatic", "update on"] {
                    XCTAssertFalse(text.contains(word), "\(lang) \(key): \(word)")
                }
            }
        }
    }

    func testEinzahlEinTag() {
        XCTAssertNotEqual(T("earn2.fastest.oneDay"), "earn2.fastest.oneDay")
        XCTAssertFalse(T("earn2.fastest.oneDay").contains("1"))
    }

    /// A1: Ohne Fenster der Börse zeigt das Profil „Verbinden mit Börsen“ nicht. Seit N2 (22.12.2026) gelten die Regeln für das
    /// Fenster in den Test-Fassungen: Dann steht die Seite im Profil, und das Fenster fragt vorher nach der Zustimmung.
    func testOhneVerbindenKeineZeile() throws {
        XCTAssertFalse(BoerseSafety.connectingAvailable, "eBay direkt gibt es noch nicht")
        XCTAssertEqual(BoerseSafety.windowAvailable, MarketWindow.available)
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let sources = app.appendingPathComponent("Sources")
        guard let files = FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil) else {
            throw XCTSkip("Quelltext nicht lesbar")
        }
        var sites: [String] = []
        for case let url as URL in files where url.pathExtension == "swift" {
            let text = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
            if text.contains("BoerseSafetyView()") { sites.append(url.lastPathComponent) }
            if text.contains("BoerseConsentSheet("), !["BoerseSafetyView.swift", "Video12OfferViews.swift"].contains(url.lastPathComponent) {
                XCTFail("Zustimmungsblatt außerhalb der Seite und des Fensters: \(url.lastPathComponent)")
            }
            for key in ["\"safety.lead\"", "\"safety.point.login\"", "\"safety.title\""]
            where text.contains("T(" + key) && url.lastPathComponent != "BoerseSafetyView.swift" && url.lastPathComponent != "OtherViews.swift" {
                XCTFail("\(key) wird außerhalb der Seite benutzt: \(url.lastPathComponent)")
            }
        }
        XCTAssertEqual(sites, ["OtherViews.swift"], "die Seite wird nur an einer Stelle geöffnet")
        let profile = try String(contentsOf: sources.appendingPathComponent("Views/OtherViews.swift"), encoding: .utf8)
        let guarded = try XCTUnwrap(profile.range(of: "if BoerseSafety.windowAvailable {"))
        let link = try XCTUnwrap(profile.range(of: "BoerseSafetyView()"))
        XCTAssertLessThan(guarded.lowerBound, link.lowerBound)
        XCTAssertLessThan(profile.distance(from: guarded.lowerBound, to: link.lowerBound), 200, "Zeile steht hinter der Bedingung")
    }

    /// A2: Ohne Verbinden kein „Aus“ in „Deine Börsen“, auch wenn alte Schalter gespeichert sind.
    func testKeinAusOhneVerbinden() {
        let name = "WW0249-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        var setup = BoerseSetup.load(defaults: defaults)
        setup.chosen = [.vinted, .kleinanzeigen]
        setup.save(defaults: defaults)
        defaults.set(true, forKey: BoerseSafety.allOffKey)
        let rows = BoerseProfileRows.rows(defaults: defaults, ebay: .notAvailable, switches: false)
        XCTAssertEqual(rows.count, 2)
        XCTAssertFalse(rows.contains { $0.connection == .off }, "kein Zustand ohne Wirkung")
        XCTAssertTrue(BoerseSafety.isAllOff(defaults: defaults), "gespeicherter Wert bleibt")
        let withWindow = BoerseProfileRows.rows(defaults: defaults, ebay: .notAvailable, switches: true)
        XCTAssertTrue(withWindow.allSatisfy { $0.connection == .off }, "mit dem Fenster wirkt der Notschalter")
    }

    /// A8: „Neuer Ablauf“ schaltet „Anzeige je Börse“ mit ein.
    func testAnzeigeJeBoerseMitNeuemAblauf() {
        let name = "WW0249b-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        XCTAssertFalse(PreviewFlag.adsCoupled(defaults: defaults, surfaceOn: true))
        defaults.set(true, forKey: NewFlow.defaultsKey)
        XCTAssertTrue(PreviewFlag.adsCoupled(defaults: defaults, surfaceOn: true))
        XCTAssertFalse(PreviewFlag.adsCoupled(defaults: defaults, surfaceOn: false), "nur mit neuer Oberfläche")
        XCTAssertNotEqual(T("labs.ads.coupled"), "labs.ads.coupled")
    }

    /// Lauf 48504987004: Zweittexte im Profil, die durch das Ausblenden in den sichtbaren Bereich rücken, tragen nur den
    /// Zustand kurz (eine Zeile); die Erklärung steht auf der Seite dahinter.
    func testProfilZweittexteKurz() throws {
        let de = try strings("de"), en = try strings("en")
        XCTAssertEqual(de["profile.boersen.none"], "Noch nicht eingerichtet")
        XCTAssertEqual(String(format: de["profile.boersen.count"] ?? "", 2), "2 Börsen gewählt")
        XCTAssertNotEqual(T("boerse.setup.notYet"), "boerse.setup.notYet")
        for dict in [de, en] {
            for key in ["profile.boersen.none", "profile.stale.note", "backup.profile.note"] {
                XCTAssertLessThanOrEqual((dict[key] ?? "").count, 32, "\(key): zu lang für eine Zeile")
            }
        }
    }
}
