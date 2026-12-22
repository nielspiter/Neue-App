import StoreKit
import SwiftUI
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
            HStack {
                Spacer()
                CloseButton(action: onClose)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            ScrollView {
                VStack(spacing: 20) {
                    hero
                    Text(T("paywall.headline"))
                        .font(.fox(.title, .heavy))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    VStack(alignment: .leading, spacing: 10) {
                        line(T("paywall.l1"))
                        line(T("paywall.l2", AppRecipe.freePerDay))
                        line(T("paywall.l3"))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    plans
                    if typeSize.isAccessibilitySize { smallPrint }
                }
                .foregroundStyle(Color.foxInk)
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
            }
            .scrollBounceBehavior(.basedOnSize)
            VStack(spacing: 8) {
                buyButton
                if !typeSize.isAccessibilitySize { smallPrint }
            }
            .padding(.horizontal, 24)
            .padding(.top, 10)
            .padding(.bottom, 6)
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

    /// Der Fuchs mit drei Stickern: dieselben, die jedes Kind sammelt.
    private var hero: some View {
        ZStack {
            HStack(spacing: 96) {
                heroSticker("dandelion", tilt: -6)
                heroSticker("cat", tilt: 6)
            }
            FoxView(size: 140)
            heroSticker("ladybird", tilt: -4).scaleEffect(0.8).offset(x: 62, y: 44)
        }
        .frame(height: 150)
        .accessibilityHidden(true)
    }

    @ViewBuilder private func heroSticker(_ name: String, tilt: Double) -> some View {
        if let image = HeroStickers.image(name) { StickerImage(image: image, size: 92, tilt: tilt) }
    }

    private func line(_ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: "checkmark").font(.fox(.body, .heavy)).foregroundStyle(Color.foxAccentText)
            Text(text).font(.fox(.body, .medium)).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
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
            HStack(spacing: 12) {
                Image(systemName: active ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(active ? Color.foxAccentText : Color.foxLine)
                VStack(alignment: .leading, spacing: 2) {
                    Text(offer.title).font(.fox(.headline, .bold))
                    if offer.trialDays > 0 || offer.isCheaper {
                        Text(offer.trialDays > 0 ? C("plan.trialNote", offer.trialDays) : C("plan.cheaperPerMonth"))
                            .font(.fox(.subheadline))
                            .foregroundStyle(Color.foxQuiet)
                    }
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(offer.price).font(.fox(.headline, .bold))
                    Text(C("plan.per", offer.period)).font(.fox(.subheadline)).foregroundStyle(Color.foxQuiet)
                }
            }
            .foregroundStyle(Color.foxInk)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 64)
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
        switch promise {
        case .sure: return C("paywall.trialNote", offer.trialDays - 1)
        case .ifAllowed: return C("paywall.trialNote.ask", offer.trialDays - 1)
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
                    await TrialReminder.schedule(trialDays: offer.trialDays, price: offer.price, period: offer.period)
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
            if await purchases.restore() {
                Haptics.success()
                onClose()
            } else {
                notice = Notice(title: C("paywall.restore.none.title"), message: C("paywall.restore.none.message"))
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

/// Erinnerung am Tag vor der ersten Abbuchung, wie auf der Bezahlseite zugesagt.
enum TrialReminder {
    static let id = "kids.trialEnds"

    static func schedule(trialDays: Int, price: String, period: String) async {
        guard trialDays > 1, await Reminders.requestPermission() else { return }
        await Reminders.scheduleOnce(id: id, afterDays: trialDays - 1, hour: 10, title: T("trial.title"), body: T("trial.body", price, period))
    }
}
