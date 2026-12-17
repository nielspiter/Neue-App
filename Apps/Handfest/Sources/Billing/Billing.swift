import Foundation

// Angebote und Rechnungen: reine Rechenlogik ohne Oberfläche (testbar, nur Foundation).
// Beträge in Cent (Int), Mengen in Tausendsteln (Int), damit nie mit Kommazahlen gerundet wird.

enum TaxCategory: String, Codable, CaseIterable, Sendable {
    /// Normaler oder ermäßigter Satz (19 %, 7 %).
    case standard = "S"
    /// 0 % (z. B. Photovoltaik nach § 12 Abs. 3 UStG).
    case zeroRated = "Z"
    /// Steuerfrei, z. B. Kleinunternehmer nach § 19 UStG.
    case exempt = "E"
    /// Steuerschuldnerschaft des Leistungsempfängers (§ 13b UStG, Bauleistungen).
    case reverseCharge = "AE"
}

struct TaxRate: Codable, Hashable, Sendable {
    var category: TaxCategory
    /// Prozent in Hundertsteln: 1900 = 19 %.
    var basisPoints: Int

    static let full = TaxRate(category: .standard, basisPoints: 1900)
    static let reduced = TaxRate(category: .standard, basisPoints: 700)
    static let zero = TaxRate(category: .zeroRated, basisPoints: 0)
    static let smallBusiness = TaxRate(category: .exempt, basisPoints: 0)
    static let reverseCharge = TaxRate(category: .reverseCharge, basisPoints: 0)

    var percentText: String {
        let whole = basisPoints / 100, frac = basisPoints % 100
        return frac == 0 ? "\(whole)" : String(format: "%d.%02d", whole, frac)
    }
}

/// Einheiten mit den Kennungen der UN/ECE-Empfehlung 20 (für die E-Rechnung).
enum BillingUnit: String, Codable, CaseIterable, Sendable {
    case piece = "H87", hour = "HUR", squareMetre = "MTK", metre = "MTR", lumpSum = "LS", cubicMetre = "MTQ", kilogram = "KGM"
}

struct LineItem: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var title: String
    var detail: String = ""
    /// Menge in Tausendsteln: 2500 = 2,5.
    var quantityMilli: Int = 1000
    var unit: BillingUnit = .piece
    /// Netto-Einzelpreis in Cent.
    var unitPriceCents: Int
    var tax: TaxRate = .full
    /// Kam aus dem KI-Vorschlag „Aus Foto“ und ist noch nicht vom Nutzer bestätigt.
    var isSuggestion = false

    /// Netto der Zeile, kaufmännisch auf Cent gerundet.
    var netCents: Int { Money.roundDiv(quantityMilli * unitPriceCents, 1000) }
}

enum Money {
    /// Ganzzahlige Division mit kaufmännischer Rundung (0,5 weg von null).
    static func roundDiv(_ value: Int, _ divisor: Int) -> Int {
        precondition(divisor > 0)
        let half = divisor / 2
        return value >= 0 ? (value + half) / divisor : -((-value + half) / divisor)
    }

    /// „1.234,56“ (ohne Währungszeichen) für Anzeige und PDF auf Deutsch.
    static func germanText(_ cents: Int) -> String {
        let sign = cents < 0 ? "-" : ""
        let abs = Swift.abs(cents)
        var euros = String(abs / 100)
        var grouped = ""
        while euros.count > 3 {
            grouped = "." + euros.suffix(3) + grouped
            euros.removeLast(3)
        }
        return sign + euros + grouped + "," + String(format: "%02d", abs % 100)
    }

    /// „1234.56“ für die E-Rechnung.
    static func xml(_ cents: Int) -> String {
        let sign = cents < 0 ? "-" : ""
        let abs = Swift.abs(cents)
        return sign + String(abs / 100) + "." + String(format: "%02d", abs % 100)
    }

    static func quantityXML(_ milli: Int) -> String {
        let sign = milli < 0 ? "-" : ""
        let abs = Swift.abs(milli)
        return sign + String(abs / 1000) + "." + String(format: "%03d", abs % 1000)
    }
}

struct Party: Codable, Hashable, Sendable {
    var name: String = ""
    var contactPerson: String = ""
    var street: String = ""
    var postcode: String = ""
    var city: String = ""
    var countryCode: String = "DE"
    var email: String = ""
    var phone: String = ""
    /// USt-IdNr. (z. B. DE123456789).
    var vatID: String = ""
    /// Steuernummer beim Finanzamt.
    var taxNumber: String = ""
}

struct Company: Codable, Hashable, Sendable {
    var party = Party()
    var iban: String = ""
    var bic: String = ""
    var bankName: String = ""
    /// Kleinunternehmer nach § 19 UStG: keine Umsatzsteuer auf der Rechnung.
    var isSmallBusiness = false
    var paymentDays = 14
    /// Firmenlogo für das PDF (Datei in `ImageStore`), leer = kein Logo.
    var logoFileName = ""
}

extension Company {
    private enum CodingKeys: String, CodingKey { case party, iban, bic, bankName, isSmallBusiness, paymentDays, logoFileName }

    /// Fehlende Felder (ältere gespeicherte Daten) bekommen ihren Standardwert.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        party = try c.decodeIfPresent(Party.self, forKey: .party) ?? Party()
        iban = try c.decodeIfPresent(String.self, forKey: .iban) ?? ""
        bic = try c.decodeIfPresent(String.self, forKey: .bic) ?? ""
        bankName = try c.decodeIfPresent(String.self, forKey: .bankName) ?? ""
        isSmallBusiness = try c.decodeIfPresent(Bool.self, forKey: .isSmallBusiness) ?? false
        paymentDays = try c.decodeIfPresent(Int.self, forKey: .paymentDays) ?? 14
        logoFileName = try c.decodeIfPresent(String.self, forKey: .logoFileName) ?? ""
    }
}

enum DocumentKind: String, Codable, Sendable {
    case offer, invoice, partialInvoice, finalInvoice

    var isInvoice: Bool { self != .offer }
    /// Rechnungsart nach UNTDID 1001: 380 Rechnung, 875 Abschlagsrechnung (Bau), 877 Schlussrechnung (Bau).
    var typeCode: String {
        switch self {
        case .offer, .invoice: "380"
        case .partialInvoice: "875"
        case .finalInvoice: "877"
        }
    }
}

enum OfferDecision: String, Codable, Sendable {
    case accepted, declined
}

struct Payment: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var date: Date
    var amountCents: Int
    var note: String = ""
}

struct BillingDocument: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var kind: DocumentKind
    var number: String
    var issueDate: Date
    /// Leistungsdatum (Pflichtangabe auf jeder Rechnung).
    var serviceDate: Date?
    var dueDate: Date?
    var customer = Party()
    /// Leitweg-ID bei Behörden oder Bestell-/Kundennummer bei Firmen (Käuferreferenz der E-Rechnung).
    var buyerReference: String = ""
    var items: [LineItem] = []
    /// Rabatt auf alles in Hundertstel-Prozent (500 = 5 %).
    var discountBasisPoints: Int = 0
    var note: String = ""
    var payments: [Payment] = []
    /// Bereits gestellte Abschläge (bei Schlussrechnung abzuziehen), brutto in Cent.
    var prepaidCents: Int = 0
    var sentAt: Date?
    var convertedFrom: UUID?
    var photoFileNames: [String] = []
    var hasSignature = false
    /// XRechnung beilegen? `nil` = noch nicht gewählt, dann `EInvoiceDefault.suggested`.
    var wantsEInvoice: Bool?
    /// Storno-Rechnung: Nummer der Rechnung, die sie aufhebt (E-Rechnung Typ 381 mit Verweis, BT-25).
    var cancelsNumber: String?
    /// Ursprüngliche Rechnung: Nummer der Storno-Rechnung, die sie aufgehoben hat.
    var cancelledByNumber: String?
    /// Nur bei Angeboten: angenommen oder abgelehnt (nil = noch offen).
    var decision: OfferDecision?
    /// Firmendaten zum Zeitpunkt des Versands (Astra Runde 2): ausgestellte Dokumente ändern sich nicht mehr,
    /// wenn später Firma, Bank oder Steuernummer geändert werden. nil = Entwurf, es gelten die aktuellen Firmendaten.
    var issuer: Company?

    var totals: Totals { Totals(items: items.filter { !$0.isSuggestion }, discountBasisPoints: discountBasisPoints, prepaidCents: prepaidCents + payments.reduce(0) { $0 + $1.amountCents }) }
}

struct TaxBreakdown: Hashable, Sendable {
    var rate: TaxRate
    var basisCents: Int
    var taxCents: Int
    var allowanceCents: Int
}

struct Totals: Hashable, Sendable {
    let lineNetCents: Int
    let allowanceCents: Int
    let taxBasisCents: Int
    let taxCents: Int
    let grossCents: Int
    let prepaidCents: Int
    let dueCents: Int
    let breakdown: [TaxBreakdown]

    init(items: [LineItem], discountBasisPoints: Int, prepaidCents: Int) {
        var byRate: [TaxRate: Int] = [:]
        for item in items { byRate[item.tax, default: 0] += item.netCents }
        let rates = byRate.keys.sorted { ($0.basisPoints, $0.category.rawValue) > ($1.basisPoints, $1.category.rawValue) }
        var parts: [TaxBreakdown] = []
        for rate in rates {
            let net = byRate[rate] ?? 0
            let allowance = Money.roundDiv(net * discountBasisPoints, 10_000)
            let basis = net - allowance
            let tax = Money.roundDiv(basis * rate.basisPoints, 10_000)
            parts.append(TaxBreakdown(rate: rate, basisCents: basis, taxCents: tax, allowanceCents: allowance))
        }
        lineNetCents = items.reduce(0) { $0 + $1.netCents }
        allowanceCents = parts.reduce(0) { $0 + $1.allowanceCents }
        taxBasisCents = lineNetCents - allowanceCents
        taxCents = parts.reduce(0) { $0 + $1.taxCents }
        grossCents = taxBasisCents + taxCents
        self.prepaidCents = prepaidCents
        dueCents = grossCents - prepaidCents
        breakdown = parts
    }
}

enum DocumentStatus: String, Sendable {
    case draft, sent, overdue, partlyPaid, paid, accepted, declined, cancelled

    static func of(_ doc: BillingDocument, today: Date = .now) -> DocumentStatus {
        let totals = doc.totals
        if doc.kind == .offer {
            switch doc.decision {
            case .accepted: return .accepted
            case .declined: return .declined
            case nil: return doc.sentAt == nil ? .draft : .sent
            }
        }
        // Storno (Abgleich mit 46 Videos, Nr. 8): Original und Storno-Rechnung zählen nicht mehr als offen.
        if doc.cancelledByNumber != nil || doc.cancelsNumber != nil { return .cancelled }
        if totals.grossCents > 0, totals.dueCents <= 0 { return .paid }
        guard doc.sentAt != nil else { return .draft }
        if let due = doc.dueDate, due < Calendar.current.startOfDay(for: today) { return .overdue }
        return doc.payments.isEmpty ? .sent : .partlyPaid
    }
}

enum Numbering {
    /// Nächste fortlaufende Nummer im Format PREFIX-JAHR-NNN (z. B. RE-2026-014). Lücken werden nie neu vergeben.
    static func next(prefix: String, year: Int, existing: [String]) -> String {
        let head = "\(prefix)-\(year)-"
        let used = existing.compactMap { $0.hasPrefix(head) ? Int($0.dropFirst(head.count)) : nil }
        return head + String(format: "%03d", (used.max() ?? 0) + 1)
    }
}

/// Aus einem Angebot eine Rechnung machen (ein Knopf wie beim Leitbild).
enum Conversion {
    static func invoice(from offer: BillingDocument, number: String, date: Date, paymentDays: Int) -> BillingDocument {
        var invoice = offer
        invoice.id = UUID()
        invoice.kind = .invoice
        invoice.number = number
        invoice.issueDate = date
        invoice.serviceDate = offer.serviceDate ?? date
        invoice.dueDate = Calendar.current.date(byAdding: .day, value: paymentDays, to: date)
        invoice.items = offer.items.filter { !$0.isSuggestion }
        invoice.sentAt = nil
        invoice.payments = []
        invoice.convertedFrom = offer.id
        invoice.issuer = nil
        invoice.decision = nil
        // Die Unterschrift gehört zum Angebot (Datei je Dokument); Fotos werden mitgenommen.
        invoice.hasSignature = false
        return invoice
    }
}

/// Prüfliste der Pflichtangaben vor dem Senden (§ 14 Abs. 4 UStG und Pflichtfelder der XRechnung).
/// Allgemeine Hilfe, keine Steuerberatung.
struct ChecklistItem: Hashable, Sendable {
    enum Key: String, Sendable {
        case sellerName, sellerAddress, sellerTaxID, buyerName, buyerAddress, number, serviceDate, items, taxNote,
             sellerEmail, sellerContact, buyerReference, iban, dueDate
    }
    let key: Key
    let ok: Bool
    /// Nur für die E-Rechnung nötig.
    let eInvoiceOnly: Bool
}

enum Checklist {
    static func check(_ doc: BillingDocument, company: Company) -> [ChecklistItem] {
        let s = company.party, b = doc.customer
        func filled(_ v: String) -> Bool { !v.trimmingCharacters(in: .whitespaces).isEmpty }
        let needsTaxNote = company.isSmallBusiness || doc.items.contains { $0.tax.category == .reverseCharge }
        return [
            ChecklistItem(key: .sellerName, ok: filled(s.name), eInvoiceOnly: false),
            ChecklistItem(key: .sellerAddress, ok: filled(s.street) && filled(s.postcode) && filled(s.city), eInvoiceOnly: false),
            ChecklistItem(key: .sellerTaxID, ok: filled(s.vatID) || filled(s.taxNumber), eInvoiceOnly: false),
            ChecklistItem(key: .buyerName, ok: filled(b.name), eInvoiceOnly: false),
            ChecklistItem(key: .buyerAddress, ok: filled(b.street) && filled(b.postcode) && filled(b.city), eInvoiceOnly: false),
            ChecklistItem(key: .number, ok: filled(doc.number), eInvoiceOnly: false),
            ChecklistItem(key: .serviceDate, ok: doc.serviceDate != nil, eInvoiceOnly: false),
            ChecklistItem(key: .items, ok: doc.items.contains { !$0.isSuggestion } && !doc.items.contains { $0.isSuggestion }, eInvoiceOnly: false),
            ChecklistItem(key: .taxNote, ok: !needsTaxNote || filled(doc.note), eInvoiceOnly: false),
            ChecklistItem(key: .sellerEmail, ok: filled(s.email), eInvoiceOnly: true),
            ChecklistItem(key: .sellerContact, ok: filled(s.contactPerson) && filled(s.phone), eInvoiceOnly: true),
            ChecklistItem(key: .buyerReference, ok: filled(doc.buyerReference), eInvoiceOnly: true),
            ChecklistItem(key: .iban, ok: filled(company.iban), eInvoiceOnly: true),
            ChecklistItem(key: .dueDate, ok: doc.dueDate != nil, eInvoiceOnly: true)
        ]
    }

    static func readyForPDF(_ doc: BillingDocument, company: Company) -> Bool {
        check(doc, company: company).allSatisfy { $0.ok || $0.eInvoiceOnly }
    }

    static func readyForEInvoice(_ doc: BillingDocument, company: Company) -> Bool {
        check(doc, company: company).allSatisfy(\.ok)
    }
}

/// Vorschlag, ob einer Rechnung eine XRechnung beiliegt: bei Firmen und Behörden ja, bei Privatkunden nein.
enum EInvoiceDefault {
    static func suggested(for doc: BillingDocument) -> Bool {
        doc.kind.isInvoice && (!doc.buyerReference.isEmpty || !doc.customer.vatID.isEmpty)
    }
}

/// Abschlag in Prozent (Abgleich mit 46 Videos: frei wählbar 10–50 %, Leitbild V21/V22), nur lokal gespeichert.
enum DepositSetting {
    static let key = "handfest.depositPercent"
    static var percent: Int {
        let value = UserDefaults.standard.integer(forKey: key)
        return value == 0 ? 30 : min(max(value, 5), 90)
    }
    static var basisPoints: Int { percent * 100 }
}
