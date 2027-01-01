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
        var previous: String? = nil
    }

    /// Geprüftes Outfit mit Foto und Auswertung. Ältere Sicherungen haben keine.
    struct SavedLook: Codable, Equatable {
        var date: Date
        var occasion: String
        var isPiece: Bool
        var analysis: Data?
        var photo: Data?
    }

    var app = "stilfaden"
    var version = 1
    var createdAt: Date
    var pieces: [Piece]
    var worn: [Worn]
    /// Selbst gebaute Kombis (Kennungen der Teile). Ältere Sicherungen haben keine.
    var outfits: [[UUID]]? = nil
    var looks: [SavedLook]? = nil
    /// Vorgemerkte Tage (Schlüssel wie in `PlanStore`) und Anlässe je Wochentag.
    var plans: [String: String]? = nil
    var week: [String]? = nil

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

    /// `unreadable`: Die Datei ließ sich nicht öffnen (zum Beispiel in iCloud, ohne Netz). `foreign`: Sie ist keine Sicherung von Stilfaden.
    enum ReadProblem: Error { case unreadable, foreign }

    static func read(_ url: URL) throws -> ClosetBackup {
        guard let data = try? Data(contentsOf: url) else { throw ReadProblem.unreadable }
        guard let backup = try? decode(data) else { throw ReadProblem.foreign }
        return backup
    }

    /// Zeitpunkte gelten als gleich, wenn sie höchstens eine Sekunde auseinanderliegen: Die Datei speichert nur ganze
    /// Sekunden, das iPhone genauer.
    static func isKnown(_ date: Date, among dates: [Date]) -> Bool {
        dates.contains { abs($0.timeIntervalSince(date)) <= 1 }
    }

    /// Welche Teile neu sind (nach Kennung), damit doppeltes Einlesen nichts verdoppelt.
    static func newPieces(_ backup: ClosetBackup, existing: Set<UUID>) -> [Piece] {
        backup.pieces.filter { !existing.contains($0.uid) }
    }
}

@MainActor
extension ClosetBackup {
    init(garments: [Garment], events: [WearEvent], looks saved: [Look], now: Date = .now) {
        createdAt = now
        pieces = garments.map { Piece($0) }
        worn = events.map {
            Worn(date: $0.date, occasion: $0.occasionRaw, garmentIDs: $0.garmentIDsRaw,
                 previous: $0.previousRaw.isEmpty ? nil : $0.previousRaw)
        }
        let own = OwnOutfits.all().map(\.pieceIDs)
        outfits = own.isEmpty ? nil : own
        looks = saved.isEmpty ? nil : saved.map { SavedLook($0) }
        let planned = PlanStore.all()
        plans = planned.isEmpty ? nil : planned
        week = WeekOccasions.load()?.map(\.rawValue)
    }

    /// Liest eine Sicherung ein und gibt die Zahl der neuen Teile zurück. Vorhandenes bleibt, nichts wird doppelt.
    /// `nil`: Es ließ sich nicht speichern, dann ist nichts dazugekommen. Wer aufruft, sagt es. `write` nur für Tests.
    static func restore(_ backup: ClosetBackup, context: ModelContext, by write: ((ModelContext) throws -> Void)? = nil) -> Int? {
        UndoCenter.shared.clear()
        let garments = (try? context.fetch(FetchDescriptor<Garment>())) ?? []
        let fresh = newPieces(backup, existing: Set(garments.map(\.uid)))
        for piece in fresh { context.insert(piece.garment()) }

        let events = (try? context.fetch(FetchDescriptor<WearEvent>())) ?? []
        for item in backup.worn {
            let same = events.filter { $0.garmentIDsRaw == item.garmentIDs }.map(\.date)
            guard !isKnown(item.date, among: same) else { continue }
            let event = WearEvent(date: item.date, occasion: Occasion(rawValue: item.occasion) ?? .casual, garmentIDs: [])
            event.garmentIDsRaw = item.garmentIDs
            event.previousRaw = item.previous ?? ""
            context.insert(event)
        }

        let looks = ((try? context.fetch(FetchDescriptor<Look>())) ?? []).map(\.date)
        for item in backup.looks ?? [] where !isKnown(item.date, among: looks) {
            if let look = item.look() { context.insert(look) }
        }
        guard context.keep(tells: false, by: write) else { return nil }

        for ids in (backup.outfits ?? []).reversed() { OwnOutfits.add(ids) }
        let defaults = UserDefaults.standard
        for (key, value) in backup.plans ?? [:] where key.hasPrefix(PlanStore.prefix) && defaults.string(forKey: key) == nil {
            defaults.set(value, forKey: key)
        }
        PlanStore.purge()
        let week = (backup.week ?? []).compactMap(Occasion.init(rawValue:))
        if week.count == 7, WeekOccasions.load() == nil { WeekOccasions.save(week) }
        return fresh.count
    }

}

extension ClosetBackup.Piece {
    init(_ garment: Garment) {
        self.init(uid: garment.uid, name: garment.name, category: garment.categoryRaw, colorName: garment.colorName,
                  colorHex: garment.colorHex, pattern: garment.pattern, material: garment.material, formality: garment.formality,
                  warmth: garment.warmthRaw, occasions: garment.occasionsRaw, price: garment.price, wearCount: garment.wearCount,
                  lastWorn: garment.lastWorn, addedAt: garment.addedAt, photo: garment.photo,
                  needsCheck: garment.needsCheck ? true : nil)
    }

    func garment() -> Garment {
        let garment = Garment(name: name, category: GarmentCategory(rawValue: category) ?? .accessory, colorName: colorName,
                              colorHex: colorHex, formality: formality, warmth: Warmth(rawValue: warmth) ?? .medium, price: price)
        garment.uid = uid
        garment.pattern = pattern
        garment.material = material
        garment.occasionsRaw = occasions
        garment.wearCount = wearCount
        garment.lastWorn = lastWorn
        garment.addedAt = addedAt
        garment.photo = photo
        garment.needsCheck = needsCheck ?? false
        return garment
    }
}

extension ClosetBackup.SavedLook {
    init(_ look: Look) {
        self.init(date: look.date, occasion: look.occasionRaw, isPiece: look.isPiece, analysis: look.analysisData, photo: look.photo)
    }

    /// `nil`, wenn die Auswertung nicht lesbar ist.
    func look() -> Look? {
        guard let data = analysis, let read = try? JSONDecoder().decode(OutfitAnalysis.self, from: data) else { return nil }
        let look = Look(analysis: read, occasion: Occasion(rawValue: occasion) ?? .casual, isPiece: isPiece, photo: photo)
        look.date = date
        return look
    }
}

/// Schrank als Tabelle: eine echte .csv-Datei, die Numbers und Excel direkt öffnen.
struct ClosetTable: Transferable {
    let text: String

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .commaSeparatedText) { table in
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("Stilfaden.csv")
            // Mit Kennung am Anfang, damit Excel die Umlaute richtig liest.
            try Data(("\u{FEFF}" + table.text).utf8).write(to: url, options: .atomic)
            return SentTransferredFile(url)
        }
    }

    /// Trennzeichen und Kommazeichen richten sich nach der Region des iPhones, nicht nach der Sprache der App: So liest Excel sie.
    init(garments: [Garment], locale: Locale = .current) {
        let table: String = ClosetExport.csv(garments.map {
            ClosetExport.Row(name: $0.name, category: $0.category.title, color: $0.colorName, price: $0.price,
                             wears: $0.wearCount, lastWorn: $0.lastWorn, needsCheck: $0.needsCheck)
        }, decimal: locale.decimalSeparator ?? ".")
        text = TableRegion.adapted(table, locale: locale)
    }
}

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
