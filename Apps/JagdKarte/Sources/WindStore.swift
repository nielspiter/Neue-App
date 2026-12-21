import Foundation
import Observation
import CoreLocation
import WeatherKit

/// Wind zu einer Stunde, wie ihn die Wetterquelle liefert.
struct WindHour: Equatable, Sendable {
    var date: Date
    /// Richtung, aus der der Wind kommt.
    var degrees: Double
    var metersPerSecond: Double
}

struct WindFetch: Sendable {
    var current: WindHour
    var hours: [WindHour]
}

/// Wind, mit dem ein bestimmter Tag bewertet wird.
struct DayWind: Equatable {
    var direction: WindDir
    var strength: Int
    /// Stundenwert aus Apple Wetter zum Lichtende (sonst der Wind von jetzt).
    var forecast: Bool
}

/// Wind für heute: von Hand gewählt (gilt bis Mitternacht) oder – nur wenn der Nutzer es einschaltet – aus Apple Wetter
/// (Aufgabe 30). Dazu geht allein der auf ~1 km gerundete Ort des Reviers an Apple; die Hand-Eingabe bleibt Rückfall und hat Vorrang.
/// Jeder Wert trägt seine Uhrzeit: Handwerte verfallen um Mitternacht, Werte aus Apple Wetter nach 3 Stunden („unbekannt“ statt alt).
@MainActor
@Observable
final class WindStore {
    typealias Source = @Sendable (Coord) async throws -> WindFetch

    private static let dirKey = "wind.dir"
    private static let strengthKey = "wind.strength"
    private static let stampKey = "wind.stamp"
    private static let sourceKey = "wind.source"
    private static let placeKey = "wind.place"
    /// Schalter „Wind aus Apple Wetter“ (Vorgabe aus, Datenblatt).
    static let forecastKey = "wind.forecast"

    static let refreshAfter: TimeInterval = 30 * 60
    static let retryAfter: TimeInterval = 5 * 60
    static let staleAfter: TimeInterval = 3 * 3600
    static let hoursValid: TimeInterval = 6 * 3600

    private(set) var direction: WindDir?
    /// Windstärke in Beaufort (0–8).
    private(set) var strength: Int = 2
    /// Wert stammt aus Apple Wetter (sonst von Hand).
    private(set) var fromForecast = false
    /// Wann der Wert gesetzt oder geholt wurde („Stand 16:40“).
    private(set) var stamp: Date?
    /// Letzter Abruf bei Apple Wetter ist gescheitert (kein Netz, Dienst oder Berechtigung).
    private(set) var failed = false
    private(set) var loading = false
    /// Pflicht-Hinweis von Apple Wetter (Logo + Rechtliches), sobald eine Vorhersage geladen wurde.
    private(set) var attribution: WeatherAttribution?
    /// Stundenwerte der nächsten Tage, nur im Speicher.
    private(set) var hours: [WindHour] = []

    @ObservationIgnored private var hoursAt: Date?
    @ObservationIgnored private var lastAttempt: Date?
    @ObservationIgnored private var place: String?
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private let source: Source
    @ObservationIgnored private let usesApple: Bool

    /// `source` nur für Tests; ohne Angabe Apple Wetter.
    init(defaults: UserDefaults = .standard, now: @escaping () -> Date = { AppClock.now }, source: Source? = nil) {
        self.defaults = defaults
        self.now = now
        // Bildschirmfoto „Apple Wetter nicht erreichbar“: Abruf scheitert wie ohne Netz.
        let offline = defaults.bool(forKey: "shotWindError")
        if let source {
            self.source = source
        } else if offline {
            self.source = { (_: Coord) async throws -> WindFetch in throw URLError(.notConnectedToInternet) }
        } else {
            self.source = { (spot: Coord) async throws -> WindFetch in try await WindStore.appleWeather(at: spot) }
        }
        usesApple = source == nil && !offline
        if let shot = defaults.string(forKey: "shotWind") {
            direction = WindDir(rawValue: shot)
            strength = 3
            stamp = now()
            return
        }
        direction = defaults.string(forKey: Self.dirKey).flatMap(WindDir.init(rawValue:))
        strength = defaults.object(forKey: Self.strengthKey) as? Int ?? 2
        fromForecast = defaults.string(forKey: Self.sourceKey) == "apple"
        stamp = defaults.object(forKey: Self.stampKey) as? Date
        place = defaults.string(forKey: Self.placeKey)
        expire()
    }

    func set(direction: WindDir?) {
        self.direction = direction
        fromForecast = false
        stamp = now()
        save()
    }

    func set(strength: Int) {
        self.strength = min(max(strength, 0), 8)
        fromForecast = false
        stamp = now()
        save()
    }

    /// Entfernt, was nicht mehr „jetzt“ ist. Wird beim Start, bei der Rückkehr in die App und jede Minute aufgerufen.
    func expire() {
        guard let stamp else {
            direction = nil
            return
        }
        let t = now()
        let gone = fromForecast ? t.timeIntervalSince(stamp) > Self.staleAfter : !Calendar.current.isDate(stamp, inSameDayAs: t)
        if gone { clear() }
    }

    private func clear() {
        direction = nil
        fromForecast = false
        stamp = nil
        save()
    }

    /// Holt Wind aus Apple Wetter, wenn eingeschaltet und der letzte Abruf älter als 30 Minuten ist (nach Fehlschlag 5 Minuten).
    /// Ein von Hand gesetzter Wind bleibt stehen; `force` (Schalter gerade eingeschaltet, „Erneut versuchen“) holt sofort und ersetzt ihn.
    func refresh(at coord: Coord, force: Bool = false) async {
        expire()
        guard defaults.bool(forKey: Self.forecastKey) else {
            hours = []
            failed = false
            lastAttempt = nil
            return
        }
        let spot = Coord(lat: (coord.lat * 100).rounded() / 100, lon: (coord.lon * 100).rounded() / 100)
        let key = String(format: "%.2f,%.2f", spot.lat, spot.lon)
        if place != key {
            // Anderes Revier: Der Wind von dort gilt hier nicht.
            if fromForecast { clear() }
            hours = []
            lastAttempt = nil
            place = key
        }
        let t = now()
        if !force, let last = lastAttempt, t.timeIntervalSince(last) < (failed ? Self.retryAfter : Self.refreshAfter) { return }
        guard !loading else { return }
        loading = true
        defer { loading = false }
        lastAttempt = t
        let before = stamp
        do {
            let result = try await source(spot)
            guard place == key else { return }
            failed = false
            hours = result.hours
            hoursAt = now()
            let handValue = direction != nil && !fromForecast
            if !handValue || (force && stamp == before) {
                direction = WindDir.nearest(result.current.degrees)
                strength = Self.beaufort(result.current.metersPerSecond)
                fromForecast = true
                stamp = now()
                save()
            }
            if usesApple, attribution == nil { attribution = try? await WeatherService.shared.attribution }
        } catch {
            // Sichtbar machen (WindPicker, Karte): vorher blieb der Schalter an und nichts geschah.
            if place == key { failed = true }
        }
    }

    /// Wind für einen Tag: heute der aktuelle Wert, an anderen Tagen nur der Stundenwert rund ums Lichtende; sonst `nil` = unbekannt.
    func wind(on day: Date, lightEnd: Date?) -> DayWind? {
        if Calendar.current.isDate(day, inSameDayAs: now()) {
            return direction.map { DayWind(direction: $0, strength: strength, forecast: false) }
        }
        guard let lightEnd, let hoursAt, now().timeIntervalSince(hoursAt) < Self.hoursValid,
              let hour = hours.min(by: { abs($0.date.timeIntervalSince(lightEnd)) < abs($1.date.timeIntervalSince(lightEnd)) }),
              abs(hour.date.timeIntervalSince(lightEnd)) <= 3600 else { return nil }
        return DayWind(direction: WindDir.nearest(hour.degrees), strength: Self.beaufort(hour.metersPerSecond), forecast: true)
    }

    nonisolated private static func appleWeather(at spot: Coord) async throws -> WindFetch {
        let start = Date()
        let (current, hourly) = try await WeatherService.shared.weather(
            for: CLLocation(latitude: spot.lat, longitude: spot.lon),
            including: .current, .hourly(startDate: start, endDate: start.addingTimeInterval(240 * 3600))
        )
        func hour(_ date: Date, _ wind: Wind) -> WindHour {
            WindHour(date: date, degrees: wind.direction.converted(to: .degrees).value,
                     metersPerSecond: wind.speed.converted(to: .metersPerSecond).value)
        }
        return WindFetch(current: hour(current.date, current.wind), hours: hourly.forecast.map { hour($0.date, $0.wind) })
    }

    /// Beaufort aus m/s (obere Grenzen 0–7, darüber 8).
    nonisolated static func beaufort(_ ms: Double) -> Int {
        let limits = [0.3, 1.6, 3.4, 5.5, 8.0, 10.8, 13.9, 17.2]
        return limits.firstIndex { ms < $0 } ?? 8
    }

    private func save() {
        defaults.set(direction?.rawValue, forKey: Self.dirKey)
        defaults.set(strength, forKey: Self.strengthKey)
        defaults.set(stamp, forKey: Self.stampKey)
        defaults.set(fromForecast ? "apple" : "hand", forKey: Self.sourceKey)
        defaults.set(place, forKey: Self.placeKey)
    }
}
