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
    }

    static let senderNameKey = "wandklar.sender.name"
    static let senderAddressKey = "wandklar.sender.address"

    /// Eigener Ordner für erzeugte PDFs. Er wird beim Schließen der Mängelanzeige, beim Start und beim Löschen geleert.
    static var folder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("wandklar-pdf", isDirectory: true) }

    static func removeFiles() { try? FileManager.default.removeItem(at: folder) }

    static func make(senderName: String, senderAddress: String, text: String, photos: [Photo], fileName: String) -> URL? {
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
            draw(sender, font: .systemFont(ofSize: 9), color: .darkGray, spacingAfter: 28)
            draw(Date.now.longDay, font: .systemFont(ofSize: 11), spacingAfter: 18)
            draw(text, font: .systemFont(ofSize: 11), spacingAfter: 16)

            guard !photos.isEmpty else { return }
            ensure(40)
            draw(T("pdf.photos", photos.count), font: .boldSystemFont(ofSize: 12), spacingAfter: 8)
            let columnWidth = (width - 16) / 2
            for (index, photo) in photos.enumerated() {
                let ratio = photo.image.size.width > 0 ? photo.image.size.height / photo.image.size.width : 0.75
                let imageHeight = min(columnWidth * ratio, 260)
                let column = index % 2
                if column == 0 { ensure(imageHeight + 40) }
                let x = margin + CGFloat(column) * (columnWidth + 16)
                photo.image.draw(in: CGRect(x: x, y: y, width: columnWidth, height: imageHeight))
                var caption = photo.date.mediumDay
                if photo.areaCm2 > 0 {
                    caption += " · " + (photo.measured ? T("pdf.area.measured", AreaText.value(photo.areaCm2))
                                                       : T("pdf.area", AreaText.sizeWord(photo.areaCm2)))
                }
                // Beschriftung bleibt in ihrer Spalte und bricht um, statt in die Nachbarspalte zu laufen.
                (caption as NSString).draw(with: CGRect(x: x, y: y + imageHeight + 4, width: columnWidth, height: 26),
                                           options: [.usesLineFragmentOrigin, .usesFontLeading],
                                           attributes: [.font: UIFont.systemFont(ofSize: 9), .foregroundColor: UIColor.darkGray],
                                           context: nil)
                if column == 1 || index == photos.count - 1 { y += imageHeight + 36 }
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
