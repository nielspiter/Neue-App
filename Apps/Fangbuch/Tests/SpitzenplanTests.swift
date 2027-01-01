import XCTest
import SwiftData
import UIKit
import PhotoCore
@testable import Fangbuch

/// Spitzenplan vom 30.12.2026 (`SOLL.md`): Angefangene Eingaben gehen nie still verloren, Fehler werden gemeldet.
@MainActor
final class SpitzenplanTests: XCTestCase {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return calendar
    }()

    private func date(_ day: Int, _ month: Int) throws -> Date {
        try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 12)))
    }

    private func memory() throws -> ModelContainer {
        try ModelContainer(for: Catch.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func pike() throws -> Catch {
        ManualEntryView.makeCatch(species: .pike, region: .by, lengthCm: 60, bait: .worm, rig: "", water: "", note: "", released: true,
                                  photo: nil, date: try date(1, 7))
    }

    // MARK: Kein Fisch erkannt

    /// Beispielfoto vom Gewässer: Die Seite „Kein Fisch erkannt“ erscheint, der Versuch zählt nicht, die übrigen Beispiele bleiben Fische.
    func testPhotoWithoutFish() throws {
        for photo in ["demo-see.jpg", "demo-teich", "demo-fluss.jpg"] {
            let data = try XCTUnwrap(AppRecipe.demoResult(photo: photo))
            let result = try JSONDecoder().decode(CatchAnalysis.self, from: data).cleaned
            XCTAssertFalse(result.isUsable, photo)
            XCTAssertEqual(result.lengthInfo, .unknown, photo)
            XCTAssertTrue(result.tip.isEmpty, photo)
        }
        for fish in DemoPhoto.fishes { XCTAssertFalse(DemoPhoto.showsNoFish(fish.name), fish.name) }
    }

    /// Von dort geht es mit demselben Foto, seiner Zeit und den eigenen Worten von Hand weiter, ohne vorgewählte Art.
    func testManualEntryKeepsTheUnrecognisedPhoto() throws {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 30)).image { $0.fill(CGRect(x: 0, y: 0, width: 40, height: 30)) }
        let taken = try date(13, 6)
        let start = ManualStart(image: image, note: "am Steg", origin: .camera, now: taken.addingTimeInterval(120), shot: .at(taken))
        XCTAssertNotNil(start.photo)
        XCTAssertEqual(start.date, taken)
        XCTAssertEqual(start.note, "am Steg")
        XCTAssertFalse(start.asksWhen)
        XCTAssertFalse(ManualEntryView.canSave(nil, photoLoading: false, asksWhen: start.asksWhen))
    }

    // MARK: Eigene Regel

    func testClubDraftAsksOnlyForRealChanges() throws {
        let start = ClubDraft()
        var draft = start
        XCTAssertFalse(draft.differs(from: start))
        draft.hasMin = true
        XCTAssertTrue(draft.differs(from: start))
        draft.hasMin = false
        draft.minSize = 45
        XCTAssertFalse(draft.differs(from: start), "ein- und wieder ausgeschaltet ist keine Änderung")
        draft.hasSeason = true
        XCTAssertTrue(draft.differs(from: start))
    }

    func testClubDraftKeepsTheStoredRule() throws {
        let rule = ClubRule(minSizeCm: 60, fromDay: 1, fromMonth: 2, toDay: 30, toMonth: 4)
        var draft = ClubDraft(rule: rule, now: try date(13, 6), calendar: calendar)
        XCTAssertEqual(draft.rule(calendar: calendar), rule)
        let start = draft
        draft.minSize = 65
        XCTAssertTrue(draft.differs(from: start))
        draft.minSize = 60
        XCTAssertFalse(draft.differs(from: start))
    }

    /// Der 29. Februar bleibt auch in einem Jahr ohne Schalttag stehen.
    func testClubDraftKeepsTheLeapDay() throws {
        let rule = ClubRule(minSizeCm: 60, fromDay: 1, fromMonth: 1, toDay: 29, toMonth: 2)
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 6, day: 13, hour: 12)))
        XCTAssertEqual(ClubDraft(rule: rule, now: now, calendar: calendar).rule(calendar: calendar), rule)
    }

    /// Unlesbare Regeln werden beim nächsten Sichern nicht überschrieben, eine Kopie bleibt liegen.
    func testDamagedClubRulesAreKept() {
        XCTAssertFalse(ClubRules.isDamaged(nil))
        XCTAssertFalse(ClubRules.isDamaged(""))
        XCTAssertFalse(ClubRules.isDamaged("{}"))
        XCTAssertTrue(ClubRules.isDamaged("{kaputt"))
        let defaults = UserDefaults.standard
        let before = defaults.string(forKey: ClubRules.storageKey)
        let copyBefore = defaults.string(forKey: ClubRules.damagedKey)
        defer {
            defaults.set(before, forKey: ClubRules.storageKey)
            defaults.set(copyBefore, forKey: ClubRules.damagedKey)
        }
        defaults.set("{kaputt", forKey: ClubRules.storageKey)
        ClubRules.set(ClubRule(minSizeCm: 60), for: .pike)
        XCTAssertEqual(defaults.string(forKey: ClubRules.damagedKey), "{kaputt")
        XCTAssertEqual(ClubRules.rule(for: .pike)?.minSize, 60)
        XCTAssertTrue(LocalData.keys.contains(ClubRules.damagedKey), "„Alle Daten löschen“ nimmt auch die Kopie mit")
    }

    // MARK: Fangkarte und Nachmessen

    func testResultCardKnowsOwnInput() {
        func has(_ species: Bool = false, _ length: Double = 0, _ chose: Bool = false, _ texts: [String] = []) -> Bool {
            CatchResultView.hasInput(species: species, lengthCm: length, chose: chose, texts: texts)
        }
        XCTAssertFalse(has(), "nur nachgesehen: schließt ohne Frage")
        XCTAssertFalse(has(false, 0, false, ["", " \n"]))
        XCTAssertTrue(has(true))
        XCTAssertTrue(has(false, 52))
        XCTAssertTrue(has(false, 0, true))
        XCTAssertTrue(has(false, 0, false, ["am Steg"]))
    }

    /// Eine eingetippte, nicht bestätigte Zahl steht beim nächsten Öffnen wieder da, ist aber keine Messung.
    func testOpenLengthComesBackButIsNoMeasurement() {
        let measure = MeasureDraft()
        XCTAssertEqual(CatchResultView.measureStart(measure, open: 52), 52)
        XCTAssertFalse(measure.isMeasured)
        XCTAssertEqual(CatchResultView.measureStart(MeasureDraft(isOn: true, typed: 50), open: 52), 52)
        XCTAssertEqual(CatchResultView.measureStart(MeasureDraft(isOn: true, typed: 50)), 50)
    }

    func testOpenLengthsAreKeptPerCatch() throws {
        let phone = try memory()
        let first = try pike(), second = try pike()
        try CatchStore.add(first, to: phone.mainContext)
        try CatchStore.add(second, to: phone.mainContext)
        OpenLengths.keep(63.5, for: first.persistentModelID)
        XCTAssertEqual(OpenLengths.value(for: first.persistentModelID), 63.5)
        XCTAssertEqual(OpenLengths.value(for: second.persistentModelID), 0)
        XCTAssertEqual(first.lengthCm, 60, "nie von allein ein Messwert")
        OpenLengths.keep(0, for: first.persistentModelID)
        XCTAssertEqual(OpenLengths.value(for: first.persistentModelID), 0)
    }

    // MARK: Speichern

    func testFailedChangeIsReported() throws {
        struct Full: Error {}
        let name = "spitzenplan.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let phone = try memory()
        let item = try pike()
        try CatchStore.add(item, to: phone.mainContext)
        item.note = "am Steg"
        CatchStore.keepChanges(in: phone.mainContext, defaults: defaults) { _ in throw Full() }
        XCTAssertTrue(defaults.bool(forKey: LocalData.saveFailedKey))
        XCTAssertEqual(item.note, "am Steg", "die Angabe bleibt stehen")
        defaults.removeObject(forKey: LocalData.saveFailedKey)
        CatchStore.keepChanges(in: phone.mainContext, defaults: defaults)
        XCTAssertFalse(defaults.bool(forKey: LocalData.saveFailedKey))
    }

    /// Löschen misslingt, während an einem Fang noch Getipptes aussteht: Beides bleibt stehen.
    func testFailedDeleteKeepsTypedText() throws {
        struct Full: Error {}
        let phone = try memory()
        let item = try pike()
        try CatchStore.add(item, to: phone.mainContext)
        item.note = "am Steg"
        XCTAssertThrowsError(try CatchStore.delete([item], from: phone.mainContext) { _ in throw Full() })
        XCTAssertEqual(try phone.mainContext.fetch(FetchDescriptor<Catch>()).map(\.note), ["am Steg"])
        // Erst beim Löschen selbst scheitert es: Das Getippte ist da schon gesichert.
        var calls = 0
        XCTAssertThrowsError(try CatchStore.delete([item], from: phone.mainContext) { context in
            calls += 1
            if calls > 1 { throw Full() }
            try context.save()
        })
        XCTAssertEqual(try phone.mainContext.fetch(FetchDescriptor<Catch>()).map(\.note), ["am Steg"])
    }

    /// Der eine Moment der App dauert höchstens eine Sekunde.
    func testRecordMomentIsShort() {
        XCTAssertLessThanOrEqual(TapeMath.duration + 0.04, 1)
    }
}
