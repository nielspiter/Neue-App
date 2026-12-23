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
                               testTage: kauf.trialDays(for: p), guenstiger: guenstiger, proMonat: proMonat(p.price, p.priceFormatStyle), product: p))
        }
        if let p = kauf.monthly {
            liste.append(Tarif(id: p.id, titel: T("pay.month"), preis: p.displayPrice, zeitraum: T("pay.period.month"),
                               testTage: kauf.trialDays(for: p), guenstiger: false, product: p))
        }
        return liste
    }

    /// Aus dem echten Jahrespreis des Shops gerechnet, nie fest eingetragen.
    static func proMonat(_ jahrespreis: Decimal, _ schreibweise: Decimal.FormatStyle.Currency) -> String {
        (jahrespreis / 12).formatted(schreibweise)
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

    /// Tag der ersten Abbuchung.
    func ersteAbbuchung(ab heute: Date = .now) -> Date {
        Calendar.current.date(byAdding: .day, value: testTage, to: heute) ?? heute
    }

    /// Tag des Gratis-Tests, an dem die Erinnerung kommt: früh genug, um noch zu kündigen. Ohne Test keiner.
    /// Der Satz auf der Seite und die geplante Mitteilung nehmen beide diesen Wert.
    var erinnerungsTag: Int? { testTage > 1 ? Reminders.trialReminderDay(trialDays: testTage) : nil }

    func erinnerung(ab heute: Date = .now) -> Date? {
        erinnerungsTag.flatMap { Calendar.current.date(byAdding: .day, value: $0, to: heute) }
    }

    /// Nennt das Ende und den Weg zum Kündigen mit den Wörtern, die in der App stehen.
    func mitteilung(ab heute: Date = .now) -> String {
        T("pay.notification", ersteAbbuchung(ab: heute).shortDay, T("tab.me"), T("ich.manage"))
    }
}

/// Eigene Bezahlseite: Preis und Tag der ersten Abbuchung am Knopf, alles Weitere rollt mit. Regeln wie im Kern:
/// großer Preis = Abbuchungsbetrag, Schließen immer da, kein Wochenabo, kein zweites Angebot.
struct Bezahlseite: View {
    let onClose: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var stufe
    @State private var gewaehlt: String?
    @State private var kauft = false
    @State private var stelltWiederHer = false
    @State private var meldung: Meldung?
    @State private var zusage: Reminders.Promise = .ifAllowed

    struct Meldung: Identifiable {
        let id = UUID()
        let titel: String
        let text: String
    }

    private var gross: Bool { stufe.isAccessibilitySize }

    var body: some View {
        let tarife = Tarif.alle(core.purchases)
        let wahl = tarife.first { $0.id == gewaehlt } ?? tarife.first
        VStack(spacing: 0) {
            Kopfzeile(links: .schliessen, aktion: onClose).padding(.horizontal, Mass.rand).frame(maxWidth: Mass.breiteste)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    kopf
                    tarifListe(tarife, wahl: wahl).dynamicTypeSize(...DynamicTypeSize.accessibility2).padding(.top, 20)
                    if let tag = wahl?.erinnerungsTag, zusage != .none {
                        // Zugesagt wird die Erinnerung nur, wenn sie auch kommen kann.
                        klein(T(zusage == .sure ? "pay.reminder" : "pay.reminder.ask", tag)).padding(.top, 12)
                    }
                    vergleich.padding(.top, 20)
                    // Was ohne Plus geht, in einem Satz statt in Zeilen mit „ja“ auf beiden Seiten.
                    if let frei = core.paywall.freeNote {
                        Text(frei).schrift(.neben).foregroundStyle(Palette.neben).fixedSize(horizontal: false, vertical: true).padding(.top, 16)
                    }
                    kleingedrucktes(wahl).padding(.top, 20)
                }
                .padding(.horizontal, Mass.rand)
                .padding(.bottom, 24)
                .frame(maxWidth: Mass.breiteste, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { fuss(wahl) }
        .background(Palette.grund.ignoresSafeArea())
        .task { await core.purchases.loadProducts() }
        .task { zusage = await Reminders.promise() }
        .onChange(of: core.purchases.hasAccess) { _, frei in if frei { onClose() } }
        .alert(item: $meldung) { m in
            Alert(title: Text(m.titel), message: Text(m.text), dismissButton: .cancel(Text(verbatim: "OK")))
        }
    }

    private func klein(_ text: String) -> some View {
        Text(text).schrift(.klein).foregroundStyle(Palette.neben).fixedSize(horizontal: false, vertical: true)
    }

    private var kopf: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !gross, !Mass.niedrig {
                HStack(alignment: .bottom, spacing: 12) {
                    PaketBild(form: PaketForm(.breit), breite: 84, hoehe: 62)
                    PaketBild(form: PaketForm(.hoch), breite: 56, hoehe: 62)
                    PaketBild(form: PaketForm(.gleich, gespiegelt: true), breite: 66, hoehe: 62)
                }
                .padding(.top, 16)
                .padding(.bottom, 16)
            }
            headline
            if let satz = core.paywall.subheadline { Text(satz).schrift(.neben).foregroundStyle(Palette.neben) }
        }
        .fixedSize(horizontal: false, vertical: true)
        // Damit der Jahrespreis auch bei größter Schrift ohne Rollen zu sehen ist.
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Bei sehr großer Schrift fest 44, damit der Name größer bleibt als alles darunter.
    @ViewBuilder
    private var headline: some View {
        Group {
            if gross {
                Text(core.paywall.headline).font(.system(size: 44, weight: .semibold)).tracking(-1.5)
            } else {
                Text(core.paywall.headline).schrift(.titel)
            }
        }
        .foregroundStyle(Palette.text)
        .accessibilityAddTraits(.isHeader)
    }

    // MARK: Tarife

    @ViewBuilder
    private func tarifListe(_ tarife: [Tarif], wahl: Tarif?) -> some View {
        if tarife.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                if core.purchases.loadFailed {
                    Text(T("pay.unavailable")).schrift(.unterzeile).foregroundStyle(Palette.neben)
                        .fixedSize(horizontal: false, vertical: true)
                    Button { Task { await core.purchases.reloadProducts() } } label: {
                        Text(T("pay.retry")).schrift(.stark).foregroundStyle(Palette.text).frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    if core.purchases.canUseDeveloperUnlock {
                        Button { core.purchases.setDeveloperUnlock(true) } label: { klein(T("pay.dev")).frame(minHeight: 44).contentShape(Rectangle()) }
                            .buttonStyle(.plain)
                    }
                } else {
                    ProgressView()
                }
            }
            .frame(maxWidth: .infinity, minHeight: 120, alignment: .leading)
        } else {
            VStack(spacing: 0) {
                ForEach(tarife) { tarif in
                    Button { gewaehlt = tarif.id } label: { tarifZeile(tarif, an: tarif.id == wahl?.id) }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(tarif.id == wahl?.id ? .isSelected : [])
                }
                Linie()
            }
        }
    }

    private func tarifZeile(_ tarif: Tarif, an: Bool) -> some View {
        HStack(alignment: .center, spacing: 14) {
            Wahlkreis(an: an)
            FlexRow {
                VStack(alignment: .leading, spacing: 0) {
                    Text(tarif.titel).schrift(an ? .stark : .zeile).foregroundStyle(Palette.text)
                    if tarif.testTage > 0 { Text(T("pay.trial.note", tarif.testTage)).schrift(.neben).foregroundStyle(Palette.neben) }
                    if tarif.guenstiger, let monat = tarif.proMonat {
                        Text(T("pay.perMonthValue", monat)).schrift(.neben).foregroundStyle(Palette.neben)
                    }
                }
                FlexGap()
                VStack(alignment: gross ? .leading : .trailing, spacing: 0) {
                    Text(tarif.preis).schrift(an ? .stark : .zeile).foregroundStyle(Palette.text)
                    Text(T("pay.per", tarif.zeitraum)).schrift(.neben).foregroundStyle(Palette.neben)
                }
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 14)
        .overlay(alignment: .top) { Linie() }
        .contentShape(Rectangle())
    }

    // MARK: Gratis gegen Plus

    private var vergleich: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !gross {
                HStack(spacing: 0) {
                    Spacer(minLength: 0)
                    Text(T("pay.col.free")).fixedSize().frame(width: 56)
                    Text(verbatim: "Plus").frame(width: 96, alignment: .trailing)
                }
                .schrift(.klein)
                .foregroundStyle(Palette.neben)
                .frame(minHeight: 24)
                .accessibilityHidden(true)
            }
            ForEach(core.paywall.benefits) { b in
                let frei: String = b.freeValue ?? "–"
                let plus: String = b.premiumValue ?? "–"
                let gratis: String = T("pay.col.free") + ": " + frei
                let mitPlus: String = "Plus: " + plus
                VStack(alignment: .leading, spacing: 4) {
                    if gross {
                        // Große Schrift: volle Breite für den Text, sonst brechen lange Wörter mitten durch.
                        Text(b.text).schrift(.zeile).foregroundStyle(Palette.text)
                        Text(gratis).schrift(.neben).foregroundStyle(Palette.neben)
                        Text(mitPlus).schrift(.neben).foregroundStyle(Palette.text)
                    } else {
                        HStack(spacing: 0) {
                            Text(b.text)
                            Spacer(minLength: 8)
                            Text(frei).foregroundStyle(Palette.neben).frame(width: 56)
                            Text(plus).frame(width: 96, alignment: .trailing)
                        }
                        .schrift(.zeile)
                        .foregroundStyle(Palette.text)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, gross ? 14 : 8)
                .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
                .overlay(alignment: .top) { Linie() }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel([b.text, gratis, mitPlus].joined(separator: ", "))
            }
        }
    }

    // MARK: Was gilt

    private func kleingedrucktes(_ tarif: Tarif?) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if let tarif { klein((Tarif.zeigtMuster(core.purchases) ? T("pay.sample") + " " : "") + kleinText(tarif)) }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 20) { verweise }
                VStack(alignment: .leading, spacing: 0) { verweise }
            }
        }
    }

    @ViewBuilder
    private var verweise: some View {
        verweis(T("pay.restore")) { Task { await wiederherstellen() } }.disabled(stelltWiederHer)
        verweis(T("pay.terms")) { openURL(core.config.legal.terms) }
        verweis(T("pay.privacy")) { openURL(core.config.legal.privacy) }
    }

    private func verweis(_ text: String, _ aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) {
            Text(text).underline().schrift(.klein).foregroundStyle(Palette.neben).lineLimit(1).fixedSize()
                .frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func kleinText(_ tarif: Tarif) -> String {
        guard tarif.testTage > 0 else { return T("pay.fine.plain", tarif.preis, tarif.zeitraum) }
        return T("pay.fine.trial", tarif.testTage, tag(tarif.ersteAbbuchung(), .long), tarif.preis, tarif.zeitraum)
    }

    private func tag(_ datum: Date, _ art: Date.FormatStyle.DateStyle) -> String {
        datum.formatted(Date.FormatStyle(date: art, time: .omitted).locale(AppLang.locale))
    }

    // MARK: Fester Fuß: Knopf und eine Preiszeile

    private func fuss(_ tarif: Tarif?) -> some View {
        VStack(spacing: 8) {
            Button { Task { await kaufe(tarif) } } label: {
                if kauft {
                    ProgressView().tint(Palette.neben)
                } else {
                    Text((tarif?.testTage ?? 0) > 0 ? T("pay.cta.trial", tarif?.testTage ?? 0) : T("pay.cta.start"))
                }
            }
            .buttonStyle(KnopfStil())
            .disabled(tarif == nil || kauft)
            .accessibilityIdentifier("buy")
            if let tarif {
                klein(tarif.testTage > 0 ? T("pay.line.trial", tag(tarif.ersteAbbuchung(), .numeric), tarif.preis, tarif.zeitraum)
                                         : T("pay.line", tarif.preis, tarif.zeitraum))
                    .multilineTextAlignment(.center)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .padding(.horizontal, Mass.rand)
        .padding(.top, 12)
        .frame(maxWidth: Mass.breiteste)
        .frame(maxWidth: .infinity)
        .background(Palette.grund.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Linie() }
    }

    // MARK: Kauf

    private func kaufe(_ tarif: Tarif?) async {
        guard let tarif, let product = tarif.product else { return }
        kauft = true
        defer { kauft = false }
        do {
            switch try await core.purchases.purchase(product) {
            case .active:
                let jetzt = Date.now
                if let wann = tarif.erinnerung(ab: jetzt), await Reminders.requestPermission() {
                    await Reminders.scheduleOnce(id: "core.trial", at: wann, title: core.config.displayName, body: tarif.mitteilung(ab: jetzt))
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
