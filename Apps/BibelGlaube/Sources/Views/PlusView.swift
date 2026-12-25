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
/// steht als „statt 1“ gleich daneben. Eigene Seite der App statt der des Kerns, weil dort Datum und Anrede der iPhone-Sprache folgen (Wünsche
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
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if isLargeType { largeContent } else { content }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 28)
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

    /// Standardschrift: Bild, Nutzen und Preise ohne Rollen; der Rest folgt darunter.
    @ViewBuilder
    private var content: some View {
        planBook.padding(.top, 14)
        headline.padding(.top, 8)
        benefits.padding(.top, 8)
        offerRows.padding(.top, 12)
        facts.padding(.top, 18)
    }

    /// Große Schrift: erst Titel und Nutzen, dann beide Preise und die Bedingungen, zuletzt das Bild. Der Preis des gewählten
    /// Abos steht dabei immer im festen Knopf.
    @ViewBuilder
    private var largeContent: some View {
        headline.padding(.top, 12)
        benefits.padding(.top, 12)
        offerRows.padding(.top, 20)
        finePrint.padding(.top, 20)
        planBook.padding(.top, 24)
        facts.padding(.top, 20)
        links
    }

    private var headline: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("plus.headline"))
                .font(.title.weight(.bold))
                .foregroundStyle(Palette.ink)
                .titleSize()
                .accessibilityAddTraits(.isHeader)
                // Neben dem Titel steht bei großer Schrift das Kreuz.
                .padding(.trailing, isLargeType ? 44 : 0)
            Text(T("plus.sub"))
                .font(.subheadline)
                .foregroundStyle(Palette.muted)
        }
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

    private var planBook: some View {
        // Der nächste offene Tag jedes laufenden Plans.
        let own = enrollments.filter { $0.finishedAt == nil }.compactMap { e in
            e.progress.currentDay.flatMap { e.plan?.days[safe: $0]?.chapters.first }
        }
        let shown = PlusText.places(own: own)
        let leaves = shown.places.map { BookLeaf(ref: $0, label: Bible.book($0.book)?.name ?? $0.book, state: .plain) }
        return VStack(alignment: .leading, spacing: 0) {
            OpenBook(read: ReadingLog.allRead(chapters: readChapters, enrollments: enrollments), leaves: leaves,
                     place: shown.places[safe: shown.places.count / 2] ?? ChapterRef(book: "PSA", chapter: 1),
                     height: 176, bodyHeight: 92, spread: 0.33, top: 36, labelSize: 15)
            if shown.isExample {
                // Neben dem Bändchen, unter dem Einband.
                Text(T("plus.example"))
                    .font(.footnote)
                    .foregroundStyle(Palette.muted)
                    .lineLimit(isLargeType ? nil : 1)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: isLargeType ? .infinity : 150, alignment: .leading)
                    .padding(.top, isLargeType ? 4 : -18)
            }
        }
    }

    // MARK: Nutzen

    private var benefits: some View {
        VStack(alignment: .leading, spacing: isLargeType ? 10 : 0) {
            benefit(T("plus.b1"), instead: FreeLimits.activePlans)
            benefit(T("plus.b2"), instead: FreeLimits.notes)
            benefit(T("plus.b3"), instead: FreeLimits.prayers)
            benefit(T("plus.b4"), instead: nil)
        }
    }

    /// Was Plus bringt, und wie viel davon gratis ist („statt 1“).
    private func benefit(_ text: String, instead: Int?) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "checkmark").font(.subheadline.weight(.semibold)).foregroundStyle(Palette.accent)
                .accessibilityHidden(true)
            AdaptiveStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(text).font(.body).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let instead {
                    Text(T("plus.instead", instead)).font(.subheadline).foregroundStyle(Palette.muted).lineLimit(1).fixedSize()
                }
            }
        }
        .frame(minHeight: 29)
        .accessibilityElement(children: .combine)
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
            VStack(spacing: 8) { ForEach(offers) { offerRow($0) } }
        }
    }

    /// Eine Fläche je Abo; das gewählte trägt das Lesebändchen und einen blauen Rand.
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
                        Text(offer.title).fontWeight(.semibold)
                        if let perMonth = offer.perMonth {
                            Text(T("plus.perMonth", perMonth.unbroken))
                                .font(.footnote)
                                .foregroundStyle(Palette.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 2) {
                        Text(offer.price.unbroken).font(.title3.weight(on ? .semibold : .regular))
                        Text(CoreText.current("plan.per").replacingOccurrences(of: "%@", with: offer.period))
                            .font(.footnote).foregroundStyle(Palette.muted)
                    }
                }
            }
            .font(.body)
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 18)
            .padding(.vertical, isLargeType ? 14 : 8)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(on ? Palette.tint : Color.clear, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(on ? Palette.accent : Palette.line, lineWidth: on ? 2 : 1)
            }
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
                    // Mit Gratis-Tagen stehen Betrag und Tag direkt unter dem Knopf, bei großer Schrift der Betrag darin.
                    if let selected, trial > 0, isLargeType {
                        Text(T("plus.then", selected.price.unbroken, selected.period)).font(.footnote.weight(.medium))
                    }
                    if let selected, trial == 0 {
                        Text(String(format: CoreText.current("paywall.cta.price"), selected.price, selected.period))
                            .font(.footnote.weight(.medium))
                    }
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, minHeight: 54)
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
