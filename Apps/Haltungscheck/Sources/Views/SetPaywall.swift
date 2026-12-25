import SwiftUI
import StoreKit
import SwiftData
import PhotoCore

/// Bezahlseite: auf der Stange stecken Routinen mit Namen, gefüllt so viele, wie gratis sind, die weiteren als Umriss.
/// Zwei Preise als Felder, ein Knopf, ein Satz zu Abbuchung und Kündigung. Preise kommen immer von Apple; ohne Antwort stehen
/// keine da. Orange kommt hier nicht vor, denn es heißt überall „mehr als letztes Mal“.
struct SetPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Routine.created) private var routines: [Routine]
    let onClose: () -> Void

    /// Was in einer Preiszeile steht.
    struct Offer: Identifiable, Equatable {
        let id: String
        let isYearly: Bool
        /// Betrag, den Apple abbucht.
        let price: String
        /// Umgerechnet je Monat, nur beim Jahresabo.
        let perMonth: String?
        let trialDays: Int
        var period: String { isYearly ? coreText("period.year") : coreText("period.month") }
    }

    private enum Notice: Identifiable {
        case failed(String), pending
        var id: String { title }
        var title: String {
            switch self {
            case .failed: return coreText("paywall.error.title")
            case .pending: return coreText("paywall.pending.title")
            }
        }
        var message: String {
            switch self {
            case .failed(let text): return text
            case .pending: return coreText("paywall.pending.message")
            }
        }
    }

    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: Notice?
    @State private var restoreNotice: RestoreNotice?

    /// Nur für Bildschirmfotos (Testfassung mit `-showPaywall YES`): Beispielpreise, sichtbar so benannt.
    private var isSample: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "showPaywall") && core.purchases.products.isEmpty
        #else
        return false
        #endif
    }

    private var offers: [Offer] {
        if isSample {
            let config = core.purchases.config
            let style = Decimal.FormatStyle.Currency(code: "EUR", locale: AppLanguage.locale)
            return [
                Offer(id: config.yearlyID, isYearly: true, price: style.format(Decimal(config.sampleYearlyPrice)),
                      perMonth: style.format(Decimal(config.sampleYearlyPrice / 12)), trialDays: config.trialDays),
                Offer(id: config.monthlyID ?? "", isYearly: false, price: style.format(Decimal(config.sampleMonthlyPrice)),
                      perMonth: nil, trialDays: 0)
            ]
        }
        var list: [Offer] = []
        if let yearly = core.purchases.yearly {
            list.append(Offer(id: yearly.id, isYearly: true, price: yearly.displayPrice,
                              perMonth: (yearly.price / 12).formatted(yearly.priceFormatStyle),
                              trialDays: core.purchases.trialDays(for: yearly)))
        }
        if let monthly = core.purchases.monthly {
            list.append(Offer(id: monthly.id, isYearly: false, price: monthly.displayPrice, perMonth: nil,
                              trialDays: core.purchases.trialDays(for: monthly)))
        }
        return list
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    /// Eine Routine auf der Stange.
    struct Plate: Equatable {
        let name: String
        let isFree: Bool
    }

    /// Sechs Scheiben: zuerst die eigenen Routinen, dann Einsteiger-Pläne. So viele gefüllt, wie gratis sind.
    static func plates(own: [String], free: Int = FreeLimits.routines) -> [Plate] {
        let suggestions = StarterPlan.all.map(\.title).filter { !own.contains($0) }
        return (own + suggestions).prefix(6).enumerated().map { Plate(name: $0.element, isFree: $0.offset < free) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(core.paywall.headline.softHyphens)
                    .padding(.trailing, typeSize.isAccessibilitySize ? 44 : 0)
                    .padding(.horizontal, 20)
                    .padding(.top, typeSize.isAccessibilitySize ? 12 : 52)
                if typeSize.isAccessibilitySize {
                    // Größte Schrift: Preis und Knopf stehen vor der Erklärung und rollen mit.
                    VStack(alignment: .leading, spacing: 0) {
                        plans
                        footer.padding(.top, 16)
                        explanation.padding(.top, 28)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                } else {
                    RoutineShelf(plates: Self.plates(own: routines.map(\.name)))
                        .frame(height: 232)
                        .padding(.top, 10)
                    VStack(alignment: .leading, spacing: 0) {
                        explanation.padding(.top, 8)
                        plans.padding(.top, 20)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .padding(.bottom, 20)
        }
        .scrollBounceBehavior(.basedOnSize)
        .screenBackground()
        .statusBarGuard()
        .overlay(alignment: .topTrailing) { closeButton }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !typeSize.isAccessibilitySize { footer.thumbPanel() }
        }
        .task { await core.purchases.loadProducts() }
        .onChange(of: core.purchases.hasAccess) { _, active in
            if active { onClose() }
        }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }), presenting: notice) { _ in
            Button(coreText("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
        .alert(restoreNotice?.title ?? "", isPresented: Binding(get: { restoreNotice != nil }, set: { if !$0 { restoreNotice = nil } }),
               presenting: restoreNotice) { _ in
            Button(coreText("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }

    private var explanation: some View {
        VStack(alignment: .leading, spacing: 8) {
            AdaptiveStack(spacing: 4, vertical: .firstTextBaseline) {
                Text(T("paywall.bar.free", FreeLimits.routines))
                Spacer(minLength: 8)
                Text(T("paywall.bar.more")).multilineTextAlignment(.trailing)
            }
            .font(Brand.font(.body, weight: .medium))
            .foregroundStyle(Brand.ink)
            Text([core.paywall.subheadline, core.paywall.freeNote].compactMap { $0 }.joined(separator: " "))
                .font(Brand.font(.body))
                .foregroundStyle(Brand.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Brand.ink)
                .frame(width: 44, height: 44)
                .background(Brand.page, in: Circle())
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.trailing, 12)
        .padding(.top, 4)
        .accessibilityLabel(T("common.close"))
    }

    @ViewBuilder
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.loadFailed {
                VStack(alignment: .leading, spacing: 4) {
                    Text(coreText("paywall.unavailable"))
                        .font(Brand.font(.body))
                        .foregroundStyle(Brand.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(coreText("common.retry")) { Task { await core.purchases.reloadProducts() } }
                        .font(Brand.font(.body, weight: .medium))
                        .foregroundStyle(Brand.ink)
                        .frame(minHeight: 44)
                }
            } else {
                ProgressView().frame(maxWidth: .infinity, minHeight: 120)
            }
        } else {
            VStack(spacing: 10) {
                ForEach(offers) { planRow($0) }
            }
            if isSample {
                Text(coreText("paywall.fine.sample")).font(Brand.font(.caption)).foregroundStyle(Brand.muted).padding(.top, 8)
            }
        }
    }

    /// Ein Preis als Feld, gewählt mit dunklem Rand und Haken.
    private func planRow(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        let shape = RoundedRectangle(cornerRadius: Brand.corner, style: .continuous)
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(spacing: 14) {
                mark(isOn)
                AdaptiveStack(spacing: 4) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(offer.isYearly ? T("paywall.row.year") : T("paywall.row.month"))
                            .font(Brand.font(.body, weight: .medium))
                            .foregroundStyle(Brand.ink)
                        if let perMonth = offer.perMonth {
                            Text(T("paywall.row.permonth", Self.keepTogether(perMonth)))
                                .font(Brand.font(.subheadline))
                                .foregroundStyle(Brand.muted)
                        }
                    }
                    Spacer(minLength: 8)
                    Text(Self.keepTogether(offer.price))
                        .font(Brand.big(28))
                        .monospacedDigit()
                        .foregroundStyle(Brand.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 18)
            .frame(minHeight: 72)
            .overlay { shape.strokeBorder(isOn ? Brand.ink : Brand.line, lineWidth: 1.5) }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func mark(_ isOn: Bool) -> some View {
        ZStack {
            if isOn {
                Circle().fill(Brand.ink)
                Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(Brand.onInk)
            } else {
                Circle().strokeBorder(Brand.steel, lineWidth: 1.5)
            }
        }
        .frame(width: 26, height: 26)
        .accessibilityHidden(true)
    }

    /// Betrag und Währung brechen nie um.
    static func keepTogether(_ price: String) -> String {
        price.replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    private var footer: some View {
        VStack(spacing: 10) {
            if let offer = selected {
                Button { buy(offer) } label: {
                    if isBuying {
                        ProgressView().tint(Brand.onInk)
                    } else {
                        Text(offer.trialDays > 0 ? coreText("paywall.cta.trial", offer.trialDays) : coreText("paywall.cta.start"))
                    }
                }
                .buttonStyle(MainButtonStyle())
                .disabled(isBuying)
                Text(terms(offer))
                    .font(Brand.font(.footnote))
                    .foregroundStyle(Brand.muted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            links
        }
        .frame(maxWidth: .infinity)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.bottom, 8)
    }

    /// Ein Satz: erster Abbuchungstag, Preis, Verlängerung und Kündigung.
    private func terms(_ offer: Offer) -> String {
        let price = T(offer.isYearly ? "paywall.price.year" : "paywall.price.month", Self.keepTogether(offer.price))
        guard offer.trialDays > 0 else { return T("paywall.terms", price) }
        let charge = Calendar.current.date(byAdding: .day, value: offer.trialDays, to: CoreClock.now) ?? CoreClock.now
        return T("paywall.terms.trial", charge.dayMonth, price)
    }

    /// Drei Verweise in einer Zeile; passt es nicht, untereinander.
    private var links: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 18) { linkButtons }.frame(maxWidth: .infinity)
            VStack(spacing: 0) { linkButtons }
        }
    }

    @ViewBuilder
    private var linkButtons: some View {
        link(T("kern.link.restore")) { restore() }
        link(T("kern.link.terms")) { openURL(core.config.legal.terms) }
        link(T("kern.link.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Brand.font(.footnote))
                .foregroundStyle(Brand.muted)
                .lineLimit(1)
                .fixedSize()
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task {
            restoreNotice = RestoreNotice(await core.purchases.restorePurchases())
            isRestoring = false
        }
    }

    private func buy(_ offer: Offer) {
        guard let product = core.purchases.products.first(where: { $0.id == offer.id }) else { return }
        isBuying = true
        Task {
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
                case .pending: notice = .pending
                case .cancelled: break
                }
            } catch {
                notice = .failed(error.localizedDescription)
            }
        }
    }
}

/// Routinen als beschriftete Scheiben auf dem rechten Ende einer gebogenen Stange.
struct RoutineShelf: View {
    let plates: [SetPaywall.Plate]

    /// Die Stange fällt nach rechts ab, die Scheiben stehen senkrecht darauf.
    private static let drop: CGFloat = 26
    private static let top: CGFloat = 104

    private static func height(_ x: CGFloat, width: CGFloat) -> CGFloat {
        let u = (x - 20) / max(width - 20, 1)
        return top + u * u * drop
    }

    private static func angle(_ x: CGFloat, width: CGFloat) -> Angle {
        let run = max(width - 20, 1)
        return .radians(Double(atan(2 * (x - 20) / run / run * drop)))
    }

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let step = (width - 54) / CGFloat(max(plates.count, 1))
            ZStack(alignment: .topLeading) {
                bar(width: width)
                ForEach(Array(plates.enumerated()), id: \.offset) { index, item in
                    let x = 34 + (CGFloat(index) + 0.5) * step
                    plate(item, width: step - 6)
                        .rotationEffect(Self.angle(x, width: width))
                        .position(x: x, y: Self.height(x, width: width))
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func bar(width: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            Path { path in
                path.move(to: CGPoint(x: -10, y: Self.top))
                path.addLine(to: CGPoint(x: 20, y: Self.top))
                for part in 1...20 {
                    let x = 20 + (width - 10) * CGFloat(part) / 20
                    path.addLine(to: CGPoint(x: x, y: Self.height(x, width: width)))
                }
            }
            .stroke(Brand.ink, style: StrokeStyle(lineWidth: 11, lineJoin: .round))
            RoundedRectangle(cornerRadius: 3)
                .fill(Brand.ink)
                .frame(width: 9, height: 44)
                .position(x: 22, y: Self.top)
        }
    }

    private func plate(_ item: SetPaywall.Plate, width: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .continuous)
        return Text(item.name)
            .font(Brand.fixed(18, medium: true))
            .foregroundStyle(item.isFree ? Brand.onInk : Brand.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(width: 172)
            .rotationEffect(.degrees(-90))
            .frame(width: width, height: 196)
            .background { shape.fill(item.isFree ? Brand.ink : Brand.page) }
            .overlay { if !item.isFree { shape.strokeBorder(Brand.ink, lineWidth: 2) } }
    }
}

/// Meldung nach „Käufe wiederherstellen“.
struct RestoreNotice: Equatable {
    let title: String
    let message: String

    /// `nil`, wenn nichts zu sagen ist: gefunden (die Seite schließt sich) oder vom Nutzer abgebrochen.
    init?(_ outcome: Purchases.RestoreOutcome) {
        switch outcome {
        case .restored, .cancelled:
            return nil
        case .notFound:
            title = coreText("paywall.restore.none.title")
            message = coreText("paywall.restore.none.message")
        case .unreachable:
            title = coreText("paywall.restore")
            message = coreText("paywall.restore.unreachable")
        }
    }
}
