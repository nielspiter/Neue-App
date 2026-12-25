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
        var isCheaper = false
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
            let cheaper = purchases.monthly.map { yearly.price / 12 < $0.price } ?? false
            list.append(Offer(id: yearly.id, title: C("plan.yearly"), price: yearly.displayPrice, period: C("period.year"),
                              trialDays: purchases.trialDays(for: yearly), isCheaper: cheaper))
        }
        if let monthly = purchases.monthly {
            list.append(Offer(id: monthly.id, title: C("plan.monthly"), price: monthly.displayPrice, period: C("period.month"),
                              trialDays: purchases.trialDays(for: monthly)))
        }
        return list
    }

    /// Geplante Preise, nur für Bildschirmfotos in Test-Fassungen (dort steht auch „Beispielpreise“).
    private static var samples: [Offer] {
        let plan = AppRecipe.subscriptions
        func money(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppLang.locale)) }
        return [
            Offer(id: plan.yearlyID, title: C("plan.yearly"), price: money(plan.sampleYearlyPrice), period: C("period.year"),
                  trialDays: plan.trialDays, isCheaper: true),
            Offer(id: plan.monthlyID ?? "", title: C("plan.monthly"), price: money(plan.sampleMonthlyPrice), period: C("period.month"),
                  trialDays: plan.trialDays)
        ]
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    hero
                    VStack(spacing: 14) {
                        Text(T("paywall.headline"))
                            .font(.fox(.title, .heavy))
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        VStack(alignment: .leading, spacing: 10) {
                            comparison(["ladybird", "cat", "perch", "dandelion", "watch"], T("paywall.l1"), .bold)
                            comparison(["ladybird", "cat", "perch"], T("paywall.l2", AppRecipe.freePerDay), .medium)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Text(T("paywall.l3"))
                            .font(.fox(.subheadline, .medium))
                            .foregroundStyle(Color.foxQuiet)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                        plans
                        if typeSize.isAccessibilitySize { smallPrint }
                    }
                    .foregroundStyle(Color.foxInk)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)
                    .background(Color.foxPaper)
                }
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: 6) {
                buyButton
                if !typeSize.isAccessibilitySize { smallPrint }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 4)
            .background(Color.foxPaper.ignoresSafeArea())
        }
        .topBar(.meadowSky)
        .overlay(alignment: .topTrailing) {
            CloseButton(onScene: true, action: onClose).padding(.trailing, 16).padding(.top, 4)
        }
        .foxBackground()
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

    /// Der Fuchs auf seiner Wiese mit zwei Stickern: dieselben, die jedes Kind sammelt.
    private var hero: some View {
        Meadow(horizon: 128)
            .frame(height: 188)
            .overlay(alignment: .bottom) { HillEdge().fill(Color.foxPaper).frame(height: 34) }
            .overlay(alignment: .top) {
                ZStack(alignment: .bottom) {
                    HStack {
                        heroSticker("ladybird", size: 76, tilt: -6)
                        Spacer(minLength: 0)
                        heroSticker("cat", size: 82, tilt: 5)
                    }
                    .padding(.horizontal, 34)
                    FoxView(size: 142)
                }
                .padding(.top, 14)
            }
            .accessibilityHidden(true)
    }

    @ViewBuilder private func heroSticker(_ name: String, size: CGFloat, tilt: Double) -> some View {
        if let image = HeroStickers.image(name) { StickerImage(image: image, size: size, tilt: tilt) }
    }

    /// Viele Sticker gegen drei: Der Unterschied ist zu sehen, bevor man ihn liest.
    @ViewBuilder private func comparison(_ stickers: [String], _ text: String, _ weight: Font.Weight) -> some View {
        let label = Text(text).font(.fox(.body, weight)).fixedSize(horizontal: false, vertical: true)
        let pile = HStack(spacing: -25) {
            ForEach(Array(stickers.enumerated()), id: \.offset) { index, name in
                heroSticker(name, size: 42, tilt: StickerMaker.tilt(seed: index))
            }
        }
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 4) {
                pile
                label
            }
        } else {
            HStack(spacing: 12) {
                pile.frame(width: 112, alignment: .leading)
                label
            }
        }
    }

    // MARK: Auswahl

    @ViewBuilder private var plans: some View {
        if purchases.hasAccess, !showsSamples {
            Text(T("paywall.active")).font(.fox(.headline, .bold)).multilineTextAlignment(.center)
        } else if offers.isEmpty {
            if purchases.isLoading {
                ProgressView().frame(minHeight: 80)
            } else {
                VStack(spacing: 12) {
                    Text(C("paywall.unavailable")).font(.fox(.body)).foregroundStyle(Color.foxQuiet).multilineTextAlignment(.center)
                    Button(C("common.retry")) { Task { await purchases.reloadProducts() } }.buttonStyle(SkyButtonStyle())
                }
            }
        } else {
            VStack(spacing: 10) { ForEach(offers) { planRow($0) } }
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
                    .foregroundStyle(active ? Color.foxAccentText : Color.foxLine)
                VStack(alignment: .leading, spacing: 2) {
                    Text(offer.title).font(.fox(.headline, .bold))
                    if offer.trialDays > 0 || offer.isCheaper {
                        Text(offer.trialDays > 0 ? C("plan.trialNote", offer.trialDays) : C("plan.cheaperPerMonth"))
                            .font(.fox(.subheadline))
                            .foregroundStyle(Color.foxQuiet)
                            .multilineTextAlignment(.leading)
                    }
                }
                if !big { Spacer(minLength: 8) }
                VStack(alignment: big ? .leading : .trailing, spacing: 2) {
                    Text(offer.price).font(.fox(.headline, .bold))
                    Text(C("plan.per", offer.period)).font(.fox(.subheadline)).foregroundStyle(Color.foxQuiet)
                }
                .fixedSize(horizontal: !big, vertical: false)
            }
            .foregroundStyle(Color.foxInk)
            .padding(.horizontal, 16)
            .padding(.vertical, 9)
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(active ? Color.foxOrange : Color.foxLine, lineWidth: active ? 2.5 : 1.5)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(active ? [.isSelected, .isButton] : [.isButton])
    }

    // MARK: Kaufen

    private var buyButton: some View {
        Button(action: buy) {
            VStack(spacing: 2) {
                if let offer = selected {
                    if offer.trialDays > 0 {
                        Text(C("paywall.cta.trial", offer.trialDays))
                        Text(C("paywall.cta.then", offer.price, offer.period)).font(.fox(.subheadline, .semibold))
                    } else {
                        Text(C("paywall.cta.price", offer.price, offer.period))
                    }
                } else {
                    Text(C("paywall.cta.start"))
                }
            }
        }
        .buttonStyle(FoxButtonStyle(height: 60))
        // Der Knopf bleibt ein Knopf: Bei den größten Schriften füllt er nicht die halbe Seite und kürzt keinen Preis.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .disabled(busy || selected == nil || (purchases.hasAccess && !showsSamples))
    }

    private var smallPrint: some View {
        VStack(spacing: 4) {
            if let offer = selected {
                Text(finePrint(offer))
                    .font(.fox(.caption))
                    .foregroundStyle(Color.foxQuiet)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 18) { links }
                VStack(spacing: 0) { links }
            }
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
                .font(.fox(.footnote, .semibold))
                .foregroundStyle(Color.foxQuiet)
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

/// Die Beispiel-Sticker der Bezahlseite, einmal gezeichnet.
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
