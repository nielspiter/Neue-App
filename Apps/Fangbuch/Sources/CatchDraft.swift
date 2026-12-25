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

    /// Schätzung in Worten, z. B. „47 bis 53 cm“; ohne Schätzung `nil`.
    @MainActor
    static func estimateText(_ info: LengthInfo) -> String? {
        guard case .estimated(let low, _, let high) = info else { return nil }
        if low == high { return CatchInsights.cm(low) }
        return T("measure.span", LengthEntry.format(low), CatchInsights.cm(high)).glued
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
        for item in items { context.delete(item) }
        do {
            try commit(context)
        } catch {
            context.rollback()
            throw error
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
        badges.reset()
        SeasonReminders.cancelAll(port: port, defaults: defaults)
        LocalData.clear(defaults)
    }
}

extension ClubRules {
    /// Eigene Regel setzen oder löschen (`nil`) und sofort alle gespeicherten Fänge neu einordnen, nicht nur den offenen.
    @MainActor
    static func set(_ rule: ClubRule?, for species: FishSpecies, context: ModelContext) {
        set(rule, for: species)
        Achievements.refreshVerdicts(context: context)
    }
}
