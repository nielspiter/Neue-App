import SwiftUI
import PhotoCore

/// „Auftrag im Verlauf“: die Arbeit als Titel, groß was der Kunde noch zahlen muss oder was noch abzurechnen ist, darunter
/// der ganze Auftrag auf der senkrechten Skala. Unten ein Hauptknopf, wenn etwas zu tun ist.
struct JobTimelineView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    let offerID: UUID
    @State private var remindID: UUID?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if let offer = store.document(offerID), let line = store.timeline(forOffer: offerID) {
            content(offer, line)
        } else {
            ContentUnavailableView(T("send.missing"), systemImage: "doc.questionmark")
        }
    }

    private func content(_ offer: BillingDocument, _ line: JobTimeline) -> some View {
        let step = store.nextStep(forOffer: offer.id)
        return FooterPage(showsFooter: step != nil) {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top, spacing: WorkTile.gap) {
                    header(offer)
                    Spacer(minLength: 0)
                    // Foto oder gemessene Wand; eine bloße Menge sagt neben dem Titel nichts Neues.
                    switch store.workPicture(for: offer.id) {
                    case .photo, .sketch:
                        if !typeSize.isAccessibilitySize { WorkTile(picture: store.workPicture(for: offer.id), size: 72) }
                    case .amount, .none: EmptyView()
                    }
                }
                JobHeadline(line: line).padding(.top, 16)
                JobScale(steps: steps(offer, line)) { id in
                    if let doc = store.document(id) { navigator.open(doc) }
                }
                .padding(.top, 34)
            }
            .padding(.horizontal, 20)
        } footer: {
            if let step {
                Button(step.title) { take(step) }.buttonStyle(InkPillStyle())
            }
        }
        .subpage("")
        .sendSheet($remindID)
    }

    private func steps(_ offer: BillingDocument, _ line: JobTimeline) -> JobSteps {
        let invoices = store.invoices.filter { $0.convertedFrom == offer.id && $0.cancelsNumber == nil }
        return JobSteps(offer: offer, invoices: invoices, line: line, today: store.today)
    }

    private func header(_ offer: BillingDocument) -> some View {
        let name = offer.customer.name.isEmpty ? T("doc.noCustomer") : offer.customer.name
        let detail = [name, offer.customer.street].filter { !$0.isEmpty }.joined(separator: ", ")
        return VStack(alignment: .leading, spacing: 2) {
            Text(offer.workTitle.isEmpty ? offer.number : offer.workTitle)
                .font(.appSize(30, .semibold, relativeTo: .title))
                .foregroundStyle(Palette.ink)
            Text(detail)
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func take(_ step: NextStep) {
        switch step {
        case .remind(let id): remindID = id
        case .write(let id, _), .openDraft(let id):
            if let invoice = store.convertToInvoice(id) { navigator.open(invoice) }
        }
    }
}

/// Die eine große Zahl des Auftrags mit ihrer Erklärung. „Alles bezahlt“ steht hier nur, wenn auch nichts mehr zu
/// berechnen ist (`JobTimeline.headline`).
private struct JobHeadline: View {
    let line: JobTimeline

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            BigAmount(text: amount.euro)
            Text(word).font(.app(.subheadline)).foregroundStyle(Palette.ink)
            if !detail.isEmpty {
                Text(detail).font(.app(.subheadline)).foregroundStyle(Palette.muted)
            }
            if line.overdueCents > 0 {
                Text(T("start.overdueSum", line.overdueCents.euro.unbroken)).font(.app(.subheadline)).foregroundStyle(Palette.alert)
            }
        }
        .monospacedDigit()
        .accessibilityElement(children: .combine)
    }

    private var amount: Int {
        switch line.headline {
        case .order(let cents), .open(let cents, _), .unbilled(let cents, _, _), .allPaid(let cents): cents
        }
    }

    private var word: String {
        switch line.headline {
        case .order: T("sum.offerTotal")
        case .open(_, let total): T("job.openOf", total.euro.unbroken)
        case .unbilled: T("job.toBill")
        case .allPaid: T("job.allPaid")
        }
    }

    private var detail: String {
        switch line.headline {
        case .unbilled(_, let paid, let total):
            paid > 0 ? T("job.paidOf", paid.euro.unbroken, total.euro.unbroken) : ""
        case .open:
            line.unbilledCents > 0 ? T("job.toBill") + ": " + line.unbilledCents.euro.unbroken : ""
        case .order, .allPaid: ""
        }
    }
}

/// Der Auftrag auf der senkrechten Skala: ein Strich je Tag, Limette für die Zeit bis zur bezahlten Rechnung,
/// Grau für eine laufende Frist, Rot danach.
/// Lange Pausen sind gestaucht und mit ihrer Dauer beschriftet.
private struct JobScale: View {
    let steps: JobSteps
    let onOpen: (UUID) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private static let dayHeight: CGFloat = 12
    private static let longestGap = 21

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(steps.steps.enumerated()), id: \.element.id) { index, step in
                row(step, next: index + 1 < steps.steps.count ? steps.steps[index + 1] : nil)
            }
        }
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Linke Kante der Skala und des Textes.
    private var scaleX: CGFloat { isLarge ? 0 : 63 }
    private var textX: CGFloat { isLarge ? 36 : 104 }

    private func row(_ step: JobSteps.Step, next: JobSteps.Step?) -> some View {
        let days = next.map { step.day.days(to: $0.day) } ?? 0
        let isLong = days > Self.longestGap
        let height: CGFloat = next == nil ? 0 : (isLong ? 132 : max(58, CGFloat(days) * Self.dayHeight))
        let term = next.flatMap { steps.term(from: step.day, to: $0.day) }
        return VStack(alignment: .leading, spacing: 0) {
            if isLarge { date(step).padding(.bottom, 4) }
            Text(step.title)
                .font(.app(.body, .medium))
                .foregroundStyle(step.isAlert ? Palette.alert : Palette.ink)
            if !step.detail.isEmpty {
                Text(isLarge ? step.detail.stackedParts : step.detail).font(.app(.subheadline)).monospacedDigit().foregroundStyle(Palette.muted)
            }
            if isLong {
                Text(verbatim: "⋯ " + T("job.weeks", days / 7))
                    .font(.app(.subheadline))
                    .foregroundStyle(Palette.muted)
                    .padding(.top, 16)
            }
        }
        .padding(.leading, textX)
        .padding(.bottom, next == nil ? 0 : 14)
        .frame(maxWidth: .infinity, minHeight: height, alignment: .topLeading)
        .background(alignment: .topLeading) {
            GeometryReader { proxy in
                JobScaleSegment(start: step.day, days: days, isLong: isLong, term: term, isAlert: step.isAlert,
                                markY: isLarge ? 24 : 11, hasNext: next != nil)
                    .frame(width: 22, height: proxy.size.height + 40)
                    .offset(x: scaleX)
            }
        }
        .overlay(alignment: .topLeading) {
            if !isLarge { date(step).frame(width: 54, height: 24, alignment: .trailing).offset(y: -1) }
        }
        .contentShape(Rectangle())
        .onTapGesture { if let id = step.documentID { onOpen(id) } }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(step.documentID == nil ? [] : .isButton)
    }

    @ViewBuilder
    private func date(_ step: JobSteps.Step) -> some View {
        if step.isToday {
            Text(T("scale.today"))
                .font(.appSize(14, .semibold, relativeTo: .subheadline))
                .foregroundStyle(Palette.onButton)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, isLarge ? 16 : 6)
                .frame(minWidth: 54, minHeight: 24)
                .background(Palette.button, in: Capsule())
        } else {
            Text(ScalePen.shortDate(step.day)).font(.app(.subheadline)).monospacedDigit().foregroundStyle(Palette.muted).lineLimit(1)
        }
    }
}

/// Ein Stück der senkrechten Skala vom Strich eines Schritts bis zum nächsten.
private struct JobScaleSegment: View {
    let start: Date
    let days: Int
    let isLong: Bool
    let term: JobSteps.Term?
    let isAlert: Bool
    let markY: CGFloat
    let hasNext: Bool

    var body: some View {
        Canvas { context, size in
            // Die Zeile ist 40 niedriger als die Fläche; der nächste Strich liegt um `markY` in der nächsten Zeile.
            let end = size.height - 40 + markY
            if hasNext {
                if let term {
                    let strip = CGRect(x: 5, y: markY, width: 12, height: end - markY)
                    context.fill(Path(strip), with: .color(term.isOverdue ? Palette.alert : (term.isPaid ? Palette.lime : Palette.term)))
                }
                drawDays(context, end: end)
            }
            context.fill(Path(CGRect(x: 0, y: markY - 1, width: 22, height: 2)), with: .color(isAlert ? Palette.alert : Palette.ink))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func drawDays(_ context: GraphicsContext, end: CGFloat) {
        guard days > 1 else { return }
        let color: Color
        if let term {
            color = term.isOverdue ? Palette.canvas : (term.isPaid ? Palette.tickOnLime : Palette.tickOnTerm)
        } else {
            color = Palette.tick
        }
        for day in 1..<days {
            let y: CGFloat
            if isLong {
                // Gestaucht: nur die ersten und letzten drei Tage, dazwischen die Lücke.
                if day <= 3 { y = markY + CGFloat(day) * 12 } else if day >= days - 3 { y = end - CGFloat(days - day) * 12 } else { continue }
            } else {
                y = markY + (end - markY) * CGFloat(day) / CGFloat(days)
            }
            let date = Calendar.current.date(byAdding: .day, value: day, to: start) ?? start
            let isMonday = Calendar.current.component(.weekday, from: date) == 2
            let width: CGFloat = isMonday ? 18 : 12
            context.fill(Path(CGRect(x: 11 - width / 2, y: y - 0.5, width: width, height: 1)), with: .color(color))
        }
    }
}

/// Aufträge eines Kunden (Angebote mit ihren Rechnungen) als Liste ohne Karten; Tippen öffnet den Verlauf.
struct CustomerJobsSection: View {
    @Environment(BillingStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    let customer: Customer

    var body: some View {
        let offers = store.documents(for: customer).filter { $0.kind == .offer }.sorted { $0.issueDate > $1.issueDate }
        if !offers.isEmpty {
            GroupTitle(title: T("job.list"))
            ForEach(offers) { offer in
                NavigationLink(value: CustomerRoute.job(offer.id)) {
                    row(offer, isLast: offer.id == offers.last?.id)
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Betrag und Wort kommen aus derselben Quelle wie im Auftrag selbst.
    private func row(_ offer: BillingDocument, isLast: Bool) -> some View {
        let line = store.timeline(forOffer: offer.id)
        let isOverdue = (line?.overdueCents ?? 0) > 0
        var cents = offer.totals.grossCents
        var word = ""
        switch line?.headline {
        case .open(let open, _):
            cents = open
            word = isOverdue ? T("start.overdue") : T("customers.open")
        case .unbilled(let rest, _, _):
            cents = rest
            word = T("job.toBill")
        case .allPaid: word = T("job.allPaid")
        case .order, nil: break
        }
        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: WorkTile.gap) {
                if !typeSize.isAccessibilitySize { WorkTile(picture: store.workPicture(for: offer.id), size: 64).padding(.vertical, 12) }
                // Die Nummer steht unten bei den Dokumenten.
                LedgerRow(title: offer.workTitle.isEmpty ? offer.number : offer.workTitle,
                          amount: cents.euro, amountColor: isOverdue ? Palette.alert : Palette.ink, showsDivider: false) {
                    if !word.isEmpty {
                        Text(word).font(.app(.subheadline)).foregroundStyle(isOverdue ? Palette.alert : Palette.muted)
                    }
                }
            }
            if let line, let share = JobShare(line) {
                JobShareBar(share: share)
                if line.paidCents > 0, line.unbilledCents > 0 || line.openCents > 0 {
                    Text(T("job.paidOf", line.paidCents.euro.unbroken, max(line.offerCents, line.paidCents + line.openCents).euro.unbroken))
                        .font(.app(.subheadline))
                        .monospacedDigit()
                        .foregroundStyle(Palette.muted)
                        .padding(.top, 4)
                }
                Color.clear.frame(height: 14)
            }
            if !isLast { Hairline() }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
