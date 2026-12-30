import Foundation
import CoreLocation
import Observation

/// Eigener Standort, nur auf dem iPhone (für „Mein Standort“ und den Ort neuer Einträge). Wird nirgends hingeschickt.
@MainActor
@Observable
final class LocationProvider: NSObject, CLLocationManagerDelegate {
    @ObservationIgnored private let manager = CLLocationManager()
    private(set) var last: Coord?
    private(set) var status: CLAuthorizationStatus = .notDetermined

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyNearestTenMeters
        status = manager.authorizationStatus
    }

    /// Nutzt den Standort, wenn er schon erlaubt ist, ohne zu fragen.
    func resume() {
        guard UserDefaults.standard.object(forKey: "shotStage") == nil, Self.mayResume(status) else { return }
        manager.startUpdatingLocation()
    }

    nonisolated static func mayResume(_ status: CLAuthorizationStatus) -> Bool { status == .authorizedWhenInUse || status == .authorizedAlways }

    /// Fragt nach dem Standort. Nur aufrufen, wo er gerade gebraucht wird; bei „Nein“ wählt man die Stelle auf der Karte.
    func request() {
        // Bildschirmfotos in der CI: keine Standortfrage, sie würde jedes Foto verdecken.
        guard UserDefaults.standard.object(forKey: "shotStage") == nil else { return }
        if status == .notDetermined { manager.requestWhenInUseAuthorization() }
        manager.startUpdatingLocation()
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let best = locations.last, Self.isUsable(accuracy: best.horizontalAccuracy) else { return }
        let coord = Coord(best.coordinate)
        Task { @MainActor in self.last = coord }
    }

    /// Nur Orte auf etwa 150 m genau. Mit „Genauer Standort: aus“ liefert iOS einen Kreis von Kilometern – das wäre ein falscher Ort im Revier.
    nonisolated static func isUsable(accuracy: Double) -> Bool { accuracy >= 0 && accuracy <= 150 }

    var isDenied: Bool { status == .denied || status == .restricted }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let s = manager.authorizationStatus
        Task { @MainActor in
            self.status = s
            if s == .denied || s == .restricted { self.last = nil }
            if s == .authorizedWhenInUse || s == .authorizedAlways { self.manager.startUpdatingLocation() }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {}
}
