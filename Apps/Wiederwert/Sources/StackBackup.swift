import Foundation
import SwiftData

/// WW-0110 (Soll F8, Fehlerliste „Daten einsperren“): Sicherung des ganzen Stapels als eine Datei, ohne Server.
/// „Sicherung erstellen“ schreibt alle Teile mit Fotos, Preisen, Einkaufspreisen und Verkäufen in eine JSON-Datei, die der
/// Nutzer selbst über das Teilen-Menü ablegt (z. B. in „Dateien“). „Sicherung einlesen“ liest so eine Datei wieder ein,
/// etwa auf einem neuen iPhone. Nichts davon geht an Wiederwert oder den Vermittler. Reine Regeln, damit Tests sie prüfen.
enum StackBackup {
    static let appName = "Wiederwert"
    static let version = 1

    struct File: Codable, Equatable {
        var app: String
        var version: Int
        var createdAt: Date
        var items: [Item]
    }

    /// Alle gespeicherten Felder eines Teils (`ClosetItem`). Neue Felder am Modell gehören hierher; der Test
    /// `WW0110BackupTests.testJedesFeldIstGesichert` vergleicht die Liste mit `Models.swift`.
    struct Item: Codable, Equatable {
        var id: UUID
        var createdAt: Date
        var title: String
        var brand: String
        var analysisData: Data?
        var photo: Data?
        var studioPhoto: Data?
        var useStudioPhoto: Bool
        var croppedPhoto: Data?
        var stageRaw: Int
        var strategyRaw: String
        var askingPrice: Double
        var priceOrigin: String
        var marketplace: String
        var listedAt: Date?
        var soldAt: Date?
        var soldPrice: Double
        var shippedAt: Date?
        var listingReadyAt: Date?
        var parcelSize: String
        var shippingIncluded: Bool
        var confirmedFactsRaw: String
        var priceKindRaw: String
        var quantity: Int
        var lengthCm: Double
        var widthCm: Double
        var heightCm: Double
        var purchasePrice: Double
        var onlinePlatformsRaw: String
        var soldPlatformRaw: String
        var removedPlatformsRaw: String
        var listedBoersenRaw: String
        var listingsData: Data?
        var scanPhotosData: Data?

        init(_ item: ClosetItem) {
            id = item.id; createdAt = item.createdAt; title = item.title; brand = item.brand
            analysisData = item.analysisData; photo = item.photo; studioPhoto = item.studioPhoto
            useStudioPhoto = item.useStudioPhoto; croppedPhoto = item.croppedPhoto; stageRaw = item.stageRaw
            strategyRaw = item.strategyRaw; askingPrice = item.askingPrice; priceOrigin = item.priceOrigin
            marketplace = item.marketplace; listedAt = item.listedAt; soldAt = item.soldAt; soldPrice = item.soldPrice
            shippedAt = item.shippedAt; listingReadyAt = item.listingReadyAt; parcelSize = item.parcelSize
            shippingIncluded = item.shippingIncluded; confirmedFactsRaw = item.confirmedFactsRaw
            priceKindRaw = item.priceKindRaw; quantity = item.quantity; lengthCm = item.lengthCm; widthCm = item.widthCm
            heightCm = item.heightCm; purchasePrice = item.purchasePrice; onlinePlatformsRaw = item.onlinePlatformsRaw
            soldPlatformRaw = item.soldPlatformRaw; removedPlatformsRaw = item.removedPlatformsRaw
            listedBoersenRaw = item.listedBoersenRaw; listingsData = item.listingsData; scanPhotosData = item.scanPhotosData
        }

        /// Alle Felder auf ein Teil schreiben (auch Name und Auswertung, so wie gesichert).
        func write(to item: ClosetItem) {
            item.id = id; item.createdAt = createdAt; item.title = title; item.brand = brand
            item.analysisData = analysisData; item.photo = photo; item.studioPhoto = studioPhoto
            item.useStudioPhoto = useStudioPhoto; item.croppedPhoto = croppedPhoto; item.stageRaw = stageRaw
            item.strategyRaw = strategyRaw; item.askingPrice = askingPrice; item.priceOrigin = priceOrigin
            item.marketplace = marketplace; item.listedAt = listedAt; item.soldAt = soldAt; item.soldPrice = soldPrice
            item.shippedAt = shippedAt; item.listingReadyAt = listingReadyAt; item.parcelSize = parcelSize
            item.shippingIncluded = shippingIncluded; item.confirmedFactsRaw = confirmedFactsRaw
            item.priceKindRaw = priceKindRaw; item.quantity = quantity; item.lengthCm = lengthCm; item.widthCm = widthCm
            item.heightCm = heightCm; item.purchasePrice = purchasePrice; item.onlinePlatformsRaw = onlinePlatformsRaw
            item.soldPlatformRaw = soldPlatformRaw; item.removedPlatformsRaw = removedPlatformsRaw
            item.listedBoersenRaw = listedBoersenRaw; item.listingsData = listingsData; item.scanPhotosData = scanPhotosData
        }
    }

    enum Failure: Error, Equatable {
        /// Keine Wiederwert-Sicherung (andere Datei, kaputt).
        case unreadable
        /// Von einer neueren Wiederwert-Fassung.
        case tooNew
        /// WW-0151: Abbruch beim Speichern, nachdem schon `saved` neue Teile im Stapel liegen (z. B. Speicher voll).
        case partial(saved: Int)
    }

    /// Ergebnis des Einlesens.
    struct Outcome: Equatable {
        var added: Int
        /// Schon vorhanden (gleiche Kennung): bleibt unverändert, nichts wird überschrieben.
        var skipped: Int
    }

    static func make(_ items: [ClosetItem], now: Date) -> File {
        File(app: appName, version: version, createdAt: now, items: items.map(Item.init))
    }

    static func encode(_ file: File) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(file)
    }

    static func decode(_ data: Data) throws -> File {
        guard let file = try? JSONDecoder().decode(File.self, from: data), file.app == appName else { throw Failure.unreadable }
        guard file.version <= version else { throw Failure.tooNew }
        return file
    }

    /// Neue Teile anlegen; schon vorhandene (gleiche Kennung) bleiben, wie sie sind. Vorhandene Daten gehen nie verloren.
    static func restore(_ file: File, existing: Set<UUID>, make: (Item) -> ClosetItem) -> (items: [ClosetItem], outcome: Outcome) {
        var seen = existing
        var created: [ClosetItem] = []
        for entry in file.items where !seen.contains(entry.id) {
            seen.insert(entry.id)
            created.append(make(entry))
        }
        return (created, Outcome(added: created.count, skipped: file.items.count - created.count))
    }

    /// Ein Teil aus einem gesicherten Eintrag bauen.
    static func item(from entry: Item) -> ClosetItem {
        let item = ClosetItem(restoringID: entry.id)
        entry.write(to: item)
        return item
    }

    /// Dateiname mit Datum, z. B. „Wiederwert-Sicherung-2026-12-08.json“.
    static func fileName(now: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: now)
        return String(format: "Wiederwert-Sicherung-%04d-%02d-%02d.json", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// WW-0120: Datei Teil für Teil schreiben (nie die ganze Datei auf einmal kodiert). Die Teile liegen hier schon vor;
    /// für den ganzen Stapel aus dem Speicher gilt `writeTemporary(container:now:)`, das jedes Teil erst beim Schreiben holt.
    /// Ergebnis ist dieselbe JSON-Form wie `encode(_:)` (lesbar mit `decode(_:)`).
    static func writeStreaming(_ entries: [Item], createdAt: Date, to url: URL) throws {
        FileManager.default.createFile(atPath: url.path, contents: nil)
        let handle = try FileHandle(forWritingTo: url)
        defer { try? handle.close() }
        let encoder = JSONEncoder()
        let date = try encoder.encode(createdAt)
        let app = try encoder.encode(appName)
        try handle.write(contentsOf: Data(#"{"app":"#.utf8) + app + Data(#","version":\#(version),"createdAt":"#.utf8) + date
                         + Data(#","items":["#.utf8))
        for (index, entry) in entries.enumerated() {
            try autoreleasepool {
                if index > 0 { try handle.write(contentsOf: Data(",".utf8)) }
                try handle.write(contentsOf: try encoder.encode(entry))
            }
        }
        try handle.write(contentsOf: Data("]}".utf8))
    }

    /// Datei im Zwischenordner schreiben (für das Teilen-Menü), außerhalb des Hauptfadens. Gibt die Adresse zurück.
    static func writeTemporary(_ entries: [Item], now: Date) async throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName(now: now))
        try await Task.detached(priority: .userInitiated) {
            try StackBackup.writeStreaming(entries, createdAt: now, to: url)
        }.value
        return url
    }

    /// WW-0129: Sicherung direkt aus dem Speicher der App, ganz im Hintergrund: eigener Datenkontext, Teil für Teil lesen
    /// und schreiben. So liegen die Fotos nie alle zugleich im Speicher und nichts davon im Hauptfaden.
    static func writeTemporary(container: ModelContainer, now: Date) async throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName(now: now))
        try await Task.detached(priority: .userInitiated) {
            // WW-0142: nur die Kennungen holen; je `chunkSize` Teile ein frischer Kontext, damit geholte Teile
            // (samt Fotos) nicht bis zum Ende im Speicher bleiben.
            // Kennungen in einem eigenen, gleich wieder freigegebenen Kontext (Fotos liegen außerhalb und werden nicht geladen).
            let ids = try StackBackup.sortedIDs(container)
            var context = ModelContext(container)
            try StackBackup.writeStreaming(count: ids.count, createdAt: now, to: url) { index in
                if index > 0, index % StackBackup.chunkSize == 0 { context = ModelContext(container) }
                guard let item = context.model(for: ids[index]) as? ClosetItem else { return nil }
                return Item(item)
            }
        }.value
        return url
    }

    /// WW-0142: Kennungen aller Teile in Erfassungs-Reihenfolge; der Kontext endet mit der Funktion.
    static func sortedIDs(_ container: ModelContainer) throws -> [PersistentIdentifier] {
        let context = ModelContext(container)
        return try context.fetch(FetchDescriptor<ClosetItem>(sortBy: [SortDescriptor(\.createdAt)])).map(\.persistentModelID)
    }

    /// WW-0129: wie `writeStreaming(_:createdAt:to:)`, aber jedes Teil wird erst beim Schreiben geholt.
    static func writeStreaming(count: Int, createdAt: Date, to url: URL, entry: (Int) throws -> Item?) throws {
        FileManager.default.createFile(atPath: url.path, contents: nil)
        let handle = try FileHandle(forWritingTo: url)
        defer { try? handle.close() }
        let encoder = JSONEncoder()
        try handle.write(contentsOf: Data(#"{"app":"#.utf8) + (try encoder.encode(appName))
                         + Data(#","version":\#(version),"createdAt":"#.utf8) + (try encoder.encode(createdAt))
                         + Data(#","items":["#.utf8))
        var written = 0
        for index in 0..<count {
            try autoreleasepool {
                guard let item = try entry(index) else { return }
                if written > 0 { try handle.write(contentsOf: Data(",".utf8)) }
                try handle.write(contentsOf: try encoder.encode(item))
                written += 1
            }
        }
        try handle.write(contentsOf: Data("]}".utf8))
    }

    /// WW-0120: Datei außerhalb des Hauptfadens lesen und prüfen.
    static func load(_ url: URL) async throws -> File {
        try await Task.detached(priority: .userInitiated) {
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            return try StackBackup.decode(try Data(contentsOf: url, options: .mappedIfSafe))
        }.value
    }

    /// WW-0159: Nach dem Einlesen zeichnet die App den Stapel neu (unter iOS 17 sieht `@Query` Änderungen aus einem
    /// anderen Datenkontext sonst womöglich erst nach einem Neustart).
    static let importedNotification = Notification.Name("wiederwert.backup.imported")

    /// WW-0142: Teile je Speicher-Schritt beim Einlesen (kleine Schritte: wenig Speicher, nichts stockt).
    static let chunkSize = 20

    /// WW-0142: Neue Teile anlegen, ohne sie alle zu behalten: `insert` bekommt jedes neue Teil sofort,
    /// `commit` wird nach je `chunk` Teilen und am Ende gerufen. Regeln wie `restore`.
    static func restoreStreaming(_ file: File, existing: Set<UUID>, chunk: Int = chunkSize,
                                 insert: (Item) -> Void, commit: () throws -> Void) rethrows -> Outcome {
        var seen = existing
        var added = 0
        for entry in file.items where !seen.contains(entry.id) {
            seen.insert(entry.id)
            insert(entry)
            added += 1
            if added % max(chunk, 1) == 0 { try commit() }
        }
        if added % max(chunk, 1) != 0 { try commit() }
        return Outcome(added: added, skipped: file.items.count - added)
    }

    /// WW-0151: Fehler beim Einlesen: mit schon gespeicherten Teilen ein Teilerfolg, sonst der Fehler selbst.
    static func failure(after error: Error, saved: Int) -> Error {
        saved > 0 ? Failure.partial(saved: saved) : error
    }

    /// WW-0142: Einlesen ganz im Hintergrund: eigener Datenkontext, schrittweise speichern.
    /// Die Ansichten sehen die neuen Teile über den gemeinsamen Speicher. WW-0157: Die Datei wird nur abgebildet und
    /// Teil für Teil dekodiert (`scan`, `restoreScanned`).
    /// WW-0151: Scheitert ein späterer Schritt, meldet `Failure.partial` die schon gespeicherten Teile.
    static func read(_ url: URL, container: ModelContainer) async throws -> Outcome {
        return try await Task.detached(priority: .userInitiated) {
            // WW-0157: Datei nur abbilden und Teil für Teil dekodieren (nicht mehr alles auf einmal).
            let scoped = url.startAccessingSecurityScopedResource()
            defer { if scoped { url.stopAccessingSecurityScopedResource() } }
            let data = try Data(contentsOf: url, options: .alwaysMapped)
            let scan = try StackBackup.scan(data)
            var ids = FetchDescriptor<ClosetItem>()
            ids.propertiesToFetch = [\.id]
            let existing = Set(try ModelContext(container).fetch(ids).map(\.id))
            // Nach jedem gespeicherten Schritt ein frischer Kontext: die angelegten Teile bleiben nicht im Speicher.
            let holder = ContextHolder(container)
            do {
                return try StackBackup.restoreScanned(data, scan: scan, existing: existing,
                                                      insert: { holder.insert(StackBackup.item(from: $0)) },
                                                      commit: { try holder.saveAndRenew() })
            } catch {
                throw StackBackup.failure(after: error, saved: holder.saved)
            }
        }.value
    }
}

/// WW-0142: Datenkontext fürs Einlesen, nach jedem gespeicherten Schritt erneuert.
private final class ContextHolder {
    private let container: ModelContainer
    private(set) var context: ModelContext

    init(_ container: ModelContainer) {
        self.container = container
        context = ContextHolder.fresh(container)
    }

    /// WW-0151: Teile, die schon gespeichert sind; `pending` = eingefügt, noch nicht gespeichert.
    private(set) var saved = 0
    private var pending = 0

    func insert(_ item: ClosetItem) {
        context.insert(item)
        pending += 1
    }

    func saveAndRenew() throws {
        try context.save()
        saved += pending
        pending = 0
        context = ContextHolder.fresh(container)
    }

    private static func fresh(_ container: ModelContainer) -> ModelContext {
        let context = ModelContext(container)
        context.autosaveEnabled = false
        return context
    }
}
