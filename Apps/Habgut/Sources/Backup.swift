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
        var receipt: Data?
        var createdAt: Date
    }

    enum Failure: Error { case unreadable, newerVersion }

    static func make(rooms: [Room], livingArea: Double, insuredSum: Double) -> BackupFile {
        BackupFile(
            version: currentVersion, createdAt: .now, livingArea: livingArea, insuredSum: insuredSum,
            rooms: rooms.map { room in
                RoomRecord(
                    id: room.id, kind: room.kindRaw, name: room.name, createdAt: room.createdAt, lastScanAt: room.lastScanAt,
                    items: room.items.map { item in
                        ItemRecord(
                            id: item.id, name: item.name, category: item.categoryRaw, brandModel: item.brandModel,
                            serial: item.serial, serialHint: item.serialHint, quantity: item.quantity,
                            condition: item.conditionRaw, aiLow: item.aiLow, aiHigh: item.aiHigh,
                            aiConfidence: item.aiConfidence, aiReason: item.aiReason, aiValuable: item.aiValuable,
                            ownNewValue: item.ownNewValue, purchasePrice: item.purchasePrice, purchaseDate: item.purchaseDate,
                            warrantyUntil: item.warrantyUntil, note: item.note, photo: item.photo, receipt: item.receipt, createdAt: item.createdAt
                        )
                    }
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

    /// Liest eine Sicherung ein. Einträge, die es schon gibt (gleiche Kennung), werden nicht doppelt angelegt.
    /// - Returns: Zahl der neu angelegten Einträge.
    @discardableResult
    func restore(into context: ModelContext, existing: [Room]) -> Int {
        var added = 0
        let knownRooms = Dictionary(existing.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let knownItems = Set(existing.flatMap(\.items).map(\.id))
        for record in rooms {
            let room: Room
            if let found = knownRooms[record.id] {
                room = found
            } else {
                room = Room(kind: RoomKind(rawValue: record.kind) ?? .other, name: record.name)
                room.id = record.id
                room.createdAt = record.createdAt
                room.lastScanAt = record.lastScanAt
                context.insert(room)
            }
            for entry in record.items where !knownItems.contains(entry.id) {
                let item = Item(name: entry.name, category: ItemCategory(rawValue: entry.category) ?? .other)
                item.id = entry.id
                item.brandModel = entry.brandModel
                item.serial = entry.serial
                item.serialHint = entry.serialHint
                item.quantity = max(entry.quantity, 1)
                item.conditionRaw = entry.condition
                item.aiLow = entry.aiLow
                item.aiHigh = entry.aiHigh
                item.aiConfidence = entry.aiConfidence
                item.aiReason = entry.aiReason
                item.aiValuable = entry.aiValuable
                item.ownNewValue = entry.ownNewValue
                item.purchasePrice = entry.purchasePrice
                item.purchaseDate = entry.purchaseDate
                item.warrantyUntil = entry.warrantyUntil
                item.note = entry.note
                item.photo = entry.photo
                item.receipt = entry.receipt
                item.createdAt = entry.createdAt
                context.insert(item)
                item.room = room
                added += 1
            }
        }
        if Household.area <= 0, livingArea > 0 { Household.area = livingArea }
        if Household.insured <= 0, insuredSum > 0 { Household.insured = insuredSum }
        try? context.save()
        return added
    }
}
