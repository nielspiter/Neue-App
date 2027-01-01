import UIKit
import PDFKit

/// Notfallmappe (SOLL.md P7): ein PDF aus ganzen Mappen, vorne Titel und Inhaltsverzeichnis mit Seitenzahlen,
/// hinten das Kontaktblatt. Wird erst beim Teilen erstellt und nur auf dem iPhone (kein Server).
enum EmergencyBinder {
    /// Fertige Zusammenstellungen je Empfänger (Entwurf „Für wen?“).
    enum Recipient: String, CaseIterable, Identifiable {
        case family, doctor, neighbor

        var id: String { rawValue }

        var folders: [Folder] {
            switch self {
            case .family: return [.ids, .health, .insurance]
            case .doctor: return [.health, .ids]
            case .neighbor: return [.home]
            }
        }

        var title: String {
            switch self {
            case .family: return T("emergency.for.family")
            case .doctor: return T("emergency.for.doctor")
            case .neighbor: return T("emergency.for.neighbor")
            }
        }
    }

    struct Section {
        var folder: Folder
        var docs: [Doc]
    }

    /// Eine Zeile im Inhaltsverzeichnis.
    struct Entry: Equatable {
        var title: String
        var page: Int
        var isSection: Bool
    }

    struct Plan: Equatable {
        var tocPages: Int
        var entries: [Entry]
        var contactsPage: Int?
        var totalPages: Int
    }

    /// So viele Zeilen passen gut lesbar auf eine Verzeichnisseite.
    static let firstPageLines = 22
    static let otherPageLines = 30

    static func tocPages(forLines n: Int) -> Int {
        n <= firstPageLines ? 1 : 1 + Int((Double(n - firstPageLines) / Double(otherPageLines)).rounded(.up))
    }

    /// Seitenplan ohne Zeichnen (testbar): Seiten je Papier kommen aus `pages`.
    static func plan(sections: [Section], hasContacts: Bool, contactPages: Int = 1, pages: (Doc) -> Int) -> Plan {
        let lineCount = sections.reduce(0) { $0 + 1 + $1.docs.count } + (hasContacts ? 1 : 0)
        let toc = tocPages(forLines: lineCount)
        var page = toc + 1
        var entries: [Entry] = []
        for section in sections {
            entries.append(Entry(title: section.folder.title, page: page, isSection: true))
            for doc in section.docs {
                entries.append(Entry(title: doc.title, page: page, isSection: false))
                page += pages(doc)
            }
        }
        var contactsPage: Int?
        if hasContacts {
            contactsPage = page
            entries.append(Entry(title: T("emergency.pdf.contacts"), page: page, isSection: true))
            page += contactPages
        }
        return Plan(tocPages: toc, entries: entries, contactsPage: contactsPage, totalPages: page - 1)
    }

    /// Mappen in der Reihenfolge der Auswahl, leere Mappen fallen weg.
    static func sections(for folders: [Folder], in store: [Doc]) -> [Section] {
        folders.compactMap { folder in
            let docs = store.filter { $0.folder == folder }.sorted { $0.serial < $1.serial }
            return docs.isEmpty ? nil : Section(folder: folder, docs: docs)
        }
    }

    enum BuildError: Error { case missingPDF, failed }

    static var workDirectory: URL { FileManager.default.temporaryDirectory.appendingPathComponent("Notfallmappe", isDirectory: true) }

    /// Nach dem Teilen aufräumen: Ausweise und Gesundheitspapiere bleiben nicht als Kopie liegen.
    static func clear() { try? FileManager.default.removeItem(at: workDirectory) }

    /// Erstellt das PDF und legt es zum Teilen in den Zwischenspeicher.
    static func write(title: String, household: String = "", date: Date = AppClock.now, sections: [Section], contacts: [String], url: (Doc) -> URL) throws -> URL {
        clear()
        let data = try build(title: title, household: household, date: date, sections: sections, contacts: contacts, url: url)
        try FileManager.default.createDirectory(at: workDirectory, withIntermediateDirectories: true)
        let file = workDirectory.appendingPathComponent(ArchiveExport.clean([title, household].filter { !$0.isEmpty }.joined(separator: " ")) + ".pdf")
        try data.write(to: file, options: [.atomic, .completeFileProtection])
        return file
    }

    /// Erstellt das PDF. `url(doc)` liefert die gespeicherte PDF des Papiers. Fehlt eine, scheitert es laut, statt eine
    /// unvollständige Mappe weiterzugeben.
    static func build(title: String, household: String = "", date: Date, sections: [Section], contacts: [String], url: (Doc) -> URL) throws -> Data {
        var docPDFs: [UUID: PDFDocument] = [:]
        for section in sections {
            for doc in section.docs {
                guard let pdf = PDFDocument(url: url(doc)), pdf.pageCount > 0 else { throw BuildError.missingPDF }
                docPDFs[doc.id] = pdf
            }
        }
        let layout = plan(sections: sections, hasContacts: !contacts.isEmpty, contactPages: contactPages(contacts).count) { docPDFs[$0.id]?.pageCount ?? 0 }

        guard let front = PDFDocument(data: cover(title: title, household: household, date: date, plan: layout)) else { throw BuildError.failed }
        let outline = PDFOutline()
        var cursor = front.pageCount
        for section in sections {
            let sectionItem = PDFOutline()
            sectionItem.label = section.folder.title
            for doc in section.docs {
                guard let source = docPDFs[doc.id] else { continue }
                let first = cursor
                for i in 0..<source.pageCount {
                    guard let page = source.page(at: i)?.copy() as? PDFPage else { throw BuildError.missingPDF }
                    front.insert(page, at: cursor)
                    cursor += 1
                }
                let item = PDFOutline()
                item.label = doc.title
                if let p = front.page(at: first) { item.destination = PDFDestination(page: p, at: .zero) }
                sectionItem.insertChild(item, at: sectionItem.numberOfChildren)
            }
            if sectionItem.numberOfChildren > 0 {
                sectionItem.destination = sectionItem.child(at: 0)?.destination
                outline.insertChild(sectionItem, at: outline.numberOfChildren)
            }
        }
        if !contacts.isEmpty {
            guard let contactsDoc = PDFDocument(data: contactSheet(contacts)) else { throw BuildError.failed }
            let first = cursor
            for i in 0..<contactsDoc.pageCount {
                guard let page = contactsDoc.page(at: i)?.copy() as? PDFPage else { throw BuildError.failed }
                front.insert(page, at: cursor)
                cursor += 1
            }
            let item = PDFOutline()
            item.label = T("emergency.pdf.contacts")
            if let page = front.page(at: first) { item.destination = PDFDestination(page: page, at: .zero) }
            outline.insertChild(item, at: outline.numberOfChildren)
        }
        front.outlineRoot = outline
        guard let data = front.dataRepresentation() else { throw BuildError.failed }
        return data
    }

    // MARK: Zeichnen

    private static let ink = UIColor(red: 0.086, green: 0.090, blue: 0.110, alpha: 1)
    private static let sub = UIColor(red: 0.290, green: 0.314, blue: 0.376, alpha: 1)
    private static let margin: CGFloat = 56

    /// Lange Titel im Verzeichnis enden mit „…“, statt mitten im Wort abzubrechen.
    private static let oneLine: NSParagraphStyle = {
        let style = NSMutableParagraphStyle()
        style.lineBreakMode = .byTruncatingTail
        return style
    }()

    /// Eine Zeile in der Schrift der App; ist sie zu breit, wird sie kleiner, höchstens auf die Hälfte.
    private static func draw(_ text: String, size: CGFloat, semibold: Bool = false, color: UIColor = ink, x: CGFloat, y: CGFloat,
                             width: CGFloat, tracking: CGFloat = 0) {
        func styled(_ points: CGFloat) -> NSAttributedString {
            NSAttributedString(string: text, attributes: [.font: Typo.uiFont(points, semibold ? .semibold : .regular), .foregroundColor: color,
                                                          .paragraphStyle: oneLine, .kern: tracking])
        }
        let wide = styled(size).size().width
        let fitted = wide > width ? max(size * 0.5, (size * width / wide).rounded(.down)) : size
        let shown = styled(fitted)
        shown.draw(in: CGRect(x: x, y: y, width: width, height: shown.size().height + 2))
    }

    /// Titelblatt mit Verzeichnis, dasselbe wie das kleine Bild in der App. Die Zeilen rücken zusammen, wenn es viele sind.
    static func cover(title: String, household: String, date: Date, plan: Plan) -> Data {
        let a4 = PDFMaker.a4
        let wide = a4.width - 2 * margin
        return UIGraphicsPDFRenderer(bounds: a4).pdfData { ctx in
            var remaining = plan.entries[...]
            for pageIndex in 0..<plan.tocPages {
                ctx.beginPage()
                var top = margin
                if pageIndex == 0 {
                    draw(title, size: 46, semibold: true, x: margin, y: 70, width: wide, tracking: -1)
                    var y: CGFloat = 130
                    if !household.isEmpty {
                        draw(household, size: 24, x: margin, y: y, width: wide)
                        y += 34
                    }
                    draw(T("emergency.pdf.asof", date.numeric), size: 17, color: sub, x: margin, y: y, width: wide)
                    ink.setFill()
                    UIRectFill(CGRect(x: margin, y: 236, width: wide, height: 2))
                    top = 262
                }
                let slice = remaining.prefix(pageIndex == 0 ? firstPageLines : otherPageLines)
                remaining = remaining.dropFirst(slice.count)
                let step = min(48, (a4.height - margin - top) / CGFloat(max(slice.count, 1)))
                // Ab 34 Punkt Abstand steht die Schrift in voller Größe.
                let size = 24 * min(1, step / 34)
                for (row, entry) in slice.enumerated() {
                    let y = top + CGFloat(row) * step
                    let indent: CGFloat = entry.isSection ? 0 : 24
                    let color = entry.isSection ? ink : sub
                    let number = NSAttributedString(string: "\(entry.page)", attributes: [
                        .font: Typo.uiFont(size, entry.isSection ? .semibold : .regular), .foregroundColor: color])
                    let numberWidth = number.size().width
                    number.draw(at: CGPoint(x: a4.width - margin - numberWidth, y: y))
                    NSAttributedString(string: entry.title, attributes: [
                        .font: Typo.uiFont(size, entry.isSection ? .semibold : .regular), .foregroundColor: color, .paragraphStyle: oneLine])
                        .draw(in: CGRect(x: margin + indent, y: y, width: wide - indent - numberWidth - 16, height: size * 1.5))
                }
            }
        }
    }

    // MARK: Kontaktblatt

    private static let contactHead: CGFloat = 92

    /// „Hausarzt Dr. Kraus, 0151 555 0134“: Name und Nummer stehen auf dem Blatt untereinander.
    static func contactParts(_ line: String) -> (name: String, detail: String?) {
        guard let cut = [", ", " · "].compactMap({ line.range(of: $0, options: .backwards) }).max(by: { $0.lowerBound < $1.lowerBound }),
              line[cut.upperBound...].contains(where: \.isNumber) else { return (line, nil) }
        return (String(line[..<cut.lowerBound]), String(line[cut.upperBound...]))
    }

    private static func contactText(_ line: String) -> NSAttributedString {
        let parts = contactParts(line)
        let text = NSMutableAttributedString(string: parts.name, attributes: [.font: Typo.uiFont(25, .semibold), .foregroundColor: ink])
        if let detail = parts.detail {
            text.append(NSAttributedString(string: "\n" + detail, attributes: [.font: Typo.uiFont(25), .foregroundColor: ink]))
        }
        return text
    }

    /// Höhe eines Kontakts samt Abstand; lange Zeilen brechen um.
    private static func contactHeight(_ line: String) -> CGFloat {
        let box = contactText(line).boundingRect(with: CGSize(width: PDFMaker.a4.width - 2 * margin, height: 600),
                                                 options: [.usesLineFragmentOrigin], context: nil)
        return box.height.rounded(.up) + 28
    }

    /// Kontakte auf Seiten verteilt. Kein Kontakt fällt weg, auch nicht der dreißigste.
    static func contactPages(_ contacts: [String]) -> [[String]] {
        var pages: [[String]] = []
        var y = CGFloat.infinity
        for line in contacts {
            let height = contactHeight(line)
            if y + height > PDFMaker.a4.height - margin {
                pages.append([])
                y = margin + (pages.count == 1 ? contactHead : 0)
            }
            pages[pages.count - 1].append(line)
            y += height
        }
        return pages
    }

    static func contactSheet(_ contacts: [String]) -> Data {
        let a4 = PDFMaker.a4
        let wide = a4.width - 2 * margin
        return UIGraphicsPDFRenderer(bounds: a4).pdfData { ctx in
            for (i, lines) in contactPages(contacts).enumerated() {
                ctx.beginPage()
                var y = margin
                if i == 0 {
                    draw(T("emergency.pdf.contacts"), size: 40, semibold: true, x: margin, y: y, width: wide, tracking: -0.8)
                    ink.setFill()
                    UIRectFill(CGRect(x: margin, y: y + 62, width: wide, height: 2))
                    y += contactHead
                }
                for line in lines {
                    let height = contactHeight(line)
                    contactText(line).draw(with: CGRect(x: margin, y: y, width: wide, height: height), options: [.usesLineFragmentOrigin], context: nil)
                    y += height
                }
            }
        }
    }
}
