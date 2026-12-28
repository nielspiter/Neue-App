import Foundation

/// Was mit einem Fehlbetrag geschieht, wenn eine Zahlung eingetragen wird.
enum SkontoOutcome: Equatable, Sendable {
    /// Kein Skonto im Spiel: Was fehlt, bleibt einfach offen.
    case none
    /// Genau der Betrag mit Skonto, rechtzeitig bezahlt: So viel gilt als Abzug.
    case granted(Int)
    /// So viel fehlt; ob es Skonto ist, entscheidet der Nutzer.
    case ask(Int)
}

/// Skonto beim Zahlungseingang. Der gewährte Abzug hängt an der Zahlung (`Payment.skontoCents`) und gleicht die Rechnung immer
/// ganz aus: bezahlt + Skonto + offen = Rechnungsbetrag. Die gestellte Rechnung (PDF, E-Rechnung, `asIssued`) bleibt, wie sie ist.
extension BillingDocument {
    /// Gewährter Abzug, brutto.
    var grantedSkontoCents: Int { payments.reduce(0) { $0 + ($1.skontoCents ?? 0) } }

    var isPaidWithSkonto: Bool { grantedSkontoCents > 0 }

    /// Das Skonto der gestellten Rechnung mit seinem Betrag: gerechnet vom Betrag, der auf ihr zu zahlen war (bei der
    /// Schlussrechnung also vom Rest). `nil`, wenn es keins gibt, schon eins gewährt ist oder die Rechnung storniert ist.
    private var agreedSkonto: (terms: Skonto, base: Int, off: Int)? {
        guard sentAt != nil, cancelledByNumber == nil, !isPaidWithSkonto else { return nil }
        let issued = asIssued
        guard let terms = issued.activeSkonto else { return nil }
        let base = issued.totals.dueCents, off = terms.cents(of: base)
        return off > 0 ? (terms, base, off) : nil
    }

    /// Was an diesem Tag mit Skonto noch zu zahlen ist. Frühere Teilzahlungen zählen mit, wenn auch sie rechtzeitig kamen.
    func skontoOffer(on day: Date) -> (payCents: Int, skontoCents: Int)? {
        guard let agreed = agreedSkonto, totals.dueCents > agreed.off else { return nil }
        let calendar = Calendar.current
        let last = ([day] + payments.map(\.date)).max() ?? day
        guard calendar.startOfDay(for: last) <= calendar.startOfDay(for: agreed.terms.lastDay(from: issueDate)) else { return nil }
        return (totals.dueCents - agreed.off, agreed.off)
    }

    /// Fehlt mehr als ein Zehntel (oder mehr als vereinbart), ist es eine Teilzahlung und kein Skonto.
    private func canBeSkonto(_ rest: Int) -> Bool {
        guard let agreed = agreedSkonto, rest > 0 else { return false }
        return rest <= max(agreed.off, Money.roundDiv(agreed.base, 10))
    }

    func skontoOutcome(paying amountCents: Int, on day: Date) -> SkontoOutcome {
        let rest = totals.dueCents - amountCents
        if let offer = skontoOffer(on: day), offer.payCents == amountCents { return .granted(rest) }
        return canBeSkonto(rest) ? .ask(rest) : .none
    }

    /// So viel gälte als Abzug, wenn der Kunde „mit Skonto“ bezahlt hat, auch nach der Frist: der vereinbarte Abzug oder ein
    /// kleiner Rest, der stehen blieb. Solange es das gibt, ist „bezahlt“ nicht eindeutig und die App fragt nach.
    var openSkonto: Int? {
        if let rest = skontoRest { return rest }
        guard let agreed = agreedSkonto, totals.dueCents > agreed.off else { return nil }
        return agreed.off
    }

    /// Vor dem Buchen das Zahlungsblatt öffnen: Skonto ist vereinbart oder steht nur frei in der Notiz (auch bei Rechnungen aus der
    /// Zeit vor dem Feld). Dann ist nicht klar, wie viel kam und wann.
    var asksBeforePaid: Bool { openSkonto != nil || (hasSkontoOnlyInNote && totals.dueCents > 0) }

    /// Vorschlag für den Zahltag mit Skonto: heute, nach der Frist ihr letzter Tag. Der Nutzer kann ihn ändern.
    func suggestedSkontoDay(today: Date) -> Date {
        guard let agreed = agreedSkonto else { return today }
        let last = agreed.terms.lastDay(from: issueDate), calendar = Calendar.current
        return calendar.startOfDay(for: today) <= calendar.startOfDay(for: last) ? today : last
    }

    /// Trägt den offenen Betrag als bezahlt ein: ganz oder mit dem vereinbarten Abzug.
    mutating func settle(withSkonto: Bool, on day: Date, note: String = "") {
        let due = totals.dueCents
        guard due > 0 else { return }
        guard withSkonto, let off = openSkonto else {
            payments.append(Payment(date: day, amountCents: due, note: note))
            return
        }
        // Das Geld ist schon eingetragen, es fehlt nur der Abzug.
        if off == due { acceptRestAsSkonto() } else { payments.append(Payment(date: day, amountCents: due - off, note: note, skontoCents: off)) }
    }

    /// Ein Rest, der stehen blieb und sich noch als Skonto anerkennen lässt.
    var skontoRest: Int? {
        let rest = totals.dueCents
        return paidCents > asIssued.paidCents && canBeSkonto(rest) ? rest : nil
    }

    mutating func acceptRestAsSkonto() {
        guard let rest = skontoRest, let last = payments.indices.max(by: { payments[$0].date < payments[$1].date }) else { return }
        payments[last].skontoCents = rest
    }

    /// Nimmt Zahlungen heraus. Ist danach wieder etwas offen, war es auch kein Skonto.
    mutating func removePayments(_ ids: Set<UUID>) {
        payments.removeAll { ids.contains($0.id) }
        guard totals.dueCents > 0 else { return }
        for index in payments.indices { payments[index].skontoCents = nil }
    }

    /// Der gewährte Abzug je Steuersatz, Netto und Steuer: brutto anteilig nach dem, was die Rechnung je Satz verlangt,
    /// centgenau verteilt. Leer ohne Skonto und bei stornierten Rechnungen (dort hebt der Storno schon alles auf).
    var skontoParts: [Deduction.Part] {
        let granted = grantedSkontoCents
        guard granted > 0, cancelsNumber == nil, cancelledByNumber == nil else { return [] }
        let claims = remainder.filter { $0.netCents + $0.taxCents > 0 }
        let whole = claims.reduce(0) { $0 + $1.netCents + $1.taxCents }
        guard whole > 0 else { return [] }
        var shares = claims.map { granted * ($0.netCents + $0.taxCents) / whole }
        let missing = granted - shares.reduce(0, +)
        // Die übrigen Cent gehen dorthin, wo beim Abrunden am meisten verloren ging.
        let order = claims.indices.sorted {
            let a = granted * (claims[$0].netCents + claims[$0].taxCents) % whole, b = granted * (claims[$1].netCents + claims[$1].taxCents) % whole
            return a == b ? $0 < $1 : a > b
        }
        for index in order.prefix(missing) { shares[index] += 1 }
        return zip(claims, shares).compactMap { claim, share in
            guard share > 0 else { return nil }
            let tax = Money.roundDiv(share * claim.rate.basisPoints, 10_000 + claim.rate.basisPoints)
            return Deduction.Part(rate: claim.rate, netCents: share - tax, taxCents: tax)
        }
    }
}

extension BillingStore {
    /// Gewährter Skonto des Jahres je Steuersatz, nach dem Tag der Zahlung (Mehr › Übersicht).
    func skontoThisYear(today: Date? = nil) -> [Deduction.Part] {
        let calendar = Calendar.current, year = calendar.component(.year, from: today ?? self.today)
        var sums: [Deduction.Part] = []
        for doc in data.documents where doc.payments.contains(where: {
            ($0.skontoCents ?? 0) > 0 && calendar.component(.year, from: $0.date) == year
        }) {
            for part in doc.skontoParts {
                if let index = sums.firstIndex(where: { $0.rate == part.rate }) {
                    sums[index].netCents += part.netCents
                    sums[index].taxCents += part.taxCents
                } else {
                    sums.append(part)
                }
            }
        }
        return sums.sorted { $0.rate.basisPoints > $1.rate.basisPoints }
    }
}
