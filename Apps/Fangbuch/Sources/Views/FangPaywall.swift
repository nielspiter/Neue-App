import SwiftUI
import SwiftData
import PhotoCore

/// Bezahlseite: der letzte eigene freigestellte Fang (sonst ein beschriftetes Beispiel) am Lineal, daneben Art und Länge, ein Satz, zwei
/// Preise, ein Knopf und darunter, was abgebucht wird. Ohne Antwort von Apple gibt es keinen Preis und keinen Kauf. Bei großer Schrift stehen die Preise gleich
/// unter der Überschrift, das Bild entfällt.
struct FangPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: Notice?

    private struct Notice: Identifiable {
        let id = UUID()
        let title: String
        let text: String
    }

    private var purchases: Purchases { core.purchases }
    private var large: Bool { typeSize.isAccessibilitySize }

    /// Der neueste eigene Fang mit freigestelltem Bild und Länge (reine Logik, getestet).
    nonisolated static func shown(_ catches: [Catch]) -> Catch? {
        catches.filter { $0.cutout != nil && $0.lengthCm > 0 }.max { $0.date < $1.date }
    }

    var body: some View {
        let plans = FangPlan.all(purchases)
        let selected = plans.first { $0.id == selectedID } ?? plans.first
        Group {
            if large {
                ScrollView { largePage(plans, selected) }
            } else {
                // Beide Preise, Knopf und Bedingungen stehen immer ganz da: Wird es eng, fällt zuerst das Bild weg, dann rollt alles.
                ViewThatFits(in: .vertical) {
                    page(plans, selected, withPicture: true)
                    page(plans, selected, withPicture: false)
                    ScrollView { page(plans, selected, withPicture: false) }
                }
            }
        }
        .background(FangStyle.paper.ignoresSafeArea())
        .task { await purchases.loadProducts() }
        .onChange(of: purchases.hasAccess) { _, hasAccess in if hasAccess { onClose() } }
        .alert(item: $notice) { notice in
            Alert(title: Text(notice.title), message: Text(notice.text), dismissButton: .cancel(Text(T("common.close"))))
        }
    }

    private func page(_ plans: [FangPlan], _ selected: FangPlan?, withPicture: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            FangHeader(closing: "", action: onClose)
            if withPicture { hero.padding(.top, 2) }
            VStack(alignment: .leading, spacing: 0) {
                title.padding(.top, 18)
                promise.padding(.top, 8)
                planList(plans, selected).padding(.top, 18)
                Spacer(minLength: 14)
                buyButton(selected)
                charge(selected).padding(.top, 10)
                links
            }
            .padding(.horizontal, FangStyle.gutter)
        }
        .padding(.bottom, 4)
    }

    /// Große Schrift: Überschrift, Preise und Knopf zuerst, alles rollt.
    private func largePage(_ plans: [FangPlan], _ selected: FangPlan?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            FangHeader(closing: "", action: onClose)
            VStack(alignment: .leading, spacing: 0) {
                title.padding(.top, 4)
                planList(plans, selected).padding(.top, 14)
                charge(selected).padding(.top, 14)
                buyButton(selected).padding(.top, 16)
                promise.padding(.top, 20)
                links.padding(.top, 14)
            }
            .padding(.horizontal, FangStyle.gutter)
        }
        .padding(.bottom, 24)
    }

    // MARK: Bild

    @ViewBuilder private var hero: some View {
        if let own = Self.shown(catches) {
            stage(.of(own), length: own.lengthCm, range: Self.range(own.lengthInfo), measured: own.measured, name: own.displaySpecies)
        } else {
            stage(ExampleCatch.picture, length: ExampleCatch.lengthCm, range: ExampleCatch.range, measured: false,
                  name: T("hero.example.named", ExampleCatch.species.title))
        }
    }

    private static func range(_ info: LengthInfo) -> ClosedRange<Double>? {
        if case .estimated(let low, _, let high) = info, low < high { return low...high }
        return nil
    }

    /// Der Fisch am Lineal, rechts daneben, was die App dazu sagt: Art, Länge und woher die Länge kommt.
    private func stage(_ picture: FishPicture, length: Double, range: ClosedRange<Double>?, measured: Bool, name: String) -> some View {
        let top = TapeMath.roomy(length: length, high: range?.upperBound ?? 0)
        let end = CGFloat(TapeMath.position(max(length, range?.upperBound ?? 0), max: top))
        return VStack(spacing: 12) {
            MeasureTape(top: top, length: length, range: range)
            FishOnTape(picture: picture, length: length, top: top)
                .frame(minHeight: 88, alignment: .top)
                .overlay {
                    GeometryReader { geo in
                        let left = FangStyle.gutter + (geo.size.width - FangStyle.gutter * 2) * end + 14
                        VStack(alignment: .leading, spacing: 2) {
                            Text(name).font(FangStyle.font(17, .semibold)).lineLimit(2).minimumScaleFactor(0.6)
                            Text(CatchTable.lengthText(lengthCm: length, measured: measured))
                                .font(FangStyle.font(17)).monospacedDigit().lineLimit(1)
                            Text(measured ? T("length.measured.word") : T("measure.fromPhoto"))
                                .font(FangStyle.font(13)).foregroundStyle(FangStyle.sub).lineLimit(2).minimumScaleFactor(0.8)
                        }
                        .foregroundStyle(FangStyle.ink)
                        .frame(width: max(geo.size.width - FangStyle.gutter - left, 0), height: geo.size.height, alignment: .leading)
                        .offset(x: left)
                    }
                }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Worte und Preise

    private var title: some View {
        Text(T("paywall.headline"))
            .font(FangStyle.font(28, .semibold))
            .foregroundStyle(FangStyle.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    /// Ehrlich (faire Obergrenze, `FairCap`): die Grenze steht da, und was ohne Abo gratis bleibt.
    private var promise: some View {
        Text(T("paywall.sub", FairCap.subscriptionDaily, FairCap.subscriptionMonthly))
            .font(FangStyle.font(17))
            .foregroundStyle(FangStyle.sub)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private func planList(_ plans: [FangPlan], _ selected: FangPlan?) -> some View {
        if !plans.isEmpty {
            VStack(spacing: 10) {
                ForEach(plans) { plan in
                    PlanCard(plan: plan, isOn: plan.id == selected?.id) { selectedID = plan.id }
                }
            }
        } else if purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity, minHeight: 146)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text(CoreText.current("paywall.unavailable"))
                    .font(FangStyle.font(17))
                    .foregroundStyle(FangStyle.ink)
                    .fixedSize(horizontal: false, vertical: true)
                FangLink(title: CoreText.current("common.retry")) { Task { await purchases.reloadProducts() } }
                if purchases.canUseDeveloperUnlock {
                    FangLink(title: CoreText.current("paywall.devUnlock")) { purchases.setDeveloperUnlock(true) }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func buyButton(_ plan: FangPlan?) -> some View {
        Button { Task { await buy(plan) } } label: {
            if isBuying {
                ProgressView().tint(FangStyle.onChartreuse)
            } else {
                Text(plan?.button(short: large) ?? CoreText.current("paywall.cta.start"))
            }
        }
        .buttonStyle(FangPrimaryButtonStyle())
        .disabled(plan == nil || isBuying)
    }

    @ViewBuilder private func charge(_ plan: FangPlan?) -> some View {
        if let plan {
            VStack(alignment: large ? .leading : .center, spacing: 4) {
                Text(plan.charge).font(FangStyle.font(large ? 17 : 13))
                if FangPlan.showsSamples { Text(CoreText.current("paywall.fine.sample")).font(FangStyle.axis(11)) }
            }
            .foregroundStyle(FangStyle.sub)
            .multilineTextAlignment(large ? .leading : .center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: large ? .leading : .center)
        }
    }

    private var links: some View {
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 20))
        return layout {
            link(T("pay.restore")) { Task { await restore() } }
            link(CoreText.current("paywall.terms")) { openURL(core.config.legal.terms) }
            link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) }
        }
        .frame(maxWidth: .infinity, alignment: large ? .leading : .center)
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(FangStyle.font(13))
                .foregroundStyle(FangStyle.sub)
                .lineLimit(large ? nil : 1)
                .minimumScaleFactor(0.75)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Kauf

    private func buy(_ plan: FangPlan?) async {
        guard let plan, let product = plan.product, !isBuying else { return }
        isBuying = true
        defer { isBuying = false }
        do {
            switch try await purchases.purchase(product) {
            case .active:
                Haptics.success()
                if plan.trialDays > 1, await Reminders.requestPermission() {
                    // Kennung wie im Kern: Es gibt nie zwei Erinnerungen an denselben Gratis-Test.
                    await Reminders.scheduleOnce(id: "core.trial", afterDays: Reminders.trialReminderDay(trialDays: plan.trialDays),
                                                 title: core.config.displayName, body: CoreText.current("trial.notification"))
                }
                onClose()
            case .pending:
                notice = Notice(title: CoreText.current("paywall.pending.title"), text: CoreText.current("paywall.pending.message"))
            case .cancelled:
                break
            }
        } catch {
            notice = Notice(title: CoreText.current("paywall.error.title"), text: error.localizedDescription)
        }
    }

    private func restore() async {
        guard !isRestoring else { return }
        isRestoring = true
        defer { isRestoring = false }
        switch await purchases.restorePurchases() {
        case .restored:
            Haptics.success()
        case .cancelled:
            break
        case .notFound:
            notice = Notice(title: CoreText.current("paywall.restore.none.title"), text: CoreText.current("paywall.restore.none.message"))
        case .unreachable:
            notice = Notice(title: CoreText.current("paywall.error.title"), text: CoreText.current("paywall.restore.unreachable"))
        }
    }
}

/// Preiskarte: Kreis, Preis mit Laufzeit, darunter die Umrechnung. Gewählt mit Petrol-Rand auf heller Tönung.
private struct PlanCard: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: FangPlan
    let isOn: Bool
    let select: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
        Button {
            Haptics.tick()
            select()
        } label: {
            HStack(spacing: 14) {
                radio
                VStack(alignment: .leading, spacing: 0) {
                    Text(plan.title).font(FangStyle.font(17, .semibold)).foregroundStyle(FangStyle.ink)
                    Text(plan.detail).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 68, alignment: .leading)
            .background(shape.fill(isOn ? FangStyle.petrolSoft : FangStyle.paper))
            .overlay(shape.strokeBorder(isOn ? FangStyle.chartreuse : FangStyle.hairline, lineWidth: isOn ? 2 : 1))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private var radio: some View {
        Circle()
            .strokeBorder(isOn ? FangStyle.chartreuse : FangStyle.tick, lineWidth: isOn ? 7 : 1.5)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }
}
