import Foundation
import Observation
import SwiftData
import PhotoCore

/// Nach einem Tipp, der etwas löscht oder als erledigt einträgt, steht „Rückgängig machen“ da, statt vorher zu fragen. Das Angebot läuft
/// nicht ab: Es bleibt, bis es jemand nutzt, schließt oder einen neuen Check beginnt. Nur im Arbeitsspeicher.
@MainActor
@Observable
final class UndoCenter {
    static let shared = UndoCenter()

    struct Offer: Identifiable {
        let id = UUID()
        /// Was geschehen ist: „Check gelöscht“.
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

enum UndoFailure: Error { case missing }

/// Eintragen, löschen und zurückholen. Jeder Weg zurück holt den Eintrag über seine Kennung neu aus dem Speicher.
@MainActor
enum CheckActions {
    /// „War beim Tierarzt“ oder (`closes`) „Als erledigt markieren“, mit dem Weg zurück. `false`: nicht gesichert, nichts ist geändert.
    @discardableResult
    static func finish(_ check: HealthCheck, closes: Bool, context: ModelContext) -> Bool {
        let id = check.id, vetVisited = check.vetVisited, followUpDone = check.followUpDone
        check.vetVisited = true
        if closes { check.followUpDone = true }
        // Nur die zwei Haken gehen zurück: Eine gerade getippte Notiz bleibt stehen.
        guard context.keep(reverts: false) else {
            check.vetVisited = vetVisited
            check.followUpDone = followUpDone
            return false
        }
        CareReminders.refresh(context)
        UndoCenter.shared.propose(T(closes ? "undo.closed" : "undo.vet")) {
            guard let same = try find(id, context) else { throw UndoFailure.missing }
            same.vetVisited = vetVisited
            same.followUpDone = followUpDone
            try write(context)
        }
        return true
    }

    /// Löscht einen Check mit Foto und Notiz. War er ein Kontrollfoto, ist der frühere Check wieder offen; das Zurückholen stellt beides wieder her.
    @discardableResult
    static func delete(_ check: HealthCheck, context: ModelContext) -> Bool {
        let backup = CheckBackup(check)
        let all = (try? context.fetch(FetchDescriptor<HealthCheck>())) ?? []
        let earlier = all.first { $0.id == backup.followUpOfID }
        let earlierID = earlier?.id, wasDone = earlier?.followUpDone ?? false, wasSuperseded = earlier?.superseded ?? false
        RecordRules.reopen(afterDeleting: check, in: all)
        context.delete(check)
        guard context.keep() else { return false }
        CareReminders.refresh(context)
        UndoCenter.shared.propose(T("undo.check")) {
            if try find(backup.id, context) == nil { context.insert(HealthCheck(backup)) }
            if let earlierID, let same = try find(earlierID, context) {
                same.followUpDone = wasDone
                same.superseded = wasSuperseded
            }
            try write(context)
        }
        return true
    }

    /// Löscht einen Eintrag der Vorsorge.
    @discardableResult
    static func delete(_ entry: CareDate, of pet: Pet, context: ModelContext) -> Bool {
        let petID = pet.id
        pet.careDates = pet.careDates.filter { $0.id != entry.id }
        guard context.keep(tells: false) else { return false }
        CareReminders.refresh(context)
        UndoCenter.shared.propose(T("undo.care")) {
            let query = FetchDescriptor<Pet>(predicate: #Predicate { $0.id == petID })
            guard let same = try context.fetch(query).first else { throw UndoFailure.missing }
            same.careDates = same.careDates.filter { $0.id != entry.id } + [entry]
            try write(context)
        }
        return true
    }

    private static func find(_ id: UUID, _ context: ModelContext) throws -> HealthCheck? {
        try context.fetch(FetchDescriptor<HealthCheck>(predicate: #Predicate { $0.id == id })).first
    }

    private static func write(_ context: ModelContext) throws {
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
        CareReminders.refresh(context)
    }
}
