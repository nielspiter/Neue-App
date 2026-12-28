import Foundation

/// Summenteil eines Dokuments, einmal gerechnet und überall gleich gezeigt: auf dem Blatt beim Schreiben, in der
/// Vorschau und im PDF. Bei der Schlussrechnung steht jeder Abschlag einzeln mit Netto und Steuer (§ 14 Abs. 5 UStG).
struct DocumentSums: Equatable, Sendable {
    struct Row: Equatable, Sendable {
        var title: String
        var cents: Int
        /// Zwischenergebnis (z. B. Rechnungsbetrag vor Abzug der Abschläge).
        var strong = false
    }

    /// Netto, Rabatt, Steuer und – wenn noch etwas abgeht – der Rechnungsbetrag.
    var head: [Row] = []
    var deductions: [Deduction] = []
    /// Nach den Abschlägen: Rest netto, Steuer auf den Rest; dann eingegangene Zahlungen.
    var rest: [Row] = []
    /// Die letzte, große Zahl.
    var total: Row

    /// `money` schreibt den Betrag in der Steuerzeile: ohne Angabe deutsch, auf dem Blatt und in der App in deren Sprache.
    init(_ doc: BillingDocument, money: (Int) -> String = { Money.germanText($0) + " €" }) {
        let t = doc.totals
        if t.allowanceCents != 0 {
            head.append(Row(title: T("sum.subtotal"), cents: t.lineNetCents))
            head.append(Row(title: T("sum.discount", Input.text(milli: doc.discountBasisPoints * 10)), cents: -t.allowanceCents))
        }
        head.append(Row(title: T("sum.net"), cents: t.taxBasisCents))
        // Jeder Steuersatz steht da, auch 0 % und der Grund, warum keine Steuer berechnet wird (§ 14 Abs. 4 Nr. 8 UStG) – und
        // jede berechnete Steuer, auch wenn der Betrieb inzwischen Kleinunternehmer ist: Die Zeilen ergeben die Summe.
        for part in t.breakdown {
            head.append(Row(title: Self.taxTitle(part.rate, money(part.basisCents)), cents: part.taxCents))
        }
        // Dokumente aus älteren Fassungen kennen nur die Summe der Abschläge; sie steht weiter unter „Bereits bezahlt“.
        let paid = doc.paidCents + (doc.deductions == nil ? doc.prepaidCents : 0)
        let skonto = doc.grantedSkontoCents
        deductions = doc.deductions ?? []
        if !deductions.isEmpty || paid != 0 {
            head.append(Row(title: T("sum.gross"), cents: t.grossCents, strong: true))
        }
        if !deductions.isEmpty {
            let parts = doc.remainder
            rest.append(Row(title: T("sum.restNet"), cents: parts.reduce(0) { $0 + $1.netCents }))
            for part in parts where part.rate.category != .exempt {
                rest.append(Row(title: Self.taxTitle(part.rate, money(part.netCents)), cents: part.taxCents))
            }
            if paid != 0 { rest.append(Row(title: T("sum.restGross"), cents: doc.claimCents, strong: true)) }
        }
        if paid != 0 { rest.append(Row(title: T("sum.paid"), cents: -paid)) }
        if skonto != 0 { rest.append(Row(title: T("editor.skonto"), cents: -skonto)) }

        let title: String
        if doc.kind == .offer {
            title = T("sum.offerTotal")
        } else if doc.cancelsNumber != nil {
            title = T("sum.storno")
        } else if t.dueCents < 0 {
            title = T("sum.credit")
        } else if !deductions.isEmpty || paid != 0 {
            title = T("sum.due")
        } else {
            title = T("sum.gross")
        }
        total = Row(title: title, cents: t.dueCents)
    }

    /// „MwSt. 19 % auf …“, „MwSt. 0 % auf …“ oder „Ohne MwSt. (§ 13b UStG) auf …“.
    static func taxTitle(_ rate: TaxRate, _ basis: String) -> String {
        switch rate.category {
        case .standard, .zeroRated: T("sum.vat", rate.percentText, basis)
        case .reverseCharge: T("sum.noVat", "§ 13b UStG", basis)
        case .exempt: T("sum.noVat", "§ 19 UStG", basis)
        }
    }
}
