import XCTest
import SwiftData
import PhotoCore
@testable import GainPlate

/// GP-0083 (D253): Gewicht eintragen in Stufe 2: Vorbelegung, Schritte (±0,1, eine Nachkommastelle, Grenzen), Rückgängig.
@MainActor
final class Z2Gp0083WeightEntryTests: XCTestCase {
    private var containers: [ModelContainer] = []

    private func context() throws -> ModelContext {
        let schema = Schema(GainPlateStore.modelTypes)
        let made = try ModelContainer(for: schema, configurations: [ModelConfiguration(UUID().uuidString, isStoredInMemoryOnly: true)])
        containers.append(made)
        return made.mainContext
    }

    private func defaults(stage2: Bool?) -> UserDefaults {
        let d = UserDefaults(suiteName: "z2gp0083-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        if let stage2 { d.set(stage2, forKey: SurfaceStyle.stage2DefaultsKey) }
        return d
    }

    // MARK: Schalter

    func testOnlyStage2AndNewSurface() {
        XCTAssertFalse(Z2WeightEntry.isOn(defaults: defaults(stage2: false), fallback: true), "Stufe 1: nie")
        XCTAssertTrue(Z2WeightEntry.isOn(defaults: defaults(stage2: true), fallback: false))
        XCTAssertTrue(Z2WeightEntry.isOn(defaults: defaults(stage2: nil), fallback: true), "Ab Werk gilt der Ab-Werk-Wert")
        XCTAssertFalse(Z2WeightEntry.isOn(defaults: defaults(stage2: nil), fallback: false))
        let old = UserDefaults(suiteName: "z2gp0083-" + UUID().uuidString)!
        old.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        old.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2WeightEntry.isOn(defaults: old, fallback: true), "alte Oberfläche: nie")
    }

    // MARK: Vorbelegung

    func testPrefillUsesLastValueRoundedToOneDecimal() {
        XCTAssertEqual(Z2WeightEntry.startKg(last: 72.4, .kg), 72.4, accuracy: 0.0001)
        XCTAssertEqual(Z2WeightEntry.startKg(last: 72.46, .kg), 72.5, accuracy: 0.0001, "nicht mehr auf 0,5 gerundet")
        XCTAssertEqual(Z2WeightEntry.startKg(last: 72.44, .kg), 72.4, accuracy: 0.0001)
    }

    func testPrefillWithoutLastValueIsSensibleStart() {
        XCTAssertEqual(Z2WeightEntry.startKg(last: nil, .kg), 70, accuracy: 0.0001)
        XCTAssertEqual(Z2WeightEntry.startKg(last: 0, .kg), 70, accuracy: 0.0001)
        XCTAssertEqual(Z2WeightEntry.startKg(last: .nan, .kg), 70, accuracy: 0.0001)
        XCTAssertEqual(Z2WeightEntry.startKg(last: -5, .kg), 70, accuracy: 0.0001)
        XCTAssertTrue(Z2WeightEntry.kgRange.contains(Z2WeightEntry.startKg(last: nil, .lb)))
    }

    func testPrefillIsClampedToRange() {
        XCTAssertEqual(Z2WeightEntry.startKg(last: 500, .kg), 200, accuracy: 0.0001)
        XCTAssertEqual(Z2WeightEntry.startKg(last: 3, .kg), 35, accuracy: 0.0001)
    }

    func testPrefillInPoundsIsRoundedInPounds() {
        let kg = Z2WeightEntry.startKg(last: 72.4, .lb)
        let shown = Units.displayMass(kg, .lb)
        XCTAssertEqual(shown, (shown * 10).rounded() / 10, accuracy: 0.000_001, "angezeigter Wert hat eine Nachkommastelle")
        XCTAssertEqual(Z2WeightEntry.fieldText(kg: kg, .lb, locale: Locale(identifier: "en_US")), "159.6")
    }

    // MARK: Schritte

    func testStepIsOneTenthInKg() {
        XCTAssertEqual(Z2WeightEntry.stepped(kg: 72.4, direction: 1, .kg), 72.5, accuracy: 0.0001)
        XCTAssertEqual(Z2WeightEntry.stepped(kg: 72.4, direction: -1, .kg), 72.3, accuracy: 0.0001)
    }

    func testStepsDoNotDriftOverManyTaps() {
        var kg = 70.0
        for _ in 0..<100 { kg = Z2WeightEntry.stepped(kg: kg, direction: 1, .kg) }
        XCTAssertEqual(kg, 80.0, accuracy: 0.0001)
        for _ in 0..<30 { kg = Z2WeightEntry.stepped(kg: kg, direction: -1, .kg) }
        XCTAssertEqual(kg, 77.0, accuracy: 0.0001)
        XCTAssertEqual(Z2WeightEntry.fieldText(kg: kg, .kg, locale: Locale(identifier: "en_US")), "77")
    }

    func testStepIsOneTenthInPounds() {
        var kg = Z2WeightEntry.startKg(last: 72.4, .lb)
        let before = Units.displayMass(kg, .lb)
        kg = Z2WeightEntry.stepped(kg: kg, direction: 1, .lb)
        XCTAssertEqual(Units.displayMass(kg, .lb) - before, 0.1, accuracy: 0.000_001)
        kg = Z2WeightEntry.stepped(kg: kg, direction: -1, .lb)
        XCTAssertEqual(Units.displayMass(kg, .lb), before, accuracy: 0.000_001)
    }

    func testStepStaysOnOneDecimalForOddStart() {
        let kg = Z2WeightEntry.stepped(kg: 72.43, direction: 1, .kg)
        XCTAssertEqual(kg, 72.5, accuracy: 0.0001)
    }

    func testLimits() {
        XCTAssertEqual(Z2WeightEntry.stepped(kg: 200, direction: 1, .kg), 200, accuracy: 0.0001)
        XCTAssertEqual(Z2WeightEntry.stepped(kg: 35, direction: -1, .kg), 35, accuracy: 0.0001)
        XCTAssertFalse(Z2WeightEntry.canStep(kg: 200, direction: 1, .kg))
        XCTAssertTrue(Z2WeightEntry.canStep(kg: 200, direction: -1, .kg))
        XCTAssertFalse(Z2WeightEntry.canStep(kg: 35, direction: -1, .kg))
        XCTAssertTrue(Z2WeightEntry.canStep(kg: 35, direction: 1, .kg))
        XCTAssertFalse(Z2WeightEntry.canStep(kg: Units.kg(fromDisplay: Z2WeightEntry.displayRange(.lb).upperBound, .lb), direction: 1, .lb))
    }

    func testStoredValueHasOneDecimalInKg() {
        XCTAssertEqual(Z2WeightEntry.storedKg(kg: 72.46, .kg), 72.5, accuracy: 0.0001)
        XCTAssertEqual(Z2WeightEntry.step, 0.1)
    }

    // MARK: Rückgängig (eine Leiste)

    private func weights(_ ctx: ModelContext) throws -> [WeightEntry] { try ctx.fetch(FetchDescriptor<WeightEntry>()) }

    func testNewWeighingCanBeUndoneViaBar() throws {
        let ctx = try context()
        let bar = UndoBar()
        let d = defaults(stage2: true)
        let entry = Z2WeightEntry.saveNew(date: Date(), kg: 72.5, in: ctx, defaults: d, fallback: false, bar: bar)
        XCTAssertEqual(try weights(ctx).count, 1)
        XCTAssertEqual(entry.kg, 72.5, accuracy: 0.0001)
        XCTAssertEqual(bar.pending?.kind, .added)
        bar.undo(in: ctx)
        XCTAssertTrue(try weights(ctx).isEmpty, "Rückgängig nimmt die neue Wiegung zurück")
        XCTAssertNil(bar.pending)
    }

    func testStage1ShowsNoBarButStillSaves() throws {
        let ctx = try context()
        let bar = UndoBar()
        Z2WeightEntry.saveNew(date: Date(), kg: 72.5, in: ctx, defaults: defaults(stage2: false), fallback: true, bar: bar)
        XCTAssertEqual(try weights(ctx).count, 1)
        XCTAssertNil(bar.pending, "Stufe 1: keine Leiste")
    }

    func testChangeCanBeUndoneViaBar() throws {
        let ctx = try context()
        let bar = UndoBar()
        let d = defaults(stage2: true)
        let day = Date(timeIntervalSince1970: 1_800_000_000)
        let entry = Z2WeightEntry.saveNew(date: day, kg: 72.5, in: ctx, defaults: defaults(stage2: false), fallback: false, bar: bar)
        Z2WeightEntry.saveChange(entry, date: day.addingTimeInterval(-86_400), kg: 73.0, in: ctx, defaults: d, fallback: false, bar: bar)
        XCTAssertEqual(entry.kg, 73.0, accuracy: 0.0001)
        XCTAssertEqual(bar.pending?.kind, .changed)
        bar.undo(in: ctx)
        XCTAssertEqual(entry.kg, 72.5, accuracy: 0.0001)
        XCTAssertEqual(entry.date, day)
        XCTAssertEqual(try weights(ctx).count, 1)
    }

    // MARK: Texte

    func testNewKeysExistInGermanAndEnglish() throws {
        let bundle = Bundle(for: PlanStore.self)
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
            let table = try XCTUnwrap(Bundle(path: path), lang)
            for key in ["z2.weight.saved", "z2.weight.changed", "z2.weight.field.a11y", "z2.weight.less", "z2.weight.more"] {
                let value = table.localizedString(forKey: key, value: "__fehlt__", table: nil)
                XCTAssertNotEqual(value, "__fehlt__", "\(key) fehlt in \(lang)")
            }
        }
    }
}
