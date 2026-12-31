import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

// Bezahlseite der neuen Oberfläche (H6, 25.12.2026). Gleiche Regeln wie im Kern: großer Preis = abgebuchter Betrag, Schließen immer da,
// Kündigung erklärt, kein zweites Angebot. Käufe laufen über `core.purchases`. Alte Oberfläche: auf großen iPhones in normaler Schrift
// die Seite des Kerns, unverändert; auf dem kleinen iPhone und in sehr großer Schrift diese hier (`AppPaywall`).

/// Wurzel der App: derselbe Ablauf wie die des Kerns beim Einstieg „gleich fotografieren“, mit eigener Bezahlseite und einer Begrüßung,
/// die auch auf das kleine iPhone und in sehr große Schrift passt.
struct ShowcaseRoot<Main: View>: View {
    let questions: [OnboardingQuestion]
    let finishTitle: String
    let onAnswers: (OnboardingAnswers) -> Void
    @ViewBuilder let main: () -> Main

    @Environment(CoreServices.self) private var core
    /// Stand des Einstiegs, gespeichert vom Kern: 0 = Fragen, 2 = Hauptbereich.
    @AppStorage(DataReset.stageOfCore) private var stage = 0
    @State private var answers = OnboardingStore.load()
    /// Die eigene Begrüßung ist durch: Der Fragebogen beginnt dann bei der ersten Frage.
    @State private var welcomed = false
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Kleines iPhone oder sehr große Schrift, und der Fragebogen steht noch ganz am Anfang.
    private var showsOwnWelcome: Bool {
        guard PhoneSize.isShort || typeSize.isAccessibilitySize, !welcomed else { return false }
        return UserDefaults.standard.integer(forKey: DataReset.questionOfCore) == 0 && UserDefaults.standard.integer(forKey: "shotQuestion") == 0
    }

    var body: some View {
        @Bindable var core = core
        Group {
            if stage == 0, showsOwnWelcome, let first = questions.first, case .showcase(_, let lines, let note) = first.kind {
                WelcomePage(title: first.title, subtitle: first.subtitle, lines: lines, note: note) {
                    WWMotion.change { welcomed = true }
                }
            } else if stage == 0 {
                OnboardingFlow(questions: welcomed ? Array(questions.dropFirst()) : questions, minimumAge: core.config.minimumAge, initial: OnboardingStore.load(), finishTitle: finishTitle) { result in
                    answers = result
                    OnboardingStore.save(result)
                    onAnswers(result)
                    core.wantsImmediateScan = true
                    welcomed = false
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
            AppPaywall { core.isPaywallPresented = false }
                .shotFrame()
                .environment(\.theme, core.config.theme)
                .environment(core)
        }
    }
}

/// Bezahlseite der App. Neue Oberfläche immer die eigene. Alte Oberfläche: die gemeinsame Seite des Kerns, nur auf dem kleinen iPhone
/// (SE: 647 Punkte ohne Statuszeile) und in sehr großer Schrift die eigene: Beide Abos und der Knopf sind dort ohne Rollen zu sehen.
struct AppPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if NewSurface.isOn || PhoneSize.isShort || typeSize.isAccessibilitySize {
            Bezahlseite(onClose: onClose)
        } else {
            PaywallView(content: core.paywall, onClose: onClose)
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

    /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
    var renewalLine: String {
        let span: String = CoreText.current(yearly ? "period.year" : "period.month")
        let amount: String = String(format: CoreText.current(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, span)
        return T("paywall.renewsLine", amount)
    }

    /// Tag der ersten Abbuchung.
    func firstCharge(from today: Date) -> Date { Calendar.app.date(byAdding: .day, value: trialDays, to: today) ?? today }

    /// Tag des Tests, an dem die Erinnerung kommt; `nil`, wenn es nichts zu erinnern gibt.
    var reminderDay: Int? { trialDays > 1 ? Reminders.trialReminderDay(trialDays: trialDays) : nil }

    // MARK: Wortlaut (reine Regel, testbar)

    /// Zwei Zeilen für sehr große Schrift: der volle Preis, darunter Name und Gratis-Tage.
    var priceLine: String { price + " " + period }
    var shortDetail: String { trialDays > 0 ? title + ", " + T("pay.trialdays", trialDays) : title }

    var buttonTitle: String { trialDays > 0 ? T("pay.cta.trial", trialDays) : T(yearly ? "pay.cta.plain" : "pay.cta.start") }
    var buttonDetail: String { trialDays > 0 ? T("pay.cta.then", price, period) : priceLine }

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
    @Environment(\.theme) private var theme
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
    /// Auf dem kleinsten iPhone zählen die Preise, nicht die Fotos.
    private var showsPhotos: Bool { !PhoneSize.isNarrow }
    /// Alte Oberfläche: der Akzent der App, damit die Seite zum Rest passt.
    private var accent: Color { NewSurface.isOn ? SurfaceStyle.current.accentText.color : theme.accent }

    var body: some View {
        let plans = PayPlan.all(core.purchases)
        let plan = plans.first { $0.id == picked } ?? (UserDefaults.standard.string(forKey: "shotPlan") == "month" && picked == nil ? plans.last : plans.first)
        Group {
            if large { largePage(plans, plan) } else { page(plans, plan) }
        }
        .background(SurfaceStyle.current.background.color.ignoresSafeArea())
        .task { await core.purchases.loadProducts() }
        .task { promise = await Reminders.promise() }
        .onChange(of: core.purchases.hasAccess) { _, open in if open { onClose() } }
        .alert(item: $message) { note in
            Alert(title: Text(note.title), message: Text(note.text), dismissButton: .cancel(Text(T("ww.window.ok"))))
        }
    }

    private func page(_ plans: [PayPlan], _ plan: PayPlan?) -> some View {
        FoldPage(range: showsPhotos ? 66...116 : 0...0, top: 6) {
            if showsPhotos { photos.padding(.horizontal, 12) }
        } fold: {
            VStack(alignment: .leading, spacing: 0) {
                headline(PhoneSize.isShort ? .system(size: 24, weight: .semibold) : .title.weight(.semibold))
                    .padding(.top, showsPhotos ? 20 : 4)
                planList(plans, picked: plan).padding(.top, PhoneSize.isShort ? 14 : 18)
                limits.padding(.top, PhoneSize.isShort ? 14 : 16)
                reminder(plan).padding(.top, 8)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        } rest: {
            EmptyView()
        }
        .safeAreaInset(edge: .top, spacing: 0) { bar }
        .safeAreaInset(edge: .bottom, spacing: 0) { foot(plan) }
    }

    /// Sehr große Schrift: Titel, beide Abos und der Knopf stehen fest, dazwischen rollt der Rest in ganzen Blöcken.
    private func largePage(_ plans: [PayPlan], _ plan: PayPlan?) -> some View {
        VStack(spacing: 0) {
            bar.fixedSize(horizontal: false, vertical: true)
            headline(.title2.weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.bottom, 4)
            WholeBlocksScroll {
                Group {
                    if let plan { terms(plan).padding(.top, 8) }
                    limitRows.padding(.top, 12)
                    reminder(plan).padding(.top, 12)
                    links.padding(.vertical, 12)
                }
                .padding(.horizontal, 20)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
            VStack(spacing: 0) {
                Rectangle().fill(SurfaceStyle.current.cardBorder.color).frame(height: 1)
                planList(plans, picked: plan).padding(.top, 10)
                buyButton(plan).padding(.top, 10)
                // Betrag und Verlängerung bleiben fest am Knopf, die ganzen Bedingungen rollen.
                if let plan {
                    Text(plan.renewalLine)
                        .font(.footnote).foregroundStyle(SurfaceStyle.current.primaryText.color)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                        .accessibilityIdentifier("paywall.renewal")
                        .padding(.top, 6)
                }
            }
            // Der Fuß bekommt immer seine volle Höhe, nur der Text darüber rollt.
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, 20)
            .padding(.bottom, PhoneSize.hasHomeBar ? 0 : 12)
        }
    }

    /// Höchstens 34 bzw. 38 pt: Größer bräche iOS lange Wörter mitten im Wort um.
    private func headline(_ font: Font) -> some View {
        Balanced {
            Text(core.paywall.headline)
                .font(font)
                .foregroundStyle(SurfaceStyle.current.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityAddTraits(.isHeader)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    @ViewBuilder
    private func reminder(_ plan: PayPlan?) -> some View {
        if let plan, let day = plan.reminderDay, promise != .none {
            Text(promise == .sure ? T("core.paywall.trialNote", day) : T("pay.remind", day))
                .font(.footnote).foregroundStyle(SurfaceStyle.current.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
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
        let height: CGFloat = PhoneSize.isShort ? (plan.yearly ? 64 : 56) : (on ? 72 : 67)
        return Group {
            if large {
                // Der volle Preis, darunter Name und Gratis-Tage in einer Zeile: So passen beide Abos und der Knopf auf jedes iPhone.
                VStack(alignment: .leading, spacing: 0) {
                    Text(plan.priceLine).font(.body.weight(.semibold)).foregroundStyle(style.primaryText.color)
                    Text(plan.shortDetail).font(.footnote).foregroundStyle(style.secondaryTextOnTint.color)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            } else {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(plan.title).font(.body.weight(.semibold)).foregroundStyle(style.primaryText.color)
                        if plan.trialDays > 0 || plan.perMonth != nil {
                            HStack(alignment: .firstTextBaseline, spacing: 10) {
                                if plan.trialDays > 0 {
                                    Text(T("pay.trialdays", plan.trialDays)).fontWeight(.semibold).foregroundStyle(accent)
                                }
                                if let month = plan.perMonth, !PhoneSize.isNarrow {
                                    Text(T("pay.equals", month)).foregroundStyle(style.secondaryText.color)
                                }
                            }
                            .font(.footnote)
                        }
                    }
                    Spacer(minLength: 4)
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(plan.price).font(.title3.weight(.semibold)).foregroundStyle(style.primaryText.color)
                        Text(plan.period).font(.footnote).foregroundStyle(style.secondaryTextOnTint.color)
                    }
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 18).padding(.vertical, large ? 7 : 4)
        .frame(maxWidth: .infinity, minHeight: height, alignment: .leading)
        .background(on ? style.background.color : style.secondaryButtonFill.color, in: shape)
        .overlay(shape.strokeBorder(on ? style.primaryText.color : Color.clear, lineWidth: 2))
        .contentShape(shape)
    }

    // MARK: Was gilt

    /// Drei Zeilen: ohne Abo, in der Testzeit, mit Abo. Zahlen nur aus `FairCap` und dem Gratis-Zähler der Konfiguration.
    private var limits: some View { VStack(spacing: 0) { limitRows } }

    @ViewBuilder
    private var limitRows: some View {
        limit(T("pay.free"), T("pay.free.v", core.config.freeScans))
        limit(T("pay.trial"), T("pay.trial.v", FairCap.trialDaily))
        limit(T("pay.sub"), T("pay.sub.v", FairCap.subscriptionDaily, FairCap.subscriptionMonthly))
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
        BottomArea {
            VStack(spacing: 0) {
                buyButton(plan)
                if let plan { terms(plan).padding(.top, 10) }
                // Die Tippfläche der Links reicht unter die Schrift; dort ist nur der Balken des iPhones.
                links.padding(.bottom, PhoneSize.hasHomeBar ? -13 : -12)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    /// Alte Oberfläche: Knopf des Kerns in der Farbe der App.
    @ViewBuilder
    private func buyButton(_ plan: PayPlan?) -> some View {
        let button = Button { Task { await buy(plan) } } label: {
            if buying {
                ProgressView().tint(NewSurface.isOn ? SurfaceStyle.current.primaryButtonText.color : theme.onAccent)
            } else {
                VStack(spacing: 0) {
                    Text(plan?.buttonTitle ?? T("pay.cta.plain")).font(.body.weight(.semibold))
                    if let plan { Text(plan.buttonDetail).font(.footnote).fontWeight(.regular) }
                }
                .lineLimit(2)
            }
        }
        .disabled(plan == nil || buying)
        .accessibilityIdentifier("buyPlan")
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        if NewSurface.isOn { button.buttonStyle(SurfacePrimaryButtonStyle()) } else { button.buttonStyle(.primary) }
    }

    /// Erste Abbuchung, Verlängerung und Kündigung.
    private func terms(_ plan: PayPlan) -> some View {
        Text(plan.terms(today: CoreClock.now))
            .font(.footnote).foregroundStyle(SurfaceStyle.current.secondaryText.color)
            .multilineTextAlignment(large ? .leading : .center)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var links: some View {
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 28))
        return layout {
            link(T("pay.terms"), core.config.legal.terms)
            link(T("pay.privacy"), core.config.legal.privacy)
        }
    }

    private func link(_ title: String, _ url: URL) -> some View {
        // Feste Seiten: Nutzungsbedingungen (Apple) und Datenschutz (legal), ohne Daten in der Adresse.
        Button { openURL(url) } label: {
            Text(title).font(.footnote).underline().foregroundStyle(SurfaceStyle.current.primaryText.color)
                .lineLimit(1).minimumScaleFactor(0.7).frame(minHeight: 44).contentShape(Rectangle())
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
