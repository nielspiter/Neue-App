import XCTest
@testable import GainPlate

/// GP-0352 (Bündel 11), Punkt 1: eine Auswahl „Profil“ in der Vorschau mit klar benannten Reihenfolgen.
/// Jede Fassung hat genau dieselben Zeilen, nur anders sortiert; „Alle Daten löschen“ steht immer ganz unten.
final class Z2Gp0352ProfileOrderTests: XCTestCase {
    private let all: [NewProfileRows.Row] = NewProfileRows.Row.allCases
    private var expected: Set<NewProfileRows.Row> { Set(all).subtracting([.deleteAll]) }

    private func source(_ path: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)
    }

    func testEveryVariantHasTheSameRowsOnlyReordered() {
        for variant in Z2PreviewFlags.ProfileVariant.allCases {
            for protection in [false, true] {
                let rows = Z2ProfileFlat.rows(all, cardShown: false, protection: protection, variant: variant)
                XCTAssertEqual(rows.count, expected.count, "\(variant) doppelt oder fehlt")
                XCTAssertEqual(Set(rows), expected, "\(variant)")
                XCTAssertFalse(rows.contains(.deleteAll), "\(variant): Löschen steht abgesetzt ganz unten")
                XCTAssertTrue(rows.contains(.subscription), "\(variant): Abo erreichbar")
                XCTAssertTrue(rows.contains(.legal), "\(variant): Datenschutz und Rechtliches erreichbar")
                if protection { XCTAssertEqual(rows.first, .help, "\(variant): Schutzfall, Hilfe vorn") }
            }
            XCTAssertTrue(Z2ProfileFlat.showsDelete(all))
        }
    }

    func testCardReplacesGoalOnlyWhereItSaysSo() {
        for variant in Z2PreviewFlags.ProfileVariant.allCases {
            let rows = Z2ProfileFlat.rows(all, cardShown: true, protection: false, variant: variant)
            let missing = expected.subtracting(rows)
            XCTAssertTrue(missing.isEmpty || missing == [.goals], "\(variant): höchstens „Ziel“ steckt in der Plan-Karte")
        }
    }

    func testThreeClearlyDifferentOrders() {
        let plan = Z2ProfileFlat.rows(all, cardShown: false, protection: false, variant: .rank1)
        let me = Z2ProfileFlat.rows(all, cardShown: false, protection: false, variant: .me)
        let everyday = Z2ProfileFlat.rows(all, cardShown: false, protection: false, variant: .everyday)
        XCTAssertEqual(plan.first, .goals, "Plan zuerst")
        XCTAssertEqual(Array(me.prefix(2)), [.angaben, .goals], "Ich zuerst: Angaben, dann Plan")
        XCTAssertEqual(Array(everyday.prefix(3)), [.settings, .reminders, .health], "Alltag zuerst")
        XCTAssertEqual(everyday[3], .goals, "danach der Plan")
        XCTAssertNotEqual(plan, me)
        XCTAssertNotEqual(me, everyday)
        XCTAssertEqual(Z2ProfileFlat.planCardIndex(in: me), 1, "Plan-Karte nach den Angaben")
        XCTAssertEqual(Z2ProfileFlat.planCardIndex(in: everyday), 3, "Plan-Karte nach dem Alltag")
        XCTAssertEqual(Z2ProfileFlat.previewTitleKey(variant: .me, before: .angaben, in: me), "gp323.section.about")
        XCTAssertEqual(Z2ProfileFlat.previewTitleKey(variant: .everyday, before: .settings, in: everyday),
                       "gp352.section.everyday")
        XCTAssertNil(Z2ProfileFlat.previewTitleKey(variant: .everyday, before: .reminders, in: everyday))
    }

    func testNamesAreUnderstandableAndOldValuesStillRead() {
        for variant in Z2PreviewFlags.ProfileVariant.allCases {
            let text = T(variant.titleKey)
            XCTAssertNotEqual(text, variant.titleKey)
            XCTAssertFalse(text.lowercased().contains("platz") || text.lowercased().contains("rank"), text)
        }
        XCTAssertEqual(Z2PreviewFlags.ProfileVariant.stored("rank2"), .rank1)
        XCTAssertEqual(Z2PreviewFlags.ProfileVariant.stored("rank3"), .rank1)
        XCTAssertEqual(Z2PreviewFlags.ProfileVariant.stored("rank5"), .rank1)
        XCTAssertEqual(Z2PreviewFlags.ProfileVariant.stored("everyday"), .everyday)
        XCTAssertNil(Z2PreviewFlags.ProfileVariant.stored("x"))
    }

    func testFactoryUnchangedAndDeleteRenderedLast() throws {
        let suite = "gp352-\(UUID().uuidString)"
        let d = UserDefaults(suiteName: suite)!
        d.removePersistentDomain(forName: suite)
        XCTAssertEqual(Z2PreviewFlags.profileVariant(defaults: d), .standard, "ab Werk Bisher")
        XCTAssertFalse(Z2ProfileFlat.isOn(defaults: d))
        let profile = try source("Sources/Views/NewProfileView.swift")
        let loop = try XCTUnwrap(profile.range(of: "ForEach(Array(flatRows.enumerated()), id: \\.element)"))
        let delete = try XCTUnwrap(profile.range(of: "rowCard(.deleteAll)"))
        XCTAssertLessThan(loop.lowerBound, delete.lowerBound, "Löschen nach allen Zeilen")
    }
}
