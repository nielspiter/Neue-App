import XCTest
@testable import Wiederwert

/// WW-0084: Sicherheitsrahmen fürs Verbinden mit Börsen. Notschalter, Ausschalter je Börse, Zustimmung mit Datum,
/// Tagesgrenze und keine doppelte Anzeige. Fester Zeitpunkt und feste Zeitzone (Europe/Berlin), nie `Date()`,
/// eigener Speicher je Test.
final class WW0084BoerseSafetyTests: XCTestCase {
    private static let berlin = TimeZone(identifier: "Europe/Berlin")!

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = Self.berlin
        return calendar
    }

    /// 8.12.2026 in Berlin zur angegebenen Uhrzeit.
    private func at(day: Int = 8, hour: Int, minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func freshDefaults() -> UserDefaults {
        let name = "WW0084Tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    private func check(_ id: Boerse.ID = .kleinanzeigen, item: UUID = UUID(), listed: Bool = false, now: Date,
                       _ defaults: UserDefaults) -> BoerseSafety.Decision {
        BoerseSafety.check(id, itemID: item, listed: listed, now: now, calendar: calendar, defaults: defaults)
    }

    func testOhneZustimmungNichts() {
        let defaults = freshDefaults()
        XCTAssertEqual(check(now: at(hour: 10), defaults), .needsConsent)
        BoerseSafety.giveConsent(.kleinanzeigen, now: at(hour: 9), defaults: defaults)
        XCTAssertEqual(check(now: at(hour: 10), defaults), .allowed)
        XCTAssertEqual(BoerseSafety.consentDate(.kleinanzeigen, defaults: defaults), at(hour: 9), "Datum gemerkt")
        XCTAssertEqual(check(.ebay, now: at(hour: 10), defaults), .needsConsent, "Zustimmung gilt je Börse")
        BoerseSafety.revokeConsent(.kleinanzeigen, defaults: defaults)
        XCTAssertEqual(check(now: at(hour: 10), defaults), .needsConsent)
    }

    func testNotschalterUndAusschalter() {
        let defaults = freshDefaults()
        BoerseSafety.giveConsent(.kleinanzeigen, now: at(hour: 9), defaults: defaults)
        BoerseSafety.setEnabled(.kleinanzeigen, false, defaults: defaults)
        XCTAssertEqual(check(now: at(hour: 10), defaults), .switchedOff)
        BoerseSafety.setEnabled(.kleinanzeigen, true, defaults: defaults)
        BoerseSafety.setAllOff(true, defaults: defaults)
        XCTAssertEqual(check(now: at(hour: 10), defaults), .allSwitchedOff, "Notschalter geht vor allem")
        BoerseSafety.setAllOff(false, defaults: defaults)
        XCTAssertEqual(check(now: at(hour: 10), defaults), .allowed)
        XCTAssertTrue(BoerseSafety.isEnabled(.vinted, defaults: defaults), "Standard: an")
    }

    func testKeinTeilDoppeltJeBoerse() {
        let defaults = freshDefaults()
        let item = UUID()
        for id in [Boerse.ID.kleinanzeigen, .ebay] { BoerseSafety.giveConsent(id, now: at(hour: 9), defaults: defaults) }
        BoerseSafety.record(.kleinanzeigen, itemID: item, now: at(hour: 10), calendar: calendar, defaults: defaults)
        XCTAssertEqual(check(.kleinanzeigen, item: item, now: at(hour: 11), defaults), .alreadyListed)
        XCTAssertEqual(check(.ebay, item: item, now: at(hour: 11), defaults), .allowed, "andere Börse geht")
        XCTAssertEqual(check(.ebay, item: item, listed: true, now: at(hour: 11), defaults), .alreadyListed,
                       "Häkchen „eingestellt“ zählt auch")
        BoerseSafety.forget(.kleinanzeigen, itemID: item, defaults: defaults)
        XCTAssertEqual(check(.kleinanzeigen, item: item, now: at(hour: 11), defaults), .allowed)
    }

    func testTagesgrenzeNachKalendertagInBerlin() {
        let defaults = freshDefaults()
        BoerseSafety.giveConsent(.kleinanzeigen, now: at(hour: 8), defaults: defaults)
        for index in 0..<BoerseSafety.dailyLimit {
            BoerseSafety.record(.kleinanzeigen, itemID: UUID(), now: at(hour: 9, minute: index), calendar: calendar, defaults: defaults)
        }
        XCTAssertEqual(BoerseSafety.count(.kleinanzeigen, on: at(hour: 23, minute: 59), calendar: calendar, defaults: defaults), 10)
        XCTAssertEqual(check(now: at(hour: 23, minute: 59), defaults), .dailyLimitReached(limit: 10))
        XCTAssertEqual(BoerseSafety.remaining(.kleinanzeigen, on: at(hour: 12), calendar: calendar, defaults: defaults), 0)
        // Nächster Tag in Berlin (00:01): wieder frei, auch wenn in UTC noch der 8.12. ist.
        XCTAssertEqual(check(now: at(day: 9, hour: 0, minute: 1), defaults), .allowed)
        XCTAssertEqual(check(.ebay, now: at(hour: 12), defaults), .needsConsent, "Grenze und Zustimmung je Börse")
    }

    func testZaehlerBehaeltNurHeute() {
        let defaults = freshDefaults()
        BoerseSafety.record(.ebay, itemID: UUID(), now: at(day: 7, hour: 20), calendar: calendar, defaults: defaults)
        BoerseSafety.record(.ebay, itemID: UUID(), now: at(hour: 9), calendar: calendar, defaults: defaults)
        XCTAssertEqual(BoerseSafety.count(.ebay, on: at(hour: 9), calendar: calendar, defaults: defaults), 1)
        XCTAssertEqual(BoerseSafety.count(.ebay, on: at(day: 7, hour: 21), calendar: calendar, defaults: defaults), 0,
                       "ältere Tage werden beim Merken entfernt")
        XCTAssertEqual(BoerseSafety.handedOverItems(.ebay, defaults: defaults).count, 2, "Teile bleiben gegen Doppelte gemerkt")
    }

    func testAllesLoeschenVergisstAlles() {
        let defaults = freshDefaults()
        BoerseSafety.giveConsent(.vinted, now: at(hour: 9), defaults: defaults)
        BoerseSafety.setAllOff(true, defaults: defaults)
        BoerseSafety.setEnabled(.vinted, false, defaults: defaults)
        BoerseSafety.record(.vinted, itemID: UUID(), now: at(hour: 10), calendar: calendar, defaults: defaults)
        BoerseSafety.reset(defaults: defaults)
        XCTAssertNil(BoerseSafety.consentDate(.vinted, defaults: defaults))
        XCTAssertFalse(BoerseSafety.isAllOff(defaults: defaults))
        XCTAssertTrue(BoerseSafety.isEnabled(.vinted, defaults: defaults))
        XCTAssertEqual(BoerseSafety.count(.vinted, on: at(hour: 10), calendar: calendar, defaults: defaults), 0)
        XCTAssertTrue(BoerseSafety.handedOverItems(.vinted, defaults: defaults).isEmpty)
    }

    func testHinweisIstEhrlichUndZweisprachig() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"), lang)
            let bundle = try XCTUnwrap(Bundle(path: path), lang)
            for key in ["safety.consent.title", "safety.consent.risk", "safety.consent.agree", "safety.point.login",
                        "safety.point.password", "safety.point.publish", "safety.point.limit", "safety.point.off", "safety.point.data",
                        "safety.block.allOff", "safety.block.off", "safety.block.consent", "safety.block.limit",
                        "safety.block.duplicate", "safety.title", "safety.allOff", "safety.privacy"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
        // Der Hinweis nennt das Risiko (Kontosperre) und dass nur der Nutzer veröffentlicht.
        XCTAssertTrue(T("safety.consent.risk", "Kleinanzeigen").contains("sperren") || T("safety.consent.risk", "Kleinanzeigen").contains("block"))
        let points = BoerseSafetyText.points(for: Boerse.kleinanzeigen)
        XCTAssertEqual(points.count, 6)
        XCTAssertTrue(points.contains(T("safety.point.data")), "sagt, wo die Anmeldung liegt und wie sie verschwindet")
        XCTAssertTrue(points.contains { $0.contains("Kleinanzeigen") })
        XCTAssertEqual(BoerseSafety.Decision.allowed.message, nil)
        XCTAssertNotNil(BoerseSafety.Decision.dailyLimitReached(limit: 10).message)
    }
}
