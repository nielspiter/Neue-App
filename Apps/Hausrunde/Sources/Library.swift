import Foundation
import SwiftData

/// Speichern und Auswerten auf dem Gerät (SwiftData).
@MainActor
enum Library {
    /// Wie eine Einheit zur Referenz ihrer Runde passt. Die eigene Angabe geht vor.
    static func fit(_ activity: Activity, on route: HomeRoute) -> RouteFit {
        let measured = Self.measured(activity, on: route)
        switch activity.ownWhole {
        case .some(true): return .whole
        // „Nicht als Bestzeit werten“: Ein kleines Stück fehlt, und das soll zählen.
        case .some(false): return measured == .whole ? .shorter : measured
        case .none: return measured
        }
    }

    /// So viele Meter (auf 10 genau) fehlen einem Lauf, der als ganze Runde zählt; nil, wenn nichts fehlt. Einmal gerechnet, „Heute“ zeichnet oft neu.
    static func missing(_ activity: Activity, on route: HomeRoute) -> Int? {
        guard measured(activity, on: route) == .whole, activity.ownWhole == nil else { return nil }
        let key = "\(activity.id) \(activity.distance) \(activity.moving) \(RingPlan.id(of: route))"
        if let known = known[key] { return known > 0 ? known : nil }
        let meters = RouteShortfall.of(points: activity.points, shape: route.shape).map { RouteShortfall.rounded($0.meters) }
        known[key] = meters ?? 0
        return meters
    }
    private static var known: [String: Int] = [:]

    /// Was die Messung sagt, ohne die eigene Angabe; ohne gespeicherte Messung entscheidet die Länge.
    static func measured(_ activity: Activity, on route: HomeRoute) -> RouteFit {
        activity.fitRaw.flatMap(RouteFit.init(rawValue:))
            ?? RouteFit.of(points: [], distance: activity.distance, shape: [], length: route.length)
    }

    /// Ganz nur nach eigener Angabe: Gemessen fehlt etwas oder liegt woanders.
    static func isClaimed(_ activity: Activity, on route: HomeRoute) -> Bool {
        activity.ownWhole == true && measured(activity, on: route) != .whole
    }

    /// Bestzeit einer Runde: schnellste Einheit über die ganze Runde. Gibt es keine ganze, gibt es keine Bestzeit.
    static func best(of route: HomeRoute, in activities: [Activity], without: UUID? = nil) -> Activity? {
        activities.filter { $0.id != without && $0.routeID == route.id && fit($0, on: route) == .whole }.min { $0.moving < $1.moving }
    }

    /// Abstand zur Bestzeit über die ganze Runde; nil, wenn die Einheit eine Abkürzung oder einen Umweg hat (dann wäre die Zahl falsch).
    static func gap(moving: TimeInterval, distance: Double, points: [GeoPoint] = [], to target: RouteTarget) -> TimeInterval? {
        guard RouteFit.of(points: points, distance: distance, shape: target.shape, length: target.length) == .whole else { return nil }
        return RouteMath.shownGap(moving, target.bestTime)
    }

    /// Letzte Einheit im Vergleich zur Bestzeit („zuletzt +36 s“). War sie nicht die ganze Runde, steht da, warum es keinen Abstand gibt.
    static func lastText(_ last: Activity, best: Activity?, on route: HomeRoute) -> String {
        switch fit(last, on: route) {
        case .shorter: return T("routes.last.short")
        case .longer: return T("routes.last.long")
        case .other: return T("routes.last.other")
        case .whole:
            guard let best, last.id != best.id else { return T("routes.last.best") }
            return T("routes.last", Units.gap(RouteMath.shownGap(last.moving, best.moving)))
        }
    }

    /// Eine Runde als Satz für VoiceOver, mit denselben Angaben, die in der Zeile zu sehen sind.
    static func spoken(_ route: HomeRoute, in activities: [Activity]) -> String {
        guard let last = runs(of: route, in: activities).first else { return route.name }
        let best = best(of: route, in: activities)
        return [route.name, best.map { T("today.best", RouteMath.durationText($0.moving)) }, lastText(last, best: best, on: route)]
            .compactMap { $0 }.joined(separator: ", ")
    }

    /// Die Runde einer Einheit, frisch aus dem Speicher: Nach dem zweiten Lauf ist sie gerade erst entstanden.
    static func route(of activity: Activity, context: ModelContext) -> HomeRoute? {
        ((try? context.fetch(FetchDescriptor<HomeRoute>())) ?? []).first { $0.id == activity.routeID }
    }

    static func runs(of route: HomeRoute, in activities: [Activity]) -> [Activity] {
        activities.filter { $0.routeID == route.id }.sorted { $0.start > $1.start }
    }

    /// Ziel für die Aufzeichnung (Bestzeit-Ich) aus einer Runde. `without`: diese Einheit vergleicht sich nicht mit sich selbst.
    static func target(for route: HomeRoute, activities: [Activity], without: UUID? = nil) -> RouteTarget? {
        guard let best = best(of: route, in: activities, without: without) else { return nil }
        return RouteTarget(id: route.id, name: route.name, sport: route.sport, length: route.length,
                           shape: route.shape, best: best.points, bestTime: best.moving,
                           bestIsClaimed: isClaimed(best, on: route) ? true : nil)
    }

    static func targets(routes: [HomeRoute], activities: [Activity]) -> [RouteTarget] {
        routes.compactMap { target(for: $0, activities: activities) }
    }

    enum SaveError: Error { case notStored }

    /// Speichert eine Aufzeichnung und ordnet sie einer Hausrunde zu (bestehend oder neu). Kehrt nur zurück, wenn die Einheit wirklich auf dem
    /// iPhone liegt; erst dann darf die Sicherung weg. Nach einem Fehler einfach noch einmal aufrufen: Es entsteht keine zweite Einheit.
    @discardableResult
    static func save(_ rec: Recording, context: ModelContext, commit: (ModelContext) throws -> Void = { try $0.save() }) throws -> Activity {
        let activity = stored(rec, context: context) ?? add(rec, context: context)
        try commit(context)
        // Nachsehen statt glauben: Ein zweiter, frischer Blick in den Speicher muss die Einheit finden.
        let id = activity.id
        let found = try? ModelContext(context.container).fetchCount(FetchDescriptor<Activity>(predicate: #Predicate<Activity> { $0.id == id }))
        if found == 0 { throw SaveError.notStored }
        return activity
    }

    /// Die Einheit zu dieser Aufzeichnung, falls es sie schon gibt.
    static func stored(_ rec: Recording, context: ModelContext) -> Activity? {
        let from = rec.start.addingTimeInterval(-0.5), to = rec.start.addingTimeInterval(0.5)
        let near = FetchDescriptor<Activity>(predicate: #Predicate<Activity> { $0.start >= from && $0.start <= to })
        return ((try? context.fetch(near)) ?? []).first { $0.source == .iphone && abs($0.distance - rec.distance) < 1 }
    }

    /// „Verwerfen“, nachdem das Speichern gescheitert war: Auch die wartende Einheit und eine gerade erst für sie angelegte Runde gehen.
    static func withdraw(_ rec: Recording, context: ModelContext) {
        guard let waiting = stored(rec, context: context) else { return }
        let route = route(of: waiting, context: context)
        delete(waiting, context: context)
        let left = (try? context.fetch(FetchDescriptor<Activity>())) ?? []
        if let route, route.created > rec.start, runs(of: route, in: left).count < 2 { remove(route, context: context) }
    }

    private static func add(_ rec: Recording, context: ModelContext) -> Activity {
        let activity = Activity(start: rec.start, sport: rec.sport, distance: rec.distance, moving: rec.moving,
                                ascent: RouteBook.ascent(rec.points), points: rec.points)
        activity.ended = rec.ended
        context.insert(activity)
        assign(activity, context: context, preferred: rec.target?.id)
        return activity
    }

    /// Die Runde, zu der eine Spur gehört: zuerst eine, die ganz gelaufen wurde (die gewählte, sonst die mit der ähnlichsten Länge).
    static func match(points: [GeoPoint], distance: Double, sport: Sport, preferred: UUID? = nil,
                      routes: [HomeRoute]) -> (route: HomeRoute, fit: RouteFit)? {
        var hits: [(route: HomeRoute, fit: RouteFit)] = []
        for route in routes where route.sport == sport {
            let shape = route.shape
            guard RouteMatcher.isSameRoute(points, shape) else { continue }
            hits.append((route: route, fit: RouteFit.of(points: points, distance: distance, shape: shape, length: route.length)))
        }
        func rank(_ hit: (route: HomeRoute, fit: RouteFit)) -> (Int, Int, Double) {
            (hit.fit == .whole ? 0 : 1, hit.route.id == preferred ? 0 : 1, abs(hit.route.length - distance))
        }
        return hits.min { rank($0) < rank($1) }
    }

    /// Hausrunden-Erkennung nach dem Speichern (Regel in `RouteFit`).
    static func assign(_ activity: Activity, context: ModelContext, preferred: UUID? = nil) {
        let routes = (try? context.fetch(FetchDescriptor<HomeRoute>())) ?? []
        let all = (try? context.fetch(FetchDescriptor<Activity>(sortBy: [SortDescriptor(\.start, order: .reverse)]))) ?? []
        let pts = activity.points
        if let hit = match(points: pts, distance: activity.distance, sport: activity.sport, preferred: preferred, routes: routes) {
            activity.routeID = hit.route.id
            activity.fitRaw = hit.fit.rawValue
            considerOffer(hit.route, all: all)
            return
        }
        let loose = all.filter { $0.routeID == nil && $0.id != activity.id }.prefix(200)
        let found = RouteBook.classify(points: pts, sport: activity.sport, routes: [],
                                       loose: loose.map { RouteBook.TrackRef(id: $0.id, sport: $0.sport, points: $0.points) })
        guard case .newRoute(let id) = found, let partner = all.first(where: { $0.id == id }) else { return }
        makeRoute(from: [partner, activity], count: routes.count + 1, context: context)
    }

    /// Neue Runde aus mindestens zwei Einheiten; die längste ist die Referenz, die anderen werden an ihr gemessen.
    @discardableResult
    private static func makeRoute(from runs: [Activity], count: Int, context: ModelContext) -> HomeRoute? {
        guard let first = runs.max(by: { $0.distance < $1.distance }) else { return nil }
        let route = HomeRoute(name: defaultName(length: first.distance, count: count), sport: first.sport, length: first.distance,
                              shape: RouteBook.shape(of: first.points))
        route.rule = HomeRoute.currentRule
        context.insert(route)
        for run in runs {
            run.routeID = route.id
            measure(run, on: route)
        }
        return route
    }

    private static func measure(_ activity: Activity, on route: HomeRoute) {
        activity.fitRaw = RouteFit.of(points: activity.points, distance: activity.distance, shape: route.shape, length: route.length).rawValue
    }

    // MARK: Eigene Angabe

    /// „Das war die ganze Runde“ und zurück. Die Messung bleibt daneben stehen, deshalb lässt sich die Angabe jederzeit zurücknehmen; nach „Nicht als
    /// Bestzeit werten“ gilt wieder sie.
    /// false: nicht gesichert, dann gilt wieder die Angabe von vorher.
    @discardableResult
    static func setOwnWhole(_ activity: Activity, _ whole: Bool, context: ModelContext, by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        guard activity.routeID != nil else { return true }
        activity.ownWhole = whole && activity.ownWhole != false ? true : nil
        return settle(context, by: write)
    }

    /// „Nicht als Bestzeit werten“, für einen Lauf, dem laut GPS ein kleines Stück fehlt.
    @discardableResult
    static func setNotBest(_ activity: Activity, context: ModelContext) -> Bool {
        guard activity.routeID != nil else { return true }
        activity.ownWhole = false
        return settle(context)
    }

    private static func settle(_ context: ModelContext, by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        closeEmptyOffers((try? context.fetch(FetchDescriptor<HomeRoute>())) ?? [], all: (try? context.fetch(FetchDescriptor<Activity>())) ?? [])
        return context.keep(tells: false, by: write)
    }

    // MARK: Pausen aus Apple Health

    /// Ersetzt die Spur eines übernommenen Trainings durch die mit Pausen und misst es neu. `read`: So viele Punkte gab Health her. Sind es
    /// weniger als bisher gespeichert, bleibt alles, wie es ist: Es geht nichts verloren, und nichts wird neu gewertet.
    @discardableResult
    static func replaceTrack(of activity: Activity, points: [GeoPoint], moving: TimeInterval, unknown: TimeInterval = 0, read: Int, context: ModelContext) -> Bool {
        let before = activity.points.count
        guard activity.modelContext != nil, points.count > 1, read >= before, let data = try? JSONEncoder().encode(points) else { return false }
        activity.pointsData = data
        activity.moving = moving
        activity.unknownPause = unknown > 0 ? unknown : nil
        activity.ascent = RouteBook.ascent(points)
        activity.healthRule = HealthLink.pauseRule
        let routes = (try? context.fetch(FetchDescriptor<HomeRoute>())) ?? []
        if let route = routes.first(where: { $0.id == activity.routeID }) {
            measure(activity, on: route)
            let all = (try? context.fetch(FetchDescriptor<Activity>())) ?? []
            considerOffer(route, all: all)
            closeEmptyOffers([route], all: all)
        } else if before < 2 {
            // Die Uhr hat die Strecke nachgereicht.
            assign(activity, context: context)
        }
        return true
    }

    // MARK: Ist das deine neue Runde?

    private static func similar(_ a: Double, _ b: Double) -> Bool { abs(a - b) <= max(a, b) * 0.035 }

    /// Einheiten auf dieser Runde, die nicht die ganze Runde waren und so lang sind wie die, nach der gefragt wird. Neueste zuerst.
    static func offered(_ route: HomeRoute, in activities: [Activity]) -> [Activity] {
        guard let length = route.offer else { return [] }
        return runs(of: route, in: activities).filter { isOdd($0, on: route) && similar($0.distance, length) }
    }

    /// Nicht die ganze Runde; „Nicht als Bestzeit werten“ macht daraus keine andere Strecke.
    private static func isOdd(_ activity: Activity, on route: HomeRoute) -> Bool {
        activity.ownWhole != true && measured(activity, on: route) != .whole
    }

    /// Dreimal auf dieselbe Weise anders: Dann wird gefragt, je Strecke höchstens einmal. Wurde die Runde selbst erst einmal ganz
    /// gelaufen, genügen zwei, denn dann kann auch ihre Referenz der Ausreißer sein. Die Runde selbst bleibt, wie sie ist.
    static func considerOffer(_ route: HomeRoute, all: [Activity]) {
        guard route.offer == nil else { return }
        let mine = runs(of: route, in: all), odd = mine.filter { isOdd($0, on: route) }
        let enough = mine.count - odd.count > 1 ? 3 : 2
        guard odd.count >= enough, let latest = odd.first, !route.asked.contains(where: { similar($0, latest.distance) }) else { return }
        if alike(latest, among: odd).count >= enough { route.offer = latest.distance }
    }

    /// `run` und alle Einheiten, die ganz auf demselben Weg waren.
    private static func alike(_ run: Activity, among runs: [Activity]) -> [Activity] {
        let shape = RouteBook.shape(of: run.points)
        return runs.filter {
            $0.id == run.id || RouteFit.of(points: $0.points, distance: $0.distance, shape: shape, length: run.distance) == .whole
        }
    }

    /// Antwort auf die Frage. Ja: Die Einheiten bekommen eine eigene Runde. Nein: Sie bleiben, wo sie sind.
    static func answerOffer(_ route: HomeRoute, isNewRoute: Bool, context: ModelContext) {
        guard let length = route.offer else { return }
        let all = (try? context.fetch(FetchDescriptor<Activity>())) ?? []
        let odd = offered(route, in: all)
        route.offer = nil
        route.askedRaw = (route.asked + [length]).map { String(Int($0.rounded())) }.joined(separator: ",")
        if isNewRoute, let latest = odd.first {
            let runs = alike(latest, among: odd)
            let count = (try? context.fetchCount(FetchDescriptor<HomeRoute>())) ?? 1
            if runs.count > 1 { makeRoute(from: runs, count: count + 1, context: context) }
        }
        context.keep()
    }

    // MARK: Ältere Fassungen

    /// Runden aus älteren Fassungen merkten sich die Länge der zweiten Einheit, auch wenn die abgekürzt war. Einmalig wird die längere
    /// der beiden ersten zur Referenz. Ändert sich die Regel, wird jede Einheit einer Runde neu an der Referenz gemessen. Keine Einheit wird
    /// gelöscht oder einer anderen Runde zugeteilt.
    static func upgrade(context: ModelContext) async {
        let routes = (try? context.fetch(FetchDescriptor<HomeRoute>())) ?? []
        let all = (try? context.fetch(FetchDescriptor<Activity>(sortBy: [SortDescriptor(\.start)]))) ?? []
        var stale: Set<UUID> = []
        for route in routes where route.rule != HomeRoute.currentRule {
            if route.rule == nil {
                let firstTwo = Array(all.lazy.filter { $0.routeID == route.id && $0.points.count > 1 }.prefix(2))
                if let first = firstTwo.max(by: { $0.distance < $1.distance }) {
                    route.setReference(length: first.distance, shape: RouteBook.shape(of: first.points))
                }
            } else if let origin = all.first(where: { $0.routeID == route.id && $0.distance == route.length && $0.points.count > 1 }) {
                // Dieselbe Referenz, nur die Orte an den Pausen jetzt genau.
                route.setReference(length: route.length, shape: RouteBook.shape(of: origin.points))
            }
            route.name = nameFollowing(route.length, old: route.name)
            stale.insert(route.id)
        }
        var touched: Set<UUID> = []
        for activity in all {
            // Zwischendurch kann etwas gelöscht worden sein.
            guard activity.modelContext != nil, let id = activity.routeID, activity.fitRaw == nil || stale.contains(id) else { continue }
            guard let route = routes.first(where: { $0.modelContext != nil && $0.id == id }) else { continue }
            measure(activity, on: route)
            touched.insert(id)
            // Bei vielen Einheiten bleibt die App dazwischen bedienbar.
            await Task.yield()
        }
        // Erst jetzt gilt die Runde als umgestellt: Wird die App vorher beendet, beginnt der nächste Start von vorn.
        for route in routes where route.modelContext != nil && stale.contains(route.id) { route.rule = HomeRoute.currentRule }
        let left = all.filter { $0.modelContext != nil }
        for route in routes where route.modelContext != nil && touched.contains(route.id) { considerOffer(route, all: left) }
        closeEmptyOffers(routes.filter { $0.modelContext != nil }, all: left)
        try? context.save()
    }

    /// „Runde 1 · 4,5 km“ heißt nach der Umstellung „Runde 1 · 5,0 km“. Nur unveränderte Standardnamen, in welcher Sprache auch immer sie
    /// entstanden sind; einen eigenen Namen fasst Lapio nicht an.
    static func nameFollowing(_ length: Double, old: String) -> String {
        let parts = old.components(separatedBy: " · ")
        guard parts.count == 2, let space = parts[0].lastIndex(of: " "), let count = Int(parts[0][parts[0].index(after: space)...]),
              parts[1].hasSuffix(" km") || parts[1].hasSuffix(" mi"), defaultWords.contains(String(parts[0][..<space])),
              Double(parts[1].dropLast(3).replacingOccurrences(of: ",", with: ".")) != nil else { return old }
        let meters = parts[1].hasSuffix("mi") ? Units.meterPerMile : 1000, comma = parts[1].contains(",")
        let number = String(format: "%.1f", length / meters)
        return "\(parts[0][..<space]) \(count) · \(comma ? number.replacingOccurrences(of: ".", with: ",") : number)\(parts[1].suffix(3))"
    }

    /// Das Wort für „Runde“ in den Standardnamen aller Sprachen.
    private static let defaultWords: Set<String> = Set(LanguageChoice.codes.compactMap { code in
        Bundle.main.path(forResource: code, ofType: "lproj").flatMap(Bundle.init(path:))?
            .localizedString(forKey: "route.default", value: nil, table: nil).components(separatedBy: " %").first
    })

    // MARK: Löschen

    /// Eine Einheit löschen. Bleibt von den Läufen, nach denen gerade gefragt wird, höchstens einer übrig, ist die Frage erledigt: Sonst
    /// verdeckte sie unsichtbar die Fragen anderer Runden, und diese Runde fragte nie wieder. false: nicht gesichert, dann ist sie noch da.
    @discardableResult
    static func delete(_ activity: Activity, context: ModelContext, by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        let healthID = activity.healthID, start = activity.start
        context.delete(activity)
        guard context.keep(tells: false, by: write) else { return false }
        HealthLink.ignore([healthID].compactMap { $0 })
        // Die Dateien zum Teilen gehören dazu, GPX enthält den Startort.
        Export.removeFiles(of: start)
        closeEmptyOffers((try? context.fetch(FetchDescriptor<HomeRoute>())) ?? [], all: (try? context.fetch(FetchDescriptor<Activity>())) ?? [])
        try? context.save()
        return true
    }

    private static func closeEmptyOffers(_ routes: [HomeRoute], all: [Activity]) {
        for route in routes where route.offer != nil && offered(route, in: all).count < 2 { route.offer = nil }
    }

    /// Runde auflösen: Die Einheiten bleiben im Verlauf.
    @discardableResult
    static func remove(_ route: HomeRoute, context: ModelContext, by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        let id = route.id
        for run in (try? context.fetch(FetchDescriptor<Activity>())) ?? [] where run.routeID == id {
            run.routeID = nil
            run.fitRaw = nil
            run.ownWhole = nil
        }
        context.delete(route)
        return context.keep(by: write)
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
        let mine = activities.filter { $0.sport == sport && $0.distance >= distances[0] }.map { efforts($0, distances) }
        return distances.compactMap { d in
            guard let t = mine.compactMap({ $0[d] }).min() else { return nil }
            return (meters: d, time: t)
        }
    }

    /// Bestleistungen einer Einheit. Ihre Spur hat tausende Orte: Sie wird nur einmal gelesen, nicht bei jedem Zeichnen von „Ich“.
    private static func efforts(_ activity: Activity, _ distances: [Double]) -> [Double: TimeInterval] {
        let key = "\(activity.id) \(activity.sportRaw) \(activity.distance) \(activity.moving) \(activity.healthRule ?? 0)"
        if let known = knownEfforts[key] { return known }
        let points = activity.points
        var found: [Double: TimeInterval] = [:]
        for d in distances where activity.distance >= d { found[d] = RouteBook.bestEffort(points, meters: d) }
        knownEfforts[key] = found
        return found
    }
    private static var knownEfforts: [String: [Double: TimeInterval]] = [:]

    /// Rechnet die Bestleistungen Einheit für Einheit vor; dazwischen bleibt Lapio bedienbar, auch bei hunderten Läufen.
    static func prepareBests(_ activities: [Activity]) async {
        for activity in activities {
            guard !Task.isCancelled else { return }
            // Zwischendurch kann etwas gelöscht worden sein.
            guard activity.modelContext != nil else { continue }
            _ = personalBests([activity], sport: activity.sport)
            await Task.yield()
        }
    }

    /// Alle Einheiten und Runden löschen, dazu die Sicherung einer unterbrochenen Einheit und die Dateien zum Teilen (GPX enthält den Startort).
    /// Was bleibt, steht in `kept` und in der Rückfrage. `keepsDraft`: Gerade wird aufgezeichnet, die laufende Einheit bleibt.
    /// false: nicht gesichert, dann ist alles noch da.
    @discardableResult
    static func deleteAll(context: ModelContext, keepsDraft: Bool = false, by write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        let all = (try? context.fetch(FetchDescriptor<Activity>())) ?? []
        let healthIDs = all.compactMap(\.healthID)
        // Einzeln: Nur so merkt eine Stelle, die gerade noch wartet (Apple Health, Umstellung), dass es die Einheit nicht mehr gibt.
        for activity in all { context.delete(activity) }
        for route in (try? context.fetch(FetchDescriptor<HomeRoute>())) ?? [] { context.delete(route) }
        guard context.keep(by: write) else { return false }
        HealthLink.ignore(healthIDs)
        if !keepsDraft { RunDraft.clear() }
        RunDraft.removeDamaged()
        Export.removeFiles()
        // Die Gestaltung zum Testen beginnt wieder bei „Bisher“.
        UserDefaults.standard.removeObject(forKey: LookVariant.storageKey)
        return true
    }

    /// Alles, was nach „Alle Einheiten löschen“ noch gespeichert ist: Einstellungen, und die Kennungen gelöschter Trainings, damit Apple Health
    /// sie nicht zurückbringt. Der Test vergleicht damit, was die App wirklich speichert.
    static let kept = [LanguageChoice.storageKey, Prefs.goalKey, Prefs.milesKey, Prefs.sportsKey, LiveRun.defaultsKey, HealthLink.defaultsKey, HealthLink.lastImportKey,
                       HealthLink.ignoredKey]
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
        return write(s, name: gpxName(a.start))
    }

    static func gpxName(_ start: Date) -> String { "hausrunde-\(Int(start.timeIntervalSince1970)).gpx" }
    static func imageName(_ start: Date) -> String { "Lapio-\(Int(start.timeIntervalSince1970)).png" }

    /// Die Dateien zu einer einzelnen Einheit, auch die lose liegenden älterer Fassungen.
    static func removeFiles(of start: Date) {
        let temp = FileManager.default.temporaryDirectory
        for dir in [temp.appendingPathComponent("Teilen", isDirectory: true), temp] {
            for name in [gpxName(start), imageName(start)] { try? FileManager.default.removeItem(at: dir.appendingPathComponent(name)) }
        }
    }

    /// Mit Dezimalkomma trennt das Semikolon, sonst das Komma: So öffnet Excel die Tabelle in der jeweiligen Region in Spalten.
    static func csv(_ all: [Activity], routes: [HomeRoute], locale: Locale = .current) -> URL? {
        let iso = ISO8601DateFormatter()
        // Schweiz und Liechtenstein: Dezimalpunkt, aber Excel trennt dort mit Semikolon.
        let isSwiss: Bool = ["CH", "LI"].contains(locale.region?.identifier ?? "")
        let separator: String = locale.decimalSeparator == "," || isSwiss ? ";" : ","
        var s: String = ["start", "sport", "distance_m", "moving_s", "ascent_m", "route"].joined(separator: separator) + "\n"
        for a in all.sorted(by: { $0.start < $1.start }) {
            let name = csvCell(routes.first { $0.id == a.routeID }?.name ?? "")
            let cells: [String] = [iso.string(from: a.start), a.sport.rawValue, String(Int(a.distance)), String(Int(a.moving)), String(Int(a.ascent)), name]
            s += cells.joined(separator: separator) + "\n"
        }
        // Mit der Kennung am Anfang zeigt Excel Umlaute richtig an.
        return write("\u{FEFF}" + s, name: "hausrunde-export.csv")
    }

    /// Ein selbst vergebener Name bleibt eine Zelle und ist Text, auch mit Komma, Semikolon oder Anführungszeichen oder wenn er wie eine Formel beginnt.
    static func csvCell(_ text: String) -> String {
        let value = text.first.map { "=+-@".contains($0) } == true ? "'" + text : text
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    /// Schreibt noch einmal und meldet nur, wenn es wieder nicht ging.
    static func retry(_ write: () -> URL?, failed: () -> Void) {
        if write() == nil { failed() }
    }

    /// Eigener Ordner für alles, was zum Teilen entsteht: So lässt es sich vollständig wieder löschen.
    static var folder: URL {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("Teilen", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    /// Auch die Dateien älterer Fassungen, die noch lose im Zwischenordner lagen.
    static func removeFiles() {
        let files = FileManager.default, temp = files.temporaryDirectory
        try? files.removeItem(at: temp.appendingPathComponent("Teilen", isDirectory: true))
        for name in (try? files.contentsOfDirectory(atPath: temp.path)) ?? [] where name.hasPrefix("hausrunde-") || name.hasPrefix("Lapio-") {
            try? files.removeItem(at: temp.appendingPathComponent(name))
        }
    }

    private static func write(_ text: String, name: String) -> URL? {
        let url = folder.appendingPathComponent(name)
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }
}
