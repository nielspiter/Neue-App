import Foundation
import Observation

/// Wind für heute. Erste Fassung: von Hand gewählt (gilt bis Mitternacht). Eine Vorhersage über Apple Wetter folgt,
/// sobald die App-ID die Fähigkeit WeatherKit hat (siehe APP.md, „Wünsche“); dann bleibt die Hand-Eingabe als Rückfall.
@MainActor
@Observable
final class WindStore {
    private static let dirKey = "wind.dir"
    private static let strengthKey = "wind.strength"
    private static let dayKey = "wind.day"

    private(set) var direction: WindDir?
    /// Windstärke in Beaufort (0–8).
    private(set) var strength: Int = 2

    func set(direction: WindDir?) {
        self.direction = direction
        save()
    }

    func set(strength: Int) {
        self.strength = min(max(strength, 0), 8)
        save()
    }

    init() {
        let d = UserDefaults.standard
        if let shot = d.string(forKey: "shotWind") {
            direction = WindDir(rawValue: shot)
            strength = 3
            return
        }
        if d.string(forKey: Self.dayKey) == Self.today {
            direction = d.string(forKey: Self.dirKey).flatMap(WindDir.init(rawValue:))
            strength = d.object(forKey: Self.strengthKey) as? Int ?? 2
        }
    }

    private func save() {
        let d = UserDefaults.standard
        d.set(direction?.rawValue, forKey: Self.dirKey)
        d.set(strength, forKey: Self.strengthKey)
        d.set(Self.today, forKey: Self.dayKey)
    }

    private static var today: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }
}
