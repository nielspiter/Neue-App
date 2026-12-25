import StoreKit
import SwiftUI
import PhotoCore

/// Bezahlseite: dasselbe Zimmer in drei Stilen, was Etapio Plus bringt, beide Abos, ein Knopf und die erste Abbuchung
/// mit Tag und Betrag. Preise kommen immer von Apple; ohne Antwort steht keiner da.
struct EtapioPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: ProfileScreen.Notice?
    @State private var promise: Reminders.Promise = .none

    struct Offer: Identifiable, Equatable {
        let id: String
        let isYearly: Bool
        let price: String
        /// Preis je Monat beim Jahresabo.
        let perMonth: String?
        let trialDays: Int

        /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
        func terms(now: Date) -> String {
            guard trialDays > 0 else { return T(isYearly ? "paywall.plain.year" : "paywall.plain.month", price) }
            let charge = Calendar.current.date(byAdding: .day, value: trialDays, to: now) ?? now
            let day = charge.formatted(.dateTime.day().month(.wide).locale(AppLanguage.locale)).replacingOccurrences(of: " ", with: "\u{00A0}")
            return T(isYearly ? "paywall.terms.year" : "paywall.terms.month", day, price)
        }
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Nur für Bildschirmfotos (Testfassung mit `-showPaywall YES`), wenn Apple keine oder fremde Preise liefert.
    private var isSample: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        let products = core.purchases.products
        return products.isEmpty || products.contains { $0.priceFormatStyle.currencyCode != "EUR" }
        #else
        return false
        #endif
    }

    private static func sample(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppLanguage.locale)) }

    private var offers: [Offer] {
        let purchases = core.purchases
        if isSample {
            let config = purchases.config
            return [
                Offer(id: config.yearlyID, isYearly: true, price: Self.sample(config.sampleYearlyPrice),
                      perMonth: Self.sample(config.sampleYearlyPrice / 12), trialDays: config.trialDays),
                Offer(id: config.monthlyID ?? "monthly", isYearly: false, price: Self.sample(config.sampleMonthlyPrice), perMonth: nil, trialDays: 0)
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
        Group {
            if isLarge {
                largePage
            } else {
                // Das Bild wird kleiner, bevor Preise oder Bedingungen aus dem Bildschirm fallen; danach rollt die Seite.
                ViewThatFits(in: .vertical) {
                    page(image: 238)
                    page(image: 196)
                    page(image: 150)
                    ScrollView { page(image: 150) }
                }
                .frame(maxHeight: .infinity, alignment: .top)
            }
        }
        .statusBarShield()
        .grundrissScreen()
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

    // MARK: Aufbau

    private func page(image height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            DreiStile()
                .frame(height: height)
                .overlay(alignment: .topLeading) { closeButton(isOnPhoto: true).padding(12) }
            VStack(alignment: .leading, spacing: 0) {
                headline
                benefits.padding(.top, 12)
                plans.padding(.top, 20)
                buyButton.padding(.top, 12)
                finePrint.padding(.top, 10)
                HStack(spacing: 24) { linkButtons }
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, Grundriss.gutter)
            .padding(.top, 16)
            .padding(.bottom, 4)
        }
    }

    /// Größte Schrift: ohne Bild, erst Preise und Knopf, dann Bedingungen, Vorteile und Pflichtlinks.
    private var largePage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                closeButton(isOnPhoto: false).padding(.leading, -8)
                headline
                plans
                buyButton
                finePrint
                Hairline()
                benefits
                VStack(alignment: .leading, spacing: 0) { linkButtons }
            }
            .padding(.horizontal, Grundriss.gutter)
            .padding(.bottom, PremiumMetrics.section)
        }
    }

    private func closeButton(isOnPhoto: Bool) -> some View {
        Button {
            Haptics.tap()
            onClose()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(isOnPhoto ? Color(hex: Grundriss.inkHex) : Grundriss.ink)
                .frame(width: PremiumMetrics.tapTarget, height: PremiumMetrics.tapTarget)
                .background(Circle().fill(isOnPhoto ? Color.white : Grundriss.card))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(coreText("common.close"))
        .accessibilityIdentifier("paywall.close")
    }

    private var headline: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(isLarge ? T("paywall.headline.short") : T("paywall.headline"))
                .font(.custom(Grundriss.strongFont, size: 27, relativeTo: .title))
                .tracking(-0.6)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            if !isLarge { Text(T("paywall.sub")).font(Grundriss.note).foregroundStyle(Grundriss.mute) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: isLarge ? 14 : 6) {
            ForEach(AppRecipe.benefits, id: \.self) { text in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Image(systemName: "checkmark").font(.system(size: isLarge ? 24 : 14, weight: .semibold)).foregroundStyle(Grundriss.accent)
                        .accessibilityHidden(true)
                    Text(text).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    // MARK: Abos

    @ViewBuilder private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 130)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text(coreText("paywall.unavailable")).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
                    Button(coreText("common.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(.grundrissQuiet)
                    if core.purchases.canUseDeveloperUnlock {
                        Button(coreText("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }.buttonStyle(.grundrissLink)
                    }
                }
            }
        } else if isLarge {
            VStack(spacing: 12) { ForEach(offers) { card($0) } }
        } else {
            HStack(alignment: .top, spacing: 10) { ForEach(offers) { card($0) } }
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func card(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        let shape = RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous)
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 8) {
                    Text(T(offer.isYearly ? "paywall.year" : "paywall.monthly")).font(Grundriss.strong)
                    Spacer(minLength: 0)
                    ZStack {
                        if isOn {
                            Circle().fill(Grundriss.accentFill)
                            Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(Grundriss.onAccent)
                        } else {
                            Circle().strokeBorder(Grundriss.outline, lineWidth: 1.6)
                        }
                    }
                    .frame(width: 24, height: 24)
                    .accessibilityHidden(true)
                }
                if isLarge {
                    // Betrag und Zeitraum in einem Satz, damit nichts nur als Zahl dasteht.
                    Text(T(offer.isYearly ? "paywall.inYear" : "paywall.month", offer.price)).font(Grundriss.body)
                    Text(offer.trialDays > 0 ? T("paywall.trial", offer.trialDays) : T("paywall.trial.none"))
                        .font(Grundriss.note).foregroundStyle(Grundriss.mute)
                } else {
                    Text(offer.price).font(Grundriss.price).tracking(-0.8).lineLimit(1).minimumScaleFactor(0.6)
                    Text(offer.perMonth.map { T("paywall.month", $0) } ?? T("paywall.everyMonth"))
                        .font(Grundriss.note).foregroundStyle(Grundriss.mute)
                    if offer.trialDays > 0 {
                        Text(T("paywall.trial", offer.trialDays)).font(Grundriss.noteStrong)
                    } else {
                        Text(T("paywall.trial.none")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .foregroundStyle(Grundriss.ink)
            .padding(14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(shape.fill(Grundriss.bg))
            .overlay(shape.strokeBorder(isOn ? Grundriss.accent : Grundriss.line, lineWidth: isOn ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    @ViewBuilder private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView().tint(Grundriss.onAccent)
                } else {
                    Text(offer.trialDays > 0 ? T("paywall.cta.trial", offer.trialDays) : T("paywall.cta.start"))
                }
            }
            .buttonStyle(.grundriss)
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    // MARK: Kleingedrucktes

    private var finePrint: some View {
        VStack(alignment: isLarge ? .leading : .center, spacing: isLarge ? 12 : 0) {
            if let offer = selected {
                Text(offer.terms(now: CoreClock.now))
                if let note = reminderNote(offer) { Text(note) }
            }
            Text(T("paywall.free"))
        }
        .font(isLarge ? Grundriss.note : Grundriss.small)
        .foregroundStyle(Grundriss.mute)
        .multilineTextAlignment(isLarge ? .leading : .center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: isLarge ? .leading : .center)
    }

    private func reminderNote(_ offer: Offer) -> String? {
        guard offer.trialDays > 1 else { return nil }
        let day = Reminders.trialReminderDay(trialDays: offer.trialDays)
        switch promise {
        case .sure: return coreText("paywall.trialNote", day)
        case .ifAllowed: return coreText("paywall.trialNote.ask", day)
        case .none: return nil
        }
    }

    @ViewBuilder private var linkButtons: some View {
        link(T("paywall.link.restore")) { restore() }
        link(T("paywall.link.terms")) { openURL(core.config.legal.terms) }
        link(T("paywall.link.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(isLarge ? Grundriss.body : Grundriss.small)
                .foregroundStyle(Grundriss.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(minWidth: PremiumMetrics.tapTarget, minHeight: isLarge ? 60 : PremiumMetrics.tapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isRestoring)
    }

    // MARK: Kauf

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            isRestoring = false
            notice = RestoreAnswer.of(outcome).map { ProfileScreen.Notice(title: $0.title, message: $0.message) }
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
                    notice = ProfileScreen.Notice(title: coreText("paywall.pending.title"), message: coreText("paywall.pending.message"))
                case .cancelled:
                    break
                }
            } catch {
                notice = ProfileScreen.Notice(title: coreText("paywall.error.title"), message: error.localizedDescription)
            }
        }
    }
}

/// Dasselbe Zimmer in drei Stilen, je ein Drittel. Immer als Beispielbilder beschriftet: Die App schreibt Vorschläge und erzeugt kein Bild.
private struct DreiStile: View {
    private let styles: [Style] = [.classic, .japandi, .midcentury]

    var body: some View {
        GeometryReader { geo in
            let part = geo.size.width / 3
            ZStack(alignment: .topLeading) {
                ForEach(styles.indices, id: \.self) { index in
                    Image(styles[index].imageName).resizable().scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                        .mask(alignment: .leading) { Rectangle().frame(width: part).offset(x: part * CGFloat(index)) }
                }
                ForEach(1..<3, id: \.self) { index in
                    Rectangle().fill(Color.white).frame(width: 2).offset(x: part * CGFloat(index) - 1)
                }
                HStack(spacing: 0) {
                    ForEach(styles) { style in
                        FotoSchild(text: style.title, isSmall: true).frame(width: part)
                    }
                }
                .padding(.bottom, 10)
                .frame(height: geo.size.height, alignment: .bottom)
            }
        }
        .overlay(alignment: .topTrailing) { FotoSchild(text: T("paywall.examples"), isSmall: true).padding(12) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("paywall.examples") + ": " + styles.map(\.title).joined(separator: ", "))
    }
}

/// Antwort nach „Käufe wiederherstellen“; `nil` = nichts zu sagen (gefunden oder abgebrochen).
struct RestoreAnswer {
    let title: String
    let message: String

    static func of(_ outcome: Purchases.RestoreOutcome) -> RestoreAnswer? {
        switch outcome {
        case .restored, .cancelled:
            return nil
        case .notFound:
            return RestoreAnswer(title: coreText("paywall.restore.none.title"), message: coreText("paywall.restore.none.message"))
        case .unreachable:
            return RestoreAnswer(title: coreText("paywall.restore"), message: coreText("paywall.restore.unreachable"))
        }
    }
}
