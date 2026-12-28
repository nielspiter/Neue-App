import Foundation

/// Erzeugt eine E-Rechnung nach EN 16931 im Format XRechnung 3.0 (Syntax UN/CEFACT CII).
/// Nur Rechnungen, keine Angebote. Was fehlt, zeigt `Checklist` vorher an.
enum XRechnungCII {
    static let customizationID = "urn:cen.eu:en16931:2017#compliant#urn:xeinkauf.de:kosit:xrechnung_3.0"
    static let profileID = "urn:fdc:peppol.eu:2017:poacc:billing:01:1.0"

    static func xml(for source: BillingDocument, company: Company) -> String {
        var doc = source
        doc.items = doc.items.filter { !$0.isSuggestion }.map(positivePrice)
        // Die Steuersätze kommen allein aus dem Dokument, damit PDF und XML nie verschiedene Beträge nennen.
        let totals = doc.totals
        let seller = company.party, buyer = doc.customer
        var x = XMLWriter()
        x.raw("<?xml version=\"1.0\" encoding=\"UTF-8\"?>")
        x.open("rsm:CrossIndustryInvoice", attrs: [
            ("xmlns:rsm", "urn:un:unece:uncefact:data:standard:CrossIndustryInvoice:100"),
            ("xmlns:ram", "urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100"),
            ("xmlns:qdt", "urn:un:unece:uncefact:data:standard:QualifiedDataType:100"),
            ("xmlns:udt", "urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100")
        ])
        x.open("rsm:ExchangedDocumentContext")
        x.open("ram:BusinessProcessSpecifiedDocumentContextParameter"); x.leaf("ram:ID", profileID); x.close()
        x.open("ram:GuidelineSpecifiedDocumentContextParameter"); x.leaf("ram:ID", customizationID); x.close()
        x.close()

        x.open("rsm:ExchangedDocument")
        x.leaf("ram:ID", trimmed(doc.number))
        // Storno-Rechnung als Gutschrift (UNTDID 1001: 381) mit Verweis auf die aufgehobene Rechnung.
        x.leaf("ram:TypeCode", doc.cancelsNumber == nil ? doc.kind.typeCode : "381")
        x.date("ram:IssueDateTime", doc.issueDate)
        for note in notes(doc) { x.open("ram:IncludedNote"); x.leaf("ram:Content", note); x.close() }
        x.close()

        x.open("rsm:SupplyChainTradeTransaction")
        for (index, item) in doc.items.enumerated() {
            x.open("ram:IncludedSupplyChainTradeLineItem")
            x.open("ram:AssociatedDocumentLineDocument"); x.leaf("ram:LineID", String(index + 1)); x.close()
            x.open("ram:SpecifiedTradeProduct")
            x.leaf("ram:Name", item.title)
            if !trimmed(item.detail).isEmpty { x.leaf("ram:Description", trimmed(item.detail)) }
            x.close()
            x.open("ram:SpecifiedLineTradeAgreement")
            x.open("ram:NetPriceProductTradePrice"); x.leaf("ram:ChargeAmount", Money.xml(item.unitPriceCents)); x.close()
            x.close()
            x.open("ram:SpecifiedLineTradeDelivery")
            x.leaf("ram:BilledQuantity", Money.quantityXML(item.quantityMilli), attrs: [("unitCode", item.unit.rawValue)])
            x.close()
            x.open("ram:SpecifiedLineTradeSettlement")
            x.open("ram:ApplicableTradeTax")
            x.leaf("ram:TypeCode", "VAT")
            x.leaf("ram:CategoryCode", item.tax.category.rawValue)
            x.leaf("ram:RateApplicablePercent", item.tax.percentText)
            x.close()
            x.open("ram:SpecifiedTradeSettlementLineMonetarySummation"); x.leaf("ram:LineTotalAmount", Money.xml(item.netCents)); x.close()
            x.close()
            x.close()
        }

        x.open("ram:ApplicableHeaderTradeAgreement")
        x.leaf("ram:BuyerReference", doc.buyerReference)
        x.open("ram:SellerTradeParty")
        // BR-CO-26: Ohne USt-IdNr. (z. B. Kleinunternehmer) braucht der Verkäufer eine Kennung (BT-29); genommen wird die Steuernummer.
        let sellerVAT = FieldFormat.compact(seller.vatID), buyerVAT = FieldFormat.compact(buyer.vatID)
        if sellerVAT.isEmpty {
            x.leaf("ram:ID", trimmed(seller.taxNumber).isEmpty ? seller.name : trimmed(seller.taxNumber))
        }
        x.leaf("ram:Name", seller.name)
        x.open("ram:DefinedTradeContact")
        x.leaf("ram:PersonName", seller.contactPerson)
        x.open("ram:TelephoneUniversalCommunication"); x.leaf("ram:CompleteNumber", seller.phone); x.close()
        x.open("ram:EmailURIUniversalCommunication"); x.leaf("ram:URIID", trimmed(seller.email)); x.close()
        x.close()
        address(&x, seller)
        x.open("ram:URIUniversalCommunication"); x.leaf("ram:URIID", trimmed(seller.email), attrs: [("schemeID", "EM")]); x.close()
        if !sellerVAT.isEmpty {
            x.open("ram:SpecifiedTaxRegistration"); x.leaf("ram:ID", sellerVAT, attrs: [("schemeID", "VA")]); x.close()
        }
        if !trimmed(seller.taxNumber).isEmpty {
            x.open("ram:SpecifiedTaxRegistration"); x.leaf("ram:ID", trimmed(seller.taxNumber), attrs: [("schemeID", "FC")]); x.close()
        }
        x.close()
        x.open("ram:BuyerTradeParty")
        x.leaf("ram:Name", buyer.name)
        address(&x, buyer)
        if !trimmed(buyer.email).isEmpty {
            x.open("ram:URIUniversalCommunication"); x.leaf("ram:URIID", trimmed(buyer.email), attrs: [("schemeID", "EM")]); x.close()
        }
        if !buyerVAT.isEmpty {
            x.open("ram:SpecifiedTaxRegistration"); x.leaf("ram:ID", buyerVAT, attrs: [("schemeID", "VA")]); x.close()
        }
        x.close()
        x.close()

        x.open("ram:ApplicableHeaderTradeDelivery")
        // Ein Zeitraum steht weiter unten; ein Abschlag vor der Arbeit nennt keinen Tag, sondern sagt es in den Hinweisen.
        if doc.servicePeriod == nil, let service = doc.serviceDate {
            x.open("ram:ActualDeliverySupplyChainEvent"); x.date("ram:OccurrenceDateTime", service); x.close()
        }
        x.close()

        x.open("ram:ApplicableHeaderTradeSettlement")
        x.leaf("ram:InvoiceCurrencyCode", "EUR")
        if doc.cancelsNumber != nil {
            // Beim Storno ist nichts zu überweisen: keine IBAN, nur die Pflichtangabe „Verrechnung unter Partnern“ (UNTDID 4461: 97).
            x.open("ram:SpecifiedTradeSettlementPaymentMeans"); x.leaf("ram:TypeCode", "97"); x.close()
        } else if !company.iban.isEmpty {
            x.open("ram:SpecifiedTradeSettlementPaymentMeans")
            x.leaf("ram:TypeCode", "58")
            x.open("ram:PayeePartyCreditorFinancialAccount"); x.leaf("ram:IBANID", FieldFormat.compact(company.iban)); x.close()
            x.close()
        }
        for part in totals.breakdown {
            x.open("ram:ApplicableTradeTax")
            x.leaf("ram:CalculatedAmount", Money.xml(part.taxCents))
            x.leaf("ram:TypeCode", "VAT")
            if let reason = exemptionReason(part.rate.category) { x.leaf("ram:ExemptionReason", reason) }
            x.leaf("ram:BasisAmount", Money.xml(part.basisCents))
            x.leaf("ram:CategoryCode", part.rate.category.rawValue)
            x.leaf("ram:RateApplicablePercent", part.rate.percentText)
            x.close()
        }
        if let period = doc.servicePeriod {
            x.open("ram:BillingSpecifiedPeriod")
            x.date("ram:StartDateTime", period.start)
            x.date("ram:EndDateTime", period.end)
            x.close()
        }
        for part in totals.breakdown where part.allowanceCents != 0 {
            x.open("ram:SpecifiedTradeAllowanceCharge")
            x.open("ram:ChargeIndicator"); x.leaf("udt:Indicator", "false"); x.close()
            x.leaf("ram:ActualAmount", Money.xml(part.allowanceCents))
            x.leaf("ram:Reason", "Rabatt")
            x.open("ram:CategoryTradeTax")
            x.leaf("ram:TypeCode", "VAT")
            x.leaf("ram:CategoryCode", part.rate.category.rawValue)
            x.leaf("ram:RateApplicablePercent", part.rate.percentText)
            x.close()
            x.close()
        }
        x.open("ram:SpecifiedTradePaymentTerms")
        x.leaf("ram:Description", paymentTerms(doc))
        if let due = doc.dueDate, doc.cancelsNumber == nil { x.date("ram:DueDateDateTime", due) }
        x.close()
        x.open("ram:SpecifiedTradeSettlementHeaderMonetarySummation")
        x.leaf("ram:LineTotalAmount", Money.xml(totals.lineNetCents))
        // Auch 0,00, wenn sich Rabatte je Steuersatz aufheben (Regel BR-CO-11).
        if totals.breakdown.contains(where: { $0.allowanceCents != 0 }) { x.leaf("ram:AllowanceTotalAmount", Money.xml(totals.allowanceCents)) }
        x.leaf("ram:TaxBasisTotalAmount", Money.xml(totals.taxBasisCents))
        x.leaf("ram:TaxTotalAmount", Money.xml(totals.taxCents), attrs: [("currencyID", "EUR")])
        x.leaf("ram:GrandTotalAmount", Money.xml(totals.grossCents))
        if totals.prepaidCents != 0 { x.leaf("ram:TotalPrepaidAmount", Money.xml(totals.prepaidCents)) }
        x.leaf("ram:DuePayableAmount", Money.xml(totals.dueCents))
        x.close()
        // Bezug auf eine frühere Rechnung: Storno → Original. Das Format erlaubt hier genau einen Verweis; bei mehreren
        // Abschlägen stehen Nummer, Netto und Steuer jedes Abschlags in den Hinweisen oben.
        let abschlaege = doc.deductions ?? []
        if let reference = doc.cancelsNumber.map(trimmed) ?? (abschlaege.count == 1 ? abschlaege[0].number : nil) {
            x.open("ram:InvoiceReferencedDocument"); x.leaf("ram:IssuerAssignedID", reference); x.close()
        }
        x.close()
        x.close()
        x.close()
        return x.text
    }

    /// Zahlungsbedingung (BT-20). Skonto steht in der Schreibweise der XRechnung (Regel BR-DE-18) in einer eigenen Zeile, darunter
    /// dasselbe in Worten. Steht Skonto nur in der Notiz, heißt es nicht „ohne Abzug“, damit sich die Rechnung nicht widerspricht.
    static func paymentTerms(_ doc: BillingDocument) -> String {
        if let original = doc.cancelsNumber { return "Stornorechnung: hebt die Rechnung \(trimmed(original)) auf. Es ist nichts zu überweisen." }
        let payable = doc.dueDate.map { "bis " + germanDate($0) } ?? "sofort"
        if let skonto = doc.activeSkonto {
            let due = doc.totals.dueCents, off = skonto.cents(of: due)
            return "#SKONTO#TAGE=\(skonto.days)#PROZENT=\(skonto.percentXML)#\n"
                + "Bei Zahlung bis \(germanDate(skonto.lastDay(from: doc.issueDate))) \(skonto.percentText) % Skonto (\(Money.germanText(off)) EUR), "
                + "zu zahlen dann \(Money.germanText(due - off)) EUR. Sonst zahlbar \(payable)."
        }
        if doc.noteMentionsSkonto { return "Zahlbar " + payable }
        return doc.dueDate == nil ? "Zahlbar sofort ohne Abzug" : "Zahlbar ohne Abzug " + payable
    }

    /// Notiz des Nutzers und je abgezogenem Abschlag eine Zeile mit Nummer, Netto und Steuer (§ 14 Abs. 5 UStG).
    static func notes(_ doc: BillingDocument) -> [String] {
        var result = ([trimmed(doc.note), doc.zeroRateText ?? ""] + doc.homeownerHintTexts).filter { !$0.isEmpty }
        if doc.kind.isInvoice, doc.isServicePending { result.append(T("note.servicePending")) }
        guard let deductions = doc.deductions, !deductions.isEmpty else { return result }
        result += deductions.map { deduction in
            "Abzüglich Abschlagsrechnung \(deduction.number) vom \(germanDate(deduction.issueDate)): "
                + deduction.parts.map(noteText).joined(separator: "; ") + "; brutto " + Money.germanText(deduction.grossCents) + " EUR"
        }
        result.append("Restbetrag nach Abzug der Abschläge: " + doc.remainder.map(noteText).joined(separator: "; ")
            + "; brutto " + Money.germanText(doc.claimCents) + " EUR")
        return result
    }

    private static func noteText(_ part: Deduction.Part) -> String {
        let tax = switch part.rate.category {
        case .standard: "USt. \(part.rate.percentText) % " + Money.germanText(part.taxCents) + " EUR"
        case .reverseCharge: "Steuerschuldnerschaft des Leistungsempfängers"
        case .zeroRated: "USt. 0 % 0,00 EUR"
        case .exempt: "ohne USt."
        }
        return "netto " + Money.germanText(part.netCents) + " EUR, " + tax
    }

    /// Ein Abzug mit negativem Preis („Gutschrift −50 €“) wird als negative Menge geschrieben: Das Format verbietet
    /// negative Preise (Regel BR-27), der Betrag bleibt gleich.
    static func positivePrice(_ item: LineItem) -> LineItem {
        guard item.unitPriceCents < 0 else { return item }
        var copy = item
        copy.unitPriceCents = -item.unitPriceCents
        copy.quantityMilli = -item.quantityMilli
        return copy
    }

    private static func trimmed(_ text: String) -> String { FieldFormat.clean(text) }

    static func exemptionReason(_ category: TaxCategory) -> String? {
        switch category {
        case .exempt: "Kein Ausweis von Umsatzsteuer, da Kleinunternehmer gemäß § 19 UStG"
        case .reverseCharge: "Steuerschuldnerschaft des Leistungsempfängers (§ 13b UStG)"
        case .standard, .zeroRated: nil
        }
    }

    private static func address(_ x: inout XMLWriter, _ p: Party) {
        x.open("ram:PostalTradeAddress")
        x.leaf("ram:PostcodeCode", p.postcode)
        x.leaf("ram:LineOne", p.street)
        x.leaf("ram:CityName", p.city)
        x.leaf("ram:CountryID", p.countryCode)
        x.close()
    }

    /// Derselbe Tag, den die App zeigt (Zeitzone des iPhones), im Blatt, im PDF und in der E-Rechnung.
    static func germanDate(_ date: Date) -> String {
        let c = Calendar(identifier: .gregorian).dateComponents(in: .current, from: date)
        return String(format: "%02d.%02d.%04d", c.day ?? 1, c.month ?? 1, c.year ?? 2000)
    }

    static func fileName(for doc: BillingDocument) -> String {
        "XRechnung-" + doc.number.replacingOccurrences(of: "/", with: "-") + ".xml"
    }
}

/// Kleiner XML-Schreiber mit Einrückung und Maskierung.
struct XMLWriter {
    private(set) var text = ""
    private var stack: [String] = []

    mutating func raw(_ line: String) { text += line + "\n" }

    mutating func open(_ name: String, attrs: [(String, String)] = []) {
        text += indent + "<" + name + attributes(attrs) + ">\n"
        stack.append(name)
    }

    mutating func close() {
        let name = stack.removeLast()
        text += indent + "</" + name + ">\n"
    }

    mutating func leaf(_ name: String, _ value: String, attrs: [(String, String)] = []) {
        text += indent + "<" + name + attributes(attrs) + ">" + Self.escape(value) + "</" + name + ">\n"
    }

    mutating func date(_ name: String, _ date: Date) {
        let c = Calendar(identifier: .gregorian).dateComponents(in: .current, from: date)
        open(name)
        leaf("udt:DateTimeString", String(format: "%04d%02d%02d", c.year ?? 2000, c.month ?? 1, c.day ?? 1), attrs: [("format", "102")])
        close()
    }

    private var indent: String { String(repeating: "  ", count: stack.count) }

    private func attributes(_ attrs: [(String, String)]) -> String {
        attrs.map { " \($0.0)=\"\(Self.escape($0.1))\"" }.joined()
    }

    static func escape(_ text: String) -> String {
        // Steuerzeichen (z. B. aus kopiertem Text) sind in XML verboten und machen die ganze Datei unlesbar.
        let s = String(String.UnicodeScalarView(text.unicodeScalars.filter(FieldFormat.isXMLCharacter)))
        return s.replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;").replacingOccurrences(of: "\"", with: "&quot;")
    }
}
