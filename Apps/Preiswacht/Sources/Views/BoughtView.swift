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
                    ScreenTitle(T("tab.bought")).padding(.top, 16).padding(.bottom, 18)
                    if bought.isEmpty {
                        Text(T("bought.empty")).font(Typo.text(17)).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    ForEach(bought) { w in
                        ReceiptCard(watch: w, alone: bought.count == 1)
                            .contextMenu {
                                Button { w.archived = true; saveAndReplan() } label: { Label(T("bought.done"), systemImage: "checkmark") }
                                Button(role: .destructive) { context.delete(w); saveAndReplan() } label: { Label(T("action.delete"), systemImage: "trash") }
                            }
                            .padding(.bottom, 28)
                    }
                    if bought.isEmpty {
                        BlockButton(title: T("bought.add")) { showAdd = true }
                            .padding(.top, 24)
                            .accessibilityIdentifier("addPurchase")
                    } else {
                        Button(T("bought.add")) { showAdd = true }
                            .font(Typo.text(16, .medium)).foregroundStyle(Palette.accent)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .padding(.bottom, 24)
                            .accessibilityIdentifier("addPurchase")
                    }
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

    static func daysText(_ deadline: Date, now: Date = Date()) -> String {
        let left = PriceRules.daysLeft(until: deadline, now: now)
        return left < 0 ? T("bought.expired") : left == 0 ? T("bought.lastDay") : left == 1 ? T("bought.left.one") : T("bought.left", left)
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
                Text(T("bought.claim.copied")).font(Typo.label).foregroundStyle(Palette.muted)
            } else {
                ShareLink(item: Claim.message(watch)) { BlockLabel(title: T("bought.back")) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("claimButton")
                Text(T("bought.claim.share")).font(Typo.label).foregroundStyle(Palette.muted)
            }
        }
    }
}

/// Ein Kauf: was es zurückzuholen gibt als größte Zahl, die Treppe mit dem Kaufpunkt, Frist und genau ein Knopf.
struct ReceiptCard: View {
    let watch: Watch
    /// Der einzige Kauf bekommt eine höhere Treppe.
    var alone = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var saving: Double? { Claim.expired(watch) ? nil : Claim.saving(watch) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if typeSize.isAccessibilitySize {
                // Große Schrift: Betrag, Frist, Knopf passen auf eine Seite, Einzelheiten danach.
                link { VStack(alignment: .leading, spacing: 8) { headline; deadline } }
                claim
                link { VStack(alignment: .leading, spacing: 8) { details; stairs } }
            } else {
                link { VStack(alignment: .leading, spacing: 8) { headline; name; stairs.padding(.top, 4) } }
                claim
            }
        }
    }

    private func link<Label: View>(@ViewBuilder _ label: () -> Label) -> some View {
        NavigationLink(value: watch.uuid) {
            label().frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle()).accessibilityElement(children: .combine)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder private var claim: some View {
        if saving != nil { ClaimButton(watch: watch) }
    }

    @ViewBuilder private var headline: some View {
        if let saving {
            let text = T("bought.claimable", saving.money(watch.currency))
            Text(text).font(Typo.price(34, .bold, .largeTitle)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .numberEdge(text, size: 34)
                .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        } else {
            Text(watch.title).font(Typo.head(24, .title)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Preise und Frist stehen im Bild, hier nur noch, worum es geht.
    @ViewBuilder private var name: some View {
        if saving != nil {
            Text(watch.title).font(Typo.text(17)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
        }
        if let code = watch.suggestedCurrency {
            Text(T("status.currency", code)).font(Typo.text(15, .medium)).foregroundStyle(Palette.up)
        }
    }

    @ViewBuilder private var details: some View {
        VStack(alignment: .leading, spacing: 2) {
            if saving != nil { Text(watch.title).foregroundStyle(Palette.ink) }
            Text(T("bought.prices", (watch.current ?? watch.purchasePrice ?? 0).money(watch.currency),
                   (watch.purchasePrice ?? 0).money(watch.currency)))
        }
        .font(Typo.text(15)).foregroundStyle(Palette.muted)
        .fixedSize(horizontal: false, vertical: true)
        if let code = watch.suggestedCurrency {
            Text(T("status.currency", code)).font(Typo.text(15, .medium)).foregroundStyle(Palette.up)
        }
    }

    private var stairs: some View { BoughtStairs(watch: watch).frame(height: saving == nil ? 170 : alone ? 270 : 220) }

    @ViewBuilder private var deadline: some View {
        if let d = watch.deadline {
            Text(Claim.daysText(d))
                .font(Typo.text(15, .medium)).foregroundStyle(Claim.expired(watch) ? Palette.muted : Palette.soon)
                .fixedSize(horizontal: false, vertical: true)
        }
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
    /// Vorgabe ist die Währung des iPhones, am Preis sichtbar und änderbar.
    @State private var currency = Currencies.device
    @State private var date = Date()
    @State private var days = PriceRules.defaultDeadlineDays

    private var ready: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty && PriceParser.number(price) != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ClearField(T("add.product"), text: $title)
                    HStack(spacing: 12) {
                        ClearField(T("bought.price"), text: $price).keyboardType(.decimalPad)
                        CurrencyMenu(code: $currency)
                    }
                    ClearField(T("add.shop"), text: $shop)
                    ClearField(T("add.linkOptional"), text: $link).keyboardType(.URL).textInputAutocapitalization(.never).autocorrectionDisabled()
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
        let w = Watch.purchase(title: title.trimmingCharacters(in: .whitespaces), shop: shop.trimmingCharacters(in: .whitespaces),
                               link: link, paid: paid, currency: currency, date: date, days: days)
        context.insert(w)
        try? context.save()
        Haptics.success()
        dismiss()
        Task {
            _ = await Reminders.requestPermission()
            await WatchService.replanDeadlines(context)
            if w.url != nil {
                await WatchService.check(w)
                try? context.save()
            }
        }
    }
}
