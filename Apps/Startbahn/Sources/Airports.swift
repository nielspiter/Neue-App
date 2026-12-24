import Foundation

/// Flughafen aus der eingebauten Tabelle (nur auf dem Gerät). Die häufigsten stehen hier im Code, alle übrigen mit IATA-Kürzel in
/// `Resources/airports.tsv` (Quelle: Datensatz „airportsdata“ 2026-12-07, MIT-Lizenz, Koordinaten auf 4 Stellen gerundet).
struct Airport: Hashable, Identifiable, Sendable {
    let iata: String
    /// Stadt laut Tabelle (meist englisch oder örtlich). Angezeigt wird `city`.
    let baseCity: String
    let country: String
    let lat: Double
    let lon: Double
    let timeZoneID: String
    /// Name des Flughafens, wenn er sich von der Stadt unterscheidet.
    var name: String = ""

    var id: String { iata }
    /// Stadt in der Sprache der App.
    var city: String { cityName(in: AppLang.current) }

    func cityName(in language: String) -> String { CityNames.byCode[iata]?.name(in: language) ?? baseCity }
    /// Nur die Stadt, ohne den Namen des Flughafens dahinter („New York“ statt „New York JFK“).
    var town: String { CityNames.byCode[iata]?.town(in: AppLang.current) ?? baseCity }
    var timeZone: TimeZone { TimeZone(identifier: timeZoneID) ?? .gmt }
    /// Gilt die EU-Verordnung 261/2004 bei Abflug hier? (EU, Island, Norwegen, Liechtenstein, Schweiz)
    var inEU261Area: Bool { Airports.eu261Countries.contains(country) }
}

/// Namen der bekanntesten Städte in den acht Sprachen der App (`Resources/citynames.tsv`): zum Anzeigen und zum Suchen.
struct CityNames: Sendable {
    /// Unterscheidet mehrere Flughäfen einer Stadt, z. B. „Heathrow“.
    let suffix: String
    let names: [String]

    static let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    func name(in language: String) -> String {
        suffix.isEmpty ? town(in: language) : town(in: language) + " " + suffix
    }

    func town(in language: String) -> String { names[Self.languages.firstIndex(of: language) ?? 1] }

    static let byCode: [String: CityNames] = {
        guard let url = Bundle.main.url(forResource: "citynames", withExtension: "tsv"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return [:] }
        var table: [String: CityNames] = [:]
        for line in text.split(separator: "\n") {
            let p = line.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
            if p.count == 10 { table[p[0]] = CityNames(suffix: p[1], names: Array(p[2...])) }
        }
        return table
    }()
}

/// Suchwörter, die kein Stadtname sind: Inseln, Regionen, zweite Schreibweisen. Nur für die Suche, nie zum Anzeigen.
enum SearchWords {
    /// Ein Ziel mit seinen Namen in den Sprachen der App und den Flughäfen dafür, der wichtigste zuerst.
    private static let places: [(names: String, codes: String)] = [
        ("Mallorca|Majorca|Majorque|Maiorca|Majorka|Palma de Mallorca", "PMI"), ("Menorca|Minorca|Minorque|Minorka", "MAH"),
        ("Ibiza|Eivissa", "IBZ"), ("Balearen|Baleares|Balearic Islands", "PMI IBZ MAH"),
        ("Teneriffa|Tenerife|Teneryfa", "TFS TFN"), ("Lanzarote", "ACE"), ("Fuerteventura", "FUE"), ("La Palma", "SPC"),
        ("Kanaren|Kanarische Inseln|Canary Islands|Canarias|Canaries|Canarie|Canárias|Canarische Eilanden|Wyspy Kanaryjskie", "LPA TFS ACE FUE"),
        ("Kreta|Crete|Crète|Creta", "HER CHQ JSH"), ("Rhodos|Rhodes|Rodas|Rodi|Rodes|Rodos", "RHO"), ("Korfu|Corfu|Corfou|Corfú|Corfù", "CFU"),
        ("Kos", "KGS"), ("Zakynthos|Zante", "ZTH"), ("Santorin|Santorini|Santoryn", "JTR"), ("Mykonos|Mikonos", "JMK"),
        ("Kefalonia|Cefalonia|Kefallonia", "EFL"), ("Zypern|Cyprus|Chypre|Chipre|Cipro|Cypr", "LCA PFO"), ("Paphos|Pafos", "PFO"),
        ("Malta|Malte|Valletta", "MLA"), ("Sizilien|Sicily|Sicile|Sicilia|Sicilië|Sycylia", "CTA PMO TPS"),
        ("Sardinien|Sardinia|Sardaigne|Cerdeña|Sardegna|Sardenha|Sardinië|Sardynia", "OLB CAG AHO"),
        ("Korsika|Corsica|Corse|Córcega|Córsega|Korsyka", "AJA BIA FSC CLY"), ("Madeira|Madère|Madera", "FNC"),
        ("Azoren|Azores|Açores|Azzorre|Azory", "PDL TER"), ("Algarve", "FAO"), ("Costa del Sol|Andalusien|Andalucía|Andalusia", "AGP"),
        ("Costa Blanca", "ALC"), ("Costa Brava|Gerona", "GRO"), ("Türkische Riviera|Side|Alanya", "AYT"), ("Marmaris", "DLM"),
        ("Izmir|Smyrna", "ADB"), ("Scharm El-Scheich|Sharm el Sheikh", "SSH"), ("Djerba|Jerba|Dżerba", "DJE"),
        ("Kiew|Kiev|Kyiv|Kijów", "KBP IEV"), ("Cracow|Krakow|Cracovie|Cracovia", "KRK"), ("Bali", "DPS"), ("Phuket", "HKT"),
        ("Koh Samui", "USM"), ("Malediven|Maldives|Maldivas|Maldive|Malediwy", "MLE"), ("Mauritius|Maurice|Mauricio|Maurícia", "MRU"),
        ("Seychellen|Seychelles|Seszele", "SEZ"), ("Dominikanische Republik|Dominican Republic", "PUJ"), ("Hawaii|Hawai", "HNL"),
        ("Sri Lanka", "CMB"), ("Sansibar|Zanzibar", "ZNZ"), ("Island|Iceland|Islande|Islandia|Islanda|IJsland", "KEF"),
        ("Mulhouse|Mülhausen|Freiburg", "BSL"), ("Allgäu", "FMM"), ("Montenegro", "TIV TGD"), ("Istrien|Istria|Istra", "PUY")
    ]

    static let byCode: [String: [String]] = {
        var table: [String: [String]] = [:]
        for place in places {
            let names = place.names.split(separator: "|").map(String.init)
            for code in place.codes.split(separator: " ") { table[String(code), default: []] += names }
        }
        return table
    }()
}

enum Airports {
    /// EU-Staaten + EWR + Schweiz (Geltungsbereich der Verordnung 261/2004), dazu die Gebiete in äußerster Randlage Frankreichs
    /// und Åland mit eigenem Länderkürzel.
    static let eu261Countries: Set<String> = [
        "AT", "BE", "BG", "HR", "CY", "CZ", "DK", "EE", "FI", "FR", "DE", "GR", "HU", "IE", "IT", "LV", "LT", "LU",
        "MT", "NL", "PL", "PT", "RO", "SK", "SI", "ES", "SE", "IS", "NO", "LI", "CH",
        "GP", "MQ", "GF", "RE", "YT", "MF", "AX"
    ]

    static let common: [Airport] = [
        Airport(iata: "VIE", baseCity: "Wien", country: "AT", lat: 48.1103, lon: 16.5697, timeZoneID: "Europe/Vienna"),
        Airport(iata: "SZG", baseCity: "Salzburg", country: "AT", lat: 47.7933, lon: 13.0043, timeZoneID: "Europe/Vienna"),
        Airport(iata: "INN", baseCity: "Innsbruck", country: "AT", lat: 47.2602, lon: 11.3440, timeZoneID: "Europe/Vienna"),
        Airport(iata: "GRZ", baseCity: "Graz", country: "AT", lat: 46.9911, lon: 15.4396, timeZoneID: "Europe/Vienna"),
        Airport(iata: "FRA", baseCity: "Frankfurt", country: "DE", lat: 50.0379, lon: 8.5622, timeZoneID: "Europe/Berlin"),
        Airport(iata: "MUC", baseCity: "München", country: "DE", lat: 48.3538, lon: 11.7861, timeZoneID: "Europe/Berlin"),
        Airport(iata: "BER", baseCity: "Berlin", country: "DE", lat: 52.3667, lon: 13.5033, timeZoneID: "Europe/Berlin"),
        Airport(iata: "HAM", baseCity: "Hamburg", country: "DE", lat: 53.6304, lon: 9.9882, timeZoneID: "Europe/Berlin"),
        Airport(iata: "DUS", baseCity: "Düsseldorf", country: "DE", lat: 51.2895, lon: 6.7668, timeZoneID: "Europe/Berlin"),
        Airport(iata: "CGN", baseCity: "Köln/Bonn", country: "DE", lat: 50.8659, lon: 7.1427, timeZoneID: "Europe/Berlin"),
        Airport(iata: "STR", baseCity: "Stuttgart", country: "DE", lat: 48.6899, lon: 9.2220, timeZoneID: "Europe/Berlin"),
        Airport(iata: "ZRH", baseCity: "Zürich", country: "CH", lat: 47.4582, lon: 8.5555, timeZoneID: "Europe/Zurich"),
        Airport(iata: "GVA", baseCity: "Genf", country: "CH", lat: 46.2381, lon: 6.1090, timeZoneID: "Europe/Zurich"),
        Airport(iata: "AMS", baseCity: "Amsterdam", country: "NL", lat: 52.3105, lon: 4.7683, timeZoneID: "Europe/Amsterdam"),
        Airport(iata: "BRU", baseCity: "Brüssel", country: "BE", lat: 50.9010, lon: 4.4844, timeZoneID: "Europe/Brussels"),
        Airport(iata: "CDG", baseCity: "Paris CDG", country: "FR", lat: 49.0097, lon: 2.5479, timeZoneID: "Europe/Paris"),
        Airport(iata: "ORY", baseCity: "Paris Orly", country: "FR", lat: 48.7262, lon: 2.3652, timeZoneID: "Europe/Paris"),
        Airport(iata: "NCE", baseCity: "Nizza", country: "FR", lat: 43.6584, lon: 7.2159, timeZoneID: "Europe/Paris"),
        Airport(iata: "LHR", baseCity: "London Heathrow", country: "GB", lat: 51.4700, lon: -0.4543, timeZoneID: "Europe/London"),
        Airport(iata: "LGW", baseCity: "London Gatwick", country: "GB", lat: 51.1537, lon: -0.1821, timeZoneID: "Europe/London"),
        Airport(iata: "DUB", baseCity: "Dublin", country: "IE", lat: 53.4264, lon: -6.2499, timeZoneID: "Europe/Dublin"),
        Airport(iata: "MAD", baseCity: "Madrid", country: "ES", lat: 40.4983, lon: -3.5676, timeZoneID: "Europe/Madrid"),
        Airport(iata: "BCN", baseCity: "Barcelona", country: "ES", lat: 41.2974, lon: 2.0833, timeZoneID: "Europe/Madrid"),
        Airport(iata: "PMI", baseCity: "Palma", country: "ES", lat: 39.5517, lon: 2.7388, timeZoneID: "Europe/Madrid"),
        Airport(iata: "AGP", baseCity: "Málaga", country: "ES", lat: 36.6749, lon: -4.4991, timeZoneID: "Europe/Madrid"),
        Airport(iata: "LPA", baseCity: "Gran Canaria", country: "ES", lat: 27.9319, lon: -15.3866, timeZoneID: "Atlantic/Canary"),
        Airport(iata: "TFS", baseCity: "Teneriffa Süd", country: "ES", lat: 28.0445, lon: -16.5725, timeZoneID: "Atlantic/Canary"),
        Airport(iata: "LIS", baseCity: "Lissabon", country: "PT", lat: 38.7742, lon: -9.1342, timeZoneID: "Europe/Lisbon"),
        Airport(iata: "FAO", baseCity: "Faro", country: "PT", lat: 37.0144, lon: -7.9659, timeZoneID: "Europe/Lisbon"),
        Airport(iata: "FCO", baseCity: "Rom", country: "IT", lat: 41.8003, lon: 12.2389, timeZoneID: "Europe/Rome"),
        Airport(iata: "MXP", baseCity: "Mailand", country: "IT", lat: 45.6306, lon: 8.7281, timeZoneID: "Europe/Rome"),
        Airport(iata: "VCE", baseCity: "Venedig", country: "IT", lat: 45.5053, lon: 12.3519, timeZoneID: "Europe/Rome"),
        Airport(iata: "NAP", baseCity: "Neapel", country: "IT", lat: 40.8860, lon: 14.2908, timeZoneID: "Europe/Rome"),
        Airport(iata: "ATH", baseCity: "Athen", country: "GR", lat: 37.9364, lon: 23.9445, timeZoneID: "Europe/Athens"),
        Airport(iata: "HER", baseCity: "Heraklion", country: "GR", lat: 35.3397, lon: 25.1803, timeZoneID: "Europe/Athens"),
        Airport(iata: "CPH", baseCity: "Kopenhagen", country: "DK", lat: 55.6180, lon: 12.6508, timeZoneID: "Europe/Copenhagen"),
        Airport(iata: "ARN", baseCity: "Stockholm", country: "SE", lat: 59.6498, lon: 17.9238, timeZoneID: "Europe/Stockholm"),
        Airport(iata: "OSL", baseCity: "Oslo", country: "NO", lat: 60.1976, lon: 11.1004, timeZoneID: "Europe/Oslo"),
        Airport(iata: "HEL", baseCity: "Helsinki", country: "FI", lat: 60.3172, lon: 24.9633, timeZoneID: "Europe/Helsinki"),
        Airport(iata: "KEF", baseCity: "Reykjavík", country: "IS", lat: 63.9850, lon: -22.6056, timeZoneID: "Atlantic/Reykjavik"),
        Airport(iata: "WAW", baseCity: "Warschau", country: "PL", lat: 52.1657, lon: 20.9671, timeZoneID: "Europe/Warsaw"),
        Airport(iata: "KRK", baseCity: "Krakau", country: "PL", lat: 50.0777, lon: 19.7848, timeZoneID: "Europe/Warsaw"),
        Airport(iata: "PRG", baseCity: "Prag", country: "CZ", lat: 50.1008, lon: 14.2600, timeZoneID: "Europe/Prague"),
        Airport(iata: "BUD", baseCity: "Budapest", country: "HU", lat: 47.4298, lon: 19.2611, timeZoneID: "Europe/Budapest"),
        Airport(iata: "IST", baseCity: "Istanbul", country: "TR", lat: 41.2753, lon: 28.7519, timeZoneID: "Europe/Istanbul"),
        Airport(iata: "AYT", baseCity: "Antalya", country: "TR", lat: 36.8987, lon: 30.8005, timeZoneID: "Europe/Istanbul"),
        Airport(iata: "DXB", baseCity: "Dubai", country: "AE", lat: 25.2532, lon: 55.3657, timeZoneID: "Asia/Dubai"),
        Airport(iata: "DOH", baseCity: "Doha", country: "QA", lat: 25.2731, lon: 51.6081, timeZoneID: "Asia/Qatar"),
        Airport(iata: "HRG", baseCity: "Hurghada", country: "EG", lat: 27.1783, lon: 33.7994, timeZoneID: "Africa/Cairo"),
        Airport(iata: "JFK", baseCity: "New York JFK", country: "US", lat: 40.6413, lon: -73.7781, timeZoneID: "America/New_York"),
        Airport(iata: "EWR", baseCity: "Newark", country: "US", lat: 40.6895, lon: -74.1745, timeZoneID: "America/New_York"),
        Airport(iata: "ORD", baseCity: "Chicago", country: "US", lat: 41.9742, lon: -87.9073, timeZoneID: "America/Chicago"),
        Airport(iata: "LAX", baseCity: "Los Angeles", country: "US", lat: 33.9416, lon: -118.4085, timeZoneID: "America/Los_Angeles"),
        Airport(iata: "SFO", baseCity: "San Francisco", country: "US", lat: 37.6213, lon: -122.3790, timeZoneID: "America/Los_Angeles"),
        Airport(iata: "MIA", baseCity: "Miami", country: "US", lat: 25.7959, lon: -80.2870, timeZoneID: "America/New_York"),
        Airport(iata: "YYZ", baseCity: "Toronto", country: "CA", lat: 43.6777, lon: -79.6248, timeZoneID: "America/Toronto"),
        Airport(iata: "BKK", baseCity: "Bangkok", country: "TH", lat: 13.6900, lon: 100.7501, timeZoneID: "Asia/Bangkok"),
        Airport(iata: "SIN", baseCity: "Singapur", country: "SG", lat: 1.3644, lon: 103.9915, timeZoneID: "Asia/Singapore"),
        Airport(iata: "HND", baseCity: "Tokio Haneda", country: "JP", lat: 35.5494, lon: 139.7798, timeZoneID: "Asia/Tokyo"),
        Airport(iata: "GRU", baseCity: "São Paulo", country: "BR", lat: -23.4356, lon: -46.4731, timeZoneID: "America/Sao_Paulo"),
        Airport(iata: "CPT", baseCity: "Kapstadt", country: "ZA", lat: -33.9715, lon: 18.6021, timeZoneID: "Africa/Johannesburg")
    ]

    static let all: [Airport] = common + loadTable()

    private static let byCode: [String: Airport] = Dictionary(all.map { ($0.iata, $0) }, uniquingKeysWith: { a, _ in a })

    private static func loadTable(bundle: Bundle = .main) -> [Airport] {
        guard let url = bundle.url(forResource: "airports", withExtension: "tsv"),
              let text = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        return text.split(separator: "\n").compactMap { line in
            let p = line.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
            guard p.count == 7, let lat = Double(p[4]), let lon = Double(p[5]) else { return nil }
            return Airport(iata: p[0], baseCity: p[1], country: p[3], lat: lat, lon: lon, timeZoneID: p[6], name: p[2])
        }
    }

    /// Suchwörter je Flughafen, einmal vorbereitet: alle Städtenamen (alle Sprachen, ohne Akzente) und der Name des Flughafens.
    private struct Entry {
        let airport: Airport
        /// Große Städte mit Namen in allen Sprachen stehen vor gleichnamigen kleinen Orten („Rome“ in Georgia).
        let known: Bool
        let cities: [String]
        let name: String
    }

    private static let index: [Entry] = all.map { a in
        let names = CityNames.byCode[a.iata], words = SearchWords.byCode[a.iata]
        let spoken = [a.baseCity] + (names.map { n in n.names + n.names.map { $0 + " " + n.suffix } } ?? []) + (words ?? [])
        // „München“ auch als „Muenchen“, für Tastaturen ohne Umlaute.
        let cities = spoken.flatMap { [fold($0), fold(spelledOut($0))] }
        return Entry(airport: a, known: names != nil || words != nil, cities: Array(Set(cities)), name: fold(a.name))
    }

    /// Treffer zu Kürzel, Stadt (in jeder Sprache der App) oder Name; genaues Kürzel zuerst, dann die großen Städte.
    /// Ohne Eingabe die häufigen nach Stadt.
    static func search(_ query: String, limit: Int = 40) -> [Airport] {
        let q = fold(query.trimmingCharacters(in: .whitespaces))
        guard !q.isEmpty else { return common.sorted { $0.city < $1.city } }
        var ranked: [(Int, Airport)] = []
        for e in index {
            if e.airport.iata.lowercased() == q { ranked.append((0, e.airport)) }
            else if e.known, e.cities.contains(where: { $0.hasPrefix(q) }) { ranked.append((1, e.airport)) }
            else if e.cities.contains(q) { ranked.append((2, e.airport)) }
            else if e.cities.contains(where: { $0.hasPrefix(q) }) { ranked.append((3, e.airport)) }
            else if q.count >= 3, e.cities.contains(where: { $0.contains(q) }) || e.name.contains(q) { ranked.append((4, e.airport)) }
        }
        // `common` steht vorn in `all`; die Sortierung nach Rang ist über den Index stabil.
        return ranked.enumerated().sorted { ($0.element.0, $0.offset) < ($1.element.0, $1.offset) }.prefix(limit).map(\.element.1)
    }

    private static func fold(_ s: String) -> String { s.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil).lowercased()
        // Diese Buchstaben haben keinen Grundbuchstaben für `folding`.
        .replacingOccurrences(of: "ł", with: "l").replacingOccurrences(of: "ß", with: "ss").replacingOccurrences(of: "ı", with: "i") }

    /// ä → ae, ö → oe, ü → ue.
    private static func spelledOut(_ s: String) -> String {
        [("ä", "ae"), ("ö", "oe"), ("ü", "ue"), ("Ä", "Ae"), ("Ö", "Oe"), ("Ü", "Ue")].reduce(s) { $0.replacingOccurrences(of: $1.0, with: $1.1) }
    }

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
        Airline(code: "EN", name: "Air Dolomiti", euCarrier: true),
        Airline(code: "CL", name: "Lufthansa CityLine", euCarrier: true),
        Airline(code: "VL", name: "Lufthansa City Airlines", euCarrier: true),
        Airline(code: "WK", name: "Edelweiss", euCarrier: true),
        Airline(code: "2L", name: "Helvetic", euCarrier: true),
        Airline(code: "LG", name: "Luxair", euCarrier: true),
        Airline(code: "HV", name: "Transavia", euCarrier: true),
        Airline(code: "UX", name: "Air Europa", euCarrier: true),
        Airline(code: "NT", name: "Binter", euCarrier: true),
        Airline(code: "I2", name: "Iberia Express", euCarrier: true),
        Airline(code: "V7", name: "Volotea", euCarrier: true),
        Airline(code: "DY", name: "Norwegian", euCarrier: true),
        Airline(code: "D8", name: "Norwegian Sweden", euCarrier: true),
        Airline(code: "FI", name: "Icelandair", euCarrier: true),
        Airline(code: "OG", name: "Play", euCarrier: true),
        Airline(code: "BT", name: "airBaltic", euCarrier: true),
        Airline(code: "OU", name: "Croatia Airlines", euCarrier: true),
        Airline(code: "FB", name: "Bulgaria Air", euCarrier: true),
        Airline(code: "RO", name: "TAROM", euCarrier: true),
        Airline(code: "QS", name: "Smartwings", euCarrier: true),
        Airline(code: "OK", name: "Czech Airlines", euCarrier: true),
        Airline(code: "EC", name: "easyJet Europe", euCarrier: true),
        Airline(code: "OE", name: "Laudamotion", euCarrier: true),
        Airline(code: "LW", name: "Lauda Europe", euCarrier: true),
        Airline(code: "KM", name: "KM Malta Airlines", euCarrier: true),
        Airline(code: "GQ", name: "Sky Express", euCarrier: true),
        Airline(code: "OA", name: "Olympic Air", euCarrier: true),
        Airline(code: "TB", name: "TUI fly Belgium", euCarrier: true),
        Airline(code: "OR", name: "TUI fly Netherlands", euCarrier: true),
        Airline(code: "SS", name: "Corsair", euCarrier: true),
        Airline(code: "TX", name: "Air Caraïbes", euCarrier: true),
        Airline(code: "BF", name: "French bee", euCarrier: true),
        Airline(code: "A5", name: "HOP!", euCarrier: true),
        Airline(code: "XK", name: "Air Corsica", euCarrier: true),
        Airline(code: "S4", name: "Azores Airlines", euCarrier: true),
        Airline(code: "SP", name: "SATA Air Açores", euCarrier: true),
        Airline(code: "DX", name: "DAT", euCarrier: true),
        Airline(code: "RC", name: "Atlantic Airways", euCarrier: true),
        Airline(code: "E4", name: "Enter Air", euCarrier: true),
        Airline(code: "LV", name: "Level", euCarrier: true),
        Airline(code: "CY", name: "Cyprus Airways", euCarrier: true),
        Airline(code: "H7", name: "HiSky Europe", euCarrier: true),
        Airline(code: "A2", name: "Animawings", euCarrier: true),
        Airline(code: "YW", name: "Air Nostrum", euCarrier: true),
        Airline(code: "W4", name: "Wizz Air Malta", euCarrier: true),
        Airline(code: "TO", name: "Transavia France", euCarrier: true),
        Airline(code: "NO", name: "Neos", euCarrier: true),
        Airline(code: "WF", name: "Widerøe", euCarrier: true),
        Airline(code: "BA", name: "British Airways", euCarrier: false),
        Airline(code: "TK", name: "Turkish Airlines", euCarrier: false),
        Airline(code: "EK", name: "Emirates", euCarrier: false),
        Airline(code: "QR", name: "Qatar Airways", euCarrier: false),
        Airline(code: "UA", name: "United", euCarrier: false),
        Airline(code: "DL", name: "Delta", euCarrier: false),
        Airline(code: "AA", name: "American", euCarrier: false),
        Airline(code: "PC", name: "Pegasus", euCarrier: false),
        Airline(code: "XQ", name: "SunExpress", euCarrier: false),
        Airline(code: "VF", name: "AJet", euCarrier: false),
        Airline(code: "XC", name: "Corendon", euCarrier: false),
        Airline(code: "LS", name: "Jet2", euCarrier: false),
        Airline(code: "BY", name: "TUI Airways", euCarrier: false),
        Airline(code: "VS", name: "Virgin Atlantic", euCarrier: false),
        Airline(code: "LM", name: "Loganair", euCarrier: false),
        Airline(code: "EY", name: "Etihad", euCarrier: false),
        Airline(code: "SV", name: "Saudia", euCarrier: false),
        Airline(code: "GF", name: "Gulf Air", euCarrier: false),
        Airline(code: "WY", name: "Oman Air", euCarrier: false),
        Airline(code: "KU", name: "Kuwait Airways", euCarrier: false),
        Airline(code: "RJ", name: "Royal Jordanian", euCarrier: false),
        Airline(code: "ME", name: "Middle East Airlines", euCarrier: false),
        Airline(code: "LY", name: "El Al", euCarrier: false),
        Airline(code: "MS", name: "EgyptAir", euCarrier: false),
        Airline(code: "AT", name: "Royal Air Maroc", euCarrier: false),
        Airline(code: "TU", name: "Tunisair", euCarrier: false),
        Airline(code: "AH", name: "Air Algérie", euCarrier: false),
        Airline(code: "ET", name: "Ethiopian", euCarrier: false),
        Airline(code: "KQ", name: "Kenya Airways", euCarrier: false),
        Airline(code: "SA", name: "South African Airways", euCarrier: false),
        Airline(code: "AC", name: "Air Canada", euCarrier: false),
        Airline(code: "WS", name: "WestJet", euCarrier: false),
        Airline(code: "TS", name: "Air Transat", euCarrier: false),
        Airline(code: "B6", name: "JetBlue", euCarrier: false),
        Airline(code: "AS", name: "Alaska", euCarrier: false),
        Airline(code: "WN", name: "Southwest", euCarrier: false),
        Airline(code: "F9", name: "Frontier", euCarrier: false),
        Airline(code: "NK", name: "Spirit", euCarrier: false),
        Airline(code: "HA", name: "Hawaiian", euCarrier: false),
        Airline(code: "AM", name: "Aeroméxico", euCarrier: false),
        Airline(code: "CM", name: "Copa", euCarrier: false),
        Airline(code: "AV", name: "Avianca", euCarrier: false),
        Airline(code: "LA", name: "LATAM", euCarrier: false),
        Airline(code: "G3", name: "GOL", euCarrier: false),
        Airline(code: "AD", name: "Azul", euCarrier: false),
        Airline(code: "AR", name: "Aerolíneas Argentinas", euCarrier: false),
        Airline(code: "SQ", name: "Singapore Airlines", euCarrier: false),
        Airline(code: "TR", name: "Scoot", euCarrier: false),
        Airline(code: "CX", name: "Cathay Pacific", euCarrier: false),
        Airline(code: "TG", name: "Thai Airways", euCarrier: false),
        Airline(code: "MH", name: "Malaysia Airlines", euCarrier: false),
        Airline(code: "AK", name: "AirAsia", euCarrier: false),
        Airline(code: "D7", name: "AirAsia X", euCarrier: false),
        Airline(code: "GA", name: "Garuda", euCarrier: false),
        Airline(code: "VN", name: "Vietnam Airlines", euCarrier: false),
        Airline(code: "VJ", name: "VietJet", euCarrier: false),
        Airline(code: "PR", name: "Philippine Airlines", euCarrier: false),
        Airline(code: "5J", name: "Cebu Pacific", euCarrier: false),
        Airline(code: "JL", name: "Japan Airlines", euCarrier: false),
        Airline(code: "NH", name: "ANA", euCarrier: false),
        Airline(code: "KE", name: "Korean Air", euCarrier: false),
        Airline(code: "OZ", name: "Asiana", euCarrier: false),
        Airline(code: "CA", name: "Air China", euCarrier: false),
        Airline(code: "MU", name: "China Eastern", euCarrier: false),
        Airline(code: "CZ", name: "China Southern", euCarrier: false),
        Airline(code: "HU", name: "Hainan Airlines", euCarrier: false),
        Airline(code: "BR", name: "EVA Air", euCarrier: false),
        Airline(code: "CI", name: "China Airlines", euCarrier: false),
        Airline(code: "AI", name: "Air India", euCarrier: false),
        Airline(code: "6E", name: "IndiGo", euCarrier: false),
        Airline(code: "UL", name: "SriLankan", euCarrier: false),
        Airline(code: "PK", name: "PIA", euCarrier: false),
        Airline(code: "QF", name: "Qantas", euCarrier: false),
        Airline(code: "JQ", name: "Jetstar", euCarrier: false),
        Airline(code: "NZ", name: "Air New Zealand", euCarrier: false),
        Airline(code: "VA", name: "Virgin Australia", euCarrier: false),
        Airline(code: "JU", name: "Air Serbia", euCarrier: false),
        Airline(code: "YM", name: "Air Montenegro", euCarrier: false),
        Airline(code: "PS", name: "Ukraine International", euCarrier: false),
        Airline(code: "SU", name: "Aeroflot", euCarrier: false),
        Airline(code: "HY", name: "Uzbekistan Airways", euCarrier: false),
        Airline(code: "KC", name: "Air Astana", euCarrier: false),
        Airline(code: "J2", name: "Azerbaijan Airlines", euCarrier: false),
        Airline(code: "FZ", name: "flydubai", euCarrier: false),
        Airline(code: "G9", name: "Air Arabia", euCarrier: false),
        Airline(code: "3O", name: "Air Arabia Maroc", euCarrier: false),
        Airline(code: "SM", name: "Air Cairo", euCarrier: false),
        Airline(code: "MK", name: "Air Mauritius", euCarrier: false),
        Airline(code: "HM", name: "Air Seychelles", euCarrier: false),
        Airline(code: "W9", name: "Wizz Air UK", euCarrier: false),
        Airline(code: "5W", name: "Wizz Air Abu Dhabi", euCarrier: false),
        Airline(code: "H4", name: "HiSky", euCarrier: false),
        Airline(code: "RK", name: "Ryanair UK", euCarrier: false)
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
