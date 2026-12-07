import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0132 (Inventar Nr. 91, 94, 97, 101, 103–106): Profil und Einstellungen wie im Leitbild, nur Stufe 2.
final class Z2Gp0132ProfileTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suite: String!
    private let calendar = Calendar.current

    override func setUp() {
        super.setUp()
        suite = "gp0132.profile.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
        defaults.set(true, forKey: NewSurface.defaultsKey)
        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        defaults = nil
        super.tearDown()
    }

    private func plan(ed: String = "no", goal: String = "gain") -> GainPlan {
        let year = calendar.component(.year, from: .now) - 25
        return GainPlan.make(from: OnboardingAnswers(values: [
            "goal": goal, "sex": "male", "birthYear": String(year), "height": "180", "weight": "65", "target": "75",
            "edHistory": ed
        ]))
    }

    private func strings(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    // MARK: Nr. 91, 97: Gruppen

    func testHealthSitsInGoalsAndTrackingAndGroupTitlesFollowTheModel() throws {
        XCTAssertEqual(NewProfileRows.group(of: .health), .goals)
        XCTAssertEqual(NewProfileRows.group(of: .settings), .me)
        let de = try strings("de")
        let en = try strings("en")
        XCTAssertEqual(de["gp26.group.goals"], "Ziele und Tracking")
        XCTAssertEqual(de["gp26.group.help"], "Support und Rechtliches")
        XCTAssertEqual(en["gp26.group.goals"], "Goals and tracking")
        XCTAssertEqual(en["gp26.group.help"], "Support and legal")
    }

    // MARK: Nr. 97, 101, 103–106: Zusatzzeilen

    func testExtrasOnlyOnStage2() {
        defaults.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        for group in NewProfileRows.Group.allCases {
            XCTAssertTrue(Z2ProfileExtras.extras(in: group, gate: .normal, address: "a@b.de", defaults: defaults).isEmpty)
        }
        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        defaults.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertTrue(Z2ProfileExtras.extras(in: .goals, gate: .normal, defaults: defaults).isEmpty)
    }

    func testGoalsGroupHasWeightHistoryAndRingsButNoWeightInProtectionOrFewNumbers() {
        XCTAssertEqual(Z2ProfileExtras.extras(in: .goals, gate: .normal, defaults: defaults), [.weightHistory, .rings])
        XCTAssertEqual(Z2ProfileExtras.extras(in: .goals, gate: .protectionCase, defaults: defaults), [.rings])
        XCTAssertEqual(Z2ProfileExtras.extras(in: .goals, gate: .fewNumbersOnly, defaults: defaults), [.rings])
        XCTAssertTrue(Z2ProfileExtras.extras(in: .me, gate: .normal, defaults: defaults).isEmpty)
        XCTAssertTrue(Z2ProfileExtras.extras(in: .data, gate: .normal, defaults: defaults).isEmpty)
    }

    /// Ohne hinterlegte Adresse keine Mail-Zeilen (heute ist keine eingetragen); der Bericht steht immer da.
    func testSupportGroupMailRowsNeedAnAddress() {
        XCTAssertNil(HelpCenter.supportEmail, "Adresse nicht raten; erst eintragen, wenn es sie gibt")
        XCTAssertEqual(Z2ProfileExtras.extras(in: .help, gate: .normal, address: nil, defaults: defaults), [.report])
        XCTAssertEqual(Z2ProfileExtras.extras(in: .help, gate: .normal, address: "  ", defaults: defaults), [.report])
        XCTAssertEqual(Z2ProfileExtras.extras(in: .help, gate: .normal, address: "hilfe@beispiel.de", defaults: defaults),
                       [.featureRequest, .supportMail, .report])
        XCTAssertEqual(Z2ProfileExtras.extras(in: .help, gate: .protectionCase, address: "hilfe@beispiel.de", defaults: defaults),
                       [.featureRequest, .supportMail, .report])
    }

    func testExtraTextsExistInBothLanguagesAndSymbolsAreOutlines() throws {
        let de = try strings("de")
        let en = try strings("en")
        for extra in Z2ProfileExtras.Extra.allCases {
            for key in [extra.titleKey, extra.purposeKey] {
                XCTAssertFalse((de[key] ?? "").isEmpty, "de fehlt: \(key)")
                XCTAssertFalse((en[key] ?? "").isEmpty, "en fehlt: \(key)")
            }
            XCTAssertFalse(extra.symbol.hasSuffix(".fill"), extra.symbol)
        }
        XCTAssertTrue(Z2ProfileExtras.Extra.featureRequest.opensMail)
        XCTAssertTrue(Z2ProfileExtras.Extra.supportMail.opensMail)
        XCTAssertFalse(Z2ProfileExtras.Extra.report.opensMail)
    }

    // MARK: Nr. 105: Support-Mail

    func testSupportMailIsADraftWithSubjectAndVersionsOnly() throws {
        XCTAssertNil(SupportMail.mailURL(address: nil))
        XCTAssertNil(SupportMail.mailURL(address: "kein-at"))
        let url = try XCTUnwrap(SupportMail.mailURL(address: "hilfe@beispiel.de", appName: "GainPlate", version: "1.2", system: "17.5"))
        XCTAssertEqual(url.scheme, "mailto")
        let parts = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
        XCTAssertEqual(parts.path, "hilfe@beispiel.de")
        let items = Dictionary(uniqueKeysWithValues: (parts.queryItems ?? []).map { ($0.name, $0.value ?? "") })
        XCTAssertEqual(Set(items.keys), ["subject", "body"], "nur Betreff und Text, kein Anhang")
        XCTAssertTrue(items["subject"]?.contains("1.2") ?? false)
        let body = items["body"] ?? ""
        XCTAssertTrue(body.hasPrefix("\n"), "Platz zum Schreiben oben")
        XCTAssertTrue(body.contains("GainPlate 1.2") && body.contains("17.5"), body)
    }

    // MARK: Nr. 94: Übertrag

    func testRolloverCapIsTheOneConstantOf200() {
        XCTAssertEqual(Z2RolloverSetting.cap, 200)
        XCTAssertEqual(Z2RolloverSetting.cap, Rollover.cap)
        XCTAssertEqual(Rollover.applied(base: 2_000, extra: 999), 2_000 + Z2RolloverSetting.cap)
    }

    func testRolloverSwitchIsOffInProtectionAndOnlyOnStage2() {
        let normal = plan()
        XCTAssertTrue(Z2RolloverSetting.isShown(plan: normal, gate: .normal, defaults: defaults))
        XCTAssertTrue(Z2RolloverSetting.isEnabled(plan: normal))
        XCTAssertFalse(Z2RolloverSetting.isShown(plan: normal, gate: .protectionCase, defaults: defaults))
        XCTAssertFalse(Z2RolloverSetting.isShown(plan: plan(ed: "yes"), gate: .normal, defaults: defaults))
        XCTAssertFalse(Z2RolloverSetting.isEnabled(plan: plan(ed: "yes")))
        XCTAssertFalse(Z2RolloverSetting.isShown(plan: nil, gate: .normal, defaults: defaults))
        defaults.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2RolloverSetting.isShown(plan: normal, gate: .normal, defaults: defaults))
    }

    // MARK: Nr. 106: PDF-Bericht

    /// Fester Zeitpunkt am heutigen Tag, 20 Uhr: `day(0)` (12 Uhr) liegt so nie in der Zukunft,
    /// egal zu welcher Uhrzeit die CI läuft (Lauf um 00:02 UTC war rot).
    private var fixedNow: Date {
        calendar.date(byAdding: .hour, value: 20, to: calendar.startOfDay(for: Date()))!
    }

    private func day(_ offset: Int, now: Date) -> Date {
        calendar.date(byAdding: .hour, value: 12, to: calendar.date(byAdding: .day, value: -offset, to: calendar.startOfDay(for: now))!)!
    }

    func testPeriodDays() {
        let now = fixedNow
        XCTAssertEqual(SummaryReport.Period.week.days(earliest: nil, now: now), 7)
        XCTAssertEqual(SummaryReport.Period.month.days(earliest: nil, now: now), 30)
        XCTAssertEqual(SummaryReport.Period.all.days(earliest: nil, now: now), 1)
        XCTAssertEqual(SummaryReport.Period.all.days(earliest: day(9, now: now), now: now), 10)
        XCTAssertEqual(SummaryReport.Period.all.days(earliest: now.addingTimeInterval(-86_400 * 20_000), now: now),
                       SummaryReport.maxDays)
    }

    func testReportWithNumbersHasMealsWeightAndExercise() throws {
        let now = fixedNow
        let meals = [Meal(date: day(0, now: now), name: "a", kcal: 800, protein: 40, carbs: 90, fat: 20),
                     Meal(date: day(0, now: now), name: "b", kcal: 700, protein: 30, carbs: 80, fat: 25),
                     Meal(date: day(2, now: now), name: "c", kcal: 2_000, protein: 100),
                     Meal(date: day(40, now: now), name: "alt", kcal: 9_999, protein: 1)]
        let weights = [WeightEntry(date: day(6, now: now), kg: 64), WeightEntry(date: day(1, now: now), kg: 65)]
        let report = SummaryReport.make(meals: meals, weights: weights, exercises: [(date: day(1, now: now), minutes: 30)],
                                        plan: plan(), gate: .normal, period: .week, now: now)
        XCTAssertEqual(report.days, 7)
        XCTAssertEqual(report.dayRows.count, 2)
        XCTAssertEqual(report.entries, 3)
        XCTAssertEqual(report.dayRows.first?.entries, 2, "neueste zuerst")
        XCTAssertEqual(report.dayRows.first?.kcal ?? 0, 1_500, accuracy: 0.1)
        XCTAssertEqual(try XCTUnwrap(report.average).kcal, 1_750, accuracy: 0.1)
        XCTAssertNotNil(report.averageTarget)
        XCTAssertEqual(report.weighIns, 2)
        XCTAssertEqual(report.exerciseCount, 1)
        XCTAssertFalse(report.pdf().isEmpty)
        XCTAssertTrue(report.lines.contains { $0.text.contains("1500") })
    }

    /// Schutzfall: keine Kalorien, keine Zielwerte, kein Gewicht, keine Bewegung; nur, an welchen Tagen etwas eingetragen ist.
    func testReportInProtectionHasNoTargetsNoWeightNoNumbers() {
        let now = fixedNow
        let meals = [Meal(date: day(0, now: now), name: "a", kcal: 800, protein: 40)]
        let weights = [WeightEntry(date: day(1, now: now), kg: 50)]
        let report = SummaryReport.make(meals: meals, weights: weights, exercises: [(date: day(1, now: now), minutes: 30)],
                                        plan: plan(ed: "yes"), gate: .protectionCase, period: .month, now: now)
        XCTAssertFalse(report.showsNumbers)
        XCTAssertFalse(report.showsWeight)
        XCTAssertFalse(report.showsExercise)
        XCTAssertNil(report.average)
        XCTAssertNil(report.averageTarget)
        XCTAssertNil(report.lastKg)
        XCTAssertNil(report.dayRows.first?.kcal)
        let text = report.lines.map(\.text).joined(separator: "\n")
        XCTAssertFalse(text.contains("800"), text)
        XCTAssertFalse(text.contains("50"), text)
        XCTAssertFalse(report.lines.contains { $0.heading && $0.text == T("gp132.report.weight") }, text)
        XCTAssertFalse(report.lines.contains { $0.heading && $0.text == T("gp132.report.exercise") }, text)
        XCTAssertTrue(text.contains(T("gp132.report.noNumbers")), text)
    }

    func testRecipientIsOnlyAPlausibleAddress() {
        XCTAssertNil(SummaryReport.recipient(""))
        XCTAssertNil(SummaryReport.recipient("arzt"))
        XCTAssertNil(SummaryReport.recipient("a b@c.de"))
        XCTAssertEqual(SummaryReport.recipient(" praxis@beispiel.de "), "praxis@beispiel.de")
    }
}
