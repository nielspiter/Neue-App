import Foundation
import Observation
import CoreLocation
import WeatherKit
import PhotoCore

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
    private static let latestKey = "wind.latest"

    /// Apple-Werte gelten so lange, danach ist der Wind „unbekannt“.
    nonisolated static let forecastMaxAge: TimeInterval = 3 * 3600
    /// Nach dieser Zeit wird Apple Wetter neu gefragt.
    nonisolated static let refreshAfter: TimeInterval = 30 * 60
    /// Ist die Vorhersage länger her, steht ihr Stand auch bei anderen Stunden und Tagen dabei.
    nonisolated static let staleAfter: TimeInterval = 12 * 3600
    /// So lange zählt ein Messwert vor der geladenen Vorhersage. Länger als `refreshAfter` samt den 10 Minuten bis zum nächsten Nachsehen, sonst
    /// spränge der Wind mit Netz kurz zur Vorhersage und zurück.
    nonisolated static let measuredFor: TimeInterval = 45 * 60

    /// So weit darf ein Wind neben einem Abschuss liegen, um noch angeboten zu werden.
    nonisolated static let offerMaxAge: TimeInterval = 6 * 3600
    /// So lange bleibt der letzte Wert für Einträge liegen, die man erst nach Mitternacht macht.
    nonisolated static let latestKept: TimeInterval = 24 * 3600

    /// Wind zu einer Stunde (aus der Apple-Vorhersage).
    struct HourWind: Equatable, Sendable {
        var date: Date
        var direction: WindDir
        /// Beaufort; `nil` = Richtung von Hand gewählt, Stärke noch nicht.
        var strength: Int?
        /// Aus derselben Antwort: Grad Celsius und Wahrscheinlichkeit für Niederschlag (0…1). `nil` bei Handwind.
        var temperature: Double?
        var rainChance: Double?
        var isSnow = false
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
    /// Der letzte Wert samt Uhrzeit, nur für Abschüsse: Er überlebt Mitternacht und Neustart, zählt aber nie als „jetzt“.
    private var latest: (wind: HourWind, isApple: Bool)?
    /// Letzte Anfrage an Apple Wetter schlug fehl (kein Netz, keine Berechtigung) – JagdKarte-P3.
    private(set) var forecastFailed = false
    /// Stundenwerte der nächsten Tage aus Apple Wetter (für „anderer Tag“ im Ansitz, JagdKarte-P4).
    private(set) var hourly: [HourWind] = []
    /// Zuletzt für Apple Wetter benutzter Ort (gerundet), damit beim Zurückkehren in die App neu gefragt werden kann.
    private(set) var lastPlace: Coord?
    /// Zeitpunkt der letzten Stundenwerte (auch bei Handwind holen, damit andere Tage nicht „unbekannt“ bleiben).
    private var hourlyFetched: Date?
    /// Wann die Stundenwerte geladen wurden (Alter der Vorhersage im Sitzplan).
    var forecastLoaded: Date? { hourlyFetched }
    /// Pflicht-Hinweis von Apple Wetter (Logo + Rechtliches), sobald eine Vorhersage geladen wurde.
    private(set) var attribution: WeatherAttribution?

    init(defaults: UserDefaults = .standard, now: Date = Date(), calendar: Calendar = TextLanguage.calendar) {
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
            remember()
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
        if let saved = defaults.dictionary(forKey: Self.latestKey), let t = saved["time"] as? Double,
           let dir = (saved["dir"] as? String).flatMap(WindDir.init(rawValue:)) {
            latest = (HourWind(date: Date(timeIntervalSince1970: t), direction: dir, strength: saved["strength"] as? Int), saved["apple"] as? Bool ?? false)
        } else {
            // Ältere Fassung: Der Wert von heute ist auch der letzte.
            remember()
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
        if direction == nil { forgetLatest() }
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
        if let latest, now.timeIntervalSince(latest.wind.date) > Self.latestKept { forgetLatest() }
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
            clearApple()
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
                         strength: Self.beaufort($0.wind.speed.converted(to: .metersPerSecond).value),
                         temperature: $0.temperature.converted(to: .celsius).value, rainChance: $0.precipitationChance, isSnow: $0.precipitation == .snow)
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
        clearApple()
    }

    /// „Alle Daten löschen“: Wind, Schalter für Apple Wetter und gemerkter Ort.
    func reset() {
        defaults.removeObject(forKey: Self.forecastKey)
        clear()
        forgetLatest()
        forgetPlace()
        attribution = nil
    }

    /// Apple Wetter ausgeschaltet: Apple-Wind, Vorhersage und alte Fehlermeldung nicht weiter zeigen.
    func forecastSwitchedOff() {
        clearApple()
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

    /// Wind, der zeitlich zu einem Abschuss passt (Nachprüfung 27.12., P1 und P2). Es zählt nur der Abstand in Stunden, in beide Richtungen und für
    /// Apple Wetter wie Handwind gleich, nie der Kalendertag. Wie auf der Karte geht Handwind desselben Tages der Vorhersage der Stunde vor.
    private func fitting(_ date: Date) -> WindSlot? {
        let hour = hourly.last { $0.date <= date && date < $0.date.addingTimeInterval(3600) }
        if let latest {
            let time = latest.wind.date, gap = abs(date.timeIntervalSince(time))
            let isFirst = latest.isApple
                ? gap <= Self.measuredFor || hour.map { $0.date <= time && time < $0.date.addingTimeInterval(3600) } ?? true
                : hour == nil || calendar.isDate(time, inSameDayAs: date)
            if WindOffer.fits(time, date), isFirst {
                let isOld = gap > 3600 || !calendar.isDate(time, inSameDayAs: date)
                return WindSlot(date: date, isNow: true, direction: latest.wind.direction, strength: latest.wind.strength, isApple: latest.isApple,
                                old: isOld ? time : nil)
            }
        }
        return hour.map {
            WindSlot(date: date, isNow: true, direction: $0.direction, strength: $0.strength, isApple: true, forecastHour: $0.date, loaded: hourlyFetched)
        }
    }

    /// Wind, der in einem neuen Abschuss von selbst dasteht: nur bei Einträgen von eben und höchstens 3 Stunden neben der Uhrzeit.
    func entryWind(at date: Date, now: Date = ScreenshotSupport.now) -> WindSlot? {
        guard abs(date.timeIntervalSince(now)) <= Self.forecastMaxAge, let slot = fitting(date) else { return nil }
        if let old = slot.old, abs(date.timeIntervalSince(old)) > Self.forecastMaxAge { return nil }
        // Die Karte zeigt an diesem Tag noch den Handwind: Dann die Vorhersage nur anbieten, nicht still eintragen.
        if slot.forecastHour != nil, let latest, !latest.isApple, calendar.isDate(latest.wind.date, inSameDayAs: date) { return nil }
        return slot
    }

    /// Passt ein Wind noch (bis 6 Stunden), steht aber nicht von selbst da, bietet das Formular ihn mit seiner Uhrzeit an.
    func offer(at date: Date, now: Date = ScreenshotSupport.now) -> WindOffer? {
        guard entryWind(at: date, now: now) == nil, let slot = fitting(date) else { return nil }
        // Ohne `old` und Vorhersage ist der Wert höchstens eine Stunde entfernt; auch er nennt seine eigene Uhrzeit.
        return WindOffer(direction: slot.direction, strength: slot.strength, time: slot.old ?? slot.forecastHour ?? latest?.wind.date ?? date)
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

    /// Temperatur und Regen für höchstens vier Stunden des Tages: heute von der laufenden Stunde bis zum Lichtende, sonst vom ersten Licht an.
    /// Kommt aus den Stundenwerten, die für den Wind ohnehin geladen sind. Leer, wenn Apple Wetter aus oder die Vorhersage zu alt ist.
    func weather(on day: Date, now: Date, place: Coord?) -> [HourWind] {
        guard forecastEnabled || pinned, let hourlyFetched, now.timeIntervalSince(hourlyFetched) <= Self.staleAfter, let place else { return [] }
        let light = Astro.day(day, lat: place.lat, lon: place.lon, calendar: calendar)
        guard let dusk = light.civilDusk else { return [] }
        let start = calendar.isDate(day, inSameDayAs: now) ? now : light.civilDawn ?? calendar.startOfDay(for: day)
        let hours = hourly.filter { $0.temperature != nil && $0.date.addingTimeInterval(3600) > start && $0.date < dusk }
        guard start < dusk, hours.count > 4 else { return start < dusk ? hours : [] }
        let step = (hours.count - 1) / 3, last = hours.count - 1
        return [hours[0], hours[last - 2 * step], hours[last - step], hours[last]]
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

    /// Apple-Werte ganz weg, auch der letzte; ein Handwert bleibt.
    private func clearApple() {
        if fromForecast { clear() }
        if latest?.isApple == true { forgetLatest() }
    }

    /// Merkt den gültigen Wert als letzten.
    private func remember() {
        guard let direction, let updatedAt else { return }
        latest = (HourWind(date: updatedAt, direction: direction, strength: strength), fromForecast)
        guard !pinned else { return }
        var saved: [String: Any] = ["time": updatedAt.timeIntervalSince1970, "dir": direction.rawValue, "apple": fromForecast]
        saved["strength"] = strength
        defaults.set(saved, forKey: Self.latestKey)
    }

    private func forgetLatest() {
        latest = nil
        defaults.removeObject(forKey: Self.latestKey)
    }

    private func save() {
        remember()
        defaults.set(direction?.rawValue, forKey: Self.dirKey)
        defaults.set(strength, forKey: Self.strengthKey)
        if let updatedAt {
            defaults.set(updatedAt.timeIntervalSince1970, forKey: Self.timeKey)
            defaults.set(Self.dayString(updatedAt, calendar), forKey: Self.dayKey)
        }
        defaults.set(fromForecast ? "apple" : "hand", forKey: Self.sourceKey)
    }

    private static func dayString(_ date: Date, _ calendar: Calendar) -> String {
        let c = LanguageChoice.calendar(device: calendar).dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}
