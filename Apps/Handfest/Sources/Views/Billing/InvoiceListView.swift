import SwiftUI
import PhotoCore

/// Startseite „Rechnungen“: oben groß, wie viel Geld aussteht, darunter dasselbe auf der Tagesskala. Die Zahl, die Säulen
/// und die Zeilen unter „Überfällig“ und „Offen“ sind immer dieselben Rechnungen. Entwürfe stehen für sich unter „Noch
/// nicht gesendet“ und zählen nicht mit.
struct InvoiceListView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    let onNew: () -> Void
    @State private var search = ""
    @State private var isSearching = false
    @State private var remindID: UUID?
    /// Zeile, die nach dem Tipp auf ihre Säule kurz hervorgehoben ist.
    @State private var highlighted: UUID?
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Wie viele bezahlte Rechnungen unter „Zuletzt bezahlt“ stehen (ältere über die Suche).
    private let recentPaidLimit = 5

    var body: some View {
        @Bindable var navigator = navigator
        NavigationStack(path: $navigator.invoicePath) {
            ScrollViewReader { scroller in
                ScrollView { page(scroller) }
            }
            .scrollDismissesKeyboard(.immediately)
            .coversStatusBar()
            .background(Palette.canvas.ignoresSafeArea())
            .navigationTitle(T("tab.invoices"))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: DocRoute.self) { DocDestination(route: $0) }
            .remindSheet($remindID)
        }
    }

    private func page(_ scroller: ScrollViewProxy) -> some View {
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
                if search.isEmpty { summary { show($0, scroller) } }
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
        ForEach(InvoiceGroup.allCases) { group in section(group, docs: docs(in: group)) }
    }

    private func docs(in group: InvoiceGroup) -> [BillingDocument] {
        let all = store.invoices(in: group)
        guard !search.isEmpty else { return group == .paid ? Array(all.prefix(recentPaidLimit)) : all }
        return all.filter { doc in
            doc.customer.name.localizedCaseInsensitiveContains(search) || doc.number.localizedCaseInsensitiveContains(search)
        }
    }

    // MARK: Kopf: was aussteht, als Zahl und auf der Tagesskala

    private func summary(onSelect: @escaping ([UUID]) -> Void) -> some View {
        let entries = store.outstandingEntries
        let total = entries.reduce(0) { $0 + $1.cents }
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                BigAmount(text: total.euro)
                Text(total > 0 ? T("start.outstanding") : T("start.allPaid"))
                    .font(.app(.subheadline))
                    .foregroundStyle(Palette.muted)
            }
            .padding(.horizontal, 20)
            .accessibilityElement(children: .combine)
            DayScale(entries: entries, received: BillingStore.receivedEntries(store.invoices), today: store.today, onSelect: onSelect)
                .padding(.top, 16)
        }
        .padding(.top, 6)
    }

    private func show(_ ids: [UUID], _ scroller: ScrollViewProxy) {
        guard let id = ids.first else { return }
        // Ältere Zahlungen stehen nicht mehr unter „Zuletzt bezahlt“: dann gleich die Rechnung öffnen.
        guard InvoiceGroup.allCases.contains(where: { docs(in: $0).contains { $0.id == id } }) else {
            navigator.invoicePath.append(DocRoute(id: id))
            return
        }
        withAnimation(reduceMotion ? nil : .snappy(duration: 0.3)) { scroller.scrollTo(id, anchor: .center) }
        highlighted = id
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(0.6))
            if highlighted == id { withAnimation(.easeOut(duration: 0.2)) { highlighted = nil } }
        }
    }

    // MARK: Gruppen

    @ViewBuilder
    private func section(_ group: InvoiceGroup, docs: [BillingDocument]) -> some View {
        if !docs.isEmpty {
            title(of: group)
            ForEach(docs) { doc in
                row(doc, in: group, isLast: doc.id == docs.last?.id)
                    .background {
                        Palette.soft.opacity(highlighted == doc.id ? 1 : 0).padding(.horizontal, -20)
                    }
                    .id(doc.id)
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

    /// Noch nichts geschrieben: die Skala zeigt, wann das erste Geld käme, dann ein Satz und ein Knopf.
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 0) {
            DayScale(entries: [], today: store.today, ghostDay: store.company.paymentDays)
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
        .padding(.top, typeSize.isAccessibilitySize ? 16 : 56)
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
