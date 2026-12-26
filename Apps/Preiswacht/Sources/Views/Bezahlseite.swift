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
        erinnerungsTag.flatMap { Calendar.current.date(byAdding: .day, value: $0, to: kauf) }
    }

    /// Tag der ersten Abbuchung.
    func ersteAbbuchung(ab heute: Date = .now) -> Date {
        Calendar.current.date(byAdding: .day, value: testTage, to: heute) ?? heute
    }
}

/// Eigene Bezahlseite: Preis und Tag der ersten Abbuchung am Knopf, alles Weitere rollt mit. Regeln wie im Kern:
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
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Was man zum Entscheiden braucht, füllt die erste Seite; das Kleingedruckte beginnt darunter, nie mit halber Zeile.
                    VStack(alignment: .leading, spacing: 0) {
                        kopf
                        tarifListe(tarife, wahl: wahl).padding(.top, zeigtTreppe ? 24 : 16)
                        if let wahl { hinweise(wahl).padding(.top, gross ? 24 : 12) }
                        vorteile.padding(.top, gross ? 24 : 12)
                        if let frei = core.paywall.freeNote { klein(frei).padding(.top, 10) }
                        verweise.padding(.top, Screen.isSmall ? 14 : 0)
                    }
                    .frame(minHeight: max(0, geo.size.height - rand.titel), alignment: .top)
                    if let wahl { klein(kleinText(wahl)) }
                }
                .padding(.top, rand.titel).padding(.horizontal, 20).padding(.bottom, 24)
                .frame(maxWidth: 640)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicatorsFlash(onAppear: true)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { fuss(wahl) }
        .overlay(alignment: .top) { Palette.paper.frame(height: rand.top).offset(y: -rand.top).allowsHitTesting(false).accessibilityHidden(true) }
        .background(Palette.paper.ignoresSafeArea())
        .task { await core.purchases.loadProducts() }
        .task { zusage = await Reminders.promise() }
        .onChange(of: core.purchases.hasAccess) { _, frei in if frei { onClose() } }
        .alert(item: $meldung) { m in
            Alert(title: Text(m.titel), message: Text(m.text), dismissButton: .cancel(Text(verbatim: "OK")))
        }
    }

    private func klein(_ text: String) -> some View {
        Text(text).schrift(.klein).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
    }

    /// Auf dem kleinen iPhone und bei sehr großer Schrift zählt der Platz für Preise und Tabelle.
    private var zeigtTreppe: Bool { !gross && !Screen.isSmall }

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 0) {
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
            if let satz = core.paywall.subheadline {
                Text(satz).schrift(.text).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
            }
            if zeigtTreppe {
                let jetzt = Date(timeIntervalSinceReferenceDate: 0)
                StairLine(steps: Beispieltreppe.stufen(jetzt, bisZiel: false), target: Beispieltreppe.ziel, now: jetzt, bleed: 20)
                    .frame(height: 52).padding(.horizontal, -20).padding(.top, 16)
            }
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
            VStack(spacing: gross ? 12 : 8) {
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
                VStack(alignment: .leading, spacing: 0) {
                    Text(tarif.titel).schrift(.text, .semibold)
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline, spacing: 8) { preis(tarif) }
                        VStack(alignment: .leading, spacing: 0) { preis(tarif) }
                    }
                    zusatz(tarif, stil: .neben)
                }
                .padding(.vertical, 16)
            } else {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(tarif.titel).schrift(.text, .semibold)
                        zusatz(tarif, stil: .klein)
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
        .frame(maxWidth: .infinity, minHeight: tarif.testTage > 0 ? 80 : 60, alignment: .leading)
        .overlay(form.strokeBorder(an ? Palette.accent : Palette.line, lineWidth: an ? 2 : 1))
        .contentShape(Rectangle())
    }

    @ViewBuilder private func preis(_ tarif: Tarif) -> some View {
        Text(tarif.preis).schrift(.text, .semibold)
        Text(T("pay.per", tarif.zeitraum)).schrift(.text).foregroundStyle(Palette.muted)
    }

    @ViewBuilder private func zusatz(_ tarif: Tarif, stil: Stil) -> some View {
        if tarif.testTage > 0 {
            Text(T("pay.trial.note", tarif.testTage)).schrift(stil).foregroundStyle(Palette.accent).fixedSize(horizontal: false, vertical: true)
        }
        if tarif.guenstiger, let monat = tarif.proMonat {
            Text(T("pay.perMonthValue", monat)).schrift(stil).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Was gilt

    /// Erinnerung nur, wenn sie auch kommen kann. Was ohne Abo frei bleibt, sagt die Tabelle und der Satz darunter.
    @ViewBuilder private func hinweise(_ tarif: Tarif) -> some View {
        if zusage != .none, let tag = tarif.erinnerungsTag {
            // „Tag 5“ wird nicht getrennt.
            klein(T(zusage == .sure ? "pay.reminder" : "pay.reminder.ask", tag).replacingOccurrences(of: " \(tag)", with: "\u{00A0}\(tag)"))
        }
    }

    /// Gratis gegen Plus: Die Spalten stehen rechtsbündig unter ihrer Überschrift.
    private var vorteile: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !gross {
                spalten {
                    Text(T("pay.col.free")).schrift(.klein).foregroundStyle(Palette.muted)
                } plus: {
                    Text(verbatim: "Plus").schrift(.klein, .medium).foregroundStyle(Palette.accent)
                } links: { Color.clear.frame(height: 1) }
                .padding(.bottom, 4)
            }
            ForEach(core.paywall.benefits) { b in
                Group { if gross { grosseZeile(b) } else { zeile(b) } }.overlay(alignment: .top) { GaugeRule() }
            }
            GaugeRule()
        }
    }

    private func spalten<Links: View, Frei: View, Plus: View>(@ViewBuilder frei: () -> Frei, @ViewBuilder plus: () -> Plus,
                                                              @ViewBuilder links: () -> Links) -> some View {
        HStack(spacing: 0) {
            links().frame(maxWidth: .infinity, alignment: .leading)
            frei().lineLimit(1).fixedSize().frame(width: 56, alignment: .trailing)
            plus().lineLimit(1).fixedSize().frame(width: 92, alignment: .trailing)
        }
    }

    private func zeile(_ b: PaywallBenefit) -> some View {
        spalten {
            Text(b.freeValue ?? "–").schrift(.neben).foregroundStyle(Palette.muted)
        } plus: {
            if let wert = b.premiumValue {
                Text(wert).schrift(.neben, .medium).foregroundStyle(Palette.accent)
            } else {
                Zeichen(art: .haken, size: 20, dick: 2.2).foregroundStyle(Palette.accent)
            }
        } links: { nutzen(b.text) }
        .padding(.vertical, 4)
        .frame(minHeight: b.text.contains("\n") ? (Screen.isSmall ? 50 : 58) : 48)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([b.text.replacingOccurrences(of: "\n", with: ", "), T("pay.col.free") + " " + (b.freeValue ?? "–"), "Plus " + (b.premiumValue ?? "✓")]
            .joined(separator: ", "))
    }

    /// Große Schrift: volle Breite für den Text, sonst brechen lange Wörter mitten durch.
    private func grosseZeile(_ b: PaywallBenefit) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            nutzen(b.text)
            Text(T("pay.col.free") + " " + (b.freeValue ?? "–")).schrift(.text).foregroundStyle(Palette.muted)
            Text(verbatim: "Plus " + (b.premiumValue ?? "✓")).schrift(.text, .medium).foregroundStyle(Palette.accent)
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Eine Zeile der Tabelle; nach einem Umbruch folgt klein, was dazu gehört.
    private func nutzen(_ text: String) -> some View {
        let teile = text.split(separator: "\n", maxSplits: 1).map(String.init)
        return VStack(alignment: .leading, spacing: 0) {
            Text(teile.first ?? text).schrift(.neben).foregroundStyle(Palette.ink)
            if teile.count > 1 { klein(teile[1]) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var verweise: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 20) { dreiVerweise }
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

    private func kleinText(_ tarif: Tarif) -> String {
        guard tarif.testTage > 0 else { return T("pay.fine.plain", tarif.preis, tarif.zeitraum) }
        return T("pay.fine.trial", tarif.testTage, tarif.ersteAbbuchung(ab: jetzt).tagMitJahr, tarif.preis, tarif.zeitraum)
    }

    // MARK: Fester Fuß: Knopf, Tag und Betrag der Abbuchung, Verlängerung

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

    private func fuss(_ tarif: Tarif?) -> some View {
        VStack(spacing: 8) {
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
        }
        .padding(.horizontal, 20).padding(.top, 12).padding(.bottom, rand.unten(30, klein: 12))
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
        if await !core.purchases.restore() {
            meldung = Meldung(titel: T("pay.restore.none.title"), text: T("pay.restore.none.message"))
        }
    }
}
