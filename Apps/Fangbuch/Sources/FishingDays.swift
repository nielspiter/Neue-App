import Foundation
import SwiftData
import CoreTransferable
import UniformTypeIdentifiers

// Angeltage ohne Fang („Schneidertage“), Gewässer-Übersicht und Tabellen-Export.
// Reine Rechenlogik ohne Ansicht, damit die Tests sie prüfen.

/// Ein Angeltag ohne Fang. Zählt für die Erfolgsquote und die Gewässer-Übersicht.
@Model
final class BlankDay {
    var date: Date = Date()
    var water: String = ""
    var note: String = ""

    init(date: Date = .now, water: String = "", note: String = "") {
        self.date = date
        self.water = water.trimmingCharacters(in: .whitespacesAndNewlines)
        self.note = note
    }

    var displayWater: String { water.isEmpty ? T("water.unknown") : water }
}

/// Alle gespeicherten Arten von Einträgen (Speicher der App, „Alle Daten löschen“, Tests).
enum FangbuchStore {
    static let modelTypes: [any PersistentModel.Type] = [Catch.self, BlankDay.self]

    static func deleteAll(in context: ModelContext) {
        try? context.delete(model: Catch.self)
        try? context.delete(model: BlankDay.self)
        try? context.save()
    }
}

enum FishingLog {
    struct DayStats: Equatable {
        /// Alle Angeltage (mit oder ohne Fang).
        let total: Int
        /// Tage mit mindestens einem Fang.
        let withCatch: Int
        /// Anteil der Tage mit Fang, 0 bis 1; `nil` ohne Angeltage.
        var successRate: Double? { total == 0 ? nil : Double(withCatch) / Double(total) }
    }

    /// Angeltage: Tage mit Fang plus eingetragene Tage ohne Fang (ein Tag zählt einmal).
    static func dayStats(catches: [Catch], blanks: [BlankDay], calendar: Calendar = .current) -> DayStats {
        let catchDays = Set(catches.map { calendar.startOfDay(for: $0.date) })
        let blankDays = Set(blanks.map { calendar.startOfDay(for: $0.date) })
        return DayStats(total: catchDays.union(blankDays).count, withCatch: catchDays.count)
    }

    /// Ist heute schon ein Tag ohne Fang eingetragen?
    static func hasBlank(on day: Date, in blanks: [BlankDay], calendar: Calendar = .current) -> Bool {
        blanks.contains { calendar.isDate($0.date, inSameDayAs: day) }
    }

    // MARK: Gewässer

    struct WaterSummary: Identifiable, Equatable {
        var id: String { key }
        let key: String
        let name: String
        let catches: Int
        let days: Int
        let withCatch: Int
        /// Häufigste bestätigte Art an diesem Gewässer.
        let topSpecies: String?
        let lastVisit: Date
        /// Ungefährer Ort (Mittel der gespeicherten, auf etwa 1 km gerundeten Fangorte), sonst `nil`.
        let latitude: Double?
        let longitude: Double?
    }

    /// Eigene Gewässer, zuletzt besuchtes zuerst. Einträge ohne Gewässername bleiben außen vor.
    static func waters(catches: [Catch], blanks: [BlankDay], calendar: Calendar = .current) -> [WaterSummary] {
        func key(_ name: String) -> String { CatchInsights.speciesKey(name) }
        let namedCatches = catches.filter { !key($0.water).isEmpty }
        let namedBlanks = blanks.filter { !key($0.water).isEmpty }
        let keys = Set(namedCatches.map { key($0.water) }).union(namedBlanks.map { key($0.water) })
        return keys.map { waterKey in
            let group = namedCatches.filter { key($0.water) == waterKey }
            let blankGroup = namedBlanks.filter { key($0.water) == waterKey }
            let stats = dayStats(catches: group, blanks: blankGroup, calendar: calendar)
            let counts = Dictionary(group.filter(\.speciesConfirmed).map { ($0.species, 1) }, uniquingKeysWith: +)
            let top = counts.max { $0.value == $1.value ? $0.key > $1.key : $0.value < $1.value }?.key
            let dates = group.map(\.date) + blankGroup.map(\.date)
            let latest = group.max { $0.date < $1.date }
            let name = latest?.water.trimmingCharacters(in: .whitespacesAndNewlines)
                ?? blankGroup.max { $0.date < $1.date }?.water ?? waterKey
            let located = group.compactMap { item -> (Double, Double)? in
                guard let lat = item.latitude, let lon = item.longitude else { return nil }
                return (lat, lon)
            }
            let lat = located.isEmpty ? nil : located.map(\.0).reduce(0, +) / Double(located.count)
            let lon = located.isEmpty ? nil : located.map(\.1).reduce(0, +) / Double(located.count)
            return WaterSummary(key: waterKey, name: name, catches: group.count, days: stats.total, withCatch: stats.withCatch,
                                topSpecies: top, lastVisit: dates.max() ?? .distantPast,
                                latitude: lat.map { ($0 * 100).rounded() / 100 }, longitude: lon.map { ($0 * 100).rounded() / 100 })
        }
        .sorted { $0.lastVisit == $1.lastVisit ? $0.name < $1.name : $0.lastVisit > $1.lastVisit }
    }

    /// Link zu Apple Karten (nur auf Tipp des Nutzers geöffnet).
    static func mapsURL(for water: WaterSummary) -> URL? {
        guard let lat = water.latitude, let lon = water.longitude else { return nil }
        var parts = URLComponents(string: "https://maps.apple.com/")
        parts?.queryItems = [URLQueryItem(name: "ll", value: "\(lat),\(lon)"), URLQueryItem(name: "q", value: water.name)]
        return parts?.url
    }

    // MARK: Tabelle (CSV)

    /// Alle Einträge als Tabelle mit Semikolon (öffnet in Excel und Numbers mit deutschen Einstellungen).
    /// Unbestätigte Art und geschätzte Länge bleiben als solche markiert (Messlatte Nr. 37). Kein Ort, keine Koordinaten.
    static func csv(catches: [Catch], blanks: [BlankDay], calendar: Calendar = .current) -> String {
        let header = [T("csv.date"), T("csv.time"), T("csv.kind"), T("csv.water"), T("csv.species"), T("csv.speciesConfirmed"),
                      T("csv.length"), T("csv.measured"), T("csv.weight"), T("csv.bait"), T("csv.released"), T("csv.note")]
        let yes = T("csv.yes"), no = T("csv.no")
        let dateStyle = Date.FormatStyle(date: .numeric, time: .omitted)
        let timeStyle = Date.FormatStyle(date: .omitted, time: .shortened)
        struct Row { let date: Date; let fields: [String] }
        var rows: [Row] = catches.map { item in
            Row(date: item.date, fields: [
                item.date.formatted(dateStyle), item.date.formatted(timeStyle), T("csv.kind.catch"), item.water,
                item.species, item.speciesConfirmed ? yes : no,
                item.lengthCm > 0 ? number(item.lengthCm) : "", item.lengthMeasured ? yes : no,
                item.weightG > 0 ? String(Int(item.weightG.rounded())) : "",
                item.bait == .other ? "" : item.bait.title, item.released ? yes : no, item.note
            ])
        }
        rows += blanks.map { day in
            Row(date: day.date, fields: [
                day.date.formatted(dateStyle), "", T("csv.kind.blank"), day.water, "", "", "", "", "", "", "", day.note
            ])
        }
        let lines = [header] + rows.sorted { $0.date < $1.date }.map(\.fields)
        return lines.map { $0.map(cell).joined(separator: ";") }.joined(separator: "\r\n") + "\r\n"
    }

    static func number(_ value: Double) -> String {
        let rounded = (value * 2).rounded() / 2
        return rounded.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(rounded)) : rounded.oneDecimal
    }

    /// Ein Feld der Tabelle: mit Anführungszeichen, wenn nötig; Formeln werden entschärft.
    static func cell(_ value: String) -> String {
        var text = value.replacingOccurrences(of: "\r\n", with: " ").replacingOccurrences(of: "\n", with: " ")
        if let first = text.first, "=+-@".contains(first) { text = "'" + text }
        if text.contains(";") || text.contains("\"") {
            return "\"" + text.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return text
    }
}

/// Die Tabelle als Datei zum Teilen.
struct FangbuchTable: Transferable {
    let csv: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .commaSeparatedText) { table in
            // Mit BOM, damit Excel Umlaute richtig liest.
            Data([0xEF, 0xBB, 0xBF]) + Data(table.csv.utf8)
        }
        .suggestedFileName("Fangbuch.csv")
    }

    init(catches: [Catch], blanks: [BlankDay]) {
        csv = FishingLog.csv(catches: catches, blanks: blanks)
    }
}
