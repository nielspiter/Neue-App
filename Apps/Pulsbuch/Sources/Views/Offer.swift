import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Text des Kerns in der gewählten Sprache, mit eigenem Wortlaut der App, wo es einen gibt. Der Kern schreibt gerade Apostrophe,
/// die App typografische: auf einer Seite nur eine Sorte.
func coreText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: LanguageChoice.locale, arguments: args).replacingOccurrences(of: "'", with: "’")
}

extension View {
    /// Öffnet die Premium-Seite von `TensiNote` über der Seite, auf der man gerade ist.
    /// `period`: der Zeitraum, der dort gerade gewählt ist. „Alles“ hat kein Davor, dann stehen neunzig Tage da.
    func offerCover(_ isPresented: Binding<Bool>, period: Period = .quarter) -> some View {
        fullScreenCover(isPresented: isPresented) {
            OfferView(period: period == .all ? .quarter : period) { isPresented.wrappedValue = false }
        }
    }
}

/// Premium: das Bild ist das Angebot. Der gewählte Zeitraum neben dem gleich langen davor, dasselbe Bild wie im Vergleich (`ComparisonSheet`),
/// mit eigenen Werten, sobald beide Zeiträume Messungen haben, gleich ob besser oder schlechter; sonst ein benanntes Beispiel.
/// Darunter in drei Zeilen, was Premium kann, dann zwei Preise, die Bedingungen und ein Knopf. Preise kommen immer von Apple.
struct OfferView: View {
    @Environment(CoreServices.self) private var core
    @Environment(People.self) private var people
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Query private var everyone: [Reading]
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    let period: Period
    let onClose: () -> Void

    init(period: Period = .quarter, onClose: @escaping () -> Void) {
        self.period = period
        self.onClose = onClose
    }

    struct Offer: Identifiable, Equatable {
        let id: String
        let isYearly: Bool
        /// Betrag, den Apple abbucht.
        let price: String
        let perMonth: String?
        let trialDays: Int
        var title: String { coreText(isYearly ? "plan.yearly" : "plan.monthly") }
        var period: String { coreText(isYearly ? "period.year" : "period.month") }
    }

    private struct Notice {
        let title: String
        let message: String
    }

    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: Notice?
    @State private var promise: Reminders.Promise = .none

    /// Nur im Testbau mit `-showPaywall YES`: Beispielpreise, sichtbar so benannt.
    private var isSample: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "showPaywall")
        #else
        return false
        #endif
    }

    private var offers: [Offer] {
        let config = core.purchases.config
        if isSample {
            let euro = Decimal.FormatStyle.Currency(code: "EUR", locale: LanguageChoice.locale)
            return [
                Offer(id: config.yearlyID, isYearly: true, price: euro.format(Decimal(config.sampleYearlyPrice)),
                      perMonth: euro.format(Decimal(config.sampleYearlyPrice / 12)), trialDays: config.trialDays),
                Offer(id: config.monthlyID ?? "monthly", isYearly: false, price: euro.format(Decimal(config.sampleMonthlyPrice)),
                      perMonth: nil, trialDays: 0)
            ]
        }
        var result: [Offer] = []
        if let yearly = core.purchases.yearly {
            result.append(Offer(id: yearly.id, isYearly: true, price: yearly.textPrice,
                                perMonth: Money.store(yearly.price / 12, style: yearly.priceFormatStyle),
                                trialDays: core.purchases.trialDays(for: yearly)))
        }
        if let monthly = core.purchases.monthly {
            result.append(Offer(id: monthly.id, isYearly: false, price: monthly.textPrice, perMonth: nil,
                                trialDays: core.purchases.trialDays(for: monthly)))
        }
        return result
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }
    private var isLarge: Bool { dynamicTypeSize >= .xxxLarge }
    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    var body: some View {
        VStack(spacing: 0) {
            head
            ScrollViewReader { proxy in
                page
                    .onAppear {
                        #if DEBUG
                        // Nur für automatische Bildschirmfotos: gleich ganz unten.
                        if UserDefaults.standard.string(forKey: "shotScroll") == "end" {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { proxy.scrollTo("end", anchor: .bottom) }
                        }
                        #endif
                    }
            }
        }
        .readableWidth()
        .background { if isBold { BoldOfferGround() } }
        .background(Praxis.paper.ignoresSafeArea())
        .task { await core.purchases.loadProducts() }
        .task { promise = await Reminders.promise() }
        .onChange(of: core.purchases.hasAccess) { _, active in if active { onClose() } }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } })) {
            Button(T("common.ok"), role: .cancel) {}
        } message: { Text(notice?.message ?? "") }
    }

    /// Wird es eng, rücken zuerst die Abstände zusammen, dann wird der Nutzen etwas kleiner und erst danach das Bild. Reicht auch das nicht (kleines iPhone), stehen
    /// beide Preise und die Bedingungen mit Dauer, Verlängerung und Kündigung fest über dem Knopf; nur Bild und Nutzen rollen.
    @ViewBuilder
    private var page: some View {
        if isLarge {
            pinned {
                // Größte Schrift: Titel und beide Preise im ersten Ausschnitt. Danach Bedingungen, der Vergleich klein als Bild
                // und was Premium ist. Unten bleibt nur der Knopf fest, mit Betrag, Zeitraum und Verlängerung.
                VStack(alignment: .leading, spacing: 14) {
                    title
                    plans; terms
                    picture(1.1)
                    benefits()
                    linkRows.id("end")
                }
                .padding(.top, 12)
                .padding(.bottom, 24)
            } foot: { footer }
        } else if isBold {
            ViewThatFits(in: .vertical) {
                bold(180, hasNote: true)
                bold(150, hasNote: true)
                bold(150)
                bold(124)
                bold(124, digits: 38, isTight: true)
                bold(100, digits: 36, isTight: true)
                bold(84, digits: 34, isTight: true, showsName: false)
                small
            }
        } else {
            ViewThatFits(in: .vertical) {
                fixed(1.9)
                fixed(1.1)
                fixed(1.1, isTight: true)
                fixed(1.1, digits: 43, isTight: true)
                fixed(1.1, digits: 40, isTight: true)
                fixed(1.1, digits: 36, isTight: true)
                fixed(1.1, digits: 32, isTight: true)
                small
            }
        }
    }

    /// Alles steht ohne Rollen da: Bild, Nutzen, Preise, Bedingungen. Was an Höhe frei bleibt, wird Luft über „Premium“ und über den Preisen,
    /// erst danach über dem Knopf. `isTight`: auch der Nutzen etwas kleiner.
    private func fixed(_ unit: CGFloat, digits: CGFloat = 46, isTight: Bool = false) -> some View {
        let isWide = unit > 1.4
        return VStack(alignment: .leading, spacing: 0) {
            picture(unit, digits: digits)
            air(isWide ? 28 : 16, upTo: 40)
            benefits(isTight: isTight)
            air(isWide ? 20 : 12, upTo: 30)
            plans
            terms.padding(.top, 8)
            Spacer(minLength: isWide ? 16 : 6).layoutPriority(-1)
            footer.padding(.horizontal, -Praxis.gutter)
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.top, isWide ? 12 : 2)
    }

    /// Neue Gestaltung, alles ohne Rollen: Bild, Nutzen, beide Preise, Bedingungen direkt darunter, Knopf. `hasNote`: Wo Platz ist, steht auch
    /// hier, dass die App nicht misst. Freier Platz verteilt sich zwischen Bild, Nutzen, Preisen und unter dem Knopf; über ihm bleiben 16 Punkte.
    private func bold(_ height: CGFloat, digits: CGFloat = 40, isTight: Bool = false, hasNote: Bool = false,
                      showsName: Bool = true) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Inhalte behalten ihre Höhe, nur die Abstände geben nach. Sonst nehmen die Abstände dem Bild den Platz weg, und die Seite
            // ragt unter die Uhr.
            picture(1.1, digits: digits, bars: height).fixedSize(horizontal: false, vertical: true)
            air(isTight ? 6 : 14, upTo: 44)
            benefits(isTight: isTight, showsName: showsName).fixedSize(horizontal: false, vertical: true)
            air(isTight ? 6 : 14, upTo: 36)
            plans.fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 4) {
                terms
                if hasNote { NotADoctorLine() }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, isTight ? 4 : 8)
            // Mit dem Rand des Fußes darunter sind es 16 Punkte.
            Spacer(minLength: isTight ? 4 : 12).layoutPriority(-1)
            footer.fixedSize(horizontal: false, vertical: true).padding(.horizontal, -Praxis.gutter)
            air(isTight ? 0 : 8, upTo: 24)
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.top, 2)
    }

    /// Abstand, der mitwächst, solange Platz ist.
    private func air(_ least: CGFloat, upTo most: CGFloat) -> some View {
        Color.clear.frame(minHeight: least, idealHeight: least, maxHeight: most).accessibilityHidden(true)
    }

    /// Kleines iPhone: Oben rollen Bild und Nutzen, darunter stehen beide Preise und die Bedingungen fest. Im ersten Ausschnitt steht nur,
    /// was ganz hineinpasst; keine Zeile wird an der Kante angeschnitten.
    private var small: some View {
        VStack(spacing: 0) {
            ViewThatFits(in: .vertical) {
                peek(4)
                peek(3)
                peek(2)
                peek(1)
                peek(0)
            }
            VStack(spacing: 4) {
                VStack(alignment: .leading, spacing: 6) {
                    plans
                    terms.frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, Praxis.gutter)
                footer
            }
            .modifier(FootEdge())
        }
    }

    /// Bild und die ersten `count` Zeilen vom Nutzen füllen den Ausschnitt, der Rest steht darunter.
    private func peek(_ count: Int) -> some View {
        firstPart(count).hidden()
            .accessibilityHidden(true)
            .padding(.horizontal, Praxis.gutter)
            .frame(maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .top)
            .overlay {
                GeometryReader { geo in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            firstPart(count).frame(maxWidth: .infinity, minHeight: geo.size.height, alignment: .topLeading)
                            if count < Self.benefitCount {
                                VStack(alignment: .leading, spacing: 4) {
                                    if count == 0 { premiumName }
                                    ForEach(count..<Self.benefitCount, id: \.self) { benefit($0, size: 15) }
                                }
                                .padding(.bottom, 16)
                            }
                            Color.clear.frame(height: 1).id("end")
                        }
                        .padding(.horizontal, Praxis.gutter)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                    .scrollIndicatorsFlash(onAppear: true)
                }
            }
    }

    private func firstPart(_ count: Int) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            picture(1.1, digits: 28)
            if count > 0 {
                premiumName.padding(.top, 12)
                ForEach(0..<count, id: \.self) { benefit($0, size: 15) }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 2)
        .padding(.bottom, 4)
    }

    /// Der Inhalt rollt, der Fuß bleibt fest, mit klarer Oberkante.
    private func pinned<Content: View, Foot: View>(@ViewBuilder _ content: () -> Content, @ViewBuilder foot: () -> Foot) -> some View {
        ScrollView { content().padding(.horizontal, Praxis.gutter) }
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom, spacing: 0) { foot().modifier(FootEdge()) }
    }

    /// Titel neben dem Kreuz, damit darunter Platz für Preise und Bedingungen bleibt. Größte Schrift: Der Titel rollt mit.
    private var head: some View {
        HStack(alignment: .top, spacing: 12) {
            if !isLarge { title.padding(.top, 4) }
            Spacer(minLength: 0)
            CloseButton(action: onClose).accessibilityIdentifier("offer.close")
        }
        .frame(minHeight: 44)
        .padding(.top, 6)
        .padding(.bottom, 8)
        .padding(.horizontal, Praxis.gutter)
        // Größte Schrift: Der Text rollt unter dem Kopf durch, eine klare Kante trennt beide.
        .overlay(alignment: .bottom) { if isLarge { Rectangle().fill(Praxis.line).frame(height: 1) } }
    }

    private var title: some View {
        // Größte Schrift: Das feste Leerzeichen („90 Tagen“) kostete dort eine Zeile.
        Text(isLarge ? headline.replacingOccurrences(of: "\u{00A0}", with: " ") : Self.bound(headline))
            .font(Praxis.title(isLarge ? 24 : 30)).kerning(-0.5).foregroundStyle(Praxis.ink)
            // Zwei Zeilen: Auf schmalen iPhones wird die Schrift etwas kleiner, statt ein Wort allein in eine dritte zu setzen.
            .lineLimit(isLarge ? nil : 2).minimumScaleFactor(isLarge ? 1 : 0.7)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    /// Die letzten zwei Wörter bleiben zusammen, damit das letzte nie allein steht.
    static func bound(_ text: String) -> String {
        guard let space = text.range(of: " ", options: .backwards) else { return text }
        return text.replacingCharacters(in: space, with: "\u{00A0}")
    }

    private var headline: String { T("paywall.headline", period.days ?? 90) }

    // MARK: Das Bild

    /// Erfundene Werte mit einem üblichen Ziel. „Beispiel“ steht über beiden Seiten.
    static let example = PeriodComparison(current: Average(systolic: 131, diastolic: 82), previous: Average(systolic: 141, diastolic: 88),
                                          target: TargetRange(systolicBelow: 135, diastolicBelow: 85))

    /// Der eigene Vergleich, morgens, sonst abends. `nil`, solange einer der beiden Zeiträume leer ist.
    static func own(_ readings: [ReadingValue], target: TargetRange?, period: Period = .quarter, now: Date = AppClock.now,
                    calendar: Calendar = TextLanguage.calendar) -> (part: Daypart, result: PeriodComparison)? {
        for part in [Daypart.morning, .evening] {
            if let result = Insights.comparison(readings, days: period.days, daypart: part, target: target, now: now, calendar: calendar) {
                return (part, result)
            }
        }
        return nil
    }

    /// `bars`: Höhe der zwei Reihen in der neuen Gestaltung.
    private func picture(_ unit: CGFloat, digits: CGFloat = 46, bars: CGFloat = 96) -> some View {
        let values = everyone.alive.filter { $0.person == people.activeID }.map(\.value)
        let own = Self.own(values, target: people.active.homeTarget, period: period)
        let shown = own?.result ?? Self.example
        let part = own?.part ?? .morning
        let name = own == nil ? T("paywall.example") : T(part == .morning ? "paywall.own.morning" : "paywall.own.evening")
        // Der Name des Bilds steht über beiden Seiten: Auch die rechte ist ein Beispiel.
        let isTight = !isLarge && unit < 1.4
        return VStack(alignment: .leading, spacing: isTight ? 6 : 8) {
            if isBold {
                BoldCompare(comparison: shown, series: own == nil ? BoldBars.example : BoldBars.series(values, part: part, days: period.days ?? 90),
                            part: part, beforeTitle: period.beforeTitle, nowTitle: period.nowTitle, caption: name, height: bars,
                            digits: digits, days: period.days ?? 90, isCompact: isLarge)
            } else {
                Text(name).font(Praxis.text(15, relativeTo: .footnote, max: isLarge ? 20 : .infinity)).foregroundStyle(Praxis.mute)
                    .fixedSize(horizontal: false, vertical: true)
                CompareFigure(comparison: shown, part: part, beforeTitle: period.beforeTitle, nowTitle: period.nowTitle, unit: unit, digits: digits, isCompact: isLarge, headGap: isTight ? 6 : 12)
            }
        }
    }

    private func benefits(isTight: Bool = false, showsName: Bool = true) -> some View {
        let size: CGFloat = isLarge || isTight ? 15 : 17
        return VStack(alignment: .leading, spacing: isLarge ? 16 : (isTight ? 2 : (isBold ? 6 : 4))) {
            if showsName { premiumName }
            ForEach(0..<Self.benefitCount, id: \.self) { benefit($0, size: size) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var premiumName: some View {
        Text(T("premium.name")).font(Praxis.text(15, .semibold, relativeTo: .subheadline)).foregroundStyle(Praxis.mute)
    }

    private static let benefitKeys = ["paywall.b.compare", "paywall.b.long", "paywall.b.people"]
    /// Die drei Vorteile und der Satz, was gratis bleibt.
    private static let benefitCount = benefitKeys.count + 1

    @ViewBuilder
    private func benefit(_ index: Int, size: CGFloat) -> some View {
        if index < Self.benefitKeys.count {
            Text(T(Self.benefitKeys[index])).font(Praxis.text(size, isBold ? .medium : .regular, relativeTo: .subheadline)).foregroundStyle(Praxis.ink)
        } else {
            Text(T("paywall.free")).font(Praxis.text(15, relativeTo: .subheadline)).foregroundStyle(Praxis.mute)
                .padding(.top, isLarge ? 0 : 4)
        }
    }

    // MARK: Preise

    @ViewBuilder
    private var plans: some View {
        if offers.isEmpty {
            if core.purchases.loadFailed {
                VStack(alignment: .leading, spacing: 4) {
                    Text(coreText("paywall.unavailable")).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("paywall.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(QuietButtonStyle())
                }
            } else {
                ProgressView().frame(maxWidth: .infinity, minHeight: 120)
            }
        } else {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(offers) { plan($0) }
                Rectangle().fill(Praxis.line).frame(height: 1)
            }
        }
    }

    /// Eine Preiszeile. Die gewählte hat einen gefüllten Auswahlkreis und steht kräftig, wie bei der Frage nach dem Ziel.
    private func plan(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(spacing: 15) {
                RadioMark(isOn: isOn)
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .center, spacing: 0) { planName(offer, isOn, showsMonth: true); Spacer(minLength: 12); planPrice(offer) }
                    VStack(alignment: .leading, spacing: 1) {
                        planName(offer, isOn, showsMonth: false)
                        planPrice(offer)
                        planMonth(offer)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 5)
            .frame(minHeight: 48)
            .overlay(alignment: .top) { Rectangle().fill(Praxis.line).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func planName(_ offer: Offer, _ isOn: Bool, showsMonth: Bool) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(offer.title).font(Praxis.text(17, isOn ? .semibold : .regular, max: isLarge ? 26 : 32)).foregroundStyle(Praxis.ink)
            if showsMonth { planMonth(offer) }
        }
        .lineLimit(1)
    }

    @ViewBuilder
    private func planMonth(_ offer: Offer) -> some View {
        if let perMonth = offer.perMonth {
            Text(T("paywall.permonth", perMonth)).font(Praxis.text(15, relativeTo: .subheadline, max: isLarge ? 21 : 26)).foregroundStyle(Praxis.mute)
                .lineLimit(1).minimumScaleFactor(0.8)
        } else if isBold, offer.trialDays == 0, offers.contains(where: { $0.trialDays > 0 }) {
            // Der andere Preis hat eine Probezeit, dieser nicht: Das steht direkt an ihm.
            Text(T("paywall.notrial")).font(Praxis.text(15, relativeTo: .subheadline, max: isLarge ? 21 : 26)).foregroundStyle(Praxis.mute)
                .lineLimit(1).minimumScaleFactor(0.8)
        }
    }

    /// „39,99 € pro Jahr“: der Betrag, den Apple abbucht, immer am größten.
    private func planPrice(_ offer: Offer) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(offer.price).font(Praxis.text(isBold ? 24 : 27, isBold && offer.id == selected?.id ? .semibold : .regular, relativeTo: .title2, max: isLarge ? 34 : 38)).kerning(-0.5).foregroundStyle(Praxis.ink)
            Text(T("paywall.per", offer.period)).font(Praxis.text(15, relativeTo: .subheadline, max: 26)).foregroundStyle(Praxis.mute)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }

    // MARK: Kaufen

    private var footer: some View {
        // Die Verweise haben ihre Luft schon in der Tippfläche.
        VStack(spacing: 2) {
            if let selected {
                Button { buy(selected) } label: {
                    if isBuying {
                        ProgressView().tint(Praxis.onAction)
                    } else {
                        Text(selected.trialDays > 0 ? coreText("paywall.cta.trial", selected.trialDays) : coreText("paywall.cta.start"))
                    }
                }
                .buttonStyle(ActionButtonStyle())
                .disabled(isBuying)
                .accessibilityIdentifier("offer.buy")
                // Große Schrift: Die Bedingungen rollen mit, Betrag, Zeitraum und Verlängerung bleiben am Knopf.
                if isLarge {
                    Text(Self.renewal(selected))
                        .font(Praxis.text(15, relativeTo: .footnote, max: 24))
                        .foregroundStyle(Praxis.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 6)
                        .accessibilityIdentifier("offer.renewal")
                }
            }
            if !isLarge { links }
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.top, isLarge ? 10 : 4)
        .padding(.bottom, isLarge ? 12 : 0)
    }

    @ViewBuilder
    private var terms: some View {
        if let selected {
            // Beispielpreise (nur Bildschirmfotos) sind hier so benannt.
            // Größte Schrift, begrenzt: Der Preis nach der Probezeit steht noch über dem Knopf, statt an ihm abgeschnitten zu sein.
            Text(Self.terms(selected, promise: promise) + (isSample ? " " + coreText("paywall.fine.sample") : ""))
                .font(Praxis.text(15, relativeTo: .footnote, max: 28))
                .foregroundStyle(isLarge ? Praxis.ink : Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// „danach 39,99 € pro Jahr, verlängert sich“; ohne Probezeit ohne „danach“.
    static func renewal(_ offer: Offer) -> String {
        T("paywall.renewsLine", coreText(offer.trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price", offer.price, offer.period))
    }

    /// Probezeit, erster Abbuchungstag, Preis, Verlängerung und Kündigung in zwei Zeilen. Die Erinnerung steht nur da, wenn sie sicher kommt.
    static func terms(_ offer: Offer, promise: Reminders.Promise, today: Date = AppClock.now) -> String {
        guard offer.trialDays > 0 else { return coreText("paywall.fine.plain", offer.price, offer.period) }
        let charge = Calendar.current.date(byAdding: .day, value: offer.trialDays, to: today) ?? today
        let text = coreText("paywall.fine.trialDate", offer.trialDays, charge.dayMonthLong, offer.price, offer.period)
        guard offer.trialDays > 1 else { return text }
        guard case .sure = promise else { return text }
        return text + " " + coreText("paywall.trialNote", Reminders.trialReminderDay(trialDays: offer.trialDays))
    }

    private struct LinkItem: Identifiable {
        let id: String
        let title: String
        let action: () -> Void
    }

    private var linkItems: [LinkItem] {
        [LinkItem(id: "restore", title: T("paywall.restore"), action: restore),
         LinkItem(id: "terms", title: T("paywall.terms")) { openURL(core.config.legal.terms) },
         LinkItem(id: "privacy", title: T("paywall.privacy")) { openURL(core.config.legal.privacy) }]
    }

    private var links: some View {
        HStack(spacing: 0) {
            ForEach(linkItems) { item in
                if item.id != "restore" { Spacer(minLength: 8) }
                Button(action: item.action) {
                    Text(item.title).font(Praxis.text(15, relativeTo: .footnote, max: 20)).foregroundStyle(Praxis.ink)
                        .lineLimit(1).minimumScaleFactor(0.8)
                        .frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(item.id == "restore" && isRestoring)
                .accessibilityIdentifier("offer.\(item.id)")
            }
        }
    }

    /// Größte Schrift: jeder Verweis eine eigene Zeile.
    private var linkRows: some View {
        VStack(spacing: 0) {
            ForEach(linkItems) { item in
                Button(action: item.action) {
                    HStack(spacing: 12) {
                        Text(item.title).font(Praxis.text(17, max: 34)).foregroundStyle(Praxis.ink)
                            .lineLimit(1).minimumScaleFactor(0.7)
                        Spacer(minLength: 0)
                        Chevron()
                    }
                    .frame(minHeight: 56)
                    .overlay(alignment: .top) { Rectangle().fill(Praxis.line).frame(height: 1) }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(item.id == "restore" && isRestoring)
                .accessibilityIdentifier("offer.\(item.id)")
            }
        }
    }

    private func buy(_ offer: Offer) {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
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

    private func restore() {
        isRestoring = true
        Task {
            defer { isRestoring = false }
            switch await core.purchases.restorePurchases() {
            case .restored: Haptics.success()
            case .cancelled: break
            case .notFound: notice = Notice(title: T("me.restore.none"), message: "")
            case .unreachable: notice = Notice(title: T("me.restore.unreachable"), message: "")
            }
        }
    }
}
