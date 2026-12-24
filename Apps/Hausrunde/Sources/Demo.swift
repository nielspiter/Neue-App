import Foundation
import SwiftData

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES`): erfundene Einheiten der letzten Wochen.
@MainActor
enum DemoData {
    static var requested: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }

    /// Bildschirmfoto „gerade gespeichert“: Die Einheit öffnet sich mit ihrem neuen Ring.
    static var showsNewRing: Bool {
        requested && !UserDefaults.standard.bool(forKey: "shotOffer") && ["saved", "best"].contains(UserDefaults.standard.string(forKey: "shotOpen") ?? "")
    }

    static let lakeID = UUID(uuidString: "6B1E6F0A-0000-4000-8000-000000000001")!
    static let hillID = UUID(uuidString: "6B1E6F0A-0000-4000-8000-000000000002")!
    static let commuteID = UUID(uuidString: "6B1E6F0A-0000-4000-8000-000000000003")!

    static func seedIfRequested(context: ModelContext) {
        #if DEBUG
        // Belegbild „erster Tag“: Beispieldaten der vorigen Bilder entfernen.
        if UserDefaults.standard.bool(forKey: "shotEmpty") { Library.deleteAll(context: context) }
        #endif
        // Die drei Läufe zur Frage „neue Runde?“ gehören nur auf ihr eigenes Bild.
        if requested, !UserDefaults.standard.bool(forKey: "shotOffer"),
           ((try? context.fetch(FetchDescriptor<HomeRoute>())) ?? []).contains(where: { $0.offer != nil }) { Library.deleteAll(context: context) }
        guard requested, ((try? context.fetchCount(FetchDescriptor<Activity>())) ?? 0) == 0 else { return }
        if UserDefaults.standard.object(forKey: Prefs.goalKey) == nil { Prefs.weekGoalKm = 30 }
        let lake = loop(center: (47.990, 7.860), meters: 7400, wobble: 0.22, seed: 1)
        let hill = loop(center: (47.982, 7.878), meters: 5100, wobble: 0.35, seed: 2)
        let commute = line(from: (47.995, 7.842), to: (48.040, 7.930), meters: 11_200)
        let first = [HomeRoute(id: lakeID, name: T("demo.route.lake"), sport: .run, length: 7400,
                                 created: day(-60), shape: RouteBook.shape(of: timed(lake, secPerKm: 310))),
                     HomeRoute(id: hillID, name: T("demo.route.hill"), sport: .run, length: 5100,
                                 created: day(-50), shape: RouteBook.shape(of: timed(hill, secPerKm: 327))),
                     HomeRoute(id: commuteID, name: T("demo.route.commute"), sport: .ride, length: 11_200,
                                 created: day(-45), shape: RouteBook.shape(of: timed(commute, secPerKm: 143)))]
        for route in first {
            route.rule = HomeRoute.currentRule
            context.insert(route)
        }

        // (Tage zurück, Stunde, Runde, Tempo s/km)
        // Die letzte Seerunde ist je Kilometer verschieden schnell, damit die Auswertung etwas zu zeigen hat.
        add(context, lake, start: day(-2, 9), sport: .run, secPerKm: 312, route: lakeID, perKm: [1.02, 0.97, 0.99, 1.0, 1.04, 1.07, 0.98, 1.0])
        let lakeRuns: [(Int, Int, Double)] = [(-9, 8, 310.3), (-16, 18, 318), (-23, 9, 321), (-30, 18, 324), (-37, 9, 327)]
        for (d, h, pace) in lakeRuns {
            add(context, lake, start: day(d, h), sport: .run, secPerKm: pace, route: lakeID)
        }
        for (d, h, pace) in [(-4, 7, 335.3), (-18, 7, 327.1), (-32, 18, 333.0)] as [(Int, Int, Double)] {
            add(context, hill, start: day(d, h), sport: .run, secPerKm: pace, route: hillID)
        }
        for (d, h, pace) in [(-5, 7, 144.5), (-6, 17, 142.9), (-12, 7, 146), (-13, 17, 149), (-19, 7, 147)] as [(Int, Int, Double)] {
            add(context, commute, start: day(d, h), sport: .ride, secPerKm: pace, route: commuteID)
        }
        // Freie Einheiten ohne Runde (eine heute, damit die Woche nie leer aussieht).
        add(context, loop(center: (47.991, 7.848), meters: 5000, wobble: 0.35, seed: 5), start: day(0, 6), sport: .run, secPerKm: 329, route: nil)
        add(context, loop(center: (47.996, 7.835), meters: 3200, wobble: 0.5, seed: 7), start: day(-3, 19), sport: .run, secPerKm: 332, route: nil)
        add(context, loop(center: (47.993, 7.852), meters: 1800, wobble: 0.4, seed: 9), start: day(-7, 12), sport: .walk, secPerKm: 739, route: nil)
        add(context, loop(center: (47.985, 7.82), meters: 10_400, wobble: 0.3, seed: 11), start: day(-25, 10), sport: .run, secPerKm: 334, route: nil)
        try? context.save()
    }

    /// Bildschirmfoto der Frage „Ist das deine neue Runde?“: drei kürzere Seerunden, nur für diesen Start (nichts wird gespeichert).
    static func showOffer(context: ModelContext) {
        context.autosaveEnabled = false
        guard let lake = ((try? context.fetch(FetchDescriptor<HomeRoute>())) ?? []).first(where: { $0.id == lakeID }) else { return }
        let short = loop(center: (47.990, 7.860), meters: 6900, wobble: 0.22, seed: 1)
        for (d, pace) in [(-1, 316.0), (-3, 319), (-5, 322)] as [(Int, Double)] {
            let pts = timed(short, secPerKm: pace)
            let run = Activity(start: day(d, 18), sport: .run, distance: RouteMath.length(pts), moving: pts.last?.time ?? 0,
                               ascent: RouteBook.ascent(pts), routeID: lake.id, points: pts)
            run.fitRaw = RouteFit.shorter.rawValue
            context.insert(run)
        }
        lake.offer = 6900
    }

    /// Ziel und Zwischenstand für das Bildschirmfoto der Aufzeichnung (+12 s nach 4,62 km).
    static func recordingSnapshot(context: ModelContext) -> (RouteTarget, [GeoPoint])? {
        let routes = (try? context.fetch(FetchDescriptor<HomeRoute>())) ?? []
        let all = (try? context.fetch(FetchDescriptor<Activity>())) ?? []
        guard let lake = routes.first(where: { $0.id == lakeID }), let target = Library.target(for: lake, activities: all) else { return nil }
        let path = timed(loop(center: (47.990, 7.860), meters: 7400, wobble: 0.22, seed: 1), secPerKm: 312.6)
        let sofar = Array(path.prefix { $0.time <= 1443 })
        return (target, sofar)
    }

    // MARK: Spuren erzeugen

    private static func day(_ offset: Int, _ hour: Int = 9) -> Date {
        let cal = Calendar.current
        let base = cal.date(byAdding: .day, value: offset, to: .now) ?? .now
        return cal.date(bySettingHour: hour, minute: 12, second: 0, of: base) ?? base
    }

    private static func add(_ context: ModelContext, _ shape: [(Double, Double, Double)], start: Date, sport: Sport,
                            secPerKm: Double, route: UUID?, perKm: [Double] = []) {
        let pts = timed(shape, secPerKm: secPerKm, perKm: perKm)
        let a = Activity(start: start, sport: sport, distance: RouteMath.length(pts), moving: pts.last?.time ?? 0,
                         ascent: RouteBook.ascent(pts), routeID: route, points: pts)
        context.insert(a)
    }

    /// Zeiten vergeben: Tempo mit leichtem Auf und Ab (Anstieg langsamer).
    static func timed(_ shape: [(Double, Double, Double)], secPerKm: Double, perKm: [Double] = []) -> [GeoPoint] {
        var out: [GeoPoint] = []
        var t = 0.0, dist = 0.0
        for (i, p) in shape.enumerated() {
            if i > 0 {
                let a = GeoPoint(lat: shape[i - 1].0, lon: shape[i - 1].1)
                let b = GeoPoint(lat: p.0, lon: p.1)
                let climb = max(0, p.2 - shape[i - 1].2)
                let wave = 1 + 0.03 * sin(Double(i) / 37)
                let km = Int(dist / 1000)
                let own = km < perKm.count ? perKm[km] : 1
                dist += a.distance(to: b)
                t += a.distance(to: b) / 1000 * secPerKm * wave * own + climb * 1.5
            }
            out.append(GeoPoint(lat: p.0, lon: p.1, time: t, altitude: p.2))
        }
        return out
    }

    /// Geschlossene, unregelmäßige Runde mit Punkten etwa alle 10 m: (lat, lon, Höhe).
    static func loop(center: (Double, Double), meters: Double, wobble: Double, seed: Double) -> [(Double, Double, Double)] {
        let n = max(60, Int(meters / 10))
        func radius(_ a: Double) -> Double { 1 + wobble * sin(3 * a + seed) * 0.5 + wobble * 0.3 * cos(5 * a + seed) }
        // Umfang der Grundform bestimmen, dann auf die gewünschte Länge skalieren.
        var raw: [(Double, Double)] = []
        for k in 0...n {
            let a = Double(k) / Double(n) * 2 * .pi
            raw.append((radius(a) * cos(a), radius(a) * sin(a) * 0.7))
        }
        var perimeter = 0.0
        for k in 1..<raw.count { perimeter += hypot(raw[k].0 - raw[k - 1].0, raw[k].1 - raw[k - 1].1) }
        let scale = meters / perimeter
        let mLat = 1 / 111_195.0
        let mLon = 1 / (111_195.0 * cos(center.0 * .pi / 180))
        var out: [(Double, Double, Double)] = []
        for k in 0..<raw.count {
            let a = Double(k) / Double(n) * 2 * .pi
            let v = raw[k]
            out.append((center.0 + v.1 * scale * mLat, center.1 + v.0 * scale * mLon, 280 + 18 * sin(a + seed) + 6 * sin(4 * a)))
        }
        return out
    }

    static func line(from a: (Double, Double), to b: (Double, Double), meters: Double) -> [(Double, Double, Double)] {
        let n = max(60, Int(meters / 10))
        let raw: [GeoPoint] = (0...n).map { k in
            let f = Double(k) / Double(n)
            return GeoPoint(lat: a.0 + (b.0 - a.0) * f + 0.004 * sin(f * .pi), lon: a.1 + (b.1 - a.1) * f)
        }
        // Auf die genannte Länge strecken, damit dieselbe Strecke überall dieselbe Länge zeigt.
        let scale = meters / RouteMath.length(raw)
        return raw.enumerated().map { k, p in
            let f = Double(k) / Double(n)
            return (a.0 + (p.lat - a.0) * scale, a.1 + (p.lon - a.1) * scale, 260 + 25 * f + 4 * sin(f * 9))
        }
    }
}
