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
                Text(T("paywall.headline")).font(Typo.title).foregroundStyle(Palette.ink)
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

    private enum Cell {
        case text(String), yes
    }

    private var comparison: some View {
        let rows: [(title: String, free: Cell, full: Cell)] = [
            (T("access.papers"), .text("\(DocStore.freeDocuments)"), .text(T("access.unlimited"))),
            (T("access.binders"), .text(T("access.family")), .text(T("access.all"))),
            (T("access.basics"), .yes, .yes),
            (T("access.clean"), .yes, .yes)
        ]
        return VStack(spacing: 0) {
            if !isLarge {
                HStack(spacing: 0) {
                    Spacer(minLength: 0)
                    Text(T("access.free")).foregroundStyle(Palette.sub).frame(width: 76)
                    Text(T("me.voll")).foregroundStyle(Palette.ink).frame(width: 84)
                }
                .font(Typo.text(14, .semibold, .subheadline))
                .lineLimit(1).minimumScaleFactor(0.7)
                .padding(.vertical, 10)
                .accessibilityHidden(true)
            }
            ForEach(Array(rows.enumerated()), id: \.offset) { i, row in
                Group {
                    if isLarge {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(row.title).font(Typo.text(16, .medium)).foregroundStyle(Palette.ink)
                            Text(T("access.free") + ": " + spoken(row.free) + " · " + T("me.voll") + ": " + spoken(row.full))
                                .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    } else {
                        HStack(spacing: 0) {
                            Text(row.title).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 8)
                            cell(row.free, Palette.sub).frame(width: 76)
                            cell(row.full, Palette.ink).frame(width: 84)
                        }
                    }
                }
                .padding(.vertical, 11)
                .overlay(alignment: .top) {
                    if i > 0 || !isLarge { Rectangle().fill(Palette.hair).frame(height: 1) }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(row.title + ". " + T("access.free") + ": " + spoken(row.free) + ". " + T("me.voll") + ": " + spoken(row.full))
            }
        }
        .padding(.leading, 16).padding(.trailing, isLarge ? 16 : 6)
        .surfaceBox()
    }

    @ViewBuilder private func cell(_ value: Cell, _ color: Color) -> some View {
        switch value {
        case .text(let s):
            Text(s).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(color)
                .lineLimit(2).multilineTextAlignment(.center).minimumScaleFactor(0.7)
        case .yes:
            GlyphView(glyph: .check, size: 18, weight: 2).foregroundStyle(color)
        }
    }

    private func spoken(_ value: Cell) -> String {
        switch value {
        case .text(let s): return s
        case .yes: return T("access.included")
        }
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
        let price = VStack(alignment: isLarge ? .leading : .trailing, spacing: 0) {
            Text(offer.price).font(Typo.text(18, .semibold).monospacedDigit()).foregroundStyle(Palette.ink)
            Text(isYear ? T("access.perYear") : T("access.once")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.sub)
        }
        return Button {
            Haptics.tick()
            chosen = offer.kind
        } label: {
            HStack(spacing: 12) {
                Image(systemName: on ? "largecircle.fill.circle" : "circle").font(.system(size: 21))
                    .foregroundStyle(on ? Palette.tab : Palette.sub)
                VStack(alignment: .leading, spacing: 2) {
                    Text(isYear ? T("access.yearly") : T("access.lifetime")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                    Text(isYear ? T("access.yearly.detail") : T("access.lifetime.detail"))
                        .font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.sub)
                    if isLarge { price.padding(.top, 4) }
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                if !isLarge { price.fixedSize() }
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

    private var buyButton: some View {
        Button { Task { await buy() } } label: {
            if isBuying {
                ProgressView().tint(Palette.onTab)
            } else {
                Text(buyTitle).lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.center)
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
                Text((AccessOffer.isSample ? T("access.sample") + " " : "")
                     + (selected.kind == .yearly ? T("access.fine.yearly", selected.price) : T("access.fine.lifetime")))
                    .font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.sub)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 6) {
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
            notice = Notice(title: T("access.error"), message: error.localizedDescription)
        }
    }

    private func restore() async {
        isRestoring = true
        defer { isRestoring = false }
        if await core.purchases.restore() {
            Haptics.success()
        } else {
            notice = Notice(title: T("access.none.title"), message: T("access.none.body"))
        }
    }
}
