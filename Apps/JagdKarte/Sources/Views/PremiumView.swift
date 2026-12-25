import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Text des Kerns in der Sprache der App (acht Sprachen, dort gepflegt).
private func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: LanguageChoice.locale, arguments: args)
}

/// Ein Tarif. Der Preis kommt immer von Apple; Beispielpreise gibt es nur in Bildschirmfotos.
struct PremiumPlan: Identifiable {
    let id: String
    let isYearly: Bool
    /// Betrag, den Apple abbucht.
    let price: String
    /// Jahrespreis auf den Monat umgerechnet, nur zum Vergleichen.
    let perMonth: String?
    let trialDays: Int
    let product: Product?

    var title: String { T(isYearly ? "pay.yearly" : "pay.monthly") }
    /// „Jahr“ oder „Monat“ für „22,99 € pro Jahr“.
    private var period: String { coreText(isYearly ? "period.year" : "period.month") }

    /// Der eine Satz unter dem Knopf: erster Abbuchungstag, Betrag, Verlängerung, Kündigung.
    func finePrint(today: Date = CoreClock.now, calendar: Calendar = .current) -> String {
        guard trialDays > 0 else { return coreText("paywall.fine.plain", price, period) }
        let charge = calendar.date(byAdding: .day, value: trialDays, to: today) ?? today
        let day = charge.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: LanguageChoice.locale)).replacingOccurrences(of: " ", with: "\u{00A0}")
        return T("pay.fine.trial", day, price, period)
    }
}

/// Bezahlseite. Oben das eigene Revier, daneben gestrichelt das nächste: genau das ist es, was Premium öffnet.
/// Regeln wie im Kern: Groß steht nur der Betrag, den Apple abbucht. Das Jahr ist vorausgewählt. Der Tag der ersten Abbuchung steht
/// unter dem Knopf. Ohne Antwort von Apple gibt es keinen Preis und keinen Kauf. Wer schließt, bekommt kein zweites Angebot.
struct PremiumView: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(WindStore.self) private var wind
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage("map.revier") private var revierRaw = ""
    @Query(sort: \Revier.created) private var reviere: [Revier]
    @Query private var facilities: [Facility]
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var message: String?
    @State private var reminder: Reminders.Promise = .none

    private var purchases: Purchases { core.purchases }
    /// Bei großer Schrift bleibt unten nur der Knopf fest, alles andere scrollt mit.
    private var scrollsAll: Bool { typeSize >= .xxLarge }
    private var revier: Revier? {
        (reviere.first { $0.id.uuidString == revierRaw } ?? reviere.first).flatMap { $0.boundary.count >= 3 ? $0 : nil }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                picture
                VStack(alignment: .leading, spacing: 0) {
                    Text(T("paywall.headline")).font(JKFont.heading(32)).foregroundStyle(AppRecipe.ink)
                        .accessibilityAddTraits(.isHeader)
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("paywall.b.unlimited"))
                        Text(T("paywall.b.wind"))
                        Text(T("paywall.b.export"))
                    }
                    .font(JKFont.body)
                    .foregroundStyle(AppRecipe.ink)
                    .padding(.top, 14)
                    Text(T("pay.free")).font(JKFont.sub).foregroundStyle(Color.readableSecondary).padding(.top, 14)
                    if let reminderText {
                        Text(reminderText).font(JKFont.sub).foregroundStyle(Color.readableSecondary).padding(.top, 8)
                    }
                    if scrollsAll {
                        planList.padding(.top, 24)
                        VStack(spacing: 8) { finePrint; links }.padding(.top, 16)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 24)
                .padding(.top, 20)
            }
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) { buyBar }
        .jkCoversStatusBar(AppRecipe.ground)
        .overlay(alignment: .topLeading) { closeButton }
        .background(AppRecipe.page.ignoresSafeArea())
        .task { await purchases.loadProducts() }
        .task { reminder = await Reminders.promise() }
        .onChange(of: purchases.hasAccess) { _, hasAccess in if hasAccess { onClose() } }
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button(coreText("common.ok"), role: .cancel) {}
        }
    }

    // MARK: Teile

    private var picture: some View {
        let seats = facilities.filter { $0.kind.isSeat && $0.belongs(to: revier, known: reviere) }.map { RevierPicture.Seat($0) }
        return RevierPicture(boundary: revier?.boundary ?? RevierPicture.sampleBoundary,
                             seats: revier == nil ? RevierPicture.sampleSeats : seats,
                             wind: revier == nil ? .sw : wind.direction,
                             markRadius: 11, padding: 24, showsNeighbour: true)
            .frame(height: scrollsAll ? 180 : 230)
            .overlay(alignment: .bottomTrailing) {
                if revier == nil {
                    Text(T("pay.example")).font(JKFont.note).foregroundStyle(Color.readableSecondary).padding(12)
                }
            }
    }

    private var closeButton: some View {
        Button { Haptics.tap(); onClose() } label: {
            Image(systemName: "xmark").font(.system(size: 18, weight: .semibold))
                .foregroundStyle(AppRecipe.ink)
                .frame(width: 48, height: 48)
                .background(AppRecipe.card, in: Circle())
                .overlay(Circle().strokeBorder(AppRecipe.hairline, lineWidth: 1))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .padding(.leading, 16)
        .padding(.top, 8)
        .accessibilityLabel(T("common.close"))
    }

    @ViewBuilder private var planList: some View {
        if plans.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                if purchases.isLoading {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 80)
                } else {
                    Text(coreText("paywall.unavailable")).font(JKFont.sub).foregroundStyle(AppRecipe.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(coreText("common.retry")) { Task { await purchases.reloadProducts() } }.buttonStyle(.jkOutline)
                    if purchases.canUseDeveloperUnlock {
                        Button(coreText("paywall.devUnlock")) { purchases.setDeveloperUnlock(true) }
                            .font(JKFont.note).foregroundStyle(Color.readableSecondary).frame(minHeight: 44)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            VStack(spacing: 4) { ForEach(plans) { planRow($0) } }
        }
    }

    /// Der gewählte Tarif ist umrandet wie das Revier auf der Karte.
    private func planRow(_ plan: PremiumPlan) -> some View {
        let isSelected = plan.id == selected?.id
        let stacks = typeSize.isAccessibilitySize
        let layout = stacks ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .center, spacing: 12))
        return Button { Haptics.tick(); selectedID = plan.id } label: {
            layout {
                Text(plan.title).font(JKFont.heading(20))
                if !stacks { Spacer(minLength: 0) }
                VStack(alignment: stacks ? .leading : .trailing, spacing: 1) {
                    Text(plan.price).font(JKFont.heading(20)).monospacedDigit()
                    if let perMonth = plan.perMonth {
                        Text(T("pay.perMonth", perMonth)).font(JKFont.sub).monospacedDigit().foregroundStyle(Color.readableSecondary)
                    }
                }
            }
            .foregroundStyle(AppRecipe.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 18, style: .continuous).fill(AppRecipe.land.opacity(0.55))
                    RoundedRectangle(cornerRadius: 18, style: .continuous).strokeBorder(AppRecipe.ink, lineWidth: 2.5)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    private var buyBar: some View {
        VStack(spacing: 8) {
            if !scrollsAll { planList.padding(.bottom, 6) }
            Button { Task { await buy() } } label: {
                if isBuying {
                    ProgressView().tint(AppRecipe.onInk)
                } else {
                    let days = selected?.trialDays ?? 0
                    Text(days > 0 ? coreText("paywall.cta.trial", days) : coreText("paywall.cta.start"))
                }
            }
            .buttonStyle(.jkPrimary)
            .disabled(selected == nil || isBuying)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            if !scrollsAll { finePrint; links }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, scrollsAll ? 8 : 0)
        .jkFooter()
    }

    @ViewBuilder private var finePrint: some View {
        if let selected {
            VStack(spacing: 4) {
                Text(selected.finePrint())
                if showsSamples { Text(coreText("paywall.fine.sample")) }
            }
            .font(JKFont.small)
            .foregroundStyle(Color.readableSecondary)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
        }
    }

    private var links: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 18) { linkButtons }
            VStack(spacing: 0) { linkButtons }
        }
        .font(JKFont.small)
        .foregroundStyle(Color.readableSecondary)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private var linkButtons: some View {
        link(T("me.restore")) { Task { await restore() } }.disabled(isRestoring)
        link(coreText("paywall.terms")) { openURL(core.config.legal.terms) }
        link(coreText("paywall.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).lineLimit(1).fixedSize().frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Tarife

    /// Nur für automatische Bildschirmfotos (`-showPaywall YES`): Der Simulator bekommt von Apple keine Preise. Nie in der App aus dem App Store.
    private var showsSamples: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "showPaywall")
        #else
        return false
        #endif
    }

    private var plans: [PremiumPlan] { showsSamples ? samplePlans : applePlans }

    private var samplePlans: [PremiumPlan] {
        let config = purchases.config
        func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(LanguageChoice.locale)) }
        return [
            PremiumPlan(id: "yearly", isYearly: true, price: money(config.sampleYearlyPrice), perMonth: money(config.sampleYearlyPrice / 12),
                        trialDays: config.trialDays, product: nil),
            PremiumPlan(id: "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), perMonth: nil, trialDays: 0, product: nil)
        ]
    }

    private var applePlans: [PremiumPlan] {
        var result: [PremiumPlan] = []
        if let yearly = purchases.yearly {
            result.append(PremiumPlan(id: yearly.id, isYearly: true, price: yearly.displayPrice,
                                      perMonth: (yearly.price / 12).formatted(yearly.priceFormatStyle),
                                      trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            result.append(PremiumPlan(id: monthly.id, isYearly: false, price: monthly.displayPrice, perMonth: nil,
                                      trialDays: purchases.trialDays(for: monthly), product: monthly))
        }
        return result
    }

    private var selected: PremiumPlan? { plans.first { $0.id == selectedID } ?? plans.first }

    // MARK: Kauf

    /// Zugesagt wird die Erinnerung nur, wenn sie auch kommen kann.
    private var reminderText: String? {
        guard let days = selected?.trialDays, days > 1 else { return nil }
        let day = Reminders.trialReminderDay(trialDays: days)
        switch reminder {
        case .sure: return T("pay.remind", day)
        case .ifAllowed: return T("pay.remind.ask", day)
        case .none: return nil
        }
    }

    private func buy() async {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard let plan = selected, let product = plan.product else { return }
        isBuying = true
        defer { isBuying = false }
        do {
            switch try await purchases.purchase(product) {
            case .active:
                Haptics.success()
                if plan.trialDays > 1, await Reminders.requestPermission() {
                    let day = Reminders.trialReminderDay(trialDays: plan.trialDays)
                    await Reminders.scheduleOnce(id: "core.trial", at: Date().addingTimeInterval(TimeInterval(day) * 86_400),
                                                 title: core.config.displayName, body: coreText("trial.notification"))
                }
                onClose()
            case .pending: message = coreText("paywall.pending.message")
            case .cancelled: break
            }
        } catch {
            message = coreText("paywall.error.title")
        }
    }

    private func restore() async {
        isRestoring = true
        defer { isRestoring = false }
        switch await purchases.restorePurchases() {
        case .restored: message = T("me.restore.ok")
        case .notFound: message = T("me.restore.none")
        case .unreachable: message = T("me.restore.offline")
        case .cancelled: break
        }
    }
}
