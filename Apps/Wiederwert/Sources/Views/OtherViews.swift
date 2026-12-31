import SwiftUI
import SwiftData
import PhotoCore

/// Einnahmen: verdient, Sparziel, Kennzahlen, Abzeichen.
struct EarningsView: View {
    private func weekStat(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value).font(.system(.body, weight: .semibold)).monospacedDigit()
            Text(label).font(.footnote).foregroundStyle(Color.quietText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(BadgeStore.self) private var badges
    /// WW-0192: Abfrage hängt am Zähler `reloadToken` (nach „Sicherung einlesen“ neu gestellt, siehe `StackReload`).
    @Query private var items: [ClosetItem]
    @AppStorage(Achievements.goalKey) private var goalStored: Double = 0
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    let onScan: () -> Void

    init(onScan: @escaping () -> Void, reloadToken: Int = 0) {
        self.onScan = onScan
        _items = Query(StackReload.descriptor(token: reloadToken, newestFirst: false))
    }

    /// WW-0032 (nahe Fassung): Kennzahlen einmal gerechnet und gemerkt, bis sich ein Teil ändert.
    @State private var digestCache = EarningsDigestCache()
    /// DA-Z2-0011 (nahe Fassung): gewählter Zeitraum der Einnahmen-Karte.
    @State private var period: EarningsPeriod = .month
    /// Offene Unterseiten; WW-0263 (N1): „Verkauf eintragen“ führt zu den Sachen, die online sind (`.sellable`).
    @State private var steps = ItemSteps()
    private var summary: Selling.Summary { NewSurface.isOn ? digestCache.current.summary : Selling.summary(of: items) }
    /// WW-0256 (Ehrlichkeit, ab Werk): Ein Ziel gibt es nur, wenn der Nutzer eines gespeichert hat. Vorher nahm die Seite
    /// 100 € an („Noch 100 € bis zu deinem Ziel“), auch nach „kein Ziel“ im Fragebogen.
    private var hasGoal: Bool { goalStored > 0 }
    private var goal: Double { goalStored }
    /// WW-0268 (Vorschau, nur Test-Fassungen): wie jetzt (`nil`), kein Ring oder Monatsvergleich statt Ring.
    private var ringChoice: EarningsRing? { EarningsRing.current() }
    /// Ring und Ziel-Satz: ab Werk genau mit gespeichertem Ziel (`hasGoal`, WW-0256).
    private var showsRing: Bool { EarningsRing.showsRing(hasGoal: hasGoal, choice: ringChoice) }
    /// Zeile unter der Zahl: wie viel noch bis zum Ziel (neue Oberfläche: diesen Monat).
    /// WW-0261 (Q3): mit `PreviewFlag.earnings` dieselbe Rundung und Währung wie der Rest der Seite; ohne wie bisher.
    private var goalLine: String {
        let earned = ringEarned
        let currency: EarningsOne.Currency? = PreviewFlag.earnings.isOn ? EarningsOne.currency(of: items) : nil
        func money(_ value: Double) -> String { EarningsOne.money(value, currency: currency) }
        if NewSurface.isOn {
            return earned >= goal ? T("earn.goal.month.done", money(goal))
                : T("earn.goal.month.left", money(goal - earned), money(goal))
        }
        return earned >= goal ? T("earn.goal.done", money(goal))
            : T("earn.goal.left", money(goal - earned), money(goal))
    }

    /// WW-0268: Zeilen des Monatsvergleichs. In der neuen Oberfläche zeigt die große Zahl schon diesen Monat.
    private func monthCompareLines(currency: EarningsOne.Currency?) -> [String] {
        MonthComparison.make(items: items, now: .now)
            .lines(includeThis: !NewSurface.isOn) { EarningsOne.money($0, currency: currency) }
    }

    /// DA-Z2-0017: In der neuen Oberfläche zählt für Ring und Ziel nur der laufende Kalendermonat.
    private var ringEarned: Double {
        guard NewSurface.isOn else { return summary.earned }
        return MonthEarnings.earned(items: items, now: .now)
    }

    /// WW-0245: Vorschau-Schalter wirken sofort.
    private let previewWatch = PreviewWatch()

    var body: some View {
        let _ = previewWatch.signature
        let _ = NewSurface.isOn ? digestCache.refresh(items) : nil
        NavigationStack(path: $steps.path) {
            Group {
                if usesShowcase {
                    ShowcaseEarnings(items: items, months: digestCache.current.months, accuracy: digestCache.current.accuracy,
                                     goal: goal, onScan: onScan)
                        .backHome(T("tab.earnings"))
                } else {
                    fullPage
                }
            }
            .itemSteps()
        }
        .environment(steps)
    }

    /// „Schaufenster“ ab Werk; die Vorschau „Einnahmen neu“ und ihre Wahl zum Ring zeigen weiter die ausführliche Seite.
    private var usesShowcase: Bool { NewSurface.isOn && !PreviewFlag.earnings.isOn && ringChoice == nil }

    private var fullPage: some View {
            ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: PlanSurface.sectionSpacing(on: NewSurface.isOn)) {
                    // WW-0261 bis WW-0264 (Bündel O „Einnahmen: eine Zahl, ein Weg“, nur Vorschau „Einnahmen neu“): eine Quelle je
                    // Zahl. Ohne den Schalter ist `pageCurrency` `nil` und die Seite bleibt wie bisher.
                    let earningsOn = PreviewFlag.earnings.isOn
                    let pageCurrency: EarningsOne.Currency? = earningsOn ? EarningsOne.currency(of: items) : nil
                    let ledger: EarningsLedger? = earningsOn && summary.soldCount > 0 ? EarningsLedger.make(items) : nil
                    // WW-0262 (O-2): Ohne gespeichertes Ziel gibt es keinen Ring; die Rechnung steht oben an seiner Stelle,
                    // statt einer zweiten Summe („diesen Monat“ steht in der Karte „Einnahmen im Zeitraum“).
                    // WW-0268: ab Werk genau „ohne Ziel“ (`!hasGoal`); der Monatsvergleich behält die Karte.
                    let ledgerOnTop = earningsOn && EarningsRing.ledgerOnTop(showsRing: showsRing, choice: ringChoice) && ledger != nil
                    if ledgerOnTop, let ledger, let pageCurrency {
                        EarningsLedgerCard(ledger: ledger, currency: pageCurrency.code)
                    }
                    if !ledgerOnTop {
                    PlanCard(padding: 16) {
                        LargeTypeRow(spacing: 16) {  // WW-0154: bei größter Schrift Ring über der Zahl
                            if showsRing {
                                ZStack {
                                    ProgressRing(progress: ringEarned / goal, lineWidth: 12)
                                    Text((min(ringEarned / goal, 1)).formatted(.percent.precision(.fractionLength(0))))
                                        .font(theme.font(.body, weight: .semibold)).monospacedDigit()
                                        .lineLimit(1).minimumScaleFactor(0.5)
                                }
                                .frame(width: 92, height: 92)
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text(NewSurface.isOn ? T("earn.earned.month") : T("earn.earned")).font(theme.font(.body, weight: .semibold)).foregroundStyle(Color.quietText)
                                HStack(alignment: .firstTextBaseline, spacing: 4) {
                                    if let pageCurrency {
                                        // WW-0261 (Q3/Q5, A2): Betrag samt Währung aus derselben Quelle wie die Rechnung, mit Cent;
                                        // kein festes „€“ daneben (VoiceOver las es einzeln vor).
                                        Text(EarningsOne.money(ringEarned, currency: pageCurrency))
                                            .textRole(.figure)
                                            .monospacedDigit()
                                            .fixedSize(horizontal: false, vertical: true)
                                    } else {
                                    // Bewegungsregel B-4: Die Zahl steht sofort, nur der Ring läuft zu seinem Wert.
                                    Text(ringEarned.formatted(.number.precision(.fractionLength(0))))
                                        .textRole(.figure)
                                        .monospacedDigit()
                                    Text("€").font(theme.font(.body)).foregroundStyle(Color.quietText)
                                    }
                                }
                                // Der Ring trägt das Violett; die Zahl selbst bleibt ruhig (Leitfaden Stufe B).
                                .foregroundStyle(.primary)
                                if showsRing {
                                    Text(goalLine)
                                        .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                // WW-0268: Monatsvergleich an Stelle des Rings (kurze Zeilen, aus denselben Verkäufen).
                                if ringChoice == .monthCompare {
                                    ForEach(monthCompareLines(currency: pageCurrency), id: \.self) { line in
                                        Text(line)
                                            .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                }
                            }
                        }
                        // WW-0154: eine Ansage statt Bruchstücke („45 %“, „€“ …).
                        .accessibilityElement(children: .combine)
                    }
                    }
                    // WW-0261 (Q5): Verkäufe in mehreren Währungen werden nicht still umgerechnet; das sagt die Seite.
                    if let pageCurrency, pageCurrency.isMixed {
                        Text(T("earn3.mixedCurrency", pageCurrency.codes.joined(separator: ", ")))
                            .textRole(.note).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    // DA-Z2-0011 (nahe Fassung): Zeitraum-Wahl mit Gewinn, erst wenn es einen Verkauf gibt (keine Karte mit „0 €“).
                    if NewSurface.isOn, summary.soldCount > 0 {
                        EarningsPeriodCard(period: $period, result: Selling.periodEarnings(items, period: period),
                                           currency: pageCurrency?.code ?? "EUR")
                    }
                    // WW-0212: „Einnahmen neu“ (nur Vorschau), unter dem Ring.
                    if PreviewFlag.earnings.isOn, summary.soldCount > 0, !ledgerOnTop, let ledger, let pageCurrency {
                        EarningsLedgerCard(ledger: ledger, currency: pageCurrency.code)
                    }
                    // WW-0264 (O-4, Soll D): „Deine Verkäufe in Zahlen“, nur aus vorhandenen eigenen Angaben.
                    if ledger != nil, let pageCurrency {
                        // Je Börse steht schon in „Erlös je Börse“; hier nur Monate und Tage (keine doppelten Summen).
                        EarningsNumbersCard(months: EarningsOne.soldMonths(NewSurface.isOn ? digestCache.current.months : Selling.monthly(items)),
                                            gap: EarningsOne.entryGap(of: items), currency: pageCurrency)
                    }
                    let week = NewSurface.isOn ? digestCache.current.week : Selling.week(items)
                    PlanCard(padding: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(T("week.title")).font(theme.font(.body, weight: .semibold))
                            let stats = Group {
                                weekStat("\(week.added)", T("week.added"))
                                weekStat("\(week.listed)", T("week.listed"))
                                weekStat("\(week.sold)", T("week.sold"))
                                weekStat(EarningsOne.money(week.earned, currency: pageCurrency), T("week.earned"))
                            }
                            // Nahe Fassung, größte Schrift: untereinander, damit nichts abgeschnitten wird.
                            if PlanSurface.stacksFigures(on: NewSurface.isOn, size: dynamicTypeSize) {
                                VStack(alignment: .leading, spacing: 8) { stats }
                            } else {
                                HStack(spacing: 0) { stats }
                            }
                        }
                    }
                    // Statt Abzeichen: letzte Verkäufe mit Schätzung und erzieltem Preis (hilft beim nächsten Preis).
                    let recent = NewSurface.isOn ? ArraySlice(digestCache.current.recent)
                        : items.filter { $0.soldPrice > 0 }.sorted { ($0.soldAt ?? .distantPast) > ($1.soldAt ?? .distantPast) }.prefix(5)
                    if !recent.isEmpty {
                        SectionHeader(T("recent.title"))
                        PlanCard(padding: 12) {
                            VStack(spacing: 8) {
                                ForEach(Array(recent)) { item in
                                    HStack(spacing: 12) {
                                        ItemThumb(data: item.photo, size: 40)
                                        VStack(alignment: .leading, spacing: 4) {
                                            // Titel darf zweizeilig sein, nichts endet auf „…“ (Design-Prüfung Punkt 8, Astra 4).
                                            Text(Selling.safeTitle(of: item)).font(theme.font(.body)).lineLimit(2)
                                                .fixedSize(horizontal: false, vertical: true)
                                            // Der echte Erlös zuerst und stärker, die alte Orientierung klein darunter (Astra 4).
                                            Text(T("recent.sold", EarningsOne.money(item.soldPrice, currency: pageCurrency)))
                                                .font(theme.font(.body, weight: .semibold)).monospacedDigit()
                                                .fixedSize(horizontal: false, vertical: true)
                                            if showPrice, let analysis = item.analysis {
                                                Text(T("recent.orientation", Money.range(analysis.price)))
                                                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                                                    .fixedSize(horizontal: false, vertical: true)
                                            }
                                        }
                                        Spacer(minLength: 0)
                                        if let date = item.soldAt {
                                            Text(date.local(.dateTime.day().month(.abbreviated)))
                                                .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                                        }
                                    }
                                }
                            }
                        }
                    }
                    // WW-0019 (nahe Fassung): noch keine Verkäufe, ruhiger Hinweis mit dem ersten Schritt.
                    if NewSurface.isOn, items.isEmpty {
                        QuietNoticeCard(notice: .noEarnings(), announces: false, onAction: { _ in onScan() })
                    } else if NewSurface.isOn, summary.soldCount == 0 {
                        // WW-0165: Teile da, aber noch kein Verkauf: sagen, wie hier Zahlen entstehen.
                        Text(T("earn.noSalesYet")).textRole(.note).foregroundStyle(Color.quietText)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    // WW-0263 (N1, nur Vorschau): Ist etwas online, führt ein Knopf zur Liste dieser Sachen (auch nach dem
                    // ersten Verkauf).
                    if earningsOn, !EarningsOne.sellable(items).isEmpty {
                        Button { steps.open(.sellable(newestFirst: false)) } label: {
                            Label(T("earn3.sell"), systemImage: "checkmark.seal")
                        }
                        .planSecondaryButton()
                    }
                    // Ehrlicher Abgleich: grobe Orientierung gegen die eigenen, eingetragenen Erlöse (nur mit Preis-Orientierung an).
                    if showPrice, let accuracy = NewSurface.isOn ? digestCache.current.accuracy : Selling.orientationAccuracy(items) {
                        AccuracyCard(accuracy: accuracy).id("accuracy")
                    }
                    // Erlös über die Zeit, erst ab zwei echten Verkäufen.
                    let curve = NewSurface.isOn ? digestCache.current.curve : Selling.cumulativeEarnings(items)
                    if curve.count >= 2 {
                        EarningsCurveCard(points: curve)
                    }
                    let months = NewSurface.isOn ? digestCache.current.months : Selling.monthly(items)
                    // Eine einzelne Säule sagt nichts: erst ab zwei Monaten mit Verkäufen zeigen (Design-Prüfung Punkt 18).
                    if months.filter({ $0.sold > 0 }).count >= 2 {
                        let top = max(months.map(\.earned).max() ?? 1, 1)
                        PlanCard(padding: 16) {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(T("months.title")).font(theme.font(.body, weight: .semibold))
                                    .sectionHeader()
                                // WW-0103: Bei größter Schrift als Liste „Monat – Betrag“; Säulen und Beträge würden sich überlappen.
                                if LargeType.stacks(dynamicTypeSize) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        ForEach(months) { month in
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(month.month.local(.dateTime.month(.wide)))
                                                    .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                                                Text(month.earned > 0 ? EarningsOne.money(month.earned, currency: pageCurrency) : T("months.none"))
                                                    .font(theme.font(.body)).monospacedDigit()
                                                    .fixedSize(horizontal: false, vertical: true)
                                            }
                                            .accessibilityElement(children: .combine)
                                        }
                                    }
                                } else {
                                HStack(alignment: .bottom, spacing: 8) {
                                    ForEach(months) { month in
                                        VStack(spacing: 8) {
                                            Text(month.earned > 0 ? EarningsOne.money(month.earned, currency: pageCurrency) : " ")
                                                .font(theme.font(.footnote)).monospacedDigit().foregroundStyle(Color.quietText)
                                                .lineLimit(1).minimumScaleFactor(0.7)
                                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                                .fill(month.earned > 0 ? theme.accent : Color.secondary.opacity(0.15))
                                                .frame(height: max(6, 90 * month.earned / top))
                                            Text(month.month.local(.dateTime.month(.abbreviated)))
                                                .font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                                        }
                                        .frame(maxWidth: .infinity)
                                        // Leitfaden 20: Ein Monat ohne Verkauf ist eine Lücke mit Monatsnamen, auch für VoiceOver.
                                        .accessibilityElement(children: .ignore)
                                        .accessibilityLabel(month.month.local(.dateTime.month(.wide)))
                                        .accessibilityValue(month.earned > 0 ? EarningsOne.money(month.earned, currency: pageCurrency) : T("months.none"))
                                    }
                                }
                                .frame(height: 130, alignment: .bottom)
                                }
                            }
                        }
                        .id("months")
                        .accessibilityElement(children: .combine)
                    }
                    // Leitfaden 12: Ohne Verkauf gibt es nichts zu zählen; keine Kacheln mit „0 €“.
                    if summary.soldCount > 0 {
                    let tiles = Group {
                        StatTile(value: "\(summary.soldCount)", label: T("earn.sold"), systemImage: "checkmark.circle.fill")
                        if let pageCurrency {
                            // WW-0261 (Q1, Q4): derselbe Schnitt wie in der Rechnung (nur Verkäufe mit Betrag); Inseratspreise
                            // mit Stückzahl wie auf der Startseite. Ohne Verkauf mit Betrag keine Kachel „Ø“.
                            if let average = ledger?.averagePerItem {
                                StatTile(value: EarningsOne.money(average, currency: pageCurrency), label: T("earn.average"), systemImage: "divide.circle.fill")
                            }
                            StatTile(value: EarningsOne.money(EarningsOne.listingValue(of: items), currency: pageCurrency), label: T("earn.open"), systemImage: "hanger")
                        } else {
                        StatTile(value: Money.format(summary.averageSale), label: T("earn.average"), systemImage: "divide.circle.fill")
                        StatTile(value: (NewSurface.isOn ? digestCache.current.openSumText : Selling.sumText(items.filter { !$0.stage.isSold }.compactMap { Selling.stackPrice(of: $0) })) ?? Money.format(0), label: T("earn.open"), systemImage: "hanger")
                        }
                    }
                    if PlanSurface.stacksFigures(on: NewSurface.isOn, size: dynamicTypeSize) {
                        VStack(spacing: 8) { tiles }
                    } else {
                        HStack(spacing: 8) { tiles }
                    }
                    }
                    if summary.openCount == 0 {
                        PlanCard(padding: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(T("earn.more.title")).font(theme.font(.body, weight: .semibold))
                                Text(T("earn.more.body")).font(theme.font(.body)).foregroundStyle(Color.quietText)
                                Button(action: onScan) { Label(T("scan.button"), systemImage: "tag.fill") }
                                    .planSecondaryButton()
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, PlanSurface.bottomPadding(on: NewSurface.isOn))
            }
            .pageGround()
            .navigationTitle(T("tab.earnings"))
            .backHome(T("tab.earnings"))
            // Beim Scrollen darf unter dem Titel kein Inhalt durchschimmern (Bild 16a, 4.12.).
            .toolbarBackground(.visible, for: .navigationBar)
            .solidTopEdge()
            .onAppear {
                // Nur für Belegbilder (`-shotScrollTo accuracy`): direkt zur Karte „Orientierung und Erlös“ mit der Kurve darunter.
                // `-shotScrollTo months`: zu den Monatsbalken (Leitfaden Frage 20, mit `-shotMonths YES`).
                let target = UserDefaults.standard.string(forKey: "shotScrollTo")
                if target == "accuracy" || target == "months" {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { reader.scrollTo(target ?? "accuracy", anchor: .top) }
                }
            }
            }
    }
}

/// Profil mit den gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(Achievements.goalKey) private var goalStored: Double = 0
    @AppStorage(Selling.showPriceKey) private var showPrice = true
    @AppStorage(Selling.shippingKey) private var shippingRaw = ""
    /// Erinnerung an Ladenhüter: nur auf Wunsch, Standard aus.
    @AppStorage(Selling.staleReminderKey) private var staleReminder = false
    /// Sprachauswahl in der App (SOLL.md 14.12.2026 04:40); leer = wie das iPhone.
    @AppStorage(AppLanguage.key) private var languageRaw = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    /// Feste Angaben einer Börse (Tipp auf ihren Namen).
    @State private var prefsFor: Boerse.ID?
    @State private var titleGone = false

    /// WW-0245: Vorschau-Schalter wirken sofort.
    private let previewWatch = PreviewWatch()

    var body: some View {
        let _ = previewWatch.signature
        NavigationStack {
            // WW-0248: Reihenfolge der Blöcke zur Wahl in der Vorschau; ab Werk (nil) wie bisher.
            CoreSettingsView(appSectionFirst: true, layout: ProfileOrder.current()?.layout, onDeleteAllData: deleteAll) {
                // WW-0210: Börsen oben mit ehrlichem Zustand (nur mit `NewFlow`).
                // WW-0277 (Video 10.12., E16): sonst in der neuen Oberfläche ganz oben jede Börse mit Zustand und Schalter.
                if NewSurface.isOn {
                    Text(T("tab.profile")).font(.largeTitle.weight(.semibold)).foregroundStyle(SurfaceStyle.current.primaryText.color)
                        .accessibilityAddTraits(.isHeader)
                        .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 4, trailing: 20))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .onAppear { titleGone = false }
                        .onDisappear { titleGone = true }
                }
                if NewFlow.isOn { BoersenProfileSection() } else if NewSurface.isOn { MarketStateSection() }
                // WW-0250: kurze Erklärung der fünf Schritte (nur Titel in der Zeile, Lehre Lauf 48440780300).
                if NewFlow.isOn {
                    Section {
                        NavigationLink { HowItWorksView() } label: { Text(T("howto.title")) }
                            .profileRow()
                    }
                }
                // WW-0211: Vorschau neuer Teile, nur in Test-Fassungen und nur mit der Konstante im Quelltext.
                if PreviewPage.isAvailable { PreviewPageSection() }
                // WW-0277 (Video 10.12.): „Archiv“ – was aus der Werks-Ansicht genommen wurde, einzeln zurückholen.
                if PreviewPage.isAvailable, NewSurface.isOn { ArchivePageSection() }
                // Sprachauswahl (SOLL.md 14.12.2026 04:40): wirkt sofort, die Wurzel zeichnet sich mit der neuen Sprache neu. In der neuen
                // Oberfläche steht sie als letzte Zeile unter „Verkaufen“.
                if !NewSurface.isOn {
                    Section { languagePicker } footer: { Text(T("language.footer")) }
                }
                Section {
                    // Der Schalter betrifft nur die grobe Orientierung, nie eigene Preise oder Verkäufe (Astra 4, Nr. 9).
                    Toggle(isOn: $showPrice) {
                        ProfileToggleLabel(title: T("profile.showPrice"), note: T("profile.showPrice.note"))
                    }
                    .profileRow()
                    // WW-0277 (Video 10.12., E18): in der neuen Oberfläche Unterpunkt von „Versand“ in „Börsen und Angaben“
                    // (`BoerseSetupView`); die eigene Zeile hier liegt im Archiv.
                    if !Video12Archive.hides(.profileShipping) {
                    Picker(T("profile.shipping"), selection: $shippingRaw) {
                        ForEach(ShippingChoice.allCases) { Text($0.title).tag($0.rawValue) }
                    }
                    // WW-0203 (Bedienhilfen-Prüfung, Profil): Als Menü war nur der kleine Wert („Nicht angeben“, 20 pt hoch)
                    // antippbar und wurde als abgeschnitten gemeldet. Als eigene Seite ist die ganze Zeile die Tippfläche,
                    // und der Wert bricht bei großer Schrift um.
                    .pickerStyle(.navigationLink)
                    .profileRow()
                    }
                    if NewSurface.isOn {
                        // WW-0251, D6 (23.12.2026): Börsen, Postleitzahl und Versand stehen in „Deine Börsen“ (ein Eintrag statt zwei),
                        // im neuen Ablauf in `BoersenProfileSection`, sonst in `MarketStateSection`.
                        // WW-0084: Sicherheitsrahmen für das Verbinden (Notschalter, Ausschalter, Zustimmung, Tagesgrenze).
                        // WW-0249 (A1): nur, wenn es ein Verbinden gibt; sonst versprächen die Texte ein Fenster, das fehlt.
                        if BoerseSafety.windowAvailable {
                            NavigationLink {
                                BoerseSafetyView()
                            } label: {
                                ProfileToggleLabel(title: T("safety.title"), note: T("safety.profile.note"))
                            }
                            .profileRow()
                        }
                        // WW-0094: fester Satz am Ende jedes Inserats.
                        SignatureSettingRow()
                            .profileRow()
                        // WW-0110: ganzen Stapel als Datei sichern und wieder einlesen.
                        BackupSettingRow()
                            .profileRow()
                    }
                    // WW-0193 (Inhaber, Video 9.12.): „Abend-Runde um 19 Uhr“ entfällt; eine schon geplante Erinnerung nimmt
                    // `RetiredSettings.apply()` beim Start zurück.
                    Toggle(isOn: $staleReminder) {
                        ProfileToggleLabel(title: T("profile.stale"), note: T("profile.stale.note"))
                    }
                    .profileRow()
                    .onChange(of: staleReminder) { _, on in
                        Task {
                            if on {
                                // Gilt für Inserate, die ab jetzt als online bestätigt werden.
                                if !(await Reminders.requestPermission()) { staleReminder = false }
                            } else {
                                // Ausschalten nimmt auch schon geplante Erinnerungen zurück.
                                let all = (try? context.fetch(FetchDescriptor<ClosetItem>())) ?? []
                                Reminders.cancel(all.map { Selling.staleReminderID(for: $0.id) })
                            }
                        }
                    }
                    if NewSurface.isOn { languagePicker }
                    // Nur in Testversionen: bisherige oder neue Gestaltung der Startseite.
                    if NewSurface.isOn, LookVariant.isTestBuild {
                        Picker(T("look.title"), selection: $lookRaw) {
                            ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
                        }
                        .pickerStyle(.navigationLink)
                        .profileRow()
                    }
                    // WW-0193 (Inhaber, Video 9.12.): „Sparziel“ und „Begrüßung neu starten“ entfallen im Profil. Das Neustarten der
                    // Begrüßung bleibt nur in Test-Bauten (Debug), damit Rundgänge und Bildfolgen den Fragebogen erreichen.
                    #if DEBUG
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                        .profileRow()
                    #endif
                } header: {
                    // WW-0189: Die Listen-Überschrift des Systems (Grau, kleine Schrift) meldet die Bedienhilfen-Prüfung als
                    // „Contrast nearly passed“; der eigene Zweittext hat mindestens 4,5:1 (hell und dunkel, Tests WW0112/WW0187).
                    ProfileHeader(title: T("profile.selling"))
                } footer: {
                    ProfileFooter(text: NewSurface.isOn ? T("language.footer") + "\n\n" + T("profile.independent") : T("profile.independent"))
                }
            }
            .navigationTitle(T("tab.profile"))
            .navigationDestination(item: $prefsFor) { BoersePrefsView(boerse: $0) }
            .environment(\.openMarket) { prefsFor = $0 }
            .modifier(ProfileGround())
            // Der Name steht erst in der Leiste, wenn die große Überschrift hinausgerollt ist.
            .backHome(titleGone ? T("tab.profile") : "")
            .environment(\.barGround, NewSurface.isOn ? Color(uiColor: .systemBackground) : nil)
        }
    }

    private var languagePicker: some View {
        Picker(T("language.title"), selection: $languageRaw) {
            Text(T("language.system")).tag("")
            ForEach(AppLanguage.codes, id: \.self) { code in
                Text(AppLanguage.names[code] ?? code).tag(code)
            }
        }
        .pickerStyle(.navigationLink)
        .profileRow()
    }

    private func deleteAll() {
        // Zuerst die Teile: Lassen sie sich nicht löschen, ist noch alles da und die App sagt es (`SaveBar`).
        guard context.keep(by: { store in
            try store.delete(model: ClosetItem.self)
            try store.save()
        }) else {
            context.rollback()
            return
        }
        // WW-0265 (ab Werk): alle geplanten und zugestellten Mitteilungen der App gehören zu den eigenen Daten.
        DataReset.clearNotifications()
        badges.reset()
        goalStored = 0
        // WW-0070: PLZ und Börsen-Wahl gehören zu den eigenen Daten.
        BoerseSetup.reset()
        // WW-0071: Fortschritt des Assistenten und eigener Text in der Zwischenablage gehören ebenfalls dazu.
        BoerseProgress.reset()
        // WW-0084: Zustimmungen, Schalter und Zähler fürs Verbinden.
        BoerseSafety.reset()
        // F8: Anmeldungen und Webdaten der Börsen aus dem Fenster in der App (vorher in der Rückfrage angekündigt).
        MarketWebData.clear()
        // WW-0094: fester Satz gehört zu den eigenen Daten.
        ListingSignature.reset()
        // WW-0081: eBay-Zeichen aus dem Schlüsselbund entfernen.
        EbayTokenStore().delete()
        // WW-0117: Warteschlange von „Fotos sortieren“. WW-0150: auch die offene Liste, ältere Schreibaufträge verfallen.
        PhotoStackStore.clearAll()
        // Freigestellte Bilder der Startseite.
        CutoutStore.shared.removeAll()
        HandoverClipboard.clearIfOwn()
        // G3, zuletzt: alles Übrige, was die App in den Einstellungen ablegt, auch künftige Schlüssel (`DataReset.isErased`).
        DataReset.clearStored()
    }
}

/// „Schaufenster“: Profil als schlichte Zeilen mit Haarlinie auf dem Seitengrund, auch die Zeilen des Kerns; keine Zeichen davor.
/// Alte Oberfläche unverändert.
private struct ProfileGround: ViewModifier {
    func body(content: Content) -> some View {
        if NewSurface.isOn {
            content
                .listStyle(.plain)
                .labelStyle(.titleOnly)
                .tint(SurfaceStyle.current.primaryText.color)
                .scrollContentBackground(.hidden)
                // Die Zeilen des Kerns liegen auf dem Systemgrund; hell ist er weiß wie die Seite, dunkel schwarz.
                .background(Color(uiColor: .systemBackground).ignoresSafeArea())
        } else {
            content
        }
    }
}
