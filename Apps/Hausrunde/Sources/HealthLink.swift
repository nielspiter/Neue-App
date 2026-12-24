import Foundation
import HealthKit
import CoreLocation
import SwiftData

/// Apple Health (ab Werk aus, im Profil einschalten): Lapio schreibt gespeicherte Einheiten als Training mit Strecke
/// nach Health und übernimmt Läufe, Radfahrten und Spaziergänge anderer Quellen (z. B. Apple Watch) mit ihrer Spur,
/// damit auch sie Hausrunden und Bestzeiten bilden. Alles bleibt in Health und in Lapio auf diesem iPhone; nichts geht an einen Server.
enum HealthLink {
    static let defaultsKey = "hr.health"
    static let lastImportKey = "hr.health.lastImport"
    /// Beim ersten Einschalten so weit zurück übernehmen.
    static let firstImportDays = 90.0

    static var isOn: Bool { UserDefaults.standard.bool(forKey: defaultsKey) }
    static var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    private static let store = HKHealthStore()
    @MainActor private static var isImporting = false

    static var shareTypes: Set<HKSampleType> {
        [HKObjectType.workoutType(), HKSeriesType.workoutRoute(),
         HKQuantityType(.distanceWalkingRunning), HKQuantityType(.distanceCycling)]
    }

    static var readTypes: Set<HKObjectType> {
        [HKObjectType.workoutType(), HKSeriesType.workoutRoute(),
         HKQuantityType(.distanceWalkingRunning), HKQuantityType(.distanceCycling)]
    }

    /// Fragt iOS nach der Freigabe (zeigt das Health-Blatt nur beim ersten Mal).
    static func requestAccess() async -> Bool {
        guard isAvailable else { return false }
        do {
            try await store.requestAuthorization(toShare: shareTypes, read: readTypes)
            return true
        } catch {
            return false
        }
    }

    // MARK: Zuordnung

    static func workoutType(for sport: Sport) -> HKWorkoutActivityType {
        switch sport {
        case .run: return .running
        case .ride: return .cycling
        case .walk: return .walking
        }
    }

    static func sport(for type: HKWorkoutActivityType) -> Sport? {
        switch type {
        case .running: return .run
        case .cycling: return .ride
        case .walking, .hiking: return .walk
        default: return nil
        }
    }

    static func distanceType(for sport: Sport) -> HKQuantityType {
        HKQuantityType(sport == .ride ? .distanceCycling : .distanceWalkingRunning)
    }

    /// Spur aus Health in Lapio-Punkte; ungenaue Punkte (> 40 m) fallen weg. Zeit = Sekunden seit Beginn ohne die Pausen, wie bei eigenen
    /// Aufzeichnungen. Punkte in einer Pause fallen weg, der erste danach trägt die Lücke: Der Weg in der Pause zählt nicht.
    static func points(from locations: [CLLocation], start: Date, pauses: [DateInterval] = []) -> [GeoPoint] {
        var out: [GeoPoint] = []
        var seen = 0
        for location in usable(locations) {
            let at = location.timestamp
            guard !pauses.contains(where: { at > $0.start && at < $0.end }) else { continue }
            let over = pauses.filter { $0.end <= at }
            var point = GeoPoint(lat: location.coordinate.latitude, lon: location.coordinate.longitude,
                                 time: max(0, at.timeIntervalSince(start) - total(over)),
                                 altitude: location.verticalAccuracy >= 0 ? location.altitude : nil)
            if over.count > seen, !out.isEmpty { point.gap = true }
            seen = over.count
            out.append(point)
        }
        return out
    }

    private static func usable(_ locations: [CLLocation]) -> [CLLocation] {
        locations.filter { $0.horizontalAccuracy >= 0 && $0.horizontalAccuracy <= 40 }.sorted { $0.timestamp < $1.timestamp }
    }

    private static func total(_ spans: [DateInterval]) -> TimeInterval { spans.reduce(0) { $0 + $1.duration } }

    // MARK: Pausen

    /// Fassung, nach der Spuren gelesen werden. 1 = mit den Pausen des Trainings.
    static let pauseRule = 1

    struct Track {
        var points: [GeoPoint]
        /// Bewegungszeit, passend zu den Zeiten der Punkte.
        var moving: TimeInterval
    }

    /// Spur und Zeit eines Trainings. Health nennt die Dauer ohne Pausen, die Orte tragen aber die Uhrzeit: Ohne die Pausen passte beides nicht
    /// zusammen, und wer in der Pause weiterging, hätte eine falsche Bestzeit.
    static func track(locations: [CLLocation], events: [HKWorkoutEvent], start: Date, end: Date, duration: TimeInterval) -> Track {
        var breaks = pauses(events, start: start, end: end, duration: duration)
        // Manche Apps schreiben keine Pausen, nur die kürzere Dauer. Dann verraten sie die Zeitlücken in der Spur.
        var missing = end.timeIntervalSince(start) - total(breaks) - duration
        if missing > slack {
            let quiet = silences(usable(locations), besides: breaks, missing: missing)
            breaks = merged(breaks + quiet)
            missing = end.timeIntervalSince(start) - total(breaks) - duration
        }
        // Bleibt etwas offen, ist unbekannt, wo die Pause war: Dann zählt sie mit. Lieber etwas zu langsam als eine falsche Bestzeit.
        return Track(points: points(from: locations, start: start, pauses: breaks), moving: duration + (missing > slack ? missing : 0))
    }

    /// So viele Sekunden dürfen Uhr und Dauer auseinanderliegen.
    private static let slack = 5.0

    /// Pausen aus den Ereignissen eines Trainings: gedrückte und von der Uhr erkannte. Ob die erkannten von der Dauer abgezogen sind, hängt von
    /// Uhr und App ab. Es gilt, was am besten zur Dauer passt.
    static func pauses(_ events: [HKWorkoutEvent], start: Date, end: Date, duration: TimeInterval) -> [DateInterval] {
        let pressed = spans(events, from: .pause, to: .resume, start: start, end: end)
        let still = spans(events, from: .motionPaused, to: .motionResumed, start: start, end: end)
        let options = [[], pressed, still, merged(pressed + still)]
        let elapsed = end.timeIntervalSince(start)
        return options.min { abs(elapsed - total($0) - duration) < abs(elapsed - total($1) - duration) } ?? []
    }

    private static func spans(_ events: [HKWorkoutEvent], from first: HKWorkoutEventType, to last: HKWorkoutEventType,
                              start: Date, end: Date) -> [DateInterval] {
        var out: [DateInterval] = []
        var open: Date?
        func close(_ at: Date) {
            if let from = open, min(at, end) > max(from, start) { out.append(DateInterval(start: max(from, start), end: min(at, end))) }
            open = nil
        }
        for event in events.sorted(by: { $0.dateInterval.start < $1.dateInterval.start }) {
            if event.type == first, open == nil { open = event.dateInterval.start } else if event.type == last { close(event.dateInterval.start) }
        }
        // Bis zum Ende in Pause geblieben.
        close(end)
        return out
    }

    private static func merged(_ spans: [DateInterval]) -> [DateInterval] {
        var out: [DateInterval] = []
        for span in spans.sorted(by: { $0.start < $1.start }) {
            if let last = out.last, span.start <= last.end {
                out[out.count - 1] = DateInterval(start: last.start, end: max(last.end, span.end))
            } else {
                out.append(span)
            }
        }
        return out
    }

    /// Die längsten Zeitlücken der Spur, bis sie die fehlende Zeit erklären.
    private static func silences(_ locations: [CLLocation], besides known: [DateInterval], missing: TimeInterval) -> [DateInterval] {
        var gaps: [DateInterval] = []
        for (a, b) in zip(locations, locations.dropFirst()) where b.timestamp.timeIntervalSince(a.timestamp) > slack {
            let gap = DateInterval(start: a.timestamp, end: b.timestamp)
            if !known.contains(where: { $0.intersects(gap) }) { gaps.append(gap) }
        }
        var left = missing
        var out: [DateInterval] = []
        for gap in gaps.sorted(by: { $0.duration > $1.duration }) where left > 0 {
            out.append(DateInterval(start: gap.start, duration: min(gap.duration, left)))
            left -= gap.duration
        }
        return out
    }

    /// Lapio-Punkte als Health-Spur (Zeitstempel ab Beginn der Einheit).
    static func locations(from points: [GeoPoint], start: Date) -> [CLLocation] {
        points.map {
            CLLocation(coordinate: CLLocationCoordinate2D(latitude: $0.lat, longitude: $0.lon),
                       altitude: $0.altitude ?? 0, horizontalAccuracy: 5,
                       verticalAccuracy: $0.altitude == nil ? -1 : 5,
                       timestamp: start.addingTimeInterval($0.time))
        }
    }

    // MARK: Schreiben

    /// Schreibt eine gespeicherte Einheit als Training (mit Strecke und Spur) nach Health. Gibt die Health-Kennung zurück.
    @MainActor
    @discardableResult
    static func write(_ activity: Activity) async -> UUID? {
        guard isOn, isAvailable, activity.source == .iphone, activity.healthID == nil else { return nil }
        let sport = activity.sport
        let start = activity.start
        let end = start.addingTimeInterval(max(activity.moving, 1))
        let config = HKWorkoutConfiguration()
        config.activityType = workoutType(for: sport)
        config.locationType = .outdoor
        let builder = HKWorkoutBuilder(healthStore: store, configuration: config, device: .local())
        do {
            try await builder.beginCollection(at: start)
            let distance = HKQuantitySample(type: distanceType(for: sport),
                                            quantity: HKQuantity(unit: .meter(), doubleValue: activity.distance),
                                            start: start, end: end)
            try await builder.addSamples([distance])
            try await builder.endCollection(at: end)
            guard let workout = try await builder.finishWorkout() else { return nil }
            let pts = activity.points
            if pts.count > 1 {
                let route = HKWorkoutRouteBuilder(healthStore: store, device: .local())
                try await route.insertRouteData(locations(from: pts, start: start))
                _ = try await route.finishRoute(with: workout, metadata: nil)
            }
            activity.healthID = workout.uuid
            return workout.uuid
        } catch {
            return nil
        }
    }

    // MARK: Übernehmen

    /// Ab wann gesucht wird: 7 Tage Überlappung, weil die Uhr Trainings auch später nachreicht (Doppelte verhindert die Kennung).
    static func importStart(last: Date?, now: Date) -> Date {
        last.map { $0.addingTimeInterval(-7 * 86_400) } ?? now.addingTimeInterval(-firstImportDays * 86_400)
    }

    /// In Lapio gelöschte Trainings kommen nicht wieder.
    static let ignoredKey = "hr.health.ignored"
    static var ignored: Set<UUID> { Set((UserDefaults.standard.stringArray(forKey: ignoredKey) ?? []).compactMap(UUID.init)) }
    static func ignore(_ ids: [UUID]) {
        guard !ids.isEmpty else { return }
        UserDefaults.standard.set(ignored.union(ids).map(\.uuidString), forKey: ignoredKey)
    }

    /// Übernimmt neue Trainings anderer Quellen (nicht die eigenen) seit der letzten Übernahme. Gibt die Anzahl zurück.
    @MainActor
    @discardableResult
    static func importNew(context: ModelContext, now: Date = .now) async -> Int {
        // Start der App und Rückkehr in den Vordergrund fallen oft zusammen: nur eine Übernahme zur Zeit (keine Doppelten).
        guard isOn, isAvailable, !isImporting else { return 0 }
        isImporting = true
        defer { isImporting = false }
        await rereadPauses(context: context, now: now)
        let last = UserDefaults.standard.object(forKey: lastImportKey) as? Date
        let since = importStart(last: last, now: now)
        let types: [HKWorkoutActivityType] = [.running, .cycling, .walking, .hiking]
        let byType = NSCompoundPredicate(orPredicateWithSubpredicates: types.map { HKQuery.predicateForWorkouts(with: $0) })
        let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            HKQuery.predicateForSamples(withStart: since, end: nil), byType
        ])
        let query = HKSampleQueryDescriptor(predicates: [.workout(predicate)],
                                            sortDescriptors: [SortDescriptor(\.startDate, order: .forward)], limit: 200)
        guard let workouts = try? await query.result(for: store) else { return 0 }
        let known = Set(((try? context.fetch(FetchDescriptor<Activity>())) ?? []).compactMap(\.healthID)).union(ignored)
        var added = 0
        var newest = last
        for workout in workouts {
            newest = max(newest ?? workout.endDate, workout.endDate)
            guard workout.sourceRevision.source != HKSource.default(), !known.contains(workout.uuid),
                  let kind = sport(for: workout.workoutActivityType) else { continue }
            let meters = workout.statistics(for: distanceType(for: kind))?.sumQuantity()?.doubleValue(for: .meter())
                ?? workout.totalDistance?.doubleValue(for: .meter()) ?? 0
            guard meters >= 50 else { continue }
            let read = track(locations: await route(of: workout), of: workout), pts = read.points
            let activity = Activity(start: workout.startDate, sport: kind, distance: meters, moving: pts.count > 1 ? read.moving : workout.duration,
                                    ascent: RouteBook.ascent(pts), source: .health, points: pts)
            activity.healthID = workout.uuid
            // Ohne Spur später noch einmal nachsehen: Die Uhr reicht sie manchmal nach.
            if pts.count > 1 { activity.healthRule = pauseRule }
            context.insert(activity)
            if pts.count > 1 { Library.assign(activity, context: context) }
            added += 1
        }
        if let newest { UserDefaults.standard.set(newest, forKey: lastImportKey) }
        if added > 0 { try? context.save() }
        return added
    }

    /// In diesem Lauf der App schon versucht: Was Health nicht mehr hergibt, wird nicht bei jedem Öffnen neu gesucht.
    @MainActor private static var tried: Set<UUID> = []

    /// Trainings aus älteren Fassungen noch einmal lesen, diesmal mit Pausen. Gibt Health eines nicht mehr her, bleibt es unverändert.
    @MainActor
    private static func rereadPauses(context: ModelContext, now: Date) async {
        let old = ((try? context.fetch(FetchDescriptor<Activity>())) ?? []).filter { needsReread($0, now: now) && !tried.contains($0.healthID ?? $0.id) }
        let ids = Set(old.compactMap(\.healthID))
        guard !ids.isEmpty else { return }
        tried.formUnion(ids)
        let query = HKSampleQueryDescriptor(predicates: [.workout(HKQuery.predicateForObjects(with: ids))], sortDescriptors: [], limit: nil)
        for workout in (try? await query.result(for: store)) ?? [] {
            let locations = await route(of: workout)
            guard !locations.isEmpty, let activity = old.first(where: { $0.healthID == workout.uuid }) else { continue }
            let read = track(locations: locations, of: workout)
            Library.replaceTrack(of: activity, points: read.points, moving: read.moving, read: usable(locations).count, context: context)
        }
        try? context.save()
    }

    /// Übernommen, aber noch ohne Pausen gelesen. Ohne Spur nur in der ersten Woche: Danach kommt keine mehr.
    static func needsReread(_ activity: Activity, now: Date) -> Bool {
        guard activity.source == .health, activity.healthID != nil, activity.healthRule == nil else { return false }
        return activity.points.count > 1 || now.timeIntervalSince(activity.start) < 7 * 86_400
    }

    private static func track(locations: [CLLocation], of workout: HKWorkout) -> Track {
        track(locations: locations, events: workout.workoutEvents ?? [], start: workout.startDate, end: workout.endDate, duration: workout.duration)
    }

    /// Orte eines Trainings (leer, wenn es keine gibt, z. B. Laufband). Nach einer Pause kann die Uhr mehrere Stücke schreiben.
    private static func route(of workout: HKWorkout) async -> [CLLocation] {
        let query = HKSampleQueryDescriptor(predicates: [.workoutRoute(HKQuery.predicateForObjects(from: workout))], sortDescriptors: [], limit: nil)
        guard let routes = try? await query.result(for: store) else { return [] }
        var locations: [CLLocation] = []
        do {
            for route in routes {
                for try await location in HKWorkoutRouteQueryDescriptor(route).results(for: store) {
                    locations.append(location)
                    if locations.count >= 20_000 { return locations }
                }
            }
        } catch {
            return []
        }
        return locations
    }
}
