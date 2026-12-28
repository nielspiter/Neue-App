import XCTest
import SwiftUI
import PhotoCore
@testable import Hausrunde

/// Runde 14: ungenauer erster Ort und GPS-Ausreißer unterwegs, „Bestzeit“ direkt am Ring, Menüleiste mit gleich großen Wörtern.
@MainActor
final class Runde14Tests: XCTestCase {
    private typealias Spot = (x: Double, y: Double)

    // MARK: Strecken

    /// Punkte alle 3 m, wie bei einem Ort je Sekunde.
    private func line(_ corners: [Spot]) -> [Spot] {
        var out: [Spot] = [corners[0]]
        for (a, b) in zip(corners, corners.dropFirst()) {
            let steps = max(1, Int((hypot(b.x - a.x, b.y - a.y) / 3.3).rounded()))
            for k in 1...steps {
                let f = Double(k) / Double(steps)
                out.append((x: a.x + (b.x - a.x) * f, y: a.y + (b.y - a.y) * f))
            }
        }
        return out
    }

    private var ring: [Spot] { line([(x: 0, y: 0), (x: 900, y: 0), (x: 900, y: 1200), (x: -600, y: 1200), (x: -600, y: 0), (x: 0, y: 0)]) }
    private var street: [Spot] { line([(x: 0, y: 0), (x: 2400, y: 0), (x: 0, y: 0)]) }
    private var across: [Spot] { line([(x: 0, y: 0), (x: 1500, y: 0), (x: 1500, y: 1200), (x: 2700, y: 1200)]) }

    private func geo(_ p: Spot, _ time: Double) -> GeoPoint {
        GeoPoint(lat: 47.99 + p.y / 111_195, lon: 7.85 + p.x / (111_195 * cos(47.99 * Double.pi / 180)), time: time)
    }

    /// 5:00 je km, der erste Ort nach `late` Sekunden. `error`: So weit (m) liegt der erste Ort in Laufrichtung daneben, nach 4 s stimmt das GPS
    /// (`slowly`: Der Fehler wird alle 4 s auf gut ein Drittel kleiner).     /// `spike`: Nach 600 m liegt ein Ort so weit quer zum Weg. Orte unter 3 m Abstand fallen weg wie im Aufzeichner.
    private func track(_ line: [Spot], late: Double = 0, error: Double = 0, slowly: Bool = false, spike: Double = 0, pace: Double = 0.3) -> [GeoPoint] {
        var out: [GeoPoint] = [], way = 0.0, hasSpike = false
        for (i, p) in line.enumerated() {
            if i > 0 { way += hypot(p.x - line[i - 1].x, p.y - line[i - 1].y) }
            let time = way * pace
            guard time >= late else { continue }
            let next = line[min(i + 1, line.count - 1)], last = line[max(i - 1, 0)], long = max(hypot(next.x - last.x, next.y - last.y), 0.001)
            let ahead = (x: (next.x - last.x) / long, y: (next.y - last.y) / long), off = error * (slowly ? exp(-(time - late) / 4) : max(0, 1 - (time - late) / 4))
            var at = (x: p.x + ahead.x * off, y: p.y + ahead.y * off)
            if spike != 0, !hasSpike, way >= 600 {
                hasSpike = true
                at = (x: p.x - ahead.y * spike, y: p.y + ahead.x * spike)
            }
            let point = geo(at, time)
            if let before = out.last, before.distance(to: point) < 3 { continue }
            out.append(point)
        }
        return out
    }

    private func gaps(_ run: [GeoPoint], _ best: [GeoPoint]) -> (all: [Double], isUnsure: Bool) {
        var rival = Rival(best: best, total: best.last?.time ?? 0), out: [Double] = []
        for p in run {
            rival.advance(to: p)
            if let gap = rival.gap(elapsed: p.time) { out.append(gap) }
        }
        return (all: out, isUnsure: rival.isUnsure)
    }

    // MARK: Y1

    /// Gleich gelaufen, nur der erste Ort liegt 25 m vor oder hinter der Haustür: überall höchstens 3 s, und nie „Ohne Abstand“.
    func testUngenauerErsterOrtAufDemRundweg() {
        for late in [1.0, 3, 7] {
            for (error, slowly) in [(-25.0, false), (25, false), (-25, true), (25, true)] {
                let run = track(ring, late: late, error: error, slowly: slowly), seen = gaps(run, track(ring)), label = "GPS nach \(late) s, \(error) m, \(slowly)"
                XCTAssertFalse(seen.isUnsure, label)
                XCTAssertGreaterThan(seen.all.count, run.count - 30, label)
                XCTAssertLessThanOrEqual(seen.all.map(abs).max() ?? 99, 3, label)
                XCTAssertEqual(seen.all.last ?? 99, 0, accuracy: 1, label)
            }
        }
    }

    /// Wer wirklich 60 m weiter vorn oder hinten startet, bekommt nicht die Haustür: Der Abstand bleibt 0, statt um den Weg dazwischen daneben zu liegen.
    func testVersetzterStartBleibtErkannt() {
        let count = ring.count - 1
        for steps in [-18, 18] {
            let moved = (0...count).map { ring[(($0 + steps) % count + count) % count] }, seen = gaps(track(moved), track(ring))
            XCTAssertFalse(seen.isUnsure)
            XCTAssertLessThanOrEqual(seen.all.map(abs).max() ?? 99, 3, "\(steps)")
        }
    }

    // MARK: Y2

    /// Ein einziger Ort 30 m quer zum Weg: kein Sprung ab 4 s, nirgends 5 s daneben, im Ziel richtig.
    func testEinAusreisserSchiebtDieZahlNicht() {
        for (name, way) in [("Rundweg", ring), ("hin und zurück", street), ("A nach B", across)] {
            for spike in [-30.0, 20, 30] {
                let seen = gaps(track(way, spike: spike), track(way)).all, label = "\(name), \(spike) m"
                XCTAssertLessThan(zip(seen, seen.dropFirst()).map { abs($1 - $0) }.max() ?? 99, 4, label)
                XCTAssertLessThan(seen.map(abs).max() ?? 99, 5, label)
                XCTAssertEqual(seen.last ?? 99, 0, accuracy: 1, label)
            }
        }
    }

    /// Die Grenze für Ausreißer bremst niemanden, der wirklich schneller ist: doppelt so schnell gelaufen steht im Ziel genau der halbe Weg an Zeit da.
    func testDoppeltSoSchnellBleibtRichtig() {
        for way in [ring, street, across] {
            let best = track(way, pace: 0.6), seen = gaps(track(way), best).all
            XCTAssertEqual(seen.last ?? 99, -(best.last?.time ?? 0) / 2, accuracy: 1)
            XCTAssertLessThan(zip(seen, seen.dropFirst()).map { abs($1 - $0) }.max() ?? 99, 2)
        }
    }
    // ENDE RECHNEN

    // MARK: E1

    /// „Bestzeit“ steht nach dem Speichern bei jedem genannten Kilometer im Bild: frei vom Ring und von „km 6“, mit einem kurzen Strich genau auf den grünen Ring.
    func testBestzeitStehtAmRing() throws {
        let lake = RouteBook.shape(of: DemoData.timed(DemoData.loop(center: (47.990, 7.860), meters: 7400, wobble: 0.22, seed: 1), secPerKm: 312))
        let way = DemoData.timed(DemoData.line(from: (47.995, 7.842), to: (48.040, 7.930), meters: 11_200), secPerKm: 144)
        for (name, shape, kms) in [("Seerunde", lake, 7), ("Arbeitsweg", way, 11)] {
            for (count, best) in [(2, 0), (6, 4), (60, 58)] {
                for size in [CGSize(width: 370, height: 300), CGSize(width: 343, height: 200), CGSize(width: 288, height: 170)] {
                    if count == 60, size.height < 180 { continue }
                    for km in 0..<kms {
                        let marks = RouteBook.verdicts((0...kms).map { $0 == km }, along: shape, reversed: false, scale: 1, every: 1000), label = "\(name), \(count), km \(km + 1), \(size)"
                        let picture = RingPicture.make(shape: shape, size: size, count: count, best: best, style: .saved, verdicts: marks.map { $0 ? .slower : .even }, most: marks)
                        let mark = picture.markBox(CGSize(width: 40, height: 25))
                        let place = try XCTUnwrap(picture.bestPlace(CGSize(width: 53, height: 19), beside: mark), label)
                        XCTAssertTrue(CGRect(origin: .zero, size: size).contains(place.box), label)
                        XCTAssertGreaterThanOrEqual(RouteRace.gap(place.box, try XCTUnwrap(picture.rings.last).points), 6, label)
                        XCTAssertFalse(mark?.intersects(place.box) ?? false, label)
                        let green = try XCTUnwrap(picture.rings.first(where: \.isBest)).points
                        XCTAssertLessThan(green.map { hypot($0.x - place.foot.x, $0.y - place.foot.y) }.min() ?? 99, 0.5, label)
                        XCTAssertLessThan(hypot(place.edge.x - place.foot.x, place.edge.y - place.foot.y), 60, label)
                    }
                }
            }
        }
    }

    /// Der Strich von „Bestzeit“ kreuzt den letzten Lauf an einer grauen Stelle, sonst hieße das grüne oder rote Stück darunter scheinbar „Bestzeit“.
    func testBestzeitStehtNichtAnEinemFarbigenStueck() throws {
        let lake = RouteBook.shape(of: DemoData.timed(DemoData.loop(center: (47.990, 7.860), meters: 7400, wobble: 0.22, seed: 1), secPerKm: 312))
        let kms: [RouteVerdict] = [.slower, .faster, .even, .even, .slower, .slower, .faster, .even]
        let marks = RouteBook.verdicts(kms, along: lake, reversed: false, scale: 1, every: 1000)
        let most = RouteBook.verdicts(kms.indices.map { $0 == 5 }, along: lake, reversed: false, scale: 1, every: 1000)
        for size in [CGSize(width: 370, height: 300), CGSize(width: 370, height: 240), CGSize(width: 343, height: 200), CGSize(width: 288, height: 170)] {
            let picture = RingPicture.make(shape: lake, size: size, count: 6, best: 4, style: .saved, verdicts: marks, most: most)
            let place = try XCTUnwrap(picture.bestPlace(CGSize(width: 53, height: 19), beside: picture.markBox(CGSize(width: 40, height: 25))), "\(size)")
            func away(_ part: RingPicture.Part) -> CGFloat {
                part.points.map { p in (0...12).map { hypot(place.foot.x + (place.edge.x - place.foot.x) * CGFloat($0) / 12 - p.x, place.foot.y + (place.edge.y - place.foot.y) * CGFloat($0) / 12 - p.y) }.min() ?? 99 }.min() ?? 99
            }
            XCTAssertGreaterThan(picture.parts.filter { $0.verdict != .even }.map(away).min() ?? 99, 4, "\(size)")
        }
    }
    // ENDE BILD

    /// Schwarz bleibt der Strecke: „gleich“ ist auf dem Ring grau, und alle drei Wertungen haben verschiedene Farben.
    func testGleichIstNichtSchwarz() {
        XCTAssertEqual(RouteVerdict.even.line, S.ring)
        XCTAssertEqual(Set([RouteVerdict.even, .faster, .slower].map(\.line)).count, 3)
        XCTAssertFalse([RouteVerdict.even, .faster, .slower, .unknown].map(\.line).contains(S.ink))
        XCTAssertEqual(RouteVerdict.faster.width(isMost: false), RouteVerdict.slower.width(isMost: false))
    }

    // MARK: E2

    /// Die Herkunft steht nur da, wenn die Einheit nicht auf dem iPhone aufgezeichnet wurde; auf schmalen iPhones steht die Länge davor.
    func testHerkunftNurWennSieAbweicht() {
        let own = Activity(start: .now, sport: .run, distance: 5000, moving: 1500)
        let other = Activity(start: .now, sport: .run, distance: 5000, moving: 1500, source: .health)
        XCTAssertEqual(HistoryView.kind(own), Sport.run.title)
        XCTAssertEqual(HistoryView.kind(own, way: "5,0 km"), Sport.run.title + " · 5,0 km")
        XCTAssertEqual(HistoryView.kind(other), Sport.run.title + " · " + T("source.health"))
    }

    // MARK: E5

    /// Auch auf 320 pt und bei größter Schrift passen alle vier Wörter in jeder Sprache nebeneinander, lesbar groß; ohne Home-Strich bleiben 6 pt frei.
    func testWoerterDerMenueleistePassen() throws {
        for code in ["de", "en", "es", "fr", "it", "nl", "pl", "pt"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj")), bundle = try XCTUnwrap(Bundle(path: path))
            let words = ["tab.today", "tab.routes", "tab.history", "tab.me"].map { bundle.localizedString(forKey: $0, value: nil, table: nil) }
            for width in [320.0, 375, 402] as [CGFloat] {
                for wanted in [9, 11, 40] as [CGFloat] {
                    let size = PageTabs.wordSize(words, width: width, wanted: wanted), label = "\(code), \(width), \(wanted)"
                    XCTAssertGreaterThanOrEqual(size, 10.5, label)
                    XCTAssertLessThanOrEqual(size, 13, label)
                    let widest = words.map { ($0 as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: .semibold)]).width }.max() ?? 0
                    XCTAssertLessThanOrEqual(widest, (width - 16) / 4, label)
                }
            }
        }
        XCTAssertEqual(PageTabs.air(strip: 0), 6)
        XCTAssertEqual(PageTabs.air(strip: 34), 0)
    }
}
