import PhotoCore
import SwiftData
import SwiftUI
import XCTest
@testable import Stilfaden

/// Neue Gestaltung von „Heute“ (`LookVariant.bold`): Schalter, Wetterfrage, Überschrift und Platz der Namen.
@MainActor
final class LookVariantTests: XCTestCase {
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

    // MARK: Platz der Namen

    /// Größere Schrift auf dem iPhone SE: Figur und Nadel enden über dem Verlauf der Knöpfe. In normaler Schrift ändert sich nichts.
    func testNeedleStaysAboveTheButtons() {
        for visible in [CGFloat(430), 470, 500, 640] {
            let page: CGFloat = max(visible, StagePlan.leastPage)
            let end: CGFloat = page - StagePlan.bottomRoom(visible: visible, isLargeType: true)
            XCTAssertLessThanOrEqual(end, visible - StagePlan.softEdge, "\(visible)")
            XCTAssertEqual(StagePlan.bottomRoom(visible: visible, isLargeType: false), 0)
        }
    }

    /// Neue Gestaltung, übliche und volle Kombis auf iPhone Air und SE in allen normalen Schriftgrößen: Kein Wort ist breiter als seine
    /// Spalte, kein Name liegt auf einem anderen oder auf einem Teil, alle enden in der Fläche.
    func testCalmNamesHaveRoom() {
        let names: [GarmentCategory: String] = [
            .outerwear: "Wollmantel", .top: "Hellblaues Hemd", .dress: "Gelbes Sommerkleid", .bottom: "Dunkelblaue Chino",
            .shoes: "Lederschuhe", .bag: "Schwarze Tasche", .accessory: "Strickschal"
        ]
        let sets: [[GarmentCategory]] = [
            [.top, .bottom], [.dress], [.dress, .shoes], [.top, .bottom, .shoes], [.outerwear, .top, .bottom], [.top, .bottom, .bag], [.top, .top, .bottom],
            [.top, .bottom, .shoes, .bag], [.outerwear, .top, .bottom, .shoes, .bag], [.outerwear, .top, .bottom, .shoes, .bag, .accessory]
        ]
        let sizes: [DynamicTypeSize] = [.xSmall, .large, .xLarge, .xxxLarge]
        for area in [CGSize(width: 420, height: 560), CGSize(width: 402, height: 520), CGSize(width: 375, height: 390)] {
            for kinds in sets {
                for size in sizes {
                    for hem in [CGFloat(363), 425, 503] {
                        let items: [StageName] = kinds.map { StageName(kind: $0, name: names[$0] ?? "", only: $0 == .shoes ? "deine einzigen Schuhe" : nil) }
                        checkCalm(items, area: area, typeSize: size, hem: hem)
                    }
                }
            }
        }
    }

    private func checkCalm(_ items: [StageName], area: CGSize, typeSize: DynamicTypeSize, hem: CGFloat) {
        let fit = NameFit(items, swap: "Tauschen", width: area.width, typeSize: typeSize)
        let least: CGFloat = max(fit.least(items), CalmPlan.least)
        let size = CGSize(width: area.width, height: max(area.height, least))
        let plan = CalmPlan(items, hem: hem, size: size, fit: fit)
        let note: String = "\(items.map(\.kind.rawValue)) \(area) \(typeSize) \(hem)"
        XCTAssertLessThanOrEqual(NameFit.widest(items.map(\.name), fit.name), plan.labelWidth, note)
        for (index, kind) in plan.kinds.enumerated() {
            let left: CGFloat = plan.labelX, top: CGFloat = plan.tops[index]
            XCTAssertLessThanOrEqual(left + plan.labelWidth, area.width - CalmPlan.right + 0.01, note)
            // Der Name steht neben allem, was auf seiner Höhe liegt.
            for other in plan.kinds {
                guard let frame = StagePlan.frame(other, among: plan.kinds, hem: hem) else { continue }
                // Ein Kleid endet an seinem Saum.
                let low: CGFloat = other == .dress ? hem : frame.maxY
                guard top < low * plan.scale,
                      top + plan.heights[index] > frame.minY * plan.scale else { continue }
                XCTAssertGreaterThanOrEqual(left, plan.x + frame.maxX * plan.scale, "\(kind.rawValue) " + note)
            }
        }
        XCTAssertGreaterThanOrEqual(plan.x, CalmPlan.left - 0.01, note)
        XCTAssertGreaterThanOrEqual(fit.name.pointSize, 11, note)
        var free: CGFloat = 0
        for index in plan.tops.indices {
            XCTAssertGreaterThanOrEqual(plan.tops[index], free - 0.01, note)
            free = plan.tops[index] + plan.heights[index]
        }
        XCTAssertLessThanOrEqual(free, size.height + 0.01, note)
    }

    /// Namen stehen in einem festen Raster: eine gemeinsame linke Kante, gleiche Abstände, auch wenn ein Name zwei Zeilen braucht.
    func testNamesStandInAFixedRaster() {
        let items: [StageName] = [StageName(kind: .top, name: "Hellblaues Hemd"), StageName(kind: .bottom, name: "Dunkle Jeans"),
                                  StageName(kind: .shoes, name: "Braune Lederschuhe", only: "deine einzigen Schuhe")]
        for size in [CGSize(width: 420, height: 566), CGSize(width: 375, height: 400)] {
            for count in [2, 3] {
                let some: [StageName] = Array(items.prefix(count))
                let fit = NameFit(some, swap: "Tauschen", width: size.width, typeSize: .large)
                let plan = CalmPlan(some, hem: 503, size: size, fit: fit)
                XCTAssertGreaterThan(plan.x, CalmPlan.left)
                XCTAssertEqual(plan.labelX - (plan.x + 207 * plan.scale), CalmPlan.gap, accuracy: 0.01)
                let figure: CGFloat = CalmPlan.tall(plan.kinds, hem: 503) * plan.scale
                XCTAssertEqual(plan.tops[1] - plan.tops[0], figure / CGFloat(count), accuracy: 0.5, "\(size) \(count)")
            }
        }
        XCTAssertEqual(CalmPlan.raster([80, 60], figure: 400, gap: 12), [60, 260])
        XCTAssertNil(CalmPlan.raster([80, 60], figure: 180, gap: 12), "zu eng")
    }

    /// Getragen: „Tauschen“ weicht der Zahl, wie oft das Teil schon dran war.
    func testWornPiecesOfferNoSwap() {
        let shirt = Garment(name: "Hemd", category: .top, colorName: "", colorHex: "#A4B9DA")
        shirt.wearCount = 5
        XCTAssertNil(StageName(shirt, owned: [.top: 3]).only)
        XCTAssertEqual(StageName(shirt, owned: [.top: 3], isWorn: true).only, T("worn.times", 5))
    }

    /// Ein sehr langes Wort macht die Schrift kleiner, statt mittendrin zu brechen; „T-Shirt“ bleibt ganz.
    func testLongWordsNeverBreak() {
        let long = StageName(kind: .top, name: "Freizeithemd Baumwollmischgewebe Lieblingsstück")
        let items: [StageName] = [long, StageName(kind: .bottom, name: "Jeans")]
        let fit = NameFit(items, swap: "Tauschen", width: 375, typeSize: .xxxLarge)
        XCTAssertLessThanOrEqual(NameFit.widest(items.map(\.name), fit.name), fit.column)
        XCTAssertLessThanOrEqual(fit.column, 375 * 0.36 + 0.01)
        XCTAssertFalse(StageName.whole("Weißes T-Shirt").contains("-"))
    }

    func testStageTakesTheRestOfThePage() {
        XCTAssertEqual(HeadOverStage.stage(page: 600, head: 100, least: 320), 500)
        XCTAssertEqual(HeadOverStage.stage(page: 400, head: 150, least: 320), 320, "dann rollt die Seite")
    }

    // MARK: Kopf

    func testHeadlineDropsOnlyASingleFullStop() {
        XCTAssertEqual(Headline.plain("Warm genug für heute."), "Warm genug für heute")
        XCTAssertEqual(Headline.plain("Für heute vorgemerkt"), "Für heute vorgemerkt")
        XCTAssertEqual(Headline.plain("Es ist kalt. Nimm eine Jacke dazu."), "Es ist kalt. Nimm eine Jacke dazu.")
    }

    func testDayLine() {
        XCTAssertEqual(DayLine.text(day: "Freitag", weather: "Mild", occasion: "Alltag", language: "de"), "Freitag, mild, Alltag")
        XCTAssertEqual(DayLine.text(day: "Friday", weather: "Mild", occasion: "Everyday", language: "en"), "Friday, mild, everyday")
        XCTAssertEqual(DayLine.text(day: "Freitag", weather: nil, occasion: "Alltag", language: "de"), "Freitag, Alltag", "noch nie gewählt")
    }

    /// Höhe der Figur, wie die Ansicht sie rechnet.
    private func high(_ kinds: [GarmentCategory], in area: CGSize) -> CGFloat {
        let tall: CGFloat = StagePlan.tall(kinds)
        let factor: CGFloat = min((area.height - 10) / tall, (area.width - 201) / StagePlan.size.width)
        return tall * factor
    }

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

    /// Alle Zusammenstellungen, Säume und Höhen: Kein Name liegt auf der Nadel. Entweder endet der letzte über ihr, oder sie endet vor ihnen.
    func testNeedleNeverTouchesNames() {
        let order: [GarmentCategory] = [.outerwear, .top, .dress, .bottom, .shoes, .bag, .accessory]
        for mask in 1..<(1 << order.count) {
            let kinds: [GarmentCategory] = order.indices.filter { mask & (1 << $0) != 0 }.map { order[$0] }
            guard kinds.count <= StagePlan.maxPieces else { continue }
            for hem in [CGFloat(330), 425, 504] {
                for height in stride(from: CGFloat(200), through: 700, by: 10) {
                    checkNeedle(kinds, height: height, hem: hem)
                }
            }
        }
    }

    private func checkNeedle(_ kinds: [GarmentCategory], height: CGFloat, hem: CGFloat) {
        let scale: CGFloat = height / StagePlan.tall(kinds, hem: hem)
        let isAside: Bool = StagePlan.needleDodges(kinds, height: height, hem: hem)
        let eye: CGPoint = StagePlan.needle(kinds, hem: hem, aside: isAside)
        let length: CGFloat = StagePlan.needleLength(kinds, hem: hem, scale: scale, aside: isAside) + 3
        let turn = CGFloat(StagePlan.needleAngle(aside: isAside) * Double.pi / 180)
        let note: String = "\(kinds.map(\.rawValue)) \(height) \(hem)"
        XCTAssertGreaterThan(length, 20, note)
        XCTAssertLessThan(eye.y * scale, height, note)
        if isAside {
            let tip: CGFloat = eye.x * scale + length * cos(turn)
            XCTAssertLessThanOrEqual(tip, StagePlan.size.width * scale + StagePlan.labelGap - 7, note)
            XCTAssertGreaterThan(eye.y * scale + length * sin(turn), 0, note)
        } else {
            let tops: [CGFloat] = StagePlan.labels(kinds, height: height, hem: hem)
            let compact: Bool = StagePlan.isCompact(kinds)
            let last: CGFloat = (tops.last ?? 0) + StagePlan.block(kinds[kinds.count - 1], compact: compact)
            let highest: CGFloat = eye.y * scale + length * sin(turn)
            XCTAssertLessThanOrEqual(last, highest, note)
        }
    }

    /// Die üblichen Kombis behalten die liegende Nadel, vier und sechs Teile bekommen die steile daneben.
    func testNeedleDodgesOnlyWhenItMust() {
        let area = CGSize(width: 420, height: 560)
        for kinds in [[GarmentCategory.top, .bottom], [.top, .bottom, .shoes], [.dress, .shoes]] {
            XCTAssertFalse(StagePlan.needleDodges(kinds, height: high(kinds, in: area)), "\(kinds)")
        }
        XCTAssertTrue(StagePlan.needleDodges([.top, .bottom, .shoes, .bag], height: 550))
        XCTAssertTrue(StagePlan.needleDodges([.outerwear, .top, .bottom, .shoes, .bag, .accessory], height: 550))
    }

    // MARK: Beispiele für Bildschirmfotos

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
        Wardrobe.seedExtras("unsure", context: context, defaults: defaults)
        XCTAssertEqual(try context.fetch(FetchDescriptor<Garment>()).filter(\.needsCheck).map(\.category), [.top])
    }
    #endif
}
