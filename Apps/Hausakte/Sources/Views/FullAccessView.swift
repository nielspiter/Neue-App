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

    /// Was nach dem Kauf passiert: beim Abo Betrag, Zeitraum und Verlängerung, beim Einmalkauf, dass nichts weiter abgebucht wird.
    var condition: String { kind == .yearly ? T("access.fine.yearly", price) : T("access.fine.lifetime") }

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
            out.append(AccessOffer(kind: .yearly, price: p.textPrice, trialDays: purchases.trialDays(for: p), product: p))
        }
        if let p = purchases.lifetime { out.append(AccessOffer(kind: .lifetime, price: p.textPrice, product: p)) }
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

/// Bezahlseite „Voll“: höchstens fünf der eigenen Papiere als Fächer, vorn eines mit seiner Fundstelle. Darunter, was „Voll“ bringt
/// und was gratis bleibt, die beiden Käufe und die Bedingung des gewählten. Bei sehr großer Schrift stehen die Preise ganz
/// oben, Kaufknopf und Bedingung bleiben fest, der Rest rollt. Kauf und Wiederherstellen laufen über `Purchases` des Kerns; die Texte folgen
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
                largePage
            } else {
                // Passt die Seite nicht (lange Sprachen, kleine iPhones), wird der Fächer kleiner; erst danach
                // rollt der obere Teil, und beide Käufe bleiben über dem Knopf stehen.
                ViewThatFits(in: .vertical) {
                    padded { page(sheet: 150) }
                    padded { page(sheet: 134) }
                    padded { page(sheet: 116) }
                    shortPage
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

    /// `sheet`: Breite des vordersten Papiers im Fächer.
    private func page(sheet: CGFloat) -> some View {
        let isCompact = sheet < 150
        return VStack(alignment: .leading, spacing: 0) {
            headline
            fan(sheet: sheet).padding(.top, isCompact ? 8 : 12)
            benefits.padding(.top, 6)
            plans.padding(.top, isCompact ? 14 : 18)
        }
    }

    /// Kleines iPhone: Beide Käufe stehen fest, darüber rollt, was „Voll“ bringt; der Fächer beginnt unter dem ersten Ausschnitt.
    private var shortPage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                headline.padding(.horizontal, 20).padding(.top, 8)
                benefits.padding(.horizontal, 20).padding(.top, 8)
                fan(sheet: 116).padding(.top, 14).padding(.bottom, 12)
            }
            // Nur für Bildschirmfotos der CI: `-shotScreen bezahlunten` zeigt das Ende der Seite.
            .defaultScrollAnchor(UserDefaults.standard.string(forKey: "shotScreen") == "bezahlunten" ? .bottom : nil)
            plans.padding(.horizontal, 20).padding(.top, 10).padding(.bottom, 16)
        }
    }

    /// Sehr große Schrift: Titel und beide Käufe mit Betrag und Zeitraum stehen auch auf dem kleinen iPhone ganz über dem festen Fuß.
    /// Im Fuß stehen Knopf und Bedingung, also immer auch Betrag und Verlängerung.
    private var largePage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("paywall.headline")).font(Typo.capped(24, limit: 30, .semibold, .title2)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    plans.padding(.top, 12)
                }
                .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 8)
                if AccessOffer.isSample {
                    Text(T("access.sample")).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.sub)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 20).padding(.top, 8)
                }
                withFull.fixedSize(horizontal: false, vertical: true).padding(.horizontal, 20).padding(.top, 16)
                withoutFull.fixedSize(horizontal: false, vertical: true).padding(.horizontal, 20).padding(.top, 8)
                usedPlaces.fixedSize(horizontal: false, vertical: true).padding(.horizontal, 20).padding(.top, 8)
                linkRows.padding(.horizontal, 20).padding(.top, 24).padding(.bottom, 16)
            }
            // Nur für Bildschirmfotos der CI: `-shotScreen bezahlunten` zeigt das Ende der Seite.
            .defaultScrollAnchor(UserDefaults.standard.string(forKey: "shotScreen") == "bezahlunten" ? .bottom : nil)
            if let selected {
                Hairline()
                VStack(spacing: 8) {
                    buyButton
                    Text(selected.condition).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.quiet)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityIdentifier("buyCondition")
                }
                // Der Fuß bekommt immer seine volle Höhe, nur der Teil darüber rollt.
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20).padding(.top, 10).padding(.bottom, 8)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func padded<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, 16)
    }

    private var closeBar: some View {
        HStack {
            Button(action: onClose) { RoundLabel(glyph: .close) }
            .buttonStyle(.plain)
            .accessibilityLabel(T("common.close"))
            Spacer()
        }
        .padding(.horizontal, 20).padding(.top, 8).padding(.bottom, isLarge ? 8 : 2)
        .background(Palette.paper)
        // Bei sehr großer Schrift rollt die Seite darunter durch: klare Kante statt abgeschnittener Karte.
        .overlay(alignment: .bottom) { if isLarge { Hairline() } }
    }

    // MARK: Papiere

    /// Die eigenen Papiere, das neueste mit Fundstelle vorn. Unter drei wäre das kein Fächer: Dann stehen Beispiele da, so benannt.
    private var papers: (front: PaperFan.Front, others: [PaperSource], isSample: Bool) {
        let docs = store.docs.sorted { $0.created > $1.created }
        guard docs.count >= 3 else {
            let others: [DemoPaper.Kind] = [.contents, .receipt, .carInsurance, .livingWill]
            return (PaperFan.Front(source: SamplePapers.source(.liability), quote: DemoPaper.quote(.liability)),
                    others.map { SamplePapers.source($0) }, true)
        }
        let front = docs.first { $0.deadline?.quote != nil && ($0.deadline?.page ?? 1) == 1 } ?? docs[0]
        let others = docs.filter { $0.id != front.id }.prefix(docs.count >= 5 ? 4 : 2)
        return (PaperFan.Front(source: .file(store.pdfURL(for: front)), quote: (front.deadline?.page ?? 1) == 1 ? front.deadline?.quote : nil),
                others.map { PaperSource.file(store.pdfURL(for: $0)) }, false)
    }

    private func fan(sheet: CGFloat) -> some View {
        let papers = self.papers
        return VStack(spacing: 4) {
            PaperFan(front: papers.front, others: papers.others, sheet: sheet, height: sheet == 150 ? 214 : (sheet * 1.38).rounded())
            if papers.isSample {
                Text(T("common.sample")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.sub)
            }
        }
        .frame(maxWidth: .infinity)
    }

    /// Was „Voll“ bringt und was ohne Kauf bleibt. Sind die Gratis-Plätze voll, steht das dabei, denn deshalb öffnet sich die Seite.
    private var benefits: some View {
        VStack(alignment: .leading, spacing: 8) {
            withFull
            withoutFull
            usedPlaces
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var withFull: Text { line(T("access.with.title"), T("access.full"), Palette.ink) }
    private var withoutFull: Text { line(T("access.free.title"), T("access.free", DocStore.freeDocuments), Palette.quiet) }

    @ViewBuilder private var usedPlaces: some View {
        if store.docs.count >= DocStore.freeDocuments {
            Text(T("paywall.places", store.docs.count, 0)).font(Typo.text(16, .medium)).foregroundStyle(Palette.ink)
        }
    }

    private func line(_ title: String, _ text: String, _ color: Color) -> Text {
        Text(title + " ").font(Typo.text(16, .semibold)).foregroundColor(Palette.ink) + Text(text).font(Typo.text(16)).foregroundColor(color)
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
            .padding(.horizontal, 16).padding(.vertical, isLarge ? 8 : 10)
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

    /// Name und voller Preis mit Zeitraum, je eine Zeile. „Jederzeit kündbar“ steht sinngemäß in der festen Bedingung am Knopf.
    private func stackedPlan(_ offer: AccessOffer) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(name(offer)).font(Typo.text(17, .semibold))
            Text(offer.price + " " + unit(offer)).font(Typo.text(17, .medium))
        }
        .foregroundStyle(Palette.ink)
        .lineLimit(1)
        .minimumScaleFactor(0.6)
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
        AccessOffer.isSample ? T("access.sample") + " " + offer.condition : offer.condition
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
