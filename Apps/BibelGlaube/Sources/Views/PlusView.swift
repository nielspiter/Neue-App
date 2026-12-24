import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Ein Abo, wie es auf der Bezahlseite steht: von Apple (`product`) oder, nur für automatische Bildschirmfotos, ein Beispiel.
struct PlusOffer: Identifiable {
    let id: String
    let title: String
    /// Betrag, den Apple abbucht.
    let price: String
    /// „Jahr“, „Monat“.
    let period: String
    let trialDays: Int
    /// Nur wenn das Jahr geteilt durch zwölf wirklich unter dem Monatspreis liegt.
    var isCheaper = false
    let product: Product?
}

/// Rechenwege und Sätze der Bezahlseite, ohne Ansicht (getestet).
enum PlusText {
    static func chargeDay(trialDays: Int, now: Date = CoreClock.now, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: trialDays, to: now) ?? now
    }

    /// „29. Dezember“ bzw. „29 décembre“, immer in der Sprache der App.
    static func day(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.wide).locale(AppLang.locale))
    }

    static func charge(trialDays: Int, now: Date = CoreClock.now) -> String {
        T("plus.charge", trialDays, day(chargeDay(trialDays: trialDays, now: now)))
    }

    /// Zusage nur, wenn die Mitteilung wirklich zwei Tage vor der Abbuchung kommen kann (Apple verlangt die Kündigung
    /// spätestens 24 Stunden vorher).
    static func canRemind(trialDays: Int) -> Bool { trialDays > 2 }

    /// Zeitpunkt der Mitteilung: derselbe Tag, den auch der Kern rechnet.
    static func reminderDate(trialDays: Int, now: Date = CoreClock.now, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: Reminders.trialReminderDay(trialDays: trialDays), to: now) ?? now
    }

    /// Meldung nach „Käufe wiederherstellen“. `nil` = nichts sagen (gefunden oder vom Nutzer abgebrochen).
    static func restoreNotice(_ outcome: Purchases.RestoreOutcome) -> (title: String, message: String)? {
        switch outcome {
        case .restored, .cancelled:
            return nil
        case .notFound:
            return (title: CoreText.current("paywall.restore.none.title"), message: CoreText.current("paywall.restore.none.message"))
        case .unreachable:
            return (title: T("restore.unreachable"), message: CoreText.current("paywall.restore.unreachable"))
        }
    }
}

/// Bezahlseite „Lucevia Plus“: Regal, drei Vorteile, beide Preise, Tag der ersten Abbuchung und Knopf auf einem Blick;
/// darunter der Vergleich mit Gratis. Eigene Seite der App statt der des Kerns, weil dort Datum und Anrede der iPhone-Sprache
/// folgen und das Kopfsymbol fest ist (Wünsche an den Kern in APP.md). Gekauft wird über `Purchases` des Kerns, mit denselben
/// Regeln: Der große Preis ist der abgebuchte Betrag, Jahr ist vorausgewählt, Schließen geht immer, kein zweites Angebot.
struct PlusPage: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav: AppNav?
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var enrollments: [PlanEnrollment]
    @Query private var readChapters: [ReadChapter]
    @State private var selectedID: String?
    @State private var isBusy = false
    @State private var notice: Notice?
    @State private var promise: Reminders.Promise = .ifAllowed

    private struct Notice: Identifiable {
        let id = UUID()
        let title: String
        let message: String
    }

    private var purchases: Purchases { core.purchases }
    private var selected: PlusOffer? { offers.first { $0.id == selectedID } ?? offers.first }
    /// Bei großer Schrift bleibt unten nur der Knopf fest, der Rest scrollt mit.
    private var isLargeType: Bool { typeSize >= .xxLarge }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    BookShelf(read: ReadingLog.allRead(chapters: readChapters, enrollments: enrollments),
                              current: nav?.reader.book, height: 64)
                        .accessibilityHidden(true)
                    Text(T("paywall.headline"))
                        .font(AppFont.pageTitle)
                        .foregroundStyle(Palette.ink)
                        .titleSize()
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, 10)
                    benefits.padding(.top, 10)
                    offerRows.padding(.top, 14)
                    if let selected, selected.trialDays > 0 {
                        factRow("calendar", PlusText.charge(trialDays: selected.trialDays)).padding(.top, 10)
                    }
                    if isLargeType {
                        finePrint.padding(.top, 16)
                        links
                    }
                    comparison.padding(.top, 32).id("compare")
                }
                .padding(.horizontal, 24)
                .padding(.top, 52)
                .padding(.bottom, 24)
            }
            .task {
                // Bildschirmfoto der Vergleichsliste (`-showPlus YES -shotScrollTo compare`).
                guard UserDefaults.standard.string(forKey: "shotScrollTo") == "compare" else { return }
                try? await Task.sleep(nanoseconds: 600_000_000)
                proxy.scrollTo("compare", anchor: .top)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar }
        .statusBarCover()
        .overlay(alignment: .topTrailing) { closeButton }
        .paperBackground()
        .tint(Palette.accent)
        .task { await purchases.loadProducts() }
        .task { promise = await Reminders.promise() }
        .onChange(of: purchases.hasAccess) { _, has in if has { onClose() } }
        .alert(item: $notice) { n in
            Alert(title: Text(n.title), message: Text(n.message), dismissButton: .cancel(Text(CoreText.current("common.ok"))))
        }
    }

    private var closeButton: some View {
        Button {
            Haptics.tap()
            onClose()
        } label: {
            Image(systemName: "xmark")
                .font(.body.weight(.semibold))
                .foregroundStyle(Palette.muted)
                .frame(width: 44, height: 44)
                .background(Palette.paper.opacity(0.9), in: Circle())
        }
        // Das Kreuz bleibt auch bei größter Schrift in seinem Kreis.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .buttonStyle(.plain)
        .padding(.trailing, 12)
        .padding(.top, 4)
        .accessibilityLabel(T("common.close"))
    }

    // MARK: Vorteile

    private var benefits: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(["plus.b1", "plus.b2", "plus.b3"], id: \.self) { key in
                HStack(alignment: .center, spacing: 10) {
                    Image(systemName: "checkmark").font(.subheadline.weight(.semibold)).foregroundStyle(Palette.accent)
                        .frame(width: 20)
                        .accessibilityHidden(true)
                    Text(T(key))
                        .font(AppFont.text(15))
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(minHeight: 28)
            }
        }
    }

    // MARK: Preise

    /// Nur für Bildschirmfotos (`-showPlus YES`): Liefert Apple im Simulator keine Abos in der Landeswährung, stehen hier
    /// die geplanten Preise. In der App aus dem App Store nie.
    private var showsSamples: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPlus") else { return false }
        return purchases.products.isEmpty || purchases.products.contains { $0.priceFormatStyle.currencyCode != "EUR" }
        #else
        return false
        #endif
    }

    private var offers: [PlusOffer] {
        let year = CoreText.current("plan.yearly"), month = CoreText.current("plan.monthly")
        if showsSamples {
            let config = purchases.config
            func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(AppLang.locale)) }
            var list = [PlusOffer(id: config.yearlyID, title: year, price: money(config.sampleYearlyPrice),
                                  period: CoreText.current("period.year"), trialDays: config.trialDays,
                                  isCheaper: config.sampleYearlyPrice / 12 < config.sampleMonthlyPrice, product: nil)]
            if let id = config.monthlyID {
                list.append(PlusOffer(id: id, title: month, price: money(config.sampleMonthlyPrice),
                                      period: CoreText.current("period.month"), trialDays: 0, product: nil))
            }
            return list
        }
        var list: [PlusOffer] = []
        if let p = purchases.yearly {
            let cheaper = purchases.monthly.map { p.price > 0 && p.price / 12 < $0.price } ?? false
            list.append(PlusOffer(id: p.id, title: year, price: p.displayPrice, period: CoreText.current("period.year"),
                                  trialDays: purchases.trialDays(for: p), isCheaper: cheaper, product: p))
        }
        if let p = purchases.monthly {
            list.append(PlusOffer(id: p.id, title: month, price: p.displayPrice, period: CoreText.current("period.month"),
                                  trialDays: purchases.trialDays(for: p), product: p))
        }
        return list
    }

    @ViewBuilder
    private var offerRows: some View {
        if offers.isEmpty {
            VStack(spacing: 12) {
                if purchases.isLoading {
                    ProgressView().padding()
                } else {
                    Text(CoreText.current("paywall.unavailable"))
                        .font(.subheadline)
                        .foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.center)
                    Button(CoreText.current("common.retry")) { Task { await purchases.reloadProducts() } }.buttonStyle(.outline)
                    if purchases.canUseDeveloperUnlock {
                        Button(CoreText.current("paywall.devUnlock")) { purchases.setDeveloperUnlock(true) }.font(.footnote)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        } else {
            VStack(spacing: 10) { ForEach(offers) { offerRow($0) } }
        }
    }

    /// „7 Tage gratis testen“ oder „günstiger pro Monat“, sonst nichts.
    private func offerDetail(_ offer: PlusOffer) -> String? {
        if offer.trialDays > 0 {
            return CoreText.current("plan.trialNote").replacingOccurrences(of: "%d", with: "\(offer.trialDays)")
        }
        return offer.isCheaper ? CoreText.current("plan.cheaperPerMonth") : nil
    }

    private func offerRow(_ offer: PlusOffer) -> some View {
        let on = offer.id == selected?.id
        let detail = offerDetail(offer)
        let layout: AnyLayout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 8))
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(spacing: 12) {
                CheckCircle(done: on, size: 22)
                layout {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(offer.title).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                        if let detail {
                            Text(detail).font(.footnote).foregroundStyle(Palette.accent).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 2) {
                        Text(offer.price).font(.body.weight(.bold)).monospacedDigit().foregroundStyle(Palette.ink)
                        Text(CoreText.current("plan.per").replacingOccurrences(of: "%@", with: offer.period))
                            .font(.footnote).foregroundStyle(Palette.muted)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(on ? Palette.tint : Color.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(on ? Palette.accent : Palette.ring, lineWidth: on ? 1.5 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
    }

    private func factRow(_ symbol: String, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: symbol).font(.footnote.weight(.semibold)).foregroundStyle(Palette.accent).frame(width: 20)
                .accessibilityHidden(true)
            Text(text).font(.footnote).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Vergleich mit Gratis

    private var comparison: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(T("plus.compare")).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                Text(CoreText.current("paywall.col.free")).font(.footnote).foregroundStyle(Palette.muted)
                    .lineLimit(1).minimumScaleFactor(0.6).frame(width: 60)
                Text("Plus").font(.footnote.weight(.semibold)).foregroundStyle(Palette.accent)
                    .lineLimit(1).minimumScaleFactor(0.6).frame(width: 60)
            }
            .frame(minHeight: 44)
            .hairlineBelow()
            ForEach(core.paywall.benefits) { benefit in
                HStack {
                    Text(benefit.text).font(AppFont.text(15)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(benefit.freeValue ?? "–").font(.subheadline).foregroundStyle(Palette.muted).frame(width: 60)
                    Text(benefit.premiumValue ?? "✓").font(.subheadline.weight(.bold)).foregroundStyle(Palette.accent).frame(width: 60)
                }
                .frame(minHeight: 44)
                .hairlineBelow()
                .accessibilityElement(children: .combine)
            }
            VStack(alignment: .leading, spacing: 10) {
                factRow("book", T("paywall.free"))
                if let days = selected?.trialDays, PlusText.canRemind(trialDays: days), promise != .none {
                    factRow("bell", T(promise == .sure ? "plus.remind" : "plus.remindAsk"))
                }
                factRow("xmark.circle", T("plus.cancel"))
            }
            .padding(.top, 16)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    // MARK: Kaufbereich

    private var bottomBar: some View {
        VStack(spacing: 0) {
            buyButton
            if !isLargeType {
                finePrint.padding(.top, 8)
                links
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, isLargeType ? 12 : 0)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    private var buyButton: some View {
        let trial = selected?.trialDays ?? 0
        return Button { Task { await buy() } } label: {
            VStack(spacing: 1) {
                if isBusy {
                    ProgressView().tint(Palette.onAccent)
                } else {
                    Text(trial > 0 ? CoreText.current("paywall.cta.trial").replacingOccurrences(of: "%d", with: "\(trial)")
                         : CoreText.current("paywall.cta.start"))
                    if let selected {
                        Text(String(format: CoreText.current(trial > 0 ? "paywall.cta.then" : "paywall.cta.price"), selected.price, selected.period))
                            .font(.footnote.weight(.medium))
                    }
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, minHeight: 56)
        }
        .buttonStyle(.ink)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .disabled(selected == nil)
        .allowsHitTesting(!isBusy)
    }

    private var finePrint: some View {
        Text((showsSamples ? CoreText.current("paywall.fine.sample") + " " : "") + T("plus.fine"))
            .font(.caption)
            .foregroundStyle(Palette.hint)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }

    /// Eine Zeile, 12 pt, mit Punkten getrennt; bei sehr großer Schrift untereinander. Tippfläche je 44 pt hoch.
    private var links: some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 6))
        return layout {
            link(CoreText.current("paywall.restore")) { Task { await restore() } }
            if !stacked { dot }
            link(T("plus.terms")) { openURL(core.config.legal.terms) }
            if !stacked { dot }
            link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) }
        }
        .frame(maxWidth: .infinity)
    }

    private var dot: some View { Text("·").font(.caption).foregroundStyle(Palette.hint).accessibilityHidden(true) }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .foregroundStyle(Palette.hint)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isBusy)
    }

    // MARK: Kaufen

    private func buy() async {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard !isBusy, let offer = selected, let product = offer.product else { return }
        isBusy = true
        defer { isBusy = false }
        do {
            switch try await purchases.purchase(product) {
            case .active:
                Haptics.success()
                await remindBeforeCharge(offer.trialDays)
                onClose()
            case .pending:
                notice = Notice(title: CoreText.current("paywall.pending.title"), message: CoreText.current("paywall.pending.message"))
            case .cancelled:
                break
            }
        } catch {
            notice = Notice(title: CoreText.current("paywall.error.title"), message: error.localizedDescription)
        }
    }

    /// Zwei Tage vor der ersten Abbuchung eine Mitteilung auf diesem iPhone, wenn Mitteilungen erlaubt werden.
    private func remindBeforeCharge(_ trialDays: Int) async {
        guard PlusText.canRemind(trialDays: trialDays), await Reminders.requestPermission() else { return }
        let date = PlusText.reminderDate(trialDays: trialDays)
        await Reminders.scheduleOnce(id: "core.trial", at: date, title: T("paywall.headline"), body: T("plus.reminderBody"))
    }

    private func restore() async {
        isBusy = true
        defer { isBusy = false }
        let outcome = await purchases.restorePurchases()
        if outcome == .restored { Haptics.success() }
        if let text = PlusText.restoreNotice(outcome) { notice = Notice(title: text.title, message: text.message) }
    }
}

extension View {
    /// Öffnet die Bezahlseite über dieser Ansicht. Jede Stelle bringt ihre eigene mit, damit sie auch über einer schon
    /// geöffneten Vollbildseite („Tag geschafft“) erscheint.
    func plusPage(_ isPresented: Binding<Bool>) -> some View {
        fullScreenCover(isPresented: isPresented) { PlusPage { isPresented.wrappedValue = false } }
    }
}
