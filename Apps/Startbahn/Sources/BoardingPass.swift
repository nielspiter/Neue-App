import Foundation

/// Liest den Strichcode einer Bordkarte (IATA „Bar Coded Boarding Pass“, Resolution 792, Format „M“).
/// Läuft nur auf dem Gerät. Der Name des Fluggasts wird gelesen, aber nie gespeichert oder angezeigt (SOLL.md: Datensparsamkeit).
/// Pflichtfelder Abschnitt 1 (60 Zeichen): Format „M“ · Zahl der Teilstrecken · Name (20) · E-Ticket (1) ·
/// je Teilstrecke: Buchungscode (7) · von (3) · nach (3) · Airline (3) · Flugnummer (5) · Tag im Jahr (3) · Klasse (1) ·
/// Sitz (4) · Check-in-Nummer (5) · Status (1) · Länge des Zusatzteils (2, hexadezimal) · Zusatzteil.
struct BoardingPass: Equatable, Sendable {
    struct Leg: Equatable, Sendable {
        /// Normalisiert, z. B. „LH400“.
        var number: String
        var origin: String
        var destination: String
        /// Tag im Jahr (1–366), wie auf der Bordkarte.
        var dayOfYear: Int
        var seat: String
        var bookingCode: String
        var cabin: String
    }

    var legs: [Leg]

    enum ParseError: Error, Equatable { case notBCBP, tooShort, badField(String) }

    static func parse(_ raw: String) throws -> BoardingPass {
        let chars = Array(raw)
        guard chars.count >= 2, chars[0] == "M", let legCount = Int(String(chars[1])), (1...4).contains(legCount) else {
            throw ParseError.notBCBP
        }
        var pos = 23   // nach Format, Teilstrecken, Name (20), E-Ticket
        guard chars.count >= pos + 37 else { throw ParseError.tooShort }

        func take(_ n: Int) throws -> String {
            guard pos + n <= chars.count else { throw ParseError.tooShort }
            defer { pos += n }
            return String(chars[pos..<pos + n])
        }
        func trimmed(_ s: String) -> String { s.trimmingCharacters(in: .whitespaces) }

        var legs: [Leg] = []
        for _ in 0..<legCount {
            let pnr = trimmed(try take(7))
            let from = trimmed(try take(3)).uppercased()
            let to = trimmed(try take(3)).uppercased()
            let carrier = trimmed(try take(3)).uppercased()
            let flightRaw = trimmed(try take(5))
            let dayRaw = trimmed(try take(3))
            let cabin = trimmed(try take(1))
            let seatRaw = trimmed(try take(4))
            _ = try take(5)   // Check-in-Nummer
            _ = try take(1)   // Status
            let sizeRaw = try take(2)
            guard let size = Int(sizeRaw, radix: 16) else { throw ParseError.badField("size") }
            _ = try take(size)   // Zusatzteil (Version, Vielflieger …) wird nicht gebraucht

            guard from.count == 3, to.count == 3, from.allSatisfy(\.isLetter), to.allSatisfy(\.isLetter) else {
                throw ParseError.badField("airport")
            }
            guard let day = Int(dayRaw), (1...366).contains(day) else { throw ParseError.badField("date") }
            let number = FlightNumber.normalize(carrier + flightRaw)
            guard !number.isEmpty else { throw ParseError.badField("flight") }
            legs.append(Leg(number: number, origin: from, destination: to, dayOfYear: day,
                            seat: seat(seatRaw), bookingCode: pnr, cabin: cabin))
        }
        return BoardingPass(legs: legs)
    }

    /// „012A“ → „12A“, „INF“/leer bleibt leer.
    static func seat(_ raw: String) -> String {
        let s = raw.uppercased()
        guard let letter = s.last, letter.isLetter else { return "" }
        let digits = String(s.dropLast().drop(while: { $0 == "0" }))
        guard !digits.isEmpty, digits.allSatisfy(\.isNumber) else { return "" }
        return digits + String(letter)
    }

    /// Die Bordkarte nennt nur den Tag im Jahr. Gewählt wird das Datum, das dem heutigen Tag am nächsten liegt
    /// (Bordkarten gelten wenige Tage vor bis kurz nach dem Flug; Logbuch-Nachträge liegen in der Vergangenheit).
    static func date(dayOfYear: Int, near now: Date = .now, calendar: Calendar = .current) -> Date? {
        let year = calendar.component(.year, from: now)
        let candidates: [Date] = [year - 1, year, year + 1].compactMap { y in
            guard let jan1 = calendar.date(from: DateComponents(year: y, month: 1, day: 1)),
                  let d = calendar.date(byAdding: .day, value: dayOfYear - 1, to: jan1),
                  calendar.component(.year, from: d) == y else { return nil }
            return d
        }
        let today = calendar.startOfDay(for: now)
        return candidates.min { abs($0.timeIntervalSince(today)) < abs($1.timeIntervalSince(today)) }
    }
}
