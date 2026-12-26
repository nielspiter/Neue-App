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
    /// Steuersatz, bevor der Betrieb Kleinunternehmer wurde; kommt beim Ausschalten zurück.
    var regularTax: TaxRate?
    /// Arbeits-, Fahrt- oder Maschinenkosten (für den Steuerbonus privater Kunden, § 35a EStG). `nil` = nach der Einheit: Stunden ja.
    var isLabour: Bool?
    /// Aufmaß, aus dem die Menge stammt (nur für die Skizze in der App; steht nicht in PDF und E-Rechnung).
    var measurement: SiteMeasurement?

    /// Das Aufmaß, solange es noch zur Menge passt (jemand kann die Menge danach von Hand ändern).
    var sketch: SiteMeasurement? {
        guard let measurement, measurement.mode.isArea, measurement.quantityMilli == quantityMilli else { return nil }
        return measurement
    }

    /// Die Beschreibung ohne die Zeile, die nur dieses Aufmaß nennt; alles selbst Geschriebene bleibt.
    func detailText(without sketch: SiteMeasurement) -> String {
        let measured: [String] = [sketch.text, T("measure.detail", sketch.text)]
        let lines = detail.components(separatedBy: "\n")
        return lines.filter { !measured.contains($0) }.joined(separator: "\n")
    }

    var countsAsLabour: Bool { isLabour ?? (unit == .hour) }

    /// Kleinunternehmer berechnen keine Umsatzsteuer; wer keiner (mehr) ist, berechnet wieder den früheren Satz (sonst 19 %).
    mutating func setSmallBusiness(_ on: Bool) {
        if on, tax.category != .exempt {
            regularTax = tax
            tax = .smallBusiness
        } else if !on, tax.category == .exempt {
            tax = regularTax ?? .full
            regularTax = nil
        }
    }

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
    /// Aus dem Fragebogen („Firmen und Behörden“): Neue Rechnungen bekommen die XRechnung gleich dazu.
    var prefersEInvoice = false
}

extension Company {
    private enum CodingKeys: String, CodingKey { case party, iban, bic, bankName, isSmallBusiness, paymentDays, logoFileName, prefersEInvoice }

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
        prefersEInvoice = try c.decodeIfPresent(Bool.self, forKey: .prefersEInvoice) ?? false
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

/// Ein Abschlag, den die Schlussrechnung einzeln absetzt: Nummer, Datum, Netto und Steuer je Steuersatz
/// (§ 14 Abs. 5 UStG verlangt Entgelt UND Steuerbetrag). Festgeschrieben beim Umwandeln.
struct Deduction: Codable, Hashable, Sendable {
    struct Part: Codable, Hashable, Sendable {
        var rate: TaxRate
        var netCents: Int
        var taxCents: Int
    }

    var number: String
    var issueDate: Date
    var parts: [Part]

    var netCents: Int { parts.reduce(0) { $0 + $1.netCents } }
    var taxCents: Int { parts.reduce(0) { $0 + $1.taxCents } }
    var grossCents: Int { netCents + taxCents }

    init(number: String, issueDate: Date, parts: [Part]) {
        self.number = number
        self.issueDate = issueDate
        self.parts = parts
    }

    /// Aus einer gestellten Abschlagsrechnung.
    init(partial: BillingDocument) {
        self.init(number: partial.number, issueDate: partial.issueDate,
                  parts: partial.totals.breakdown.map { Part(rate: $0.rate, netCents: $0.basisCents, taxCents: $0.taxCents) })
    }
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
    /// Dieselben Abschläge einzeln (Nummer, Netto, Steuer). `nil` bei Dokumenten aus älteren Fassungen.
    var deductions: [Deduction]?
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
    /// Zahlungen, die beim Versand schon auf der Rechnung standen. Spätere ändern die gesendete Rechnung nicht mehr.
    var issuedPayments: [Payment]?
    /// „Als neue Rechnung kopieren“: aus welcher Rechnung diese Kopie entstand.
    var copiedFrom: UUID?
    /// Hinweise für Privatkunden (Aufbewahrung, enthaltene Arbeitskosten). `nil` = noch nicht gewählt, dann `suggestsHomeownerHints`.
    var homeownerHints: Bool?

    /// Der Kunde sieht nach Privatkunde aus: keine USt-IdNr., keine Käuferreferenz, keine E-Rechnung gewählt.
    var suggestsHomeownerHints: Bool {
        customer.vatID.isEmpty && buyerReference.isEmpty && wantsEInvoice != true
    }

    /// Eine schon gesendete Rechnung aus einer älteren Fassung bekommt nachträglich keine neuen Sätze.
    var showsHomeownerHints: Bool {
        guard kind.isInvoice, cancelsNumber == nil else { return false }
        return homeownerHints ?? (sentAt == nil && suggestsHomeownerHints)
    }

    /// Brutto der Arbeits-, Fahrt- und Maschinenkosten nach Rabatt.
    var labourGrossCents: Int {
        Totals(items: items.filter { !$0.isSuggestion && $0.countsAsLabour }, discountBasisPoints: discountBasisPoints, prepaidCents: 0).grossCents
    }

    /// Fertige Sätze unter der Rechnung. Aufbewahrung: § 14 Abs. 4 Nr. 9 mit § 14b Abs. 1 Satz 5 UStG (nur bei berechneter Steuer).
    var homeownerHintTexts: [String] { hintTexts { Money.germanText($0) + " €" } }

    /// Dieselben Sätze; `money` schreibt den Betrag. Die E-Rechnung nimmt immer `homeownerHintTexts`.
    func hintTexts(_ money: (Int) -> String) -> [String] {
        guard showsHomeownerHints else { return [] }
        var texts: [String] = []
        if items.contains(where: { !$0.isSuggestion && [.standard, .zeroRated].contains($0.tax.category) }) { texts.append(T("hint.retention")) }
        let labour = labourGrossCents
        if labour > 0 { texts.append(T("hint.labour", money(labour))) }
        return texts
    }

    /// So, wie die Rechnung den Kunden erreicht hat: ohne spätere Zahlungen und ohne späteren Storno-Vermerk.
    /// Entwürfe und Angebote bleiben, wie sie sind.
    var asIssued: BillingDocument {
        guard kind.isInvoice, let sentAt else { return self }
        var copy = self
        copy.payments = issuedPayments ?? payments.filter { $0.date < sentAt }
        copy.cancelledByNumber = nil
        return copy
    }

    var totals: Totals { Totals(items: items.filter { !$0.isSuggestion }, discountBasisPoints: discountBasisPoints, prepaidCents: prepaidCents + paidCents) }

    /// Eingegangene Zahlungen (ohne Abschläge).
    var paidCents: Int { payments.reduce(0) { $0 + $1.amountCents } }

    /// Rechnungsbetrag nach Abzug der Abschläge, vor Zahlungen.
    var claimCents: Int { totals.grossCents - prepaidCents }

    /// Ausgestellte Rechnungen sind fest: nicht mehr ändern oder löschen, nur stornieren oder kopieren.
    /// Auch eine Stornorechnung ist fest, denn sie muss genau zum Original passen, und eine Rechnung, auf die schon Geld
    /// eingegangen ist. Angebote bleiben änderbar.
    var isLocked: Bool {
        kind.isInvoice && (sentAt != nil || cancelsNumber != nil || cancelledByNumber != nil || !payments.isEmpty)
    }

    /// Wirklich ausgestellt (gesendet oder Teil eines Stornos), nicht nur durch eine Zahlung gesperrt.
    var isIssued: Bool { sentAt != nil || cancelsNumber != nil || cancelledByNumber != nil }

    /// Gleicht die Steuersätze an den Betrieb an (Kleinunternehmer an oder aus) und tauscht dabei die fertigen Steuerhinweise.
    /// `updatesNote`: auch dann, wenn sich kein Satz geändert hat (beim Umschalten).
    mutating func applyTaxStatus(of company: Company, updatesNote: Bool = false) {
        let before = items
        for index in items.indices { items[index].setSmallBusiness(company.isSmallBusiness) }
        guard updatesNote || items != before else { return }
        for note in TaxNote.allCases where !TaxNote.required(for: self, company: company).contains(note) { removeNote(note) }
        for missing in TaxNote.missing(in: self, company: company) { addNote(T(missing.textKey)) }
    }

    /// Ein abgezogener Abschlag hat Umsatzsteuer berechnet, diese Rechnung nicht (oder umgekehrt), weil der Betrieb
    /// inzwischen Kleinunternehmer wurde oder es nicht mehr ist.
    var hasMixedTaxStatus: Bool {
        guard let deductions, !isLocked else { return false }
        let own = Set(items.filter { !$0.isSuggestion }.map { $0.tax.category == .exempt })
        return deductions.flatMap(\.parts).contains { !own.contains($0.rate.category == .exempt) }
    }

    /// Entfernt den fertigen Hinweistext (in jeder Sprache der App); eigene Sätze des Nutzers bleiben stehen.
    private mutating func removeNote(_ tax: TaxNote) {
        let standard = Set(tax.knownTextKeys.flatMap(allTexts))
        let lines = note.components(separatedBy: "\n")
        let kept = lines.filter { !standard.contains($0.trimmingCharacters(in: .whitespaces)) }
        if kept.count != lines.count { note = kept.joined(separator: "\n") }
    }

    /// Hängt einen Hinweis als eigene Zeile an die Notiz.
    mutating func addNote(_ text: String) {
        let own = note.trimmingCharacters(in: .whitespacesAndNewlines)
        note = own.isEmpty ? text : own + "\n" + text
    }

    /// Rest je Steuersatz nach Abzug der einzelnen Abschläge (für Schlussrechnung und CSV).
    var remainder: [Deduction.Part] {
        let deducted = (deductions ?? []).flatMap(\.parts)
        var parts = totals.breakdown.map { Deduction.Part(rate: $0.rate, netCents: $0.basisCents, taxCents: $0.taxCents) }
        for part in deducted {
            // Steuersatz, den es nur im Abschlag gab: bleibt als eigener (negativer) Rest sichtbar.
            let index = parts.firstIndex { $0.rate == part.rate } ?? {
                parts.append(Deduction.Part(rate: part.rate, netCents: 0, taxCents: 0))
                return parts.count - 1
            }()
            parts[index].netCents -= part.netCents
            parts[index].taxCents -= part.taxCents
        }
        return parts
    }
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
        // Ein Entwurf bleibt Entwurf, auch wenn Abschläge schon alles decken.
        if totals.grossCents > 0, totals.dueCents <= 0, doc.sentAt != nil || !doc.payments.isEmpty { return .paid }
        guard doc.sentAt != nil else { return .draft }
        if let due = doc.dueDate, due < Calendar.current.startOfDay(for: today) { return .overdue }
        return doc.payments.isEmpty ? .sent : .partlyPaid
    }
}

enum Numbering {
    /// Nächste fortlaufende Nummer im Format PREFIX-JAHR-NNN (z. B. RE-2026-014). Lücken werden nie neu vergeben.
    static func next(prefix: String, year: Int, existing: [String]) -> String {
        let head = "\(prefix)-\(year)-"
        let used = existing.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .compactMap { $0.hasPrefix(head) ? Int($0.dropFirst(head.count)) : nil }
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
        invoice.prepaidCents = 0
        invoice.deductions = nil
        invoice.convertedFrom = offer.id
        invoice.issuer = nil
        invoice.issuedPayments = nil
        invoice.copiedFrom = nil
        invoice.homeownerHints = nil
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
        case partialTooLate, sellerName, sellerAddress, sellerTaxID, buyerName, buyerAddress, number, serviceDate, items, taxRate, taxNote,
             sellerEmail, sellerContact, buyerEmail, buyerVatID, buyerReference, iban, dueDate
    }
    let key: Key
    let ok: Bool
    /// Nur für die E-Rechnung nötig.
    let eInvoiceOnly: Bool
}

enum Checklist {
    /// `otherNumbers`: Nummern der übrigen Dokumente; eine doppelte Nummer gilt als fehlend.
    static func check(_ doc: BillingDocument, company: Company, otherNumbers: Set<String> = []) -> [ChecklistItem] {
        let s = company.party, b = doc.customer
        let filled = FieldFormat.isFilled
        // Straße, PLZ und Ort; dazu ein Land, das es gibt (Regel BR-CL-14).
        func address(_ p: Party) -> Bool { filled(p.street) && filled(p.postcode) && filled(p.city) && FieldFormat.isCountry(p.countryCode) }
        let numbers = Set(otherNumbers.map(FieldFormat.compact))
        let vatOK = !filled(s.vatID) || FieldFormat.isVatID(s.vatID)
        // § 13b: Ohne USt-IdNr. des Kunden ist die E-Rechnung ungültig (EN 16931, Regel BR-AE-02).
        let reverse = !company.isSmallBusiness && doc.items.contains { !$0.isSuggestion && $0.tax.category == .reverseCharge }
        let buyerVatOK = filled(b.vatID) ? FieldFormat.isVatID(b.vatID) : !reverse
        return [
            ChecklistItem(key: .sellerName, ok: filled(s.name), eInvoiceOnly: false),
            ChecklistItem(key: .sellerAddress, ok: address(s), eInvoiceOnly: false),
            ChecklistItem(key: .sellerTaxID, ok: (filled(s.vatID) || filled(s.taxNumber)) && vatOK, eInvoiceOnly: false),
            ChecklistItem(key: .buyerName, ok: filled(b.name), eInvoiceOnly: false),
            ChecklistItem(key: .buyerAddress, ok: address(b), eInvoiceOnly: false),
            ChecklistItem(key: .number, ok: filled(doc.number) && !numbers.contains(FieldFormat.compact(doc.number)), eInvoiceOnly: false),
            ChecklistItem(key: .serviceDate, ok: doc.serviceDate != nil, eInvoiceOnly: false),
            ChecklistItem(key: .items, ok: itemsOK(doc.items), eInvoiceOnly: false),
            ChecklistItem(key: .taxRate, ok: ratesOK(doc.items, company: company), eInvoiceOnly: false),
            ChecklistItem(key: .taxNote, ok: TaxNote.missing(in: doc, company: company).isEmpty && !TaxNote.contradicts(doc, company: company),
                          eInvoiceOnly: false),
            ChecklistItem(key: .sellerEmail, ok: FieldFormat.isEmail(s.email), eInvoiceOnly: true),
            ChecklistItem(key: .sellerContact, ok: filled(s.contactPerson) && FieldFormat.isPhone(s.phone), eInvoiceOnly: true),
            // Elektronische Adresse des Empfängers: Pflicht der XRechnung (Regel PEPPOL-EN16931-R010).
            ChecklistItem(key: .buyerEmail, ok: FieldFormat.isEmail(b.email), eInvoiceOnly: true),
            ChecklistItem(key: .buyerVatID, ok: buyerVatOK, eInvoiceOnly: true),
            ChecklistItem(key: .buyerReference, ok: filled(doc.buyerReference), eInvoiceOnly: true),
            // Ohne IBAN geht nur die E-Rechnung nicht; eine falsche IBAN darf auch auf kein PDF (samt Zahlcode).
            ChecklistItem(key: .iban, ok: FieldFormat.isIBAN(company.iban), eInvoiceOnly: !filled(company.iban)),
            ChecklistItem(key: .dueDate, ok: doc.dueDate != nil, eInvoiceOnly: true)
        ]
    }

    private static func itemsOK(_ items: [LineItem]) -> Bool {
        !items.isEmpty && items.allSatisfy { !$0.isSuggestion && FieldFormat.isFilled($0.title) }
    }

    /// Kleinunternehmer: nur steuerfreie Positionen; alle anderen: keine.
    private static func ratesOK(_ items: [LineItem], company: Company) -> Bool {
        items.allSatisfy { ($0.tax.category == .exempt) == company.isSmallBusiness }
    }

    static func readyForPDF(_ doc: BillingDocument, company: Company) -> Bool {
        check(doc, company: company).allSatisfy { $0.ok || $0.eInvoiceOnly }
    }

    static func readyForEInvoice(_ doc: BillingDocument, company: Company) -> Bool {
        check(doc, company: company).allSatisfy(\.ok)
    }
}

/// Form von Angaben, an denen die E-Rechnung sonst scheitert (nur die Form, nicht ob es die Angabe wirklich gibt).
enum FieldFormat {
    static func compact(_ text: String) -> String {
        text.filter { !$0.isWhitespace }.uppercased()
    }

    /// Ohne Steuerzeichen, die in XML verboten sind, und ohne Leerraum am Rand.
    static func clean(_ text: String) -> String {
        String(String.UnicodeScalarView(text.unicodeScalars.filter(isXMLCharacter))).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func isXMLCharacter(_ scalar: Unicode.Scalar) -> Bool {
        (scalar.value >= 0x20 || scalar == "\n" || scalar == "\t") && scalar.value != 0xFFFE && scalar.value != 0xFFFF
    }

    /// Steht wirklich etwas Sichtbares da? Eingefügter Text kann nur aus unsichtbaren Zeichen bestehen.
    static func isFilled(_ text: String) -> Bool {
        text.unicodeScalars.contains { scalar in
            switch scalar.properties.generalCategory {
            case .control, .format, .spaceSeparator, .lineSeparator, .paragraphSeparator, .nonspacingMark, .unassigned, .privateUse, .surrogate: false
            default: true
            }
        }
    }

    /// Länderkürzel der Regeln BR-CL-14 (ISO 3166-1); USt-IdNrn. dürfen dazu mit „EL“ (Griechenland) beginnen.
    private static let countries = Set("""
        1A AD AE AF AG AI AL AM AN AO AQ AR AS AT AU AW AX AZ BA BB BD BE BF BG BH BI BJ BL BM BN BO BQ BR BS BT BV BW BY BZ CA CC CD CF CG CH CI \
        CK CL CM CN CO CR CU CV CW CX CY CZ DE DJ DK DM DO DZ EC EE EG EH ER ES ET FI FJ FK FM FO FR GA GB GD GE GF GG GH GI GL GM GN GP GQ GR GS \
        GT GU GW GY HK HM HN HR HT HU ID IE IL IM IN IO IQ IR IS IT JE JM JO JP KE KG KH KI KM KN KP KR KW KY KZ LA LB LC LI LK LR LS LT LU LV LY \
        MA MC MD ME MF MG MH MK ML MM MN MO MP MQ MR MS MT MU MV MW MX MY MZ NA NC NE NF NG NI NL NO NP NR NU NZ OM PA PE PF PG PH PK PL PM PN PR \
        PS PT PW PY QA RE RO RS RU RW SA SB SC SD SE SG SH SI SJ SK SL SM SN SO SR ST SV SX SY SZ TC TD TF TG TH TJ TK TL TM TN TO TR TT TV TW TZ \
        UA UG UM US UY UZ VA VC VE VG VI VN VU WF WS XI YE YT ZA ZM ZW
        """.split(separator: " ").map(String.init))

    static func isCountry(_ code: String) -> Bool { countries.contains(code) }

    static func isEmail(_ text: String) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
            .range(of: #"^[^@\s]+@([^@.\s]+\.)+[^@.\s]{2,}$"#, options: .regularExpression) != nil
    }

    /// Mindestens drei Ziffern (Regel BR-DE-27).
    static func isPhone(_ text: String) -> Bool { text.filter { $0.isASCII && $0.isNumber }.count >= 3 }

    /// Vorn ein Länderkürzel, das es gibt (Regel BR-CO-09); bei „DE“ genau neun Ziffern.
    static func isVatID(_ text: String) -> Bool {
        let id = compact(text)
        guard id.hasPrefix("EL") || countries.contains(String(id.prefix(2))) else { return false }
        let pattern = id.hasPrefix("DE") ? "^DE[0-9]{9}$" : "^[A-Z]{2}[0-9A-Z+*]{2,13}$"
        return id.range(of: pattern, options: .regularExpression) != nil
    }

    /// Länge und Prüfziffer nach ISO 13616 (Modulo 97 = 1).
    static func isIBAN(_ text: String) -> Bool {
        let iban = compact(text)
        guard iban.range(of: "^[A-Z]{2}[0-9]{2}[0-9A-Z]{11,30}$", options: .regularExpression) != nil,
              !iban.hasPrefix("DE") || iban.count == 22 else { return false }
        var rest = 0
        for character in iban.dropFirst(4) + iban.prefix(4) {
            guard let value = Int(String(character), radix: 36) else { return false }
            rest = (rest * (value > 9 ? 100 : 10) + value) % 97
        }
        return rest == 1
    }
}

/// Steuerhinweise, die auf der Rechnung stehen müssen (§ 19 und § 13b UStG).
enum TaxNote: CaseIterable, Sendable {
    case smallBusiness, reverseCharge

    /// Schlüssel des fertigen Hinweistexts.
    var textKey: String {
        switch self {
        case .smallBusiness: "note.smallBusiness"
        case .reverseCharge: "note.reverseCharge"
        }
    }

    /// Auch frühere Fassungen des Satzes, damit sie beim Umschalten wieder verschwinden.
    var knownTextKeys: [String] { self == .smallBusiness ? [textKey, "note.smallBusiness.old"] : [textKey] }

    /// Welche Hinweise dieses Dokument braucht.
    static func required(for doc: BillingDocument, company: Company) -> [TaxNote] {
        if company.isSmallBusiness { return [.smallBusiness] }
        return doc.items.contains { !$0.isSuggestion && $0.tax.category == .reverseCharge } ? [.reverseCharge] : []
    }

    /// Welche davon noch nicht in der Notiz stehen (der Paragraf muss genannt sein, „Danke für den Auftrag“ genügt nicht).
    static func missing(in doc: BillingDocument, company: Company) -> [TaxNote] {
        required(for: doc, company: company).filter { !$0.isMentioned(in: doc.note) }
    }

    /// Die Notiz sagt „ohne Umsatzsteuer nach § 19“, berechnet wird sie aber (Kleinunternehmer ausgeschaltet).
    static func contradicts(_ doc: BillingDocument, company: Company) -> Bool {
        guard !company.isSmallBusiness else { return false }
        let text = doc.note.lowercased().filter { !$0.isWhitespace }
        return text.contains("section19") || (text.contains("ustg") && text.range(of: "§19(?![0-9])", options: .regularExpression) != nil)
    }

    private func isMentioned(in note: String) -> Bool {
        let text = note.lowercased().filter { !$0.isWhitespace }
        switch self {
        case .smallBusiness: return text.contains("§19") || text.contains("section19") || text.contains("kleinunternehmer")
        case .reverseCharge: return text.contains("13b") || text.contains("steuerschuldnerschaft") || text.contains("reversecharge")
        }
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
