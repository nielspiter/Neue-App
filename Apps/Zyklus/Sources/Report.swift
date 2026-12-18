import Foundation
import UIKit
import PhotoCore

/// Bericht für die Frauenärztin: PDF (Kern-`ReportPDF`) und CSV. Verlässt das Gerät nur, wenn die Nutzerin ihn teilt.
enum CycleReport {
    struct Row: Equatable {
        var start: Date
        var cycleLength: Int?
        var periodLength: Int
        var topSymptoms: [Symptom]
        /// Erste Notiz im Zyklus (leer, wenn keine).
        var note: String = ""
    }

    /// Zyklen, neueste zuerst. `limit` = Zahl der Zyklen (nil = alle).
    static func rows(logs: [DayValue], limit: Int?) -> [Row] {
        let spans = CycleMath.spans(fromDays: Set(logs.filter(\.isPeriod).map(\.day)))
        var rows: [Row] = []
        for (i, s) in spans.enumerated() {
            let next = i + 1 < spans.count ? spans[i + 1].start : nil
            let length = next.map { CycleMath.days(from: s.start, to: $0) }
            let end = next ?? CycleMath.add(60, to: s.start)
            var count: [Symptom: Int] = [:]
            var note = ""
            for l in logs.sorted(by: { $0.day < $1.day }) where l.day >= s.start && l.day < end {
                for sym in l.symptoms where sym != .dischargeNone { count[sym, default: 0] += 1 }
                if note.isEmpty { note = l.note.trimmingCharacters(in: .whitespacesAndNewlines) }
            }
            let top = count.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key.rawValue < $1.key.rawValue }.prefix(3).map(\.key)
            rows.append(Row(start: s.start, cycleLength: length, periodLength: s.length, topSymptoms: top, note: note))
        }
        let newestFirst = Array(rows.reversed())
        return limit.map { Array(newestFirst.prefix($0)) } ?? newestFirst
    }

    static func pdf(logs: [DayValue], limit: Int?, today: Date = .now) -> Data {
        let r = rows(logs: logs, limit: limit)
        let spans = CycleMath.spans(fromDays: Set(logs.filter(\.isPeriod).map(\.day)))
        let stats = CycleMath.stats(spans)
        let avgCycle: String = stats.averageCycle.map { T("report.days", $0.oneDecimal) } ?? "–"
        let avgPeriod: String = stats.averagePeriod.map { T("report.days", $0.oneDecimal) } ?? "–"
        let spreadText: String = stats.spread.map { T("report.daysInt", $0) } ?? "–"
        let columns: [ReportTable.Column] = [
            ReportTable.Column(T("report.col.start"), share: 1.2),
            ReportTable.Column(T("report.col.cycle"), share: 0.8, alignment: .right),
            ReportTable.Column(T("report.col.period"), share: 0.8, alignment: .right),
            ReportTable.Column(T("report.col.symptoms"), share: 2.4)
        ]
        let tableRows: [[String]] = r.map { row -> [String] in
            let year = CycleMath.calendar.component(.year, from: row.start)
            let start: String = "\(row.start.dayMonth) \(year)"
            let cycle: String = row.cycleLength.map { "\($0)" } ?? T("report.running")
            return [start, cycle, "\(row.periodLength)", row.topSymptoms.map(\.standaloneTitle).joined(separator: ", ")]
        }
        var blocks: [ReportBlock] = [
            .keyValues([(T("report.avgCycle"), avgCycle), (T("report.avgPeriod"), avgPeriod),
                        (T("report.spread"), spreadText), (T("report.count"), "\(r.count)")]),
            .spacer(8),
            .heading(T("report.cycles")),
            .table(ReportTable(columns: columns, rows: tableRows))
        ]
        let temps = logs.compactMap { l in l.temperature.map { (l.day, $0) } }.suffix(40)
        if !temps.isEmpty {
            blocks += [.spacer(8), .heading(T("report.temps")),
                       .table(ReportTable(columns: [.init(T("report.col.day")), .init(T("report.col.temp"), alignment: .right)],
                                          rows: temps.map { [$0.0.dayMonth, $0.1.twoDecimals + " °C"] }))]
        }
        let doc = ReportPDF(title: T("report.title"), subtitle: T("report.subtitle", today.dayMonth),
                            blocks: blocks, footerNote: T("report.footer"))
        return doc.data()
    }

    /// CSV aller Tage mit Eintrag (Semikolon, Kopf in der gewählten Sprache).
    static func csv(logs: [DayValue]) -> String {
        var lines = [[T("csv.date"), T("csv.period"), T("csv.flow"), T("csv.symptoms"), T("csv.temp"), T("csv.note")].joined(separator: ";")]
        let iso = DateFormatter()
        iso.calendar = CycleMath.calendar
        iso.locale = Locale(identifier: "en_US_POSIX")
        iso.dateFormat = "yyyy-MM-dd"
        for l in logs.sorted(by: { $0.day < $1.day }) {
            let note = l.note.replacingOccurrences(of: ";", with: ",").replacingOccurrences(of: "\n", with: " ")
            lines.append([iso.string(from: l.day), l.isPeriod ? "1" : "0", l.flow?.title ?? "",
                          Symptom.allCases.filter(l.symptoms.contains).map(\.standaloneTitle).joined(separator: ", "),
                          l.temperature.map { $0.twoDecimals } ?? "", note].joined(separator: ";"))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    /// Datei im Zwischenordner zum Teilen.
    static func file(_ data: Data, name: String) -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        try? data.write(to: url, options: .atomic)
        return url
    }
}
