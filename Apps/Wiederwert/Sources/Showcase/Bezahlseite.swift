import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

// Bezahlseite der neuen Oberfläche (H6, 25.12.2026). Gleiche Regeln wie im Kern: großer Preis = abgebuchter Betrag, Schließen immer da,
// Kündigung erklärt, kein zweites Angebot. Käufe laufen über `core.purchases`. Alte Oberfläche: Seite des Kerns, unverändert.

/// Wurzel der App in der neuen Oberfläche: derselbe Ablauf wie `CoreRoot` beim Einstieg „gleich fotografieren“, mit eigener Bezahlseite.
struct ShowcaseRoot<Main: View>: View {
    let questions: [OnboardingQuestion]
    let finishTitle: String
    let onAnswers: (OnboardingAnswers) -> Void
    @ViewBuilder let main: () -> Main

    @Environment(CoreServices.self) private var core
    /// Stand des Einstiegs, gespeichert vom Kern: 0 = Fragen, 2 = Hauptbereich.
    @AppStorage(DataReset.stageOfCore) private var stage = 0
    @State private var answers = OnboardingStore.load()

    var body: some View {
        @Bindable var core = core
        Group {
            if stage == 0 {
                OnboardingFlow(questions: questions, minimumAge: core.config.minimumAge, initial: OnboardingStore.load(), finishTitle: finishTitle) { result in
                    answers = result
                    OnboardingStore.save(result)
                    onAnswers(result)
                    core.wantsImmediateScan = true
                    WWMotion.change { stage = 2 }
                }
            } else {
                main()
            }
        }
        .transition(.opacity)
        .tint(core.config.theme.accent)
        .environment(\.theme, core.config.theme)
        .fullScreenCover(isPresented: $core.isPaywallPresented) {
            Bezahlseite { core.isPaywallPresented = false }
                .shotFrame()
                .environment(\.theme, core.config.theme)
                .environment(core)
        }
    }
}

/// Ein Abo, so wie es auf der Bezahlseite steht: Preis von Apple, nur bei automatischen Bildschirmfotos ein Beispielpreis.
struct PayPlan: Identifiable {
    let id: String
    let yearly: Bool
    /// Betrag, den Apple abbucht.
    let price: String
    let trialDays: Int
    /// Jahrespreis durch zwölf; nur, wenn er unter dem Monatspreis liegt.
    var perMonth: String? = nil
    let product: Product?

    var title: String { T(yearly ? "pay.year" : "pay.month") }
    var period: String { T(yearly ? "pay.peryear" : "pay.permonth") }

    /// Jahresabo zuerst (vorausgewählt), dann das Monatsabo. Leer, solange Apple keine Preise geliefert hat.
    @MainActor
    static func all(_ purchases: Purchases) -> [PayPlan] {
        if showsSamples(purchases) { return samples(purchases.config) }
        var list: [PayPlan] = []
        if let year = purchases.yearly {
            let cheaper = purchases.monthly.map { year.price / 12 < $0.price } ?? false
            list.append(PayPlan(id: year.id, yearly: true, price: year.textPrice, trialDays: purchases.trialDays(for: year),
                                perMonth: cheaper ? Money.store(year.price / 12, style: year.priceFormatStyle) : nil, product: year))
        }
        if let month = purchases.monthly {
            list.append(PayPlan(id: month.id, yearly: false, price: month.textPrice, trialDays: purchases.trialDays(for: month), product: month))
        }
        return list
    }

    static func samples(_ config: SubscriptionConfig) -> [PayPlan] {
        func money(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppLanguage.locale)) }
        let cheaper = config.sampleYearlyPrice / 12 < config.sampleMonthlyPrice
        return [
            PayPlan(id: config.yearlyID, yearly: true, price: money(config.sampleYearlyPrice), trialDays: config.trialDays,
                    perMonth: cheaper ? money(config.sampleYearlyPrice / 12) : nil, product: nil),
            PayPlan(id: config.monthlyID ?? "month", yearly: false, price: money(config.sampleMonthlyPrice), trialDays: 0, product: nil),
        ]
    }

    /// Beispielpreise nur im Debug-Bau und nur für Bildschirmfotos, nie in der App aus dem App Store.
    @MainActor
    private static func showsSamples(_ purchases: Purchases) -> Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        return purchases.products.isEmpty || purchases.products.contains { $0.priceFormatStyle.currencyCode != "EUR" }
        #else
        return false
        #endif
    }

    /// Tag der ersten Abbuchung.
    func firstCharge(from today: Date) -> Date { Calendar.app.date(byAdding: .day, value: trialDays, to: today) ?? today }

    /// Tag des Tests, an dem die Erinnerung kommt; `nil`, wenn es nichts zu erinnern gibt.
    var reminderDay: Int? { trialDays > 1 ? Reminders.trialReminderDay(trialDays: trialDays) : nil }

    // MARK: Wortlaut (reine Regel, testbar)

    var buttonTitle: String { trialDays > 0 ? T("pay.cta.trial", trialDays) : T(yearly ? "pay.cta.plain" : "pay.cta.start") }
    var buttonDetail: String { trialDays > 0 ? T("pay.cta.then", price, period) : price + " " + period }

    /// Erste Abbuchung mit Tag und Betrag, Verlängerung und Kündigung.
    func terms(today: Date) -> String {
        let first: String
        if trialDays > 0 {
            let day = firstCharge(from: today).local(.dateTime.day().month(.abbreviated))
            first = T("pay.line.trial", day, price)
        } else {
            first = T(yearly ? "pay.line.nowYear" : "pay.line.now", price)
        }
        return first + " " + T("pay.cancel")
    }
}

/// Beispielfotos aus `Resources/Samples`, einmal gelesen.
@MainActor
enum SamplePhoto {
    private static var loaded: [String: Data] = [:]

    static func data(_ name: String) -> Data? {
        if let known = loaded[name] { return known }
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg"), let data = try? Data(contentsOf: url) else { return nil }
        loaded[name] = data
        return data
    }
}

struct Bezahlseite: View {
    let onClose: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \ClosetItem.createdAt, order: .reverse) private var items: [ClosetItem]
    /// `-shotPlan month` (nur Belegbilder): gleich mit dem Monatsabo.
    @State private var picked: String? = nil
    @State private var buying = false
    @State private var restoring = false
    @State private var message: Message?
    @State private var promise: Reminders.Promise = .ifAllowed

    private struct Message: Identifiable {
        let id = UUID()
        let title: String
        let text: String
    }

    private var large: Bool { typeSize.isAccessibilitySize }
    /// Auf dem kleinsten iPhone und bei sehr großer Schrift zählen die Preise, nicht die Fotos.
    private var showsPhotos: Bool { !large && !PhoneSize.isNarrow }

    var body: some View {
        let style = SurfaceStyle.current
        let plans = PayPlan.all(core.purchases)
        let plan = plans.first { $0.id == picked } ?? (UserDefaults.standard.string(forKey: "shotPlan") == "month" && picked == nil ? plans.last : plans.first)
        FoldPage(range: showsPhotos ? 66...116 : 0...0, top: 6) {
            if showsPhotos { photos.padding(.horizontal, 12) }
        } fold: {
            VStack(alignment: .leading, spacing: 0) {
                Balanced {
                    Text(core.paywall.headline)
                        .font(PhoneSize.isShort && !large ? .system(size: 24, weight: .semibold) : .title.weight(.semibold))
                        .foregroundStyle(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityAddTraits(.isHeader)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.top, showsPhotos ? 20 : 4)
                planList(plans, picked: plan).padding(.top, PhoneSize.isShort ? 14 : 18)
                limits.padding(.top, PhoneSize.isShort ? 14 : 16)
                if let plan, let day = plan.reminderDay, promise != .none {
                    Text(promise == .sure ? T("core.paywall.trialNote", day) : T("pay.remind", day))
                        .font(.footnote).foregroundStyle(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        } rest: {
            // Sehr große Schrift: Fest unten bleibt nur der Knopf, das Kleingedruckte rollt mit.
            if large { smallPrint(plan).padding(.horizontal, 20).padding(.bottom, 16) }
        }
        .pageGround()
        .safeAreaInset(edge: .top, spacing: 0) { bar }
        .safeAreaInset(edge: .bottom, spacing: 0) { foot(plan) }
        .task { await core.purchases.loadProducts() }
        .task { promise = await Reminders.promise() }
        .onChange(of: core.purchases.hasAccess) { _, open in if open { onClose() } }
        .alert(item: $message) { note in
            Alert(title: Text(note.title), message: Text(note.text), dismissButton: .cancel(Text(T("ww.window.ok"))))
        }
    }

    // MARK: Kopf

    private var bar: some View {
        let style = SurfaceStyle.current
        return HStack {
            Button(action: onClose) { RoundIcon(systemImage: "xmark", onPage: true) }
                .accessibilityLabel(T("common.close"))
                .accessibilityIdentifier("closePaywall")
            Spacer(minLength: 12)
            Button { Task { await restore() } } label: {
                Text(T("pay.restore")).font(.subheadline.weight(.medium)).foregroundStyle(style.primaryText.color)
                    .lineLimit(2).multilineTextAlignment(.trailing)
                    .frame(minHeight: 44).contentShape(Rectangle())
            }
            .disabled(restoring)
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .padding(.leading, 16).padding(.trailing, 20)
        .padding(.top, 3).padding(.bottom, 6)
        .background(style.background.color.ignoresSafeArea(edges: .top))
    }

    /// Drei Teile mit ihren Preisen: die eigenen, sobald es drei gibt, sonst Beispiele.
    private var photos: some View {
        let own = Array(items.lazy.filter { Selling.stackPrice(of: $0) != nil && $0.photo != nil }.prefix(3))
            .map { (data: $0.photo, price: Money.exact(Selling.stackPrice(of: $0)?.price ?? 0, currency: $0.analysis?.price.normalized.currency ?? "EUR")) }
        let examples: [(name: String, price: Double)] = [("demo-photo", 30), ("sample-5", 40), ("sample-2", 45)]
        let samples = examples.map { (data: SamplePhoto.data($0.name), price: Money.format($0.price)) }
        let shown = own.count == 3 ? own : samples
        return HStack(spacing: 7) {
            ForEach(Array(shown.enumerated()), id: \.offset) { _, tile in
                PhotoCorner(data: tile.data, label: tile.price, kind: .pay)
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: Tarife

    @ViewBuilder
    private func planList(_ plans: [PayPlan], picked: PayPlan?) -> some View {
        let style = SurfaceStyle.current
        if plans.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                if core.purchases.loadFailed {
                    Text(T("pay.unavailable")).font(.body).foregroundStyle(style.secondaryText.color).fixedSize(horizontal: false, vertical: true)
                    QuietPill(label: T("core.common.retry")) { Task { await core.purchases.reloadProducts() } }
                    if core.purchases.canUseDeveloperUnlock {
                        Button(T("pay.dev")) { core.purchases.setDeveloperUnlock(true) }
                            .font(.footnote).foregroundStyle(style.secondaryText.color).frame(minHeight: 44)
                    }
                } else {
                    ProgressView()
                }
            }
            .frame(maxWidth: .infinity, minHeight: 147, alignment: .leading)
        } else {
            VStack(spacing: 8) {
                ForEach(plans) { plan in
                    let on = plan.id == picked?.id
                    Button {
                        Haptics.tick()
                        self.picked = plan.id
                    } label: { planRow(plan, on: on) }
                        .buttonStyle(.plain)
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(on ? .isSelected : [])
                        .accessibilityIdentifier(plan.yearly ? "planYear" : "planMonth")
                }
            }
        }
    }

    private func planRow(_ plan: PayPlan, on: Bool) -> some View {
        let style = SurfaceStyle.current
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .center, spacing: 12))
        let height: CGFloat = PhoneSize.isShort ? (plan.yearly ? 64 : 56) : (on ? 72 : 67)
        return layout {
            VStack(alignment: .leading, spacing: 0) {
                Text(plan.title).font(.body.weight(.semibold)).foregroundStyle(style.primaryText.color)
                if plan.trialDays > 0 || plan.perMonth != nil {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        if plan.trialDays > 0 {
                            Text(T("pay.trialdays", plan.trialDays)).fontWeight(.semibold).foregroundStyle(style.accentText.color)
                        }
                        if let month = plan.perMonth, !PhoneSize.isNarrow, !large {
                            Text(T("pay.equals", month)).foregroundStyle(style.secondaryText.color)
                        }
                    }
                    .font(.footnote)
                }
            }
            if !large { Spacer(minLength: 4) }
            VStack(alignment: large ? .leading : .trailing, spacing: 0) {
                Text(plan.price).font(.title3.weight(.semibold)).foregroundStyle(style.primaryText.color)
                Text(plan.period).font(.footnote).foregroundStyle(style.secondaryTextOnTint.color)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.horizontal, 18).padding(.vertical, large ? 12 : 4)
        .frame(maxWidth: .infinity, minHeight: height, alignment: .leading)
        .background(on ? style.background.color : style.secondaryButtonFill.color, in: shape)
        .overlay(shape.strokeBorder(on ? style.primaryText.color : Color.clear, lineWidth: 2))
        .contentShape(shape)
    }

    // MARK: Was gilt

    /// Drei Zeilen: ohne Abo, in der Testzeit, mit Abo. Zahlen nur aus `FairCap` und dem Gratis-Zähler der Konfiguration.
    private var limits: some View {
        VStack(spacing: 0) {
            limit(T("pay.free"), T("pay.free.v", core.config.freeScans))
            limit(T("pay.trial"), T("pay.trial.v", FairCap.trialDaily))
            limit(T("pay.sub"), T("pay.sub.v", FairCap.subscriptionDaily, FairCap.subscriptionMonthly))
        }
    }

    private func limit(_ title: String, _ value: String) -> some View {
        let style = SurfaceStyle.current
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return layout {
            Text(title).foregroundStyle(style.secondaryText.color)
            if !large { Spacer(minLength: 0) }
            Text(value).foregroundStyle(style.primaryText.color).multilineTextAlignment(large ? .leading : .trailing)
        }
        .font(.subheadline)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: PhoneSize.isShort ? 27 : 30, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: Fuß

    private func foot(_ plan: PayPlan?) -> some View {
        let style = SurfaceStyle.current
        return BottomArea {
            VStack(spacing: 0) {
                Button { Task { await buy(plan) } } label: {
                    if buying {
                        ProgressView().tint(style.primaryButtonText.color)
                    } else {
                        VStack(spacing: 0) {
                            Text(plan?.buttonTitle ?? T("pay.cta.plain")).font(.body.weight(.semibold))
                            if let plan { Text(plan.buttonDetail).font(.footnote).fontWeight(.regular) }
                        }
                        .lineLimit(2)
                    }
                }
                .buttonStyle(SurfacePrimaryButtonStyle())
                .disabled(plan == nil || buying)
                .accessibilityIdentifier("buyPlan")
                // Die Tippfläche der Links reicht unter die Schrift; dort ist nur der Balken des iPhones.
                if !large { smallPrint(plan).padding(.bottom, PhoneSize.hasHomeBar ? -13 : -12) }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    /// Erste Abbuchung, Verlängerung, Kündigung und die Links.
    private func smallPrint(_ plan: PayPlan?) -> some View {
        let side: HorizontalAlignment = large ? .leading : .center
        return VStack(alignment: side, spacing: 0) {
            if let plan {
                Text(plan.terms(today: CoreClock.now))
                    .font(.footnote).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                    .multilineTextAlignment(large ? .leading : .center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 10)
            }
            let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 28))
            layout {
                link(T("pay.terms"), core.config.legal.terms)
                link(T("pay.privacy"), core.config.legal.privacy)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private func link(_ title: String, _ url: URL) -> some View {
        // Feste Seiten: Nutzungsbedingungen (Apple) und Datenschutz (legal), ohne Daten in der Adresse.
        Button { openURL(url) } label: {
            Text(title).font(.footnote).underline().foregroundStyle(SurfaceStyle.current.primaryText.color)
                .lineLimit(1).frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Kauf

    private func buy(_ plan: PayPlan?) async {
        guard let plan, let product = plan.product else { return }
        buying = true
        defer { buying = false }
        do {
            switch try await core.purchases.purchase(product) {
            case .active:
                if let day = plan.reminderDay, let date = Calendar.app.date(byAdding: .day, value: day, to: Date()), await Reminders.requestPermission() {
                    await Reminders.scheduleOnce(id: "core.trial", at: date, title: core.config.displayName, body: T("core.trial.notification"))
                }
                onClose()
            case .pending:
                message = Message(title: T("pay.pending.title"), text: T("pay.pending.message"))
            case .cancelled:
                break
            }
        } catch {
            message = Message(title: T("pay.error.title"), text: error.localizedDescription)
        }
    }

    private func restore() async {
        restoring = true
        defer { restoring = false }
        if let note = Self.restoreNote(await core.purchases.restorePurchases()) { message = Message(title: note.title, text: note.text) }
    }

    /// Hinweis nach „Käufe wiederherstellen“. Nur wenn Apple geantwortet hat, heißt es „kein Abo gefunden“; ohne Verbindung ist es offen.
    static func restoreNote(_ outcome: Purchases.RestoreOutcome) -> (title: String, text: String)? {
        switch outcome {
        case .restored, .cancelled: return nil
        case .notFound: return (T("pay.restore.none.title"), T("pay.restore.none.message"))
        case .unreachable: return (T("pay.restore"), CoreText.current("paywall.restore.unreachable"))
        }
    }
}
