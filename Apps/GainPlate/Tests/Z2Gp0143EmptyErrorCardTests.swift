import XCTest
@testable import GainPlate

/// GP-0143 (D297): leere Zustände und Fehlerkarten in Stufe 2 im Cal-AI-nahen Stil (Karte mit Schatten, Kapsel-Knopf,
/// Werte aus `SurfaceStyle`). Verhalten und Texte bleiben; die Tests halten das Aussehen und die unveränderten Aktionen fest.
final class Z2Gp0143EmptyErrorCardTests: XCTestCase {
    private var sourcesURL: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources")
    }

    private func source(_ path: String) throws -> String {
        try String(contentsOf: sourcesURL.appendingPathComponent(path), encoding: .utf8)
    }

    func testStyleHasShadowCardsAndCapsuleButtonsInBothStages() {
        for style in [SurfaceStyle.stage1, SurfaceStyle.stage2] {
            XCTAssertTrue(Z2EmptyStateCardSpec.usesShadowNotBorder(style))
            XCTAssertTrue(Z2EmptyStateCardSpec.buttonIsCapsule(style))
        }
        XCTAssertGreaterThanOrEqual(Z2EmptyStateCardSpec.iconSide, 44)
    }

    func testButtonOnlyWithTitleAndAction() {
        XCTAssertTrue(Z2EmptyStateCardSpec.showsButton(title: "x", hasAction: true))
        XCTAssertFalse(Z2EmptyStateCardSpec.showsButton(title: nil, hasAction: true))
        XCTAssertFalse(Z2EmptyStateCardSpec.showsButton(title: "x", hasAction: false))
    }

    func testCardUsesOnlyStyleBuildingBlocks() throws {
        let text = try source("Z2EmptyStateCard.swift")
        XCTAssertTrue(text.contains(".surfaceCard()"))
        XCTAssertTrue(text.contains("SurfaceSecondaryButtonStyle()"))
        XCTAssertTrue(text.contains("style.secondaryText.color"))
        for forbidden in [".stroke(", ".strokeBorder(", ".shadow(", " Color(", "Color.", "UIColor", "0x", "withAnimation", ".animation(", "Animation."] {
            XCTAssertFalse(text.contains(forbidden), "Z2EmptyStateCard darf \(forbidden) nicht enthalten (nur SurfaceStyle, Bewegung nur über Z2Motion)")
        }
    }

    func testEmptyStatesAndErrorCardsKeepTheirActionsAndKeys() throws {
        // Die vier Paare aus D248 und die Schritte aus D273 sind unverändert.
        XCTAssertEqual(Z2EmptyStates.pairs.map { $0.name }, ["today", "search", "progress", "history"])
        XCTAssertEqual(Z2ErrorStates.photoSteps(.offline), [.retry, .enterOtherWay])
        XCTAssertEqual(Z2ErrorStates.photoSteps(.photoUnclear), [.retry, .byHand])
        XCTAssertEqual(Z2ErrorStates.photoSteps(.dailyLimit), [.search, .byHand])
        // Heute und Verlauf nutzen die gemeinsame Karte mit den bisherigen Schlüsseln und Aktionen.
        let today = try source("Views/NewTodayView.swift")
        XCTAssertTrue(today.contains("Z2EmptyStateCard(symbol: \"fork.knife\""))
        XCTAssertTrue(today.contains("T(\"ns.today.add\")") && today.contains("action: onAdd"))
        let history = try source("Views/WeightLogView.swift")
        XCTAssertTrue(history.contains("Z2EmptyStateCard(symbol: \"scalemass\""))
        XCTAssertTrue(history.contains("T(\"weight.add\")") && history.contains("adding = true"))
        XCTAssertTrue(history.contains("Z2EmptyStates.historyShowsButton"))
        // Fehlerkarten bleiben Karten mit Schatten und Kapsel-Knopf.
        let barcode = try source("Views/NewBarcodeFlowView.swift")
        XCTAssertTrue(barcode.contains(".surfaceCard()") && barcode.contains("SurfaceSecondaryButtonStyle()"))
        let premium = try source("Views/PremiumViews.swift")
        XCTAssertTrue(premium.contains("Z2ErrorStates.bodyKey(.dailyLimit)") && premium.contains(".surfaceCard()"))
    }

    func testStage2ErrorCardsOnlyViaOnSwitch() throws {
        // D237: nie den Schlüssel roh lesen.
        for file in ["Z2EmptyStateCard.swift", "Views/WeightLogView.swift", "Views/PremiumViews.swift"] {
            XCTAssertFalse(try source(file).contains("stage2DefaultsKey"), file)
        }
    }
}
