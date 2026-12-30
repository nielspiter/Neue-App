import UIKit
import PhotoCore

/// Bericht für den Arzt (PDF) und Tabelle (CSV). Entsteht auf dem iPhone; verlässt es nur, wenn der Nutzer teilt.
enum DoctorReport {
    static func pdf(readings: [ReadingValue], period: Period, target: TargetRange?, name: String, born: Date? = nil,
                    medications: [Medication] = [],
                    now: Date = AppClock.now) -> Data {
        let entered = target
        // Ein Ziel über der Grenze für zu Hause steht im Kopf, verglichen wird damit nicht.
        let target = entered?.compared
        let selected = Insights.within(readings, days: period.days, now: now).sorted { $0.date < $1.date }
        let days = Insights.chartDays(selected, period: period, now: now)
        var blocks: [ReportBlock] = []
        // Wem das Blatt gehört. Ohne Angabe bleibt eine Linie zum Ausfüllen von Hand.
        blocks.append(.drawing(height: 28, draw: { ReportHead.person(name: name, born: born, in: $0) }))
        // Nur die eigenen Angaben, wörtlich und in der eingetragenen Reihenfolge.
        if !medications.isEmpty {
            blocks.append(.heading(T("report.meds")))
            blocks.append(.table(medicationTable(medications)))
            blocks.append(.note(T("report.meds.note")))
        }
        if selected.isEmpty {
            blocks.append(.keyValues([(T("report.avg.every"), T("report.empty"))]))
        } else {
            blocks.append(.drawing(height: 98, draw: { ReportHead.means(selected, target: target, entered: entered, in: $0) }))
            if entered != nil, target == nil { blocks.append(.note(T("report.practice"))) }
            blocks.append(.heading(T("report.chart.title")))
            let chart = ReportChart(readings: selected, first: days.first, count: days.count, target: target)
            blocks.append(.drawing(height: chart.height, draw: { chart.draw(in: $0) }))
            if let target { blocks.append(.drawing(height: 20, draw: { ReportChart.legend(target, in: $0) })) }
            blocks.append(.note(target.map { T("report.chart.goal", $0.text) } ?? T("report.chart.span")))
            if Insights.hidesVeryHigh(selected, target: target) { blocks.append(.note(T("goal.single"))) }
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
    static func range(from first: Date, to last: Date, device: Calendar = .current) -> String {
        let style = Date.IntervalFormatStyle(date: .long, time: .omitted, locale: LanguageChoice.locale,
                                             calendar: LanguageChoice.calendar(device: device))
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
        if let target {
            let hits = Insights.countInTarget(readings, target: target)
            let percent = Insights.percent(hits, of: readings.count).formatted(.percent.locale(LanguageChoice.locale))
            rows.append((T("report.inTarget"), T("report.inTarget.value", hits, readings.count, percent)))
            if hits < readings.count { rows.append((T("report.mark", missedMark), T("report.mark.text"))) }
        }
        return rows
    }

    /// Steht in der Tabelle vor jeder Messung, die nicht im Ziel ist; auch auf einem Schwarzweiß-Ausdruck zu sehen.
    /// Kein Punkt: Punkte heißen im selben Blatt „morgens“ und „abends“.
    static let missedMark = "▲"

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

    static func medicationTable(_ medications: [Medication]) -> ReportTable {
        ReportTable(columns: [
            .init(T("meds.name"), share: 1.6), .init(T("meds.dose"), share: 1.6), .init(T("meds.since"), share: 1)
        ], rows: medications.map { entry in
            [entry.name, entry.dose.isEmpty ? "–" : entry.dose, entry.sinceDate?.shown(date: .numeric, time: .omitted) ?? "–"]
        })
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

    /// Dieselbe Zielfläche wie auf dem Bildschirm, in Hellgrau: klare Oberkante, nach unten offen.
    static func zone(_ rect: CGRect) {
        let tint = UIColor(white: 0.93, alpha: 1).cgColor
        let colors = [tint, tint, UIColor(white: 1, alpha: 1).cgColor] as CFArray
        let stops: [CGFloat] = [0, GoalZones.solid, 1]
        if let context = UIGraphicsGetCurrentContext(), let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceGray(), colors: colors, locations: stops) {
            context.saveGState()
            context.clip(to: rect)
            context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: rect.minY), end: CGPoint(x: 0, y: rect.maxY), options: [])
            context.restoreGState()
        }
        UIColor(white: 0.5, alpha: 1).setFill()
        UIBezierPath(rect: CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: 0.7)).fill()
    }

    static let over = UIColor(red: 0xC2 / 255, green: 0x25 / 255, blue: 0x5C / 255, alpha: 1)

    static func dot(x: CGFloat, y: CGFloat, radius: CGFloat, color: UIColor) {
        color.setFill()
        UIBezierPath(ovalIn: CGRect(x: x - radius, y: y - radius, width: 2 * radius, height: 2 * radius)).fill()
    }
}

private extension Daypart {
    /// Grauton im PDF.
    var white: CGFloat { self == .morning ? 0.15 : 0.5 }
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

    static func means(_ readings: [ReadingValue], target: TargetRange?, entered: TargetRange?, in rect: CGRect) {
        for (index, part) in [Daypart.morning, .evening].enumerated() {
            column(part, readings, target: target, x: rect.minX + CGFloat(index) * 185, y: rect.minY)
        }
        let x = rect.minX + 370
        let room = rect.maxX - x
        Ink.text(T("report.target"), x: x, baseline: rect.minY + 9, size: 10, weight: .semibold, room: room)
        guard let entered else { return Ink.text(T("report.target.none"), x: x, baseline: rect.minY + 41, size: 12, room: room) }
        Ink.text(entered.text, x: x, baseline: rect.minY + 41, size: 20, room: room)
        Ink.text("mmHg", x: x, baseline: rect.minY + 66, size: 9, color: Ink.gray)
    }

    private static func column(_ part: Daypart, _ readings: [ReadingValue], target: TargetRange?, x: CGFloat, y: CGFloat) {
        let room: CGFloat = 175
        Ink.dot(x: x + 3.5, y: y + 5.5, radius: 3.5, color: UIColor(white: part.white, alpha: 1))
        Ink.text(T(part == .morning ? "report.avg.morning" : "report.avg.evening"), x: x + 12, baseline: y + 9, size: 10, weight: .semibold, room: room - 12)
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

/// Das Bild im PDF, dasselbe wie im Bericht auf dem Bildschirm: je Tageszeit zwei Spuren, oberer und unterer Wert, je Tag ein Punkt, das
/// Mittel dieser Tageszeit. Unter der Linie, in der hellen Fläche = im Ziel; darüber nicht, auch ohne Farbe zu sehen. Jede einzelne Messung nennt die Tabelle darunter.
struct ReportChart {
    let readings: [ReadingValue]
    let first: Date
    let count: Int
    let target: TargetRange?

    /// Abstand zwischen zwei Tageszeiten und zwischen ihren zwei Spuren.
    private static let space: CGFloat = 18
    private static let gap: CGFloat = 11
    private static let dates: CGFloat = 24
    private static let left: CGFloat = 52
    private static let right: CGFloat = 39

    /// Nur gemessene Tageszeiten, keine fällt weg.
    var parts: [Daypart] { [.night, .morning, .daytime, .evening].filter { part in readings.contains { $0.daypart == part } } }
    private var row: CGFloat { parts.count > 2 ? 26 : 34 }
    private var band: CGFloat { 2 * row + Self.gap }
    var height: CGFloat { CGFloat(parts.count) * band + CGFloat(max(parts.count - 1, 0)) * Self.space + Self.dates }

    func draw(in rect: CGRect) {
        let bands = parts.map { (part: $0, means: Insights.dailyMeans(readings, $0, first: first, count: count)) }
        let plan = BandLayout(bands.flatMap { $0.means.compactMap { $0 } }, target: target, count: count,
                              width: rect.width - Self.left - Self.right, height: row, dot: count <= 7 ? 3.2 : 2.3)
        for (index, band) in bands.enumerated() {
            let top = rect.minY + CGFloat(index) * (self.band + Self.space)
            Ink.text(band.part.title, x: rect.minX, baseline: top + self.band / 2 + 3, size: 9, weight: .semibold, room: Self.left - 8)
            for (line, track) in Track.allCases.enumerated() {
                let place = CGPoint(x: rect.minX + Self.left, y: top + CGFloat(line) * (row + Self.gap))
                ground(track, plan, at: place, end: rect.maxX)
                draw(band.means, track, plan, white: band.part.white, at: place)
            }
        }
        drawDates(plan, x: rect.minX + Self.left, baseline: rect.minY + height - 5)
    }

    private func draw(_ means: [Average?], _ track: Track, _ plan: BandLayout, white: CGFloat, at place: CGPoint) {
        for (day, mean) in means.enumerated() {
            guard let mean else { continue }
            let dot = plan.tracks.dot(mean, track, target: target, radius: plan.radius)
            Ink.dot(x: place.x + plan.x(day), y: place.y + dot.y, radius: plan.radius, color: dot.isOver ? Ink.over : UIColor(white: white, alpha: 1))
        }
    }

    /// Zielfläche und Grenze oder, ohne Ziel, Hilfslinien; rechts die Zahl und „Oben“ oder „Unten“.
    private func ground(_ track: Track, _ plan: BandLayout, at place: CGPoint, end: CGFloat) {
        let line = place.y + plan.tracks.line
        if let target {
            Ink.zone(CGRect(x: place.x, y: line, width: plan.width, height: place.y + row + 4 - line))
            Ink.text("\(track.limit(target))", x: end, baseline: line + 3.2, size: 9, weight: .semibold, isRight: true)
        } else {
            for value in plan.tracks.grid(track, spacing: 23) {
                let y = place.y + plan.tracks.y(Double(value), track)
                Ink.line(from: place.x, to: place.x + plan.width, y: y, white: 0.85, width: 0.5)
                Ink.text("\(value)", x: end, baseline: y + 3.2, size: 9, isRight: true)
            }
        }
        Ink.text(track.name, x: end, baseline: line + 14, size: 9, color: Ink.gray, room: Self.right - 5, isRight: true)
    }

    private func drawDates(_ plan: BandLayout, x: CGFloat, baseline: CGFloat) {
        var free = x
        for index in plan.labelled(6) {
            guard let day = Calendar.current.date(byAdding: .day, value: index, to: first) else { continue }
            let name = plan.count <= 7 ? day.weekdayShort : day.dayMonthShort
            let left = x + plan.x(index) - plan.radius
            guard left >= free else { continue }
            Ink.text(name, x: left, baseline: baseline, size: 9)
            free = left + Ink.width(name, 9) + 6
        }
    }

    /// Der Punkt für „nicht im Ziel“ und die Grenzen in Worten.
    static func legend(_ target: TargetRange, in rect: CGRect) {
        Ink.dot(x: rect.minX + 3, y: rect.minY + 6.8, radius: 3, color: Ink.over)
        Ink.text(T("legend.over", target.systolicBelow, target.diastolicBelow), x: rect.minX + 11, baseline: rect.minY + 10, size: 9, room: rect.width - 11)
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
