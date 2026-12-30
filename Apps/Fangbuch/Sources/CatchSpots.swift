import Foundation
import CoreLocation
import MapKit

/// Fangplätze für die eigene Karte: nur aus Fängen mit gespeichertem (auf etwa 1 km gerundetem) Ort, eine Nadel je Stelle.
/// Reine Logik, getestet. Nadeln entstehen nur aus Fängen, nie durch Antippen oder Zoomen der Karte.
struct CatchSpot: Identifiable, Hashable {
    let id: String
    let latitude: Double
    let longitude: Double
    /// Neuester Gewässername an dieser Stelle, sonst leer.
    let water: String
    let count: Int

    var coordinate: CLLocationCoordinate2D { CLLocationCoordinate2D(latitude: latitude, longitude: longitude) }

    static func key(_ item: Catch) -> String? {
        guard let latitude = item.latitude, let longitude = item.longitude else { return nil }
        let place = CatchWeather.rounded(CLLocationCoordinate2D(latitude: latitude, longitude: longitude))
        guard CLLocationCoordinate2DIsValid(place) else { return nil }
        return String(format: "%.2f/%.2f", place.latitude, place.longitude)
    }

    static func items(_ catches: [Catch], at id: String) -> [Catch] {
        catches.filter { key($0) == id }.sorted { $0.date > $1.date }
    }

    /// Zuletzt beangelte Stelle zuerst.
    static func all(_ catches: [Catch]) -> [CatchSpot] {
        var groups: [String: [Catch]] = [:]
        for item in catches {
            if let id = key(item) { groups[id, default: []].append(item) }
        }
        let sorted: [(id: String, items: [Catch])] = groups
            .map { (id: $0.key, items: $0.value.sorted { $0.date > $1.date }) }
            .sorted { $0.items[0].date == $1.items[0].date ? $0.id < $1.id : $0.items[0].date > $1.items[0].date }
        return sorted.compactMap { group -> CatchSpot? in
            guard let latitude = group.items[0].latitude, let longitude = group.items[0].longitude else { return nil }
            let place = CatchWeather.rounded(CLLocationCoordinate2D(latitude: latitude, longitude: longitude))
            let names = group.items.map { $0.water.trimmingCharacters(in: .whitespacesAndNewlines) }
            return CatchSpot(id: group.id, latitude: place.latitude, longitude: place.longitude,
                             water: names.first { !$0.isEmpty } ?? "", count: group.items.count)
        }
    }

    /// Ausschnitt, der alle Nadeln zeigt, mindestens einige Kilometer weit.
    static func region(_ spots: [CatchSpot]) -> MKCoordinateRegion {
        let latitudes = spots.map(\.latitude)
        let longitudes = spots.map(\.longitude)
        let south = latitudes.min() ?? 51, north = latitudes.max() ?? 51
        let west = longitudes.min() ?? 10, east = longitudes.max() ?? 10
        let center = CLLocationCoordinate2D(latitude: (south + north) / 2, longitude: (west + east) / 2)
        let tall: Double = min(max((north - south) * 1.4, 0.08), 160)
        let wide: Double = min(max((east - west) * 1.4, 0.08), 350)
        return MKCoordinateRegion(center: center, span: MKCoordinateSpan(latitudeDelta: tall, longitudeDelta: wide))
    }
}

extension Catch {
    /// Ort weglassen: Die Nadel verschwindet, Fang, Foto und Wetter bleiben. Die Uhr am Wasser (`zoneID`) bleibt stehen.
    func removePlace() {
        latitude = nil
        longitude = nil
        placeFromPhoto = false
    }
}
