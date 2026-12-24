import XCTest
import SwiftData
import PhotoCore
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
        XCTAssertNil(Library.best(of: route, in: [short]), "eine Abkürzung ist nie Bestzeit der längeren Runde, auch nicht als einzige")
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
        XCTAssertEqual(RouteVerdict.of(3), .even)
        XCTAssertEqual(RouteVerdict.of(-3), .even)
        XCTAssertEqual(RouteVerdict.of(4), .slower)
        XCTAssertEqual(RouteVerdict.of(nil), .even)
        // Je größer der Abstand, desto dicker; „schneller“ und „langsamer“ unterscheidet ohne Farbe die dunkle Kante.
        XCTAssertEqual([0, 3, -3, 4, 9, -9, 10, 24, -12].map { RouteVerdict.width($0) }, [3, 3, 3, 4, 4, 4, 7, 7, 7])
        XCTAssertEqual(RouteVerdict.width(nil), 3)
        XCTAssertEqual(RouteResult.weakest([3, -9, 4, nil]), 2, "der langsamste, nicht der auffälligste")
        XCTAssertEqual(RouteResult.weakest([1, -9, -3]), 1, "keiner langsamer: der schnellste")
        XCTAssertNil(RouteResult.weakest([nil, nil]))
        XCTAssertEqual(RouteResult.highlight([5, -9, 2], total: -2), 1, "neue Bestzeit: der größte Gewinn")
        XCTAssertEqual(RouteResult.highlight([5, -9, 2], total: 4), 0)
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
        XCTAssertEqual(route.length, 5150)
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
        XCTAssertTrue(Library.lastText(last, best: best, on: route).contains("+36 s"))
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

    /// Ringe: einer je Lauf, höchstens zwölf, und genau einer für die Bestzeit, auch wenn sie lange her ist.
    func testRingeJeLauf() {
        let runs = (0..<15).map { _ in UUID() }
        XCTAssertEqual(GrowthRings.rings(runs: Array(runs.prefix(2)), best: runs[0]), [true, false])
        XCTAssertEqual(GrowthRings.rings(runs: Array(runs.prefix(6)), best: runs[4]), [false, false, false, false, true, false])
        XCTAssertEqual(GrowthRings.rings(runs: runs, best: runs[14]), Array(repeating: false, count: 11) + [true])
        XCTAssertEqual(GrowthRings.rings(runs: runs, best: runs[1]), [true] + Array(repeating: false, count: 11))
        XCTAssertEqual(GrowthRings.rings(runs: [], best: nil), [])
        XCTAssertEqual(GrowthRings.rings(runs: runs, best: nil).count, 12)
    }

    /// Die Zeit am grünen Ring passt bei jeder Streckenform ganz ins Bild und berührt keinen Ring.
    func testZeitAmGruenenRing() throws {
        let shapes = [DemoData.timed(DemoData.loop(center: (47.99, 7.86), meters: 7400, wobble: 0.22, seed: 1), secPerKm: 312),
                      DemoData.timed(DemoData.loop(center: (47.982, 7.878), meters: 5100, wobble: 0.35, seed: 2), secPerKm: 327),
                      DemoData.timed(DemoData.line(from: (47.995, 7.842), to: (48.040, 7.930), meters: 11_200), secPerKm: 143)]
        for (width, height) in [(361.0, 206.0), (343, 206), (288, 206), (288, 180)] {
            // 42 × 22 pt in der normalen, 58 × 26 pt in einer großen Schriftstufe.
            for text in [CGSize(width: 42, height: 22), CGSize(width: 58, height: 26)] {
                for points in shapes {
                    for rings in [[true], [false, true, false, false, false, false], Array(repeating: false, count: 11) + [true]] {
                        let size = CGSize(width: width, height: height), outer = GrowthRings.radius(rings.count - 1) + 1
                        let layout = GrowthRings.layout(points, rings: rings, text: text, in: size)
                        let place = try XCTUnwrap(RouteGlyph.projector(points, in: size, inset: layout.inset))
                        let box = try XCTUnwrap(layout.tag, "\(size) \(text) \(rings.count)").box
                        XCTAssertTrue(CGRect(origin: .zero, size: size).contains(box))
                        for p in points.map(place) {
                            XCTAssertGreaterThan(hypot(max(box.minX - p.x, 0, p.x - box.maxX), max(box.minY - p.y, 0, p.y - box.maxY)), outer)
                        }
                    }
                }
            }
        }
        XCTAssertNil(GrowthRings.tag(line: [.zero], rings: [false], text: .zero, in: CGSize(width: 100, height: 100)))
    }

    func testSatzErklaertDieRinge() {
        let six = TodayView.ringText(.run, runs: 6, hasBest: true)
        XCTAssertTrue(six.contains("6") && six.contains(T("today.rings.green")), six)
        XCTAssertFalse(TodayView.ringText(.run, runs: 1, hasBest: false).contains(T("today.rings.green")))
        let many = TodayView.ringText(.ride, runs: 20, hasBest: true)
        XCTAssertTrue(many.contains("20") && many.contains("12"), many)
    }

    /// Der Satz nennt den Abschnitt der Lupe und einen Bruch nur, wenn er stimmt.
    func testSatzZurAuswertung() {
        func say(_ gaps: [TimeInterval?], _ total: TimeInterval?, whole: Int = 9) -> String? {
            SummaryView.sentence(gaps: gaps, total: total, whole: whole, rest: "0,4")
        }
        let km6 = T("split.km", 6)
        XCTAssertEqual(say([8, -8, -2, 2, 14, 24, -2, 0], 36), T("sum.say.twothirds", km6))
        XCTAssertEqual(say([0, 0, 0, 0, 0, 18], 36), T("sum.say.half", km6))
        XCTAssertEqual(say([-20, 0, 0, 0, 0, 30], 10), T("sum.say.lost", km6), "mehr verloren als der Abstand: kein Bruch")
        XCTAssertEqual(say([5, -12, 0], -7), T("sum.say.won", T("split.km", 2)))
        XCTAssertEqual(say([5, -12, 0], nil), T("sum.say.lost", T("split.km", 1)))
        XCTAssertEqual(say([0, 9], 9, whole: 1), T("sum.say.lost", T("split.rest", "0,4", Units.distanceUnit)))
        XCTAssertNil(say([1, -2, 3], 2))
        XCTAssertNil(say([nil, nil], nil))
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

    /// Der Tag auf der Bezahlseite und der geplante Zeitpunkt sind derselbe, und danach bleibt Zeit zum Kündigen.
    func testErinnerungKommtAmAngezeigtenTag() async throws {
        let buy = try XCTUnwrap(Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 21, minute: 30)))
        for days in [2, 3, 7, 14] {
            let plan = try XCTUnwrap(TrialReminder.Plan(trialDays: days, from: buy))
            var sent: (id: String, date: Date, body: String)?
            await TrialReminder.schedule(plan) { id, date, _, body in sent = (id: id, date: date, body: body) }
            let mail = try XCTUnwrap(sent)
            let line = try XCTUnwrap(TrialReminder.line(trialDays: days, today: buy, promise: .sure))
            XCTAssertTrue(line.contains(TrialReminder.day(mail.date)), "\(line) gegen \(mail.date)")
            XCTAssertEqual(Calendar.current.dateComponents([.day], from: buy, to: mail.date).day, Reminders.trialReminderDay(trialDays: days))
            XCTAssertGreaterThanOrEqual(plan.end.timeIntervalSince(mail.date), 23 * 3600)
            if days > 2 { XCTAssertGreaterThan(plan.end.timeIntervalSince(mail.date), 46 * 3600) }
            // Die Mitteilung nennt den Tag der Abbuchung und den Weg zum Kündigen; die Bezahlseite nennt dieselben.
            let terms = PlusView.terms(price: "24,99 €", isYear: true, trialDays: days, today: buy)
            for part in [TrialReminder.day(plan.end), T("tab.me"), T("me.manage")] { XCTAssertTrue(mail.body.contains(part), mail.body) }
            for part in [T("tab.me"), T("me.manage")] { XCTAssertTrue(terms.contains(part), terms) }
        }
        XCTAssertNil(TrialReminder.line(trialDays: 7, today: buy, promise: .none), "ohne Mitteilungen wird nichts versprochen")
        XCTAssertNil(TrialReminder.line(trialDays: 0, today: buy, promise: .sure))
    }

    func testErinnerungFaelltBeiKuendigungUndWechselWeg() throws {
        let buy = Date(timeIntervalSince1970: 1_798_000_000)
        let end = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: 7, to: buy))
        XCTAssertEqual(TrialReminder.wanted(TrialReminder.Status(trialEnd: end, renews: true)), TrialReminder.Plan(trialDays: 7, from: buy), "derselbe Zeitpunkt wie beim Kauf")
        XCTAssertNil(TrialReminder.wanted(TrialReminder.Status(trialEnd: end, renews: false)), "gekündigt")
        XCTAssertNil(TrialReminder.wanted(TrialReminder.Status(trialEnd: nil, renews: true)), "schon bezahltes Abo")
        XCTAssertNil(TrialReminder.wanted(nil), "kein Abo")
    }

    /// „Heute“ bleibt über Mitternacht von Sonntag auf Montag offen: neue Woche, neues Ziel, neue schwarze Zeile im Verlauf.
    func testMitternachtBeginntDieNeueWoche() throws {
        let cal = WeekBand.isoCalendar
        let sunday = try XCTUnwrap(cal.date(from: DateComponents(year: 2026, month: 12, day: 20, hour: 23, minute: 50)))
        var clock = sunday
        let day = AppDay { clock }
        let runs = [Activity(start: sunday.addingTimeInterval(-7200), sport: .run, distance: 5000, moving: 1500)]
        XCTAssertGreaterThan(Library.weekBand(runs, weekOf: day.today).total, 1)
        let week = try XCTUnwrap(cal.dateInterval(of: .weekOfYear, for: sunday)?.start)
        XCTAssertTrue(HistoryView.isCurrent(week, today: day.today, calendar: cal))
        XCTAssertEqual(cal.component(.day, from: TodayView.weekEnd(day.today)), 20)
        clock = sunday.addingTimeInterval(1200)
        day.refresh()
        XCTAssertEqual(Library.weekBand(runs, weekOf: day.today).total, 0)
        XCTAssertFalse(HistoryView.isCurrent(week, today: day.today, calendar: cal))
        XCTAssertEqual(cal.component(.day, from: TodayView.weekEnd(day.today)), 27)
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

    // MARK: Runde 6

    /// Beide Wörter an den Ringen passen ins Bild, berühren weder einander noch einen Ring; das zum letzten Lauf steht rechts unter der Bestzeit.
    func testZuletztAmRing() throws {
        let shapes = [DemoData.timed(DemoData.loop(center: (47.99, 7.86), meters: 7400, wobble: 0.22, seed: 1), secPerKm: 312),
                      DemoData.timed(DemoData.loop(center: (47.982, 7.878), meters: 5100, wobble: 0.35, seed: 2), secPerKm: 327),
                      DemoData.timed(DemoData.line(from: (47.995, 7.842), to: (48.040, 7.930), meters: 11_200), secPerKm: 143)]
        for width in [343.0, 361] {
            for (kind, points) in shapes.enumerated() {
                for count in [6, 9, 12] {
                    let size = CGSize(width: width, height: 214), rings = [true] + Array(repeating: false, count: count - 1)
                    let layout = GrowthRings.layout(points, rings: rings, text: CGSize(width: 42, height: 22), note: CGSize(width: 90, height: 19), in: size)
                    let best = try XCTUnwrap(layout.tag).box, last = try XCTUnwrap(layout.note).box
                    XCTAssertFalse(best.insetBy(dx: -4, dy: -4).intersects(last))
                    XCTAssertGreaterThan(last.midX, width / 2)
                    XCTAssertGreaterThan(last.minY, best.maxY)
                    // Runden: untere Hälfte. Der gerade Weg endet rechts oben, dort steht das Wort neben dem Ziel.
                    if kind < 2 { XCTAssertGreaterThan(last.midY, 107) }
                    let place = try XCTUnwrap(RouteGlyph.projector(points, in: size, inset: layout.inset))
                    for box in [best, last] {
                        XCTAssertTrue(CGRect(origin: .zero, size: size).contains(box))
                        for p in points.map(place) {
                            XCTAssertGreaterThan(hypot(max(box.minX - p.x, 0, p.x - box.maxX), max(box.minY - p.y, 0, p.y - box.maxY)),
                                                 GrowthRings.radius(count - 1, of: count) + 1)
                        }
                    }
                }
            }
        }
        // Grüner und äußerster Ring berühren sich nicht.
        XCTAssertGreaterThanOrEqual(GrowthRings.radius(5, of: 6) - GrowthRings.radius(4, of: 6), 1.75 + 1.75 + 1)
        XCTAssertEqual(GrowthRings.parts([.even, .even, .slower, .slower, .faster]), [0...2, 2...4])
        XCTAssertTrue(TodayView.ringText(.run, runs: 6, hasBest: true, colored: true).contains(T("today.rings.outer")))
    }

    /// Bezahlseite: Das Bild hängt nur an der Höhe, die Lupe liegt ganz in der Runde und lässt die Linie rundum frei.
    func testBildDerBezahlseiteStehtInJederSpracheGleich() throws {
        for height in [96.0, 150] as [CGFloat] {
            let size = CGSize(width: PlusPicture.width(height), height: height), lens = PlusPicture.lens(height)
            let place = try XCTUnwrap(RouteGlyph.projector(RouteGlyph.sample, in: size, inset: 7))
            let middle = CGPoint(x: size.width / 2, y: size.height / 2)
            let away: [CGFloat] = RouteGlyph.sample.map { p in
                let at = place(p)
                return hypot(at.x - middle.x, at.y - middle.y)
            }
            let nearest = away.min() ?? 0
            XCTAssertGreaterThan(nearest, lens + 2.5 + 1, "\(height): Linie und Lupe berühren sich")
            // Kreuz 44 pt, 8 pt Luft, Bild, und für die Wörter bleiben auch auf dem kleinsten iPhone 60 pt.
            let words: CGFloat = height > 100 ? 80 : 60, room: CGFloat = height > 100 ? 361 : 288
            XCTAssertLessThanOrEqual(size.width + 68 + words, room)
        }
        XCTAssertTrue(PlusView.isShort(647))
        XCTAssertFalse(PlusView.isShort(759))
        XCTAssertFalse(PlusView.isShort(0))
    }

    /// D4: Der Knopf nennt, was nach den Gratis-Tagen kommt; ohne Gratis-Tage kein Versprechen.
    func testKnopfNenntDenPreis() {
        let year = PlusView.buttonCost(price: "24,99 €", isYear: true, trialDays: 7)
        XCTAssertEqual(year, T("plus.then", T("plus.amount.year", "24,99 €")))
        XCTAssertEqual(PlusView.buttonCost(price: "3,99 €", isYear: false, trialDays: 0), T("plus.amount.month", "3,99 €"))
    }

    /// R5: „Alle Einheiten löschen“ räumt Einheiten, Runden, die Sicherung und alle Dateien zum Teilen weg. Was bleibt, steht in `kept`.
    func testAllesLoeschenLaesstNurGenanntesUebrig() throws {
        let container = try ModelContainer(for: Activity.self, HomeRoute.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let context = container.mainContext, pts = track(5000, secPerKm: 300)
        let run = Activity(start: .now, sport: .run, distance: 5000, moving: 1500, points: pts)
        context.insert(run)
        context.insert(HomeRoute(name: "Ost", sport: .run, length: 5000, shape: pts))
        try context.save()
        RunDraft.save(Recording(sport: .run, start: .now, points: pts, moving: 1500, distance: 5000, target: nil))
        XCTAssertNotNil(RunDraft.load())
        let gpx = try XCTUnwrap(Export.gpx(run)), csv = try XCTUnwrap(Export.csv([run], routes: []))
        let old = FileManager.default.temporaryDirectory.appendingPathComponent("hausrunde-1.gpx")
        try Data("alt".utf8).write(to: old)
        let before = Set(UserDefaults.standard.dictionaryRepresentation().keys)

        Library.deleteAll(context: context, keepsDraft: true)
        XCTAssertNotNil(RunDraft.load(), "eine laufende Aufzeichnung bleibt")
        Library.deleteAll(context: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Activity>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<HomeRoute>()), 0)
        XCTAssertNil(RunDraft.load())
        for file in [gpx, csv, old] { XCTAssertFalse(FileManager.default.fileExists(atPath: file.path), file.lastPathComponent) }

        // Jeder eigene Schlüssel, der jetzt noch da ist, ist als bleibend benannt; nichts kam dazu.
        let after = Set(UserDefaults.standard.dictionaryRepresentation().keys)
        let own = after.filter { $0.hasPrefix("hr.") }
        XCTAssertTrue(own.subtracting(Library.kept).isEmpty, "\(own)")
        XCTAssertTrue(after.subtracting(before).allSatisfy { !$0.hasPrefix("hr.") || $0 == HealthLink.ignoredKey })
        XCTAssertNotEqual(T("me.delete.keeps"), "me.delete.keeps")
    }
}
