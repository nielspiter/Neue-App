import SwiftUI
import SwiftData
import UniformTypeIdentifiers

/// Sicherung des Schranks als Datei (mit den kleinen Fotos der Teile), frei ohne Abo. Gegen Datenverlust beim Gerätewechsel.
struct ClosetBackup: Codable, Equatable {
    struct Piece: Codable, Equatable {
        var uid: UUID
        var name: String
        var category: String
        var colorName: String
        var colorHex: String
        var pattern: String
        var material: String
        var formality: Int
        var warmth: String
        var occasions: String
        var price: Double?
        var wearCount: Int
        var lastWorn: Date?
        var addedAt: Date
        /// Kleines Foto des Teils, falls vorhanden (in der Datei als Text kodiert). Ältere Sicherungen haben keins.
        var photo: Data? = nil
        /// Noch nicht bestätigt (ältere Sicherungen: nein).
        var needsCheck: Bool? = nil
    }

    struct Worn: Codable, Equatable {
        var date: Date
        var occasion: String
        var garmentIDs: String
    }

    var app = "stilfaden"
    var version = 1
    var createdAt: Date
    var pieces: [Piece]
    var worn: [Worn]
    /// Selbst gebaute Kombis (Kennungen der Teile). Ältere Sicherungen haben keine.
    var outfits: [[UUID]]? = nil

    static func encoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }

    static func decode(_ data: Data) throws -> ClosetBackup {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let backup = try decoder.decode(ClosetBackup.self, from: data)
        guard backup.app == "stilfaden" else { throw CocoaError(.fileReadCorruptFile) }
        return backup
    }

    /// Welche Teile neu sind (nach Kennung), damit doppeltes Einlesen nichts verdoppelt.
    static func newPieces(_ backup: ClosetBackup, existing: Set<UUID>) -> [Piece] {
        backup.pieces.filter { !existing.contains($0.uid) }
    }
}

@MainActor
extension ClosetBackup {
    init(garments: [Garment], events: [WearEvent], now: Date = .now) {
        createdAt = now
        pieces = garments.map {
            Piece(uid: $0.uid, name: $0.name, category: $0.categoryRaw, colorName: $0.colorName, colorHex: $0.colorHex,
                  pattern: $0.pattern, material: $0.material, formality: $0.formality, warmth: $0.warmthRaw,
                  occasions: $0.occasionsRaw, price: $0.price, wearCount: $0.wearCount, lastWorn: $0.lastWorn, addedAt: $0.addedAt,
                  photo: $0.photo, needsCheck: $0.needsCheck ? true : nil)
        }
        worn = events.map { Worn(date: $0.date, occasion: $0.occasionRaw, garmentIDs: $0.garmentIDsRaw) }
        let own = OwnOutfits.all().map(\.pieceIDs)
        outfits = own.isEmpty ? nil : own
    }

    /// Liest eine Sicherung ein und gibt die Zahl der neuen Teile zurück.
    static func restore(_ backup: ClosetBackup, context: ModelContext) -> Int {
        let garments = (try? context.fetch(FetchDescriptor<Garment>())) ?? []
        let events = (try? context.fetch(FetchDescriptor<WearEvent>())) ?? []
        let fresh = newPieces(backup, existing: Set(garments.map(\.uid)))
        for piece in fresh {
            let garment = Garment(name: piece.name, category: GarmentCategory(rawValue: piece.category) ?? .accessory,
                                  colorName: piece.colorName, colorHex: piece.colorHex, formality: piece.formality,
                                  warmth: Warmth(rawValue: piece.warmth) ?? .medium, price: piece.price)
            garment.uid = piece.uid
            garment.pattern = piece.pattern
            garment.material = piece.material
            garment.occasionsRaw = piece.occasions
            garment.wearCount = piece.wearCount
            garment.lastWorn = piece.lastWorn
            garment.addedAt = piece.addedAt
            garment.photo = piece.photo
            garment.needsCheck = piece.needsCheck ?? false
            context.insert(garment)
        }
        let known = Set(events.map { "\($0.date.timeIntervalSince1970)|\($0.garmentIDsRaw)" })
        for item in backup.worn where !known.contains("\(item.date.timeIntervalSince1970)|\(item.garmentIDs)") {
            let event = WearEvent(date: item.date, occasion: Occasion(rawValue: item.occasion) ?? .casual, garmentIDs: [])
            event.garmentIDsRaw = item.garmentIDs
            context.insert(event)
        }
        try? context.save()
        for ids in (backup.outfits ?? []).reversed() { OwnOutfits.add(ids) }
        return fresh.count
    }
}

/// Datei für das Teilen- und Sichern-Menü des Systems.
struct BackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data

    init(data: Data) { self.data = data }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else { throw CocoaError(.fileReadCorruptFile) }
        self.data = data
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
