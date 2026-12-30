import UIKit

// Gemeinsamer Baustein für PDF-Berichte (A4, Systemschrift): Titel, Abschnitte, Tabellen über mehrere Seiten
// mit wiederholtem Tabellenkopf, Fuß mit Vermerk (z. B. App-Fassung und Kopf-Prüfsumme) und „Seite x von y".
// Optional ein Anhang „Änderungsprotokoll" aus einem unveränderlichen Buch (`SealedChain`).
// Erzeugt nur Daten im Speicher; Teilen oder Sichern entscheidet die App.

/// Tabelle für einen Bericht. Zeilen werden nicht geteilt; passt eine nicht mehr, beginnt eine neue Seite.
public struct ReportTable {
    public struct Column {
        public let title: String
        /// Anteil an der Breite; alle Anteile werden zusammengerechnet.
        public let share: CGFloat
        public let alignment: NSTextAlignment

        public init(_ title: String, share: CGFloat = 1, alignment: NSTextAlignment = .left) {
            self.title = title
            self.share = share
            self.alignment = alignment
        }
    }

    public let columns: [Column]
    public let rows: [[String]]

    public init(columns: [Column], rows: [[String]]) {
        self.columns = columns
        self.rows = rows
    }
}

/// Ein Baustein im Bericht.
public enum ReportBlock {
    case heading(String)
    case paragraph(String)
    /// Zeilen „Beschriftung: Wert".
    case keyValues([(String, String)])
    case table(ReportTable)
    /// Kleiner grauer Hinweis.
    case note(String)
    case spacer(CGFloat)
    /// Eigene Zeichnung der App über die ganze Breite, z. B. ein Diagramm (UIKit). Sie wird nie über zwei Seiten geteilt.
    case drawing(height: CGFloat, draw: (CGRect) -> Void)
}

public struct ReportPDF {
    public var title: String
    public var subtitle: String?
    public var blocks: [ReportBlock]
    /// Vermerk links im Fuß jeder Seite, z. B. „Fahrtenbuch 1.0 · Kopf-Prüfsumme 3fa1…".
    public var footerNote: String?
    /// Seitenzahl im Fuß, z. B. für Apps mit eigener Sprachwahl. `nil` = „Seite x von y“ in der Sprache des iPhones.
    public var pageLabel: ((_ page: Int, _ count: Int) -> String)?
    /// So viele Zeilen einer Tabelle bleiben mindestens mit der Überschrift davor zusammen; passen sie nicht mehr, beginnt beides auf
    /// der nächsten Seite. 0 = wie bisher.
    public var leadingRows = 0

    public static let pageSize = CGSize(width: 595, height: 842)
    static let margin: CGFloat = 40
    static let top: CGFloat = 64
    static let bottom: CGFloat = 842 - 64

    public init(title: String, subtitle: String? = nil, blocks: [ReportBlock] = [], footerNote: String? = nil,
                pageLabel: ((_ page: Int, _ count: Int) -> String)? = nil) {
        self.title = title
        self.subtitle = subtitle
        self.blocks = blocks
        self.footerNote = footerNote
        self.pageLabel = pageLabel
    }

    /// Anhang „Änderungsprotokoll": Prüfergebnis der Kette und jede Korrektur mit Zeitpunkt und Grund.
    public static func changeLog(for chain: SealedChain, dateStyle: Date.FormatStyle = Date.FormatStyle(locale: TextLanguage.dates, calendar: TextLanguage.calendar)) -> [ReportBlock] {
        var result: [ReportBlock] = [.heading(L("report.changelog"))]
        switch chain.verify() {
        case nil:
            result.append(.note(L("report.chain.ok", chain.headHash)))
        case .broken(let line)?:
            result.append(.paragraph(L("report.chain.broken", line + 1)))
        case .some:
            break
        }
        let rows = chain.entries.filter { $0.kind == .correction }.map { entry in
            [String(entry.index + 1), entry.date.formatted(dateStyle), entry.corrects.map { String($0 + 1) } ?? "", entry.reason ?? ""]
        }
        if rows.isEmpty {
            result.append(.paragraph(L("report.changelog.empty")))
        } else {
            result.append(.table(ReportTable(columns: [
                .init(L("report.col.number"), share: 0.6, alignment: .right),
                .init(L("report.col.time"), share: 1.6),
                .init(L("report.col.corrects"), share: 0.9, alignment: .right),
                .init(L("report.col.reason"), share: 3),
            ], rows: rows)))
        }
        return result
    }

    /// Zahl der Seiten (ohne zu zeichnen).
    public var pageCount: Int { layout().count }

    /// Der Bericht als PDF.
    public func data() -> Data {
        let pages = layout()
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [kCGPDFContextTitle as String: title]
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: Self.pageSize), format: format)
        return renderer.pdfData { context in
            for (number, page) in pages.enumerated() {
                context.beginPage()
                if number > 0 {
                    NSAttributedString(string: title, attributes: Style.smallText).draw(
                        in: CGRect(x: Self.margin, y: 30, width: Self.pageSize.width - 2 * Self.margin, height: 14))
                }
                for item in page { item.draw() }
                let footerY = Self.pageSize.height - 44
                UIColor.lightGray.setFill()
                UIRectFill(CGRect(x: Self.margin, y: footerY - 6, width: Self.pageSize.width - 2 * Self.margin, height: 0.5))
                let pageText = NSAttributedString(string: pageLabel?(number + 1, pages.count) ?? L("report.page", number + 1, pages.count), attributes: Style.small(.right))
                pageText.draw(in: CGRect(x: Self.pageSize.width - Self.margin - 120, y: footerY, width: 120, height: 14))
                if let footerNote {
                    NSAttributedString(string: footerNote, attributes: Style.smallText).draw(
                        in: CGRect(x: Self.margin, y: footerY, width: Self.pageSize.width - 2 * Self.margin - 130, height: 24))
                }
            }
        }
    }

    // MARK: Aufteilen auf Seiten

    enum Item {
        case text(NSAttributedString, CGRect)
        case rule(CGRect)
        case fill(CGRect)
        case drawing(CGRect, (CGRect) -> Void)

        func draw() {
            switch self {
            case .text(let string, let rect): string.draw(with: rect, options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
            case .rule(let rect): UIColor.lightGray.setFill(); UIRectFill(rect)
            case .fill(let rect): UIColor(white: 0.95, alpha: 1).setFill(); UIRectFill(rect)
            case .drawing(let rect, let draw): draw(rect)
            }
        }
    }

    private struct Pager {
        var pages: [[Item]] = [[]]
        var y: CGFloat = ReportPDF.top
        let width = ReportPDF.pageSize.width - 2 * ReportPDF.margin

        mutating func newPage() {
            pages.append([])
            y = ReportPDF.top
        }

        /// Neue Seite, wenn `height` nicht mehr passt (außer die Seite ist noch leer).
        mutating func ensure(_ height: CGFloat) {
            if y + height > ReportPDF.bottom, y > ReportPDF.top { newPage() }
        }

        mutating func add(_ item: Item) { pages[pages.count - 1].append(item) }

        mutating func text(_ string: NSAttributedString, gapAfter: CGFloat) {
            let height = ReportPDF.height(of: string, width: width)
            ensure(height)
            add(.text(string, CGRect(x: ReportPDF.margin, y: y, width: width, height: height)))
            y += height + gapAfter
        }
    }

    static func height(of string: NSAttributedString, width: CGFloat) -> CGFloat {
        ceil(string.boundingRect(with: CGSize(width: width, height: .greatestFiniteMagnitude),
                                 options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil).height)
    }

    func layout() -> [[Item]] {
        var pager = Pager()
        pager.text(NSAttributedString(string: title, attributes: Style.title), gapAfter: subtitle == nil ? 14 : 4)
        if let subtitle { pager.text(NSAttributedString(string: subtitle, attributes: Style.note), gapAfter: 14) }
        for (index, block) in blocks.enumerated() {
            switch block {
            case .heading(let text):
                let heading = NSAttributedString(string: text, attributes: Style.heading)
                // Überschrift nicht allein unten auf der Seite stehen lassen.
                var needed: CGFloat = 60
                if leadingRows > 0, index + 1 < blocks.count, case .table(let table) = blocks[index + 1] {
                    needed = max(needed, 12 + Self.height(of: heading, width: pager.width) + startHeight(table, width: pager.width))
                }
                pager.ensure(needed)
                pager.y += 6
                pager.text(heading, gapAfter: 6)
            case .paragraph(let text):
                pager.text(NSAttributedString(string: text, attributes: Style.body), gapAfter: 8)
            case .note(let text):
                pager.text(NSAttributedString(string: text, attributes: Style.note), gapAfter: 8)
            case .keyValues(let pairs):
                let table = ReportTable(columns: [.init("", share: 1), .init("", share: 2)], rows: pairs.map { [$0.0, $0.1] })
                layoutTable(table, header: false, into: &pager)
            case .table(let table):
                layoutTable(table, header: true, into: &pager)
            case .spacer(let height):
                pager.y += height
            case .drawing(let height, let draw):
                pager.ensure(height)
                pager.add(.drawing(CGRect(x: Self.margin, y: pager.y, width: pager.width, height: height), draw))
                pager.y += height + 8
            }
        }
        return pager.pages
    }

    private static let columnGap: CGFloat = 8

    private static func columnWidths(_ table: ReportTable, width: CGFloat) -> [CGFloat] {
        let total = max(table.columns.reduce(0) { $0 + $1.share }, 0.0001)
        let usable = width - columnGap * CGFloat(max(table.columns.count - 1, 0))
        return table.columns.map { usable * $0.share / total }
    }

    /// Höhe des Tabellenkopfs mit den ersten `leadingRows` Zeilen.
    private func startHeight(_ table: ReportTable, width: CGFloat) -> CGFloat {
        let widths = Self.columnWidths(table, width: width)
        func rowHeight(_ values: [String], bold: Bool) -> CGFloat {
            let heights = zip(zip(values, table.columns), widths).map { pair, width -> CGFloat in
                let attributes = bold ? Style.cellBold(pair.1.alignment) : Style.cell(pair.1.alignment)
                return Self.height(of: NSAttributedString(string: pair.0, attributes: attributes), width: width)
            }
            return (heights.max() ?? 0) + 8
        }
        return table.rows.prefix(leadingRows).reduce(rowHeight(table.columns.map(\.title), bold: true)) { $0 + rowHeight($1, bold: false) }
    }

    private func layoutTable(_ table: ReportTable, header: Bool, into pager: inout Pager) {
        let gap = Self.columnGap
        let widths = Self.columnWidths(table, width: pager.width)

        func cells(_ values: [String], bold: Bool) -> (strings: [NSAttributedString], height: CGFloat) {
            let strings = table.columns.indices.map { index in
                NSAttributedString(string: index < values.count ? values[index] : "",
                                   attributes: bold ? Style.cellBold(table.columns[index].alignment) : Style.cell(table.columns[index].alignment))
            }
            let height = zip(strings, widths).map { Self.height(of: $0, width: $1) }.max() ?? 0
            return (strings, height)
        }

        func place(_ row: (strings: [NSAttributedString], height: CGFloat), shaded: Bool, into pager: inout Pager) {
            let padding: CGFloat = 4
            if shaded {
                pager.add(.fill(CGRect(x: ReportPDF.margin, y: pager.y, width: pager.width, height: row.height + 2 * padding)))
            }
            var x = ReportPDF.margin
            for (string, width) in zip(row.strings, widths) {
                pager.add(.text(string, CGRect(x: x, y: pager.y + padding, width: width, height: row.height)))
                x += width + gap
            }
            pager.y += row.height + 2 * padding
            pager.add(.rule(CGRect(x: ReportPDF.margin, y: pager.y, width: pager.width, height: 0.5)))
        }

        let head = cells(table.columns.map(\.title), bold: true)
        let headHeight = head.height + 8
        if header { pager.ensure(headHeight * 2); place(head, shaded: true, into: &pager) }
        for values in table.rows {
            let row = cells(values, bold: false)
            if pager.y + row.height + 8 > ReportPDF.bottom, pager.y > ReportPDF.top {
                pager.newPage()
                if header { place(head, shaded: true, into: &pager) }
            }
            place(row, shaded: false, into: &pager)
        }
        pager.y += 10
    }

    enum Style {
        static func paragraph(_ alignment: NSTextAlignment = .left) -> NSMutableParagraphStyle {
            let style = NSMutableParagraphStyle()
            style.alignment = alignment
            style.lineBreakMode = .byWordWrapping
            return style
        }
        static let title: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 20, weight: .bold), .foregroundColor: UIColor.black]
        static let heading: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 13, weight: .semibold), .foregroundColor: UIColor.black]
        static let body: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.black, .paragraphStyle: paragraph()]
        static let note: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 9), .foregroundColor: UIColor.darkGray, .paragraphStyle: paragraph()]
        static let smallText: [NSAttributedString.Key: Any] = small(.left)
        static func small(_ alignment: NSTextAlignment) -> [NSAttributedString.Key: Any] {
            [.font: UIFont.systemFont(ofSize: 8), .foregroundColor: UIColor.darkGray, .paragraphStyle: paragraph(alignment)]
        }
        static func cell(_ alignment: NSTextAlignment) -> [NSAttributedString.Key: Any] {
            [.font: UIFont.monospacedDigitSystemFont(ofSize: 9, weight: .regular), .foregroundColor: UIColor.black, .paragraphStyle: paragraph(alignment)]
        }
        static func cellBold(_ alignment: NSTextAlignment) -> [NSAttributedString.Key: Any] {
            [.font: UIFont.systemFont(ofSize: 9, weight: .semibold), .foregroundColor: UIColor.black, .paragraphStyle: paragraph(alignment)]
        }
    }
}
