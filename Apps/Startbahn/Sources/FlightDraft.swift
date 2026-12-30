import Foundation

/// Uhrzeit aus vier getippten Ziffern: „650“, „0650“, „6:50“ → 6 Uhr 50. Alles andere ist keine Zeit.
struct ClockTime: Equatable {
    var hour: Int
    var minute: Int

    init?(_ text: String) {
        let digits = text.filter(\.isNumber)
        guard (3...4).contains(digits.count), let value = Int(digits) else { return nil }
        hour = value / 100
        minute = value % 100
        guard hour < 24, minute < 60 else { return nil }
    }

    /// Anzeige beim Tippen: „0650“ → „06:50“.
    static func pretty(_ text: String) -> String {
        guard let t = ClockTime(text), text.filter(\.isNumber).count == 4 else { return String(text.filter { $0.isNumber || $0 == ":" }.prefix(5)) }
        return String(format: "%02d:%02d", t.hour, t.minute)
    }

    /// Beim Verlassen des Felds: eine ganze Uhrzeit oder nichts.
    static func settled(_ text: String) -> String {
        ClockTime(text).map { String(format: "%02d:%02d", $0.hour, $0.minute) } ?? ""
    }
}

/// Ein Flug, den der Nutzer gerade einträgt (von Hand oder aus der Bordkarte). Zeiten bleiben leer, bis er sie eintippt:
/// Die App erfindet keine. Uhrzeiten gelten in der Ortszeit des jeweiligen Flughafens, wie sie auf der Buchung stehen.
struct FlightDraft: Identifiable, Equatable, Codable {
    let id = UUID()
    var number = ""
    var from = ""
    var to = ""
    /// Abflugtag (nur Jahr, Monat, Tag zählen).
    var day = Date()
    var depText = ""
    var arrText = ""
    var seat = ""
    var bookingCode = ""
    /// Reisetag, alles freiwillig: Uhrzeiten am Abflugort.
    var leaveText = ""
    var boardingText = ""
    var gate = ""
    var terminal = ""
    /// Aus der Bordkarte gelesen (dann stehen Nummer, Strecke, Tag und Sitz schon fest).
    var fromPass = false
    /// Nach einem Abbruch der App zurückgeholt (`HeldEntry`).
    var isRestored = false

    /// Ohne `id`: Sie gilt nur, solange das Blatt offen ist.
    private enum CodingKeys: String, CodingKey {
        case number, from, to, day, depText, arrText, seat, bookingCode, leaveText, boardingText, gate, terminal, fromPass, isRestored
    }

    init(number: String = "", day: Date = Date()) {
        self.number = number
        self.day = day
    }

    init(leg: BoardingPass.Leg, near now: Date = .now, calendar: Calendar = .app) {
        number = FlightNumber.display(leg.number)
        from = leg.origin
        to = leg.destination
        day = BoardingPass.date(dayOfYear: leg.dayOfYear, near: now, calendar: calendar) ?? now
        seat = leg.seat
        bookingCode = leg.bookingCode
        fromPass = true
    }

    /// Bestehenden Flug zum Ändern öffnen.
    init(flight: Flight, calendar: Calendar = .app) {
        number = flight.displayNumber
        from = flight.origin
        to = flight.destination
        let tz = flight.originAirport?.timeZone
        depText = flight.scheduledDeparture.clock(in: tz)
        arrText = flight.scheduledArrival.clock(in: flight.destinationAirport?.timeZone)
        var local = Calendar(identifier: .gregorian)
        local.timeZone = tz ?? calendar.timeZone
        let c = local.dateComponents([.year, .month, .day], from: flight.scheduledDeparture)
        day = calendar.date(from: DateComponents(year: c.year, month: c.month, day: c.day, hour: 12)) ?? flight.scheduledDeparture
        seat = flight.seat
        bookingCode = flight.bookingCode
        leaveText = flight.leaveAt?.clock(in: tz) ?? ""
        boardingText = flight.boardingAt?.clock(in: tz) ?? ""
        gate = flight.gate
        terminal = flight.terminal
    }

    /// Neuer Anschluss statt des verpassten: Nur Strecke und Tag stehen schon da. Gate, Sitz, Boarding und Nummer gehörten zum alten Flug.
    init(instead missed: Flight, after first: Flight, calendar: Calendar = .app) {
        from = missed.origin
        to = missed.destination
        var local = Calendar(identifier: .gregorian)
        local.timeZone = missed.originAirport?.timeZone ?? calendar.timeZone
        let earliest = max(missed.departure, first.arrival)
        let c = local.dateComponents([.year, .month, .day], from: earliest)
        day = calendar.date(from: DateComponents(year: c.year, month: c.month, day: c.day, hour: 12)) ?? earliest
    }

    /// Alle Teilstrecken einer Bordkarte, in Reihenfolge.
    static func queue(from pass: BoardingPass, near now: Date = .now, calendar: Calendar = .app) -> [FlightDraft] {
        pass.legs.map { FlightDraft(leg: $0, near: now, calendar: calendar) }
    }

    /// Abflug und Ankunft als Zeitpunkte. Die Ankunft ist das erste Mal nach dem Abflug, an dem die Uhr am Ziel so steht
    /// (deckt Zeitzonen und „am nächsten Tag“ ab). `nil`, solange etwas fehlt.
    func times(calendar: Calendar = .app) -> (departure: Date, arrival: Date)? {
        guard let a = Airports.find(from), let b = Airports.find(to), let dep = ClockTime(depText), let arr = ClockTime(arrText) else { return nil }
        let d = calendar.dateComponents([.year, .month, .day], from: day)
        var start = Calendar(identifier: .gregorian), end = Calendar(identifier: .gregorian)
        start.timeZone = a.timeZone
        end.timeZone = b.timeZone
        guard let departure = start.date(from: DateComponents(year: d.year, month: d.month, day: d.day, hour: dep.hour, minute: dep.minute)),
              let arrival = end.nextDate(after: departure, matching: DateComponents(hour: arr.hour, minute: arr.minute), matchingPolicy: .nextTime)
        else { return nil }
        return (departure, arrival)
    }

    /// Losfahren und Boarding: das letzte Mal vor dem Abflug, an dem die Uhr am Abflugort so steht (Losfahren auch am Vorabend).
    func moment(_ text: String, before departure: Date) -> Date? {
        guard let time = ClockTime(text), let a = Airports.find(from) else { return nil }
        var local = Calendar(identifier: .gregorian)
        local.timeZone = a.timeZone
        return local.nextDate(after: departure, matching: DateComponents(hour: time.hour, minute: time.minute, second: 0),
                              matchingPolicy: .nextTime, direction: .backward)
    }

    var isValid: Bool { !FlightNumber.normalize(number).isEmpty && from != to && times() != nil }

    /// Was zum Speichern noch fehlt, in der Reihenfolge der Zeilen.
    enum Missing: Equatable { case number, origin, departure, destination, arrival }

    var missing: [Missing] {
        var out: [Missing] = []
        if FlightNumber.normalize(number).isEmpty { out.append(.number) }
        if Airports.find(from) == nil { out.append(.origin) }
        if ClockTime(depText) == nil { out.append(.departure) }
        if Airports.find(to) == nil { out.append(.destination) }
        if ClockTime(arrText) == nil { out.append(.arrival) }
        return out
    }

    /// Warum „Speichern“ gesperrt ist: höchstens zwei Bezeichnungen, danach „…“.
    var blocked: String? {
        guard !isValid else { return nil }
        let names = missing.map { m -> String in
            switch m {
            case .number: return T("add.number")
            case .origin: return T("manual.airportAt", T("manual.from"))
            case .departure: return T("detail.departure")
            case .destination: return T("manual.airportAt", T("manual.to"))
            case .arrival: return T("detail.arrival")
            }
        }
        if names.isEmpty { return T("manual.sameAirport") }
        let list = names.count > 2 ? names.prefix(2).joined(separator: ", ") + " …" : names.formatted(.list(type: .and).locale(AppLang.locale))
        return T("manual.missing", list)
    }

    /// Fertiger Flug, als „von Hand“ gekennzeichnet.
    func flight(calendar: Calendar = .app) -> Flight? {
        guard !FlightNumber.normalize(number).isEmpty, from != to, let t = times(calendar: calendar) else { return nil }
        let f = Flight(number: number, origin: from, destination: to, scheduledDeparture: t.departure, scheduledArrival: t.arrival, source: .user)
        f.seat = seat.uppercased()
        f.bookingCode = bookingCode.uppercased()
        f.leaveAt = moment(leaveText, before: t.departure)
        f.boardingAt = moment(boardingText, before: t.departure)
        f.gate = gate.uppercased()
        f.terminal = terminal.uppercased()
        return f
    }

    /// Um so viele Reisetage ist der geplante Abflug gewandert. 0, wenn der Kalendertag am Abflugort bleibt (07:00 auf 19:00) oder er nur knapp
    /// über Mitternacht rückt (23:50 auf 00:10): Dann ist nur die Uhrzeit berichtigt.
    static func days(from old: Flight, to new: Flight) -> Int {
        func day(_ f: Flight) -> DateComponents {
            var there = Calendar(identifier: .gregorian)
            there.timeZone = f.originAirport?.timeZone ?? .current
            return there.dateComponents([.year, .month, .day], from: f.scheduledDeparture)
        }
        let gap = new.scheduledDeparture.timeIntervalSince(old.scheduledDeparture)
        return day(old) == day(new) || abs(gap) < 12 * 3600 ? 0 : Int((gap / 86_400).rounded())
    }

    /// `date` um ganze Tage verschoben; die Uhrzeit am Ort `target` bleibt.
    static func moved(_ date: Date, by days: Int, at target: TimeZone?) -> Date {
        var there = Calendar(identifier: .gregorian)
        there.timeZone = target ?? .current
        return days == 0 ? date : there.date(byAdding: .day, value: days, to: date) ?? date
    }

    /// Die eingetragene Ankunft nach der Berichtigung. Rückt der Reisetag, war entweder sie schon richtig und bleibt, oder sie hatte denselben
    /// falschen Tag und rückt mit: Es gilt, was zum neuen Plan passt (über drei Stunden davor bis unter zwölf danach). `nil`: Sie passt so oder so
    /// nicht mehr, und die App fragt neu; ebenso, wenn sie vor dem Abflug läge, wenn sich die geplante Flugzeit um zwölf Stunden ändert, oder wenn
    /// erst eine Berichtigung um mindestens drei Stunden aus einer kleinen Verspätung eine große macht. Ging der Flug ohne
    /// einen, ist es die Ankunft mit dem Ersatzflug, die zu keinem Plan passen muss: Rückt dann der Tag, fragt die App immer neu. Dasselbe gilt
    /// für eine Ankunft vor dem Abflug, wenn ein Flug davor ausfiel; `earliest` ist die früheste mögliche (`Plan.earliestArrival`).
    static func arrival(_ arrived: Date, by days: Int, old: Flight, new: Flight, earliest: Date? = nil) -> Date? {
        let hour: TimeInterval = 3600, first = earliest ?? new.scheduledDeparture
        if old.isGrounded { return days == 0 && arrived > min(first, new.scheduledDeparture.addingTimeInterval(-24 * hour)) ? arrived : nil }
        if arrived <= new.scheduledDeparture, first < new.scheduledDeparture { return days == 0 && arrived > first ? arrived : nil }
        func late(_ at: Date) -> TimeInterval { at.timeIntervalSince(new.scheduledArrival) }
        let choices = days == 0 ? [arrived] : [arrived, moved(arrived, by: days, at: new.destinationAirport?.timeZone)].filter { late($0) < 12 * hour }
        guard let at = choices.first(where: { $0 > new.scheduledDeparture && late($0) >= -3 * hour }) else { return nil }
        let before = arrived.timeIntervalSince(old.scheduledArrival)
        let plan = new.scheduledArrival.timeIntervalSince(old.scheduledArrival) - Double(days) * 24 * hour
        let duration = new.scheduledArrival.timeIntervalSince(new.scheduledDeparture) - old.scheduledArrival.timeIntervalSince(old.scheduledDeparture)
        guard abs(duration) < 12 * hour else { return nil }
        return before < 3 * hour && late(at) >= 3 * hour && abs(plan) >= 3 * hour ? nil : at
    }

    /// Ein neuer Abflug bleibt stehen, solange er noch zum geplanten passt: unter einem Tag später, und vorverlegt nur, wenn er es vorher schon war.
    static func fitsDeparture(_ date: Date, old: Flight, new: Flight) -> Bool {
        let late = date.timeIntervalSince(new.scheduledDeparture), before = old.departure.timeIntervalSince(old.scheduledDeparture)
        return late >= 0 ? late < 86_400 : before < 0 && abs(late - before) < 3 * 3600
    }

    /// Dieselbe Bordkarte noch einmal: Was hier leer ist, kommt aus dem Flug, der schon eingetragen ist.
    func completed(from known: Flight) -> FlightDraft {
        let old = FlightDraft(flight: known)
        var draft = self
        if draft.seat.isEmpty { draft.seat = old.seat }
        if draft.bookingCode.isEmpty { draft.bookingCode = old.bookingCode }
        if draft.leaveText.isEmpty { draft.leaveText = old.leaveText }
        if draft.boardingText.isEmpty { draft.boardingText = old.boardingText }
        if draft.gate.isEmpty { draft.gate = old.gate }
        if draft.terminal.isEmpty { draft.terminal = old.terminal }
        return draft
    }

    /// Änderungen in einen gespeicherten Flug übernehmen. `flights`: die übrigen Flüge, denn mit einem Ersatz für einen davor kann man vor dem
    /// Abflug angekommen sein.
    func apply(to flight: Flight, among flights: [Flight] = []) {
        guard let new = self.flight() else { return }
        new.sourceRaw = flight.sourceRaw
        new.stayed = flight.stayed
        let earliest = Plan.earliestArrival(of: new, in: flights.filter { $0.uuid != flight.uuid })
        // Andere Airline: Eine frühere Antwort zu ihrem Sitz gilt nicht mehr.
        if new.airlineCode != flight.airlineCode { flight.airlineInEU = nil }
        // Andere Nummer oder Strecke, anderer Flug: Wer ihn durchführt, ist wieder offen.
        if [new.number, new.origin, new.destination] != [flight.number, flight.origin, flight.destination] { flight.carrier = nil }
        // Anderer Reisetag: Der neue Abflug zieht um ebenso viele Tage mit, die Ankunft nur, wenn auch ihr Tag falsch war (siehe `arrival`).
        // Eine nur berichtigte Uhrzeit verschiebt sie nicht: Wann jemand ankam, ändert sich dadurch nicht.
        let days = Self.days(from: flight, to: new)
        flight.actualArrival = flight.actualArrival.flatMap { Self.arrival($0, by: days, old: flight, new: new, earliest: earliest) }
        let newDeparture = flight.estimatedDeparture.map { Self.moved($0, by: days, at: new.originAirport?.timeZone) }
            .flatMap { Self.fitsDeparture($0, old: flight, new: new) ? $0 : nil }
        flight.number = new.number
        flight.origin = new.origin
        flight.destination = new.destination
        flight.scheduledDeparture = new.scheduledDeparture
        flight.scheduledArrival = new.scheduledArrival
        flight.setNewDeparture(newDeparture)
        flight.seat = new.seat
        flight.bookingCode = new.bookingCode
        // Losfahren und Boarding gehören zum Abflug, der wirklich gilt.
        flight.leaveAt = moment(leaveText, before: flight.departure)
        flight.boardingAt = moment(boardingText, before: flight.departure)
        flight.gate = new.gate
        flight.terminal = new.terminal
        flight.updatedAt = .now
    }
}
