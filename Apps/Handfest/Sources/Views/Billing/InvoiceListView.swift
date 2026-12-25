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
    @State private var remindID: UUID?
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
            .remindSheet($remindID)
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
                TapeCaption(text: total > 0 ? T("start.outstanding") : T("start.allPaid"), showsLegend: entries.count > 1)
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
        .padding(.top, 6)
    }

    /// Tippen öffnet die Rechnung. Überfällige haben „Erinnern“ direkt darunter; nur der Knopf der ältesten ist schwarz.
    private func tapeRow(_ doc: BillingDocument, isOldest: Bool) -> some View {
        let group = store.invoiceGroup(of: doc)
        let isLarge = typeSize.isAccessibilitySize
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
                Group {
                    if isOldest {
                        remindButton(doc, isLarge: isLarge).buttonStyle(SolidPillStyle())
                    } else {
                        remindButton(doc, isLarge: isLarge).buttonStyle(OutlinePillStyle())
                    }
                }
                .accessibilityHint(name(doc))
            }
        }
    }

    private func remindButton(_ doc: BillingDocument, isLarge: Bool) -> some View {
        Button { remindID = doc.id } label: {
            Text(T("invoices.remind")).frame(maxWidth: isLarge ? .infinity : nil)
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

    /// Tippen öffnet die Rechnung, der Knopf „Erinnern“ öffnet Senden mit Erinnerung (kein Knopf im Knopf).
    private func overdueRow(_ doc: BillingDocument, isLast: Bool) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let amount = doc.totals.dueCents.euro.unbroken
        let days = overdueText(doc)
        return LedgerRow(title: name(doc), subtitle: isLarge ? days : amount + " · " + days, subtitleColor: Palette.alert,
                         amount: isLarge ? amount : "", amountColor: Palette.alert, showsDivider: !isLast) {
            Button(T("invoices.remind")) { remindID = doc.id }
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

    /// Noch nichts geschrieben: das Maßband zeigt, wann das erste Geld käme, dann ein Satz und ein Knopf.
    private var emptyState: some View {
        let days = store.company.paymentDays
        let due = Calendar.current.date(byAdding: .day, value: days, to: store.today)
        let first = TapeModel.Entry(id: Self.firstID, due: due, cents: 1, isPlanned: true)
        return VStack(alignment: .leading, spacing: 0) {
            TapeList(model: TapeModel([first], today: store.today, pace: 8, longest: 30), today: store.today) { _ in
                TapeText(title: T("start.firstInvoice"), details: [TapeText.Detail(text: TapeModel.dueText(days))])
                    .accessibilityElement(children: .combine)
            }
            VStack(alignment: .leading, spacing: 8) {
                Text(T("invoices.empty.title"))
                    .font(.app(.title2, .semibold))
                    .foregroundStyle(Palette.ink)
                Text(T("invoices.empty.message").keepsHyphen)
                    .font(.app(.body))
                    .foregroundStyle(Palette.muted)
                Button(T("invoices.empty.action"), action: onNew)
                    .buttonStyle(InkPillStyle())
                    .padding(.top, 16)
            }
            .padding(.horizontal, 20)
            .padding(.top, 28)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, typeSize.isAccessibilitySize ? 16 : 40)
    }
}

/// Öffnet „Senden“ mit der Erinnerung als Blatt über der Liste.
private struct RemindSheet: ViewModifier {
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
    func remindSheet(_ id: Binding<UUID?>) -> some View { modifier(RemindSheet(id: id)) }
}
