import XCTest
@testable import Wiederwert

/// WW-0028: Texte der neuen Oberfläche halten Messlatte 37/38 und A17 ein.
/// Die neuen Schlüssel gibt es, haben die Platzhalter der alten und versprechen kein „fertiges Inserat“.
final class WW0028TextsTests: XCTestCase {
    private let newKeys = ["q.welcome.title.new", "q.welcome.b3.new", "stack.status.ready.new", "bargain.disclaimer.new",
                           "core.consent.stays.title.new", "core.consent.stays.lead.new",
                           "core.settings.privacy.title.new", "core.settings.privacy.body.new"]

    func testNewKeysExistAndKeepPlaceholders() {
        for key in newKeys {
            let text = T(key)
            XCTAssertNotEqual(text, key, "Text fehlt: \(key)")
            let old = String(key.dropLast(".new".count))
            XCTAssertEqual(text.components(separatedBy: "%@").count, T(old).components(separatedBy: "%@").count, "Platzhalter: \(key)")
        }
    }

    func testNoReadyListingPromiseInNewTexts() {
        for key in newKeys + ["reply.card.hint", "preview.title", "preview.hint"] {
            let text = T(key).lowercased()
            XCTAssertFalse(text.contains("fertig"), key)
            XCTAssertFalse(text.contains("ready"), key)
        }
    }

    func testPrivacyTextsNameTheTransferAndNeverBlanketStay() {
        // Der Name des KI-Dienstes steht als Platzhalter im Text (wie im Kern erwartet).
        XCTAssertEqual(T("core.settings.privacy.body.new").components(separatedBy: "%@").count - 1, 1)
        XCTAssertFalse(T("q.welcome.b3.new").contains(" nur Sprache"), "Liste der mitgesendeten Angaben nicht als vollständig ausgeben")
        XCTAssertFalse(T("q.welcome.b3.new").contains("only language"), "Liste der mitgesendeten Angaben nicht als vollständig ausgeben")
        for key in ["core.consent.stays.title.new", "core.settings.privacy.title.new", "bargain.disclaimer.new"] {
            for phrase in ["nur auf dem iPhone", "nur auf diesem iPhone", "only on your iPhone", "only on this iPhone", "saved only"] {
                XCTAssertFalse(T(key).contains(phrase), key)
            }
        }
    }

    /// Ohne Schalter bleibt die Stapel-Beschriftung wie bisher (Tests laufen mit ausgeschaltetem Schalter).
    func testReadyTitleUnchangedWithSwitchOff() throws {
        try XCTSkipIf(NewSurface.isOn, "Schalter an")
        XCTAssertEqual(StackStatus.ready.title, T("stack.status.ready"))
    }
}
