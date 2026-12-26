import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Bezahlseite: echte Routinen mit Namen sagen, worum es geht. Oben die drei, die gratis sind (zuerst die eigenen), darunter fertige
/// Pläne, die mit dem Abo dazukämen.
/// Zwei Preise, ein Knopf, ein Satz zu Abbuchung und Kündigung. Preise und Probetage kommen immer von Apple; ohne Antwort
/// stehen keine da. Orange kommt hier nicht vor, denn es heißt überall „mehr als letztes Mal“.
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

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                ScrollView { largeColumn }
            } else {
                // Alles auf einer Seite. Passt es nicht, steht erst ein Beispiel weniger da, dann rücken die Zeilen zusammen; reicht auch
                // das nicht, rollt der obere Teil, und Preise und Knopf bleiben unten stehen.
                ViewThatFits(in: .vertical) {
                    column(more: 2, row: 56)
                    column(more: 2, row: 48)
                    column(more: 1, row: 46)
                    ScrollView {
                        intro(more: 2, row: 56).padding(.bottom, 16)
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

    private func column(more: Int, row: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            intro(more: more, row: row)
            Spacer(minLength: 12)
            offer.padding(.horizontal, 20)
        }
    }

    private func intro(more: Int, row: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            title
            RoutineOffer(own: routines, more: more, row: row).padding(.top, 18)
            explanation
                .padding(.horizontal, 20)
                .padding(.top, 8)
        }
    }

    private var offer: some View {
        VStack(alignment: .leading, spacing: 14) {
            plans
            footer
        }
    }

    /// Größte Schrift: ein Satz, der gewählte Preis und der Knopf im ersten Bild; danach die Wahl, die Verweise und die Routinen.
    private var largeColumn: some View {
        VStack(alignment: .leading, spacing: 20) {
            title.dynamicTypeSize(...DynamicTypeSize.accessibility1)
            VStack(alignment: .leading, spacing: 20) {
                if let selected {
                    VStack(alignment: .leading, spacing: 0) {
                        NumberUnit(value: Self.keepTogether(selected.price), size: 64, cap: 72)
                        Text(selected.isYearly ? T("paywall.per.year") : T("paywall.per.month"))
                            .font(Brand.font(.body))
                            .foregroundStyle(Brand.muted)
                    }
                    .accessibilityElement(children: .combine)
                    purchase(selected)
                }
                plans
                links
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, 20)
            RoutineOffer(own: routines, more: 2, row: 0)
            explanation.padding(.horizontal, 20)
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

    /// Was das Abo sonst noch bringt und was ohne bleibt.
    private var explanation: some View {
        Text([core.paywall.subheadline, core.paywall.freeNote].compactMap { $0 }.joined(separator: " ").softHyphens)
            .fixedSize(horizontal: false, vertical: true)
            .font(Brand.font(typeSize.isAccessibilitySize ? .body : .subheadline))
            .foregroundStyle(Brand.muted)
            // Darüber passt „Gewichtsvorschläge“ in keine Zeile mehr und bräche mitten im Wort.
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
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
            let isLarge = typeSize.isAccessibilitySize
            VStack(alignment: .leading, spacing: isLarge ? 0 : 8) {
                ForEach(offers) { offer in planRow(offer) }
                if isSample {
                    Text(coreText("paywall.fine.sample")).font(Brand.font(.caption)).foregroundStyle(Brand.muted)
                }
            }
        }
    }

    /// Ein Preis als Karte, die gewählte mit kräftigem Rand. Bei größter Schrift offene Zeilen ohne Rahmen, damit der Text die ganze
    /// Breite hat. Der Zeitraum steht direkt unter dem Betrag.
    private func planRow(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        let isLarge = typeSize.isAccessibilitySize
        // Kreisbogen statt „continuous“: Bei 62 Höhe bekäme der Rand sonst kleine Stufen.
        let shape = RoundedRectangle(cornerRadius: 22, style: .circular)
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            // Sehr große Schrift: Der Haken steht neben dem Namen, nicht zwischen den Zeilen.
            HStack(alignment: isLarge ? .top : .center, spacing: 14) {
                mark(isOn).padding(.top, isLarge ? 9 : 0)
                AdaptiveStack(spacing: 4) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(offer.isYearly ? T("paywall.row.year") : T("paywall.row.month"))
                            .font(Brand.font(.body, weight: isOn || !isLarge ? .medium : .regular))
                            .foregroundStyle(Brand.ink)
                        if let detail = self.detail(offer) {
                            Text(detail)
                                .font(Brand.font(.subheadline))
                                .foregroundStyle(Brand.muted)
                        }
                    }
                    // Größte Schrift: Der gewählte Preis steht schon groß über dem Knopf, hier genügt der Haken.
                    if !(isLarge && isOn) {
                        Spacer(minLength: 8)
                        VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: -2) {
                            Text(Self.keepTogether(offer.price))
                                .font(Brand.big(isLarge ? 28 : 26))
                                .foregroundStyle(Brand.ink)
                            Text(offer.isYearly ? T("paywall.per.year") : T("paywall.per.month"))
                                .font(Brand.font(.footnote))
                                .foregroundStyle(Brand.muted)
                        }
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 7)
            .padding(.horizontal, isLarge ? 0 : 18)
            .frame(minHeight: isLarge ? 66 : 62)
            .overlay {
                if !isLarge { shape.strokeBorder(isOn ? Brand.ink : Brand.steel, lineWidth: isOn ? 2.5 : 1) }
            }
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
            if let offer = selected { purchase(offer) }
            links
        }
        .frame(maxWidth: .infinity)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.bottom, 4)
    }

    /// Der Knopf und direkt darunter, was er kostet.
    private func purchase(_ offer: Offer) -> some View {
        VStack(spacing: 8) {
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
        .frame(maxWidth: .infinity)
    }

    /// Ein Satz: erster Abbuchungstag, Preis, Verlängerung und Kündigung. Bei größter Schrift steht der Preis groß direkt über dem Knopf
    /// und wird hier nicht wiederholt.
    private func terms(_ offer: Offer) -> String {
        if typeSize.isAccessibilitySize {
            guard offer.trialDays > 0 else { return T("paywall.terms.short") }
            return T("paywall.terms.short.trial", chargeDay(offer).dayMonth)
        }
        let price = T(offer.isYearly ? "paywall.price.year" : "paywall.price.month", Self.keepTogether(offer.price))
        guard offer.trialDays > 0 else { return T("paywall.terms", price) }
        return T("paywall.terms.trial", chargeDay(offer).dayMonth, price)
    }

    private func chargeDay(_ offer: Offer) -> Date {
        Calendar.current.date(byAdding: .day, value: offer.trialDays, to: CoreClock.now) ?? CoreClock.now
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

/// Welche Routinen auf der Bezahlseite stehen. Reine Rechnung, testbar.
struct RoutineShelf: Equatable {
    struct Row: Equatable {
        let title: String
        let liftIDs: [String]
    }

    /// So viele, wie gratis sind: zuerst die eigenen, die übrigen Plätze mit fertigen Plänen.
    let free: [Row]
    /// Fertige Pläne, die es noch nicht gibt und die mit dem Abo dazukämen; der zweite möglichst mit anderem Gerät als der erste.
    let more: [Row]

    init(own: [Row], places: Int = FreeLimits.routines, more count: Int) {
        let names = Set(own.map(\.title))
        let open = StarterPlan.all.filter { !names.contains($0.title) }.map { Row(title: $0.title, liftIDs: $0.items.map(\.liftID)) }
        let mine = Array(own.prefix(places))
        let filler = max(places - mine.count, 0)
        free = mine + open.prefix(filler)
        var rest = Array(open.dropFirst(filler))
        var picked: [Row] = []
        while picked.count < count, !rest.isEmpty {
            let used = picked.map { Self.gear($0) }
            let index = rest.firstIndex { !used.contains(Self.gear($0)) } ?? 0
            picked.append(rest.remove(at: index))
        }
        more = picked
    }

    private static func gear(_ row: Row) -> Gear {
        guard let first = row.liftIDs.first else { return .mat }
        return Gear.of(LiftLibrary.lift(first), kg: nil)
    }
}

/// Die Routinen der Bezahlseite: Gerät der ersten Übung, Name, die ersten zwei Übungen. Ohne Orange, denn hier wird nichts mehr als letztes Mal.
struct RoutineOffer: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var custom: [CustomLift]
    @Query(sort: \Workout.start, order: .reverse) private var workouts: [Workout]
    let own: [Routine]
    let more: Int
    /// Höhe einer Zeile; bei sehr großer Schrift ohne Bedeutung.
    let row: CGFloat

    var body: some View {
        let shelf = RoutineShelf(own: own.map { RoutineShelf.Row(title: $0.name, liftIDs: $0.items.map(\.liftID)) }, more: more)
        let best = Dictionary(LiftLoad.bests(workouts).map { ($0.liftID, $0.kg ?? 0) }, uniquingKeysWith: max)
        VStack(alignment: .leading, spacing: typeSize.isAccessibilitySize ? 24 : 14) {
            group(T("paywall.bar.free", FreeLimits.routines), rows: shelf.free, best: best)
            if !shelf.more.isEmpty { group(T("paywall.bar.more"), rows: shelf.more, best: best) }
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private func group(_ title: String, rows: [RoutineShelf.Row], best: [String: Double]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title.softHyphens)
                .font(Brand.font(.body, weight: .medium))
                .foregroundStyle(Brand.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(rows.enumerated()), id: \.offset) { _, item in line(item, best: best) }
        }
    }

    @ViewBuilder
    private func line(_ item: RoutineShelf.Row, best: [String: Double]) -> some View {
        let lifts = item.liftIDs.map { LiftLibrary.lift($0, custom: custom) }
        if typeSize.isAccessibilitySize {
            Text(item.title.softHyphens)
                .font(Brand.font(.body))
                .foregroundStyle(Brand.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        } else {
            HStack(spacing: 14) {
                Group {
                    if let first = lifts.first {
                        LiftImage(lift: first, kg: weight(first, best: best), place: .shelf)
                    } else {
                        Color.clear
                    }
                }
                .frame(width: 58, height: 46)
                VStack(alignment: .leading, spacing: 0) {
                    Text(item.title)
                        .font(Brand.font(.body))
                        .foregroundStyle(Brand.ink)
                    Text(lifts.prefix(2).map(\.name).joined(separator: ", "))
                        .font(Brand.font(.subheadline))
                        .foregroundStyle(Brand.muted)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(height: row)
            .accessibilityElement(children: .combine)
        }
    }

    /// Das eigene Bestgewicht. Wo es keins gibt, liegt auf der Stange eine Scheibe je Seite, damit man sie als Hantel erkennt.
    private func weight(_ lift: Lift, best: [String: Double]) -> Double? {
        if let kg = best[lift.id], kg > 0 { return kg }
        let unit = WeightUnit.current
        switch Gear.of(lift, kg: nil) {
        case .barbell: return unit.kilograms(from: LiftLoad.bar(lift.equipment, unit: unit) + 2 * (unit.plates.first ?? 20))
        case .stack: return 40
        default: return nil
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
