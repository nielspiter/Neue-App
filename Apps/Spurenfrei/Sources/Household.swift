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

    /// Lauf 18 (G10): Ein Eintrag, der sich nicht lesen lässt (z. B. unbekannte Allergen-Kennung aus einer neueren
    /// Fassung), wird einzeln übersprungen. Vorher fiel die ganze Liste weg und das nächste Speichern löschte alle.
    private struct LenientExtra: Decodable {
        let person: ExtraPerson?
        init(from decoder: Decoder) throws {
            person = try? ExtraPerson(from: decoder)
        }
    }

    static func extras(from data: Data) -> [ExtraPerson] {
        guard let list = try? JSONDecoder().decode([LenientExtra].self, from: data) else { return [] }
        return list.compactMap { $0.person }
    }

    /// Lauf 18 (G10): Rohdaten der Einträge, die sich nicht lesen lassen. Sie bleiben beim Speichern erhalten.
    static func unreadable(in data: Data) -> [Any] {
        guard !data.isEmpty, let raw = (try? JSONSerialization.jsonObject(with: data)) as? [Any] else { return [] }
        return raw.filter { item in
            guard let itemData = try? JSONSerialization.data(withJSONObject: item, options: [.fragmentsAllowed]) else {
                return true
            }
            return (try? JSONDecoder().decode(ExtraPerson.self, from: itemData)) == nil
        }
    }

    /// Speichert die weiteren Personen. Lauf 18 (G10): Einträge aus `old`, die sich nicht lesen lassen, werden
    /// unverändert hinten angehängt, nicht überschrieben.
    static func encode(_ extras: [ExtraPerson], keeping old: Data = Data()) -> Data {
        let fresh = (try? JSONEncoder().encode(Array(extras.prefix(maxExtras)))) ?? Data()
        let kept = unreadable(in: old)
        guard !kept.isEmpty, var list = (try? JSONSerialization.jsonObject(with: fresh)) as? [Any] else { return fresh }
        list.append(contentsOf: kept)
        return (try? JSONSerialization.data(withJSONObject: list)) ?? fresh
    }

    /// Nächste freie Zahl für „Person 2“, „Person 3“ … Vorher hießen nach dem Entfernen einer Person zwei gleich.
    static func nextNumber(names: [String]) -> Int {
        var number = 2
        while names.contains(T("profile.person.new", number)) { number += 1 }
        return number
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
        UserDefaults.standard.set(encode(extras, keeping: UserDefaults.standard.data(forKey: extrasKey) ?? Data()),
                                  forKey: extrasKey)
    }
}
