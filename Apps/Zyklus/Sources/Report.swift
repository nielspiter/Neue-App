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
        var isLengthUnknown = false
        /// Ihr Ende stammt aus einer älteren Fassung und ist nicht sicher.
        var isOldEnd = false
        /// Was an guten Tagen eingetragen war: ruhig, glücklich, energiegeladen.
        var wellbeing: [Symptom] = []

        var judged: CycleVerdict { verdict ?? cycleLength.flatMap { CycleMath.verdicts([$0]).first } ?? .counts }
        /// Abgeschlossen und im Durchschnitt.
        var isCounted: Bool { cycleLength != nil && judged == .counts }
        /// Lang und nicht bestätigt, zählt aber mit: Vielleicht fehlt trotzdem ein Eintrag.
        var isUnconfirmedLong: Bool { isCounted && !isConfirmed && (cycleLength ?? 0) > CycleMath.gapThreshold }
        /// „28“, „56 *“ (zählt nicht) oder „56 **“ (zählt, nicht bestätigt); nil beim laufenden Zyklus.
        var cycleText: String? { cycleLength.map { "\($0)" + (!isCounted ? " *" : isUnconfirmedLong ? " **" : "") } }
        /// Die zwei häufigsten Beschwerden für die Tabelle im Verlauf, „–“ ohne.
        var symptomText: String { topSymptoms.isEmpty ? "–" : topSymptoms.prefix(2).map(\.standaloneTitle).joined(separator: ", ") }
        /// „5“, „5 °“ (Ende nicht sicher) oder „–“ (nicht bekannt).
        var periodText: String { isLengthUnknown ? "–" : "\(periodLength)" + (isOldEnd ? " °" : "") }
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
                            isLengthUnknown: s.isLengthUnknown, isOldEnd: s.isOldEnd, wellbeing: sorted.filter(\.isWellbeing)))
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
        let periods = (done.isEmpty ? rows : done).filter { !$0.isLengthUnknown }.map(\.periodLength)
        return Figures(cycles: counted, periods: periods, completed: done.count, skipsSome: counted.count < done.count)
    }

    /// Zeile „Ø“ der Tabelle im Verlauf. `period` nil: Keine Dauer ist bekannt; der Durchschnitt der Zyklen steht trotzdem da.
    struct Sum: Equatable {
        var cycle: Int
        var period: Int?
    }

    static func sum(_ rows: [Row]) -> Sum? {
        let figures = Self.figures(rows)
        guard let cycles = CycleSummary.make(completed: figures.cycles) else { return nil }
        return Sum(cycle: cycles.average, period: CycleSummary.make(completed: figures.periods)?.average)
    }

    /// Zahl mit einer Nachkommastelle, „–“ ohne Werte.
    private static func averageText(_ values: [Int]) -> String {
        guard !values.isEmpty else { return "–" }
        let mean = Double(values.reduce(0, +)) / Double(values.count)
        return T("report.days", mean.oneDecimal)
    }

    static func fullDate(_ d: Date) -> String {
        FrenchDate.first(d.appText(Date.FormatStyle().day().month(.abbreviated).year()))
    }

    /// Alles, was im Bericht steht. Vorschau und PDF zeigen genau das, nichts darüber hinaus.
    struct Content: Equatable {
        struct Line: Equatable {
            var start: String
            /// „28“, „56 *“, „56 **“ oder „läuft“.
            var cycle: String
            /// „5“, „5 °“ oder „–“, wenn das Ende nicht bekannt ist.
            var period: String
            var symptoms: String
            var wellbeing: String

            /// Vorschau, erste Zeile rechts: „Zyklus 57 * · Periode 5“.
            var lengths: String { T("report.col.cycle") + " " + cycle + NoBreak.dot + T("report.col.period") + " " + period }
            /// Vorschau, zweite Zeile: was notiert war, ohne Trennstellen. Einzeln, damit nur zwischen den Angaben umbrochen wird.
            var noted: [String] {
                let all = CycleReport.plain([symptoms, wellbeing].filter { !$0.isEmpty }.joined(separator: ", "))
                let parts = all.isEmpty ? [] : all.components(separatedBy: ", ")
                return parts.enumerated().map { $0.offset < parts.count - 1 ? $0.element + "," : $0.element }
            }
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
        /// „3. Jan. 2026 bis 12. Juni 2026“, nil ohne Zyklen.
        var span: String? = nil
        /// Häufigste Beschwerden über alle gezeigten Zyklen: in wie vielen sie notiert waren.
        var common: [Pair] = []
    }

    /// So viele Beschwerden stehen in der Übersicht (der Bericht soll auf eine Seite passen).
    static let commonSymptoms = 4

    /// Je Beschwerde die Zahl der gezeigten Zyklen, in denen sie notiert war; häufigste zuerst.
    static func common(logs: [DayValue], rows: [Row]) -> [(symptom: Symptom, count: Int)] {
        var counts: [Symptom: Int] = [:]
        for row in rows {
            let end = row.next ?? Date.distantFuture
            var seen = Set<Symptom>()
            for l in logs where l.day >= row.start && l.day < end { seen.formUnion(l.symptoms) }
            for s in seen where s.isPattern && !s.isWellbeing { counts[s, default: 0] += 1 }
        }
        let sorted = counts.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key.rawValue < $1.key.rawValue }
        return sorted.prefix(commonSymptoms).map { (symptom: $0.key, count: $0.value) }
    }

    /// Was die Zeichen in der Tabelle heißen (Bericht und Verlauf).
    static func notes(_ rows: [Row]) -> [String] {
        var notes: [String] = []
        if rows.contains(where: { $0.cycleLength != nil && !$0.isCounted }) { notes.append(T("report.skipped")) }
        if rows.contains(where: \.isUnconfirmedLong) { notes.append(T("report.unconfirmed")) }
        if rows.contains(where: \.isLengthUnknown) { notes.append(T("report.onlyStart")) }
        if rows.contains(where: \.isOldEnd) { notes.append(T("report.oldEnd")) }
        return notes
    }

    static func content(logs: [DayValue], limit: Int?, facts: CycleFacts = CycleFacts()) -> Content {
        let r = rows(logs: logs, limit: limit, facts: facts)
        let figures = Self.figures(r)
        var spreadText = "–"
        if let lo = figures.cycles.min(), let hi = figures.cycles.max() {
            spreadText = lo == hi ? T("report.daysInt", lo) : T("report.rangeDays", lo, hi)
        }
        let lines = r.map { row -> Content.Line in
            Content.Line(start: fullDate(row.start), cycle: row.cycleText ?? T("report.running"), period: row.periodText,
                                symptoms: row.topSymptoms.map(\.standaloneTitle).joined(separator: ", "),
                                wellbeing: row.wellbeing.map(\.standaloneTitle).joined(separator: ", "))
        }
        let notes = Self.notes(r)
        let shown = values(logs, limit: limit).sorted { $0.day < $1.day }
        var span: String?
        if let oldest = r.last?.start, let latest = shown.last?.day {
            span = T("report.span", fullDate(oldest), fullDate(max(oldest, latest)))
        }
        let common = Self.common(logs: logs, rows: r).map {
            Content.Pair(label: $0.symptom.standaloneTitle.sentenceStart, value: T("hist.patterns.in", $0.count, r.count))
        }
        return Content(figures: [Content.Pair(label: T("report.avgCycle"), value: averageText(figures.cycles)),
                                 Content.Pair(label: T("report.avgPeriod"), value: averageText(figures.periods)),
                                 Content.Pair(label: T("report.spread"), value: spreadText),
                                 Content.Pair(label: T("report.count"), value: "\(figures.completed)")],
                       lines: lines, notes: notes,
                       temperatures: shown.compactMap { v in
                           v.temperature.map { Content.Pair(label: fullDate(v.day), value: $0.twoDecimals + " °C") }
                       },
                       span: span, common: common)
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
        var figures: [(String, String)] = content.figures.map { ($0.label, $0.value) }
        if let span = content.span { figures.insert((T("report.range"), span), at: 0) }
        var blocks: [ReportBlock] = [.keyValues(figures), .spacer(8)]
        if !content.common.isEmpty {
            blocks += [.heading(T("report.col.symptoms")), .keyValues(content.common.map { ($0.label, $0.value) }), .spacer(8)]
        }
        blocks += [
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
    /// Das genannte Ende einer Periode steht am letzten Tag in den Kennungen (`facts`).
    static func csv(logs: [DayValue], facts: CycleFacts = CycleFacts()) -> String {
        let head = [T("csv.date"), T("csv.period"), T("csv.flow"), T("csv.symptoms"), T("csv.temp"), T("csv.note"), "Calendula"]
        var lines = [head.map(quoted).joined(separator: ";")]
        let ends = CycleMath.spans(of: logs, facts: facts).filter { !$0.isLengthUnknown && !$0.endsByEntry }
            .map { ($0.end, $0.isOldEnd ? PeriodEnd.old : .known) }
        for var l in logs.sorted(by: { $0.day < $1.day }) {
            l.end = ends.first { $0.0 == l.day }?.1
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

    /// „medium|cramps,tired|flow“: Blutung, Merkmale, ausdrücklich verneinte Fragen, am letzten Tag einer Periode „|known“.
    private static func code(_ v: DayValue) -> String {
        [v.flow?.rawValue ?? "", Symptom.encode(v.symptoms), EntryQuestion.encode(v.declined)].joined(separator: "|")
            + (v.end.map { "|" + $0.rawValue } ?? "")
    }

    /// Ohne die unsichtbaren Trennstellen der langen Wörter.
    static func plain(_ s: String) -> String {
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
        // Mit Dezimalpunkt in der Region trennt das Komma (TableRegion): Die Kopfzeile zeigt, welches Zeichen gilt.
        let head: Substring = text.prefix(while: { !$0.isNewline })
        let separator: Unicode.Scalar = !head.contains(";") && head.contains(",") ? "," : ";"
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
            } else if c == separator {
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
            guard row.count == 7, (3...4).contains(codes.count), let key = dayKey(row[0]), let day = CycleMath.date(key: key) else {
                unread += 1
                continue
            }
            guard day <= CycleMath.day(today) else { continue }
            var value = DayValue(day: day, isPeriod: row[1] == "1")
            value.flow = Flow(rawValue: codes[0])
            value.symptoms = Symptom.decode(codes[1])
            value.declined = EntryQuestion.decode(codes[2])
            value.end = codes.count == 4 ? PeriodEnd(rawValue: codes[3]) : nil
            if let t = Double(row[4].replacingOccurrences(of: ",", with: ".")), (34.0...42.0).contains(t) { value.temperature = t }
            value.note = row[5]
            result.append(value)
        }
        return (result, unread)
    }
}
