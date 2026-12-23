import XCTest
@testable import Hausrunde

/// Bestzeit, Auswertung je Kilometer, Preise und Beispieldaten.
@MainActor
final class LibraryTests: XCTestCase {
    private func track(_ meters: Double, secPerKm: Double) -> [GeoPoint] {
        stride(from: 0.0, through: meters, by: 10).map { GeoPoint(lat: 47.99 + $0 / 111_195, lon: 7.85, time: $0 / 1000 * secPerKm) }
    }

    /// N4: Eine abgekürzte Runde ist keine Bestzeit.
    func testKuerzereRundeIstKeineBestzeit() {
        let route = HomeRoute(name: "Ost", sport: .run, length: 5000, shape: track(5000, secPerKm: 300))
        let full = Activity(start: .now, sport: .run, distance: 5000, moving: 1500, routeID: route.id, points: track(5000, secPerKm: 300))
        let short = Activity(start: .now, sport: .run, distance: 4500, moving: 1395, routeID: route.id, points: track(4500, secPerKm: 310))
        XCTAssertEqual(Library.best(of: route, in: [full, short])?.id, full.id)
        XCTAssertEqual(Library.target(for: route, activities: [short, full])?.bestTime, 1500)
        let gps = Activity(start: .now, sport: .run, distance: 4930, moving: 1480, routeID: route.id)
        XCTAssertEqual(Library.best(of: route, in: [full, short, gps])?.id, gps.id, "2 % sind GPS-Ungenauigkeit")
        XCTAssertEqual(Library.best(of: route, in: [short])?.id, short.id, "nur eine kürzere: besser als keine")
    }

    func testAbschnitteFuerDieFarben() {
        let pts = track(2500, secPerKm: 300)
        let index = RouteBook.splitIndex(pts, every: 1000)
        XCTAssertEqual(index.count, pts.count)
        XCTAssertEqual(index.first, 0)
        XCTAssertEqual(index[150], 1)
        XCTAssertEqual(index.last, 2)
        XCTAssertEqual(RouteVerdict.of(-6), .faster)
        XCTAssertEqual(RouteVerdict.of(1.4), .even)
        XCTAssertEqual(RouteVerdict.of(6), .slower)
        XCTAssertEqual(RouteVerdict.of(nil), .even)
        XCTAssertEqual(RouteVerdict.faster.width, RouteVerdict.slower.width, "beide Farben gleich stark")
        XCTAssertEqual(RouteResult.weakest([3, -9, 4, nil]), 2, "der langsamste, nicht der auffälligste")
        XCTAssertEqual(RouteResult.weakest([1, -9, -3]), 1, "keiner langsamer: der schnellste")
        XCTAssertNil(RouteResult.weakest([nil, nil]))
    }

    /// M1: Wer abkürzt, bekommt keinen Abstand zur Bestzeit, in beide Richtungen.
    func testAbkuerzungHatKeinenAbstand() throws {
        let route = HomeRoute(name: "Ost", sport: .run, length: 5000, shape: track(5000, secPerKm: 300))
        let full = Activity(start: .now, sport: .run, distance: 5000, moving: 1500, routeID: route.id, points: track(5000, secPerKm: 300))
        let short = Activity(start: .now, sport: .run, distance: 4500, moving: 1395, routeID: route.id, points: track(4500, secPerKm: 310))
        // Vor dem Speichern (die Runde kennt nur die ganze) und danach.
        let before = try XCTUnwrap(Library.target(for: route, activities: [full]))
        XCTAssertNil(Library.gap(moving: 1395, distance: 4500, to: before))
        let after = try XCTUnwrap(Library.target(for: route, activities: [full, short], without: short.id))
        XCTAssertNil(Library.gap(moving: short.moving, distance: short.distance, to: after))
        // Die ganze Runde gegen eine abgekürzte wäre genauso falsch.
        let turned = try XCTUnwrap(Library.target(for: route, activities: [full, short], without: full.id))
        XCTAssertNil(Library.gap(moving: full.moving, distance: full.distance, to: turned))
        // Gegenbeispiele: ganze Runde, auch 1 % kürzer gemessen, behält ihren Abstand.
        XCTAssertEqual(Library.gap(moving: 1512, distance: 4950, to: before), 12)
        XCTAssertEqual(Library.gap(moving: 1490, distance: 5080, to: before), -10)
    }

    /// M2: Eine zu lang gemessene erste Einheit darf spätere Bestzeiten nicht aussperren.
    func testZuLangeErsteMessungSperrtKeineBestzeit() {
        let route = HomeRoute(name: "Ost", sport: .run, length: 5150, shape: track(5150, secPerKm: 303))
        func run(_ meters: Double, _ moving: Double) -> Activity {
            Activity(start: .now, sport: .run, distance: meters, moving: moving, routeID: route.id)
        }
        let first = run(5150, 1560), all = [first, run(5000, 1500), run(5000, 1480), run(5000, 1510)]
        XCTAssertEqual(Library.best(of: route, in: all)?.moving, 1480)
        XCTAssertEqual(Library.best(of: route, in: all + [run(4500, 1395)])?.moving, 1480, "die Abkürzung zählt weiter nicht")
        XCTAssertEqual(Library.best(of: route, in: [run(5000, 1500), run(4500, 1395), run(4500, 1390)])?.moving, 1500)
        XCTAssertEqual(Library.length(of: route, in: []), 5150)
    }

    /// Der letzte Teilkilometer wird mit derselben Strecke verglichen, nicht mit einem ganzen Kilometer.
    func testLetzterTeilkilometer() {
        let rows = RouteBook.compareSplits(today: track(4500, secPerKm: 310), best: track(5000, secPerKm: 300), every: 1000)
        XCTAssertEqual(rows.count, 5)
        XCTAssertEqual(rows[4].today, 155, accuracy: 1)
        XCTAssertEqual(rows[4].best ?? 0, 150, accuracy: 1)
        // Umgekehrt: Die Bestzeit-Spur endet kurz vor dem vollen Kilometer.
        let full = RouteBook.compareSplits(today: track(5000, secPerKm: 310), best: track(4960, secPerKm: 300), every: 1000)
        XCTAssertEqual(full[4].best ?? 0, 300, accuracy: 2)
        // Weit über das Ende der Bestzeit hinaus: kein Vergleich.
        XCTAssertNil(RouteBook.compareSplits(today: track(3000, secPerKm: 310), best: track(2100, secPerKm: 300), every: 1000)[2].best)
        XCTAssertNil(RouteBook.compareSplits(today: track(3000, secPerKm: 310), best: [], every: 1000)[0].best)
    }

    /// Die Lupe verdeckt die Runde nicht und bleibt im Bild, auch an einer geraden Strecke.
    func testLupeLiegtNebenDerLinie() throws {
        let size = CGSize(width: 361, height: 280), r: CGFloat = 58
        let lake = DemoData.timed(DemoData.loop(center: (47.99, 7.86), meters: 7400, wobble: 0.22, seed: 1), secPerKm: 312)
        let way = DemoData.timed(DemoData.line(from: (47.995, 7.842), to: (48.040, 7.930), meters: 11_200), secPerKm: 143)
        for pts in [lake, way] {
            let place = try XCTUnwrap(RouteGlyph.projector(pts, in: size, inset: RouteResult.inset))
            let line = pts.map(place)
            for share in [0.1, 0.35, 0.5, 0.65, 0.9] {
                let at = line[Int(Double(line.count) * share)]
                let c = RouteLens.center(at: at, line: line, size: size, radius: r)
                XCTAssertTrue(c.x >= r && c.x <= size.width - r && c.y >= r && c.y <= size.height - r)
                XCTAssertLessThan(line.filter { hypot($0.x - c.x, $0.y - c.y) < r }.count, line.count / 10, "Stelle \(share)")
                XCTAssertGreaterThan(hypot(at.x - c.x, at.y - c.y), r)
            }
        }
    }

    /// Der Preis steht im Fragebogen, mit Gratis-Tagen nur, wenn es sie gibt.
    func testPreisImFragebogen() {
        XCTAssertTrue(StartFragen.priceLine("24,99 €", period: T("core.period.year"), trialDays: 7).contains("7"))
        let plain = StartFragen.priceLine("24,99 €", period: T("core.period.year"), trialDays: 0)
        XCTAssertTrue(plain.contains("24,99 €"))
        XCTAssertFalse(plain.contains("7"))
    }

    func testFingerTrifftDenKilometer() throws {
        let pts = DemoData.timed(DemoData.loop(center: (47.99, 7.86), meters: 7400, wobble: 0.22, seed: 1), secPerKm: 312)
        let index = RouteBook.splitIndex(pts, every: 1000), size = CGSize(width: 361, height: 280)
        let place = try XCTUnwrap(RouteGlyph.projector(pts, in: size, inset: RouteResult.inset))
        for km in 0..<7 {
            let middle = try XCTUnwrap(pts.indices.first { index[$0] == km }) + 50
            XCTAssertEqual(RouteResult.hit(place(pts[middle]), points: pts, index: index, size: size), km)
        }
    }

    /// Geteilt wird nur, was außerhalb der Schutzzone liegt.
    func testSchutzzoneImFarbigenBild() throws {
        let pts = track(3000, secPerKm: 300)
        let shown = try XCTUnwrap(PrivacyZone.range(pts))
        XCTAssertGreaterThanOrEqual(pts[0].distance(to: pts[shown.lowerBound]), 200)
        XCTAssertGreaterThanOrEqual(pts[pts.count - 1].distance(to: pts[shown.upperBound]), 200)
    }

    func testKleingedrucktesNenntTagUndBetrag() {
        let today = Date(timeIntervalSince1970: 1_797_900_000)
        let text = PlusView.terms(price: "24,99 €", isYear: true, trialDays: 7, today: today)
        XCTAssertTrue(text.contains("24,99 €"))
        let day = Calendar.current.date(byAdding: .day, value: 7, to: today)!
        XCTAssertTrue(text.contains(day.formatted(.dateTime.day().month(.wide).year().locale(LanguageChoice.locale))))
        XCTAssertFalse(PlusView.terms(price: "3,99 €", isYear: false, trialDays: 0, today: today).contains(T("plus.try", 7)))
    }

    /// Die Beispielrunde ist mal schneller, mal langsamer als die Bestzeit (sonst zeigt die Auswertung nichts).
    func testBeispielrundeIstGemischt() {
        let shape = DemoData.loop(center: (47.99, 7.86), meters: 7400, wobble: 0.22, seed: 1)
        let best = DemoData.timed(shape, secPerKm: 310.3)
        let last = DemoData.timed(shape, secPerKm: 312, perKm: [1.02, 0.97, 0.99, 1.0, 1.04, 1.07, 0.98, 1.0])
        let kinds = RouteBook.compareSplits(today: last, best: best, every: 1000).map { split in RouteVerdict.of(split.best.map { split.today - $0 }) }
        XCTAssertTrue(kinds.contains(.faster))
        XCTAssertTrue(kinds.contains(.slower))
        XCTAssertTrue(kinds.contains(.even))
        XCTAssertGreaterThan(last.last?.time ?? 0, best.last?.time ?? 0)
    }
}
