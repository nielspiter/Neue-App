import StoreKit
import SwiftData
import SwiftUI
import PhotoCore

/// Ein Abo, wie es die Bezahlseite zeigt. Preise kommen immer von Apple.
struct PlanZeile: Identifiable, Equatable {
    let id: String
    let jaehrlich: Bool
    let preis: String
    /// Preis je Monat beim Jahresabo.
    let jeMonat: String?
    let gratisTage: Int

    /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
    var renewalLine: String {
        let span: String = CoreText.current(jaehrlich ? "period.year" : "period.month")
        let amount: String = String(format: CoreText.current(gratisTage > 0 ? "paywall.cta.then" : "paywall.cta.price"), preis, span)
        return T("paywall.renewsLine", amount)
    }

    /// Erste Abbuchung mit Tag und Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
    func bedingungen(ab jetzt: Date) -> String {
        let betrag = T(jaehrlich ? "paywall.amount.year" : "paywall.amount.month", preis)
        guard gratisTage > 0 else { return T("paywall.terms.today", betrag) }
        let tag = Calendar.current.date(byAdding: .day, value: gratisTage, to: jetzt) ?? jetzt
        return T("paywall.terms.trial", tag.formatted(Datum.stil.day().month(.wide).year()), betrag)
    }

    /// Nur für Bildschirmfotos.
    static func beispiel(_ value: Double) -> String { value.formatted(.currency(code: "EUR").locale(FundLanguage.locale)) }
}

extension CoreServices {
    /// Schon verbrauchte Gratis-Einschätzungen. `-shotUsed YES` zeigt sie für Bildschirmfotos als verbraucht.
    var gratisGenutzt: Int {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "shotUsed") { return gate.freeScans }
        #endif
        return max(gate.freeScans - gate.freeScansLeft, 0)
    }
}

/// Bezahlseite: drei Stücke auf einem Brett, was das Abo bringt, beide Abos mit vollem Preis, die erste Abbuchung mit Tag
/// und Betrag, ein Knopf. Ohne Antwort von Apple steht kein Preis da.
struct FundPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(filter: #Predicate<Find> { $0.inCollection == true }, sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    @State private var gewaehlt: String?
    @State private var kauft = false
    @State private var laedt = false
    @State private var meldung: Kaufmeldung?
    @State private var erinnerung: Reminders.Promise = .none

    private var gross: Bool { typeSize.isAccessibilitySize }

    /// Nur für Bildschirmfotos (Testfassung mit `-showPaywall YES`), wenn Apple keine oder fremde Preise liefert.
    private var mitBeispielpreis: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        let products = core.purchases.products
        return products.isEmpty || products.contains { $0.priceFormatStyle.currencyCode != "EUR" }
        #else
        return false
        #endif
    }

    private var angebote: [PlanZeile] {
        let purchases = core.purchases
        if mitBeispielpreis {
            let config = purchases.config
            return [
                PlanZeile(id: config.yearlyID, jaehrlich: true, preis: PlanZeile.beispiel(config.sampleYearlyPrice),
                          jeMonat: PlanZeile.beispiel(config.sampleYearlyPrice / 12), gratisTage: config.trialDays),
                PlanZeile(id: config.monthlyID ?? "monthly", jaehrlich: false, preis: PlanZeile.beispiel(config.sampleMonthlyPrice),
                          jeMonat: nil, gratisTage: 0)
            ]
        }
        var list: [PlanZeile] = []
        if let yearly = purchases.yearly {
            list.append(PlanZeile(id: yearly.id, jaehrlich: true, preis: yearly.textPrice,
                                  jeMonat: Money.store(yearly.price / 12, style: yearly.priceFormatStyle), gratisTage: purchases.trialDays(for: yearly)))
        }
        if let monthly = purchases.monthly {
            list.append(PlanZeile(id: monthly.id, jaehrlich: false, preis: monthly.textPrice, jeMonat: nil,
                                  gratisTage: purchases.trialDays(for: monthly)))
        }
        return list
    }

    private var angebot: PlanZeile? { angebote.first { $0.id == gewaehlt } ?? angebote.first }

    /// Der Satz über die drei Funde steht nur da, wenn die Gratis-Einschätzungen wirklich verbraucht sind.
    private var titel: String {
        core.gate.freeScans == 3 && core.gratisGenutzt >= 3 ? T("paywall.used") : T("paywall.headline")
    }

    var body: some View {
        GeometryReader { geo in
            let klein = geo.size.height <= 560
            ScrollView {
                // iPhone SE und größte Schrift: Was unter den Abos nicht mehr ganz Platz hat, beginnt erst unter dem Knopf, nie halb.
                WholeBlocks(viewport: gross ? geo.size.height - 25 : klein ? geo.size.height - 5 : .infinity) {
                    if gross {
                        VStack(alignment: .leading, spacing: 0) {
                            kopf
                            // Kleines iPhone: etwas kleiner, damit beide Preise über dem festen Knopf stehen.
                            plaene.dynamicTypeSize(...(klein ? DynamicTypeSize.accessibility1 : .accessibility5)).padding(.top, klein ? 8 : 16)
                        }
                        kleingedrucktes.padding(.top, 14)
                        versprechen.padding(.top, 24)
                        verweise.padding(.top, 8)
                    } else {
                        VStack(alignment: .leading, spacing: 0) {
                            kopf
                            Schaufenster(finds: finds, hoehe: klein ? 84 : 142).padding(.top, klein ? 12 : 28)
                            versprechen.padding(.top, klein ? 14 : 20)
                            plaene.padding(.top, klein ? 10 : 14)
                        }
                        kleingedrucktes.padding(.top, 12)
                    }
                }
                .padding(.horizontal, Inv.edge)
                .padding(.top, 5)
                .padding(.bottom, 16)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if gross {
                // Knopf, Betrag und Verlängerung stehen fest: Preise und Bedingungen rollen darüber, die Verweise folgen am Ende der Seite.
                if angebot != nil {
                    KnopfLeiste(linie: false) {
                        kaufknopf
                        renewalLine.dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    }
                }
            } else {
                VStack(spacing: 4) {
                    kaufknopf
                    renewalLine.padding(.top, 2)
                    verweise
                }
                .padding(.horizontal, Inv.edge)
                .padding(.top, 8)
                .background(Inv.paper.ignoresSafeArea(edges: .bottom))
            }
        }
        .background(Inv.paper.ignoresSafeArea())
        .task {
            await core.purchases.loadProducts()
            erinnerung = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, frei in
            if frei { onClose() }
        }
        .kaufmeldung($meldung)
    }

    private var kopf: some View {
        Seitentitel(text: titel) {
            Button(action: onClose) { Kopfkreis(symbol: "xmark") }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
                .accessibilityIdentifier("paywall.close")
        }
    }

    /// Was das Abo bringt und was ohne Abo frei bleibt.
    private var versprechen: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(T("paywall.day", FairUse.dailyCap)).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
            Text(T("paywall.month.limit", FairUse.monthlyCap)).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Abos

    @ViewBuilder
    private var plaene: some View {
        if !angebote.isEmpty {
            VStack(spacing: 0) {
                ForEach(angebote) { plan in
                    Rectangle().fill(Inv.line).frame(height: 1)
                    zeile(plan)
                }
                Rectangle().fill(Inv.line).frame(height: 1)
            }
        } else if core.purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity, minHeight: 130)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                Text(CoreText.current("paywall.unavailable")).font(InvFont.text(17)).foregroundStyle(Inv.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button(CoreText.current("common.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(.leise)
                if core.purchases.canUseDeveloperUnlock {
                    InvLink(title: CoreText.current("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }
                }
            }
        }
    }

    private func zeile(_ plan: PlanZeile) -> some View {
        let an = plan.id == angebot?.id
        return Button {
            Haptics.tick()
            gewaehlt = plan.id
        } label: {
            HStack(alignment: gross ? .top : .center, spacing: 14) {
                Haken(an: an).padding(.top, gross ? 6 : 0)
                Reihe(alignment: .center) {
                    VStack(alignment: .leading, spacing: 1) {
                        Text(T(plan.jaehrlich ? "paywall.year" : "paywall.month")).font(InvFont.text(17, weight: .semibold))
                        neben(plan.gratisTage > 0 ? T("paywall.trial", plan.gratisTage) : T("paywall.noTrial"))
                    }
                } trailing: {
                    VStack(alignment: gross ? .leading : .trailing, spacing: 1) {
                        // Der volle Betrag steht nie ohne seinen Zeitraum da.
                        betragszeile(plan).lineLimit(1).minimumScaleFactor(0.6)
                        // Größte Schrift: Der Jahresbetrag umgerechnet auf den Monat entfällt, sonst rutscht der Monatspreis hinter den Knopf.
                        if !gross, let jeMonat = plan.jeMonat { neben(T("paywall.perMonth", jeMonat)) }
                    }
                    .layoutPriority(1)
                }
            }
            .foregroundStyle(Inv.ink)
            .multilineTextAlignment(.leading)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(an ? [.isButton, .isSelected] : .isButton)
    }

    /// „34,99 € im Jahr“
    private func betragszeile(_ plan: PlanZeile) -> Text {
        let zeitraum: String = T(plan.jaehrlich ? "paywall.inYear" : "paywall.inMonth")
        let betrag = Text(plan.preis).font(InvFont.wert(20, relativeTo: .title3))
        return betrag + Text(" " + zeitraum).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
    }

    private func neben(_ text: String) -> some View {
        Text(text).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
    }

    /// Steht fest am Kaufknopf: Betrag und Verlängerung des gewählten Abos sind so immer zu sehen, auch wenn die Bedingungen rollen.
    @ViewBuilder private var renewalLine: some View {
        if let offer = angebot {
            Text(offer.renewalLine)
                .font(InvFont.text(13, relativeTo: .footnote))
                .foregroundStyle(Inv.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("paywall.renewal")
        }
    }

    @ViewBuilder
    private var kleingedrucktes: some View {
        if let angebot {
            VStack(alignment: .leading, spacing: 4) {
                // Tag und Betrag der ersten Abbuchung stehen deutlich da, nicht im Kleingedruckten.
                Text(angebot.bedingungen(ab: CoreClock.now))
                    .font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.ink)
                if let satz = erinnerungssatz(angebot) {
                    Text(satz).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Erinnerung nur versprechen, wenn sie kommen kann; der Tag ist der, an dem der Kern sie wirklich plant.
    private func erinnerungssatz(_ plan: PlanZeile) -> String? {
        guard plan.gratisTage > 1 else { return nil }
        let tag = Reminders.trialReminderDay(trialDays: plan.gratisTage)
        switch erinnerung {
        case .sure: return T("paywall.reminder", tag)
        case .ifAllowed: return T("paywall.reminder.ask", tag)
        case .none: return nil
        }
    }

    @ViewBuilder
    private var kaufknopf: some View {
        if let angebot {
            Button { kaufen(angebot) } label: {
                if kauft { ProgressView().tint(Inv.blue) } else { Text(angebot.gratisTage > 0 ? T("paywall.cta.trial", angebot.gratisTage) : T("paywall.cta.start")) }
            }
            .buttonStyle(.haupt)
            .disabled(kauft)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    // MARK: Verweise

    @ViewBuilder
    private var verweise: some View {
        if gross {
            VStack(alignment: .leading, spacing: 0) {
                laden
                bedingungen
                datenschutz
            }
        } else {
            HStack(spacing: 8) {
                laden
                Spacer(minLength: 0)
                bedingungen
                Spacer(minLength: 0)
                datenschutz
            }
        }
    }

    private var laden: some View { verweis(CoreText.current("paywall.restore"), wiederherstellen) }
    private var bedingungen: some View { verweis(T("paywall.terms.link")) { openURL(core.config.legal.terms) } }
    private var datenschutz: some View { verweis(CoreText.current("paywall.privacy")) { openURL(core.config.legal.privacy) } }

    private func verweis(_ title: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(laedt)
    }

    // MARK: Kauf

    private func wiederherstellen() {
        guard !laedt else { return }
        laedt = true
        Task { @MainActor in
            let outcome = await core.purchases.restorePurchases()
            laedt = false
            meldung = Kaufmeldung.nach(outcome)
        }
    }

    private func kaufen(_ plan: PlanZeile) {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard !mitBeispielpreis, let product = core.purchases.products.first(where: { $0.id == plan.id }) else { return }
        kauft = true
        Task { @MainActor in
            defer { kauft = false }
            do {
                switch try await core.purchases.purchase(product) {
                case .active:
                    Haptics.success()
                    if plan.gratisTage > 1, await Reminders.requestPermission() {
                        await Reminders.scheduleOnce(id: "core.trial", afterDays: Reminders.trialReminderDay(trialDays: plan.gratisTage), hour: 10,
                                                     title: core.config.displayName, body: CoreText.current("trial.notification"))
                    }
                    onClose()
                case .pending:
                    meldung = Kaufmeldung(titel: CoreText.current("paywall.pending.title"), text: CoreText.current("paywall.pending.message"))
                case .cancelled:
                    break
                }
            } catch {
                meldung = Kaufmeldung(titel: CoreText.current("paywall.error.title"), text: error.localizedDescription)
            }
        }
    }
}

/// Rückmeldung zu Kauf und Wiederherstellen.
struct Kaufmeldung: Equatable {
    let titel: String
    let text: String

    /// `nil` = nichts zu sagen: gefunden oder mit Absicht abgebrochen.
    static func nach(_ outcome: Purchases.RestoreOutcome) -> Kaufmeldung? {
        switch outcome {
        case .restored, .cancelled:
            return nil
        case .notFound:
            return Kaufmeldung(titel: CoreText.current("paywall.restore.none.title"), text: CoreText.current("paywall.restore.none.message"))
        case .unreachable:
            return Kaufmeldung(titel: CoreText.current("paywall.error.title"), text: CoreText.current("paywall.restore.unreachable"))
        }
    }
}

extension View {
    func kaufmeldung(_ meldung: Binding<Kaufmeldung?>) -> some View {
        alert(meldung.wrappedValue?.titel ?? "", isPresented: Binding(get: { meldung.wrappedValue != nil }, set: { if !$0 { meldung.wrappedValue = nil } }),
              presenting: meldung.wrappedValue) { _ in
            Button(T("common.ok"), role: .cancel) {}
        } message: { Text($0.text) }
    }
}

/// Das einmalige Angebot nach der ersten gesicherten Einschätzung, am eigenen Stück. Schließen geht sofort; die Gratis-Einschätzungen
/// bleiben unverändert.
enum Erstangebot {
    static let key = "fundwert.firstOfferShown"

    /// `true` genau einmal: nach einem gesicherten eigenen Ergebnis und ohne Abo.
    static func faellig(gesichert: Bool, hatZugang: Bool, defaults: UserDefaults = .standard) -> Bool {
        guard gesichert, !hatZugang, !defaults.bool(forKey: key) else { return false }
        defaults.set(true, forKey: key)
        return true
    }
}

/// Bis zu drei Stücke zusammen auf einem weißen Brett, vom kleinsten zum größten Preis: eigene Funde oder, wenn es noch keinen gibt, die
/// Beispiele. Ihre Größen passen zueinander; die Preise stehen darunter, deshalb hat das Brett hier keinen blauen Teil.
struct Schaufenster: View {
    let finds: [Find]
    /// Höhe des größten Stücks.
    let hoehe: CGFloat

    static func auswahl(_ finds: [Find]) -> [Schaustueck] {
        let own = Array(finds.lazy.map { Schaustueck($0) }.filter { $0.wert.enden != nil && !$0.foto.fehlt }.prefix(3))
        guard !own.isEmpty else { return [.beispiel(.auto), .beispiel(.stuhl), .beispiel(.krug)] }
        return own.sorted { ($0.wert.spanne?.high ?? 0) < ($1.wert.spanne?.high ?? 0) }
    }

    var body: some View {
        let stuecke = Self.auswahl(finds)
        VStack(spacing: 10) {
            ZStack(alignment: .bottom) {
                Preisbrett(tiefe: 24, kante: 10)
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(stuecke) { stueck in
                        StueckAufBrett(foto: stueck.foto, brett: false, hoehe: hoehe, breite: 104, mass: stueck.mass)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.bottom, 19)
            }
            .accessibilityHidden(true)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                ForEach(stuecke) { stueck in
                    Text(stueck.wert.text).font(InvFont.text(17)).monospacedDigit().foregroundStyle(Inv.ink)
                        .lineLimit(1).minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                        .accessibilityLabel(stueck.vorlesen)
                }
            }
            .padding(.horizontal, 10)
            if stuecke.contains(where: { $0.find == nil }) {
                Text(T("sample.word")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                    .padding(.top, -4)
            }
        }
        .frame(maxWidth: .infinity)
    }
}
