import SwiftUI
import StoreKit
import SwiftData
import PhotoCore

/// Bezahlseite: die eigenen Routinen als Zeilen und darunter eine weitere, die mit dem Abo dazukäme.
/// Zwei Preise, ein Knopf, ein Satz zu Abbuchung und Kündigung. Preise und Probetage kommen immer von Apple; ohne Antwort
/// stehen keine da. Orange kommt hier nicht vor, denn es heißt überall „mehr als letztes Mal“.
struct SetPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Routine.created) private var routines: [Routine]
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    @Query private var custom: [CustomLift]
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

    /// Was über den Preisen steht: die Plätze, die gratis sind, und ein Beispiel für eine Routine mehr.
    struct Shelf {
        /// So viele Plätze, wie gratis sind; `nil` ist noch frei.
        let places: [Routine?]
        /// Wie viele Routinen es schon gibt.
        let count: Int
        /// Erster Einsteiger-Plan, den es noch nicht gibt, möglichst einer mit der Langhantel.
        let next: StarterPlan?

        init(own: [Routine], free: Int = FreeLimits.routines) {
            let shown = own.prefix(free).map { Optional($0) }
            places = shown + Array(repeating: nil, count: max(free - shown.count, 0))
            count = own.count
            let names = Set(own.map(\.name))
            let open = StarterPlan.all.filter { !names.contains($0.title) }
            next = open.first { $0.barbellLift != nil } ?? open.first
        }

        /// „Und als vierte zum Beispiel“ stimmt nur, solange die gratis Plätze noch reichen.
        var isFourth: Bool { count <= places.count }
    }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                ScrollView { largeColumn }
            } else {
                // Alles auf einer Seite. Passt es nicht, wird erst das Beispiel kleiner; reicht auch das nicht, rollt der obere
                // Teil, und Preise und Knopf bleiben unten stehen.
                ViewThatFits(in: .vertical) {
                    column(image: 146)
                    column(image: 104)
                    ScrollView {
                        intro(image: 104).padding(.bottom, 16)
                    }
                    .safeAreaInset(edge: .bottom, spacing: 0) { offer.thumbPanel() }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .screenBackground()
        .statusBarGuard()
        .overlay(alignment: .topTrailing) { closeButton }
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

    private func column(image: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            intro(image: image)
            Spacer(minLength: 12)
            offer.padding(.horizontal, 20)
        }
    }

    private func intro(image: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            title
            shelf(image: image).padding(.top, 14)
            explanation
                .padding(.horizontal, 20)
                .padding(.top, 14)
        }
    }

    private var offer: some View {
        VStack(alignment: .leading, spacing: 14) {
            plans
            footer
        }
    }

    /// Größte Schrift: Titel, was gratis bleibt, Preis und Knopf; die Routinen folgen darunter.
    private var largeColumn: some View {
        VStack(alignment: .leading, spacing: 20) {
            title
            explanation.padding(.horizontal, 20)
            offer.padding(.horizontal, 20)
            shelf(image: 146)
        }
        .padding(.bottom, 20)
    }

    /// Titel auf Höhe des Schließen-Knopfs, daneben bleibt Platz für ihn.
    private var title: some View {
        PageTitle(core.paywall.headline.softHyphens)
            .padding(.leading, 20)
            .padding(.trailing, 76)
            .padding(.top, 6)
    }

    // MARK: Routinen

    @ViewBuilder
    private func shelf(image: CGFloat) -> some View {
        let shelf = Shelf(own: routines)
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(shelf.places.enumerated()), id: \.offset) { index, routine in
                    if index > 0 { Hairline() }
                    place(routine)
                }
            }
            .padding(.horizontal, 20)
            if let next = shelf.next {
                example(next, isFourth: shelf.isFourth, image: image).padding(.top, 10)
            }
        }
    }

    /// Eine eigene Routine mit dem Bild ihrer ersten Übung, so wie sie zuletzt beladen war.
    private func place(_ routine: Routine?) -> some View {
        HStack(spacing: 14) {
            if let routine, let first = routine.items.first {
                LiftImage(lift: LiftLibrary.lift(first.liftID, custom: custom), kg: lastKg(first.liftID), place: .slot)
                    .frame(width: 48, height: 40)
            } else {
                Color.clear.frame(width: 48, height: 40)
            }
            Text(routine?.name ?? T("paywall.place.free"))
                .font(Brand.font(.body, weight: routine == nil ? .regular : .medium))
                .foregroundStyle(routine == nil ? Brand.muted : Brand.ink)
                .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: 44)
        .accessibilityElement(children: .combine)
    }

    private func lastKg(_ liftID: String) -> Double? {
        LiftLoad.latest(workouts).first { $0.liftID == liftID }?.kg
    }

    /// Die nächste Routine als Beispiel. Kein Gewicht und kein Zuwachs, denn es gibt sie noch nicht.
    private func example(_ plan: StarterPlan, isFourth: Bool, image: CGFloat) -> some View {
        AdaptiveStack(spacing: 8, vertical: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(isFourth ? T("paywall.next.fourth") : T("paywall.next.other"))
                    .font(Brand.font(.body))
                    .foregroundStyle(Brand.muted)
                Text(plan.title.softHyphens)
                    .font(Brand.headingBig(26))
                    .foregroundStyle(Brand.ink)
                Text(plan.liftNames())
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(Brand.muted)
                    .padding(.top, 4)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            if let lift = plan.barbellLift {
                LiftImage(lift: lift, kg: Self.onePlate(), place: .offer)
                    .frame(width: image * 160 / 146, height: image)
            }
        }
        .padding(.leading, 20)
        .padding(.trailing, typeSize.isAccessibilitySize ? 20 : 0)
        .accessibilityElement(children: .combine)
    }

    /// Stange mit der größten Scheibe auf jeder Seite.
    static func onePlate(unit: WeightUnit = .current) -> Double {
        unit.kilograms(from: LiftLoad.bar(.barbell, unit: unit) + 2 * (unit.plates.max() ?? 20))
    }

    private var explanation: some View {
        Text([core.paywall.freeNote, core.paywall.subheadline].compactMap { $0 }.joined(separator: " "))
            .font(Brand.font(.body))
            .foregroundStyle(Brand.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var closeButton: some View {
        Button(action: onClose) {
            HeadIcon("xmark")
        }
        .buttonStyle(.plain)
        .padding(.trailing, 20)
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
                        .buttonStyle(SoftButtonStyle())
                }
            } else {
                ProgressView().frame(maxWidth: .infinity, minHeight: 120)
            }
        } else {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(offers) { planRow($0) }
                if isSample {
                    Text(coreText("paywall.fine.sample")).font(Brand.font(.caption)).foregroundStyle(Brand.muted)
                }
            }
        }
    }

    /// Ein Preis als Zeile; nur der gewählte hat einen Rand.
    private func planRow(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        let shape = RoundedRectangle(cornerRadius: 22, style: .continuous)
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
                        if let detail = self.detail(offer) {
                            Text(detail)
                                .font(Brand.font(.subheadline))
                                .foregroundStyle(Brand.muted)
                        }
                    }
                    Spacer(minLength: 8)
                    Text(Self.keepTogether(offer.price))
                        .font(Brand.big(28))
                        .foregroundStyle(Brand.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 7)
            .padding(.horizontal, 18)
            .frame(minHeight: offer.isYearly ? 62 : 58)
            .overlay { if isOn { shape.strokeBorder(Brand.ink, lineWidth: 2.5) } }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    /// Zweite Zeile: der Preis je Monat, oder dass es hier keine Probezeit gibt, wenn die andere Zeile eine hat.
    private func detail(_ offer: Offer) -> String? {
        if let perMonth = offer.perMonth { return T("paywall.row.permonth", Self.keepTogether(perMonth)) }
        return offer.trialDays == 0 && offers.contains { $0.trialDays > 0 } ? T("paywall.row.notrial") : nil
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
        VStack(spacing: 8) {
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
                    .font(Brand.font(.subheadline))
                    .foregroundStyle(Brand.muted)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            links
        }
        .frame(maxWidth: .infinity)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.bottom, 4)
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
            HStack(spacing: 0) {
                link(T("kern.link.restore")) { restore() }
                Spacer(minLength: 10)
                link(T("kern.link.terms")) { openURL(core.config.legal.terms) }
                Spacer(minLength: 10)
                link(T("kern.link.privacy")) { openURL(core.config.legal.privacy) }
            }
            VStack(spacing: 0) {
                link(T("kern.link.restore")) { restore() }
                link(T("kern.link.terms")) { openURL(core.config.legal.terms) }
                link(T("kern.link.privacy")) { openURL(core.config.legal.privacy) }
            }
        }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Brand.font(.subheadline))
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
