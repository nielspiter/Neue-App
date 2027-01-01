import UIKit

/// Fertige Dateien zum Weitergeben: Inventarliste und Schadensliste als PDF, Tabelle als CSV.
/// Alles entsteht auf dem iPhone. Export ist immer frei, auch ohne Abo.
enum Export {
    enum Kind {
        /// Ganze Liste, nach Räumen.
        case inventory
        /// Nur betroffene Stücke, mit Schadensdatum und Frist.
        case claim(date: Date)
        /// Schadensakte: Ursache, Aktenzeichen und je Stück, was damit passiert ist.
        case damage(ClaimDraft)
    }

    /// Ein Raum mit seinen Einträgen, so wie er in der Datei stehen soll.
    struct Section {
        var title: String
        var items: [Item]
        /// Fotos vom ganzen Raum.
        var photos: [Data] = []
    }

    /// Wie der Bericht aufgebaut ist (wie bei den besten Inventar-Apps einstellbar).
    struct Options: Equatable {
        enum Grouping: String, CaseIterable, Identifiable {
            case room, category, value
            var id: String { rawValue }
            var title: String { T("report.group.\(rawValue)") }
        }
        var grouping: Grouping = .room
        var largePhotos = false
        var allPhotos = false
        var receipts = true
    }

    /// Abschnitte nach gewählter Ordnung: Raum, Warengruppe oder eine Liste nach Wert.
    static func sections(rooms: [Room], grouping: Options.Grouping) -> [Section] {
        let items = rooms.flatMap(\.items).sorted { $0.totalRange.high > $1.totalRange.high }
        switch grouping {
        case .room:
            return sections(rooms: rooms)
        case .category:
            return Dictionary(grouping: items, by: \.category)
                .map { Section(title: $0.key.title, items: $0.value) }
                .sorted { Totals(items: $0.items).all.high > Totals(items: $1.items).all.high }
        case .value:
            return items.isEmpty ? [] : [Section(title: T("report.group.value.title"), items: items)]
        }
    }

    static func sections(rooms: [Room], only selected: Set<UUID>? = nil) -> [Section] {
        rooms.compactMap { room in
            let items = room.sortedItems.filter { selected?.contains($0.id) ?? true }
            return items.isEmpty ? nil : Section(title: room.name, items: items, photos: room.overviewPhotos)
        }
    }

    static func fileURL(_ base: String, ext: String) -> URL {
        // Tag nach der Uhr des Nutzers, nicht nach Greenwich: abends stand sonst schon der nächste Tag im Namen.
        let day = Date.now.formatted(Date.ISO8601FormatStyle(timeZone: .current).year().month().day())
        return FileManager.default.temporaryDirectory.appendingPathComponent("\(base)-\(day).\(ext)")
    }

    // MARK: CSV

    static func csv(sections: [Section]) -> String {
        let header = [T("col.room"), T("col.item"), T("col.brand"), T("col.serial"), T("col.category"), T("col.qty"),
                      T("col.date"), T("col.price"), T("col.newvalue.low"), T("col.newvalue.high"), T("col.source"),
                      T("col.receipt"), T("col.valuable"), T("col.warranty"), T("col.note")]
        var lines = [header.map(cell).joined(separator: ";")]
        for section in sections {
            for item in section.items {
                // Schätzungen gerundet, wie in der App (Messlatte Nr. 38).
                let range = item.shownRange
                let hasValue = item.valueSource == .own || item.valueSource == .estimated
                let row: [String] = [
                    section.title, item.name, item.brandModel, item.serial, item.category.title,
                    item.isCountEstimated ? T("qty.about.cell", "\(item.count)") : "\(item.count)",
                    item.purchaseDate.map { $0.numericText } ?? "",
                    // Fremde Währung steht mit ihrem Zeichen da, damit keine Tabelle sie als Euro addiert.
                    item.purchaseTotal.map(Euro.plain) ?? item.foreignPriceText ?? "",
                    // Kein heutiger Wert heißt leer, nicht 0; ein Kaufpreis steht nur in seiner eigenen Spalte.
                    hasValue ? Euro.plain(range.low) : "", hasValue ? Euro.plain(range.high) : "", item.valueLabel,
                    item.hasReceipt ? T("common.yes") : T("common.no"),
                    item.isValuableByHintOnly ? T("valuable.hint.short") : (item.isValuable ? T("common.yes") : T("common.no")),
                    item.warrantyUntil.map { $0.numericText } ?? "", item.note
                ]
                lines.append(row.map(cell).joined(separator: ";"))
            }
        }
        // Mit BOM, damit Excel die Umlaute richtig liest.
        return "\u{FEFF}" + lines.joined(separator: "\r\n") + "\r\n"
    }

    static func cell(_ value: String) -> String {
        var clean = value
        for mark in ["\r\n", "\n", "\r", "\t"] { clean = clean.replacingOccurrences(of: mark, with: " ") }
        guard clean.contains(";") || clean.contains("\"") || clean.hasPrefix("=") || clean.hasPrefix("+") || clean.hasPrefix("-") || clean.hasPrefix("@") else {
            return clean
        }
        // Anführungszeichen verdoppeln; Formeln entschärfen (Tabellenprogramme würden sie sonst ausführen).
        let safe = (clean.hasPrefix("=") || clean.hasPrefix("+") || clean.hasPrefix("@") || (clean.hasPrefix("-") && Double(clean) == nil)) ? "'" + clean : clean
        return "\"" + safe.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    static func writeCSV(sections: [Section]) -> URL? {
        let url = fileURL(T("file.inventory"), ext: "csv")
        do {
            try TableRegion.adapted(csv(sections: sections)).write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }

    // MARK: Fotos als ZIP

    /// Alle Fotos und Belege je Raum in einer ZIP-Datei, dazu die Tabelle. Gut für eine zweite Sicherung außer Haus.
    static func photoArchive(sections: [Section]) -> Data {
        var zip = ZipArchive()
        var used = Set<String>()
        func unique(_ path: String) -> String {
            var candidate = path
            var n = 2
            while used.contains(candidate) {
                let base = (path as NSString).deletingPathExtension
                candidate = "\(base) (\(n)).jpg"
                n += 1
            }
            used.insert(candidate)
            return candidate
        }
        for section in sections {
            let folder = fileName(section.title)
            for (number, photo) in section.photos.enumerated() { zip.add(unique("\(folder)/00 \(T("zip.room")) \(number + 1).jpg"), photo) }
            for (index, item) in section.items.enumerated() {
                let base = "\(folder)/\(String(format: "%02d", index + 1)) \(fileName(item.name.isEmpty ? T("item.unnamed") : item.name))"
                if let photo = item.photo { zip.add(unique("\(base).jpg"), photo) }
                for (number, extra) in item.morePhotos.enumerated() { zip.add(unique("\(base) \(T("zip.photo")) \(number + 2).jpg"), extra) }
                for (number, page) in item.receiptPages.enumerated() {
                    zip.add(unique("\(base) \(T("zip.receipt"))\(number == 0 ? "" : " \(number + 1)").jpg"), page)
                }
            }
        }
        zip.add("\(fileName(T("file.inventory"))).csv", Data(TableRegion.adapted(csv(sections: sections)).utf8))
        return zip.finished()
    }

    static func writePhotoArchive(sections: [Section]) -> URL? {
        let url = fileURL(T("file.photos"), ext: "zip")
        do {
            try photoArchive(sections: sections).write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    /// Ordner- und Dateinamen ohne Zeichen, die Dateisysteme stören.
    static func fileName(_ text: String) -> String {
        let bad = CharacterSet(charactersIn: "/\\:?*\"<>|")
        let cleaned = text.components(separatedBy: bad).joined(separator: "-").trimmingCharacters(in: .whitespaces)
        return String(cleaned.prefix(60))
    }

    // MARK: PDF

    static func writePDF(kind: Kind, sections: [Section], check: SumComparison?, options: Options = Options()) -> URL? {
        let base: String
        switch kind {
        case .inventory: base = T("file.inventory")
        case .claim, .damage: base = T("file.claim")
        }
        let url = fileURL(base, ext: "pdf")
        let data = pdfData(kind: kind, sections: sections, check: check, options: options)
        do {
            try data.write(to: url)
            return url
        } catch {
            return nil
        }
    }

    private static func damage(of item: Item, in kind: Kind) -> ClaimDraft.Damage? {
        if case .damage(let draft) = kind { return draft.damage(of: item.id) }
        return nil
    }

    /// Wie viele Stücke gemeint sind: in der Schadensakte nur die betroffenen, sonst alle.
    static func portion(_ item: Item, in kind: Kind) -> Portion {
        if case .damage(let draft) = kind { return draft.portion(of: item) }
        return Portion(item)
    }

    /// Liste für die Polizei: gleiche Stücke, gleiche Anzahl wie davor, nur Beschreibung.
    static func policeLines(_ portions: [Portion]) -> [String] {
        portions.enumerated().map { index, portion in
            let item = portion.item
            let brand = item.brandModel.isEmpty ? "" : ", \(item.brandModel)"
            let serial = item.serial.isEmpty ? "" : ", \(T("pdf.serial")) \(item.serial)"
            return "\(index + 1). \(portion.title(item.displayName))\(brand)\(serial)"
        }
    }

    /// Angaben zu einem Eintrag. Je Zahl die Herkunft: Schätzung, eigene Angabe, laut Beleg; nie ein Wert ohne Zusatz.
    static func facts(_ portion: Portion, receiptsAttached: Bool) -> [String] {
        let item = portion.item
        var facts: [String] = []
        if portion.isPart { facts.append(T("pdf.part", "\(portion.count)", "\(item.count)")) }
        facts.append("\(T("pdf.newvalue")) \(portion.valueText) (\(item.valueLabel))")
        if let paid = portion.purchaseTotal { facts.append("\(T("pdf.price")) \(Euro.exact(paid)) (\(priceOrigin(portion)))") }
        if let foreign = item.foreignPriceText {
            facts.append("\(T("pdf.price")) \(foreign) (\(portion.isPart ? T("pdf.origin.foreign.all", "\(item.count)") : T("pdf.origin.foreign")))")
        }
        if let date = item.purchaseDate { facts.append("\(T("pdf.date")) \(date.numericText)") }
        // „Im Anhang“ nur, wenn die Belege wirklich angehängt werden.
        facts.append(item.hasReceipt ? (receiptsAttached ? T("pdf.receipt.yes") : T("item.hasreceipt")) : T("pdf.receipt.no"))
        if let until = item.warrantyUntil { facts.append("\(T("pdf.warranty")) \(until.numericText)") }
        return facts
    }

    /// „Laut Beleg“ heißt ein Kaufpreis nur, wenn genau dieser Betrag vom Beleg übernommen ist; ein Teil davon nennt den ganzen Betrag dazu.
    static func priceOrigin(_ portion: Portion) -> String {
        let item = portion.item
        guard item.hasReceipt else { return T("pdf.origin.own") }
        guard let total = item.receiptTotal else { return T("pdf.origin.own.receipt") }
        return portion.isPart ? T("pdf.origin.receipt.part", Euro.exact(total), "\(item.count)") : T("pdf.origin.receipt")
    }

    /// Die Polizei bekommt eine Liste bei Einbruch; bei Wasser oder Sturm gehört sie nicht in die Akte.
    static func wantsPoliceList(_ kind: Kind) -> Bool {
        switch kind {
        case .inventory: return false
        case .claim: return true
        case .damage(let draft): return draft.cause == .burglary
        }
    }

    static func pdfData(kind: Kind, sections: [Section], check: SumComparison?, options: Options = Options()) -> Data {
        let page = CGRect(x: 0, y: 0, width: 595, height: 842) // A4
        let renderer = UIGraphicsPDFRenderer(bounds: page)
        return renderer.pdfData { context in
            var writer = PDFWriter(context: context, page: page)
            writer.newPage()
            let all = sections.flatMap(\.items)
            let portions = all.map { portion($0, in: kind) }
            let totals = Totals(portions: portions)

            switch kind {
            case .inventory:
                writer.title(T("pdf.inventory.title"))
                writer.line(T("pdf.created", Date.now.longText), style: .small)
                writer.gap(8)
                writer.line(T("pdf.total", totals.allText, T("n.things", totals.itemCount), T("n.pieces", totals.pieceCount)), style: .bold)
                writer.line(T("pdf.split", Euro.exact(totals.own), totals.estimatedText), style: .body)
                if totals.purchaseOnly > 0 {
                    writer.line(T("pdf.split.purchase", Euro.exact(totals.purchaseOnly)), style: .body)
                }
                writer.line(T("pdf.purchases", Euro.exact(totals.purchaseSum), "\(totals.purchaseCount)", "\(totals.receiptCount)"), style: .body)
                if let check, check.insuredSum > 0 {
                    writer.line(T("pdf.insured", Euro.euro(check.insuredSum)), style: .body)
                }
            case .claim(let date):
                writer.title(T("pdf.claim.title"))
                writer.line(T("pdf.claim.date", date.longText), style: .bold)
                writer.line(T("pdf.claim.count", T("n.things", totals.itemCount), T("n.pieces", totals.pieceCount), totals.allText), style: .body)
            case .damage(let draft):
                writer.title(T("pdf.claim.title"))
                writer.line(T("pdf.claim.date", draft.date.longText), style: .bold)
                if let cause = draft.cause { writer.line(T("pdf.claim.cause", cause.title), style: .body) }
                if !draft.claimNumber.isEmpty { writer.line(T("pdf.claim.number", draft.claimNumber), style: .body) }
                if !draft.policeReference.isEmpty { writer.line(T("pdf.claim.police", draft.policeReference), style: .body) }
                writer.line(T("pdf.claim.count", T("n.things", totals.itemCount), T("n.pieces", totals.pieceCount), totals.allText), style: .body)
            }
            if let open = totals.openNote { writer.line(open, style: .body) }
            writer.gap(6)
            writer.line(T("pdf.honest"), style: .small)
            writer.gap(14)

            for section in sections {
                let sum = Totals(portions: section.items.map { portion($0, in: kind) })
                writer.heading("\(section.title) · \(sum.allText)")
                if options.allPhotos { writer.strip(section.photos) }
                for item in section.items { writer.item(portion(item, in: kind), options: options, damage: damage(of: item, in: kind)) }
                writer.gap(10)
            }

            if wantsPoliceList(kind) {
                writer.newPage()
                writer.title(T("pdf.police.title"))
                writer.line(T("pdf.police.sub"), style: .small)
                writer.gap(10)
                for text in policeLines(portions) { writer.line(text, style: .body) }
            }

            var receipts: [(name: String, image: UIImage, isDocument: Bool)] = []
            for item in all {
                let pages = item.receiptPages.compactMap { UIImage(data: $0) }
                for (index, image) in pages.enumerated() {
                    let name = pages.count > 1 ? "\(item.displayName) (\(index + 1)/\(pages.count))" : item.displayName
                    receipts.append((name, image, item.isReceiptDocument))
                }
            }
            if options.receipts, !receipts.isEmpty {
                writer.newPage()
                writer.title(T("pdf.receipts.title"))
                for receipt in receipts { writer.image(receipt.image, caption: receipt.name, isDocument: receipt.isDocument) }
            }
        }
    }
}

/// Schreibt Text und Bilder untereinander auf A4-Seiten und beginnt bei Bedarf eine neue Seite.
struct PDFWriter {
    enum Style { case title, heading, bold, body, small }

    let context: UIGraphicsPDFRendererContext
    let page: CGRect
    let margin: CGFloat = 42
    var y: CGFloat = 0
    var pageNumber = 0

    init(context: UIGraphicsPDFRendererContext, page: CGRect) {
        self.context = context
        self.page = page
    }

    var width: CGFloat { page.width - margin * 2 }

    mutating func newPage() {
        context.beginPage()
        pageNumber += 1
        y = margin
        let footer = NSAttributedString(string: "Habgut · \(T("pdf.page")) \(pageNumber)", attributes: Self.attributes(.small))
        footer.draw(at: CGPoint(x: margin, y: page.height - margin + 12))
    }

    mutating func ensure(_ height: CGFloat) {
        if y + height > page.height - margin { newPage() }
    }

    mutating func gap(_ height: CGFloat) { y += height }

    mutating func title(_ text: String) { line(text, style: .title); gap(4) }

    mutating func heading(_ text: String) {
        ensure(60)
        gap(4)
        line(text, style: .heading)
        let cg = context.cgContext
        cg.setStrokeColor(UIColor.gray.withAlphaComponent(0.5).cgColor)
        cg.setLineWidth(0.5)
        cg.move(to: CGPoint(x: margin, y: y + 2))
        cg.addLine(to: CGPoint(x: margin + width, y: y + 2))
        cg.strokePath()
        gap(8)
    }

    mutating func line(_ text: String, style: Style, indent: CGFloat = 0) {
        let string = NSAttributedString(string: text, attributes: Self.attributes(style))
        let size = string.boundingRect(with: CGSize(width: width - indent, height: .greatestFiniteMagnitude),
                                       options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
        ensure(ceil(size.height))
        string.draw(with: CGRect(x: margin + indent, y: y, width: width - indent, height: ceil(size.height)),
                    options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil)
        y += ceil(size.height) + 2
    }

    /// Ein Eintrag: kleines Foto links, rechts Bezeichnung und alle Angaben, die ein Versicherer sehen will.
    mutating func item(_ portion: Portion, options: Export.Options = Export.Options(), damage: ClaimDraft.Damage? = nil) {
        let item = portion.item
        let thumb: CGFloat = options.largePhotos ? 110 : 54
        ensure(thumb + 8)
        let top = y
        if let data = item.photo, let image = UIImage(data: data) {
            draw(image, in: CGRect(x: margin, y: top, width: thumb, height: thumb))
        }
        let indent = thumb + 10
        let brand = item.brandModel.isEmpty ? "" : " · \(item.brandModel)"
        let state = damage.map { " · \($0.title)" } ?? ""
        line("\(portion.title(item.displayName))\(brand)\(state)", style: .bold, indent: indent)
        line(Export.facts(portion, receiptsAttached: options.receipts).joined(separator: " · "), style: .body, indent: indent)
        var extra: [String] = [item.category.title, item.condition.title]
        if !item.serial.isEmpty { extra.append("\(T("pdf.serial")) \(item.serial)") }
        if item.isValuable { extra.append(item.valuableLabel) }
        if !item.note.isEmpty { extra.append(item.note) }
        let more = item.morePhotos
        if !more.isEmpty { extra.append(T("pdf.photos", more.count + (item.photo == nil ? 0 : 1))) }
        if portion.isCountEstimated { extra.append(T("pdf.count.estimated")) }
        line(extra.joined(separator: " · "), style: .small, indent: indent)
        y = max(y, top + thumb) + 8
        // Weitere Fotos als Reihe darunter, wenn gewünscht.
        if options.allPhotos, !more.isEmpty {
            let side: CGFloat = options.largePhotos ? 90 : 60
            ensure(side + 8)
            var x = margin + indent
            for data in more {
                guard let image = UIImage(data: data) else { continue }
                if x + side > margin + width {
                    y += side + 6
                    ensure(side + 8)
                    x = margin + indent
                }
                draw(image, in: CGRect(x: x, y: y, width: side, height: side))
                x += side + 6
            }
            y += side + 10
        }
    }

    /// Reihe kleiner Raumfotos.
    mutating func strip(_ photos: [Data]) {
        guard !photos.isEmpty else { return }
        let size = CGSize(width: 120, height: 90)
        ensure(size.height + 10)
        var x = margin
        for data in photos {
            guard let image = UIImage(data: data) else { continue }
            if x + size.width > margin + width {
                y += size.height + 6
                ensure(size.height + 10)
                x = margin
            }
            draw(image, in: CGRect(origin: CGPoint(x: x, y: y), size: size))
            x += size.width + 6
        }
        y += size.height + 10
    }

    /// Kassenzettel in halber Seitenhöhe; eine Seite aus einer PDF-Rechnung so groß wie das Blatt, sonst ist sie nicht lesbar.
    mutating func image(_ image: UIImage, caption: String, isDocument: Bool = false) {
        let maxHeight: CGFloat = isDocument ? page.height - margin * 2 - 60 : 320
        let scale = min(width / max(image.size.width, 1), maxHeight / max(image.size.height, 1))
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        ensure(size.height + 30)
        line(caption, style: .bold)
        draw(image, in: CGRect(x: margin, y: y, width: size.width, height: size.height))
        y += size.height + 16
    }

    private func draw(_ image: UIImage, in rect: CGRect) {
        let cg = context.cgContext
        cg.saveGState()
        UIBezierPath(roundedRect: rect, cornerRadius: 4).addClip()
        // Seitenverhältnis halten und mittig zuschneiden.
        let ratio = max(rect.width / max(image.size.width, 1), rect.height / max(image.size.height, 1))
        // Klein gezeichnete Fotos vorher verkleinern: Sonst steckt jedes Bild in voller Größe im PDF und es wird riesig.
        let target = CGSize(width: image.size.width * ratio * 3, height: image.size.height * ratio * 3)
        let image = target.width < image.size.width ? (image.preparingThumbnail(of: target) ?? image) : image
        let drawSize = CGSize(width: image.size.width * ratio, height: image.size.height * ratio)
        image.draw(in: CGRect(x: rect.midX - drawSize.width / 2, y: rect.midY - drawSize.height / 2,
                              width: drawSize.width, height: drawSize.height))
        cg.restoreGState()
    }

    static func attributes(_ style: Style) -> [NSAttributedString.Key: Any] {
        let font: UIFont
        var color = UIColor.black
        switch style {
        case .title: font = .systemFont(ofSize: 22, weight: .heavy)
        case .heading: font = .systemFont(ofSize: 15, weight: .bold)
        case .bold: font = .systemFont(ofSize: 11, weight: .semibold)
        case .body: font = .systemFont(ofSize: 10)
        case .small:
            font = .systemFont(ofSize: 8.5)
            color = .darkGray
        }
        return [.font: font, .foregroundColor: color]
    }
}


/// Einfache ZIP-Datei ohne Kompression (Fotos sind schon JPEG und lassen sich kaum weiter verkleinern).
/// Jedes Entpack-Programm (Dateien-App, Finder, Windows) kann sie öffnen.
struct ZipArchive {
    private(set) var body = Data()
    private var directory = Data()
    private(set) var count = 0

    mutating func add(_ path: String, _ content: Data) {
        let name = Data(path.utf8)
        let crc = Self.crc32(content)
        let offset = UInt32(body.count)
        // Eintrag
        body.append(le32(0x04034b50))
        body.append(le16(20)); body.append(le16(0x0800)); body.append(le16(0))
        body.append(le16(0)); body.append(le16(0x21))
        body.append(le32(crc)); body.append(le32(UInt32(content.count))); body.append(le32(UInt32(content.count)))
        body.append(le16(UInt16(name.count))); body.append(le16(0))
        body.append(name); body.append(content)
        // Inhaltsverzeichnis
        directory.append(le32(0x02014b50))
        directory.append(le16(20)); directory.append(le16(20)); directory.append(le16(0x0800)); directory.append(le16(0))
        directory.append(le16(0)); directory.append(le16(0x21))
        directory.append(le32(crc)); directory.append(le32(UInt32(content.count))); directory.append(le32(UInt32(content.count)))
        directory.append(le16(UInt16(name.count))); directory.append(le16(0)); directory.append(le16(0))
        directory.append(le16(0)); directory.append(le16(0)); directory.append(le32(0))
        directory.append(le32(offset))
        directory.append(name)
        count += 1
    }

    func finished() -> Data {
        var out = body
        out.append(directory)
        out.append(le32(0x06054b50))
        out.append(le16(0)); out.append(le16(0))
        out.append(le16(UInt16(count))); out.append(le16(UInt16(count)))
        out.append(le32(UInt32(directory.count))); out.append(le32(UInt32(body.count)))
        out.append(le16(0))
        return out
    }

    private static let table: [UInt32] = (0..<256).map { n -> UInt32 in
        var c = UInt32(n)
        for _ in 0..<8 { c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1 }
        return c
    }

    static func crc32(_ data: Data) -> UInt32 {
        var crc: UInt32 = 0xFFFFFFFF
        for byte in data { crc = table[Int((crc ^ UInt32(byte)) & 0xFF)] ^ (crc >> 8) }
        return crc ^ 0xFFFFFFFF
    }

    private func le16(_ v: UInt16) -> Data { withUnsafeBytes(of: v.littleEndian) { Data($0) } }
    private func le32(_ v: UInt32) -> Data { withUnsafeBytes(of: v.littleEndian) { Data($0) } }
}
