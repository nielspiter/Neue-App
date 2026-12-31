import Foundation
import SwiftData
import PhotoCore

// Die Wege „messen“, „speichern“ und „löschen“ an einer Stelle: Die Ansichten rufen genau das hier auf, die Tests auch
// (bis zur Datei auf der Platte).

/// Eigene Messung zu einem Fang mit Foto. Die Schätzung der Foto-Auswertung wird nie von allein zur Messung: Als gemessen gilt nur
/// eine Zahl, die der Nutzer auf der Seite „Nachmessen“ ausdrücklich mit „Selbst gemessen“ bestätigt.
struct MeasureDraft: Equatable {
    /// Eigene Messung bestätigt.
    var isOn = false
    /// Eingegebene Zahl, 0 = nichts eingegeben.
    var typed: Double = 0

    var isMeasured: Bool { isOn && typed > 0 }

    /// Länge für das Urteil: eigene Messung, sonst die Schätzung (oder unbekannt).
    func info(for analysis: CatchAnalysis) -> LengthInfo {
        isMeasured ? .measured(typed) : analysis.lengthInfo
    }

    /// Länge zum Speichern und ob sie gemessen ist.
    func stored(for analysis: CatchAnalysis) -> (cm: Double, measured: Bool) {
        if isMeasured { return (typed, true) }
        return (analysis.hasReference ? analysis.lengthCm : 0, false)
    }
}

/// Rückfrage vor dem Löschen: Erst `confirm` löscht, `cancel` vergisst die Bitte.
struct DeletionRequest {
    private(set) var item: Catch?
    /// Name und Angaben für den Dialog, beim Fragen gemerkt: Ein schon gelöschter Fang darf nicht mehr gelesen werden.
    private(set) var name = ""
    private(set) var info = ""
    var isAsking: Bool { item != nil }

    mutating func ask(_ item: Catch) {
        name = item.displaySpecies
        info = CatchTable.list(item.lengthCm > 0 ? item.displayLength.glued : "", item.whenAndWhere())
        self.item = item
    }
    mutating func cancel() { item = nil }

    /// Löscht genau den Fang, nach dem der Dialog gefragt hat (der Dialog reicht ihn durch; iOS darf ihn vorher schon schließen).
    @MainActor
    mutating func confirm(_ asked: Catch, in context: ModelContext,
                          commit: (ModelContext) throws -> Void = { try $0.save() }) throws {
        item = nil
        try CatchStore.delete([asked], from: context, commit: commit)
    }
}

/// Schreiben und Löschen im Fangbuch. Scheitert das Speichern, bleibt das Fangbuch wie vorher und der Fehler kommt zurück:
/// Nie „gespeichert“ oder „gelöscht“ zeigen, wenn es nicht stimmt.
@MainActor
enum CatchStore {
    static func add(_ item: Catch, to context: ModelContext, commit: (ModelContext) throws -> Void = { try $0.save() }) throws {
        context.insert(item)
        do {
            try commit(context)
        } catch {
            context.delete(item)
            throw error
        }
    }

    static func delete(_ items: [Catch], from context: ModelContext, commit: (ModelContext) throws -> Void = { try $0.save() }) throws {
        // Was noch aussteht, zuerst: Sonst nähme das Zurücknehmen unten getippte Angaben mit.
        if context.hasChanges { try commit(context) }
        for item in items { context.delete(item) }
        do {
            try commit(context)
        } catch {
            context.rollback()
            throw error
        }
    }

    /// Änderungen an schon gespeicherten Fängen auf die Platte schreiben. Scheitert das, bleiben sie in der App stehen, und die App meldet
    /// es (`LocalData.saveFailedKey`), statt still weiterzumachen.
    static func keepChanges(in context: ModelContext, defaults: UserDefaults = .standard,
                            commit: (ModelContext) throws -> Void = { try $0.save() }) {
        guard context.hasChanges else { return }
        do {
            try commit(context)
        } catch {
            defaults.set(true, forKey: LocalData.saveFailedKey)
        }
    }

    /// Gibt es den Fang noch? Vor jedem späten Schreiben (Wetter) fragen, denn er kann inzwischen gelöscht sein.
    static func exists(uid: String, in context: ModelContext) -> Bool {
        let request = FetchDescriptor<Catch>(predicate: #Predicate<Catch> { $0.uid == uid })
        return ((try? context.fetchCount(request)) ?? 0) > 0
    }

    /// „Alle Daten löschen“: zuerst die Fänge. Gelingt das nicht, bleibt auch alles andere stehen.
    static func deleteEverything(context: ModelContext, badges: BadgeStore, defaults: UserDefaults = .standard,
                                 port: SeasonReminders.Port = .silent,
                                 commit: (ModelContext) throws -> Void = { try $0.save() }) throws {
        try delete(try context.fetch(FetchDescriptor<Catch>()), from: context, commit: commit)
        // Auch die Abschrift für „Rückgängig“ ist dann weg.
        CatchUndo.shared.forget()
        badges.reset()
        SeasonReminders.cancelAll(port: port, defaults: defaults)
        LocalData.clear(defaults)
    }
}

/// Beim Nachmessen eingetippte, noch nicht als „selbst gemessen“ bestätigte Zahlen: Wer den Fang verlässt und wiederkommt, findet sie
/// wieder. Nur bis zum Beenden der App, und nie von allein ein Messwert.
@MainActor
enum OpenLengths {
    private static var values: [PersistentIdentifier: Double] = [:]

    static func keep(_ value: Double, for id: PersistentIdentifier) { values[id] = value > 0 ? value : nil }
    static func value(for id: PersistentIdentifier) -> Double { values[id] ?? 0 }
}

extension ClubRules {
    /// Eigene Regel setzen oder löschen (`nil`) und sofort alle gespeicherten Fänge neu einordnen, nicht nur den offenen.
    @MainActor
    static func set(_ rule: ClubRule?, for species: FishSpecies, context: ModelContext) {
        set(rule, for: species)
        Achievements.refreshVerdicts(context: context)
    }
}
