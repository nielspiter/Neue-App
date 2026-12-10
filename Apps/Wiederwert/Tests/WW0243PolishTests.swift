import XCTest
@testable import Wiederwert

/// WW-0243–0245 (dritte Ablauf-Prüfung, Bündel H): Sache ohne Foto, Kontrast und Kacheln, Ansagen, Vorschau sofort.
final class WW0243PolishTests: XCTestCase {
    private func read(_ path: String) throws -> String {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let text = try? String(contentsOf: app.appendingPathComponent(path), encoding: .utf8) else {
            throw XCTSkip("Quelltext nicht lesbar")
        }
        return text
    }

    func testSacheOhneFotoVersprichtKeineMediathek() throws {
        let assistant = try read("Sources/Views/BoerseAssistantView.swift")
        XCTAssertTrue(assistant.contains("item.boersePhotos().isEmpty ? T(\"boerse.assist.lead.noPhoto\", boerse.name)"))
        XCTAssertFalse(T("boerse.assist.lead.noPhoto", "Vinted").contains("Mediathek"))
    }

    func testKontrastUndKacheln() throws {
        let start = try read("Sources/Views/StartOverviewCard.swift")
        XCTAssertTrue(start.contains("Text(T(\"flow.step.now\")).textRole(.note).foregroundStyle(SurfaceStyle.current.accentText.color)"))
        XCTAssertFalse(start.contains("foregroundStyle(theme.accent)"), "kein fester Akzent als Textfarbe")
        XCTAssertTrue(start.contains("typeSize.isAccessibilitySize"), "größte Schrift: eine Kachel je Zeile")
    }

    func testAnsagen() throws {
        XCTAssertTrue(try read("Sources/Views/BoersenProfileViews.swift").contains("Announce.say(T(\"prefs.reverted\"))"))
        XCTAssertTrue(try read("Sources/Views/PreviewFlowViews.swift").contains("Announce.sayAfterTransition(AdQueue.handOverEnd(queue: queue, items: items))"))
        for key in ["boerse.assist.lead.noPhoto", "prefs.reverted", "handover.queue.finished"] {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
    }

    /// Die Reiter bleiben bestehen; ohne Bindung an die Schalter wirkte die Vorschau erst nach einem Neuzeichnen.
    func testVorschauWirktSofort() throws {
        let keys = Set(PreviewPage.items.map(\.defaultsKey))
        let watch = try read("Sources/PreviewPage.swift")
        XCTAssertTrue(keys.isSubset(of: [NewFlow.defaultsKey, PreviewFlag.ads.rawValue, PreviewFlag.after.rawValue,
                                         PreviewFlag.earnings.rawValue]), "jeder Schalter wird beobachtet")
        for key in ["NewFlow.defaultsKey", "PreviewFlag.ads.rawValue", "PreviewFlag.after.rawValue", "PreviewFlag.earnings.rawValue"] {
            XCTAssertTrue(watch.contains("@AppStorage(\(key))"), key)
        }
        for path in ["Sources/Views/RootView.swift", "Sources/Views/StackView.swift", "Sources/Views/OtherViews.swift",
                     "Sources/Views/SellPlanView.swift", "Sources/Views/StartOverviewCard.swift"] {
            XCTAssertTrue(try read(path).contains("let _ = previewWatch.signature"), path)
        }
    }
}
