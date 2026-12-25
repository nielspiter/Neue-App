import XCTest
@testable import GainPlate

/// GP-0305: Hinweis nach unten vor der harten Grenze, Erinnerung bei 3 % Gewicht, Profil-Reihenfolge der Zweitmeinung.
final class Z2Gp0305NotesAndOrderTests: XCTestCase {
    private func defaults() -> UserDefaults {
        let suite = "gp305-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        return d
    }

    func testSwitchDefaults() {
        let d = defaults()
        XCTAssertTrue(Z2TargetRange.lowNoteOn(defaults: d), "Hinweis nach unten ab Werk an")
        XCTAssertFalse(Z2TargetRange.reminderOn(defaults: d), "Erinnerung ab Werk aus")
        XCTAssertFalse(Z2ProfileFlat.isOn(defaults: d), "Profil-Reihenfolge ab Werk aus")
    }

    func testLowerNote() {
        XCTAssertTrue(Z2TargetRange.needsLowerNote(.init(lower: -800, upper: -400), needKcal: 2_500, bmrKcal: 1_600))
        XCTAssertFalse(Z2TargetRange.needsLowerNote(.init(lower: -700, upper: -400), needKcal: 2_500, bmrKcal: 1_600))
        XCTAssertTrue(Z2TargetRange.needsLowerNote(.init(lower: -500, upper: -300), needKcal: 2_000, bmrKcal: 1_600),
                      "1.500 liegt unter dem Grundumsatz")
    }

    func testRecalculationReminder() {
        XCTAssertTrue(Z2TargetRange.needsRecalculation(latestKg: 72.2, referenceKg: 70))
        XCTAssertFalse(Z2TargetRange.needsRecalculation(latestKg: 72, referenceKg: 70))
        XCTAssertTrue(Z2TargetRange.needsRecalculation(latestKg: 67.8, referenceKg: 70))
        XCTAssertFalse(Z2TargetRange.needsRecalculation(latestKg: nil, referenceKg: 70))
        let d = defaults()
        XCTAssertNil(Z2TargetRange.referenceKg(plan: nil, defaults: d))
        d.set(71.5, forKey: Z2TargetRange.referenceKgKey)
        XCTAssertEqual(Z2TargetRange.referenceKg(plan: nil, defaults: d), 71.5)
    }

    func testFlatOrder() {
        let all: [NewProfileRows.Row] = NewProfileRows.Row.allCases
        XCTAssertEqual(Z2ProfileFlat.rows(all, cardShown: true, protection: false),
                       [.angaben, .reminders, .health, .settings, .subscription, .data, .help, .legal])
        XCTAssertEqual(Z2ProfileFlat.rows(all, cardShown: false, protection: false).first, .goals,
                       "ohne Plan-Karte bleibt die Zeile oben")
        XCTAssertEqual(Z2ProfileFlat.rows(all, cardShown: true, protection: true).first, .help)
        XCTAssertFalse(Z2ProfileFlat.rows(all, cardShown: true, protection: false).contains(.deleteAll), "abgesetzt unten")
        XCTAssertTrue(Z2ProfileFlat.showsDelete(all))
    }

    func testReferenceSavedOnRecalculate() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let source = try String(contentsOf: root.appendingPathComponent("Sources/Z2Recalculate.swift"), encoding: .utf8)
        XCTAssertTrue(source.contains("Z2TargetRange.referenceKgKey"))
    }
}
