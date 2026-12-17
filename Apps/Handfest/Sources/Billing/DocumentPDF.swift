import UIKit
import PhotoCore

/// PDF eines Angebots oder einer Rechnung (mit dem Bericht-Baustein des Kerns).
/// Die Angaben folgen § 14 Abs. 4 UStG; ob alles vollständig ist, zeigt die Prüfliste vor dem Senden.
enum DocumentPDF {
    static func report(for doc: BillingDocument, company: Company) -> ReportPDF {
        let seller = company.party
        let buyer = doc.customer
        let totals = doc.totals
        var blocks: [ReportBlock] = []

        blocks.append(.keyValues([
            (T("pdf.from"), lines(seller)),
            (T("pdf.to"), lines(buyer))
        ]))
        var facts: [(String, String)] = [
            (T("pdf.number"), doc.number),
            (T("pdf.date"), XRechnungCII.germanDate(doc.issueDate))
        ]
        if let original = doc.cancelsNumber { facts.append((T("pdf.cancels"), original)) }
        if doc.kind.isInvoice, let service = doc.serviceDate {
            facts.append((T("pdf.serviceDate"), XRechnungCII.germanDate(service)))
        }
        if let due = doc.dueDate {
            facts.append((doc.kind.isInvoice ? T("pdf.due") : T("pdf.validUntil"), XRechnungCII.germanDate(due)))
        }
        if !doc.buyerReference.isEmpty { facts.append((T("pdf.reference"), doc.buyerReference)) }
        blocks.append(.keyValues(facts))
        blocks.append(.spacer(8))

        let rows = doc.items.filter { !$0.isSuggestion }.enumerated().map { index, item in
            [
                "\(index + 1)",
                item.detail.isEmpty ? item.title : item.title + "\n" + item.detail,
                Input.text(milli: item.quantityMilli) + " " + unitText(item.unit),
                Money.germanText(item.unitPriceCents),
                company.isSmallBusiness ? "–" : item.tax.percentText + " %",
                Money.germanText(item.netCents)
            ]
        }
        blocks.append(.table(ReportTable(columns: [
            .init("#", share: 0.4),
            .init(T("pdf.col.item"), share: 3.2),
            .init(T("pdf.col.qty"), share: 1.1, alignment: .right),
            .init(T("pdf.col.price"), share: 1.2, alignment: .right),
            .init(T("pdf.col.tax"), share: 0.8, alignment: .right),
            .init(T("pdf.col.net"), share: 1.3, alignment: .right)
        ], rows: rows)))

        var sums: [(String, String)] = [(T("sum.net"), euro(totals.lineNetCents))]
        if totals.allowanceCents != 0 {
            sums.append((T("sum.discount", Input.text(cents: doc.discountBasisPoints)), "-" + euro(totals.allowanceCents)))
        }
        if !company.isSmallBusiness {
            for part in totals.breakdown where part.rate.category == .standard {
                sums.append((T("sum.vat", part.rate.percentText, euro(part.basisCents)), euro(part.taxCents)))
            }
        }
        sums.append((doc.kind.isInvoice ? T("sum.gross") : T("sum.offerTotal"), euro(totals.grossCents)))
        if totals.prepaidCents != 0 {
            sums.append((T("sum.paid"), "-" + euro(totals.prepaidCents)))
            sums.append((T("sum.due"), euro(totals.dueCents)))
        }
        blocks.append(.keyValues(sums))

        if !doc.note.isEmpty { blocks.append(.paragraph(doc.note)) }
        if doc.kind.isInvoice, doc.cancelsNumber == nil, !company.iban.isEmpty {
            blocks.append(.paragraph(T("pdf.payTo", euro(totals.dueCents), company.iban, doc.number)))
        }
        var footer: [String] = []
        if !seller.taxNumber.isEmpty { footer.append(T("pdf.taxNumber") + " " + seller.taxNumber) }
        if !seller.vatID.isEmpty { footer.append(T("pdf.vatID") + " " + seller.vatID) }
        if !company.iban.isEmpty { footer.append("IBAN " + company.iban + (company.bic.isEmpty ? "" : " · BIC " + company.bic)) }
        if !seller.email.isEmpty { footer.append(seller.email) }
        if !seller.phone.isEmpty { footer.append(seller.phone) }
        if !footer.isEmpty { blocks.append(.note(footer.joined(separator: " · "))) }

        return ReportPDF(title: title(doc), subtitle: seller.name.isEmpty ? nil : seller.name, blocks: blocks,
                         footerNote: seller.name.isEmpty ? doc.number : seller.name + " · " + doc.number)
    }

    static func data(for doc: BillingDocument, company: Company) -> Data {
        let base = report(for: doc, company: company).data()
        let logo = ImageStore.load(company.logoFileName)
        let photos = doc.photoFileNames.compactMap(ImageStore.load)
        let signature = doc.hasSignature ? ImageStore.load(ImageStore.signatureName(for: doc.id)) : nil
        let payCode = GiroCode.payload(for: doc, company: company).flatMap { GiroCode.image($0) }
        guard logo != nil || !photos.isEmpty || signature != nil || payCode != nil else { return base }
        return decorate(base, logo: logo, photos: photos, signature: signature, doc: doc, payCode: payCode)
    }

    /// Legt das Logo oben rechts auf die erste Seite und hängt Fotos und Unterschrift als eigene Seiten an
    /// (der Bericht-Baustein des Kerns kennt keine Bilder; der Kern bleibt unverändert).
    static func decorate(_ base: Data, logo: UIImage?, photos: [UIImage], signature: UIImage?, doc: BillingDocument,
                         payCode: UIImage? = nil) -> Data {
        guard let provider = CGDataProvider(data: base as CFData), let pdf = CGPDFDocument(provider) else { return base }
        let size = ReportPDF.pageSize
        let margin: CGFloat = 40
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [kCGPDFContextTitle as String: title(doc)]
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: size), format: format)
        let headingStyle: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 15), .foregroundColor: UIColor.black]
        let smallStyle: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.darkGray]
        return renderer.pdfData { ctx in
            for index in 0..<pdf.numberOfPages {
                guard let page = pdf.page(at: index + 1) else { continue }
                ctx.beginPage()
                let cg = ctx.cgContext
                cg.saveGState()
                cg.translateBy(x: 0, y: size.height)
                cg.scaleBy(x: 1, y: -1)
                cg.drawPDFPage(page)
                cg.restoreGState()
                // Zahlcode oben links auf der ersten Seite (über dem Titel, freie Fläche), Beschriftung daneben.
                if index == 0, let payCode {
                    let side: CGFloat = 50
                    payCode.draw(in: CGRect(x: margin, y: 8, width: side, height: side))
                    let style: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 8), .foregroundColor: UIColor.darkGray]
                    NSAttributedString(string: T("pdf.payCode"), attributes: style)
                        .draw(in: CGRect(x: margin + side + 6, y: 22, width: 150, height: 24))
                }
                if index == 0, let logo {
                    let box = CGRect(x: size.width - margin - 150, y: 12, width: 150, height: 46)
                    logo.draw(in: fit(logo.size, in: box, alignRight: true))
                }
            }
            guard !photos.isEmpty || signature != nil else { return }
            // Anhang: Fotos zur Leistung (zwei je Seite) und Unterschrift.
            var y = CGFloat.infinity
            func newPage(_ heading: String) {
                ctx.beginPage()
                NSAttributedString(string: heading, attributes: headingStyle)
                    .draw(at: CGPoint(x: margin, y: margin))
                NSAttributedString(string: title(doc) + " " + doc.number, attributes: smallStyle)
                    .draw(at: CGPoint(x: margin, y: margin + 20))
                y = margin + 44
            }
            let width = size.width - 2 * margin
            let photoHeight = (size.height - 2 * margin - 44 - 16) / 2
            for photo in photos {
                if y + photoHeight > size.height - margin { newPage(T("pdf.photos")) }
                photo.draw(in: fit(photo.size, in: CGRect(x: margin, y: y, width: width, height: photoHeight - 8), alignRight: false))
                y += photoHeight + 8
            }
            if let signature {
                let height: CGFloat = 120
                if y + height + 30 > size.height - margin { newPage(T("pdf.signature")) } else {
                    NSAttributedString(string: T("pdf.signature"), attributes: headingStyle).draw(at: CGPoint(x: margin, y: y))
                    y += 24
                }
                let box = CGRect(x: margin, y: y, width: min(width, 320), height: height)
                signature.draw(in: fit(signature.size, in: box, alignRight: false))
                UIColor.gray.setFill()
                UIRectFill(CGRect(x: margin, y: box.maxY + 4, width: box.width, height: 0.5))
                NSAttributedString(string: T("pdf.signature.caption"), attributes: smallStyle)
                    .draw(at: CGPoint(x: margin, y: box.maxY + 8))
            }
        }
    }

    /// Bildgröße passend in einen Rahmen (Seitenverhältnis bleibt).
    static func fit(_ image: CGSize, in box: CGRect, alignRight: Bool) -> CGRect {
        guard image.width > 0, image.height > 0 else { return box }
        let factor = min(box.width / image.width, box.height / image.height)
        let w = image.width * factor, h = image.height * factor
        let x = alignRight ? box.maxX - w : box.minX
        return CGRect(x: x, y: box.minY + (box.height - h) / 2, width: w, height: h)
    }

    static func title(_ doc: BillingDocument) -> String {
        if doc.cancelsNumber != nil { return T("pdf.title.storno") }
        return switch doc.kind {
        case .offer: T("pdf.title.offer")
        case .invoice: T("pdf.title.invoice")
        case .partialInvoice: T("pdf.title.partial")
        case .finalInvoice: T("pdf.title.final")
        }
    }

    static func fileName(for doc: BillingDocument) -> String {
        let safe = doc.number.replacingOccurrences(of: "/", with: "-").replacingOccurrences(of: " ", with: "_")
        return (doc.kind == .offer ? "Angebot_" : "Rechnung_") + safe + ".pdf"
    }

    static func lines(_ p: Party) -> String {
        [p.name, p.contactPerson, p.street, [p.postcode, p.city].filter { !$0.isEmpty }.joined(separator: " ")]
            .filter { !$0.isEmpty }.joined(separator: "\n")
    }

    static func euro(_ cents: Int) -> String { Money.germanText(cents) + " €" }

    static func unitText(_ unit: BillingUnit) -> String { T("unit.\(unit.rawValue)") }
}
