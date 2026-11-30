import Foundation
import SwiftData

/// Vollständige Sicherungsdatei mit allen Räumen, Einträgen, Fotos und Belegen.
/// Der Nutzer legt sie selbst ab (z. B. in "Dateien" oder iCloud Drive), Habgut hat keinen Server.
/// Das Format ist versioniert und wird getestet, damit kein Update alte Sicherungen unlesbar macht.
struct BackupFile: Codable, Equatable {
    static let currentVersion = 1
    static let fileExtension = "habgut"

    var version: Int
    var createdAt: Date
    var livingArea: Double
    var insuredSum: Double
    var rooms: [RoomRecord]

    struct RoomRecord: Codable, Equatable {
        var id: UUID
        var kind: String
        var name: String
        var createdAt: Date
        var lastScanAt: Date?
        var items: [ItemRecord]
    }

    struct ItemRecord: Codable, Equatable {
        var id: UUID
        var name: String
        var category: String
        var brandModel: String
        var serial: String
        var serialHint: String
        var quantity: Int
        var condition: String
        var aiLow: Double
        var aiHigh: Double
        var aiConfidence: String
        var aiReason: String
        var aiValuable: Bool
        var ownNewValue: Double?
        var purchasePrice: Double?
        var purchaseDate: Date?
        /// Seit Fassung 1 optional ergänzt; ältere Sicherungen haben das Feld nicht.
        var warrantyUntil: Date?
        var note: String
        var photo: Data?
        /// Weitere Fotos; ältere Sicherungen haben das Feld nicht.
        var morePhotos: [Data]?
        var receipt: Data?
        var createdAt: Date
        /// false, wenn die Anzahl nur aus dem Foto gezählt ist; fehlt (nil) bei bestätigter Anzahl und in älteren Sicherungen.
        var quantityConfirmed: Bool? = nil
    }

    enum Failure: Error { case unreadable, newerVersion }

    static func make(rooms: [Room], livingArea: Double, insuredSum: Double) -> BackupFile {
        BackupFile(
            version: currentVersion, createdAt: .now, livingArea: livingArea, insuredSum: insuredSum,
            rooms: rooms.map { room in
                RoomRecord(
                    id: room.id, kind: room.kindRaw, name: room.name, createdAt: room.createdAt, lastScanAt: room.lastScanAt,
                    items: room.items.sorted { ($0.createdAt, $0.id.uuidString) < ($1.createdAt, $1.id.uuidString) }.map { ItemRecord($0) }
                )
            }
        )
    }

    func encoded() throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(self)
    }

    static func decode(_ data: Data) throws -> BackupFile {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let file = try? decoder.decode(BackupFile.self, from: data) else { throw Failure.unreadable }
        guard file.version <= currentVersion else { throw Failure.newerVersion }
        return file
    }

    static func write(rooms: [Room]) -> URL? {
        let file = make(rooms: rooms, livingArea: Household.area, insuredSum: Household.insured)
        let url = Export.fileURL(T("file.backup"), ext: fileExtension)
        do {
            try file.encoded().write(to: url)
            UserDefaults.standard.set(Date.now, forKey: lastBackupKey)
            return url
        } catch {
            return nil
        }
    }

    static let lastBackupKey = "habgut.lastBackup"
    static var lastBackup: Date? { UserDefaults.standard.object(forKey: lastBackupKey) as? Date }

    /// Liest eine Sicherung ein, z. B. auf einem zweiten iPhone. Neue Einträge werden angelegt; Einträge mit gleicher
    /// Kennung bekommen den Stand der Sicherung (so kommen Berichtigungen an), ohne doppelt zu entstehen.
    @discardableResult
    func restore(into context: ModelContext, existing: [Room]) -> (added: Int, updated: Int) {
        var added = 0
        var updated = 0
        var knownRooms = Dictionary(existing.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let knownItems = Dictionary(existing.flatMap(\.items).map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        for record in rooms {
            let room: Room
            if let found = knownRooms[record.id] {
                room = found
                room.name = record.name
                room.kindRaw = record.kind
                room.lastScanAt = record.lastScanAt
            } else {
                room = Room(kind: RoomKind(rawValue: record.kind) ?? .other, name: record.name)
                room.id = record.id
                room.kindRaw = record.kind
                room.createdAt = record.createdAt
                room.lastScanAt = record.lastScanAt
                context.insert(room)
                knownRooms[record.id] = room
            }
            for entry in record.items {
                let item: Item
                if let found = knownItems[entry.id] {
                    item = found
                    if !entry.matches(found) { updated += 1 }
                } else {
                    item = Item(name: entry.name, category: .other)
                    item.id = entry.id
                    context.insert(item)
                    added += 1
                }
                entry.apply(to: item)
                item.room = room
            }
        }
        if Household.area <= 0, livingArea > 0 { Household.area = livingArea }
        if Household.insured <= 0, insuredSum > 0 { Household.insured = insuredSum }
        try? context.save()
        return (added, updated)
    }
}

extension BackupFile.ItemRecord {
    init(_ item: Item) {
        self.init(
            id: item.id, name: item.name, category: item.categoryRaw, brandModel: item.brandModel,
            serial: item.serial, serialHint: item.serialHint, quantity: item.quantity,
            condition: item.conditionRaw, aiLow: item.aiLow, aiHigh: item.aiHigh,
            aiConfidence: item.aiConfidence, aiReason: item.aiReason, aiValuable: item.aiValuable,
            ownNewValue: item.ownNewValue, purchasePrice: item.purchasePrice, purchaseDate: item.purchaseDate,
            warrantyUntil: item.warrantyUntil, note: item.note, photo: item.photo,
            morePhotos: item.morePhotos.isEmpty ? nil : item.morePhotos, receipt: item.receipt, createdAt: item.createdAt,
            quantityConfirmed: item.quantityConfirmed ? nil : false
        )
    }

    /// Alle Felder übernehmen (Kennung bleibt).
    func apply(to item: Item) {
        item.name = name
        item.categoryRaw = category
        item.brandModel = brandModel
        item.serial = serial
        item.serialHint = serialHint
        item.quantity = max(quantity, 1)
        item.quantityConfirmed = quantityConfirmed ?? true
        item.conditionRaw = condition
        item.aiLow = aiLow
        item.aiHigh = aiHigh
        item.aiConfidence = aiConfidence
        item.aiReason = aiReason
        item.aiValuable = aiValuable
        item.ownNewValue = ownNewValue
        item.purchasePrice = purchasePrice
        item.purchaseDate = purchaseDate
        item.warrantyUntil = warrantyUntil
        item.note = note
        item.photo = photo
        item.receipt = receipt
        item.createdAt = createdAt
        let wanted = morePhotos ?? []
        if item.morePhotos != wanted {
            for old in item.extraPhotos { item.modelContext?.delete(old) }
            item.extraPhotos = []
            for (index, data) in wanted.enumerated() {
                let extra = ItemPhoto(data: data)
                // Reihenfolge bleibt erhalten.
                extra.createdAt = createdAt.addingTimeInterval(Double(index + 1))
                item.modelContext?.insert(extra)
                extra.item = item
            }
        }
    }

    /// Gleicher Stand wie der Eintrag auf dem Gerät?
    /// Die Datei speichert Zeiten auf die Sekunde genau, deshalb wird auf ganze Sekunden verglichen.
    func matches(_ item: Item) -> Bool { BackupFile.ItemRecord(item).toSeconds == toSeconds }

    var toSeconds: Self {
        func cut(_ date: Date?) -> Date? { date.map { Date(timeIntervalSince1970: $0.timeIntervalSince1970.rounded(.down)) } }
        var copy = self
        copy.purchaseDate = cut(purchaseDate)
        copy.warrantyUntil = cut(warrantyUntil)
        copy.createdAt = cut(createdAt) ?? createdAt
        return copy
    }
}
