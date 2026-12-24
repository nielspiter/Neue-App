import Foundation
import UIKit
import CryptoKit

/// Sachlicher PDF-Bericht über einen Zeitraum. Jede Seite trägt in der Fußzeile eine SHA-256-Prüfsumme über
/// ihren Text, zum Vergleich zweier Kopien.
/// Der Bericht beschreibt nur, er bewertet niemanden.
struct CareReport {
    enum Section: String, CaseIterable, Identifiable, Sendable {
        case plan, handovers, expenses, agreements
        var id: String { rawValue }
    }

    struct Line: Hashable {
        enum Style: Hashable { case title, heading, body, small }
        var text: String
        var style: Style
    }

    var range: DayRange
    var sections: Set<Section>
    var data: AppData
    var calculator: PlanCalculator?
    var names: ParentNames
    var created = Date()

    // MARK: Inhalt

    func lines() -> [Line] {
        var out: [Line] = [
            Line(text: T("report.title"), style: .title),
            Line(text: T("report.period", Fmt.day(range.start), Fmt.day(range.end)), style: .body),
            Line(text: T("report.created", Fmt.dateTime(created)), style: .small),
            Line(text: T("report.neutral"), style: .small)
        ]
        if !data.children.isEmpty {
            out.append(Line(text: T("report.children", data.children.map(\.name).joined(separator: ", ")), style: .body))
        }
        for section in Section.allCases where sections.contains(section) {
            switch section {
            case .plan: out += planLines()
            case .handovers: out += handoverLines()
            case .expenses: out += expenseLines()
            case .agreements: out += agreementLines()
            }
        }
        return out
    }

    private func planLines() -> [Line] {
        var out = [Line(text: T("report.section.plan"), style: .heading)]
        guard let calculator else {
            out.append(Line(text: T("report.none"), style: .body))
            return out
        }
        out.append(Line(text: T("report.plan.model", T("model.\(calculator.plan.model.rawValue)"),
                                Fmt.day(calculator.plan.begins), Fmt.time(calculator.plan.handoverMinutes)), style: .body))
        for old in calculator.past where old.until > range.start {
            out.append(Line(text: T("report.plan.before", T("model.\(old.plan.model.rawValue)"), Fmt.day(old.until.adding(days: -1))),
                            style: .body))
        }
        out.append(Line(text: T("report.counting"), style: .small))
        guard let counted = calculator.covered(range) else {
            out.append(Line(text: T("report.beforeplan", Fmt.day(calculator.firstDay)), style: .body))
            return out
        }
        if counted.start > range.start {
            out.append(Line(text: T("report.beforeplan", Fmt.day(calculator.firstDay)), style: .body))
        }
        var month = counted.start.firstOfMonth
        while month <= counted.end {
            let part = DayRange(max(month, counted.start), min(month.lastOfMonth, counted.end))
            let share = calculator.share(in: part)
            out.append(Line(text: T("report.plan.month", Fmt.monthYear(month),
                                    names(.me), TN("count.days", share.me), "\(share.percentMe)",
                                    names(.other), TN("count.days", share.other), "\(share.percentOther)"), style: .body))
            month = month.nextMonth
        }
        let total = calculator.share(in: counted)
        out.append(Line(text: T("report.plan.total", names(.me), TN("count.days", total.me), "\(total.percentMe)",
                                names(.other), TN("count.days", total.other), "\(total.percentOther)"), style: .body))
        return out
    }

    private func handoverLines() -> [Line] {
        var out = [Line(text: T("report.section.handovers"), style: .heading)]
        let changes = calculator.flatMap { calc in calc.covered(range).map { calc.changeovers(in: $0) } } ?? []
        // Notizen zu Tagen, an denen nach dem heutigen Plan keine Übergabe liegt, gehen nicht verloren.
        let changeDays = Set(changes.map(\.day))
        let others = data.handoverNotes.filter { range.contains($0.day) && !changeDays.contains($0.day) }.sorted { $0.day < $1.day }
        if changes.isEmpty && others.isEmpty { out.append(Line(text: T("report.none"), style: .body)) }
        for change in changes {
            var text = T("report.handover", Fmt.day(change.day), Fmt.time(change.minutes), names(change.from), names(change.to))
            if let note = data.handoverNotes.last(where: { $0.day == change.day }) {
                text += " · " + Fmt.outcome(note)
                if !note.text.isEmpty { text += " · " + note.text }
            }
            out.append(Line(text: text, style: .body))
        }
        for note in others {
            let parts = [T("report.note", Fmt.day(note.day)), Fmt.outcome(note), note.text].filter { !$0.isEmpty }
            out.append(Line(text: parts.joined(separator: " · "), style: .body))
        }
        return out
    }

    private func expenseLines() -> [Line] {
        var out = [Line(text: T("report.section.expenses"), style: .heading)]
        let list = data.expenses.filter { range.contains($0.day) }.sorted { $0.day < $1.day }
        if list.isEmpty { out.append(Line(text: T("report.none"), style: .body)) }
        for expense in list {
            out.append(Line(text: T("report.expense", Fmt.day(expense.day), expense.title, Money2.format(expense.amountCents),
                                    names(expense.paidBy), "\(expense.myShare)", "\(100 - expense.myShare)",
                                    T("status.\(expense.status.rawValue)")), style: .body))
        }
        let balance = ExpenseBalance(list)
        out.append(Line(text: Fmt.balance(balance, names: names), style: .body))
        return out
    }

    private func agreementLines() -> [Line] {
        var out = [Line(text: T("report.section.agreements"), style: .heading)]
        let list = data.swaps.filter { range.intersection($0.range) != nil }.sorted { $0.day < $1.day }
        if list.isEmpty { out.append(Line(text: T("report.none"), style: .body)) }
        for swap in list {
            var text = T("report.swap", Fmt.days(swap.range), names(swap.newCaretaker), names(swap.requestedBy),
                         T("swap.\(swap.response.rawValue)"))
            if let answered = swap.respondedOn { text += " · " + T("report.answered", Fmt.day(answered)) }
            if !swap.note.isEmpty { text += " · " + swap.note }
            out.append(Line(text: text, style: .body))
        }
        return out
    }

    // MARK: Seiten

    static let pageSize = CGSize(width: 595, height: 842) // A4 in Punkt
    static let margin: CGFloat = 48
    static let footerHeight: CGFloat = 40

    static func font(_ style: Line.Style) -> UIFont {
        switch style {
        case .title: return .systemFont(ofSize: 20, weight: .bold)
        case .heading: return .systemFont(ofSize: 14, weight: .semibold)
        case .body: return .systemFont(ofSize: 11)
        case .small: return .systemFont(ofSize: 9)
        }
    }

    static func spacing(_ style: Line.Style) -> CGFloat {
        switch style {
        case .title: return 8
        case .heading: return 6
        case .body, .small: return 4
        }
    }

    static func height(_ line: Line, width: CGFloat) -> CGFloat {
        let bounds = (line.text as NSString).boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: font(line.style)], context: nil)
        let extra: CGFloat = line.style == .heading ? 10 : 0
        return ceil(bounds.height) + spacing(line.style) + extra
    }

    /// Teilt sehr lange Notizen in Stücke, damit keine Zeile höher als eine Seite wird.
    static func split(_ line: Line, limit: Int = 1200) -> [Line] {
        guard line.text.count > limit else { return [line] }
        var result: [Line] = []
        var rest = Substring(line.text)
        while !rest.isEmpty {
            var head = rest.prefix(limit)
            if head.count < rest.count, let space = head.lastIndex(of: " "), space > head.startIndex {
                head = head[...space]
            }
            result.append(Line(text: String(head), style: line.style))
            rest = rest[head.endIndex...]
        }
        return result
    }

    /// Verteilt die Zeilen auf Seiten.
    static func paginate(_ source: [Line]) -> [[Line]] {
        let lines = source.flatMap { split($0) }
        let width = pageSize.width - 2 * margin
        let available = pageSize.height - 2 * margin - footerHeight
        var pages: [[Line]] = []
        var current: [Line] = []
        var used: CGFloat = 0
        for line in lines {
            let h = height(line, width: width)
            if used + h > available, !current.isEmpty {
                pages.append(current)
                current = []
                used = 0
            }
            current.append(line)
            used += h
        }
        if !current.isEmpty || pages.isEmpty { pages.append(current) }
        return pages
    }

    /// SHA-256 über den Text einer Seite (Zeilen mit Zeilenumbruch verbunden), als Hex-Text.
    static func checksum(_ page: [Line]) -> String {
        let text = page.map(\.text).joined(separator: "\n")
        return SHA256.hash(data: Data(text.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    /// Das fertige PDF.
    func pdf() -> Data {
        let pages = Self.paginate(lines())
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: Self.pageSize))
        return renderer.pdfData { context in
            for (index, page) in pages.enumerated() {
                context.beginPage()
                var y = Self.margin
                let width = Self.pageSize.width - 2 * Self.margin
                for line in page {
                    if line.style == .heading { y += 10 }
                    let attributes: [NSAttributedString.Key: Any] = [
                        .font: Self.font(line.style),
                        .foregroundColor: line.style == .small ? UIColor.darkGray : UIColor.black
                    ]
                    let rect = CGRect(x: Self.margin, y: y, width: width, height: Self.pageSize.height)
                    (line.text as NSString).draw(with: rect, options: [.usesLineFragmentOrigin, .usesFontLeading],
                                                 attributes: attributes, context: nil)
                    y += Self.height(line, width: width) - (line.style == .heading ? 10 : 0)
                }
                let footer = T("report.footer", "\(index + 1)", "\(pages.count)", Self.checksum(page))
                let footerRect = CGRect(x: Self.margin, y: Self.pageSize.height - Self.margin - 18,
                                        width: width, height: 30)
                (footer as NSString).draw(with: footerRect, options: [.usesLineFragmentOrigin],
                                          attributes: [.font: UIFont.monospacedSystemFont(ofSize: 7, weight: .regular),
                                                       .foregroundColor: UIColor.darkGray], context: nil)
            }
        }
    }

    func writeFile() -> URL? {
        Exports.write(pdf(), name: T("report.filename") + ".pdf")
    }
}
