import Foundation
import Observation

/// Ein Medikament, wie es der Nutzer selbst aufschreibt: freier Text, nur für den Bericht. Die App prüft, deutet und empfiehlt nichts.
struct Medication: Codable, Equatable, Identifiable, Sendable {
    var id: String = UUID().uuidString
    var name = ""
    var dose = ""
    /// Seit wann, ein Tag wie `Person.born`. Freiwillig.
    var since: String?

    var sinceDate: Date? { since.flatMap { AppClock.parse($0 + "T12:00:00") } }

    /// Ohne Leerzeichen und Zeilenwechsel am Rand; ohne Namen gibt es keinen Eintrag.
    var cleaned: Medication? {
        var result = self
        result.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        result.dose = dose.trimmingCharacters(in: .whitespacesAndNewlines)
        return result.name.isEmpty ? nil : result
    }
}

/// Eine Person, für die Werte geführt werden. Die Hauptperson hat die leere Kennung und lässt sich nicht entfernen.
struct Person: Codable, Equatable, Identifiable, Sendable {
    var id: String
    var name: String
    /// Das Ziel gilt je Person: Was für die Mutter vereinbart ist, gilt nicht für die Tochter.
    var target: TargetRange?
    /// Geburtsdatum für den Bericht („1958-03-04“), nur wenn der Nutzer es selbst einträgt. Ein Tag, keine Uhrzeit: Er bleibt auf Reisen gleich.
    var born: String?
    /// Medikamente für den Bericht, nur was der Nutzer selbst einträgt. `nil` in Daten aus älteren Fassungen.
    var medications: [Medication]?

    static let mainID = ""
    var isMain: Bool { id == Self.mainID }
    var title: String { name.isEmpty ? T("people.me") : name }

    /// Womit Messungen verglichen werden. `nil` ohne Ziel und bei einem Ziel über der Grenze für zu Hause: Dann stehen nur die Werte da,
    /// und die App sagt, warum. Jede Ansicht vergleicht hiermit; `target` ist nur, was eingetragen wurde.
    var homeTarget: TargetRange? { target?.compared }
    /// Das eingetragene Ziel, wenn es nicht verglichen wird.
    var practiceTarget: TargetRange? { target?.compared == nil ? target : nil }
    /// Warum nicht verglichen wird, in einem Satz. Steht überall, wo sonst der Vergleich stünde.
    var practiceReason: String? { practiceTarget.map { T("goal.practice.today", $0.numbers) } }

    var birthDate: Date? { born.flatMap { AppClock.parse($0 + "T12:00:00") } }

    static func born(_ date: Date) -> String {
        let format = DateFormatter()
        format.calendar = Calendar(identifier: .gregorian)
        format.locale = Locale(identifier: "en_US_POSIX")
        format.dateFormat = "yyyy-MM-dd"
        return format.string(from: date)
    }
}

/// Alle Personen und wer gerade angezeigt wird. Nur auf dem iPhone gespeichert.
@MainActor
@Observable
final class People {
    private(set) var list: [Person]
    private(set) var activeID: String
    private let defaults: UserDefaults

    static let listKey = "pulsbuch.people"
    static let activeKey = "pulsbuch.people.active"
    /// Eine Liste, die sich nicht lesen lässt, liegt hier: Die nächste Änderung überschriebe sonst alle Personen, Ziele und Medikamente.
    static let damagedKey = "pulsbuch.people.damaged"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        var stored: [Person] = []
        if let data = defaults.data(forKey: Self.listKey) {
            if let people = try? JSONDecoder().decode([Person].self, from: data) {
                stored = people
            } else {
                defaults.set(data, forKey: Self.damagedKey)
            }
        }
        if !stored.contains(where: \.isMain) {
            stored.insert(Person(id: Person.mainID, name: "", target: TargetRange.loadLegacy(defaults)), at: 0)
        }
        list = stored
        let wanted = defaults.string(forKey: Self.activeKey) ?? Person.mainID
        activeID = stored.contains { $0.id == wanted } ? wanted : Person.mainID
    }

    var active: Person { list.first { $0.id == activeID } ?? list.first ?? Person(id: Person.mainID, name: "", target: nil) }
    var hasSeveral: Bool { list.count > 1 }

    func select(_ id: String) {
        guard list.contains(where: { $0.id == id }) else { return }
        activeID = id
        save()
    }

    /// Fügt eine Person hinzu und zeigt sie an. Ohne Namen geschieht nichts.
    @discardableResult
    func add(name: String) -> Person? {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return nil }
        let person = Person(id: UUID().uuidString, name: clean, target: nil)
        list.append(person)
        activeID = person.id
        save()
        return person
    }

    func rename(_ id: String, to name: String) {
        guard let index = list.firstIndex(where: { $0.id == id }) else { return }
        list[index].name = name
        save()
    }

    /// Geburtsdatum für den Bericht; `nil` = keines, dann steht dort eine Schreiblinie.
    func setBorn(_ date: Date?, for id: String) {
        guard let index = list.firstIndex(where: { $0.id == id }) else { return }
        list[index].born = date.map(Person.born)
        save()
    }

    /// Legt ein Medikament an oder ändert es (gleiche Kennung). Ohne Namen geschieht nichts.
    func save(_ medication: Medication, for id: String) {
        guard let entry = medication.cleaned, let index = list.firstIndex(where: { $0.id == id }) else { return }
        var all = list[index].medications ?? []
        if let place = all.firstIndex(where: { $0.id == entry.id }) { all[place] = entry } else { all.append(entry) }
        list[index].medications = all
        save()
    }

    func removeMedication(_ medicationID: String, for id: String) {
        guard let index = list.firstIndex(where: { $0.id == id }) else { return }
        list[index].medications?.removeAll { $0.id == medicationID }
        save()
    }

    /// Holt ein entferntes Medikament an seinen alten Platz zurück.
    func restore(_ medication: Medication, at place: Int, for id: String) {
        guard let index = list.firstIndex(where: { $0.id == id }) else { return }
        var all = list[index].medications ?? []
        guard !all.contains(where: { $0.id == medication.id }) else { return }
        all.insert(medication, at: min(max(place, 0), all.count))
        list[index].medications = all
        save()
    }

    func setTarget(_ target: TargetRange?, for id: String) {
        guard let index = list.firstIndex(where: { $0.id == id }) else { return }
        list[index].target = target
        save()
    }

    /// Entfernt eine weitere Person. Ihre Messungen löscht der Aufrufer.
    func remove(_ id: String) {
        guard id != Person.mainID else { return }
        list.removeAll { $0.id == id }
        if activeID == id { activeID = Person.mainID }
        save()
    }

    /// Alles auf Anfang („Alle Daten löschen“).
    func reset() {
        list = [Person(id: Person.mainID, name: "", target: nil)]
        activeID = Person.mainID
        for key in [Self.listKey, Self.activeKey, Self.damagedKey, TargetRange.legacyKey] { defaults.removeObject(forKey: key) }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(list) { defaults.set(data, forKey: Self.listKey) }
        defaults.set(activeID, forKey: Self.activeKey)
    }
}
