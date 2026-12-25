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

    /// Ein Plan neben seinem Lesebändchen: Name und die Stelle von heute.
    struct PlanLine: Hashable {
        let plan: ReadingPlan
        /// Tag des Plans, 0-basiert.
        let day: Int
        var passage: String { plan.days[safe: day]?.label ?? "" }
    }

    /// Drei Pläne für das Bild der Bezahlseite: zuerst die eigenen laufenden, dann Beispiele.
    static func lines(own: [PlanLine]) -> (lines: [PlanLine], isExample: Bool) {
        let samples: [PlanLine] = [("psalmen30", 4), ("johannes21", 4), ("trost7", 2), ("markus16", 3)].compactMap { id, day in
            PlanCatalog.plan(id).map { PlanLine(plan: $0, day: day) }
        }
        let mine = Array(own.prefix(3))
        let used = Set(mine.map(\.plan.id))
        let filler = samples.filter { !used.contains($0.plan.id) }
        return (Array((mine + filler).prefix(3)), mine.count < 3)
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

/// Bezahlseite „Lucevia Plus“: Ein Buch mit drei Lesebändchen zeigt, was Plus bringt, nämlich mehrere Pläne nebeneinander (die eigenen,
/// sonst als Beispiel benannt). Darunter zwei Sätze, beide Preise und ein Knopf. Eigene Seite der App statt der des Kerns, weil dort Datum
/// und Anrede der iPhone-Sprache folgen (Wünsche an den Kern in APP.md). Gekauft wird über `Purchases` des Kerns, mit denselben Regeln:
/// Der große Preis ist der abgebuchte Betrag, Jahr ist vorausgewählt, Schließen geht immer, kein zweites Angebot.
struct PlusPage: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var enrollments: [PlanEnrollment]
    @ScaledMetric(relativeTo: .title2) private var headlineSize: CGFloat = 25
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
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if isLargeType { largeContent } else { content }
            }
            .scrollEdges()
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
        }
        .bottomBar { buyArea }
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

    /// Standardschrift: Bild, Nutzen und Preise ohne Rollen; der Rest folgt darunter.
    @ViewBuilder
    private var content: some View {
        planBook.padding(.horizontal, -24)
        headline.padding(.top, 8)
        offerRows.padding(.top, 14)
        // Beginnt ganz unter dem festen Kaufbereich: Eine halb verdeckte Zeile sähe wie ein Fehler aus.
        facts.padding(.top, 72)
    }

    /// Große Schrift: erst Titel und beide Preise, dann Nutzen und Bedingungen, zuletzt das Bild. Der Preis des gewählten
    /// Abos steht dabei immer im festen Knopf.
    @ViewBuilder
    private var largeContent: some View {
        // Beide Preise vor dem Absatz: Sonst stünde bei größter Schrift im ersten Bild nur Text.
        headline.padding(.top, 12)
        offerRows.padding(.top, 14)
        benefit.padding(.top, 20)
        finePrint.padding(.top, 20)
        planList.padding(.top, 24)
        facts.padding(.top, 20)
        links
    }

    private var headline: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("plus.headline"))
                .font(.system(size: min(headlineSize, 40), weight: .bold))
                .tracking(-0.7)
                .foregroundStyle(Palette.ink)
                .minimumScaleFactor(0.8)
                .accessibilityAddTraits(.isHeader)
                // Neben dem Titel steht bei großer Schrift das Kreuz.
                .padding(.trailing, isLargeType ? 44 : 0)
            if !isLargeType { benefit }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var benefit: some View {
        Text(T("plus.text") + " " + T("plus.sub"))
            .font(.body)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var closeButton: some View {
        RoundButton(symbol: "xmark", label: T("common.close")) {
            Haptics.tap()
            onClose()
        }
        .padding(.trailing, 16)
        .padding(.top, 6)
    }

    // MARK: Bild

    /// Der nächste offene Tag jedes laufenden Plans, dazu Beispiele.
    private var planLines: (lines: [PlusText.PlanLine], isExample: Bool) {
        PlusText.lines(own: enrollments.filter { $0.finishedAt == nil }.compactMap { e in
            guard let plan = e.plan, let day = e.progress.currentDay else { return nil }
            return PlusText.PlanLine(plan: plan, day: day)
        })
    }

    /// Bild über die volle Breite, die Namen stehen rechts neben den Enden der drei Bändchen (Maße aus dem Bild, 393 pt breit).
    private var planBook: some View {
        let shown = planLines
        return Color.clear
            .aspectRatio(393.0 / 322.0, contentMode: .fit)
            .overlay(alignment: .top) { BookScene(name: "buch-plus") }
            .overlay {
                GeometryReader { geo in
                    let scale = geo.size.width / 393
                    VStack(alignment: .leading, spacing: 0) {
                        Text(shown.isExample ? T("plus.example") : " ")
                            .font(.footnote)
                            .foregroundStyle(Palette.muted)
                            .frame(height: 24 * scale, alignment: .top)
                        ForEach(shown.lines, id: \.self) { line in
                            planLine(line).frame(height: 51 * scale, alignment: .top)
                        }
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                    .dynamicTypeSize(...DynamicTypeSize.large)
                    .frame(width: 189 * scale, alignment: .leading)
                    .offset(x: 180 * scale, y: 140 * scale)
                }
            }
    }

    /// Große Schrift: das Bild und darunter dieselben Pläne als Liste.
    private var planList: some View {
        let shown = planLines
        return VStack(alignment: .leading, spacing: 14) {
            BookScene(name: "buch-plus").padding(.horizontal, -24)
            if shown.isExample { Text(T("plus.example")).font(.footnote).foregroundStyle(Palette.muted) }
            ForEach(shown.lines, id: \.self) { planLine($0) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func planLine(_ line: PlusText.PlanLine) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(line.plan.title).font(.body.weight(.semibold)).foregroundStyle(Palette.ink)
            Text(T("plus.today", line.passage)).font(.subheadline).foregroundStyle(Palette.muted)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Preise

    /// Nur für Bildschirmfotos (`-showPlus YES`): Liefert Apple im Simulator keine Abos in der Landeswährung, stehen hier
    /// die geplanten Preise. In der App aus dem App Store nie.
    private var showsSamples: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPlus") || UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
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

    /// Eine Zeile je Abo, das gewählte trägt den blauen Punkt.
    private func offerRow(_ offer: PlusOffer) -> some View {
        let on = offer.id == selected?.id
        let layout: AnyLayout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 8))
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(spacing: 14) {
                Circle()
                    .strokeBorder(on ? Palette.accent : Palette.ring, lineWidth: on ? 7 : 1.2)
                    .frame(width: 24, height: 24)
                    .accessibilityHidden(true)
                layout {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(offer.title).fontWeight(.semibold)
                        if let perMonth = offer.perMonth {
                            Text(T("plus.perMonth", perMonth.unbroken))
                                .font(.footnote)
                                .foregroundStyle(Palette.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    Text(offer.price.unbroken).font(.title2.weight(.medium))
                }
            }
            .font(.body)
            .foregroundStyle(Palette.ink)
            .padding(.vertical, isLargeType ? 12 : 5)
            .frame(maxWidth: .infinity, minHeight: 54)
            .hairlineBelow()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
    }

    private func factRow(_ text: String) -> some View {
        Text(text).font(.footnote).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Was gratis bleibt, und die Zusage der Erinnerung vor der ersten Abbuchung.
    private var facts: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let days = selected?.trialDays, PlusText.canRemind(trialDays: days), promise != .none {
                factRow(T(promise == .sure ? "plus.remind" : "plus.remindAsk"))
            }
            factRow(T("paywall.free"))
        }
    }

    // MARK: Kaufbereich

    private var buyArea: some View {
        VStack(spacing: 0) {
            // Große Schrift: Die Bedingungen rollen mit, der Betrag nach den Gratis-Tagen steht deshalb fest über dem Knopf.
            if isLargeType, let selected, selected.trialDays > 0 {
                Text(T("plus.then", selected.price.unbroken, selected.period))
                    .font(.subheadline)
                    .foregroundStyle(Palette.ink)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .padding(.bottom, 8)
            }
            buyButton
            if !isLargeType {
                finePrint.padding(.top, 8)
                links
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, isLargeType ? 12 : 0)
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
                    // Mit Gratis-Tagen stehen Betrag und Tag direkt unter dem Knopf, bei großer Schrift darüber.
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

    /// Eine Zeile über die ganze Breite; bei sehr großer Schrift untereinander. Tippfläche je 44 pt hoch.
    private var links: some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            link(CoreText.current("paywall.restore")) { Task { await restore() } }
            if !stacked { Spacer(minLength: 0) }
            link(T("plus.terms")) { openURL(core.config.legal.terms) }
            if !stacked { Spacer(minLength: 0) }
            link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) }
        }
        .frame(maxWidth: .infinity)
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.footnote)
                .foregroundStyle(Palette.muted)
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
