import SwiftUI
import SwiftData
import PhotoCore

/// „Gekauft“ = Nachkauf-Wache (P6): bezahlter Preis gegen heutigen Preis, Tage bis Fristende, Kassenbon-Kante.
struct BoughtView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.jetzt) private var now
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Watch.createdAt, order: .reverse) private var all: [Watch]
    @State private var showAdd = false

    private var bought: [Watch] {
        all.filter { $0.isPurchased && !$0.archived }.sorted { ($0.deadlineDay() ?? .distantFuture) < ($1.deadlineDay() ?? .distantFuture) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Bei sehr großer Schrift zählt, dass der Knopf ohne Rollen da ist; der Reiter unten sagt, wo man ist.
                    if !typeSize.isAccessibilitySize || bought.isEmpty { ScreenTitle(T("tab.bought")) }
                    if bought.isEmpty { empty } else { list }
                }
                .padding(.top, 4)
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

    private var list: some View {
        VStack(alignment: .leading, spacing: 40) {
            ForEach(bought) { w in
                ReceiptCard(watch: w, now: now, alone: bought.count == 1)
                    .contextMenu {
                        Button { w.archived = true; saveAndReplan() } label: { Label(T("bought.done"), systemImage: "checkmark") }
                        Button(role: .destructive) { context.delete(w); saveAndReplan() } label: { Label(T("action.delete"), systemImage: "trash") }
                    }
            }
            Button { showAdd = true } label: {
                Text(T("bought.add")).font(Typo.text(17, .medium)).foregroundStyle(Palette.accent)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.top, -24)
            .accessibilityIdentifier("addPurchase")
        }
        .padding(.top, 20).padding(.bottom, 24)
    }

    /// Noch kein Kauf: was die Seite tut, als Bild, Frage und ein Knopf.
    private var empty: some View {
        VStack(alignment: .leading, spacing: 0) {
            EmptyBought()
            Text(T("bought.empty.title")).font(Typo.head(28, .title)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .accessibilityAddTraits(.isHeader)
            Text(T("bought.empty")).font(Typo.text(17)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.top, 12)
            BlockButton(title: T("bought.add")) { showAdd = true }
                .padding(.top, 24)
                .accessibilityIdentifier("addPurchase")
        }
        .padding(.top, 24).padding(.bottom, 24)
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

    static func expired(_ w: Watch, now: Date = Date()) -> Bool {
        guard let d = w.deadlineDay() else { return false }
        return PriceRules.daysLeft(until: d, now: now) < 0
    }

    /// Steht bei jedem Kauf unter dem Namen: die Tage, die noch bleiben. Nach der Frist nichts, das sagt dann das Bild.
    static func remaining(_ w: Watch, now: Date) -> String? {
        guard let d = w.deadlineDay(), !expired(w, now: now) else { return nil }
        return daysText(d, now: now)
    }

    /// „Rückgabe bis Fr., 1. Jan.“, umbrochen wird nur vor dem Datum. Nach der Frist nichts.
    static func returnUntil(_ w: Watch, now: Date) -> String? {
        guard let d = w.deadlineDay(), !expired(w, now: now) else { return nil }
        return T("bought.returnUntil", d.shortDay.replacingOccurrences(of: " ", with: "\u{00A0}"))
    }

    /// Ein Kauf in einem Satz zum Vorlesen.
    static func spoken(_ w: Watch, now: Date) -> String {
        let paid = w.purchasePrice ?? w.current ?? 0
        var parts = [w.title, T("bought.paidShort", paid.shortMoney(w.currency))]
        if let price = w.current, abs(price - paid) > 0.004 { parts.append(T("bought.nowShort", price.shortMoney(w.currency))) }
        if !expired(w, now: now), let saving = saving(w) { parts.append(T("bought.claimable", saving.shortMoney(w.currency))) }
        if let d = w.deadlineDay() {
            parts.append(daysText(d, now: now))
            if !expired(w, now: now) { parts.append(T("bought.until", d.spokenDay)) }
        }
        return parts.joined(separator: ", ")
    }

    static func daysText(_ deadline: Date, now: Date = Date()) -> String {
        let left = PriceRules.daysLeft(until: deadline, now: now)
        return left < 0 ? T("bought.expired") : left == 0 ? T("bought.lastDay") : left == 1 ? T("bought.left.one") : T("bought.left", left)
    }

    /// Fertiger Text für die Nachfrage beim Shop (Kundendienst, Chat oder E-Mail).
    static func message(_ w: Watch) -> String {
        let date = w.purchaseDay(w.purchasedAt ?? Date()).formatted(.dateTime.day().month(.wide).year().locale(AppLang.locale))
        return T("bought.claim.message", w.title, date, (w.purchasePrice ?? 0).money(w.currency),
                 (w.current ?? 0).money(w.currency), (saving(w) ?? 0).money(w.currency))
    }
}

/// Großer echter Knopf „Zurückholen“: öffnet die Shop-Seite (Text liegt dann in der Zwischenablage) oder teilt den Text.
struct ClaimButton: View {
    let watch: Watch
    @Environment(\.openURL) private var openURL

    var body: some View {
        if let url = watch.url {
            BlockButton(title: T("bought.back")) {
                UIPasteboard.general.string = Claim.message(watch)
                Haptics.success()
                openURL(url)
            }
            .accessibilityIdentifier("claimButton")
        } else {
            ShareLink(item: Claim.message(watch)) { BlockLabel(title: T("bought.back")) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("claimButton")
        }
    }
}

/// Ein Kauf: Name, das Bild mit Klammer und Frist, genau ein Knopf und was er tut.
struct ReceiptCard: View {
    let watch: Watch
    let now: Date
    /// Der einzige Kauf bekommt eine höhere Treppe.
    var alone = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }
    private var saving: Double? { Claim.expired(watch, now: now) ? nil : Claim.saving(watch) }
    private var height: CGFloat { saving == nil ? 200 : alone ? 270 : 260 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if big { bigPart } else { normalPart }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Früh und spät derselbe Leseweg: Name, Resttage, Betrag, Bild, Knopf.
    @ViewBuilder private var normalPart: some View {
        link {
            VStack(alignment: .leading, spacing: 0) {
                name(.semibold)
                Remaining(watch: watch, now: now)
                if saving != nil { claimable.padding(.top, 12) }
                otherCurrency
                BoughtStairs(watch: watch, now: now).frame(height: height).padding(.top, 16)
            }
        }
        if saving != nil {
            ClaimButton(watch: watch).padding(.top, 16)
            hint.padding(.top, 12)
        }
    }

    /// Sehr große Schrift: Betrag, Name, Frist, Knopf auf der ersten Seite, Einzelheiten danach.
    @ViewBuilder private var bigPart: some View {
        link {
            VStack(alignment: .leading, spacing: 4) {
                claimable
                name(.regular)
                if let d = watch.deadlineDay() {
                    Text(Claim.daysText(d, now: now)).font(Typo.text(17))
                        .foregroundStyle(Claim.expired(watch, now: now) ? Palette.muted : Palette.markInk)
                        .fixedSize(horizontal: false, vertical: true)
                }
                otherCurrency
            }
        }
        if saving != nil { ClaimButton(watch: watch).padding(.top, 16) }
        VStack(alignment: .leading, spacing: 0) {
            Text(T("bought.paidShort", (watch.purchasePrice ?? 0).shortMoney(watch.currency)))
            if let price = watch.current, price != watch.purchasePrice { Text(T("bought.nowShort", price.shortMoney(watch.currency))) }
            // Unter der Leiste ist im Bild Platz für zwei Daten; hier steht stattdessen gleich das Ende der Frist als Text.
            BoughtStairs(watch: watch, now: now, silent: true).frame(height: saving == nil ? 200 : 264).padding(.bottom, -36)
            if let text = Claim.returnUntil(watch, now: now) { Text(text).fixedSize(horizontal: false, vertical: true) }
        }
        .font(Typo.text(17)).foregroundStyle(Palette.ink)
        .padding(.top, 20)
        .accessibilityHidden(true)
        if saving != nil { hint.padding(.top, 12) }
    }

    private func link<Label: View>(@ViewBuilder _ label: () -> Label) -> some View {
        NavigationLink(value: watch.uuid) {
            label().frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Claim.spoken(watch, now: now))
        }
        .buttonStyle(.plain)
    }

    /// Resttage, Betrag und Bild für die Seite eines Kaufs, gleich wie unter „Gekauft“.
    struct Picture: View {
        let watch: Watch
        let now: Date

        var body: some View {
            let saving = Claim.expired(watch, now: now) ? nil : Claim.saving(watch)
            VStack(alignment: .leading, spacing: 0) {
                Remaining(watch: watch, now: now)
                if let saving { Amount(text: T("bought.claimable", saving.shortMoney(watch.currency))).padding(.top, 12) }
                BoughtStairs(watch: watch, now: now).frame(height: saving == nil ? 200 : 270).padding(.top, 16)
            }
        }
    }

    /// „Noch 8 Tage“.
    private struct Remaining: View {
        let watch: Watch
        let now: Date

        var body: some View {
            if let text = Claim.remaining(watch, now: now) {
                Text(text).font(Typo.text(22, .semibold, .title2)).foregroundStyle(Palette.markInk)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// „30 € zurückholen“ als größte Zahl. Einzeilig; nur bei sehr großer Schrift darf sie umbrechen.
    private struct Amount: View {
        let text: String
        @Environment(\.dynamicTypeSize) private var typeSize

        var body: some View {
            let big = typeSize.isAccessibilitySize
            Text(text).font(.custom(Typo.face(big ? .semibold : .light), fixedSize: 40).monospacedDigit()).tracking(-0.8)
                .foregroundStyle(Palette.ink)
                .lineLimit(big ? nil : 1).minimumScaleFactor(big ? 1 : 0.6)
                .fixedSize(horizontal: false, vertical: true)
                // Dieselbe Kante wie der Text darüber.
                .padding(.leading, -(text.first.flatMap { NumberEdge.bearing[$0] } ?? 0) / 1000 * 40)
        }
    }

    private func name(_ weight: Font.Weight) -> some View {
        Text(watch.title).font(Typo.text(17, weight, .headline)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var claimable: some View {
        if let saving { Amount(text: T("bought.claimable", saving.shortMoney(watch.currency))) }
    }

    private var hint: some View {
        Text(T(watch.url == nil ? "bought.claim.share" : "bought.claim.copied")).font(Typo.label).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var otherCurrency: some View {
        if let code = watch.suggestedCurrency {
            Text(T("status.currency", code)).font(Typo.text(15, .medium)).foregroundStyle(Palette.up)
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
