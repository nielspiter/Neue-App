import Foundation

/// Flughafen aus der eingebauten Tabelle (nur auf dem Gerät; Quelle: öffentliche Koordinaten, gerundet auf 4 Stellen).
struct Airport: Hashable, Identifiable, Sendable {
    let iata: String
    let city: String
    let country: String
    let lat: Double
    let lon: Double
    let timeZoneID: String

    var id: String { iata }
    var timeZone: TimeZone { TimeZone(identifier: timeZoneID) ?? .gmt }
    /// Gilt die EU-Verordnung 261/2004 bei Abflug hier? (EU, Island, Norwegen, Liechtenstein, Schweiz)
    var inEU261Area: Bool { Airports.eu261Countries.contains(country) }
}

enum Airports {
    /// EU-Staaten + EWR + Schweiz (Geltungsbereich der Verordnung 261/2004).
    static let eu261Countries: Set<String> = [
        "AT", "BE", "BG", "HR", "CY", "CZ", "DK", "EE", "FI", "FR", "DE", "GR", "HU", "IE", "IT", "LV", "LT", "LU",
        "MT", "NL", "PL", "PT", "RO", "SK", "SI", "ES", "SE", "IS", "NO", "LI", "CH"
    ]

    static let all: [Airport] = [
        Airport(iata: "VIE", city: "Wien", country: "AT", lat: 48.1103, lon: 16.5697, timeZoneID: "Europe/Vienna"),
        Airport(iata: "SZG", city: "Salzburg", country: "AT", lat: 47.7933, lon: 13.0043, timeZoneID: "Europe/Vienna"),
        Airport(iata: "INN", city: "Innsbruck", country: "AT", lat: 47.2602, lon: 11.3440, timeZoneID: "Europe/Vienna"),
        Airport(iata: "GRZ", city: "Graz", country: "AT", lat: 46.9911, lon: 15.4396, timeZoneID: "Europe/Vienna"),
        Airport(iata: "FRA", city: "Frankfurt", country: "DE", lat: 50.0379, lon: 8.5622, timeZoneID: "Europe/Berlin"),
        Airport(iata: "MUC", city: "München", country: "DE", lat: 48.3538, lon: 11.7861, timeZoneID: "Europe/Berlin"),
        Airport(iata: "BER", city: "Berlin", country: "DE", lat: 52.3667, lon: 13.5033, timeZoneID: "Europe/Berlin"),
        Airport(iata: "HAM", city: "Hamburg", country: "DE", lat: 53.6304, lon: 9.9882, timeZoneID: "Europe/Berlin"),
        Airport(iata: "DUS", city: "Düsseldorf", country: "DE", lat: 51.2895, lon: 6.7668, timeZoneID: "Europe/Berlin"),
        Airport(iata: "CGN", city: "Köln/Bonn", country: "DE", lat: 50.8659, lon: 7.1427, timeZoneID: "Europe/Berlin"),
        Airport(iata: "STR", city: "Stuttgart", country: "DE", lat: 48.6899, lon: 9.2220, timeZoneID: "Europe/Berlin"),
        Airport(iata: "ZRH", city: "Zürich", country: "CH", lat: 47.4582, lon: 8.5555, timeZoneID: "Europe/Zurich"),
        Airport(iata: "GVA", city: "Genf", country: "CH", lat: 46.2381, lon: 6.1090, timeZoneID: "Europe/Zurich"),
        Airport(iata: "AMS", city: "Amsterdam", country: "NL", lat: 52.3105, lon: 4.7683, timeZoneID: "Europe/Amsterdam"),
        Airport(iata: "BRU", city: "Brüssel", country: "BE", lat: 50.9010, lon: 4.4844, timeZoneID: "Europe/Brussels"),
        Airport(iata: "CDG", city: "Paris CDG", country: "FR", lat: 49.0097, lon: 2.5479, timeZoneID: "Europe/Paris"),
        Airport(iata: "ORY", city: "Paris Orly", country: "FR", lat: 48.7262, lon: 2.3652, timeZoneID: "Europe/Paris"),
        Airport(iata: "NCE", city: "Nizza", country: "FR", lat: 43.6584, lon: 7.2159, timeZoneID: "Europe/Paris"),
        Airport(iata: "LHR", city: "London Heathrow", country: "GB", lat: 51.4700, lon: -0.4543, timeZoneID: "Europe/London"),
        Airport(iata: "LGW", city: "London Gatwick", country: "GB", lat: 51.1537, lon: -0.1821, timeZoneID: "Europe/London"),
        Airport(iata: "DUB", city: "Dublin", country: "IE", lat: 53.4264, lon: -6.2499, timeZoneID: "Europe/Dublin"),
        Airport(iata: "MAD", city: "Madrid", country: "ES", lat: 40.4983, lon: -3.5676, timeZoneID: "Europe/Madrid"),
        Airport(iata: "BCN", city: "Barcelona", country: "ES", lat: 41.2974, lon: 2.0833, timeZoneID: "Europe/Madrid"),
        Airport(iata: "PMI", city: "Palma", country: "ES", lat: 39.5517, lon: 2.7388, timeZoneID: "Europe/Madrid"),
        Airport(iata: "AGP", city: "Málaga", country: "ES", lat: 36.6749, lon: -4.4991, timeZoneID: "Europe/Madrid"),
        Airport(iata: "LPA", city: "Gran Canaria", country: "ES", lat: 27.9319, lon: -15.3866, timeZoneID: "Atlantic/Canary"),
        Airport(iata: "TFS", city: "Teneriffa Süd", country: "ES", lat: 28.0445, lon: -16.5725, timeZoneID: "Atlantic/Canary"),
        Airport(iata: "LIS", city: "Lissabon", country: "PT", lat: 38.7742, lon: -9.1342, timeZoneID: "Europe/Lisbon"),
        Airport(iata: "FAO", city: "Faro", country: "PT", lat: 37.0144, lon: -7.9659, timeZoneID: "Europe/Lisbon"),
        Airport(iata: "FCO", city: "Rom", country: "IT", lat: 41.8003, lon: 12.2389, timeZoneID: "Europe/Rome"),
        Airport(iata: "MXP", city: "Mailand", country: "IT", lat: 45.6306, lon: 8.7281, timeZoneID: "Europe/Rome"),
        Airport(iata: "VCE", city: "Venedig", country: "IT", lat: 45.5053, lon: 12.3519, timeZoneID: "Europe/Rome"),
        Airport(iata: "NAP", city: "Neapel", country: "IT", lat: 40.8860, lon: 14.2908, timeZoneID: "Europe/Rome"),
        Airport(iata: "ATH", city: "Athen", country: "GR", lat: 37.9364, lon: 23.9445, timeZoneID: "Europe/Athens"),
        Airport(iata: "HER", city: "Heraklion", country: "GR", lat: 35.3397, lon: 25.1803, timeZoneID: "Europe/Athens"),
        Airport(iata: "CPH", city: "Kopenhagen", country: "DK", lat: 55.6180, lon: 12.6508, timeZoneID: "Europe/Copenhagen"),
        Airport(iata: "ARN", city: "Stockholm", country: "SE", lat: 59.6498, lon: 17.9238, timeZoneID: "Europe/Stockholm"),
        Airport(iata: "OSL", city: "Oslo", country: "NO", lat: 60.1976, lon: 11.1004, timeZoneID: "Europe/Oslo"),
        Airport(iata: "HEL", city: "Helsinki", country: "FI", lat: 60.3172, lon: 24.9633, timeZoneID: "Europe/Helsinki"),
        Airport(iata: "KEF", city: "Reykjavík", country: "IS", lat: 63.9850, lon: -22.6056, timeZoneID: "Atlantic/Reykjavik"),
        Airport(iata: "WAW", city: "Warschau", country: "PL", lat: 52.1657, lon: 20.9671, timeZoneID: "Europe/Warsaw"),
        Airport(iata: "KRK", city: "Krakau", country: "PL", lat: 50.0777, lon: 19.7848, timeZoneID: "Europe/Warsaw"),
        Airport(iata: "PRG", city: "Prag", country: "CZ", lat: 50.1008, lon: 14.2600, timeZoneID: "Europe/Prague"),
        Airport(iata: "BUD", city: "Budapest", country: "HU", lat: 47.4298, lon: 19.2611, timeZoneID: "Europe/Budapest"),
        Airport(iata: "IST", city: "Istanbul", country: "TR", lat: 41.2753, lon: 28.7519, timeZoneID: "Europe/Istanbul"),
        Airport(iata: "AYT", city: "Antalya", country: "TR", lat: 36.8987, lon: 30.8005, timeZoneID: "Europe/Istanbul"),
        Airport(iata: "DXB", city: "Dubai", country: "AE", lat: 25.2532, lon: 55.3657, timeZoneID: "Asia/Dubai"),
        Airport(iata: "DOH", city: "Doha", country: "QA", lat: 25.2731, lon: 51.6081, timeZoneID: "Asia/Qatar"),
        Airport(iata: "HRG", city: "Hurghada", country: "EG", lat: 27.1783, lon: 33.7994, timeZoneID: "Africa/Cairo"),
        Airport(iata: "JFK", city: "New York JFK", country: "US", lat: 40.6413, lon: -73.7781, timeZoneID: "America/New_York"),
        Airport(iata: "EWR", city: "Newark", country: "US", lat: 40.6895, lon: -74.1745, timeZoneID: "America/New_York"),
        Airport(iata: "ORD", city: "Chicago", country: "US", lat: 41.9742, lon: -87.9073, timeZoneID: "America/Chicago"),
        Airport(iata: "LAX", city: "Los Angeles", country: "US", lat: 33.9416, lon: -118.4085, timeZoneID: "America/Los_Angeles"),
        Airport(iata: "SFO", city: "San Francisco", country: "US", lat: 37.6213, lon: -122.3790, timeZoneID: "America/Los_Angeles"),
        Airport(iata: "MIA", city: "Miami", country: "US", lat: 25.7959, lon: -80.2870, timeZoneID: "America/New_York"),
        Airport(iata: "YYZ", city: "Toronto", country: "CA", lat: 43.6777, lon: -79.6248, timeZoneID: "America/Toronto"),
        Airport(iata: "BKK", city: "Bangkok", country: "TH", lat: 13.6900, lon: 100.7501, timeZoneID: "Asia/Bangkok"),
        Airport(iata: "SIN", city: "Singapur", country: "SG", lat: 1.3644, lon: 103.9915, timeZoneID: "Asia/Singapore"),
        Airport(iata: "HND", city: "Tokio Haneda", country: "JP", lat: 35.5494, lon: 139.7798, timeZoneID: "Asia/Tokyo"),
        Airport(iata: "GRU", city: "São Paulo", country: "BR", lat: -23.4356, lon: -46.4731, timeZoneID: "America/Sao_Paulo"),
        Airport(iata: "CPT", city: "Kapstadt", country: "ZA", lat: -33.9715, lon: 18.6021, timeZoneID: "Africa/Johannesburg")
    ]

    private static let byCode: [String: Airport] = Dictionary(uniqueKeysWithValues: all.map { ($0.iata, $0) })

    static func find(_ iata: String) -> Airport? { byCode[iata.uppercased()] }

    /// Großkreis-Entfernung in Kilometern (Haversine, Erdradius 6371 km), so wie sie für EU 261 zählt.
    static func distanceKm(_ a: Airport, _ b: Airport) -> Double {
        let r = 6371.0
        let p1 = a.lat * .pi / 180, p2 = b.lat * .pi / 180
        let dp = (b.lat - a.lat) * .pi / 180, dl = (b.lon - a.lon) * .pi / 180
        let h = sin(dp / 2) * sin(dp / 2) + cos(p1) * cos(p2) * sin(dl / 2) * sin(dl / 2)
        return 2 * r * atan2(sqrt(h), sqrt(1 - h))
    }

    static func distanceKm(_ from: String, _ to: String) -> Double? {
        guard let a = find(from), let b = find(to) else { return nil }
        return distanceKm(a, b)
    }
}

/// Fluggesellschaft (Kürzel aus der Flugnummer). Nur für EU-261-Prüfung und Logbuch.
struct Airline: Hashable, Sendable {
    let code: String
    let name: String
    /// Sitz in der EU/EWR/Schweiz („Luftfahrtunternehmen der Gemeinschaft“).
    let euCarrier: Bool
}

enum Airlines {
    static let all: [Airline] = [
        Airline(code: "OS", name: "Austrian", euCarrier: true),
        Airline(code: "LH", name: "Lufthansa", euCarrier: true),
        Airline(code: "LX", name: "Swiss", euCarrier: true),
        Airline(code: "EW", name: "Eurowings", euCarrier: true),
        Airline(code: "4Y", name: "Discover", euCarrier: true),
        Airline(code: "DE", name: "Condor", euCarrier: true),
        Airline(code: "X3", name: "TUIfly", euCarrier: true),
        Airline(code: "FR", name: "Ryanair", euCarrier: true),
        Airline(code: "U2", name: "easyJet", euCarrier: true),
        Airline(code: "W6", name: "Wizz Air", euCarrier: true),
        Airline(code: "VY", name: "Vueling", euCarrier: true),
        Airline(code: "AF", name: "Air France", euCarrier: true),
        Airline(code: "KL", name: "KLM", euCarrier: true),
        Airline(code: "IB", name: "Iberia", euCarrier: true),
        Airline(code: "AZ", name: "ITA Airways", euCarrier: true),
        Airline(code: "TP", name: "TAP", euCarrier: true),
        Airline(code: "SK", name: "SAS", euCarrier: true),
        Airline(code: "AY", name: "Finnair", euCarrier: true),
        Airline(code: "LO", name: "LOT", euCarrier: true),
        Airline(code: "A3", name: "Aegean", euCarrier: true),
        Airline(code: "SN", name: "Brussels Airlines", euCarrier: true),
        Airline(code: "EI", name: "Aer Lingus", euCarrier: true),
        Airline(code: "BA", name: "British Airways", euCarrier: false),
        Airline(code: "TK", name: "Turkish Airlines", euCarrier: false),
        Airline(code: "EK", name: "Emirates", euCarrier: false),
        Airline(code: "QR", name: "Qatar Airways", euCarrier: false),
        Airline(code: "UA", name: "United", euCarrier: false),
        Airline(code: "DL", name: "Delta", euCarrier: false),
        Airline(code: "AA", name: "American", euCarrier: false),
        Airline(code: "PC", name: "Pegasus", euCarrier: false)
    ]

    private static let byCode: [String: Airline] = Dictionary(uniqueKeysWithValues: all.map { ($0.code, $0) })

    static func find(_ code: String) -> Airline? { byCode[code.uppercased()] }

    /// Kürzel aus einer Flugnummer, z. B. „LH 400“ → „LH“.
    static func code(ofFlight number: String) -> String {
        let n = FlightNumber.normalize(number)
        return String(n.prefix(2))
    }
}

enum FlightNumber {
    /// „lh400“, „LH 0400“ → „LH400“. Leer, wenn es keine Flugnummer sein kann.
    static func normalize(_ raw: String) -> String {
        let s = raw.uppercased().filter { $0.isLetter || $0.isNumber }
        guard s.count >= 3, s.count <= 7 else { return "" }
        let code = String(s.prefix(2))
        var digits = String(s.dropFirst(2))
        guard code.contains(where: \.isLetter) else { return "" }
        // 1–4 Ziffern, danach höchstens ein Buchstabe (z. B. „LH400A“).
        let numberPart = digits.last?.isLetter == true ? String(digits.dropLast()) : digits
        guard (1...4).contains(numberPart.count), numberPart.allSatisfy(\.isNumber) else { return "" }
        while digits.count > 1, digits.first == "0", digits.dropFirst().first?.isNumber == true { digits.removeFirst() }
        return code + digits
    }

    /// Anzeige mit Leerzeichen: „LH400“ → „LH 400“.
    static func display(_ normalized: String) -> String {
        guard normalized.count > 2 else { return normalized }
        return String(normalized.prefix(2)) + " " + String(normalized.dropFirst(2))
    }
}
