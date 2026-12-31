import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Ein Tarif auf der Bezahlseite. Der Preis kommt immer von Apple; Beispielpreise gibt es nur in Testbauten für Bildschirmfotos.
struct PlusPlan: Identifiable {
    let id: String
    let isYearly: Bool
    let price: String
    /// Jahrespreis auf den Monat umgerechnet, nur zum Vergleichen.
    var perMonth: String?
    let trialDays: Int
    var product: Product?

    private var span: String { CoreText.current(isYearly ? "period.year" : "period.month") }

    /// „35,99 € pro Jahr“: Betrag nie ohne Zeitraum.
    var priceLine: String { String(format: CoreText.current("paywall.cta.price"), price, span) }

    /// Fest am Kaufknopf bei großer Schrift: „danach 35,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage ohne „danach“.
    var renewalLine: String {
        let amount: String = trialDays > 0 ? String(format: CoreText.current("paywall.cta.then"), price, span) : priceLine
        return T("plus.renewsLine", amount)
    }

    /// Jahrespreis geteilt durch zwölf, in der Währung von Apple.
    static func monthlyShare(of yearly: Decimal) -> Decimal { yearly / 12 }

    /// Tag der ersten Abbuchung.
    static func chargeDay(after days: Int, from today: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: .day, value: days, to: today) ?? today
    }
}

/// Bezahlseite von CookTab: die neuesten eigenen Rezepte als Fries, das letzte Feld heißt „und jedes weitere“. Eigene Seite statt der des Kerns; Käufe laufen weiter
/// über `core.purchases`. Groß steht nur der Betrag, den Apple abbucht. Erste Abbuchung, Verlängerung und Kündigung stehen
/// unter dem Knopf. Ohne Antwort von Apple gibt es keinen Preis und keinen Kauf.
struct PlusView: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \SavedRecipe.createdAt, order: .reverse) private var recipes: [SavedRecipe]
    @State private var selectedID: String?
    @State private var buying = false
    @State private var restoring = false
    @State private var note: Note?
    @State private var promise: Reminders.Promise = .none
    /// Gemessene Höhen: Das Raster gibt so viel nach, dass die Zeile zur Erinnerung ganz über den Preisen steht.
    @State private var seite: CGFloat = 0
    @State private var fuss: CGFloat = 0
    @State private var titel: CGFloat = 0
    @State private var texte: CGFloat = 0

    private struct Note {
        let title: String
        let text: String
    }

    private var purchases: Purchases { core.purchases }
    /// Große Schrift: Fest bleiben nur Knopf, Betrag und Verlängerung; beide Preise stehen gleich unter dem Titel, der Rest rollt.
    private var scrollsAll: Bool { typeSize >= .xxLarge }

    /// Text des Kerns (in allen Sprachen vorhanden) in der Sprache der App.
    private func kern(_ key: String, _ args: CVarArg...) -> String {
        String(format: CoreText.current(key), locale: AppLanguage.locale, arguments: args)
    }

    var body: some View {
        let plans = self.plans
        let selected = plans.first { $0.id == selectedID } ?? plans.first
        return Group {
            if scrollsAll { largePage(plans, selected: selected) } else { page(selected) }
        }
        .scrollBounceBehavior(.basedOnSize)
        .clearStatusBar()
        .overlay(alignment: .topTrailing) {
            RoundIconButton(symbol: "xmark", label: T("common.close")) { onClose() }
                .background(Circle().fill(Palette.soft))
                .padding(.trailing, 20)
                .padding(.top, 2)
        }
        .festerFuss {
            if !scrollsAll {
                footer(plans, selected: selected).misst($fuss)
            } else if let selected {
                largeFooter(selected)
            }
        }
        .misst($seite)
        .screenBg()
        .tint(Palette.ink)
        .task { await purchases.loadProducts() }
        .task { promise = await Reminders.promise() }
        .onChange(of: purchases.hasAccess) { _, hasAccess in
            if hasAccess { onClose() }
        }
        .alert(note?.title ?? "", isPresented: Binding(get: { note != nil }, set: { if !$0 { note = nil } })) {
            Button(T("common.close"), role: .cancel) { note = nil }
        } message: {
            Text(note?.text ?? "")
        }
    }

    private func page(_ selected: PlusPlan?) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Rechts oben liegt der Knopf zum Schließen.
                headline.padding(.trailing, 56).misst($titel)
                fries.padding(.top, 12)
                VStack(alignment: .leading, spacing: 0) {
                    benefits
                    reminder(selected)
                }
                .padding(.top, 12)
                .misst($texte)
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .rollEnde()
            .padding(.bottom, 32)
        }
    }

    /// Große Schrift: Titel und beide Preise mit Zeitraum stehen auch auf dem kleinen iPhone ganz über dem festen Knopf. Was danach nicht
    /// mehr ganz passt, beginnt erst unter dem Ausschnitt.
    private func largePage(_ plans: [PlusPlan], selected: PlusPlan?) -> some View {
        GeometryReader { geo in
            ScrollView {
                GanzeBloecke(hoehe: geo.size.height) {
                    VStack(alignment: .leading, spacing: 0) {
                        headline.padding(.trailing, 56)
                        offers(plans, selected: selected).padding(.top, 14)
                    }
                    .padding(.top, 6)
                    fine(selected).padding(.top, 14)
                    vorteile.padding(.top, 20)
                    gratis.padding(.top, 14)
                    reminder(selected)
                    links.padding(.top, 12)
                }
                .padding(.horizontal, 20)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .rollEnde()
                .padding(.bottom, 32)
            }
        }
    }

    /// Fest am Kaufknopf: Betrag, Zeitraum und Verlängerung sind immer zu sehen, auch wenn die Bedingungen rollen.
    private func largeFooter(_ selected: PlusPlan) -> some View {
        VStack(spacing: 6) {
            buyButton(selected)
            Text(selected.renewalLine)
                .font(.system(.footnote, design: .default, weight: .regular).monospacedDigit())
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("plus.renewal")
        }
        .fixedSize(horizontal: false, vertical: true)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 10)
    }

    private var headline: some View {
        // Sehr große Schrift: Der Titel wächst nur so weit, dass beide Preise ganz im ersten Bild stehen.
        FittedTitle(T("plus.headline"), limit: scrollsAll ? 34 : 44)
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: Fries

    private static let zeile: CGFloat = 60
    private static let kleinsteZeile: CGFloat = 44

    /// Höhe, die dem Raster bleibt, wenn Titel, Vorteile und Erinnerung ganz zu sehen sind. Vor dem Messen: zwei volle Reihen.
    private var friesRaum: CGFloat {
        guard seite > 0, fuss > 0, titel > 0, texte > 0 else { return 2 * Self.zeile }
        let beispielZeile: CGFloat = recipes.isEmpty ? 28 : 0
        // 6 über dem Titel, 12 über dem Raster, 8 Luft über den Preisen.
        let fest: CGFloat = 26 + beispielZeile
        return (seite - fuss - titel - texte - fest).rounded(.down)
    }

    /// Die neuesten eigenen Rezepte in Dreierreihen; ohne eigene Rezepte beschriftete Beispiele.
    private var fries: some View {
        let own = Array(recipes.prefix(5))
        let examples = own.isEmpty ? ["risotto", "shakshuka", "veg", "apple", "bolognese"] : []
        let filled = max(own.count, examples.count)
        // Reicht der Platz nicht für zwei Reihen, bleibt eine.
        let raum = friesRaum
        let zweiReihen = filled > 2 && raum >= 2 * Self.kleinsteZeile
        let cells = zweiReihen ? 5 : 2
        let hoehe: CGFloat = min(Self.zeile, max(Self.kleinsteZeile, zweiReihen ? raum / 2 : raum))
        return VStack(alignment: .leading, spacing: 8) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 3), spacing: 0) {
                ForEach(0..<(cells + 1), id: \.self) { index in
                    Group {
                        if index == cells {
                            weitere
                        } else if index < own.count {
                            RezeptFlaeche(recipe: own[index])
                        } else if index < examples.count {
                            MengenAnsicht(zutaten: Beispiele.zutaten(examples[index]))
                        } else {
                            Palette.soft
                        }
                    }
                    .frame(height: hoehe)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: Look.radius, style: .continuous))
            if own.isEmpty {
                Text(T("plus.example"))
                    .font(Typo.small())
                    .foregroundStyle(Palette.sub)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityHidden(true)
    }

    /// Letztes Feld: Platz für mehr.
    private var weitere: some View {
        VStack(spacing: 2) {
            Image(systemName: "plus").font(.system(size: 15, weight: .semibold))
            Text(T("plus.more"))
                .font(.system(size: 14, weight: .semibold))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
        }
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.soft)
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: 8) {
            vorteile
            gratis
        }
    }

    private var vorteile: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach([T("plus.b.imports"), T("plus.b.photo"), T("plus.b.aisles")], id: \.self) { line in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: "checkmark")
                        .font(.system(.callout, design: .default, weight: .semibold))
                        .accessibilityHidden(true)
                    // Eine Zeile je Vorteil: In langen Sprachen wird die Schrift etwas kleiner, bevor sie umbricht.
                    ViewThatFits(in: .horizontal) {
                        Text(line).lineLimit(1)
                        Text(line).font(Typo.note()).lineLimit(1)
                        Text(line.ohneWaise)
                    }
                        .font(Typo.body())
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(Palette.ink)
            }
        }
    }

    private var gratis: some View {
        Text(T("plus.free", ImportAllowance.freePerWeek).ohneWaise)
            .font(Typo.note())
            .foregroundStyle(Palette.sub)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Tarife

    @ViewBuilder
    private func offers(_ plans: [PlusPlan], selected: PlusPlan?) -> some View {
        if plans.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                if purchases.isLoading {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 80)
                } else {
                    Text(kern("paywall.unavailable"))
                        .font(Typo.body())
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(kern("common.retry")) { Task { await purchases.reloadProducts() } }
                        .buttonStyle(SoftButtonStyle(height: 48))
                    if purchases.canUseDeveloperUnlock {
                        Button(kern("paywall.devUnlock")) { purchases.setDeveloperUnlock(true) }
                            .font(Typo.small())
                            .foregroundStyle(Palette.sub)
                            .frame(minHeight: 44)
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(plans) { plan in
                    if plan.id != plans.first?.id { Hairline(color: Palette.line2) }
                    offerRow(plan, on: plan.id == selected?.id, detail: detail(plan, among: plans))
                }
            }
            .overlay(RoundedRectangle(cornerRadius: Look.radius, style: .continuous).strokeBorder(Palette.line2, lineWidth: Look.line))
        }
    }

    /// „7 Tage gratis“ oder „ohne Gratis-Tage“; ohne Probezeit nichts.
    private func detail(_ plan: PlusPlan, among plans: [PlusPlan]) -> String? {
        if plan.trialDays > 0 { return TN("plus.trialDays", plan.trialDays) }
        if plans.contains(where: { $0.trialDays > 0 }) { return T("plus.noTrial") }
        return nil
    }

    private func offerRow(_ plan: PlusPlan, on: Bool, detail: String?) -> some View {
        Button {
            Haptics.tick()
            selectedID = plan.id
        } label: {
            HStack(alignment: .center, spacing: 14) {
                ZStack {
                    Circle().strokeBorder(on ? Palette.ink : Palette.checkLine, lineWidth: on ? 7 : Look.border)
                }
                .frame(width: 24, height: 24)
                .accessibilityHidden(true)
                if scrollsAll { stackedOffer(plan, detail: detail) } else { offer(plan, detail: detail) }
            }
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(minHeight: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
    }

    private func planName(_ plan: PlusPlan) -> String { kern(plan.isYearly ? "plan.yearly" : "plan.monthly") }

    private func offer(_ plan: PlusPlan, detail: String?) -> some View {
        HStack(alignment: .center, spacing: 4) {
            VStack(alignment: .leading, spacing: 1) {
                Text(planName(plan))
                    .font(Typo.rowTitle())
                if let detail {
                    Text(detail)
                        .font(Typo.note().monospacedDigit())
                        .foregroundStyle(Palette.sub)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 1) {
                Text(plan.price)
                    .font(.system(.title2, design: .default, weight: .regular).monospacedDigit())
                // Zum Vergleichen: der Jahrespreis auf den Monat gerechnet, klein unter dem Betrag, den Apple abbucht.
                Text(plan.isYearly ? (plan.perMonth.map { T("plus.perMonth", $0) } ?? "") : T("plus.month"))
                    .font(Typo.small().monospacedDigit())
                    .foregroundStyle(Palette.sub)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        }
    }

    /// Große Schrift, alles untereinander: zuerst der Betrag mit seinem Zeitraum, darunter Tarif und Gratis-Tage.
    private func stackedOffer(_ plan: PlusPlan, detail: String?) -> some View {
        let parts: [String] = [planName(plan), detail].compactMap { $0 }
        return VStack(alignment: .leading, spacing: 1) {
            Text(plan.priceLine)
                .font(Typo.rowTitle().monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Group {
                Text(parts.joined(separator: ", "))
                if let share = plan.perMonth { Text(T("plus.perMonth", share)) }
            }
            .font(Typo.small().monospacedDigit())
            .foregroundStyle(Palette.sub)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Fuß

    /// Fest unten: beide Preise, Knopf, Bedingungen und Links. So sind beide Abos auf jedem iPhone ganz zu sehen; nur die Vorteile rollen.
    private func footer(_ plans: [PlusPlan], selected: PlusPlan?) -> some View {
        VStack(spacing: 0) {
            offers(plans, selected: selected)
            buyButton(selected).padding(.top, 12)
            fine(selected).padding(.top, 8)
            links
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }

    private func buyButton(_ selected: PlusPlan?) -> some View {
        Button {
            guard let selected else { return }
            Task { await buy(selected) }
        } label: {
            if buying {
                ProgressView().tint(Palette.onPrimary)
            } else {
                Text(ctaText(selected))
            }
        }
        .buttonStyle(FilledButtonStyle())
        .disabled(selected == nil || buying)
    }

    private func ctaText(_ plan: PlusPlan?) -> String {
        let days = plan?.trialDays ?? 0
        return days > 0 ? kern("paywall.cta.trial", days) : kern("paywall.cta.start")
    }

    @ViewBuilder
    private func fine(_ plan: PlusPlan?) -> some View {
        if let plan {
            VStack(alignment: typeSize.isAccessibilitySize ? .leading : .center, spacing: 2) {
                if showsSamples { Text(kern("paywall.fine.sample")) }
                Text(fineText(plan).ohneWaise)
            }
            .font(Typo.small())
            .foregroundStyle(Palette.sub)
            .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: typeSize.isAccessibilitySize ? .leading : .center)
        }
    }

    private func fineText(_ plan: PlusPlan) -> String {
        let period = kern(plan.isYearly ? "period.year" : "period.month")
        guard plan.trialDays > 0 else { return kern("paywall.fine.plain", plan.price, period) }
        let day = PlusPlan.chargeDay(after: plan.trialDays)
            .formatted(Date.FormatStyle(date: .long, time: .omitted, locale: AppLanguage.locale, calendar: TextLanguage.calendar))
            .replacingOccurrences(of: " ", with: "\u{00A0}")
        return kern("paywall.fine.trialDate", plan.trialDays, day, plan.price, period)
    }

    @ViewBuilder
    private func reminder(_ plan: PlusPlan?) -> some View {
        if let line = reminderLine(plan) {
            Text(line.ohneWaise)
                .font(Typo.small())
                .foregroundStyle(Palette.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        }
    }

    /// Zugesagt wird die Erinnerung nur, wenn sie auch kommen kann.
    private func reminderLine(_ plan: PlusPlan?) -> String? {
        guard let days = plan?.trialDays, days > 1 else { return nil }
        let day = Reminders.trialReminderDay(trialDays: days)
        switch promise {
        case .sure: return kern("paywall.trialNote", day)
        case .ifAllowed: return kern("paywall.trialNote.ask", day)
        case .none: return nil
        }
    }

    @ViewBuilder
    private var links: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 0) { linkButtons }
        } else {
            // Immer eine Zeile; lange Wörter („Conditions d’utilisation“) werden dafür etwas kleiner.
            HStack(spacing: 12) { linkButtons }
                .frame(maxWidth: .infinity)
        }
    }

    @ViewBuilder
    private var linkButtons: some View {
        link(kern("paywall.restore")) {
            guard !restoring else { return }
            Task { await restore() }
        }
        link(kern("paywall.terms"), leaves: true) { openURL(core.config.legal.terms) }
        link(kern("paywall.privacy"), leaves: true) { openURL(core.config.legal.privacy) }
    }

    /// Klein nebeneinander; bei sehr großer Schrift eine volle Zeile, ↗ führt aus der App.
    @ViewBuilder
    private func link(_ title: String, leaves: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 0) {
                    Hairline()
                    HStack(spacing: 8) {
                        Text(title)
                            .font(Typo.body())
                            .multilineTextAlignment(.leading)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        if leaves { Image(systemName: "arrow.up.right").font(.system(size: 18, weight: .semibold)) }
                    }
                    .foregroundStyle(Palette.ink)
                    .padding(.vertical, 8)
                    .frame(minHeight: 58)
                }
                .contentShape(Rectangle())
            } else {
                Text(title)
                    .font(.system(.caption, design: .default, weight: .medium))
                    .foregroundStyle(Palette.sub)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: Preise

    /// Nur für Bildschirmfotos in Testbauten (`-showPaywall YES`): Der Simulator bekommt von Apple keine Preise.
    private var showsSamples: Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: "showPaywall")
        #else
        return false
        #endif
    }

    private var plans: [PlusPlan] {
        let config = purchases.config
        if showsSamples {
            func money(_ amount: Double) -> String { amount.formatted(.currency(code: "EUR").locale(AppLanguage.locale)) }
            return [
                PlusPlan(id: "yearly", isYearly: true, price: money(config.sampleYearlyPrice),
                         perMonth: money(config.sampleYearlyPrice / 12), trialDays: config.trialDays),
                PlusPlan(id: "monthly", isYearly: false, price: money(config.sampleMonthlyPrice), trialDays: 0)
            ]
        }
        var result: [PlusPlan] = []
        if let yearly = purchases.yearly {
            result.append(PlusPlan(id: yearly.id, isYearly: true, price: yearly.textPrice,
                                   perMonth: Money.store(PlusPlan.monthlyShare(of: yearly.price), style: yearly.priceFormatStyle),
                                   trialDays: purchases.trialDays(for: yearly), product: yearly))
        }
        if let monthly = purchases.monthly {
            result.append(PlusPlan(id: monthly.id, isYearly: false, price: monthly.textPrice,
                                   trialDays: purchases.trialDays(for: monthly), product: monthly))
        }
        return result
    }

    // MARK: Kauf

    private func buy(_ plan: PlusPlan) async {
        guard let product = plan.product, !buying else { return }
        buying = true
        defer { buying = false }
        do {
            switch try await purchases.purchase(product) {
            case .active:
                Haptics.success()
                await remind(trialDays: plan.trialDays)
                onClose()
            case .pending:
                note = Note(title: kern("paywall.pending.title"), text: kern("paywall.pending.message"))
            case .cancelled:
                break
            }
        } catch {
            note = Note(title: kern("paywall.error.title"), text: error.localizedDescription)
        }
    }

    /// Mitteilung vor dem Ende der Gratis-Tage (dieselbe Kennung wie im Kern).
    private func remind(trialDays: Int) async {
        guard trialDays > 1, await Reminders.requestPermission() else { return }
        let date = Date().addingTimeInterval(Double(Reminders.trialReminderDay(trialDays: trialDays)) * 86_400)
        await Reminders.scheduleOnce(id: "core.trial", at: date, title: core.config.displayName, body: kern("trial.notification"))
    }

    private func restore() async {
        restoring = true
        defer { restoring = false }
        switch await purchases.restorePurchases() {
        case .restored: Haptics.success()
        case .cancelled: break
        case .notFound: note = Note(title: kern("paywall.restore.none.title"), text: T("profile.restore.none"))
        case .unreachable: note = Note(title: kern("paywall.error.title"), text: T("profile.restore.offline"))
        }
    }
}

private extension View {
    /// Merkt sich die eigene Höhe.
    func misst(_ hoehe: Binding<CGFloat>) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.onChange(of: proxy.size.height, initial: true) { _, value in hoehe.wrappedValue = value }
            }
        }
    }
}
