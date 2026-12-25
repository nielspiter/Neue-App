import Foundation

/// Der Auftrag auf der senkrechten Tagesskala: jeder Schritt mit seinem Tag, dazwischen farbig, wann eine Rechnung im
/// Zahlungsziel lief und wann sie überfällig war. Zum heutigen Tag steht, was jetzt fehlt. Ohne Oberfläche, damit
/// getestet werden kann.
struct JobSteps: Equatable {
    struct Step: Identifiable, Equatable {
        var id: String
        var day: Date
        var title: String
        var detail = ""
        var isToday = false
        var isAlert = false
        var documentID: UUID?
    }

    /// Zeitraum einer Rechnung: im Ziel (gesendet bis bezahlt oder fällig) oder überfällig.
    struct Term: Equatable {
        var from: Date
        var to: Date
        var isOverdue: Bool
        /// Die Rechnung ist inzwischen bezahlt.
        var isPaid = false
    }

    var steps: [Step] = []
    var terms: [Term] = []

    /// Farbe des Stücks zwischen zwei Schritten; `nil` = dort lief keine Rechnung.
    func term(from: Date, to: Date) -> Term? {
        let covering = terms.filter { $0.from.days(to: from) >= 0 && to.days(to: $0.to) >= 0 }
        return covering.first(where: \.isOverdue) ?? covering.first
    }

    init(offer: BillingDocument, invoices: [BillingDocument], line: JobTimeline, today: Date) {
        steps.append(Self.offerStep(offer))
        let sorted = invoices.sorted { $0.issueDate < $1.issueDate }
        let drafts = sorted.filter { DocumentStatus.of($0, today: today) == .draft }
        // Der Entwurf, der jetzt dran ist, steht bei „Heute“; weitere stehen an ihrem Tag.
        let next = drafts.first { $0.kind != .partialInvoice } ?? drafts.first
        for doc in sorted where doc.id != next?.id { add(doc, offer: offer, today: today) }
        if let step = Self.todayStep(offer, line: line, draft: next, today: today, hasPartials: sorted.contains { $0.kind == .partialInvoice }) {
            steps.append(step)
        }
        steps = steps.enumerated().sorted { a, b in
            let gap = a.element.day.days(to: b.element.day)
            return gap == 0 ? a.offset < b.offset : gap > 0
        }.map(\.element)
    }

    private static func offerStep(_ offer: BillingDocument) -> Step {
        let detail = offer.number + " · " + offer.totals.grossCents.euro.unbroken
        let title: String
        switch offer.decision {
        case .accepted: title = T("job.accepted")
        case .declined: title = T("job.declined")
        case nil: title = offer.sentAt == nil ? T("job.offerWritten") : T("job.offerSent")
        }
        return Step(id: "offer", day: offer.sentAt ?? offer.issueDate, title: title, detail: detail, documentID: offer.id)
    }

    private mutating func add(_ doc: BillingDocument, offer: BillingDocument, today: Date) {
        let id = doc.id.uuidString
        guard let sent = doc.sentAt else {
            steps.append(Step(id: id, day: doc.issueDate, title: doc.kind.title, detail: T("row.draft") + " · " + doc.claimCents.euro.unbroken, documentID: doc.id))
            return
        }
        let status = DocumentStatus.of(doc, today: today)
        if status == .cancelled {
            steps.append(Step(id: id, day: sent, title: doc.kind.title + ": " + T("status.cancelled"), detail: doc.number, documentID: doc.id))
            return
        }
        steps.append(Step(id: id, day: sent, title: Self.sentTitle(doc, offer: offer), detail: doc.claimCents.euro.unbroken, documentID: doc.id))
        let isPaid = status == .paid
        if !isPaid {
            for payment in doc.payments {
                steps.append(Step(id: payment.id.uuidString, day: payment.date, title: T("row.partlyPaid", payment.amountCents.euro.unbroken), documentID: doc.id))
            }
        }
        let end = isPaid ? doc.lastPaymentDate : today
        guard let due = doc.dueDate else { return }
        let isLate = due.days(to: end) > 0
        if isLate || !isPaid {
            steps.append(Step(id: id + "-due", day: due, title: T("job.step.due"), detail: isPaid ? "" : doc.totals.dueCents.euro.unbroken, documentID: doc.id))
        }
        terms.append(Term(from: sent, to: isLate || !isPaid ? due : end, isOverdue: false, isPaid: isPaid))
        if isLate { terms.append(Term(from: due, to: end, isOverdue: true)) }
        if isPaid, !doc.payments.isEmpty {
            steps.append(Step(id: id + "-paid", day: end, title: Self.paidTitle(doc), detail: Self.after(sent.days(to: end)), documentID: doc.id))
        }
    }

    private static func sentTitle(_ doc: BillingDocument, offer: BillingDocument) -> String {
        switch doc.kind {
        case .partialInvoice:
            let total = offer.totals.grossCents
            guard total > 0 else { return T("job.step.invoiceSent") }
            return T("job.step.partialSent", Money.roundDiv(doc.totals.grossCents * 100, total))
        case .finalInvoice: return T("job.step.finalSent")
        case .offer, .invoice: return T("job.step.invoiceSent")
        }
    }

    private static func paidTitle(_ doc: BillingDocument) -> String {
        switch doc.kind {
        case .partialInvoice: T("job.step.partialPaid")
        case .finalInvoice: T("job.step.finalPaid")
        case .offer, .invoice: T("job.step.invoicePaid")
        }
    }

    private static func after(_ days: Int) -> String {
        if days <= 0 { return T("job.after.same") }
        return days == 1 ? T("job.after.one") : T("job.after.days", days)
    }

    /// Was jetzt fehlt.
    private static func todayStep(_ offer: BillingDocument, line: JobTimeline, draft: BillingDocument?, today: Date, hasPartials: Bool) -> Step? {
        var step = Step(id: "today", day: today, title: "", isToday: true)
        if line.overdueCents > 0 {
            let days = line.events.compactMap { event -> Int? in
                if case .overdue(let days) = event.state { return days } else { return nil }
            }.max() ?? 1
            step.title = days == 1 ? T("start.overdueOne") : T("start.overdueDays", days)
            step.detail = line.overdueCents.euro.unbroken
            step.isAlert = true
            step.documentID = line.overdueInvoiceID
        } else if let draft {
            step.title = draft.kind.title
            step.detail = T("row.draft") + " · " + draft.claimCents.euro.unbroken
            step.documentID = draft.id
        } else {
            switch line.headline {
            case .unbilled(let cents, _, _):
                step.title = hasPartials ? T("job.missing.final") : T("job.missing.invoice")
                step.detail = hasPartials ? T("job.rest", cents.euro.unbroken) : cents.euro.unbroken
            case .open(let cents, _):
                step.title = T("job.waitingPayment")
                step.detail = cents.euro.unbroken
            case .allPaid(let cents):
                step.title = T("job.allPaid")
                step.detail = cents.euro.unbroken
            case .order:
                guard offer.decision == nil else { return nil }
                guard offer.sentAt != nil else {
                    step.title = T("row.draft")
                    return step
                }
                step.title = T("offers.group.waiting")
                if let end = offer.dueDate { step.detail = OfferValidity(offer: offer, end: end, today: today).text }
            }
        }
        return step
    }
}

/// Wie lange ein Angebot noch gilt, auf 30 Teilstriche umgerechnet.
struct OfferValidity: Equatable {
    static let ticks = 30
    /// Tage bis zum letzten gültigen Tag; negativ = abgelaufen.
    let daysLeft: Int
    /// So viele Striche (von rechts) stehen für die übrige Zeit.
    let ticksLeft: Int

    init(offer: BillingDocument, end: Date, today: Date) {
        daysLeft = today.days(to: end)
        let total = max(1, offer.issueDate.days(to: end))
        let left = daysLeft < 0 ? 0 : (total == Self.ticks ? daysLeft : Money.roundDiv(daysLeft * Self.ticks, total))
        ticksLeft = min(Self.ticks, daysLeft > 0 ? max(1, left) : left)
    }

    var isExpired: Bool { daysLeft < 0 }
    /// Läuft in den nächsten sieben Tagen ab.
    var isSoon: Bool { (0...7).contains(daysLeft) }

    /// Wie `text`, mit dem letzten gültigen Tag.
    func text(until day: String) -> String {
        if daysLeft <= 0 { return text }
        return daysLeft == 1 ? T("offer.until.one", day) : T("offer.until.days", daysLeft, day)
    }

    var text: String {
        if isExpired { return T("offer.state.expired") }
        if daysLeft == 0 { return T("offer.valid.today") }
        return daysLeft == 1 ? T("offer.valid.one") : T("offer.valid.days", daysLeft)
    }
}
