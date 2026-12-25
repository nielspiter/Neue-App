import StoreKit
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

    struct Offer: Identifiable, Equatable {
        let id: String
        let title: String
        let price: String
        let period: String
        let trialDays: Int
        /// Zweite Zeile: beim Jahresabo der Betrag je Monat, beim Monatsabo „jederzeit kündbar“.
        let note: String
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
            let perMonth = (yearly.price / 12).formatted(yearly.priceFormatStyle)
            list.append(Offer(id: yearly.id, title: C("plan.yearly"), price: yearly.displayPrice, period: C("period.year"),
                              trialDays: purchases.trialDays(for: yearly), note: T("paywall.permonth", perMonth)))
        }
        if let monthly = purchases.monthly {
            list.append(Offer(id: monthly.id, title: C("plan.monthly"), price: monthly.displayPrice, period: C("period.month"),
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
            ScrollView {
                VStack(spacing: 0) {
                    title
                    scene(big: big)
                    VStack(spacing: 14) {
                        // Bei großer Schrift steht der Preis zuerst, damit er ohne Rollen zu sehen ist.
                        if big {
                            plansRoom.overlay { entrance }
                            fine
                            gratisRoom
                            linkRow
                        } else {
                            gratisRoom.overlay { entrance }
                            plansRoom
                            fine
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 20)
                    .background(Color.earth)
                }
                .background(alignment: .top) { Color.burrowSky.frame(height: 400).offset(y: -300) }
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .background(Color.earth)
            EarthFooter(spacing: 0) {
                buyButton
                if !big { linkRow }
            }
        }
        .topBar(.burrowSky)
        .overlay(alignment: .topTrailing) {
            CloseButton(action: onClose).padding(.trailing, 20).padding(.top, 2)
        }
        .background { SkyAndEarth() }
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

    private var title: some View {
        Text(T("paywall.headline"))
            .font(.fox(.largeTitle, .heavy))
            .foregroundStyle(Color.foxInk)
            .minimumScaleFactor(0.6)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 20)
            .padding(.trailing, 76)
            .padding(.top, 4)
            .background(Color.burrowSky)
            .accessibilityAddTraits(.isHeader)
    }

    /// Der Fuchs auf der Wiese sagt, was das Abo bringt. Bei großer Schrift steht der Satz weiter unten.
    private func scene(big: Bool) -> some View {
        HillStage(height: big ? 104 : 142, tufts: [0.05, 0.13, 0.29, 0.95]) {
            HStack(alignment: .bottom, spacing: 12) {
                FoxView(pose: .stand, width: big ? 90 : 132, look: CGPoint(x: 1, y: 0.2))
                    .padding(.bottom, -3)
                if big { Spacer(minLength: 0) } else { unlimited.padding(.bottom, 30) }
            }
            .padding(.leading, 18)
            .padding(.trailing, 16)
        }
    }

    private var unlimited: some View {
        Text(T("paywall.unlimited"))
            .font(.fox(.headline, .heavy))
            .foregroundStyle(Color.foxInk)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Was ohne Abo bleibt: drei Funde am Tag, für immer gratis.
    private var gratisRoom: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 14))
        return layout {
            if typeSize.isAccessibilitySize { unlimited }
            HStack(spacing: 8) {
                ForEach(["ladybird", "cat", "dandelion"], id: \.self) { name in
                    if let image = HeroStickers.image(name) {
                        StickerImage(image: image, size: 66, tilt: name == "ladybird" ? -5 : name == "cat" ? 3 : -3)
                    }
                }
            }
            Text(T("paywall.inside", AppRecipe.freePerDay))
                .font(.fox(.headline, .heavy))
                .foregroundStyle(Color.foxInk)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 24)
        .padding(.top, 26)
        .padding(.bottom, 20)
        .chamber(seed: 4)
    }

    /// Gang von der Wiese in die oberste Kammer.
    private var entrance: some View {
        GeometryReader { place in
            // Beginnt unter der Graslinie; darüber stünde er als Klotz in den Himmel.
            Tunnel(width: 46, gap: 24, mouthTop: false).position(x: place.size.width * (typeSize.isAccessibilitySize ? 0.7 : 0.82), y: -7.5)
        }
        .allowsHitTesting(false)
    }

    /// Abbuchung, Verlängerung, Kündigung und Erinnerung zum gewählten Abo.
    @ViewBuilder private var fine: some View {
        if let offer = selected {
            Text(finePrint(offer))
                .font(.fox(.footnote, .semibold))
                .foregroundStyle(Color.foxInk)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
        }
    }

    // MARK: Auswahl

    private var plansRoom: some View {
        plans
            .foregroundStyle(Color.foxInk)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 28)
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
            let big = typeSize.isAccessibilitySize
            let row = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(spacing: 12))
            row {
                Image(systemName: active ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(active ? Color.foxAccentText : Color.foxOutline)
                VStack(alignment: .leading, spacing: 2) {
                    Text(offer.title).font(.fox(.headline, .heavy))
                    Text(offer.note)
                        .font(.fox(.subheadline, .semibold))
                        .foregroundStyle(Color.foxQuiet)
                        .multilineTextAlignment(.leading)
                }
                if !big { Spacer(minLength: 8) }
                VStack(alignment: big ? .leading : .trailing, spacing: 2) {
                    Text(offer.price).font(.fox(.headline, .heavy))
                    Text(C("plan.per", offer.period)).font(.fox(.subheadline, .semibold)).foregroundStyle(Color.foxQuiet)
                }
                .fixedSize(horizontal: !big, vertical: false)
            }
            .foregroundStyle(Color.foxInk)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(active ? [.isSelected, .isButton] : [.isButton])
    }

    // MARK: Kaufen

    private var buyButton: some View {
        Button(action: buy) {
            // Preis, Abbuchung und Kündigung stehen direkt darüber und wechseln mit der Auswahl.
            if let offer = selected {
                Text(offer.trialDays > 0 ? C("paywall.cta.trial", offer.trialDays) : C("paywall.cta.price", offer.price, offer.period))
            } else {
                Text(C("paywall.cta.start"))
            }
        }
        .buttonStyle(FoxButtonStyle())
        // Der Knopf bleibt ein Knopf: Bei den größten Schriften füllt er nicht die halbe Seite und kürzt keinen Preis.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .disabled(busy || selected == nil || (purchases.hasAccess && !showsSamples))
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

    private func finePrint(_ offer: Offer) -> String {
        var text = showsSamples ? C("paywall.fine.sample") + " " : ""
        if offer.trialDays > 0 {
            let first = Calendar.current.date(byAdding: .day, value: offer.trialDays, to: .now) ?? .now
            text += C("paywall.fine.trialDate", offer.trialDays, first.shown(.long), offer.price, offer.period)
        } else {
            text += C("paywall.fine.plain", offer.price, offer.period)
        }
        if let reminder = reminderText(offer) { text += " " + reminder }
        return text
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
