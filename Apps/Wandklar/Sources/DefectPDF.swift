import UIKit

/// Mängelanzeige als PDF: Briefkopf, Text, danach alle Fotos der Stelle mit Datum und geschätzter Fläche.
/// Wird auf dem iPhone erzeugt, ist frei (auch ohne Abo) und verlässt das Gerät nur, wenn der Nutzer sie teilt.
enum DefectPDF {
    struct Photo {
        var image: UIImage
        var date: Date
        var areaCm2: Double
        /// Selbst nachgemessen (sonst aus dem Foto geschätzt).
        var measured: Bool = false
        /// Aufnahmedatum bestätigt; sonst ist nur der Tag des Speicherns bekannt.
        var dateConfirmed: Bool = true
    }

    static let senderNameKey = "wandklar.sender.name"
    static let senderAddressKey = "wandklar.sender.address"
    static let recipientKey = "wandklar.recipient"

    /// Eigener Ordner für erzeugte PDFs. Er wird beim Schließen der Mängelanzeige, beim Start und beim Löschen geleert.
    static var folder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("wandklar-pdf", isDirectory: true) }

    static func removeFiles() { try? FileManager.default.removeItem(at: folder) }

    /// Ein Foto in seiner Spalte: ganz und unverzerrt, höchstens so breit wie die Spalte und höchstens `maxHeight` hoch.
    static func fitted(_ size: CGSize, width: CGFloat, maxHeight: CGFloat) -> CGSize {
        guard size.width > 0, size.height > 0 else { return CGSize(width: width, height: width * 0.75) }
        let scale = min(width / size.width, maxHeight / size.height)
        return CGSize(width: size.width * scale, height: size.height * scale)
    }

    /// Zwei Fotos je Zeile; das höhere bestimmt, wo die nächste Zeile beginnt.
    static func rows(_ sizes: [CGSize], width: CGFloat, maxHeight: CGFloat) -> [(photos: [CGSize], height: CGFloat)] {
        let fitted = sizes.map { Self.fitted($0, width: width, maxHeight: maxHeight) }
        return stride(from: 0, to: fitted.count, by: 2).map { start in
            let row = Array(fitted[start..<min(start + 2, fitted.count)])
            return (row, row.map(\.height).max() ?? 0)
        }
    }

    static func caption(_ photo: Photo) -> String {
        let day = photo.dateConfirmed ? photo.date.mediumDay : T("pdf.date.saved", photo.date.mediumDay)
        guard photo.areaCm2 > 0 else { return day }
        return day + " · " + (photo.measured ? T("pdf.area.measured", AreaText.value(photo.areaCm2))
                                             : T("pdf.area", AreaText.sizeWord(photo.areaCm2)))
    }

    static func make(senderName: String, senderAddress: String, recipient: String = "", text: String, photos: [Photo], fileName: String) -> URL? {
        let page = CGRect(x: 0, y: 0, width: 595.2, height: 841.8)
        let margin: CGFloat = 56
        let width = page.width - margin * 2
        let renderer = UIGraphicsPDFRenderer(bounds: page)
        let data = renderer.pdfData { ctx in
            var y = margin
            ctx.beginPage()

            func ensure(_ height: CGFloat) {
                if y + height > page.height - margin {
                    ctx.beginPage()
                    y = margin
                }
            }

            func draw(_ string: String, font: UIFont, color: UIColor = .black, spacingAfter: CGFloat = 6) {
                let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
                // Absatzweise zeichnen, damit lange Texte sauber auf die nächste Seite umbrechen.
                for paragraph in string.components(separatedBy: "\n") {
                    let text = paragraph.isEmpty ? " " : paragraph
                    let bounds = (text as NSString).boundingRect(with: CGSize(width: width, height: .greatestFiniteMagnitude),
                                                                 options: [.usesLineFragmentOrigin, .usesFontLeading],
                                                                 attributes: attributes, context: nil)
                    ensure(ceil(bounds.height))
                    (text as NSString).draw(with: CGRect(x: margin, y: y, width: width, height: ceil(bounds.height)),
                                            options: [.usesLineFragmentOrigin, .usesFontLeading], attributes: attributes, context: nil)
                    y += ceil(bounds.height)
                }
                y += spacingAfter
            }

            let sender = [senderName.isEmpty ? T("pdf.sender.placeholder") : senderName,
                          senderAddress.isEmpty ? T("pdf.address.placeholder") : senderAddress].joined(separator: "\n")
            draw(sender, font: .systemFont(ofSize: 9), color: .darkGray, spacingAfter: 16)
            draw(recipient.isEmpty ? T("pdf.recipient.placeholder") : recipient, font: .systemFont(ofSize: 11), spacingAfter: 22)
            draw(Date.now.longDay, font: .systemFont(ofSize: 11), spacingAfter: 18)
            draw(text, font: .systemFont(ofSize: 11), spacingAfter: 16)

            guard !photos.isEmpty else { return }
            ensure(40)
            draw(T("pdf.photos", photos.count), font: .boldSystemFont(ofSize: 12), spacingAfter: 8)
            let columnWidth = (width - 16) / 2
            let captionHeight: CGFloat = 38
            for (index, row) in rows(photos.map(\.image.size), width: columnWidth, maxHeight: 260).enumerated() {
                ensure(row.height + 4 + captionHeight)
                for (column, size) in row.photos.enumerated() {
                    let photo = photos[index * 2 + column]
                    let x = margin + CGFloat(column) * (columnWidth + 16)
                    photo.image.draw(in: CGRect(origin: CGPoint(x: x, y: y), size: size))
                    // Beschriftung bleibt in ihrer Spalte und bricht um, statt in die Nachbarspalte zu laufen.
                    (caption(photo) as NSString).draw(with: CGRect(x: x, y: y + size.height + 4, width: columnWidth, height: captionHeight),
                                                      options: [.usesLineFragmentOrigin, .usesFontLeading, .truncatesLastVisibleLine],
                                                      attributes: [.font: UIFont.systemFont(ofSize: 9), .foregroundColor: UIColor.darkGray],
                                                      context: nil)
                }
                y += row.height + 4 + captionHeight + 6
            }
            ensure(30)
            draw(T("pdf.footer"), font: .systemFont(ofSize: 8), color: .gray, spacingAfter: 0)
        }
        let url = folder.appendingPathComponent("\(fileName).pdf")
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }
}
