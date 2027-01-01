import Foundation
import Observation
import SwiftData
import PhotoCore

/// Neue Gestaltung (`LookVariant.bold`): Löschen gilt sofort und lässt sich einige Sekunden zurücknehmen, statt vorher zu fragen. Der
/// gelöschte Fang bleibt so lange als Abschrift im Speicher; auf der Platte ist er weg. Eine Stelle für alle Wege (Fangbuch, Einzelansicht).
@MainActor
@Observable
final class CatchUndo {
    static let shared = CatchUndo()

    struct Step: Identifiable {
        let id = UUID()
        let name: String
        let record: CatchRecord
        /// Altes Bild aus früheren Fassungen: steht nicht in der Sicherung, soll beim Zurückholen aber nicht verloren gehen.
        var cutout: Data? = nil
        var cutoutTried = false
    }

    /// Der zuletzt gelöschte Fang, solange „Rückgängig“ zu sehen ist.
    private(set) var step: Step?

    /// Löscht den Fang. Scheitert das, bleibt er stehen, und es gibt nichts zurückzunehmen.
    func delete(_ item: Catch, from context: ModelContext, commit: (ModelContext) throws -> Void = { try $0.save() }) throws {
        // Ein zweiter Tipp kommt an, bevor die Seite zu ist: Den gelöschten Fang zu lesen, bräche die App ab.
        guard !item.isDeleted, item.modelContext != nil else { return }
        // Vor dem Löschen abschreiben: Danach darf der Fang nicht mehr gelesen werden.
        let kept = Step(name: item.speciesName, record: CatchRecord(item), cutout: item.cutout, cutoutTried: item.cutoutTried)
        try CatchStore.delete([item], from: context, commit: commit)
        step = kept
    }

    /// Holt den Fang zurück. Scheitert das Speichern, bleibt „Rückgängig“ stehen.
    func restore(into context: ModelContext, commit: (ModelContext) throws -> Void = { try $0.save() }) throws {
        guard let kept = step else { return }
        // Inzwischen aus einer Sicherung eingelesen: kein zweites Mal anlegen.
        if !kept.record.uid.isEmpty, CatchStore.exists(uid: kept.record.uid, in: context) {
            step = nil
            return
        }
        let item = kept.record.makeCatch()
        item.cutout = kept.cutout
        item.cutoutTried = kept.cutoutTried
        try CatchStore.add(item, to: context, commit: commit)
        step = nil
    }

    /// Zeit abgelaufen (nur für genau diesen Fang) oder alle Daten gelöscht.
    func forget(_ id: UUID? = nil) {
        if id == nil || step?.id == id { step = nil }
    }

    #if DEBUG
    /// Nur für Bildschirmfotos: die Zeile, ohne etwas zu löschen.
    func showSample(_ item: Catch) { step = Step(name: item.speciesName, record: CatchRecord(item)) }
    #endif
}
