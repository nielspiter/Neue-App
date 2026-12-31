import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Text des Kerns in der Sprache der App.
func coreText(_ key: String) -> String { CoreText.current(key) }

func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: AppLang.locale, arguments: args)
}

/// Bezahlseite: links im Fächer offen die eigenen Karten, rechts verdeckt der Rest.
/// Dann zwei Preiszeilen ohne Kästen mit dem abgebuchten Betrag groß, Tag und Betrag der ersten Abbuchung und ein Knopf. Preise kommen immer von Apple; ohne Antwort steht keiner da.
struct CardPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \CollectedCard.createdAt) private var cards: [CollectedCard]
    @Query(sort: \CollectedCoin.createdAt, order: .reverse) private var coins: [CollectedCoin]
    let onClose: () -> Void

    struct Offer: Identifiable, Equatable {
        let id: String
        let isYearly: Bool
        let price: String
        /// Preis je Monat beim Jahresabo.
        let perMonth: String?
        let trialDays: Int
        var title: String { T(isYearly ? "paywall.year" : "paywall.month") }
        var period: String { T(isYearly ? "paywall.inYear" : "paywall.inMonth") }

        /// Erster Abbuchungstag, Betrag und Zeitraum. Ohne Gratis-Tage gilt der Betrag ab sofort.
        func terms(now: Date, device: Calendar = .current) -> String {
            guard trialDays > 0 else { return T(isYearly ? "paywall.plain.year" : "paywall.plain.month", price) }
            return T(isYearly ? "paywall.terms.year" : "paywall.terms.month", longDateText(charge(now: now, device: device), device: device), price)
        }

        /// Betrag, Zeitraum und Verlängerung in einer Zeile: „danach 29,99 € pro Jahr, verlängert sich“.
        var renewalLine: String {
            let span: String = coreText(isYearly ? "period.year" : "period.month")
            return T("paywall.renewsLine", coreText(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price", price, span))
        }

        /// Tag der ersten Abbuchung.
        func charge(now: Date, device: Calendar = .current) -> Date {
            device.date(byAdding: .day, value: max(trialDays, 0), to: now) ?? now
        }

        /// Tag, an dem die Erinnerung wirklich kommt (`Reminders.scheduleOnce`), vom Kauf an gezählt.
        func reminder(now: Date, device: Calendar = .current) -> Date {
            device.date(byAdding: .day, value: Reminders.trialReminderDay(trialDays: trialDays), to: now) ?? now
        }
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
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var isRolled = false

    private var isLarge: Bool { typeSize.isAccessibilitySize }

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
            // Wie in STORE.md: Gratis-Tage gibt es nur beim Jahresabo.
            let config = purchases.config
            return [
                Offer(id: config.yearlyID, isYearly: true, price: money(config.sampleYearlyPrice, cents: true),
                      perMonth: money(config.sampleYearlyPrice / 12, cents: true), trialDays: config.trialDays),
                Offer(id: config.monthlyID ?? "monthly", isYearly: false, price: money(config.sampleMonthlyPrice, cents: true),
                      perMonth: nil, trialDays: 0)
            ]
        }
        var list: [Offer] = []
        if let yearly = purchases.yearly {
            list.append(Offer(id: yearly.id, isYearly: true, price: yearly.textPrice,
                              perMonth: Money.store(yearly.price / 12, style: yearly.priceFormatStyle), trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(Offer(id: monthly.id, isYearly: false, price: monthly.textPrice, perMonth: nil,
                              trialDays: purchases.trialDays(for: monthly)))
        }
        return list
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        NavigationStack {
            page
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // In der Kopfleiste wie überall: So rollt nie Text unter das Kreuz.
                ToolbarItem(placement: .cancellationAction) {
                    KWBarButton(symbol: "xmark", label: T("common.close"), color: showsField && !isRolled ? .white : KWStyle.fg) {
                        Haptics.tap()
                        onClose()
                    }
                }
            }
        }
        .tint(KWStyle.fg)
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

    /// Neue Gestaltung: das Feld verdeckter Karten. In sehr großer Schrift bleibt die bisherige Seite.
    private var showsField: Bool { LookVariant.shown(lookRaw) == .bold && !isLarge }

    @ViewBuilder
    private var page: some View {
        if showsField { fieldPage } else { fanPage }
    }

    private var fanPage: some View {
        KWPage(top: 0, pinsAlways: true) {
            if isLarge {
                offer(fan: 0)
                small(promiseLine).padding(.top, 18)
                finePrint.padding(.top, 14)
            } else {
                // Der Fächer wird kleiner oder entfällt, bevor Preise oder Bedingungen abgeschnitten würden.
                KWFirstScreen(sizes: [108, 94, 82, 70, 58, 48, 40, 0]) { width in offer(fan: width) }
            }
        } dock: {
            // In sehr großer Schrift stehen nur der Knopf und darunter Betrag, Zeitraum und Verlängerung fest; der Tag steht beim gewählten Abo.
            VStack(spacing: 0) {
                if let offer = selected {
                    purchase(offer)
                    if isLarge { renewal(offer).padding(.top, 8) }
                }
                if !isLarge { finePrint.padding(.top, 8) }
            }
        }
    }

    private var fieldPage: some View {
        RoomPage(isRolled: $isRolled, bar: KWStyle.bg, isOnColor: false) {
            KWStyle.bg.ignoresSafeArea()
        } content: {
            // Das Feld wird kleiner, bevor Preise oder Bedingungen abgeschnitten würden.
            // Bis knapp über die Linie der Taste: Der freie Raum gehört dem Feld.
            KWFirstScreen(sizes: Self.fieldSizes, end: Self.fieldEnd) { height in
                FieldHeader(height: height, photos: cards.suffix(4).reversed().compactMap(\.photo))
                fieldOffer
            }
            .padding(.bottom, Self.fieldEnd - KWFirstScreenLayout.pageEnd)
        } dock: {
            VStack(spacing: 0) {
                if let offer = selected { purchase(offer) }
                finePrint.padding(.top, 8)
            }
        }
    }

    private static let fieldSizes: [CGFloat] = Array(stride(from: CGFloat(270), through: 0, by: -10))
    private static let fieldEnd: CGFloat = 12

    /// Titel, Anlass, beide Preise und die Tage bis zur Abbuchung.
    private var fieldOffer: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("paywall.headline"))
                .font(.system(size: KWStyle.scaled(34, .title), weight: .semibold)).tracking(-1.2)
                .lineLimit(1).minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
            // Der Nutzen steht für sich, kräftig; leise darunter, was verbraucht ist und was frei bleibt.
            Text(keepTogether(T(isUsedUp ? "paywall.more" : "paywall.sub")))
                .font(KWStyle.body(20, weight: .semibold, relativeTo: .title3))
                .foregroundStyle(KWStyle.fg)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
            Text(fieldNote)
                .font(KWStyle.body(15, relativeTo: .subheadline))
                .foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            if offers.count == 2, let offer = selected {
                HStack(spacing: 10) {
                    ForEach(offers) { tariff($0) }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 16)
                if PayDays.isShown(trialDays: offer.trialDays) {
                    PayDays(trialDays: offer.trialDays, price: offer.price, charge: offer.charge(now: CoreClock.now),
                            reminderDay: offer.trialDays > 1 && promise != .none ? Reminders.trialReminderDay(trialDays: offer.trialDays) : nil)
                        .padding(.top, 16)
                }
            } else {
                plans.padding(.top, 10)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Ein Abo als Feld: Name, Gratis-Tage, groß der abgebuchte Betrag, darunter nur der Zeitraum.
    private func tariff(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 6) {
                    Text(offer.title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline)).lineLimit(1).minimumScaleFactor(0.6)
                    Spacer(minLength: 0)
                    pickMark(isOn)
                }
                if let line = trialLine(offer) {
                    Text(line)
                        .font(KWStyle.body(15, weight: offer.trialDays > 0 ? .semibold : .regular, relativeTo: .subheadline))
                        .foregroundStyle(offer.trialDays > 0 ? KWStyle.fg : KWStyle.mute)
                        .lineLimit(1).minimumScaleFactor(0.6)
                }
                Text(offer.price).font(KWStyle.figure(24, relativeTo: .title2)).fontWeight(.semibold).lineLimit(1).minimumScaleFactor(0.6)
                    .padding(.top, 2)
                Text(offer.period).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute).lineLimit(1).minimumScaleFactor(0.6)
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .overlay { shape.strokeBorder(isOn ? KWStyle.fg : KWStyle.scale, lineWidth: isOn ? 2.5 : 1.5) }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    /// Betrag und Tag der Abbuchung, direkt darunter der Knopf.
    private func purchase(_ offer: Offer) -> some View {
        VStack(spacing: 0) {
            if !isLarge {
                VStack(spacing: 1) {
                    terms(offer)
                    if showsField {
                        if offer.trialDays > 1, promise != .none { reminderDate(offer) }
                    } else if let line = Self.reminder(trialDays: offer.trialDays, canRemind: promise != .none) {
                        small(line)
                    }
                }
                .multilineTextAlignment(.center)
                .padding(.bottom, 10)
            }
            buyButton(offer)
        }
    }

    /// Sehr große Schrift: was der Knopf kostet, fest darunter.
    private func renewal(_ offer: Offer) -> some View {
        Text(offer.renewalLine)
            .font(.system(size: min(KWStyle.scaled(13, .footnote), 22), weight: .medium))
            .foregroundStyle(KWStyle.fg)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .accessibilityIdentifier("paywall.renewal")
    }

    /// Neue Gestaltung: der Tag der Erinnerung als Datum, mit derselben Glocke wie in der Reihe der Tage.
    private func reminderDate(_ offer: Offer) -> some View {
        let text = T("paywall.remind.date", longDateText(offer.reminder(now: CoreClock.now)))
        return (Text(Image(systemName: "bell.fill")) + Text(verbatim: "\u{00A0}") + Text(keepTogether(text)))
            .font(KWStyle.body(13, relativeTo: .footnote))
            .foregroundStyle(KWStyle.mute)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityLabel(text)
    }

    /// Wann was abgebucht wird.
    private func terms(_ offer: Offer) -> some View {
        let text = offer.terms(now: CoreClock.now)
        return Text(text)
            // In sehr großer Schrift höchstens 26 wie die übrigen Zeilen am Abo, damit beides ohne Rollen zu lesen ist.
            .font(.system(size: KWStyle.fitted(text, size: min(KWStyle.scaled(15, .subheadline), 26), width: KWStyle.narrowest), weight: .medium))
            .foregroundStyle(KWStyle.fg)
            .multilineTextAlignment(isLarge ? .leading : .center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: isLarge ? .leading : .center)
    }

    /// Fächer, Titel und beide Preise.
    @ViewBuilder
    private func offer(fan width: CGFloat) -> some View {
        if width > 0 {
            PieceFan(photos: cards.suffix(4).reversed().compactMap(\.photo), coin: coins.first?.photo, width: width)
                .padding(.top, width < 70 ? 0 : 10)
            // Der kleine Fächer (kleines iPhone) braucht auch weniger Luft.
            Color.clear.frame(height: width < 70 ? 8 : 18)
        }
        VStack(spacing: 8) {
            let headline = T("paywall.headline")
            let largeSize = KWStyle.fitted(headline, size: min(KWStyle.scaled(32, .title), 38), width: KWStyle.narrowest)
            // In sehr großer Schrift bleiben Titel und Preise so klein, dass beide Preise samt Knopf ohne Rollen zu sehen sind.
            Text(headline)
                .font(.system(size: isLarge ? largeSize : KWStyle.scaled(32, .title), weight: .semibold))
                .tracking(-0.9).minimumScaleFactor(0.7).accessibilityAddTraits(.isHeader)
            if !isLarge {
                Text(keepTogether(promiseLine)).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            }
        }
        .multilineTextAlignment(isLarge ? .leading : .center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: isLarge ? .leading : .center)
        plans.padding(.top, isLarge ? 8 : 16)
        // Was ohne Abo frei bleibt, steht bei den Preisen, nicht im Kleingedruckten.
        if !isLarge {
            Text(keepTogether(T("paywall.free")))
                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(.top, 10)
        }
    }

    /// Was Premium bringt; wer alle Gratis-Bestimmungen verbraucht hat, liest das zuerst.
    private var promiseLine: String {
        isUsedUp ? T("paywall.used", core.gate.freeScans) : T("paywall.sub")
    }

    private var isUsedUp: Bool { core.gate.freeScansLeft == 0 || ScreenshotSupport.showsFreeUsed }

    /// Neue Gestaltung, leise Zeile unter dem Nutzen.
    private var fieldNote: String {
        let free: String = keepTogether(T("paywall.free"))
        return isUsedUp ? T("paywall.usedUp", core.gate.freeScans) + " " + free : free
    }

    /// Erinnerung vor dem Ende der Gratis-Tage; `nil`, wenn sie nicht möglich ist. Steht beim Tag der Abbuchung.
    static func reminder(trialDays: Int, canRemind: Bool) -> String? {
        trialDays > 1 && canRemind ? T("paywall.remind", Reminders.trialReminderDay(trialDays: trialDays)) : nil
    }

    /// Alle Bedingungen, je eine Zeile (sehr große Schrift; sonst steht unter dem Knopf nur die Verlängerung): Das Abo verlängert sich von selbst (auch nach Gratis-Tagen), die Erinnerung vor
    /// ihrem Ende, nur wenn sie wirklich möglich ist, und was ohne Abo frei bleibt.
    static func notes(trialDays: Int, canRemind: Bool) -> [String] {
        // Ohne Gratis-Tage steht die Verlängerung schon in der Zeile über dem Knopf.
        var lines = trialDays > 0 ? [T("paywall.renews")] : []
        if let line = reminder(trialDays: trialDays, canRemind: canRemind) { lines.append(line) }
        return lines + [T("paywall.free")]
    }

    /// „7 Tage gratis“; hat nur das andere Abo Gratis-Tage, steht hier das Gegenteil.
    private func trialLine(_ offer: Offer) -> String? {
        if offer.trialDays > 0 { return TN("paywall.trialDays", offer.trialDays) }
        return offers.contains { $0.trialDays > 0 } ? T("paywall.noTrial") : nil
    }

    // MARK: Preise

    @ViewBuilder
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 150)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text(coreText("paywall.unavailable")).font(KWStyle.body(17)).fixedSize(horizontal: false, vertical: true)
                    Button(coreText("common.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(.kwSoft)
                    if core.purchases.canUseDeveloperUnlock {
                        Button(coreText("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }.buttonStyle(.kwCenteredLink)
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    planRow(offer)
                    if offer.id != offers.last?.id { KWHairline() }
                }
            }
        }
    }

    private func planRow(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            Group {
                if isLarge { largePlan(offer, isOn: isOn) } else { plan(offer, isOn: isOn) }
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.vertical, isLarge ? 10 : 8)
            .frame(maxWidth: .infinity, minHeight: 72)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    /// Links Auswahl und Zeitraum, rechts groß der Betrag, der wirklich abgebucht wird.
    private func plan(_ offer: Offer, isOn: Bool) -> some View {
        HStack(spacing: 14) {
            pickMark(isOn)
            VStack(alignment: .leading, spacing: 0) {
                Text(offer.title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                if let line = trialLine(offer) {
                    Text(line).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            Spacer(minLength: 0)
            VStack(alignment: .trailing, spacing: 0) {
                Text(offer.price).font(KWStyle.figure(24, relativeTo: .title2)).lineLimit(1).minimumScaleFactor(0.7)
                Text(periodLine(offer)).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute).lineLimit(1).minimumScaleFactor(0.7)
            }
            .layoutPriority(1)
        }
    }

    /// „im Jahr, 2,50 € je Monat“.
    private func periodLine(_ offer: Offer) -> String {
        offer.perMonth.map { offer.period + ", " + T("paywall.perMonth", $0) } ?? offer.period
    }

    private func pickMark(_ isOn: Bool) -> some View {
        ZStack {
            Circle().strokeBorder(isOn ? KWStyle.fg : KWStyle.mute, lineWidth: 1.5)
            if isOn {
                Circle().fill(KWStyle.fg)
                Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(KWStyle.onFg)
            }
        }
        .frame(width: 24, height: 24)
        .accessibilityHidden(true)
    }

    /// Sehr große Schrift: Auswahl, Zeitraum und Betrag in einer Zeile, darunter was dazugehört. Höchstens 32 und 26 groß.
    private func largePlan(_ offer: Offer, isOn: Bool) -> some View {
        // „7 Tage gratis“ bleibt zusammen.
        let trial = (trialLine(offer) ?? "").replacingOccurrences(of: " ", with: "\u{00A0}")
        let detail = [periodLine(offer), trial].filter { !$0.isEmpty }.joined(separator: ", ")
        let titleSize = min(KWStyle.scaled(17, .body), 32), detailSize = min(KWStyle.scaled(15, .subheadline), 26)
        return VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 12) {
                pickMark(isOn)
                Text(offer.title).fontWeight(.semibold).lineLimit(1).minimumScaleFactor(0.6)
                Spacer(minLength: 0)
                Text(offer.price).monospacedDigit().lineLimit(1).minimumScaleFactor(0.7).layoutPriority(1)
            }
            .font(.system(size: titleSize))
            Text(detail)
                .font(.system(size: KWStyle.fitted(detail, size: detailSize, width: KWStyle.narrowest)))
                .foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
            if isOn {
                terms(offer).padding(.top, 6)
                // Ohne Gratis-Tage steht die Verlängerung schon in der Zeile darüber.
                if offer.trialDays > 0 {
                    Text(T("paywall.renews"))
                        .font(.system(size: KWStyle.fitted(T("paywall.renews"), size: detailSize, width: KWStyle.narrowest)))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Kauf

    private func buyButton(_ offer: Offer) -> some View {
        Button { buy(offer) } label: {
            if isBuying {
                ProgressView().tint(KWStyle.onFg)
            } else {
                let title = Text(offer.trialDays > 0 ? coreText("paywall.cta.trial", offer.trialDays) : coreText("paywall.cta.start"))
                if isLarge {
                    // Eine Zeile, höchstens 28 groß, Knopf 60 hoch.
                    title.font(.system(size: 28, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.6).frame(minHeight: 40)
                } else {
                    title
                }
            }
        }
        .buttonStyle(.kwFilled)
        .disabled(isBuying)
    }

    private var finePrint: some View {
        VStack(alignment: isLarge ? .leading : .center, spacing: isLarge ? 14 : 0) {
            if isLarge {
                // Die Verlängerung steht schon beim gewählten Abo.
                ForEach(Self.notes(trialDays: selected?.trialDays ?? 0, canRemind: promise != .none).filter { $0 != T("paywall.renews") }, id: \.self) { small($0) }
            } else if (selected?.trialDays ?? 0) > 0 {
                // Der Weg zum Kündigen steht so groß wie der Abbuchungstag.
                Text(keepTogether(T("paywall.renews")))
                    .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.fg)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if isSample { small(coreText("paywall.fine.sample")) }
            if isLarge {
                VStack(spacing: 0) {
                    KWHairline()
                    ForEach(links) { link in
                        KWListRow(title: link.title, action: link.action)
                        KWHairline()
                    }
                }
                .padding(.top, 6)
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 20) { linkButtons }
                    VStack(spacing: 0) { linkButtons }
                }
                .font(KWStyle.body(13, relativeTo: .footnote))
                .foregroundStyle(KWStyle.mute)
            }
        }
        .multilineTextAlignment(isLarge ? .leading : .center)
        .frame(maxWidth: .infinity, alignment: isLarge ? .leading : .center)
    }

    private func small(_ text: String) -> some View {
        // In sehr großer Schrift passt oft nur ein Wort in die Zeile; dort bricht der Text frei um.
        // Sonst bekommt die letzte Zeile gut ein Drittel des Satzes, damit kein Wort allein steht.
        Text(isLarge ? text : keepTogether(text, tail: max(14, text.count * 2 / 5)))
            // Nie größer als die Tarifnamen darüber.
            .font(isLarge ? .system(size: KWStyle.fitted(text, size: min(KWStyle.scaled(15, .subheadline), 32), width: KWStyle.narrowest)) : KWStyle.body(13, relativeTo: .footnote))
            .foregroundStyle(KWStyle.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    private struct PageLink: Identifiable {
        let title: String
        let action: () -> Void
        var id: String { title }
    }

    private var links: [PageLink] {
        [
            PageLink(title: T("paywall.link.restore")) { restore() },
            PageLink(title: T("paywall.link.terms")) { openURL(core.config.legal.terms) },
            PageLink(title: T("profile.privacy")) { openURL(core.config.legal.privacy) }
        ]
    }

    private var linkButtons: some View {
        ForEach(links) { link in
            Button(action: link.action) {
                Text(link.title).lineLimit(1).fixedSize().frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            isRestoring = false
            notice = RestoreAnswer.of(outcome).map { Notice(title: $0.title, message: $0.message) }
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

/// Das Feld verdeckter Karten hinter Uhr und Kreuz, darunter beginnt der Titel. `height`: der Teil unter der Kopfleiste.
private struct FieldHeader: View {
    @Environment(\.kwPage) private var page
    let height: CGFloat
    let photos: [Data]

    var body: some View {
        Color.clear
            .frame(height: height)
            .background(alignment: .bottom) {
                CardField(photos: photos, inset: page.inset)
                    .frame(height: height + page.inset)
                    .padding(.horizontal, -KWStyle.side)
            }
            .accessibilityHidden(true)
    }
}
