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

    static let firstPageLines = 26
    static let otherPageLines = 36

    static func tocPages(forLines n: Int) -> Int {
        n <= firstPageLines ? 1 : 1 + Int((Double(n - firstPageLines) / Double(otherPageLines)).rounded(.up))
    }

    /// Seitenplan ohne Zeichnen (testbar): Seiten je Papier kommen aus `pages`.
    static func plan(sections: [Section], hasContacts: Bool, contactPages: Int = 1, pages: (Doc) -> Int) -> Plan {
        let lineCount = sections.reduce(0) { $0 + 1 + $1.docs.count } + (hasContacts ? 1 : 0)
        let toc = tocPages(forLines: lineCount)
        var page = toc + 1
        var entries: [Entry] = []
        for (i, section) in sections.enumerated() {
            entries.append(Entry(title: "\(i + 1)  " + section.folder.title, page: page, isSection: true))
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
    static func write(title: String, date: Date = .now, sections: [Section], contacts: [String], url: (Doc) -> URL) throws -> URL {
        clear()
        let data = try build(title: title, date: date, sections: sections, contacts: contacts, url: url)
        try FileManager.default.createDirectory(at: workDirectory, withIntermediateDirectories: true)
        let file = workDirectory.appendingPathComponent(ArchiveExport.clean(title) + ".pdf")
        try data.write(to: file, options: [.atomic, .completeFileProtection])
        return file
    }

    /// Erstellt das PDF. `url(doc)` liefert die gespeicherte PDF des Papiers. Fehlt eine, scheitert es laut, statt eine
    /// unvollständige Mappe weiterzugeben.
    static func build(title: String, date: Date, sections: [Section], contacts: [String], url: (Doc) -> URL) throws -> Data {
        var docPDFs: [UUID: PDFDocument] = [:]
        for section in sections {
            for doc in section.docs {
                guard let pdf = PDFDocument(url: url(doc)), pdf.pageCount > 0 else { throw BuildError.missingPDF }
                docPDFs[doc.id] = pdf
            }
        }
        let layout = plan(sections: sections, hasContacts: !contacts.isEmpty, contactPages: contactPages(contacts).count) { docPDFs[$0.id]?.pageCount ?? 0 }

        let front = PDFDocument(data: renderTOC(title: title, date: date, plan: layout)) ?? PDFDocument()
        let outline = PDFOutline()
        var cursor = front.pageCount
        for section in sections {
            let sectionItem = PDFOutline()
            sectionItem.label = section.folder.title
            for doc in section.docs {
                guard let source = docPDFs[doc.id] else { continue }
                let first = cursor
                for i in 0..<source.pageCount {
                    if let page = source.page(at: i)?.copy() as? PDFPage {
                        front.insert(page, at: cursor)
                        cursor += 1
                    }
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
        if !contacts.isEmpty, let contactsDoc = PDFDocument(data: renderContacts(contacts)) {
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

    /// Dieselbe Schrift wie in der App.
    private enum Face { case title, number, bold, regular }
    private static func font(_ face: Face, _ size: CGFloat) -> UIFont {
        switch face {
        case .title, .bold: return Typo.uiFont(size, .semibold)
        case .number: return Typo.uiFont(size, .medium)
        case .regular: return Typo.uiFont(size)
        }
    }

    /// Lange Titel im Verzeichnis enden mit „…“, statt mitten im Wort abzubrechen.
    private static let oneLine: NSParagraphStyle = {
        let style = NSMutableParagraphStyle()
        style.lineBreakMode = .byTruncatingTail
        return style
    }()

    private static func renderTOC(title: String, date: Date, plan: Plan) -> Data {
        let a4 = PDFMaker.a4
        let renderer = UIGraphicsPDFRenderer(bounds: a4)
        let margin: CGFloat = 56
        let ink = UIColor(red: 0.106, green: 0.118, blue: 0.141, alpha: 1)
        let sub = UIColor(red: 0.322, green: 0.349, blue: 0.4, alpha: 1)
        let mark = UIColor(red: 0.478, green: 0.169, blue: 0.769, alpha: 1) // Violett #7A2BC4
        return renderer.pdfData { ctx in
            var remaining = plan.entries[...]
            for pageIndex in 0..<plan.tocPages {
                ctx.beginPage()
                var y = margin
                if pageIndex == 0 {
                    mark.setFill()
                    UIRectFill(CGRect(x: margin, y: y, width: 40, height: 6))
                    y += 18
                    let head = NSAttributedString(string: title, attributes: [
                        .font: font(.title, 25), .foregroundColor: ink])
                    head.draw(in: CGRect(x: margin, y: y, width: a4.width - 2 * margin, height: 90))
                    y += head.boundingRect(with: CGSize(width: a4.width - 2 * margin, height: 200),
                                           options: [.usesLineFragmentOrigin], context: nil).height + 6
                    let asOf = NSAttributedString(string: T("emergency.pdf.asof", date.numeric), attributes: [
                        .font: font(.number, 11), .foregroundColor: sub])
                    asOf.draw(at: CGPoint(x: margin, y: y))
                    y += 30
                    let tocHead = NSAttributedString(string: T("emergency.pdf.toc"), attributes: [
                        .font: font(.bold, 12), .foregroundColor: ink])
                    tocHead.draw(at: CGPoint(x: margin, y: y))
                    y += 18
                    ink.setFill()
                    UIRectFill(CGRect(x: margin, y: y, width: a4.width - 2 * margin, height: 2))
                    y += 10
                }
                let capacity = pageIndex == 0 ? firstPageLines : otherPageLines
                let slice = remaining.prefix(capacity)
                remaining = remaining.dropFirst(capacity)
                for entry in slice {
                    let indent: CGFloat = entry.isSection ? 0 : 18
                    let f = entry.isSection ? font(.bold, 13) : font(.regular, 12)
                    let text = NSAttributedString(string: entry.title, attributes: [.font: f, .foregroundColor: ink, .paragraphStyle: oneLine])
                    let num = NSAttributedString(string: "\(entry.page)", attributes: [
                        .font: font(.number, 12), .foregroundColor: ink])
                    let numWidth = num.size().width
                    text.draw(in: CGRect(x: margin + indent, y: y, width: a4.width - 2 * margin - indent - numWidth - 16, height: 18))
                    num.draw(at: CGPoint(x: a4.width - margin - numWidth, y: y))
                    sub.withAlphaComponent(0.5).setFill()
                    UIRectFill(CGRect(x: margin + indent, y: y + 19, width: a4.width - 2 * margin - indent, height: 0.5))
                    y += 24
                }
            }
        }
    }

    private static let contactMargin: CGFloat = 56
    private static let contactHead: CGFloat = 48

    /// Höhe einer Kontaktzeile samt Linie; lange Zeilen brechen um.
    private static func contactHeight(_ line: String) -> CGFloat {
        let width = PDFMaker.a4.width - 2 * contactMargin
        let box = (line as NSString).boundingRect(with: CGSize(width: width, height: 600), options: [.usesLineFragmentOrigin],
                                                  attributes: [.font: font(.regular, 14)], context: nil)
        return max(box.height.rounded(.up), 18) + 14
    }

    /// Kontakte auf Seiten verteilt. Kein Kontakt fällt weg, auch nicht der dreißigste.
    static func contactPages(_ contacts: [String]) -> [[String]] {
        var pages: [[String]] = []
        var y = CGFloat.infinity
        for line in contacts {
            let height = contactHeight(line)
            if y + height > PDFMaker.a4.height - contactMargin {
                pages.append([])
                y = contactMargin + (pages.count == 1 ? contactHead : 0)
            }
            pages[pages.count - 1].append(line)
            y += height
        }
        return pages
    }

    private static func renderContacts(_ contacts: [String]) -> Data {
        let a4 = PDFMaker.a4
        let margin = contactMargin
        let ink = UIColor(red: 0.106, green: 0.118, blue: 0.141, alpha: 1)
        return UIGraphicsPDFRenderer(bounds: a4).pdfData { ctx in
            for (i, lines) in contactPages(contacts).enumerated() {
                ctx.beginPage()
                var y = margin
                if i == 0 {
                    let head = NSAttributedString(string: T("emergency.pdf.contacts"), attributes: [
                        .font: font(.title, 21), .foregroundColor: ink])
                    head.draw(at: CGPoint(x: margin, y: y))
                    y += contactHead
                }
                for line in lines {
                    let height = contactHeight(line)
                    let text = NSAttributedString(string: line, attributes: [.font: font(.regular, 14), .foregroundColor: ink])
                    text.draw(in: CGRect(x: margin, y: y, width: a4.width - 2 * margin, height: height - 8))
                    ink.withAlphaComponent(0.3).setFill()
                    UIRectFill(CGRect(x: margin, y: y + height - 8, width: a4.width - 2 * margin, height: 0.5))
                    y += height
                }
            }
        }
    }
}
