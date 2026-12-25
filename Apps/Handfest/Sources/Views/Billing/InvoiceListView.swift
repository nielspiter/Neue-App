import SwiftUI
import PhotoCore

/// Startseite „Rechnungen“: oben groß, wie viel Geld aussteht, darunter das Maßband mit genau diesen Rechnungen an ihrem
/// Fälligkeitstag: über „Heute“ der rote Rückstand, darunter, was noch kommt. Entwürfe stehen gestrichelt dabei und zählen
/// nicht mit. Danach zuletzt Bezahltes und Storniertes. Beim Suchen eine flache Liste nach Gruppen.
struct InvoiceListView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    let onNew: () -> Void
    @State private var search = ""
    @State private var isSearching = false
    /// Liegt als Blatt „Senden“ über der Liste: eine Erinnerung oder ein Entwurf.
    @State private var sendID: UUID?
    /// Gefragt wird, bevor eine Zahlung eingetragen wird.
    @State private var askPaid: PaidQuestion?
    @State private var payingID: UUID?
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Feste Kennung des Beispiels im Leer-Zustand.
    private static let firstID = UUID()

    /// Wie viele bezahlte Rechnungen unter „Zuletzt bezahlt“ stehen (ältere über die Suche).
    private let recentPaidLimit = 5

    var body: some View {
        @Bindable var navigator = navigator
        NavigationStack(path: $navigator.invoicePath) {
            ScrollView { page }
            .scrollDismissesKeyboard(.immediately)
            .coversStatusBar()
            .background(Palette.canvas.ignoresSafeArea())
            .navigationTitle(T("tab.invoices"))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: DocRoute.self) { DocDestination(route: $0) }
            .sendSheet($sendID)
            .paidQuestion($askPaid, today: { doc in
                store.markPaid(doc.id)
                navigator.celebrate(doc.id, in: store)
            }, other: { payingID = $0.id })
            .modifier(PartPaymentSheet(id: $payingID))
        }
    }

    private var page: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                PageHeader(title: T("tab.invoices")) {
                    if !store.invoices.isEmpty { SearchToggle(isSearching: $isSearching, text: $search) }
                }
                .padding(.top, 8)
                if isSearching, !store.invoices.isEmpty { SearchBox(prompt: T("invoices.search"), text: $search).padding(.top, 8) }
            }
            .padding(.horizontal, 20)
            if store.invoices.isEmpty {
                emptyState
            } else {
                if search.isEmpty { summary }
                VStack(alignment: .leading, spacing: 0) { list }.padding(.horizontal, 20)
            }
        }
        .padding(.bottom, 32)
    }

    @ViewBuilder
    private var list: some View {
        if !InvoiceGroup.allCases.contains(where: { !docs(in: $0).isEmpty }) {
            Text(T("invoices.none"))
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
                .padding(.top, 24)
        }
        // Ohne Suche stehen offene Rechnungen und Entwürfe schon am Maßband.
        let groups = search.isEmpty ? [InvoiceGroup.paid, .cancelled] : InvoiceGroup.allCases
        ForEach(groups) { group in section(group, docs: docs(in: group)) }
    }

    private func docs(in group: InvoiceGroup) -> [BillingDocument] {
        let all = store.invoices(in: group)
        guard !search.isEmpty else { return group == .paid ? Array(all.prefix(recentPaidLimit)) : all }
        return all.filter { doc in
            doc.customer.name.localizedCaseInsensitiveContains(search) || doc.number.localizedCaseInsensitiveContains(search)
        }
    }

    // MARK: Kopf: was aussteht, als Zahl und am Maßband

    private var summary: some View {
        let entries = store.outstandingEntries + store.plannedEntries
        let model = TapeModel(entries, today: store.today)
        let total = model.totalCents
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                BigAmount(text: total.euro)
                TapeCaption(text: total > 0 ? T("start.outstanding") : T("start.allPaid"))
            }
            .padding(.horizontal, 20)
            .accessibilityElement(children: .combine)
            if !entries.isEmpty {
                TapeList(model: model, today: store.today) { entry in
                    if let doc = store.document(entry.id) { tapeRow(doc, isOldest: doc.id == model.oldestLate) }
                }
                .padding(.top, 20)
            }
        }
        .padding(.top, 10)
    }

    /// Tippen öffnet die Rechnung. Überfällige haben „Kunden erinnern“ und „Zahlung erfassen“ direkt darunter: bei der ältesten
    /// schwarz und mit Rand, bei den übrigen leiser (Rand und nur Text).
    private func tapeRow(_ doc: BillingDocument, isOldest: Bool) -> some View {
        let group = store.invoiceGroup(of: doc)
        return VStack(alignment: .leading, spacing: 10) {
            NavigationLink(value: DocRoute(id: doc.id)) {
                TapeText(title: name(doc), amount: (group == .drafts ? doc.claimCents : doc.totals.dueCents).euro,
                         details: tapeDetails(doc, in: group), isMuted: group == .drafts)
                    .contentShape(Rectangle())
                    .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
            .contextMenu { paidAction(doc) }
            if group == .overdue {
                overdueButtons(doc, isOldest: isOldest).accessibilityHint(name(doc))
            } else if group == .drafts {
                pill(T("send.title"), look: .outline, inset: 18) { sendID = doc.id }.accessibilityHint(name(doc))
            }
        }
    }

    @ViewBuilder
    private func overdueButtons(_ doc: BillingDocument, isOldest: Bool) -> some View {
        let canPay = store.rights(for: doc).pay
        if typeSize.isAccessibilitySize {
            // Kurz und in einer Zeile, damit „Heute“ noch auf die erste Seite passt.
            HStack(spacing: 10) {
                pill(T("invoices.remind.short"), look: isOldest ? .solid : .outline) { sendID = doc.id }
                if canPay {
                    PaidCircle { askPaid = PaidQuestion(doc: doc, name: name(doc)) }
                }
            }
        } else {
            let remind = pill(T("invoices.remind"), look: isOldest ? .solid : .outline) { sendID = doc.id }
            if canPay {
                let pay = pill(T("pay.add"), look: isOldest ? .outline : .quiet) { askPaid = PaidQuestion(doc: doc, name: name(doc)) }
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) { remind; pay }
                    VStack(alignment: .leading, spacing: 8) { remind; pay }
                }
            } else {
                remind
            }
        }
    }

    private enum PillLook { case solid, outline, quiet }

    /// Kapsel in einer Zeile; bei sehr großer Schrift über die ganze Breite.
    @ViewBuilder
    private func pill(_ title: String, look: PillLook, inset: CGFloat = 12, action: @escaping () -> Void) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let button = Button(action: action) {
            Text(title)
                .lineLimit(1)
                .minimumScaleFactor(isLarge ? 0.5 : 1)
                .frame(maxWidth: isLarge ? .infinity : nil)
        }
        switch look {
        case .solid: button.buttonStyle(SolidPillStyle(inset: inset))
        case .outline: button.buttonStyle(OutlinePillStyle(inset: inset))
        case .quiet: button.buttonStyle(OutlinePillStyle(inset: inset, showsBorder: false))
        }
    }

    private func tapeDetails(_ doc: BillingDocument, in group: InvoiceGroup) -> [TapeText.Detail] {
        if group == .drafts { return [TapeText.Detail(text: T("tape.planned"))] }
        var details: [TapeText.Detail] = []
        if let due = doc.dueDate {
            details.append(TapeText.Detail(text: TapeModel.dueText(store.today.days(to: due)), tone: group == .overdue ? .alert : .quiet))
        }
        if doc.paidCents > 0 { details.append(TapeText.Detail(text: T("row.partlyPaid", doc.paidCents.euro.unbroken))) }
        return details
    }

    // MARK: Gruppen

    @ViewBuilder
    private func section(_ group: InvoiceGroup, docs: [BillingDocument]) -> some View {
        if !docs.isEmpty {
            title(of: group)
            ForEach(docs) { doc in
                row(doc, in: group, isLast: doc.id == docs.last?.id)
            }
        }
    }

    @ViewBuilder
    private func title(of group: InvoiceGroup) -> some View {
        switch group {
        case .overdue: GroupTitle(title: T("filter.overdue"), alert: true)
        case .open: GroupTitle(title: T("filter.open"))
        case .drafts: GroupTitle(title: T("invoices.group.drafts"), trailing: T("invoices.drafts.note"))
        case .paid: GroupTitle(title: T("start.recentlyPaid"), trailing: search.isEmpty ? monthTrailing : "")
        case .cancelled: GroupTitle(title: T("filter.cancelled"))
        }
    }

    private var monthTrailing: String {
        let month = store.today.formatted(.dateTime.month(.wide).locale(LanguageSettings.shared.locale))
        return month + " " + store.paidThisMonth().euro.unbroken
    }

    @ViewBuilder
    private func row(_ doc: BillingDocument, in group: InvoiceGroup, isLast: Bool) -> some View {
        switch group {
        case .overdue: overdueRow(doc, isLast: isLast)
        case .open: link(doc, subtitle: openText(doc), cents: doc.totals.dueCents, color: Palette.ink, isLast: isLast)
        case .drafts: link(doc, subtitle: doc.number, cents: doc.claimCents, color: Palette.muted, isLast: isLast)
        case .paid:
            link(doc, subtitle: T("start.paidOn", ScalePen.shortDate(doc.lastPaymentDate)),
                 cents: doc.deductions == nil ? doc.totals.grossCents : doc.claimCents, color: Palette.ink, isLast: isLast)
        case .cancelled:
            link(doc, subtitle: cancelledText(doc), cents: doc.cancelsNumber == nil ? doc.claimCents : -doc.claimCents, color: Palette.muted, isLast: isLast)
        }
    }

    private func name(_ doc: BillingDocument) -> String { doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name }

    /// Tippen öffnet die Rechnung, der Knopf „Kunden erinnern“ öffnet Senden mit Erinnerung (kein Knopf im Knopf).
    private func overdueRow(_ doc: BillingDocument, isLast: Bool) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let amount = doc.totals.dueCents.euro.unbroken
        let days = overdueText(doc)
        return LedgerRow(title: name(doc), subtitle: isLarge ? days : amount + " · " + days, subtitleColor: Palette.alert,
                         amount: isLarge ? amount : "", amountColor: Palette.alert, showsDivider: !isLast) {
            Button(T(isLarge ? "invoices.remind.short" : "invoices.remind")) { sendID = doc.id }
                .buttonStyle(OutlinePillStyle())
                .padding(.top, isLarge ? 10 : 0)
                .accessibilityHint(name(doc))
        }
        .onTapGesture { navigator.invoicePath.append(DocRoute(id: doc.id)) }
        .accessibilityAction(named: T("doc.open")) { navigator.invoicePath.append(DocRoute(id: doc.id)) }
        .contextMenu { paidAction(doc) }
    }

    private func link(_ doc: BillingDocument, subtitle: String, cents: Int, color: Color, isLast: Bool) -> some View {
        NavigationLink(value: DocRoute(id: doc.id)) {
            LedgerRow(title: name(doc), subtitle: subtitle, amount: cents.euro, amountColor: color, showsDivider: !isLast)
                .accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
        .contextMenu { paidAction(doc) }
    }

    /// Langer Druck auf eine offene Rechnung: als bezahlt markieren (Abgleich mit 46 Videos, 2 Tipps wie beim Leitbild).
    @ViewBuilder
    private func paidAction(_ doc: BillingDocument) -> some View {
        if store.invoiceGroup(of: doc).countsAsOpen, store.rights(for: doc).pay {
            Button(T("pay.full"), systemImage: "checkmark.circle") {
                store.markPaid(doc.id)
                navigator.celebrate(doc.id, in: store)
            }
        }
    }

    private func overdueText(_ doc: BillingDocument) -> String {
        let days = max(1, (doc.dueDate ?? store.today).days(to: store.today))
        return days == 1 ? T("start.overdueOne") : T("start.overdueDays", days)
    }

    private func cancelledText(_ doc: BillingDocument) -> String {
        if let original = doc.cancelsNumber { return doc.number + " · " + T("row.cancels", original) }
        return doc.number + " · " + T("status.cancelled")
    }

    private func openText(_ doc: BillingDocument) -> String {
        let due = doc.dueDate.map { T("row.dueOn", ScalePen.shortDate($0)) }
        if store.status(of: doc) == .partlyPaid {
            return [T("row.partlyPaid", doc.paidCents.euro.unbroken), due].compactMap { $0 }.joined(separator: " · ")
        }
        return due ?? doc.number
    }

    /// Noch nichts geschrieben: erst, was zu tun ist, darunter das Zahlungsziel als Strecke: So lange dauert es bis zum ersten Geld.
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("invoices.empty.title"))
                    .font(.appSize(38, .light, relativeTo: .largeTitle))
                    .tracking(-0.8)
                    .foregroundStyle(Palette.ink)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .accessibilityAddTraits(.isHeader)
                Text(T("invoices.empty.message"))
                    .font(.app(.body))
                    .foregroundStyle(Palette.muted)
                    .padding(.top, 6)
                Button(T("invoices.empty.action"), action: onNew)
                    .buttonStyle(InkPillStyle())
                    .padding(.top, 28)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
            firstTerm.padding(.top, 64)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 14)
    }

    private var firstTerm: some View {
        let days = store.company.paymentDays
        let due = Calendar.current.date(byAdding: .day, value: days, to: store.today)
        let model = TapeModel([TapeModel.Entry(id: Self.firstID, due: due, cents: 1, isPlanned: true)], today: store.today, longest: 30)
        return TapeList(model: model, today: store.today, row: { _ in
            TapeText(title: days > 1 ? T("paid.due") : TapeModel.dueText(days)).accessibilityElement(children: .combine)
        }, now: {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("start.firstInvoice")).font(.app(.body, .medium)).foregroundStyle(Palette.ink)
                if days > 1 {
                    Text(T("more.grid.days", days))
                        .font(.appSize(46, .light, relativeTo: .title))
                        .tracking(-0.8)
                        .foregroundStyle(Palette.ink)
                        .padding(.top, max(16, (model.stops.first?.minHeight ?? 0) / 2 - 62))
                    Text(T("start.term")).font(.app(.body)).foregroundStyle(Palette.muted)
                }
            }
            .accessibilityElement(children: .combine)
        })
    }
}

/// „Zahlung erfassen“ bei sehr großer Schrift: ein Haken neben „Erinnern“; die Rückfrage danach nennt Kunde und Betrag.
private struct PaidCircle: View {
    let action: () -> Void
    @ScaledMetric(relativeTo: .subheadline) private var scaled: CGFloat = 22

    var body: some View {
        let size = max(44, scaled)
        Button(action: action) {
            Image(systemName: "checkmark")
                .font(.system(size: size * 0.42, weight: .semibold))
                .foregroundStyle(Palette.ink)
                .frame(width: size, height: size)
                .overlay(Circle().strokeBorder(Palette.tick, lineWidth: 2))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("pay.add"))
    }
}

/// „Lenz Immobilien: 1.348,87 € bezahlt?“
struct PaidQuestion: Identifiable, Equatable {
    let id: UUID
    let title: String

    init(doc: BillingDocument, name: String) {
        id = doc.id
        title = T("pay.confirm", name, doc.totals.dueCents.euro.unbroken)
    }
}

/// Fragt kurz nach, weil der Knopf dicht neben „Kunden erinnern“ liegt; danach gibt es noch „Rückgängig“.
private struct PaidQuestionDialog: ViewModifier {
    @Binding var question: PaidQuestion?
    let today: (PaidQuestion) -> Void
    let other: (PaidQuestion) -> Void

    func body(content: Content) -> some View {
        content.confirmationDialog(question?.title ?? "", isPresented: Binding(get: { question != nil }, set: { if !$0 { question = nil } }),
                                   titleVisibility: .visible, presenting: question) { asked in
            Button(T("pay.confirm.today")) { today(asked) }
            Button(T("pay.confirm.other")) { other(asked) }
            Button(T("common.cancel"), role: .cancel) {}
        }
    }
}

/// Anderer Betrag oder Tag: das Blatt „Zahlung erfassen“. Ist damit alles bezahlt, folgt „… hat bezahlt.“, sobald es zu ist.
private struct PartPaymentSheet: ViewModifier {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    @Binding var id: UUID?
    @State private var savedID: UUID?

    private struct Target: Identifiable { let id: UUID }

    func body(content: Content) -> some View {
        content.sheet(item: Binding(get: { id.map { Target(id: $0) } }, set: { id = $0?.id }), onDismiss: {
            guard let savedID else { return }
            self.savedID = nil
            navigator.celebrate(savedID, in: store)
        }) { target in
            PaymentSheet(dueCents: store.document(target.id)?.totals.dueCents ?? 0) { payment in
                store.addPayment(payment, to: target.id)
                savedID = target.id
            }
        }
    }
}

/// Öffnet „Senden“ als Blatt über der Liste: Erinnerung oder Entwurf.
private struct SendSheet: ViewModifier {
    @Binding var id: UUID?

    private struct Target: Identifiable { let id: UUID }

    func body(content: Content) -> some View {
        content.sheet(item: Binding(get: { id.map { Target(id: $0) } }, set: { id = $0?.id })) { target in
            NavigationStack {
                SendView(documentID: target.id, isSheet: true)
            }
        }
    }
}

extension View {
    func sendSheet(_ id: Binding<UUID?>) -> some View { modifier(SendSheet(id: id)) }

    fileprivate func paidQuestion(_ question: Binding<PaidQuestion?>, today: @escaping (PaidQuestion) -> Void,
                                  other: @escaping (PaidQuestion) -> Void) -> some View {
        modifier(PaidQuestionDialog(question: question, today: today, other: other))
    }
}
