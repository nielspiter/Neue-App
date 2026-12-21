import SwiftUI
import Observation

/// Uhr der App. Für Bildschirmfotos (`-shotStage`) steht sie wie die Statusleiste auf 9:41, sonst ist es die echte Zeit.
enum AppClock {
    static let isShot = UserDefaults.standard.object(forKey: "shotStage") != nil

    static var now: Date {
        guard isShot else { return Date() }
        return Calendar.current.date(bySettingHour: 9, minute: 41, second: 0, of: Date()) ?? Date()
    }
}

private struct NowKey: EnvironmentKey {
    static var defaultValue: Date { AppClock.now }
}

extension EnvironmentValues {
    /// Gezeigte Zeit; `RootView` stellt sie jede Minute und bei der Rückkehr in die App neu.
    var now: Date {
        get { self[NowKey.self] }
        set { self[NowKey.self] = newValue }
    }
}

/// „Hier ansitzen“: der für heute gewählte Sitz. Er steht im Ansitz oben und ist bei neuen Abschüssen und Sichtungen vorgewählt.
/// Gilt 16 Stunden, damit ein Nachtansitz über Mitternacht nicht abreißt.
@MainActor
@Observable
final class SitPlan {
    private static let seatKey = "sit.plan.seat"
    private static let sinceKey = "sit.plan.since"
    static let lasts: TimeInterval = 16 * 3600

    private(set) var seatID: UUID?
    @ObservationIgnored private var since: Date?
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let now: () -> Date

    init(defaults: UserDefaults = .standard, now: @escaping () -> Date = { AppClock.now }) {
        self.defaults = defaults
        self.now = now
        seatID = defaults.string(forKey: Self.seatKey).flatMap(UUID.init(uuidString:))
        since = defaults.object(forKey: Self.sinceKey) as? Date
        expire()
    }

    func choose(_ id: UUID) {
        seatID = id
        since = now()
        defaults.set(id.uuidString, forKey: Self.seatKey)
        defaults.set(since, forKey: Self.sinceKey)
    }

    func clear() {
        seatID = nil
        since = nil
        defaults.removeObject(forKey: Self.seatKey)
        defaults.removeObject(forKey: Self.sinceKey)
    }

    func expire() {
        guard seatID != nil else { return }
        guard let since, abs(now().timeIntervalSince(since)) < Self.lasts else { clear(); return }
    }
}

/// Was die Karte gerade zeigt: Mitte und Maßstab. Neue Einträge über das Plus nehmen die Kartenmitte, wenn nah genug herangezoomt ist.
@MainActor
@Observable
final class MapFocus {
    var center: Coord?
    var metersPerPoint: Double?

    /// Bis etwa 12 km Breite zeigt die Mitte eine brauchbare Stelle; darüber (Landes- oder Weltkarte) wäre sie geraten.
    static let usableMetersPerPoint = 30.0

    var usable: Coord? { Self.usable(center: center, metersPerPoint: metersPerPoint) }

    nonisolated static func usable(center: Coord?, metersPerPoint: Double?) -> Coord? {
        guard let center, let metersPerPoint, metersPerPoint <= usableMetersPerPoint else { return nil }
        return center
    }
}
