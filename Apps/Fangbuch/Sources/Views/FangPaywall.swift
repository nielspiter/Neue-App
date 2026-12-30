import SwiftUI
import SwiftData
import PhotoCore

/// Bezahlseite: was das Foto liefert, also ein aus dem Foto geschätzter Fang (der letzte eigene, sonst ein beschriftetes Beispiel) am
/// Lineal. Darunter ein Satz, zwei Preise als Zeilen, leise die Mengen, was abgebucht wird und ein Knopf. Ohne Antwort von Apple gibt es
/// keinen Preis und keinen Kauf. Bei großer Schrift entfällt das Bild: Überschrift, was man bekommt, Preise, Bedingung und die drei Verweise
/// rollen, der Knopf steht fest.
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
    /// Große Schrift: Höhe der festen Leiste und der Seite, daraus folgt, wo der Text endet (`FangFold`).
    @State private var barHeight: CGFloat = 0
    @State private var pageHeight: CGFloat = 0

    private struct Notice: Identifiable {
        let id = UUID()
        let title: String
        let text: String
    }

    private var purchases: Purchases { core.purchases }
    private var large: Bool { typeSize.isAccessibilitySize }

    /// Der neueste eigene Fang mit Foto und geschätzter Spanne: Selbst Gemessenes ist nicht das, was hier verkauft wird
    /// (reine Logik, getestet).
    nonisolated static func shown(_ catches: [Catch]) -> Catch? {
        catches.filter { $0.photo != nil && $0.shownLength.span != nil }.max { $0.date < $1.date }
    }

    var body: some View {
        let plans = FangPlan.all(purchases)
        let selected = plans.first { $0.id == selectedID } ?? plans.first
        Group {
            if large {
                ScrollView {
                    largePage(plans, selected)
                        .environment(\.fangFold, barHeight > 0 && pageHeight > barHeight ? pageHeight - barHeight - FangFold.fade : .infinity)
                }
                    .coordinateSpace(.named(FangFold.space))
                    .safeAreaInset(edge: .bottom, spacing: 0) {
                        VStack(spacing: 0) {
                            Rectangle().fill(FangStyle.hairline).frame(height: 1)
                            buyButton(selected).padding(.horizontal, FangStyle.gutter).padding(.top, 10).padding(.bottom, 4)
                        }
                        .background(FangStyle.paper.ignoresSafeArea(edges: .bottom))
                        .readsHeight($barHeight)
                        // Kurz: Die letzte Zeile vor dem Knopf bleibt lesbar.
                        .fadesAbove(height: FangFold.fade)
                    }
                    .readsHeight($pageHeight)
            } else {
                // Beide Preise, Knopf und Bedingungen stehen immer ganz da: Wird es eng, wird zuerst das Bild kleiner und fällt dann weg, dann rollt alles.
                ViewThatFits(in: .vertical) {
                    page(plans, selected, picture: 240)
                    page(plans, selected, picture: 210)
                    page(plans, selected, picture: 180)
                    page(plans, selected, picture: nil)
                    ScrollView { page(plans, selected, picture: nil) }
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

    private func page(_ plans: [FangPlan], _ selected: FangPlan?, picture: CGFloat?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            head
            if let picture { hero(picture).padding(.top, 12) }
            VStack(alignment: .leading, spacing: 0) {
                // Nur ein Satz über den Preisen; was die App tut, sagen schon Überschrift und Bild. Übriger Platz verteilt sich darüber und
                // vor der Bedingung, damit nichts klebt.
                Spacer(minLength: 16)
                sentence(T("paywall.free"))
                planList(plans, selected).padding(.top, 16)
                limits(selected).padding(.top, 8)
                Spacer(minLength: 16).frame(maxHeight: 28)
                charge(selected)
                buyButton(selected).padding(.top, 12)
                links
            }
            .padding(.horizontal, FangStyle.gutter)
        }
        .padding(.bottom, 4)
    }

    /// Überschrift, rechts das Kreuz.
    private var head: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(T("paywall.headline"))
                .font(FangStyle.font(large ? 28 : 34, .semibold))
                .foregroundStyle(FangStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            FangCircleButton(symbol: "xmark", label: T("common.close"), action: onClose)
        }
        .padding(.horizontal, FangStyle.gutter)
        .padding(.top, 8)
    }

    /// Große Schrift: Überschrift, was man bekommt, Preise, was abgebucht wird und gleich danach die Verweise; der Knopf steht fest darunter.
    private func largePage(_ plans: [FangPlan], _ selected: FangPlan?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            head
            VStack(alignment: .leading, spacing: 0) {
                sentence(T("paywall.large", FairCap.subscriptionDaily)).padding(.top, 4)
                planList(plans, selected).padding(.top, 10)
                charge(selected).padding(.top, 10)
                links.padding(.top, 6)
                // Die Umrechnung auf den Monat steht bei großer Schrift hier statt in der Preiszeile.
                if let selected, selected.showsDetail {
                    Text(selected.detail)
                        .font(FangStyle.font(15))
                        .foregroundStyle(FangStyle.sub)
                        .fixedSize(horizontal: false, vertical: true)
                        .wholeText(15)
                        .padding(.top, 8)
                }
                limits(selected).padding(.top, 8)
                sentence(T("paywall.free")).padding(.top, 12)
            }
            .padding(.horizontal, FangStyle.gutter)
        }
        .padding(.bottom, 24)
    }

    // MARK: Bild

    @ViewBuilder private func hero(_ height: CGFloat) -> some View {
        if let own = Self.shown(catches) {
            stage(.of(own), info: own.shownLength, name: own.displaySpecies, note: LengthLabel(own.shownLength).word, height: height)
        } else {
            stage(ExampleCatch.picture, info: ExampleCatch.info, name: ExampleCatch.species.title, note: Self.exampleNote, height: height)
        }
    }

    /// „Beispiel, am Maßband geschätzt“: ein Hinweis statt zwei.
    private static var exampleNote: String {
        let origin = T("hero.length")
        return CatchTable.list(T("hero.example"), origin.prefix(1).lowercased() + origin.dropFirst())
    }

    /// Der Fisch am Lineal, rechts daneben, was die App dazu sagt: Art, Spanne und woher sie kommt.
    private func stage(_ picture: FishPicture, info: LengthInfo, name: String, note: String, height: CGFloat) -> some View {
        HangingCard(picture: picture, info: info, height: height, note: note, action: nil) {
            Text(name).font(FangStyle.font(22, .semibold)).foregroundStyle(FangStyle.ink).wholeWords(name)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Worte und Preise

    /// Was gratis bleibt, bei großer Schrift zuerst, was man bekommt.
    private func sentence(_ text: String) -> some View {
        Text(text)
            .font(FangStyle.font(large ? 15 : 17))
            .foregroundStyle(FangStyle.ink)
            .fixedSize(horizontal: false, vertical: true)
            .wholeText(15)
    }

    /// Ehrlich (faire Obergrenze, `FairCap`): die Grenzen stehen da, in der Testzeit auch deren kleinere.
    private func limits(_ plan: FangPlan?) -> some View {
        Text(Self.limitsText(hasTrial: (plan?.trialDays ?? 0) > 0))
            .font(FangStyle.font(13))
            .foregroundStyle(FangStyle.sub)
            .fixedSize(horizontal: false, vertical: true)
            .wholeText(13)
    }

    /// „25 Fänge am Tag, 150 im Monat. In der Testzeit 10 am Tag, zusammen 30.“ (reine Logik, getestet).
    nonisolated static func limitsText(hasTrial: Bool) -> String {
        let paid = T("paywall.limits", FairCap.subscriptionDaily, FairCap.subscriptionMonthly)
        return hasTrial ? paid + " " + T("paywall.limits.trial", FairCap.trialDaily, FairCap.trialTotal) : paid
    }

    @ViewBuilder private func planList(_ plans: [FangPlan], _ selected: FangPlan?) -> some View {
        if !plans.isEmpty {
            VStack(spacing: 0) {
                Rectangle().fill(FangStyle.hairline).frame(height: 1)
                ForEach(plans) { plan in
                    PlanRow(plan: plan, isOn: plan.id == selected?.id) { selectedID = plan.id }
                }
            }
        } else if purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity, minHeight: 116)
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
            VStack(alignment: .leading, spacing: 4) {
                // Was abgebucht wird, ist kein leiser Hinweis: Schriftfarbe und Textgröße.
                Text(plan.charge).font(FangStyle.font(large ? 13 : 17, .semibold)).foregroundStyle(FangStyle.ink).wholeLines(13)
                Text(plan.cancelPath).font(FangStyle.font(13)).wholeText(13)
                if FangPlan.showsSamples { Text(CoreText.current("paywall.fine.sample")).font(FangStyle.axis(11)) }
            }
            .foregroundStyle(FangStyle.sub)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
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
                .font(FangStyle.font(large ? 15 : 13))
                .foregroundStyle(large ? FangStyle.chartreuse : FangStyle.ink)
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

/// Tarif als Zeile: Kreis, Name mit Umrechnung, rechts der Preis. Gewählt ist der gefüllte Kreis in Schriftfarbe.
private struct PlanRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: FangPlan
    let isOn: Bool
    let select: () -> Void

    var body: some View {
        let large = typeSize.isAccessibilitySize
        Button {
            Haptics.tick()
            select()
        } label: {
            HStack(alignment: .center, spacing: 14) {
                radio
                VStack(alignment: .leading, spacing: 0) {
                    FangStack(alignment: .firstTextBaseline, spacing: large ? 0 : 8) {
                        Text(plan.name).font(FangStyle.font(17, isOn ? .semibold : .regular)).foregroundStyle(FangStyle.ink)
                        if !large { Spacer(minLength: 0) }
                        price(large: large)
                    }
                    // Die Umrechnung hat die Zeile unter Name und Preis für sich und bricht nicht um.
                    if !large, plan.showsDetail { detail }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, large ? 4 : 8)
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(CatchTable.list(plan.name, plan.title, plan.detail))
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    private func price(large: Bool) -> some View {
        Text(plan.title)
            .font(FangStyle.font(17, isOn ? .semibold : .regular))
            .monospacedDigit()
            .foregroundStyle(FangStyle.ink)
            // Der Preis bleibt in einer Zeile, damit beide Tarife und der Knopf ins erste Bild passen.
            .lineLimit(1)
            .minimumScaleFactor(large ? 0.6 : 1)
            .fixedSize(horizontal: !large, vertical: true)
    }

    private var detail: some View {
        Text(plan.detail)
            .font(FangStyle.font(15))
            .foregroundStyle(FangStyle.sub)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var radio: some View {
        Circle()
            .strokeBorder(isOn ? FangStyle.ink : FangStyle.tick, lineWidth: isOn ? 7 : 1.5)
            .frame(width: 24, height: 24)
            .accessibilityHidden(true)
    }
}
