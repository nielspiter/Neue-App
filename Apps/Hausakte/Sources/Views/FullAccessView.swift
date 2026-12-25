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

/// Bezahlseite „Voll“: die eigenen Papiere auf den fünfzehn Gratis-Plätzen, dahinter der sechzehnte ohne Ende. Darunter, was „Voll“
/// bringt und was gratis bleibt, die beiden Käufe und die Bedingung des gewählten. Bei sehr großer Schrift stehen die Preise ganz
/// oben und alles scrollt mit, auch der Kaufknopf. Kauf und Wiederherstellen laufen über `Purchases` des Kerns; die Texte folgen
/// der in Folenda gewählten Sprache.
struct FullAccessView: View {
    let onClose: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(DocStore.self) private var store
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
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            closeBar
            if isLarge {
                rolling { largePage }
            } else {
                // Passt die Seite nicht (lange Sprachen, kleine iPhones), rücken die Plätze in eine Reihe; erst danach rollt sie.
                ViewThatFits(in: .vertical) {
                    padded { page(isCompact: false) }
                    padded { page(isCompact: true) }
                    rolling { page(isCompact: true) }
                }
                .frame(maxHeight: .infinity, alignment: .top)
            }
        }
        .bottomButton(isPinned: !isLarge) {
            VStack(spacing: 0) {
                // Die Bedingung steht immer ganz da, direkt über dem Knopf.
                condition.frame(maxWidth: .infinity, alignment: .leading).padding(.bottom, 12)
                buyButton
                links
            }
        }
        .background(Palette.paper.ignoresSafeArea())
        .task { await core.purchases.loadProducts() }
        .onChange(of: core.purchases.hasAccess) { _, has in if has { onClose() } }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }),
               presenting: notice) { _ in Button(T("common.close"), role: .cancel) {} } message: { Text($0.message) }
    }

    private var headline: some View {
        Text(T("paywall.headline")).font(Typo.title(for: T("paywall.headline"))).tracking(-0.5).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private func page(isCompact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            headline
            places(isCompact: isCompact).padding(.top, isCompact ? 16 : 20)
            benefits.padding(.top, isCompact ? 18 : 24)
            plans.padding(.top, isCompact ? 18 : 24)
        }
    }

    private var largePage: some View {
        VStack(alignment: .leading, spacing: 0) {
            headline
            plans.padding(.top, 18)
            buyButton.padding(.top, 18)
            condition.padding(.top, 14)
            benefits.padding(.top, 24)
            linkRows.padding(.top, 24)
        }
    }

    private func padded<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 16)
    }

    private func rolling<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        ScrollView { padded(content) }
            .scrollBounceBehavior(.basedOnSize)
            // Nur für Bildschirmfotos der CI: `-shotScreen bezahlunten` zeigt das Ende der Seite.
            .defaultScrollAnchor(UserDefaults.standard.string(forKey: "shotScreen") == "bezahlunten" ? .bottom : nil)
    }

    private var closeBar: some View {
        HStack {
            Button(action: onClose) {
                GlyphView(glyph: .close, size: isLarge ? 34 : 24, weight: 2).foregroundStyle(Palette.quiet)
                    .frame(width: 44, height: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
            Spacer()
        }
        .padding(.horizontal, 20).padding(.vertical, 8)
        .background(Palette.paper)
        // Bei sehr großer Schrift rollt die Seite darunter durch: klare Kante statt abgeschnittener Karte.
        .overlay(alignment: .bottom) { if isLarge { Hairline() } }
    }

    // MARK: Plätze

    /// Zwei Reihen zu acht, eng in einer Reihe: abgelegte Papiere, freie Plätze, zuletzt „ohne Ende“.
    private func places(isCompact: Bool) -> some View {
        let perRow = isCompact ? DocStore.freeDocuments + 1 : 8
        let gap: CGFloat = isCompact ? 5 : 9
        let width = ((Typo.contentWidth - CGFloat(perRow - 1) * gap) / CGFloat(perRow)).rounded(.down)
        let filed = store.docs.count, free = max(0, DocStore.freeDocuments - filed)
        let rows = Array(stride(from: 0, through: DocStore.freeDocuments, by: perRow))
        return VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: gap) {
                ForEach(rows, id: \.self) { start in
                    HStack(spacing: gap) {
                        ForEach(start...min(start + perRow - 1, DocStore.freeDocuments), id: \.self) { i in place(i, width: width, isCompact: isCompact) }
                    }
                }
            }
            .accessibilityHidden(true)
            Text(Self.strongNumbers(T("paywall.places", filed, free))).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.quiet)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Ein Platz: abgelegt, noch frei oder (der letzte) „ohne Ende“.
    @ViewBuilder private func place(_ i: Int, width: CGFloat, isCompact: Bool) -> some View {
        if i == DocStore.freeDocuments {
            Image(systemName: "infinity").font(.system(size: isCompact ? 10 : 20, weight: isCompact ? .bold : .medium)).foregroundStyle(Palette.onTab)
                .frame(width: width, height: width * Paper.ratio)
                .background(Palette.tab, in: RoundedRectangle(cornerRadius: isCompact ? 1.5 : 3, style: .continuous))
        } else if store.docs.indices.contains(i) {
            PageMini(url: store.pdfURL(for: store.docs[i]), width: width, radius: isCompact ? 1.5 : 2.5)
        } else {
            PageGap(width: width, radius: isCompact ? 1.5 : 3)
        }
    }

    /// Zahlen im Satz halbfett.
    private static func strongNumbers(_ text: String) -> AttributedString {
        var out = AttributedString()
        for character in text {
            var part = AttributedString(String(character))
            if character.isNumber {
                part.font = Typo.text(15, .semibold, .subheadline)
                part.foregroundColor = Palette.ink
            }
            out += part
        }
        return out
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("access.full")).foregroundStyle(Palette.ink)
            Text(T("access.free")).foregroundStyle(Palette.quiet)
        }
        .font(Typo.text(16))
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Käufe

    @ViewBuilder private var plans: some View {
        if offers.isEmpty {
            VStack(spacing: 10) {
                if core.purchases.isLoading {
                    ProgressView().padding(12)
                } else {
                    Text(T("access.unavailable")).font(Typo.text(16)).foregroundStyle(Palette.quiet)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("store.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(.pill)
                    if core.purchases.canUseDeveloperUnlock {
                        Button { core.purchases.setDeveloperUnlock(true) } label: { QuietLabel(title: T("access.testUnlock")) }
                            .buttonStyle(.plain)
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
        let isOn = offer.kind == selected?.kind
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        return Button {
            guard chosen != offer.kind else { return }
            Haptics.tick()
            chosen = offer.kind
        } label: {
            HStack(alignment: isLarge ? .top : .center, spacing: 14) {
                RadioMark(on: isOn)
                if isLarge { stackedPlan(offer) } else { plan(offer) }
            }
            .padding(.horizontal, 16).padding(.vertical, isLarge ? 14 : 10)
            .frame(maxWidth: .infinity, minHeight: 74, alignment: .leading)
            .background(Palette.card, in: shape)
            .overlay(shape.strokeBorder(isOn ? Palette.ink : Palette.hair, lineWidth: isOn ? 2 : 1))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityIdentifier("plan-" + offer.id)
    }

    private func name(_ offer: AccessOffer) -> String { offer.kind == .yearly ? T("access.yearly") : T("access.lifetime") }
    private func detail(_ offer: AccessOffer) -> String { offer.kind == .yearly ? T("access.yearly.detail") : T("access.lifetime.detail") }
    private func unit(_ offer: AccessOffer) -> String { offer.kind == .yearly ? T("access.perYear") : T("access.once") }

    private func plan(_ offer: AccessOffer) -> some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 0) {
                Text(name(offer)).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                Text(detail(offer)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 0) {
                Text(offer.price).font(Typo.text(21, .medium, .title3)).foregroundStyle(Palette.ink)
                Text(unit(offer)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            }
            .fixedSize()
        }
    }

    private func stackedPlan(_ offer: AccessOffer) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(name(offer)).font(Typo.fitting(name(offer), 17, .semibold, inset: 124)).foregroundStyle(Palette.ink)
            Text(offer.price + " " + unit(offer)).font(Typo.text(17, .medium)).foregroundStyle(Palette.ink)
            Text(detail(offer)).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Bedingung des gewählten Kaufs, steht nur hier.
    @ViewBuilder private var condition: some View {
        if let selected {
            Text(fineText(selected)).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var buyButton: some View {
        Button { Task { await buy() } } label: {
            if isBuying { ProgressView() } else { Text(buyTitle) }
        }
        .buttonStyle(.slab)
        .disabled(selected == nil || isBuying)
        .accessibilityIdentifier("buyButton")
    }

    private var buyTitle: String {
        guard let selected else { return AppBrand.displayName + " " + T("me.voll") }
        if selected.kind == .lifetime { return T("access.buyOnce", selected.price) }
        return selected.trialDays > 0 ? T("access.try", selected.trialDays, selected.price) : T("access.subscribe", selected.price)
    }

    // MARK: Verweise

    /// Eine Zeile, links, Mitte und rechts; passt sie nicht, untereinander.
    private var links: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                restoreLink
                Spacer(minLength: 0)
                termsLink
                Spacer(minLength: 0)
                privacyLink
            }
            VStack(spacing: 0) {
                restoreLink
                termsLink
                privacyLink
            }
        }
        .font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.quiet)
        .buttonStyle(.plain)
    }

    private var linkRows: some View {
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            restoreLink.frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
            Hairline()
            termsLink.frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
            Hairline()
            privacyLink.frame(maxWidth: .infinity, minHeight: 66, alignment: .leading)
        }
        .font(Typo.text(16, .medium)).foregroundStyle(Palette.ink)
        .buttonStyle(.plain)
    }

    private func fineText(_ offer: AccessOffer) -> String {
        let fine: String = offer.kind == .yearly ? T("access.fine.yearly", offer.price) : T("access.fine.lifetime")
        return AccessOffer.isSample ? T("access.sample") + " " + fine : fine
    }

    private func linkLabel(_ title: String) -> some View {
        Text(title).lineLimit(1).fixedSize().frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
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
