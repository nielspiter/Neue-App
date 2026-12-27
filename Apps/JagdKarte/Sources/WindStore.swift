import Foundation
import Observation
import CoreLocation
import WeatherKit

/// Wind: von Hand gewählt (gilt bis Mitternacht) oder – nur wenn der Nutzer es einschaltet – aus Apple Wetter
/// (Aufgabe 30). Dazu geht allein der auf ~1 km gerundete Ort des Reviers an Apple; die Hand-Eingabe bleibt Rückfall und hat Vorrang.
/// Prüfung 22.12. (JagdKarte-P1): jeder Wert trägt seine Uhrzeit. Handwerte verfallen um Mitternacht, Apple-Werte nach 3 Stunden
/// („unbekannt“ statt alter Wind), Apple wird nach 30 Minuten neu gefragt – auch wenn die App lange im Speicher lag.
/// Nachprüfung 27.12. (M1): Was jetzt gilt, sagt allein `current(at:)`; Karte, Sitzseite, Ansitz und neue Einträge fragen alle dort.
@MainActor
@Observable
final class WindStore {
    private static let dirKey = "wind.dir"
    private static let strengthKey = "wind.strength"
    private static let dayKey = "wind.day"
    private static let timeKey = "wind.time"
    /// Schalter „Wind aus Apple Wetter“ (Vorgabe aus, Datenblatt).
    static let forecastKey = "wind.forecast"
    private static let sourceKey = "wind.source"

    /// Apple-Werte gelten so lange, danach ist der Wind „unbekannt“.
    nonisolated static let forecastMaxAge: TimeInterval = 3 * 3600
    /// Nach dieser Zeit wird Apple Wetter neu gefragt.
    nonisolated static let refreshAfter: TimeInterval = 30 * 60
    /// Ist die Vorhersage länger her, steht ihr Stand auch bei anderen Stunden und Tagen dabei.
    nonisolated static let staleAfter: TimeInterval = 12 * 3600
    /// So lange zählt ein Messwert vor der geladenen Vorhersage. Länger als `refreshAfter` samt den 10 Minuten bis zum nächsten Nachsehen, sonst
    /// spränge der Wind mit Netz kurz zur Vorhersage und zurück.
    nonisolated static let measuredFor: TimeInterval = 45 * 60

    /// Wind zu einer Stunde (aus der Apple-Vorhersage).
    struct HourWind: Equatable, Sendable {
        var date: Date
        var direction: WindDir
        /// Beaufort; `nil` = Richtung von Hand gewählt, Stärke noch nicht.
        var strength: Int?
    }

    private let defaults: UserDefaults
    private let calendar: Calendar
    /// Fester Wind für Bildschirmfotos (`-shotWind sw`): verfällt nie.
    private let pinned: Bool

    private(set) var direction: WindDir?
    /// Windstärke in Beaufort (0–8). `nil`, solange niemand sie gewählt hat (kein erfundener Wert und nie die Stärke von gestern).
    private(set) var strength: Int?
    /// Wert stammt aus Apple Wetter (sonst von Hand).
    private(set) var fromForecast = false
    /// Uhrzeit des Werts („Stand 16:40“).
    private(set) var updatedAt: Date?
    /// Letzte Anfrage an Apple Wetter schlug fehl (kein Netz, keine Berechtigung) – JagdKarte-P3.
    private(set) var forecastFailed = false
    /// Stundenwerte der nächsten Tage aus Apple Wetter (für „anderer Tag“ im Ansitz, JagdKarte-P4).
    private(set) var hourly: [HourWind] = []
    /// Zuletzt für Apple Wetter benutzter Ort (gerundet), damit beim Zurückkehren in die App neu gefragt werden kann.
    private(set) var lastPlace: Coord?
    /// Zeitpunkt der letzten Stundenwerte (auch bei Handwind holen, damit andere Tage nicht „unbekannt“ bleiben).
    private var hourlyFetched: Date?
    /// Pflicht-Hinweis von Apple Wetter (Logo + Rechtliches), sobald eine Vorhersage geladen wurde.
    private(set) var attribution: WeatherAttribution?

    init(defaults: UserDefaults = .standard, now: Date = Date(), calendar: Calendar = .current) {
        self.defaults = defaults
        self.calendar = calendar
        if let shot = defaults.string(forKey: "shotWind") {
            pinned = true
            direction = WindDir(rawValue: shot)
            strength = 3
            // `-shotWindAge 165`: Der Wert ist so viele Minuten alt.
            updatedAt = ScreenshotSupport.now.addingTimeInterval(-60 * defaults.double(forKey: "shotWindAge"))
            if defaults.bool(forKey: "shotForecast") {
                fromForecast = true
                hourly = DemoData.hours(after: ScreenshotSupport.now, calendar: calendar) + DemoData.tomorrow(after: ScreenshotSupport.now, calendar: calendar)
                hourlyFetched = updatedAt
            }
            return
        }
        pinned = false
        if let t = defaults.object(forKey: Self.timeKey) as? Double {
            updatedAt = Date(timeIntervalSince1970: t)
        } else if defaults.string(forKey: Self.dayKey) == Self.dayString(now, calendar) {
            // Ältere Fassung speicherte nur den Tag: gilt als heute früh gesetzt.
            updatedAt = calendar.startOfDay(for: now)
        }
        if updatedAt != nil {
            direction = defaults.string(forKey: Self.dirKey).flatMap(WindDir.init(rawValue:))
            strength = defaults.object(forKey: Self.strengthKey) as? Int
            fromForecast = defaults.string(forKey: Self.sourceKey) == "apple"
        }
        revalidate(now: now)
    }

    var forecastEnabled: Bool { defaults.bool(forKey: Self.forecastKey) }

    func set(direction: WindDir?, now: Date = Date()) {
        revalidate(now: now)
        // Die Stärke, die gerade angezeigt wird, nicht die eines überholten Werts.
        if let shown = current(at: now) { strength = shown.strength }
        self.direction = direction
        fromForecast = false
        updatedAt = now
        save()
    }

    func set(strength: Int, now: Date = Date()) {
        revalidate(now: now)
        // Wer nur die Stärke ändert, bestätigt die angezeigte Richtung, nicht die eines überholten Werts.
        if let shown = current(at: now) { direction = shown.direction }
        self.strength = min(max(strength, 0), 8)
        fromForecast = false
        updatedAt = now
        save()
    }

    /// Wirft abgelaufene Werte weg: Handwert vom Vortag, Apple-Wert älter als 3 Stunden.
    func revalidate(now: Date = Date()) {
        guard !pinned else { return }
        hourly.removeAll { $0.date < calendar.startOfDay(for: now) }
        guard direction != nil || strength != nil else { return }
        guard let t = updatedAt else { clear(); return }
        if fromForecast {
            if now.timeIntervalSince(t) > Self.forecastMaxAge { clear() }
        } else if !calendar.isDate(t, inSameDayAs: now) {
            clear()
        }
    }

    /// Soll Apple Wetter jetzt gefragt werden? Nur wenn eingeschaltet und nicht heute von Hand gesetzt.
    func needsRefresh(now: Date = Date()) -> Bool {
        guard forecastEnabled, !pinned else { return false }
        if direction != nil, !fromForecast { return false }
        guard fromForecast, let t = updatedAt else { return true }
        return now.timeIntervalSince(t) > Self.refreshAfter
    }

    /// Holt Wind jetzt und die Stundenwerte der nächsten 9 Tage aus Apple Wetter.
    func refresh(at coord: Coord, force: Bool = false) async {
        let place = Coord(lat: (coord.lat * 100).rounded() / 100, lon: (coord.lon * 100).rounded() / 100)
        if lastPlace != nil, lastPlace != place {
            // Anderes Revier: Vorhersage und Apple-Wind des alten Ortes gelten hier nicht.
            hourly = []
            hourlyFetched = nil
            if fromForecast { clear() }
        }
        lastPlace = place
        revalidate()
        guard forecastEnabled, !pinned else { return }
        let wantCurrent = force || needsRefresh()
        let wantHourly = hourlyFetched.map { Date().timeIntervalSince($0) > Self.forecastMaxAge } ?? true
        guard wantCurrent || wantHourly else { return }
        let loc = CLLocation(latitude: place.lat, longitude: place.lon)
        let start = Date()
        let handBefore = fromForecast ? nil : updatedAt
        do {
            let (current, hours) = try await WeatherService.shared.weather(
                for: loc, including: .current, .hourly(startDate: start, endDate: start.addingTimeInterval(9 * 86_400)))
            // In der Zwischenzeit ausgeschaltet, gelöscht oder anderes Revier gewählt: Antwort verwerfen.
            guard forecastEnabled, lastPlace == place else { return }
            // Hand-Eingabe während des Abrufs hat Vorrang.
            let handDuring = !fromForecast && direction != nil && updatedAt != handBefore
            if wantCurrent, !handDuring, force || direction == nil || fromForecast {
                applyForecast(WindDir.nearest(current.wind.direction.converted(to: .degrees).value),
                              strength: Self.beaufort(current.wind.speed.converted(to: .metersPerSecond).value), at: current.date)
            }
            hourly = hours.forecast.map {
                HourWind(date: $0.date, direction: WindDir.nearest($0.wind.direction.converted(to: .degrees).value),
                         strength: Self.beaufort($0.wind.speed.converted(to: .metersPerSecond).value))
            }
            hourlyFetched = Date()
            forecastFailed = false
            attribution = try? await WeatherService.shared.attribution
        } catch {
            guard lastPlace == place else { return }
            // Ohne Netz oder ohne Berechtigung bleibt die Hand-Eingabe; die Wind-Auswahl sagt es (P3).
            forecastFailed = true
        }
    }

    /// Kein Revier mehr da: nichts mehr abfragen und keinen Wind eines gelöschten Ortes zeigen.
    func forgetPlace() {
        lastPlace = nil
        hourly = []
        hourlyFetched = nil
        forecastFailed = false
        if fromForecast { clear() }
    }

    /// „Alle Daten löschen“: Wind, Schalter für Apple Wetter und gemerkter Ort.
    func reset() {
        defaults.removeObject(forKey: Self.forecastKey)
        clear()
        forgetPlace()
        attribution = nil
    }

    /// Apple Wetter ausgeschaltet: Apple-Wind, Vorhersage und alte Fehlermeldung nicht weiter zeigen.
    func forecastSwitchedOff() {
        if fromForecast { clear() }
        forecastFailed = false
        hourly = []
        hourlyFetched = nil
    }

    /// Übernimmt einen Apple-Wert (auch für Tests).
    func applyForecast(_ dir: WindDir, strength: Int, at time: Date) {
        direction = dir
        self.strength = min(max(strength, 0), 8)
        fromForecast = true
        updatedAt = time
        save()
    }

    /// Stundenwerte setzen (für Tests).
    func setHourly(_ hours: [HourWind], fetched: Date? = nil) {
        hourly = hours
        hourlyFetched = fetched
    }

    /// Der Wind, der jetzt gilt. Ein Apple-Wert zählt, solange er höchstens 45 Minuten alt ist oder aus derselben Stunde stammt; danach gilt die
    /// geladene Vorhersage für diese Stunde. Handwind hat bis Mitternacht Vorrang. Ein Wert, der älter als eine Stunde ist, trägt seine Uhrzeit.
    func current(at now: Date = ScreenshotSupport.now) -> WindSlot? {
        let hour = hourly.last { $0.date <= now && now < $0.date.addingTimeInterval(3600) }
        if let direction, isValid(at: now) {
            let time = updatedAt ?? now
            let isSameHour = hour.map { $0.date <= time && time < $0.date.addingTimeInterval(3600) } ?? true
            if !fromForecast || isSameHour || abs(now.timeIntervalSince(time)) <= Self.measuredFor {
                return WindSlot(date: now, isNow: true, direction: direction, strength: strength, isApple: fromForecast, old: isOld(now: now) ? time : nil)
            }
        }
        return hour.map {
            WindSlot(date: now, isNow: true, direction: $0.direction, strength: $0.strength, isApple: true, forecastHour: $0.date, loaded: hourlyFetched)
        }
    }

    /// Handwert von heute oder Apple-Wert der letzten 3 Stunden, auch wenn `revalidate` noch nicht lief.
    private func isValid(at now: Date) -> Bool {
        guard !pinned, let updatedAt else { return true }
        return fromForecast ? now.timeIntervalSince(updatedAt) <= Self.forecastMaxAge : calendar.isDate(updatedAt, inSameDayAs: now)
    }

    /// Wind für einen neuen Abschuss: der zu seiner Uhrzeit. Nur für Einträge von eben, und kein Wert, der mehr als 3 Stunden daneben liegt.
    func entryWind(at date: Date, now: Date = ScreenshotSupport.now) -> WindSlot? {
        guard abs(date.timeIntervalSince(now)) <= Self.forecastMaxAge, let slot = current(at: date) else { return nil }
        if let old = slot.old, abs(date.timeIntervalSince(old)) > Self.forecastMaxAge { return nil }
        return slot
    }

    /// Liegt der Wind zu weit neben der Uhrzeit des Abschusses, um ihn einfach einzutragen, bietet das Formular ihn mit seiner Uhrzeit an.
    func offer(at date: Date, now: Date = ScreenshotSupport.now) -> WindOffer? {
        guard entryWind(at: date, now: now) == nil, let slot = current(at: date) else { return nil }
        let time = slot.old ?? slot.forecastHour ?? updatedAt ?? date
        return WindOffer(direction: slot.direction, strength: slot.strength, time: time)
    }

    /// Was die Windwahl als gewählt zeigt: derselbe Wert wie auf der Karte, nie ein abgelaufener. Die Stärke kann vor der Richtung gewählt sein.
    func choice(at now: Date = ScreenshotSupport.now) -> (direction: WindDir?, strength: Int?) {
        if let slot = current(at: now) { return (slot.direction, slot.strength) }
        return (nil, isValid(at: now) ? strength : nil)
    }

    /// Abruf der Vorhersage, wenn er lange her ist (M2): Die App kann tagelang ohne Netz im Speicher liegen.
    private func staleLoad(_ now: Date) -> Date? {
        hourlyFetched.flatMap { now.timeIntervalSince($0) > Self.staleAfter ? $0 : nil }
    }

    /// Wind für einen Zeitpunkt: heute der aktuelle Wert, an anderen Tagen der Apple-Stundenwert (± 90 Min.), sonst nichts.
    func wind(at target: Date, now: Date = Date()) -> HourWind? {
        if calendar.isDate(target, inSameDayAs: now) {
            return current(at: now).map { HourWind(date: $0.old ?? now, direction: $0.direction, strength: $0.strength) }
        }
        return forecast(at: target)
    }

    /// Apple-Stundenwert zu einem Zeitpunkt (± 90 Minuten).
    func forecast(at target: Date) -> HourWind? {
        let near = hourly.min { abs($0.date.timeIntervalSince(target)) < abs($1.date.timeIntervalSince(target)) }
        guard let near, abs(near.date.timeIntervalSince(target)) <= 90 * 60 else { return nil }
        return near
    }

    /// Wind von jetzt bis zum Ende des Büchsenlichts (Regel siehe `WindTimeline`).
    func timeline(now: Date, dusk: Date?) -> WindTimeline {
        guard let first = current(at: now) else { return WindTimeline() }
        var day = WindTimeline.make(now: now, current: HourWind(date: now, direction: first.direction, strength: first.strength),
                                    isForecast: first.isApple && first.old == nil, hourly: hourly, dusk: dusk, calendar: calendar, loaded: staleLoad(now))
        day.slots[0] = first
        return day
    }

    /// Wind für einen gewählten Tag. Heute: von jetzt bis zum Lichtende. An anderen Tagen nur der Apple-Stundenwert zum Lichtende, nie der heutige Handwert.
    func timeline(on day: Date, now: Date, place: Coord?) -> WindTimeline {
        let dusk = place.flatMap { Astro.day(day, lat: $0.lat, lon: $0.lon, calendar: calendar).civilDusk }
        if calendar.isDate(day, inSameDayAs: now) { return timeline(now: now, dusk: dusk) }
        guard let h = wind(at: dusk ?? day, now: now) else { return WindTimeline() }
        return WindTimeline(slots: [WindSlot(date: h.date, isNow: false, direction: h.direction, strength: h.strength,
                                             isApple: true, loaded: staleLoad(now))], lightEnd: nil)
    }

    /// Ist der jetzige Wert älter als eine Stunde? Dann steht seine Uhrzeit dabei statt „jetzt“.
    func isOld(now: Date) -> Bool { updatedAt.map { abs(now.timeIntervalSince($0)) > 3600 } ?? false }

    /// Beaufort aus m/s (obere Grenzen 0–7, darüber 8).
    nonisolated static func beaufort(_ ms: Double) -> Int {
        let limits = [0.3, 1.6, 3.4, 5.5, 8.0, 10.8, 13.9, 17.2]
        return limits.firstIndex { ms < $0 } ?? 8
    }

    private func clear() {
        direction = nil
        strength = nil
        fromForecast = false
        updatedAt = nil
        defaults.removeObject(forKey: Self.strengthKey)
        defaults.removeObject(forKey: Self.dirKey)
        defaults.removeObject(forKey: Self.timeKey)
        defaults.removeObject(forKey: Self.dayKey)
        defaults.removeObject(forKey: Self.sourceKey)
    }

    private func save() {
        defaults.set(direction?.rawValue, forKey: Self.dirKey)
        defaults.set(strength, forKey: Self.strengthKey)
        if let updatedAt {
            defaults.set(updatedAt.timeIntervalSince1970, forKey: Self.timeKey)
            defaults.set(Self.dayString(updatedAt, calendar), forKey: Self.dayKey)
        }
        defaults.set(fromForecast ? "apple" : "hand", forKey: Self.sourceKey)
    }

    private static func dayString(_ date: Date, _ calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}
