import SwiftUI
import StoreKit
import PhotoCore

/// Bezahlseite: das zuletzt geschriebene Blatt, darauf das Maßband, das die Dokumente zählt (1, 2, 3 ohne Abo, dann ohne
/// Ende). Darunter ein Satz, zwei Preiszeilen, ein Knopf. Preise kommen immer von Apple; ohne Antwort steht keiner da.
struct MetrivaPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(BillingStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    let onClose: () -> Void

    struct Offer: Identifiable, Equatable {
        let id: String
        let isYearly: Bool
        let price: String
        /// Preis je Monat beim Jahresabo.
        let perMonth: String?
        let trialDays: Int
        var period: String { coreText(isYearly ? "period.year" : "period.month") }
    }

    private struct Notice: Identifiable {
        let title: String
        let message: String
        var id: String { title }
    }

    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: Notice?
    @State private var promise: Reminders.Promise = .none

    /// Nur für Bildschirmfotos (Testfassung mit `-showPaywall YES`), wenn Apple keine oder fremde Preise liefert.
    private var isSample: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        let products = core.purchases.products
        if products.isEmpty { return true }
        guard let local = Locale.current.currency?.identifier else { return false }
        return products.contains { $0.priceFormatStyle.currencyCode != local }
        #else
        return false
        #endif
    }

    private var offers: [Offer] {
        let purchases = core.purchases
        if isSample {
            let config = purchases.config
            func money(_ amount: Double) -> String { Int((amount * 100).rounded()).euro }
            return [
                Offer(id: config.yearlyID, isYearly: true, price: money(config.sampleYearlyPrice),
                      perMonth: money(config.sampleYearlyPrice / 12), trialDays: config.trialDays),
                Offer(id: config.monthlyID ?? "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), perMonth: nil, trialDays: 0)
            ]
        }
        var list: [Offer] = []
        if let yearly = purchases.yearly {
            list.append(Offer(id: yearly.id, isYearly: true, price: yearly.displayPrice,
                              perMonth: (yearly.price / 12).formatted(yearly.priceFormatStyle), trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(Offer(id: monthly.id, isYearly: false, price: monthly.displayPrice, perMonth: nil,
                              trialDays: purchases.trialDays(for: monthly)))
        }
        return list
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                hero
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("paywall.title"))
                        .font(.app(.largeTitle, .bold))
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("paywall.line"))
                        .font(.app(.body))
                        .foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                    plans.padding(.top, 16)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                if typeSize >= .xxLarge {
                    smallPrint.padding(.horizontal, 20).padding(.top, 16)
                }
            }
            .padding(.top, 52)
            .padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .coversStatusBar()
        .background(Palette.canvas.ignoresSafeArea())
        .overlay(alignment: .topTrailing) { closeButton }
        .safeAreaInset(edge: .bottom, spacing: 0) { footer }
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, active in
            if active { onClose() }
        }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }), presenting: notice) { _ in
            Button(coreText("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }

    private var closeButton: some View {
        Button {
            Haptics.tap()
            onClose()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44)
                .background(Palette.canvas.opacity(0.9), in: Circle())
        }
        .buttonStyle(.plain)
        .padding(.trailing, 10)
        .padding(.top, 4)
        .accessibilityLabel(T("common.close"))
    }

    // MARK: Bild

    /// Das eigene letzte Blatt; wer noch keins hat, sieht ein Beispiel (so benannt).
    private var paper: (doc: BillingDocument, company: Company, isExample: Bool)? {
        if let own = store.latestDocument, !own.items.isEmpty, !own.customer.name.isEmpty { return (own, store.issuer(for: own), false) }
        let sample = SampleData.make()
        guard let offer = sample.documents.first(where: { $0.kind == .offer && $0.decision == nil }) else { return nil }
        return (offer, sample.company, true)
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .bottom) {
                if let paper {
                    PaywallPaper(doc: paper.doc, company: paper.company, isExample: paper.isExample)
                        .rotationEffect(.degrees(-1.6))
                        .padding(.horizontal, 44)
                        .padding(.bottom, 14)
                }
                CountTape(free: NewDocument.freeDocuments)
            }
            .accessibilityHidden(true)
            if typeSize >= .xxLarge {
                VStack(alignment: .leading, spacing: 2) { captions }.padding(.horizontal, 20)
            } else {
                HStack(spacing: 0) {
                    captions
                }
                .padding(.leading, 20)
            }
        }
        .font(.app(.subheadline))
    }

    @ViewBuilder
    private var captions: some View {
        let width = CountTape.boundary(free: NewDocument.freeDocuments) - 20
        Text(T("paywall.without"))
            .foregroundStyle(Palette.muted)
            .frame(width: typeSize >= .xxLarge ? nil : width, alignment: .leading)
        Text(T("paywall.with"))
            .font(.app(.subheadline, .semibold))
            .foregroundStyle(Palette.ink)
    }

    // MARK: Preise

    @ViewBuilder
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 120)
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    Text(coreText("paywall.unavailable")).font(.app(.body)).foregroundStyle(Palette.ink)
                    Button(coreText("common.retry")) { Task { await core.purchases.reloadProducts() } }
                        .buttonStyle(OutlinePillStyle())
                    if core.purchases.canUseDeveloperUnlock {
                        Button(coreText("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                            .font(.app(.footnote))
                            .foregroundStyle(Palette.muted)
                            .frame(minHeight: 44)
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                Rectangle().fill(Palette.line).frame(height: 1)
                ForEach(offers) { planRow($0) }
            }
        }
    }

    private func planRow(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            VStack(spacing: 0) {
                HStack(alignment: typeSize.isAccessibilitySize ? .top : .center, spacing: 14) {
                    Circle()
                        .strokeBorder(isOn ? AppRecipe.ink : Palette.faint, lineWidth: isOn ? 7 : 1.5)
                        .frame(width: 22, height: 22)
                        .padding(.top, typeSize.isAccessibilitySize ? 8 : 0)
                        .accessibilityHidden(true)
                    SideBySide {
                        VStack(alignment: .leading, spacing: 1) {
                            Text(coreText(offer.isYearly ? "plan.yearly" : "plan.monthly"))
                                .font(.app(.body, isOn ? .semibold : .medium))
                            if let perMonth = offer.perMonth {
                                Text(T("paywall.perMonth", perMonth.unbroken)).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                            }
                        }
                    } trailing: {
                        Text(offer.price)
                            .font(.app(.title3, isOn ? .semibold : .regular))
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    }
                }
                .foregroundStyle(Palette.ink)
                .padding(.vertical, 12)
                Rectangle().fill(Palette.line).frame(height: 1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    // MARK: Kauf

    /// Fest unten: der Knopf und, solange die Schrift es zulässt, das Kleingedruckte. Sonst rollt es mit.
    private var footer: some View {
        VStack(spacing: 10) {
            if let offer = selected {
                Button { buy(offer) } label: {
                    if isBuying {
                        ProgressView().tint(AppRecipe.onInk)
                    } else {
                        Text(offer.trialDays > 0 ? coreText("paywall.cta.trial", offer.trialDays) : coreText("paywall.cta.start"))
                    }
                }
                .buttonStyle(InkPillStyle())
                .disabled(isBuying)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
            if typeSize < .xxLarge { smallPrint }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 4)
        .frame(maxWidth: .infinity)
        .background(Palette.canvas.ignoresSafeArea(edges: .bottom))
    }

    private var smallPrint: some View {
        VStack(spacing: 2) {
            if let offer = selected {
                Text(terms(offer))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if isSample { Text(coreText("paywall.fine.sample")).font(.app(.caption2)) }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 20) { links }
                VStack(spacing: 0) { links }
            }
        }
        .font(.app(.footnote))
        .foregroundStyle(Palette.muted)
        .frame(maxWidth: .infinity)
    }

    /// Erster Abbuchungstag, Betrag, Verlängerung und Kündigung, genau einmal.
    private func terms(_ offer: Offer) -> String {
        guard offer.trialDays > 0 else { return coreText("paywall.fine.plain", offer.price.unbroken, offer.period) }
        let charge = Calendar.current.date(byAdding: .day, value: offer.trialDays, to: CoreClock.now) ?? CoreClock.now
        let day = charge.formatted(.dateTime.day().month(.wide).year().locale(LanguageSettings.shared.locale)).unbroken
        var text = T("paywall.terms", day, offer.price.unbroken, offer.period)
        let reminderDay = Reminders.trialReminderDay(trialDays: offer.trialDays)
        guard offer.trialDays > 1 else { return text }
        switch promise {
        case .sure: text += " " + coreText("paywall.trialNote", reminderDay)
        case .ifAllowed: text += " " + coreText("paywall.trialNote.ask", reminderDay)
        case .none: break
        }
        return text
    }

    @ViewBuilder
    private var links: some View {
        link(T("paywall.link.restore")) { restore() }.disabled(isRestoring)
        link(T("paywall.link.terms")) { openURL(core.config.legal.terms) }
        link(coreText("paywall.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).lineLimit(1).fixedSize().frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            isRestoring = false
            switch outcome {
            case .restored: Haptics.success()
            case .cancelled: break
            case .notFound:
                notice = Notice(title: coreText("paywall.restore.none.title"), message: coreText("paywall.restore.none.message"))
            case .unreachable:
                notice = Notice(title: coreText("paywall.restore"), message: coreText("paywall.restore.unreachable"))
            }
        }
    }

    private func buy(_ offer: Offer) {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard !isSample, let product = core.purchases.products.first(where: { $0.id == offer.id }) else { return }
        isBuying = true
        Task { @MainActor in
            defer { isBuying = false }
            do {
                switch try await core.purchases.purchase(product) {
                case .active:
                    Haptics.success()
                    if offer.trialDays > 1, await Reminders.requestPermission() {
                        await Reminders.scheduleOnce(id: "core.trial", afterDays: Reminders.trialReminderDay(trialDays: offer.trialDays), hour: 10,
                                                     title: core.config.displayName, body: coreText("trial.notification"))
                    }
                    onClose()
                case .pending:
                    notice = Notice(title: coreText("paywall.pending.title"), message: coreText("paywall.pending.message"))
                case .cancelled:
                    break
                }
            } catch {
                notice = Notice(title: coreText("paywall.error.title"), message: error.localizedDescription)
            }
        }
    }
}

/// Oberer Teil eines Blatts, das unter dem Maßband liegt.
private struct PaywallPaper: View {
    let doc: BillingDocument
    let company: Company
    let isExample: Bool

    var body: some View {
        let items = doc.items.filter { !$0.isSuggestion }.prefix(2)
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(company.party.name.isEmpty ? doc.customer.name : company.party.name).font(.appFixed(16, .bold)).lineLimit(1)
                Spacer(minLength: 8)
                if isExample { Text(T("paper.example")).font(.appFixed(12)).foregroundStyle(Palette.muted) }
            }
            Text(doc.customer.name).font(.appFixed(12, .medium)).lineLimit(1).padding(.top, 14)
            HStack(alignment: .firstTextBaseline) {
                Text(DocumentPDF.title(doc)).font(.appFixed(20, .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                Spacer(minLength: 8)
                Text(doc.number).font(.appFixed(13)).foregroundStyle(Palette.muted).lineLimit(1)
            }
            .padding(.top, 10)
            Rectangle().fill(Palette.ink).frame(height: 1.2).padding(.top, 8)
            ForEach(Array(items)) { item in
                HStack(alignment: .firstTextBaseline) {
                    Text(item.title).lineLimit(1)
                    Spacer(minLength: 8)
                    Text(Money.germanText(item.netCents)).monospacedDigit()
                }
                .font(.appFixed(12))
                .padding(.top, 7)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 226)
        .paperSurface(marks: false)
    }
}
