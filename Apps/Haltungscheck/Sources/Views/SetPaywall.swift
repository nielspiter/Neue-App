import SwiftUI
import StoreKit
import PhotoCore

/// Bezahlseite: eine Hantel sagt, worum es geht. Drei helle Scheiben sind die Routinen, die gratis sind, die kräftigen kämen mit dem Abo dazu.
/// Zwei Preise, ein Knopf, ein Satz zu Abbuchung und Kündigung. Preise und Probetage kommen immer von Apple; ohne Antwort
/// stehen keine da. Orange kommt hier nicht vor, denn es heißt überall „mehr als letztes Mal“.
struct SetPaywall: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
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

        /// Betrag, Zeitraum und Verlängerung, fest am Knopf: „danach 21,99 € pro Jahr, verlängert sich“.
        var renewalLine: String {
            // Betrag und Währung brechen nie um.
            let amount: String = price.replacingOccurrences(of: " ", with: "\u{00A0}")
            return T("paywall.renewsLine", coreText(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price", amount, period))
        }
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
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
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
            list.append(Offer(id: yearly.id, isYearly: true, price: yearly.textPrice,
                              perMonth: Money.store(yearly.price / 12, style: yearly.priceFormatStyle),
                              trialDays: core.purchases.trialDays(for: yearly)))
        }
        if let monthly = core.purchases.monthly {
            list.append(Offer(id: monthly.id, isYearly: false, price: monthly.textPrice, perMonth: nil,
                              trialDays: core.purchases.trialDays(for: monthly)))
        }
        return list
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                ScrollView { largeColumn }
                    .safeAreaInset(edge: .bottom, spacing: 0) { largeFoot }
            } else {
                // Alles auf einer Seite. Passt es nicht, wird erst die Hantel kleiner; reicht auch das nicht, rollt der obere Teil, und
                // Preise und Knopf bleiben unten stehen.
                ViewThatFits(in: .vertical) {
                    column(image: 196, planGap: 12)
                    column(image: 196)
                    column(image: 150)
                    column(image: 110)
                    column(image: 84)
                    column(image: 64, isTight: true)
                    column(image: 48, isTight: true)
                    shortPage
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

    /// Neue Gestaltung (nur Testversionen): Der Stapel läuft rechts aus dem Bild, statt drei gegen drei zu zeigen.
    private var isEndless: Bool { LookVariant.shown(lookRaw) == .bold }

    /// Freie Höhe verteilt sich über und unter der Hantel und vor dem Knopf, statt als eine Lücke über den Preisen zu stehen.
    private func column(image: CGFloat, planGap: CGFloat = 8, isTight: Bool = false) -> some View {
        let isBig = image > 130
        return VStack(alignment: .leading, spacing: 0) {
            title
            Spacer(minLength: isBig ? 22 : 12).frame(maxHeight: 40)
            RoutineBar(height: image, isEndless: isEndless)
            explanation(isTight ? .subheadline : .body)
                .padding(.horizontal, 20)
                .padding(.top, isBig ? 20 : 14)
            Spacer(minLength: isTight ? 8 : 12)
            plans(gap: planGap).padding(.horizontal, 20)
            Spacer(minLength: 14).frame(maxHeight: 30)
            footer.padding(.horizontal, 20)
        }
    }

    /// Kleines iPhone: Titel, Hantel und Erklärung rollen als ganze Blöcke, Preise und Knopf stehen darunter und verdecken nichts.
    private var shortPage: some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                title
                RoutineBar(height: 64, isEndless: isEndless).padding(.top, 12)
                explanation(.subheadline)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)
            }
            offer.thumbPanel()
        }
    }

    private var offer: some View {
        VStack(alignment: .leading, spacing: 14) {
            plans()
            footer
        }
    }

    /// Größte Schrift: direkt unter dem Titel beide Preise, dann die Bedingungen, die Verweise und die Hantel. Der Knopf bleibt unten stehen.
    private var largeColumn: some View {
        VStack(alignment: .leading, spacing: 12) {
            title.dynamicTypeSize(...DynamicTypeSize.accessibility1)
            VStack(alignment: .leading, spacing: 20) {
                plans()
                if let selected { termsText(selected) }
                links
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, 20)
            RoutineBar(height: 120, isEndless: isEndless)
            explanation(.body).padding(.horizontal, 20)
        }
        .padding(.bottom, 20)
    }

    /// Größte Schrift: fest unten der Knopf und darunter Betrag, Zeitraum und Verlängerung des gewählten Abos.
    @ViewBuilder
    private var largeFoot: some View {
        if let selected {
            VStack(spacing: 8) {
                buyButton(selected)
                Text(selected.renewalLine)
                    .font(Brand.font(.footnote))
                    .foregroundStyle(Brand.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("paywall.renewal")
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .thumbPanel()
        }
    }

    /// Titel auf Höhe des Schließen-Knopfs, daneben bleibt Platz für ihn.
    private var title: some View {
        // Der Text hält „wie du willst“ mit festen Leerzeichen zusammen; bei größter Schrift passt das nicht mehr in eine Zeile.
        let text = core.paywall.headline
        let shown = typeSize.isAccessibilitySize ? text.replacingOccurrences(of: "\u{00A0}", with: " ") : text
        return PageTitle(shown.softHyphens)
            .padding(.leading, 20)
            .padding(.trailing, 76)
            .padding(.top, 6)
    }

    /// Was das Abo sonst noch bringt und was ohne bleibt. Größte Schrift: nur was ohne bleibt, der Rest steht dort schon unter der Hantel.
    private func explanation(_ style: Font.TextStyle) -> some View {
        let whole = [core.paywall.subheadline, core.paywall.freeNote].compactMap { $0 }.joined(separator: " ")
        let short = core.paywall.freeNote ?? core.paywall.subheadline ?? ""
        return Text((typeSize.isAccessibilitySize ? short : whole).softHyphens)
            .fixedSize(horizontal: false, vertical: true)
            .font(Brand.font(style))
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
    private func plans(gap: CGFloat = 8) -> some View {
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
            VStack(alignment: .leading, spacing: isLarge ? 0 : gap) {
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
                    if isLarge {
                        // Betrag und Zeitraum in einer Zeile, damit beide Tarife samt Knopf ins erste Bild passen.
                        HStack(alignment: .firstTextBaseline, spacing: 8) { amount(offer, size: 28) }
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                    } else {
                        Spacer(minLength: 8)
                        VStack(alignment: .trailing, spacing: -2) { amount(offer, size: 26) }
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

    @ViewBuilder
    private func amount(_ offer: Offer, size: CGFloat) -> some View {
        Text(Self.keepTogether(offer.price))
            .font(Brand.big(size))
            .foregroundStyle(Brand.ink)
        Text(offer.isYearly ? T("paywall.per.year") : T("paywall.per.month"))
            .font(Brand.font(.footnote))
            .foregroundStyle(Brand.muted)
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
            buyButton(offer)
            termsText(offer)
        }
        .frame(maxWidth: .infinity)
    }

    private func buyButton(_ offer: Offer) -> some View {
        Button { buy(offer) } label: {
            if isBuying {
                ProgressView().tint(Brand.onInk)
            } else {
                Text(offer.trialDays > 0 ? coreText("paywall.cta.trial", offer.trialDays) : coreText("paywall.cta.start"))
            }
        }
        .buttonStyle(MainButtonStyle())
        .disabled(isBuying)
    }

    private func termsText(_ offer: Offer) -> some View {
        Text(terms(offer))
            .font(Brand.font(.subheadline))
            .foregroundStyle(Brand.muted)
            .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .center)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Ein Satz: erster Abbuchungstag, Preis, Verlängerung und Kündigung.
    private func terms(_ offer: Offer) -> String {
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
                link(T("kern.link.restore.short"), spoken: T("kern.link.restore")) { restore() }
                Spacer(minLength: 10)
                link(T("kern.link.terms")) { openURL(core.config.legal.terms) }
                Spacer(minLength: 10)
                link(T("kern.link.privacy")) { openURL(core.config.legal.privacy) }
            }
            VStack(spacing: 0) {
                link(T("kern.link.restore.short"), spoken: T("kern.link.restore")) { restore() }
                link(T("kern.link.terms")) { openURL(core.config.legal.terms) }
                link(T("kern.link.privacy")) { openURL(core.config.legal.privacy) }
            }
        }
    }

    /// `spoken` = ganzer Name für VoiceOver, wenn die Zeile nur Platz für die kurze Form hat.
    private func link(_ title: String, spoken: String? = nil, action: @escaping () -> Void) -> some View {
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
        .accessibilityLabel(spoken ?? title)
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

/// Eine Scheibe je Routine auf einer Stange, der Bund links. Hell: gratis. Kräftig: kämen mit dem Abo dazu, um sie geht es hier;
/// die Stange läuft rechts aus dem Bild, denn es werden beliebig viele. Hier steht eine Scheibe für eine Routine, darum ohne Aufdruck und ohne Orange.
struct RoutineBar: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize
    let height: CGFloat
    /// Die kräftigen Scheiben laufen rechts aus dem Bild weiter: Es werden beliebig viele, nicht nur drei mehr.
    var isEndless = false

    static let extra = 3
    /// So viele Scheiben braucht es, damit auch die letzte ganz außerhalb des Bildes liegt.
    static let endless = 7
    /// Abstand der Scheiben. Im endlosen Stapel etwas weiter: So liegt die Nabe der ersten Scheibe am Rand ganz außerhalb, statt als
    /// Splitter hineinzuragen, und die Stange läuft bis zum Rand durch.
    static let step: CGFloat = 46
    static let endlessStep: CGFloat = 47.5
    /// Halbe Breite einer Nabe im Verhältnis zum Radius der Scheibe (`LoadPainter.plate`).
    static let hubShare: CGFloat = 56.0 / 225 * LoadEnd.lean

    /// Vordere Fläche jeder Scheibe von links nach rechts, gerechnet für die Breite des Entwurfs (393).
    static func fronts(width: CGFloat, free: Int = FreeLimits.routines, extra: Int = RoutineBar.extra,
                       step: CGFloat = RoutineBar.step) -> [(x: CGFloat, isFree: Bool)] {
        let scale = width / 393
        return (0..<(free + extra)).map { index in
            (x: (74 + step * CGFloat(index)) * scale, isFree: index < free)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            bar
            Group {
                if typeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 8) {
                        free
                        more
                    }
                } else {
                    HStack(alignment: .top, spacing: 0) {
                        // „Mit Abo“ beginnt unter der ersten kräftigen Scheibe.
                        free.padding(.trailing, 12).frame(width: 156, alignment: .leading)
                        more
                    }
                }
            }
            .padding(.horizontal, 20)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .accessibilityElement(children: .combine)
    }

    private var free: some View { caption(T("paywall.bar.free", FreeLimits.routines), isStrong: false) }
    private var more: some View { caption(typeSize.isAccessibilitySize ? T("paywall.bar.more.own") : T("paywall.bar.more"), isStrong: true) }

    private func caption(_ text: String, isStrong: Bool) -> some View {
        Text(text.softHyphens)
            .font(Brand.font(.body, weight: isStrong ? .medium : .regular))
            .foregroundStyle(Brand.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var bar: some View {
        let colors = LoadColors.of(scheme)
        let quiet = LoadColors.quiet(scheme)
        return Canvas { context, size in
            let extra: Int = isEndless ? Self.endless : Self.extra
            let step: CGFloat = isEndless ? Self.endlessStep : Self.step
            let fronts = Self.fronts(width: size.width, extra: extra, step: step)
            Self.draw(in: context, size: size, fronts: fronts, colors: colors, quiet: quiet)
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }

    /// Derselbe Baukasten wie überall, nur gespiegelt: So liest man von links erst, was gratis ist.
    private static func draw(in context: GraphicsContext, size: CGSize, fronts: [(x: CGFloat, isFree: Bool)], colors: LoadColors, quiet: LoadColors) {
        let radius = min(size.height * 0.455, size.width * 0.23)
        guard radius > 6 else { return }
        var flipped = context
        flipped.translateBy(x: size.width, y: 0)
        flipped.scaleBy(x: -1, y: 1)
        let unit = radius / 225
        let painter = LoadPainter(context: flipped, colors: colors, lean: LoadEnd.lean, unit: unit)
        let freePainter = LoadPainter(context: flipped, colors: quiet, lean: LoadEnd.lean, unit: unit)
        let y = size.height / 2
        let width = 52 * unit * painter.along
        let sleeve = 25 * unit
        let shaft = 14 * unit
        // Ab hier von rechts nach links gerechnet, die Spiegelung dreht es um.
        let spots = fronts.map { (x: size.width - $0.x, isFree: $0.isFree) }
        guard let first = spots.first, let last = spots.last else { return }
        let collar = first.x + width + 16 * unit
        flipped.fill(Path(CGRect(x: collar, y: y - shaft, width: max(size.width - collar, 0) + 4, height: 2 * shaft)),
                     with: LoadPainter.shading(LoadColors.steel, y: y, radius: shaft))
        painter.cylinder(collar + 10 * unit, y, width: 22 * unit, radius: 42 * unit, LoadColors.steel)
        painter.disc(collar - 12 * unit, y, 42 * unit, LoadColors.steelFace)
        var end = collar - 12 * unit
        for spot in spots {
            let back = spot.x + width
            painter.cylinder(end, y, width: max(end - back, 0) + 4, radius: sleeve, LoadColors.steel)
            let one = spot.isFree ? freePainter : painter
            one.plate(back, y, width: width, radius: radius)
            one.shadow(spot.x, y, radius: radius, next: sleeve * 1.7)
            end = spot.x
        }
        // Liegt die letzte Scheibe schon außerhalb, ist davor keine Stange mehr zu sehen.
        if last.x > 0 { painter.cylinder(last.x, y, width: last.x + 40, radius: sleeve, LoadColors.steel) }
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
