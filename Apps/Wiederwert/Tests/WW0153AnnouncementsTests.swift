import XCTest
@testable import Wiederwert

/// WW-0153 (Messlatte A19): Kopieren, Fehler, Erfolg und Rückgängig hört auch VoiceOver (nur neue Oberfläche).
final class WW0153AnnouncementsTests: XCTestCase {
    private func source(_ name: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/" + name)
        return try String(contentsOf: url, encoding: .utf8)
    }

    func testKopierenWirdAngesagt() throws {
        for name in ["ListingCheckCard.swift", "StackView.swift", "BuyerRepliesCard.swift"] {
            XCTAssertTrue(try source(name).contains("Announce.say(Announce.copiedText(field:"), name)
        }
        XCTAssertTrue(try source("SellPlanView.swift").contains("if afterTransition { Announce.sayAfterTransition(text) } else { Announce.say(text) }"))
    }

    func testFehlerWerdenAngesagt() throws {
        XCTAssertTrue(try source("EbayConnectCard.swift").contains("Announce.say(T(\"ebay.connect.failed\"))"))
        XCTAssertTrue(try source("BackupView.swift").contains("Announce.say(T(\"backup.failed\"))"))
        XCTAssertTrue(try source("BoerseAssistantView.swift").contains("let text = T(result == .web ? \"boerse.assist.appNotOpened\" : \"boerse.assist.openFailed\", boerse.name)"), "WW-0161: eine Ansage, nach der Karte oder bei der Rückkehr")
        XCTAssertTrue(try source("AfterSharePage.swift").contains("if notice == nil { Announce.say(T(\"result.photo.missing\""), "nie doppelt mit der Karte")
    }

    func testErfolgUndRueckgaengig() throws {
        let plan = try source("SellPlanView.swift")
        XCTAssertTrue(plan.contains("Announce.sayAfterTransition(T(\"a11y.sold\"))"))
        XCTAssertTrue(plan.contains("Announce.say(T(\"a11y.shipped\"))"))
        XCTAssertTrue(try source("BulkPriceSheet.swift").contains("Announce.say(T(\"bulkPrice.undone\"))"))
        XCTAssertTrue(try source("ItemResultView.swift").contains("Announce.say(isDemo ? T(\"result.undo.done\")"))
        for key in ["a11y.sold", "a11y.shipped"] { XCTAssertNotEqual(T(key), key, key) }
    }

    func testNurNeueOberflaeche() {
        XCTAssertFalse(Announce.speaks(surfaceOn: false, text: "Titel kopiert"))
        XCTAssertTrue(Announce.speaks(surfaceOn: true, text: "Titel kopiert"))
    }
}
