import StoreKit
import SwiftData
import SwiftUI
import UserNotifications
import PhotoCore

/// Bezahlseite, nur hinter der Elternsperre. Preise kommen immer von Apple; „gratis testen“ steht nur da, wenn Apple für
/// diese Familie wirklich Gratis-Tage meldet. Schließen geht jederzeit, ohne zweites Angebot.
struct FamilyPlanView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    let onClose: () -> Void
    @Query(sort: \Find.firstDate, order: .reverse) private var finds: [Find]
    @State private var ownPictures: [UIImage] = []

    /// Auf der Wiese stehen die eigenen Funde der Familie; solange es keine Bilder gibt, die Beispiele.
    static func shelf<Picture>(own: [Picture], examples: [Picture]) -> [Picture] {
        own.isEmpty ? examples : Array(own.prefix(3))
    }

    struct Offer: Identifiable, Equatable {
        let id: String
        let title: String
        let price: String
        let period: String
        let trialDays: Int
        /// Zweite Zeile: beim Jahresabo der Betrag je Monat, beim Monatsabo „jederzeit kündbar“.
        let note: String

        /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
        var renewalLine: String {
            let amount: String = C(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price", price, period)
            return T("paywall.renewsLine", amount)
        }
    }

    private struct Notice: Identifiable {
        let id = UUID()
        let title: String
        let message: String
        var closes = false
    }

    @State private var selectedID: String?
    @State private var busy = false
    @State private var notice: Notice?
    @State private var promise: Reminders.Promise = .none

    private var purchases: Purchases { core.purchases }
    private var showsSamples: Bool { ShotArgs.flag("showPaywall") }
    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    private var offers: [Offer] {
        if showsSamples { return Self.samples }
        var list: [Offer] = []
        if let yearly = purchases.yearly {
            let perMonth = Money.store(yearly.price / 12, style: yearly.priceFormatStyle)
            list.append(Offer(id: yearly.id, title: C("plan.yearly"), price: yearly.textPrice, period: C("period.year"),
                              trialDays: purchases.trialDays(for: yearly), note: T("paywall.permonth", perMonth)))
        }
        if let monthly = purchases.monthly {
            list.append(Offer(id: monthly.id, title: C("plan.monthly"), price: monthly.textPrice, period: C("period.month"),
                              trialDays: purchases.trialDays(for: monthly), note: T("paywall.anytime")))
        }
        return list
    }

    /// Geplante Preise, nur für Bildschirmfotos in Test-Fassungen (dort steht auch „Beispielpreise“).
    private static var samples: [Offer] {
        let plan = AppRecipe.subscriptions
        func money(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppLang.locale)) }
        return [
            Offer(id: plan.yearlyID, title: C("plan.yearly"), price: money(plan.sampleYearlyPrice), period: C("period.year"),
                  trialDays: plan.trialDays, note: T("paywall.permonth", money(plan.sampleYearlyPrice / 12))),
            Offer(id: plan.monthlyID ?? "", title: C("plan.monthly"), price: money(plan.sampleMonthlyPrice), period: C("period.month"),
                  trialDays: plan.trialDays, note: T("paywall.anytime"))
        ]
    }

    var body: some View {
        let big = typeSize.isAccessibilitySize
        VStack(spacing: 0) {
            Group {
                if big {
                    GeometryReader { area in
                        rolling { bigPage(fold: area.size.height - FoldStack.fade) }
                    }
                } else {
                    // Lange Sprachen: Erst wird die Wiese niedriger, damit alle Bedingungen über dem Knopf stehen.
                    ViewThatFits(in: .vertical) {
                        offerPage(k: 1)
                        offerPage(k: 0.85)
                        offerPage(k: 0.7)
                        offerPage(k: 0.5)
                        rolling { offerPage(k: 0.5) }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(Color.earth)
            EarthFooter(spacing: 0) {
                buyButton
                renewalLine.padding(.top, 6)
                if !big { linkRow }
            }
        }
        .topBar(.burrowSky)
        .overlay(alignment: .topTrailing) {
            CloseButton(action: onClose).padding(.trailing, 20).padding(.top, 2)
        }
        .background { SkyAndEarth() }
        .onAppear {
            ownPictures = finds.compactMap(\.photo).prefix(3).compactMap { UIImage(data: $0) }
        }
        .task {
            guard !showsSamples else {
                promise = .ifAllowed
                return
            }
            await purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .alert(item: $notice) { item in
            Alert(title: Text(item.title), message: Text(item.message), dismissButton: .default(Text(C("common.ok"))) {
                if item.closes { onClose() }
            })
        }
    }

    private func rolling<Page: View>(@ViewBuilder _ page: () -> Page) -> some View {
        ScrollView { page() }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
    }

    /// Alles über dem Kaufknopf. `k` staucht Überschrift und Wiese.
    private func offerPage(k: CGFloat) -> some View {
        VStack(spacing: 0) {
            title(compact: k < 0.8)
            scene(big: false, k: k)
            VStack(spacing: 14) {
                plansRoom
                fine
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 20)
            .background(Color.earth)
        }
        .background(alignment: .top) { Color.burrowSky.frame(height: 400).offset(y: -300) }
    }

    /// Sehr große Schrift: Alles rollt, über dem Knopf stehen nur ganze Absätze.
    private func bigPage(fold: CGFloat) -> some View {
        // Kleines iPhone: kürzere Überschrift ohne Wiese, sonst rutschen beide Preise unter den Knopf und darüber bleibt es leer.
        let isShort: Bool = UIScreen.main.bounds.height < 700
        return FoldStack(fold: fold, spacing: isShort ? 6 : 14) {
            VStack(spacing: 0) {
                title(compact: true, isShort: isShort)
                if !isShort { scene(big: true, k: 1) }
            }
            plansRoom.padding(.horizontal, 12)
            Group {
                freeLine
                ForEach(selected.map(fineParts) ?? [], id: \.self) { part in
                    // Nicht größer als die Überschrift: So stehen die Bedingungen möglichst schon beim Öffnen da.
                    fineText(part).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                }
            }
            .foregroundStyle(Color.foxInk)
            .padding(.horizontal, 42)
            linkRow.frame(maxWidth: .infinity)
        }
        .padding(.bottom, 20)
        .background(alignment: .top) { Color.burrowSky.frame(height: 400).offset(y: -300) }
    }

    private func title(compact: Bool, isShort: Bool = false) -> some View {
        Text(T("paywall.headline"))
            .font(.fox(isShort ? .title3 : (compact ? .title : .largeTitle), .heavy))
            .foregroundStyle(Color.foxInk)
            .minimumScaleFactor(0.6)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 20)
            .padding(.trailing, 76)
            .padding(.top, 4)
            .background(Color.burrowSky)
            .accessibilityAddTraits(.isHeader)
    }

    /// Der Fuchs läuft los, vor ihm liegt mehr als ein Fund. Bei großer Schrift bleibt nur die Graslinie, damit der Preis zu sehen ist.
    @ViewBuilder private func scene(big: Bool, k: CGFloat) -> some View {
        if big {
            HillStage(height: 48) { EmptyView() }
        } else {
            HillStage(height: 40 + 102 * k, tufts: [0.05, 0.13, 0.29, 0.95]) {
                HStack(alignment: .bottom, spacing: 0) {
                    FoxView(pose: .leap, width: 148 * k, look: CGPoint(x: 1, y: -0.2))
                        .padding(.bottom, -2)
                    Spacer(minLength: 8)
                    ForEach(Array(shelfPictures.enumerated()), id: \.offset) { index, picture in
                        let spot = Self.spots[index % Self.spots.count]
                        find(picture, size: spot.size * k, tilt: spot.tilt, drop: spot.drop)
                    }
                }
                .padding(.leading, 24)
                .padding(.trailing, 18)
            }
        }
    }

    private static let spots: [(size: CGFloat, tilt: Double, drop: CGFloat)] = [(64, -5, 0), (62, 3, 3), (54, -3, 7)]

    private var shelfPictures: [UIImage] {
        let examples: [UIImage] = ["ladybird", "cat", "dandelion"].compactMap { HeroStickers.image($0) }
        return Self.shelf(own: ownPictures, examples: examples)
    }

    /// Ein Fund auf der Wiese; `drop` folgt dem Hang nach unten.
    private func find(_ image: UIImage, size: CGFloat, tilt: Double, drop: CGFloat) -> some View {
        StickerImage(image: image, size: size, tilt: tilt, alignment: .bottom, grounded: true).offset(y: drop)
    }

    /// Was ohne Abo bleibt, darunter Abbuchung, Verlängerung, Kündigung und Erinnerung zum gewählten Abo.
    private var fine: some View {
        VStack(alignment: .leading, spacing: 8) {
            freeLine
            // Jede Bedingung ist ein eigener Absatz: So findet man Abbuchung und Erinnerung auf einen Blick.
            ForEach(selected.map(fineParts) ?? [], id: \.self) { part in fineText(part) }
        }
        .foregroundStyle(Color.foxInk)
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 30)
    }

    private var freeLine: some View {
        Text(T("paywall.inside", AppRecipe.freePerDay))
            .font(.fox(.headline, .heavy))
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private func fineText(_ text: String) -> some View {
        Text(text)
            .font(.fox(.footnote, .semibold))
            .lineSpacing(2)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Auswahl

    private var plansRoom: some View {
        plans
            .foregroundStyle(Color.foxInk)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 30)
            .padding(.top, 20)
            .padding(.bottom, 14)
            .chamber(seed: 8)
    }

    @ViewBuilder private var plans: some View {
        if purchases.hasAccess, !showsSamples {
            Text(T("paywall.active")).font(.fox(.headline, .bold)).multilineTextAlignment(.center).padding(.vertical, 16)
        } else if offers.isEmpty {
            if purchases.isLoading {
                ProgressView().frame(minHeight: 80)
            } else {
                VStack(spacing: 12) {
                    Text(C("paywall.unavailable")).font(.fox(.body)).foregroundStyle(Color.foxQuiet).multilineTextAlignment(.center)
                    Button(C("common.retry")) { Task { await purchases.reloadProducts() } }.buttonStyle(SkyButtonStyle())
                }
                .padding(.vertical, 8)
            }
        } else {
            VStack(spacing: 0) {
                ForEach(Array(offers.enumerated()), id: \.element.id) { index, offer in
                    if index > 0 { Rectangle().fill(Color.foxLine).frame(height: 1).padding(.leading, typeSize.isAccessibilitySize ? 0 : 38) }
                    planRow(offer)
                }
            }
        }
    }

    private func planRow(_ offer: Offer) -> some View {
        let active = selected?.id == offer.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            Group {
                if typeSize.isAccessibilitySize {
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 12) {
                            mark(active)
                            Text(offer.title).font(.fox(.headline, .heavy))
                        }
                        // Preis und Zeitraum in einer Zeile, damit auch das zweite Abo gleich zu sehen ist.
                        ViewThatFits(in: .horizontal) {
                            HStack(alignment: .firstTextBaseline, spacing: 8) { priceParts(offer) }
                            VStack(alignment: .leading, spacing: 2) { priceParts(offer) }
                        }
                        planNote(offer.note)
                    }
                    // Beide Preise und „Ohne Abo“ sollen ohne Rollen zusammen zu sehen sein.
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                } else {
                    HStack(spacing: 12) {
                        mark(active)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(offer.title).font(.fox(.headline, .heavy))
                            planNote(offer.note)
                        }
                        Spacer(minLength: 8)
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(offer.price).font(.fox(.headline, .heavy))
                            planNote(C("plan.per", offer.period))
                        }
                        .fixedSize()
                    }
                }
            }
            .foregroundStyle(Color.foxInk)
            .padding(.vertical, typeSize.isAccessibilitySize ? 4 : 8)
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(active ? [.isSelected, .isButton] : [.isButton])
    }

    @ViewBuilder private func priceParts(_ offer: Offer) -> some View {
        Text(offer.price).font(.fox(.headline, .heavy)).fixedSize()
        Text(C("plan.per", offer.period)).font(.fox(.subheadline, .semibold)).foregroundStyle(Color.foxQuiet).lineLimit(1)
    }

    private func mark(_ active: Bool) -> some View {
        Image(systemName: active ? "checkmark.circle.fill" : "circle")
            .font(.system(size: 26, weight: .semibold))
            .foregroundStyle(active ? Color.foxAccentText : Color.foxOutline)
    }

    private func planNote(_ text: String) -> some View {
        Text(text)
            .font(.fox(.subheadline, .semibold))
            .foregroundStyle(Color.foxQuiet)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Kaufen

    private var buyButton: some View {
        Button(action: buy) {
            // Preis, Abbuchung und Kündigung stehen direkt darüber und wechseln mit der Auswahl.
            if let offer = selected {
                Text(offer.trialDays > 0 ? C("paywall.cta.trial", offer.trialDays) : C("paywall.cta.price", offer.price, offer.period))
                    .lineLimit(typeSize.isAccessibilitySize ? 1 : nil).minimumScaleFactor(0.6)
            } else {
                Text(C("paywall.cta.start"))
            }
        }
        .buttonStyle(FoxButtonStyle())
        // Der Knopf bleibt ein Knopf: Bei den größten Schriften füllt er nicht die halbe Seite und kürzt keinen Preis.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .disabled(busy || selected == nil || (purchases.hasAccess && !showsSamples))
    }

    /// Betrag und Verlängerung des gewählten Abos stehen fest am Knopf, auch wenn die Bedingungen darüber rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = selected, !purchases.hasAccess || showsSamples {
            Text(offer.renewalLine)
                .font(.fox(.footnote, .semibold))
                .foregroundStyle(Color.foxInk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .accessibilityIdentifier("paywall.renewal")
        }
    }

    private var linkRow: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 18) { links }
            VStack(spacing: 0) { links }
        }
    }

    @ViewBuilder private var links: some View {
        link(T("paywall.restore")) { restore() }
        link(T("paywall.terms")) { openURL(AppRecipe.legal.terms) }
        link(C("paywall.privacy")) { openURL(AppRecipe.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.fox(.footnote, .bold))
                .foregroundStyle(Color.foxInk)
                .fixedSize()
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(busy)
    }

    /// Abbuchung, Verlängerung, Kündigung und Erinnerung, je Teil ein Absatz.
    private func fineParts(_ offer: Offer) -> [String] {
        var parts: [String] = []
        if offer.trialDays > 0 {
            let first = Calendar.current.date(byAdding: .day, value: offer.trialDays, to: .now) ?? .now
            parts.append(C("paywall.fine.trialDate", offer.trialDays, first.shown(.long), offer.price, offer.period))
        } else {
            parts.append(C("paywall.fine.plain", offer.price, offer.period))
        }
        if let reminder = reminderText(offer) { parts.append(reminder) }
        if showsSamples { parts.append(C("paywall.fine.sample")) }
        return parts
    }

    /// Die Erinnerung wird nur zugesagt, wenn sie auch kommen kann.
    private func reminderText(_ offer: Offer) -> String? {
        guard offer.trialDays > 1 else { return nil }
        let day = Reminders.trialReminderDay(trialDays: offer.trialDays)
        switch promise {
        case .sure: return C("paywall.trialNote", day)
        case .ifAllowed: return C("paywall.trialNote.ask", day)
        case .none: return nil
        }
    }

    private func buy() {
        guard let offer = selected, let product = purchases.products.first(where: { $0.id == offer.id }) else { return }
        busy = true
        Task {
            defer { busy = false }
            do {
                switch try await purchases.purchase(product) {
                case .active:
                    Haptics.success()
                    await TrialReminder.schedule(trialDays: offer.trialDays)
                    onClose()
                case .pending:
                    notice = Notice(title: C("paywall.pending.title"), message: C("paywall.pending.message"), closes: true)
                case .cancelled:
                    break
                }
            } catch {
                notice = Notice(title: C("paywall.error.title"), message: error.localizedDescription)
            }
        }
    }

    private func restore() {
        busy = true
        Task {
            defer { busy = false }
            switch await purchases.restorePurchases() {
            case .restored:
                Haptics.success()
                onClose()
            case .notFound:
                notice = Notice(title: C("paywall.restore.none.title"), message: C("paywall.restore.none.message"))
            case .unreachable:
                notice = Notice(title: C("paywall.error.title"), message: C("paywall.restore.unreachable"))
            case .cancelled:
                break
            }
        }
    }
}

/// Die Beispiel-Funde für Begrüßung und Bezahlseite, einmal geladen.
@MainActor
enum HeroStickers {
    private static var made: [String: UIImage] = [:]
    static func image(_ name: String) -> UIImage? {
        if let hit = made[name] { return hit }
        let image = DemoData.sticker(name)
        made[name] = image
        return image
    }
}

/// Erinnerung zwei Tage vor der ersten Abbuchung, wie auf der Bezahlseite zugesagt: Apple verlangt die Kündigung
/// spätestens 24 Stunden vorher. Ohne Preis im Text, denn die Mitteilung kann auch ein Kind sehen.
enum TrialReminder {
    static let id = "kids.trialEnds"

    static func schedule(trialDays: Int) async {
        guard trialDays > 1, await Reminders.requestPermission() else { return }
        await Reminders.scheduleOnce(id: id, afterDays: Reminders.trialReminderDay(trialDays: trialDays), hour: 10,
                                     title: T("trial.title"), body: T("trial.body"))
    }

    /// Nach einem Sprachwechsel: gleicher Zeitpunkt, neue Sprache.
    static func refreshTexts() async {
        let center = UNUserNotificationCenter.current()
        let planned = await center.pendingNotificationRequests().first { $0.identifier == id }
        guard let trigger = planned?.trigger as? UNCalendarNotificationTrigger, let date = trigger.nextTriggerDate() else { return }
        await Reminders.scheduleOnce(id: id, at: date, title: T("trial.title"), body: T("trial.body"))
    }
}
