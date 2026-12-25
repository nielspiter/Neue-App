import SwiftUI
import StoreKit
import PhotoCore

/// Bezahlseite: die eigenen Dokumente auf der Skala (1, 2, 3 ohne Abo, dann ohne Ende). Darunter ein Satz, zwei
/// Preiszeilen, ein Knopf. Preise und Testzeit kommen immer von Apple; ohne Antwort steht keiner da.
/// Bei sehr großer Schrift stehen die Preise zuerst, und über dem festen Knopf steht, was er kostet.
struct MetrivaPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(BillingStore.self) private var store
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var bodySize: CGFloat = 17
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

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    /// Sehr große Schrift: groß, aber so, dass beide Preise ohne Rollen zu sehen sind.
    private var planFont: CGFloat { min(bodySize, 40) }

    var body: some View {
        VStack(spacing: 0) {
            titleBar
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isLarge { largeContent } else { content }
                }
                .padding(.bottom, 20)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(Palette.canvas.ignoresSafeArea())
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

    private var titleBar: some View {
        ZStack {
            if !isLarge { Text(T("more.plus")).font(.app(.headline)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader) }
            HStack {
                Spacer()
                Button {
                    Haptics.tap()
                    onClose()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: isLarge ? 24 : 18, weight: .medium))
                        .foregroundStyle(Palette.ink)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
            }
            .padding(.trailing, 10)
        }
        .frame(height: 48)
    }

    @ViewBuilder
    private var content: some View {
        DocumentCount(papers: papers).padding(.top, 8)
        VStack(alignment: .leading, spacing: 0) {
            headline(.app(.largeTitle, .semibold))
            sentence.padding(.top, 8)
            plans.padding(.top, 14)
            if typeSize >= .xxLarge { smallPrint.padding(.top, 16) }
        }
        .padding(.horizontal, 20)
        .padding(.top, 26)
    }

    /// Zuerst Titel und beide Preise, dann die Skala, der Satz, die Bedingungen und die Verweise als Zeilen.
    @ViewBuilder
    private var largeContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            headline(.appFixed(max(34, planFont + 2), .semibold))
            plans.padding(.top, 14)
        }
        .padding(.horizontal, 20)
        DocumentCount(papers: papers).padding(.top, 28)
        VStack(alignment: .leading, spacing: 20) {
            sentence
            if let offer = selected {
                Text(terms(offer)).font(.app(.body)).foregroundStyle(Palette.muted)
            }
            if isSample { Text(coreText("paywall.fine.sample")).font(.app(.footnote)).foregroundStyle(Palette.muted) }
            VStack(alignment: .leading, spacing: 0) {
                largeLink(T("paywall.link.restore")) { restore() }.disabled(isRestoring)
                largeLink(T("paywall.link.terms")) { openURL(core.config.legal.terms) }
                largeLink(coreText("paywall.privacy")) { openURL(core.config.legal.privacy) }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
    }

    private func headline(_ font: Font) -> some View {
        Text(T("paywall.title"))
            .font(font)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private var sentence: some View {
        Text(T("paywall.line"))
            .font(.app(isLarge ? .body : .subheadline))
            .foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func largeLink(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(.app(.body)).foregroundStyle(Palette.ink).padding(.vertical, 12).frame(minHeight: 44)
                Hairline()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Die ersten drei eigenen Dokumente; wer weniger hat, sieht Beispiele (so benannt).
    private var papers: [DocumentCount.Paper] {
        let own = store.firstDocuments(NewDocument.freeDocuments)
        if own.count == NewDocument.freeDocuments {
            return own.map { DocumentCount.Paper(doc: $0, company: store.issuer(for: $0), isExample: false) }
        }
        let sample = SampleData.starter()
        return sample.documents.map { DocumentCount.Paper(doc: $0, company: sample.company, isExample: true) }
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
                Hairline()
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
                HStack(alignment: isLarge ? .top : .center, spacing: 14) {
                    Circle()
                        .strokeBorder(isOn ? Palette.button : Palette.faint, lineWidth: isOn ? 7 : 1.5)
                        .frame(width: 22, height: 22)
                        .padding(.top, isLarge ? planFont * 0.4 : 0)
                        .accessibilityHidden(true)
                    if isLarge { largePlan(offer) } else { plan(offer, isOn: isOn) }
                }
                .foregroundStyle(Palette.ink)
                .padding(.vertical, 11)
                .frame(minHeight: 67)
                Hairline()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func plan(_ offer: Offer, isOn: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 1) {
                Text(coreText(offer.isYearly ? "plan.yearly" : "plan.monthly")).font(.app(.body, .medium))
                if let perMonth = offer.perMonth {
                    Text(T("paywall.perMonth", perMonth.unbroken)).font(.app(.subheadline)).foregroundStyle(Palette.muted)
                }
            }
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 1) {
                Text(offer.price).font(.app(.body, isOn ? .semibold : .regular)).monospacedDigit().lineLimit(1)
                Text(T("paywall.per", offer.period)).font(.app(.subheadline)).foregroundStyle(Palette.muted)
            }
        }
    }

    private func largePlan(_ offer: Offer) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(coreText(offer.isYearly ? "plan.yearly" : "plan.monthly")).font(.appFixed(planFont, .semibold))
            Text(offer.price).font(.appFixed(planFont)).monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
            Text(T("paywall.per", offer.period)).font(.appFixed(max(17, planFont * 0.7))).foregroundStyle(Palette.muted)
            if let perMonth = offer.perMonth {
                Text(T("paywall.perMonth", perMonth.unbroken)).font(.appFixed(max(17, planFont * 0.7))).foregroundStyle(Palette.muted)
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Kauf

    /// Fest unten: der Knopf und, solange die Schrift es zulässt, das Kleingedruckte. Sonst rollt es mit.
    private var footer: some View {
        VStack(spacing: 10) {
            if let offer = selected {
                if isLarge {
                    Text(offer.trialDays > 0
                         ? T("paywall.short.trial", offer.trialDays, offer.price.unbroken, offer.period)
                         : T("paywall.short.plain", offer.price.unbroken, offer.period))
                        .font(.appFixed(min(bodySize, 24)))
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                }
                Button { buy(offer) } label: {
                    if isBuying { ProgressView().tint(Palette.onButton) } else { Text(buttonTitle(offer)) }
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
        .overlay(alignment: .top) { if isLarge { Hairline() } }
    }

    /// „Kostenlos testen“ steht nur da, wenn Apple für dieses Abo die Testzeit meldet.
    private func buttonTitle(_ offer: Offer) -> String {
        guard offer.trialDays > 0 else { return T("paywall.buy") }
        return isLarge ? T("paywall.cta.short") : coreText("paywall.cta.trial", offer.trialDays)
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

/// Die Dokumente auf der Skala: acht Teilstriche je Dokument, Limette ab dem vierten (mit Plus). Blatt 4 und 5 zeigen,
/// was noch dazugehört: Aufmaß und E-Rechnung.
private struct DocumentCount: View {
    struct Paper: Identifiable {
        let doc: BillingDocument
        let company: Company
        let isExample: Bool
        var id: UUID { doc.id }
    }

    let papers: [Paper]
    @Environment(\.dynamicTypeSize) private var typeSize

    private static let step: CGFloat = 81
    private static let sheet = CGSize(width: 68, height: 96)
    private var free: Int { NewDocument.freeDocuments }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Color.clear
                .frame(height: Self.sheet.height)
                .overlay(alignment: .topLeading) {
                    HStack(spacing: Self.step - Self.sheet.width) {
                        ForEach(papers) { paper($0) }
                        measured
                        electronic
                        ForEach(0..<3, id: \.self) { _ in blank { EmptyView() } }
                    }
                    .padding(.leading, 20)
                    .fixedSize()
                }
                .clipped()
            scale.frame(height: 48).padding(.top, 10)
            captions.padding(.horizontal, 20)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(free) " + T("paywall.without") + ", " + T("paywall.with"))
    }

    private func paper(_ paper: Paper) -> some View {
        PDFSheetImage(key: paper.id, size: Self.sheet) { DocumentPDF.data(for: paper.doc.asIssued, company: paper.company) }
            .overlay(alignment: .bottom) {
                if paper.isExample {
                    Text(T("paper.example"))
                        .font(.appFixed(11, .medium))
                        .foregroundStyle(Palette.onLime)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 2)
                        .background(Color.white)
                }
            }
            .border(Palette.line, width: 1)
    }

    private var measured: some View {
        blank {
            WallMini(measurement: .example, background: .white)
            Text(T("measure.title"))
        }
    }

    private var electronic: some View {
        blank {
            Text(verbatim: "</>").font(.appFixed(20, .light))
            Text(verbatim: "XRechnung").font(.appFixed(10, .medium))
        }
    }

    private func blank<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) { content() }
            .font(.appFixed(11, .medium))
            .foregroundStyle(Palette.onLime)
            .padding(8)
            .frame(width: Self.sheet.width, height: Self.sheet.height, alignment: .leading)
            .background(Color.white)
            .border(Palette.line, width: 1)
    }

    private var scale: some View {
        Canvas { context, size in
            let boundary = 20 + CGFloat(free) * Self.step
            let strip = CGRect(x: boundary, y: 0, width: max(0, size.width - boundary), height: 10)
            context.fill(Path(strip), with: .color(Palette.lime))
            var index = 0
            while 20 + CGFloat(index) * Self.step / 8 <= size.width {
                let x = 20 + CGFloat(index) * Self.step / 8
                let length: CGFloat = index % 8 == 0 ? 16 : 10
                ScalePen.tick(context, x: x, y: 0, length: length, color: index >= free * 8 ? Palette.tickOnLime : Palette.tick)
                index += 1
            }
            for number in 1...(free + 1) {
                let x = 20 + (CGFloat(number) - 1) * Self.step + Self.sheet.width / 2
                let label = Text("\(number)").font(.appFixed(17, number > free ? .semibold : .regular)).foregroundColor(Palette.ink)
                context.draw(label, at: CGPoint(x: x, y: 32), anchor: .center)
            }
        }
    }

    private var captions: some View {
        SideBySide(alignment: .firstTextBaseline) {
            Text(T("paywall.without")).foregroundStyle(Palette.muted)
        } trailing: {
            Text(T("paywall.with")).font(.app(.subheadline, .semibold)).foregroundStyle(Palette.ink)
        }
        .font(.app(.subheadline))
    }
}
