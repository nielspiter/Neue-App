import SwiftUI
import StoreKit
import PhotoCore

/// Runde mit fester Lupe und zwei Wörtern daneben. Alle Maße hängen nur an der Höhe, nie an der Sprache: Das Bild steht überall gleich, das
/// Kreuz zum Schließen hat seine eigene Fläche links davon, und rund um die Lupe bleibt die Strecke sichtbar.
struct PlusPicture: View {
    let height: CGFloat
    static func lens(_ height: CGFloat) -> CGFloat { height > 120 ? 46 : 28 }
    static func width(_ height: CGFloat) -> CGFloat { (height * 1.42).rounded() }

    var body: some View {
        HStack(spacing: 16) {
            RouteRace(shape: RouteGlyph.sample, mine: 4520, best: 4550, lens: Self.lens(height), isFixed: true)
                .frame(width: Self.width(height), height: height)
            VStack(alignment: .leading, spacing: 6) {
                name(T("rec.legend.you"), S.ink)
                name(T("routes.best"), S.flag)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityHidden(true)
    }

    private func name(_ word: String, _ color: Color) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text(word).font(S.fixed(14, medium: true)).foregroundStyle(S.ink).lineLimit(2).fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Bezahlseite von Lapio: oben die Lupe mit dir und deiner Bestzeit, darunter die zwei Tarife, unten fest der Knopf.
/// Kauf, Wiederherstellen und Zugang laufen über den Kern (`Purchases`). Dieselben Regeln wie dort: Schließen geht immer, groß
/// steht der Betrag, den Apple abbucht, und unter dem Knopf der Tag der ersten Abbuchung.
struct PlusView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var size
    @State private var yearly = DemoData.shot("shotMonthly") == nil
    @State private var isBusy = false
    @State private var note: String?
    @State private var promise: Reminders.Promise = .ifAllowed
    /// Kleines iPhone: Bild, Titel, Nutzen, beide Tarife und der Gratis-Satz müssen ohne Rollen zu sehen sein. Alles wird knapper.
    @State private var short = false

    /// Höhe der ganzen Seite (pt), unter der die knappe Fassung gilt.
    static func isShort(_ height: CGFloat) -> Bool { height > 0 && height < 700 }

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
        return Offer(product: product, price: product.textPrice, trialDays: purchases.trialDays(for: product),
                     perMonth: cheaper ? Money.store(month, style: product.priceFormatStyle) : nil)
    }

    private var month: Offer? {
        guard let product = purchases.monthly else { return sample(purchases.config.sampleMonthlyPrice, isYear: false) }
        return Offer(product: product, price: product.textPrice, trialDays: purchases.trialDays(for: product))
    }

    /// Beispielpreise gibt es nur in Bildschirmfotos (`-seedDemo YES`), nie in der App aus dem App Store.
    private func sample(_ value: Double, isYear: Bool) -> Offer? {
        #if DEBUG
        guard DemoData.requested else { return nil }
        func text(_ v: Double) -> String { v.formatted(.currency(code: "EUR").locale(LanguageChoice.locale)) }
        return Offer(product: nil, price: text(value), trialDays: isYear ? purchases.config.trialDays : 0, perMonth: isYear ? text(value / 12) : nil)
        #else
        return nil
        #endif
    }

    private var selected: Offer? { yearly ? (year ?? month) : (month ?? year) }

    var body: some View {
        GeometryReader { page in
            content.onAppear { short = Self.isShort(page.size.height) }
                .onChange(of: page.size.height) { _, height in short = Self.isShort(height) }
        }
        .hrScreen()
        .task { await purchases.loadProducts() }
        .task { promise = await Reminders.promise() }
        .onChange(of: purchases.hasAccess) { _, on in if on { dismiss() } }
    }

    private var large: Bool { size.isAccessibilitySize }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: short ? 6 : 14) {
                HStack(alignment: .top, spacing: 0) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").font(.system(size: 17, weight: .semibold)).foregroundStyle(S.ink)
                            .frame(width: 44, height: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(T("plus.close"))
                    // Größte Schrift: gleich zum Preis, das Bild entfällt.
                    if !large { PlusPicture(height: short ? 100 : 154).padding(.top, 8) }
                }
                VStack(alignment: .leading, spacing: short ? 4 : 8) {
                    headline
                    if !large {
                        if short { Text(T("paywall.short")).font(S.text(15)).foregroundStyle(S.ink) } else { PlusLines() }
                    }
                    if short, !large { free }
                }
                .fixedSize(horizontal: false, vertical: true)
                offers.padding(.top, large && !short ? 10 : 0)
                if large { PlusLines(spacing: 10).padding(.top, 10) }
                if !short || large { free }
                // Bei sehr großer Schrift scrollt das Kleingedruckte mit, sonst verdeckte es die Tarife.
                if large { small }
            }
            .padding(.horizontal, 16).padding(.bottom, short ? 12 : 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: short ? 6 : 10) {
                buyButton
                if !large { small }
            }
            .padding(.horizontal, 16).padding(.top, short ? 6 : 10).padding(.bottom, large ? 10 : (short ? 0 : 4))
            .hrFadeAbove()
        }
    }

    /// Zwei Zeilen; auf dem kleinen iPhone 26 pt mit 30 pt Zeilenabstand (Jost bringt von sich aus viel Luft mit).
    private var headline: some View {
        VStack(alignment: .leading, spacing: short && !large ? -5 : 0) {
            ForEach(Array(T("paywall.headline").components(separatedBy: "\n").enumerated()), id: \.offset) { _, line in
                Text(line).font(S.head(short && !large ? 26 : 30)).foregroundStyle(S.ink).hrLine(short && !large ? 26 : 30, short && !large ? 37 : 40)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var free: some View {
        Text(T("paywall.free")).font(S.text(14)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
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
                Image(systemName: on ? "checkmark.circle.fill" : "circle").font(.system(size: 22)).foregroundStyle(on ? S.ink : S.past)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(S.text(18, weight: .medium)).foregroundStyle(S.ink)
                    if size.isAccessibilitySize { price }
                    if let note { Text(note).font(S.text(14)).foregroundStyle(S.sub) }
                }
                Spacer(minLength: 8)
                if !size.isAccessibilitySize { price }
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility3)
            .padding(.vertical, large && !short ? 8 : 0)
            .frame(minHeight: short ? 56 : 66)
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
            } else {
                VStack(spacing: 0) {
                    Text(selected.map { $0.trialDays > 0 ? T("plus.try", $0.trialDays) : T("plus.buy") } ?? T("plus.buy"))
                    // Größte Schrift: Das Kleingedruckte steht weiter unten, darum nennt der Knopf selbst, was es kostet.
                    if large, let selected { Text(Self.buttonCost(price: selected.price, isYear: isYear, trialDays: selected.trialDays)).font(S.text(17)) }
                }
                .padding(.vertical, large ? 6 : 0)
            }
        }
        .buttonStyle(StartButtonStyle(height: 56))
        .disabled(isBusy || selected == nil)
        .opacity(selected == nil ? 0.4 : 1)
    }

    private var isYear: Bool { yearly && year != nil || month == nil }

    /// „danach 24,99 € im Jahr, verlängert sich“; ohne Gratis-Tage ohne „danach“.
    static func buttonCost(price: String, isYear: Bool, trialDays: Int) -> String {
        let amount = T(isYear ? "plus.amount.year" : "plus.amount.month", price)
        return T("paywall.renewsLine", trialDays > 0 ? T("plus.then", amount) : amount)
    }

    private var small: some View {
        VStack(spacing: 6) {
            if let note { Text(note).font(S.text(14, weight: .medium)).foregroundStyle(S.ink) }
            if let selected {
                Text(Self.terms(price: selected.price, isYear: isYear, trialDays: selected.trialDays, today: .now))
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
        link(T("plus.restore")) { Task { note = await purchases.restorePurchases().note } }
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
        let day = TextLanguage.calendar.date(byAdding: .day, value: trialDays, to: today) ?? today
        // Betrag, Verlängerung, Tag und der Weg zum Kündigen, mit den Namen, die in der App stehen.
        return T("plus.fine.trial", day.formatted(.appDate.day().month(.wide).year()), T("paywall.renewsLine", amount),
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
            note = T("plus.failed")
        }
    }
}

/// Was Plus kann, in drei Zeilen (Bezahlseite und „Ich“).
struct PlusLines: View {
    var spacing: CGFloat = 4

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            ForEach(["live", "splits", "year"], id: \.self) { Text(T("paywall.b.\($0)")) }
        }
        .font(S.text(16)).foregroundStyle(S.ink)
        .fixedSize(horizontal: false, vertical: true)
    }
}
