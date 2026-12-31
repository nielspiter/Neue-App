import SwiftUI
import StoreKit
import PhotoCore

/// Öffnet die Bezahlseite von überall. Eigener Schalter statt `core.isPaywallPresented`, weil diese App ihre eigene Seite zeigt.
@MainActor
@Observable
final class Kasse {
    static let shared = Kasse()
    var offen = false

    /// Dienste erzeugen; das Startargument `-showPaywall YES` (nur Bildschirmfotos) öffnet die eigene Seite statt der des Kerns.
    static func dienste(_ core: CoreServices) -> CoreServices {
        if core.isPaywallPresented {
            core.isPaywallPresented = false
            shared.offen = true
        }
        return core
    }
}

/// Ein Abo, so wie es auf der Bezahlseite steht: Preis von Apple, nur bei automatischen Bildschirmfotos ein Beispielpreis.
struct Tarif: Identifiable {
    let id: String
    let titel: String
    /// Betrag, den Apple abbucht.
    let preis: String
    let zeitraum: String
    let testTage: Int
    /// Nur gesetzt, wenn nachgerechnet: Jahrespreis durch zwölf liegt unter dem Monatspreis.
    let guenstiger: Bool
    /// Jahrespreis durch zwölf, in Währung und Schreibweise des Shops.
    var proMonat: String? = nil
    let product: Product?

    /// Jahresabo zuerst (vorausgewählt), dann Monatsabo. Leer, solange Apple keine Preise geliefert hat.
    @MainActor
    static func alle(_ kauf: Purchases) -> [Tarif] {
        if zeigtMuster(kauf) { return muster(kauf.config) }
        let guenstiger = kauf.yearly.flatMap { jahr in kauf.monthly.map { jahr.price / 12 < $0.price } } ?? false
        var liste: [Tarif] = []
        if let p = kauf.yearly {
            liste.append(Tarif(id: p.id, titel: T("pay.year"), preis: p.displayPrice, zeitraum: T("pay.period.year"),
                               testTage: kauf.trialDays(for: p), guenstiger: guenstiger, proMonat: (p.price / 12).formatted(p.priceFormatStyle), product: p))
        }
        if let p = kauf.monthly {
            liste.append(Tarif(id: p.id, titel: T("pay.month"), preis: p.displayPrice, zeitraum: T("pay.period.month"),
                               testTage: kauf.trialDays(for: p), guenstiger: false, product: p))
        }
        return liste
    }

    static func muster(_ config: SubscriptionConfig) -> [Tarif] {
        func geld(_ wert: Double) -> String { wert.formatted(.currency(code: "EUR").locale(AppLang.locale)) }
        return [
            Tarif(id: config.yearlyID, titel: T("pay.year"), preis: geld(config.sampleYearlyPrice), zeitraum: T("pay.period.year"),
                  testTage: config.trialDays, guenstiger: config.sampleYearlyPrice / 12 < config.sampleMonthlyPrice,
                  proMonat: geld(config.sampleYearlyPrice / 12), product: nil),
            Tarif(id: config.monthlyID ?? "monat", titel: T("pay.month"), preis: geld(config.sampleMonthlyPrice),
                  zeitraum: T("pay.period.month"), testTage: 0, guenstiger: false, product: nil)
        ]
    }

    /// Beispielpreise nur im Debug-Bau und nur für Bildschirmfotos, nie in der App aus dem App Store.
    @MainActor
    static func zeigtMuster(_ kauf: Purchases) -> Bool {
        #if DEBUG
        let werte = UserDefaults.standard
        guard werte.bool(forKey: "showPaywall") || werte.object(forKey: "shotStage") != nil else { return false }
        return kauf.products.isEmpty || kauf.products.contains { $0.priceFormatStyle.currencyCode != "EUR" }
        #else
        return false
        #endif
    }

    /// Tag des Tests, an dem die Erinnerung kommt; `nil`, wenn es nichts zu erinnern gibt. Seite und Mitteilung nehmen denselben.
    var erinnerungsTag: Int? { testTage > 1 ? Reminders.trialReminderDay(trialDays: testTage) : nil }

    /// Wann die Mitteilung geplant wird, gerechnet ab dem Kauf.
    func erinnerung(ab kauf: Date) -> Date? {
        erinnerungsTag.flatMap { TextLanguage.calendar.date(byAdding: .day, value: $0, to: kauf) }
    }

    /// Tag der ersten Abbuchung.
    func ersteAbbuchung(ab heute: Date = .now) -> Date {
        TextLanguage.calendar.date(byAdding: .day, value: testTage, to: heute) ?? heute
    }
}

/// Eigene Bezahlseite: Preis und Tag der ersten Abbuchung, Verlängerung und Kündigung am Knopf, der Rest darüber. Regeln wie im Kern:
/// großer Preis = Abbuchungsbetrag, Schließen immer da, kein Wochenabo, kein zweites Angebot.
struct Bezahlseite: View {
    let onClose: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @State private var gewaehlt: String?
    @State private var kauft = false
    @State private var stelltWiederHer = false
    @State private var meldung: Meldung?
    @State private var zusage: Reminders.Promise = .ifAllowed
    /// Höhe von Titel und Einleitung und von allem unter dem Bild: Es bekommt den Rest.
    @State private var kopfHoch: CGFloat = 0
    @State private var restHoch: CGFloat = 0
    var mass = Mass()
    @Environment(\.jetzt) private var jetzt
    @Environment(\.rand) private var rand

    struct Meldung: Identifiable {
        let id = UUID()
        let titel: String
        let text: String
    }

    private var gross: Bool { schriftgroesse.isAccessibilitySize }

    var body: some View {
        let tarife = Tarif.alle(core.purchases)
        let wahl = tarife.first { $0.id == gewaehlt } ?? tarife.first
        Group {
            if gross {
                grosseSeite(tarife, wahl: wahl)
            } else {
                GeometryReader { geo in seite(tarife, wahl: wahl, sichtbar: geo.size.height) }
                    .safeAreaInset(edge: .bottom, spacing: 0) { fuss(tarife, wahl) }
            }
        }
            .overlay(alignment: .top) { Palette.paper.frame(height: rand.top).offset(y: -rand.top).allowsHitTesting(false).accessibilityHidden(true) }
            .background(Palette.paper.ignoresSafeArea())
            .task { await core.purchases.loadProducts() }
            .task { zusage = await Reminders.promise() }
            .onChange(of: core.purchases.hasAccess) { _, frei in if frei { onClose() } }
            .alert(item: $meldung) { m in
                Alert(title: Text(m.titel), message: Text(m.text), dismissButton: .cancel(Text(verbatim: "OK")))
            }
    }

    private func seite(_ tarife: [Tarif], wahl: Tarif?, sichtbar: CGFloat) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                kopf.hoehe($kopfHoch)
                bild(sichtbar)
                VStack(alignment: .leading, spacing: 0) {
                    vorteile
                    tarifListe(tarife, wahl: wahl).padding(.top, abstand)
                    if let wahl { erinnerung(wahl).padding(.top, Screen.isSmall ? 8 : 16) }
                }
                .hoehe($restHoch)
            }
            .padding(.top, rand.titel).padding(.horizontal, 20).padding(.bottom, Self.unten)
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicatorsFlash(onAppear: true)
    }

    /// Sehr große Schrift: Titel, beide Tarife, Knopf und Abbuchung stehen fest, dazwischen rollt der Rest in ganzen Blöcken.
    private func grosseSeite(_ tarife: [Tarif], wahl: Tarif?) -> some View {
        VStack(spacing: 0) {
            titelzeile
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, rand.titel).padding(.horizontal, 20).padding(.bottom, 4)
            WholeBlocksScroll {
                einleitung.padding(.horizontal, 20).padding(.top, 8)
                ForEach(core.paywall.benefits) { b in vorteil(b).padding(.horizontal, 20).padding(.top, 16) }
                if let wahl { erinnerung(wahl).padding(.horizontal, 20).padding(.top, 24) }
                verweise.padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 16)
            }
            // Der Fuß bekommt immer seine volle Höhe, nur der Text darüber rollt.
            fuss(tarife, wahl)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
    }

    private static var unten: CGFloat { Screen.isSmall ? 4 : 16 }

    /// So hoch wird das Bild: was übrig bleibt, höchstens 170, klein 64. Bliebe weniger als 40, fehlt es, damit Preise und Knopf ohne
    /// Rollen dastehen.
    static func bildHoehe(frei: CGFloat, klein: Bool) -> CGFloat? {
        let hoch = min(klein ? 64 : 170, frei.rounded(.down) - 1)
        return hoch >= 40 ? hoch : nil
    }

    @ViewBuilder private func bild(_ sichtbar: CGFloat) -> some View {
        let rand: CGFloat = Screen.isSmall ? 8 : 20
        let frei: CGFloat = sichtbar - self.rand.titel - kopfHoch - restHoch - 2 * rand - Self.unten
        if restHoch > 0, let hoch = Self.bildHoehe(frei: frei, klein: Screen.isSmall) {
            Muldenbild().frame(height: hoch).padding(.horizontal, -20).padding(.vertical, rand)
        } else {
            Color.clear.frame(height: abstand)
        }
    }

    /// Weiß zwischen den Gruppen.
    private var abstand: CGFloat { Screen.isSmall ? 16 : 32 }

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 0) {
            titelzeile
            einleitung.padding(.top, 8)
        }
    }

    private var titelzeile: some View {
        HStack(alignment: .center, spacing: 12) {
            Titel(core.paywall.headline, allein: false)
            Spacer(minLength: 0)
            Button(action: onClose) {
                // Die rechte Spitze liegt auf der Textkante.
                Zeichen(art: .kreuz, size: 20, dick: 2.2).foregroundStyle(Palette.ink).treffbar(12, 12).offset(x: 3.5)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("pay.close"))
            .accessibilityIdentifier("closePaywall")
        }
    }

    @ViewBuilder private var einleitung: some View {
        if let satz = core.paywall.subheadline {
            Text(satz).schrift(.text).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Tarife

    @ViewBuilder
    private func tarifListe(_ tarife: [Tarif], wahl: Tarif?) -> some View {
        if tarife.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                if core.purchases.loadFailed {
                    Text(T("pay.unavailable")).schrift(.text).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                    Handlung(title: T("pay.retry"), stil: .text) { Task { await core.purchases.reloadProducts() } }.frame(minHeight: 44)
                    if core.purchases.canUseDeveloperUnlock {
                        Handlung(title: T("pay.dev")) { core.purchases.setDeveloperUnlock(true) }.frame(minHeight: 44)
                    }
                } else {
                    ProgressView()
                }
            }
            .frame(maxWidth: .infinity, minHeight: 120, alignment: .leading)
        } else {
            VStack(spacing: Screen.isSmall || gross ? 8 : 12) {
                ForEach(tarife) { tarif in
                    Button { gewaehlt = tarif.id } label: { tarifZeile(tarif, an: tarif.id == wahl?.id) }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(tarif.id == wahl?.id ? .isSelected : [])
                }
            }
        }
    }

    private func tarifZeile(_ tarif: Tarif, an: Bool) -> some View {
        let form = RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)
        return Group {
            if gross {
                // Der volle Preis, darunter Name und Zusatz in einer Zeile: So passen beide Tarife und der Knopf auf jedes iPhone.
                VStack(alignment: .leading, spacing: 0) {
                    Text(tarif.preis + " " + T("pay.per", tarif.zeitraum)).schrift(.text, .semibold)
                    Text(Self.kurz(tarif, an: an)).schrift(.fuss).foregroundStyle(Palette.muted)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.vertical, 6)
            } else {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(tarif.titel).schrift(.text, .semibold)
                        zusatz(tarif, an: an)
                    }
                    Spacer(minLength: 8)
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(tarif.preis).schrift(.text, .semibold)
                        Text(T("pay.per", tarif.zeitraum)).schrift(.klein).foregroundStyle(Palette.muted)
                    }
                }
                .padding(.vertical, 8)
            }
        }
        .foregroundStyle(Palette.ink)
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, minHeight: tarif.testTage > 0 && !gross ? 76 : 60, alignment: .leading)
        .overlay(form.strokeBorder(an ? Palette.accent : Palette.line, lineWidth: an ? 2 : 1))
        .contentShape(Rectangle())
    }

    /// Sehr große Schrift: „Jährlich, 7 Tage gratis testen“; nennt der Knopf den Gratis-Test schon, steht hier der Preis je Monat.
    static func kurz(_ tarif: Tarif, an: Bool) -> String {
        if tarif.testTage > 0, !an { return tarif.titel + ", " + T("pay.trial.note", tarif.testTage) }
        guard tarif.guenstiger, let monat = tarif.proMonat else { return tarif.titel }
        return tarif.titel + ", " + T("pay.perMonthValue", monat)
    }

    /// Den Gratis-Test nennt der Knopf, solange dieser Tarif gewählt ist; sonst steht er hier. So steht er immer genau einmal da.
    @ViewBuilder private func zusatz(_ tarif: Tarif, an: Bool) -> some View {
        if tarif.testTage > 0, !an {
            Text(T("pay.trial.note", tarif.testTage)).schrift(.klein).foregroundStyle(Palette.accent).fixedSize(horizontal: false, vertical: true)
        }
        if tarif.guenstiger, let monat = tarif.proMonat {
            Text(T("pay.perMonthValue", monat)).schrift(.klein).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Was gilt

    /// Erinnerung nur, wenn sie auch kommen kann.
    @ViewBuilder private func erinnerung(_ tarif: Tarif) -> some View {
        if zusage != .none, let tag = tarif.erinnerungsTag {
            // „Tag 5“ wird nicht getrennt.
            Text(T(zusage == .sure ? "pay.reminder" : "pay.reminder.ask", tag).replacingOccurrences(of: " \(tag)", with: "\u{00A0}\(tag)"))
                .schrift(.neben).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Was Plus ändert, je Zeile ein Haken. Wie viel es gratis gibt, steht im selben Satz.
    private var vorteile: some View {
        VStack(alignment: .leading, spacing: Screen.isSmall ? 8 : 12) {
            ForEach(core.paywall.benefits) { b in vorteil(b) }
        }
    }

    private func vorteil(_ b: PaywallBenefit) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Zeichen(art: .haken, size: 20, dick: 2.4).foregroundStyle(Palette.accent).frame(height: mass.line(.text))
            Text(b.text).schrift(.text).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var verweise: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 20) { dreiVerweise }
            HStack(spacing: 12) { dreiVerweise }
            VStack(alignment: .leading, spacing: 0) { dreiVerweise }
        }
        .foregroundStyle(Palette.muted)
    }

    @ViewBuilder private var dreiVerweise: some View {
        Button { Task { await wiederherstellen() } } label: { verweis(T("pay.restore")) }.buttonStyle(.plain).disabled(stelltWiederHer)
        Button { openURL(core.config.legal.terms) } label: { verweis(T("pay.terms")) }.buttonStyle(.plain)
        Button { openURL(core.config.legal.privacy) } label: { verweis(T("pay.privacy")) }.buttonStyle(.plain)
    }

    private func verweis(_ text: String) -> some View {
        Text(text).underline().schrift(.klein).lineLimit(1).fixedSize().frame(minHeight: 44).contentShape(Rectangle())
    }

    // MARK: Fester Fuß: Knopf, Tag und Betrag der Abbuchung, Verlängerung und Kündigung, Verweise

    /// Bei sehr großer Schrift in wenigen Worten: Knopf, Betrag und Verlängerung stehen so ohne Rollen neben den Preisen.
    static func knopf(tage: Int, gross: Bool) -> String {
        tage > 0 ? T(gross ? "pay.cta.trial.short" : "pay.cta.trial", tage) : T("pay.cta.start")
    }

    /// Tag und Betrag der ersten Abbuchung. Bei sehr großer Schrift beginnt der Betrag eine neue Zeile, damit „12,99 € pro Jahr“ zusammenbleibt.
    static func preiszeile(_ tarif: Tarif, ab tag: Date, gross: Bool) -> String {
        guard tarif.testTage > 0 else { return T("pay.line", tarif.preis, tarif.zeitraum) }
        let zeile = T("pay.line.trial", tarif.ersteAbbuchung(ab: tag).tagMitJahr, tarif.preis, tarif.zeitraum)
        return gross ? zeile.replacingOccurrences(of: ": ", with: ":\n") : zeile
    }

    private func fuss(_ tarife: [Tarif], _ tarif: Tarif?) -> some View {
        VStack(spacing: 8) {
            if gross { tarifListe(tarife, wahl: tarif) }
            BlockButton(title: Self.knopf(tage: tarif?.testTage ?? 0, gross: gross), busy: kauft, flach: true) {
                Task { await kaufe(tarif) }
            }
            .disabled(tarif == nil)
            .accessibilityIdentifier("buyPlus")
            if let tarif {
                VStack(spacing: 0) {
                    Text(Self.preiszeile(tarif, ab: jetzt, gross: gross))
                    Text(T("pay.renews"))
                }
                .schrift(.fuss).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            }
            // Immer zu sehen, ohne zu rollen; bei sehr großer Schrift fehlt dafür der Platz.
            if !gross { verweise.padding(.top, -6) }
        }
        .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, gross ? rand.unten(30, klein: 12) : rand.unten(34, klein: 4))
        .frame(maxWidth: 640)
        .frame(maxWidth: .infinity)
        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { GaugeRule() }
    }

    // MARK: Kauf

    private func kaufe(_ tarif: Tarif?) async {
        guard let tarif, let product = tarif.product else { return }
        kauft = true
        defer { kauft = false }
        do {
            switch try await core.purchases.purchase(product) {
            case .active:
                if let wann = tarif.erinnerung(ab: .now), await Reminders.requestPermission() {
                    await Reminders.scheduleOnce(id: "core.trial", at: wann, title: core.config.displayName, body: T("pay.notification"))
                }
                onClose()
            case .pending:
                meldung = Meldung(titel: T("pay.pending.title"), text: T("pay.pending.message"))
            case .cancelled:
                break
            }
        } catch {
            meldung = Meldung(titel: T("pay.error.title"), text: error.localizedDescription)
        }
    }

    private func wiederherstellen() async {
        stelltWiederHer = true
        defer { stelltWiederHer = false }
        switch await core.purchases.restorePurchases() {
        case .notFound: meldung = Meldung(titel: T("pay.restore.none.title"), text: T("pay.restore.none.message"))
        // Ohne Verbindung ist offen, ob es ein Abo gibt: Dann behauptet die App nicht, es gäbe keines.
        case .unreachable: meldung = Meldung(titel: T("pay.error.title"), text: T("pay.restore.offline"))
        case .restored, .cancelled: break
        }
    }
}
