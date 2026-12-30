import Foundation
import SwiftData

// MARK: - Datenbank mit Fassungen (Lauf 14, Empfehlung vor dem ersten Release)

/// Fassung 1 der gespeicherten Daten: genau das heutige Modell `Check` (mit `formatVersion`, `readForID`,
/// `readForName`, `packColorRGB`). Weil sie dem bisherigen, unversionierten Modell gleicht, öffnen Datenbanken
/// älterer Fassungen der App unverändert weiter.
/// Nächste Änderung am Modell: das alte Modell als eigene Klasse in `SpurenfreiSchemaV1` einfrieren, eine
/// `SpurenfreiSchemaV2` mit dem neuen Modell anlegen, sie in `SpurenfreiMigrationPlan.schemas` anhängen und eine leichte
/// Stufe dazu (`MigrationStage.lightweight(fromVersion: SpurenfreiSchemaV1.self, toVersion: SpurenfreiSchemaV2.self)`).
/// Neue Felder immer optional oder mit Standardwert, damit die leichte Umstellung reicht.
enum SpurenfreiSchemaV1: VersionedSchema {
    static var versionIdentifier = Schema.Version(1, 0, 0)
    static var models: [any PersistentModel.Type] { [Check.self] }
}

/// Umstellungsplan: bisher nur Fassung 1, also keine Stufe.
enum SpurenfreiMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [SpurenfreiSchemaV1.self] }
    static var stages: [MigrationStage] { [] }
}

enum SpurenfreiStore {
    /// Das Schema der aktuellen Fassung.
    static var schema: Schema { Schema(versionedSchema: SpurenfreiSchemaV1.self) }

    /// Container über das versionierte Schema mit Umstellungsplan. Ohne eigene Konfiguration derselbe Speicherort wie
    /// vorher `.modelContainer(for: Check.self)` (Standard-Datenbank der App).
    static func container(_ configuration: ModelConfiguration = ModelConfiguration()) throws -> ModelContainer {
        try ModelContainer(for: schema, migrationPlan: SpurenfreiMigrationPlan.self, configurations: configuration)
    }

    /// Nur im Speicher (Tests, Notlösung).
    static func inMemoryContainer() throws -> ModelContainer {
        try container(ModelConfiguration(isStoredInMemoryOnly: true))
    }

    /// Notlösung nur im Speicher: Die App sagt es beim Öffnen (`SaveNotice`), sonst sähe es aus, als wäre alles gelöscht.
    static private(set) var isTemporary = false

    /// Container der App. Gelingt das Öffnen mit dem Plan nicht, wie bisher ohne Plan; als letzte Notlösung nur im
    /// Speicher (die Datei auf dem iPhone bleibt dann unberührt, nichts wird gelöscht).
    static func appContainer() -> ModelContainer {
        isTemporary = false
        if let container = try? container() { return container }
        if let container = try? ModelContainer(for: Check.self) { return container }
        isTemporary = true
        do {
            return try inMemoryContainer()
        } catch {
            fatalError("Spurenfrei: Datenbank nicht verfügbar: \(error)")
        }
    }
}
