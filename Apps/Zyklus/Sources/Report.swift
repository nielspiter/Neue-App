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

    /// Gratis enthalten: drei abgeschlossene Zyklen und der laufende.
    static let freeRows = 4

    /// Einträge ab dem Beginn der ältesten gezeigten Periode. nil = alle.
    static func values(_ logs: [DayValue], limit: Int?) -> [DayValue] {
        guard let limit, let oldest = rows(logs: logs, limit: limit).last?.start else { return logs }
        return logs.filter { $0.day >= oldest }
    }

    /// Zyklen, neueste zuerst. `limit` = Zahl der Zyklen (nil = alle).
    static func rows(logs: [DayValue], limit: Int?) -> [Row] {
        let spans = CycleMath.spans(fromDays: Set(logs.filter(\.isPeriod).map(\.day)))
        var rows: [Row] = []
        for (i, s) in spans.enumerated() {
            let next = i + 1 < spans.count ? spans[i + 1].start : nil
            let length = next.map { CycleMath.days(from: s.start, to: $0) }
            let end = next ?? Date.distantFuture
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

    /// Kennzahlen des Berichts, nur aus den gezeigten Zyklen.
    struct Figures: Equatable {
        /// Längen, die in den Durchschnitt gehen (15 bis 60 Tage).
        var cycles: [Int]
        var periods: [Int]
        /// Abgeschlossene Zyklen im Bericht.
        var completed: Int
        /// Ein Zyklus ist zu lang oder zu kurz für den Durchschnitt.
        var skipsSome: Bool
    }

    static func figures(_ rows: [Row]) -> Figures {
        let done = rows.filter { $0.cycleLength != nil }
        let lengths = done.compactMap(\.cycleLength)
        let counted = CycleMath.counted(lengths)
        // Die laufende Periode zählt nur, wenn es noch keine andere gibt.
        let periods = (done.isEmpty ? rows : done).map(\.periodLength)
        return Figures(cycles: counted, periods: periods, completed: done.count, skipsSome: counted.count < lengths.count)
    }

    /// Zahl mit einer Nachkommastelle, „–“ ohne Werte.
    private static func averageText(_ values: [Int]) -> String {
        guard !values.isEmpty else { return "–" }
        let mean = Double(values.reduce(0, +)) / Double(values.count)
        return T("report.days", mean.oneDecimal)
    }

    static func fullDate(_ d: Date) -> String {
        FrenchDate.first(d.formatted(.dateTime.day().month(.abbreviated).year().locale(AppLanguageChoice.locale)))
    }

    static func pdf(logs: [DayValue], limit: Int?, today: Date = .now) -> Data {
        let r = rows(logs: logs, limit: limit)
        let shown = Self.values(logs, limit: limit)
        let figures = Self.figures(r)
        let avgCycle: String = averageText(figures.cycles)
        let avgPeriod: String = averageText(figures.periods)
        var spreadText = "–"
        if let lo = figures.cycles.min(), let hi = figures.cycles.max() {
            spreadText = lo == hi ? T("report.daysInt", lo) : T("report.rangeDays", lo, hi)
        }
        let columns: [ReportTable.Column] = [
            ReportTable.Column(T("report.col.start"), share: 1.2),
            ReportTable.Column(T("report.col.cycle"), share: 0.8, alignment: .right),
            ReportTable.Column(T("report.col.period"), share: 0.8, alignment: .right),
            ReportTable.Column(T("report.col.symptoms"), share: 2.4)
        ]
        let tableRows: [[String]] = r.map { row -> [String] in
            let start: String = fullDate(row.start)
            let cycle: String = row.cycleLength.map { "\($0)" } ?? T("report.running")
            return [start, cycle, "\(row.periodLength)", row.topSymptoms.map(\.standaloneTitle).joined(separator: ", ")]
        }
        var blocks: [ReportBlock] = [
            .keyValues([(T("report.avgCycle"), avgCycle), (T("report.avgPeriod"), avgPeriod),
                        (T("report.spread"), spreadText), (T("report.count"), "\(figures.completed)")]),
            .spacer(8),
            .heading(T("report.cycles")),
            .table(ReportTable(columns: columns, rows: tableRows))
        ]
        if figures.skipsSome { blocks.append(.note(T("report.skipped"))) }
        let sorted = shown.sorted { $0.day < $1.day }
        let temps: [(Date, Double)] = sorted.compactMap { l in l.temperature.map { (l.day, $0) } }
        if !temps.isEmpty {
            blocks += [.spacer(8), .heading(T("report.temps")),
                       .table(ReportTable(columns: [.init(T("report.col.day")), .init(T("report.col.temp"), alignment: .right)],
                                          rows: temps.map { [fullDate($0.0), $0.1.twoDecimals + " °C"] }))]
        }
        let doc = ReportPDF(title: T("report.title"), subtitle: T("report.subtitle", fullDate(today)),
                            blocks: blocks, footerNote: T("report.footer"),
                            pageLabel: { page, count in T("report.page", page, count) })
        return doc.data()
    }

    // MARK: CSV

    /// Tabelle aller Tage mit Eintrag: Semikolon, UTF-8 mit Kennung (Excel zeigt sonst Umlaute falsch), Kopf in der
    /// gewählten Sprache. Die letzte Spalte enthält feste Kennungen, damit die App die Datei auf einem anderen iPhone
    /// in jeder Sprache wieder einlesen kann.
    static func csv(logs: [DayValue]) -> String {
        let head = [T("csv.date"), T("csv.period"), T("csv.flow"), T("csv.symptoms"), T("csv.temp"), T("csv.note"), "Calendula"]
        var lines = [head.map(quoted).joined(separator: ";")]
        for l in logs.sorted(by: { $0.day < $1.day }) {
            let symptoms = Symptom.allCases.filter(l.symptoms.contains).map(\.standaloneTitle).joined(separator: ", ")
            let fields: [String] = [
                isoDay(l.day),
                l.isPeriod ? "1" : "0",
                l.flow?.title ?? "",
                symptoms,
                l.temperature.map { $0.twoDecimals } ?? "",
                l.note,
                code(l)
            ]
            lines.append(fields.map { quoted(plain($0)) }.joined(separator: ";"))
        }
        return "\u{FEFF}" + lines.joined(separator: "\r\n") + "\r\n"
    }

    /// „2026-12-24“ nach dem Kalender der App.
    static func isoDay(_ d: Date) -> String {
        let k = CycleMath.key(d)
        return String(format: "%04d-%02d-%02d", k / 10_000, k / 100 % 100, k % 100)
    }

    /// „medium|cramps,tired|flow“: Blutung, Merkmale, ausdrücklich verneinte Fragen.
    private static func code(_ v: DayValue) -> String {
        [v.flow?.rawValue ?? "", Symptom.encode(v.symptoms), EntryQuestion.encode(v.declined)].joined(separator: "|")
    }

    /// Ohne die unsichtbaren Trennstellen der langen Wörter.
    private static func plain(_ s: String) -> String {
        String(String.UnicodeScalarView(s.unicodeScalars.filter { $0 != "\u{00AD}" }))
    }

    static func quoted(_ s: String) -> String {
        guard s.unicodeScalars.contains(where: { $0 == ";" || $0 == "\"" || $0 == "\n" || $0 == "\r" }) else { return s }
        return "\"" + s.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    /// Zerlegt CSV mit Semikolon und Anführungszeichen, auch mit Zeilenumbruch in einer Notiz.
    static func parse(_ text: String) -> [[String]] {
        var rows: [[String]] = [], row: [String] = []
        var field = String.UnicodeScalarView()
        var inQuotes = false
        let scalars = Array(text.unicodeScalars)
        var i = 0
        func endField() { row.append(String(field)); field = String.UnicodeScalarView() }
        while i < scalars.count {
            let c = scalars[i]
            if inQuotes {
                if c == "\"" {
                    if i + 1 < scalars.count, scalars[i + 1] == "\"" { field.append(c); i += 1 } else { inQuotes = false }
                } else {
                    field.append(c)
                }
            } else if c == "\"" {
                inQuotes = true
            } else if c == ";" {
                endField()
            } else if c == "\n" {
                endField()
                rows.append(row)
                row = []
            } else if c != "\r", c != "\u{FEFF}" {
                field.append(c)
            }
            i += 1
        }
        if !field.isEmpty || !row.isEmpty {
            endField()
            rows.append(row)
        }
        return rows
    }

    /// Liest eine Datei aus „Sichern“ wieder ein. nil, wenn es keine Datei von Calendula ist. Tage in der Zukunft
    /// fallen weg.
    static func values(csv text: String, today: Date) -> [DayValue]? {
        let table = parse(text)
        guard let head = table.first, head.count == 7, head[6] == "Calendula" else { return nil }
        var result: [DayValue] = []
        for row in table.dropFirst() where row.count == 7 {
            guard let key = Int(row[0].replacingOccurrences(of: "-", with: "")), let day = CycleMath.date(key: key), day <= CycleMath.day(today) else { continue }
            let codes = row[6].components(separatedBy: "|")
            guard codes.count == 3 else { continue }
            var value = DayValue(day: day, isPeriod: row[1] == "1")
            value.flow = Flow(rawValue: codes[0])
            value.symptoms = Symptom.decode(codes[1])
            value.declined = EntryQuestion.decode(codes[2])
            if let t = Double(row[4].replacingOccurrences(of: ",", with: ".")), (34.0...42.0).contains(t) { value.temperature = t }
            value.note = row[5]
            result.append(value)
        }
        return result
    }
}
