import Foundation
import Observation
import CoreLocation
import WeatherKit

/// Wind für heute: von Hand gewählt (gilt bis Mitternacht) oder – nur wenn der Nutzer es einschaltet – aus Apple Wetter
/// (Aufgabe 30). Dazu geht allein der auf ~1 km gerundete Ort des Reviers an Apple; die Hand-Eingabe bleibt Rückfall und hat Vorrang.
@MainActor
@Observable
final class WindStore {
    private static let dirKey = "wind.dir"
    private static let strengthKey = "wind.strength"
    private static let dayKey = "wind.day"
    /// Schalter „Wind aus Apple Wetter“ (Vorgabe aus, Datenblatt).
    static let forecastKey = "wind.forecast"
    private static let sourceKey = "wind.source"

    private(set) var direction: WindDir?
    /// Windstärke in Beaufort (0–8).
    private(set) var strength: Int = 2
    /// Wert stammt aus Apple Wetter (sonst von Hand).
    private(set) var fromForecast = false
    /// Pflicht-Hinweis von Apple Wetter (Logo + Rechtliches), sobald eine Vorhersage geladen wurde.
    private(set) var attribution: WeatherAttribution?

    func set(direction: WindDir?) {
        self.direction = direction
        fromForecast = false
        save()
    }

    func set(strength: Int) {
        self.strength = min(max(strength, 0), 8)
        fromForecast = false
        save()
    }

    /// Holt den aktuellen Wind aus Apple Wetter, wenn eingeschaltet und heute nichts von Hand gesetzt wurde.
    func refresh(at coord: Coord, force: Bool = false) async {
        guard UserDefaults.standard.bool(forKey: Self.forecastKey) else { return }
        if !force, direction != nil, !fromForecast { return }
        let loc = CLLocation(latitude: (coord.lat * 100).rounded() / 100, longitude: (coord.lon * 100).rounded() / 100)
        do {
            let current = try await WeatherService.shared.weather(for: loc, including: .current)
            direction = WindDir.nearest(current.wind.direction.converted(to: .degrees).value)
            strength = Self.beaufort(current.wind.speed.converted(to: .metersPerSecond).value)
            fromForecast = true
            save()
            attribution = try? await WeatherService.shared.attribution
        } catch {
            // Ohne Netz oder ohne Berechtigung bleibt die Hand-Eingabe.
        }
    }

    /// Beaufort aus m/s (obere Grenzen 0–7, darüber 8).
    nonisolated static func beaufort(_ ms: Double) -> Int {
        let limits = [0.3, 1.6, 3.4, 5.5, 8.0, 10.8, 13.9, 17.2]
        return limits.firstIndex { ms < $0 } ?? 8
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
            fromForecast = d.string(forKey: Self.sourceKey) == "apple"
        }
    }

    private func save() {
        let d = UserDefaults.standard
        d.set(direction?.rawValue, forKey: Self.dirKey)
        d.set(strength, forKey: Self.strengthKey)
        d.set(Self.today, forKey: Self.dayKey)
        d.set(fromForecast ? "apple" : "hand", forKey: Self.sourceKey)
    }

    private static var today: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }
}
