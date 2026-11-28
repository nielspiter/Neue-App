import Foundation
import SwiftData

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
    }

    struct File: Codable {
        var app = "Fundwert"
        var version = 1
        var exportedAt: Date
        var finds: [Entry]
    }

    static func entry(_ find: Find) -> Entry {
        Entry(id: find.id, createdAt: find.createdAt, title: find.title, analysisData: find.analysisData,
              photo: find.photo, evidenceData: find.evidenceData, checkedRaw: find.checkedRaw, stageRaw: find.stageRaw,
              decisionRaw: find.decisionRaw, inCollection: find.inCollection, askingPrice: find.askingPrice,
              paidPrice: find.paidPrice, appraisedValue: find.appraisedValue, notes: find.notes, ownerFacts: find.ownerFacts)
    }

    static func encode(_ finds: [Find], now: Date = .now) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(File(exportedAt: now, finds: finds.map(entry)))
    }

    static func decode(_ data: Data) throws -> File {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let file = try decoder.decode(File.self, from: data)
        guard file.app == "Fundwert" else { throw CocoaError(.fileReadCorruptFile) }
        return file
    }

    /// Schreibt die Sicherung in eine Datei zum Teilen oder Ablegen.
    static func write(_ finds: [Find], now: Date = .now) throws -> URL {
        let day = now.formatted(.iso8601.year().month().day())
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Fundwert-Sicherung-\(day).json")
        try encode(finds, now: now).write(to: url, options: .atomic)
        return url
    }

    /// Fügt Stücke aus einer Sicherung hinzu, die es noch nicht gibt. Gibt die Zahl der neuen Stücke zurück.
    @discardableResult
    static func restore(_ file: File, existing: Set<UUID>, into context: ModelContext) -> Int {
        var added = 0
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
            context.insert(find)
            added += 1
        }
        return added
    }
}
