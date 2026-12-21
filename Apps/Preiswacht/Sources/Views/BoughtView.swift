import SwiftUI
import SwiftData
import PhotoCore

/// „Gekauft“ = Nachkauf-Wache (P6): bezahlter Preis gegen heutigen Preis, Tage bis Fristende, Kassenbon-Kante.
struct BoughtView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Watch.createdAt, order: .reverse) private var all: [Watch]
    @State private var showAdd = false

    private var bought: [Watch] {
        all.filter { $0.isPurchased && !$0.archived }.sorted { ($0.deadline ?? .distantFuture) < ($1.deadline ?? .distantFuture) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if bought.isEmpty {
                        Text(T("tab.bought")).font(Typo.head(44)).foregroundStyle(Palette.ink).padding(.top, 16)
                        Text(T("bought.lead")).font(Typo.text(15, .medium)).foregroundStyle(Palette.muted).padding(.top, 4)
                        GaugeRule().padding(.vertical, 12)
                    } else {
                        header
                    }
                    if bought.isEmpty {
                        Text(T("bought.empty")).font(Typo.text(16)).foregroundStyle(Palette.ink).padding(.top, 8)
                    }
                    ForEach(bought) { w in
                        ReceiptCard(watch: w)
                            .contextMenu {
                                Button { w.archived = true; saveAndReplan() } label: { Label(T("bought.done"), systemImage: "checkmark") }
                                Button(role: .destructive) { context.delete(w); saveAndReplan() } label: { Label(T("action.delete"), systemImage: "trash") }
                            }
                            .padding(.bottom, 16)
                    }
                    BlockButton(title: T("bought.add"), symbol: "plus", filled: bought.isEmpty) { showAdd = true }
                        .padding(.top, bought.isEmpty ? 20 : 4).padding(.bottom, 24)
                        .accessibilityIdentifier("addPurchase")
                }
                .padding(.horizontal, 20)
            }
            .background(Palette.paper)
            .navigationDestination(for: UUID.self) { id in
                if let w = all.first(where: { $0.uuid == id }) { WatchDetailView(watch: w) }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAdd) { AddPurchaseSheet() }
        }
    }

    private func saveAndReplan() {
        try? context.save()
        Task { await WatchService.replanDeadlines(context) }
    }

    /// Überschrift; die Summe steht nur da, wenn sie mehr sagt als eine einzelne Karte (mindestens zwei günstigere Käufe).
    private var header: some View {
        let open = bought.filter { Claim.saving($0) != nil && !Claim.expired($0) }
        let currencies = Set(open.map(\.currency))
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("tab.bought")).font(Typo.head(30)).foregroundStyle(Palette.ink)
            if open.count > 1, currencies.count == 1, let currency = currencies.first {
                Text(T("bought.total.sum", open.compactMap(Claim.saving).reduce(0, +).money(currency)))
                    .font(Typo.text(15, .medium)).foregroundStyle(Palette.muted)
            } else {
                Text(T("bought.lead")).font(Typo.text(15, .medium)).foregroundStyle(Palette.muted)
            }
        }
        .padding(.top, 16).padding(.bottom, 16)
        .accessibilityElement(children: .combine)
    }
}

/// Rechnet aus, ob sich Nachfragen lohnt.
enum Claim {
    static func saving(_ w: Watch) -> Double? {
        guard let paid = w.purchasePrice, let now = w.current, now < paid - 0.004 else { return nil }
        return paid - now
    }

    static func expired(_ w: Watch) -> Bool {
        guard let d = w.deadline else { return false }
        return PriceRules.daysLeft(until: d) < 0
    }

    /// Fertiger Text für die Nachfrage beim Shop (Kundendienst, Chat oder E-Mail).
    static func message(_ w: Watch) -> String {
        let date = (w.purchasedAt ?? Date()).formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale))
        return T("bought.claim.message", w.title, date, (w.purchasePrice ?? 0).money(w.currency),
                 (w.current ?? 0).money(w.currency), (saving(w) ?? 0).money(w.currency))
    }
}

/// Großer echter Knopf „Zurückholen“: öffnet die Shop-Seite (Text liegt dann in der Zwischenablage) oder teilt den Text.
struct ClaimButton: View {
    let watch: Watch
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let url = watch.url {
                BlockButton(title: T("bought.back")) {
                    UIPasteboard.general.string = Claim.message(watch)
                    Haptics.success()
                    openURL(url)
                }
                .accessibilityIdentifier("claimButton")
                Text(T("bought.claim.copied")).font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted)
            } else {
                ShareLink(item: Claim.message(watch)) { BlockLabel(title: T("bought.back")) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("claimButton")
                Text(T("bought.claim.share")).font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted)
            }
        }
    }
}

/// Ein Kauf als Karte (Design-Abnahme D4): bezahlt durchgestrichen, heute groß, Frist, Knopf – jede Aussage einmal.
struct ReceiptCard: View {
    let watch: Watch

    private var saving: Double? { Claim.expired(watch) ? nil : Claim.saving(watch) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            NavigationLink(value: watch.uuid) { summary }.buttonStyle(.plain)
            if saving != nil { ClaimButton(watch: watch) }
        }
        .padding(16)
        .background(Palette.paper, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.border, lineWidth: 1))
    }

    private var summary: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(watch.displayShop).font(Typo.label).foregroundStyle(Palette.muted).lineLimit(1)
                Spacer(minLength: 8)
                if let d = watch.deadline {
                    let left = PriceRules.daysLeft(until: d)
                    Text(left < 0 ? T("bought.expired") : T("bought.left", left)).font(Typo.text(13, .medium, .caption))
                        .foregroundStyle(left < 0 ? Palette.muted : Palette.soon)
                }
            }
            Text(watch.title).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.ink)
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text((watch.current ?? watch.purchasePrice).map { $0.money(watch.currency) } ?? "–")
                    .font(Typo.price(28)).foregroundStyle(Palette.ink)
                if saving != nil, let paid = watch.purchasePrice {
                    Text(paid.money(watch.currency)).strikethrough().font(Typo.price(16)).foregroundStyle(Palette.muted)
                        .accessibilityLabel(T("bought.paid") + " " + paid.money(watch.currency))
                }
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Einen Kauf eintragen, der vorher nicht bewacht wurde.
struct AddPurchaseSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var title = ""
    @State private var shop = ""
    @State private var link = ""
    @State private var price = ""
    @State private var date = Date()
    @State private var days = PriceRules.defaultDeadlineDays

    private var ready: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty && PriceParser.number(price) != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("add.product"), text: $title)
                    TextField(T("bought.price"), text: $price).keyboardType(.decimalPad)
                    TextField(T("add.shop"), text: $shop)
                    TextField(T("add.linkOptional"), text: $link).keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
                    DatePicker(T("bought.date"), selection: $date, in: ...Date(), displayedComponents: .date)
                    Stepper(T("bought.days", days), value: $days, in: 1...365)
                } footer: {
                    Text(T("bought.hint")).font(Typo.text(13))
                }
            }
            .navigationTitle(T("bought.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button(T("action.save"), action: save).disabled(!ready) }
            }
        }
    }

    private func save() {
        guard let paid = PriceParser.number(price) else { return }
        let url = PriceRules.normalizedURL(link)
        let name = shop.trimmingCharacters(in: .whitespaces)
        let w = Watch(title: title.trimmingCharacters(in: .whitespaces), shop: name.isEmpty ? (url?.host().map(PriceRules.shortHost) ?? "") : name,
                      urlString: url?.absoluteString ?? "", price: paid, source: .manual, now: date)
        w.purchasedAt = date
        w.purchasePrice = paid
        w.deadline = Calendar.current.date(byAdding: .day, value: days, to: date)
        context.insert(w)
        try? context.save()
        Haptics.success()
        dismiss()
        Task {
            _ = await Reminders.requestPermission()
            await WatchService.replanDeadlines(context)
            if url != nil {
                await WatchService.check(w)
                try? context.save()
            }
        }
    }
}
