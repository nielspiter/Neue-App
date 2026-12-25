import UIKit
import PhotoCore

/// Bericht für den Arzt (PDF) und Tabelle (CSV). Entsteht auf dem iPhone; verlässt es nur, wenn der Nutzer teilt.
enum DoctorReport {
    static func pdf(readings: [ReadingValue], period: Period, target: TargetRange?, name: String, now: Date = AppClock.now) -> Data {
        let selected = Insights.within(readings, days: period.days, now: now).sorted { $0.date < $1.date }
        let first = period.days.map { Insights.start(days: $0, now: now) } ?? selected.first?.date ?? now
        let range = Self.range(from: first, to: now)
        var blocks: [ReportBlock] = []
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        blocks.append(.heading(T("report.summary")))
        blocks.append(.keyValues(summary(selected, target: target)))
        if !selected.isEmpty {
            blocks.append(.heading(T("report.chart.title")))
            blocks.append(.drawing(height: 170, draw: { rect in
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
        var report = ReportPDF(title: T("report.title"), subtitle: clean.isEmpty ? range : "\(clean) · \(range)",
                               blocks: blocks, footerNote: T("report.footer"))
        // Eine Tabelle beginnt mit mindestens drei Zeilen unter ihrer Überschrift, sonst auf der nächsten Seite.
        report.leadingRows = 3
        return report.data()
    }

    /// „4. bis 10. Dezember 2026“ in der gewählten Sprache.
    static func range(from first: Date, to last: Date) -> String {
        let style = Date.IntervalFormatStyle(date: .long, time: .omitted, locale: LanguageChoice.locale)
        return (min(first, last)..<max(first, last)).formatted(style)
    }

    /// Mittel gesamt und je Tageszeit, Pulsdruck, Ziel und Anteil im Ziel.
    static func summary(_ readings: [ReadingValue], target: TargetRange?) -> [(String, String)] {
        guard let all = Insights.average(readings) else { return [(T("report.avg.all"), T("report.empty"))] }
        var rows = [(T("report.avg.all"), line(all, target: target))]
        for part in Daypart.allCases {
            if let average = Insights.average(readings, part) { rows.append((part.title, line(average, target: target))) }
        }
        // Aus den gezeigten Zahlen, damit „oben minus unten“ nachzurechnen ist.
        let shown = all.shown(target)
        rows.append((T("report.pp"), "\(shown.systolic - shown.diastolic) mmHg"))
        rows.append((T("report.target"), target.map { "\($0.text) mmHg" } ?? T("report.target.none")))
        if let share = Insights.shareInTarget(readings, target: target) {
            rows.append((T("report.inTarget"), "\(Int((share * 100).rounded())) %"))
        }
        return rows
    }

    private static func line(_ average: Average, target: TargetRange?) -> String {
        var parts = ["\(average.shown(target).text) mmHg"]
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

/// Das Bild im PDF: jede Messung ein Strich vom unteren bis zum oberen Wert, morgens dunkel, sonst grau, das Ziel gepunktet. Die Länge ist
/// immer der echte Wert, kein Ende wird gedehnt oder gekürzt. Nicht im Ziel: ein Pfeil über dem Strich. Noch offen: leerer Umriss, ausgelassen:
/// kurzer Strich. Nur Grautöne, damit es auch ausgedruckt oder gefaxt lesbar bleibt.
struct ReportChart {
    let readings: [ReadingValue]
    let first: Date
    let last: Date
    let target: TargetRange?

    /// Skala: alle Messungen und das Ziel, mit Luft für die Pfeile.
    func draw(in rect: CGRect) {
        guard !readings.isEmpty else { return }
        let goals = target.map { [$0.systolicBelow, $0.diastolicBelow] } ?? []
        let high = ((readings.map(\.systolic) + goals).max() ?? 160) + 8
        let low = ((readings.map(\.diastolic) + goals).min() ?? 60) - 6
        let plot = CGRect(x: rect.minX + 28, y: rect.minY + 20, width: rect.width - 90, height: rect.height - 40)
        func y(_ value: Double) -> CGFloat { plot.maxY - plot.height * CGFloat(value - Double(low)) / CGFloat(max(high - low, 1)) }

        legend(at: CGPoint(x: plot.minX, y: rect.minY))
        if goals.isEmpty {
            let step = 20
            for value in stride(from: (low + step - 1) / step * step, through: high, by: step) {
                line(from: CGPoint(x: plot.minX, y: y(Double(value))), to: CGPoint(x: plot.maxX, y: y(Double(value))), gray: 0.88, width: 0.5, dash: [])
                text("\(value)", in: CGRect(x: rect.minX, y: y(Double(value)) - 6, width: 22, height: 12), size: 9, alignment: .right)
            }
        }
        strokes(in: plot, y: y)
        for goal in goals {
            line(from: CGPoint(x: plot.minX, y: y(Double(goal))), to: CGPoint(x: plot.maxX, y: y(Double(goal))), gray: 0.35, width: 1, dash: [0.1, 3])
            // Unter der Linie, wo die Messung liegen soll.
            text(T("goal.short", goal), in: CGRect(x: plot.maxX + 5, y: y(Double(goal)) + 1, width: 58, height: 13), size: 9, alignment: .left, bold: true)
        }
    }

    private func strokes(in plot: CGRect, y: (Double) -> CGFloat) {
        // Offene Umrisse enden kurz vor den Ziellinien, sonst sähen sie aus wie zu hohe Werte.
        let limits = target.map { (y(Double($0.systolicBelow)) + 3, y(Double($0.diastolicBelow)) - 3) }
        let open = limits.flatMap { $0.1 - $0.0 > 20 ? CGRect(x: plot.minX, y: $0.0, width: plot.width, height: $0.1 - $0.0) : nil }
            ?? plot.insetBy(dx: 0, dy: plot.height * 0.15)
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: first)
        let newest = readings.map(\.date).max() ?? last
        let end = max(calendar.startOfDay(for: last), calendar.startOfDay(for: newest))
        let days = max((calendar.dateComponents([.day], from: start, to: end).day ?? 0) + 1, 1)
        let width = plot.width / CGFloat(days)
        let grouped = Dictionary(grouping: readings) { calendar.startOfDay(for: $0.date) }
        // Eine Woche mit Wochentagen, sonst höchstens sieben Daten, damit nichts ineinanderläuft.
        let isWeek = days <= 7
        let labelEvery = max((days + 6) / 7, 1)
        for index in 0..<days {
            guard let day = calendar.date(byAdding: .day, value: index, to: start) else { continue }
            let left = plot.minX + CGFloat(index) * width
            let slots = Self.slots(grouped[calendar.startOfDay(for: day)] ?? [], fillsGaps: isWeek)
            let nights = slots.compactMap { $0 }.filter { $0.daypart == .night }.count
            let pitch = min(11, width * 0.9 / CGFloat(max(slots.count, 4)))
            let bar = max(pitch * 0.5, 0.4)
            if isWeek {
                text(day.weekdayShort, in: CGRect(x: left - 10, y: plot.maxY + 5, width: 4 * pitch + 14, height: 13), size: 9, alignment: .center)
            } else if index % labelEvery == 0, left + 40 <= plot.maxX + 30 {
                let label = day.formatted(.dateTime.day().month(.abbreviated).locale(LanguageChoice.locale))
                text(label, in: CGRect(x: left, y: plot.maxY + 5, width: 60, height: 13), size: 9, alignment: .left)
            }
            for (position, slot) in slots.enumerated() {
                let x = left + CGFloat(position) * pitch
                guard let item = slot else {
                    // Leere Plätze morgens liegen immer unter den ersten zwei nach den Messungen nachts.
                    gap(isOpen: Insights.isOpen(position - nights < 2 ? .morning : .evening, on: day, now: last), x: x, width: bar, in: open)
                    continue
                }
                let span = BarSpan(systolic: item.systolic, diastolic: item.diastolic, width: bar, target: target, y: y)
                UIColor(white: item.daypart == .morning ? 0.15 : 0.6, alpha: 1).setFill()
                UIBezierPath(roundedRect: CGRect(x: x, y: span.top, width: bar, height: span.height), cornerRadius: bar / 2).fill()
                if span.isOver { arrow(x: x + bar / 2, bottom: span.top - 2, size: max(min(pitch * 0.9, 6), 2.2)) }
            }
        }
    }

    /// Messungen eines Tages in ihrer Reihenfolge. In der Woche hat jeder Tag zwei Plätze morgens und zwei abends; `nil` = fehlt.
    static func slots(_ readings: [ReadingValue], fillsGaps: Bool) -> [ReadingValue?] {
        let sorted = readings.sorted { $0.date < $1.date }
        guard fillsGaps else { return sorted }
        func part(_ part: Daypart, wanted: Int) -> [ReadingValue?] {
            let found: [ReadingValue?] = sorted.filter { $0.daypart == part }
            return found + [ReadingValue?](repeating: nil, count: max(wanted - found.count, 0))
        }
        return part(.night, wanted: 0) + part(.morning, wanted: 2) + part(.daytime, wanted: 0) + part(.evening, wanted: 2)
    }

    private func gap(isOpen: Bool, x: CGFloat, width: CGFloat, in plot: CGRect) {
        let path: UIBezierPath
        if isOpen {
            path = UIBezierPath(roundedRect: CGRect(x: x + 0.4, y: plot.minY, width: width - 0.8, height: plot.height),
                                cornerRadius: (width - 0.8) / 2)
        } else {
            path = UIBezierPath()
            path.move(to: CGPoint(x: x, y: plot.midY))
            path.addLine(to: CGPoint(x: x + width, y: plot.midY))
        }
        path.lineWidth = 0.8
        UIColor(white: 0.5, alpha: 1).setStroke()
        path.stroke()
    }

    /// Pfeil nach oben: nicht im Ziel.
    private func arrow(x: CGFloat, bottom: CGFloat, size: CGFloat) {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: x, y: bottom))
        path.addLine(to: CGPoint(x: x, y: bottom - size))
        path.move(to: CGPoint(x: x - size / 2, y: bottom - size * 0.55))
        path.addLine(to: CGPoint(x: x, y: bottom - size))
        path.addLine(to: CGPoint(x: x + size / 2, y: bottom - size * 0.55))
        path.lineWidth = max(size * 0.17, 0.4)
        path.lineCapStyle = .round
        path.lineJoinStyle = .round
        UIColor.black.setStroke()
        path.stroke()
    }

    private func legend(at point: CGPoint) {
        let hasOther = readings.contains { $0.daypart == .daytime || $0.daypart == .night }
        let light = hasOther ? "\(Daypart.evening.title), \(T("daypart.other"))" : Daypart.evening.title
        swatch(0.15, Daypart.morning.title, at: point)
        swatch(0.6, light, at: CGPoint(x: point.x + 90, y: point.y))
        guard target != nil else { return }
        // Auf der Breite eines A4-Blatts ist rechts Platz, auch neben „Abends, Andere Zeit“.
        arrow(x: point.x + 263, bottom: point.y + 10, size: 7)
        text(T("today.notunder"), in: CGRect(x: point.x + 272, y: point.y - 1, width: 180, height: 13), size: 9, alignment: .left)
    }

    private func swatch(_ white: CGFloat, _ title: String, at point: CGPoint) {
        UIColor(white: white, alpha: 1).setFill()
        UIBezierPath(roundedRect: CGRect(x: point.x, y: point.y, width: 4, height: 10), cornerRadius: 2).fill()
        text(title, in: CGRect(x: point.x + 9, y: point.y - 1, width: 160, height: 13), size: 9, alignment: .left)
    }

    private func line(from: CGPoint, to: CGPoint, gray: CGFloat, width: CGFloat, dash: [CGFloat]) {
        let path = UIBezierPath()
        path.move(to: from)
        path.addLine(to: to)
        path.lineWidth = width
        path.lineCapStyle = dash.isEmpty ? .butt : .round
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
