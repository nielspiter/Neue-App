import SwiftUI
import StoreKit
import PhotoCore

/// Ein Angebot auf der Bezahlseite, Betrag und Kauf kommen von Apple.
struct AccessOffer: Identifiable {
    enum Kind: String { case yearly, lifetime }
    let kind: Kind
    /// Betrag, den Apple abbucht, fertig formatiert.
    let price: String
    /// Gratis-Tage, falls bei Apple welche eingestellt sind (geplant sind keine).
    var trialDays = 0
    var product: Product?
    var id: String { kind.rawValue }

    @MainActor
    static func current(_ purchases: Purchases) -> [AccessOffer] {
        #if DEBUG
        // Nur für Bildschirmfotos der CI: Der Simulator bekommt von Apple keine Preise. Steht dann auch so auf der Seite.
        if isSample {
            return [AccessOffer(kind: .yearly, price: AppRecipe.config.subscriptions.sampleYearlyPrice.money()),
                    AccessOffer(kind: .lifetime, price: 19.99.money())]
        }
        #endif
        var out: [AccessOffer] = []
        // „Pro Jahr“ steht nur da, wenn das Abo bei Apple wirklich ein Jahr läuft.
        if let p = purchases.yearly, let period = p.subscription?.subscriptionPeriod, period.unit == .year, period.value == 1 {
            out.append(AccessOffer(kind: .yearly, price: p.displayPrice, trialDays: purchases.trialDays(for: p), product: p))
        }
        if let p = purchases.lifetime { out.append(AccessOffer(kind: .lifetime, price: p.displayPrice, product: p)) }
        return out
    }

    static var isSample: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "showPaywall")
        #else
        return false
        #endif
    }
}

/// Hinweis nach „Wiederherstellen“. Nur wenn Apple geantwortet hat, steht da, dass es keinen Kauf gibt.
struct RestoreNotice: Equatable {
    let title: String
    let message: String

    /// `nil`: abgebrochen, also Absicht und kein Hinweis.
    static func make(_ outcome: Purchases.RestoreOutcome) -> RestoreNotice? {
        switch outcome {
        case .restored: return RestoreNotice(title: T("me.vollActive"), message: "")
        case .notFound: return RestoreNotice(title: T("access.none.title"), message: T("access.none.body"))
        case .unreachable: return RestoreNotice(title: T("access.unreachable.title"), message: T("access.unreachable.body"))
        case .cancelled: return nil
        }
    }
}

/// Bezahlseite „Voll“: oben der Vergleich Gratis/Voll (was gratis bleibt, steht gleich daneben), darunter die beiden Käufe mit
/// ihrem Preis, unten fest Kaufknopf, Bedingungen und eine Zeile Verweise. Kauf und Wiederherstellen laufen über
/// `Purchases` des Kerns; die Texte folgen der in Folenda gewählten Sprache.
struct FullAccessView: View {
    let onClose: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var chosen: AccessOffer.Kind = .yearly
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: Notice?

    private struct Notice {
        let title: String
        let message: String
    }

    private var offers: [AccessOffer] { AccessOffer.current(core.purchases) }
    private var selected: AccessOffer? { offers.first { $0.kind == chosen } ?? offers.first }
    /// Bei großer Schrift bleibt unten nur der Kaufknopf fest, der Rest scrollt mit.
    private var isLarge: Bool { typeSize >= .xxLarge }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("paywall.headline")).font(Typo.title(for: T("paywall.headline"))).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                comparison.padding(.top, 18)
                plans.padding(.top, 16)
                if isLarge { terms.padding(.top, 16) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20).padding(.top, 4).padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark").font(.system(size: 15, weight: .semibold)).foregroundStyle(Palette.quiet)
                        .frame(width: 44, height: 44)
                        .background(Palette.card, in: Circle())
                        .overlay(Circle().stroke(Palette.hair, lineWidth: 1))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
                Spacer()
            }
            .padding(.horizontal, 20).padding(.vertical, 8)
            .background(Palette.paper)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 6) {
                buyButton
                if !isLarge { terms }
            }
            .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, isLarge ? 10 : 0)
            .background(Palette.paper)
            .overlay(alignment: .top) { Rectangle().fill(Palette.hair).frame(height: 1) }
        }
        .background(Palette.paper.ignoresSafeArea())
        .task { await core.purchases.loadProducts() }
        .onChange(of: core.purchases.hasAccess) { _, has in if has { onClose() } }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }),
               presenting: notice) { _ in Button(T("common.close"), role: .cancel) {} } message: { Text($0.message) }
    }

    // MARK: Vergleich

    fileprivate enum Cell {
        case text(String), yes

        /// Für VoiceOver und die gestapelte Fassung.
        var spoken: String {
            switch self {
            case .text(let s): return s
            case .yes: return T("access.included")
            }
        }
    }

    fileprivate struct Row: Identifiable {
        let id: Int
        let title: String
        let free: Cell
        let full: Cell

        var freeLine: String { T("access.free") + ": " + free.spoken }
        var fullLine: String { T("me.voll") + ": " + full.spoken }
        /// „Gratis: 15, Voll: ohne Limit“.
        var values: String { [freeLine, fullLine].joined(separator: ", ") }
    }

    private var rows: [Row] {
        [Row(id: 0, title: T("access.papers"), free: .text(String(DocStore.freeDocuments)), full: .text(T("access.unlimited"))),
         Row(id: 1, title: T("access.binders"), free: .text(T("access.family")), full: .text(T("access.all"))),
         Row(id: 2, title: T("access.basics"), free: .yes, full: .yes),
         Row(id: 3, title: T("access.clean"), free: .yes, full: .yes)]
    }

    private var comparison: some View {
        VStack(spacing: 0) {
            if !isLarge { comparisonHead }
            ForEach(rows) { row in
                ComparisonRow(row: row, stacked: isLarge)
                    .overlay(alignment: .top) {
                        if row.id > 0 || !isLarge { Rectangle().fill(Palette.hair).frame(height: 1) }
                    }
            }
        }
        .padding(.horizontal, 16)
        .surfaceBox()
    }

    private var comparisonHead: some View {
        HStack(spacing: 0) {
            Spacer(minLength: 0)
            Text(T("access.free")).foregroundStyle(Palette.sub).frame(width: 72)
            Text(T("me.voll")).foregroundStyle(Palette.ink).frame(width: 78)
        }
        .font(Typo.text(14, .semibold, .subheadline))
        .lineLimit(1).minimumScaleFactor(0.7)
        .padding(.vertical, 10)
        .accessibilityHidden(true)
    }

    // MARK: Käufe

    @ViewBuilder private var plans: some View {
        if offers.isEmpty {
            VStack(spacing: 10) {
                if core.purchases.isLoading {
                    ProgressView().tint(Palette.quiet).padding(12)
                } else {
                    Text(T("access.unavailable")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("store.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(.slabOutline)
                    if core.purchases.canUseDeveloperUnlock {
                        Button(T("access.testUnlock")) { core.purchases.setDeveloperUnlock(true) }
                            .font(Typo.text(14, .medium, .footnote)).foregroundStyle(Palette.quiet)
                            .frame(minHeight: 44)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        } else {
            VStack(spacing: 10) {
                ForEach(offers) { offer in planRow(offer) }
            }
        }
    }

    private func planRow(_ offer: AccessOffer) -> some View {
        let on = offer.kind == selected?.kind
        let isYear = offer.kind == .yearly
        let title: String = isYear ? T("access.yearly") : T("access.lifetime")
        let detail: String = isYear ? T("access.yearly.detail") : T("access.lifetime.detail")
        return Button {
            Haptics.tick()
            chosen = offer.kind
        } label: {
            HStack(spacing: 12) {
                Image(systemName: on ? "largecircle.fill.circle" : "circle").font(.system(size: 21))
                    .foregroundStyle(on ? Palette.tab : Palette.sub)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Typo.fitting(title, 17, inset: 116)).foregroundStyle(Palette.ink)
                    Text(detail).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    if isLarge { priceBlock(offer).padding(.top, 4) }
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                if !isLarge { priceBlock(offer).fixedSize() }
            }
            .padding(.horizontal, 16).padding(.vertical, 13)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(on ? Palette.tab : Palette.hair, lineWidth: on ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func priceBlock(_ offer: AccessOffer) -> some View {
        VStack(alignment: isLarge ? .leading : .trailing, spacing: 0) {
            Text(offer.price).font(Typo.text(18, .semibold).monospacedDigit()).foregroundStyle(Palette.ink)
            Text(offer.kind == .yearly ? T("access.perYear") : T("access.once"))
                .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
        }
    }

    private var buyButton: some View {
        Button { Task { await buy() } } label: {
            if isBuying {
                ProgressView().tint(Palette.onTab)
            } else {
                Text(buyTitle).font(Typo.capped(17, limit: 23, .semibold, .headline))
                    .lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.center)
            }
        }
        .buttonStyle(.slab)
        .disabled(selected == nil || isBuying)
        .accessibilityIdentifier("buyButton")
    }

    private var buyTitle: String {
        guard let selected else { return T("me.voll") }
        if selected.kind == .lifetime { return T("access.buyOnce", selected.price) }
        return selected.trialDays > 0 ? T("access.try", selected.trialDays, selected.price) : T("access.subscribe", selected.price)
    }

    /// Bedingungen des gewählten Kaufs und eine Zeile Verweise (Tippfläche 44 pt).
    private var terms: some View {
        VStack(spacing: 0) {
            if let selected {
                Text(fineText(selected))
                    .font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.sub)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    restoreLink
                    Text("·").accessibilityHidden(true)
                    termsLink
                    Text("·").accessibilityHidden(true)
                    privacyLink
                }
                VStack(spacing: 0) {
                    restoreLink
                    termsLink
                    privacyLink
                }
            }
            .font(Typo.text(11, .medium, .caption2)).foregroundStyle(Palette.quiet)
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity)
    }

    private func fineText(_ offer: AccessOffer) -> String {
        let fine: String = offer.kind == .yearly ? T("access.fine.yearly", offer.price) : T("access.fine.lifetime")
        return AccessOffer.isSample ? T("access.sample") + " " + fine : fine
    }

    private func linkLabel(_ title: String) -> some View {
        Text(title).lineLimit(1).fixedSize().padding(.horizontal, 10).frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
    }

    private var restoreLink: some View {
        Button { Task { await restore() } } label: { linkLabel(T("access.restore")) }.disabled(isRestoring)
    }

    private var termsLink: some View { Button { openURL(core.config.legal.terms) } label: { linkLabel(T("access.terms")) } }

    private var privacyLink: some View { Button { openURL(core.config.legal.privacy) } label: { linkLabel(T("access.privacy")) } }

    // MARK: Kauf

    private func buy() async {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard let product = selected?.product else { return }
        isBuying = true
        defer { isBuying = false }
        do {
            switch try await core.purchases.purchase(product) {
            case .active:
                Haptics.success()
                onClose()
            case .pending:
                notice = Notice(title: T("access.pending.title"), message: T("access.pending.body"))
            case .cancelled:
                break
            }
        } catch {
            notice = Notice(title: T("access.error"), message: T("access.error.body"))
        }
    }

    private func restore() async {
        isRestoring = true
        defer { isRestoring = false }
        let outcome = await core.purchases.restorePurchases()
        if outcome == .restored {
            Haptics.success()
            onClose()
        } else if let info = RestoreNotice.make(outcome) {
            notice = Notice(title: info.title, message: info.message)
        }
    }
}

/// Eine Zeile des Vergleichs: Leistung, Wert gratis, Wert mit „Voll“. Bei großer Schrift stehen die Werte darunter.
private struct ComparisonRow: View {
    let row: FullAccessView.Row
    let stacked: Bool

    var body: some View {
        content
            .padding(.vertical, 11)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(row.title)
            .accessibilityValue(row.values)
    }

    @ViewBuilder private var content: some View {
        if stacked {
            VStack(alignment: .leading, spacing: 2) {
                Text(row.title).font(Typo.fitting(row.title, 16, .medium, inset: 72)).foregroundStyle(Palette.ink)
                Text(row.freeLine).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                Text(row.fullLine).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(spacing: 0) {
                Text(row.title).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                cell(row.free, Palette.sub).frame(width: 72)
                cell(row.full, Palette.ink).frame(width: 78)
            }
        }
    }

    @ViewBuilder private func cell(_ value: FullAccessView.Cell, _ color: Color) -> some View {
        switch value {
        case .text(let s):
            Text(s).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(color)
                .lineLimit(2).multilineTextAlignment(.center).minimumScaleFactor(0.7)
        case .yes:
            GlyphView(glyph: .check, size: 18, weight: 2).foregroundStyle(color)
        }
    }
}
