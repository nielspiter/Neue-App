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
        func geld(_ wert: Double) -> String { wert.formatted(.currency(code: "EUR").locale(KassenStil.locale)) }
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
        erinnerungsTag.flatMap { Calendar.app.date(byAdding: .day, value: $0, to: kauf) }
    }

    /// Tag der ersten Abbuchung.
    func ersteAbbuchung(ab heute: Date = .now) -> Date {
        Calendar.app.date(byAdding: .day, value: testTage, to: heute) ?? heute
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

    struct Meldung: Identifiable {
        let id = UUID()
        let titel: String
        let text: String
    }

    private let s = KassenStil.app
    private var gross: Bool { schriftgroesse.isAccessibilitySize }

    var body: some View {
        let tarife = Tarif.alle(core.purchases)
        let wahl = tarife.first { $0.id == gewaehlt } ?? tarife.first
        Group {
            if gross { grosseSeite(tarife, wahl: wahl) } else { seite(tarife, wahl: wahl) }
        }
        .background(s.grund.ignoresSafeArea())
        .fotoBreite()
        .onAppear { if Foto.schalter("shotMonat") { gewaehlt = tarife.last?.id } }
        .task { await core.purchases.loadProducts() }
        .task { zusage = await Reminders.promise() }
        .onChange(of: core.purchases.hasAccess) { _, frei in if frei { onClose() } }
        .alert(item: $meldung) { m in
            Alert(title: Text(m.titel), message: Text(m.text), dismissButton: .cancel(Text(verbatim: "OK")))
        }
    }

    /// Sehr große Schrift: Titel, beide Tarife, Knopf und Abbuchung stehen fest, dazwischen rollt der Rest in ganzen Blöcken.
    private func grosseSeite(_ tarife: [Tarif], wahl: Tarif?) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Rundknopf(symbol: "xmark", ansage: T("pay.close"), aktion: onClose)
                Titel(core.paywall.headline)
                Spacer(minLength: 0)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 16)
            .padding(.bottom, 4)
            BlockSeite {
                Group {
                    if let satz = core.paywall.subheadline {
                        Text(satz).font(s.text).foregroundStyle(s.leise).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                    }
                    if let wahl { hinweise(wahl).padding(.top, 12) }
                    ForEach(core.paywall.benefits) { b in grosserVorteil(b).padding(.top, 14) }
                    VStack(alignment: .leading, spacing: 12) { verweisTasten }
                        .font(s.klein)
                        .foregroundStyle(s.leise)
                        .buttonStyle(.plain)
                        .padding(.top, 20)
                        .padding(.bottom, 16)
                }
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .padding(.horizontal, 20)
            }
            VStack(spacing: 12) {
                tarifListe(tarife, wahl: wahl)
                VStack(spacing: 8) {
                    kaufKnopf(wahl)
                    abbuchung(wahl)
                }
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, Geraet.klein ? 12 : 0)
            // Der Fuß bekommt immer seine volle Höhe, nur der Text darüber rollt.
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .overlay(alignment: .top) { Linie() }
        }
        .frame(maxWidth: 640)
        .frame(maxWidth: .infinity)
    }

    private func seite(_ tarife: [Tarif], wahl: Tarif?) -> some View {
        GeometryReader { geo in
            RollSeite(bis: 52) {
                VStack(alignment: .leading, spacing: 0) {
                    kopf
                    // Auf niedrigen iPhones zuerst die Tarife: So sind beide Preise ohne Rollen zu sehen.
                    if Geraet.klein {
                        preise(tarife, wahl: wahl).padding(.top, 12)
                        vorteile.padding(.top, 24)
                    } else {
                        vorteile.padding(.top, 16)
                        preise(tarife, wahl: wahl).padding(.top, 20)
                    }
                }
                .padding(.top, 52)
                .padding(.bottom, 16)
                .frame(minHeight: geo.size.height, alignment: .top)
                .padding(.horizontal, 20)
                .frame(maxWidth: 640)
                .frame(maxWidth: .infinity)
            }
            // Ein Rollbalken erscheint nur, wo es auch etwas zu rollen gibt.
            .scrollIndicatorsFlash(onAppear: Geraet.klein)
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { fuss(wahl) }
        .overlay(alignment: .topLeading) {
            Rundknopf(symbol: "xmark", ansage: T("pay.close"), aktion: onClose).padding(.leading, 16)
        }
    }

    private func preise(_ tarife: [Tarif], wahl: Tarif?) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            tarifListe(tarife, wahl: wahl)
            if let wahl { hinweise(wahl) }
        }
    }

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 5) {
            Titel(core.paywall.headline)
            if let satz = core.paywall.subheadline {
                Text(satz).font(s.text).foregroundStyle(s.leise)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Tarife

    @ViewBuilder
    private func tarifListe(_ tarife: [Tarif], wahl: Tarif?) -> some View {
        if tarife.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                if core.purchases.loadFailed {
                    Text(T("pay.unavailable")).font(s.text).foregroundStyle(s.leise)
                    Button(T("pay.retry")) { Task { await core.purchases.reloadProducts() } }
                        .font(s.textStark).foregroundStyle(s.akzent).frame(minHeight: 44)
                    if core.purchases.canUseDeveloperUnlock {
                        Button(T("pay.dev")) { core.purchases.setDeveloperUnlock(true) }
                            .font(s.klein).foregroundStyle(s.leise).frame(minHeight: 44)
                    }
                } else {
                    ProgressView()
                }
            }
            .frame(maxWidth: .infinity, minHeight: 120, alignment: .leading)
        } else {
            VStack(spacing: gross ? 8 : 12) {
                ForEach(tarife) { tarif in
                    Button { gewaehlt = tarif.id } label: { tarifZeile(tarif, an: tarif.id == wahl?.id) }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(tarif.id == wahl?.id ? .isSelected : [])
                }
            }
        }
    }

    /// Unter dem Preis bei sehr großer Schrift: Name und Gratis-Test. Ist der Tarif gewählt, nennt der Knopf den Test und hier steht der
    /// Preis im Monat.
    static func kurz(_ tarif: Tarif, an: Bool) -> String {
        if tarif.testTage > 0, !an { return tarif.titel + ", " + T("pay.trial.note", tarif.testTage) }
        if tarif.guenstiger, let monat = tarif.proMonat { return tarif.titel + ", " + T("pay.perMonthValue", monat) }
        return tarif.titel
    }

    private func tarifZeile(_ tarif: Tarif, an: Bool) -> some View {
        let hoehe: CGFloat = !gross && tarif.testTage > 0 ? 80 : 60
        return Group {
            if gross {
                // Der volle Preis, darunter Name und Zusatz in einer Zeile: So passen beide Tarife und der Knopf auf jedes iPhone.
                VStack(alignment: .leading, spacing: 0) {
                    Text(tarif.preis + " " + T("pay.per", tarif.zeitraum)).font(s.textStark).foregroundStyle(s.tinte)
                    Text(Self.kurz(tarif, an: an)).font(s.klein).foregroundStyle(s.leise)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            } else {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tarif.titel).font(s.textStark).foregroundStyle(s.tinte)
                        if tarif.testTage > 0 {
                            Text(T("pay.trial.note", tarif.testTage)).font(Stil.schrift(.figtree, .semibold, 13, .footnote)).foregroundStyle(s.akzent)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if tarif.guenstiger, let monat = tarif.proMonat {
                            Text(T("pay.perMonthValue", monat)).font(s.klein).foregroundStyle(s.leise)
                        }
                    }
                    Spacer(minLength: 8)
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(tarif.preis).font(s.preis).foregroundStyle(s.tinte).lineLimit(1).fixedSize()
                            .background { if an { PreisMarke() } }
                        Text(T("pay.per", tarif.zeitraum)).font(s.klein).foregroundStyle(s.leise)
                    }
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 17).padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: hoehe, alignment: .leading)
        .background(an ? s.auswahl : s.grund, in: RoundedRectangle(cornerRadius: s.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: s.radius, style: .continuous).strokeBorder(an ? s.akzent : stil.papierRand, lineWidth: an ? 2 : 1))
        .contentShape(Rectangle())
    }

    // MARK: Was gilt

    /// Erinnerung nur, wenn sie auch kommen kann. Was ohne Abo frei bleibt, sagt die Tabelle und der Satz darunter.
    private func hinweise(_ tarif: Tarif) -> some View {
        Group {
            if zusage != .none, let tag = tarif.erinnerungsTag {
                Text(T(zusage == .sure ? "pay.reminder" : "pay.reminder.ask", tag))
            }
        }
        .font(s.klein)
        .foregroundStyle(s.leise)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Gratis gegen Plus, ohne Symbole.
    private var vorteile: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                Spacer()
                Text(T("pay.col.free")).frame(width: 56)
                Text(verbatim: "Plus").font(Stil.schrift(.figtree, .semibold, 13, .footnote)).foregroundStyle(s.akzent).frame(width: 84)
            }
            .font(s.klein)
            .foregroundStyle(s.leise)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.bottom, 8)
            ForEach(core.paywall.benefits) { b in
                Rectangle().fill(s.linie).frame(height: 1)
                HStack(spacing: 0) {
                    nutzen(b.text)
                    Spacer(minLength: 4)
                    wert(b.freeValue ?? "–").foregroundStyle(s.leise).frame(width: 56)
                    wert(b.premiumValue ?? AppRecipe.haken).font(stil.zeileStark).foregroundStyle(s.akzent)
                        .multilineTextAlignment(.center).frame(width: 84)
                }
                .font(stil.zeile.monospacedDigit())
                .padding(.vertical, 4)
                .frame(minHeight: 42)
                .accessibilityElement(children: .combine)
            }
            Rectangle().fill(s.linie).frame(height: 1)
        }
    }

    /// Große Schrift: volle Breite für den Text, sonst brechen lange Wörter mitten durch.
    private func grosserVorteil(_ b: PaywallBenefit) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Rectangle().fill(s.linie).frame(height: 1).padding(.bottom, 8)
            nutzen(b.text)
            Text(T("pay.col.free") + " " + (b.freeValue ?? "–")).foregroundStyle(s.leise)
            Text(verbatim: "Plus " + (b.premiumValue ?? "✓")).foregroundStyle(s.akzent)
        }
        .font(s.textStark)
        .accessibilityElement(children: .combine)
    }

    /// Eine Zeile der Tabelle; nach einem Umbruch folgt klein, was dazu gehört.
    private func nutzen(_ text: String) -> some View {
        let teile = text.split(separator: "\n", maxSplits: 1).map(String.init)
        return VStack(alignment: .leading, spacing: 2) {
            Text(teile.first ?? text).font(stil.zeile).foregroundStyle(s.tinte)
            if teile.count > 1 { Text(teile[1]).font(s.klein).foregroundStyle(s.leise) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Haken gezeichnet statt geschrieben, sonst der Text.
    @ViewBuilder
    private func wert(_ text: String) -> some View {
        if text == AppRecipe.haken { Image(systemName: "checkmark").font(.system(size: 15, weight: .semibold)).accessibilityLabel(text) } else { Text(text) }
    }

    /// Alle Pflichtverweise stehen ohne Rollen da; passen sie nicht nebeneinander, rücken sie enger zusammen.
    private var verweise: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 20) { verweisTasten }
            HStack(spacing: 10) { verweisTasten }
            VStack(spacing: 0) { verweisTasten }
        }
        .font(s.klein)
        .foregroundStyle(s.leise)
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var verweisTasten: some View {
        Button { Task { await wiederherstellen() } } label: { verweis(T("pay.restore")) }.disabled(stelltWiederHer)
        Button { openURL(core.config.legal.terms) } label: { verweis(T("pay.terms")) }
        Button { openURL(core.config.legal.privacy) } label: { verweis(T("pay.privacy")) }
    }

    /// Tippfläche 44 hoch, im Fuß zählt sie nur 32: Darüber und darunter ist Luft.
    private func verweis(_ text: String) -> some View {
        Text(text).underline().lineLimit(1).fixedSize().frame(minHeight: 44).contentShape(Rectangle()).padding(.vertical, -6)
    }

    /// Was wann abgebucht wird und bis wann man kündigen kann, zwei Zeilen direkt unter dem Knopf.
    static func preisZeilen(_ tarif: Tarif, heute: Date) -> [String] {
        let tag = tarif.ersteAbbuchung(ab: heute).formatted(Date.FormatStyle(date: .numeric, time: .omitted, locale: KassenStil.locale, calendar: .app))
        return [tarif.testTage > 0 ? T("pay.line.trial", tag, tarif.preis, tarif.zeitraum) : T("pay.line", tarif.preis, tarif.zeitraum), T("pay.cancel")]
    }

    // MARK: Fester Fuß: Knopf, Abbuchung, Kündigung und Verweise

    private func fuss(_ tarif: Tarif?) -> some View {
        VStack(spacing: 8) {
            kaufKnopf(tarif)
            abbuchung(tarif)
            verweise
        }
        .frame(maxWidth: 640)
        .seitenFuss()
    }

    private func kaufKnopf(_ tarif: Tarif?) -> some View {
        Button { Task { await kaufe(tarif) } } label: {
            Group {
                if kauft { ProgressView().tint(s.aufAkzent) } else {
                    Text((tarif?.testTage ?? 0) > 0 ? T("pay.cta.trial", tarif?.testTage ?? 0) : T("pay.cta.start"))
                        .font(s.textStark)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .multilineTextAlignment(.center)
                }
            }
            .foregroundStyle(s.aufAkzent)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(s.akzent, in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(tarif == nil || kauft)
    }

    @ViewBuilder
    private func abbuchung(_ tarif: Tarif?) -> some View {
        if let tarif {
            Text(Self.preisZeilen(tarif, heute: jetzt).joined(separator: "\n"))
                .font(s.klein)
                .lineSpacing(2)
                .foregroundStyle(s.leise)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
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
        let ausgang = await core.purchases.restorePurchases()
        if let neu = Self.wiederherstellMeldung(ausgang) { meldung = neu }
    }

    /// Ohne Verbindung ist offen, ob es ein Abo gibt: Dann steht das da und nicht „Kein aktives Abo“. Abbrechen war Absicht.
    static func wiederherstellMeldung(_ ausgang: Purchases.RestoreOutcome) -> Meldung? {
        switch ausgang {
        case .restored, .cancelled: return nil
        case .notFound: return Meldung(titel: T("pay.restore.none.title"), text: T("pay.restore.none.message"))
        case .unreachable: return Meldung(titel: T("profile.restore"), text: CoreText.current("paywall.restore.unreachable"))
        }
    }
}

/// Der Marker hinter dem gewählten Preis; beim Wechsel zieht er sich neu.
private struct PreisMarke: View {
    @State private var zug: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var ruhig

    var body: some View {
        Color.clear
            .markerStreifen(zug: zug)
            .onAppear { if ruhig || Foto.an { zug = 1 } else { withAnimation(.easeOut(duration: 0.3)) { zug = 1 } } }
    }
}
