import Foundation
import SwiftUI
import UIKit
import CoreTransferable
import UniformTypeIdentifiers

/// Bericht fürs Arztgespräch (Soll G-A11): eine Seite als PDF für einen gewählten Zeitraum. Gewichtsverlauf, und beim
/// Essen streng getrennt: „wenig gegessen“ (eingetragen, deutlich unter dem Ziel), „unvollständig eingetragen“ (selbst
/// so markiert) und „nichts eingetragen“. Keine Fotos, keine Gerichte. Wird nur auf Tipp erstellt und nur dorthin
/// geteilt, wohin die Person es selbst schickt. Im Schutzfall und zahlenarm ohne kcal und Eiweiß, außer die Person
/// schließt sie ausdrücklich ein (gleiche Regel wie der Export).
struct DoctorReport: Equatable {
    enum Period: Int, CaseIterable, Identifiable {
        case twoWeeks = 14, fourWeeks = 28, threeMonths = 90
        var id: Int { rawValue }
        var title: String { T("doc6.period.\(rawValue)") }
    }

    /// Ein Tag zählt als „wenig gegessen“, wenn er eingetragen ist und unter diesem Anteil des Tagesziels bleibt.
    static let lowShare = 0.75

    let days: Int
    let start: Date
    let end: Date
    let weighIns: Int
    let firstKg: Double?
    let lastKg: Double?
    /// Veränderung je Woche, nur ab zwei Wiegungen mit mindestens sieben Tagen Abstand.
    let changePerWeek: Double?
    let loggedDays: Int
    let lowDays: Int
    let incompleteDays: Int
    let notLoggedDays: Int
    let avgKcal: Double?
    let avgProtein: Double?
    let avgTarget: Double?
    let includesNumbers: Bool

    static func make(meals: [Meal], weights: [WeightEntry], plan: GainPlan?, marks: [String: Bool], days: Int,
                     includeNumbers: Bool, now: Date = .now, calendar: Calendar = .current) -> DoctorReport {
        let today = calendar.startOfDay(for: now)
        let start = calendar.date(byAdding: .day, value: -(days - 1), to: today) ?? today
        let inRange = weights.filter { $0.date >= start && $0.date <= now }.sorted { $0.date < $1.date }
        var change: Double?
        if let first = inRange.first, let last = inRange.last, inRange.count >= 2 {
            let span = last.date.timeIntervalSince(first.date) / 86_400
            if span >= 7 { change = (last.kg - first.kg) / (span / 7) }
        }
        var logged = 0, low = 0, incomplete = 0, notLogged = 0
        var kcal = 0.0, protein = 0.0, target = 0.0
        // Einmal nach Tag gruppieren statt je Tag alle Mahlzeiten zu durchsuchen (90 Tage × viele Einträge).
        let byDay: [Date: [Meal]] = Dictionary(grouping: meals.filter { $0.date >= start }) { calendar.startOfDay(for: $0.date) }
        for offset in 0..<days {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            let dayMeals = byDay[calendar.startOfDay(for: day)] ?? []
            guard !dayMeals.isEmpty else {
                notLogged += 1
                continue
            }
            logged += 1
            let totals = dayMeals.totals
            let dayTarget = plan?.kcalTarget(on: day, calendar: calendar) ?? 0
            kcal += totals.kcal
            protein += totals.protein
            target += dayTarget
            if marks[DayCompleteness.dayKey(day, calendar: calendar)] == false {
                incomplete += 1
            } else if dayTarget > 0, totals.kcal < dayTarget * lowShare {
                low += 1
            }
        }
        let numbers = includeNumbers && logged > 0
        return DoctorReport(days: days, start: start, end: today, weighIns: inRange.count,
                            firstKg: inRange.first?.kg, lastKg: inRange.last?.kg, changePerWeek: change,
                            loggedDays: logged, lowDays: low, incompleteDays: incomplete, notLoggedDays: notLogged,
                            avgKcal: numbers ? kcal / Double(logged) : nil,
                            avgProtein: numbers ? protein / Double(logged) : nil,
                            avgTarget: numbers && target > 0 ? target / Double(logged) : nil,
                            includesNumbers: includeNumbers)
    }

    /// Überschrift und Zeilen der Seite (auch für Tests).
    var title: String { T("doc6.title", AppName.display) }

    var lines: [(heading: Bool, text: String)] {
        let range = "\(start.formatted(date: .abbreviated, time: .omitted)) – \(end.formatted(date: .abbreviated, time: .omitted))"
        var out: [(heading: Bool, text: String)] = [(false, T("doc6.range", range, String(days)))]
        out.append((true, T("doc6.weight")))
        if let firstKg, let lastKg, weighIns >= 2 {
            out.append((false, T("doc6.weight.span", Units.massText(firstKg), Units.massText(lastKg), String(weighIns))))
            if let changePerWeek {
                out.append((false, T("doc6.weight.trend", Units.massText(changePerWeek, signed: true))))
            }
        } else if let lastKg {
            out.append((false, T("doc6.weight.one", Units.massText(lastKg))))
        } else {
            out.append((false, T("doc6.weight.none")))
        }
        out.append((true, T("doc6.food")))
        out.append((false, T("doc6.food.logged", String(loggedDays), String(days))))
        out.append((false, T("doc6.food.low", String(Int(Self.lowShare * 100)), String(lowDays))))
        out.append((false, T("doc6.food.incomplete", String(incompleteDays))))
        out.append((false, T("doc6.food.none", String(notLoggedDays))))
        if let avgKcal {
            out.append((false, T("doc6.food.avg", String(Int((avgKcal / 50).rounded() * 50)),
                                 String(Int((avgProtein ?? 0).rounded())))))
            if let avgTarget { out.append((false, T("doc6.food.target", String(Int((avgTarget / 50).rounded() * 50))))) }
        } else if !includesNumbers {
            out.append((false, T("doc6.food.noNumbers")))
        }
        out.append((true, T("doc6.notes")))
        out.append((false, T("doc6.notes.d")))
        return out
    }

    /// Die Seite als PDF (A4, Systemschrift, bei Bedarf mehrere Seiten).
    func pdf() -> Data {
        let page = CGRect(x: 0, y: 0, width: 595, height: 842)
        let margin: CGFloat = 56
        let width = page.width - margin * 2
        let renderer = UIGraphicsPDFRenderer(bounds: page)
        let titleAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 20, weight: .semibold)]
        let headAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 13, weight: .semibold)]
        let bodyAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 11), .foregroundColor: UIColor.darkGray]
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
                draw(line.text, line.heading ? headAttrs : bodyAttrs, gap: line.heading ? 6 : 4)
            }
        }
    }
}

/// Zum Teilen als Datei „GainPlate-Bericht.pdf“.
struct DoctorReportFile: Transferable {
    let report: DoctorReport
    var fileName: String { "\(AppName.display)-\(T("doc6.file")).pdf" }

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .pdf) { file in
            let url = FileManager.default.temporaryDirectory.appendingPathComponent(file.fileName)
            try file.report.pdf().write(to: url, options: .atomic)
            return SentTransferredFile(url)
        }
    }
}

/// Abschnitt auf der Seite „Export“: Zeitraum wählen, Bericht teilen.
struct DoctorReportSection: View {
    let meals: [Meal]
    let weights: [WeightEntry]
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    @State private var period: DoctorReport.Period = .fourWeeks
    @State private var includeValues = false

    private var needsConsent: Bool {
        let gate = GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers)
        return !ProtectionGate.showsNumbers(.shareExport, gate)
    }

    var body: some View {
        Section {
            Picker(T("doc6.period"), selection: $period) {
                ForEach(DoctorReport.Period.allCases) { Text($0.title).tag($0) }
            }
            if needsConsent {
                Toggle(T("doc6.include"), isOn: $includeValues)
            }
            let report = DoctorReport.make(meals: meals, weights: weights, plan: planStore.plan,
                                           marks: DayCompleteness.load(), days: period.rawValue,
                                           includeNumbers: !needsConsent || includeValues)
            let file = DoctorReportFile(report: report)
            ShareLink(item: file, preview: SharePreview(file.fileName)) {
                Label(T("doc6.button"), systemImage: "doc.richtext")
            }
            .disabled(meals.isEmpty && weights.isEmpty)
        } header: {
            Text(T("doc6.header"))
        } footer: {
            Text(T("doc6.footer"))
        }
    }
}
