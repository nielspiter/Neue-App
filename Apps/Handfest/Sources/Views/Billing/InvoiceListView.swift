import SwiftUI
import PhotoCore

/// Startseite „Rechnungen“ (Prüfbericht D3): große leichte Summe „Noch offen“, darunter EIN Zollstock – im Ziel Schwarz,
/// überfällig Rot, Teilstriche in festen Beträgen; Tipp auf Rot springt zu den Überfälligen. Darunter Gruppen
/// Überfällig / Offen / Zuletzt bezahlt / Storniert als Listen ohne Karten.
struct InvoiceListView: View {
    enum Filter: String, CaseIterable, Identifiable {
        case all, open, overdue, paid, cancelled
        var id: String { rawValue }
        var title: String { T("filter.\(rawValue)") }

        func matches(_ status: DocumentStatus) -> Bool {
            switch self {
            case .all: true
            case .open: [.draft, .sent, .partlyPaid].contains(status)
            case .overdue: status == .overdue
            case .paid: status == .paid
            case .cancelled: status == .cancelled
            }
        }
    }

    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    let onNew: () -> Void
    @State private var search = ""
    @State private var remindID: UUID?

    /// Wie viele bezahlte Rechnungen unter „Zuletzt bezahlt“ stehen (ältere über die Suche).
    private let recentPaidLimit = 5

    var body: some View {
        @Bindable var navigator = navigator
        NavigationStack(path: $navigator.invoicePath) {
            ScrollViewReader { scroller in ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageHeader(title: T("tab.invoices")).padding(.top, 8)
                    if store.invoices.isEmpty {
                        emptyState
                    } else {
                        SearchBox(prompt: T("invoices.search"), text: $search).padding(.top, 8)
                        if search.isEmpty { summary { withAnimation { scroller.scrollTo(Filter.overdue.rawValue, anchor: .top) } } }
                        if visible.isEmpty {
                            Text(T("invoices.none"))
                                .font(.app(.subheadline))
                                .foregroundStyle(Palette.muted)
                                .padding(.top, 24)
                        }
                        ForEach(groups) { group in
                            section(group)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            } }
            .scrollDismissesKeyboard(.immediately)
            .coversStatusBar()
            .background(Palette.canvas.ignoresSafeArea())
            .navigationTitle(T("tab.invoices"))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: DocRoute.self) { route in
                DocumentEditorView(documentID: route.id)
            }
            .sheet(item: Binding(get: { remindID.map { RemindTarget(id: $0) } }, set: { remindID = $0?.id })) { target in
                NavigationStack {
                    SendView(documentID: target.id)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button(T("common.close")) { remindID = nil }
                            }
                        }
                }
            }
        }
    }

    private struct RemindTarget: Identifiable { let id: UUID }

    private var visible: [BillingDocument] {
        store.invoices.filter { doc in
            search.isEmpty
                || doc.customer.name.localizedCaseInsensitiveContains(search)
                || doc.number.localizedCaseInsensitiveContains(search)
        }
    }

    struct StatusGroup: Identifiable {
        let filter: Filter
        var docs: [BillingDocument]
        var id: String { filter.rawValue }
        /// Noch offener Betrag; Entwürfe zählen nicht (noch nicht verschickt).
        var dueCents: Int {
            docs.filter { DocumentStatus.of($0) != .draft }.reduce(0) { $0 + $1.totals.dueCents }
        }
    }

    private var groups: [StatusGroup] {
        [Filter.overdue, .open, .paid, .cancelled].compactMap { filter in
            var docs = visible.filter { filter.matches(store.status(of: $0)) }
            switch filter {
            case .overdue: docs.sort { ($0.dueDate ?? .distantPast) < ($1.dueDate ?? .distantPast) }
            case .open: docs.sort { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
            case .cancelled: break  // schon neueste zuerst; Original und Stornorechnung stehen beieinander
            default:
                docs.sort { lastPayment($0) > lastPayment($1) }
                if search.isEmpty { docs = Array(docs.prefix(recentPaidLimit)) }
            }
            return docs.isEmpty ? nil : StatusGroup(filter: filter, docs: docs)
        }
    }

    private func lastPayment(_ doc: BillingDocument) -> Date {
        doc.payments.map(\.date).max() ?? doc.sentAt ?? doc.issueDate
    }

    // MARK: Kopf: Summe und Mengenleiste

    private func summary(showOverdue: @escaping () -> Void) -> some View {
        let totals = store.openSummary()
        let inTarget = totals.open - totals.overdue
        let step = RulerBar.step(for: totals.open)
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("invoices.open"))
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
            BigAmount(text: totals.open.euro)
            if totals.open > 0 {
                GeometryReader { geo in
                    let widths = RulerBar.widths([inTarget, totals.overdue], width: geo.size.width)
                    RulerBar(segments: [
                        RulerBar.Segment(id: "target", cents: inTarget, color: Palette.inTarget),
                        RulerBar.Segment(id: "overdue", cents: totals.overdue, color: Palette.alert)
                    ], stepCents: step)
                    .frame(maxHeight: .infinity)
                    // Tippfläche 44 pt hoch genau über dem roten Teil (mindestens 44 pt breit).
                    if totals.overdue > 0 {
                        let width = max(44, widths[1])
                        Button(action: showOverdue) { Color.clear.contentShape(Rectangle()) }
                            .buttonStyle(.plain)
                            .frame(width: width, height: geo.size.height)
                            .offset(x: geo.size.width - width)
                            .accessibilityLabel(T("start.showOverdue"))
                    }
                }
                .frame(height: 44)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 16) { legends(inTarget, totals.overdue) }.fixedSize()
                    VStack(alignment: .leading, spacing: 4) { legends(inTarget, totals.overdue) }
                }
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
                Text(T("start.rulerStep", step.wholeEuro))
                    .font(.app(.caption))
                    .foregroundStyle(Palette.muted)
                    .padding(.top, 2)
            }
        }
        .padding(.top, 20)
    }

    @ViewBuilder
    private func legends(_ inTarget: Int, _ overdue: Int) -> some View {
        legend(color: Palette.inTarget, text: T("start.inTarget", inTarget.euro))
        if overdue > 0 { legend(color: Palette.alert, text: T("start.overdueSum", overdue.euro)) }
    }

    private func legend(color: Color, text: String) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(text).monospacedDigit().minimumScaleFactor(0.8)
        }
    }

    // MARK: Gruppen

    @ViewBuilder
    private func section(_ group: StatusGroup) -> some View {
        switch group.filter {
        case .overdue:
            GroupTitle(title: group.filter.title, trailing: group.dueCents.euro, alert: true)
                .id(Filter.overdue.rawValue)
        case .paid:
            GroupTitle(title: T("start.recentlyPaid"), trailing: monthTrailing)
        case .cancelled:
            GroupTitle(title: T("filter.cancelled"))
        default:
            GroupTitle(title: group.filter.title, trailing: group.dueCents.euro)
        }
        ForEach(Array(group.docs.enumerated()), id: \.element.id) { index, doc in
            row(doc, in: group.filter, isLast: index == group.docs.count - 1)
        }
    }

    private var monthTrailing: String {
        let month = store.today.formatted(.dateTime.month(.wide).locale(LanguageSettings.shared.locale))
        return month + " " + store.paidThisMonth().euro
    }

    @ViewBuilder
    private func row(_ doc: BillingDocument, in filter: Filter, isLast: Bool) -> some View {
        let name = doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name
        let locale = LanguageSettings.shared.locale
        switch filter {
        case .overdue:
            // Tippen öffnet die Rechnung, der Knopf „Erinnern“ öffnet Senden mit Erinnerung (kein Knopf im Knopf).
            LedgerRow(title: name, subtitle: overdueText(doc), subtitleColor: Palette.alert,
                      amount: doc.totals.dueCents.euro, showsDivider: !isLast) {
                Button(T("invoices.remind")) { remindID = doc.id }
                    .buttonStyle(OutlinePillStyle())
                    .accessibilityHint(name)
            }
            .onTapGesture { navigator.invoicePath.append(DocRoute(id: doc.id)) }
            .accessibilityAddTraits(.isButton)
            .contextMenu { paidAction(doc) }
        case .paid:
            NavigationLink(value: DocRoute(id: doc.id)) {
                LedgerRow(title: name,
                          subtitle: T("start.paidOn", lastPayment(doc).formatted(.dateTime.day().month(.defaultDigits).locale(locale))),
                          amount: "+ " + (doc.deductions == nil ? doc.totals.grossCents : doc.claimCents).euro, amountColor: Palette.limeInk, showsDivider: !isLast)
            }
            .buttonStyle(.plain)
        case .cancelled:
            NavigationLink(value: DocRoute(id: doc.id)) {
                LedgerRow(title: name, subtitle: cancelledText(doc),
                          amount: (doc.cancelsNumber == nil ? doc.claimCents : -doc.claimCents).euro,
                          amountColor: Palette.muted, showsDivider: !isLast)
            }
            .buttonStyle(.plain)
        default:
            NavigationLink(value: DocRoute(id: doc.id)) {
                LedgerRow(title: name, subtitle: openText(doc),
                          amount: doc.totals.dueCents.euro,
                          showsDivider: !isLast)
            }
            .buttonStyle(.plain)
            .contextMenu { paidAction(doc) }
        }
    }

    /// Langer Druck auf eine offene Rechnung: als bezahlt markieren (Abgleich mit 46 Videos, 2 Tipps wie beim Leitbild).
    @ViewBuilder
    private func paidAction(_ doc: BillingDocument) -> some View {
        if store.rights(for: doc).pay {
            Button(T("pay.full"), systemImage: "checkmark.circle") { store.markPaid(doc.id) }
        }
    }

    private func overdueText(_ doc: BillingDocument) -> String {
        guard let due = doc.dueDate else { return T("filter.overdue") }
        let days = max(1, Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: due),
                                                          to: Calendar.current.startOfDay(for: store.today)).day ?? 1)
        return days == 1 ? T("start.overdueOne") : T("start.overdueDays", days)
    }

    private func cancelledText(_ doc: BillingDocument) -> String {
        if let original = doc.cancelsNumber { return doc.number + " · " + T("row.cancels", original) }
        return doc.number + " · " + T("status.cancelled")
    }

    private func openText(_ doc: BillingDocument) -> String {
        let locale = LanguageSettings.shared.locale
        switch store.status(of: doc) {
        case .draft: return doc.number + " · " + T("row.draft")
        case .partlyPaid: return T("row.partlyPaid", doc.paidCents.euro)
        default:
            if let due = doc.dueDate { return T("row.dueOn", due.formatted(.dateTime.day().month(.defaultDigits).locale(locale))) }
            return doc.number
        }
    }

    /// Leer-Zustand linksbündig wie ein Notizzettel, ohne Symbol in der Mitte (kein KI-Leerzustand).
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("invoices.open"))
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
            BigAmount(text: 0.euro)
                .padding(.bottom, 20)
            Text(T("invoices.empty.title"))
                .font(.app(.title3, .semibold))
            Text(T("invoices.empty.message"))
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
            Button(T("invoices.empty.action"), action: onNew)
                .buttonStyle(InkPillStyle())
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 20)
    }
}

/// Bereich „Angebote“ (Prüfbericht D4): oben das Angebot, das gerade dran ist (angenommen oder gesendet), kurz mit Kunde,
/// Betrag und dem einzigen schwarzen Knopf; darunter die übrigen Angebote als Liste ohne Karten,
/// Zustand als Punkt + Wort (angenommen = Limette, gesendet = Schwarz, Entwurf = Grau, abgelehnt = Rot, abgerechnet = Haken).
struct OfferListView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    let onNewOffer: () -> Void
    @State private var search = ""

    var body: some View {
        @Bindable var navigator = navigator
        NavigationStack(path: $navigator.offerPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageHeader(title: T("tab.offers")).padding(.top, 8)
                    if store.offers.isEmpty {
                        emptyState
                    } else {
                        let featured = search.isEmpty ? self.featured : nil
                        // Das Angebot in der Karte steht nicht noch einmal in der Liste.
                        let visible = self.visible.filter { $0.id != featured?.id }
                        SearchBox(prompt: T("invoices.search"), text: $search).padding(.top, 8)
                        if let featured {
                            featuredCard(featured)
                                .padding(.top, 20)
                        }
                        if featured == nil || !visible.isEmpty {
                            GroupTitle(title: featured == nil ? T("offers.all") : T("offers.others"), trailing: "\(visible.count)")
                        }
                        if visible.isEmpty, featured == nil {
                            Text(T("offers.none"))
                                .font(.app(.subheadline))
                                .foregroundStyle(Palette.muted)
                                .padding(.top, 8)
                        }
                        ForEach(Array(visible.enumerated()), id: \.element.id) { index, doc in
                            NavigationLink(value: DocRoute(id: doc.id)) {
                                offerRow(doc, isLast: index == visible.count - 1)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
            .scrollDismissesKeyboard(.immediately)
            .coversStatusBar()
            .background(Palette.canvas.ignoresSafeArea())
            .navigationTitle(T("tab.offers"))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: DocRoute.self) { route in
                DocumentEditorView(documentID: route.id)
            }
        }
    }

    private var visible: [BillingDocument] {
        store.offers
            .filter { doc in
                search.isEmpty
                    || doc.customer.name.localizedCaseInsensitiveContains(search)
                    || doc.number.localizedCaseInsensitiveContains(search)
            }
            .sorted { $0.issueDate > $1.issueDate }
    }

    private func isBilled(_ doc: BillingDocument) -> Bool { store.finalInvoice(for: doc.id) != nil }

    /// Das Angebot, mit dem jetzt etwas zu tun ist: angenommen und noch nicht abgerechnet, sonst das neueste gesendete.
    private var featured: BillingDocument? {
        let candidates = store.offers.filter { !isBilled($0) }.sorted { $0.issueDate > $1.issueDate }
        return candidates.first { store.status(of: $0) == .accepted }
            ?? candidates.first { store.status(of: $0) == .sent && !store.isExpired($0) }
    }

    /// Kurze Beschreibung der Arbeit: erste Zeile der Notiz, sonst erste Position, sonst die Nummer.
    private func subject(_ doc: BillingDocument) -> String {
        let note = doc.note.split(separator: "\n").first.map(String.init)?.trimmingCharacters(in: .whitespaces) ?? ""
        if !note.isEmpty { return note }
        if let first = doc.items.first(where: { !$0.isSuggestion && !$0.title.isEmpty }) { return first.title }
        return doc.number
    }

    private func featuredCard(_ doc: BillingDocument) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            NavigationLink(value: DocRoute(id: doc.id)) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        featuredName(doc)
                        Spacer(minLength: 8)
                        featuredAmount(doc)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        featuredName(doc)
                        featuredAmount(doc)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Button(T("offer.convert")) {
                if let invoice = store.convertToInvoice(doc.id) { navigator.open(invoice) }
            }
            .buttonStyle(InkPillStyle())
        }
        .softCard()
    }

    private func featuredName(_ doc: BillingDocument) -> some View {
        Text(doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name)
            .font(.app(.title3, .semibold))
            .foregroundStyle(Palette.ink)
    }

    private func featuredAmount(_ doc: BillingDocument) -> some View {
        Text(doc.totals.grossCents.euro)
            .font(.app(.title3, .semibold))
            .monospacedDigit()
            .foregroundStyle(Palette.ink)
            .fixedSize()
    }

    private func offerRow(_ doc: BillingDocument, isLast: Bool) -> some View {
        let billed = isBilled(doc)
        let declined = store.status(of: doc) == .declined
        return LedgerRow(title: doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name,
                         subtitle: subject(doc),
                         amount: doc.totals.grossCents.euro,
                         amountColor: declined ? Palette.muted : Palette.ink,
                         showsDivider: !isLast) {
            StatusDotLabel(doc: doc, isBilled: billed, isExpired: !billed && store.isExpired(doc))
        }
    }

    /// Leer-Zustand linksbündig, ohne Symbol in der Mitte (kein KI-Leerzustand).
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("offers.empty.title"))
                .font(.app(.title3, .semibold))
            Text(T("offers.empty.message"))
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
            Button(T("offers.empty.action"), action: onNewOffer)
                .buttonStyle(InkPillStyle())
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 16)
    }
}
