import SwiftUI
import PhotoCore

/// Bezahlseite: die Frage, die Plus beantwortet, ein beschriftetes Beispiel als Mondscheibe, zwei Preise, was dazukommt, was gratis bleibt
/// und was wann abgebucht wird. Ohne Antwort von Apple gibt es keinen Preis und keinen Kauf.
struct AspektaPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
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
    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let plans = AspektaPlan.all(purchases)
        let selected = plans.first { $0.id == selectedID } ?? plans.first
        Group {
            if big {
                ScrollView { bigPage(plans, selected) }
            } else {
                // Preise, Knopf und Bedingungen stehen immer ganz da: Wird es eng, wird zuerst die Scheibe kleiner, dann rollt der Text
                // darüber, und beide Preise samt Knopf bleiben unten stehen.
                ViewThatFits(in: .vertical) {
                    page(plans, selected, disc: 116)
                    page(plans, selected, disc: 100)
                    page(plans, selected, disc: 84)
                    page(plans, selected, disc: 64)
                    smallPage(plans, selected)
                }
            }
        }
        .background(Ink.sheet.ignoresSafeArea())
        .dynamicTypeSize(...InkFont.largest)
        .task { await purchases.loadProducts() }
        .onChange(of: purchases.hasAccess) { _, hasAccess in if hasAccess { onClose() } }
        .alert(item: $notice) { notice in
            Alert(title: Text(notice.title), message: Text(notice.text), dismissButton: .cancel(Text(CoreText.current("common.ok"))))
        }
    }

    private func page(_ plans: [AspektaPlan], _ selected: AspektaPlan?, disc: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            head()
            example(disc).padding(.top, 10)
            VStack(alignment: .leading, spacing: 0) {
                promise.padding(.top, 10)
                planList(plans, selected).padding(.top, 10)
                more.padding(.top, 8)
                charge(selected).padding(.top, 10)
                Spacer(minLength: 12)
                buyButton(selected)
                links
            }
            .padding(.horizontal, Ink.gutter)
        }
    }

    /// Kleines iPhone: Beide Preise und der Knopf stehen fest, darüber rollt der Rest.
    private func smallPage(_ plans: [AspektaPlan], _ selected: AspektaPlan?) -> some View {
        VStack(spacing: 0) {
            WholeBlocksScroll {
                head(size: 28)
                charge(selected).padding(.horizontal, Ink.gutter).padding(.top, 8)
                promise.padding(.horizontal, Ink.gutter).padding(.top, 8)
                example(64).padding(.top, 10)
                more.padding(.horizontal, Ink.gutter).padding(.top, 10).padding(.bottom, 16)
            }
            VStack(spacing: 0) {
                Hairline()
                VStack(spacing: 0) {
                    planList(plans, selected).padding(.top, 2)
                    buyButton(selected).padding(.top, 6)
                    // Tag der ersten Abbuchung und Verlängerung bleiben fest am Knopf, die ganzen Bedingungen rollen.
                    if let selected {
                        Text(selected.renewalLine())
                            .font(InkFont.small()).foregroundStyle(Ink.ink)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity)
                            .accessibilityIdentifier("paywall.renewal")
                            .padding(.top, 6)
                    }
                    links
                }
                .padding(.horizontal, Ink.gutter)
            }
        }
    }

    /// Große Schrift: Nutzen, Preise und Knopf zuerst, alles rollt.
    private func bigPage(_ plans: [AspektaPlan], _ selected: AspektaPlan?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Ein Satz Nutzen statt der Frage, sonst rutscht der Knopf aus dem ersten Bild.
            HStack(alignment: .top, spacing: 12) {
                Text(T("paywall.sub")).font(InkFont.title(20)).foregroundStyle(Ink.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityAddTraits(.isHeader)
                closeButton
            }
            .padding(.horizontal, Ink.gutter)
            .padding(.top, 8)
            VStack(alignment: .leading, spacing: 0) {
                planList(plans, selected).padding(.top, 8)
                buyButton(selected).padding(.top, 16)
                charge(selected).padding(.top, 14)
                more.padding(.top, 24)
            }
            .padding(.horizontal, Ink.gutter)
            example(120).padding(.top, 20)
            links.padding(.horizontal, Ink.gutter).padding(.top, 8)
        }
        .padding(.bottom, 24)
    }

    private func head(size: CGFloat = 34) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Headline(text: T("paywall.headline"), size: size)
            closeButton
        }
        .padding(.horizontal, Ink.gutter)
        .padding(.top, 8)
    }

    private var closeButton: some View {
        RoundButton(systemImage: "xmark", label: CoreText.current("common.close"), action: onClose)
    }

    private func example(_ radius: CGFloat) -> some View {
        VStack(spacing: 8) {
            MonthDisc(dots: ExamplePattern.dots, natal: .sun, kind: .square, radius: radius, showsLabels: radius >= 84, spoken: T("paywall.example"))
            Text(T("paywall.example")).font(InkFont.small()).foregroundStyle(Ink.mute)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, Ink.gutter)
                .accessibilityHidden(true)
        }
    }

    private var promise: some View {
        Text(T("paywall.sub")).font(InkFont.text(17)).foregroundStyle(Ink.ink).fixedSize(horizontal: false, vertical: true)
    }

    /// Was Plus außerdem bringt und was ohne Plus bleibt, mit den Grenzen aus dem Code.
    private var more: some View {
        Text(T("paywall.more", core.config.freeScans, CompareSection.freeCompanions))
            .font(InkFont.small()).foregroundStyle(Ink.ink).fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Preise

    @ViewBuilder private func planList(_ plans: [AspektaPlan], _ selected: AspektaPlan?) -> some View {
        if !plans.isEmpty {
            VStack(spacing: 0) {
                ForEach(plans) { plan in
                    PlanRow(plan: plan, isOn: plan.id == selected?.id) { selectedID = plan.id }
                    if plan.id != plans.last?.id { Hairline() }
                }
            }
        } else if purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity, minHeight: 116)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text(CoreText.current("paywall.unavailable")).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                    .fixedSize(horizontal: false, vertical: true)
                InkLink(title: CoreText.current("common.retry")) { Task { await purchases.reloadProducts() } }
                if purchases.canUseDeveloperUnlock {
                    InkLink(title: CoreText.current("paywall.devUnlock")) { purchases.setDeveloperUnlock(true) }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    @ViewBuilder private func charge(_ plan: AspektaPlan?) -> some View {
        if let plan {
            Text(chargeText(plan))
                .font(InkFont.small()).foregroundStyle(Ink.mute)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Alles zur Abbuchung in einem Absatz: ab wann, wie viel, bis wann kündbar, dazu die Erinnerung.
    private func chargeText(_ plan: AspektaPlan) -> String {
        var parts = [plan.charge()]
        if let day = plan.reminderDay { parts.append(T("pay.reminder", day)) }
        if AspektaPlan.showsSamples { parts.append(CoreText.current("paywall.fine.sample")) }
        return parts.joined(separator: " ")
    }

    private func buyButton(_ plan: AspektaPlan?) -> some View {
        InkButton(title: plan?.button ?? CoreText.current("paywall.cta.start"), detail: plan?.buttonPrice) { Task { await buy(plan) } }
            .opacity(isBuying ? 0.35 : 1)
            .overlay { if isBuying { ProgressView() } }
            .disabled(plan == nil || isBuying)
    }

    private var links: some View {
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 16))
        return layout {
            link(T("pay.restore")) { Task { await restore() } }
            if !big { Spacer(minLength: 0) }
            link(T("pay.terms")) { openURL(core.config.legal.terms) }
            if !big { Spacer(minLength: 0) }
            link(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .disabled(isRestoring)
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(InkFont.small()).foregroundStyle(Ink.ink)
                .lineLimit(big ? nil : 1).minimumScaleFactor(0.75)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Kauf

    private func buy(_ plan: AspektaPlan?) async {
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

/// Ein Tarif als Zeile: Kreis, Name mit Zusatz, rechts der Preis.
private struct PlanRow: View {
    let plan: AspektaPlan
    let isOn: Bool
    let select: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let layout = big ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 8))
        Button {
            Haptics.tick()
            select()
        } label: {
            HStack(spacing: 12) {
                radio
                layout {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(plan.name).font(InkFont.text(17, weight: .semibold)).foregroundStyle(Ink.ink)
                        if !big { Text(plan.note).font(InkFont.small()).foregroundStyle(Ink.mute) }
                    }
                    if !big { Spacer(minLength: 0) }
                    VStack(alignment: big ? .leading : .trailing, spacing: 2) {
                        Text(plan.priceText(strong: true).markdown).font(InkFont.text(17)).foregroundStyle(Ink.ink)
                        if let perMonth = plan.perMonthText { Text(perMonth).font(InkFont.small()).foregroundStyle(Ink.mute) }
                    }
                    .multilineTextAlignment(big ? .leading : .trailing)
                    if big { Text(plan.note).font(InkFont.small()).foregroundStyle(Ink.mute) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([plan.name, plan.priceText(), plan.perMonthText, plan.note].compactMap { $0 }.joined(separator: ", "))
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private var radio: some View {
        Circle()
            .strokeBorder(isOn ? Ink.midnight : Ink.mute, lineWidth: isOn ? 7.5 : 1.5)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }
}
