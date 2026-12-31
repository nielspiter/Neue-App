import StoreKit
import SwiftUI
import PhotoCore

/// Bezahlseite: ein Beispielzimmer mit Schritten und Preisen, was Etapio Plus bringt, beide Abos, ein Knopf und die erste Abbuchung
/// mit Tag und Betrag. Preise kommen immer von Apple; ohne Antwort steht keiner da.
struct EtapioPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var selectedID: String?
    @State private var isBuying = false
    @State private var isRestoring = false
    @State private var notice: ProfileScreen.Notice?
    @State private var promise: Reminders.Promise = .none

    struct Offer: Identifiable, Equatable {
        let id: String
        let isYearly: Bool
        let price: String
        /// Preis je Monat beim Jahresabo.
        let perMonth: String?
        let trialDays: Int

        /// Tag der ersten Abbuchung, immer im gregorianischen Kalender, auch wenn das iPhone einen anderen führt.
        static func chargeDay(now: Date, trialDays: Int, device: Calendar = .current) -> String {
            let calendar = TextLanguage.calendar(device: device)
            let charge = calendar.date(byAdding: .day, value: trialDays, to: now) ?? now
            var style = Date.FormatStyle().day().month(.wide).locale(AppLanguage.locale)
            style.calendar = calendar
            return charge.formatted(style).replacingOccurrences(of: " ", with: "\u{00A0}")
        }

        /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
        var renewalLine: String {
            let span: String = coreText(isYearly ? "period.year" : "period.month")
            let amount: String = String(format: coreText(trialDays > 0 ? "paywall.cta.then" : "paywall.cta.price"), price, span)
            return T("paywall.renewsLine", amount)
        }

        /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
        func terms(now: Date) -> String {
            guard trialDays > 0 else { return T(isYearly ? "paywall.plain.year" : "paywall.plain.month", price) }
            let day = Self.chargeDay(now: now, trialDays: trialDays)
            return T(isYearly ? "paywall.terms.year" : "paywall.terms.month", day, price)
        }
    }

    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Nur für Bildschirmfotos (Testfassung mit `-showPaywall YES`), wenn Apple keine oder fremde Preise liefert.
    private var isSample: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        let products = core.purchases.products
        return products.isEmpty || products.contains { $0.priceFormatStyle.currencyCode != "EUR" }
        #else
        return false
        #endif
    }

    private static func sample(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(AppLanguage.locale)) }

    private var offers: [Offer] {
        let purchases = core.purchases
        if isSample {
            let config = purchases.config
            return [
                Offer(id: config.yearlyID, isYearly: true, price: Self.sample(config.sampleYearlyPrice),
                      perMonth: Self.sample(config.sampleYearlyPrice / 12), trialDays: config.trialDays),
                Offer(id: config.monthlyID ?? "monthly", isYearly: false, price: Self.sample(config.sampleMonthlyPrice), perMonth: nil, trialDays: 0)
            ]
        }
        var list: [Offer] = []
        if let yearly = purchases.yearly {
            list.append(Offer(id: yearly.id, isYearly: true, price: yearly.textPrice,
                              perMonth: Money.store(yearly.price / 12, style: yearly.priceFormatStyle), trialDays: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(Offer(id: monthly.id, isYearly: false, price: monthly.textPrice, perMonth: nil,
                              trialDays: purchases.trialDays(for: monthly)))
        }
        return list
    }

    private var selected: Offer? { offers.first { $0.id == selectedID } ?? offers.first }

    var body: some View {
        Group {
            if isLarge { largePage } else { page }
        }
        .grundrissScreen()
        .task {
            await core.purchases.loadProducts()
            promise = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, active in
            if active { onClose() }
        }
        .alert(notice?.title ?? "", isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }), presenting: notice) { _ in
            Button(coreText("common.ok"), role: .cancel) {}
        } message: { Text($0.message) }
    }

    // MARK: Aufbau

    /// Das Bild wird kürzer, bevor Preise oder Bedingungen aus dem Bildschirm fallen; danach rollt die Seite.
    private var page: some View {
        FotoSeite(height: .fills(least: 200, most: 360)) { height in
            VStack(spacing: 0) {
                BeispielSchritte(height: height - 36)
                Budgetstrecke(changes: BeispielSchritte.changes, budget: BeispielSchritte.budget).accessibilityHidden(true)
            }
            .overlay(alignment: .topLeading) {
                closeButton(isOnPhoto: true).padding(.leading, Grundriss.gutter).modifier(UnterUhr())
            }
        } content: {
            VStack(alignment: .leading, spacing: 0) {
                headline
                plans.padding(.top, 20)
                buyButton.padding(.top, 14)
                finePrint.padding(.top, 14)
                links(isRow: true).padding(.top, 8)
            }
            .padding(.horizontal, Grundriss.gutter)
            .padding(.top, 20)
            .padding(.bottom, 8)
        }
    }

    /// Größte Schrift: ohne Bild, erst die Preise, der Knopf fest unten, dann Bedingungen, Vorteile und Pflichtlinks.
    private var largePage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                closeButton(isOnPhoto: false).padding(.top, 8)
                headline
                plans
                finePrint
                Hairline()
                benefits
                links(isRow: false)
            }
            .padding(.horizontal, Grundriss.gutter)
            .rollEnde()
            .padding(.bottom, PremiumMetrics.section)
        }
        .festerFuss {
            VStack(spacing: 6) {
                buyButton
                renewalLine
            }
        }
        .statusBarShield()
    }

    private func closeButton(isOnPhoto: Bool) -> some View {
        RundKnopf(symbol: "xmark", label: coreText("common.close"), isOnPhoto: isOnPhoto) {
            Haptics.tap()
            onClose()
        }
        .accessibilityIdentifier("paywall.close")
    }

    private var headline: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(isLarge ? T("paywall.headline.short") : T("paywall.headline"))
                .font(Grundriss.name)
                .tracking(-0.5)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            if !isLarge { Text(T("paywall.sub")).font(Grundriss.note) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var benefits: some View {
        VStack(alignment: .leading, spacing: 14) {
            ForEach(AppRecipe.benefits, id: \.self) { text in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Image(systemName: "checkmark").font(.system(size: 24, weight: .semibold)).accessibilityHidden(true)
                    Text(text).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    // MARK: Abos

    @ViewBuilder private var plans: some View {
        if offers.isEmpty {
            if core.purchases.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 130)
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text(coreText("paywall.unavailable")).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
                    Button(coreText("common.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(.grundrissQuiet)
                    if core.purchases.canUseDeveloperUnlock {
                        Button(coreText("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }.buttonStyle(.grundrissLink)
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(offers) { offer in
                    Hairline()
                    row(offer)
                }
                if isLarge { Hairline() }
            }
        }
    }

    /// Ein Abo als Zeile: Ring, Name, was dazugehört, rechts der Preis.
    private func row(_ offer: Offer) -> some View {
        let isOn = offer.id == selected?.id
        return Button {
            Haptics.tick()
            selectedID = offer.id
        } label: {
            HStack(alignment: isLarge ? .top : .center, spacing: 12) {
                WahlPunkt(isOn: isOn).padding(.top, isLarge ? 8 : 0)
                VStack(alignment: .leading, spacing: 1) {
                    Text(T(offer.isYearly ? "paywall.year" : "paywall.monthly")).font(Grundriss.strong)
                    if isLarge { Text(T(offer.isYearly ? "paywall.inYear" : "paywall.month", offer.price)).font(Grundriss.body) }
                    Text(detail(offer)).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if !isLarge { Text(offer.price).font(Grundriss.price).lineLimit(1).fixedSize() }
            }
            .multilineTextAlignment(.leading)
            .foregroundStyle(Grundriss.ink)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 58, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
    }

    /// „2,50 € im Monat, 7 Tage gratis“
    private func detail(_ offer: Offer) -> String {
        let trial = offer.trialDays > 0 ? T("paywall.trial", offer.trialDays) : T("paywall.trial.none")
        return [offer.perMonth.map { T("paywall.month", $0) } ?? "", trial].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    @ViewBuilder private var buyButton: some View {
        if let offer = selected {
            Button { buy(offer) } label: {
                if isBuying {
                    ProgressView().tint(Grundriss.mute)
                } else {
                    Text(offer.trialDays > 0 ? T("paywall.cta.trial", offer.trialDays) : T("paywall.cta.start"))
                }
            }
            .buttonStyle(.grundriss)
            .disabled(isBuying)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    /// Größte Schrift: Betrag und Verlängerung des gewählten Abos stehen fest am Knopf, die Bedingungen rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = selected {
            Text(offer.renewalLine)
                .font(Grundriss.note)
                .foregroundStyle(Grundriss.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .accessibilityIdentifier("paywall.renewal")
        }
    }

    // MARK: Kleingedrucktes

    private var finePrint: some View {
        VStack(alignment: .leading, spacing: isLarge ? 12 : 2) {
            if let offer = selected {
                // Betrag, Laufzeit und Kündigungsweg größer als das übrige Kleingedruckte.
                Text(offer.terms(now: CoreClock.now)).font(Grundriss.note).foregroundStyle(Grundriss.ink)
                Text(T("paywall.cancelway")).font(Grundriss.note).foregroundStyle(Grundriss.ink)
                if let note = reminderNote(offer) { Text(note) }
            }
            if isLarge { Text(T("paywall.free")) }
        }
        .font(isLarge ? Grundriss.note : Grundriss.small)
        .foregroundStyle(Grundriss.mute)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func reminderNote(_ offer: Offer) -> String? {
        guard offer.trialDays > 1 else { return nil }
        let day = Reminders.trialReminderDay(trialDays: offer.trialDays)
        switch promise {
        case .sure: return coreText("paywall.trialNote", day)
        case .ifAllowed: return coreText("paywall.trialNote.ask", day)
        case .none: return nil
        }
    }

    @ViewBuilder private func links(isRow: Bool) -> some View {
        let restoreLink = link(T("paywall.link.restore")) { restore() }
        let terms = link(T("paywall.link.terms")) { openURL(core.config.legal.terms) }
        let privacy = link(T("paywall.link.privacy")) { openURL(core.config.legal.privacy) }
        if isRow {
            HStack(spacing: 8) {
                restoreLink
                Spacer(minLength: 0)
                terms
                Spacer(minLength: 0)
                privacy
            }
        } else {
            VStack(alignment: .leading, spacing: 0) {
                restoreLink
                terms
                privacy
            }
        }
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(isLarge ? Grundriss.body : Grundriss.small)
                .foregroundStyle(Grundriss.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(minWidth: PremiumMetrics.tapTarget, minHeight: isLarge ? 60 : PremiumMetrics.tapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isRestoring)
    }

    // MARK: Kauf

    private func restore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            isRestoring = false
            notice = RestoreAnswer.of(outcome).map { ProfileScreen.Notice(title: $0.title, message: $0.message) }
        }
    }

    private func buy(_ offer: Offer) {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard !isSample, let product = core.purchases.products.first(where: { $0.id == offer.id }) else { return }
        isBuying = true
        Task { @MainActor in
            defer { isBuying = false }
            do {
                switch try await core.purchases.purchase(product) {
                case .active:
                    Haptics.success()
                    if offer.trialDays > 1, await Reminders.requestPermission() {
                        await Reminders.scheduleOnce(id: "core.trial", afterDays: Reminders.trialReminderDay(trialDays: offer.trialDays), hour: 10,
                                                     title: core.config.displayName, body: coreText("trial.notification"))
                    }
                    onClose()
                case .pending:
                    notice = ProfileScreen.Notice(title: coreText("paywall.pending.title"), message: coreText("paywall.pending.message"))
                case .cancelled:
                    break
                }
            } catch {
                notice = ProfileScreen.Notice(title: coreText("paywall.error.title"), message: error.localizedDescription)
            }
        }
    }
}

/// Was ein Vorschlag bringt, an einem anderen Zimmer als dem ersten: drei Schritte an ihrer Stelle, jeder mit seinem Preis.
/// Immer als Beispiel beschriftet.
private struct BeispielSchritte: View {
    let height: CGFloat
    static let budget = 500
    /// Höhe eines Schilds.
    private static let sign: CGFloat = 40

    static var changes: [InteriorProposal.Change] {
        let steps: [(String, Int, Int, PhotoSpot)] = [
            (T("paywall.demo.1"), 15, 35, PhotoSpot(x: 23, y: 62)),
            (T("paywall.demo.2"), 30, 70, PhotoSpot(x: 55, y: 42)),
            (T("paywall.demo.3"), 20, 50, PhotoSpot(x: 77, y: 76))
        ]
        return steps.map { title, low, high, spot in
            InteriorProposal.Change(title: title, kind: "decor", detail: "", diy: true, priceMin: low, priceMax: high, minutes: 0, spot: spot)
        }
    }

    var body: some View {
        let image = UIImage(named: "DemoKitchen") ?? UIImage()
        let changes = Self.changes
        // Auf kleinen iPhones ist das Bild zu kurz für Schilder: Dann stehen nur die Nummern darin.
        let hasLabels = height >= 236
        RaumFoto(image: image, changes: changes, marks: hasLabels ? .none : .all, tag: T("ideas.example.label"), height: height, isUnderClock: true,
                 isBrightAtTop: true)
            .overlay { if hasLabels { GeometryReader { geo in labels(changes, image: image.size, frame: geo.size) } } }
            .clipped()
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("ideas.example.label") + ": " + changes.map { $0.title + ", " + $0.priceText }.joined(separator: "; "))
    }

    private func labels(_ changes: [InteriorProposal.Change], image: CGSize, frame: CGSize) -> some View {
        // Oberkante der drei Schilder, jedes über seiner Stelle. Das dritte beginnt erst unter der zweiten Stelle: Lange Namen
        // reichen weit nach links und deckten sie sonst zu.
        let second = SpotMap.position(changes[1].spot ?? PhotoSpot(x: 50, y: 50), image: image, frame: frame).y
        // Das zweite steht über den Griffen der Hängeschränke; ist das Bild dafür zu kurz, unter der Uhr.
        let handles = SpotMap.position(PhotoSpot(x: 60, y: 30), image: image, frame: frame).y
        let upper = frame.height >= 310 ? handles - Self.sign - 2 : max(frame.height * 0.2, 62)
        let tops: [CGFloat] = [frame.height * 0.38, upper, max(frame.height * 0.5, second + 14)]
        // Der Strich der ersten Stelle endet im Schild, nicht an seiner runden Ecke.
        let first = SpotMap.position(changes[0].spot ?? PhotoSpot(x: 50, y: 50), image: image, frame: frame).x
        return ZStack(alignment: .topLeading) {
            ForEach(changes.indices, id: \.self) { index in
                let point = SpotMap.position(changes[index].spot ?? PhotoSpot(x: 50, y: 50), image: image, frame: frame)
                StellenStrich(from: point, to: CGPoint(x: point.x, y: tops[index] + Self.sign / 2))
                StellenPunkt().position(point)
            }
            label(1, changes[0]).padding(.leading, min(8, max(6, first - 18))).offset(y: tops[0])
            label(2, changes[1]).padding(.leading, frame.width * 0.45).offset(y: tops[1])
            label(3, changes[2]).padding(.trailing, 12).frame(width: frame.width, alignment: .trailing).offset(y: tops[2])
        }
        .frame(width: frame.width, height: frame.height, alignment: .topLeading)
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    private func label(_ number: Int, _ change: InteriorProposal.Change) -> some View {
        HStack(spacing: 8) {
            SchildNummer(number: number)
            VStack(alignment: .leading, spacing: 0) {
                Text(change.title).font(Grundriss.smallStrong)
                Text(change.priceText).font(Grundriss.small)
            }
            .lineLimit(1)
            .fixedSize()
        }
        .foregroundStyle(Color(hex: Grundriss.inkHex))
        .padding(.leading, 9)
        .padding(.trailing, 12)
        .frame(height: Self.sign)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.white).shadow(color: .black.opacity(0.14), radius: 6, y: 1))
    }
}

/// Antwort nach „Käufe wiederherstellen“; `nil` = nichts zu sagen (gefunden oder abgebrochen).
struct RestoreAnswer {
    let title: String
    let message: String

    static func of(_ outcome: Purchases.RestoreOutcome) -> RestoreAnswer? {
        switch outcome {
        case .restored, .cancelled:
            return nil
        case .notFound:
            return RestoreAnswer(title: coreText("paywall.restore.none.title"), message: coreText("paywall.restore.none.message"))
        case .unreachable:
            return RestoreAnswer(title: coreText("paywall.restore"), message: coreText("paywall.restore.unreachable"))
        }
    }
}
