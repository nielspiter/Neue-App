import Foundation

/// Ein laufender Block, gesichert für den Fall, dass die App zwischendurch beendet wird (nur auf dem iPhone).
struct TimerRun: Codable, Equatable {
    static let key = "leichtraum.timerRun"

    /// Anlegezeit des Raums, sein eindeutiges Merkmal.
    let space: Double
    let task: String
    /// Länge des Blocks in Sekunden.
    let total: Int
    var end: Date
    /// Gesetzt = pausiert, so viele Sekunden sind übrig.
    var pausedLeft: Int?
    var checked: [Int] = []

    init(space: Space, task: PlanTask, total: Int, end: Date) {
        self.space = space.createdAt.timeIntervalSinceReferenceDate
        self.task = task.id
        self.total = total
        self.end = end
    }

    func left(at now: Date) -> Int { pausedLeft ?? min(total, max(0, Int(end.timeIntervalSince(now).rounded(.up)))) }

    /// Gelaufene Minuten, mindestens eine.
    static func minutes(total: Int, left: Int) -> Int { max(1, Int((Double(total - left) / 60).rounded())) }

    /// Zu welchem Tag der Block zählt: War die Zeit gestern Abend um und die App ist erst heute wieder offen, zählt gestern.
    static func day(end: Date?, isPaused: Bool, now: Date = .now) -> Date {
        guard let end, !isPaused else { return now }
        return min(end, now)
    }

    static func load(_ defaults: UserDefaults = .standard) -> TimerRun? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(TimerRun.self, from: $0) }
    }

    func save(_ defaults: UserDefaults = .standard) { defaults.set(try? JSONEncoder().encode(self), forKey: Self.key) }

    static func clear(_ defaults: UserDefaults = .standard) { defaults.removeObject(forKey: key) }

    /// Raum und Aufgabe dazu. `nil`, wenn es sie nicht mehr gibt oder die Aufgabe schon erledigt ist.
    func find(in spaces: [Space]) -> (space: Space, task: PlanTask)? {
        guard let found = spaces.first(where: { abs($0.createdAt.timeIntervalSinceReferenceDate - space) < 0.001 }),
              let own = found.tasks.first(where: { $0.id == task && !$0.isDone }) else { return nil }
        return (found, own)
    }
}
