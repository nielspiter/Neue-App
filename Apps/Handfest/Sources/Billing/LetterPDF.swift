import UIKit
import PhotoCore

/// Zeichnet den Geschäftsbrief (Angebot, Rechnung, Schlussrechnung, Storno) auf A4. Bricht lange Positionslisten und
/// Notizen sauber auf weitere Seiten um; der Fuß mit Steuernummer und Bank steht auf jeder Seite.
struct LetterPDF {
    let doc: BillingDocument
    let company: Company
    var logo: UIImage?
    var payCode: UIImage?
    /// Merkt sich beim Zeichnen, wo auf der ersten Seite der Titel beginnt und die Endsumme aufhört.
    var spot: Spot?

    final class Spot {
        var top: CGFloat = 0
        /// `nil`, wenn die Endsumme erst auf einer Folgeseite steht.
        var bottom: CGFloat?
    }

    /// Der Ausschnitt der ersten Seite vom Titel bis einschließlich Endsumme, knapp ohne Ränder und Leerraum, in Punkten des Blatts.
    /// Für die Vorschau beim Senden. `nil`, wenn die Summe nicht mehr auf der ersten Seite steht.
    static func excerptArea(doc: BillingDocument, company: Company) -> CGRect? {
        let spot = Spot()
        _ = LetterPDF(doc: doc, company: company, spot: spot).data()
        guard let bottom = spot.bottom, bottom > spot.top else { return nil }
        return CGRect(x: left - 3, y: spot.top + 4, width: width + 6, height: bottom - 10 - spot.top)
    }

    private static let page = ReportPDF.pageSize
    private static let left: CGFloat = 57       // 20 mm, passend zum Fensterumschlag (DIN 5008)
    private static let right: CGFloat = 595 - 48
    private static let bottom: CGFloat = 842 - 96
    private static var width: CGFloat { right - left }
    /// Hier beginnt auf Folgeseiten der Inhalt unter dem Tabellenkopf.
    private static let tableTop: CGFloat = 64 + 17

    /// Teilt einen Text, der nicht ganz passt, hinter dem letzten Wort, das noch passt. `breaksWords`: Passt nicht einmal das erste
    /// Wort (auf einer leeren Seite), wird mitten darin getrennt; ein Zeichen geht immer, damit es weitergeht.
    static func split(_ value: String, breaksWords: Bool, fits: (String) -> Bool) -> (head: String, tail: String) {
        if fits(value) { return (value, "") }
        func longest(_ ends: [String.Index]) -> String.Index? {
            var low = 0, high = ends.count  // ends[..<low] passt, ends[high...] nicht
            while low < high {
                let middle = (low + high) / 2
                if fits(String(value[..<ends[middle]])) { low = middle + 1 } else { high = middle }
            }
            return low == 0 ? nil : ends[low - 1]
        }
        let spaces = value.indices.filter { value[$0].isWhitespace && $0 != value.startIndex }
        if let end = longest(spaces) {
            return (String(value[..<end]), String(value[end...].drop(while: \.isWhitespace)))
        }
        guard breaksWords else { return ("", value) }
        let characters = value.indices.dropFirst().map { $0 }
        let end = longest(characters) ?? characters.first ?? value.endIndex
        return (String(value[..<end]), String(value[end...]))
    }
    private static let ink = UIColor(red: 0.063, green: 0.078, blue: 0.094, alpha: 1)
    private static let muted = UIColor(red: 0.36, green: 0.39, blue: 0.44, alpha: 1)
    private static let line = UIColor(red: 0.85, green: 0.87, blue: 0.89, alpha: 1)

    private struct Style {
        var size: CGFloat
        var weight: UIFont.Weight = .regular
        var color: UIColor = LetterPDF.ink
        var alignment: NSTextAlignment = .left

        var attributes: [NSAttributedString.Key: Any] {
            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = alignment
            paragraph.lineBreakMode = .byWordWrapping
            paragraph.lineSpacing = size * 0.18
            return [.font: AppFont.ui(size: size, weight: weight), .foregroundColor: color, .paragraphStyle: paragraph]
        }
    }

    /// Erst rechnen (Seitenzahl), dann zeichnen: beide Male derselbe Ablauf.
    func data() -> Data {
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [kCGPDFContextTitle as String: DocumentPDF.title(doc) + " " + doc.number]
        let bounds = CGRect(origin: .zero, size: Self.page)
        var pages = 1
        _ = UIGraphicsPDFRenderer(bounds: bounds, format: format).pdfData { pages = draw(in: $0, pages: 1) }
        return UIGraphicsPDFRenderer(bounds: bounds, format: format).pdfData { _ = draw(in: $0, pages: pages) }
    }

    // MARK: Ablauf

    private func draw(in context: UIGraphicsPDFRendererContext, pages: Int) -> Int {
        var number = 0
        var y: CGFloat = 0
        func newPage() {
            context.beginPage()
            number += 1
            footer(page: number, of: pages)
            foldMarks(withHole: number == 1)
            y = number == 1 ? 40 : 64
            if number > 1 {
                text(DocumentPDF.title(doc) + " " + doc.number, Style(size: 8.5, color: Self.muted), x: Self.left, y: 36, width: Self.width)
            }
        }
        func ensure(_ height: CGFloat, header: (() -> Void)? = nil) {
            if y + height > Self.bottom {
                newPage()
                header?()
            }
        }

        /// Text, der über die Seite hinausliefe: Was noch passt, steht hier, der Rest auf den nächsten Seiten.
        func flow(_ value: String, _ style: Style, width: CGFloat, header: (() -> Void)? = nil) {
            var rest = value, isFresh = false
            while !rest.isEmpty {
                let room = Self.bottom - y
                let parts = Self.split(rest, breaksWords: isFresh) { height($0, style, width: width) <= room }
                if !parts.head.isEmpty {
                    text(parts.head, style, x: Self.left, y: y, width: width)
                    y += height(parts.head, style, width: width)
                }
                rest = parts.tail
                isFresh = !rest.isEmpty
                if isFresh {
                    newPage()
                    header?()
                }
            }
        }

        newPage()
        y = letterhead()
        spot?.top = y + 18
        y = title(at: y)

        // Positionen
        let columns = itemColumns
        func itemHeader() { y = tableHeader(columns, at: y) }
        itemHeader()
        for item in doc.items where !item.isSuggestion {
            let cells = itemCells(item)
            let detail = item.detail.trimmingCharacters(in: .whitespacesAndNewlines)
            let name = Style(size: 10, weight: .medium)
            let detailStyle = Style(size: 9, color: Self.muted)
            let nameHeight = height(item.title, name, width: columns[0].width)
            let detailHeight = detail.isEmpty ? 0 : height(detail, detailStyle, width: columns[0].width) + 2
            let rowHeight = nameHeight + detailHeight + 14
            // Höher als eine ganze Seite: Der Text läuft über die Seiten, Menge und Preis stehen an seinem Anfang.
            let isTall = rowHeight > Self.bottom - Self.tableTop
            ensure(isTall ? 80 : rowHeight, header: itemHeader)
            for (column, cell) in zip(columns.dropFirst(), cells) {
                text(cell, Style(size: 10, alignment: .right), x: column.x, y: y + 7, width: column.width)
            }
            if isTall {
                y += 7
                flow(item.title, name, width: columns[0].width, header: itemHeader)
                y += 2
                if !detail.isEmpty { flow(detail, detailStyle, width: columns[0].width, header: itemHeader) }
                y += 7
            } else {
                text(item.title, name, x: columns[0].x, y: y + 7, width: columns[0].width)
                if !detail.isEmpty { text(detail, detailStyle, x: columns[0].x, y: y + 9 + nameHeight, width: columns[0].width) }
                y += rowHeight
            }
            fill(Self.line, CGRect(x: Self.left, y: y, width: Self.width, height: 0.5))
        }

        // Summen
        let sums = DocumentSums(doc, money: DocumentPDF.euro)
        y += 14
        for row in sums.head {
            ensure(sumHeight(row))
            y = sumRow(row, at: y)
        }
        if !sums.deductions.isEmpty {
            y += 14
            ensure(20 + 18 + 18)
            text(T("sum.deductions"), Style(size: 10, weight: .semibold), x: Self.left, y: y, width: Self.width)
            y += 18
            let columns = deductionColumns
            func deductionHeader() { y = tableHeader(columns, at: y) }
            deductionHeader()
            for deduction in sums.deductions {
                for (index, part) in deduction.parts.enumerated() {
                    ensure(20, header: deductionHeader)
                    let values = [
                        index == 0 ? deduction.number : "",
                        index == 0 ? DocumentPDF.date(deduction.issueDate) : "",
                        DocumentPDF.money(part.netCents),
                        part.rate.shortText,
                        DocumentPDF.money(part.taxCents),
                        DocumentPDF.money(part.netCents + part.taxCents)
                    ]
                    for (offset, column) in columns.enumerated() {
                        text(values[offset], Style(size: 10, alignment: offset < 2 ? .left : .right), x: column.x, y: y + 4, width: column.width)
                    }
                    y += 20
                }
                fill(Self.line, CGRect(x: Self.left, y: y, width: Self.width, height: 0.5))
            }
            y += 12
        }
        for row in sums.rest {
            ensure(sumHeight(row))
            y = sumRow(row, at: y)
        }
        ensure(48)
        y = totalRow(sums.total, at: y + 4)
        spot?.bottom = number == 1 ? y - 8 : nil

        // Notiz, Storno-Satz, Zahlung
        for paragraph in ([DocumentPDF.stornoText(doc), doc.note].compactMap { $0 } + doc.addedTexts(money: DocumentPDF.euro, date: DocumentPDF.date)) {
            for block in paragraph.components(separatedBy: "\n") where !block.trimmingCharacters(in: .whitespaces).isEmpty {
                let style = Style(size: 10)
                let blockHeight = height(block, style, width: Self.width)
                if blockHeight <= 300 {
                    ensure(blockHeight)
                    text(block, style, x: Self.left, y: y, width: Self.width)
                    y += blockHeight
                } else {
                    ensure(60)
                    flow(block, style, width: Self.width)
                }
                y += 6
            }
        }
        if doc.kind.isInvoice, doc.cancelsNumber == nil, doc.cancelledByNumber == nil, !company.iban.isEmpty, doc.totals.dueCents > 0 {
            let side: CGFloat = payCode == nil ? 0 : 64
            let pay = T("pdf.payTo", DocumentPDF.euro(doc.totals.dueCents), company.iban, doc.number)
            let x = Self.left + (side > 0 ? side + 14 : 0)
            let payWidth = Self.right - x
            let payHeight = height(pay, Style(size: 10), width: payWidth)
            y += 10
            ensure(max(side, payHeight + 18))
            payCode?.draw(in: CGRect(x: Self.left, y: y, width: side, height: side))
            text(pay, Style(size: 10), x: x, y: y + (side > 0 ? 6 : 0), width: payWidth)
            if side > 0 { text(T("pdf.payCode"), Style(size: 8.5, color: Self.muted), x: x, y: y + 12 + payHeight, width: payWidth) }
            y += max(side, payHeight) + 8
        }
        return number
    }

    // MARK: Kopf

    /// Briefkopf, Anschrift links, Angaben rechts. Liefert die Höhe darunter.
    private func letterhead() -> CGFloat {
        let seller = company.party
        text(seller.name, Style(size: 18, weight: .bold), x: Self.left, y: 40, width: 320)
        let contact = [seller.phone, seller.email].filter { !$0.isEmpty }.joined(separator: " · ")
        let address = [seller.street, [seller.postcode, seller.city].filter { !$0.isEmpty }.joined(separator: " ")]
            .filter { !$0.isEmpty }.joined(separator: " · ")
        let nameHeight = height(seller.name, Style(size: 18, weight: .bold), width: 320)
        text([address, contact].filter { !$0.isEmpty }.joined(separator: "\n"), Style(size: 8.5, color: Self.muted),
             x: Self.left, y: 42 + nameHeight, width: 320)
        if let logo {
            logo.draw(in: DocumentPDF.fit(logo.size, in: CGRect(x: Self.right - 150, y: 36, width: 150, height: 54), alignRight: true))
        }
        text([seller.name, address].filter { !$0.isEmpty }.joined(separator: " · "), Style(size: 7, color: Self.muted),
             x: Self.left, y: 124, width: 250)
        // Feiner Strich unter der Absenderzeile wie im Fenster des Umschlags.
        fill(Self.line, CGRect(x: Self.left, y: 135, width: 240, height: 0.5))
        let customer = DocumentPDF.lines(doc.customer)
        let customerStyle = Style(size: 10.5)
        text(customer, customerStyle, x: Self.left, y: 142, width: 240)

        var y: CGFloat = 142
        for (label, value) in facts {
            let valueStyle = Style(size: 9.5, alignment: .right)
            text(label, Style(size: 9, color: Self.muted), x: 340, y: y, width: 90)
            text(value, valueStyle, x: 432, y: y, width: Self.right - 432)
            y += max(16, height(value, valueStyle, width: Self.right - 432) + 4)
        }
        return max(y, 142 + height(customer, customerStyle, width: 240), 214)
    }

    private var facts: [(String, String)] {
        var facts: [(String, String)] = [
            (T("pdf.number"), doc.number),
            (T("pdf.date"), DocumentPDF.date(doc.issueDate))
        ]
        if let original = doc.cancelsNumber { facts.append((T("pdf.cancels"), original)) }
        if doc.kind.isInvoice {
            if doc.isServicePending {
                facts.append((T("pdf.service"), T("pdf.servicePending")))
            } else if let service = doc.serviceText(DocumentPDF.date) {
                facts.append((doc.servicePeriod == nil ? T("pdf.serviceDate") : T("pdf.servicePeriod"), service))
            }
        }
        if let due = doc.dueDate, doc.cancelsNumber == nil {
            facts.append((doc.kind.isInvoice ? T("pdf.due") : T("pdf.validUntil"), DocumentPDF.date(due)))
        }
        if !doc.buyerReference.isEmpty { facts.append((T("pdf.reference"), doc.buyerReference)) }
        if !doc.customer.vatID.isEmpty { facts.append((T("pdf.buyerVatID"), FieldFormat.compact(doc.customer.vatID))) }
        return facts
    }

    private func title(at y: CGFloat) -> CGFloat {
        let style = Style(size: 20, weight: .semibold)
        let value = DocumentPDF.title(doc) + " " + doc.number
        text(value, style, x: Self.left, y: y + 26, width: Self.width)
        return y + 26 + height(value, style, width: Self.width) + 16
    }

    // MARK: Tabellen

    private struct Column {
        var title: String
        var x: CGFloat
        var width: CGFloat
        var alignment: NSTextAlignment
    }

    private func columns(_ specs: [(title: String, width: CGFloat, alignment: NSTextAlignment)]) -> [Column] {
        var x = Self.left
        return specs.map { spec in
            defer { x += spec.width + 8 }
            return Column(title: spec.title, x: x, width: spec.width, alignment: spec.alignment)
        }
    }

    private var itemColumns: [Column] {
        columns([(T("pdf.col.item"), Self.width - 268 - 32, .left), (T("pdf.col.qty"), 78, .right), (T("pdf.col.price"), 68, .right),
                 (T("pdf.col.tax"), 42, .right), (T("pdf.col.net"), 80, .right)])
    }

    private var deductionColumns: [Column] {
        columns([(T("pdf.number"), Self.width - 330 - 40, .left), (T("pdf.date"), 66, .left), (T("pdf.col.net"), 72, .right),
                 (T("pdf.col.tax"), 42, .right), (T("pdf.col.taxAmount"), 72, .right), (T("pdf.col.gross"), 78, .right)])
    }

    private func itemCells(_ item: LineItem) -> [String] {
        [
            DocumentPDF.quantity(milli: item.quantityMilli) + " " + DocumentPDF.unitText(item.unit),
            DocumentPDF.money(item.unitPriceCents),
            item.tax.shortText,
            DocumentPDF.money(item.netCents)
        ]
    }

    private func tableHeader(_ columns: [Column], at y: CGFloat) -> CGFloat {
        for column in columns {
            text(column.title, Style(size: 8.5, color: Self.muted, alignment: column.alignment), x: column.x, y: y, width: column.width)
        }
        fill(Self.ink, CGRect(x: Self.left, y: y + 16, width: Self.width, height: 0.8))
        return y + 17
    }

    // MARK: Summen

    private static let sumX: CGFloat = 300

    private func sumRow(_ row: DocumentSums.Row, at y: CGFloat) -> CGFloat {
        let weight: UIFont.Weight = row.strong ? .semibold : .regular
        let color = row.strong ? Self.ink : Self.muted
        text(row.title, Style(size: 10, weight: weight, color: color), x: Self.sumX, y: y, width: 160)
        text(DocumentPDF.euro(row.cents), Style(size: 10, weight: weight, alignment: .right), x: Self.sumX + 160, y: y, width: Self.right - Self.sumX - 160)
        return y + sumHeight(row)
    }

    private func sumHeight(_ row: DocumentSums.Row) -> CGFloat {
        max(18, height(row.title, Style(size: 10, weight: row.strong ? .semibold : .regular), width: 160) + 5)
    }

    /// Die Summe: 1 pt schwarze Linie darüber, dann Titel und große Zahl.
    private func totalRow(_ row: DocumentSums.Row, at y: CGFloat) -> CGFloat {
        fill(Self.ink, CGRect(x: Self.sumX, y: y, width: Self.right - Self.sumX, height: 1))
        text(row.title, Style(size: 11, weight: .semibold), x: Self.sumX, y: y + 11, width: 130)
        text(DocumentPDF.euro(row.cents), Style(size: 17, weight: .semibold, alignment: .right), x: Self.sumX + 100, y: y + 6, width: Self.right - Self.sumX - 100)
        return y + 51
    }

    // MARK: Fuß

    /// Falzmarken bei 105 und 210 mm, Lochmarke bei 148,5 mm (DIN 5008), am linken Rand.
    private func foldMarks(withHole: Bool) {
        fill(Self.line, CGRect(x: 14, y: 297.6, width: 12, height: 0.5))
        fill(Self.line, CGRect(x: 14, y: 595.3, width: 12, height: 0.5))
        if withHole { fill(Self.line, CGRect(x: 14, y: 421, width: 18, height: 0.5)) }
    }

    private func footer(page: Int, of pages: Int) {
        let y = Self.page.height - 76
        fill(Self.line, CGRect(x: Self.left, y: y, width: Self.width, height: 0.5))
        let seller = company.party
        let style = Style(size: 7.5, color: Self.muted)
        var tax: [String] = []
        if !seller.taxNumber.isEmpty { tax.append(T("pdf.taxNumber") + " " + seller.taxNumber) }
        if !seller.vatID.isEmpty { tax.append(T("pdf.vatID") + " " + FieldFormat.compact(seller.vatID)) }
        var bank: [String] = []
        if !company.bankName.isEmpty { bank.append(company.bankName) }
        if !company.iban.isEmpty { bank.append("IBAN " + company.iban) }
        if !company.bic.isEmpty { bank.append("BIC " + company.bic) }
        let column = (Self.width - 40) / 3
        text(DocumentPDF.lines(seller), style, x: Self.left, y: y + 8, width: column)
        text(tax.joined(separator: "\n"), style, x: Self.left + column + 10, y: y + 8, width: column)
        text(bank.joined(separator: "\n"), style, x: Self.left + 2 * (column + 10), y: y + 8, width: column + 20)
        if pages > 1 {
            text("\(page) / \(pages)", Style(size: 7.5, color: Self.muted, alignment: .right), x: Self.right - 60, y: Self.page.height - 24, width: 60)
        }
    }

    // MARK: Zeichnen

    private func height(_ value: String, _ style: Style, width: CGFloat) -> CGFloat {
        guard !value.isEmpty else { return 0 }
        return ceil(NSAttributedString(string: value, attributes: style.attributes)
            .boundingRect(with: CGSize(width: width, height: .greatestFiniteMagnitude),
                          options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil).height)
    }

    private func text(_ value: String, _ style: Style, x: CGFloat, y: CGFloat, width: CGFloat) {
        guard !value.isEmpty else { return }
        NSAttributedString(string: value, attributes: style.attributes)
            .draw(with: CGRect(x: x, y: y, width: width, height: height(value, style, width: width) + 2),
                  options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
    }

    private func fill(_ color: UIColor, _ rect: CGRect) {
        color.setFill()
        UIRectFill(rect)
    }
}
