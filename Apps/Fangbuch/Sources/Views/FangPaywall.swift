import SwiftUI
import SwiftData
import PhotoCore

/// Bezahlseite: was das Foto liefert, also ein aus dem Foto geschätzter Fang (der letzte eigene, sonst ein beschriftetes Beispiel) am
/// Lineal. Wo es dafür zu eng wird, liegt der Fisch flach am Lineal, die Worte daneben. Darunter ein Satz, zwei Preise als Zeilen, leise
/// die Mengen, was abgebucht wird und ein Knopf. Ohne Antwort von Apple gibt es keinen Preis und keinen Kauf. Bei großer Schrift entfällt
/// das Lineal: Überschrift, Preise, Bedingung, ein liegendes Beispiel, der Nutzen und die drei Verweise rollen, der Knopf steht fest.
/// Neue Gestaltung (`LookVariant.bold`): der Fisch im Wasser unter klarem Himmel (`BoldPayScene`), darunter was gratis bleibt, Preise, eine Bedingung, Knopf.
struct FangPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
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
            if LookVariant.shown(lookRaw) == .bold {
                boldBody(plans, selected)
            } else if large {
                ScrollView {
                    largePage(plans, selected)
                        .environment(\.fangFold, barHeight > 0 && pageHeight > barHeight ? pageHeight - barHeight - FangFold.fade : .infinity)
                }
                    .coordinateSpace(.named(FangFold.space))
                    .safeAreaInset(edge: .bottom, spacing: 0) { fixedButton(selected).readsHeight($barHeight).fadesAbove(height: FangFold.fade) }
                    .readsHeight($pageHeight)
            } else {
                // Beide Preise, Knopf und Bedingungen stehen immer ganz da: Wird es eng, wird zuerst das Bild kleiner, dann legt sich der Fisch
                // flach, auf dem kleinsten iPhone steht ein kleines Beispiel in einer Zeile. Reicht es auch so nicht, rollt der Text und der
                // Knopf steht fest.
                ViewThatFits(in: .vertical) {
                    page(plans, selected, picture: .hanging(270))
                    page(plans, selected, picture: .hanging(240))
                    page(plans, selected, picture: .hanging(210))
                    page(plans, selected, picture: .hanging(180))
                    page(plans, selected, picture: .lying(96))
                    page(plans, selected, picture: .lying(64))
                    page(plans, selected, picture: .small)
                    page(plans, selected, picture: .none)
                    ScrollView { page(plans, selected, picture: .none, hasButton: false) }
                        .safeAreaInset(edge: .bottom, spacing: 0) { fixedButton(selected).fadesAbove(height: FangFold.fade) }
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

    /// Wie viel Platz das Bild bekommt: der Fisch am hängenden Lineal, flach am liegenden, oder keins.
    private enum Picture {
        case hanging(CGFloat), lying(CGFloat), small, none

        /// Kleinstes iPhone: Die Abstände geben nach, bevor Preise oder Knopf rollen.
        var isTight: Bool {
            switch self {
            case .hanging, .lying: return false
            case .small, .none: return true
            }
        }
    }

    /// Der Knopf steht fest am unteren Rand, der Text rollt darüber.
    private func fixedButton(_ plan: FangPlan?) -> some View {
        VStack(spacing: 0) {
            Rectangle().fill(FangStyle.hairline).frame(height: 1)
            buyButton(plan).padding(.horizontal, FangStyle.gutter).padding(.top, 10).padding(.bottom, 4)
            renewalLine(plan).padding(.horizontal, FangStyle.gutter).padding(.bottom, 4)
        }
        .background(FangStyle.paper.ignoresSafeArea(edges: .bottom))
    }

    /// Betrag und Verlängerung des gewählten Tarifs sind so immer zu sehen, auch wenn die Bedingungen darüber rollen.
    @ViewBuilder private func renewalLine(_ plan: FangPlan?) -> some View {
        if let plan {
            Text(plan.renewalLine)
                .font(FangStyle.font(13))
                .foregroundStyle(FangStyle.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("paywall.renewal")
        }
    }

    private func page(_ plans: [FangPlan], _ selected: FangPlan?, picture: Picture, hasButton: Bool = true) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            head
            // Übriger Platz verteilt sich gleich über und unter dem Bild. Die Mengen gehören zu den Tarifen und stehen direkt darunter,
            // Abbuchung und Kündigung gehören zum Knopf.
            Spacer(minLength: 0)
            hero(picture)
            VStack(alignment: .leading, spacing: 0) {
                Spacer(minLength: 16)
                sentence(T("paywall.free"))
                planList(plans, selected).padding(.top, picture.isTight ? 12 : 16)
                steadyLimits(plans, selected).padding(.top, 8)
                charge(selected).padding(.top, picture.isTight ? 14 : 24)
                if hasButton { buyButton(selected).padding(.top, 14) }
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

    /// Große Schrift: Überschrift, beide Preise und was abgebucht wird, dann Bild und Nutzen; der Knopf steht fest darunter.
    private func largePage(_ plans: [FangPlan], _ selected: FangPlan?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            head
            VStack(alignment: .leading, spacing: 0) {
                planList(plans, selected).padding(.top, 10)
                // Was nach den Gratis-Tagen abgebucht wird, steht gleich unter den Preisen.
                charge(selected).padding(.top, 8)
            }
            .padding(.horizontal, FangStyle.gutter)
            // Die Worte im Bild haben eine feste Spalte, darum wächst es nur bis zu dieser Größe.
            hero(.lying(96)).dynamicTypeSize(...DynamicTypeSize.xxLarge)
            VStack(alignment: .leading, spacing: 0) {
                sentence(T("paywall.large", FairCap.subscriptionDaily)).padding(.top, 12)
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
                sentence(T("paywall.free")).padding(.top, 12)
                limits(selected).padding(.top, 8)
            }
            .padding(.horizontal, FangStyle.gutter)
        }
        .padding(.bottom, 24)
    }

    // MARK: Neue Gestaltung

    /// Das Bild gibt nach, bis Preise, Bedingung, Knopf und Verweise ganz dastehen. Reicht es auch so nicht, rollt der Text und der Knopf
    /// steht mit Betrag und Verlängerung fest.
    private func boldBody(_ plans: [FangPlan], _ selected: FangPlan?) -> some View {
        Group {
            if large {
                ScrollView { boldLargePage(plans, selected).environment(\.fangFold, boldFold) }
                    .coordinateSpace(.named(FangFold.space))
                    .safeAreaInset(edge: .bottom, spacing: 0) { fixedButton(selected).readsHeight($barHeight).fadesAbove(height: FangFold.fade) }
                    .readsHeight($pageHeight)
            } else {
                ViewThatFits(in: .vertical) {
                    boldPage(plans, selected, size: .full)
                    boldPage(plans, selected, size: .high)
                    boldPage(plans, selected, size: .wide)
                    boldPage(plans, selected, size: .middle)
                    boldPage(plans, selected, size: .low)
                    boldPage(plans, selected, size: .beside)
                    boldPage(plans, selected, size: .small)
                    boldPage(plans, selected, size: .least)
                    boldPage(plans, selected, size: .slim)
                    ScrollView { boldPage(plans, selected, size: .small, hasButton: false) }
                        .safeAreaInset(edge: .bottom, spacing: 0) { fixedButton(selected).fadesAbove(height: FangFold.fade) }
                }
            }
        }
        // Hinter der Uhr bleibt immer Himmel, auch wenn die Seite rollt.
        .safeAreaInset(edge: .top, spacing: 0) {
            BoldPaySky.top
                .frame(height: 1)
                .background(BoldPaySky.top.ignoresSafeArea(edges: .top))
                .accessibilityHidden(true)
        }
    }

    private var boldFold: CGFloat {
        barHeight > 0 && pageHeight > barHeight ? pageHeight - barHeight - FangFold.fade : .infinity
    }

    /// Rangfolge: was gratis bleibt, Preise, eine fette Bedingung am Knopf, dann klein Mengen und Kündigungsweg. Nur die Abstände sind beweglich.
    private func boldPage(_ plans: [FangPlan], _ selected: FangPlan?, size: BoldPaySize, hasButton: Bool = true) -> some View {
        let isSlim: Bool = size == .slim
        return VStack(alignment: .leading, spacing: 0) {
            boldHead(size)
            boldScene(size)
            VStack(alignment: .leading, spacing: 0) {
                boldFree.padding(.top, isSlim ? 8 : 14)
                // Eigener Satz, kein Teil von „Jährlich“: deutlich Luft bis zu den Preisen.
                planList(plans, selected, isCompact: true, isRuled: false).padding(.top, isSlim ? 8 : 14)
                Spacer(minLength: isSlim ? 6 : 12)
                boldCondition(plans, selected, hasAmount: hasButton)
                if hasButton { buyButton(selected).padding(.top, 12) }
                Spacer(minLength: isSlim ? 6 : 10)
                boldSmall(plans, selected)
                links
            }
            .padding(.horizontal, FangStyle.gutter)
        }
        // Die Verweise halten Abstand zum Strich des iPhones.
        .padding(.bottom, 8)
    }

    /// Große Schrift: Überschrift, beide Preise und die Bedingung zuerst, dann was gratis bleibt, Bild, Mengen, Kündigungsweg und Verweise.
    private func boldLargePage(_ plans: [FangPlan], _ selected: FangPlan?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            boldHead(.large)
            VStack(alignment: .leading, spacing: 0) {
                planList(plans, selected, isRuled: false)
                boldCondition(plans, selected, hasAmount: false).padding(.top, 10)
                // Bei großer Schrift erst nach den Preisen: Beide sollen auch auf dem kleinsten iPhone ohne Rollen dastehen.
                boldFree.wholeText(15).padding(.top, 10)
            }
            .padding(.horizontal, FangStyle.gutter)
            boldScene(.large).padding(.top, 28)
            VStack(alignment: .leading, spacing: 0) {
                // Die Umrechnung auf den Monat steht bei großer Schrift hier statt in der Preiszeile.
                if let selected, selected.showsDetail {
                    Text(selected.detail)
                        .font(FangStyle.font(15))
                        .foregroundStyle(FangStyle.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .wholeText(15)
                        .padding(.bottom, 10)
                }
                boldSmall(plans, selected)
                links.padding(.top, 6)
            }
            .padding(.top, 14)
            .padding(.horizontal, FangStyle.gutter)
        }
        .padding(.bottom, 24)
    }

    /// Was gratis bleibt, gut lesbar und nur einmal auf der Seite.
    private var boldFree: some View {
        Text(T("paywall.free"))
            .font(FangStyle.font(15))
            .foregroundStyle(FangStyle.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Überschrift und Kreuz auf klarem Himmel.
    private func boldHead(_ size: BoldPaySize) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(T("paywall.headline"))
                .font(FangStyle.font(size.title, .semibold))
                .foregroundStyle(FangStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            FangCircleButton(symbol: "xmark", label: T("common.close"), action: onClose)
        }
        .padding(.horizontal, FangStyle.gutter)
        .padding(.top, large ? 0 : 4)
        .padding(.bottom, size.air)
        .background { BoldPaySkyView(endsOnPaper: large) }
    }

    private func boldScene(_ size: BoldPaySize) -> some View {
        let own = Self.shown(catches)
        let picture: FishPicture = own.map { FishPicture.of($0) } ?? ExampleCatch.picture
        let info: LengthInfo = own?.shownLength ?? ExampleCatch.info
        let name: String = own?.displaySpecies ?? ExampleCatch.species.title
        let note: String = own.map { LengthLabel($0.shownLength).word } ?? Self.exampleNote
        return BoldPayScene(figure: picture.figure, info: info, name: name, note: note, size: size)
    }

    /// Alle Tarife liegen übereinander, zu sehen ist der gewählte: Beim Umschalten springt nichts.
    private func steady<Content: View>(_ plans: [FangPlan], _ selected: FangPlan?,
                                       @ViewBuilder content: @escaping (FangPlan) -> Content) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(plans) { plan in
                let isShown: Bool = plan.id == selected?.id
                content(plan)
                    .opacity(isShown ? 1 : 0)
                    .accessibilityHidden(!isShown)
            }
        }
    }

    /// Die eine fette Zeile: Gratis-Tage, Betrag, Verlängerung, Kündigung, Tag der ersten Abbuchung.
    private func boldCondition(_ plans: [FangPlan], _ selected: FangPlan?, hasAmount: Bool) -> some View {
        steady(plans, selected) { plan in
            Text(plan.condition(hasAmount: hasAmount, keepsDate: !large))
                .font(FangStyle.font(large ? 13 : 16, .semibold))
                .foregroundStyle(FangStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .wholeLines(13)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Klein, aber vollständig: Mengen, dann der Weg zur Kündigung mit Frist.
    private func boldSmall(_ plans: [FangPlan], _ selected: FangPlan?) -> some View {
        steady(plans, selected) { plan in
            let limits: String = Self.limitsText(hasTrial: plan.trialDays > 0)
            VStack(alignment: .leading, spacing: 4) {
                // Zeilenweise: In größter Schrift ist der Absatz höher als der freie Platz und erschiene sonst nie.
                Text(limits + " " + plan.cancelPath)
                    .fixedSize(horizontal: false, vertical: true)
                    .wholeLines(13)
                if FangPlan.showsSamples { Text(CoreText.current("paywall.fine.sample")).font(FangStyle.axis(11)) }
            }
            .font(FangStyle.font(13))
            .foregroundStyle(FangStyle.sub)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: Bild

    @ViewBuilder private func hero(_ picture: Picture) -> some View {
        let own = Self.shown(catches)
        let fish: FishPicture = own.map { FishPicture.of($0) } ?? ExampleCatch.picture
        let info: LengthInfo = own?.shownLength ?? ExampleCatch.info
        let name: String = own?.displaySpecies ?? ExampleCatch.species.title
        let note: String = own.map { LengthLabel($0.shownLength).word } ?? Self.exampleNote
        switch picture {
        case .hanging(let height):
            stage(fish, info: info, name: name, note: note, height: height).padding(.top, 12)
        case .lying(let tallest):
            LyingCard(picture: fish, info: info, name: name, note: note, tallest: tallest).padding(.top, 12)
        case .small:
            line(fish, info: info, name: name, note: note).padding(.top, 8)
        case .none:
            EmptyView()
        }
    }

    /// „Beispiel, am Maßband geschätzt“: ein Hinweis statt zwei.
    private static var exampleNote: String {
        let origin = T("hero.length")
        return CatchTable.list(T("hero.example"), origin.prefix(1).lowercased() + origin.dropFirst())
    }

    /// So weit rückt die Null unter den Anschlag: Das Maul liegt an der 0 der Skala und berührt die schwarze Linie nicht.
    private static let lead: CGFloat = 14

    /// Der Fisch groß am Lineal. Die geschätzte Spanne läuft als Band vom Lineal hinter dem Schwanz bis zum rechten Rand und trägt Art und
    /// Länge, die eng zusammen direkt darauf stehen; woher sie kommt, steht darunter. Sehr kurze Fische: alles unter dem Band.
    private func stage(_ picture: FishPicture, info: LengthInfo, name: String, note: String, height: CGFloat) -> some View {
        let layout = CardLayout(picture: picture, info: info, minSize: 0, height: height)
        let low: CGFloat = layout.low + Self.lead
        let high: CGFloat = layout.high + Self.lead
        let left: CGFloat = max(layout.edge + 14, 150)
        let standsOnBand = low >= 120
        return ZStack(alignment: .topLeading) {
            HangingFish(picture: picture, info: info, top: layout.end, height: layout.tall, lead: Self.lead)
            Group {
                if standsOnBand {
                    stageTitle(name, info)
                        // Unter der Grundlinie lässt die Schrift Platz, die Zahl soll aber auf dem Band stehen.
                        .offset(y: CardLayout.guessed * 0.14)
                        .frame(height: low - 2, alignment: .bottomLeading)
                    stageNote(note).padding(.top, high + 5)
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        stageTitle(name, info)
                        stageNote(note)
                    }
                    .padding(.top, high + 6)
                }
            }
            .padding(.leading, left)
            .padding(.trailing, FangStyle.gutter)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .fixedSize(horizontal: false, vertical: true)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .combine)
    }

    private func stageTitle(_ name: String, _ info: LengthInfo) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(name).font(FangStyle.font(22, .semibold)).foregroundStyle(FangStyle.ink).wholeWords(name)
            BigNumber(number: LengthLabel(info).number, unit: T("table.cm"), size: CardLayout.guessed)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func stageNote(_ note: String) -> some View {
        Text(note)
            .font(FangStyle.font(15))
            .foregroundStyle(FangStyle.sub)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Kleinstes iPhone: der Beispielfisch klein, daneben Art und Spanne in einer Zeile.
    private func line(_ picture: FishPicture, info: LengthInfo, name: String, note: String) -> some View {
        let title = CatchTable.list(name, T("unit.cm", LengthLabel(info).number))
        return HStack(spacing: 12) {
            FishImage(picture: picture, covers: true)
                .frame(width: 92, height: min(92 * picture.ratio, 40))
                .clipped()
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(FangStyle.font(17, .semibold)).foregroundStyle(FangStyle.ink).wholeWords(title, lines: 1)
                Text(note).font(FangStyle.font(13)).foregroundStyle(FangStyle.sub).lineLimit(1).minimumScaleFactor(0.7)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, FangStyle.gutter)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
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

    /// Hält den Platz des längeren Satzes frei, damit beim Umschalten nichts springt.
    private func steadyLimits(_ plans: [FangPlan], _ selected: FangPlan?) -> some View {
        let longest: FangPlan? = plans.first { $0.trialDays > 0 } ?? selected
        return ZStack(alignment: .topLeading) {
            limits(longest).hidden().accessibilityHidden(true)
            limits(selected)
        }
    }

    /// „25 Fänge am Tag, 150 im Monat. In der Testzeit 10 am Tag, zusammen 30.“ (reine Logik, getestet).
    nonisolated static func limitsText(hasTrial: Bool) -> String {
        let paid = T("paywall.limits", FairCap.subscriptionDaily, FairCap.subscriptionMonthly)
        return hasTrial ? paid + " " + T("paywall.limits.trial", FairCap.trialDaily, FairCap.trialTotal) : paid
    }

    @ViewBuilder private func planList(_ plans: [FangPlan], _ selected: FangPlan?, isCompact: Bool = false, isRuled: Bool = true) -> some View {
        if !plans.isEmpty {
            VStack(spacing: 0) {
                if isRuled { Rectangle().fill(FangStyle.hairline).frame(height: 1) }
                ForEach(plans) { plan in
                    PlanRow(plan: plan, isOn: plan.id == selected?.id, isCompact: isCompact) { selectedID = plan.id }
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
                Text(plan?.button() ?? CoreText.current("paywall.cta.start"))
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
        Haptics.tap()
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

/// Maße des flachen Bilds der Bezahlseite: Der Fisch nimmt höchstens knapp die halbe Breite, das Lineal läuft über die ganze.
/// Reine Rechnung, getestet.
struct LyingCardLayout {
    /// Länge des Fischs in Punkten.
    let fish: CGFloat
    /// Punkte je Zentimeter.
    let scale: CGFloat
    /// Ende des Lineals in cm.
    let top: Double
    /// Linker Rand der Worte.
    let words: CGFloat

    init(width: CGFloat, info: LengthInfo, ratio: CGFloat, tallest: CGFloat) {
        let length = max(info.best ?? 0, 1)
        let long = min(tallest / max(ratio, 0.01), width * 0.46)
        let points = long / CGFloat(length)
        fish = long
        scale = points
        top = Double((max(width - FangStyle.gutter * 2, 0) / points).rounded(.down))
        words = FangStyle.gutter + CGFloat(max(info.span?.upperBound ?? 0, length)) * points + 14
    }
}

/// Der Fisch liegt flach am Lineal, rechts daneben Art, Länge und woher sie kommt. Halb so hoch wie das hängende Lineal.
private struct LyingCard: View {
    let picture: FishPicture
    let info: LengthInfo
    let name: String
    let note: String
    let tallest: CGFloat
    /// Luft zwischen Fisch und Lineal, wie auf der ersten Seite.
    private static let air: CGFloat = 10

    var body: some View {
        let layout = LyingCardLayout(width: FangScreen.bounds.width, info: info, ratio: picture.ratio, tallest: tallest)
        VStack(spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                FishImage(picture: picture, covers: true)
                    .frame(width: layout.fish, height: layout.fish * picture.ratio)
                    .padding(.leading, FangStyle.gutter)
                words
                    .padding(.leading, layout.words)
                    .padding(.trailing, FangStyle.gutter)
            }
            .frame(maxWidth: .infinity, alignment: .bottomLeading)
            .padding(.vertical, Self.air)
            .background(alignment: .bottomLeading) { band(layout) }
            LyingScale(top: layout.top, scale: layout.scale)
        }
        .accessibilityElement(children: .combine)
    }

    /// Die geschätzte Spanne als helles Band hinter dem Schwanz.
    @ViewBuilder private func band(_ layout: LyingCardLayout) -> some View {
        if let span = info.span {
            Rectangle().fill(FangStyle.band)
                .frame(width: CGFloat(span.upperBound - span.lowerBound) * layout.scale)
                .padding(.leading, FangStyle.gutter + CGFloat(span.lowerBound) * layout.scale)
        }
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(name).font(FangStyle.font(17, .semibold)).foregroundStyle(FangStyle.ink).wholeWords(name, lines: 1)
            BigNumber(number: LengthLabel(info).number, unit: T("table.cm"), size: 34)
            Text(note).font(FangStyle.font(13)).foregroundStyle(FangStyle.sub).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Tarif als Zeile: Kreis, Name mit Umrechnung, rechts der Preis. Gewählt ist der gefüllte Kreis in Schriftfarbe.
private struct PlanRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: FangPlan
    let isOn: Bool
    /// Neue Gestaltung: etwas niedrigere Zeilen, der Platz gehört dem Bild.
    var isCompact = false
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
            .padding(.vertical, large || isCompact ? 4 : 8)
            .frame(maxWidth: .infinity, minHeight: isCompact ? 50 : 60, alignment: .leading)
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
