import Foundation
import PhotoCore

/// Bericht für den Arzt (PDF) und Tabelle (CSV). Entsteht auf dem iPhone; verlässt es nur, wenn der Nutzer teilt.
enum DoctorReport {
    static func pdf(readings: [ReadingValue], period: Period, target: TargetRange?, name: String, now: Date = .now) -> Data {
        let selected = Insights.within(readings, days: period.days, now: now).sorted { $0.date < $1.date }
        let first = selected.first?.date ?? now
        let range = "\(first.formatted(date: .numeric, time: .omitted)) – \(now.formatted(date: .numeric, time: .omitted))"
        var blocks: [ReportBlock] = []
        var head: [(String, String)] = []
        if !name.isEmpty { head.append((T("report.name"), name)) }
        head.append((T("report.range"), range))
        head.append((T("report.target"), target?.text ?? T("report.target.none")))
        blocks.append(.keyValues(head))
        blocks.append(.heading(T("report.summary")))
        let all = Insights.average(selected)
        let me = Insights.morningEvening(selected, days: period.days ?? 100_000, now: now)
        var summary: [(String, String)] = []
        if let all { summary.append((T("report.avg.all"), "\(all.text) mmHg · \(T("unit.pulse.short")) \(all.pulse) · \(all.count) \(T("report.values"))")) }
        if let m = me.morning { summary.append((T("daypart.morning"), "\(m.text) mmHg · \(m.count) \(T("report.values"))")) }
        if let e = me.evening { summary.append((T("daypart.evening"), "\(e.text) mmHg · \(e.count) \(T("report.values"))")) }
        if let share = Insights.shareInTarget(selected, target: target) {
            summary.append((T("report.inTarget"), "\(Int((share * 100).rounded())) %"))
        }
        if summary.isEmpty { summary.append((T("report.avg.all"), T("report.empty"))) }
        blocks.append(.keyValues(summary))
        blocks.append(.heading(T("report.list")))
        let rows = selected.reversed().map { r -> [String] in
            [r.date.formatted(date: .numeric, time: .omitted), r.date.formatted(date: .omitted, time: .shortened),
             "\(r.systolic)/\(r.diastolic)", "\(r.pulse)",
             ReadingTag.allCases.filter(r.tags.contains).map(\.title).joined(separator: ", ") + (r.note.isEmpty ? "" : " · \(r.note)")]
        }
        blocks.append(.table(ReportTable(columns: [
            .init(T("report.col.date"), share: 1.1), .init(T("report.col.time"), share: 0.7),
            .init(T("report.col.bp"), share: 1, alignment: .right), .init(T("report.col.pulse"), share: 0.6, alignment: .right),
            .init(T("report.col.notes"), share: 2.6)
        ], rows: rows)))
        blocks.append(.spacer(8))
        blocks.append(.note(T("report.disclaimer")))
        return ReportPDF(title: T("report.title"), subtitle: range, blocks: blocks, footerNote: T("report.footer")).data()
    }

    /// Datei im Zwischenspeicher, damit „Teilen“ sie mit Namen anbietet.
    static func file(_ data: Data, name: String) -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        try? data.write(to: url, options: .atomic)
        return url
    }
}
