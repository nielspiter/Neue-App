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
    /// Jahrespreis geteilt durch zwölf („2,08 €“), nur wenn das wirklich unter dem Monatspreis liegt.
    var perMonth: String?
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

    /// „Erste Abbuchung am 1. Januar: 24,99 €.“
    static func firstCharge(price: String, trialDays: Int, now: Date = CoreClock.now) -> String {
        T("plus.first", day(chargeDay(trialDays: trialDays, now: now)).unbroken, price.unbroken)
    }

    /// Stellen für das Bild der Bezahlseite: zuerst die eigenen laufenden Pläne, dann Beispiele, bis drei Blätter stehen.
    static func places(own: [ChapterRef]) -> (places: [ChapterRef], isExample: Bool) {
        let filler = ["PSA", "JHN", "GEN", "ISA"].map { ChapterRef(book: $0, chapter: 1) }
        let mine = BookFan.oneForEachBook(own)
        return (BookFan.oneForEachBook(mine + filler), mine.count < 3)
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

/// Bezahlseite „Lucevia Plus“: Das aufgeschlagene Buch zeigt, was Plus bringt, nämlich mehrere stehende Blätter für mehrere
/// Pläne (die eigenen, sonst als Beispiel benannt). Darunter ein Satz, beide Preise und ein Knopf; der Vergleich mit Gratis
/// folgt beim Rollen. Eigene Seite der App statt der des Kerns, weil dort Datum und Anrede der iPhone-Sprache folgen (Wünsche
/// an den Kern in APP.md). Gekauft wird über `Purchases` des Kerns, mit denselben Regeln: Der große Preis ist der abgebuchte
/// Betrag, Jahr ist vorausgewählt, Schließen geht immer, kein zweites Angebot.
struct PlusPage: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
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
                    planBook
                    Text(T("plus.headline"))
                        .font(.title.weight(.bold))
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .titleSize()
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, 14)
                    Text(T("plus.sub"))
                        .font(AppFont.text(16))
                        .foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                    offerRows.padding(.top, 20)
                    if isLargeType {
                        finePrint.padding(.top, 16)
                        links
                    }
                    comparison.padding(.top, 32).id("compare")
                }
                .padding(.horizontal, 24)
                .padding(.top, 62)
                .padding(.bottom, 32)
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

    // MARK: Bild

    private var planBook: some View {
        // Der nächste offene Tag jedes laufenden Plans.
        let own = enrollments.filter { $0.finishedAt == nil }.compactMap { e in
            e.progress.currentDay.flatMap { e.plan?.days[safe: $0]?.chapters.first }
        }
        let shown = PlusText.places(own: own)
        return VStack(alignment: .leading, spacing: 0) {
            OpenBook(read: ReadingLog.allRead(chapters: readChapters, enrollments: enrollments), places: shown.places,
                     height: isLargeType ? 140 : 176)
                .padding(.bottom, -14)
            if shown.isExample {
                Text(T("plus.example")).font(.footnote).foregroundStyle(Palette.muted)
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
                                  perMonth: config.sampleYearlyPrice / 12 < config.sampleMonthlyPrice ? money(config.sampleYearlyPrice / 12) : nil,
                                  product: nil)]
            if let id = config.monthlyID {
                list.append(PlusOffer(id: id, title: month, price: money(config.sampleMonthlyPrice),
                                      period: CoreText.current("period.month"), trialDays: 0, product: nil))
            }
            return list
        }
        var list: [PlusOffer] = []
        if let p = purchases.yearly {
            let cheaper = purchases.monthly.map { p.price > 0 && p.price / 12 < $0.price } ?? false
            let share: Decimal = p.price / 12
            let perMonth: String? = cheaper ? share.formatted(p.priceFormatStyle) : nil
            list.append(PlusOffer(id: p.id, title: year, price: p.displayPrice, period: CoreText.current("period.year"),
                                  trialDays: purchases.trialDays(for: p), perMonth: perMonth, product: p))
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
            VStack(spacing: 0) { ForEach(offers) { offerRow($0) } }
                .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
        }
    }

    /// Eine Zeile je Abo; am gewählten hängt das Lesebändchen.
    private func offerRow(_ offer: PlusOffer) -> some View {
        let on = offer.id == selected?.id
        let layout: AnyLayout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 8))
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    if on { Ribbon().fill(Palette.accent) } else { Ribbon().stroke(Palette.ring, lineWidth: 1.2) }
                }
                .frame(width: 11, height: 26)
                .accessibilityHidden(true)
                layout {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(offer.title).fontWeight(on ? .semibold : .regular)
                        if let perMonth = offer.perMonth {
                            Text(T("plus.perMonth", perMonth.unbroken))
                                .font(.footnote)
                                .foregroundStyle(Palette.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 2) {
                        Text(offer.price.unbroken).fontWeight(on ? .bold : .regular).monospacedDigit()
                        Text(CoreText.current("plan.per").replacingOccurrences(of: "%@", with: offer.period))
                            .font(.footnote).foregroundStyle(Palette.muted)
                    }
                }
            }
            .font(.body)
            .foregroundStyle(Palette.ink)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .hairlineBelow()
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
    }

    private func factRow(_ text: String) -> some View {
        Text(text).font(.footnote).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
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
                factRow(T("paywall.free"))
                if let days = selected?.trialDays, PlusText.canRemind(trialDays: days), promise != .none {
                    factRow(T(promise == .sure ? "plus.remind" : "plus.remindAsk"))
                }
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
        // Der Inhalt läuft weich dahinter aus.
        .overlay(alignment: .top) {
            LinearGradient(colors: [Palette.paper.opacity(0), Palette.paper], startPoint: .top, endPoint: .bottom)
                .frame(height: 24)
                .offset(y: -24)
                .allowsHitTesting(false)
        }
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
                    // Mit Gratis-Tagen stehen Betrag und Tag direkt unter dem Knopf.
                    if let selected, trial == 0 {
                        Text(String(format: CoreText.current("paywall.cta.price"), selected.price, selected.period))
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
        VStack(spacing: 3) {
            Text(terms)
                .font(.footnote)
                .foregroundStyle(Palette.muted)
            if showsSamples {
                Text(CoreText.current("paywall.fine.sample")).font(.caption2).foregroundStyle(Palette.hint)
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }

    /// Tag und Betrag der ersten Abbuchung, Verlängerung und Kündigung: genau einmal auf der Seite.
    private var terms: String {
        guard let selected, selected.trialDays > 0 else { return T("plus.fine") }
        return PlusText.firstCharge(price: selected.price, trialDays: selected.trialDays) + " " + T("plus.fine")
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
