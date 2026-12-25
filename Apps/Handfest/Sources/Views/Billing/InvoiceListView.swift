import SwiftUI
import PhotoCore

/// Startseite „Rechnungen“: oben groß, wie viel Geld aussteht, darunter dasselbe als Maßband – zuerst rot, was überfällig
/// ist, dann der Rest im Zahlungsziel, der Haken sitzt beim Gesamtbetrag. Tipp auf Rot springt zu den Überfälligen.
/// Darunter Gruppen Überfällig / Offen / Zuletzt bezahlt / Storniert als Listen ohne Karten.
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
    @State private var isSearching = false
    @State private var remindID: UUID?
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Wie viele bezahlte Rechnungen unter „Zuletzt bezahlt“ stehen (ältere über die Suche).
    private let recentPaidLimit = 5

    var body: some View {
        @Bindable var navigator = navigator
        NavigationStack(path: $navigator.invoicePath) {
            ScrollViewReader { scroller in ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageHeader(title: T("tab.invoices")) {
                        if !store.invoices.isEmpty { SearchToggle(isSearching: $isSearching, text: $search) }
                    }
                    .padding(.top, 8)
                    if store.invoices.isEmpty {
                        emptyState
                    } else {
                        if isSearching { SearchBox(prompt: T("invoices.search"), text: $search).padding(.top, 8) }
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

    // MARK: Kopf: was aussteht, als Zahl und als Maßband

    private func summary(showOverdue: @escaping () -> Void) -> some View {
        let totals = store.openSummary()
        let inTarget = totals.open - totals.overdue
        return VStack(alignment: .leading, spacing: 0) {
            BigAmount(text: totals.open.euro, size: 58)
            Text(totals.open > 0 ? T("start.outstanding") : T("start.allPaid"))
                .font(.app(.body))
                .foregroundStyle(Palette.muted)
            if totals.open > 0 {
                VStack(alignment: .leading, spacing: 10) {
                    MoneyTape(segments: [
                        MoneyTape.Segment(id: "overdue", cents: totals.overdue, color: Palette.tapeOverdue, ink: .white),
                        MoneyTape.Segment(id: "target", cents: inTarget, color: Palette.tape, ink: Palette.tapeInk)
                    ])
                    .padding(.leading, -20)  // das Band kommt vom Rand
                    // Unter dem Band dieselbe Reihenfolge: links überfällig, rechts im Ziel.
                    SideBySide(alignment: .top) {
                        if totals.overdue > 0 {
                            Button(action: showOverdue) {
                                part(totals.overdue, T("start.overdue"), color: Palette.alert, alignment: .leading)
                                    .frame(minHeight: 44, alignment: .top)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityHint(T("start.showOverdue"))
                        }
                    } trailing: {
                        if inTarget > 0 {
                            part(inTarget, T("start.inTargetWord"), color: Palette.ink,
                                 alignment: typeSize.isAccessibilitySize ? .leading : .trailing)
                        }
                    }
                }
                .padding(.top, 18)
            } else {
                TapeStub().padding(.leading, -20).padding(.top, 18)
            }
        }
        .padding(.top, 14)
    }

    private func part(_ cents: Int, _ word: String, color: Color, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            Text(cents.euro)
                .font(.app(.title3, .semibold))
                .monospacedDigit()
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(word).font(.app(.subheadline)).foregroundStyle(color == Palette.alert ? Palette.alert : Palette.muted)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Gruppen

    @ViewBuilder
    private func section(_ group: StatusGroup) -> some View {
        switch group.filter {
        case .overdue:
            GroupTitle(title: group.filter.title, alert: true)
                .id(Filter.overdue.rawValue)
        case .paid:
            GroupTitle(title: T("start.recentlyPaid"), trailing: monthTrailing)
        case .cancelled:
            GroupTitle(title: T("filter.cancelled"))
        default:
            GroupTitle(title: group.filter.title)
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

    /// Noch nichts geschrieben: das eingerollte Band, ein Satz, ein Knopf.
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 10) {
            TapeStub().padding(.leading, -20).padding(.bottom, 18)
            Text(T("invoices.empty.title"))
                .font(.app(.title2, .semibold))
                .foregroundStyle(Palette.ink)
            Text(T("invoices.empty.message"))
                .font(.app(.body))
                .foregroundStyle(Palette.muted)
            Button(T("invoices.empty.action"), action: onNew)
                .buttonStyle(InkPillStyle())
                .padding(.top, 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 24)
    }
}

/// Bereich „Angebote“: Was jetzt dran ist, steht oben. „Zugesagt“ als Blatt mit dem einzigen Hauptknopf (daraus wird die
/// Rechnung), dann „Wartet auf Antwort“, Entwürfe und Erledigtes als Listen. Beim Suchen eine flache Liste mit Zustand.
struct OfferListView: View {
    @Environment(BillingStore.self) private var store
    @Environment(Navigator.self) private var navigator
    let onNewOffer: () -> Void
    let onMeasure: () -> Void
    @State private var search = ""
    @State private var isSearching = false

    /// Wer ist dran? Danach sind die Angebote sortiert.
    enum Group: String, CaseIterable, Identifiable {
        case accepted, waiting, drafts, done
        var id: String { rawValue }
        var title: String { T("offers.group.\(rawValue)") }
    }

    static func group(status: DocumentStatus, isBilled: Bool) -> Group {
        if isBilled { return .done }
        switch status {
        case .accepted: return .accepted
        case .draft: return .drafts
        case .declined, .cancelled: return .done
        default: return .waiting
        }
    }

    var body: some View {
        @Bindable var navigator = navigator
        NavigationStack(path: $navigator.offerPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageHeader(title: T("tab.offers")) {
                        if !store.offers.isEmpty { SearchToggle(isSearching: $isSearching, text: $search) }
                    }
                    .padding(.top, 8)
                    if store.offers.isEmpty {
                        emptyState
                    } else {
                        if isSearching { SearchBox(prompt: T("invoices.search"), text: $search).padding(.top, 8) }
                        if search.isEmpty {
                            ForEach(Group.allCases) { group in
                                section(group, docs: visible.filter { self.group(of: $0) == group })
                            }
                        } else {
                            found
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

    private func group(of doc: BillingDocument) -> Group { Self.group(status: store.status(of: doc), isBilled: isBilled(doc)) }

    /// Kurze Beschreibung der Arbeit: erste Zeile der Notiz, sonst erste Position, sonst die Nummer.
    private func subject(_ doc: BillingDocument) -> String {
        let note = doc.note.split(separator: "\n").first.map(String.init)?.trimmingCharacters(in: .whitespaces) ?? ""
        if !note.isEmpty { return note }
        if let first = doc.items.first(where: { !$0.isSuggestion && !$0.title.isEmpty }) { return first.title }
        return doc.number
    }

    @ViewBuilder
    private func section(_ group: Group, docs: [BillingDocument]) -> some View {
        if !docs.isEmpty {
            GroupTitle(title: group.title)
            // Das erste zugesagte Angebot liegt als Blatt da; es steht nicht noch einmal in der Liste.
            let sheet = group == .accepted ? docs.first : nil
            if let sheet { acceptedSheet(sheet).padding(.top, 6).padding(.bottom, 10) }
            let rows = docs.filter { $0.id != sheet?.id }
            ForEach(Array(rows.enumerated()), id: \.element.id) { index, doc in
                NavigationLink(value: DocRoute(id: doc.id)) {
                    row(doc, in: group, isLast: index == rows.count - 1)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func acceptedSheet(_ doc: BillingDocument) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            NavigationLink(value: DocRoute(id: doc.id)) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(name(doc)).font(.app(.headline)).foregroundStyle(Palette.ink)
                        Spacer(minLength: 8)
                        Text(doc.number).font(.app(.footnote)).monospacedDigit().foregroundStyle(Palette.muted).lineLimit(1)
                    }
                    Text(subject(doc)).font(.app(.subheadline)).foregroundStyle(Palette.muted).padding(.top, 2)
                    Text(doc.totals.grossCents.euro)
                        .font(.app(.title, .semibold))
                        .monospacedDigit()
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .padding(.top, 16)
                    RulerLine().padding(.top, 4)
                }
                .multilineTextAlignment(.leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            Button(T("offer.convert")) {
                if let invoice = store.convertToInvoice(doc.id) { navigator.open(invoice) }
            }
            // Auf dem hellen Blatt auch in der dunklen Ansicht dunkel auf Weiß.
            .buttonStyle(InkPillStyle())
            .padding(.top, 16)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .paperSurface(marks: false)
    }

    private func name(_ doc: BillingDocument) -> String { doc.customer.name.isEmpty ? T("doc.noCustomer") : doc.customer.name }

    private func row(_ doc: BillingDocument, in group: Group, isLast: Bool) -> some View {
        let info = subtitle(doc, in: group)
        return LedgerRow(title: name(doc), subtitle: info.text, subtitleColor: info.color,
                         amount: doc.totals.grossCents.euro, amountColor: group == .done ? Palette.muted : Palette.ink,
                         showsDivider: !isLast)
    }

    private func subtitle(_ doc: BillingDocument, in group: Group) -> (text: String, color: Color) {
        switch group {
        case .waiting:
            if store.isExpired(doc) { return (subject(doc) + " · " + T("offer.state.expired"), Palette.alert) }
            guard let due = doc.dueDate else { return (subject(doc), Palette.muted) }
            let day = due.formatted(.dateTime.day().month(.defaultDigits).locale(LanguageSettings.shared.locale)).unbroken
            return (subject(doc) + " · " + T("row.validUntil", day), Palette.muted)
        case .done:
            return (subject(doc) + " · " + (isBilled(doc) ? T("offer.state.billed") : store.status(of: doc).title), Palette.muted)
        case .accepted, .drafts:
            return (subject(doc), Palette.muted)
        }
    }

    @ViewBuilder
    private var found: some View {
        let docs = visible
        if docs.isEmpty {
            Text(T("offers.none"))
                .font(.app(.subheadline))
                .foregroundStyle(Palette.muted)
                .padding(.top, 24)
        }
        ForEach(Array(docs.enumerated()), id: \.element.id) { index, doc in
            let billed = isBilled(doc)
            NavigationLink(value: DocRoute(id: doc.id)) {
                LedgerRow(title: name(doc), subtitle: subject(doc), amount: doc.totals.grossCents.euro, showsDivider: index < docs.count - 1) {
                    StatusDotLabel(doc: doc, isBilled: billed, isExpired: !billed && store.isExpired(doc))
                }
            }
            .buttonStyle(.plain)
        }
    }

    /// Noch kein Angebot: die Wand, die gerade gemessen wird, und zwei Wege zum ersten Angebot.
    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 10) {
            WallSketch(walls: [CGSize(width: 4.8, height: 2.5)], openings: [CGSize(width: 0.9, height: 2.1)])
                .frame(height: 200)
                .padding(.bottom, 12)
            Text(T("offers.empty.title"))
                .font(.app(.title2, .semibold))
                .foregroundStyle(Palette.ink)
            Text(T("offers.empty.message"))
                .font(.app(.body))
                .foregroundStyle(Palette.muted)
            Button(T("offers.empty.action"), action: onNewOffer)
                .buttonStyle(InkPillStyle())
                .padding(.top, 12)
            Button(T("new.measure"), action: onMeasure)
                .font(.app(.body, .semibold))
                .foregroundStyle(Palette.ink)
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 20)
    }
}
