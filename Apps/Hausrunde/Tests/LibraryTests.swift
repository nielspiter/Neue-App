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
        XCTAssertGreaterThanOrEqual(RouteVerdict.faster.width, RouteVerdict.slower.width + 2, "auch ohne Farbe zu unterscheiden")
        XCTAssertGreaterThanOrEqual(RouteVerdict.slower.width, RouteVerdict.even.width + 2)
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
        XCTAssertNil(Library.target(for: route, activities: [full, short], without: full.id), "eine Abkürzung ist nie Bestzeit einer anderen Einheit")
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

    /// H1: Umwege und Abkürzungen verschieben weder Rundenlänge noch Bestzeit; eine dauerhaft geänderte Strecke zählt.
    func testUmwegeUndAbkuerzungenVerfaelschenNichts() {
        func best(_ measured: Double, _ runs: [(Double, Double)]) -> (length: Double, time: Double?) {
            let route = HomeRoute(name: "Ost", sport: .run, length: measured, shape: [])
            let all = runs.enumerated().map { i, run in
                Activity(start: Date(timeIntervalSince1970: Double(i) * 86_400), sport: .run, distance: run.0, moving: run.1, routeID: route.id)
            }
            // Die Reihenfolge in der Liste darf nichts ändern, nur das Datum zählt.
            XCTAssertEqual(Library.best(of: route, in: all.reversed())?.moving, Library.best(of: route, in: all)?.moving)
            return (Library.length(of: route, in: all), Library.best(of: route, in: all)?.moving)
        }
        let full = [(5000.0, 1500.0), (5000.0, 1480.0)]
        func cut(_ n: Int) -> [(Double, Double)] { Array(repeating: (4800, 1440), count: n) }
        // Die beiden Reihen aus der Prüfung.
        XCTAssertEqual(best(5000, full + [(5400, 1620)]).time, 1480)
        XCTAssertEqual(best(5000, full + cut(3)).time, 1480)
        // Verschiedene Umwege, dazwischen immer wieder die ganze Runde.
        XCTAssertEqual(best(5000, full + [(5400, 1620), (5250, 1590), (5000, 1510), (4700, 1400), (5480, 1650)]).time, 1480)
        XCTAssertEqual(best(5000, full + cut(4) + [(5000, 1490)] + cut(4)).time, 1480)
        // Fünfmal in Folge gleich anders: Die Strecke ist geändert. Eine einzelne alte Runde ändert sie nicht zurück, fünf schon.
        XCTAssertEqual(best(5000, full + cut(5)).length, 4800)
        XCTAssertEqual(best(5000, full + cut(5) + [(5000, 1490)]).length, 4800)
        XCTAssertEqual(best(5000, full + cut(5) + Array(repeating: (5000, 1470), count: 5)).time, 1470)
        XCTAssertEqual(best(5000, full + Array(repeating: (5300, 1600), count: 5)).time, 1600, "länger geworden: die kurze alte Zeit zählt nicht mehr")
        // Der Umweg stand am Anfang: Er bestimmt die Länge nicht auf Dauer.
        XCTAssertEqual(best(5400, [(5000, 1500), (5400, 1620), (5000, 1480), (5000, 1490)]).time, 1480)
        XCTAssertEqual(best(5000, [(5400, 1620), (5000, 1500)]).time, 1500)
        // Sehr wenige Einheiten.
        XCTAssertEqual(best(5000, []).length, 5000)
        XCTAssertNil(best(5000, []).time)
        XCTAssertEqual(best(5000, [(4950, 1490)]).time, 1490)
        // GPS schwankt um 1 %: jede ganze Runde zählt, die Abkürzung um 8 % nie.
        let shaky = [5040.0, 4960, 5010, 4975, 5050, 4955, 5000, 5030].enumerated().map { ($0.element, 1500 - Double($0.offset)) }
        XCTAssertEqual(best(4960, shaky).time, 1493)
        XCTAssertEqual(best(4960, shaky + [(4600, 1380), (4600, 1375)]).time, 1493)
    }

    /// Der Abstand passt immer zu den beiden Zeiten, die danebenstehen.
    func testAbstandAusDenAngezeigtenSekunden() throws {
        XCTAssertEqual(RouteMath.durationText(2418.6), "40:19")
        XCTAssertEqual(RouteMath.durationText(2383.4), "39:43")
        XCTAssertEqual(Units.gap(RouteMath.shownGap(2418.6, 2383.4)), "+36 s")
        let route = HomeRoute(name: "See", sport: .run, length: 7400, shape: [])
        let best = Activity(start: .distantPast, sport: .run, distance: 7400, moving: 2383.4, routeID: route.id)
        let last = Activity(start: .now, sport: .run, distance: 7400, moving: 2418.6, routeID: route.id)
        let target = try XCTUnwrap(Library.target(for: route, activities: [best, last], without: last.id))
        XCTAssertEqual(Library.gap(moving: last.moving, distance: last.distance, to: target), 36)
        XCTAssertTrue(Library.lastText(last, best: best, length: 7400).contains("+36 s"))
    }

    /// H3: VoiceOver sagt bei einer Abkürzung dasselbe wie die Zeile, keine Zeit, die schneller klingt als die Bestzeit.
    func testVorlesenNenntDieAbkuerzung() {
        let route = HomeRoute(name: "Ost", sport: .run, length: 5000, shape: [])
        let full = Activity(start: .distantPast, sport: .run, distance: 5000, moving: 1500, routeID: route.id)
        let short = Activity(start: .now, sport: .run, distance: 4500, moving: 1395, routeID: route.id)
        let text = Library.spoken(route, in: [full, short])
        XCTAssertTrue(text.contains("25:00") && text.contains(T("routes.last.short")), text)
        XCTAssertFalse(text.contains("23:15"), text)
    }

    /// H4: Der angefangene letzte Kilometer heißt überall nach seiner Länge.
    func testLetzterAbschnittHeisstNachSeinerLaenge() {
        let pts = track(4500, secPerKm: 310)
        XCTAssertEqual(SummaryView.splitName(3, points: pts), "\(Units.distanceUnit) 4")
        XCTAssertEqual(SummaryView.splitName(4, points: pts), "\(Units.distance(500)) \(Units.distanceUnit)")
        XCTAssertEqual(SummaryView.splitName(4, points: track(5000, secPerKm: 310)), "\(Units.distanceUnit) 5")
    }

    /// Ringe: einer je Lauf, höchstens sechs, und genau einer für die Bestzeit, auch wenn sie lange her ist.
    func testRingeJeLauf() {
        let runs = (0..<9).map { _ in UUID() }
        XCTAssertEqual(GrowthRings.rings(runs: Array(runs.prefix(2)), best: runs[0]), [true, false])
        XCTAssertEqual(GrowthRings.rings(runs: runs, best: runs[8]), [false, false, false, false, false, true])
        XCTAssertEqual(GrowthRings.rings(runs: runs, best: runs[1]), [true, false, false, false, false, false])
        XCTAssertEqual(GrowthRings.rings(runs: [], best: nil), [])
        XCTAssertEqual(GrowthRings.rings(runs: runs, best: nil).count, 6)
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
