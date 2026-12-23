import XCTest
@testable import Wiederwert

/// WW-0250–0251 (Textrunde E1/E2/E5 und B9, Koordination 10.12. 07:54): Erklärsatz je Schritt, „So funktioniert
/// Wiederwert“, ein Eintrag „Deine Börsen“ im neuen Ablauf.
final class WW0250HowItWorksTests: XCTestCase {
    func testErklaerungJeSchritt() {
        for step in FlowStep.allCases {
            XCTAssertFalse(StartNumbers.explanation(step).hasPrefix("flow."), "\(step): Erklärsatz fehlt")
        }
        for key in ["howto.title", "howto.honest", "profile.boersen.choose"] {
            XCTAssertNotEqual(T(key), key, "Text fehlt: \(key)")
        }
        for word in ["automatisch", "veröffentlicht", "automatic", "publish"] {
            XCTAssertFalse(T("howto.honest").lowercased().contains(word))
            XCTAssertFalse(StartNumbers.explanation(.handOver).lowercased().contains(word))
        }
    }

    func testQuelltext() throws {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let start = try? String(contentsOf: app.appendingPathComponent("Sources/Views/StartOverviewCard.swift"), encoding: .utf8),
              let profile = try? String(contentsOf: app.appendingPathComponent("Sources/Views/OtherViews.swift"), encoding: .utf8),
              let boersen = try? String(contentsOf: app.appendingPathComponent("Sources/Views/BoersenProfileViews.swift"), encoding: .utf8)
        else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertTrue(start.contains("Text(StartNumbers.explanation(step))"), "Erklärsatz beim Schritt, der dran ist")
        XCTAssertTrue(profile.contains("NavigationLink { HowItWorksView() } label: { Text(T(\"howto.title\")) }"), "nur Titel")
        // Runde 4, D6: Der Weg steht in keinem Ablauf mehr ein zweites Mal im Profil, sondern nur in „Deine Börsen“.
        XCTAssertFalse(profile.contains("BoerseSetupView("), "kein zweiter Eintrag „Börsen und Angaben“")
        XCTAssertTrue(profile.contains("if NewFlow.isOn { BoersenProfileSection() } else if NewSurface.isOn { MarketStateSection() }"))
        let markets = try String(contentsOf: app.appendingPathComponent("Sources/Views/Video12Views.swift"), encoding: .utf8)
        XCTAssertEqual(markets.components(separatedBy: "BoerseSetupView(asksZip: true)").count - 1, 1, "eine gemeinsame Zeile")
        XCTAssertEqual(boersen.components(separatedBy: "BoerseSetupView()").count - 1, 1, "im neuen Ablauf ebenso eine")
        XCTAssertTrue(boersen.contains("Text(T(\"profile.boersen.choose\"))"), "Börsen wählen in „Deine Börsen“")
    }
}
