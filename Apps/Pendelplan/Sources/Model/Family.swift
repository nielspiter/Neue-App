import Foundation

/// Die zwei Elternteile aus Sicht des Nutzers: „ich“ und „der andere Elternteil“. Nie wertend.
enum ParentRole: String, Codable, CaseIterable, Sendable {
    case me
    case other

    var opposite: ParentRole { self == .me ? .other : .me }
}

/// Elternteil mit Namen. „Ich“ braucht keinen Namen; der andere Elternteil heißt so, wie der Nutzer ihn nennt.
struct Parent: Codable, Hashable, Sendable {
    var role: ParentRole
    var name: String
}

/// Ein Eintrag im Adressbuch eines Kindes (Ärztin, Kita, Notfallkontakt …).
struct CareContact: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    /// Wofür: „Kinderärztin“, „Zahnarzt“, „Oma“ …
    var role: String
    var name: String
    var phone: String

    init(id: UUID = UUID(), role: String, name: String, phone: String = "") {
        self.id = id
        self.role = role
        self.name = name
        self.phone = phone
    }
}

/// Alles, was beide Zuhause über ein Kind wissen sollten.
struct Child: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var name: String
    var birthday: CivilDay?
    var doctors: [CareContact] = []
    var allergies: String = ""
    var medications: String = ""
    /// Schule oder Kita mit Klasse/Gruppe.
    var school: String = ""
    var shoeSize: String = ""
    var clothingSize: String = ""
    var contacts: [CareContact] = []
    var notes: String = ""
    var updatedAt = Date()

    init(id: UUID = UUID(), name: String, birthday: CivilDay? = nil) {
        self.id = id
        self.name = name
        self.birthday = birthday
    }

    /// Alter in ganzen Jahren an einem Tag.
    func age(on day: CivilDay) -> Int? {
        guard let birthday else { return nil }
        var years = day.year - birthday.year
        if (day.month, day.day) < (birthday.month, birthday.day) { years -= 1 }
        return max(0, years)
    }
}

/// Anzeigenamen beider Elternteile („ich“, „Jana“). Als Wert statt Funktion, damit er überall hin mitgegeben werden kann.
struct ParentNames: Hashable, Sendable {
    var me: String
    var other: String

    func callAsFunction(_ role: ParentRole) -> String { role == .me ? me : other }
}
