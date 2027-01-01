import Foundation
import PhotoCore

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
    // Ab hier später dazugekommen: nur Felder, die fehlen dürfen, damit ältere Bücher lesbar bleiben.
    /// Zeitzone, in der die Fahrt eingetragen wurde (`TimeZone.identifier`).
    var timeZone: String?
    /// Davon ohne Empfang (Tunnel): Luftlinie zwischen dem Punkt davor und danach, in Kilometern.
    var bridgedKm: Double?
    /// Luftlinie zwischen dem Ende der zuletzt erkannten Fahrt und dem Beginn dieser: Dazwischen fehlt vermutlich etwas.
    /// Nur ein Hinweis, die Kilometer werden nie dazugerechnet.
    var unseenKm: Double?
    /// Zusammengeführt aus Fahrten, zwischen denen vermutlich etwas fehlt (Luftlinie). Nur ein Hinweis wie `unseenKm`.
    var skippedKm: Double?
    /// Tachostände, die gerechnet und nicht abgelesen wurden (Route, Standort, Aufteilen).
    var odoEstimates: [Double]?
    /// Vorgeschlagener Endstand, der deutlich gekürzt ist, weil der Tacho bis zum nächsten bekannten Stand weniger zulässt als gemessen.
    /// Gilt nur, solange er noch der Endstand ist: Nach einer Eingabe von Hand oder dem Aufteilen zählt er nicht mehr.
    var cutEnd: Double?
    /// Stände dieser Fahrt, die jemand mit „am Tacho nachgesehen“ bestätigt hat. Sie rücken nie nach.
    var confirmedStands: [Double]?
    /// „Tacho stimmt, Messung war ungenau“. Gilt nur, solange an der Fahrt alles bleibt, wie es war (`Rules.measureCheckTime`).
    var measureCheck: MeasureCheck?

    var start: Date { Date(timeIntervalSince1970: startTime) }
    var end: Date { Date(timeIntervalSince1970: endTime) }

    /// Gefahrene Kilometer aus den Tachoständen; ohne Tachostände die Kilometer laut Standort.
    var distance: Double {
        if let a = odoStart, let b = odoEnd { return b >= a ? b - a : 0 }
        return gpsKm ?? routeKm ?? 0
    }

    var isOpen: Bool { purpose == nil && !deleted }

    /// Zeitzone der Fahrt; ältere Fahrten ohne Angabe gelten in der Zeitzone des iPhones.
    var zone: TimeZone { timeZone.flatMap { TimeZone(identifier: $0) } ?? .current }

    /// Beginn und Ende so, wie die Uhr vor Ort sie gezeigt hat: als Datum, das in der Zeitzone `target` dieselbe Uhrzeit ergibt.
    func localStart(in target: TimeZone = .current) -> Date { local(start, in: target) }
    func localEnd(in target: TimeZone = .current) -> Date { local(end, in: target) }
    var localStart: Date { localStart() }
    var localEnd: Date { localEnd() }

    private func local(_ date: Date, in target: TimeZone) -> Date { Self.local(date, zone: timeZone, in: target) }

    /// Zeitpunkt, wie ihn die Uhr in der Zeitzone `name` zeigte; ohne Angabe gilt die Zeitzone des iPhones.
    static func local(_ date: Date, zone name: String?, in target: TimeZone = .current) -> Date {
        guard let name, name != target.identifier, let zone = TimeZone(identifier: name) else { return date }
        let there: Double = Double(zone.secondsFromGMT(for: date))
        let guess: Date = date.addingTimeInterval(there - Double(target.secondsFromGMT(for: date)))
        return date.addingTimeInterval(there - Double(target.secondsFromGMT(for: guess)))
    }

    /// Ist der Stand gerechnet und noch nicht durch einen abgelesenen ersetzt?
    var startIsEstimated: Bool { odoStart.map { (odoEstimates ?? []).contains($0) } ?? false }
    var endIsCut: Bool { odoEnd != nil && cutEnd == odoEnd }
    /// Gekürzt und seither nicht am Tacho bestätigt.
    var endIsCutEstimate: Bool { endIsCut && endIsEstimated }
    var endIsEstimated: Bool { odoEnd.map { (odoEstimates ?? []).contains($0) } ?? false }
    var hasEstimatedOdo: Bool { startIsEstimated || endIsEstimated }

    /// Merkt sich einen Stand als gerechnet.
    mutating func markEstimated(_ value: Double) {
        var known: [Double] = odoEstimates ?? []
        guard !known.contains(value) else { return }
        known.append(value)
        odoEstimates = known
    }

    /// Nimmt den Vermerk zurück: Jemand hat den Stand am Tacho abgelesen.
    mutating func clearEstimate(_ value: Double) {
        let known: [Double] = (odoEstimates ?? []).filter { $0 != value }
        odoEstimates = known.isEmpty ? nil : known
    }
}

extension Trip {
    /// Feste Reihenfolge, auch bei gleicher Zeit und gleichem Tachostand: Sonst tauschen zwei Fahrten nach Rückgängig oder
    /// einer Sicherung die Plätze. Zuletzt entscheidet die Kennung.
    static func inOrder(_ a: Trip, _ b: Trip) -> Bool {
        (a.startTime, a.odoStart ?? -1, a.odoEnd ?? -1, a.endTime, a.id.uuidString)
            < (b.startTime, b.odoStart ?? -1, b.odoEnd ?? -1, b.endTime, b.id.uuidString)
    }

    /// Dasselbe, nach dem Ende der Fahrt.
    static func endsInOrder(_ a: Trip, _ b: Trip) -> Bool { a.endTime == b.endTime ? inOrder(a, b) : a.endTime < b.endTime }
}

/// Eigene Angabe zu einer Fahrt, deren Tacho deutlich von der Messung abweicht: Der Tacho stimmt. Sie rechnet nichts um.
struct MeasureCheck: Codable, Equatable, Sendable {
    var time: Double
    var odoKm: Double
    var measuredKm: Double
    /// Prüfwert der übrigen Angaben der Fahrt (`Rules.mark`).
    var mark: String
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
    /// Name, Kennzeichen und Stilllegung eines Fahrzeugs, sobald sich nach dem ersten Eintrag etwas daran ändert.
    case vehicle(VehicleRecord)
    /// Ereignis am Buch selbst (eingelesene Sicherung).
    case event(BookEvent)
    /// „Keine Fahrt vergessen, nur Messabweichung“ zu einem Abschnitt.
    case check(DifferenceCheck)

    var check: DifferenceCheck? {
        if case .check(let value) = self { return value }
        return nil
    }

    var vehicle: VehicleRecord? {
        if case .vehicle(let value) = self { return value }
        return nil
    }

    var event: BookEvent? {
        if case .event(let value) = self { return value }
        return nil
    }

    var trip: Trip? {
        if case .trip(let value) = self { return value }
        return nil
    }

    var reading: OdometerReading? {
        if case .odometer(let value) = self { return value }
        return nil
    }
}

/// Fahrzeugdaten, wie sie im Bericht stehen, als Zeile im Buch.
struct VehicleRecord: Codable, Equatable, Sendable {
    var id: String
    var name: String
    var plate: String
    var retired: Bool

    init(_ vehicle: Vehicle) {
        id = vehicle.id
        name = vehicle.name.trimmed
        plate = vehicle.plate.trimmed
        retired = vehicle.isRetired
    }
}

/// Eigene Angabe zu einem kleinen Unterschied zwischen Tacho und Fahrten: Es fehlt keine Fahrt, es ist nur eine Messabweichung.
/// Sie rechnet nichts um. Sie gilt für genau diesen Abschnitt, solange darin alles bleibt, wie es war (`mark`).
struct DifferenceCheck: Codable, Equatable, Sendable {
    var vehicleID: String
    var fromKm: Double
    var toKm: Double
    var fromTime: Double
    var toTime: Double
    /// Tacho minus Fahrten.
    var differenceKm: Double
    /// Prüfwert der Fahrten und Stände des Abschnitts (`Rules.mark`).
    var mark: String
    /// Wann bestätigt.
    var time: Double
    /// Zurückgenommen oder durch eine Änderung hinfällig.
    var withdrawn: Bool?

    var isActive: Bool { !(withdrawn ?? false) }

    func covers(_ section: StandSection) -> Bool {
        fromKm == section.fromKm && toKm == section.toKm && fromTime == section.fromTime && toTime == section.toTime
            && abs(differenceKm - section.differenceKm) < 0.001
    }
}

/// Eine Fahrt, deren Tacho mehr oder weniger zeigt als gemessen (`Rules.kmDoubt`).
struct TripDoubt: Equatable, Sendable {
    let trip: Trip
    let odo: Double
    let measured: Double
    /// Punkt der Prüfliste; sonst nur ein Vermerk, der gegen „lückenlos“ spricht.
    let isPoint: Bool
    /// Wann jemand „Tacho stimmt, Messung war ungenau“ angegeben hat.
    let checkedTime: Double?
    /// Punkt der Prüfliste und noch nicht bestätigt.
    var isOpen: Bool { isPoint && checkedTime == nil }
    var km: Double { odo - measured }
}

/// Abschnitt zwischen zwei abgelesenen Ständen.
struct StandSection: Equatable, Hashable, Sendable {
    var fromKm: Double
    var fromTime: Double
    var toKm: Double
    var toTime: Double
    /// Endet an einem abgelesenen Stand.
    var isClosed = false
    /// Kilometer mit gerechneten Ständen oder ohne Stand.
    var measured: Double = 0
    /// Tacho minus Fahrten.
    var differenceKm: Double = 0
    /// Spielraum durch gerundete Stände (`StandSpan.rounding`).
    var rounding: Double = 0
    /// Klein genug: Es kann eine reine Messabweichung sein.
    var isCheckable = false
}

/// Eingelesene Sicherung: Was sie ersetzt hat, bleibt nachvollziehbar.
struct BookEvent: Codable, Equatable, Sendable {
    /// Zeitpunkt, zu dem die Sicherung erstellt wurde.
    var backupTime: Double
    /// Zeilen und Prüfsumme des Buchs, das ersetzt wurde.
    var replacedEntries: Int
    var replacedHash: String
}

/// Fahrzeug (A7). Einstellungen; Änderungen nach dem ersten Eintrag stehen zusätzlich im Buch (`VehicleRecord`).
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

    func contains(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> Bool {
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
    /// Fahrt, die vor der Lücke endet; `nil` = dort steht ein abgelesener Stand.
    let afterTripID: UUID?
    /// Fahrt, die nach der Lücke beginnt; `nil` = dort steht ein abgelesener Stand.
    let beforeTripID: UUID?
    let fromKm: Double
    let toKm: Double
    /// Wann der Stand vor und nach der Lücke galt.
    let fromTime: Double
    let toTime: Double
    /// Kilometer, die dazwischen schon in Fahrten ohne Tachostand stehen, und diese Fahrten.
    var inTrips: Double = 0
    var tripIDs: [UUID] = []
    /// Nur knapp über der Messungenauigkeit: Es kann auch ein Messfehler sein statt einer vergessenen Fahrt.
    var mayBeMeasuring = false
    /// Zeitzone am Ende der Lücke (`Rules.zone(at:trips:vehicleID:)`).
    var zone: String?
    /// Ende der Lücke, wie die Uhr vor Ort es zeigte.
    func localEnd(in target: TimeZone = .current) -> Date { Trip.local(Date(timeIntervalSince1970: toTime), zone: zone, in: target) }
    var localEnd: Date { localEnd() }
    /// Was der Tacho zwischen beiden Ständen zeigt.
    var total: Double { toKm - fromKm }
    /// Was davon noch fehlt.
    var km: Double { total - inTrips }
}

/// Strecke zwischen zwei Ständen und was die Fahrten ohne Tachostand davon erklären (`Rules.spans`).
struct StandSpan: Equatable, Sendable {
    var gap: OdometerGap
    /// Doppelt erfasste Kilometer sich überschneidender Fahrten, kein Stück Straße.
    var isDoubled = false

    /// Gerechnete Stände an den Enden sind auf ganze Kilometer gerundet: je ein halber Kilometer.
    var rounding: Double = 0

    /// Der Rest passt zur Messungenauigkeit aller gerechneten Kilometer seit dem letzten abgelesenen Stand.
    var isMeasuring = false
    /// Der Abschnitt zwischen abgelesenen Ständen, in dem der Unterschied liegt.
    var section: StandSection?
    /// Wann jemand bestätigt hat, dass keine Fahrt fehlt (`DifferenceCheck`). Die Kilometer bleiben unverändert stehen.
    var checkedTime: Double?

    /// Bis hierher ist ein Unterschied Messungenauigkeit, dazu das Runden.
    var tolerance: Double { Rules.tolerance(gap.inTrips) + rounding }
    var isGap: Bool { !isDoubled && !isMeasuring && gap.km > tolerance }
    /// Kilometer laut Tacho minus Kilometer laut Fahrten, wenn es keine Lücke ist. Negativ: Die Fahrten ergeben mehr als der Tacho.
    var difference: Double { isGap ? 0 : gap.km }
    /// Fahrten ohne Tachostand ergeben zusammen deutlich mehr, als der Tacho zeigt: bitte prüfen.
    var isDeviation: Bool { !isDoubled && !isMeasuring && gap.km < -tolerance }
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

    /// Größter Unterschied, der sich als Messabweichung bestätigen lässt: soweit die App selbst einen Messfehler für möglich hält
    /// (`checkShare`, dieselbe Grenze wie `mayBeMeasuring`). Mehr als 10 km nie, das ist auch nach langer Strecke eine Fahrt.
    static let checkMaximum = 10.0
    static let checkShare = 0.03

    /// So weit dürfen Tacho und `measured` gemessene Kilometer auseinanderliegen: 2 Prozent der Strecke laut Tacho, dazu 1 km, weil ein
    /// Tacho nur ganze Kilometer zeigt.
    static func tolerance(_ measured: Double, share: Double = 0.02) -> Double { gapTolerance + max(0, measured) * share / (1 - share) }

    /// Fristende einer Fahrt: der siebte Kalendertag nach dem Ende der Fahrt, bis Mitternacht.
    static func deadline(of trip: Trip, calendar: Calendar = TextLanguage.calendar) -> Date {
        let day = calendar.startOfDay(for: trip.end)
        guard let next = calendar.date(byAdding: .day, value: deadlineDays + 1, to: day) else { return trip.end }
        return next.addingTimeInterval(-1)
    }

    /// Nächster Zeitpunkt für die Erinnerung an eine offene Fahrt: 9 Uhr zwei Tage vor Fristende, danach noch einmal
    /// 9 Uhr am letzten Tag. Liegt beides zurück: `nil` (sonst käme bei jedem Öffnen der App eine neue Mitteilung).
    static func reminderDate(of trip: Trip, now: Date, calendar: Calendar = TextLanguage.calendar) -> Date? {
        reminderDates(of: trip, now: now, calendar: calendar).first
    }

    /// Alle noch kommenden Erinnerungen einer Fahrt. Geplant werden immer beide: Wer die App dazwischen nicht öffnet, bekäme
    /// sonst die vom letzten Tag nie.
    static func reminderDates(of trip: Trip, now: Date, calendar: Calendar = TextLanguage.calendar) -> [Date] {
        let last = deadline(of: trip, calendar: calendar)
        let days: [Int] = [-reminderLeadDays, 0]
        let dates: [Date] = days.compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: last) else { return nil }
            return calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day)
        }
        return dates.filter { $0 > now }
    }

    /// Ganze Tage bis Fristende (0 = läuft heute ab, negativ = abgelaufen).
    static func daysLeft(_ trip: Trip, now: Date, calendar: Calendar = TextLanguage.calendar) -> Int {
        let a = calendar.startOfDay(for: now)
        let b = calendar.startOfDay(for: deadline(of: trip, calendar: calendar))
        return calendar.dateComponents([.day], from: a, to: b).day ?? 0
    }

    /// Wurde die Fahrt erst nach Ablauf der Frist eingeordnet?
    static func classifiedLate(_ trip: Trip, calendar: Calendar = TextLanguage.calendar) -> Bool {
        guard let time = trip.classifiedTime else { return false }
        return Date(timeIntervalSince1970: time) > deadline(of: trip, calendar: calendar)
    }

    /// Offene Fahrten, älteste Frist zuerst.
    static func inbox(_ trips: [Trip]) -> [Trip] {
        trips.filter(\.isOpen).sorted(by: Trip.endsInOrder)
    }

    /// Fehlende Pflichtangaben je Zweck (A1, A2).
    static func missing(_ trip: Trip) -> [MissingField] {
        var result: [MissingField] = []
        guard let purpose = trip.purpose else { return [.purpose] }
        if trip.odoStart == nil { result.append(.odoStart) }
        if trip.odoEnd == nil { result.append(.odoEnd) }
        if purpose == .business {
            if trip.from.trimmed.isEmpty || isCoordinates(trip.from) { result.append(.from) }
            if trip.to.trimmed.isEmpty || isCoordinates(trip.to) { result.append(.to) }
            if trip.reason.trimmed.isEmpty { result.append(.reason) }
            if trip.partner.trimmed.isEmpty { result.append(.partner) }
        }
        return result
    }

    /// Pflichtangaben, die schon im Buch stehen, in der Reihenfolge der Startseite. Start und Ziel nennt dort die Strecke, beide
    /// Tachostände stehen in einer Zeile.
    static func present(_ trip: Trip) -> [MissingField] {
        let lacks: [MissingField] = missing(trip)
        let isBusiness: Bool = trip.purpose == .business
        let asked: [MissingField] = isBusiness ? [.reason, .partner, .odoStart, .odoEnd] : [.odoStart, .odoEnd]
        return asked.filter { !lacks.contains($0) }
    }

    /// Steht statt einer Adresse nur ein Koordinatenpaar da (`AutoTripRules.coordinateText`)? Das ist kein Ziel für das Finanzamt.
    static func isCoordinates(_ text: String) -> Bool {
        let parts = text.trimmed.components(separatedBy: ", ")
        return parts.count == 2 && parts.allSatisfy { part in
            guard Double(part) != nil, let dot = part.firstIndex(of: ".") else { return false }
            return part.distance(from: dot, to: part.endIndex) == 5
        }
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

    /// Stück der Kilometerfolge: eine Fahrt mit beiden Ständen oder ein einzelner Stand (Anfang = Ende).
    private struct Stretch {
        var from: Double
        var to: Double
        var startTime: Double
        var endTime: Double
        /// Fahrt, vor der eine Lücke endet und nach der eine beginnt; `nil` bei abgelesenen Ständen.
        var beforeID: UUID?
        var afterID: UUID?
        /// Fahrt mit beiden Ständen: Ihre Kilometer stehen im Tacho.
        var isTrip = false
        /// Der Stand am Ende ist nur gerechnet.
        var endIsCalculated = false
        /// Ebenso der am Anfang.
        var startIsCalculated = false
        /// Zahl der abgelesenen Stände davor, die etwas unter dem gerechneten lagen (`resets`): Danach zählt der Tacho von dort weiter.
        var part = 0
        /// Selbst ein solcher Stand.
        var isReset = false
    }

    /// Die eine Rechnung hinter allen Kilometern: was der Tacho zwischen zwei aufeinanderfolgenden Ständen eines Fahrzeugs zeigt
    /// und was davon schon in Fahrten ohne Tachostand steht. Dazu Kilometer, die doppelt erfasst sind, weil Fahrten sich
    /// überschneiden. Mit `RoadSum` zählt so jeder Kilometer genau einmal: Alles zusammen ist der letzte minus der erste Stand.
    static func spans(_ trips: [Trip], readings: [OdometerReading] = [], vehicleID: String, checks: [DifferenceCheck] = []) -> [StandSpan] {
        let mine: [Trip] = trips.filter { !$0.deleted && $0.vehicleID == vehicleID }
        var stretches: [Stretch] = mine.compactMap { trip in
            switch (trip.odoStart, trip.odoEnd) {
            case let (a?, b?):
                let calculated: [Double] = calculatedStands(of: trip, readings: readings, trips: trips)
                return Stretch(from: a, to: max(a, b), startTime: trip.startTime, endTime: trip.endTime, beforeID: trip.id,
                               afterID: trip.id, isTrip: true, endIsCalculated: calculated.contains(b),
                               startIsCalculated: calculated.contains(a))
            case let (a?, nil):
                let isCalculated: Bool = !calculatedStands(of: trip, readings: readings, trips: trips).isEmpty
                return Stretch(from: a, to: a, startTime: trip.startTime, endTime: trip.startTime, beforeID: trip.id,
                               endIsCalculated: isCalculated, startIsCalculated: isCalculated)
            case let (nil, b?):
                return Stretch(from: b, to: b, startTime: trip.endTime, endTime: trip.endTime, beforeID: trip.id, afterID: trip.id)
            case (nil, nil):
                return nil
            }
        }
        for reading in readings where reading.vehicleID == vehicleID && !(reading.deleted ?? false) {
            stretches.append(Stretch(from: reading.value, to: reading.value, startTime: reading.time, endTime: reading.time))
        }
        let resets: [Mark] = Self.resets(allMarks(mine, readings: readings, vehicleID: vehicleID))
        for index in stretches.indices where !resets.isEmpty {
            let own: Stretch = stretches[index]
            stretches[index].part = resets.filter { $0.time <= own.startTime }.count
            stretches[index].isReset = !own.startIsCalculated && resets.contains { $0.time == own.startTime && $0.value == own.from }
        }
        stretches.sort { a, b in
            if a.part != b.part { return a.part < b.part }
            if a.isReset != b.isReset { return a.isReset }
            return (a.from, a.startTime, a.to, a.endTime, a.beforeID?.uuidString ?? "")
                < (b.from, b.startTime, b.to, b.endTime, b.beforeID?.uuidString ?? "")
        }
        var result: [StandSpan] = []
        var doubled: [StandSpan] = []
        // Abschnitte zwischen abgelesenen Ständen: Kilometer mit gerechnetem Stand und der Abschnitt jeder Strecke in `result`.
        var calculatedKm: [Double] = [0]
        var section: [Int] = []
        var sections: [StandSection] = stretches.first.map {
            [StandSection(fromKm: $0.from, fromTime: $0.startTime, toKm: $0.from, toTime: $0.startTime)]
        } ?? []
        /// Hier wurde abgelesen: Der Abschnitt endet, der nächste beginnt.
        func turn(_ value: Double, _ time: Double) {
            calculatedKm.append(0)
            sections[sections.count - 1].toKm = value
            sections[sections.count - 1].toTime = time
            sections[sections.count - 1].isClosed = true
            sections.append(StandSection(fromKm: value, fromTime: time, toKm: value, toTime: time))
        }
        func pass(_ next: Stretch) {
            if !next.startIsCalculated { turn(next.from, next.startTime) }
            guard next.isTrip, next.startIsCalculated || next.endIsCalculated else { return }
            calculatedKm[calculatedKm.count - 1] += next.to - next.from
            if !next.endIsCalculated { turn(next.to, next.endTime) }
        }
        if var reached = stretches.first {
            pass(reached)
            for next in stretches.dropFirst() {
                section.append(calculatedKm.count - 1)
                pass(next)
                // Danach abgelesen und etwas weniger als gerechnet: Der abgelesene Stand gilt.
                if next.isReset, next.part != reached.part, next.from < reached.to {
                    result.append(StandSpan(gap: OdometerGap(afterTripID: reached.afterID, beforeTripID: next.beforeID, fromKm: reached.to,
                                                             toKm: next.from, fromTime: reached.endTime, toTime: next.startTime),
                                            rounding: 0.5))
                    reached = next
                    continue
                }
                let twice: Double = min(reached.to, next.to) - next.from
                if twice > 0 {
                    doubled.append(StandSpan(gap: OdometerGap(afterTripID: reached.afterID, beforeTripID: next.beforeID, fromKm: next.from,
                                                              toKm: next.from, fromTime: next.startTime, toTime: next.startTime,
                                                              inTrips: twice), isDoubled: true))
                }
                result.append(StandSpan(gap: OdometerGap(afterTripID: reached.afterID, beforeTripID: next.beforeID, fromKm: reached.to,
                                                         toKm: max(reached.to, next.from), fromTime: reached.endTime,
                                                         toTime: next.startTime),
                                        rounding: (reached.endIsCalculated ? 0.5 : 0) + (next.startIsCalculated ? 0.5 : 0)))
                // Bei gleichem Stand geht die Fahrt vor dem Ablesen (die Lücke nennt dann ihr Ziel).
                if next.to > reached.to || (next.to == reached.to && reached.afterID == nil) { reached = next }
            }
        }
        for trip in mine.sorted(by: Trip.inOrder) where trip.odoStart == nil || trip.odoEnd == nil {
            let middle: Double = (trip.startTime + trip.endTime) / 2
            if let known = stretches.first(where: { $0.isTrip && $0.startTime <= middle && middle <= $0.endTime }) {
                // Während einer Fahrt mit Tachoständen erkannt: Diese Kilometer zeigt der Tacho dort schon.
                doubled.append(StandSpan(gap: OdometerGap(afterTripID: known.afterID, beforeTripID: trip.id, fromKm: known.from,
                                                          toKm: known.from, fromTime: trip.startTime, toTime: trip.startTime,
                                                          inTrips: trip.distance, tripIDs: [trip.id]), isDoubled: true))
                continue
            }
            let around = result.indices.filter { result[$0].gap.fromTime <= middle && middle <= result[$0].gap.toTime }
            func length(_ index: Int) -> Double { result[index].gap.toTime - result[index].gap.fromTime }
            guard let index = around.min(by: { length($0) < length($1) }) else { continue }
            result[index].gap.inTrips += trip.distance
            result[index].gap.tripIDs.append(trip.id)
        }
        // Sind Stände gerechnet, steht der Messfehler des ganzen Abschnitts an seinem Ende. Er ist keine Lücke, solange er zu den
        // Kilometern des Abschnitts passt. Reicht das nicht für alle Reste, bleiben die größten Lücken.
        for (_, group) in Dictionary(grouping: result.indices, by: { section[$0] }) {
            let measured: Double = calculatedKm[section[group[0]]] + group.reduce(0) { $0 + result[$1].gap.inTrips }
            let rounding: Double = group.map { result[$0].rounding }.max() ?? 0
            let limit: Double = tolerance(measured) + rounding
            // Bis 3 Prozent bleibt es eine Lücke, der Text sagt aber dazu, dass es ein Messfehler sein kann.
            let doubt: Double = tolerance(measured, share: checkShare) + rounding
            for sign in [1.0, -1.0] {
                var sum: Double = 0
                for index in group.filter({ result[$0].gap.km * sign > result[$0].tolerance }).sorted(by: { abs(result[$0].gap.km) < abs(result[$1].gap.km) }) {
                    sum += abs(result[index].gap.km)
                    if sum <= limit { result[index].isMeasuring = true }
                    result[index].gap.mayBeMeasuring = sum > limit && sum <= doubt
                }
            }
        }
        // Was sich als Messabweichung bestätigen lässt, und was bestätigt ist.
        for (_, group) in Dictionary(grouping: result.indices, by: { section[$0] }) {
            var own: StandSection = sections[section[group[0]]]
            own.measured = calculatedKm[section[group[0]]] + group.reduce(0) { $0 + result[$1].gap.inTrips }
            own.differenceKm = group.reduce(0) { $0 + result[$1].gap.km }
            own.rounding = group.map { result[$0].rounding }.max() ?? 0
            let size: Double = group.reduce(0) { $0 + abs(result[$1].gap.km) }
            own.isCheckable = own.isClosed && size > 0.001 && size <= min(checkMaximum, tolerance(own.measured, share: checkShare) + own.rounding)
                && !group.contains { (result[$0].isGap || result[$0].isDeviation) && !result[$0].gap.mayBeMeasuring }
                && !doubled.contains { own.fromTime <= $0.gap.fromTime && $0.gap.fromTime < own.toTime }
            let check: DifferenceCheck? = !own.isCheckable ? nil : checks.first {
                $0.isActive && $0.vehicleID == vehicleID && $0.covers(own) && $0.mark == mark(own, trips: mine, readings: readings, vehicleID: vehicleID)
            }
            for index in group {
                result[index].section = own
                guard let check, abs(result[index].gap.km) > 0.001 else { continue }
                // Bestätigt ist es keine Lücke mehr, sondern ein Unterschied. Die Kilometer bleiben dieselben.
                result[index].checkedTime = check.time
                result[index].isMeasuring = true
                result[index].gap.mayBeMeasuring = false
            }
        }
        let known: Set<String?> = Set(mine.map(\.timeZone))
        return (result + doubled).map { span in
            var next = span
            // Fast immer gibt es nur eine Zeitzone; gesucht wird nur, wenn es mehrere sind.
            next.gap.zone = known.count > 1 ? zone(at: span.gap.toTime, trips: mine, vehicleID: vehicleID) : mine.first?.timeZone
            return next
        }
    }

    /// Prüfwert über alles, was in einem Abschnitt Kilometer, Zeit oder Stand bestimmt. Zweck und Anlass gehören nicht dazu: Sie zu
    /// ergänzen ändert nichts daran, ob eine Fahrt fehlt.
    static func mark(_ section: StandSection, trips: [Trip], readings: [OdometerReading], vehicleID: String) -> String {
        func text(_ value: Double?) -> String { value.map { "\($0)" } ?? "-" }
        let driven: [String] = trips.filter {
            !$0.deleted && $0.vehicleID == vehicleID && $0.endTime > section.fromTime && $0.startTime < section.toTime
        }.map {
            [$0.id.uuidString, "\($0.startTime)", "\($0.endTime)", text($0.odoStart), text($0.odoEnd), "\($0.distance)", text($0.gpsKm),
             "\($0.startIsEstimated)", "\($0.endIsEstimated)"].joined(separator: ",")
        }
        let read: [String] = readings.filter {
            $0.vehicleID == vehicleID && !($0.deleted ?? false) && $0.time >= section.fromTime && $0.time <= section.toTime
        }.map { "\($0.time),\($0.value)" }
        return mark(Array((driven + read).sorted().joined(separator: ";").utf8))
    }

    /// FNV-1a: Es geht nur ums Wiedererkennen; gegen Verändern schützt die Kette.
    private static func mark(_ bytes: [UInt8]) -> String {
        let hash: UInt64 = bytes.reduce(0xcbf2_9ce4_8422_2325) { ($0 ^ UInt64($1)) &* 0x100_0000_01b3 }
        return String(hash, radix: 16)
    }

    /// Prüfwert aller Angaben einer Fahrt außer der Bestätigung selbst.
    static func mark(_ trip: Trip) -> String {
        var plain = trip
        plain.measureCheck = nil
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        return mark([UInt8]((try? encoder.encode(plain)) ?? Data()))
    }

    /// Bestätigung „Tacho stimmt, Messung war ungenau“; `nil`, wenn der Tacho gar nicht deutlich abweicht oder sie schon gilt.
    static func measureCheck(_ trip: Trip, trips: [Trip], readings: [OdometerReading], now: Date) -> MeasureCheck? {
        guard !trip.deleted, let found = kmDeviation(trip, trips: trips, readings: readings),
              measureCheckTime(trip, measured: found.measured) == nil else { return nil }
        return MeasureCheck(time: now.timeIntervalSince1970, odoKm: found.odo, measuredKm: found.measured, mark: mark(trip))
    }

    /// Wann bestätigt; `nil` ohne Bestätigung oder wenn sich an der Fahrt oder ihrer Messung seither etwas geändert hat.
    static func measureCheckTime(_ trip: Trip, measured: Double) -> Double? {
        guard let check = trip.measureCheck, abs(check.measuredKm - measured) < 0.001, check.mark == mark(trip) else { return nil }
        return check.time
    }

    /// Bestätigung für den Abschnitt eines Unterschieds; `nil`, wenn er zu groß ist, eine Lücke enthält oder nicht abgelesen endet.
    static func check(_ span: StandSpan, trips: [Trip], readings: [OdometerReading], vehicleID: String, now: Date) -> DifferenceCheck? {
        guard let section = span.section, section.isCheckable, span.checkedTime == nil else { return nil }
        return DifferenceCheck(vehicleID: vehicleID, fromKm: section.fromKm, toKm: section.toKm, fromTime: section.fromTime,
                               toTime: section.toTime, differenceKm: section.differenceKm,
                               mark: mark(section, trips: trips, readings: readings, vehicleID: vehicleID), time: now.timeIntervalSince1970)
    }

    /// Zahl der bestätigten Abschnitte.
    static func checkedCount(_ spans: [StandSpan]) -> Int {
        Set(spans.filter { $0.checkedTime != nil }.compactMap(\.section)).count
    }

    /// Summe der bestätigten Abweichungen, je Abschnitt einmal; heben sie sich auf, stehen Mehr und Weniger da.
    static func checkedKm(_ spans: [StandSpan]) -> [Double] {
        plusMinus(spans.filter { $0.checkedTime != nil }.map(\.difference))
    }

    /// Die Summe; heben sich die Teile auf, stehen Mehr und Weniger da.
    static func plusMinus(_ km: [Double]) -> [Double] {
        let sum: Double = km.reduce(0, +)
        guard abs(sum) < 1, km.contains(where: { abs($0) >= 1 }) else { return km.isEmpty ? [] : [sum] }
        return [km.filter { $0 > 0 }.reduce(0, +), km.filter { $0 < 0 }.reduce(0, +)].filter { $0 != 0 }
    }

    /// Was einzeln Messungenauigkeit ist, kann sich summieren: Kilometer, wenn es im Zeitraum zu viele sind, sonst 0. Doppeltes und
    /// einzelne Abweichungen sind eigene Punkte. Unbestätigte dürfen 1 km und 2 Prozent ausmachen, zusammen mit bestätigten 3 Prozent:
    /// So viel erlaubt schon die einzelne Bestätigung, weniger wäre ein Widerspruch.
    static func drift(_ spans: [StandSpan], driven: Double) -> Double {
        let counted: [StandSpan] = spans.filter { !$0.isGap && !$0.isDoubled && !$0.isDeviation }
        let checked: [StandSpan] = counted.filter { $0.checkedTime != nil }
        let all: Double = counted.reduce(0) { $0 + $1.difference }
        let open: Double = all - checked.reduce(0) { $0 + $1.difference }
        if !checked.isEmpty {
            // Ein Abschnitt kann im Monat davor begonnen haben: Seine Kilometer zählen für die Grenze mit.
            let sections = Set(checked.compactMap(\.section))
            let measured: Double = max(driven - all, sections.reduce(0) { $0 + $1.measured })
            if abs(all) > tolerance(measured, share: checkShare) + (sections.map(\.rounding).max() ?? 0) { return all }
        }
        return abs(open) > tolerance(driven - open) ? open : 0
    }

    /// Alle Zweifel an einzelnen Fahrten (`kmDoubt`), älteste Fahrt zuerst, mit dem Zeitpunkt einer gültigen Bestätigung.
    static func kmDoubts(_ trips: [Trip], readings: [OdometerReading], vehicleID: String) -> [TripDoubt] {
        let mine: [Trip] = trips.filter { !$0.deleted && $0.vehicleID == vehicleID }.sorted(by: Trip.inOrder)
        return mine.compactMap { trip in
            guard let found = kmDoubt(trip, trips: mine, readings: readings) else { return nil }
            return TripDoubt(trip: trip, odo: found.odo, measured: found.measured, isPoint: found.isPoint,
                             checkedTime: found.isPoint ? measureCheckTime(trip, measured: found.measured) : nil)
        }
    }

    /// Die eine Regel für Tage und Monate: Eine Fahrt zählt an dem Tag, den die Uhr vor Ort beim Losfahren zeigte, ein abgelesener
    /// Stand nach der Zeitzone der Fahrt davor (vor der ersten Fahrt nach der ihren).
    static func zone(at time: Double, trips: [Trip], vehicleID: String) -> String? {
        var last: Trip?
        var first: Trip?
        for trip in trips where !trip.deleted && trip.vehicleID == vehicleID {
            if trip.startTime <= time, trip.startTime > last?.startTime ?? -.infinity { last = trip }
            if trip.startTime < first?.startTime ?? .infinity { first = trip }
        }
        return (last ?? first)?.timeZone
    }

    /// Wann ein Stand abgelesen wurde, nach derselben Regel.
    static func localTime(_ reading: OdometerReading, trips: [Trip]) -> Date {
        Trip.local(Date(timeIntervalSince1970: reading.time), zone: zone(at: reading.time, trips: trips, vehicleID: reading.vehicleID))
    }

    /// Dasselbe für einen Zeitraum: alles, was darin endet. Dort beginnt die nächste Fahrt oder dort wurde der Stand abgelesen.
    static func spans(_ trips: [Trip], readings: [OdometerReading] = [], vehicleID: String, in interval: DateInterval,
                      checks: [DifferenceCheck] = []) -> [StandSpan] {
        let starts: [UUID: Date] = Dictionary(trips.map { ($0.id, $0.localStart) }, uniquingKeysWith: { first, _ in first })
        return spans(trips, readings: readings, vehicleID: vehicleID, checks: checks).filter { span in
            let date: Date = span.gap.beforeTripID.flatMap { starts[$0] } ?? span.gap.localEnd
            return interval.holds(date)
        }
    }

    /// Lücken in der Kilometerfolge eines Fahrzeugs (A6), zwischen Fahrten und zu abgelesenen Ständen.
    static func gaps(_ trips: [Trip], readings: [OdometerReading] = [], vehicleID: String) -> [OdometerGap] {
        spans(trips, readings: readings, vehicleID: vehicleID).filter(\.isGap).map(\.gap)
    }

    /// Lücken, die im Zeitraum enden.
    static func gaps(_ trips: [Trip], readings: [OdometerReading] = [], vehicleID: String, in interval: DateInterval) -> [OdometerGap] {
        spans(trips, readings: readings, vehicleID: vehicleID, in: interval).filter(\.isGap).map(\.gap)
    }

    /// Lücke, die ein neu abgelesener Stand hinterlassen würde (Vorschau beim Eintragen).
    static func gap(before reading: OdometerReading, trips: [Trip], readings: [OdometerReading]) -> OdometerGap? {
        gaps(trips, readings: readings + [reading], vehicleID: reading.vehicleID)
            .first { $0.beforeTripID == nil && $0.toKm == reading.value && $0.toTime == reading.time }
    }

    /// Stände einer Fahrt, die gerechnet sind und die auch später niemand am Tacho abgelesen hat. Derselbe Wert zählt nur als
    /// abgelesen, wenn zwischen Fahrt und Ablesen keine andere Fahrt liegt (`trips`), sonst ist er Zufall.
    static func calculatedStands(of trip: Trip, readings: [OdometerReading], trips: [Trip]) -> [Double] {
        func isRead(_ value: Double, at time: Double) -> Bool {
            readings.contains { reading in
                guard reading.value == value, reading.vehicleID == trip.vehicleID, !(reading.deleted ?? false) else { return false }
                let from: Double = min(time, reading.time)
                let to: Double = max(time, reading.time)
                return !trips.contains {
                    !$0.deleted && $0.vehicleID == trip.vehicleID && $0.distance > 0 && $0.startTime >= from && $0.startTime < to
                }
            }
        }
        var result = Set<Double>()
        if trip.startIsEstimated, let a = trip.odoStart, !isRead(a, at: trip.startTime) { result.insert(a) }
        if trip.endIsEstimated, let b = trip.odoEnd, !isRead(b, at: trip.endTime) { result.insert(b) }
        return result.sorted()
    }

    /// Stände eines Fahrzeugs, die nur gerechnet sind.
    static func estimatedStands(_ trips: [Trip], readings: [OdometerReading], vehicleID: String) -> Set<Double> {
        Set(trips.filter { !$0.deleted && $0.vehicleID == vehicleID }.flatMap { calculatedStands(of: $0, readings: readings, trips: trips) })
    }

    /// Beginnt eine Fahrt mit einem Stand, der woanders nur gerechnet ist oder den die App selbst gerechnet hat, gilt der Vermerk
    /// auch hier.
    static func inheritingEstimate(_ trip: Trip, trips: [Trip], readings: [OdometerReading]) -> Trip {
        guard let start = trip.odoStart else { return trip }
        let known: KnownStand? = startStand(for: trip, trips: trips, readings: readings)
        let isProposed: Bool = known?.value == start && known?.isCalculated == true
        guard isProposed || estimatedStands(trips.filter { $0.id != trip.id }, readings: readings, vehicleID: trip.vehicleID).contains(start)
        else { return trip }
        var next = trip
        next.markEstimated(start)
        return next
    }

    /// Fahrt, die eine Lücke schließt: Ihre Stände stammen von den Nachbarn. Sind die gerechnet, ist es auch dieser Stand.
    static func closingGap(_ trip: Trip, trips: [Trip], readings: [OdometerReading]) -> Trip {
        let known: Set<Double> = estimatedStands(trips.filter { $0.id != trip.id }, readings: readings, vehicleID: trip.vehicleID)
        var next = trip
        for stand in [trip.odoStart, trip.odoEnd].compactMap({ $0 }) where known.contains(stand) { next.markEstimated(stand) }
        return next
    }

    /// Abgelesene Stände, die kleiner sind als ein früherer Stand desselben Fahrzeugs. Dann stimmt einer der Stände nicht.
    static func readingConflicts(_ trips: [Trip], readings: [OdometerReading], vehicleID: String) -> [OdometerReading] {
        let known: [Mark] = marks(trips, readings: readings, vehicleID: vehicleID).filter { !$0.isStart }
        return readings.filter { $0.vehicleID == vehicleID && !($0.deleted ?? false) }.filter { reading in
            known.contains { ($0.time < reading.time || ($0.isEnd && $0.time == reading.time)) && reading.value + gapTolerance < $0.value }
        }
    }

    /// Fahrten desselben Fahrzeugs, die sich zeitlich um mehr als eine Minute überschneiden: Eine davon ist doppelt oder falsch.
    static func overlapping(_ trips: [Trip], vehicleID: String) -> Set<UUID> {
        let sorted = trips.filter { !$0.deleted && $0.vehicleID == vehicleID }.sorted(by: Trip.inOrder)
        var result = Set<UUID>()
        guard var longest = sorted.first else { return result }
        for next in sorted.dropFirst() {
            if min(longest.endTime, next.endTime) - next.startTime > 60 {
                result.insert(longest.id)
                result.insert(next.id)
            }
            if next.endTime > longest.endTime { longest = next }
        }
        return result
    }

    /// Weichen die Tachostände deutlich von den gemessenen Kilometern ab (Standort, Route oder in derselben Zeit erkannte
    /// Fahrten)? Dann fehlt vermutlich eine Fahrt davor, oder ein Stand ist falsch. Schwelle: `kmDoubt`.
    static func kmDeviation(_ trip: Trip, trips: [Trip] = [], readings: [OdometerReading] = []) -> (odo: Double, measured: Double)? {
        guard let found = kmDoubt(trip, trips: trips, readings: readings), found.isPoint else { return nil }
        return (found.odo, found.measured)
    }

    /// Mehr Kilometer am Tacho, als eine einzelne gemessene Fahrt erklärt, sind ab 3 km nicht mehr üblich.
    static let tripDoubtMinimum = 3.0

    /// Wie `kmDeviation`, nennt aber auch, was kein Prüfpunkt ist (`isPoint`), aber gegen „lückenlos“ spricht.
    ///
    /// Zeigt der Tacho mehr als gemessen, kann davor eine kurze Fahrt fehlen: ab 3 km, bei langen Fahrten ab 1 km und 3 Prozent
    /// (`checkShare`). Ist der Beginn nur gerechnet, steckt in dieser Fahrt der Messfehler aller Kilometer seit dem letzten abgelesenen
    /// Stand; soweit er das erklärt, ist es kein Prüfpunkt. Eine Route ist keine Messung, dort bleibt es bei der alten Schwelle. Zeigt
    /// der Tacho weniger, kann keine Fahrt fehlen, ebenso. Die alte Schwelle (5 km oder 20 Prozent) gilt immer zusätzlich.
    static func kmDoubt(_ trip: Trip, trips: [Trip] = [], readings: [OdometerReading] = []) -> (odo: Double, measured: Double, isPoint: Bool)? {
        guard let a = trip.odoStart, let b = trip.odoEnd, b >= a else { return nil }
        var recognised: Double?
        if trip.gpsKm == nil && trip.routeKm == nil {
            recognised = trips
                .filter { $0.startTime < trip.endTime && $0.endTime > trip.startTime && $0.origin == .automatic
                    && !$0.deleted && $0.id != trip.id && $0.vehicleID == trip.vehicleID }
                .compactMap(\.gpsKm).reduce(0, +)
        }
        guard let measured = trip.gpsKm ?? trip.routeKm ?? recognised, measured > 0 else { return nil }
        let more: Double = b - a - measured
        // Hat die App den Endstand selbst gekürzt, zählt schon, was über den Messfehler hinausgeht.
        let known: Double = trip.endIsCut ? tolerance(measured) : max(5, measured * 0.2)
        if abs(more) > known { return (b - a, measured, true) }
        // 1 m Luft, damit genau 3 km nicht am Runden hängen.
        guard more > max(tripDoubtMinimum, tolerance(measured, share: checkShare)) + 0.001 else { return nil }
        if trip.gpsKm == nil && trip.routeKm != nil { return (b - a, measured, false) }
        let since: Double = measured + calculatedKm(before: trip, trips: trips, readings: readings)
        return (b - a, measured, more > max(tripDoubtMinimum, tolerance(since, share: checkShare)) + 0.001)
    }

    /// Kilometer der Fahrten davor, seit denen kein Stand abgelesen ist; 0, wenn der Beginn dieser Fahrt abgelesen ist.
    private static func calculatedKm(before trip: Trip, trips: [Trip], readings: [OdometerReading]) -> Double {
        guard trip.startIsEstimated else { return 0 }
        let read: Double = readings.filter { $0.vehicleID == trip.vehicleID && !($0.deleted ?? false) && $0.time <= trip.startTime }
            .map(\.time).max() ?? -.infinity
        var sum: Double = 0
        let earlier: [Trip] = trips.filter {
            !$0.deleted && $0.id != trip.id && $0.vehicleID == trip.vehicleID && $0.endTime <= trip.startTime && $0.startTime >= read
        }
        for past in earlier.sorted(by: { Trip.inOrder($1, $0) }) {
            if past.odoEnd != nil && !past.endIsEstimated { break }
            sum += past.distance
            if past.odoStart != nil && !past.startIsEstimated { break }
        }
        return sum
    }

    /// Fahrten, deren Anfangsstand unter dem Endstand einer früheren Fahrt oder einem früher abgelesenen Stand desselben
    /// Fahrzeugs liegt (nach Uhrzeit). Dann stimmt einer der Stände nicht.
    static func odoConflicts(_ trips: [Trip], readings: [OdometerReading] = [], vehicleID: String) -> Set<UUID> {
        let stands = readings.filter { $0.vehicleID == vehicleID && !($0.deleted ?? false) }
        let sorted = trips
            .filter { !$0.deleted && $0.vehicleID == vehicleID && ($0.odoStart != nil || $0.odoEnd != nil) }
            .sorted(by: Trip.inOrder)
        var resets: [Mark] = Self.resets(allMarks(trips, readings: readings, vehicleID: vehicleID))
        var highest: Double?
        var result = Set<UUID>()
        for trip in sorted {
            let first: Double = trip.odoStart ?? trip.odoEnd ?? 0
            let last: Double = trip.odoEnd ?? trip.odoStart ?? 0
            while let reset = resets.first, reset.time <= trip.startTime {
                highest = reset.value
                resets.removeFirst()
            }
            if let known = highest, first + gapTolerance < known { result.insert(trip.id) }
            if stands.contains(where: { $0.time <= trip.startTime && first + gapTolerance < $0.value }) { result.insert(trip.id) }
            highest = max(highest ?? last, last)
        }
        return result
    }

    /// Tachostand am Anfang und am Ende eines Zeitraums, soweit im Buch bekannt (Fahrten und abgelesene Stände).
    static func odoRange(_ trips: [Trip], readings: [OdometerReading], vehicleID: String,
                         in interval: DateInterval) -> (start: Double?, end: Double?) {
        let from: Double = interval.start.timeIntervalSince1970
        let to: Double = interval.end.timeIntervalSince1970
        // `day`: Ortszeit, entscheidet nur über den Zeitraum. `time`: echte Zeit, entscheidet über die Reihenfolge.
        var marks: [(day: Double, time: Double, value: Double)] = []
        for trip in trips where !trip.deleted && trip.vehicleID == vehicleID {
            // Fahrt über das Ende des Zeitraums hinaus: Ihre Kilometer zählen zum Starttag, also gilt dort auch ihr Endstand.
            let day: Double = trip.localStart.timeIntervalSince1970
            if let a = trip.odoStart { marks.append((day, trip.startTime, a)) }
            if let b = trip.odoEnd { marks.append((day, trip.endTime, b)) }
        }
        for reading in readings where reading.vehicleID == vehicleID && !(reading.deleted ?? false) {
            marks.append((localTime(reading, trips: trips).timeIntervalSince1970, reading.time, reading.value))
        }
        let before: Double? = marks.filter { $0.day < from }.max(by: { ($0.time, $0.value) < ($1.time, $1.value) })?.value
        let inside = marks.filter { $0.day >= from && $0.day < to }
        var first: Double? = inside.min(by: { ($0.time, $0.value) < ($1.time, $1.value) })?.value
        // Beginnt der Zeitraum mit einer Lücke, zählen ihre Kilometer hier mit: Dann gilt der Stand vor ihr.
        if let stand = first,
           let lead = spans(trips, readings: readings, vehicleID: vehicleID, in: interval)
            .first(where: { !$0.isDoubled && $0.gap.toKm == stand && $0.gap.fromKm != stand }) {
            first = lead.gap.fromKm
        }
        let last: Double? = inside.max(by: { ($0.time, $0.value) < ($1.time, $1.value) })?.value
        return (first ?? before, last ?? before)
    }

    /// Stand, bis zu dem alles eingeordnet ist (Stand im Eingang): Beginn der ältesten offenen Fahrt,
    /// ohne offene Fahrt der letzte bekannte Stand.
    static func sortedUpTo(open: [Trip], trips: [Trip], readings: [OdometerReading], vehicleID: String) -> Double? {
        let mine = open.filter { $0.vehicleID == vehicleID }
        if let first = mine.min(by: Trip.inOrder) {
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
        for mark in marks(trips, readings: readings, vehicleID: vehicleID) where !mark.isStart { offer(mark.value, mark.time) }
        return best
    }

    /// Passt ein abgelesener Stand nicht zu dem, was das Buch davor oder danach kennt?
    static func readingProblem(_ value: Double, at time: Double, trips: [Trip], readings: [OdometerReading], vehicleID: String) -> Bool {
        // Mit dem neuen Stand gerechnet: Liegt er nur um den Messfehler unter einem gerechneten, passt er.
        let new = OdometerReading(vehicleID: vehicleID, time: time, value: value)
        let known: [Mark] = marks(trips, readings: readings + [new], vehicleID: vehicleID)
        let before: [Double] = known.filter { !$0.isStart && $0.time <= time }.map(\.value)
        let after: [Double] = known.filter { !$0.isEnd && $0.time >= time }.map(\.value)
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
                           calendar: Calendar = TextLanguage.calendar) -> (purpose: Purpose, reason: String, partner: String) {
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
        if workHours.contains(trip.localStart(in: calendar.timeZone), calendar: calendar) { return (.business, "", "") }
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
                            calendar: Calendar = TextLanguage.calendar) -> (ready: [Trip], incomplete: [Trip]) {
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
                                calendar: Calendar = TextLanguage.calendar) -> SuggestionBasis {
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
        if workHours.contains(trip.localStart(in: calendar.timeZone), calendar: calendar) { return .inWorkHours(workHours.startHour, workHours.endHour) }
        return .outsideWorkHours(workHours.startHour, workHours.endHour)
    }

    /// Kilometer je Zweck im Zeitraum (gelöschte und offene Fahrten zählen nicht).
    static func totals(_ trips: [Trip], in interval: DateInterval) -> [Purpose: Double] {
        var result: [Purpose: Double] = [:]
        for trip in trips where !trip.deleted && interval.holds(trip.localStart) {
            guard let purpose = trip.purpose else { continue }
            result[purpose, default: 0] += trip.distance
        }
        return result
    }

    /// Neue Fahrten in einem Monat (für die Gratis-Grenze).
    static func tripsAdded(_ trips: [Trip], inMonthOf date: Date, calendar: Calendar = TextLanguage.calendar) -> Int {
        trips.filter { !$0.deleted && calendar.isDate($0.start, equalTo: date, toGranularity: .month) }.count
    }

    /// Verzug einer Änderung in Tagen nach Ende der Fahrt (wie „+3 Tage“ im Protokoll).
    static func delayDays(changedAt: Date, trip: Trip, calendar: Calendar = TextLanguage.calendar) -> Int {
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
        let recent = history.filter { !$0.deleted && $0.purpose == .business }.sorted { Trip.endsInOrder($1, $0) }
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
    static func returnTrip(of trip: Trip, now: Date, calendar: Calendar = TextLanguage.calendar) -> Trip {
        let duration = max(trip.endTime - trip.startTime, 0)
        let present = now.timeIntervalSince1970
        let sameDay = calendar.isDate(trip.end, inSameDayAs: now)
        let end = max(trip.endTime, sameDay ? present : min(present, trip.endTime + duration))
        let start = max(trip.endTime, end - duration)
        var next = Trip(vehicleID: trip.vehicleID, startTime: start, endTime: end,
                        from: trip.to, to: trip.from, purpose: trip.purpose)
        next.reason = trip.reason
        next.partner = trip.partner
        next.timeZone = trip.timeZone
        if let a = trip.odoEnd {
            next.odoStart = a
            if trip.endIsEstimated { next.markEstimated(a) }
            if trip.odoStart != nil {
                next.odoEnd = a + trip.distance
                next.markEstimated(a + trip.distance)
            }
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
        second.unseenKm = nil
        var share: Double = km / total
        if let a = trip.odoStart, let b = trip.odoEnd {
            // Ein Tacho zeigt ganze Kilometer: gerechneten Zwischenstand runden und als gerechnet vermerken.
            let middle: Double = (a + km).rounded()
            guard middle > a, middle < b else { return nil }
            first.odoEnd = middle
            second.odoStart = middle
            first.markEstimated(middle)
            second.markEstimated(middle)
            share = (middle - a) / total
        }
        // Gemessene Kilometer im selben Verhältnis, damit beide Teile zusammen die ganze Strecke ergeben.
        if let gps = trip.gpsKm {
            first.gpsKm = gps * share
            second.gpsKm = gps - gps * share
        }
        if let route = trip.routeKm {
            first.routeKm = route * share
            second.routeKm = route - route * share
        }
        if let bridged = trip.bridgedKm {
            // Wo der Empfang fehlte, ist nicht gespeichert: Beide Teile behalten den Vermerk.
            first.bridgedKm = min(bridged, first.distance)
            second.bridgedKm = min(bridged, second.distance)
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
            let end: Double = (a + km).rounded()
            next.odoEnd = end
            next.markEstimated(end)
            next.routeKm = nil
        } else {
            next.routeKm = km
        }
        return next
    }

    // MARK: Zusammenführen (Video-Lücke 5: kurzer Halt teilt eine Fahrt)

    /// Größte Pause zwischen zwei Fahrten, die noch zusammengeführt werden dürfen (30 Minuten).
    static let mergeMaxGap: Double = 30 * 60

    /// Lassen sich zwei Fahrten zusammenführen, ohne etwas zu glätten? Nicht bei verschiedener Fahrtart (Privates würde
    /// geschäftlich) und nicht, wenn die Tachostände zwischen beiden nicht aneinander anschließen oder jemand dazwischen den
    /// Tacho abgelesen hat: Dieser Stand läge dann mitten in der Fahrt.
    static func canMerge(_ first: Trip, with second: Trip, readings: [OdometerReading]) -> Bool {
        if readings.contains(where: { $0.vehicleID == first.vehicleID && !($0.deleted ?? false)
            && $0.time >= first.endTime && $0.time <= second.startTime }) { return false }
        if let a = first.purpose, let b = second.purpose, a != b { return false }
        if let end = first.odoEnd, let start = second.odoStart, abs(start - end) > gapTolerance { return false }
        return true
    }

    /// Nächste Fahrt desselben Fahrzeugs, die direkt (höchstens 30 Min. Pause) auf `trip` folgt; `nil`, wenn keine passt.
    static func mergeCandidate(after trip: Trip, in trips: [Trip], readings: [OdometerReading]) -> Trip? {
        guard !trip.deleted else { return nil }
        let next = trips
            .filter { !$0.deleted && $0.id != trip.id && $0.vehicleID == trip.vehicleID
                && $0.startTime >= trip.endTime && $0.startTime - trip.endTime <= mergeMaxGap }
            .min(by: Trip.inOrder)
        return next.flatMap { canMerge(trip, with: $0, readings: readings) ? $0 : nil }
    }

    /// Halt, nach dem die App von sich aus „verbinden“ vorschlägt (10 Minuten).
    static let stopMaxGap: Double = 10 * 60

    /// Kurzer Halt: Eine offene Fahrt beginnt innerhalb von zehn Minuten dort, wo die vorige endete. Die jüngste zuerst.
    static func stopSuggestion(open: [Trip], trips: [Trip], readings: [OdometerReading]) -> (first: Trip, second: Trip)? {
        for second in open.sorted(by: Trip.inOrder).reversed() {
            let place: String = second.from.trimmed.lowercased()
            guard !place.isEmpty else { continue }
            let before: Trip? = trips.first { first in
                guard first.id != second.id, !first.deleted, first.vehicleID == second.vehicleID,
                      first.to.trimmed.lowercased() == place else { return false }
                let pause: Double = second.startTime - first.endTime
                guard pause >= 0, pause <= stopMaxGap else { return false }
                return mergeCandidate(after: first, in: trips, readings: readings)?.id == second.id
            }
            if let before { return (before, second) }
        }
        return nil
    }

    /// Zwei Angaben zu einer: gleiche einmal, verschiedene hintereinander.
    private static func joined(_ a: String, _ b: String) -> String {
        let first = a.trimmed
        let second = b.trimmed
        if second.isEmpty || first.lowercased() == second.lowercased() { return first }
        return first.isEmpty ? second : first + ", " + second
    }

    /// Eine Fahrt aus zwei: Start von `first`, Ende von `second`. Fahrtart von `first`, fehlende aus `second`; Anlässe,
    /// Partner und Umwege beider. Tachostand Ende aus `second` (sonst gerechnet: Ende + Strecke von `second`);
    /// gemessene Kilometer zusammengezählt. Die Strecke ist immer die Summe beider Fahrten.
    /// `limit`: nächster bekannter Stand; darüber geht ein gerechneter Endstand nicht hinaus.
    static func merge(_ first: Trip, with second: Trip, limit: Double? = nil) -> Trip {
        var next = first
        next.endTime = max(first.endTime, second.endTime)
        next.to = second.to
        if next.purpose == nil { next.purpose = second.purpose }
        next.reason = joined(first.reason, second.reason)
        next.partner = joined(first.partner, second.partner)
        next.detour = joined(first.detour, second.detour)
        let notes = [first.note.trimmed, second.note.trimmed].filter { !$0.isEmpty }
        next.note = notes.joined(separator: " · ")
        if let end = second.odoEnd {
            next.odoEnd = end
            next.cutEnd = second.cutEnd
            if second.endIsEstimated { next.markEstimated(end) }
        } else if first.odoStart != nil, let end = first.odoEnd {
            let sum: Double = max(end, min((end + second.distance).rounded(), limit ?? .infinity))
            next.odoEnd = sum
            next.markEstimated(sum)
        } else {
            next.odoEnd = nil
        }
        let measured: Double = (first.gpsKm ?? first.routeKm ?? first.distance) + (second.gpsKm ?? second.routeKm ?? second.distance)
        if first.gpsKm != nil || second.gpsKm != nil {
            next.gpsKm = measured
            next.routeKm = nil
        } else if measured > 0 && (first.routeKm != nil || second.routeKm != nil || next.odoStart == nil) {
            next.routeKm = measured
        }
        // Teile einer aufgeteilten Fahrt tragen denselben Vermerk: nicht doppelt zählen.
        let sameNote: Bool = first.endTime == second.startTime && first.bridgedKm == second.bridgedKm
        let bridged: Double = sameNote ? (first.bridgedKm ?? 0) : (first.bridgedKm ?? 0) + (second.bridgedKm ?? 0)
        next.bridgedKm = bridged > 0 ? bridged : nil
        // Was vor der zweiten Fahrt vermutlich fehlt, liegt jetzt mitten in der Fahrt.
        let same: Bool = first.endTime == second.startTime && first.skippedKm == second.skippedKm
        let skipped: Double = (first.skippedKm ?? 0) + (same ? 0 : second.skippedKm ?? 0) + (second.unseenKm ?? 0)
        next.skippedKm = skipped > 0 ? skipped : nil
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
    /// Auch der Beginn ist gerechnet: Davor liegen Fahrten ohne Tachostand, oder der Stand davor war schon gerechnet.
    var startIsCalculated = false
    /// Um so viel ist das Ende gekürzt, wenn der Tacho deutlich weniger zulässt als gemessen.
    var cutKm: Double?
}

/// Tachostand vor einer Fahrt und ob ihn jemand abgelesen hat.
struct KnownStand: Equatable, Sendable {
    var value: Double
    var isCalculated: Bool
}

/// Warnung unter der Statuszeile: fehlendes Recht oder Stromsparen.
enum AutoWarning: Equatable, Sendable {
    case denied, whileUsing, lowPower

    var textKey: String {
        switch self {
        case .denied: return "auto.status.denied"
        case .whileUsing: return "auto.status.whenInUse"
        case .lowPower: return "auto.warn.power"
        }
    }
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
    private struct Mark {
        var time: Double
        var value: Double
        var isCalculated = false
        /// Beginn oder Ende einer Fahrt; keins von beiden: abgelesen und eingetragen.
        var isStart = false
        var isEnd = false
    }

    /// Alle Stände eines Fahrzeugs außer denen der Fahrt `id`.
    private static func allMarks(_ trips: [Trip], readings: [OdometerReading], vehicleID: String, without id: UUID? = nil) -> [Mark] {
        let read: [Mark] = readings.filter { $0.vehicleID == vehicleID && !($0.deleted ?? false) }.map { Mark(time: $0.time, value: $0.value) }
        var result: [Mark] = read
        for trip in trips where !trip.deleted && trip.vehicleID == vehicleID && trip.id != id {
            let calculated: [Double] = calculatedStands(of: trip, readings: readings, trips: trips)
            if let a = trip.odoStart { result.append(Mark(time: trip.startTime, value: a, isCalculated: calculated.contains(a), isStart: true)) }
            if let b = trip.odoEnd { result.append(Mark(time: trip.endTime, value: b, isCalculated: calculated.contains(b), isEnd: true)) }
        }
        return result
    }

    /// Abgelesene Stände, die um höchstens den Messfehler unter dem liegen, was seit dem Ablesen davor gerechnet wurde. Der
    /// abgelesene Stand gilt, die gerechneten davor zählen nicht mehr als bekannt.
    private static func resets(_ marks: [Mark]) -> [Mark] {
        guard marks.contains(where: \.isCalculated) else { return [] }
        var result: [Mark] = []
        var base: Double?
        var top: Double?
        for mark in marks.sorted(by: { ($0.time, $0.isCalculated ? 0 : 1) < ($1.time, $1.isCalculated ? 0 : 1) }) {
            if mark.isCalculated {
                top = max(top ?? mark.value, mark.value)
                base = base ?? mark.value
                continue
            }
            if !mark.isEnd, let high = top, let low = base, high > mark.value, mark.value >= low, high - mark.value <= tolerance(high - low) {
                result.append(mark)
            }
            base = mark.value
            top = nil
        }
        return result
    }

    /// Dasselbe ohne gerechnete Stände, die ein späteres Ablesen (bis `time`) überholt hat.
    private static func marks(_ trips: [Trip], readings: [OdometerReading], vehicleID: String, without id: UUID? = nil,
                              until time: Double = .infinity) -> [Mark] {
        let all: [Mark] = allMarks(trips, readings: readings, vehicleID: vehicleID, without: id)
        let resets: [Mark] = Self.resets(all).filter { $0.time <= time }
        guard !resets.isEmpty else { return all }
        return all.filter { mark in !mark.isCalculated || !resets.contains { $0.time >= mark.time && $0.value < mark.value } }
    }

    /// Bruchteile eines Kilometers, die beim Runden der gerechneten Stände bis `value` weggefallen sind. Ohne sie würde die Lücke
    /// mit jeder Fahrt um bis zu einen halben Kilometer wachsen oder schrumpfen.
    private static func roundingRest(_ value: Double, trips: [Trip], readings: [OdometerReading], vehicleID: String) -> Double {
        var ends: [Double: Trip] = [:]
        for trip in trips where !trip.deleted && trip.vehicleID == vehicleID && trip.endIsEstimated && trip.odoStart != trip.odoEnd {
            if let end = trip.odoEnd, ends[end] == nil { ends[end] = trip }
        }
        var stand: Double = value
        var rest: Double = 0
        while let trip = ends[stand], calculatedStands(of: trip, readings: readings, trips: trips).contains(stand) {
            guard let a = trip.odoStart, a < stand, let km = trip.gpsKm ?? trip.routeKm, abs(km - (stand - a)) <= gapTolerance else { break }
            rest += km - (stand - a)
            stand = a
        }
        return min(0.5, max(-0.5, rest))
    }

    /// Tachostand vor Beginn dieser Fahrt: letzter bekannter Stand (Ende einer früheren Fahrt oder abgelesen) und dazu die Kilometer
    /// der Fahrten ohne Tachostand, die seither im Buch stehen. Dann ist er gerechnet.
    static func startStand(for trip: Trip, trips: [Trip], readings: [OdometerReading]) -> KnownStand? {
        exactStart(for: trip, trips: trips, readings: readings)?.stand
    }

    /// Dazu derselbe Stand vor dem Runden.
    private static func exactStart(for trip: Trip, trips: [Trip], readings: [OdometerReading]) -> (stand: KnownStand, exact: Double)? {
        let limit: Double = trip.startTime + 60
        let all: [Mark] = marks(trips, readings: readings, vehicleID: trip.vehicleID, without: trip.id, until: limit)
        guard let base = all.filter({ $0.isStart ? $0.time < trip.startTime : $0.time <= limit })
            .max(by: { ($0.value, $0.time) < ($1.value, $1.time) }) else { return nil }
        let between: Double = trips.filter {
            !$0.deleted && $0.id != trip.id && $0.vehicleID == trip.vehicleID && ($0.odoStart == nil || $0.odoEnd == nil)
                && $0.endTime <= limit && ($0.startTime + $0.endTime) / 2 >= base.time
        }.reduce(0) { $0 + $1.distance }
        var exact: Double = base.value
        if base.isCalculated { exact += roundingRest(base.value, trips: trips, readings: readings, vehicleID: trip.vehicleID) }
        guard between > 0 else { return (KnownStand(value: base.value, isCalculated: base.isCalculated), exact) }
        exact += between
        if let end = ceiling(after: trip, from: base.value, reaching: exact, trips: trips, readings: readings) { exact = end }
        let value: Double = max(base.value, exact.rounded())
        return (KnownStand(value: value, isCalculated: base.isCalculated || value != base.value), exact)
    }

    /// Nächster bekannter Stand nach dieser Fahrt, der nicht unter `value` liegt.
    static func nextStand(after trip: Trip, from value: Double, trips: [Trip], readings: [OdometerReading]) -> Double? {
        let from: Double = max(trip.endTime - 60, trip.startTime + 61)
        return allMarks(trips, readings: readings, vehicleID: trip.vehicleID, without: trip.id)
            .filter { $0.time >= from && $0.value >= value }.map(\.value).min()
    }

    /// Nächster bekannter Stand, wenn ein gerechneter Stand `exact` nicht mehr vor ihn passt. Über einen abgelesenen darf er um den
    /// Messfehler seit dem letzten Ablesen hinausgehen; der Unterschied bleibt dann als solcher sichtbar.
    private static func ceiling(after trip: Trip, from value: Double, reaching exact: Double, trips: [Trip],
                                readings: [OdometerReading]) -> Double? {
        let time: Double = max(trip.endTime - 60, trip.startTime + 61)
        let all: [Mark] = allMarks(trips, readings: readings, vehicleID: trip.vehicleID, without: trip.id)
        let later: [Mark] = all.filter { $0.time >= time && $0.value >= value }
        guard let next = later.map(\.value).min(), exact > next else { return nil }
        if let calculated = later.filter(\.isCalculated).map(\.value).min(), exact > calculated { return next }
        let last: Double = all.filter { !$0.isCalculated && $0.time < time && $0.value <= value }.max { $0.time < $1.time }?.value ?? value
        // Gespeichert wird der gerundete Stand, also zählt der.
        return exact.rounded() - next > tolerance(exact.rounded() - last) ? next : nil
    }

    /// Nur der Stand aus `startStand`.
    static func odoBefore(_ trip: Trip, trips: [Trip], readings: [OdometerReading]) -> Double? {
        startStand(for: trip, trips: trips, readings: readings)?.value
    }

    /// Fahrt, deren Stände in einer Lücke als Nächstes fehlen: die älteste. So schließt jeder Vorschlag an den davor an.
    static func nextToComplete(_ gap: OdometerGap, trips: [Trip]) -> Trip? {
        trips.filter { !$0.deleted && gap.tripIDs.contains($0.id) }.min(by: Trip.inOrder)
    }

    /// Fahrt nach einem Fahrzeugwechsel: Kam der Startstand aus dem Buch des alten Fahrzeugs oder war er gerechnet, gilt jetzt der des
    /// neuen; ein gerechneter Endstand rechnet mit. Selbst abgelesene Stände bleiben.
    static func movedVehicle(_ trip: Trip, from old: String, trips: [Trip], readings: [OdometerReading]) -> Trip {
        var before = trip
        before.vehicleID = old
        guard old != trip.vehicleID, let start = trip.odoStart else { return trip }
        let isCopied: Bool = start == odoBefore(before, trips: trips, readings: readings)
        guard isCopied || trip.hasEstimatedOdo else { return trip }
        // Was danach im neuen Fahrzeug gerechnet ist, rückt beim Speichern nach (`recalculated`) und begrenzt hier nichts.
        let later: Set<UUID> = Set(movable(trips.filter { $0.id != trip.id }, readings: readings, vehicleID: trip.vehicleID,
                                           from: trip.startTime, inserted: trip.id).map(\.id))
        let others: [Trip] = trips.map { later.contains($0.id) ? withoutCalculated($0, keepsStart: false) : $0 }
        return refilled(withoutCalculated(trip, keepsStart: !isCopied), km: calculatedKm(trip), trips: others, readings: readings)
    }

    /// Kilometer einer Fahrt, die beim Neurechnen erhalten bleiben. War das Ende gekürzt, wieder die gemessenen.
    private static func calculatedKm(_ trip: Trip) -> Double {
        trip.endIsCutEstimate ? trip.gpsKm ?? trip.routeKm ?? trip.distance : trip.distance
    }

    /// Nimmt die gerechneten Stände zurück. `keepsStart`: ein Beginn ohne Vermerk bleibt.
    private static func withoutCalculated(_ trip: Trip, keepsStart: Bool) -> Trip {
        var next = trip
        if trip.startIsEstimated || !keepsStart { next.odoStart = nil }
        if trip.endIsEstimated {
            next.odoEnd = nil
            next.cutEnd = nil
        }
        next.odoEstimates = nil
        return next
    }

    /// Rechnet fehlende Stände neu, mit den Kilometern, die die Fahrt vorher hatte. Ist kein Stand bekannt oder kein Platz, bleiben sie offen.
    private static func refilled(_ trip: Trip, km: Double, trips: [Trip], readings: [OdometerReading]) -> Trip {
        var next = trip
        guard trip.odoEnd == nil else {
            guard trip.odoStart == nil, let known = startStand(for: trip, trips: trips, readings: readings) else { return trip }
            next.odoStart = known.value
            if known.isCalculated { next.markEstimated(known.value) }
            return next
        }
        guard km > 0 else { return trip }
        var probe = trip
        probe.gpsKm = km
        guard var proposal = odoProposal(for: probe, trips: trips, readings: readings) else {
            // Ohne Stände darf die Strecke nicht verloren gehen.
            if trip.gpsKm == nil && trip.routeKm == nil { next.routeKm = km }
            return next
        }
        if proposal.cutKm == nil { proposal.end = (proposal.start + km).rounded() }
        return taking(proposal, for: next)
    }

    /// Fahrten ab `time`, deren gerechnete Stände an der Kette davor hängen: bis zum nächsten abgelesenen Stand.
    /// `inserted`: Fahrt, die neu in dieses Fahrzeug kam. Danach rückt auch eine Fahrt nach, deren Beginn nur vom Stand davor stammt.
    private static func movable(_ trips: [Trip], readings: [OdometerReading], vehicleID: String, from time: Double,
                                inserted: UUID?) -> [Trip] {
        let read: Double = readings.filter { $0.vehicleID == vehicleID && !($0.deleted ?? false) && $0.time > time }.map(\.time).min() ?? .infinity
        let before: [Trip] = trips.filter { $0.id != inserted }
        var result: [Trip] = []
        for trip in before.filter({ !$0.deleted && $0.vehicleID == vehicleID && $0.startTime >= time && $0.startTime < read })
            .sorted(by: Trip.inOrder) {
            let calculated: [Double] = calculatedStands(of: trip, readings: readings, trips: trips)
            let endIsRead: Bool = trip.odoEnd.map { !calculated.contains($0) && !trip.endIsCutEstimate } ?? false
            if let start = trip.odoStart {
                let follows: Bool = inserted != nil && !(trip.confirmedStands ?? []).contains(start) && !endIsRead && trip.odoEnd != nil && result.isEmpty
                    && start == odoBefore(trip, trips: before, readings: readings)
                guard calculated.contains(start) || follows else { break }
                result.append(trip)
            }
            if endIsRead { break }
        }
        return result
    }

    /// Nach dem Umbuchen oder Löschen einer Fahrt: die Fahrten danach, deren gerechnete Stände sich ändern. Abgelesene bleiben.
    static func recalculated(_ trips: [Trip], readings: [OdometerReading], vehicleID: String, from time: Double,
                             inserted: UUID? = nil) -> [Trip] {
        let affected: [Trip] = movable(trips, readings: readings, vehicleID: vehicleID, from: time, inserted: inserted)
        guard !affected.isEmpty else { return [] }
        let ends: Set<UUID> = Set(affected.filter { trip in
            !trip.endIsCutEstimate && trip.odoEnd.map { !calculatedStands(of: trip, readings: readings, trips: trips).contains($0) } ?? false
        }.map(\.id))
        let ids = Set(affected.map(\.id))
        var work: [Trip] = trips.map { ids.contains($0.id) && !ends.contains($0.id) ? withoutCalculated($0, keepsStart: false) : $0 }
        var result: [Trip] = []
        for old in affected {
            guard let index = work.firstIndex(where: { $0.id == old.id }) else { continue }
            var next: Trip
            if ends.contains(old.id) {
                // Das Ende ist abgelesen: Der Beginn weicht nur, wenn die Fahrten davor den Platz brauchen.
                next = old
                if let start = old.odoStart, let end = old.odoEnd, let known = startStand(for: old, trips: work, readings: readings),
                   known.value > start {
                    next.clearEstimate(start)
                    next.odoStart = min(known.value, end)
                    if known.value < end { next.markEstimated(known.value) }
                }
            } else {
                next = refilled(work[index], km: calculatedKm(old), trips: work, readings: readings)
            }
            work[index] = next
            if next.odoStart != old.odoStart || next.odoEnd != old.odoEnd || next.cutEnd != old.cutEnd { result.append(next) }
        }
        return result
    }

    /// „Tachostand Ende vorschlagen = Anfang + GPS-km“: nur wenn das Ende fehlt, km laut Standort/Route da sind
    /// und ein Anfang bekannt ist (eingetragen oder aus den Fahrten davor). Ende auf ganze km gerundet und nie über dem nächsten
    /// bekannten Stand.
    static func odoProposal(for trip: Trip, trips: [Trip], readings: [OdometerReading]) -> OdoProposal? {
        guard trip.odoEnd == nil, let km = trip.gpsKm ?? trip.routeKm, km > 0 else { return nil }
        let start: Double
        var exact: Double
        var isCalculated = false
        if let own = trip.odoStart {
            start = own
            isCalculated = calculatedStands(of: trip, readings: readings, trips: trips).contains(own)
            exact = own + (isCalculated ? roundingRest(own, trips: trips, readings: readings, vehicleID: trip.vehicleID) : 0)
        } else {
            guard let known = exactStart(for: trip, trips: trips, readings: readings) else { return nil }
            start = known.stand.value
            isCalculated = known.stand.isCalculated
            exact = known.exact
        }
        exact += km
        var cut: Double?
        if let next = ceiling(after: trip, from: start, reaching: exact, trips: trips, readings: readings) {
            // Kein Platz mehr bis zum nächsten Stand: Einer der Stände stimmt nicht, dafür gibt es keinen Vorschlag.
            guard next > start || km < gapTolerance else { return nil }
            if exact - next > tolerance(km) { cut = exact - next }
            exact = next
        }
        return OdoProposal(start: start, end: max(start, exact.rounded()), km: km, startIsCalculated: isCalculated, cutKm: cut)
    }

    /// „Übernehmen“: setzt die vorgeschlagenen Stände. Was niemand abgelesen hat, trägt den Vermerk „gerechnet“, auch der Beginn.
    static func taking(_ proposal: OdoProposal, for trip: Trip) -> Trip {
        var next = trip
        if next.odoStart == nil {
            next.odoStart = proposal.start
            if proposal.startIsCalculated { next.markEstimated(proposal.start) }
        }
        next.odoEnd = proposal.end
        next.cutEnd = proposal.cutKm == nil ? nil : proposal.end
        if proposal.end != proposal.start || proposal.startIsCalculated { next.markEstimated(proposal.end) }
        return next
    }

    /// Ende der zuletzt automatisch erkannten Fahrt.
    static func lastAutomatic(_ trips: [Trip]) -> Double? {
        trips.filter { !$0.deleted && $0.origin == .automatic }.map(\.endTime).max()
    }

    /// Was die eingeschaltete Erkennung stört; `nil` = nichts, oder sie ist gar nicht gewollt.
    static func autoWarning(enabled: Bool, hasAccess: Bool, permission: AutoTracker.Permission, lowPower: Bool) -> AutoWarning? {
        guard enabled, hasAccess else { return nil }
        switch permission {
        case .denied: return .denied
        case .whenInUse: return .whileUsing
        case .always: return lowPower ? .lowPower : nil
        case .notAsked: return nil
        }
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
                                 calendar: Calendar = TextLanguage.calendar) -> [Date] {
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
    static func reportReminderDates(now: Date, count: Int = 3, calendar: Calendar = TextLanguage.calendar) -> [Date] {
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
    static func reportMonthName(for date: Date, calendar: Calendar = TextLanguage.calendar) -> String {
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
