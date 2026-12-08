import XCTest
@testable import Wiederwert

/// WW-0164 (A19): Foto-Hinweis und Öffnen-Ergebnis im Börsen-Assistenten als eine verbundene Ansage.
final class WW0164AssistantAnnounceTests: XCTestCase {
    func testVerbunden() throws {
        let text = try XCTUnwrap(BoerseAssistantAnnounce.text(notice: "Fotos nicht abgelegt", opening: .failed, boerse: "Vinted"))
        XCTAssertTrue(text.hasPrefix("Fotos nicht abgelegt. "))
        XCTAssertTrue(text.contains(T("boerse.assist.openFailed", "Vinted")))
    }

    func testNurWasEsGibt() {
        XCTAssertNil(BoerseAssistantAnnounce.text(notice: nil, opening: .app, boerse: "Vinted"), "alles gut: still")
        XCTAssertEqual(BoerseAssistantAnnounce.text(notice: "Hinweis", opening: .app, boerse: "Vinted"), "Hinweis")
        XCTAssertEqual(BoerseAssistantAnnounce.text(notice: nil, opening: .web, boerse: "Vinted"), T("boerse.assist.appNotOpened", "Vinted"))
    }
}
