import Foundation
import PhotoCore

/// Eine Person im Haushalt, für die geprüft wird (ich, Kind, Partner).
struct Person: Identifiable, Equatable {
    static let meID = "me"

    let id: String
    var name: String
    var profile: AllergyProfile

    var isMe: Bool { id == Person.meID }
}

/// Weitere Person, gespeichert nur auf dem iPhone.
struct ExtraPerson: Codable, Equatable, Identifiable {
    var id: String
    var name: String
    var profile: AllergyProfile
}

/// Alle Personen: "Ich" aus dem Fragebogen plus bis zu fünf weitere. Jede Prüfung wird für alle ausgewertet,
/// angezeigt wird die gerade gewählte Person.
enum Household {
    static let extrasKey = "spurenfrei.people"
    static let activeKey = "spurenfrei.activePerson"
    static let maxExtras = 5

    static func extras(from data: Data) -> [ExtraPerson] {
        (try? JSONDecoder().decode([ExtraPerson].self, from: data)) ?? []
    }

    static func encode(_ extras: [ExtraPerson]) -> Data {
        (try? JSONEncoder().encode(Array(extras.prefix(maxExtras)))) ?? Data()
    }

    static func people(answersData: Data, extrasData: Data) -> [Person] {
        [Person(id: Person.meID, name: T("person.me"), profile: AllergyProfile(storedData: answersData))]
            + extras(from: extrasData).map { Person(id: $0.id, name: $0.name, profile: $0.profile) }
    }

    /// Die gewählte Person, sonst "Ich".
    static func active(_ people: [Person], id: String) -> Person {
        people.first { $0.id == id } ?? people[0]
    }

    // MARK: Lesen und Schreiben (UserDefaults, nur auf dem Gerät)

    static func loadPeople() -> [Person] {
        let defaults = UserDefaults.standard
        return people(answersData: defaults.data(forKey: AllergyProfile.storageKey) ?? Data(),
                      extrasData: defaults.data(forKey: extrasKey) ?? Data())
    }

    static func saveExtras(_ extras: [ExtraPerson]) {
        UserDefaults.standard.set(encode(extras), forKey: extrasKey)
    }
}
