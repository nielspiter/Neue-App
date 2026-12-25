import SwiftUI
import StoreKit
import PhotoCore

/// Bezahlseite: was Premium zeigt, als Bild mit erfundenen Zyklen (so benannt), zwei Preiszeilen, ein Knopf und ein Satz
/// zu Preis, erster Abbuchung und Kündigung. Preise kommen immer von Apple; ohne Antwort stehen keine da. Gratis-Tage
/// werden nur genannt, wenn Apple sie dieser Nutzerin wirklich gibt.
struct CyclePaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    let onClose: () -> Void

    /// Was in einer Preiszeile steht.
    struct Offer: Identifiable, Equatable {
        let id: String
        let isYearly: Bool
        let price: String
        /// Preis je Monat beim Jahresabo.
        let perMonth: String?
        let trialDays: Int

        var title: String { isYearly ? T("core.plan.yearly") : T("core.plan.monthly") }
        var period: String { isYearly ? T("core.period.year") : T("core.period.month") }
        var detail: String { perMonth.map { NoBreak.all(T("pay.perMonth", $0)) } ?? T("pay.monthly") }
    }

    private struct Notice: Identifiable {
        let title: String
        let message: String
        var id: String { title }
    }

    @State private var selectedID: String?
    @State private var isBusy = false
    @State private var notice: Notice?
    @State private var promise: Reminders.Promise = .none

    /// Nur für Bildschirmfotos (Testfassung mit `-showPaywall YES`): Beispielpreise, sichtbar so benannt.
    private var isSample: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "showPaywall") && core.purchases.products.isEmpty
        #else
        return false
        #endif
    }

    private var offers: [Offer] {
        if isSample { return sampleOffers }
        var list: [Offer] = []
        if let yearly = core.purchases.yearly {
            let perMonth = (yearly.price / 12).formatted(yearly.priceFormatStyle)
            list.append(Offer(id: yearly.id, isYearly: true, price: yearly.displayPrice, perMonth: perMonth,
                              trialDays: core.purchases.trialDays(for: yearly)))
        }
        if let monthly = core.purchases.monthly {
            list.append(Offer(id: monthly.id, isYearly: false, price: monthly.displayPrice, perMonth: nil,
                              trialDays: core.purchases.trialDays(for: monthly)))
        }
        return list
    }

    private var sampleOffers: [Offer] {
        let config = core.purchases.config
        let style = Decimal.FormatStyle.Currency(code: "EUR", locale: AppLanguageChoice.locale)
        let yearly = style.format(Decimal(AppRecipe.sampleYearly))
        let perMonth = style.format(Decimal(AppRecipe.sampleYearly / 12))
        let monthly = style.format(Decimal(AppRecipe.sampleMonthly))
        return [
            Offer(id: "sample.year", isYearly: true, price: yearly, perMonth: perMonth, trialDays: config.trialDays),
            Offer(id: "sample.month", isYearly: false, price: monthly, perMonth: nil, trialDays: 0)
        ]
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                intro
                plans
                fineprint
            }
            .padding(.horizontal, 16)
            .padding(.top, 4)
            .padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .appBackground()
        .safeAreaInset(edge: .top, spacing: 0) { closeBar }
        .safeAreaInset(edge: .bottom, spacing: 0) { buyBar }
        .limitsLargestType()
        .tint(Palette.coralText)
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, active in
            if active { onClose() }
        }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }),
               presenting: notice) { _ in
            Button(T("core.common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }

    // MARK: Kopf

    private var closeBar: some View {
        HStack {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .regular))
                    .foregroundStyle(Palette.ink)
                    .frame(width: 44, height: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("core.common.close"))
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .background(Palette.bg.ignoresSafeArea(edges: .top))
    }

    private var intro: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("pay.title"))
                .font(Typo.title)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 8)
            Text(T("pay.sub"))
                .font(Typo.body)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 18)
            PatternPicture()
            (Text(T("pay.found", Symptom.cravings.standaloneTitle, PatternPicture.hits, PatternPicture.days.count))
                .fontWeight(.semibold).foregroundColor(Palette.ink)
             + Text("  " + T("pay.example")).foregroundColor(Palette.mute))
                .font(Typo.body)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
            Text(T("pay.also"))
                .font(Typo.body)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
                .padding(.bottom, 10)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Preise

    @ViewBuilder private var plans: some View {
        if offers.isEmpty {
            if core.purchases.loadFailed {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("core.paywall.unavailable"))
                        .font(Typo.body)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    textButton(T("core.common.retry")) { Task { await core.purchases.reloadProducts() } }
                    if core.purchases.canUseDeveloperUnlock {
                        textButton(T("core.paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                    }
                }
                .padding(.vertical, 8)
            } else {
                ProgressView().frame(maxWidth: .infinity, minHeight: 120)
            }
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    planRow(offer)
                        .overlay(alignment: .bottom) { Hairline() }
                }
            }
        }
    }

    private func textButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Typo.bodyStrong)
                .foregroundStyle(Palette.coralText)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Eine Preiszeile. Gewählt: dicke Linie davor und halbfett, wie überall in der App „dick“ für „steht fest“ steht.
    private func planRow(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            guard !isOn else { return }
            selectedID = offer.id
            Haptics.tick()
        } label: {
            HStack(spacing: 14) {
                Capsule()
                    .fill(isOn ? Palette.action : Palette.trunk)
                    .frame(width: isOn ? 9 : 2.5, height: 44)
                    .frame(width: 9)
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        planTitle(offer, isOn)
                        Spacer(minLength: 8)
                        planPrice(offer, isOn, alignment: .trailing)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        planTitle(offer, isOn)
                        planPrice(offer, isOn, alignment: .leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.vertical, 10)
            .frame(minHeight: 68)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func planTitle(_ offer: Offer, _ isOn: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(offer.title)
                .font(isOn ? Typo.bodyStrong : Typo.body)
                .foregroundStyle(Palette.ink)
            Text(offer.detail)
                .font(Typo.label)
                .foregroundStyle(Palette.mute)
        }
        .multilineTextAlignment(.leading)
    }

    private func planPrice(_ offer: Offer, _ isOn: Bool, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(NoBreak.all(offer.price))
                .font(isOn ? Typo.bodyStrong : Typo.body)
                .foregroundStyle(Palette.ink)
                .monospacedDigit()
            Text(T("core.plan.per", offer.period))
                .font(Typo.label)
                .foregroundStyle(Palette.mute)
        }
    }

    /// Verweise in einer Zeile. Bei sehr großer Schrift steht hier auch der Satz zum Preis, damit unten nur der Knopf
    /// fest bleibt.
    private var fineprint: some View {
        VStack(alignment: .leading, spacing: 8) {
            if typeSize.isAccessibilitySize, let offer = selected { termsText(offer) }
            if isSample {
                Text(T("core.paywall.fine.sample"))
                    .font(Typo.note)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 20) { links }
                VStack(alignment: .leading, spacing: 0) { links }
            }
        }
        .padding(.top, 12)
    }

    /// Der eine Satz zu Gratis-Tagen, erster Abbuchung und Kündigung.
    private func termsText(_ offer: Offer) -> some View {
        Text(terms(offer))
            .font(Typo.note)
            .foregroundStyle(Palette.mute)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func terms(_ offer: Offer) -> String {
        let price = NoBreak.all(offer.price)
        guard offer.trialDays > 0 else { return T("core.paywall.fine.plain", price, offer.period) }
        let charge = CycleMath.add(offer.trialDays, to: .now)
        var text = T("pay.terms.trial", offer.trialDays, NoBreak.all(charge.dayMonth), price, offer.period)
        if offer.trialDays > 1 {
            let day = Reminders.trialReminderDay(trialDays: offer.trialDays)
            switch promise {
            case .sure: text += " " + T("paywall.trialNote", day)
            case .ifAllowed: text += " " + T("paywall.trialNote.ask", day)
            case .none: break
            }
        }
        return NoBreak.numbers(text)
    }

    @ViewBuilder private var links: some View {
        link(T("pay.link.restore")) { restore() }
        link(T("pay.link.terms")) { openURL(core.config.legal.terms) }
        link(T("core.paywall.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Typo.note)
                .foregroundStyle(Palette.coralText)
                .lineLimit(1)
                .fixedSize()
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Kaufen

    /// Fest unten: der Knopf und direkt darunter, was er kostet.
    @ViewBuilder private var buyBar: some View {
        if let offer = selected {
            VStack(alignment: .leading, spacing: 10) {
                Button { buy(offer) } label: {
                    if isBusy {
                        ProgressView().tint(Palette.onAction)
                    } else {
                        Text(offer.trialDays > 0 ? T("paywall.ctaTrial") : T("core.paywall.cta.start"))
                    }
                }
                .buttonStyle(PillButtonStyle())
                .disabled(isBusy)
                if !typeSize.isAccessibilitySize { termsText(offer) }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
            .background(alignment: .top) {
                // Der Inhalt läuft über dem Knopf weich aus.
                VStack(spacing: 0) {
                    LinearGradient(colors: [Palette.bg.opacity(0), Palette.bg], startPoint: .top, endPoint: .bottom)
                        .frame(height: 24)
                    Palette.bg
                }
                .padding(.top, -24)
                .ignoresSafeArea(edges: .bottom)
                .allowsHitTesting(false)
            }
        }
    }

    private func buy(_ offer: Offer) {
        guard !isBusy, let product = core.purchases.products.first(where: { $0.id == offer.id }) else { return }
        isBusy = true
        Task {
            defer { isBusy = false }
            do {
                switch try await core.purchases.purchase(product) {
                case .active:
                    Haptics.success()
                    await planTrialReminder(offer)
                    onClose()
                case .pending:
                    notice = Notice(title: T("core.paywall.pending.title"), message: T("core.paywall.pending.message"))
                case .cancelled:
                    break
                }
            } catch {
                notice = Notice(title: T("core.paywall.error.title"), message: T("pay.failed"))
            }
        }
    }

    /// Die zugesagte Erinnerung vor dem Ende der Gratis-Tage.
    private func planTrialReminder(_ offer: Offer) async {
        guard offer.trialDays > 1, await Reminders.requestPermission() else { return }
        await Reminders.scheduleOnce(id: "core.trial", afterDays: Reminders.trialReminderDay(trialDays: offer.trialDays),
                                     hour: 10, title: core.config.displayName, body: T("core.trial.notification"))
    }

    private func restore() {
        guard !isBusy else { return }
        isBusy = true
        Task {
            let outcome = await core.purchases.restorePurchases()
            isBusy = false
            switch outcome {
            case .restored, .cancelled: break
            case .notFound:
                notice = Notice(title: T("core.paywall.restore.none.title"), message: T("core.paywall.restore.none.message"))
            case .unreachable:
                notice = Notice(title: T("pay.link.restore"), message: T("me.restore.unreachable"))
            }
        }
    }
}

/// Fünf erfundene Zyklen untereinander, am Beginn der Periode ausgerichtet. Der Punkt ist ein Tag mit derselben
/// Beschwerde: So sieht man, was die Auswertung findet.
struct PatternPicture: View {
    /// Tage vor der Periode, an denen die Beschwerde notiert war (nil = nicht notiert).
    static let days: [Int?] = [3, 2, nil, 4, 3]
    static var hits: Int { days.compactMap { $0 }.count }
    private static let lengths = [28, 29, 30, 28, 29]
    private static let row: CGFloat = 27

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Canvas { context, size in draw(context, size) }
                .frame(height: Self.row * CGFloat(Self.days.count) + 24)
                .frame(maxWidth: .infinity)
        }
        // Datum und Linie teilen sich die Zeile; größer liefe das Datum in die Linie.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityHidden(true)
    }

    /// Beginn der fünf Beispiel-Zyklen, ältester zuerst.
    private var starts: [Date] {
        var start = CycleMath.add(-23, to: .now)
        var result: [Date] = []
        for length in Self.lengths.reversed() {
            start = CycleMath.add(-length, to: start)
            result.insert(start, at: 0)
        }
        return result
    }

    private func draw(_ context: GraphicsContext, _ size: CGSize) {
        let left: CGFloat = 92
        let onset = left + (size.width - left) * 0.74
        let day = (onset - left) / 5.6
        let starts = self.starts
        for (index, before) in Self.days.enumerated() {
            let y = Self.row * CGFloat(index) + Self.row / 2
            let date = Text(NoBreak.all(starts[index].dayMonthColumn)).font(Typo.label).foregroundColor(Palette.mute)
            context.draw(date, at: CGPoint(x: 0, y: y), anchor: .leading)
            let whole = CGRect(x: left, y: y - 4.5, width: size.width - left, height: 9)
            context.drawLayer { layer in
                layer.clip(to: Path(roundedRect: whole, cornerRadius: 4.5))
                layer.fill(Path(whole), with: .color(Palette.trunk))
                layer.fill(Path(CGRect(x: onset, y: whole.minY, width: size.width - onset, height: 9)), with: .color(Palette.coral))
            }
            if let before {
                let x = onset - day * CGFloat(before) + day / 2
                context.fill(Path(ellipseIn: CGRect(x: x - 10, y: y - 10, width: 20, height: 20)), with: .color(Palette.bg))
                context.fill(Path(ellipseIn: CGRect(x: x - 7, y: y - 7, width: 14, height: 14)), with: .color(Palette.ink))
            }
        }
        let foot = Self.row * CGFloat(Self.days.count) + 12
        context.draw(Text(T("pay.before")).font(Typo.note).foregroundColor(Palette.mute),
                     at: CGPoint(x: onset - 10, y: foot), anchor: .trailing)
        context.draw(Text(T("legend.period")).font(Typo.note).foregroundColor(Palette.mute),
                     at: CGPoint(x: size.width, y: foot), anchor: .trailing)
    }
}
