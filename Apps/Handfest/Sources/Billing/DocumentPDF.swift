import UIKit
import PhotoCore

/// PDF eines Angebots oder einer Rechnung als Geschäftsbrief (A4, Anschriftfeld wie im Fensterumschlag), im selben Aufbau
/// wie das Blatt beim Schreiben: Briefkopf, Kunde, Angaben, Positionen, Summen mit einer schwarzen Linie darüber.
/// Die Angaben folgen § 14 Abs. 4 und 5 UStG; ob alles vollständig ist, zeigt die Prüfliste vor dem Senden.
enum DocumentPDF {
    static func data(for doc: BillingDocument, company: Company) -> Data {
        let logo = ImageStore.load(company.logoFileName)
        let payCode = GiroCode.payload(for: doc, company: company).flatMap { GiroCode.image($0) }
        let base = LetterPDF(doc: doc, company: company, logo: logo, payCode: payCode).data()
        let photos = doc.photoFileNames.compactMap(ImageStore.load)
        let signature = doc.hasSignature ? ImageStore.load(ImageStore.signatureName(for: doc.id)) : nil
        guard !photos.isEmpty || signature != nil else { return base }
        return decorate(base, logo: nil, photos: photos, signature: signature, doc: doc)
    }

    /// Legt das Logo oben rechts auf die erste Seite und hängt Fotos und Unterschrift als eigene Seiten an.
    static func decorate(_ base: Data, logo: UIImage?, photos: [UIImage], signature: UIImage?, doc: BillingDocument) -> Data {
        guard let provider = CGDataProvider(data: base as CFData), let pdf = CGPDFDocument(provider) else { return base }
        let size = ReportPDF.pageSize
        let margin: CGFloat = 40
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = [kCGPDFContextTitle as String: title(doc)]
        let renderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: size), format: format)
        let headingStyle: [NSAttributedString.Key: Any] = [.font: AppFont.ui(size: 15, weight: .bold), .foregroundColor: UIColor.black]
        let smallStyle: [NSAttributedString.Key: Any] = [.font: AppFont.ui(size: 10, weight: .regular), .foregroundColor: UIColor.darkGray]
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

    /// „Bezieht sich auf“ in Worten: Storno mit Nummer des Originals.
    static func stornoText(_ doc: BillingDocument) -> String? { doc.cancelsNumber.map { T("pdf.storno.text", $0) } }

    static func fileName(for doc: BillingDocument) -> String {
        let safe = doc.number.replacingOccurrences(of: "/", with: "-").replacingOccurrences(of: " ", with: "_")
        return (doc.kind == .offer ? "Angebot_" : doc.cancelsNumber != nil ? "Storno_" : "Rechnung_") + safe + ".pdf"
    }

    static func lines(_ p: Party) -> String {
        let country = p.countryCode == "DE" || p.city.isEmpty ? "" : countryName(p.countryCode)
        return [p.name, p.contactPerson, p.street, [p.postcode, p.city].filter { !$0.isEmpty }.joined(separator: " "), country]
            .filter { !$0.isEmpty }.joined(separator: "\n")
    }

    static func countryName(_ code: String) -> String {
        LanguageSettings.shared.locale.localizedString(forRegionCode: code) ?? code
    }

    /// Zahlen und Tage auf dem Blatt in der Schreibweise seiner Sprache („1 204,97“ auf Französisch); auf Deutsch immer „1.204,97“ und
    /// „24.12.2026“. Die E-Rechnung schreibt ihre Werte selbst und bleibt davon unberührt.
    private static var isGerman: Bool { LanguageSettings.shared.effectiveCode == "de" }

    /// Nur die Sprache, ohne Land: Auf einem deutschen iPhone („fr_DE“) stünde sonst auch auf dem französischen Blatt „1.204,97“.
    private static var numberLocale: Locale { Locale(identifier: LanguageSettings.shared.effectiveCode) }

    static func money(_ cents: Int) -> String {
        guard !isGerman else { return Money.germanText(cents) }
        return (Decimal(cents) / 100).formatted(.number.precision(.fractionLength(2)).locale(numberLocale)).plainSpaces
    }

    static func euro(_ cents: Int) -> String { money(cents) + " €" }

    static func quantity(milli: Int) -> String {
        let text = Input.text(milli: milli)
        return isGerman ? text : text.replacingOccurrences(of: ",", with: numberLocale.decimalSeparator ?? ",")
    }

    static func date(_ date: Date) -> String {
        guard !isGerman else { return XRechnungCII.germanDate(date) }
        return date.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(LanguageSettings.shared.locale))
    }

    static func unitText(_ unit: BillingUnit) -> String { T("unit.\(unit.rawValue)") }
}
