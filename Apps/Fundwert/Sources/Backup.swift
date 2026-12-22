import Foundation
import SwiftData
import PhotoCore

/// Eigener Ordner für Dateien zum Teilen (PDF, Tabelle, Sicherung). Nach dem Teilen und beim Löschen aller Daten wird er geleert,
/// damit keine Kopie der Sammlung liegen bleibt.
enum Ablage {
    static var folder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("Ausgabe", isDirectory: true) }

    static func file(_ name: String) throws -> URL {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent(name.replacingOccurrences(of: "/", with: "-"))
    }

    static func clear() { try? FileManager.default.removeItem(at: folder) }
}

/// „Alle Daten löschen“: Stücke, Möbel, Fragen, Fotos, Regale, Abzeichen, eigene Einstellungen und Dateien zum Teilen.
/// Bleiben: Sprache, Abo und die schon verbrauchten Gratis-Einschätzungen (steht in der Rückfrage).
@MainActor
enum Loeschen {
    static let ownKeys = ["fundwert.collectionMode", "fundwert.sort", "fundwert.shelf"]

    static func alles(context: ModelContext, badges: BadgeStore, defaults: UserDefaults = .standard) throws {
        for find in try context.fetch(FetchDescriptor<Find>()) { context.delete(find) }
        for piece in try context.fetch(FetchDescriptor<Piece>()) {
            Reminders.cancel(["listed-" + piece.id.uuidString])
            context.delete(piece)
        }
        try context.save()
        badges.reset()
        ownKeys.forEach { defaults.removeObject(forKey: $0) }
        Ablage.clear()
    }
}

/// Sicherung der Sammlung als eine Datei (kostenlos). Die Datei bleibt beim Nutzer: er legt sie selbst ab,
/// z. B. in „Dateien“ oder iCloud Drive. Fundwert lädt sie nirgends hoch.
enum Backup {
    struct Entry: Codable {
        var id: UUID
        var createdAt: Date
        var title: String
        var analysisData: Data?
        var photo: Data?
        var evidenceData: Data?
        var checkedRaw: String
        var stageRaw: Int
        var decisionRaw: String
        var inCollection: Bool
        var askingPrice: Double
        var paidPrice: Double
        var appraisedValue: Double
        var notes: String
        var ownerFacts: String
        var questionsData: Data?
        /// Ab Fassung 2: selbst nachgesehener Wert (fehlt in älteren Dateien).
        var checkedValue: Double?
        /// Ab 4.12.: eigenes Regal (fehlt in älteren Dateien).
        var shelf: String?
        /// Ab 22.12.: eigene Rückmeldung zur Spanne (fehlt in älteren Dateien).
        var valueFeedback: String?
    }

    /// Möbelstück aus dem Bereich Möbel (alle eigenen Angaben, Foto, Einschätzung).
    struct PieceEntry: Codable {
        var id: UUID
        var createdAt: Date
        var title: String
        var analysisData: Data?
        var photo: Data?
        var photoCount: Int
        var decisionRaw: String
        var planRaw: String
        var doItYourself: Bool
        var width: Double
        var height: Double
        var depth: Double
        var ownMaker: String
        var ownEra: String
        var ownNote: String
        var askingPrice: Double
        var channel: String
        var listedAt: Date?
        var soldPrice: Double
        var soldAt: Date?
        var workDone: Bool
        var ownCondition: String
        var ownCost: Double
        var listingEdited: String
        var purchasePrice: Double
        var purchaseDate: Date?
    }

    struct File: Codable {
        var app = "Fundwert"
        var version = 2
        var exportedAt: Date
        var finds: [Entry]
        /// Ab Version 2; fehlt in älteren Sicherungen.
        var pieces: [PieceEntry]?
    }

    static func entry(_ p: Piece) -> PieceEntry {
        PieceEntry(id: p.id, createdAt: p.createdAt, title: p.title, analysisData: p.analysisData, photo: p.photo,
                   photoCount: p.photoCount, decisionRaw: p.decisionRaw, planRaw: p.planRaw, doItYourself: p.doItYourself,
                   width: p.width, height: p.height, depth: p.depth, ownMaker: p.ownMaker, ownEra: p.ownEra,
                   ownNote: p.ownNote, askingPrice: p.askingPrice, channel: p.channel, listedAt: p.listedAt,
                   soldPrice: p.soldPrice, soldAt: p.soldAt, workDone: p.workDone, ownCondition: p.ownCondition,
                   ownCost: p.ownCost, listingEdited: p.listingEdited, purchasePrice: p.purchasePrice,
                   purchaseDate: p.purchaseDate)
    }

    static func entry(_ find: Find) -> Entry {
        Entry(id: find.id, createdAt: find.createdAt, title: find.title, analysisData: find.analysisData,
              photo: find.photo, evidenceData: find.evidenceData, checkedRaw: find.checkedRaw, stageRaw: find.stageRaw,
              decisionRaw: find.decisionRaw, inCollection: find.inCollection, askingPrice: find.askingPrice,
              paidPrice: find.paidPrice, appraisedValue: find.appraisedValue, notes: find.notes, ownerFacts: find.ownerFacts,
              questionsData: find.questionsData, checkedValue: find.checkedValue, shelf: find.shelf,
              valueFeedback: find.valueFeedback)
    }

    static func encode(_ finds: [Find], pieces: [Piece] = [], now: Date = .now) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let file = File(exportedAt: now, finds: finds.map { entry($0) }, pieces: pieces.map { entry($0) })
        return try encoder.encode(file)
    }

    static func decode(_ data: Data) throws -> File {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let file = try decoder.decode(File.self, from: data)
        guard file.app == "Fundwert" else { throw CocoaError(.fileReadCorruptFile) }
        return file
    }

    /// Schreibt die Sicherung in eine Datei zum Teilen oder Ablegen.
    static func write(_ finds: [Find], pieces: [Piece] = [], now: Date = .now) throws -> URL {
        let day = now.formatted(.iso8601.year().month().day())
        let url = try Ablage.file("Estimaro-Sicherung-\(day).json")
        try encode(finds, pieces: pieces, now: now).write(to: url, options: .atomic)
        return url
    }

    /// Fügt Stücke (Fundstücke und Möbel) aus einer Sicherung hinzu, die es noch nicht gibt.
    /// Gibt die Zahl der neuen Stücke zurück.
    @discardableResult
    static func restore(_ file: File, existing: Set<UUID>, into context: ModelContext) -> Int {
        var added = 0
        for e in file.pieces ?? [] where !existing.contains(e.id) {
            guard let data = e.analysisData,
                  let analysis = try? JSONDecoder().decode(FurnitureAppraisal.self, from: data) else { continue }
            let p = Piece(analysis: analysis, photo: e.photo, photoCount: e.photoCount)
            p.id = e.id; p.createdAt = e.createdAt; p.title = e.title; p.decisionRaw = e.decisionRaw
            p.planRaw = e.planRaw; p.doItYourself = e.doItYourself; p.width = e.width; p.height = e.height
            p.depth = e.depth; p.ownMaker = e.ownMaker; p.ownEra = e.ownEra; p.ownNote = e.ownNote
            p.askingPrice = e.askingPrice; p.channel = e.channel; p.listedAt = e.listedAt; p.soldPrice = e.soldPrice
            p.soldAt = e.soldAt; p.workDone = e.workDone; p.ownCondition = e.ownCondition; p.ownCost = e.ownCost
            p.listingEdited = e.listingEdited; p.purchasePrice = e.purchasePrice; p.purchaseDate = e.purchaseDate
            context.insert(p)
            added += 1
        }
        for entry in file.finds where !existing.contains(entry.id) {
            guard let data = entry.analysisData,
                  let analysis = try? JSONDecoder().decode(AntiqueAnalysis.self, from: data) else { continue }
            let find = Find(analysis: analysis, photo: entry.photo, askingPrice: entry.askingPrice)
            find.id = entry.id
            find.createdAt = entry.createdAt
            find.title = entry.title
            find.evidenceData = entry.evidenceData
            find.checkedRaw = entry.checkedRaw
            find.stageRaw = entry.stageRaw
            find.decisionRaw = entry.decisionRaw
            find.inCollection = entry.inCollection
            find.paidPrice = entry.paidPrice
            find.appraisedValue = entry.appraisedValue
            find.notes = entry.notes
            find.ownerFacts = entry.ownerFacts
            find.questionsData = entry.questionsData
            find.checkedValue = entry.checkedValue ?? 0
            find.shelf = entry.shelf ?? ""
            find.valueFeedback = entry.valueFeedback ?? ""
            context.insert(find)
            added += 1
        }
        return added
    }
}
