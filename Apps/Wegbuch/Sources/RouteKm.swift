import Foundation
import CoreLocation
import MapKit

/// Strecken-Kilometer für eine Fahrt von Hand (Video-Lücke 4, VIDEO_AUSWERTUNG.md): Start- und Zieladresse gehen nur auf
/// Knopfdruck an Apples Kartendienst (wie beim Ortsnamen der Automatik), der bis zu drei Autorouten mit Länge liefert.
/// Gespeichert wird nur die gewählte Kilometerzahl; der Tachostand bleibt maßgeblich.
enum RouteKm {
    enum Failure: Error { case address, route }

    /// Gehört eine Antwort noch zur Fahrt? Wurden Start oder Ziel während der Suche geändert, gälten ihre Kilometer der alten Strecke.
    static func stillAsked(from: String, to: String, for trip: Trip) -> Bool { trip.from == from && trip.to == to }

    /// Bis zu drei Routenlängen in km (gerundet, aufsteigend, ohne Doppelte).
    @MainActor
    static func options(from: String, to: String) async throws -> [Double] {
        let a = try await place(for: from)
        let b = try await place(for: to)
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(placemark: a))
        request.destination = MKMapItem(placemark: MKPlacemark(placemark: b))
        request.transportType = .automobile
        request.requestsAlternateRoutes = true
        let response: MKDirections.Response
        do {
            response = try await MKDirections(request: request).calculate()
        } catch {
            throw Failure.route
        }
        let km = Rules.routeChoices(response.routes.map { $0.distance / 1000 })
        if km.isEmpty { throw Failure.route }
        return km
    }

    @MainActor
    private static func place(for address: String) async throws -> CLPlacemark {
        let marks: [CLPlacemark]
        do {
            marks = try await CLGeocoder().geocodeAddressString(address.trimmed)
        } catch {
            throw Failure.address
        }
        guard let first = marks.first else { throw Failure.address }
        return first
    }
}
