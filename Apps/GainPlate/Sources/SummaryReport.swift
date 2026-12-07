import Foundation
import SwiftUI
import UIKit
import MessageUI
import CoreTransferable
import UniformTypeIdentifiers

/// GP-0132 (Inventar Nr. 106): Zusammenfassungsbericht als PDF für einen gewählten Zeitraum: Mahlzeiten je Tag,
/// Bewegung, Gewichtsverlauf, Kalorien und Makros im Schnitt. Entsteht nur auf Tipp auf diesem iPhone, wird nirgends
/// gespeichert und nur dorthin geteilt, wohin die Person ihn selbst schickt (Teilen-Blatt oder Mail-Entwurf).
/// Schutz: Zahlen zu Kalorien, Makros und Zielen nur, wo der Export sie zeigt (`.shareExport`); Gewichtszahlen nur, wo
/// der Fortschritt sie zeigt (`.progressTrend`); Bewegung nie im Schutzfall (wie `Exercise.swift`). Keine Fotos.
struct SummaryReport: Equatable {
    enum Period: String, CaseIterable, Identifiable {
        case week, month, quarter, all

        var id: String { rawValue }
        var titleKey: String { "gp132.report.period." + rawValue }

        /// Anzahl Tage bis einschließlich heute. „Gesamte Zeit“: ab dem ersten Eintrag, höchstens `maxDays`.
        func days(earliest: Date?, now: Date = .now, calendar: Calendar = .current) -> Int {
            switch self {
            case .week: return 7
            case .month: return 30
            case .quarter: return 90
            case .all:
                guard let earliest, earliest <= now else { return 1 }
                let span = calendar.dateComponents([.day], from: calendar.startOfDay(for: earliest),
                                                   to: calendar.startOfDay(for: now)).day ?? 0
                return min(max(span + 1, 1), SummaryReport.maxDays)
            }
        }
    }

    /// Obergrenze für „Gesamte Zeit“ (zehn Jahre), damit der Bericht nie endlos wird.
    static let maxDays = 3650

    /// Ein Tag mit Einträgen. Werte nur, wenn Zahlen gezeigt werden dürfen.
    struct Day: Equatable {
        let date: Date
        let entries: Int
        let kcal: Double?
        let protein: Double?
    }

    let days: Int
    let start: Date
    let end: Date
    let showsNumbers: Bool
    let showsWeight: Bool
    let showsExercise: Bool
    /// Tage mit Einträgen, neueste zuerst.
    let dayRows: [Day]
    let entries: Int
    /// Schnitt je eingetragenem Tag; `nil` ohne Zahlen oder ohne Einträge.
    let average: Nutrients?
    let averageTarget: Double?
    let weighIns: Int
    let firstKg: Double?
    let lastKg: Double?
    let exerciseCount: Int
    let exerciseMinutes: Double

    static func make(meals: [Meal], weights: [WeightEntry], exercises: [(date: Date, minutes: Double)],
                     plan: GainPlan?, gate: GateState, period: Period, now: Date = .now,
                     calendar: Calendar = .current) -> SummaryReport {
        let earliest: Date? = (meals.map(\.date) + weights.map(\.date)).min()
        let days = period.days(earliest: earliest, now: now, calendar: calendar)
        let today = calendar.startOfDay(for: now)
        let start = calendar.date(byAdding: .day, value: -(days - 1), to: today) ?? today
        let numbers = ProtectionGate.showsNumbers(.shareExport, gate)
        let weight = ProtectionGate.showsNumbers(.progressTrend, gate)
        let exercise = !gate.protection

        let inRange: [Meal] = meals.filter { $0.date >= start && $0.date <= now }
        let byDay: [Date: [Meal]] = Dictionary(grouping: inRange) { calendar.startOfDay(for: $0.date) }
        var rows: [Day] = []
        var sum = Nutrients.zero
        var target = 0.0
        for (day, list) in byDay {
            let totals = list.totals
            rows.append(Day(date: day, entries: list.count,
                            kcal: numbers ? totals.kcal : nil, protein: numbers ? totals.protein : nil))
            sum.kcal += totals.kcal
            sum.protein += totals.protein
            sum.carbs += totals.carbs
            sum.fat += totals.fat
            target += plan?.kcalTarget(on: day, calendar: calendar) ?? 0
        }
        rows.sort { $0.date > $1.date }
        let logged = Double(rows.count)
        let average: Nutrients? = numbers && logged > 0
            ? Nutrients(kcal: sum.kcal / logged, protein: sum.protein / logged, carbs: sum.carbs / logged, fat: sum.fat / logged)
            : nil
        let averageTarget: Double? = numbers && logged > 0 && target > 0 ? target / logged : nil

        let weighIns = weights.filter { $0.date >= start && $0.date <= now && $0.kg > 0 }.sorted { $0.date < $1.date }
        let moves = exercise ? exercises.filter { $0.date >= start && $0.date <= now } : []
        return SummaryReport(days: days, start: start, end: today, showsNumbers: numbers, showsWeight: weight,
                             showsExercise: exercise, dayRows: rows, entries: inRange.count, average: average,
                             averageTarget: averageTarget, weighIns: weight ? weighIns.count : 0,
                             firstKg: weight ? weighIns.first?.kg : nil, lastKg: weight ? weighIns.last?.kg : nil,
                             exerciseCount: moves.count, exerciseMinutes: moves.reduce(0) { $0 + $1.minutes })
    }

    // MARK: Text

    var title: String { T("gp132.report.title", AppName.display) }

    private static func whole(_ value: Double) -> String { String(Int(value.rounded())) }

    /// Überschriften und Zeilen des Berichts (auch für Tests).
    var lines: [(heading: Bool, text: String)] {
        let range = "\(start.formatted(date: .abbreviated, time: .omitted)) – \(end.formatted(date: .abbreviated, time: .omitted))"
        var out: [(heading: Bool, text: String)] = [(false, T("gp132.report.range", range, String(days)))]
        if !showsNumbers { out.append((false, T("gp132.report.noNumbers"))) }

        out.append((true, T("gp132.report.overview")))
        out.append((false, T("gp132.report.logged", String(dayRows.count), String(days), String(entries))))
        if let average {
            out.append((false, T("gp132.report.average", Self.whole(average.kcal), Self.whole(average.protein),
                                 Self.whole(average.carbs), Self.whole(average.fat))))
            if let averageTarget { out.append((false, T("gp132.report.target", Self.whole(averageTarget)))) }
        }

        if showsWeight {
            out.append((true, T("gp132.report.weight")))
            if let firstKg, let lastKg, weighIns >= 2 {
                out.append((false, T("gp132.report.weight.span", Units.massText(firstKg), Units.massText(lastKg), String(weighIns))))
            } else if let lastKg {
                out.append((false, T("gp132.report.weight.one", Units.massText(lastKg))))
            } else {
                out.append((false, T("gp132.report.weight.none")))
            }
        }

        if showsExercise {
            out.append((true, T("gp132.report.exercise")))
            out.append((false, exerciseCount > 0
                        ? T("gp132.report.exercise.sum", String(exerciseCount), Self.whole(exerciseMinutes))
                        : T("gp132.report.exercise.none")))
        }

        out.append((true, T("gp132.report.meals")))
        if dayRows.isEmpty {
            out.append((false, T("gp132.report.meals.none")))
        }
        for day in dayRows {
            let date = day.date.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).year())
            if let kcal = day.kcal, let protein = day.protein {
                out.append((false, T("gp132.report.day.numbers", date, String(day.entries), Self.whole(kcal), Self.whole(protein))))
            } else {
                out.append((false, T("gp132.report.day", date, String(day.entries))))
            }
        }
        return out
    }

    /// Der Bericht als PDF (A4, Systemschrift, mehrere Seiten bei Bedarf). Nur im Speicher, nichts wird abgelegt.
    func pdf() -> Data {
        let page = CGRect(x: 0, y: 0, width: 595, height: 842)
        let margin: CGFloat = 56
        let width = page.width - margin * 2
        let renderer = UIGraphicsPDFRenderer(bounds: page)
        let titleAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 20, weight: .semibold)]
        let headAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 13, weight: .semibold)]
        let bodyAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 11),
                                                        .foregroundColor: UIColor.darkGray]
        let title = self.title
        let lines = self.lines
        return renderer.pdfData { context in
            context.beginPage()
            var y = margin
            func draw(_ text: String, _ attrs: [NSAttributedString.Key: Any], gap: CGFloat) {
                let string = NSAttributedString(string: text, attributes: attrs)
                let height = ceil(string.boundingRect(with: CGSize(width: width, height: .greatestFiniteMagnitude),
                                                      options: [.usesLineFragmentOrigin], context: nil).height)
                if y + height > page.height - margin {
                    context.beginPage()
                    y = margin
                }
                string.draw(with: CGRect(x: margin, y: y, width: width, height: height), options: [.usesLineFragmentOrigin], context: nil)
                y += height + gap
            }
            draw(title, titleAttrs, gap: 12)
            for line in lines {
                if line.heading { y += 8 }
                draw(line.text, line.heading ? headAttrs : bodyAttrs, gap: line.heading ? 6 : 3)
            }
        }
    }

    var fileName: String { "\(AppName.display)-\(T("gp132.report.file")).pdf" }

    /// Empfänger für den Mail-Entwurf: nur eine brauchbare Adresse (mit „@“), sonst keiner. Wird nie gespeichert.
    static func recipient(_ text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return FeatureSuggestion.isValid(trimmed) && !trimmed.contains(" ") ? trimmed : nil
    }
}

/// Zum Teilen als Datei „GainPlate-Zusammenfassung.pdf“ (temporäre Datei, die iOS selbst aufräumt).
struct SummaryReportFile: Transferable {
    let report: SummaryReport

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .pdf) { file in
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(file.report.fileName)
            try file.report.pdf().write(to: url, options: .atomic)
            return SentTransferredFile(url)
        }
    }
}

/// Mail-Entwurf mit dem PDF im Anhang und dem selbst eingetippten Empfänger. Die App sendet nichts: die Person sieht
/// den Entwurf und schickt ihn selbst ab oder verwirft ihn.
struct SummaryReportMailComposer: UIViewControllerRepresentable {
    let report: SummaryReport
    let recipient: String
    @Environment(\.dismiss) private var dismiss

    static var canSend: Bool { MFMailComposeViewController.canSendMail() }

    func makeCoordinator() -> Coordinator { Coordinator(dismiss: { dismiss() }) }

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let mail = MFMailComposeViewController()
        mail.mailComposeDelegate = context.coordinator
        mail.setToRecipients([recipient])
        mail.setSubject(report.title)
        mail.addAttachmentData(report.pdf(), mimeType: "application/pdf", fileName: report.fileName)
        return mail
    }

    func updateUIViewController(_ controller: MFMailComposeViewController, context: Context) {}

    final class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        let dismiss: () -> Void
        init(dismiss: @escaping () -> Void) { self.dismiss = dismiss }

        func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult,
                                   error: Error?) {
            dismiss()
        }
    }
}
