import Foundation
import Observation

/// Nach dem Löschen steht „Rückgängig“ da, statt vorher zu fragen. Das Angebot bleibt, bis es jemand nutzt oder schließt oder an anderer
/// Stelle weitermacht; es läuft nicht von selbst ab. Nur im Arbeitsspeicher.
@MainActor
@Observable
final class UndoCenter {
    struct Offer: Identifiable {
        let id = UUID()
        /// Was gelöscht wurde: „Nacht gelöscht“.
        let text: String
        let restore: @MainActor () throws -> Void
    }

    private(set) var offer: Offer?
    /// Das Zurückholen hat nicht geklappt. Das Angebot bleibt stehen.
    private(set) var hasFailed = false

    func propose(_ text: String, restore: @escaping @MainActor () throws -> Void) {
        offer = Offer(text: text, restore: restore)
        hasFailed = false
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

/// Alles, was eine gelöschte Nacht ausmachte, mit den gespeicherten Rohwerten.
struct NightBackup: Equatable, Sendable {
    let id: UUID
    let bedtime: Date
    let wakeTime: Date?
    let alarmTime: Date?
    let windowMinutes: Int
    let notesRaw: String
    let feeling: Int
    let latencyRaw: Int
    let wakeups: Int
    let memo: String
    let bedtimeIsOpen: Bool
    let wakeTimeIsOpen: Bool
    let kindRaw: Int
    let bedZoneID: String
    let wakeZoneID: String

    init(_ night: Night) {
        id = night.id
        bedtime = night.bedtime
        wakeTime = night.wakeTime
        alarmTime = night.alarmTime
        windowMinutes = night.windowMinutes
        notesRaw = night.notesRaw
        feeling = night.feeling
        latencyRaw = night.latencyRaw
        wakeups = night.wakeups
        memo = night.memo
        bedtimeIsOpen = night.bedtimeIsOpen
        wakeTimeIsOpen = night.wakeTimeIsOpen
        kindRaw = night.kindRaw
        bedZoneID = night.bedZoneID
        wakeZoneID = night.wakeZoneID
    }

    /// Dieselbe Nacht noch einmal.
    func night() -> Night {
        let copy = Night(bedtime: bedtime, alarmTime: alarmTime, windowMinutes: windowMinutes)
        copy.id = id
        copy.wakeTime = wakeTime
        copy.notesRaw = notesRaw
        copy.feeling = feeling
        copy.latencyRaw = latencyRaw
        copy.wakeups = wakeups
        copy.memo = memo
        copy.bedtimeIsOpen = bedtimeIsOpen
        copy.wakeTimeIsOpen = wakeTimeIsOpen
        copy.kindRaw = kindRaw
        copy.bedZoneID = bedZoneID
        copy.wakeZoneID = wakeZoneID
        return copy
    }
}
