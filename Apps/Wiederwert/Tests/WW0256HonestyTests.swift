import XCTest
@testable import Wiederwert

/// WW-0256 (Ehrlichkeit ab Werk, Koordination 10.12. 10:21): kein angenommenes Ziel, keine „noch kein Käufer“-Mitteilung
/// nach Verkauf, Löschen oder Zurückstufen, keine Rundung beim Vorbelegen, „Verkauft auf“ sichtbar als Vorschlag.
final class WW0256HonestyTests: XCTestCase {
    private func source(_ path: String) throws -> String {
        let app = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        guard let text = try? String(contentsOf: app.appendingPathComponent(path), encoding: .utf8) else {
            throw XCTSkip("Quelltext nicht lesbar")
        }
        return text
    }

    /// Ohne gespeichertes Ziel kein Ziel-Satz und kein Ring (vorher 100 € angenommen), in beiden Sprachen.
    func testKeinAngenommenesZiel() throws {
        let earnings = try source("Sources/Views/OtherViews.swift")
        XCTAssertTrue(earnings.contains("private var hasGoal: Bool { goalStored > 0 }"))
        XCTAssertFalse(earnings.contains("goalStored > 0 ? goalStored : 100"), "kein angenommenes Ziel")
        // WW-0268: `showsRing` ist ab Werk genau `hasGoal` (Logik in WW0268PreviewChoicesTests).
        XCTAssertTrue(earnings.contains("private var showsRing: Bool { EarningsRing.showsRing(hasGoal: hasGoal, choice: ringChoice) }"))
        XCTAssertTrue(earnings.contains("if showsRing {\n                                ZStack {"), "Ring nur mit Ziel")
        XCTAssertTrue(earnings.contains("if showsRing {\n                                    Text(goalLine)"), "Ziel-Satz nur mit Ziel")
        let recipe = try source("Sources/Recipe.swift")
        XCTAssertFalse(recipe.contains("stored > 0 ? stored : 100"), "Abzeichen „Ziel“ ohne angenommenes Ziel")
        XCTAssertTrue(recipe.contains("badges.evaluate(\"goal\", when: goal > 0 && summary.earned >= goal)"))
    }

    /// Ladenhüter-Mitteilung wird je Fall abgesagt: Verkauf, Löschen (Fahrplan und Stapel), Zurückstufen unter „online“.
    func testLadenhueterAbsagen() throws {
        var cancelled: [String] = []
        let id = UUID()
        Selling.cancelStaleReminder(for: id) { cancelled += $0 }
        XCTAssertEqual(cancelled, [Selling.staleReminderID(for: id)])
        let plan = try source("Sources/Views/SellPlanView.swift")
        XCTAssertTrue(plan.contains("item.stage = .sold\n            Selling.cancelStaleReminder(for: item.id)"), "Verkauf")
        XCTAssertTrue(plan.contains("Selling.cancelStaleReminder(for: item.id)  // WW-0256\n                context.delete(item)"),
                      "Löschen im Fahrplan")
        XCTAssertTrue(plan.contains("item.listedAt = nil\n            Selling.cancelStaleReminder(for: item.id)"), "Zurückstufen")
        let stack = try source("Sources/Views/StackView.swift")
        XCTAssertTrue(stack.contains("Selling.cancelStaleReminder(for: item.id)  // WW-0256\n                        context.delete(item)"),
                      "Löschen im Stapel")
        // Nach der Rückfrage zuerst prüfen, ob das Objekt noch lebt, erst dann ein Feld lesen (Reihenfolge wichtig).
        XCTAssertTrue(stack.contains("guard item.modelContext != nil, !item.isDeleted, item.stage == .listed else { return }"),
                      "Lebt das Objekt noch?")
    }

    func testBetragOhneRundung() {
        XCTAssertEqual(Selling.editablePrice(12.5, locale: Locale(identifier: "de_DE")), "12,50")
        XCTAssertEqual(Selling.editablePrice(12.5, locale: Locale(identifier: "en_US")), "12.50")
        XCTAssertEqual(Selling.editablePrice(13, locale: Locale(identifier: "de_DE")), "13")
    }

    func testVerkauftAufAlsVorschlag() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        let analysis = try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        XCTAssertTrue(SoldElsewhere.isSuggestion(item), "ohne eigene Angabe nur ein Vorschlag")
        item.soldPlatformRaw = ListingPlatform.kleinanzeigen.rawValue
        XCTAssertFalse(SoldElsewhere.isSuggestion(item))
        XCTAssertNotEqual(T("sold.soldOn.suggested"), "sold.soldOn.suggested")
    }
}
