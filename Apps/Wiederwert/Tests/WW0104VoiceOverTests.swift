import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0104: VoiceOver – Ansagen, Überschriften, Aktionen, Wörter an Symbolen. Feste Zeitpunkte, keine Uhr.
final class WW0104VoiceOverTests: XCTestCase {
    private func source(_ name: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/\(name)")
        return try String(contentsOf: url, encoding: .utf8)
    }

    func testAnsageNurNeueOberflaecheUndMitText() {
        XCTAssertTrue(Announce.speaks(surfaceOn: true, text: "Kopiert"))
        XCTAssertFalse(Announce.speaks(surfaceOn: false, text: "Kopiert"), "ohne Schalter wie bisher")
        XCTAssertFalse(Announce.speaks(surfaceOn: true, text: "  "), "nie eine leere Ansage")
    }

    func testTexteDerAnsagen() {
        XCTAssertFalse(Announce.copiedText(field: "Titel").isEmpty)
        XCTAssertTrue(Announce.copiedText(field: "Titel").contains("Titel"))
        XCTAssertEqual(Announce.noticeText(QuietNotice.noEarnings()).isEmpty, false)
    }

    func testKurveAlsSatz() {
        XCTAssertEqual(Announce.curveSummary([]), "")
        let start = Date(timeIntervalSince1970: 1_780_000_000)
        let points = [EarningPoint(id: 0, date: start, total: 20),
                      EarningPoint(id: 1, date: start.addingTimeInterval(86_400 * 30), total: 55)]
        let text = Announce.curveSummary(points)
        XCTAssertTrue(text.contains("2"), text)
        XCTAssertTrue(text.contains(Money.format(55)), "Summe steht im Satz: \(text)")
    }

    func testStellenImQuelltext() throws {
        let stack = try source("StackView.swift")
        XCTAssertTrue(stack.contains(".accessibilityActions { surfaceMenu(item) }"), "Zeilen-Aktionen ohne langes Drücken")
        XCTAssertTrue(stack.contains("stack.more.hint"), "Hinweis am Menü „Mehr“ stimmt")
        XCTAssertTrue(stack.contains(".sectionHeader()"))
        XCTAssertTrue(try source("BoerseAssistantView.swift").contains("Announce.say(Announce.copiedText"))
        // WW-0180: Hinweis-Karten entscheiden über `NoticeSpeech` (Verhalten geprüft in `WW0123AnnounceOnlyNewTests`).
        XCTAssertTrue(try source("Quiet.swift").contains("NoticeSpeech.decide(notice: notice, announces: announces)"))
        XCTAssertTrue(try source("BulkPriceSheet.swift").contains("Announce.say("))
        XCTAssertTrue(try source("BoerseBoardSheet.swift").contains("Announce.sayAfterTransition(T(\"board.title\"))"),
                      "zweiter Schritt der Tafel angesagt (seit WW-0123 nach dem Bildschirmwechsel); den Fortschritt sagt die Reihe selbst")
        XCTAssertTrue(try source("OtherViews.swift").contains(".sectionHeader()"))
        XCTAssertTrue(try source("BoerseSafetyView.swift").contains(".sectionHeader()"))
        XCTAssertTrue(try source("ItemResultView.swift").contains(".wordedSymbol()"))
        XCTAssertTrue(try source("SellPlanView.swift").contains(".wordedSymbol()"))
        XCTAssertTrue(try source("EarningsExtras.swift").contains("Announce.curveSummary(points)"))
        let bargain = try source("BargainView.swift")
        let lupe = try XCTUnwrap(bargain.range(of: "magnifyingglass.circle.fill"))
        XCTAssertTrue(bargain[lupe.upperBound...].prefix(300).contains(".accessibilityHidden(true)"), "Schmuck ausgeblendet")
    }

    func testTexteZweisprachig() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))
            let bundle = try XCTUnwrap(Bundle(path: path))
            for key in ["a11y.copied", "a11y.curve.summary", "stack.more.hint"] {
                XCTAssertNotEqual(bundle.localizedString(forKey: key, value: "__fehlt__", table: nil), "__fehlt__", "\(key) \(lang)")
            }
        }
    }
}
