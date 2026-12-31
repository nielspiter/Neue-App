import CoreGraphics
import SwiftData
import XCTest
import PhotoCore
@testable import Hausrunde

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, der Ringstapel und das Bild zur Frage nach der neuen Runde.
@MainActor
final class LookVariantTests: XCTestCase {
    /// iPhone Air und iPhone SE: Platz links neben den Wörtern.
    private let places: [(size: CGSize, look: StackLook)] = [(size: CGSize(width: 290, height: 214), look: .large), (size: CGSize(width: 255, height: 160), look: .low)]

    private func shape(_ meters: Double, _ wobble: Double, _ seed: Double) -> [GeoPoint] {
        RouteBook.shape(of: DemoData.timed(DemoData.loop(center: (47.990, 7.860), meters: meters, wobble: wobble, seed: seed), secPerKm: 310))
    }

    /// Bestzeit zuerst; `last`: Platz des letzten Laufs.
    private func runs(_ slower: [Double], last: Int) -> [StackRun] {
        slower.enumerated().map { i, seconds in StackRun(id: UUID(), time: 2_383 + seconds, isBest: i == 0, isLast: i == last) }
    }

    private func meters(_ x: Double, _ y: Double) -> GeoPoint {
        GeoPoint(lat: 48 + y / 111_195, lon: 7.8 + x / (111_195 * cos(48 * Double.pi / 180)))
    }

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
        let container = try ModelContainer(for: Activity.self, HomeRoute.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let before = UserDefaults.standard.string(forKey: LookVariant.storageKey)
        defer { UserDefaults.standard.set(before, forKey: LookVariant.storageKey) }
        UserDefaults.standard.set("bold", forKey: LookVariant.storageKey)
        XCTAssertTrue(Library.deleteAll(context: container.mainContext, keepsDraft: true))
        XCTAssertNil(UserDefaults.standard.object(forKey: LookVariant.storageKey))
    }

    // MARK: Auswahl

    func testPicksBestLastAndNewest() {
        var all: [StackRun] = (0..<20).map { StackRun(id: UUID(), time: 2_500 + Double($0)) }
        all[0].isLast = true
        all[19].isBest = true
        all[19].time = 2_400
        let picked = StackRun.picked(all, most: 7)
        XCTAssertEqual(picked.count, 7)
        XCTAssertEqual(picked.first?.id, all[19].id, "Bestzeit unten")
        XCTAssertTrue(picked.contains { $0.isLast })
        XCTAssertEqual(Set(picked.map(\.id)), Set(all[0..<6].map(\.id) + [all[19].id]), "sonst die neuesten")
        XCTAssertEqual(picked.map(\.time), picked.map(\.time).sorted())
        XCTAssertTrue(StackRun.picked(Array(all[0..<5]), most: 7).isEmpty, "ohne Bestzeit kein Stapel")
    }

    func testOnlyWholeRunsAreStacked() {
        let home = HomeRoute(name: "Seerunde", sport: .run, length: 7400, shape: shape(7400, 0.22, 1))
        func run(_ day: Double, _ seconds: Double, _ fit: RouteFit) -> Activity {
            let one = Activity(start: Date(timeIntervalSince1970: 1_790_000_000 - day * 86_400), sport: .run, distance: 7400, moving: seconds, routeID: home.id)
            one.fitRaw = fit.rawValue
            return one
        }
        let all = [run(0, 2_100, .shorter), run(1, 2_419, .whole), run(2, 2_900, .longer), run(3, 2_383, .whole), run(4, 2_507, .whole)]
        let best = Library.best(of: home, in: all)
        let rings = StackRun.of(home, runs: all, best: best, look: .large)
        XCTAssertEqual(rings.map(\.id), [all[3].id, all[1].id, all[4].id], "Abkürzung und Umweg liegen nicht im Stapel")
        XCTAssertFalse(rings.contains { $0.isLast }, "der letzte Lauf war kürzer")
        let words = StackWord.words(rings: rings, runs: all, best: best, on: home)
        XCTAssertEqual(words.count, 3)
        XCTAssertEqual(words.last?.run, all[3].id, "Bestzeit ganz unten")
        XCTAssertEqual(words.filter { $0.run == nil }.count, 1, "„kürzer“ ohne Strich zu einem Ring")
        XCTAssertTrue(StackRun.of(home, runs: [all[0], all[3]], best: all[3], look: .large).isEmpty, "ein einzelner Ring ist kein Stapel")
        let spoken = TodayView.spokenStack(.run, home, runs: all, best: best, rings: rings.count)
        XCTAssertTrue(spoken.contains("39:43"))
        XCTAssertTrue(spoken.contains(T("stack.caption")))
    }

    // MARK: Höhen

    func testLiftsKeepTheGapAndCapOutliers() {
        for slower in [[0, 0, 0, 0], [0, 36, 57, 79, 102, 124], [0, 3, 4, 6, 9, 14, 400], [0, 5_000]] as [[Double]] {
            for room in [40, 90, 130] as [CGFloat] {
                let lifts = RingStack.lifts(slower, room: room, look: .large)
                XCTAssertEqual(lifts.first, 0)
                XCTAssertLessThanOrEqual(lifts.last ?? 0, room + 0.01)
                let least: CGFloat = min(12, room / CGFloat(slower.count - 1))
                for (low, high) in zip(lifts, lifts.dropFirst()) { XCTAssertGreaterThanOrEqual(high - low, least - 0.01, "\(slower)") }
            }
        }
        let outlier = RingStack.lifts([0, 3, 4, 6, 9, 14, 400], room: 130, look: .large)
        XCTAssertGreaterThan(outlier[5], 60, "ein Ausreißer drückt die anderen nicht zusammen")
        XCTAssertEqual(RingStack.lifts([0], room: 100, look: .large), [0])
    }

    // MARK: Linien

    /// Die ruhigen Linien kommen ihren Nachbarn nirgends zu nah, und alles bleibt im Bild.
    func testQuietRingsNeverRunIntoEachOther() {
        let shapes: [[GeoPoint]] = [shape(7400, 0.22, 1), shape(5100, 0.35, 2), shape(5000, 0.6, 5)]
        let times: [(slower: [Double], last: Int)] = [(slower: [0, 36, 57, 79, 102, 124], last: 1), (slower: [0, 36, 57, 79, 102, 124], last: 5),
                                                      (slower: [0, 3, 4, 6, 9, 14, 400], last: 2), (slower: [0, 40], last: 1)]
        for place in places {
            for shape in shapes {
                for one in times {
                    let stacked: [StackRun] = runs(one.slower, last: one.last)
                    let stack = RingStack.make(shape: shape, runs: stacked, size: place.size, look: place.look)
                    XCTAssertEqual(stack.rings.map(\.id), stacked.map(\.id))
                    let field = CGRect(origin: .zero, size: place.size).insetBy(dx: -0.5, dy: -0.5)
                    for ring in stack.rings { XCTAssertTrue(ring.points.allSatisfy { field.contains($0) }) }
                    let fronts: [[CGPoint]] = stack.rings.map { $0.isClosed ? StackShape.front($0.points) : $0.points }
                    for i in stack.rings.indices where !stack.rings[i].isClosed {
                        for k in [i - 1, i + 1] where fronts.indices.contains(k) {
                            let near: CGFloat = fronts[i].map { StackShape.distance($0, to: fronts[k]) }.min() ?? 0
                            XCTAssertGreaterThanOrEqual(near, place.look.clear - 0.1)
                        }
                        let wide: CGFloat = StackShape.box(fronts[i])?.width ?? 0
                        XCTAssertGreaterThan(wide, 0.6 * place.size.width, "die ruhige Linie bleibt lang")
                    }
                    XCTAssertTrue(stack.rings.first?.isClosed == true && stack.rings.last?.isClosed == true)
                    XCTAssertTrue(stack.rings.filter { $0.isBest || $0.isLast }.allSatisfy { $0.isClosed }, "Bestzeit und letzter Lauf ganz")
                }
            }
        }
    }

    /// Nach Norden, hin und auf demselben Weg zurück: eine liegende Linie je Lauf statt übereinander liegender Striche.
    func testThereAndBackIsOneLyingLine() {
        let out: [GeoPoint] = (0...80).map { meters(20 * sin(Double($0) / 9), Double($0) * 25) }
        let laid = StackShape.laid(out + out.reversed(), most: 240)
        XCTAssertFalse(laid.isClosed)
        let box = StackShape.box(laid.points) ?? .zero
        XCTAssertGreaterThan(box.width, 4 * box.height)
        let stack = RingStack.make(shape: out + out.reversed(), runs: runs([0, 20, 50], last: 1), size: places[0].size, look: .large)
        XCTAssertEqual(stack.rings.count, 3)
        for (low, high) in zip(stack.rings, stack.rings.dropFirst()) {
            let near: CGFloat = high.points.map { StackShape.distance($0, to: low.points) }.min() ?? 0
            XCTAssertGreaterThan(near, 8)
        }
        XCTAssertTrue(StackShape.laid(shape(5100, 0.35, 2), most: 240).isClosed, "ein Rundweg bleibt einer")
    }

    func testNarrowLoopLiesDown() {
        var tall: [GeoPoint] = []
        for k in 0...100 {
            let a = Double(k) / 100 * 2 * Double.pi
            tall.append(meters(400 * cos(a), 1_600 * sin(a)))
        }
        let laid = StackShape.laid(tall, most: 240)
        let box = StackShape.box(laid.points) ?? .zero
        XCTAssertTrue(laid.isClosed)
        XCTAssertGreaterThan(box.width, box.height)
    }

    func testWordsNeverOverlap() throws {
        let places = try XCTUnwrap(RingStack.heights([60, 64, 70], block: 42, top: 31, bottom: 147))
        for (high, low) in zip(places, places.dropFirst()) { XCTAssertGreaterThanOrEqual(low - high, 41.9) }
        XCTAssertGreaterThanOrEqual(places[0], 30.5)
        XCTAssertLessThanOrEqual(places[2], 147)
        XCTAssertNil(RingStack.heights([60, 64, 70], block: 42, top: 31, bottom: 90))
        let words = [StackWord(title: "a", value: "1"), StackWord(title: "b", value: "2"), StackWord(title: "c", value: "3")]
        XCTAssertEqual(RouteStack.fitting(words, height: 214, isLarge: false).count, 3)
        XCTAssertEqual(RouteStack.fitting(words, height: 160, isLarge: false).count, 3)
        XCTAssertEqual(RouteStack.fitting(words, height: 140, isLarge: true).map(\.title), ["b", "c"], "zuerst fällt der oberste weg")
    }

    // MARK: Frage nach der neuen Runde

    func testOfferPictureKeepsLinesApartAndWordsInside() {
        let lake = DemoData.loop(center: (47.990, 7.860), meters: 7400, wobble: 0.22, seed: 1)
        let old = RouteBook.shape(of: DemoData.timed(lake, secPerKm: 310))
        let new = RouteBook.shape(of: DemoData.timed(DemoData.shortcut(lake, saving: 500), secPerKm: 316))
        let words = OfferPicture.Words(head: 172, tail: 80)
        for one in [(size: CGSize(width: 370, height: 184), tilt: 0.66), (size: CGSize(width: 343, height: 140), tilt: 0.58)] as [(size: CGSize, tilt: CGFloat)] {
            let picture = OfferPicture.make(old: old, new: new, count: 3, size: one.size, tilt: one.tilt, words: words)
            XCTAssertTrue(picture.isClosed)
            XCTAssertEqual(picture.new.count, 3)
            let all: [[CGPoint]] = [picture.old] + picture.new
            for (outer, inner) in zip(all, all.dropFirst()) {
                let near: CGFloat = inner.map { StackShape.distance($0, to: outer) }.min() ?? 0
                XCTAssertGreaterThan(near, 3.5, "\(one.size)")
            }
            let field = CGRect(origin: .zero, size: one.size)
            XCTAssertTrue(picture.old.allSatisfy { field.contains($0) })
            XCTAssertNotNil(picture.words, "\(one.size)")
            if let box = picture.words {
                XCTAssertGreaterThanOrEqual(RouteRace.gap(box, picture.new[2]), 4.9)
                XCTAssertGreaterThanOrEqual(picture.headSize, 17)
            }
        }
        let long = OfferPicture.make(old: old, new: new, count: 3, size: CGSize(width: 343, height: 140), tilt: 0.58, words: OfferPicture.Words(head: 700, tail: 80))
        XCTAssertNil(long.words, "zu lang: Der Satz steht unter der Frage")
    }

    /// In jeder Sprache lässt sich der Satz nach der neuen Länge teilen, und Bestzeit und Name bleiben in der Zeile darunter.
    func testOfferSentenceSplitsInEveryLanguage() throws {
        for code in LanguageChoice.codes {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let sentence = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: "offer.length", value: nil, table: nil)
            let lines = try XCTUnwrap(OfferPicture.lines(String(format: sentence, 3, "6,9 km", "7,4 km"), after: "6,9 km"), code)
            XCTAssertTrue(lines.head.contains("3") && lines.head.hasSuffix("6,9 km"), code)
            XCTAssertTrue(lines.tail.hasSuffix("7,4 km"), code)
        }
        let home = HomeRoute(name: "Seerunde", sport: .run, length: 7400, shape: [])
        let best = Activity(start: .now, sport: .run, distance: 7400, moving: 2_383)
        XCTAssertTrue(TodayView.questionLine(home, best: best).hasPrefix("Seerunde · "))
        XCTAssertTrue(TodayView.questionLine(home, best: best).contains("39:43"))
        XCTAssertNotNil(TodayView.offerLines(home, times: 3, length: 6900))
        XCTAssertNil(TodayView.offerLines(home, times: 3, length: 7401), "gleich lang: Der ganze Satz steht darunter")
    }

    // MARK: Erster Tag und fehlender Standort

    func testFirstTrackNeedsARealTrack() {
        let points = DemoData.timed(DemoData.loop(center: (47.990, 7.860), meters: 5000, wobble: 0.22, seed: 1), secPerKm: 330)
        let empty = Activity(start: Date(timeIntervalSince1970: 3), sport: .run, distance: 5000, moving: 1_500)
        let short = Activity(start: Date(timeIntervalSince1970: 2), sport: .run, distance: 200, moving: 60, points: Array(points.prefix(20)))
        let ride = Activity(start: Date(timeIntervalSince1970: 1), sport: .ride, distance: 5000, moving: 900, points: points)
        XCTAssertNil(FirstDaySteps.track(in: []))
        XCTAssertNil(FirstDaySteps.track(in: [empty, short]), "ohne Spur oder zu kurz wird keine Runde daraus")
        XCTAssertEqual(FirstDaySteps.track(in: [empty, short, ride])?.id, ride.id)
        XCTAssertTrue(FirstDaySteps.fact(ride).hasPrefix(Sport.ride.title))
        XCTAssertEqual(FirstRings.scales.count, FirstRings.places.count)
    }

    func testLocationPageSaysWhatIsMissing() {
        XCTAssertEqual(LocationPage.title(isReady: true, isReduced: false), "loc.page.ready")
        XCTAssertEqual(LocationPage.title(isReady: false, isReduced: true), "loc.page.precise")
        XCTAssertEqual(LocationPage.title(isReady: false, isReduced: false), "loc.page.title")
        XCTAssertEqual(BlockedStart.start(.ride, nil).title, T("today.start.ride"))
        let draft = Recording(sport: .run, start: Date(timeIntervalSince1970: 0), points: [], moving: 0, distance: 0, target: nil)
        XCTAssertEqual(BlockedStart.resume(draft).title, T("draft.resume"))
    }
}
