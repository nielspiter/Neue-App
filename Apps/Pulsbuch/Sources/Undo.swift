import Foundation
import Observation

/// Nach dem Löschen steht „Rückgängig“ da, statt vorher zu fragen. Das Angebot bleibt, bis es jemand nutzt oder schließt oder an anderer
/// Stelle weitermacht; es läuft nicht von selbst ab. Nur im Arbeitsspeicher.
@MainActor
@Observable
final class UndoCenter {
    struct Offer: Identifiable {
        let id = UUID()
        /// Was gelöscht wurde: „Messung 132/84 gelöscht“.
        let text: String
        let restore: @MainActor () throws -> Void
    }

    private(set) var offer: Offer?
    /// Das Zurückholen hat nicht geklappt. Das Angebot bleibt stehen.
    private(set) var hasFailed = false
    @ObservationIgnored private var isAnnounced = false

    func propose(_ text: String, restore: @escaping @MainActor () throws -> Void) {
        offer = Offer(text: text, restore: restore)
        hasFailed = false
        isAnnounced = false
    }

    /// Liegt die Zeile auf zwei Seiten übereinander, sagt VoiceOver sie nur einmal.
    func shouldAnnounce() -> Bool {
        defer { isAnnounced = true }
        return !isAnnounced
    }

    func undo() {
        guard let current = offer else { return }
        do {
            try current.restore()
            clear()
        } catch {
            hasFailed = true
        }
    }

    func clear() {
        offer = nil
        hasFailed = false
    }
}

/// Alles, was eine gelöschte Messung ausmachte.
struct ReadingBackup: Equatable, Sendable {
    let date: Date
    let systolic: Int
    let diastolic: Int
    let pulse: Int
    let weightKg: Double?
    let tags: Set<ReadingTag>
    let note: String
    let person: String
    let utcOffset: Int?
    let healthID: String
    let exportID: String

    init(_ reading: Reading) {
        date = reading.date
        systolic = reading.systolic
        diastolic = reading.diastolic
        pulse = reading.pulse
        weightKg = reading.weightKg
        tags = reading.tags
        note = reading.note
        person = reading.person
        utcOffset = reading.utcOffset
        healthID = reading.healthID
        exportID = reading.exportID
    }

    var pressure: String { "\(systolic)/\(diastolic)" }

    /// Dieselbe Messung noch einmal, mit denselben Kennungen: So entsteht in Apple Health nichts doppelt.
    func reading() -> Reading {
        let copy = Reading(date: date, systolic: systolic, diastolic: diastolic, pulse: pulse, weightKg: weightKg, tags: tags, note: note,
                           person: person, healthID: healthID)
        copy.utcOffset = utcOffset
        copy.exportID = exportID
        return copy
    }
}
