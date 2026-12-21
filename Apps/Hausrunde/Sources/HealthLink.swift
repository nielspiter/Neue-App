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

    /// Spur aus Health in Lapio-Punkte (Zeit = Sekunden seit Beginn); ungenaue Punkte (> 40 m) fallen weg.
    static func points(from locations: [CLLocation], start: Date) -> [GeoPoint] {
        locations
            .filter { $0.horizontalAccuracy >= 0 && $0.horizontalAccuracy <= 40 }
            .sorted { $0.timestamp < $1.timestamp }
            .map {
                GeoPoint(lat: $0.coordinate.latitude, lon: $0.coordinate.longitude,
                         time: max(0, $0.timestamp.timeIntervalSince(start)),
                         altitude: $0.verticalAccuracy >= 0 ? $0.altitude : nil)
            }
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
    private static let ignoredKey = "hr.health.ignored"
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
            let pts = await route(of: workout)
            let activity = Activity(start: workout.startDate, sport: kind, distance: meters, moving: workout.duration,
                                    ascent: RouteBook.ascent(pts), source: .health, points: pts)
            activity.healthID = workout.uuid
            context.insert(activity)
            if pts.count > 1 { Library.assign(activity, context: context) }
            added += 1
        }
        if let newest { UserDefaults.standard.set(newest, forKey: lastImportKey) }
        if added > 0 { try? context.save() }
        return added
    }

    /// Spur eines Trainings (leer, wenn es keine gibt, z. B. Laufband).
    private static func route(of workout: HKWorkout) async -> [GeoPoint] {
        let routes = HKSampleQueryDescriptor(predicates: [.workoutRoute(HKQuery.predicateForObjects(from: workout))],
                                             sortDescriptors: [], limit: 1)
        guard let route = try? await routes.result(for: store).first else { return [] }
        var locations: [CLLocation] = []
        do {
            for try await location in HKWorkoutRouteQueryDescriptor(route).results(for: store) {
                locations.append(location)
                if locations.count >= 20_000 { break }
            }
        } catch {
            return []
        }
        return points(from: locations, start: workout.startDate)
    }
}
