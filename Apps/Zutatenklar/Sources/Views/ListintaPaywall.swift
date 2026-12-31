import StoreKit
import SwiftUI
import PhotoCore

/// Text aus dem Kern in der gewählten Sprache (Kauf-Meldungen, „Erneut versuchen“).
func coreText(_ key: String) -> String { CoreText.current(key) }

func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: AppLanguageChoice.numbers, arguments: args)
}

/// Bezahlseite: das Beispiel-Foto mit Strich, beide Abos, was frei bleibt, die erste Abbuchung mit Tag und Betrag, ein Knopf.
/// Preise kommen immer von Apple; ohne Antwort steht keiner da.
struct ListintaPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var chosen: String?
    @State private var buying = false
    @State private var restoring = false
    @State private var notice: Notice?
    @State private var promise: Reminders.Promise = .none

    private struct Notice { let title: String; let text: String }

    struct Offer: Identifiable, Equatable {
        let id: String
        let yearly: Bool
        let price: String
        /// Preis je Monat beim Jahresabo.
        let perMonth: String?
        let trialDays: Int

        /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
        var renewalLine: String {
            let span: String = CoreText.current(yearly ? "period.year" : "period.month")
            let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, span)
            return T("paywall.renewsLine", amount)
        }

        /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
        func terms(now: Date) -> String {
            guard trialDays > 0 else { return yearly ? T("paywall.plain.year", price) : T("paywall.plain.month", price) }
            let day = (Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now).fullDay.replacingOccurrences(of: " ", with: "\u{00A0}")
            return yearly ? T("paywall.terms.year", day, price) : T("paywall.terms.month", day, price)
        }
    }

    private var big: Bool { typeSize.isAccessibilitySize }

    /// Nur für Bildschirmfotos (Testfassung mit `-showPaywall YES`), wenn Apple keine oder fremde Preise liefert.
    private var sample: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        let products = core.purchases.products
        return products.isEmpty || products.contains { $0.priceFormatStyle.currencyCode != "EUR" }
        #else
        return false
        #endif
    }

    private static func samplePrice(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppLanguageChoice.numbers)) }

    private var offers: [Offer] {
        let purchases = core.purchases
        if sample {
            let config = purchases.config
            return [
                Offer(id: config.yearlyID, yearly: true, price: Self.samplePrice(config.sampleYearlyPrice),
                      perMonth: Self.samplePrice(config.sampleYearlyPrice / 12), trialDays: config.trialDays),
                Offer(id: config.monthlyID ?? "monthly", yearly: false, price: Self.samplePrice(config.sampleMonthlyPrice),
                      perMonth: nil, trialDays: 0)
            ]
        }
        var list: [Offer] = []
        if let year = purchases.yearly {
            list.append(Offer(id: year.id, yearly: true, price: year.textPrice,
                              perMonth: Money.store(year.price / 12, style: year.priceFormatStyle), trialDays: purchases.trialDays(for: year)))
        }
        if let month = purchases.monthly {
            list.append(Offer(id: month.id, yearly: false, price: month.textPrice, perMonth: nil, trialDays: purchases.trialDays(for: month)))
        }
        return list
    }

    private var choice: Offer? { offers.first { $0.id == chosen } ?? offers.first }

    var body: some View {
        GeometryReader { geo in
            // Kleines iPhone (SE: 647 Punkte ohne Statuszeile) und größte Schrift: Beide Abos und der Knopf sind ohne Rollen zu sehen.
            if big || geo.size.height < 700 {
                compactPage
            } else {
                // Reicht der Platz nicht (lange Texte), zeigt das Foto nur fünf Zeilen um die markierte: Der Kauf mit allen Angaben bleibt im Bild.
                ViewThatFits(in: .vertical) {
                    content(geo.size.height)
                    content(geo.size.height, shortPhoto: true)
                    ScrollView { content(geo.size.height, shortPhoto: true) }.scrollBounceBehavior(.basedOnSize)
                }
            }
        }
        .background(ZKStyle.page.ignoresSafeArea())
        .shotScreen("bezahlseite", layer: .cover)
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, active in if active { onClose() } }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }), presenting: notice) { _ in
            Button(coreText("common.ok"), role: .cancel) {}
        } message: { Text($0.text) }
    }

    private func content(_ height: CGFloat, shortPhoto: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            head()
            example(lines: shortPhoto ? 5 : nil).padding(.top, 24)
            Spacer(minLength: 20)
            plans
            free.padding(.top, 14)
            fineprint.padding(.top, 6)
            buy.padding(.top, 14)
            links.padding(.top, 4)
        }
        .frame(maxWidth: .infinity, minHeight: max(0, height - 16), alignment: .topLeading)
        .padding(.horizontal, ZKStyle.margin)
        .padding(.top, 12)
        .padding(.bottom, 4)
    }

    /// Beide Abos und der Kaufknopf stehen fest, darüber rollt der Rest. In größter Schrift stehen die Bedingungen vor dem Beispiel.
    private var compactPage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                head(size: big ? 34 : 28, largest: 40).padding(.horizontal, ZKStyle.margin).padding(.top, 12)
                // Ohne Preise von Apple gibt es nichts festzuhalten: Meldung und „Erneut versuchen“ rollen mit.
                if offers.isEmpty { plans.padding(.horizontal, ZKStyle.margin).padding(.top, 16) }
                if big {
                    fineprint.dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.horizontal, ZKStyle.margin).padding(.top, 14)
                    free.padding(.horizontal, ZKStyle.margin).padding(.top, 20)
                    example(lines: nil).padding(.horizontal, ZKStyle.margin).padding(.top, 24)
                } else {
                    example(lines: 3).padding(.horizontal, ZKStyle.margin).padding(.top, 14)
                    free.padding(.horizontal, ZKStyle.margin).padding(.top, 12)
                }
                links.padding(.horizontal, ZKStyle.margin).padding(.top, big ? 12 : 2)
            }
            if !offers.isEmpty {
                VStack(spacing: 0) {
                    plans
                    if !big { fineprint.padding(.top, 8) }
                    buy.padding(.top, 10)
                    if big { renewalLine.padding(.top, 6) }
                }
                // Der Fuß bekommt immer seine volle Höhe, nur der Text darüber rollt.
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.horizontal, ZKStyle.margin)
                .padding(.bottom, 10)
            }
        }
        // Beim Rollen läuft nichts unter die Uhr.
        .overlay(alignment: .top) { Color.clear.frame(height: 1).background(ZKStyle.page, ignoresSafeAreaEdges: .top) }
    }

    private func head(size: CGFloat = 34, largest: CGFloat = 48) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(T("paywall.headline")).font(.system(size: ZKStyle.fitting(T("paywall.headline"), size: size, largest: largest, width: ZKStyle.contentWidth - 60), weight: .semibold))
                .tracking(-0.8).foregroundStyle(ZKStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            Button(action: onClose) { ZKRoundLabel(symbol: "xmark") }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
                .accessibilityIdentifier("paywall.close")
        }
    }

    /// Die Beispiel-Packung mit dem Strich auf der Gelatine, als Beispiel benannt und mit denselben Regeln gerechnet wie jedes Ergebnis.
    @ViewBuilder private func example(lines: Int?) -> some View {
        if let demo = DemoData.reading() {
            let results = Rules.results(for: demo, overrides: [:], profile: IntroView.exampleProfile)
            if let main = HomeSpot.bigItem(results) {
                let title = T("mark.example", demo.product.name, IntroView.exampleProfile.diets.map(\.title).joined(separator: ", "))
                let word = (results.map(\.worst).max() ?? .fits).word
                VStack(alignment: .leading, spacing: 10) {
                    if !big { LabelPhoto(verdict: main.worst, lines: lines) }
                    MarkedText(words: MarkedWord.split([main], closing: ""))
                    Text(T("mark.pair", title, word))
                        .font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var free: some View {
        Text(T("paywall.b.free")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.ink).fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Abos

    @ViewBuilder private var plans: some View {
        if !offers.isEmpty {
            VStack(spacing: 0) {
                ZKRule()
                ForEach(offers) { offer in
                    row(offer)
                    ZKRule()
                }
            }
        } else if core.purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity, minHeight: 120)
        } else {
            VStack(alignment: .leading, spacing: 10) {
                Text(coreText("paywall.unavailable")).font(ZKStyle.text(17)).foregroundStyle(ZKStyle.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button(coreText("common.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(ZKBlockButtonStyle(kind: .soft))
                if core.purchases.canUseDeveloperUnlock {
                    Button(coreText("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }.buttonStyle(ZKLinkButtonStyle())
                }
            }
        }
    }

    private func row(_ offer: Offer) -> some View {
        let on = offer.id == choice?.id
        let name = offer.yearly ? T("paywall.year") : T("paywall.month")
        let trial = offer.trialDays > 0 ? T("paywall.trial", offer.trialDays) : T("paywall.trial.none")
        let period = offer.perMonth.map { "\(T("paywall.yearly")), \(T("paywall.perMonth", $0))" } ?? T("paywall.monthly")
        return Button {
            Haptics.tick()
            chosen = offer.id
        } label: {
            HStack(spacing: 12) {
                Circle()
                    .strokeBorder(on ? ZKStyle.ink : ZKStyle.quiet, lineWidth: on ? 7.5 : 1.8)
                    .frame(width: 24, height: 24)
                if big {
                    // Der volle Preis mit Zeitraum, darunter Name und Gratis-Tage: So passen beide Abos und der Knopf auf jedes iPhone.
                    VStack(alignment: .leading, spacing: 0) {
                        Text(offer.price + " " + (offer.yearly ? T("paywall.yearly") : T("paywall.monthly"))).font(.body.weight(.semibold))
                        Text(name + ", " + trial).font(.footnote)
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(name).font(ZKStyle.text(17, weight: .semibold))
                        Text(trial).font(ZKStyle.text(15))
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 4)
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(offer.price).font(ZKStyle.text(22)).monospacedDigit()
                        Text(period).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).lineLimit(1).minimumScaleFactor(0.8)
                    }
                    .layoutPriority(1)
                }
            }
            .foregroundStyle(ZKStyle.ink)
            .multilineTextAlignment(.leading)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
    }

    @ViewBuilder private var buy: some View {
        if let offer = choice {
            Button { purchase(offer) } label: {
                if buying {
                    ProgressView().tint(ZKStyle.onInk)
                } else {
                    let title = offer.trialDays > 0 ? T("paywall.cta.trial", offer.trialDays) : T("paywall.cta.start")
                    if big {
                        Text(title).font(.body.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.6)
                    } else {
                        Text(title)
                    }
                }
            }
            .buttonStyle(ZKBlockButtonStyle())
            .disabled(buying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    /// Steht fest am Kaufknopf: Betrag und Verlängerung des gewählten Abos sind so immer zu sehen, auch wenn die Bedingungen rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = choice {
            Text(offer.renewalLine)
                .font(.footnote)
                .foregroundStyle(ZKStyle.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("paywall.renewal")
        }
    }

    // MARK: Kleingedrucktes

    @ViewBuilder private var fineprint: some View {
        if let offer = choice {
            VStack(alignment: .leading, spacing: big ? 10 : 4) {
                Text(offer.terms(now: CoreClock.now))
                if let hint = reminder(offer) { Text(hint) }
            }
            .font(big ? .footnote : ZKStyle.text(13))
            .foregroundStyle(ZKStyle.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Nur versprechen, was die Mitteilungen hergeben.
    private func reminder(_ offer: Offer) -> String? {
        guard offer.trialDays > 1 else { return nil }
        let day = Reminders.trialReminderDay(trialDays: offer.trialDays)
        switch promise {
        case .sure: return coreText("paywall.trialNote", day)
        case .ifAllowed: return coreText("paywall.trialNote.ask", day)
        case .none: return nil
        }
    }

    private var links: some View {
        let legal = core.config.legal
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            link(T("paywall.link.restore")) { restore() }
            if !big { Spacer(minLength: 0) }
            link(T("paywall.link.terms")) { openURL(legal.terms) }
            if !big { Spacer(minLength: 0) }
            link(T("paywall.link.privacy")) { openURL(legal.privacy) }
        }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(ZKStyle.text(big ? 17 : 13))
                .foregroundStyle(ZKStyle.ink)
                .lineLimit(big ? nil : 1)
                .minimumScaleFactor(0.75)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(restoring)
    }

    // MARK: Kauf

    private func restore() {
        guard !restoring else { return }
        restoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            restoring = false
            switch outcome {
            case .restored, .cancelled: break
            case .notFound: notice = Notice(title: coreText("paywall.restore.none.title"), text: coreText("paywall.restore.none.message"))
            case .unreachable: notice = Notice(title: coreText("paywall.restore"), text: coreText("paywall.restore.unreachable"))
            }
        }
    }

    private func purchase(_ offer: Offer) {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard !sample, let product = core.purchases.products.first(where: { $0.id == offer.id }) else { return }
        buying = true
        Task { @MainActor in
            defer { buying = false }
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
                    notice = Notice(title: coreText("paywall.pending.title"), text: coreText("paywall.pending.message"))
                case .cancelled:
                    break
                }
            } catch {
                notice = Notice(title: coreText("paywall.error.title"), text: error.localizedDescription)
            }
        }
    }
}
