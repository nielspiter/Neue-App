import Foundation
import SwiftData

/// Nur für automatische Bildschirmfotos in der CI (`-seedDemo YES`): erfundene Einheiten der letzten Wochen.
@MainActor
enum DemoData {
    static var requested: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }

    /// Vergleich frei wie mit Plus. `-shotFree YES` zeigt die Fassung ohne Plus.
    static var unlocked: Bool { requested && shot("shotFree") == nil }

    /// Startargument für ein Bildschirmfoto; in der App aus dem App Store immer nil.
    nonisolated static func shot(_ key: String) -> String? {
        #if DEBUG
        return UserDefaults.standard.string(forKey: key)
        #else
        return nil
        #endif
    }

    /// Bildschirmfoto „gerade gespeichert“: Die Einheit öffnet sich mit ihrem neuen Ring.
    static var showsNewRing: Bool {
        requested && ["saved", "best", "way"].contains(UserDefaults.standard.string(forKey: "shotOpen") ?? "")
    }

    static let lakeID = UUID(uuidString: "6B1E6F0A-0000-4000-8000-000000000001")!
    static let hillID = UUID(uuidString: "6B1E6F0A-0000-4000-8000-000000000002")!
    static let commuteID = UUID(uuidString: "6B1E6F0A-0000-4000-8000-000000000003")!

    static func seedIfRequested(context: ModelContext) {
        #if DEBUG
        // Belegbild „erster Tag“: Beispieldaten der vorigen Bilder entfernen.
        if UserDefaults.standard.bool(forKey: "shotEmpty") { Library.deleteAll(context: context) }
        // Belegbild „erste Strecke ist da“, nur für diesen Start (nichts wird gespeichert).
        if shot("shotFirst") != nil {
            context.autosaveEnabled = false
            add(context, loop(center: (47.990, 7.860), meters: 5000, wobble: 0.22, seed: 1), start: day(-1, 9), sport: .run, secPerKm: 329, route: nil)
        }
        #endif
        #if DEBUG
        // Die drei Läufe zur Frage „neue Runde?“, die eigene Angabe, viele Läufe und lange Namen gehören nur auf ihr eigenes Bild, und die Namen der
        // Runden zur Sprache des Bilds: Hat das vorige Bild etwas verändert, beginnt dieses mit frischen Beispielen.
        if requested {
            let extras = ["shotOffer", "shotClaim", "shotMany", "shotNames", "shotLate", "shotShort", "shotDuel"].filter { shot($0) != nil }
            let state = LanguageChoice.effective + " " + extras.joined(separator: " ")
            let before = UserDefaults.standard.string(forKey: "shotState")
            if !extras.isEmpty || before != state { Library.deleteAll(context: context) }
            UserDefaults.standard.set(state, forKey: "shotState")
        }
        #endif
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
        // Auch der letzte Weg zur Arbeit ist je Kilometer verschieden schnell: Belegbild der offenen Strecke.
        add(context, commute, start: day(-5, 7), sport: .ride, secPerKm: 144.5, route: commuteID,
            perKm: [1.06, 0.96, 0.98, 1.05, 1, 0.94, 1, 1.05, 0.98, 0.98, 1.0, 1.0])
        for (d, h, pace) in [(-6, 17, 142.9), (-12, 7, 146), (-13, 17, 149), (-19, 7, 147)] as [(Int, Int, Double)] {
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
        let short = shortcut(loop(center: (47.990, 7.860), meters: 7400, wobble: 0.22, seed: 1), saving: 500)
        for (d, pace) in [(-1, 316.0), (-3, 319), (-5, 322)] as [(Int, Double)] {
            let pts = timed(short, secPerKm: pace)
            let run = Activity(start: day(d, 18), sport: .run, distance: RouteMath.length(pts), moving: pts.last?.time ?? 0,
                               ascent: RouteBook.ascent(pts), routeID: lake.id, points: pts)
            run.fitRaw = RouteFit.shorter.rawValue
            context.insert(run)
        }
        lake.offer = 6900
    }

    /// Dieselbe Runde mit einer Abkürzung quer hinüber: So viele Meter fehlen.
    static func shortcut(_ shape: [(Double, Double, Double)], saving meters: Double) -> [(Double, Double, Double)] {
        let pts = shape.map { GeoPoint(lat: $0.0, lon: $0.1) }
        var reached = [0.0]
        for i in 1..<pts.count { reached.append(reached[i - 1] + pts[i - 1].distance(to: pts[i])) }
        var best: (from: Int, to: Int, around: Double)?
        for a in stride(from: 20, to: pts.count - 60, by: 4) {
            for b in stride(from: a + 10, to: pts.count - 20, by: 4) {
                let around = reached[b] - reached[a]
                guard around - pts[a].distance(to: pts[b]) >= meters else { continue }
                if around < best?.around ?? .infinity { best = (from: a, to: b, around: around) }
                break
            }
        }
        guard let best else { return shape }
        let a = shape[best.from], b = shape[best.to], steps = max(2, Int(pts[best.from].distance(to: pts[best.to]) / 10))
        let across: [(Double, Double, Double)] = (1..<steps).map { k in
            let f = Double(k) / Double(steps)
            return (a.0 + (b.0 - a.0) * f, a.1 + (b.1 - a.1) * f, a.2 + (b.2 - a.2) * f)
        }
        return Array(shape[...best.from]) + across + Array(shape[best.to...])
    }

    /// Bildschirmfotos schwieriger Fälle, nur für diesen Start (nichts wird gespeichert): sehr viele Läufe und lange Namen.
    static func showExtremes(context: ModelContext) {
        guard ["shotMany", "shotNames", "shotLate", "shotShort", "shotDuel"].contains(where: { shot($0) != nil }) else { return }
        context.autosaveEnabled = false
        let runs = ((try? context.fetch(FetchDescriptor<Activity>())) ?? []).filter { $0.routeID == lakeID }
        if shot("shotLate") != nil, let last = runs.max(by: { $0.start < $1.start }) {
            // 60 m weiter auf der Runde gestartet, das GPS kam nach 12 s.
            let pts = last.points, count = pts.count - 1
            var time = 0.0, moved: [GeoPoint] = []
            for k in 0...count {
                let i = (k + 6) % count
                if k > 0 { time += pts[(k + 5) % count + 1].time - pts[(k + 5) % count].time }
                moved.append(GeoPoint(lat: pts[i].lat, lon: pts[i].lon, time: time, altitude: pts[i].altitude))
            }
            replace(last, moved.filter { $0.time >= 12 })
        }
        if shot("shotShort") != nil, let best = runs.min(by: { $0.moving < $1.moving }) { replace(best, Array(best.points.dropLast(6))) }
        if let state = shot("shotDuel") { showDuel(state, runs.sorted { $0.start > $1.start }, context: context) }
        let routes = (try? context.fetch(FetchDescriptor<HomeRoute>())) ?? []
        if shot("shotMany") != nil {
            let lake = loop(center: (47.990, 7.860), meters: 7400, wobble: 0.22, seed: 1)
            for i in 0..<54 { add(context, lake, start: day(-44 - 7 * i, 9), sport: .run, secPerKm: 328 + Double(i % 9), route: lakeID) }
            let hill = loop(center: (47.982, 7.878), meters: 5100, wobble: 0.35, seed: 2)
            for i in 0..<11 { add(context, hill, start: day(-40 - 7 * i, 7), sport: .run, secPerKm: 338 + Double(i % 5), route: hillID) }
        }
        if shot("shotNames") != nil {
            routes.first { $0.id == lakeID }?.name = "Große Seerunde über den Kirchberg und zurück"
            routes.first { $0.id == commuteID }?.name = "Rheinuferpromenade"
            routes.first { $0.id == hillID }?.name = "Kirchberg-Schleife am Abend"
        }
    }

    /// „Heute“ neu: letzter Lauf ist Bestzeit (`best`), war kürzer (`short`), der einzige (`one`), weit zurück (`far`), oder keine ganze Runde (`open`).
    private static func showDuel(_ state: String, _ runs: [Activity], context: ModelContext) {
        guard let last = runs.first else { return }
        /// Derselbe Lauf in dieser Zeit.
        func retime(_ seconds: Double) {
            let factor = seconds / max(last.moving, 1)
            let points: [GeoPoint] = last.points.map { p in
                var out = p
                out.time *= factor
                return out
            }
            replace(last, points)
        }
        switch state {
        case "best": retime(2_371)
        case "far": retime(3_108)
        case "short": last.fitRaw = RouteFit.shorter.rawValue
        case "open": for run in runs { run.fitRaw = RouteFit.shorter.rawValue }
        case "one": for run in runs.dropFirst() { context.delete(run) }
        default: break
        }
    }

    private static func replace(_ run: Activity, _ points: [GeoPoint]) {
        run.pointsData = try? JSONEncoder().encode(points)
        run.distance = RouteMath.length(points)
        run.moving = points.last?.time ?? 0
    }

    /// Ziel und Zwischenstand für das Bildschirmfoto der Aufzeichnung (+10 s nach 4,6 km, mit `-shotRecord` auch davor, weit dahinter oder ohne Abstand).
    static func recordingSnapshot(context: ModelContext) -> (RouteTarget, [GeoPoint])? {
        let routes = (try? context.fetch(FetchDescriptor<HomeRoute>())) ?? []
        let all = (try? context.fetch(FetchDescriptor<Activity>())) ?? []
        guard let lake = routes.first(where: { $0.id == lakeID }), let target = Library.target(for: lake, activities: all) else { return nil }
        let slower = shot("shotRecord") == "vorn" ? -2.3 : (shot("shotRecord") == "weit" ? 160 : 2.3)
        let path = timed(loop(center: (47.990, 7.860), meters: 7400, wobble: 0.22, seed: 1), secPerKm: 310.3 + slower)
        if shot("shotRecord") == "spaet" {
            // 80 m weiter auf der Runde gestartet, das GPS kam nach 12 s: kein Abstand.
            let lap = loop(center: (47.990, 7.860), meters: 7400, wobble: 0.22, seed: 1), moved = Array(lap[8...]) + Array(lap[1...8])
            return (target, timed(moved, secPerKm: 312.6).filter { $0.time >= 12 && $0.time <= 312.6 * 4.62 })
        }
        let sofar = Array(path.prefix { $0.time <= (310.3 + slower) * 4.62 })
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
