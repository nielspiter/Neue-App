import PhotoCore
import SwiftData
import SwiftUI
import XCTest
@testable import Stilfaden

/// Neue Gestaltung von „Heute“ (`LookVariant.bold`): Schalter, Wetterfrage und Platz für die Tragetage neben den Namen.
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

    /// iPhone Air und iPhone SE: Oberteil und Hose, auch mit Schuhen, zeigen, wie oft sie getragen sind.
    func testWearLineFitsTheUsualOutfits() {
        for area in [CGSize(width: 420, height: 560), CGSize(width: 375, height: 390)] {
            for kinds in [[GarmentCategory.top, .bottom], [.top, .bottom, .shoes]] {
                XCTAssertTrue(StagePlan.fitsWearLine(kinds, height: high(kinds, in: area), line: 20), "\(area) \(kinds)")
            }
        }
    }

    /// Sechs Teile oder wenig Höhe: Dann fehlt die Zeile, statt dass sich etwas drängt.
    func testWearLineIsLeftOutWithoutRoom() {
        let six: [GarmentCategory] = [.outerwear, .top, .bottom, .shoes, .bag, .accessory]
        XCTAssertFalse(StagePlan.fitsWearLine(six, height: 380, line: 20))
        XCTAssertFalse(StagePlan.fitsWearLine([.top, .bottom, .shoes], height: 300, line: 20))
    }

    /// Wo die Zeile steht, liegt kein Name auf einem anderen, keiner ragt hinaus und keiner reicht weiter in die Nadel als ohne sie.
    func testWearLineNeverCrowdsNamesOrNeedle() {
        let sets: [[GarmentCategory]] = [[.dress], [.dress, .shoes], [.top, .bottom], [.top, .bottom, .shoes], [.top, .bottom, .bag],
                                         [.outerwear, .top, .bottom], [.outerwear, .top, .bottom, .shoes]]
        for kinds in sets {
            for hem in [CGFloat(330), 425, 504] {
                for height in stride(from: CGFloat(280), through: 620, by: 20) {
                    guard StagePlan.fitsWearLine(kinds, height: height, hem: hem, line: 20) else { continue }
                    let compact: Bool = StagePlan.isCompact(kinds)
                    let plain: [CGFloat] = StagePlan.labels(kinds, height: height, hem: hem)
                    let tops: [CGFloat] = StagePlan.labels(kinds, height: height, hem: hem, extra: 20)
                    let needle: CGFloat = StagePlan.needleTop(kinds, height: height, hem: hem)
                    var free: CGFloat = 0
                    for index in tops.indices {
                        let block: CGFloat = StagePlan.block(kinds[index], compact: compact)
                        XCTAssertGreaterThanOrEqual(tops[index], free - 0.01)
                        free = tops[index] + block + 20
                        XCTAssertLessThanOrEqual(free, max(needle, plain[index] + block) + 0.51)
                    }
                    XCTAssertLessThanOrEqual(free, height + 0.01)
                }
            }
        }
    }

    /// Größere Schrift auf dem iPhone SE: Figur und Nadel enden über dem Verlauf der Knöpfe. In normaler Schrift ändert sich nichts.
    func testNeedleStaysAboveTheButtons() {
        for visible in [CGFloat(430), 470, 500, 640] {
            let page: CGFloat = max(visible, StagePlan.leastPage)
            let end: CGFloat = page - StagePlan.bottomRoom(visible: visible, isLargeType: true)
            XCTAssertLessThanOrEqual(end, visible - StagePlan.softEdge, "\(visible)")
            XCTAssertEqual(StagePlan.bottomRoom(visible: visible, isLargeType: false), 0)
        }
    }

    /// iPhone Air: „24-mal getragen“ passt in normaler Schrift neben die Figur, in größerer ragte die Zeile über den Rand und entfällt.
    func testWearLineKeepsTheMargin() {
        let garment = Garment(name: "Hemd", category: .top, colorName: "", colorHex: "#A4B9DA")
        // Rechts der Figur bleiben mindestens 118 Punkte.
        let room: CGFloat = 118 - PieceLabel.wearInset
        garment.wearCount = 24
        XCTAssertLessThanOrEqual(PieceLabel.wearWidth(garment, scale: 1) * PieceLabel.wearShrink, room)
        XCTAssertGreaterThan(PieceLabel.wearWidth(garment, scale: 2) * PieceLabel.wearShrink, room)
        garment.wearCount = 0
        XCTAssertLessThanOrEqual(PieceLabel.wearWidth(garment, scale: 1) * PieceLabel.wearShrink, room)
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
                    for extra in [CGFloat(0), 20] { checkNeedle(kinds, height: height, hem: hem, extra: extra) }
                }
            }
        }
    }

    private func checkNeedle(_ kinds: [GarmentCategory], height: CGFloat, hem: CGFloat, extra: CGFloat) {
        let scale: CGFloat = height / StagePlan.tall(kinds, hem: hem)
        let isAside: Bool = StagePlan.needleDodges(kinds, height: height, hem: hem, extra: extra)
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
            let tops: [CGFloat] = StagePlan.labels(kinds, height: height, hem: hem, extra: extra)
            let compact: Bool = StagePlan.isCompact(kinds)
            let last: CGFloat = (tops.last ?? 0) + StagePlan.block(kinds[kinds.count - 1], compact: compact) + extra
            let highest: CGFloat = eye.y * scale + length * sin(turn)
            XCTAssertLessThanOrEqual(last, highest, note)
        }
    }

    /// Die üblichen Kombis behalten die liegende Nadel, vier und sechs Teile bekommen die steile daneben.
    func testNeedleDodgesOnlyWhenItMust() {
        let area = CGSize(width: 420, height: 560)
        for kinds in [[GarmentCategory.top, .bottom], [.top, .bottom, .shoes], [.dress, .shoes]] {
            XCTAssertFalse(StagePlan.needleDodges(kinds, height: high(kinds, in: area), extra: 20), "\(kinds)")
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
    }
    #endif
}
