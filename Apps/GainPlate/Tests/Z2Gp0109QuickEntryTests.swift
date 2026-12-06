import XCTest
@testable import GainPlate

/// GP-0109 (D279): Schnell-Eintrag von Hand, Stufe 2. Geprüft wird die Logik außerhalb der Ansicht: Eingabe-Prüfung,
/// leere und ungültige Werte, der gemeinsame Speicherweg mit Stufe 1 und die Zuordnung zur Mahlzeit.
final class Z2Gp0109QuickEntryTests: XCTestCase {
    private func suite() -> UserDefaults {
        let name = "z2gp0109.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name) ?? .standard
        d.removePersistentDomain(forName: name)
        return d
    }

    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        return c
    }

    private func check(_ kcal: String, p: String = "", f: String = "", c: String = "", a: String = "", alcohol: Bool = false,
                       energy: Units.Energy = .kcal) -> Z2QuickEntry.Check {
        Z2QuickEntry.check(kcal: kcal, protein: p, fat: f, carbs: c, alcohol: a, tracksAlcohol: alcohol, energy: energy)
    }

    // MARK: Schalter

    func testOnlyStage2WithNewSurface() {
        let d = suite()
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2QuickEntry.isOn(defaults: d, fallback: true), "Stufe 1: bleibt der alte Weg")
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2QuickEntry.isOn(defaults: d, fallback: false), "Stufe 2 an")
        let empty = suite()
        empty.set(true, forKey: NewSurface.defaultsKey)
        XCTAssertEqual(Z2QuickEntry.isOn(defaults: empty, fallback: true), SurfaceStyle.isStage2(defaults: empty, fallback: true))
    }

    // MARK: Zahlen lesen

    func testParseAcceptsCommaAndPoint() {
        XCTAssertEqual(Z2QuickEntry.parse("12,5"), .value(12.5))
        XCTAssertEqual(Z2QuickEntry.parse(" 12.5 "), .value(12.5))
        XCTAssertEqual(Z2QuickEntry.parse("0"), .value(0))
        XCTAssertEqual(Z2QuickEntry.parse(""), .empty)
        XCTAssertEqual(Z2QuickEntry.parse("   "), .empty)
    }

    func testParseRejectsInvalid() {
        for bad in ["abc", "-5", "1,2,3", "1.2.3", "1e5", "∞", "5 g", "--"] {
            XCTAssertEqual(Z2QuickEntry.parse(bad), .invalid, bad)
        }
    }

    // MARK: Eingabe-Prüfung

    func testEmptyKcalOnlyBlocksWithoutMessage() {
        XCTAssertEqual(check(""), .needsKcal)
        XCTAssertNil(Z2QuickEntry.messageKey(.needsKcal))
        XCTAssertFalse(Z2QuickEntry.canSave(kcal: "", protein: "20", fat: "", carbs: ""))
    }

    func testZeroAndInvalidKcal() {
        XCTAssertEqual(check("0"), .invalidKcal)
        XCTAssertEqual(check("abc"), .invalidKcal)
        XCTAssertEqual(check("-3"), .invalidKcal)
        XCTAssertNotNil(Z2QuickEntry.messageKey(.invalidKcal))
    }

    func testMacrosAreOptionalButMustBeNumbers() {
        XCTAssertEqual(check("450"), .ok)
        XCTAssertEqual(check("450", p: "30,5", f: "10", c: ""), .ok)
        XCTAssertEqual(check("450", p: "x"), .invalidMacro)
        XCTAssertEqual(check("", p: "x"), .invalidMacro)
        XCTAssertNotNil(Z2QuickEntry.messageKey(.invalidMacro))
    }

    func testAlcoholOnlyCheckedWhenFieldIsOn() {
        XCTAssertEqual(check("450", a: "zz", alcohol: false), .ok)
        XCTAssertEqual(check("450", a: "zz", alcohol: true), .invalidMacro)
        XCTAssertEqual(check("450", a: "12", alcohol: true), .ok)
    }

    func testLimitsAgainstTypos() {
        XCTAssertEqual(check("10000"), .ok)
        XCTAssertEqual(check("10001"), .tooLarge)
        XCTAssertEqual(check("450", p: "1000"), .ok)
        XCTAssertEqual(check("450", c: "1001"), .tooLarge)
        // kJ: die Grenze gilt für die gespeicherten kcal.
        XCTAssertEqual(check("41000", energy: .kJ), .ok)
        XCTAssertEqual(check("45000", energy: .kJ), .tooLarge)
        XCTAssertNotNil(Z2QuickEntry.messageKey(.tooLarge))
    }

    // MARK: Gemeinsamer Speicherweg

    func testMealMatchesStage1Construction() {
        let day = Date(timeIntervalSince1970: 1_800_000_000)
        let m = Z2QuickEntry.meal(date: day, name: "  Riegel ", kcalShown: 250.4, protein: 12, carbs: 30, fat: 8, alcohol: nil,
                                  tracksAlcohol: false, defaultName: "Snack", energy: .kcal)
        XCTAssertEqual(m.name, "Riegel")
        XCTAssertEqual(m.kcal, 250)
        XCTAssertEqual(m.protein, 12)
        XCTAssertEqual(m.carbs, 30)
        XCTAssertEqual(m.fat, 8)
        XCTAssertEqual(m.origin, .own)
        XCTAssertEqual(m.date, day)
        XCTAssertTrue((m.micros ?? [:]).isEmpty)
    }

    func testEmptyNameGetsDefaultAndEmptyMacrosAreZero() {
        let m = Z2QuickEntry.meal(date: .now, name: "   ", kcal: "300", protein: "", fat: "", carbs: "", alcohol: "",
                                  tracksAlcohol: false, defaultName: "Snack")
        XCTAssertEqual(m.name, "Snack")
        XCTAssertEqual(m.kcal, 300)
        XCTAssertEqual(m.protein, 0)
    }

    func testKilojouleInputIsStoredAsKcal() {
        let m = Z2QuickEntry.meal(date: .now, name: "", kcal: "1000", protein: "", fat: "", carbs: "", alcohol: "",
                                  tracksAlcohol: false, defaultName: "Snack", energy: .kJ)
        XCTAssertEqual(m.kcal, Units.kcal(fromDisplay: 1000, .kJ).rounded())
    }

    func testAlcoholOnlyStoredWhenOnAndFilled() {
        let on = Z2QuickEntry.meal(date: .now, name: "", kcal: "300", protein: "", fat: "", carbs: "", alcohol: "14",
                                   tracksAlcohol: true, defaultName: "Snack")
        XCTAssertEqual(on.micros?[NutrientCatalog.alcohol.key], 14)
        let empty = Z2QuickEntry.meal(date: .now, name: "", kcal: "300", protein: "", fat: "", carbs: "", alcohol: "",
                                      tracksAlcohol: true, defaultName: "Snack")
        XCTAssertNil(empty.micros?[NutrientCatalog.alcohol.key], "leer = nicht bekannt, nie 0")
        let off = Z2QuickEntry.meal(date: .now, name: "", kcal: "300", protein: "", fat: "", carbs: "", alcohol: "14",
                                    tracksAlcohol: false, defaultName: "Snack")
        XCTAssertNil(off.micros?[NutrientCatalog.alcohol.key])
    }

    // MARK: Mahlzeit

    func testChipsFollowStandardSlotsInOrder() {
        let chips = Z2QuickEntry.chips(slots: MealSlots.standard, selectedID: "lunch")
        XCTAssertEqual(chips.map(\.id), ["breakfast", "lunch", "afternoon", "dinner", "late"])
        XCTAssertEqual(chips.filter(\.selected).map(\.id), ["lunch"])
        XCTAssertTrue(chips.allSatisfy { !$0.title.isEmpty })
    }

    func testChipsUseOwnSlotsAndFallBackWhenEmpty() {
        let own = [MealSlotDef(id: "late", name: "Nachtschicht", startHour: 22), MealSlotDef(id: "breakfast", name: "", startHour: 6)]
        let chips = Z2QuickEntry.chips(slots: own, selectedID: "late")
        XCTAssertEqual(chips.map(\.id), ["breakfast", "late"])
        XCTAssertEqual(chips.last?.title, "Nachtschicht")
        XCTAssertEqual(Z2QuickEntry.chips(slots: [], selectedID: "x").count, MealSlots.standard.count)
        XCTAssertTrue(Z2QuickEntry.chips(slots: [], selectedID: "x").allSatisfy { !$0.selected })
    }

    func testChoosingAChipSetsTheDraftSlot() {
        let slots = MealSlots.standard
        let now = calendar.date(from: DateComponents(year: 2026, month: 12, day: 3, hour: 9)) ?? .now
        let draft = BookingDraft(day: now, slotID: "breakfast", now: now, slots: slots, calendar: calendar)
        XCTAssertEqual(draft.slotID, "breakfast")
        XCTAssertTrue(Z2QuickEntry.choose("dinner", in: draft, slots: slots))
        XCTAssertEqual(draft.slotID, "dinner")
        XCTAssertEqual(Z2QuickEntry.chips(slots: slots, selectedID: draft.slotID).filter(\.selected).map(\.id), ["dinner"])
        XCTAssertFalse(Z2QuickEntry.choose("dinner", in: draft, slots: slots), "gleicher Chip: keine Änderung")
        XCTAssertFalse(Z2QuickEntry.choose("gibtEsNicht", in: draft, slots: slots))
        XCTAssertEqual(draft.slotID, "dinner")
    }

    func testFixedDraftKeepsItsSlot() {
        let slots = MealSlots.standard
        let draft = BookingDraft(slotID: "lunch", mode: .pick, slots: slots)
        XCTAssertFalse(Z2QuickEntry.choose("dinner", in: draft, slots: slots), "Planung: Platz ist fest")
        XCTAssertEqual(draft.slotID, "lunch")
    }
}
