import UIKit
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
        if !selected.isEmpty {
            blocks.append(.heading(T("report.chart.title")))
            blocks.append(.drawing(height: 190, draw: { rect in
                ReportChart(readings: selected, first: first, last: now, target: target).draw(in: rect)
            }))
            blocks.append(.note(target.map { T("report.chart.goal", $0.text) } ?? T("report.chart.span")))
        }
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

/// Das Bild im PDF: jede Messung ein Strich vom unteren bis zum oberen Wert, morgens dunkel, sonst grau, das Ziel gestrichelt.
/// Nur Grautöne, damit es auch ausgedruckt oder gefaxt lesbar bleibt.
struct ReportChart {
    let readings: [ReadingValue]
    let first: Date
    let last: Date
    let target: TargetRange?

    func draw(in rect: CGRect) {
        guard !readings.isEmpty else { return }
        let goals = target.map { [$0.systolicBelow, $0.diastolicBelow] } ?? []
        let high = ((readings.map(\.systolic) + goals).max() ?? 160) + 6
        let low = ((readings.map(\.diastolic) + goals).min() ?? 60) - 6
        let plot = CGRect(x: rect.minX + 28, y: rect.minY + 20, width: rect.width - 60, height: rect.height - 40)
        func y(_ value: Int) -> CGFloat { plot.maxY - plot.height * CGFloat(value - low) / CGFloat(max(high - low, 1)) }

        legend(at: CGPoint(x: plot.minX, y: rect.minY))
        let step = 20
        for value in stride(from: (low + step - 1) / step * step, through: high, by: step) {
            line(from: CGPoint(x: plot.minX, y: y(value)), to: CGPoint(x: plot.maxX, y: y(value)), gray: 0.88, width: 0.5, dash: [])
            text("\(value)", in: CGRect(x: rect.minX, y: y(value) - 6, width: 22, height: 12), size: 8, alignment: .right)
        }
        strokes(in: plot, y: y)
        for goal in goals {
            line(from: CGPoint(x: plot.minX, y: y(goal)), to: CGPoint(x: plot.maxX, y: y(goal)), gray: 0, width: 0.8, dash: [3, 3])
            text("\(goal)", in: CGRect(x: plot.maxX + 5, y: y(goal) - 7, width: 26, height: 14), size: 10, alignment: .left, bold: true)
        }
    }

    private func strokes(in plot: CGRect, y: (Int) -> CGFloat) {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: first)
        let newest = readings.map(\.date).max() ?? last
        let end = max(calendar.startOfDay(for: last), calendar.startOfDay(for: newest))
        let days = max((calendar.dateComponents([.day], from: start, to: end).day ?? 0) + 1, 1)
        let width = plot.width / CGFloat(days)
        let grouped = Dictionary(grouping: readings) { calendar.startOfDay(for: $0.date) }
        // Höchstens sieben Beschriftungen, sonst laufen sie ineinander.
        let labelEvery = max((days + 6) / 7, 1)
        for index in 0..<days {
            guard let day = calendar.date(byAdding: .day, value: index, to: start) else { continue }
            let left = plot.minX + CGFloat(index) * width
            if index % labelEvery == 0, left + 40 <= plot.maxX + 30 {
                let label = day.formatted(.dateTime.day().month(.abbreviated).locale(LanguageChoice.locale))
                text(label, in: CGRect(x: left, y: plot.maxY + 5, width: 60, height: 12), size: 8, alignment: .left)
            }
            let items = (grouped[calendar.startOfDay(for: day)] ?? []).sorted { $0.date < $1.date }
            let pitch = min(11, width * 0.9 / CGFloat(max(items.count, 4)))
            for (position, item) in items.enumerated() {
                let top = y(item.systolic)
                let bar = CGRect(x: left + CGFloat(position) * pitch, y: top,
                                 width: max(pitch * 0.6, 0.4), height: max(y(item.diastolic) - top, 1))
                UIColor(white: item.daypart == .morning ? 0.15 : 0.6, alpha: 1).setFill()
                UIBezierPath(roundedRect: bar, cornerRadius: bar.width / 2).fill()
            }
        }
    }

    private func legend(at point: CGPoint) {
        let hasOther = readings.contains { $0.daypart == .daytime || $0.daypart == .night }
        let light = hasOther ? "\(Daypart.evening.title), \(T("daypart.other"))" : Daypart.evening.title
        swatch(0.15, Daypart.morning.title, at: point)
        swatch(0.6, light, at: CGPoint(x: point.x + 90, y: point.y))
    }

    private func swatch(_ white: CGFloat, _ title: String, at point: CGPoint) {
        UIColor(white: white, alpha: 1).setFill()
        UIBezierPath(roundedRect: CGRect(x: point.x, y: point.y, width: 4, height: 10), cornerRadius: 2).fill()
        text(title, in: CGRect(x: point.x + 9, y: point.y - 1, width: 220, height: 13), size: 9, alignment: .left)
    }

    private func line(from: CGPoint, to: CGPoint, gray: CGFloat, width: CGFloat, dash: [CGFloat]) {
        let path = UIBezierPath()
        path.move(to: from)
        path.addLine(to: to)
        path.lineWidth = width
        if !dash.isEmpty { path.setLineDash(dash, count: dash.count, phase: 0) }
        UIColor(white: gray, alpha: 1).setStroke()
        path.stroke()
    }

    private func text(_ text: String, in rect: CGRect, size: CGFloat, alignment: NSTextAlignment, bold: Bool = false) {
        let style = NSMutableParagraphStyle()
        style.alignment = alignment
        let font = UIFont.monospacedDigitSystemFont(ofSize: size, weight: bold ? .semibold : .regular)
        let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: UIColor.black, .paragraphStyle: style]
        NSAttributedString(string: text, attributes: attributes).draw(in: rect)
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
