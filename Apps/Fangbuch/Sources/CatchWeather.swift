import Foundation
import CoreLocation
import SwiftData
import WeatherKit

/// Wetter zum Fang: beim Speichern einmal Apples Wetterdienst fragen (ungefährer Standort, nur "beim Benutzen").
/// Standort und Wetter bleiben im Fang auf dem iPhone. Ohne Freigabe, ohne Netz oder bei alten Fängen
/// trägt der Nutzer das Wetter selbst ein.
enum CatchWeather {
    /// Schalter bis zur Freigabe: erst `YES`, wenn die App-ID die Fähigkeit WeatherKit hat
    /// (Build-Einstellung `FANGBUCH_WEATHERKIT` in project.yml, siehe APP.md).
    static var isEnabled: Bool {
        (Bundle.main.object(forInfoDictionaryKey: "FangbuchWeatherKit") as? String)?.uppercased() == "YES"
    }

    /// Pflicht-Hinweis von Apple, wenn Wetterdaten angezeigt werden.
    static let legalURL = URL(string: "https://weatherkit.apple.com/legal-attribution.html")!

    /// Nur Fänge, die gerade passieren, bekommen das aktuelle Wetter (sonst wäre es falsch).
    static let freshWindow: TimeInterval = 2 * 3600
    static func isFresh(_ date: Date, now: Date = .now) -> Bool { abs(date.timeIntervalSince(now)) < freshWindow }

    enum Sky: String, CaseIterable, Identifiable {
        case clear, cloudy, rain, storm, fog, snow
        var id: String { rawValue }
        var title: String { T("weather.sky.\(rawValue)") }
        var symbol: String {
            switch self {
            case .clear: return "sun.max.fill"
            case .cloudy: return "cloud.fill"
            case .rain: return "cloud.rain.fill"
            case .storm: return "cloud.bolt.rain.fill"
            case .fog: return "cloud.fog.fill"
            case .snow: return "snowflake"
            }
        }

        /// Grobe Einordnung aus dem Symbolnamen des Wetterdienstes.
        static func from(symbolName name: String) -> Sky {
            if name.contains("bolt") { return .storm }
            if name.contains("snow") || name.contains("sleet") { return .snow }
            if name.contains("rain") || name.contains("drizzle") || name.contains("hail") { return .rain }
            if name.contains("fog") || name.contains("haze") || name.contains("smoke") { return .fog }
            if name.contains("sun") || name.contains("moon") { return .clear }
            return .cloudy
        }
    }

    enum Trend: String, CaseIterable {
        case rising, falling, steady
        var title: String { T("weather.trend.\(rawValue)") }
        var symbol: String {
            switch self {
            case .rising: return "arrow.up.right"
            case .falling: return "arrow.down.right"
            case .steady: return "arrow.right"
            }
        }
    }

    /// Luftdruck in drei Stufen für die eigene Auswertung.
    enum PressureBand: String, CaseIterable, Identifiable {
        case low, normal, high
        var id: String { rawValue }
        var title: String { T("weather.band.\(rawValue)") }
        static func of(_ hPa: Double) -> PressureBand {
            if hPa < 1009 { return .low }
            if hPa > 1022 { return .high }
            return .normal
        }
    }

    struct Snapshot: Equatable {
        var temperatureC: Double
        var pressureHPa: Double
        var sky: Sky
        var trend: Trend?
    }

    /// Koordinaten auf etwa einen Kilometer runden, bevor sie gefragt oder gespeichert werden.
    static func rounded(_ coordinate: CLLocationCoordinate2D) -> CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: (coordinate.latitude * 100).rounded() / 100,
                               longitude: (coordinate.longitude * 100).rounded() / 100)
    }

    /// Beim Speichern aufrufen. Scheitert still: dann bleibt das Feld zum Selbst-Eintragen.
    /// Der Nutzer kann den Fang löschen, während Ort oder Wetter noch unterwegs sind: Dann wird nichts mehr geschrieben.
    @MainActor
    static func attach(to item: Catch, in context: ModelContext) async {
        let uid = item.uid
        guard isEnabled, isFresh(item.date), !item.hasWeather else { return }
        guard let location = await OneShotLocation().fetch() else { return }
        let coordinate = rounded(location.coordinate)
        // Während der Frage nach dem Standort kann der Nutzer den Fang gelöscht oder auf einen anderen Tag gelegt haben.
        guard !item.isDeleted, item.modelContext != nil, CatchStore.exists(uid: uid, in: context), isFresh(item.date) else { return }
        // Der Ort gehört zum Fang, auch wenn der Wetterdienst nicht antwortet (am Wasser oft kein Netz).
        item.autoDate = item.date
        if !item.placeFromPhoto { item.store(place: coordinate) }
        do {
            let current = try await WeatherService.shared.weather(
                for: CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude), including: .current)
            let trend: Trend?
            switch current.pressureTrend {
            case .rising: trend = .rising
            case .falling: trend = .falling
            case .steady: trend = .steady
            @unknown default: trend = nil
            }
            guard !item.isDeleted, item.modelContext != nil, CatchStore.exists(uid: uid, in: context), isFresh(item.date) else { return }
            item.apply(Snapshot(temperatureC: current.temperature.converted(to: .celsius).value,
                                pressureHPa: current.pressure.converted(to: .hectopascals).value,
                                sky: Sky.from(symbolName: current.symbolName), trend: trend),
                       coordinate: item.placeFromPhoto ? nil : coordinate)
        } catch {
            return
        }
    }
}

/// Einmal den ungefähren Standort holen, mit Zeitlimit.
@MainActor
final class OneShotLocation: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocation?, Never>?

    func fetch() async -> CLLocation? {
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        return await withCheckedContinuation { continuation in
            self.continuation = continuation
            handle(manager.authorizationStatus)
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(12))
                self.finish(nil)
            }
        }
    }

    private func handle(_ status: CLAuthorizationStatus) {
        switch status {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways: manager.requestLocation()
        default: finish(nil)
        }
    }

    private func finish(_ location: CLLocation?) {
        continuation?.resume(returning: location)
        continuation = nil
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            guard self.continuation != nil, status != .notDetermined else { return }
            self.handle(status)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let last = locations.last
        Task { @MainActor in self.finish(last) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in self.finish(nil) }
    }
}
