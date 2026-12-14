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
        if doc.kind.isInvoice, !company.iban.isEmpty {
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
        report(for: doc, company: company).data()
    }

    static func title(_ doc: BillingDocument) -> String {
        switch doc.kind {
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
