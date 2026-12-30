import Foundation
import Observation
import SwiftData
import PhotoCore

/// Nach dem Löschen steht „Rückgängig machen“ da, statt vorher zu fragen. Das Angebot läuft nicht ab: Es bleibt, bis es jemand nutzt,
/// schließt oder ein neues Foto beginnt. Nur im Arbeitsspeicher.
@MainActor
@Observable
final class UndoCenter {
    static let shared = UndoCenter()

    struct Offer: Identifiable {
        let id = UUID()
        /// Was geschehen ist: „Befund gelöscht“.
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

    /// Liegt die Zeile auf mehreren Bereichen, sagt VoiceOver sie nur einmal.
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

/// Löschen mit dem Weg zurück. Zurück kommt alles mit derselben Kennung, so entsteht nichts doppelt.
@MainActor
enum LawnActions {
    @discardableResult
    static func delete(_ check: LawnCheck, context: ModelContext) -> Bool {
        let saved = Backup.Check(check)
        context.delete(check)
        guard context.keep() else { return false }
        UndoCenter.shared.propose(T("undo.check")) {
            let id = saved.id
            if try context.fetch(FetchDescriptor<LawnCheck>(predicate: #Predicate { $0.id == id })).isEmpty { context.insert(LawnCheck(saved)) }
            try write(context)
        }
        return true
    }

    @discardableResult
    static func delete(_ entry: DiaryEntry, context: ModelContext) -> Bool {
        let saved = Backup.Entry(entry)
        context.delete(entry)
        guard context.keep() else { return false }
        UndoCenter.shared.propose(T("undo.entry")) {
            let id = saved.id
            if try context.fetch(FetchDescriptor<DiaryEntry>(predicate: #Predicate { $0.id == id })).isEmpty { context.insert(DiaryEntry(saved)) }
            try write(context)
        }
        return true
    }

    /// Einen Haken wegnehmen. Mit ihm gingen der Tag und die gemerkte Düngermenge verloren; das Zurückholen bringt beides wieder.
    @discardableResult
    static func unmark(_ marks: [CareMark], context: ModelContext) -> Bool {
        let saved = marks.map { Backup.Mark($0) }
        for mark in marks { context.delete(mark) }
        guard context.keep() else { return false }
        guard !saved.isEmpty else { return true }
        UndoCenter.shared.propose(T("undo.mark")) {
            let have = Set(try context.fetch(FetchDescriptor<CareMark>()).map(\.key))
            // Inzwischen neu abgehakt: Der alte Haken ersetzt den neuen nicht.
            for item in saved where !have.contains(item.key) {
                context.insert(CareMark(key: item.key, date: item.date, nitrogen: item.nitrogen ?? 0))
            }
            try write(context)
        }
        return true
    }

    private static func write(_ context: ModelContext) throws {
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
