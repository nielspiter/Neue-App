import Foundation

// Datenmodell und Regeln des Fahrtenbuchs. Alles bleibt auf dem iPhone.
// Zeiten werden als Sekunden seit 1970 (Double) gespeichert, damit sie im unveränderlichen Buch
// (Kern `SealedBook`) unabhängig von der Datums-Kodierung gleich bleiben.
// Annahmen zu den Anforderungen des Finanzamts: Apps/Wegbuch/ANNAHMEN.md (A1–A11).

/// Zweck einer Fahrt (A1, A2).
enum Purpose: String, Codable, CaseIterable, Identifiable, Sendable {
    case business
    case commute
    case privat

    var id: String { rawValue }
    var titleKey: String { "purpose.\(rawValue)" }
}

/// Woher eine Fahrt stammt.
enum TripOrigin: String, Codable, Sendable {
    /// Von Hand eingetragen (auch nachträglich).
    case manual
    /// Mit „Fahrt starten / beenden“ aufgezeichnet.
    case recorded
    /// Von der automatischen Fahrterkennung (Bewegung + Standort) erkannt.
    case automatic
}

/// Eine Fahrt. Wird nie überschrieben: jede Änderung ist eine neue Zeile im Buch.
struct Trip: Codable, Equatable, Identifiable, Sendable {
    var id: UUID = UUID()
    var vehicleID: String
    var startTime: Double
    var endTime: Double
    var from: String = ""
    var to: String = ""
    var odoStart: Double?
    var odoEnd: Double?
    var purpose: Purpose?
    /// Reisezweck (Pflicht bei geschäftlich, A1).
    var reason: String = ""
    /// Aufgesuchter Geschäftspartner (Pflicht bei geschäftlich, A1).
    var partner: String = ""
    /// Umweg mit Route und Grund (nur wenn es einen gab).
    var detour: String = ""
    var note: String = ""
    var origin: TripOrigin = .manual
    /// Kilometer laut Standort (nur bei automatisch erkannten Fahrten; Tachostände trägt der Nutzer ein).
    var gpsKm: Double?
    /// Kilometer laut gewählter Route (nur bei Fahrten von Hand ohne Tachostände, `RouteKm`).
    var routeKm: Double?
    /// Zeitpunkt der Einordnung (für „nach Frist eingeordnet“, A3).
    var classifiedTime: Double?
    /// Gelöschte Fahrten bleiben im Buch und im Protokoll sichtbar.
    var deleted: Bool = false

    var start: Date { Date(timeIntervalSince1970: startTime) }
    var end: Date { Date(timeIntervalSince1970: endTime) }

    /// Gefahrene Kilometer aus den Tachoständen; ohne Tachostände die Kilometer laut Standort.
    var distance: Double {
        if let a = odoStart, let b = odoEnd { return b >= a ? b - a : 0 }
        return gpsKm ?? routeKm ?? 0
    }

    var isOpen: Bool { purpose == nil && !deleted }
}

/// Kilometerstand vom Tacho (von Hand oder später per Foto, immer vom Nutzer bestätigt).
struct OdometerReading: Codable, Equatable, Sendable {
    var vehicleID: String
    var time: Double
    var value: Double
    /// Falsch eingetragener Stand: zählt nicht mehr, bleibt aber im Buch und im Protokoll.
    var deleted: Bool?
}

/// Ein abgelesener Stand mit der Nummer seiner Zeile im Buch (zum Korrigieren).
struct ReadingLine: Identifiable, Equatable, Sendable {
    let index: Int
    let reading: OdometerReading
    var id: Int { index }
}

/// Eine Zeile im Buch.
enum BookItem: Codable, Equatable, Sendable {
    case trip(Trip)
    case odometer(OdometerReading)

    var trip: Trip? {
        if case .trip(let value) = self { return value }
        return nil
    }

    var reading: OdometerReading? {
        if case .odometer(let value) = self { return value }
        return nil
    }
}

/// Fahrzeug (A7). Einstellungen, keine Buch-Einträge.
struct Vehicle: Codable, Equatable, Identifiable, Sendable {
    var id: String = UUID().uuidString
    var name: String
    var plate: String
    /// Früher von Hand eingetragener Stand zum 1.1.; heute ergibt sich der Stand aus dem Buch (`Rules.odoRange`).
    var odoYearStart: Double?
    /// Stillgelegt: keine neuen Fahrten mehr, alte Fahrten und Berichte bleiben erreichbar.
    var retired: Bool?

    var isRetired: Bool { retired ?? false }
}

/// Gespeicherter Ort mit vorgeschlagenem Zweck (wie beim Leitbild: Orte ordnen Fahrten ein).
struct Place: Codable, Equatable, Identifiable, Sendable {
    var id: String = UUID().uuidString
    var name: String
    var address: String
    var purpose: Purpose?
    var partner: String = ""
    /// Zuhause oder Büro (aus der Ersteinrichtung): Fahrten zwischen beiden werden als Arbeitsweg vorgeschlagen.
    var role: PlaceRole?
}

enum PlaceRole: String, Codable, Sendable {
    case home, work
}

/// Arbeitszeiten: Fahrten darin werden als geschäftlich vorgeschlagen.
struct WorkHours: Codable, Equatable, Sendable {
    var weekdays: Set<Int> = [2, 3, 4, 5, 6]   // Calendar: 1 = Sonntag
    var startHour: Int = 8
    var endHour: Int = 17
    var enabled: Bool = true

    func contains(_ date: Date, calendar: Calendar = .current) -> Bool {
        guard enabled else { return false }
        let weekday = calendar.component(.weekday, from: date)
        let hour = calendar.component(.hour, from: date)
        return weekdays.contains(weekday) && hour >= startHour && hour < endHour
    }
}

/// Fehlende Pflichtangabe einer Fahrt.
enum MissingField: String, CaseIterable, Sendable {
    case from, to, odoStart, odoEnd, reason, partner, purpose
    var titleKey: String { "field.\(rawValue)" }
}

/// Lücke in der Kilometerfolge eines Fahrzeugs (A6): wird gezeigt, nie geglättet.
struct OdometerGap: Equatable, Sendable {
    let afterTripID: UUID
    /// Fahrt, die nach der Lücke beginnt.
    let beforeTripID: UUID
    let fromKm: Double
    let toKm: Double
    var km: Double { toKm - fromKm }
}

/// Grund eines Zweck-Vorschlags.
enum SuggestionBasis: Equatable, Sendable {
    case place(String)
    /// Fahrt zwischen Zuhause und Büro (Orte aus der Ersteinrichtung).
    case homeWork
    case earlierTrip(String)
    case inWorkHours(Int, Int)
    case outsideWorkHours(Int, Int)
    case noWorkHours
}

/// Reine Regeln, ohne Speicher; in den Tests geprüft.
enum Rules {
    /// Frist für die Einordnung in Tagen (A3).
    static let deadlineDays = 7
    /// Erinnerung so viele Tage vor Fristende.
    static let reminderLeadDays = 2
    /// Gratis: so viele neue Fahrten im Monat (Entscheidung 4.12.2026, umkehrbar).
    static let freeTripsPerMonth = 15
    /// Lücken unter dieser Größe (Rundung des Tachos) werden nicht gemeldet.
    static let gapTolerance = 1.0

    /// Fristende einer Fahrt: der siebte Kalendertag nach dem Ende der Fahrt, bis Mitternacht.
    static func deadline(of trip: Trip, calendar: Calendar = .current) -> Date {
        let day = calendar.startOfDay(for: trip.end)
        guard let next = calendar.date(byAdding: .day, value: deadlineDays + 1, to: day) else { return trip.end }
        return next.addingTimeInterval(-1)
    }

    /// Nächster Zeitpunkt für die Erinnerung an eine offene Fahrt: 9 Uhr zwei Tage vor Fristende, danach noch einmal
    /// 9 Uhr am letzten Tag. Liegt beides zurück: `nil` (sonst käme bei jedem Öffnen der App eine neue Mitteilung).
    static func reminderDate(of trip: Trip, now: Date, calendar: Calendar = .current) -> Date? {
        let last = deadline(of: trip, calendar: calendar)
        let days: [Int] = [-reminderLeadDays, 0]
        let dates: [Date] = days.compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: last) else { return nil }
            return calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day)
        }
        return dates.first { $0 > now }
    }

    /// Ganze Tage bis Fristende (0 = läuft heute ab, negativ = abgelaufen).
    static func daysLeft(_ trip: Trip, now: Date, calendar: Calendar = .current) -> Int {
        let a = calendar.startOfDay(for: now)
        let b = calendar.startOfDay(for: deadline(of: trip, calendar: calendar))
        return calendar.dateComponents([.day], from: a, to: b).day ?? 0
    }

    /// Wurde die Fahrt erst nach Ablauf der Frist eingeordnet?
    static func classifiedLate(_ trip: Trip, calendar: Calendar = .current) -> Bool {
        guard let time = trip.classifiedTime else { return false }
        return Date(timeIntervalSince1970: time) > deadline(of: trip, calendar: calendar)
    }

    /// Offene Fahrten, älteste Frist zuerst.
    static func inbox(_ trips: [Trip]) -> [Trip] {
        trips.filter(\.isOpen).sorted { $0.endTime < $1.endTime }
    }

    /// Fehlende Pflichtangaben je Zweck (A1, A2).
    static func missing(_ trip: Trip) -> [MissingField] {
        var result: [MissingField] = []
        guard let purpose = trip.purpose else { return [.purpose] }
        if trip.odoStart == nil { result.append(.odoStart) }
        if trip.odoEnd == nil { result.append(.odoEnd) }
        if purpose == .business {
            if trip.from.trimmed.isEmpty { result.append(.from) }
            if trip.to.trimmed.isEmpty { result.append(.to) }
            if trip.reason.trimmed.isEmpty { result.append(.reason) }
            if trip.partner.trimmed.isEmpty { result.append(.partner) }
        }
        return result
    }

    /// Fehlende Pflichtangaben, wenn die Fahrt als `purpose` eingeordnet würde (Häkchen beim Einordnen, gelbe Fehlstelle).
    /// Die Fahrt selbst bleibt unverändert.
    static func missing(_ trip: Trip, as purpose: Purpose) -> [MissingField] {
        var next = trip
        next.purpose = purpose
        return missing(next)
    }

    /// Läuft der Tacho in dieser Fahrt rückwärts? So eine Fahrt wird nicht gespeichert.
    static func odometerBackwards(_ trip: Trip) -> Bool {
        guard let a = trip.odoStart, let b = trip.odoEnd else { return false }
        return b < a
    }

    /// Plausibilität der Tachostände einer Fahrt.
    static func odometerProblem(_ trip: Trip) -> Bool {
        guard let a = trip.odoStart, let b = trip.odoEnd else { return false }
        return b < a || b - a > 2_000
    }

    /// Lücken zwischen aufeinanderfolgenden Fahrten eines Fahrzeugs (A6).
    static func gaps(_ trips: [Trip], vehicleID: String) -> [OdometerGap] {
        let sorted = trips
            .filter { !$0.deleted && $0.vehicleID == vehicleID && $0.odoStart != nil && $0.odoEnd != nil }
            .sorted { ($0.odoStart ?? 0, $0.startTime) < ($1.odoStart ?? 0, $1.startTime) }
        var result: [OdometerGap] = []
        for (previous, next) in zip(sorted, sorted.dropFirst()) {
            guard let end = previous.odoEnd, let start = next.odoStart else { continue }
            if start - end > gapTolerance {
                result.append(OdometerGap(afterTripID: previous.id, beforeTripID: next.id, fromKm: end, toKm: start))
            }
        }
        return result
    }

    /// Fahrten, deren Anfangsstand unter dem Endstand einer früheren Fahrt desselben Fahrzeugs liegt (nach Uhrzeit).
    /// Dann stimmt einer der Stände nicht.
    static func odoConflicts(_ trips: [Trip], vehicleID: String) -> Set<UUID> {
        let sorted = trips
            .filter { !$0.deleted && $0.vehicleID == vehicleID && ($0.odoStart != nil || $0.odoEnd != nil) }
            .sorted { $0.startTime < $1.startTime }
        var highest: Double?
        var result = Set<UUID>()
        for trip in sorted {
            let first: Double = trip.odoStart ?? trip.odoEnd ?? 0
            let last: Double = trip.odoEnd ?? trip.odoStart ?? 0
            if let known = highest, first + gapTolerance < known { result.insert(trip.id) }
            highest = max(highest ?? last, last)
        }
        return result
    }

    /// Tachostand am Anfang und am Ende eines Zeitraums, soweit im Buch bekannt (Fahrten und abgelesene Stände).
    static func odoRange(_ trips: [Trip], readings: [OdometerReading], vehicleID: String,
                         in interval: DateInterval) -> (start: Double?, end: Double?) {
        var marks: [(time: Double, value: Double)] = []
        for trip in trips where !trip.deleted && trip.vehicleID == vehicleID {
            if let a = trip.odoStart { marks.append((trip.startTime, a)) }
            if let b = trip.odoEnd { marks.append((trip.endTime, b)) }
        }
        for reading in readings where reading.vehicleID == vehicleID { marks.append((reading.time, reading.value)) }
        let from: Double = interval.start.timeIntervalSince1970
        let to: Double = interval.end.timeIntervalSince1970
        let before: Double? = marks.filter { $0.time < from }.max(by: { $0.time < $1.time })?.value
        let inside = marks.filter { $0.time >= from && $0.time < to }
        let first: Double? = inside.min(by: { $0.time < $1.time })?.value
        let last: Double? = inside.max(by: { $0.time < $1.time })?.value
        return (first ?? before, last ?? before)
    }

    /// Stand, bis zu dem alles eingeordnet ist (Stand im Eingang): Beginn der ältesten offenen Fahrt,
    /// ohne offene Fahrt der letzte bekannte Stand.
    static func sortedUpTo(open: [Trip], trips: [Trip], readings: [OdometerReading], vehicleID: String) -> Double? {
        let mine = open.filter { $0.vehicleID == vehicleID }
        if let first = mine.min(by: { $0.startTime < $1.startTime }) {
            if let stand = first.odoStart ?? odoBefore(first, trips: trips, readings: readings) { return stand }
        }
        return suggestedOdoStart(trips: trips, readings: readings, vehicleID: vehicleID)
    }

    /// Vorschlag für den Tachostand zu Beginn: Ende der letzten Fahrt oder letzter abgelesener Stand.
    static func suggestedOdoStart(trips: [Trip], readings: [OdometerReading], vehicleID: String) -> Double? {
        latestStand(trips: trips, readings: readings, vehicleID: vehicleID)?.value
    }

    /// Höchster Stand im Buch und wann er galt (Ende der Fahrt oder Zeitpunkt des Ablesens, bei gleichem Stand der spätere).
    static func latestStand(trips: [Trip], readings: [OdometerReading], vehicleID: String) -> (value: Double, time: Double)? {
        var best: (value: Double, time: Double)?
        func offer(_ value: Double, _ time: Double) {
            guard let known = best else {
                best = (value, time)
                return
            }
            if value > known.value || (value == known.value && time > known.time) { best = (value, time) }
        }
        for trip in trips where !trip.deleted && trip.vehicleID == vehicleID {
            if let end = trip.odoEnd { offer(end, trip.endTime) }
        }
        for reading in readings where reading.vehicleID == vehicleID { offer(reading.value, reading.time) }
        return best
    }

    /// Passt ein abgelesener Stand nicht zu dem, was das Buch davor oder danach kennt?
    static func readingProblem(_ value: Double, at time: Double, trips: [Trip], readings: [OdometerReading], vehicleID: String) -> Bool {
        let mine = trips.filter { !$0.deleted && $0.vehicleID == vehicleID }
        let stands = readings.filter { $0.vehicleID == vehicleID }
        let before: [Double] = mine.filter { $0.endTime <= time }.compactMap(\.odoEnd) + stands.filter { $0.time <= time }.map(\.value)
        let after: [Double] = mine.filter { $0.startTime >= time }.compactMap(\.odoStart) + stands.filter { $0.time > time }.map(\.value)
        if let low = before.max(), value + gapTolerance < low { return true }
        if let high = after.min(), value > high + gapTolerance { return true }
        return false
    }

    /// Ist ein neuer Tachostand kleiner als schon erfasste Stände? (wie beim Leitbild gelb markiert)
    static func readingInconsistent(_ value: Double, trips: [Trip], readings: [OdometerReading], vehicleID: String) -> Bool {
        guard let known = suggestedOdoStart(trips: trips, readings: readings, vehicleID: vehicleID) else { return false }
        return value + gapTolerance < known
    }

    /// Zweck-Vorschlag: gespeicherter Ort → letzte Fahrt zum selben Ziel → Arbeitszeit → privat.
    static func suggestion(for trip: Trip, history: [Trip], places: [Place], workHours: WorkHours,
                           calendar: Calendar = .current) -> (purpose: Purpose, reason: String, partner: String) {
        if isHomeWork(trip, places: places) { return (.commute, "", "") }
        let target = trip.to.trimmed.lowercased()
        if !target.isEmpty, let place = places.first(where: {
            $0.name.trimmed.lowercased() == target || $0.address.trimmed.lowercased() == target
        }), let purpose = place.purpose {
            return (purpose, "", place.partner)
        }
        if !target.isEmpty, let last = history
            .filter({ !$0.deleted && $0.purpose != nil && $0.to.trimmed.lowercased() == target && $0.id != trip.id })
            .max(by: { $0.endTime < $1.endTime }), let purpose = last.purpose {
            return (purpose, last.reason, last.partner)
        }
        if workHours.contains(trip.start, calendar: calendar) { return (.business, "", "") }
        return (.privat, "", "")
    }

    /// Fahrt, wie sie nach dem Einordnen als `purpose` aussieht: Anlass und Partner aus dem Vorschlag, wenn der Zweck
    /// dem Vorschlag entspricht und das Feld noch leer ist (gleiche Regel für Wischen, Einordnen und „bestätigen“).
    static func applying(_ purpose: Purpose, suggestion: (purpose: Purpose, reason: String, partner: String), to trip: Trip) -> Trip {
        var next = trip
        next.purpose = purpose
        if next.reason.trimmed.isEmpty && purpose == suggestion.purpose { next.reason = suggestion.reason }
        if next.partner.trimmed.isEmpty && purpose == suggestion.purpose { next.partner = suggestion.partner }
        return next
    }

    /// „N vollständige bestätigen“: teilt offene Fahrten auf. `ready` enthält die Fahrten schon mit Vorschlag eingeordnet,
    /// bei denen danach keine Pflichtangabe fehlt (`missing` leer); `incomplete` die offenen Fahrten, die im Eingang bleiben.
    /// `chosen`: selbst gewählte Fahrtarten; für alle anderen gilt der Vorschlag.
    static func confirmable(_ open: [Trip], history: [Trip], places: [Place], workHours: WorkHours, chosen: [UUID: Purpose] = [:],
                            calendar: Calendar = .current) -> (ready: [Trip], incomplete: [Trip]) {
        var ready: [Trip] = []
        var incomplete: [Trip] = []
        for trip in open where trip.isOpen {
            let proposal = suggestion(for: trip, history: history, places: places, workHours: workHours, calendar: calendar)
            let next = applying(chosen[trip.id] ?? proposal.purpose, suggestion: proposal, to: trip)
            if missing(next).isEmpty && !odometerProblem(next) { ready.append(next) } else { incomplete.append(trip) }
        }
        return (ready, incomplete)
    }

    /// Woher der Zweck-Vorschlag kommt (für die Begründung „weil: …“ beim Einordnen). Gleiche Reihenfolge wie `suggestion`.
    static func suggestionBasis(for trip: Trip, history: [Trip], places: [Place], workHours: WorkHours,
                                calendar: Calendar = .current) -> SuggestionBasis {
        if isHomeWork(trip, places: places) { return .homeWork }
        let target = trip.to.trimmed.lowercased()
        if !target.isEmpty, let place = places.first(where: {
            $0.name.trimmed.lowercased() == target || $0.address.trimmed.lowercased() == target
        }), place.purpose != nil {
            return .place(place.name)
        }
        if !target.isEmpty, history.contains(where: {
            !$0.deleted && $0.purpose != nil && $0.to.trimmed.lowercased() == target && $0.id != trip.id
        }) {
            return .earlierTrip(trip.to.trimmed)
        }
        guard workHours.enabled else { return .noWorkHours }
        if workHours.contains(trip.start, calendar: calendar) { return .inWorkHours(workHours.startHour, workHours.endHour) }
        return .outsideWorkHours(workHours.startHour, workHours.endHour)
    }

    /// Kilometer je Zweck im Zeitraum (gelöschte und offene Fahrten zählen nicht).
    static func totals(_ trips: [Trip], in interval: DateInterval) -> [Purpose: Double] {
        var result: [Purpose: Double] = [:]
        for trip in trips where !trip.deleted && interval.holds(trip.start) {
            guard let purpose = trip.purpose else { continue }
            result[purpose, default: 0] += trip.distance
        }
        return result
    }

    /// Neue Fahrten in einem Monat (für die Gratis-Grenze).
    static func tripsAdded(_ trips: [Trip], inMonthOf date: Date, calendar: Calendar = .current) -> Int {
        trips.filter { !$0.deleted && calendar.isDate($0.start, equalTo: date, toGranularity: .month) }.count
    }

    /// Verzug einer Änderung in Tagen nach Ende der Fahrt (wie „+3 Tage“ im Protokoll).
    static func delayDays(changedAt: Date, trip: Trip, calendar: Calendar = .current) -> Int {
        let a = calendar.startOfDay(for: trip.end)
        let b = calendar.startOfDay(for: changedAt)
        return max(0, calendar.dateComponents([.day], from: a, to: b).day ?? 0)
    }

    // MARK: Anlass und Partner zum Antippen (Video-Lücke 3, VIDEO_AUSWERTUNG.md)

    /// Feste Anlässe (Schlüssel für L10n), ergänzen die zuletzt benutzten.
    static let reasonPresets: [String] = ["reason.preset.customer", "reason.preset.meeting", "reason.preset.material",
                                          "reason.preset.site", "reason.preset.office"]

    /// Anlässe zum Antippen: zuletzt benutzte eigene Anlässe (neueste zuerst, ohne Doppelte), danach die festen Anlässe
    /// (schon übersetzt über `localize`), höchstens `limit`. Der aktuell eingetragene Anlass wird nicht angeboten.
    static func reasonChips(history: [Trip], current: String = "", limit: Int = 6,
                            localize: (String) -> String) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        let skip = current.trimmed.lowercased()
        func add(_ value: String) {
            let v = value.trimmed
            let k = v.lowercased()
            guard !v.isEmpty, k != skip, !seen.contains(k), result.count < limit else { return }
            seen.insert(k)
            result.append(v)
        }
        let recent = history.filter { !$0.deleted && $0.purpose == .business }.sorted { $0.endTime > $1.endTime }
        for trip in recent where result.count < 3 { add(trip.reason) }
        for key in reasonPresets { add(localize(key)) }
        return result
    }

    /// Geschäftspartner-Vorschläge beim Tippen: Namen aus Orten und früheren Fahrten, die `typed` enthalten
    /// (ohne Groß/Klein), häufigste und dann neueste zuerst; ohne Eingabe die häufigsten. Exakter Treffer entfällt.
    static func partnerSuggestions(typed: String, history: [Trip], places: [Place], limit: Int = 3) -> [String] {
        let query = typed.trimmed.lowercased()
        var stats: [String: (name: String, count: Int, last: Double)] = [:]
        func add(_ name: String, at time: Double) {
            let v = name.trimmed
            guard !v.isEmpty else { return }
            let k = v.lowercased()
            let old = stats[k]
            stats[k] = (old?.name ?? v, (old?.count ?? 0) + 1, max(old?.last ?? 0, time))
        }
        for trip in history where !trip.deleted { add(trip.partner, at: trip.endTime) }
        for place in places { add(place.partner, at: 0) }
        return stats
            .filter { $0.key != query && (query.isEmpty || $0.key.contains(query)) }
            .values
            .sorted { $0.count != $1.count ? $0.count > $1.count : ($0.last != $1.last ? $0.last > $1.last : $0.name < $1.name) }
            .prefix(limit)
            .map { $0.name }
    }

    // MARK: Rückfahrt und Aufteilen (Lücken aus RECHERCHE.md)

    /// Entwurf der Rückfahrt: Start und Ziel getauscht, gleicher Zweck, Anlass und Partner, gleiche Dauer.
    /// Tachostand zu Beginn = Ende der Hinfahrt; Ende als Vorschlag mit gleicher Strecke (vor dem Speichern änderbar).
    /// Zeit: wurde die Hinfahrt heute beendet, endet die Rückfahrt jetzt; bei älteren Fahrten schließt sie direkt an.
    /// Nie in der Zukunft und nie vor dem Ende der Hinfahrt.
    static func returnTrip(of trip: Trip, now: Date, calendar: Calendar = .current) -> Trip {
        let duration = max(trip.endTime - trip.startTime, 0)
        let present = now.timeIntervalSince1970
        let sameDay = calendar.isDate(trip.end, inSameDayAs: now)
        let end = max(trip.endTime, sameDay ? present : min(present, trip.endTime + duration))
        let start = max(trip.endTime, end - duration)
        var next = Trip(vehicleID: trip.vehicleID, startTime: start, endTime: end,
                        from: trip.to, to: trip.from, purpose: trip.purpose)
        next.reason = trip.reason
        next.partner = trip.partner
        if let a = trip.odoEnd {
            next.odoStart = a
            if trip.odoStart != nil { next.odoEnd = a + trip.distance }
        }
        return next
    }

    /// Teilt eine Fahrt nach `km` Kilometern an einem Zwischenhalt `stop` zur Zeit `time`.
    /// Erster Teil behält Zweck und Herkunft; der zweite Teil ist neu und offen (wird eigens eingeordnet).
    /// `nil`, wenn der Punkt nicht echt innerhalb der Fahrt liegt.
    static func split(_ trip: Trip, afterKm km: Double, at time: Date, stop: String) -> (Trip, Trip)? {
        let total = trip.distance
        let t = time.timeIntervalSince1970
        guard km > 0, km < total, t >= trip.startTime, t <= trip.endTime else { return nil }
        var first = trip
        var second = trip
        second.id = UUID()
        second.purpose = nil
        second.classifiedTime = nil
        second.reason = ""
        second.partner = ""
        second.detour = ""
        second.note = ""
        first.endTime = t
        second.startTime = t
        first.to = stop.trimmed
        second.from = stop.trimmed
        if let a = trip.odoStart, trip.odoEnd != nil {
            first.odoEnd = a + km
            second.odoStart = a + km
        } else {
            first.gpsKm = km
            second.gpsKm = total - km
        }
        return (first, second)
    }

    // MARK: Routen-km bei Fahrt von Hand (Video-Lücke 4)

    /// Routenlängen zur Auswahl: auf 0,1 km gerundet, ohne Doppelte, kürzeste zuerst, höchstens drei, nur > 0.
    static func routeChoices(_ km: [Double]) -> [Double] {
        var seen = Set<Int>()
        return km.filter { $0 > 0 }
            .map { ($0 * 10).rounded() / 10 }
            .sorted()
            .filter { seen.insert(Int($0 * 10)).inserted }
            .prefix(3)
            .map { $0 }
    }

    /// Übernimmt eine Routenlänge: mit Tachostand Beginn als Vorschlag für den Stand am Ende (Tacho bleibt maßgeblich),
    /// sonst als Kilometer laut Route.
    static func applyingRoute(_ km: Double, to trip: Trip) -> Trip {
        var next = trip
        if let a = trip.odoStart {
            next.odoEnd = a + km
            next.routeKm = nil
        } else {
            next.routeKm = km
        }
        return next
    }

    // MARK: Zusammenführen (Video-Lücke 5: kurzer Halt teilt eine Fahrt)

    /// Größte Pause zwischen zwei Fahrten, die noch zusammengeführt werden dürfen (30 Minuten).
    static let mergeMaxGap: Double = 30 * 60

    /// Nächste Fahrt desselben Fahrzeugs, die direkt (höchstens 30 Min. Pause) auf `trip` folgt; `nil`, wenn keine passt.
    static func mergeCandidate(after trip: Trip, in trips: [Trip]) -> Trip? {
        guard !trip.deleted else { return nil }
        return trips
            .filter { !$0.deleted && $0.id != trip.id && $0.vehicleID == trip.vehicleID
                && $0.startTime >= trip.endTime && $0.startTime - trip.endTime <= mergeMaxGap }
            .min(by: { $0.startTime < $1.startTime })
    }

    /// Eine Fahrt aus zwei: Start von `first`, Ende von `second`. Zweck, Anlass und Partner von `first`, fehlende aus
    /// `second`; Tachostand Ende aus `second` (sonst Ende + Strecke von `second`); Standort-km zusammengezählt.
    static func merge(_ first: Trip, with second: Trip) -> Trip {
        var next = first
        next.endTime = max(first.endTime, second.endTime)
        next.to = second.to
        if next.purpose == nil { next.purpose = second.purpose }
        if next.reason.trimmed.isEmpty { next.reason = second.reason }
        if next.partner.trimmed.isEmpty { next.partner = second.partner }
        if next.detour.trimmed.isEmpty { next.detour = second.detour }
        let notes = [first.note.trimmed, second.note.trimmed].filter { !$0.isEmpty }
        next.note = notes.joined(separator: " · ")
        if first.odoStart != nil {
            if let end = second.odoEnd {
                next.odoEnd = end
            } else if let end = first.odoEnd {
                next.odoEnd = end + second.distance
            }
        }
        if first.gpsKm != nil || second.gpsKm != nil {
            next.gpsKm = (first.gpsKm ?? first.distance) + (second.gpsKm ?? second.distance)
        }
        return next
    }
}

/// „Rückgängig“ nach dem Einordnen (Wisch, „Alle bestätigen“): Einordnungen warten `undoSeconds` Sekunden, bevor sie
/// als Korrekturzeile „Eingeordnet“ ins Buch kommen. Rückgängig verwirft sie; ins Buch wurde dann nichts geschrieben,
/// also muss auch nichts zurückgenommen werden. Reine Werte, ohne Zeitgeber und Speicher (in den Tests geprüft).
struct PendingSorts: Equatable, Sendable {
    static let undoSeconds: Double = 5

    /// Fahrten, wie sie nach dem Einordnen aussehen (Zweck, ggf. Anlass/Partner aus dem Vorschlag, Zeitpunkt).
    var trips: [Trip] = []
    /// Zeitpunkt der letzten Einordnung (Sekunden seit 1970); ab hier laufen die 5 Sekunden.
    var since: Double?

    var count: Int { trips.count }
    var isEmpty: Bool { trips.isEmpty }

    func contains(_ id: UUID) -> Bool { trips.contains { $0.id == id } }

    /// Neue Einordnungen dazunehmen. Dieselbe Fahrt zählt nur einmal (die neue Einordnung gilt); die Frist beginnt neu.
    mutating func stage(_ sorted: [Trip], now: Date) {
        guard !sorted.isEmpty else { return }
        let newIDs = Set(sorted.map(\.id))
        trips = trips.filter { !newIDs.contains($0.id) } + sorted
        since = now.timeIntervalSince1970
    }

    /// Sind die Sekunden für „Rückgängig“ vorbei?
    func isDue(now: Date) -> Bool {
        guard let since, !trips.isEmpty else { return false }
        return now.timeIntervalSince1970 - since >= Self.undoSeconds
    }

    /// Rückgängig: alles verwerfen. Ergebnis = Zahl der Fahrten, die wieder offen sind.
    @discardableResult
    mutating func undo() -> Int {
        let count = trips.count
        trips = []
        since = nil
        return count
    }

    /// Nimmt alle wartenden Einordnungen zum Schreiben heraus.
    mutating func take() -> [Trip] {
        let result = trips
        trips = []
        since = nil
        return result
    }

    /// Offene Fahrten ohne die wartenden (die sind für den Nutzer schon eingeordnet).
    func hiding(_ open: [Trip]) -> [Trip] {
        let ids = Set(trips.map(\.id))
        return open.filter { !ids.contains($0.id) }
    }

    /// Alle Fahrten, wie sie nach dem Schreiben aussehen: für das Band, das eine eingetragene Fahrt sofort in ihrer Farbe zeigt.
    func showing(_ all: [Trip]) -> [Trip] {
        guard !trips.isEmpty else { return all }
        return all.map { trip in
            guard let staged = trips.first(where: { $0.id == trip.id }) else { return trip }
            return Self.committed(staged, current: trip) ?? trip
        }
    }

    /// Was beim Schreiben ins Buch geht: die Einordnung auf dem AKTUELLEN Stand der Fahrt (falls sie in den
    /// 5 Sekunden anders geändert wurde). `nil`, wenn die Fahrt fehlt oder inzwischen nicht mehr offen ist.
    static func committed(_ staged: Trip, current: Trip?) -> Trip? {
        guard var next = current, next.isOpen, let purpose = staged.purpose else { return nil }
        next.purpose = purpose
        if next.reason.trimmed.isEmpty { next.reason = staged.reason }
        if next.partner.trimmed.isEmpty { next.partner = staged.partner }
        next.classifiedTime = staged.classifiedTime
        return next
    }
}

extension DateInterval {
    /// Wie `contains`, aber ohne den Endpunkt: Eine Fahrt am Ersten um 0:00 Uhr gehört nur zum neuen Monat.
    func holds(_ date: Date) -> Bool { date >= start && date < end }
}

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}

// MARK: Tacho-Abgleich aus GPS und Automatik-Statuszeile (VIDEO_AUSWERTUNG Prio 2)

/// Vorschlag für die Tachostände einer Fahrt aus den Kilometern laut Standort (oder Route).
struct OdoProposal: Equatable, Sendable {
    var start: Double
    var end: Double
    var km: Double
}

/// Was die kleine Zeile „Automatik“ oben im Eingang zeigt.
enum AutoLine: Equatable, Sendable {
    /// Ausgeschaltet (oder ohne Abo).
    case off
    /// Eingeschaltet, aber der Standort ist nicht (ganz) erlaubt.
    case blocked
    /// Gerade wird eine Fahrt erkannt.
    case driving
    /// Läuft; zuletzt erkannte Fahrt endete zu diesem Zeitpunkt (nil = noch keine).
    case on(last: Double?)
}

extension Rules {
    /// Letzter bekannter Tachostand vor Beginn dieser Fahrt (Ende einer früheren Fahrt oder abgelesener Stand).
    static func odoBefore(_ trip: Trip, trips: [Trip], readings: [OdometerReading]) -> Double? {
        let ends: [Double] = trips
            .filter { !$0.deleted && $0.id != trip.id && $0.vehicleID == trip.vehicleID && $0.endTime <= trip.startTime + 60 }
            .compactMap(\.odoEnd)
        let read: [Double] = readings
            .filter { $0.vehicleID == trip.vehicleID && $0.time <= trip.startTime + 60 }
            .map(\.value)
        return (ends + read).max()
    }

    /// „Tachostand Ende vorschlagen = Anfang + GPS-km“: nur wenn das Ende fehlt, km laut Standort/Route da sind
    /// und ein Anfang bekannt ist (eingetragen oder aus der Fahrt davor). Ende auf ganze km gerundet.
    static func odoProposal(for trip: Trip, trips: [Trip], readings: [OdometerReading]) -> OdoProposal? {
        guard trip.odoEnd == nil, let km = trip.gpsKm ?? trip.routeKm, km > 0 else { return nil }
        guard let start = trip.odoStart ?? odoBefore(trip, trips: trips, readings: readings) else { return nil }
        return OdoProposal(start: start, end: (start + km).rounded(), km: km)
    }

    /// Ende der zuletzt automatisch erkannten Fahrt.
    static func lastAutomatic(_ trips: [Trip]) -> Double? {
        trips.filter { !$0.deleted && $0.origin == .automatic }.map(\.endTime).max()
    }

    /// Zustand der Statuszeile im Eingang.
    static func autoLine(enabled: Bool, isOn: Bool, driving: Bool, trips: [Trip]) -> AutoLine {
        if isOn { return driving ? .driving : .on(last: lastAutomatic(trips)) }
        return enabled ? .blocked : .off
    }
}

// MARK: Zuhause und Büro (Ersteinrichtung, VIDEO_AUSWERTUNG Prio 2)

extension Rules {
    /// Passt ein Ortstext (Name oder Adresse) zu einem gespeicherten Ort?
    static func matches(_ text: String, _ place: Place) -> Bool {
        let value = text.trimmed.lowercased()
        guard !value.isEmpty else { return false }
        return value == place.name.trimmed.lowercased() || value == place.address.trimmed.lowercased()
    }

    /// Fahrt von Zuhause zum Büro oder zurück (beide Orte mit Rolle gespeichert).
    static func isHomeWork(_ trip: Trip, places: [Place]) -> Bool {
        let homes = places.filter { $0.role == .home }
        let works = places.filter { $0.role == .work }
        guard !homes.isEmpty, !works.isEmpty else { return false }
        let fromHome = homes.contains { matches(trip.from, $0) }
        let toHome = homes.contains { matches(trip.to, $0) }
        let fromWork = works.contains { matches(trip.from, $0) }
        let toWork = works.contains { matches(trip.to, $0) }
        return (fromHome && toWork) || (fromWork && toHome)
    }

    /// Orte aus der Ersteinrichtung: legt Zuhause/Büro an oder ergänzt die Adresse eines vorhandenen Orts mit derselben Rolle.
    /// Leere Adressen werden übergangen.
    static func setupPlaces(home: String, work: String, homeName: String, workName: String, existing: [Place]) -> [Place] {
        var result: [Place] = []
        for (address, name, role) in [(home, homeName, PlaceRole.home), (work, workName, PlaceRole.work)] {
            let text = address.trimmed
            guard !text.isEmpty else { continue }
            var place = existing.first { $0.role == role } ?? Place(name: name, address: "", purpose: nil, role: role)
            place.address = text
            result.append(place)
        }
        return result
    }
}

// MARK: Tacho-Erinnerung am Monatsende (VIDEO_AUSWERTUNG Prio 2)

extension Rules {
    /// Tage vor Monatsende, in denen ein abgelesener Stand die Erinnerung dieses Monats überflüssig macht.
    static let odoReminderWindowDays = 3

    /// Letzte Tage der nächsten `count` Monate (23:00 Uhr) nach `now`; ein Monat fällt weg, wenn in seinen letzten
    /// Tagen schon ein Tachostand abgelesen wurde.
    static func odoReminderDates(now: Date, readings: [OdometerReading], count: Int = 3,
                                 calendar: Calendar = .current) -> [Date] {
        var result: [Date] = []
        var month = calendar.dateInterval(of: .month, for: now)
        var guardCount = 0
        while result.count < count, let interval = month, guardCount < count + 2 {
            guardCount += 1
            if let lastDay = calendar.date(byAdding: .day, value: -1, to: interval.end),
               let due = calendar.date(bySettingHour: 23, minute: 0, second: 0, of: lastDay),
               let windowStart = calendar.date(byAdding: .day, value: -odoReminderWindowDays, to: calendar.startOfDay(for: lastDay)),
               due > now {
                let done = readings.contains { $0.time >= windowStart.timeIntervalSince1970 && $0.time <= due.timeIntervalSince1970 }
                if !done { result.append(due) }
            }
            month = calendar.dateInterval(of: .month, for: interval.end)
        }
        return result
    }
}

// MARK: Berichts-Erinnerung (RECHERCHE Funktionsvergleich Nr. 29)

extension Rules {
    /// Erster Werktag (Mo–Fr) der nächsten `count` Monate nach `now`, jeweils 9:00 Uhr.
    /// Zu diesem Zeitpunkt ist der Vormonat abgeschlossen und der Monatsbericht kann erstellt werden.
    static func reportReminderDates(now: Date, count: Int = 3, calendar: Calendar = .current) -> [Date] {
        var result: [Date] = []
        // Ab dem laufenden Monat: Am Ersten vor 9 Uhr steht die Erinnerung für heute noch aus.
        var start = calendar.dateInterval(of: .month, for: now)?.start
        var guardCount = 0
        while result.count < count, let monthStart = start, guardCount < count + 2 {
            guardCount += 1
            var day = monthStart
            while calendar.isDateInWeekend(day), let next = calendar.date(byAdding: .day, value: 1, to: day) { day = next }
            if let due = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day), due > now { result.append(due) }
            start = calendar.dateInterval(of: .month, for: monthStart)?.end
        }
        return result
    }

    /// Name des Monats, über den an `date` berichtet wird (der Vormonat), z. B. „November 2026“.
    static func reportMonthName(for date: Date, calendar: Calendar = .current) -> String {
        let previous = calendar.date(byAdding: .month, value: -1, to: date) ?? date
        return previous.monthYear
    }
}

// MARK: Ziel als Ort merken (VIDEO_AUSWERTUNG Prio 3)

extension Rules {
    /// Vorlage für „Ziel als Ort merken“: nur wenn das Ziel noch zu keinem gespeicherten Ort passt.
    /// Name = Geschäftspartner (falls vorhanden), Zweck und Partner aus der Fahrt.
    static func placeDraft(from trip: Trip, places: [Place]) -> Place? {
        let target = trip.to.trimmed
        guard !target.isEmpty, !places.contains(where: { matches(target, $0) }) else { return nil }
        let partner = trip.purpose == .business ? trip.partner.trimmed : ""
        return Place(name: partner, address: target, purpose: trip.purpose, partner: partner)
    }
}
