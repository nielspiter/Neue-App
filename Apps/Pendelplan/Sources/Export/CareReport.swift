import SwiftUI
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
        enum Style: Hashable { case title, heading, body, small, houses }
        var text: String
        var style: Style
        /// Nur bei `houses`: Nächte je Zuhause; gezeichnet als zwei Häuser, deren Breite der Anteil ist.
        var share: CareShare?
    }

    var range: DayRange
    var sections: Set<Section>
    var data: AppData
    var calculator: PlanCalculator?
    var names: ParentNames
    var created = Date()
    /// Übergabe-Notizen (pünktlich, später, ausgefallen und der Text) nur nach bewusster Auswahl.
    var includesHandoverNotes = false
    /// Notizen zu Absprachen nur nach bewusster Auswahl.
    var includesSwapNotes = false

    // MARK: Inhalt

    func lines() -> [Line] {
        var out: [Line] = [
            Line(text: T("report.title"), style: .title),
            Line(text: T("report.period", Fmt.day(range.start), Fmt.day(range.end)), style: .body),
            Line(text: T("report.created", Fmt.dateTime(created)), style: .small),
            Line(text: T("report.neutral"), style: .small),
            Line(text: T("report.record.note"), style: .small)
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
        let whole = calculator.share(in: counted)
        out.append(Line(text: names(.me) + ": " + TN("count.nights", whole.me) + ", " + names(.other) + ": " + TN("count.nights", whole.other),
                        style: .houses, share: whole))
        var month = counted.start.firstOfMonth
        while month <= counted.end {
            let part = DayRange(max(month, counted.start), min(month.lastOfMonth, counted.end))
            let share = calculator.share(in: part)
            out.append(Line(text: T("report.plan.month", Fmt.monthYear(month),
                                    names(.me), TN("count.nights", share.me), "\(share.percentMe)",
                                    names(.other), TN("count.nights", share.other), "\(share.percentOther)"), style: .body))
            month = month.nextMonth
        }
        let total = calculator.share(in: counted)
        out.append(Line(text: T("report.plan.total", names(.me), TN("count.nights", total.me), "\(total.percentMe)",
                                names(.other), TN("count.nights", total.other), "\(total.percentOther)"), style: .body))
        return out
    }

    private func handoverLines() -> [Line] {
        var out = [Line(text: T("report.section.handovers"), style: .heading)]
        let changes = calculator.flatMap { calc in calc.covered(range).map { calc.changeovers(in: $0) } } ?? []
        // Notizen zu Tagen, an denen nach dem heutigen Plan keine Übergabe liegt, gehen nicht verloren.
        let changeDays = Set(changes.map(\.day))
        let notes = includesHandoverNotes ? data.handoverNotes : []
        let others = notes.filter { range.contains($0.day) && !changeDays.contains($0.day) }.sorted { $0.day < $1.day }
        if changes.isEmpty && others.isEmpty { out.append(Line(text: T("report.none"), style: .body)) }
        for change in changes {
            var text = T("report.handover", Fmt.day(change.day), Fmt.time(change.minutes), names(change.from), names(change.to))
            let note = notes.last(where: { $0.day == change.day })
            if let note {
                text += " · " + Fmt.outcome(note)
                if !note.text.isEmpty { text += " · " + note.text }
            }
            out.append(Line(text: text, style: .body))
            if let note { out += recordLines(created: note.createdAt, history: note.history) }
        }
        for note in others {
            let parts = [T("report.note", Fmt.day(note.day)), Fmt.outcome(note), note.text].filter { !$0.isEmpty }
            out.append(Line(text: parts.joined(separator: " · "), style: .body))
            out += recordLines(created: note.createdAt, history: note.history)
        }
        return out
    }

    private func expenseLines() -> [Line] {
        var out = [Line(text: T("report.section.expenses"), style: .heading)]
        let list = data.expenses.filter { range.contains($0.day) }.sorted { $0.day < $1.day }
        if list.isEmpty { out.append(Line(text: T("report.none"), style: .body)) }
        for expense in list {
            out.append(Line(text: T("report.expense", Fmt.day(expense.day), data.title(of: expense), Money2.format(expense.amountCents),
                                    names(expense.paidBy), names(.me), "\(expense.myShare)", names(.other), "\(100 - expense.myShare)",
                                    T("status.\(expense.status.rawValue)")), style: .body))
            out += recordLines(created: expense.createdAt, history: expense.history)
        }
        let balance = ExpenseBalance(list)
        out.append(Line(text: Fmt.balance(balance, names: names), style: .body))
        out.append(Line(text: T("report.balance.scope"), style: .small))
        return out
    }

    private func agreementLines() -> [Line] {
        var out = [Line(text: T("report.section.agreements"), style: .heading)]
        let list = data.swaps.filter { swap in swap.ranges.contains { range.intersection($0) != nil } }.sorted { $0.day < $1.day }
        if list.isEmpty { out.append(Line(text: T("report.none"), style: .body)) }
        for swap in list {
            var text = T("report.swap", Fmt.days(swap.range), names(swap.newCaretaker), names(swap.requestedBy),
                         T("swap.\(swap.response.rawValue)"))
            if let back = swap.returnRange { text += " · " + T("report.swap.return", Fmt.days(back), names(swap.newCaretaker.opposite)) }
            if let answered = swap.respondedOn { text += " · " + T("report.answered", Fmt.day(answered)) }
            if includesSwapNotes, !swap.note.isEmpty { text += " · " + swap.note }
            out.append(Line(text: text, style: .body))
            // Frühere Notizen gehen nur hinaus, wenn auch die heutige mitgeht.
            out += recordLines(created: swap.createdAt, history: swap.history, hidesNotes: !includesSwapNotes)
        }
        return out
    }

    // MARK: Wann eingetragen

    /// „Angelegt am …“ und je Änderung eine Zeile mit altem und neuem Wert.
    private func recordLines(created: Date?, history: [EntryChange]?, hidesNotes: Bool = false) -> [Line] {
        let made: String = created.map { T("report.record.created", Fmt.dateTime($0)) } ?? T("report.record.unknown")
        var out = [Line(text: made, style: .small)]
        for change in history ?? [] where !(hidesNotes && change.field == .note) {
            let text = T("report.record.changed", Fmt.dateTime(change.at), T("report.field.\(change.field.rawValue)"),
                         value(change.old, of: change.field), value(change.new, of: change.field))
            out.append(Line(text: text, style: .small))
        }
        return out
    }

    private func value(_ raw: String, of field: EntryChange.Field) -> String {
        if raw.isEmpty { return T("report.record.empty") }
        switch field {
        case .title, .note: return raw
        case .amount: return Int(raw).map { Money2.format($0) } ?? raw
        case .day: return CivilDay(iso: raw).map { Fmt.day($0) } ?? raw
        case .days, .returnDays:
            let days = raw.split(separator: "/").compactMap { CivilDay(iso: String($0)) }
            return days.count == 2 ? Fmt.days(DayRange(days[0], days[1])) : raw
        case .category: return T("category.\(raw)")
        case .share: return names(.me) + " " + raw + "\u{00A0}%"
        case .paidBy, .caretaker: return ParentRole(rawValue: raw).map { names($0) } ?? raw
        case .status: return T("status.\(raw)")
        case .response: return T("swap.\(raw)")
        case .outcome:
            let parts = raw.split(separator: ":").map(String.init)
            guard parts.count == 2, let outcome = HandoverOutcome(rawValue: parts[0]) else { return raw }
            return Fmt.outcome(HandoverNote(day: range.start, outcome: outcome, minutesLate: Int(parts[1]) ?? 0))
        }
    }

    // MARK: Seiten

    static let pageSize = CGSize(width: 595, height: 842) // A4 in Punkt
    static let margin: CGFloat = 48
    static let footerHeight: CGFloat = 40

    static func font(_ style: Line.Style) -> UIFont {
        switch style {
        case .title: return .systemFont(ofSize: 20, weight: .bold)
        case .heading: return .systemFont(ofSize: 14, weight: .semibold)
        case .body, .houses: return .systemFont(ofSize: 11)
        case .small: return .systemFont(ofSize: 9)
        }
    }

    static func spacing(_ style: Line.Style) -> CGFloat {
        switch style {
        case .title: return 8
        case .heading: return 6
        case .body, .small, .houses: return 4
        }
    }

    /// Höhe der zwei Häuser im PDF.
    static let houseHeight: CGFloat = 78

    static func height(_ line: Line, width: CGFloat) -> CGFloat {
        if line.style == .houses { return houseHeight + 16 }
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

    /// Fußzeile einer Seite, im PDF und in der Vorschau gleich.
    static func footer(_ page: [Line], number: Int, of count: Int) -> String {
        T("report.footer", "\(number)", "\(count)", checksum(page))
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
                    if let share = line.share {
                        drawHouses(share, in: CGRect(x: Self.margin, y: y + 4, width: width, height: Self.houseHeight))
                        y += Self.height(line, width: width)
                        continue
                    }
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
                let footer = Self.footer(page, number: index + 1, of: pages.count)
                let footerRect = CGRect(x: Self.margin, y: Self.pageSize.height - Self.margin - 18,
                                        width: width, height: 30)
                (footer as NSString).draw(with: footerRect, options: [.usesLineFragmentOrigin],
                                          attributes: [.font: UIFont.monospacedSystemFont(ofSize: 7, weight: .regular),
                                                       .foregroundColor: UIColor.darkGray], context: nil)
            }
        }
    }

    /// Zwei Häuser wie in der App: Satteldach und Pultdach, Breite = Anteil, darin Name und Nächte.
    private func drawHouses(_ share: CareShare, in rect: CGRect) {
        let left = ShareHouses.leftWidth(total: rect.width, me: share.me, other: share.other, gap: 4)
        let parts: [(ParentRole, CGRect, UIColor, UIColor)] = [
            (.me, CGRect(x: rect.minX, y: rect.minY, width: left, height: rect.height),
             UIColor(red: 0.949, green: 0.318, blue: 0.176, alpha: 1), UIColor(red: 0.082, green: 0.086, blue: 0.11, alpha: 1)),
            (.other, CGRect(x: rect.minX + left + 4, y: rect.minY, width: rect.width - left - 4, height: rect.height),
             UIColor(red: 0.184, green: 0.271, blue: 0.788, alpha: 1), .white)
        ]
        for (role, box, color, ink) in parts {
            color.setFill()
            UIBezierPath(cgPath: HouseShape(role: role, roof: 24).path(in: box).cgPath).fill()
            let center = NSMutableParagraphStyle()
            center.alignment = .center
            center.lineBreakMode = .byTruncatingTail
            let name = names(role) as NSString
            name.draw(in: CGRect(x: box.minX + 6, y: box.minY + 27, width: box.width - 12, height: 16),
                      withAttributes: [.font: UIFont.systemFont(ofSize: 11), .foregroundColor: ink, .paragraphStyle: center])
            let nights = TN("count.nights", share.days(role)) as NSString
            nights.draw(in: CGRect(x: box.minX + 6, y: box.minY + 44, width: box.width - 12, height: 20),
                        withAttributes: [.font: UIFont.systemFont(ofSize: 14, weight: .semibold), .foregroundColor: ink,
                                         .paragraphStyle: center])
        }
        UIColor.black.setFill()
        UIBezierPath(rect: CGRect(x: rect.minX, y: rect.maxY, width: rect.width, height: 1.5)).fill()
    }

    func writeFile() -> URL? {
        Exports.write(pdf(), name: T("report.filename") + ".pdf")
    }
}
