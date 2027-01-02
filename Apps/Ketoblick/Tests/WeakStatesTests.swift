import XCTest
import PhotoCore
@testable import Ketoblick

/// Neue Gestaltung: Etikett nicht lesbar und erster Tag.
final class WeakStatesTests: XCTestCase {
    private func plan(_ extra: [String: String] = [:]) -> KetoPlan {
        let base = ["goal": "lose", "style": "strict", "sex": "female", "birthYear": "1985", "height": "168", "weight": "80",
                    "activity": "medium", "sglt2": "no", "insulin": "no", "pressure": "no", "kidney": "no", "pregnant": "no", "edHistory": "no"]
        return KetoPlan.make(from: OnboardingAnswers(values: base.merging(extra) { $1 }))
    }

    /// Ein unlesbarer Plan wird beim Öffnen nicht gelöscht.
    @MainActor
    func testUnreadablePlanIsNotErased() {
        let defaults = UserDefaults.standard, before = defaults.data(forKey: "keto.plan")
        defer { defaults.set(before, forKey: "keto.plan") }
        let broken = Data("kaputt".utf8)
        defaults.set(broken, forKey: "keto.plan")
        XCTAssertNil(PlanStore().plan)
        XCTAssertEqual(defaults.data(forKey: "keto.plan"), broken)
    }

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: true, enabled: false))
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    /// Umrandet ist genau, was die Rechnung vom Etikett braucht: Ballaststoffe nur, wo sie abgezogen werden.
    func testMarkedLinesFollowTheRegion() {
        XCTAssertEqual(LabelGuide.needed(LabelCarbs.Kind.usual(region: "DE")), [.carbs, .polyols])
        XCTAssertEqual(LabelGuide.needed(LabelCarbs.Kind.usual(region: "US")), [.carbs, .fiber, .polyols])
        XCTAssertEqual(LabelGuide.Row.allCases.filter(LabelGuide.isOptional), [.polyols])
    }

    func testFirstDayOnlyBeforeTheFirstMeal() {
        XCTAssertTrue(FirstDay.shows(.bold, hasMeals: false, plan: plan()))
        XCTAssertFalse(FirstDay.shows(.bold, hasMeals: true, plan: plan()))
        XCTAssertFalse(FirstDay.shows(.classic, hasMeals: false, plan: plan()))
        XCTAssertFalse(FirstDay.shows(.bold, hasMeals: false, plan: nil))
    }

    /// Mit einem Schutz-Hinweis bleibt „Heute“ samt Hinweis, wie es ist.
    func testFirstDayNeverReplacesACaution() {
        for key in ["sglt2", "insulin", "pressure", "kidney", "pregnant", "edHistory"] {
            let careful: KetoPlan = plan([key: "yes"])
            guard careful.hasCaution else { XCTFail(key); continue }
            XCTAssertFalse(FirstDay.shows(.bold, hasMeals: false, plan: careful), key)
        }
    }

    // MARK: Verlauf, neue Gestaltung

    /// „Heute“ und „Verlauf“ rechnen denselben Tag gleich: gegessen und frei ergeben zusammen die Grenze.
    func testTodayAndHistoryShowTheSameDay() throws {
        func meal(_ net: Double, _ confidence: String) -> KetoMeal {
            KetoMeal(date: .now, name: "x", macros: KetoMacros(netCarbs: net, fiber: 0, protein: 0, fat: 0, kcal: 0), confidence: confidence)
        }
        let meals: [KetoMeal] = [meal(3, "manual"), meal(4, "high")]
        let day = try XCTUnwrap(KetoStats.days(meals, limits: BudgetHistory(always: 30)).last)
        XCTAssertEqual(day.netCarbs, meals.on(.now).totals.netCarbs)
        XCTAssertEqual(day.netCarbs, 7)
        XCTAssertEqual((day.limit ?? 0) - day.netCarbs, 23)
        XCTAssertTrue(day.hasEstimate)
    }

    /// Jeder Balken bleibt samt Beschriftung im Bild, auch bei sehr wenig und sehr viel über der Grenze.
    func testWeekBarsStayInside() {
        let room: CGFloat = 267
        for nets in [[20.0, 49, 18], [31, 20, 18], [31, 49, 200], [5, 7, 9]] {
            let bars: [WeekScale.Bar] = nets.map { WeekScale.Bar(net: $0, limit: 30, label: $0 > 30 ? 99 : 0) }
            let unit: CGFloat = WeekScale.unit(bars, room: room)
            XCTAssertLessThanOrEqual(30 * unit, room)
            for bar in bars {
                let end: CGFloat = CGFloat(bar.net) * unit
                let label: CGFloat = bar.label > 0 ? bar.label + WeekScale.labelGap : 0
                XCTAssertLessThanOrEqual(end + label, room + 0.01, "\(nets)")
            }
        }
    }

    /// Der Teil über der Grenze hat denselben Maßstab wie der davor, die Zahl steht in zwei kurzen Zeilen daneben.
    func testOverPartIsDrawnToScale() {
        let bar = WeekScale.Bar(net: 49, limit: 30, label: 50)
        let unit: CGFloat = WeekScale.unit([bar], room: 267)
        XCTAssertEqual(WeekScale.overWidth(bar, unit: unit) + WeekScale.overGap, 19 * unit, accuracy: 0.01)
        XCTAssertEqual(WeekScale.overWidth(WeekScale.Bar(net: 20, limit: 30), unit: unit), 0)
        XCTAssertEqual(WeekScale.twoLines("≈ 19\u{00A0}g de plus"), "≈ 19\u{00A0}g\nde plus")
        XCTAssertEqual(WeekScale.twoLines("19 g drüber"), "19 g\ndrüber")
    }

    /// „gegessen“ und „frei“ stehen je einmal in den Balken, möglichst am selben Tag und nur, wo sie hineinpassen.
    func testWeekNamesEatenAndFreeInTheBars() {
        func parts(_ nets: [CGFloat], unit: CGFloat = 4.2) -> [WeekWords.Parts] {
            nets.map { WeekWords.Parts(filled: min($0, 30) * unit, empty: max(30 - $0, 0) * unit) }
        }
        XCTAssertEqual(WeekWords.place(parts([20, 49, 18]), eaten: 62, free: 27), WeekWords(eaten: 0, free: 0))
        XCTAssertEqual(WeekWords.place(parts([49, 29, 20]), eaten: 62, free: 27), WeekWords(eaten: 2, free: 2), "lieber beide am selben Tag")
        XCTAssertEqual(WeekWords.place(parts([49, 3]), eaten: 62, free: 27), WeekWords(eaten: 0, free: 1))
        XCTAssertEqual(WeekWords.place(parts([3, 2]), eaten: 62, free: 27), WeekWords(eaten: nil, free: 0), "nie über den Rand")
        XCTAssertEqual(WeekWords.place([], eaten: 62, free: 27), WeekWords())
        XCTAssertEqual("net carbs".firstUppercase, "Net carbs")
        XCTAssertEqual("".firstUppercase, "")
    }

    /// In schmalen Fächern sind mindestens vier Fünftel des Gerichts zu sehen, nie verzerrt; passt das Foto ungefähr, füllt es das Fach.
    @MainActor func testDishStaysRecognisableInNarrowTiles() {
        let photo = CGSize(width: 930, height: 910)
        for tile in [CGSize(width: 71, height: 113), CGSize(width: 71, height: 153), CGSize(width: 64, height: 72), CGSize(width: 200, height: 90)] {
            let size: CGSize = TilePhoto.placed(photo, in: tile)
            XCTAssertEqual(size.width / size.height, photo.width / photo.height, accuracy: 0.001)
            XCTAssertGreaterThanOrEqual(tile.width / size.width, TilePhoto.share - 0.001, "\(tile)")
            XCTAssertGreaterThanOrEqual(tile.height / size.height, TilePhoto.share - 0.001, "\(tile)")
            XCTAssertTrue(size.width >= tile.width - 0.01 || size.height >= tile.height - 0.01, "\(tile)")
        }
        let filled: CGSize = TilePhoto.placed(photo, in: CGSize(width: 100, height: 110))
        XCTAssertGreaterThanOrEqual(filled.width, 100)
        XCTAssertGreaterThanOrEqual(filled.height, 109.9)
        let tiny: CGSize = TilePhoto.placed(photo, in: CGSize(width: 10, height: 150))
        XCTAssertGreaterThanOrEqual(tiny.height, 149.9, "ganz schmal: volle Fläche")
    }

    /// iPhone SE: Die vier Zeilen in der Dose kleben nicht am Rand (Zeilenhöhen: Zahl 1,14, „frei“ 0,33 oder 21, dann 22 und 18, Abstände 4).
    func testCompactNumberLeavesAir() {
        for height in [CGFloat(208), 181, 168] {
            let inner: CGFloat = height - 26
            let size: CGFloat = CompactBox.number(inner: inner)
            let lines: CGFloat = size * 1.14 + max(size * 0.33, 21) + 22 + 18 + 4
            XCTAssertLessThanOrEqual(lines + 20, inner, "\(height)")
        }
    }

    /// Schutz: keine Linie bei einer Essstörung, kein hervorgehobener Betrag mit irgendeinem Hinweis.
    func testWeekRulesFollowProtection() {
        XCTAssertEqual(WeekRules(plan: plan()), WeekRules(plan: nil))
        XCTAssertTrue(WeekRules(plan: plan()).showsLine)
        XCTAssertTrue(WeekRules(plan: plan()).marksOver)
        XCTAssertFalse(WeekRules(plan: plan(["edHistory": "yes"])).showsLine)
        for key in ["sglt2", "insulin", "pressure", "kidney", "pregnant", "edHistory"] {
            XCTAssertFalse(WeekRules(plan: plan([key: "yes"])).marksOver, key)
        }
    }

    func testCompactBoxLeavesRoomForTheList() {
        XCTAssertEqual(CompactBox.height(header: 63), 208)
        XCTAssertEqual(CompactBox.height(header: 90), 181)
        XCTAssertEqual(CompactBox.height(header: 200), 168)
        // iPhone SE, gemessen: 468 Punkte über dem Auslauf der Knöpfe; zwei Einträge mit größerer Uhrzeit 106, Eiweiß und Fett 50, Abstände 16, 12 und 10.
        for header in [CGFloat(63), 104] {
            XCTAssertLessThanOrEqual(header + 16 + CompactBox.height(header: header) + 12 + 106 + 10 + 50, 468, "\(header)")
        }
    }

    /// Am Ergebnis ist der Rest die größte Zahl, solange die Leere breit genug ist.
    func testRestLeadsWhereItFits() {
        XCTAssertTrue(RestLead.applies(rest: 14, limit: 30))
        XCTAssertFalse(RestLead.applies(rest: 4, limit: 30))
        XCTAssertFalse(RestLead.applies(rest: 10, limit: 0))
        XCTAssertGreaterThan(RestLead.size(in: CGSize(width: 150, height: 180)), 56)
        XCTAssertLessThanOrEqual(RestLead.size(in: CGSize(width: 340, height: 250)), 84)
    }

    func testExamplesAreCounted() {
        XCTAssertEqual(TryFood.halloumi.rest(of: 30), 19)
        XCTAssertEqual(TryFood.eggs.rest(of: 20), 17)
        XCTAssertEqual(TryFood.pasta.rest(of: 30), -16)
        for food in TryFood.all {
            let line: String = food.sentence(limit: 30)
            XCTAssertTrue(line.contains(food.name), line)
            XCTAssertTrue(line.contains(abs(food.rest(of: 30)).whole), line)
            XCTAssertFalse(line.contains("%"), line)
            XCTAssertNotNil(MealPhotos.sample(food.photo), food.photo)
        }
    }
}
