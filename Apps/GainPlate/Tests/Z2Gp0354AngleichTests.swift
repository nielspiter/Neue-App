import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0354 (Angleich): Vorschau GP-0334 bis GP-0341 auf der Linie mit Bündel 8–12. Die Linie gewinnt in der Bedeutung:
/// eine Zählung, ein Tagesziel, eine Umrechnung (Z2Units), aufgeräumte Profil-Auswahl, Heute-Auswahl mit „Woche ganz oben“.
final class Z2Gp0354AngleichTests: XCTestCase {
    private func fresh(_ name: String) -> UserDefaults {
        let suite = "\(name)-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        return d
    }

    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    // MARK: Schalter nur in Stufe 2, ab Werk aus

    func testSingleGainAndMeasureStripsOnlyInStage2() {
        let d = fresh("gp354-stage")
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        d.set(true, forKey: Z2PreviewFlags.singleGainKey)
        d.set(true, forKey: Z2PreviewFlags.measureStripsKey)
        XCTAssertFalse(Z2PreviewFlags.singleGain(defaults: d), "Stufe 1: Fragebogen wie bisher")
        XCTAssertFalse(Z2PreviewFlags.measureStrips(defaults: d), "Stufe 1: keine Messstreifen")
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2PreviewFlags.singleGain(defaults: d))
        XCTAssertTrue(Z2PreviewFlags.measureStrips(defaults: d))
        let off = fresh("gp354-off")
        off.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2PreviewFlags.singleGain(defaults: off), "ab Werk aus")
        XCTAssertFalse(Z2PreviewFlags.measureStrips(defaults: off), "ab Werk aus")
    }

    // MARK: Form und Lage der Wochenleiste getrennt

    func testWeekStyleAndWeekOnTopAreIndependent() {
        let d = fresh("gp354-week")
        d.set(Z2PreviewFlags.HomeVariant.weekTop.rawValue, forKey: Z2PreviewFlags.homeVariantKey)
        XCTAssertEqual(Z2PreviewFlags.weekStyle(defaults: d), .standard, "Lage ändert die Form nicht")
        d.set(Z2PreviewFlags.WeekStyle.capsules.rawValue, forKey: Z2PreviewFlags.weekStyleKey)
        XCTAssertEqual(Z2PreviewFlags.homeVariant(defaults: d), .weekTop, "Form ändert die Lage nicht")
        XCTAssertEqual(Z2PreviewFlags.weekStyle(defaults: d), .capsules)
        XCTAssertTrue(AppDataWipe.removes(Z2PreviewFlags.weekStyleKey))
        XCTAssertTrue(AppDataWipe.removes(Z2PreviewFlags.singleGainKey))
        XCTAssertTrue(AppDataWipe.removes(Z2PreviewFlags.measureStripsKey))
    }

    func testBothPositionsUseTheSameWeekRow() throws {
        let today = try source("Sources/Views/NewTodayView.swift")
        // Beide Lagen zeigen `calendarRow`, das die eine `weekStrip` mit der gewählten Form zeichnet.
        XCTAssertTrue(today.contains("if previewWeekStyle == .capsules {"))
        XCTAssertTrue(today.contains("weekDayCircle(d, has: has, progress: progress, selected: selected, today: today, ringColor: ringColor)"),
                      "Kreis und Balken in der Farbe der einen Zählung (GP-0349)")
        XCTAssertTrue(today.contains(".stroke(ringColor, style: StrokeStyle(lineWidth: 3, lineCap: .round))"))
        XCTAssertTrue(today.contains("Capsule().fill(ringColor).frame(width: 24 * (ring.fill ?? 0))"))
        XCTAssertTrue(today.contains("guard isStage2 else { return .standard }"), "Form nur in Stufe 2")
    }

    // MARK: Eine Wahl je Thema auf der Vorschau-Seite

    func testPreviewPageHasOneChoicePerTopic() throws {
        let page = try source("Sources/Views/Z2PreviewPage.swift")
        XCTAssertTrue(page.contains("Picker(T(\"gp333.weekBars\"), selection: $weekStyle) {"))
        XCTAssertFalse(page.contains("Toggle(T(\"gp333.weekBars\")"), "kein zweiter Schalter für die Wochenleiste")
        XCTAssertTrue(page.contains("Picker(T(\"gp324.home\"), selection: $homeVariant) {"))
        XCTAssertFalse(page.contains("Toggle(T(\"gp324.home\")"))
        for key in ["gp336.toggle", "gp338.toggle", "gp339.toggle", "gp340.toggle", "gp341.toggle", "gp345.skipPhotoIntro",
                    "gp351.macroField", "gp351.mealsRecent", "gp351.progressGoal"] {
            XCTAssertEqual(page.components(separatedBy: "T(\"\(key)\")").count, 2, "\(key) genau einmal")
        }
        XCTAssertEqual(Z2PreviewFlags.ProfileVariant.allCases, [.standard, .rank1, .me, .everyday, .rank4],
                       "Profil-Auswahl aus GP-0352 bleibt")
    }

    // MARK: Messstreifen mit der Zählung und Umrechnung der Linie

    func testMeasureStripsUseTheLineNumbers() throws {
        let progress = try source("Sources/Views/NewProgressView.swift")
        XCTAssertTrue(progress.contains("data.showsWeekNumbers ? weekAverage(data) : nil"), "derselbe Wochenschnitt")
        XCTAssertTrue(progress.contains("return Z2ProgressBoard.balance(averageIntake: weekAverage(data), expenditure: currentExpenditure())"))
        XCTAssertTrue(progress.contains("target: stripTarget(data),"), "Tagesziel wie „Heute“")
        XCTAssertFalse(progress.contains("Z2ProgressBoard.averageEaten(data.week)"), "kein eigener Schnitt")
        let card = try source("Sources/Views/Z2MeasureStripsCard.swift")
        XCTAssertFalse(card.contains("Z2Units.relabel(T("), "GP-0348: keine umgerechnete Zahl über T()")
        XCTAssertTrue(card.contains("Z2Units.sentence(\"gp300.range.eaten\", Z2Balance.energy(value))"))
        XCTAssertTrue(card.contains("Z2Units.sentence(\"gp336.kcal.tick\", Z2Balance.energy(target))"))
    }

    // MARK: Ein einziges Zunehmen: Text und Verhalten passen

    func testSingleGainFooterMatchesThePacePage() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil,
                                                localization: "de"))
        let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
        let footer = try XCTUnwrap(table["gp341.footer"])
        XCTAssertFalse(footer.contains("ohne die Frage nach dem Tempo"), "die Tempo-Seite erscheint in Stufe 2 weiter")
        XCTAssertNil(footer.range(of: #"\d"#, options: .regularExpression), "keine feste Zahl (mit Sollbereich rechnet es anders)")
        let start = try source("Sources/Z2StartFlow.swift")
        XCTAssertTrue(start.contains("return plan.currentPhase == .gain && plan.goal.isGain"), "Tempo-Seite auch für „Muskeln“")
    }
}
