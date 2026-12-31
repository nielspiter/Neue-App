import PhotoCore
import SwiftData
import SwiftUI
import XCTest
@testable import Stilfaden

/// Neue Gestaltung von „Heute“ (`LookVariant.bold`): Schalter, Stiche, Platz der Namen und der Weg des Fadens.
@MainActor
final class BoldStageTests: XCTestCase {
    /// Flächen unter dem Kopf: iPhone Air und iPhone SE.
    private let air = CGSize(width: 420, height: 560)
    private let small = CGSize(width: 375, height: 390)
    private let hem: CGFloat = StagePlan.hem

    private func piece(_ category: GarmentCategory, _ name: String, _ count: Int, worn: Bool = false, only: Bool = false) -> BoldPiece {
        BoldPiece(id: UUID(), category: category, name: name, count: count, isWornToday: worn, isOnly: only)
    }

    private var pair: [BoldPiece] { [piece(.top, "Blaues Hemd", 24), piece(.bottom, "Dunkle Jeans", 46)] }

    private var six: [BoldPiece] {
        pair + [piece(.shoes, "Lederschuhe", 6), piece(.bag, "Tasche", 6, only: true), piece(.outerwear, "Mantel", 6), piece(.accessory, "Schal", 10)]
    }

    // MARK: Schalter

    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: nil, debug: true, enabled: true))
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic, "im Store gilt eine gespeicherte Wahl nicht")
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    func testDeleteAllResetsTheLook() throws {
        let suite: String = "stilfaden.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("bold", forKey: LookVariant.storageKey)
        Wardrobe.clearSettings(defaults)
        XCTAssertNil(defaults.string(forKey: LookVariant.storageKey))
    }

    func testWeatherIsNotAskedTwice() {
        XCTAssertEqual(TodayHead.quiet(.weather), .caption, "im Kopf steht schon ein Wetter")
        XCTAssertEqual(TodayHead.quiet(.firstWeather), .firstWeather, "noch nie gewählt: einmal fragen")
        XCTAssertEqual(TodayHead.quiet(.note("Ja")), .note("Ja"))
    }

    // MARK: Stiche

    func testEveryStitchIsARealDay() {
        let some = BoldSeam(count: 24, opensToday: true, perRow: 10, rows: 3)
        XCTAssertEqual(some.shown, 24)
        XCTAssertEqual(some.hidden, 0)
        XCTAssertEqual(some.slots, 25)
        XCTAssertEqual(some.rows, 3)
        let never = BoldSeam(count: 0, opensToday: true, perRow: 10, rows: 3)
        XCTAssertEqual(never.shown, 0, "ohne Tragetag kein Stich, nur der leere Platz")
        XCTAssertEqual(never.slots, 1)
        XCTAssertEqual(never.rows, 1)
        for count in 0...260 {
            let seam = BoldSeam(count: count, opensToday: true, perRow: 9, rows: 2)
            XCTAssertEqual(seam.shown + seam.hidden, count)
            XCTAssertLessThanOrEqual(seam.rows, 2)
        }
    }

    /// „Trage ich heute“ macht aus dem leeren Platz den nächsten Stich, sonst verschiebt sich nichts.
    func testWearingFillsTheEmptyPlace() {
        for count in [0, 5, 9, 24, 29] {
            let before = BoldSeam(count: count, opensToday: true, perRow: 10, rows: 3)
            let after = BoldSeam(count: count + 1, opensToday: false, perRow: 10, rows: 3)
            XCTAssertEqual(before.slots, after.slots)
            XCTAssertEqual(before.spot(before.shown), after.spot(after.shown - 1))
        }
    }

    func testVeryManyDaysBecomeTwoRows() {
        let label = BoldStageMath.label(piece(.bottom, "Jeans", 214), width: 126, type: BoldType(), rows: 3, isCompact: false, hasNeedle: true)
        XCTAssertEqual(label.seam.rows, 2)
        XCTAssertEqual(label.seam.shown + label.seam.hidden, 214)
        XCTAssertGreaterThan(label.countHeight, 0, "die Zahl steht darunter")
    }

    // MARK: Platz und Faden

    func testPairFitsOnBothPhones() throws {
        for size in [air, small] {
            let plan = try XCTUnwrap(BoldStageMath.plan(pair, size: size, hem: hem, type: BoldType()))
            check(plan, height: size.height)
            XCTAssertFalse(plan.labels[0].isCompact)
            XCTAssertNotNil(plan.needle)
            // Von links, von Teil zu Teil und zu jedem der beiden Namen.
            XCTAssertEqual(plan.threads.count, 4)
        }
    }

    func testNeverWornWaitsForTheNeedle() throws {
        let items = [piece(.top, "Weißes T-Shirt", 0, only: true), piece(.bottom, "Beige Chino", 0, only: true)]
        for size in [air, small] {
            let plan = try XCTUnwrap(BoldStageMath.plan(items, size: size, hem: hem, type: BoldType()))
            check(plan, height: size.height)
            XCTAssertEqual(plan.threads.count, 3, "zum oberen Namen läuft kein Faden, dort ist noch kein Stich")
            XCTAssertNil(plan.needleThread)
            XCTAssertEqual(plan.threads.last?.to, plan.needle?.eye)
        }
    }

    func testWornTodayNeedsNoNeedle() throws {
        let items = [piece(.top, "Blaues Hemd", 25, worn: true), piece(.bottom, "Dunkle Jeans", 47, worn: true)]
        let plan = try XCTUnwrap(BoldStageMath.plan(items, size: air, hem: hem, type: BoldType()))
        XCTAssertNil(plan.needle)
        XCTAssertFalse(plan.labels.contains { $0.seam.opensToday })
    }

    func testManyPiecesUseOneRowAndANumber() throws {
        let four = Array(six.prefix(4))
        for size in [air, small] {
            let plan = try XCTUnwrap(BoldStageMath.plan(four, size: size, hem: hem, type: BoldType()))
            check(plan, height: size.height)
        }
        let plan = try XCTUnwrap(BoldStageMath.plan(six, size: air, hem: hem, type: BoldType()))
        check(plan, height: air.height)
        XCTAssertEqual(plan.labels.count, 6)
        XCTAssertTrue(plan.labels.allSatisfy { $0.isCompact && $0.seam.rows == 1 && $0.height >= 44 })
        XCTAssertEqual(BoldStageMath.shortCount(46), "46×")
    }

    /// Wo es nicht passt, gilt die bisherige Ansicht.
    func testFallsBackWhenThereIsNoRoom() {
        XCTAssertNil(BoldStageMath.plan(six, size: CGSize(width: 375, height: 240), hem: hem, type: BoldType()))
        XCTAssertNil(BoldStageMath.plan([piece(.shoes, "Schuhe", 1)], size: air, hem: hem, type: BoldType()), "ohne Oberteil oder Kleid kein Anfang")
        XCTAssertNil(BoldStageMath.plan([], size: air, hem: hem, type: BoldType()))
    }

    func testThreadOverANameIsFound() {
        let curve = BoldCurve(from: CGPoint(x: 0, y: 0), first: CGPoint(x: 40, y: 0), second: CGPoint(x: 80, y: 0), to: CGPoint(x: 120, y: 0))
        XCTAssertTrue(curve.touches([CGRect(x: 50, y: -10, width: 20, height: 20)]))
        XCTAssertFalse(curve.touches([CGRect(x: 50, y: 10, width: 20, height: 20)]))
    }

    /// Kurze Hose, Kleid und Mantel: Der Faden läuft auch dort über keinen Namen, auch nicht bei großer Schrift.
    func testThreadStaysClearInEveryCombination() {
        let sets: [[GarmentCategory]] = [[.dress], [.dress, .shoes], [.dress, .outerwear, .shoes], [.top, .bottom], [.top, .bottom, .shoes],
                                         [.top, .bottom, .bag], [.outerwear, .top, .bottom], [.outerwear, .top, .bottom, .shoes]]
        for kinds in sets {
            for hem in [CGFloat(330), 425, 504] {
                for type in [BoldType(), BoldType(name: 23, text: 21)] {
                    for size in [air, small] {
                        let items = kinds.map { piece($0, "Dunkelblaue Strickjacke", 31) }
                        guard let plan = BoldStageMath.plan(items, size: size, hem: hem, type: type) else { continue }
                        check(plan, height: size.height)
                    }
                }
            }
        }
    }

    private func check(_ plan: BoldPlan, height: CGFloat, line: UInt = #line) {
        XCTAssertTrue(BoldStageMath.isClear(plan), "kein Faden über einem Namen", line: line)
        var free: CGFloat = 0
        for label in plan.labels {
            XCTAssertGreaterThanOrEqual(label.top, free - 0.01, "keine Namen übereinander", line: line)
            free = label.top + label.height
        }
        XCTAssertLessThanOrEqual(free, height, "alles in der Fläche", line: line)
        XCTAssertGreaterThan(plan.labelX, BoldStageMath.left + StagePlan.size.width * plan.factor, line: line)
    }

    // MARK: Beispiele für Bildschirmfotos

    /// Sechs Teile auf dem iPhone SE: Kein Name steht auf einem anderen, alle bleiben in der Fläche.
    func testNamesNeverShareOnePlace() {
        let kinds: [GarmentCategory] = [.outerwear, .top, .bottom, .shoes, .bag, .accessory]
        for height in stride(from: CGFloat(320), through: 620, by: 20) {
            let tops: [CGFloat] = StagePlan.labels(kinds, height: height)
            for index in tops.indices.dropFirst() {
                XCTAssertGreaterThanOrEqual(tops[index] - tops[index - 1], 52, "\(height)")
            }
            XCTAssertLessThanOrEqual((tops.last ?? 0) + 52, height)
        }
    }

    #if DEBUG
    func testSeedsForSpecialPictures() throws {
        let container = try ModelContainer(for: Garment.self, Look.self, WearEvent.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext
        let suite: String = "stilfaden.tests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        for name in ["demo.blueshirt", "demo.scarf"] {
            let category: GarmentCategory = name == "demo.scarf" ? .accessory : .top
            let garment = Garment(name: T(name), category: category, colorName: "", colorHex: "#A4B9DA")
            garment.wearCount = 4
            context.insert(garment)
            if category == .top { PlanStore.set([garment.uid], for: .now, defaults: defaults) }
        }
        try context.save()
        Wardrobe.seedExtras("six:never", context: context, defaults: defaults)
        let planned = PlanStore.ids(for: .now, defaults: defaults)
        XCTAssertEqual(planned.count, 5)
        let all = try context.fetch(FetchDescriptor<Garment>())
        let chosen = all.filter { planned.contains($0.uid) }
        XCTAssertEqual(chosen.count, 5)
        XCTAssertTrue(chosen.allSatisfy { $0.wearCount == 0 && $0.lastWorn == nil })
    }
    #endif
}
