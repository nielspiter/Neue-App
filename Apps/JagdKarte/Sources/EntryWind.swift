import Foundation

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
}

/// „Wind SW 3 Bft von 18:00 übernehmen?“
struct WindOffer: Equatable {
    var direction: WindDir
    var strength: Int?
    var time: Date

    var text: String { T("form.wind.offer", SeatText.wind(direction, strength), time.clock) }
}
