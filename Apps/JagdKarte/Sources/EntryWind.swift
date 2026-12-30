import Foundation
import PhotoCore

/// Der Wind im Formular eines Abschusses (Nachprüfung 27.12., O2). Ein Wert von eben steht gleich da, ein älterer nur als Angebot mit Uhrzeit;
/// man kann ihn immer selbst wählen oder weglassen, auch beim späteren Bearbeiten.
struct EntryWind: Equatable {
    /// Beim Bearbeiten gilt nur, was gespeichert ist oder gewählt wird, nie von selbst der Wind von jetzt.
    var isNew = true
    private(set) var picked: WindDir?
    private(set) var strength: Int?
    /// Uhrzeit eines übernommenen Angebots.
    private(set) var time: Date?
    /// Ausdrücklich ohne Angabe: Dann kommt weder ein Wert von selbst noch ein Angebot.
    private(set) var isWithout = false

    init() {}

    /// Ein gespeicherter Abschuss.
    init(saved: WindDir?) {
        isNew = false
        picked = saved
    }

    /// Was im Eintrag steht. `current`: der Wind zu seiner Uhrzeit (`WindStore.entryWind`).
    func direction(_ current: WindSlot?) -> WindDir? { picked ?? automatic(current)?.direction }

    /// Der Wert, der von selbst dasteht, solange niemand gewählt hat.
    func automatic(_ current: WindSlot?) -> WindSlot? { isNew && picked == nil && !isWithout ? current : nil }

    mutating func pick(_ wind: WindDir?) {
        picked = wind
        strength = nil
        time = nil
        isWithout = wind == nil
    }

    mutating func take(_ offer: WindOffer) {
        picked = offer.direction
        strength = offer.strength
        time = offer.time
        isWithout = false
    }

    /// Der Abschuss bekommt eine andere Zeit: Ein übernommener Wind bleibt nur, solange er noch passt.
    mutating func moved(to date: Date) {
        guard let time, !WindOffer.fits(time, date) else { return }
        picked = nil
        strength = nil
        self.time = nil
    }

    /// Woher der Wind im Eintrag stammt: „Stand 18:00“, von einem anderen Tag als der Abschuss „Stand 20. Dez., 22:00“, oder „Vorhersage“.
    func source(_ current: WindSlot?, at date: Date, calendar: Calendar = TextLanguage.calendar) -> String? {
        let slot = automatic(current)
        if slot?.forecastHour != nil { return T("seat.wind.forecast") }
        return (time ?? slot?.old).map { SeatText.loaded("wind.asOf", $0, now: date, calendar: calendar) }
    }
}

/// „Wind SW 3 Bft von 18:00 übernehmen?“, von einem anderen Tag als der Abschuss „… vom 20. Dez., 22:00 übernehmen?“
struct WindOffer: Equatable {
    var direction: WindDir
    var strength: Int?
    var time: Date

    /// Höchstens 6 Stunden daneben, davor oder danach.
    static func fits(_ time: Date, _ shot: Date) -> Bool { abs(shot.timeIntervalSince(time)) <= WindStore.offerMaxAge }

    func text(for shot: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        let wind = SeatText.wind(direction, strength)
        guard !calendar.isDate(time, inSameDayAs: shot) else { return T("form.wind.offer", wind, time.clock) }
        return T("form.wind.offer.day", wind, time.shortDay + ", " + time.clock)
    }
}
