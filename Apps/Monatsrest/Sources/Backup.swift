import Foundation
import PhotoCore

/// Sicherung: eine Datei mit Buchungen, Töpfen, Fixkosten, eigenen Kategorien und Einstellungen. Bon-Fotos sind nicht dabei.
struct Backup: Codable {
    static let kind = "quedo-sicherung"

    var kind = Backup.kind
    /// 2 = mit eigenen Kategorien; ohne sie bleibt es 1, damit auch ältere Fassungen der App die Datei lesen.
    var version = 1
    var created: Date
    var data: BudgetStore.Snapshot
    /// Beim Einlesen waren einzelne Einträge nicht lesbar; steht nicht in der Datei.
    var isPartial = false

    private enum CodingKeys: String, CodingKey { case kind, version, created, data }

    enum Failure: Error { case notABackup, newer }

    func encoded() throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(self)
    }

    static func decode(_ raw: Data) throws -> Backup {
        struct Head: Decodable {
            let kind: String
            let version: Int
        }
        guard let head = try? JSONDecoder().decode(Head.self, from: raw), head.kind == Backup.kind else { throw Failure.notABackup }
        guard head.version <= 2 else { throw Failure.newer }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let loss = DecodeLoss()
        decoder.userInfo[DecodeLoss.key] = loss
        guard var backup = try? decoder.decode(Backup.self, from: raw) else { throw Failure.notABackup }
        backup.isPartial = loss.count > 0
        return backup
    }
}

/// Dateien zum Teilen. Sie liegen nur so lange im Zwischenspeicher, wie das Teilen-Blatt offen ist.
enum ExportFile {
    static var folder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("export", isDirectory: true) }

    static func write(_ raw: Data, name: String) -> URL? {
        let url = folder.appendingPathComponent(name)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try raw.write(to: url, options: [.atomic, .completeFileProtection])
            return url
        } catch {
            return nil
        }
    }

    static func clear() {
        try? FileManager.default.removeItem(at: folder)
        // Die frühere Fassung ließ ihre Tabelle hier liegen.
        try? FileManager.default.removeItem(at: FileManager.default.temporaryDirectory.appendingPathComponent("Quedo.csv"))
    }
}

extension BudgetStore {
    /// Tabelle aller Buchungen. Mit Dezimalkomma trennt das Semikolon, sonst das Komma: So öffnen Tabellenprogramme
    /// die Beträge der jeweiligen Sprache als Zahl.
    func csv(locale: Locale = MRLanguage.locale, calendar: Calendar = .current) -> String {
        let comma = locale.decimalSeparator == ","
        let separator = comma ? ";" : ","
        func line(_ fields: [String]) -> String {
            fields.map { "\"" + $0.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }.joined(separator: separator) + "\r\n"
        }
        var out = line([T("csv.date"), T("csv.amount"), T("csv.currency"), T("csv.category"), T("csv.merchant"), T("csv.note")])
        for e in data.entries.sorted(by: { $0.date > $1.date }) {
            let c = calendar.dateComponents([.year, .month, .day], from: e.date)
            let day = String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
            var amount = String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), e.signed.double)
            if comma { amount = amount.replacingOccurrences(of: ".", with: ",") }
            out += line([day, amount, data.currency, e.category.title, e.merchant, e.note])
        }
        return out
    }

    func backup() -> Backup { Backup(version: data.ownCategories.isEmpty ? 1 : 2, created: now(), data: data) }

    /// Dateiname mit Tag, z. B. „Quedo-2026-12-23.csv“.
    func exportName(_ ending: String, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: now())
        return String(format: "Quedo-%04d-%02d-%02d.", c.year ?? 0, c.month ?? 0, c.day ?? 0) + ending
    }
}
