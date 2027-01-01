import SwiftUI
import SwiftData
import UIKit

/// Bericht für Hebamme oder Ärztin als PDF (entsteht auf dem iPhone, verlässt es nur, wenn die Nutzerin ihn teilt).
enum ReportBuilder {
    struct Input {
        var due: Date?
        var values: [HealthValue]
        var kicks: [KickSession]
        var contractions: [Contraction]
        var symptoms: [SymptomLog]
        var appointments: [Appointment]
    }

    static let limit = 40

    static func lines(_ input: Input, now: Date = .now) -> [(title: Bool, text: String)] {
        var out: [(title: Bool, text: String)] = []
        // Gekürztes wird genannt, nie still weggelassen.
        func more(_ count: Int) {
            let rest = count - limit
            if rest > 0 { out.append((false, rest == 1 ? T("report.more.one") : T("report.more", rest))) }
        }
        out.append((true, T("report.title")))
        out.append((false, T("report.created", now.formatted(Date.FormatStyle(date: .long, time: .shortened, locale: AppLanguage.locale).gregorian))))
        if let due = input.due {
            let p = Pregnancy.progress(due: due, now: now)
            out.append((false, T("report.due", due.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: AppLanguage.locale).gregorian), Pregnancy.label(week: p.week, day: p.day))))
        }
        // Ganze Tage: Sonst fehlte abends, was vor vier Wochen morgens gemessen wurde.
        let since = Calendar.current.date(byAdding: .day, value: -28, to: Calendar.current.startOfDay(for: now)) ?? now
        for kind in MeasureKind.allCases {
            let rows = input.values.filter { $0.kind == kind && $0.date >= since }.sorted { $0.date > $1.date }
            guard !rows.isEmpty else { continue }
            out.append((true, kind.title))
            rows.prefix(limit).forEach { out.append((false, "\($0.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguage.locale).gregorian))   \(MeasureView.text($0))")) }
            more(rows.count)
        }
        let kicks = input.kicks.filter { $0.end != nil && $0.start >= since }.sorted { $0.start > $1.start }
        if !kicks.isEmpty {
            out.append((true, T("tool.kicks")))
            kicks.prefix(limit).forEach { out.append((false, "\($0.start.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguage.locale).gregorian))   " + KickRules.text($0))) }
            more(kicks.count)
        }
        let wehen = input.contractions.filter { $0.end != nil && $0.start >= since }.sorted { $0.start > $1.start }
        if !wehen.isEmpty {
            out.append((true, T("tool.contractions")))
            for (i, c) in wehen.prefix(limit).enumerated() {
                var row = "\(c.start.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguage.locale).gregorian))   " + T("ctr.row.duration", c.duration.map(DurationText.clock) ?? "–")
                if let gap = ContractionMath.interval(wehen, at: i) { row += "   " + T("ctr.row.interval", DurationText.clock(gap)) }
                out.append((false, row))
            }
            more(wehen.count)
        }
        let sym = input.symptoms.filter { $0.date >= since }.sorted { $0.date > $1.date }
        if !sym.isEmpty {
            out.append((true, T("tool.symptoms")))
            sym.prefix(limit).forEach { log in
                var row = log.date.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted, locale: AppLanguage.locale).gregorian) + "   " + symptomText(log)
                if !log.note.isEmpty { row += " – " + log.note }
                out.append((false, row))
            }
            more(sym.count)
        }
        let upcoming = input.appointments.filter { $0.date >= Calendar.current.startOfDay(for: now) }.sorted { $0.date < $1.date }
        if !upcoming.isEmpty {
            out.append((true, T("appt.upcoming")))
            upcoming.forEach { out.append((false, "\($0.date.formatted(Date.FormatStyle(date: .abbreviated, time: .shortened, locale: AppLanguage.locale).gregorian))   \($0.title)")) }
        }
        out.append((false, ""))
        out.append((false, T("report.note")))
        return out
    }

    /// Beschwerden und Stimmung („Rücken, Sodbrennen, Stimmung: Gut“).
    private static func symptomText(_ log: SymptomLog) -> String {
        var parts: [String] = []
        let symptoms = Symptoms.text(log)
        if !symptoms.isEmpty { parts.append(symptoms) }
        if (1...5).contains(log.mood) { parts.append(T("sym.mood") + ": " + T("mood.\(log.mood)")) }
        return parts.joined(separator: ", ")
    }

    /// Eigener Unterordner, damit sich alle geteilten Berichte auf einmal löschen lassen.
    static var folder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("report", isDirectory: true) }

    /// Beim Start der App und bei „Alles löschen“.
    static func cleanUp() { try? FileManager.default.removeItem(at: folder) }

    /// Schreibt das PDF in den temporären Ordner und gibt den Pfad zurück.
    static func pdf(_ input: Input) -> URL? {
        let page = CGRect(x: 0, y: 0, width: 595, height: 842)
        let renderer = UIGraphicsPDFRenderer(bounds: page)
        let url = folder.appendingPathComponent(T("report.file") + ".pdf")
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let titleFont = UIFont.systemFont(ofSize: 15, weight: .bold)
        let bodyFont = UIFont.systemFont(ofSize: 11)
        do {
            try renderer.writePDF(to: url) { ctx in
                ctx.beginPage()
                var y: CGFloat = 48
                for line in lines(input) {
                    let font = line.title ? titleFont : bodyFont
                    let attributed = NSAttributedString(string: line.text, attributes: [.font: font, .foregroundColor: UIColor.black])
                    let height = attributed.boundingRect(with: CGSize(width: page.width - 96, height: .greatestFiniteMagnitude),
                                                         options: .usesLineFragmentOrigin, context: nil).height
                    if y + height > page.height - 48 {
                        ctx.beginPage()
                        y = 48
                    }
                    if line.title { y += 8 }
                    attributed.draw(with: CGRect(x: 48, y: y, width: page.width - 96, height: height + 2), options: .usesLineFragmentOrigin, context: nil)
                    y += height + 4
                }
            }
            return url
        } catch {
            return nil
        }
    }
}
