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

/// Bezahlseite „Voll“ als das, was die App den ganzen Tag liest: ein Papier. Was „Voll“ bringt, was gratis bleibt, die beiden
/// Käufe zum Ankreuzen und die Bedingung des gewählten Kaufs in der violetten Klammer, wie jede andere Frist. Unten in der
/// Mappe fest der Kaufknopf und die Verweise. Kauf und Wiederherstellen laufen über `Purchases` des Kerns; die Texte
/// folgen der in Folenda gewählten Sprache.
struct FullAccessView: View {
    let onClose: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var chosen: AccessOffer.Kind = .yearly
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: Notice?

    /// Die Klammer rastet um die Bedingung ein, auch nach jedem Wechsel des Kaufs.
    @State private var closed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
                offerSheet.padding(.top, 18)
                if isLarge { links.padding(.top, 16) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20).padding(.top, 4).padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark").font(.system(size: 18, weight: .medium)).foregroundStyle(Palette.quiet)
                        .frame(width: 44, height: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
                Spacer()
            }
            .padding(.horizontal, 20).padding(.vertical, 8)
            .background(Palette.paper)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 2) {
                buyButton
                if !isLarge { links }
            }
            .padding(.horizontal, 20).padding(.top, 18).padding(.bottom, isLarge ? 10 : 0)
            .background {
                UnevenRoundedRectangle(topLeadingRadius: 14, topTrailingRadius: 14, style: .continuous)
                    .fill(Palette.folderFront)
                    .ignoresSafeArea(edges: .bottom)
            }
        }
        .background(Palette.paper.ignoresSafeArea())
        .task { await core.purchases.loadProducts() }
        .onAppear(perform: snap)
        .onChange(of: core.purchases.hasAccess) { _, has in if has { onClose() } }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }),
               presenting: notice) { _ in Button(T("common.close"), role: .cancel) {} } message: { Text($0.message) }
    }

    // MARK: Das Papier

    private var offerSheet: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(AppBrand.displayName + " " + T("me.voll")).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.sheetInk)
                .accessibilityAddTraits(.isHeader)
            Rectangle().fill(Palette.sheetInk).frame(height: 2).padding(.top, 10)
            Text(T("access.sheet.full")).font(Typo.text(17, .medium)).foregroundStyle(Palette.sheetInk)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
            Text(T("access.sheet.free", DocStore.freeDocuments)).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sheetSub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            plans.padding(.top, 12)
            if let selected { condition(selected).padding(.top, 14) }
        }
        .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.sheet)
        .paperSheet()
    }

    /// Bedingung des gewählten Kaufs, in der Klammer.
    private func condition(_ offer: AccessOffer) -> some View {
        Text(fineText(offer))
            .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sheetInk)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16).padding(.vertical, 9)
            .bracketed(closed: closed)
            .padding(.horizontal, -8)
    }

    private func snap() {
        guard !reduceMotion else {
            closed = true
            return
        }
        closed = false
        withAnimation(.easeOut(duration: 0.3).delay(0.12)) { closed = true }
    }

    // MARK: Käufe

    @ViewBuilder private var plans: some View {
        if offers.isEmpty {
            VStack(spacing: 10) {
                if core.purchases.isLoading {
                    ProgressView().tint(Palette.sheetSub).padding(12)
                } else {
                    Text(T("access.unavailable")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sheetSub)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("store.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(.slabOutline)
                    if core.purchases.canUseDeveloperUnlock {
                        Button(T("access.testUnlock")) { core.purchases.setDeveloperUnlock(true) }
                            .font(Typo.text(14, .medium, .footnote)).foregroundStyle(Palette.sheetSub)
                            .frame(minHeight: 44)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        } else {
            VStack(spacing: 0) {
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
            guard chosen != offer.kind else { return }
            chosen = offer.kind
            snap()
        } label: {
            HStack(alignment: .top, spacing: 12) {
                tickBox(on)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(Typo.fitting(title, 17, inset: 116)).foregroundStyle(Palette.sheetInk)
                    Text(detail).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sheetSub)
                    if isLarge { priceBlock(offer).padding(.top, 4) }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                if !isLarge { priceBlock(offer).fixedSize() }
            }
            .padding(.vertical, 9)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityIdentifier("plan-" + offer.id)
    }

    /// Kästchen wie auf einem Formular, mit einem Kreuz von Hand.
    private func tickBox(_ on: Bool) -> some View {
        RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(Palette.sheetInk, lineWidth: 1.6)
            .frame(width: 22, height: 22)
            .overlay {
                if on {
                    Path { p in
                        p.move(to: CGPoint(x: 3, y: 4))
                        p.addLine(to: CGPoint(x: 23, y: 21))
                        p.move(to: CGPoint(x: 22, y: 1))
                        p.addLine(to: CGPoint(x: 2, y: 22))
                    }
                    .stroke(Palette.mark, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                }
            }
            .accessibilityHidden(true)
    }

    private func priceBlock(_ offer: AccessOffer) -> some View {
        VStack(alignment: isLarge ? .leading : .trailing, spacing: 1) {
            Text(offer.price).font(Typo.text(18, .semibold).monospacedDigit()).foregroundStyle(Palette.sheetInk)
            Text(offer.kind == .yearly ? T("access.perYear") : T("access.once"))
                .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sheetSub)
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

    /// Eine Zeile Verweise (Tippfläche 44 pt).
    private var links: some View {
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
        .font(Typo.text(12, .medium, .caption)).foregroundStyle(isLarge ? Palette.quiet : Palette.folderSub)
        .buttonStyle(.plain)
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
