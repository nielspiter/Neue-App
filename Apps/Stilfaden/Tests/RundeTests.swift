import XCTest
import UIKit
import SwiftUI
import SwiftData
import PhotoCore
@testable import Stilfaden

/// Tragen, Planen, Kauf-Check, Sprachen und Bilder (Runde Dezember 2026).
@MainActor
final class RundeTests: XCTestCase {
    private let day: TimeInterval = 86_400
    private var savedLanguage: String?

    override func setUp() async throws {
        savedLanguage = UserDefaults.standard.string(forKey: AppLang.key)
    }

    override func tearDown() async throws {
        if let savedLanguage { UserDefaults.standard.set(savedLanguage, forKey: AppLang.key) }
        else { UserDefaults.standard.removeObject(forKey: AppLang.key) }
    }

    private func piece(_ category: GarmentCategory, _ hex: String = "#F4F2EE", formality: Int = 3, warmth: Warmth = .medium,
                       occasions: Set<Occasion> = [], worn: Double? = 10) -> PlannerPiece {
        PlannerPiece(id: UUID(), category: category, hex: hex, formality: formality, warmth: warmth, occasions: occasions,
                     wearCount: 3, lastWorn: worn.map { Date().addingTimeInterval(-$0 * day) }, addedAt: Date().addingTimeInterval(-200 * day))
    }

    func testRemixKeepsTheHeldPiece() {
        let tee = piece(.top), shirt = piece(.top, "#2F6FD1"), jeans = piece(.bottom), chino = piece(.bottom, "#D8C3A5")
        let shoes = piece(.shoes), coat = piece(.outerwear, warmth: .warm), dress = piece(.dress)
        let closet = [tee, shirt, jeans, chino, shoes, coat, dress]
        for held in [tee, chino, coat, dress] {
            let list = OutfitPlanner.remix(from: closet, keeping: held.id, occasion: .casual, weather: .mild)
            XCTAssertFalse(list.isEmpty)
            XCTAssertTrue(list.allSatisfy { item in item.pieces.contains { $0.id == held.id } })
        }
        let list = OutfitPlanner.remix(from: closet, keeping: tee.id, occasion: .casual, weather: .mild)
        XCTAssertGreaterThan(list.count, 1, "der Rest wechselt")
        XCTAssertTrue(OutfitPlanner.remix(from: [tee, shoes], keeping: tee.id, occasion: .casual, weather: .mild).isEmpty)
    }

    func testTwoLightTopsAreNoWeatherMiss() {
        let layered = [piece(.top, warmth: .light), piece(.top, warmth: .warm), piece(.bottom, warmth: .medium)]
        XCTAssertEqual(OutfitPlanner.strains(layered, weather: .mild), 0)
    }

    private func store(_ name: String) throws -> UserDefaults {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "stilfaden.tests." + name))
        defaults.removePersistentDomain(forName: "stilfaden.tests." + name)
        return defaults
    }

    private func container() throws -> ModelContainer {
        try ModelContainer(for: Garment.self, Look.self, WearEvent.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func badges() -> BadgeStore { BadgeStore(badges: [], storageKey: "stilfaden.tests.badges") }

    private func garment(_ name: String, _ category: GarmentCategory = .top) -> Garment {
        Garment(name: name, category: category, colorName: "Weiß", colorHex: "#F4F2EE")
    }

    // MARK: Tragen

    func testWearCountsOncePerDayAndUndoRestores() throws {
        let box = try container()
        let context = box.mainContext
        let shirt = garment("Hemd"), jeans = garment("Jeans", .bottom)
        let before = Date().addingTimeInterval(-20 * day)
        shirt.wearCount = 4
        shirt.lastWorn = before
        context.insert(shirt)
        context.insert(jeans)
        Wardrobe.wear([shirt, jeans], occasion: .work, context: context, badges: badges())
        Wardrobe.wear([shirt], occasion: .casual, context: context, badges: badges())
        XCTAssertEqual(shirt.wearCount, 5, "zweimal am selben Tag ist ein Tragetag")
        let events = try context.fetch(FetchDescriptor<WearEvent>())
        XCTAssertEqual(events.count, 2)
        let first = try XCTUnwrap(events.first { $0.garmentIDs.count == 2 })
        Wardrobe.undo(first, context: context)
        XCTAssertEqual(shirt.wearCount, 5, "das Hemd steht heute noch in einem anderen Eintrag")
        XCTAssertEqual(jeans.wearCount, 0)
        XCTAssertNil(jeans.lastWorn)
        let second = try XCTUnwrap(try context.fetch(FetchDescriptor<WearEvent>()).first)
        Wardrobe.undo(second, context: context)
        XCTAssertEqual(shirt.wearCount, 4)
        XCTAssertEqual(try XCTUnwrap(shirt.lastWorn).timeIntervalSince1970, before.timeIntervalSince1970, accuracy: 0.01)
    }

    func testMergeCountsSharedDaysOnce() throws {
        let box = try container()
        let context = box.mainContext
        let defaults = try store("merge")
        let keep = garment("Jeans", .bottom), double = garment("Blaue Jeans", .bottom), shirt = garment("Hemd")
        for item in [keep, double, shirt] { context.insert(item) }
        keep.wearCount = 3
        double.wearCount = 2
        double.price = 80
        context.insert(WearEvent(occasion: .casual, garmentIDs: [keep.uid]))
        context.insert(WearEvent(occasion: .casual, garmentIDs: [double.uid, shirt.uid]))
        PlanStore.set([double.uid, shirt.uid], for: .now, defaults: defaults)
        OwnOutfits.add([double.uid, shirt.uid], defaults: defaults)
        let old = double.uid
        Wardrobe.merge(double, into: keep, context: context, defaults: defaults)
        XCTAssertEqual(keep.wearCount, 4, "3 + 2, ein gemeinsamer Tag nur einmal")
        XCTAssertEqual(keep.price, 80)
        XCTAssertEqual(PlanStore.ids(for: .now, defaults: defaults), [keep.uid, shirt.uid])
        XCTAssertEqual(OwnOutfits.all(defaults: defaults).first?.pieceIDs, [keep.uid, shirt.uid])
        XCTAssertFalse(try context.fetch(FetchDescriptor<WearEvent>()).contains { $0.garmentIDs.contains(old) })
    }

    func testRemoveCleansPlansAndOutfits() throws {
        let box = try container()
        let context = box.mainContext
        let defaults = try store("remove")
        let shirt = garment("Hemd"), jeans = garment("Jeans", .bottom), shoes = garment("Schuhe", .shoes)
        for item in [shirt, jeans, shoes] { context.insert(item) }
        PlanStore.set([shirt.uid, jeans.uid], for: .now, defaults: defaults)
        OwnOutfits.add([shirt.uid, jeans.uid], defaults: defaults)
        OwnOutfits.add([shirt.uid, jeans.uid, shoes.uid], defaults: defaults)
        Wardrobe.remove(shirt, context: context, defaults: defaults)
        XCTAssertTrue(PlanStore.ids(for: .now, defaults: defaults).isEmpty)
        XCTAssertEqual(OwnOutfits.all(defaults: defaults).map(\.pieceIDs), [[jeans.uid, shoes.uid]])
    }

    func testClearSettingsRemovesOnlyOwnKeys() throws {
        let defaults = try store("clear")
        defaults.set("x", forKey: "stilfaden.trip.packed")
        defaults.set("fr", forKey: AppLang.key)
        Wardrobe.clearSettings(defaults)
        XCTAssertNil(defaults.string(forKey: "stilfaden.trip.packed"))
        XCTAssertEqual(defaults.string(forKey: AppLang.key), "fr", "die Sprache bleibt")
    }

    func testFreeName() {
        XCTAssertEqual(Wardrobe.freeName("Weißes T-Shirt", taken: []), "Weißes T-Shirt")
        XCTAssertEqual(Wardrobe.freeName("Weißes T-Shirt", taken: ["weißes t-shirt", "Weißes T-Shirt 2"]), "Weißes T-Shirt 3")
    }

    // MARK: Planen

    func testPricesAsPeopleTypeThem() {
        XCTAssertEqual(WearMath.parsePrice("1.299"), 1299)
        XCTAssertEqual(WearMath.parsePrice("1.299,50"), 1299.5)
        XCTAssertEqual(WearMath.parsePrice("1,299.50"), 1299.5)
        XCTAssertEqual(WearMath.parsePrice("49.9"), 49.9)
        XCTAssertNil(WearMath.parsePrice("-"))
    }

    func testPlannerStaysFastWithAFullCloset() {
        var pieces: [PlannerPiece] = []
        for index in 0..<60 {
            let shade = String(format: "#%02X6080", index * 4)
            pieces += [piece(.top, shade), piece(.bottom, shade), piece(.shoes, shade), piece(.outerwear, shade, warmth: .warm)]
        }
        let start = Date()
        XCTAssertEqual(OutfitPlanner.suggest(from: pieces, occasion: .work, weather: .cold).count, 3)
        XCTAssertLessThan(Date().timeIntervalSince(start), 5)
    }

    func testWeekKeepsPlansAndAvoidsRepeats() {
        let tops = [piece(.top, "#F4F2EE"), piece(.top, "#1F2A44"), piece(.top, "#8E8E93")]
        let bottoms = [piece(.bottom, "#1B1B1D"), piece(.bottom, "#D8C3A5")]
        let fixed = [tops[0].id, bottoms[0].id]
        let result = WeekPlanner.fill(from: tops + bottoms, occasions: Array(repeating: .casual, count: 7), taken: [2: fixed], weather: .mild)
        XCTAssertEqual(Set(result.keys), [0, 1, 3, 4, 5, 6], "der geplante Tag bleibt")
        var week = result
        week[2] = fixed
        let topIDs = Set(tops.map(\.id))
        for index in 0..<6 {
            let today = Set(week[index] ?? []).intersection(topIDs), next = Set(week[index + 1] ?? []).intersection(topIDs)
            XCTAssertTrue(today.isDisjoint(with: next), "Tag \(index) und \(index + 1) mit demselben Oberteil")
        }
    }

    func testTodayListOrderAndOwnOutfits() {
        let shirt = piece(.top, "#F4F2EE", occasions: [.work]), jeans = piece(.bottom, "#1F2A44"), shoes = piece(.shoes, "#5A3A25")
        let sport = piece(.top, "#2F6FD1", formality: 1, occasions: [.sport])
        let all = [shirt, jeans, shoes, sport]
        let worn = [sport.id, jeans.id], planned = [shirt.id, jeans.id, shoes.id]
        let list = TodayList.make(from: all, worn: worn, planned: planned, own: [], occasion: .work, weather: .mild)
        XCTAssertEqual(Set(list[0].pieces.map(\.id)), Set(worn))
        XCTAssertEqual(Set(list[1].pieces.map(\.id)), Set(planned))
        XCTAssertEqual(Set(list.map { Set($0.pieces.map(\.id)) }).count, list.count, "nichts doppelt")
        let coat = piece(.outerwear, "#3A3B3F", warmth: .warm)
        let own = TodayList.make(from: all + [coat], worn: [], planned: [], own: [[shirt.id, coat.id]], occasion: .work, weather: .warm)
        XCTAssertFalse(own.contains(where: \.isOwn), "Mantel bei Wärme: die eigene Kombi wartet")
    }

    func testPlanStorePurgeAndWeekdays() throws {
        let defaults = try store("purge")
        let old = Date(timeIntervalSince1970: 1_800_000_000), later = old.addingTimeInterval(3 * day)
        PlanStore.set([UUID()], for: old, defaults: defaults)
        PlanStore.set([UUID()], for: later, defaults: defaults)
        PlanStore.purge(before: old.addingTimeInterval(day), defaults: defaults)
        XCTAssertTrue(PlanStore.ids(for: old, defaults: defaults).isEmpty)
        XCTAssertFalse(PlanStore.ids(for: later, defaults: defaults).isEmpty)
        // Der Anlass hängt am Wochentag: eine Woche später gilt derselbe.
        WeekOccasions.save([.casual, .work, .work, .work, .work, .date, .outdoor], defaults: defaults)
        XCTAssertEqual(WeekOccasions.occasion(on: old, defaults: defaults), WeekOccasions.occasion(on: old.addingTimeInterval(7 * day), defaults: defaults))
    }

    // MARK: Vor dem Kauf

    func testClosetMatch() {
        let tops = [piece(.top, "#F4F2EE"), piece(.top, "#8E8E93"), piece(.top, "#1F2A44")]
        let shoes = piece(.shoes, "#5A3A25"), bag = piece(.bag, "#1B1B1D")
        let closet = tops + [shoes, bag]
        let trousers = piece(.bottom, "#1B1B1D")
        let good = ClosetMatch.check(trousers, closet: closet)
        XCTAssertEqual(good.verdict, .worthIt)
        XCTAssertEqual(good.newOutfits, 3)
        XCTAssertEqual(good.outfits, tops.map { [$0.id] }, "die Kombis selbst, nicht nur ihre Zahl")
        XCTAssertTrue(good.similar.isEmpty)
        let double = ClosetMatch.check(trousers, closet: closet + [piece(.bottom, "#1D1D20")])
        XCTAssertEqual(double.verdict, .similarOwned)
        XCTAssertEqual(double.similar.count, 1)
        XCTAssertEqual(ClosetMatch.check(trousers, closet: tops).verdict, .tooFewPieces)
        let gala = ClosetMatch.check(piece(.bottom, "#E02020", formality: 5), closet: [piece(.top, "#20E020", formality: 1), piece(.top, formality: 1),
                                                                                 piece(.top, formality: 1), shoes, bag, piece(.top, formality: 2)])
        XCTAssertEqual(gala.verdict, .fewMatches)
        XCTAssertEqual(gala.newOutfits, 0)
    }

    // MARK: Ergebnis speichern

    func testSavePlanLeavesOutUnsureAndKnown() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoOutfit", withExtension: "json"))
        let items = try JSONDecoder().decode(OutfitAnalysis.self, from: Data(contentsOf: url)).items
        XCTAssertEqual(SavePlan.preselected(items, known: [true, false, false], isPiece: false), [0, 1], "das unsichere Armband bleibt offen")
        XCTAssertEqual(SavePlan.preselected(items, known: [true, false, false], isPiece: true), [1], "Einzelteil: Bekanntes nicht noch einmal")
    }

    func testBackupRestoresLooksAndKnowsSeconds() throws {
        let date = Date(timeIntervalSince1970: 1_700_000_000.4)
        XCTAssertTrue(ClosetBackup.isKnown(date, among: [Date(timeIntervalSince1970: 1_700_000_000)]))
        XCTAssertFalse(ClosetBackup.isKnown(date, among: [Date(timeIntervalSince1970: 1_700_000_060)]))
        let box = try container()
        let context = box.mainContext
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoOutfit", withExtension: "json"))
        let analysis = try Data(contentsOf: url)
        var backup = ClosetBackup(createdAt: date, pieces: [], worn: [.init(date: date, occasion: "work", garmentIDs: UUID().uuidString)])
        backup.looks = [.init(date: date, occasion: "work", isPiece: false, analysis: analysis, photo: nil)]
        let read = try ClosetBackup.decode(ClosetBackup.encoder().encode(backup))
        XCTAssertEqual(ClosetBackup.restore(read, context: context), 0)
        XCTAssertEqual(ClosetBackup.restore(read, context: context), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Look>()), 1, "zweimal eingelesen, nur einmal da")
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<WearEvent>()), 1)
    }

    func testCSVKeepsLinesTogetherAndUsesLocalDecimals() {
        let row = ClosetExport.Row(name: "Hemd\nweiß", category: "Oberteil", color: "Weiß", price: 40, wears: 8, lastWorn: nil)
        let lines = ClosetExport.csv([row], decimal: ",").components(separatedBy: "\n")
        XCTAssertEqual(lines.count, 2)
        XCTAssertTrue(lines[1].hasPrefix("Hemd weiß;Oberteil;Weiß;40,00;8;5,00;"))
    }

    // MARK: Bilanz und Uhrzeit

    func testBalanceMath() throws {
        XCTAssertEqual(BalanceMath.used([piece(.top, worn: 3), piece(.top, worn: 120), piece(.top, worn: nil)]), 1)
        XCTAssertEqual(try XCTUnwrap(BalanceMath.averageCost([(60, 10), (40, 10), (nil, 50), (99, 0)])), 5, accuracy: 0.001)
        XCTAssertNil(BalanceMath.averageCost([(nil, 5)]))
    }

    func testMonthShowsLastEntryOfADay() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        func at(_ day: Int, _ hour: Int, month: Int = 4) -> Date {
            calendar.date(from: DateComponents(year: 2027, month: month, day: day, hour: hour))!
        }
        let morning = UUID(), evening = UUID(), other = UUID()
        let days = BalanceMath.lastOfDay([(at(3, 19), [evening]), (at(3, 8), [morning]), (at(9, 8), [other]), (at(1, 8, month: 5), [other])],
                                         in: at(15, 12), calendar: calendar)
        XCTAssertEqual(days, [3: [evening], 9: [other]])
    }

    func testMonthThread() {
        // April 2027 beginnt an einem Donnerstag: drei leere Felder bei Wochenbeginn Montag.
        let plan = MonthPlan(layout: (3, 30), worn: [1, 2, 4, 5, 20], today: 20)
        XCTAssertEqual(plan.rows, 5)
        XCTAssertEqual(plan.column(1), 3)
        XCTAssertEqual(plan.row(5), 1)
        XCTAssertTrue(plan.isLinked(after: 1))
        XCTAssertFalse(plan.isLinked(after: 2), "danach ein freier Tag")
        XCTAssertFalse(plan.isLinked(after: 4), "über das Wochenende ist er unterbrochen")
        XCTAssertFalse(plan.isLinked(after: 20), "nach heute kommt nichts")
        // Nur vom 1. zum 2. (Spalten 3 und 4); an freien Tagen liegt keine Linie.
        let drawn = plan.thread(column: 50).boundingRect, first = plan.weeks[0]
        XCTAssertGreaterThan(first.reach, 0, "der Faden beginnt an der Seite der Hose, nicht in ihrer Mitte")
        XCTAssertEqual(drawn.minX, 175 + first.reach, accuracy: 0.01)
        XCTAssertEqual(drawn.maxX, 225 - first.reach, accuracy: 0.01)
        XCTAssertEqual(drawn.maxY, first.line, accuracy: 0.01)
        // Die Woche mit dem heutigen Eintrag steht groß, eine angetippte nimmt ihr den Platz; leere Wochen sind flach.
        XCTAssertEqual(plan.weeks.map(\.isLarge), [false, false, false, true, false])
        XCTAssertLessThan(plan.weeks[4].height, first.height)
        let picked = MonthPlan(layout: (3, 30), worn: [1, 2, 4, 5, 20], today: 20, selected: 5)
        XCTAssertEqual(picked.weeks.map(\.isLarge), [false, true, false, false, false])
        XCTAssertEqual(picked.height, plan.height, accuracy: 0.01, "Antippen macht den Monat nicht höher")
        for week in plan.weeks where week.figure > 0 { XCTAssertLessThan(week.line, week.top + week.height) }
        XCTAssertTrue(MonthPlan(layout: (0, 28), worn: [], today: 9).thread(column: 49).isEmpty, "ohne Eintrag kein Faden")
        XCTAssertEqual(MonthPlan(layout: (0, 31), worn: [2, 12], today: nil).end, 12, "vergangener Monat: bis zum letzten Eintrag")
    }

    /// Jeder Faden des Kauf-Checks endet gleich weit links der Mitte seiner Spalte, auch mit Abstand zwischen den Spalten.
    func testBuyThreadsMeetTheirColumns() {
        for count in 1...3 {
            let column = (345 - BuyThreads.gap * CGFloat(count - 1)) / CGFloat(count)
            var ends: [CGFloat] = []
            BuyThreads.path(count, in: CGSize(width: 345, height: 84)).forEach { if case .curve(let to, _, _) = $0 { ends.append(to.x) } }
            XCTAssertEqual(ends.count, count)
            for (index, end) in ends.enumerated() {
                XCTAssertEqual(end, (column + BuyThreads.gap) * CGFloat(index) + column / 2 - 13, accuracy: 0.01)
            }
        }
    }

    /// Vor dem Kauf: Jeder Faden hat oben seinen eigenen Einstich, und alle haben zwei Enden im Stoff.
    func testBuyThreadsStartApart() {
        let path = BuyThreads.path(3, in: CGSize(width: 345, height: 84))
        let starts = path.pierces(.start).map(\.x)
        XCTAssertEqual(starts.count, 3)
        for (left, right) in zip(starts, starts.dropFirst()) { XCTAssertEqual(right - left, BuyThreads.spread, accuracy: 0.01) }
        XCTAssertEqual(path.pierces(.both).count, 6)
        XCTAssertEqual(BuyThreads.path(1, in: CGSize(width: 345, height: 84)).pierces(.start), [CGPoint(x: 172.5, y: 0)])
    }

    func testStitchMath() {
        XCTAssertEqual(StitchMath.perRow(width: 164, pitch: 8), 20)
        XCTAssertEqual(StitchMath.perRow(width: 345, pitch: 11.5, most: 30), 30)
        XCTAssertEqual(StitchMath.perRow(width: 0, pitch: 8), 1)
        XCTAssertEqual(StitchMath.rows(20, perRow: 20), 1)
        XCTAssertEqual(StitchMath.rows(21, perRow: 20), 2)
        XCTAssertEqual(StitchMath.rows(0, perRow: 20), 0)
        XCTAssertTrue(StitchMath.split(146, limit: 100) == (46, 100))
        XCTAssertTrue(StitchMath.split(59, limit: 100) == (0, 59))
        XCTAssertTrue(StitchMath.split(-3, limit: 100) == (0, 0))
    }

    /// Der Beispiel-Schrank ersetzt sich bei jedem Start selbst und passt zu den Zahlen der Entwürfe.
    func testSeedReplacesItselfAndMatchesTheDesign() throws {
        let box = try container()
        let context = box.mainContext, defaults = try store("seed")
        for _ in 0..<2 { Wardrobe.seedDemo(context: context, badges: badges(), defaults: defaults) }
        let garments = try context.fetch(FetchDescriptor<Garment>())
        XCTAssertEqual(garments.count, 6)
        XCTAssertEqual(garments.reduce(0) { $0 + $1.wearCount }, 118)
        XCTAssertTrue(garments.allSatisfy { $0.photo != nil }, "jedes Beispielteil hat sein Bild")
        XCTAssertEqual(BalanceMath.used(garments.map(\.piece)), 4)
        XCTAssertEqual(PlanStore.ids(for: .now, defaults: defaults).count, 2)
        Wardrobe.seedDemo(context: context, badges: badges(), wornToday: true, defaults: defaults)
        let after = try context.fetch(FetchDescriptor<Garment>())
        XCTAssertEqual(after.reduce(0) { $0 + $1.wearCount }, 120)
        XCTAssertEqual(try XCTUnwrap(BalanceMath.averageCost(after.map { ($0.price, $0.wearCount) })), 374.0 / 120, accuracy: 0.001)
        // Vor dem Kauf: Die Handtasche ergibt fünf Kombis (so steht es auch auf der Bezahlseite), gezeigt werden drei verschiedene.
        let output = try JSONDecoder().decode(OutfitAnalysis.self, from: XCTUnwrap(Wardrobe.demoAnalysis()))
        let bag = try XCTUnwrap(DemoPurchase.shown(output)?.analysis.items.first)
        let match = ClosetMatch.check(bag.piece, closet: after.map(\.piece))
        XCTAssertEqual(match.verdict, .worthIt)
        XCTAssertEqual(match.newOutfits, 5)
        XCTAssertEqual(match.outfits.map(\.count).sorted(), [1, 2, 2, 2, 2])
        let shown = ClosetMatch.varied(match.outfits, count: 3)
        XCTAssertEqual(shown.map(\.count).sorted(), [1, 2, 2])
        XCTAssertEqual(Set(shown.flatMap { $0 }).count, 5, "jedes Teil kommt nur einmal vor")
    }

    func testWornPageKnowsWhichPiecesGotAStitch() throws {
        let box = try container()
        let context = box.mainContext
        let shirt = garment("Hemd"), jeans = garment("Jeans", .bottom)
        context.insert(shirt)
        context.insert(jeans)
        Wardrobe.wear([shirt], occasion: .work, context: context, badges: badges())
        Wardrobe.wear([shirt, jeans], occasion: .work, context: context, badges: badges())
        let events = try context.fetch(FetchDescriptor<WearEvent>())
        let both = try XCTUnwrap(events.first { $0.garmentIDs.count == 2 })
        XCTAssertEqual(WornView.counted(both), [jeans.uid], "das Hemd war heute schon gezählt")
    }

    func testPaywallWording() {
        UserDefaults.standard.set("de", forKey: AppLang.key)
        let yearly = PlanLine(id: "y", isYearly: true, price: "29,99 €", perMonth: "2,50 €", trialDays: 7)
        let monthly = PlanLine(id: "m", isYearly: false, price: "5,99 €", perMonth: nil, trialDays: 0)
        XCTAssertEqual(yearly.action, "7 Tage gratis testen")
        XCTAssertEqual(monthly.action, "Monatlich abonnieren")
        let start = Calendar.current.date(from: DateComponents(year: 2027, month: 4, day: 23, hour: 12))!
        XCTAssertTrue(yearly.terms(now: start).contains("30. April 2027"))
        XCTAssertTrue(yearly.terms(now: start).contains("29,99 € pro Jahr"))
        XCTAssertTrue(monthly.terms(now: start).contains("Ab heute: 5,99 € pro Monat"))
        XCTAssertFalse(monthly.terms(now: start).contains("gratis"))
    }

    func testReminderTimeRoundTrip() {
        XCTAssertEqual(ProfileView.minutes(ProfileView.time(7 * 60 + 15)), 435)
        XCTAssertEqual(ProfileView.minutes(ProfileView.time(0)), 0)
    }

    // MARK: Bilder

    func testEveryCutDraws() {
        for cut in GarmentCut.allCases {
            let pattern = cut.pattern
            XCTAssertFalse(pattern.body.isEmpty, cut.rawValue)
            let area = CGRect(origin: .zero, size: pattern.size).insetBy(dx: -6, dy: -6)
            XCTAssertTrue(area.contains(pattern.body.boundingRect), "\(cut.rawValue) ragt über seine Fläche")
        }
        XCTAssertTrue(GarmentCut.parse("").isEmpty)
    }

    func testEveryCutHasClothInItsColour() {
        for cut in GarmentCut.allCases { XCTAssertNotNil(Cloth.image(cut), "stoff-\(cut.rawValue).png fehlt") }
        let light = Cloth.tint("#8EAACB")
        XCTAssertEqual(light.blue, Double(0xCB) / 255, accuracy: 0.001, "helle Jeans bleibt hell")
        let black = Cloth.tint("#000000")
        XCTAssertEqual(black.red, 0.24, accuracy: 0.001, "Schwarz bleibt auf dunklem Grund sichtbar")
    }

    func testDrawnAnswersHaveOutfits() {
        for question in AppRecipe.questions where StyleOutfit.isDrawn(question.id) {
            switch question.kind {
            case .choice(let options), .multiChoice(let options):
                for option in options { XCTAssertGreaterThanOrEqual(StyleOutfit.pieces(question.id, option.id).count, 2, "\(question.id).\(option.id)") }
            default: XCTFail(question.id)
            }
        }
    }

    func testStarterCountsOutfits() {
        func pick(_ keys: [String]) -> [StarterPiece] { StarterPiece.all.filter { keys.contains($0.key) } }
        XCTAssertEqual(StarterPiece.outfits(pick(["starter.jeans"])), 0)
        XCTAssertEqual(StarterPiece.outfits(pick(["starter.jeans", "starter.white.tee", "starter.knit"])), 2)
        XCTAssertEqual(StarterPiece.outfits(pick(["starter.dress", "starter.sneakers"])), 1)
    }

    /// Das Oberteil reicht über den Bund jeder Hose, sonst klaffte dazwischen eine Lücke; der Mantel deckt es nicht zu.
    func testTopCoversWaistbandAndCoatOpens() throws {
        for cut in [GarmentCut.tee, .shirt, .knit] {
            for kinds in [[GarmentCategory.top, .bottom], [.outerwear, .top, .bottom]] {
                let end = StagePlan.hemLine(.top, aspect: FigurePiece(.top, cut, "#F4F2EE").aspect, among: kinds)
                let waist = try XCTUnwrap(StagePlan.frame(.bottom, among: kinds)).minY
                XCTAssertGreaterThan(end - waist, 5, cut.rawValue)
                XCTAssertLessThan(end - waist, 45, cut.rawValue)
            }
        }
        XCTAssertTrue(StagePlan.opens([.outerwear, .top]))
        XCTAssertFalse(StagePlan.opens([.outerwear]))
        let coat = try XCTUnwrap(Cloth.dyed(.coat, "#1F2A44", open: true)), closed = try XCTUnwrap(Cloth.dyed(.coat, "#1F2A44"))
        XCTAssertEqual(coat.size, closed.size)
        XCTAssertFalse(coat === closed)
        // Im Stoff-Satz stecken die Schuhe unter jedem Saum, unter der langen Hose am weitesten; eigene Fotos stehen frei.
        XCTAssertGreaterThan(StagePlan.shoeLift([.top, .bottom, .shoes], hem: StagePlan.hem, drawn: true), 8)
        XCTAssertEqual(StagePlan.shoeLift([.top, .bottom, .shoes], hem: StagePlan.hem, drawn: false), 0)
        XCTAssertEqual(StagePlan.shoeLift([.top, .bottom, .shoes], hem: 364, drawn: true), 14)
        XCTAssertEqual(StagePlan.shoeLift([.dress, .shoes], hem: 425, drawn: false), 0)
        XCTAssertEqual(StagePlan.shoeLift([.shoes], hem: StagePlan.hem, drawn: true), 0)
        XCTAssertEqual(StagePlan.shoeLift([.dress, .shoes], hem: 480, drawn: true), 14)
    }

    /// Das Öhr ist ein offenes Loch, in dem man den Faden sieht, mit Stahl darüber und darunter.
    func testNeedleHasAnOpenEye() {
        let needle = NeedleShape().path(in: needleField)
        XCTAssertEqual(needleFaults(needle), [])

        // Gegenprobe: Dieselbe Nadel ohne Loch und mit einem zu schmalen Schlitz muss durchfallen, nur wegen des Öhrs.
        var solid = Path()
        var isOutline = true
        needle.forEach { element in
            guard isOutline else { return }
            switch element {
            case .move(let to): solid.move(to: to)
            case .line(let to): solid.addLine(to: to)
            case .quadCurve(let to, let control): solid.addQuadCurve(to: to, control: control)
            case .curve(let to, let control1, let control2): solid.addCurve(to: to, control1: control1, control2: control2)
            case .closeSubpath:
                solid.closeSubpath()
                isOutline = false
            }
        }
        XCTAssertEqual(needleFaults(solid), ["Öhr 0.6", "Öhr 0.65", "Öhr 0.93", "Öhr 1.07", "Öhr 1.35", "Öhr 1.4"])
        let w = needleField.height / 2
        var slit = solid
        slit.addEllipse(in: CGRect(x: 0.6 * w, y: w * 0.8, width: 3 * w, height: w * 0.4))
        XCTAssertEqual(needleFaults(slit), ["Öhr 0.6", "Öhr 0.65", "Öhr 1.35", "Öhr 1.4"])
    }

    private var needleField: CGRect { CGRect(x: 0, y: 0, width: 103, height: 11) }

    /// Wo eine Nadel nicht so ist, wie sie sein soll (Höhe in halben Nadelhöhen, 1 = Mittelachse). Gemessen wird dicht neben der
    /// Mittelachse, nie genau darauf: Dort liegen Spitze, Kopf und die Enden des Öhrs, und die Abfrage „liegt der Punkt in der
    /// Fläche?“ ist auf einer Linie durch Eckpunkte nicht verlässlich (Prüflauf 52219435333).
    private func needleFaults(_ needle: Path) -> [String] {
        let w = needleField.height / 2
        func isSteel(_ x: CGFloat, _ y: Double) -> Bool { needle.contains(CGPoint(x: x, y: w * CGFloat(y)), eoFill: true) }
        let eye = NeedleShape.eye * w
        var faults: [String] = []
        for y in [0.6, 0.65, 0.93, 1.07, 1.35, 1.4] where isSteel(eye, y) { faults.append("Öhr \(y)") }
        for y in [0.38, 0.42, 1.58, 1.62] where !isSteel(eye, y) { faults.append("Rand \(y)") }
        for y in [0.6, 0.93, 1.07, 1.4] where !isSteel(50, y) { faults.append("Schaft \(y)") }
        return faults
    }

    /// Falten bleiben in jeder Farbe sichtbar, Weiß wird nicht grau, und die Kurve stimmt mit `tools/kleider.py` überein.
    func testClothCurveKeepsFoldsInEveryColour() {
        for hex in ["#1B1B1D", "#1F2A44", "#5F83B5", "#F4F2EE"] {
            let curve = Cloth.curve(hex), tint = Cloth.tint(hex)
            XCTAssertEqual(curve.count, 768)
            XCTAssertEqual(Double(curve[Cloth.middle * 3 + 1]), tint.green * 255, accuracy: 1, "\(hex): Grundfarbe")
            for gray in 1..<256 { XCTAssertGreaterThanOrEqual(curve[gray * 3 + 1], curve[(gray - 1) * 3 + 1], "\(hex) \(gray)") }
        }
        let black = Cloth.curve("#1B1B1D"), white = Cloth.curve("#F4F2EE")
        XCTAssertEqual(Double(black[240 * 3]), 105, accuracy: 1)
        XCTAssertEqual(Double(black[100 * 3]), 23, accuracy: 1)
        XCTAssertEqual(Double(white[100 * 3]), 144, accuracy: 1)
        let stitch = Cloth.curve("#5F83B5", denim: true)
        XCTAssertGreaterThan(stitch[255 * 3], stitch[255 * 3 + 2], "Ziernaht der Jeans ist hellbraun")
    }

    func testStageKeepsPiecesAndLabelsInside() {
        let field = CGRect(x: -10, y: 0, width: 227, height: StagePlan.size.height)
        for category in GarmentCategory.allCases {
            let frame = StagePlan.frame(category, among: [category, .outerwear])
            XCTAssertEqual(frame == nil, StagePlan.isBeside(category), category.rawValue)
            if let frame { XCTAssertTrue(field.contains(frame), category.rawValue) }
        }
        XCTAssertGreaterThan(StagePlan.depth(.top), StagePlan.depth(.bottom), "das Oberteil fällt über den Bund")
        let sets: [[GarmentCategory]] = [[.top, .bottom, .shoes], [.dress, .shoes], [.outerwear, .top, .bottom, .shoes, .bag, .accessory], [.top]]
        for kinds in sets {
            let compact = StagePlan.isCompact(kinds), height: CGFloat = 500
            XCTAssertLessThan(StagePlan.needle(kinds).y, StagePlan.tall(kinds), "die Nadel liegt in der Fläche")
            let tops = StagePlan.labels(kinds, height: height)
            XCTAssertEqual(tops.count, kinds.count)
            for index in kinds.indices {
                let end = tops[index] + StagePlan.block(kinds[index], compact: compact)
                XCTAssertLessThanOrEqual(end, index + 1 < kinds.count ? tops[index + 1] + 0.01 : height + 0.01, "\(kinds)")
            }
        }
    }

    /// Jede Hosenart hat ihren eigenen Schnitt, und die Schuhe gehören unter den Saum, auch bei Shorts, Rock und Kleid.
    func testShoesStandFreeBelowEveryHem() throws {
        let starter = Dictionary(uniqueKeysWithValues: StarterPiece.all.map { ($0.key, $0.cut) })
        XCTAssertEqual(starter["starter.jeans"], .jeans)
        XCTAssertEqual(starter["starter.chinos"], .chino)
        XCTAssertEqual(starter["starter.black.trousers"], .trousers)
        for cut in GarmentCut.allCases { XCTAssertNotNil(Cloth.image(cut), cut.rawValue) }
        var hems: [CGFloat] = []
        for (category, cut) in [(GarmentCategory.bottom, GarmentCut.trousers), (.bottom, .skirt), (.bottom, .shorts), (.dress, .dress)] {
            let pieces = [FigurePiece(category, cut, "#1B1B1D"), FigurePiece(.shoes, .sneaker, "#F4F2EE")]
            let kinds = pieces.map(\.category), hem = StagePlan.hemLine(of: pieces)
            let shoes = try XCTUnwrap(StagePlan.frame(.shoes, among: kinds, hem: hem))
            XCTAssertGreaterThan(shoes.minY, hem, cut.rawValue)
            XCTAssertLessThan(shoes.minY - hem, 12, "Schuhe schweben: \(cut.rawValue)")
            XCTAssertLessThan(shoes.maxY, StagePlan.tall(kinds, hem: hem), cut.rawValue)
            XCTAssertLessThan(StagePlan.needle(kinds, hem: hem).y, StagePlan.tall(kinds, hem: hem), cut.rawValue)
            hems.append(hem)
        }
        XCTAssertGreaterThan(hems[0], hems[1])
        XCTAssertGreaterThan(hems[1], hems[2])
    }

    func testStarterChoiceKeepsOrderOfTaps() throws {
        let tee = try XCTUnwrap(StarterPiece.all.first { $0.key == "starter.white.tee" }), jeans = try XCTUnwrap(StarterPiece.all.first)
        let raw = StarterChoice.toggled(jeans, in: StarterChoice.toggled(tee, in: ""))
        XCTAssertEqual(StarterChoice.pieces(raw), [tee, jeans])
        XCTAssertEqual(StarterChoice.pieces(StarterChoice.toggled(tee, in: raw)), [jeans])
        XCTAssertEqual(StarterChoice.pieces("unbekannt"), [])
    }

    func testAverageColorIgnoresTransparentGround() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let image = UIGraphicsImageRenderer(size: CGSize(width: 100, height: 100), format: format).image { context in
            UIColor(red: 1, green: 0, blue: 0, alpha: 1).setFill()
            context.fill(CGRect(x: 40, y: 0, width: 60, height: 100))
        }
        let hex = try XCTUnwrap(SeriesColor.averageHex(of: image))
        let color = try XCTUnwrap(SeriesColor.rgb(hex))
        XCTAssertGreaterThan(color.0, 0.9)
        XCTAssertLessThan(color.1, 0.15)
        XCTAssertTrue(PhotoCache.isCutout(image))
    }

    // MARK: Sprachen

    private func table(_ code: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: code), code)
        let plist = try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil)
        return try XCTUnwrap(plist as? [String: String])
    }

    func testAllLanguagesHaveAllTexts() throws {
        let german = try table("de")
        XCTAssertGreaterThan(german.count, 400)
        for code in AppLang.codes {
            let texts = try table(code)
            XCTAssertEqual(Set(texts.keys), Set(german.keys), code)
            for piece in StarterPiece.all {
                XCTAssertNotNil(texts[piece.key], "\(code) \(piece.key)")
                XCTAssertNotNil(texts[piece.colorKey], "\(code) \(piece.colorKey)")
            }
        }
    }

    func testLanguageChoiceAndSingular() {
        UserDefaults.standard.set("fr", forKey: AppLang.key)
        XCTAssertEqual(AppLang.current, "fr")
        XCTAssertEqual(T("tab.today"), "Aujourd’hui")
        XCTAssertEqual(T("closet.count", 1), "1 vêtement")
        XCTAssertEqual(T("closet.count", 3), "3 vêtements")
        UserDefaults.standard.set("pl", forKey: AppLang.key)
        XCTAssertEqual(T("tab.today"), "Dziś")
        XCTAssertEqual(AppLang.codes.count, 8)
    }

    /// Das Beispiel nennt in jeder Sprache genau die Namen aus dem Beispiel-Schrank, sonst stimmen die Bildschirmfotos nicht.
    func testDemoResultMatchesClosetInEveryLanguage() throws {
        for code in AppLang.codes {
            UserDefaults.standard.set(code, forKey: AppLang.key)
            let data = try XCTUnwrap(Wardrobe.demoAnalysis(), code)
            let demo = try JSONDecoder().decode(OutfitAnalysis.self, from: data)
            XCTAssertEqual(demo.items[0].name, T("demo.blouse"), code)
            XCTAssertEqual(demo.items[1].name, T("demo.lightjeans"), code)
            XCTAssertEqual(demo.improvements[0].swapTo, T("demo.darkjeans"), code)
            XCTAssertEqual(demo.pairings.map(\.ownedPiece), [T("demo.pullover"), T("demo.scarf")], code)
        }
    }

    func testCutsMatchNamesInEveryLanguage() throws {
        let expected: [(String, GarmentCategory, GarmentCut)] = [
            ("demo.blouse", .top, .shirt), ("demo.pullover", .top, .knit), ("demo.chinos", .bottom, .chino), ("demo.blueshirt", .top, .shirt), ("demo.scarf", .accessory, .scarf), ("demo.darkjeans", .bottom, .jeans),
            ("demo.lightjeans", .bottom, .jeans), ("starter.jeans", .bottom, .jeans), ("starter.chinos", .bottom, .chino),
            ("starter.white.tee", .top, .tee), ("starter.shirt", .top, .shirt), ("starter.knit", .top, .knit),
            ("starter.leather.shoes", .shoes, .loafer), ("starter.sneakers", .shoes, .sneaker)
        ]
        for code in AppLang.codes {
            let texts = try table(code)
            for (key, category, cut) in expected {
                let name = try XCTUnwrap(texts[key])
                XCTAssertEqual(GarmentCut.best(category: category, name: name, warmth: .medium, formality: 3), cut, "\(code): \(name)")
            }
        }
    }

    func testStyleAnswersReadBack() {
        let answers = OnboardingAnswers(values: ["style": "minimal", "occasions": "work,date"])
        XCTAssertEqual(StyleAnswers.summary(answers), T("q.style.minimal"))
        XCTAssertEqual(StyleAnswers.titles("occasions", answers), [T("occ.work"), T("occ.date")])
        XCTAssertEqual(StyleAnswers.summary(OnboardingAnswers()), T("me.style.none"))
    }
}
