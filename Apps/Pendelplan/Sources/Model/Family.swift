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
    /// Tag, an dem Schuh- oder Kleidergröße zuletzt geändert wurde. Optional, damit ältere Daten lesbar bleiben.
    var sizesMeasured: CivilDay?
    /// Änderungsspur: was sich wann geändert hat (neueste zuerst). Optional, damit ältere Daten lesbar bleiben.
    var changes: [ChildChange]?

    init(id: UUID = UUID(), name: String, birthday: CivilDay? = nil) {
        self.id = id
        self.name = name
        self.birthday = birthday
    }

    /// Zahl am Anfang einer Größenangabe („110“, „28,5“, „110/116“ → 110), sonst nil.
    static func sizeNumber(_ text: String) -> Double? {
        let head = text.trimmingCharacters(in: .whitespaces).prefix { $0.isNumber || $0 == "," || $0 == "." }
        guard !head.isEmpty else { return nil }
        return Double(head.replacingOccurrences(of: ",", with: "."))
    }

    /// Alter in ganzen Jahren an einem Tag.
    func age(on day: CivilDay) -> Int? {
        guard let birthday else { return nil }
        var years = day.year - birthday.year
        if (day.month, day.day) < (birthday.month, birthday.day) { years -= 1 }
        return max(0, years)
    }
}

/// Eine Änderung an den Kinder-Infos: Feld, alter und neuer Wert. Bleibt auf diesem iPhone.
struct ChildChange: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var date: Date
    /// Feld: name, allergies, medications, school, shoes, clothing, notes, doctors, contacts.
    var field: String
    var old: String
    var new: String

    /// Schlüssel des Feldnamens in Localizable.strings.
    var labelKey: String {
        switch field {
        case "name": return "child.name"
        case "allergies": return "child.allergies"
        case "medications": return "child.medications"
        case "school": return "child.school"
        case "shoes": return "child.shoes"
        case "clothing": return "child.clothing"
        case "doctors": return "child.doctors"
        case "contacts": return "child.contacts"
        default: return "child.notes"
        }
    }
}

extension Child {
    /// Änderungsspur, neueste zuerst.
    var history: [ChildChange] { (changes ?? []).sorted { $0.date > $1.date } }

    private static func contactText(_ list: [CareContact]) -> String {
        list.filter { !$0.name.isEmpty || !$0.phone.isEmpty }
            .map { [$0.name, $0.phone].filter { !$0.isEmpty }.joined(separator: " ") }
            .joined(separator: ", ")
    }

    /// Was sich zwischen zwei Ständen geändert hat (nur Felder, die beide Zuhause brauchen).
    static func changes(from old: Child, to new: Child, at date: Date) -> [ChildChange] {
        let fields: [(String, String, String)] = [
            ("name", old.name, new.name),
            ("allergies", old.allergies, new.allergies),
            ("medications", old.medications, new.medications),
            ("school", old.school, new.school),
            ("shoes", old.shoeSize, new.shoeSize),
            ("clothing", old.clothingSize, new.clothingSize),
            ("notes", old.notes, new.notes),
            ("doctors", contactText(old.doctors), contactText(new.doctors)),
            ("contacts", contactText(old.contacts), contactText(new.contacts))
        ]
        return fields.compactMap { entry -> ChildChange? in
            let (field, before, after) = entry
            let a = before.trimmingCharacters(in: .whitespacesAndNewlines)
            let b = after.trimmingCharacters(in: .whitespacesAndNewlines)
            guard a != b else { return nil }
            return ChildChange(date: date, field: field, old: a, new: b)
        }
    }

    /// Neuen Stand übernehmen: Änderungen in die Spur schreiben, Messdatum der Größen setzen.
    func recordingChanges(to new: Child, at date: Date, today: CivilDay) -> Child {
        var saved = new
        let found = Child.changes(from: self, to: new, at: date)
        saved.changes = Array((found + (changes ?? [])).prefix(50))
        if found.contains(where: { $0.field == "shoes" || $0.field == "clothing" }) { saved.sizesMeasured = today }
        return saved
    }
}

/// Anzeigenamen beider Elternteile („ich“, „Jana“). Als Wert statt Funktion, damit er überall hin mitgegeben werden kann.
struct ParentNames: Hashable, Sendable {
    var me: String
    var other: String

    func callAsFunction(_ role: ParentRole) -> String { role == .me ? me : other }
}
