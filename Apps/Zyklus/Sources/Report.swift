import Foundation
import UIKit
import PhotoCore

/// Bericht für die Frauenärztin: PDF (Kern-`ReportPDF`) und CSV. Verlässt das Gerät nur, wenn die Nutzerin ihn teilt.
enum CycleReport {
    struct Row: Equatable {
        var start: Date
        var cycleLength: Int?
        var periodLength: Int
        /// Häufigste Beschwerden, ohne Wohlbefinden.
        var topSymptoms: [Symptom]
        /// Erste Notiz im Zyklus (leer, wenn keine).
        var note: String = ""
        /// Beginn der nächsten Periode, nil beim laufenden Zyklus.
        var next: Date?
        /// Zählt der Zyklus im Durchschnitt? nil = nur nach der Länge.
        var verdict: CycleVerdict?
        var isConfirmed = false
        /// Dauer der Periode nicht bekannt.
        var isOnlyStart = false
        /// Was an guten Tagen eingetragen war: ruhig, glücklich, energiegeladen.
        var wellbeing: [Symptom] = []

        var judged: CycleVerdict { verdict ?? cycleLength.flatMap { CycleMath.verdicts([$0]).first } ?? .counts }
        /// Abgeschlossen und im Durchschnitt.
        var isCounted: Bool { cycleLength != nil && judged == .counts }
    }

    /// Längen der Zyklen, die im Durchschnitt zählen.
    static func countedLengths(_ rows: [Row]) -> [Int] { rows.filter(\.isCounted).compactMap(\.cycleLength) }

    /// Gratis enthalten: drei abgeschlossene Zyklen und der laufende.
    static let freeRows = 4

    /// Einträge ab dem Beginn der ältesten gezeigten Periode. nil = alle.
    static func values(_ logs: [DayValue], limit: Int?) -> [DayValue] {
        guard let limit, let oldest = rows(logs: logs, limit: limit).last?.start else { return logs }
        return logs.filter { $0.day >= oldest }
    }

    /// Zyklen, neueste zuerst. `limit` = Zahl der Zyklen (nil = alle).
    static func rows(logs: [DayValue], limit: Int?, facts: CycleFacts = CycleFacts()) -> [Row] {
        let spans = CycleMath.spans(of: logs, facts: facts)
        let judged = CycleMath.judge(spans, usualCycle: facts.usualCycle)
        var rows: [Row] = []
        for (i, s) in spans.enumerated() {
            let next = i + 1 < spans.count ? spans[i + 1].start : nil
            let length = next.map { CycleMath.days(from: s.start, to: $0) }
            let end = next ?? Date.distantFuture
            var count: [Symptom: Int] = [:]
            var note = ""
            for l in logs.sorted(by: { $0.day < $1.day }) where l.day >= s.start && l.day < end {
                for sym in l.symptoms where sym.isPattern { count[sym, default: 0] += 1 }
                if note.isEmpty { note = l.note.trimmingCharacters(in: .whitespacesAndNewlines) }
            }
            let sorted = count.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key.rawValue < $1.key.rawValue }.map(\.key)
            rows.append(Row(start: s.start, cycleLength: length, periodLength: s.length,
                            topSymptoms: Array(sorted.filter { !$0.isWellbeing }.prefix(3)), note: note,
                            next: next, verdict: i < judged.count ? judged[i].verdict : nil, isConfirmed: s.isConfirmed,
                            isOnlyStart: s.isOnlyStart, wellbeing: sorted.filter(\.isWellbeing)))
        }
        let newestFirst = Array(rows.reversed())
        return limit.map { Array(newestFirst.prefix($0)) } ?? newestFirst
    }

    /// Kennzahlen des Berichts, nur aus den gezeigten Zyklen.
    struct Figures: Equatable {
        /// Längen, die in den Durchschnitt gehen.
        var cycles: [Int]
        var periods: [Int]
        /// Abgeschlossene Zyklen im Bericht.
        var completed: Int
        /// Mindestens ein Zyklus zählt nicht im Durchschnitt.
        var skipsSome: Bool
    }

    static func figures(_ rows: [Row]) -> Figures {
        let done = rows.filter { $0.cycleLength != nil }
        let counted = countedLengths(done)
        // Die laufende Periode zählt nur, wenn es noch keine andere gibt.
        let periods = (done.isEmpty ? rows : done).filter { !$0.isOnlyStart }.map(\.periodLength)
        return Figures(cycles: counted, periods: periods, completed: done.count, skipsSome: counted.count < done.count)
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

    /// Alles, was im Bericht steht. Vorschau und PDF zeigen genau das, nichts darüber hinaus.
    struct Content: Equatable {
        struct Line: Equatable {
            var start: String
            /// „28“, „56 *“ oder „läuft“.
            var cycle: String
            /// „5“ oder „–“, wenn nur der Beginn eingetragen ist.
            var period: String
            var symptoms: String
            var wellbeing: String
        }

        struct Pair: Equatable {
            var label: String
            var value: String
        }

        var figures: [Pair]
        var lines: [Line]
        /// Erklärungen unter der Tabelle.
        var notes: [String]
        var temperatures: [Pair]
    }

    static func content(logs: [DayValue], limit: Int?, facts: CycleFacts = CycleFacts()) -> Content {
        let r = rows(logs: logs, limit: limit, facts: facts)
        let figures = Self.figures(r)
        var spreadText = "–"
        if let lo = figures.cycles.min(), let hi = figures.cycles.max() {
            spreadText = lo == hi ? T("report.daysInt", lo) : T("report.rangeDays", lo, hi)
        }
        let lines = r.map { row -> Content.Line in
            let cycle: String = row.cycleLength.map { "\($0)" + (row.isCounted ? "" : " *") } ?? T("report.running")
            return Content.Line(start: fullDate(row.start), cycle: cycle, period: row.isOnlyStart ? "–" : "\(row.periodLength)",
                                symptoms: row.topSymptoms.map(\.standaloneTitle).joined(separator: ", "),
                                wellbeing: row.wellbeing.map(\.standaloneTitle).joined(separator: ", "))
        }
        var notes: [String] = []
        if figures.skipsSome { notes.append(T("report.skipped")) }
        if r.contains(where: \.isOnlyStart) { notes.append(T("report.onlyStart")) }
        let shown = values(logs, limit: limit).sorted { $0.day < $1.day }
        return Content(figures: [Content.Pair(label: T("report.avgCycle"), value: averageText(figures.cycles)),
                                 Content.Pair(label: T("report.avgPeriod"), value: averageText(figures.periods)),
                                 Content.Pair(label: T("report.spread"), value: spreadText),
                                 Content.Pair(label: T("report.count"), value: "\(figures.completed)")],
                       lines: lines, notes: notes,
                       temperatures: shown.compactMap { v in
                           v.temperature.map { Content.Pair(label: fullDate(v.day), value: $0.twoDecimals + " °C") }
                       })
    }

    static func pdf(logs: [DayValue], limit: Int?, facts: CycleFacts = CycleFacts(), today: Date = .now) -> Data {
        pdf(content(logs: logs, limit: limit, facts: facts), today: today)
    }

    static func pdf(_ content: Content, today: Date = .now) -> Data {
        let columns: [ReportTable.Column] = [
            ReportTable.Column(T("report.col.start"), share: 1.2),
            ReportTable.Column(T("report.col.cycle"), share: 0.8, alignment: .right),
            ReportTable.Column(T("report.col.period"), share: 0.8, alignment: .right),
            ReportTable.Column(T("report.col.symptoms"), share: 1.7),
            ReportTable.Column(T("report.col.wellbeing"), share: 1.3)
        ]
        var blocks: [ReportBlock] = [
            .keyValues(content.figures.map { ($0.label, $0.value) }),
            .spacer(8),
            .heading(T("report.cycles")),
            .table(ReportTable(columns: columns, rows: content.lines.map { [$0.start, $0.cycle, $0.period, $0.symptoms, $0.wellbeing] }))
        ]
        for note in content.notes { blocks.append(.note(note)) }
        if !content.temperatures.isEmpty {
            blocks += [.spacer(8), .heading(T("report.temps")),
                       .table(ReportTable(columns: [.init(T("report.col.day")), .init(T("report.col.temp"), alignment: .right)],
                                          rows: content.temperatures.map { [$0.label, $0.value] }))]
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
    static func values(csv text: String, today: Date) -> [DayValue]? { read(csv: text, today: today)?.values }

    /// Datei als Text: UTF-8 wie von der App geschrieben, sonst so, wie Excel unter Windows sie speichert.
    static func text(_ data: Data) -> String {
        String(data: data, encoding: .utf8) ?? String(data: data, encoding: .windowsCP1252) ?? String(decoding: data, as: UTF8.self)
    }

    /// „2026-12-31“ wie von der App geschrieben oder „31.12.2026“ und „31-12-2026“, wie eine Tabellen-App es daraus macht.
    /// Schrägstriche bleiben ungelesen: 03/04 ist je nach Land ein anderer Tag.
    static func dayKey(_ text: String) -> Int? {
        let text = text.trimmingCharacters(in: .whitespaces)
        for separator in ["-", "."] {
            let parts = text.components(separatedBy: separator)
            let numbers = parts.compactMap { Int($0) }
            guard parts.count == 3, numbers.count == 3, numbers.allSatisfy({ $0 > 0 }) else { continue }
            if parts[0].count == 4, separator == "-" { return numbers[0] * 10_000 + numbers[1] * 100 + numbers[2] }
            if parts[2].count == 4, numbers[0] <= 31, numbers[1] <= 12 { return numbers[2] * 10_000 + numbers[1] * 100 + numbers[0] }
        }
        return nil
    }

    /// `unread`: Zeilen, die sich nicht lesen ließen, meist wegen eines geänderten Datums.
    static func read(csv text: String, today: Date) -> (values: [DayValue], unread: Int)? {
        let table = parse(text)
        guard let head = table.first, head.count == 7, head[6] == "Calendula" else { return nil }
        var result: [DayValue] = []
        var unread = 0
        for row in table.dropFirst() where row.contains(where: { !$0.isEmpty }) {
            let codes = row.last?.components(separatedBy: "|") ?? []
            guard row.count == 7, codes.count == 3, let key = dayKey(row[0]), let day = CycleMath.date(key: key) else {
                unread += 1
                continue
            }
            guard day <= CycleMath.day(today) else { continue }
            var value = DayValue(day: day, isPeriod: row[1] == "1")
            value.flow = Flow(rawValue: codes[0])
            value.symptoms = Symptom.decode(codes[1])
            value.declined = EntryQuestion.decode(codes[2])
            if let t = Double(row[4].replacingOccurrences(of: ",", with: ".")), (34.0...42.0).contains(t) { value.temperature = t }
            value.note = row[5]
            result.append(value)
        }
        return (result, unread)
    }
}
