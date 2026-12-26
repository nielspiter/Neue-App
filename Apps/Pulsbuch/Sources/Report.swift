import UIKit
import PhotoCore

/// Bericht für den Arzt (PDF) und Tabelle (CSV). Entsteht auf dem iPhone; verlässt es nur, wenn der Nutzer teilt.
enum DoctorReport {
    static func pdf(readings: [ReadingValue], period: Period, target: TargetRange?, name: String, born: Date? = nil,
                    now: Date = AppClock.now) -> Data {
        let selected = Insights.within(readings, days: period.days, now: now).sorted { $0.date < $1.date }
        let days = Insights.chartDays(selected, period: period, now: now)
        var blocks: [ReportBlock] = []
        // Wem das Blatt gehört. Ohne Angabe bleibt eine Linie zum Ausfüllen von Hand.
        blocks.append(.drawing(height: 28, draw: { ReportHead.person(name: name, born: born, in: $0) }))
        if selected.isEmpty {
            blocks.append(.keyValues([(T("report.avg.every"), T("report.empty"))]))
        } else {
            blocks.append(.drawing(height: 98, draw: { ReportHead.means(selected, target: target, in: $0) }))
            blocks.append(.heading(T("report.chart.title")))
            let chart = ReportChart(readings: selected, first: days.first, count: days.count, target: target)
            blocks.append(.drawing(height: chart.height, draw: { chart.draw(in: $0) }))
            if let target { blocks.append(.drawing(height: 20, draw: { ReportChart.legend(target, in: $0) })) }
            blocks.append(.note(target.map { T("report.chart.goal", $0.text) } ?? T("report.chart.span")))
            blocks.append(.keyValues(summary(selected, target: target)))
        }
        if period == .week, !selected.isEmpty {
            blocks.append(.heading(T("report.week")))
            blocks.append(.table(weekTable(selected, now: now)))
        }
        blocks.append(.heading(T("report.list")))
        blocks.append(.table(listTable(selected, target: target)))
        blocks.append(.spacer(8))
        blocks.append(.note(T("report.disclaimer")))
        var report = ReportPDF(title: T("report.title"), subtitle: range(from: days.first, to: now), blocks: blocks, footerNote: T("report.footer"))
        // Eine Tabelle beginnt mit mindestens drei Zeilen unter ihrer Überschrift, sonst auf der nächsten Seite.
        report.leadingRows = 3
        return report.data()
    }

    /// „4. bis 10. Dezember 2026“ in der gewählten Sprache.
    static func range(from first: Date, to last: Date) -> String {
        let style = Date.IntervalFormatStyle(date: .long, time: .omitted, locale: LanguageChoice.locale)
        return (min(first, last)..<max(first, last)).formatted(style)
    }

    /// Mittel aller Messungen, Pulsdruck und Anteil im Ziel. Morgens und abends stehen groß darüber, andere Tageszeiten hier.
    static func summary(_ readings: [ReadingValue], target: TargetRange?) -> [(String, String)] {
        guard let all = Insights.average(readings) else { return [(T("report.avg.every"), T("report.empty"))] }
        var rows = [(T("report.avg.every"), line(all, target: target))]
        for part in [Daypart.daytime, .night] {
            if let average = Insights.average(readings, part) { rows.append((part.title, line(average, target: target))) }
        }
        // Aus den gezeigten Zahlen, damit „oben minus unten“ nachzurechnen ist.
        let shown = all.shown(target)
        rows.append((T("report.pp"), "\(shown.systolic - shown.diastolic) mmHg"))
        if let target, let share = Insights.shareInTarget(readings, target: target) {
            let hits = Insights.countInTarget(readings, target: target)
            let percent = share.formatted(.percent.precision(.fractionLength(0)).locale(LanguageChoice.locale))
            rows.append((T("report.inTarget"), T("report.inTarget.value", hits, readings.count, percent)))
            if hits < readings.count { rows.append((T("report.mark", missedMark), T("report.mark.text"))) }
        }
        return rows
    }

    /// Steht in der Tabelle vor jeder Messung, die nicht im Ziel ist; auch auf einem Schwarzweiß-Ausdruck zu sehen.
    static let missedMark = "●"

    static func pressure(_ reading: ReadingValue, target: TargetRange?) -> String {
        guard let target, !target.contains(reading) else { return reading.pressure }
        return "\(missedMark)\u{00A0}\(reading.pressure)"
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

    private static func listTable(_ readings: [ReadingValue], target: TargetRange?) -> ReportTable {
        let rows = readings.reversed().map { r -> [String] in
            [r.date.shown(date: .numeric, time: .omitted), r.date.shown(date: .omitted, time: .shortened),
             pressure(r, target: target), r.hasPulse ? "\(r.pulse)" : "–", Insights.details(r)]
        }
        return ReportTable(columns: [
            .init(T("report.col.date"), share: 1.1), .init(T("report.col.time"), share: 0.8),
            .init(T("report.col.bp"), share: 1.2, alignment: .right), .init(T("report.col.pulse"), share: 0.7, alignment: .right),
            .init(T("report.col.notes"), share: 2.4)
        ], rows: rows)
    }
}

/// Schrift und Linien für die Zeichnungen im PDF.
private enum Ink {
    static let gray = UIColor.darkGray

    static func attributes(_ size: CGFloat, _ weight: UIFont.Weight, _ color: UIColor) -> [NSAttributedString.Key: Any] {
        [.font: UIFont.monospacedDigitSystemFont(ofSize: size, weight: weight), .foregroundColor: color]
    }

    static func width(_ text: String, _ size: CGFloat, _ weight: UIFont.Weight = .regular) -> CGFloat {
        ceil((text as NSString).size(withAttributes: attributes(size, weight, .black)).width)
    }

    /// Eine Zeile auf ihrer Grundlinie. Ist sie breiter als `room`, wird sie kleiner.
    static func text(_ text: String, x: CGFloat, baseline: CGFloat, size: CGFloat, weight: UIFont.Weight = .regular, color: UIColor = .black,
                     room: CGFloat = .infinity, isRight: Bool = false) {
        let full = width(text, size, weight)
        let own = full > room ? size * room / full : size
        let left = isRight ? x - min(full, room) : x
        let font = UIFont.monospacedDigitSystemFont(ofSize: own, weight: weight)
        (text as NSString).draw(at: CGPoint(x: left, y: baseline - font.ascender), withAttributes: attributes(own, weight, color))
    }

    static func line(from: CGFloat, to: CGFloat, y: CGFloat, white: CGFloat, width: CGFloat, dash: [CGFloat] = []) {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: from, y: y))
        path.addLine(to: CGPoint(x: to, y: y))
        path.lineWidth = width
        path.lineCapStyle = dash.isEmpty ? .butt : .round
        if !dash.isEmpty { path.setLineDash(dash, count: dash.count, phase: 0) }
        UIColor(white: white, alpha: 1).setStroke()
        path.stroke()
    }

    /// Dieselben zwei getrennten Zielzonen wie auf dem Bildschirm, in Hellgrau: klare Oberkante, nach unten offen.
    static func zones(_ zones: GoalZones, from: CGFloat, to: CGFloat) {
        for (top, bottom) in [(zones.upper, zones.upperEnd), (zones.lower, zones.bottom)] {
            let rect = CGRect(x: from, y: top, width: to - from, height: bottom - top)
            let tint = UIColor(white: 0.88, alpha: 1).cgColor
            let colors = [tint, tint, UIColor(white: 1, alpha: 1).cgColor] as CFArray
            let stops: [CGFloat] = [0, GoalZones.solid, 1]
            if let context = UIGraphicsGetCurrentContext(), let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceGray(), colors: colors, locations: stops) {
                context.saveGState()
                context.clip(to: rect)
                context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: top), end: CGPoint(x: 0, y: bottom), options: [])
                context.restoreGState()
            }
            UIColor(white: 0.5, alpha: 1).setFill()
            UIBezierPath(rect: CGRect(x: from, y: top, width: rect.width, height: 0.7)).fill()
        }
    }

    /// Derselbe Strich wie auf dem Bildschirm, in Grautönen, ein Ende außerhalb seiner Zielzone in Himbeere, mit Fuge.
    static func stroke(_ span: BarSpan, x: CGFloat, white: CGFloat) {
        let over = UIColor(red: 0xC2 / 255, green: 0x25 / 255, blue: 0x5C / 255, alpha: 1)
        for piece in span.outlines(x: x) {
            (piece.isOver ? over : UIColor(white: white, alpha: 1)).setFill()
            UIBezierPath(cgPath: piece.path).fill()
        }
        // Eine Woche hat breite Striche: Dort zeigt auch im PDF ein Pfeil, dass das untere Ende über seiner Grenze steht.
        guard let place = span.arrow else { return }
        let arrow = UIBezierPath(cgPath: ArrowPath.make(place.offsetBy(dx: x, dy: 0)))
        arrow.lineWidth = span.arrowLine
        arrow.lineCapStyle = .round
        arrow.lineJoinStyle = .round
        UIColor.white.setStroke()
        arrow.stroke()
    }
}

private extension Daypart {
    /// Grauton im PDF.
    var white: CGFloat { self == .morning ? 0.15 : 0.6 }
}

/// Kopf des PDF: wem es gehört, die zwei Mittel und das Ziel.
enum ReportHead {
    /// Name und Geburtsdatum stehen nur da, wenn der Nutzer sie eingetragen hat. Sonst eine Linie zum Ausfüllen.
    static func person(name: String, born: Date?, in rect: CGRect) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        field(T("report.name"), clean, from: rect.minX, to: rect.minX + 310, baseline: rect.minY + 18)
        field(T("report.born"), born?.shown(date: .numeric, time: .omitted) ?? "", from: rect.minX + 330, to: rect.maxX, baseline: rect.minY + 18)
    }

    private static func field(_ label: String, _ value: String, from: CGFloat, to: CGFloat, baseline: CGFloat) {
        Ink.text(label, x: from, baseline: baseline, size: 9, color: Ink.gray)
        let start = from + Ink.width(label, 9) + 8
        if value.isEmpty {
            Ink.line(from: start, to: to, y: baseline + 2, white: 0.45, width: 0.7)
        } else {
            Ink.text(value, x: start, baseline: baseline, size: 11, weight: .semibold, room: to - start)
        }
    }

    static func means(_ readings: [ReadingValue], target: TargetRange?, in rect: CGRect) {
        for (index, part) in [Daypart.morning, .evening].enumerated() {
            column(part, readings, target: target, x: rect.minX + CGFloat(index) * 185, y: rect.minY)
        }
        let x = rect.minX + 370
        let room = rect.maxX - x
        Ink.text(T("report.target"), x: x, baseline: rect.minY + 9, size: 10, weight: .semibold, room: room)
        guard let target else { return Ink.text(T("report.target.none"), x: x, baseline: rect.minY + 41, size: 12, room: room) }
        Ink.text(target.text, x: x, baseline: rect.minY + 41, size: 20, room: room)
        Ink.text("mmHg", x: x, baseline: rect.minY + 66, size: 9, color: Ink.gray)
    }

    private static func column(_ part: Daypart, _ readings: [ReadingValue], target: TargetRange?, x: CGFloat, y: CGFloat) {
        let room: CGFloat = 175
        UIColor(white: part.white, alpha: 1).setFill()
        UIBezierPath(roundedRect: CGRect(x: x, y: y, width: 4, height: 11), cornerRadius: 2).fill()
        Ink.text(T(part == .morning ? "report.avg.morning" : "report.avg.evening"), x: x + 10, baseline: y + 9, size: 10, weight: .semibold, room: room - 10)
        guard let mean = Insights.average(readings, part) else {
            return Ink.text(T("history.nothing"), x: x, baseline: y + 41, size: 12, color: Ink.gray, room: room)
        }
        Ink.text(mean.shown(target).text, x: x - 1, baseline: y + 49, size: 40, weight: .light, room: room)
        let details = ["mmHg", mean.pulse > 0 ? T("today.pulse", mean.pulse) : "", TN("count.readings", mean.count)].filter { !$0.isEmpty }
        Ink.text(details.joined(separator: ", "), x: x, baseline: y + 66, size: 9, color: Ink.gray, room: room)
        guard let target else { return }
        let days = Insights.daysText(Insights.daysInTarget(readings, part, target: target)).replacingOccurrences(of: "\n", with: " ")
        Ink.text(days, x: x, baseline: y + 79, size: 9, room: room)
    }
}

/// Das Bild im PDF, dasselbe wie im Bericht auf dem Bildschirm: je Tageszeit ein Band, je Tag ein Strich, das Mittel dieser Tageszeit.
/// Zwei helle Flächen sind das Ziel; Himbeere ist ein Ende, das nicht in seiner Fläche liegt. Jede einzelne Messung nennt die Tabelle darunter.
struct ReportChart {
    let readings: [ReadingValue]
    let first: Date
    let count: Int
    let target: TargetRange?

    private static let space: CGFloat = 20
    private static let dates: CGFloat = 20
    private static let left: CGFloat = 52
    private static let right: CGFloat = 33

    /// Nur gemessene Tageszeiten, keine fällt weg.
    var parts: [Daypart] { [.night, .morning, .daytime, .evening].filter { part in readings.contains { $0.daypart == part } } }
    private var row: CGFloat { parts.count > 2 ? 48 : 66 }
    var height: CGFloat { CGFloat(parts.count) * row + CGFloat(max(parts.count - 1, 0)) * Self.space + Self.dates }

    func draw(in rect: CGRect) {
        let bands = parts.map { (part: $0, means: Insights.dailyMeans(readings, $0, first: first, count: count)) }
        let plan = BandLayout(bands.flatMap { $0.means.compactMap { $0 } }, target: target, count: count,
                              width: rect.width - Self.left - Self.right, height: row)
        for (index, band) in bands.enumerated() {
            let place = CGPoint(x: rect.minX + Self.left, y: rect.minY + CGFloat(index) * (row + Self.space))
            Ink.text(band.part.title, x: rect.minX, baseline: place.y + row / 2 + 3, size: 9, weight: .semibold, room: Self.left - 8)
            let spans = band.means.map { mean in mean.map { BarSpan($0, width: plan.bar, target: target) { place.y + plan.y($0) } } }
            lines(plan, spans: spans.compactMap { $0 }, at: place, end: rect.maxX)
            for (day, span) in spans.enumerated() {
                guard let span else { continue }
                Ink.stroke(span, x: place.x + plan.x(day), white: band.part.white)
            }
        }
        drawDates(plan, x: rect.minX + Self.left, baseline: rect.minY + height - 4)
    }

    private func lines(_ plan: BandLayout, spans: [BarSpan], at place: CGPoint, end: CGFloat) {
        let goals = target.map { [$0.systolicBelow, $0.diastolicBelow] } ?? []
        if let target {
            Ink.zones(GoalZones(target, spans: spans, bottom: place.y + plan.height + 7) { place.y + plan.y($0) }, from: place.x, to: place.x + plan.width + 2)
        }
        for value in goals.isEmpty ? plan.grid : goals {
            let y = place.y + plan.y(Double(value))
            if goals.isEmpty {
                Ink.line(from: place.x, to: place.x + plan.width, y: y, white: 0.85, width: 0.5)
            }
            Ink.text("\(value)", x: end, baseline: y + 3.2, size: 9, weight: goals.isEmpty ? .regular : .semibold, isRight: true)
        }
    }

    private func drawDates(_ plan: BandLayout, x: CGFloat, baseline: CGFloat) {
        var free = x
        for index in plan.labelled(6) {
            guard let day = Calendar.current.date(byAdding: .day, value: index, to: first) else { continue }
            let name = plan.count <= 7 ? day.weekdayShort : day.formatted(.dateTime.day().month(.abbreviated).locale(LanguageChoice.locale))
            let left = x + plan.x(index)
            guard left >= free else { continue }
            Ink.text(name, x: left, baseline: baseline, size: 9)
            free = left + Ink.width(name, 9) + 6
        }
    }

    /// Kleines Muster für „nicht im Ziel“ und die Grenze in Worten.
    static func legend(_ target: TargetRange, in rect: CGRect) {
        Ink.stroke(BarSpan.sample(top: rect.minY - 2, bottom: rect.minY + 20, width: 4.6), x: rect.minX, white: 0.73)
        Ink.text(T("legend.over", target.systolicBelow, target.diastolicBelow), x: rect.minX + 11, baseline: rect.minY + 13, size: 9, room: rect.width - 11)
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
