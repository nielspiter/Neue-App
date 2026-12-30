import Foundation
import Observation
import SwiftData

/// Nach dem Löschen steht „Rückgängig“ da, statt vorher zu fragen. Das Angebot läuft nicht von selbst ab; es endet, wenn es jemand nutzt oder
/// schließt oder auf einem anderen Reiter weitermacht. Nur im Arbeitsspeicher.
@MainActor
@Observable
final class UndoCenter {
    struct Offer: Identifiable {
        let id = UUID()
        /// Was weg ist: „Gelöscht: Lauf · 7,4 km“.
        let text: String
        let restore: @MainActor () throws -> Void
    }

    private(set) var offer: Offer?
    /// Das Zurückholen hat nicht geklappt. Das Angebot bleibt stehen.
    private(set) var hasFailed = false

    func propose(_ text: String, restore: @escaping @MainActor () throws -> Void) {
        offer = Offer(text: text, restore: restore)
        hasFailed = false
    }

    func undo() {
        guard let current = offer else { return }
        do {
            try current.restore()
            clear()
        } catch {
            hasFailed = true
        }
    }

    func clear() {
        offer = nil
        hasFailed = false
    }
}

/// Alles, was eine gelöschte Einheit ausmachte, mit ihrer Kennung und ihrer Runde.
@MainActor
struct ActivityBackup {
    let id: UUID
    let start: Date
    let sport: Sport
    let distance: Double
    let moving: Double
    let ascent: Double
    let source: ActivitySource
    let routeID: UUID?
    let note: String?
    let pointsData: Data?
    let fitRaw: String?
    let ownWhole: Bool?
    let healthID: UUID?
    let healthRule: Int?
    let unknownPause: Double?
    let ended: Date?

    init(_ activity: Activity) {
        id = activity.id
        start = activity.start
        sport = activity.sport
        distance = activity.distance
        moving = activity.moving
        ascent = activity.ascent
        source = activity.source
        routeID = activity.routeID
        note = activity.note
        pointsData = activity.pointsData
        fitRaw = activity.fitRaw
        ownWhole = activity.ownWhole
        healthID = activity.healthID
        healthRule = activity.healthRule
        unknownPause = activity.unknownPause
        ended = activity.ended
    }

    /// „Lauf · 7,4 km“.
    var title: String { "\(sport.title) · \(Units.distance(distance)) \(Units.distanceUnit)" }

    /// Dieselbe Einheit noch einmal, an ihrem alten Platz. Zweimal aufgerufen entsteht keine zweite.
    func restore(in context: ModelContext, by write: (ModelContext) throws -> Void = { try $0.save() }) throws {
        guard HealthLink.living(id, context: context) == nil else { return }
        let copy = Activity(id: id, start: start, sport: sport, distance: distance, moving: moving, ascent: ascent, source: source)
        copy.note = note
        copy.pointsData = pointsData
        copy.healthID = healthID
        copy.healthRule = healthRule
        copy.unknownPause = unknownPause
        copy.ended = ended
        context.insert(copy)
        // Gibt es die Runde inzwischen nicht mehr, steht die Einheit ohne sie im Verlauf.
        let routes = (try? context.fetch(FetchDescriptor<HomeRoute>())) ?? []
        if let route = routes.first(where: { $0.id == routeID }) {
            copy.routeID = routeID
            copy.fitRaw = fitRaw
            copy.ownWhole = ownWhole
            Library.considerOffer(route, all: (try? context.fetch(FetchDescriptor<Activity>())) ?? [])
        }
        do {
            try write(context)
        } catch {
            context.rollback()
            throw error
        }
        HealthLink.forgive([healthID].compactMap { $0 })
    }
}

/// Eine aufgelöste Runde mit Namen, Referenz und den Einheiten, die zu ihr gehörten.
@MainActor
struct RouteBackup {
    struct Run {
        let id: UUID
        let fitRaw: String?
        let ownWhole: Bool?
    }

    let id: UUID
    let name: String
    let sport: Sport
    let length: Double
    let created: Date
    let shapeData: Data?
    let rule: Int?
    let offer: Double?
    let askedRaw: String?
    let runs: [Run]

    init(_ route: HomeRoute, activities: [Activity]) {
        id = route.id
        name = route.name
        sport = route.sport
        length = route.length
        created = route.created
        shapeData = route.shapeData
        rule = route.rule
        offer = route.offer
        askedRaw = route.askedRaw
        let mine = Library.runs(of: route, in: activities)
        runs = mine.map { Run(id: $0.id, fitRaw: $0.fitRaw, ownWhole: $0.ownWhole) }
    }

    /// Einheiten, die inzwischen zu einer anderen Runde gehören, bleiben dort.
    func restore(in context: ModelContext, by write: (ModelContext) throws -> Void = { try $0.save() }) throws {
        let routes = (try? context.fetch(FetchDescriptor<HomeRoute>())) ?? []
        guard !routes.contains(where: { $0.id == id }) else { return }
        let copy = HomeRoute(id: id, name: name, sport: sport, length: length, created: created, shape: [])
        copy.shapeData = shapeData
        copy.rule = rule
        copy.offer = offer
        copy.askedRaw = askedRaw
        context.insert(copy)
        for run in runs {
            guard let activity = HealthLink.living(run.id, context: context), activity.routeID == nil else { continue }
            activity.routeID = id
            activity.fitRaw = run.fitRaw
            activity.ownWhole = run.ownWhole
        }
        do {
            try write(context)
        } catch {
            context.rollback()
            throw error
        }
    }
}
