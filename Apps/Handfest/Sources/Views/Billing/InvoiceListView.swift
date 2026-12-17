import SwiftUI
import PhotoCore

/// Startseite „Rechnungen“ (Schlussfassung v2, s1): große leichte Summe „Noch offen“ mit Limetten-Strich,
/// Mengenleiste Schwarz (im Ziel) / Rot (überfällig) mit Legende, darunter Gruppen Überfällig / Offen / Zuletzt bezahlt
/// als Listen ohne Karten. „Erinnern“ als Umriss-Knopf direkt in der Zeile.
struct InvoiceListView: View {
    enum Filter: String, CaseIterable, Identifiable {
        case all, open, overdue, paid
        var id: String { rawValue }
        var title: String { T("filter.\(rawValue)") }

        func matches(_ status: DocumentStatus) -> Bool {
            switch self {
            case .all: true
            case .open: [.draft, .sent, .partlyPaid].contains(status)
            case .overdue: status == .overdue
            case .paid: status == .paid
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
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if store.invoices.isEmpty {
                        emptyState
                    } else {
                        if search.isEmpty { summary }
                        if visible.isEmpty {
                            Text(T("invoices.none"))
                                .font(.subheadline)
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
            }
            .background(Palette.canvas.ignoresSafeArea())
            .searchable(text: $search, prompt: T("invoices.search"))
            .navigationTitle(T("tab.invoices"))
            .navigationDestination(for: DocRoute.self) { route in
                DocumentEditorView(documentID: route.id)
            }
            .sheet(item: Binding(get: { remindID.map { RemindTarget(id: $0) } }, set: { remindID = $0?.id })) { target in
                NavigationStack {
                    SendView(documentID: target.id)
                        .environment(\.shellClearance, 0)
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
        [Filter.overdue, .open, .paid].compactMap { filter in
            var docs = visible.filter { filter.matches(DocumentStatus.of($0)) }
            switch filter {
            case .overdue: docs.sort { ($0.dueDate ?? .distantPast) < ($1.dueDate ?? .distantPast) }
            case .open: docs.sort { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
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

    private var summary: some View {
        let totals = store.openSummary()
        let inTarget = totals.open - totals.overdue
        return VStack(alignment: .leading, spacing: 12) {
            Text(T("invoices.open"))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
            BigAmount(text: totals.open.euro)
            if totals.open > 0 {
                AmountBar(inTarget: inTarget, overdue: totals.overdue)
                    .frame(height: 10)
                    .padding(.top, 14)
                HStack(spacing: 18) {
                    legend(color: Palette.ink, text: T("start.inTarget", inTarget.euro))
                    if totals.overdue > 0 {
                        legend(color: Palette.alert, text: T("start.overdueSum", totals.overdue.euro))
                    }
                }
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
            }
        }
        .padding(.top, 8)
        .accessibilityElement(children: .combine)
    }

    private func legend(color: Color, text: String) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(text).monospacedDigit().lineLimit(1).minimumScaleFactor(0.8)
        }
    }

    // MARK: Gruppen

    @ViewBuilder
    private func section(_ group: StatusGroup) -> some View {
        switch group.filter {
        case .overdue:
            GroupTitle(title: group.filter.title, trailing: group.dueCents.euro, alert: true)
        case .paid:
            GroupTitle(title: T("start.recentlyPaid"), trailing: monthTrailing)
        default:
            GroupTitle(title: group.filter.title, trailing: group.dueCents.euro)
        }
        ForEach(Array(group.docs.enumerated()), id: \.element.id) { index, doc in
            row(doc, in: group.filter, isLast: index == group.docs.count - 1)
        }
    }

    private var monthTrailing: String {
        let month = Date.now.formatted(.dateTime.month(.wide).locale(LanguageSettings.shared.locale))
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
                          amount: "+ " + doc.totals.grossCents.euro, amountColor: Palette.limeInk, showsDivider: !isLast)
            }
            .buttonStyle(.plain)
        default:
            NavigationLink(value: DocRoute(id: doc.id)) {
                LedgerRow(title: name, subtitle: openText(doc),
                          amount: (DocumentStatus.of(doc) == .draft ? doc.totals.grossCents : doc.totals.dueCents).euro,
                          showsDivider: !isLast)
            }
            .buttonStyle(.plain)
            .contextMenu { paidAction(doc) }
        }
    }

    /// Langer Druck auf eine offene Rechnung: als bezahlt markieren (Abgleich mit 46 Videos, 2 Tipps wie beim Leitbild).
    @ViewBuilder
    private func paidAction(_ doc: BillingDocument) -> some View {
        if doc.sentAt != nil, doc.totals.dueCents > 0 {
            Button(T("pay.full"), systemImage: "checkmark.circle") { store.markPaid(doc.id) }
        }
    }

    private func overdueText(_ doc: BillingDocument) -> String {
        guard let due = doc.dueDate else { return T("filter.overdue") }
        let days = max(1, Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: due),
                                                          to: Calendar.current.startOfDay(for: .now)).day ?? 1)
        return days == 1 ? T("start.overdueOne") : T("start.overdueDays", days)
    }

    private func openText(_ doc: BillingDocument) -> String {
        let locale = LanguageSettings.shared.locale
        switch DocumentStatus.of(doc) {
        case .draft: return doc.number + " · " + T("row.draft")
        case .partlyPaid: return T("row.partlyPaid", doc.totals.prepaidCents.euro)
        default:
            if let due = doc.dueDate { return T("row.dueOn", due.formatted(.dateTime.day().month(.defaultDigits).locale(locale))) }
            return doc.number
        }
    }

    /// Leer-Zustand linksbündig wie ein Notizzettel, ohne Symbol in der Mitte (kein KI-Leerzustand).
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("invoices.open"))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
            BigAmount(text: 0.euro)
                .padding(.bottom, 20)
            Text(T("invoices.empty.title"))
                .font(.title3.weight(.semibold))
            Text(T("invoices.empty.message"))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
            Button(T("invoices.empty.action"), action: onNew)
                .buttonStyle(InkPillStyle())
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }
}

/// Mengenleiste: schwarzer Teil = noch im Zahlungsziel, roter Teil = überfällig (mit schmaler Lücke).
struct AmountBar: View {
    let inTarget: Int
    let overdue: Int

    var body: some View {
        GeometryReader { geo in
            let total = max(1, inTarget + overdue)
            let gap: CGFloat = inTarget > 0 && overdue > 0 ? 4 : 0
            let blackWidth = (geo.size.width - gap) * CGFloat(inTarget) / CGFloat(total)
            HStack(spacing: gap) {
                if inTarget > 0 { Capsule().fill(Palette.ink).frame(width: blackWidth) }
                if overdue > 0 { Capsule().fill(Palette.alert) }
            }
        }
        .accessibilityHidden(true)
    }
}

/// Bereich „Angebote“ (Schlussfassung v2, s4): oben das Angebot, das gerade dran ist (angenommen oder gesendet),
/// als Karte mit Positionen und großem Knopf „In Rechnung umwandeln“; darunter alle Angebote als Liste ohne Karten,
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
                    if store.offers.isEmpty {
                        emptyState
                    } else {
                        if search.isEmpty, let featured {
                            featuredCard(featured)
                                .padding(.top, 8)
                        }
                        GroupTitle(title: T("offers.all"), trailing: "\(visible.count)")
                        if visible.isEmpty {
                            Text(T("offers.none"))
                                .font(.subheadline)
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
            .background(Palette.canvas.ignoresSafeArea())
            .searchable(text: $search, prompt: T("invoices.search"))
            .navigationTitle(T("tab.offers"))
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
        return candidates.first { DocumentStatus.of($0) == .accepted }
            ?? candidates.first { DocumentStatus.of($0) == .sent }
    }

    /// Kurze Beschreibung der Arbeit: erste Zeile der Notiz, sonst erste Position, sonst die Nummer.
    private func subject(_ doc: BillingDocument) -> String {
        let note = doc.note.split(separator: "\n").first.map(String.init)?.trimmingCharacters(in: .whitespaces) ?? ""
        if !note.isEmpty { return note }
        if let first = doc.items.first(where: { !$0.isSuggestion && !$0.title.isEmpty }) { return first.title }
        return doc.number
    }

    private func featuredCard(_ doc: BillingDocument) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Palette.ink)
                    Text(subject(doc))
                        .font(.subheadline)
                        .foregroundStyle(Palette.muted)
                        .lineLimit(1)
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 4) {
                    Text(doc.totals.grossCents.euro)
                        .font(.title3.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(Palette.ink)
                    StatusDotLabel(doc: doc, isBilled: false)
                }
            }
            Rectangle().fill(Palette.line).frame(height: 1).padding(.vertical, 14)
            VStack(alignment: .leading, spacing: 10) {
                let items = doc.items.filter { !$0.isSuggestion }
                ForEach(items.prefix(3)) { item in
                    HStack(alignment: .firstTextBaseline) {
                        Text(item.title.isEmpty ? T("item.untitled") : item.title).lineLimit(1)
                        Spacer(minLength: 8)
                        Text(item.netCents.euro).monospacedDigit()
                    }
                    .font(.subheadline)
                    .foregroundStyle(Palette.muted)
                }
                if items.count > 3 {
                    Text("+ \(items.count - 3)").font(.subheadline).foregroundStyle(Palette.faint)
                }
            }
            Button {
                if let invoice = store.convertToInvoice(doc.id) { navigator.open(invoice) }
            } label: {
                Text(T("offer.convert"))
            }
            .buttonStyle(InkPillStyle())
            .padding(.top, 18)
            Button {
                if let invoice = store.partialInvoice(from: doc.id, basisPoints: DepositSetting.basisPoints) { navigator.open(invoice) }
            } label: {
                Text(T("offer.partialFirstN", DepositSetting.percent))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .softCard()
        .contentShape(Rectangle())
        .onTapGesture { navigator.offerPath.append(DocRoute(id: doc.id)) }
    }

    private func offerRow(_ doc: BillingDocument, isLast: Bool) -> some View {
        let billed = isBilled(doc)
        let declined = DocumentStatus.of(doc) == .declined
        return LedgerRow(title: doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name,
                         subtitle: subject(doc),
                         amount: doc.totals.grossCents.euro,
                         amountColor: declined ? Palette.faint : Palette.ink,
                         showsDivider: !isLast) {
            StatusDotLabel(doc: doc, isBilled: billed)
        }
    }

    /// Leer-Zustand linksbündig, ohne Symbol in der Mitte (kein KI-Leerzustand).
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("offers.empty.title"))
                .font(.title3.weight(.semibold))
            Text(T("offers.empty.message"))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
            Button(T("offers.empty.action"), action: onNewOffer)
                .buttonStyle(InkPillStyle())
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 16)
    }
}
