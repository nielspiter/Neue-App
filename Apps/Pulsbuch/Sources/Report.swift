import Foundation
import PhotoCore

/// Bericht für den Arzt (PDF) und Tabelle (CSV). Entsteht auf dem iPhone; verlässt es nur, wenn der Nutzer teilt.
enum DoctorReport {
    static func pdf(readings: [ReadingValue], period: Period, target: TargetRange?, name: String, now: Date = .now) -> Data {
        let selected = Insights.within(readings, days: period.days, now: now).sorted { $0.date < $1.date }
        let first = period.days.map { Insights.start(days: $0, now: now) } ?? selected.first?.date ?? now
        let range = "\(first.shown(date: .numeric, time: .omitted)) – \(now.shown(date: .numeric, time: .omitted))"
        var blocks: [ReportBlock] = []
        var head: [(String, String)] = []
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if !clean.isEmpty { head.append((T("report.name"), clean)) }
        head.append((T("report.range"), range))
        head.append((T("report.target"), target.map { "\($0.text) mmHg" } ?? T("report.target.none")))
        blocks.append(.keyValues(head))
        blocks.append(.heading(T("report.summary")))
        blocks.append(.keyValues(summary(selected, target: target)))
        if period == .week, !selected.isEmpty {
            blocks.append(.heading(T("report.week")))
            blocks.append(.table(weekTable(selected, now: now)))
        }
        blocks.append(.heading(T("report.list")))
        blocks.append(.table(listTable(selected)))
        blocks.append(.spacer(8))
        blocks.append(.note(T("report.disclaimer")))
        return ReportPDF(title: T("report.title"), subtitle: clean.isEmpty ? range : "\(clean) · \(range)",
                         blocks: blocks, footerNote: T("report.footer")).data()
    }

    /// Mittel gesamt und je Tageszeit, Pulsdruck, Anteil im Zielbereich.
    static func summary(_ readings: [ReadingValue], target: TargetRange?) -> [(String, String)] {
        guard let all = Insights.average(readings) else { return [(T("report.avg.all"), T("report.empty"))] }
        var rows = [(T("report.avg.all"), line(all))]
        for part in Daypart.allCases {
            if let average = Insights.average(readings, part) { rows.append((part.title, line(average))) }
        }
        rows.append((T("report.pp"), "\(all.systolic - all.diastolic) mmHg"))
        if let share = Insights.shareInTarget(readings, target: target) {
            rows.append((T("report.inTarget"), "\(Int((share * 100).rounded())) %"))
        }
        return rows
    }

    private static func line(_ average: Average) -> String {
        var parts = ["\(average.text) mmHg"]
        if average.pulse > 0 { parts.append(T("today.pulse", average.pulse)) }
        parts.append(TN("count.readings", average.count))
        return parts.joined(separator: " · ")
    }

    /// Messwoche: je Tag alle Werte morgens und abends nebeneinander, so wie im Blutdruckpass.
    static func weekTable(_ readings: [ReadingValue], now: Date) -> ReportTable {
        let rows = Insights.week(readings, now: now).map { item -> [String] in
            let day = readings.filter { Calendar.current.isDate($0.date, inSameDayAs: item.day) }
            func cell(_ part: Daypart) -> String {
                let values = day.filter { $0.daypart == part }.map(\.pressure)
                return values.isEmpty ? "–" : values.joined(separator: ", ")
            }
            return [item.day.weekdayDay, cell(.morning), cell(.evening)]
        }
        return ReportTable(columns: [
            .init(T("report.col.date"), share: 1), .init(Daypart.morning.title, share: 1.6), .init(Daypart.evening.title, share: 1.6)
        ], rows: rows)
    }

    private static func listTable(_ readings: [ReadingValue]) -> ReportTable {
        let rows = readings.reversed().map { r -> [String] in
            [r.date.shown(date: .numeric, time: .omitted), r.date.shown(date: .omitted, time: .shortened),
             r.pressure, r.hasPulse ? "\(r.pulse)" : "–", Insights.details(r)]
        }
        return ReportTable(columns: [
            .init(T("report.col.date"), share: 1.1), .init(T("report.col.time"), share: 0.8),
            .init(T("report.col.bp"), share: 1.2, alignment: .right), .init(T("report.col.pulse"), share: 0.7, alignment: .right),
            .init(T("report.col.notes"), share: 2.4)
        ], rows: rows)
    }
}

/// Dateien zum Teilen. Sie liegen in einem eigenen Ordner, sind bei gesperrtem iPhone verschlüsselt und werden nach dem
/// Teilen wieder gelöscht.
enum ShareFiles {
    static var folder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("teilen", isDirectory: true) }

    static func write(_ data: Data, name: String) throws -> URL {
        clear()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let url = folder.appendingPathComponent(name)
        try data.write(to: url, options: [.atomic, .completeFileProtection])
        return url
    }

    static func clear() {
        try? FileManager.default.removeItem(at: folder)
    }
}
