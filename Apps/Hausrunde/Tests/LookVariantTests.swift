import CoreGraphics
import SwiftData
import XCTest
import PhotoCore
@testable import Hausrunde

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, der letzte Lauf gegen die Bestzeit und das Bild zur Frage nach der neuen Runde.
@MainActor
final class LookVariantTests: XCTestCase {
    /// Platz auf dem iPhone und dem iPhone SE, über den Balken.
    private let places: [CGSize] = [CGSize(width: 361, height: 230), CGSize(width: 343, height: 192)]
    private let words = DuelPicture.Words(big: 142, small: 131)

    private func shape(_ meters: Double, _ wobble: Double, _ seed: Double) -> [GeoPoint] {
        RouteBook.shape(of: DemoData.timed(DemoData.loop(center: (47.990, 7.860), meters: meters, wobble: wobble, seed: seed), secPerKm: 310))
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

    // MARK: Letzter Lauf gegen die Bestzeit

    /// Dieselbe Seerunde, neueste zuerst; `fits`: wie jeder Lauf zur Runde passt.
    private func lake(_ paces: [Double], fits: [RouteFit]? = nil) -> (route: HomeRoute, runs: [Activity]) {
        let loop = DemoData.loop(center: (47.990, 7.860), meters: 7400, wobble: 0.22, seed: 1)
        let home = HomeRoute(name: "Seerunde", sport: .run, length: 7400, shape: RouteBook.shape(of: DemoData.timed(loop, secPerKm: 310)))
        let runs: [Activity] = paces.enumerated().map { i, pace in
            let points = DemoData.timed(loop, secPerKm: pace)
            let one = Activity(start: Date(timeIntervalSince1970: 1_790_000_000 - Double(i) * 86_400), sport: .run, distance: RouteMath.length(points),
                               moving: points.last?.time ?? 0, routeID: home.id, points: points)
            one.fitRaw = (fits?[i] ?? .whole).rawValue
            return one
        }
        return (route: home, runs: runs)
    }

    private func duel(_ data: (route: HomeRoute, runs: [Activity])) -> RouteDuel {
        RouteDuel.of(data.route, runs: data.runs, best: Library.best(of: data.route, in: data.runs))
    }

    func testSlowerRunShowsGapAndMeters() throws {
        let data = lake([315, 310, 320])
        let one = duel(data)
        XCTAssertEqual(one.state, .behind)
        XCTAssertTrue(one.isSlower)
        XCTAssertEqual(one.big, Units.gap(RouteMath.shownGap(data.runs[0].moving, data.runs[1].moving)))
        XCTAssertEqual(one.lastTime, RouteMath.durationText(data.runs[0].moving))
        XCTAssertTrue(one.ownLine(.run).hasSuffix(one.lastTime), "die Linie des letzten Laufs trägt seine Zeit")
        XCTAssertEqual(one.withoutTime.ownLine(.run), T("duel.last.run"))
        XCTAssertFalse(one.big.contains(one.lastTime) || one.small.contains(one.lastTime), "keine Zahl doppelt")
        XCTAssertTrue(one.spoken(.run, isDark: false).contains(one.lastTime), "VoiceOver nennt sie auch")
        // 37 s bei 5:15 je km sind rund 115 m.
        let left = try XCTUnwrap(one.left)
        XCTAssertGreaterThan(left, 95)
        XCTAssertLessThan(left, 135)
        XCTAssertFalse(one.reversed)
        XCTAssertNil(one.withoutMeters.left)
        XCTAssertTrue(one.spoken(.run, isDark: false).contains(RouteDuel.metersText(left)), "VoiceOver nennt die Meter der Balken")
        XCTAssertTrue(one.caption(.run, isDark: true).contains(T("duel.white")), "im Dunkeln ist der Ring weiß")
        XCTAssertFalse(one.caption(.run, isDark: true).contains(T("duel.black")))
    }

    func testBestOnlyAndUncomparedRuns() {
        let best = duel(lake([308, 310, 320]))
        XCTAssertEqual(best.state, .best)
        XCTAssertGreaterThan(best.gain ?? 0, 10)
        XCTAssertTrue(best.lastTime.isEmpty, "sie ist die Bestzeit und steht schon groß da")
        XCTAssertNil(best.left)
        // Ein Satz sagt alles: neue Bestzeit, durch den letzten Lauf, um so viel. Farben erklärt er nicht, es gibt nur eine Linie.
        let gain: String = Units.gapPlain(best.gain ?? 0)
        XCTAssertEqual(best.caption(.run, isDark: false), T("duel.best.run.gain", gain))
        XCTAssertEqual(best.caption(.ride, isDark: false), T("duel.best.gain", gain))
        let only = duel(lake([310]))
        XCTAssertEqual(only.state, .only)
        XCTAssertNil(only.gain)
        let short = duel(lake([300, 310], fits: [.shorter, .whole]))
        XCTAssertEqual(short.state, .apart, "eine Abkürzung ist kein Vergleich, auch wenn sie schneller war")
        XCTAssertFalse(short.showsLast)
        XCTAssertFalse(short.isSlower)
        let none = duel(lake([300, 310], fits: [.shorter, .longer]))
        XCTAssertEqual(none.state, .open)
        XCTAssertTrue(none.big.isEmpty)
        XCTAssertTrue(none.spoken(.run, isDark: false).hasPrefix(T("duel.open")))
        XCTAssertEqual(RouteDuel.upperFirst("zuletzt kürzer"), "Zuletzt kürzer")
    }

    /// Die Balken sind im Maßstab der Runde: 1,7 km fehlen sichtbar mehr als 100 m, und ein kleiner Rückstand verschwindet nicht.
    func testBarsAreTrueToTheLap() throws {
        for width in [335.0, 353, 400] as [CGFloat] {
            let near: CGFloat = width - LapScale.here(width, share: 100 / 7400), far: CGFloat = width - LapScale.here(width, share: 1700 / 7400)
            XCTAssertEqual(near, LapScale.least, accuracy: 0.01)
            XCTAssertEqual(far, width * 1700 / 7400, accuracy: 0.01)
            XCTAssertEqual(width - LapScale.here(width, share: 3400 / 7400), 2 * far, accuracy: 0.01, "doppelt so weit ist doppelt so lang")
            XCTAssertEqual(LapScale.here(width, share: 1), 0, accuracy: 0.01)
        }
        // Wo der Name in den Balken soll, hat er dort auch Platz.
        for share in [0.01, 0.23, 0.6] {
            let width: CGFloat = LapScale.width(for: 180, share: share)
            XCTAssertGreaterThanOrEqual(LapScale.here(width, share: share), 179.9)
        }
        let little = duel(lake([315, 310, 320])), much = duel(lake([400, 310, 320]))
        XCTAssertEqual(little.share, try XCTUnwrap(little.left) / 7400, accuracy: 0.002)
        XCTAssertGreaterThan(much.share, 5 * little.share)
    }

    /// Die Meter stehen nur da, wenn die Spur sie sicher hergibt.
    func testMetersNeedASoundTrack() throws {
        let points = DemoData.timed(DemoData.loop(center: (47.990, 7.860), meters: 7400, wobble: 0.22, seed: 1), secPerKm: 315)
        let total = try XCTUnwrap(points.last?.time)
        XCTAssertNotNil(RouteDuel.metersLeft(points, at: total - 36, total: total))
        XCTAssertNil(RouteDuel.metersLeft(points, at: total - 36, total: total + 60), "die Spur endet vor der Uhr")
        XCTAssertNil(RouteDuel.metersLeft(points, at: total + 1, total: total))
        XCTAssertNil(RouteDuel.metersLeft([], at: 10, total: 20))
        var paused = points
        paused[paused.count - 3].gap = true
        XCTAssertNil(RouteDuel.metersLeft(paused, at: total - 36, total: total), "Pause vor dem Ziel")
        let sparse: [GeoPoint] = Array(points.dropLast(30)) + [points[points.count - 1]]
        XCTAssertNil(RouteDuel.metersLeft(sparse, at: total - 36, total: total), "Loch in der Spur")
        let claimed = lake([315, 310], fits: [.shorter, .whole])
        claimed.runs[0].ownWhole = true
        let one = duel(claimed)
        XCTAssertEqual(one.state, .behind)
        XCTAssertNil(one.left, "nur nach eigener Angabe die ganze Runde")
        XCTAssertEqual(RouteDuel.metersText(93), "90 m")
        XCTAssertEqual(RouteDuel.metersText(1_710), "\(Units.distance(1_710)) \(Units.distanceUnit)")
    }

    // MARK: Bild

    /// Überall gestartet, in beide Richtungen: Alles bleibt im Bild, und die Zahl liegt frei vom Ring; die Runde bleibt ganz.
    func testNumberKeepsClearOfTheRing() {
        let round = shape(7400, 0.22, 1)
        for size in places {
            for part in [0, 0.25, 0.5, 0.75] as [Double] {
                let from = Int(part * Double(round.count - 1))
                let moved: [GeoPoint] = Array(round[from...]) + Array(round.dropFirst().prefix(from))
                for reversed in [false, true] {
                    let made = DuelPicture.make(shape: moved, size: size, showsLast: true, left: 90, reversed: reversed, words: words)
                    let field = CGRect(origin: .zero, size: size).insetBy(dx: -0.5, dy: -0.5)
                    XCTAssertTrue(made.best.allSatisfy { field.contains($0) } && made.last.allSatisfy { field.contains($0) })
                    XCTAssertTrue(made.rest.isEmpty, "90 m sind auf der Runde nicht zu sehen")
                    guard let box = made.words else { continue }
                    XCTAssertTrue(field.contains(box))
                    XCTAssertGreaterThanOrEqual(RouteRace.gap(box, made.best), 8.9)
                }
            }
            let usual = DuelPicture.make(shape: round, size: size, showsLast: true, left: 90, reversed: false, words: words)
            XCTAssertNotNil(usual.words, "die Zahl steht in der Runde")
            XCTAssertGreaterThanOrEqual(usual.bigSize, 42)
        }
    }

    func testFarBehindIsShownOnTheLoop() throws {
        let made = DuelPicture.make(shape: shape(7400, 0.22, 1), size: places[1], showsLast: true, left: 1_700, reversed: false, words: words)
        XCTAssertGreaterThan(made.rest.count, 10)
        XCTAssertEqual(made.last.last, made.rest.first)
        let share: CGFloat = DuelPicture.length(made.rest) / (DuelPicture.length(made.rest) + DuelPicture.length(made.last))
        XCTAssertEqual(share, 1_700 / 7_400, accuracy: 0.05)
        let best = DuelPicture.make(shape: shape(7400, 0.22, 1), size: places[1], showsLast: false, left: nil, reversed: false, words: words)
        XCTAssertTrue(best.last.isEmpty && best.rest.isEmpty)
    }

    /// Hin und auf demselben Weg zurück, von A nach B, und Wörter, die nirgends hineinpassen.
    func testLinesWithoutRoomInside() {
        let out: [GeoPoint] = (0...80).map { meters(Double($0) * 25, 20 * sin(Double($0) / 9)) }
        for line in [out + out.dropLast().reversed(), out] {
            for left in [nil, 60, 900] as [Double?] {
                let made = DuelPicture.make(shape: line, size: places[1], showsLast: true, left: left, reversed: false, words: words)
                XCTAssertGreaterThan(made.best.count, 1)
                XCTAssertGreaterThan(made.last.count, 1)
                XCTAssertNil(made.words, "in einer Linie ist kein Platz")
                XCTAssertGreaterThan(made.bigSize, 30)
                XCTAssertTrue(made.last.allSatisfy { $0.y <= places[1].height - DuelPicture.line + 0.5 }, "die Zeile darunter bleibt frei")
                XCTAssertTrue(made.rest.isEmpty)
            }
        }
        let wide = DuelPicture.make(shape: shape(7400, 0.22, 1), size: places[1], showsLast: true, left: 90, reversed: false,
                                    words: DuelPicture.Words(big: 200, small: 600))
        XCTAssertNil(wide.words)
        XCTAssertLessThanOrEqual(200 * wide.bigSize / 56 + 10 + 600 * wide.smallSize / 17, places[1].width + 10)
        XCTAssertTrue(DuelPicture.make(shape: [], size: places[0], showsLast: true, left: nil, reversed: false, words: nil).best.isEmpty)
    }

    func testGoalTextOfTheWeek() {
        XCTAssertEqual(TodayView.goalText(WeekBand(kmPerDay: [30, 0, 0, 0, 0, 0, 0], goalKm: 30), today: .now), T("today.goal.done"))
        XCTAssertTrue(TodayView.goalText(WeekBand(kmPerDay: [15.6, 0, 0, 0, 0, 0, 0], goalKm: 30), today: .now).contains(Units.distance(14.4 * Units.unitMeters)))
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
                let near: CGFloat = inner.map { RouteRace.gap(CGRect(origin: $0, size: .zero), outer) }.min() ?? 0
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
