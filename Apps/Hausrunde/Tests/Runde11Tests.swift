import XCTest
import SwiftData
import PhotoCore
@testable import Hausrunde

/// Runde 11: Vergleich am selben Ort bei spätem GPS, Bestzeit mit fehlendem Stück, offene Strecke, kleine Zeichen, lange Namen.
@MainActor
final class Runde11Tests: XCTestCase {
    private typealias Spot = (x: Double, y: Double)
    private enum Start: String, CaseIterable { case stood, ran, walked }

    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    private let day = Date(timeIntervalSince1970: 1_790_000_000)

    override func setUp() async throws {
        container = try ModelContainer(for: Activity.self, HomeRoute.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        RunDraft.clear()
    }

    private var routes: [HomeRoute] { (try? context.fetch(FetchDescriptor<HomeRoute>())) ?? [] }
    private var all: [Activity] { (try? context.fetch(FetchDescriptor<Activity>())) ?? [] }

    /// Punkte alle 3 m.
    private func line(_ corners: [Spot]) -> [Spot] {
        var out: [Spot] = [corners[0]]
        for (a, b) in zip(corners, corners.dropFirst()) {
            let steps = max(1, Int((hypot(b.x - a.x, b.y - a.y) / 3).rounded()))
            for k in 1...steps {
                let f = Double(k) / Double(steps)
                out.append((x: a.x + (b.x - a.x) * f, y: a.y + (b.y - a.y) * f))
            }
        }
        return out
    }

    private var ring: [Spot] { line([(x: 0, y: 0), (x: 1500, y: 0), (x: 1500, y: 1200), (x: 0, y: 1200), (x: 0, y: 0)]) }
    private var street: [Spot] { line([(x: 0, y: 0), (x: 2500, y: 0), (x: 0, y: 0)]) }
    private var across: [Spot] { line([(x: 0, y: 0), (x: 1500, y: 0), (x: 1500, y: 1200), (x: 2800, y: 1200)]) }

    private func geo(_ p: Spot, _ time: Double) -> GeoPoint {
        GeoPoint(lat: 47.99 + p.y / 111_195, lon: 7.85 + p.x / (111_195 * cos(47.99 * Double.pi / 180)), time: time)
    }

    /// Die Uhr läuft ab 0, das GPS findet den Ort erst nach `late` Sekunden. Bis dahin steht, läuft (5:00 je km) oder geht (1,4 m/s) jemand. `all`: auch die
    /// Punkte davor, zum Nachrechnen.
    private func track(_ line: [Spot], _ start: Start = .ran, late: Double = 0, all: Bool = false) -> [GeoPoint] {
        var out: [GeoPoint] = [], way = 0.0
        for (i, p) in line.enumerated() {
            if i > 0 { way += hypot(p.x - line[i - 1].x, p.y - line[i - 1].y) }
            let time: Double
            switch start {
            case .ran: time = way * 0.3
            case .stood: time = late + way * 0.3
            case .walked: time = way < 1.4 * late ? way / 1.4 : late + (way - 1.4 * late) * 0.3
            }
            if all || time >= late { out.append(geo(p, time)) }
        }
        return out
    }

    private func rows(_ today: [GeoPoint], _ best: [GeoPoint]) -> [Double?] {
        RouteBook.compareSplits(today: today, best: best, every: 1000, total: today.last?.time, bestTotal: best.last?.time)
            .map { row in row.best.map { row.today - $0 } }
    }

    // MARK: W1: Falltabelle

    /// Gestanden, losgelaufen, gegangen; 0 bis 60 s ohne GPS; heute, bei der Bestzeit oder bei beiden; drei Formen. Jeder Kilometer zeigt genau den
    /// Unterschied, den es an diesem Ort wirklich gab.
    func testSpaetesGPSMachtKeinenVerlust() throws {
        for (name, way) in [("Rundweg", ring), ("hin und zurück", street), ("A nach B", across)] {
            for one in Start.allCases {
                for two in Start.allCases {
                    for (a, b) in [(0.0, 0.0), (3, 0), (12, 0), (0, 12), (12, 12), (30, 5), (60, 0), (0, 60), (60, 60)] {
                        let label = "\(name), heute \(one) \(a) s, Bestzeit \(two) \(b) s"
                        let today = track(way, one, late: a), best = track(way, two, late: b), found = rows(today, best)
                        // Was wirklich war: beide Uhren an dem Ort, an dem der erste gemessene Kilometer von heute endet.
                        let first = try XCTUnwrap(today.first), full = track(way, one, late: a, all: true), other = track(way, two, late: b, all: true)
                        let start = try XCTUnwrap(full.firstIndex { $0.time >= first.time }), i = min(full.count - 1, start + 333)
                        XCTAssertEqual(try XCTUnwrap(found[0], label), full[i].time - other[i].time, accuracy: 2, label)
                        for gap in found.dropFirst() { XCTAssertLessThanOrEqual(abs(try XCTUnwrap(gap, label)), 2, label) }
                        XCTAssertEqual(found.reduce(0.0) { $0 + ($1 ?? 0) }, RouteMath.shownGap(today.last?.time ?? 0, best.last?.time ?? 0), label)
                        if one == .ran, two == .ran {
                            XCTAssertTrue(found.allSatisfy { RouteVerdict.of($0) == .even }, label)
                            XCTAssertNil(SummaryView.sentence(gaps: found, total: 0, whole: 5, rest: "0,4"), label)
                        }
                    }
                }
            }
        }
    }

    /// Woanders auf dem Ring gestartet und GPS spät: Niemand weiß, wie viel Weg davor lag. Der erste Kilometer nennt keine Zahl, die anderen sind gleich.
    func testUnsichererStartNenntKeineZahl() {
        let count = ring.count - 1
        func moved(_ steps: Int) -> [Spot] { (0...count).map { ring[(($0 + steps) % count + count) % count] } }
        for steps in [-20, 20] {
            for (a, b) in [(12.0, 0.0), (0, 12), (12, 12), (30, 0)] {
                let found = rows(track(moved(steps), late: a), track(ring, late: b))
                XCTAssertNil(found[0], "\(steps) \(a) \(b)")
                XCTAssertTrue(found.dropFirst().allSatisfy { $0 != nil && RouteVerdict.of($0) == .even }, "\(steps) \(a) \(b): \(found)")
            }
            // Mit GPS von Anfang an zählt die Strecke, und alles ist sicher.
            XCTAssertTrue(rows(track(moved(steps)), track(ring)).allSatisfy { $0 == 0 })
        }
    }

    /// Unterwegs gilt dasselbe wie im Ziel.
    func testUnterwegsZaehltDerSelbeOrt() throws {
        let best = track(ring), late = track(ring, late: 12), now = Array(late.prefix(1000)), here = try XCTUnwrap(now.last)
        for (today, other, meters) in [(now, best, 40.0), (Array(best.prefix(1000)), late, -40)] {
            let last = try XCTUnwrap(today.last), head = RouteBook.headStart(today: today, best: other)
            XCTAssertEqual(head.meters, meters, accuracy: 4)
            XCTAssertEqual(try XCTUnwrap(RouteMatcher.gap(elapsed: last.time, meters: RouteMath.length(today) + head.meters, best: other)), 0, accuracy: 1)
        }
        XCTAssertGreaterThan(abs(try XCTUnwrap(RouteMatcher.gap(elapsed: here.time, meters: RouteMath.length(now), best: best))), 10, "ohne den Ort wären es 12 s")
    }

    // MARK: W3: Die Referenz hatte spätes GPS

    func testFehlendeMeterBeiSpaeterReferenz() throws {
        for (name, way) in [("Rundweg", ring), ("hin und zurück", street), ("A nach B", across)] {
            for late in [5.0, 12] {
                let shape = RouteBook.shape(of: track(way, late: late))
                let short = try XCTUnwrap(RouteShortfall.of(points: track(Array(way.dropLast(20))), shape: shape), "\(name) \(late)")
                guard case .ends(let meters) = short else { return XCTFail(name) }
                XCTAssertEqual(meters, 60, accuracy: 12, name)
                XCTAssertNil(RouteShortfall.of(points: track(way), shape: shape), "\(name): ganz gelaufen")
            }
        }
    }

    // MARK: W2: Bestzeit mit fehlendem Stück

    @discardableResult
    private func save(_ points: [GeoPoint], day number: Int) throws -> Activity {
        try Library.save(Recording(sport: .run, start: day + Double(number) * 86_400, points: points, moving: points.last?.time ?? 0,
                                   distance: RouteMath.length(points), target: nil), context: context)
    }

    func testBestzeitMitFehlendemStueck() throws {
        try save(track(ring), day: 1)
        let honest = try save(track(ring), day: 2), early = try save(track(Array(ring.dropLast(20))), day: 3)
        let route = try XCTUnwrap(routes.first)
        XCTAssertEqual(Library.best(of: route, in: all)?.id, early.id)
        XCTAssertEqual(Library.missing(early, on: route), 60)
        XCTAssertNil(Library.missing(honest, on: route))
        // „Nicht als Bestzeit werten“: Die ehrliche Zeit gilt wieder, der Lauf bleibt, und Lapio fragt nicht nach einer neuen Runde.
        Library.setNotBest(early, context: context)
        XCTAssertEqual(Library.fit(early, on: route), .shorter)
        XCTAssertEqual(Library.measured(early, on: route), .whole)
        XCTAssertNotEqual(Library.best(of: route, in: all)?.id, early.id)
        XCTAssertNil(Library.missing(early, on: route))
        XCTAssertFalse(Library.isClaimed(early, on: route))
        for number in 4...6 { Library.setNotBest(try save(track(Array(ring.dropLast(20))), day: number), context: context) }
        XCTAssertNil(route.offer)
        XCTAssertEqual(Library.runs(of: route, in: all).count, 6)
        // Und zurück.
        Library.setOwnWhole(early, true, context: context)
        XCTAssertNil(early.ownWhole)
        XCTAssertEqual(Library.best(of: route, in: all)?.id, early.id)
    }

    // MARK: Offene Strecke

    /// Der genannte Kilometer liegt außen auf dem Ring, sein Name daneben, ganz im Bild und frei vom Ring, auf jedem iPhone.
    func testGenannterKilometerStehtNebenDemRing() throws {
        let points = track(across), index = RouteBook.splitIndex(points, every: 1000)
        for reversed in [false, true] {
            for size in [CGSize(width: 370, height: 300), CGSize(width: 343, height: 240), CGSize(width: 288, height: 190)] {
                let picture = RingPicture.make(shape: points, size: size, count: 5, best: 3, style: .saved, verdicts: index.map { $0 == 1 ? .slower : .even },
                                               most: index.map { $0 == 1 }, reversed: reversed)
                XCTAssertTrue(picture.isOpen)
                XCTAssertEqual(picture.parts.filter(\.isMost).count, 1)
                XCTAssertTrue(picture.parts.contains(where: \.isBack))
                let box = try XCTUnwrap(picture.markBox(CGSize(width: 38, height: 24)), "\(size) \(reversed)")
                XCTAssertTrue(CGRect(origin: .zero, size: size).contains(box))
                XCTAssertGreaterThanOrEqual(RouteRace.gap(box, try XCTUnwrap(picture.rings.last).points), 6)
            }
        }
    }

    /// Der Arbeitsweg aus den Beispielen füllt die Breite: Auch neben dem ersten Kilometer am linken Rand ist Platz für „km 1“.
    func testErsterKilometerAmBildrandHatSeinenNamen() throws {
        let way = DemoData.timed(DemoData.line(from: (47.995, 7.842), to: (48.040, 7.930), meters: 11_200), secPerKm: 144), index = RouteBook.splitIndex(way, every: 1000)
        for size in [CGSize(width: 370, height: 300), CGSize(width: 370, height: 260), CGSize(width: 343, height: 200), CGSize(width: 288, height: 170)] {
            let picture = RingPicture.make(shape: way, size: size, count: 5, best: 3, style: .saved, verdicts: index.map { $0 == 0 ? .slower : .even }, most: index.map { $0 == 0 })
            XCTAssertNotNil(picture.markBox(CGSize(width: 40, height: 25)), "\(size)")
        }
    }

    // MARK: Kleine Zeichen und Namen

    /// Auf „Heute“ und unter „Runden“ dasselbe Zeichen: ein grüner Ring, außen der letzte Lauf in Tinte.
    func testKleineZeichenZeigenDenLetztenLauf() {
        for style in [RingStyle.mini, .list] {
            for count in [2, 5, 60] {
                let rings = RingLayout(count: count, best: 0, style: style).rings
                XCTAssertEqual(rings.filter(\.isBest).count, 1)
                XCTAssertEqual(rings.last?.isNewest, true)
                XCTAssertGreaterThan(style.newest ?? 0, style.ring)
            }
        }
        XCTAssertEqual(RingLayout(count: 60, best: 0, style: .mini).rings.count, 4)
    }

    func testLangerNameSchicktKeineZweiBuchstabenWeiter() {
        let name = "Rheinuferpromenade", full = TextWidth.of(name, "Jost-Medium", 17)
        XCTAssertEqual(Hyphens.size(of: name, in: full + 5), 17)
        let small = Hyphens.size(of: name, in: full * 0.93)
        XCTAssertLessThan(small, 17)
        XCTAssertGreaterThanOrEqual(small, 15.3)
        XCTAssertLessThanOrEqual(TextWidth.of(name, "Jost-Medium", small), full * 0.93)
        XCTAssertEqual(Hyphens.size(of: name, in: full * 0.7), 17, "dann wird getrennt")
        XCTAssertEqual(Hyphens.size(of: "Große Seerunde über den Kirchberg und zurück", in: full * 0.93), 17)
    }

    /// Hinweis ohne Plus in einer Zeile, auch auf dem schmalsten iPhone, und der Speicherfehler hat in jeder Sprache einen ersten Satz.
    func testKurzeTexteInAllenSprachen() throws {
        for code in LanguageChoice.codes {
            let path = try XCTUnwrap(Bundle.main.path(forResource: "Localizable", ofType: "strings", inDirectory: nil, forLocalization: code))
            let texts = try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String])
            XCTAssertLessThanOrEqual(TextWidth.of(try XCTUnwrap(texts["rec.livePlus"]), "Jost-Medium", 15) + 60, 288, code)
            XCTAssertNotNil(texts["sum.save.failed"]?.range(of: ". "), code)
            for key in ["best.short", "sum.skip", "sum.unsure"] { XCTAssertFalse((texts[key] ?? "").isEmpty, "\(code) \(key)") }
        }
    }
}
