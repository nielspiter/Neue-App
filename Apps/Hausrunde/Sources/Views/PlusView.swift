import SwiftUI
import StoreKit
import PhotoCore

/// Bezahlseite von Lapio: oben die Lupe mit dir und deiner Bestzeit, darunter die zwei Tarife, unten fest der Knopf.
/// Kauf, Wiederherstellen und Zugang laufen über den Kern (`Purchases`). Dieselben Regeln wie dort: Schließen geht immer, groß
/// steht der Betrag, den Apple abbucht, und unter dem Knopf der Tag der ersten Abbuchung.
struct PlusView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var size
    @State private var yearly = true
    @State private var isBusy = false
    @State private var note: String?
    @State private var promise: Reminders.Promise = .ifAllowed
    /// Kleines iPhone: Beide Tarife müssen ohne Rollen zu sehen sein; das Bild wird niedriger, die Leistungen folgen darunter.
    @State private var short = false
    private var linesBelow: Bool { short || size.isAccessibilitySize }

    /// So wenig Höhe über dem Knopf (pt) gilt als kleines iPhone.
    static func isShort(_ height: CGFloat) -> Bool { height > 0 && height < 500 }

    private var purchases: Purchases { core.purchases }

    /// Ein Tarif mit dem Preis, den Apple abbucht; `product` fehlt nur bei den Beispielpreisen der Bildschirmfotos.
    struct Offer {
        let product: Product?
        let price: String
        let trialDays: Int
        /// Nur beim Jahr, und nur wenn es wirklich günstiger ist als zwölf Monate.
        var perMonth: String?
    }

    private var year: Offer? {
        guard let product = purchases.yearly else { return sample(purchases.config.sampleYearlyPrice, isYear: true) }
        let month = product.price / 12
        let cheaper = purchases.monthly.map { month < $0.price } ?? false
        return Offer(product: product, price: product.displayPrice, trialDays: purchases.trialDays(for: product),
                     perMonth: cheaper ? month.formatted(product.priceFormatStyle) : nil)
    }

    private var month: Offer? {
        guard let product = purchases.monthly else { return sample(purchases.config.sampleMonthlyPrice, isYear: false) }
        return Offer(product: product, price: product.displayPrice, trialDays: purchases.trialDays(for: product))
    }

    /// Beispielpreise gibt es nur in Bildschirmfotos (`-seedDemo YES`), nie in der App aus dem App Store.
    private func sample(_ value: Double, isYear: Bool) -> Offer? {
        #if DEBUG
        guard DemoData.requested else { return nil }
        func text(_ v: Double) -> String { v.formatted(.currency(code: "EUR").locale(LanguageChoice.locale)) }
        return Offer(product: nil, price: text(value), trialDays: purchases.config.trialDays, perMonth: isYear ? text(value / 12) : nil)
        #else
        return nil
        #endif
    }

    private var selected: Offer? { yearly ? (year ?? month) : (month ?? year) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ZStack(alignment: .topLeading) {
                    // Größte Schrift: gleich zum Preis, das Bild entfällt.
                    // Kleines iPhone: Die Lupe bleibt zur Mitte hin; auf der Suche nach freiem Platz läge sie auf dem Kreuz zum Schließen.
                    if !size.isAccessibilitySize {
                        RouteRace(shape: RouteGlyph.sample, mine: 4520, best: 4550, names: (T("rec.legend.you"), T("routes.best")), avoidsLine: !short)
                            .frame(maxWidth: .infinity).frame(height: short ? 156 : 176)
                    }
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").font(.system(size: 17, weight: .semibold)).foregroundStyle(S.ink)
                            .frame(width: 44, height: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(T("plus.close"))
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("paywall.headline")).font(S.head(30)).foregroundStyle(S.ink)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                        .accessibilityAddTraits(.isHeader)
                    if !linesBelow { PlusLines() }
                }
                .fixedSize(horizontal: false, vertical: true)
                offers
                if linesBelow { PlusLines() }
                Text(T("paywall.free")).font(S.text(14)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
                // Bei sehr großer Schrift scrollt das Kleingedruckte mit, sonst verdeckte es die Tarife.
                if size.isAccessibilitySize { small }
            }
            .padding(.horizontal, 16).padding(.bottom, 24)
        }
        .onGeometryChange(for: Bool.self) { Self.isShort($0.size.height) } action: { short = $0 }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 10) {
                buyButton
                if !size.isAccessibilitySize { small }
            }
            .padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 4)
            .hrFadeAbove()
        }
        .hrScreen()
        .task { await purchases.loadProducts() }
        .task { promise = await Reminders.promise() }
        .onChange(of: purchases.hasAccess) { _, on in if on { dismiss() } }
    }

    @ViewBuilder private var offers: some View {
        if year == nil, month == nil {
            VStack(alignment: .leading, spacing: 10) {
                Text(T(purchases.isLoading ? "plus.loading" : "plus.unavailable")).font(S.text(16)).foregroundStyle(S.ink)
                if !purchases.isLoading {
                    Button(T("plus.retry")) { Task { await purchases.reloadProducts() } }.buttonStyle(OutlineButtonStyle())
                    if purchases.canUseDeveloperUnlock {
                        Button(T("plus.test")) { purchases.setDeveloperUnlock(true) }.font(S.text(14)).tint(S.ink)
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                if let year { row(T("plus.year"), year, note: year.perMonth.map { T("plus.perMonth", $0) }, on: yearly) { yearly = true } }
                if year != nil, month != nil { Rectangle().fill(S.hair).frame(height: 1) }
                if let month { row(T("plus.month"), month, note: nil, on: !yearly) { yearly = false } }
            }
        }
    }

    private func row(_ title: String, _ offer: Offer, note: String?, on: Bool, action: @escaping () -> Void) -> some View {
        Button {
            action()
            Haptics.tick()
        } label: {
            let price = Text(offer.price).font(S.num(26, bold: false)).foregroundStyle(S.ink).monospacedDigit().lineLimit(1).fixedSize()
            HStack(spacing: 14) {
                Image(systemName: on ? "checkmark.circle.fill" : "circle").font(.system(size: 22)).foregroundStyle(on ? S.ink : S.track)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(S.text(18, weight: .medium)).foregroundStyle(S.ink)
                    if size.isAccessibilitySize { price }
                    if let note { Text(note).font(S.text(13)).foregroundStyle(S.sub) }
                }
                Spacer(minLength: 8)
                if !size.isAccessibilitySize { price }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .frame(minHeight: 62)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private var buyButton: some View {
        Button {
            Task { await buy() }
        } label: {
            if isBusy {
                ProgressView().tint(S.onAc)
            } else if let selected, selected.trialDays > 0 {
                Text(T("plus.try", selected.trialDays))
            } else {
                Text(T("plus.buy"))
            }
        }
        .buttonStyle(StartButtonStyle(height: 56))
        .disabled(isBusy || selected == nil)
        .opacity(selected == nil ? 0.4 : 1)
    }

    private var small: some View {
        VStack(spacing: 6) {
            if let note { Text(note).font(S.text(14, weight: .medium)).foregroundStyle(S.ink) }
            if let selected {
                Text(Self.terms(price: selected.price, isYear: yearly && year != nil || month == nil, trialDays: selected.trialDays, today: .now))
                    .font(S.text(13)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
                if let line = TrialReminder.line(trialDays: selected.trialDays, today: .now, promise: promise) {
                    Text(line).font(S.text(13)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
                }
            }
            // In einer Zeile; passt es nicht (große Schrift, lange Sprache), untereinander.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 20) { links }
                VStack(spacing: 0) { links }
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder private var links: some View {
        link(T("plus.restore")) { Task { note = await purchases.restore() ? T("me.restore.ok") : T("me.restore.none") } }
        link(T("plus.terms")) { openURL(core.config.legal.terms) }
        link(T("me.privacy.link")) { openURL(core.config.legal.privacy) }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(S.text(13)).foregroundStyle(S.sub).lineLimit(1).frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Kleingedrucktes mit Betrag, Zeitraum und dem Tag der ersten Abbuchung.
    static func terms(price: String, isYear: Bool, trialDays: Int, today: Date) -> String {
        let amount = T(isYear ? "plus.amount.year" : "plus.amount.month", price)
        guard trialDays > 0 else { return T("plus.fine", amount) }
        let day = Calendar.current.date(byAdding: .day, value: trialDays, to: today) ?? today
        // Betrag, Tag und der Weg zum Kündigen, mit den Namen, die in der App stehen.
        return T("plus.fine.trial", day.formatted(.dateTime.day().month(.wide).year().locale(LanguageChoice.locale)), amount,
                 T("tab.me"), T("me.manage"))
    }

    private func buy() async {
        guard let selected, let product = selected.product else { return }
        isBusy = true
        defer { isBusy = false }
        do {
            switch try await purchases.purchase(product) {
            case .active:
                Haptics.success()
                // Auch nach dem Schließen: iOS fragt nach Mitteilungen erst, wenn jemand den Test wirklich begonnen hat.
                if let plan = TrialReminder.Plan(trialDays: selected.trialDays, from: .now) {
                    Task { if await Reminders.requestPermission() { await TrialReminder.schedule(plan) } }
                }
                dismiss()
            case .pending: note = T("plus.pending")
            case .cancelled: break
            }
        } catch {
            note = error.localizedDescription
        }
    }
}

/// Was Plus kann, in drei Zeilen (Bezahlseite und „Ich“).
struct PlusLines: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(["live", "splits", "year"], id: \.self) { Text(T("paywall.b.\($0)")) }
        }
        .font(S.text(16)).foregroundStyle(S.ink)
        .fixedSize(horizontal: false, vertical: true)
    }
}
