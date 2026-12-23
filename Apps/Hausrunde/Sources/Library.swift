import Foundation
import SwiftData

/// Speichern und Auswerten auf dem Gerät (SwiftData).
@MainActor
enum Library {
    /// Übliche Länge einer Runde, ohne Umwege und Abkürzungen (`RouteMath.usualLength`).
    static func length(of route: HomeRoute, in activities: [Activity]) -> Double {
        RouteMath.usualLength(measured: route.length,
                              runs: activities.filter { $0.routeID == route.id }.sorted { $0.start < $1.start }.map(\.distance))
    }

    /// Ganze Runde: höchstens 2 % kürzer (Ungenauigkeit des GPS). Wer weiter abkürzt, vergleicht sich nicht mit der Bestzeit.
    static func isWhole(_ distance: Double, of length: Double) -> Bool { distance > 0 && distance >= length * 0.98 }

    /// Bestzeit einer Runde: schnellste Einheit über die ganze Runde.
    static func best(of route: HomeRoute, in activities: [Activity], without: UUID? = nil) -> Activity? {
        // Was eine ganze Runde ist, hängt immer an allen Einheiten, auch wenn eine davon nicht mit verglichen wird.
        let length = length(of: route, in: activities)
        return activities.filter { $0.id != without && $0.routeID == route.id && isWhole($0.distance, of: length) }
            .min { $0.moving < $1.moving }
    }

    /// Abstand zur Bestzeit über die ganze Runde; nil, wenn eine der beiden Einheiten abgekürzt ist (dann wäre die Zahl falsch).
    static func gap(moving: TimeInterval, distance: Double, to target: RouteTarget) -> TimeInterval? {
        guard isWhole(distance, of: target.length) else { return nil }
        if target.best.count > 1, !isWhole(RouteMath.length(target.best), of: target.length) { return nil }
        return RouteMath.shownGap(moving, target.bestTime)
    }

    /// Letzte Einheit im Vergleich zur Bestzeit („zuletzt +36 s“). Wer abgekürzt hat, bekommt keinen Abstand zur ganzen Runde.
    static func lastText(_ last: Activity, best: Activity, length: Double) -> String {
        if last.id == best.id { return T("routes.last.best") }
        guard isWhole(last.distance, of: length) else { return T("routes.last.short") }
        return T("routes.last", Units.gap(RouteMath.shownGap(last.moving, best.moving)))
    }

    /// Eine Runde als Satz für VoiceOver, mit denselben Angaben, die in der Zeile zu sehen sind.
    static func spoken(_ route: HomeRoute, in activities: [Activity]) -> String {
        guard let best = best(of: route, in: activities), let last = runs(of: route, in: activities).first else { return route.name }
        return [route.name, T("today.best", RouteMath.durationText(best.moving)),
                lastText(last, best: best, length: length(of: route, in: activities))].joined(separator: ", ")
    }

    static func runs(of route: HomeRoute, in activities: [Activity]) -> [Activity] {
        activities.filter { $0.routeID == route.id }.sorted { $0.start > $1.start }
    }

    /// Ziel für die Aufzeichnung (Bestzeit-Ich) aus einer Runde. `without`: diese Einheit vergleicht sich nicht mit sich selbst.
    static func target(for route: HomeRoute, activities: [Activity], without: UUID? = nil) -> RouteTarget? {
        guard let best = best(of: route, in: activities, without: without) else { return nil }
        return RouteTarget(id: route.id, name: route.name, sport: route.sport, length: length(of: route, in: activities),
                           shape: route.shape, best: best.points, bestTime: best.moving)
    }

    static func targets(routes: [HomeRoute], activities: [Activity]) -> [RouteTarget] {
        routes.compactMap { target(for: $0, activities: activities) }
    }

    /// Speichert eine Aufzeichnung und ordnet sie einer Hausrunde zu (bestehend oder neu). Gibt die Einheit zurück.
    @discardableResult
    static func save(_ rec: Recording, context: ModelContext) -> Activity {
        let activity = Activity(start: rec.start, sport: rec.sport, distance: rec.distance, moving: rec.moving,
                                ascent: RouteBook.ascent(rec.points), points: rec.points)
        context.insert(activity)
        assign(activity, context: context, preferred: rec.target?.id)
        try? context.save()
        return activity
    }

    /// Hausrunden-Erkennung nach dem Speichern.
    static func assign(_ activity: Activity, context: ModelContext, preferred: UUID? = nil) {
        let routes = (try? context.fetch(FetchDescriptor<HomeRoute>())) ?? []
        let all = (try? context.fetch(FetchDescriptor<Activity>(sortBy: [SortDescriptor(\.start, order: .reverse)]))) ?? []
        let pts = activity.points
        // Auf einer Runde gestartet: passt die Spur wirklich, zählt sie dort.
        if let preferred, let r = routes.first(where: { $0.id == preferred }), RouteMatcher.isSameRoute(pts, r.shape) {
            activity.routeID = r.id
            return
        }
        let loose = all.filter { $0.routeID == nil && $0.id != activity.id }.prefix(200)
        let match = RouteBook.classify(
            points: pts, sport: activity.sport,
            routes: routes.map { RouteBook.RouteRef(id: $0.id, sport: $0.sport, shape: $0.shape) },
            loose: loose.map { RouteBook.TrackRef(id: $0.id, sport: $0.sport, points: $0.points) })
        switch match {
        case .route(let id):
            activity.routeID = id
        case .newRoute(let partner):
            let route = HomeRoute(name: defaultName(length: activity.distance, count: routes.count + 1),
                                  sport: activity.sport, length: activity.distance, shape: RouteBook.shape(of: pts))
            context.insert(route)
            activity.routeID = route.id
            all.first(where: { $0.id == partner })?.routeID = route.id
        case .none:
            break
        }
    }

    static func defaultName(length: Double, count: Int) -> String {
        T("route.default", count, Units.distance(length), Units.distanceUnit)
    }

    /// Kilometer je Tag einer Woche.
    static func weekBand(_ activities: [Activity], weekOf day: Date = .now) -> WeekBand {
        WeekBand.make(entries: activities.map { (date: $0.start, km: $0.distance / Units.unitMeters) },
                      weekOf: day, goalKm: Prefs.weekGoalKm)
    }

    /// Bestleistungen über alle Lauf-Einheiten (1 km, 5 km, 10 km, Halbmarathon) bzw. Rad (20 km, 40 km).
    static func personalBests(_ activities: [Activity], sport: Sport) -> [(meters: Double, time: TimeInterval)] {
        let distances: [Double] = sport == .ride ? [20_000, 40_000] : [1000, 5000, 10_000, 21_097.5]
        let mine = activities.filter { $0.sport == sport }
        return distances.compactMap { d in
            let times = mine.filter { $0.distance >= d }.compactMap { RouteBook.bestEffort($0.points, meters: d) }
            guard let t = times.min() else { return nil }
            return (meters: d, time: t)
        }
    }

    static func deleteAll(context: ModelContext) {
        HealthLink.ignore(((try? context.fetch(FetchDescriptor<Activity>())) ?? []).compactMap(\.healthID))
        try? context.delete(model: Activity.self)
        try? context.delete(model: HomeRoute.self)
        try? context.save()
    }
}

/// Export als GPX (eine Einheit) und CSV (alle), nur als Datei zum Teilen.
enum Export {
    static func gpx(_ a: Activity) -> URL? {
        let iso = ISO8601DateFormatter()
        var s = """
        <?xml version="1.0" encoding="UTF-8"?>
        <gpx version="1.1" creator="Lapio" xmlns="http://www.topografix.com/GPX/1/1">
        <trk><name>\(a.sport.rawValue) \(iso.string(from: a.start))</name><trkseg>

        """
        for p in a.points {
            if p.gap == true { s += "</trkseg><trkseg>\n" }
            let ele = p.altitude.map { "<ele>\(String(format: "%.1f", $0))</ele>" } ?? ""
            s += "<trkpt lat=\"\(String(format: "%.6f", p.lat))\" lon=\"\(String(format: "%.6f", p.lon))\">\(ele)<time>\(iso.string(from: a.start.addingTimeInterval(p.time)))</time></trkpt>\n"
        }
        s += "</trkseg></trk></gpx>\n"
        return write(s, name: "hausrunde-\(Int(a.start.timeIntervalSince1970)).gpx")
    }

    static func csv(_ all: [Activity], routes: [HomeRoute]) -> URL? {
        let iso = ISO8601DateFormatter()
        var s = "start,sport,distance_m,moving_s,ascent_m,route\n"
        for a in all.sorted(by: { $0.start < $1.start }) {
            let name = routes.first { $0.id == a.routeID }?.name.replacingOccurrences(of: ",", with: " ") ?? ""
            s += "\(iso.string(from: a.start)),\(a.sport.rawValue),\(Int(a.distance)),\(Int(a.moving)),\(Int(a.ascent)),\(name)\n"
        }
        return write(s, name: "hausrunde-export.csv")
    }

    private static func write(_ text: String, name: String) -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }
}
