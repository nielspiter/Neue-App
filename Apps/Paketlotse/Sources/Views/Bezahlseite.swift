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
            liste.append(Tarif(id: p.id, titel: T("pay.year"), preis: p.textPrice, zeitraum: T("pay.period.year"),
                               testTage: kauf.trialDays(for: p), guenstiger: guenstiger, proMonat: proMonat(p.price, p.priceFormatStyle), product: p))
        }
        if let p = kauf.monthly {
            liste.append(Tarif(id: p.id, titel: T("pay.month"), preis: p.textPrice, zeitraum: T("pay.period.month"),
                               testTage: kauf.trialDays(for: p), guenstiger: false, product: p))
        }
        return liste
    }

    /// Aus dem echten Jahrespreis des Shops gerechnet, nie fest eingetragen.
    static func proMonat(_ jahrespreis: Decimal, _ schreibweise: Decimal.FormatStyle.Currency, locale: Locale = AppLang.numbers) -> String {
        Money.store(jahrespreis / 12, style: schreibweise, locale: locale)
    }

    static func muster(_ config: SubscriptionConfig) -> [Tarif] {
        func geld(_ wert: Double) -> String { wert.formatted(.currency(code: "EUR").locale(AppLang.numbers)) }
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
        TextLanguage.calendar.date(byAdding: .day, value: testTage, to: heute) ?? heute
    }

    /// Tag des Gratis-Tests, an dem die Erinnerung kommt: früh genug, um noch zu kündigen. Ohne Test keiner.
    /// Der Satz auf der Seite und die geplante Mitteilung nehmen beide diesen Wert.
    var erinnerungsTag: Int? { testTage > 1 ? Reminders.trialReminderDay(trialDays: testTage) : nil }

    func erinnerung(ab heute: Date = .now) -> Date? {
        erinnerungsTag.flatMap { TextLanguage.calendar.date(byAdding: .day, value: $0, to: heute) }
    }

    /// Steht direkt am Knopf in eigener Zeile: erste Abbuchung, Preis und Zeitraum. Darunter `pay.renews`.
    func abbuchung(ab heute: Date = .now) -> String {
        let tag = ersteAbbuchung(ab: heute).formatted(Date.FormatStyle(date: .numeric, time: .omitted, locale: AppLang.locale, calendar: TextLanguage.calendar))
        return testTage > 0 ? T("pay.line.trial", tag, preis, zeitraum) : T("pay.line", preis, zeitraum)
    }

    /// Kurz und fest am Kaufknopf: „danach 29,99 € pro Jahr, verlängert sich“; ohne Gratis-Tage nur Preis und Verlängerung.
    var verlaengerung: String {
        let betrag: String = String(format: CoreText.current(testTage > 0 ? "paywall.cta.then" : "paywall.cta.price"), preis, zeitraum)
        return T("paywall.renewsLine", betrag)
    }

    /// Testdauer oder „Jetzt starten“.
    var knopf: String { testTage > 0 ? T("pay.cta.trial", testTage) : T("pay.cta.start") }

    /// Nennt das Ende und den Weg zum Kündigen mit den Wörtern, die in der App stehen.
    func mitteilung(ab heute: Date = .now) -> String {
        T("pay.notification", ersteAbbuchung(ab: heute).ganzesDatum, T("tab.me"), T("ich.manage"))
    }
}

/// Eigene Bezahlseite: Preis, erste Abbuchung und Verlängerung am Knopf, alles Weitere rollt mit. Regeln wie im Kern:
/// großer Preis = Abbuchungsbetrag, Schließen immer da, kein Wochenabo, kein zweites Angebot.
struct Bezahlseite: View {
    let onClose: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var stufe
    /// Nur für Bildschirmfotos: `-shotPlan <Kennung>` wählt ein Abo vor.
    @State private var gewaehlt: String? = UserDefaults.standard.string(forKey: "shotPlan")
    @State private var kauft = false
    @State private var stelltWiederHer = false
    @State private var meldung: Meldung?
    @State private var zusage: Reminders.Promise = .ifAllowed
    /// Höhe zwischen Kopfzeile und Fuß: Ist mehr Platz als Inhalt, verteilt er sich auf die Lücken.
    @State private var sichtHoehe: CGFloat = 0

    struct Meldung: Identifiable {
        let id = UUID()
        let titel: String
        let text: String
    }

    private var gross: Bool { stufe.isAccessibilitySize }
    private var luecke: CGFloat { Mass.niedrig ? 16 : Mass.luecke }
    /// So weit wachsen die Preise. Auf dem kleinen iPhone eine Stufe weniger: Sonst schneidet der Fuß die Zeile „Erste Abbuchung“ an.
    private var tarifGrenze: DynamicTypeSize { Mass.niedrig ? .accessibility1 : .accessibility2 }

    var body: some View {
        let tarife = Tarif.alle(core.purchases)
        let wahl = tarife.first { $0.id == gewaehlt } ?? tarife.first
        VStack(spacing: 0) {
            Kopfzeile(links: .schliessen, aktion: onClose) {
                if Tarif.zeigtMuster(core.purchases) { klein(T("pay.sample")).dynamicTypeSize(.large) }
            }
            .padding(.horizontal, Mass.rand).frame(maxWidth: Mass.breiteste)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    kopf.padding(.top, Mass.titelUnterKopf)
                    Spacer(minLength: luecke)
                    tarifListe(tarife, wahl: wahl).dynamicTypeSize(...tarifGrenze)
                    // Sehr große Schrift: Was beim Kauf gilt, steht direkt unter den Preisen, damit unten nur der Knopf Platz braucht.
                    if gross, let wahl { bedingungen(wahl).dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 8) }
                    Spacer(minLength: luecke)
                    vergleich
                    // Was ohne Plus geht, in einem Satz statt in Zeilen mit „ja“ auf beiden Seiten.
                    if let frei = core.paywall.freeNote {
                        hinweis(frei).padding(.top, Mass.knopf)
                    }
                    if let tag = wahl?.erinnerungsTag, zusage != .none {
                        // Zugesagt wird die Erinnerung nur, wenn sie auch kommen kann.
                        hinweis(T(zusage == .sure ? "pay.reminder" : "pay.reminder.ask", tag)).padding(.top, Mass.eng)
                    }
                    // Die Tippflächen sind 44 hoch, der Abstand zählt ab dem Text.
                    Spacer(minLength: max(0, luecke - 13))
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 20) { verweise }
                        VStack(alignment: .leading, spacing: 0) { verweise }
                    }
                }
                .padding(.horizontal, Mass.rand)
                .padding(.bottom, 4)
                .frame(maxWidth: Mass.breiteste, alignment: .leading)
                .frame(maxWidth: .infinity, minHeight: sichtHoehe)
            }
            .scrollBounceBehavior(.basedOnSize)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { sichtHoehe = $0 }
            fuss(wahl)
        }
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

    private func hinweis(_ text: String) -> some View {
        Text(text).schrift(.neben).foregroundStyle(Palette.neben).fixedSize(horizontal: false, vertical: true)
    }

    /// Was beim Kauf gilt: Tag und Betrag der ersten Abbuchung in eigener dunkler Zeile, darunter Verlängerung und Kündigung.
    private func bedingungen(_ tarif: Tarif) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(tarif.abbuchung()).schrift(.nebenStark).foregroundStyle(Palette.text).fixedSize(horizontal: false, vertical: true)
            // Bei sehr großer Schrift ist auch die kleine Stufe größer als sonst 15; so steht alles über dem Knopf.
            if gross { klein(T("pay.renews")) } else { hinweis(T("pay.renews")) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Titel und Satz links, der Stapel rechts.
    @ViewBuilder
    private var kopf: some View {
        let titel = core.paywall.headline, satz = core.paywall.subheadline ?? ""
        if gross {
            VStack(alignment: .leading, spacing: 0) {
                // Fest 44, damit der Name größer bleibt als alles darunter und der Jahrespreis ohne Rollen zu sehen ist.
                Text(titel).font(.system(size: 44, weight: .semibold)).tracking(-1.5).foregroundStyle(Palette.text).accessibilityAddTraits(.isHeader)
                Text(satz).schrift(.neben).foregroundStyle(Palette.neben)
            }
            .dynamicTypeSize(...(Mass.niedrig ? DynamicTypeSize.accessibility1 : .accessibility2))
            .fixedSize(horizontal: false, vertical: true)
        } else {
            Kopf(titel: titel, unter: satz, motiv: .stapel(3))
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)
        }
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
        } else if gross {
            VStack(spacing: 0) {
                ForEach(tarife) { tarif in
                    tarifKnopf(tarif, wahl: wahl) { tarifZeileGross(tarif, an: tarif.id == wahl?.id) }
                }
                Linie()
            }
        } else {
            HStack(alignment: .top, spacing: Mass.niedrig ? 12 : Mass.luecke) {
                ForEach(tarife) { tarif in
                    let letzter = tarif.id == tarife.last?.id && tarife.count > 1
                    tarifKnopf(tarif, wahl: wahl) { tarifSpalte(tarif, an: tarif.id == wahl?.id) }
                        .frame(maxWidth: letzter ? (Mass.niedrig ? 116 : 126) : .infinity, alignment: .leading)
                }
            }
        }
    }

    private func tarifKnopf<V: View>(_ tarif: Tarif, wahl: Tarif?, @ViewBuilder _ inhalt: () -> V) -> some View {
        let flaeche = inhalt()
        return Button { gewaehlt = tarif.id } label: { flaeche }
            .buttonStyle(.plain)
            .accessibilityAddTraits(tarif.id == wahl?.id ? .isSelected : [])
    }

    /// Sehr große Schrift: Name, darunter Preis und Zeitraum in einer Zeile; der Kreis steht auf Höhe des Namens.
    private func tarifZeileGross(_ tarif: Tarif, an: Bool) -> some View {
        let versal = UIFont.preferredFont(forTextStyle: .body, compatibleWith: UITraitCollection(
            preferredContentSizeCategory: min(stufe, tarifGrenze).kategorie)).capHeight
        return HStack(alignment: .firstTextBaseline, spacing: 14) {
            Wahlkreis(an: an, groesse: 24)
                .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.center] + versal / 2 }
            VStack(alignment: .leading, spacing: 0) {
                Text(tarif.titel).schrift(an ? .stark : .zeile).foregroundStyle(Palette.text)
                Text(tarif.preis + " " + T("pay.per", tarif.zeitraum)).schrift(an ? .stark : .zeile).foregroundStyle(Palette.text)
                if tarif.guenstiger, let monat = tarif.proMonat {
                    Text(T("pay.perMonthValue", monat)).schrift(.neben).foregroundStyle(Palette.neben)
                }
            }
            Spacer(minLength: 0)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, Mass.niedrig ? 10 : 12)
        .overlay(alignment: .top) { Linie() }
        .contentShape(Rectangle())
    }

    /// Kreis und Name, der Betrag groß, darunter Zeitraum und Monatswert.
    private func tarifSpalte(_ tarif: Tarif, an: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Wahlkreis(an: an)
                Text(tarif.titel).schrift(an ? .stark : .zeile).foregroundStyle(Palette.text).lineLimit(1)
            }
            Text(tarif.preis).font(.system(size: Stil.code.satz(stufe).groesse, weight: an ? .semibold : .regular)).tracking(-0.56)
                .foregroundStyle(an ? Palette.text : Palette.neben)
                .frame(minHeight: 36)
                .padding(.top, Mass.eng)
            Text(T("pay.per", tarif.zeitraum)).schrift(.neben).foregroundStyle(Palette.neben)
            if tarif.guenstiger, let monat = tarif.proMonat {
                Text(T("pay.perMonthValue", monat)).schrift(.neben).foregroundStyle(Palette.neben)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    // MARK: Gratis gegen Plus

    /// Breite der rechten Spalte: 124, in Sprachen mit längerem Wort so viel wie nötig.
    private var plusSpalte: CGFloat {
        let woerter = core.paywall.benefits.compactMap(\.premiumValue).map { Stil.zeile.breite($0, stufe) }
        return max(Mass.niedrig ? 104 : 124, (woerter.max() ?? 0) + 16)
    }

    private var vergleich: some View {
        let rechts = plusSpalte, mitte = max(56, Stil.klein.breite(T("pay.col.free"), stufe))
        return VStack(alignment: .leading, spacing: 0) {
            if !gross {
                HStack(spacing: 0) {
                    Spacer(minLength: 0)
                    Text(T("pay.col.free")).fixedSize().frame(width: mitte, alignment: .trailing)
                    Text(verbatim: "Plus").frame(width: rechts, alignment: .trailing)
                }
                .schrift(.klein)
                .foregroundStyle(Palette.neben)
                .frame(minHeight: 26)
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
                            Text(frei).foregroundStyle(Palette.neben).frame(width: mitte, alignment: .trailing)
                            Text(plus).frame(width: rechts, alignment: .trailing)
                        }
                        .schrift(.zeile)
                        .foregroundStyle(Palette.text)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, gross ? 14 : 0)
                .frame(maxWidth: .infinity, minHeight: Mass.niedrig ? 44 : 52, alignment: .leading)
                .overlay(alignment: .top) { Linie() }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel([b.text, gratis, mitPlus].joined(separator: ", "))
            }
            Linie()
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

    // MARK: Fester Fuß: Knopf und was beim Kauf gilt

    private func fuss(_ tarif: Tarif?) -> some View {
        VStack(spacing: 8) {
            Button { Task { await kaufe(tarif) } } label: {
                if kauft {
                    ProgressView().tint(Palette.neben)
                } else {
                    Text(tarif?.knopf ?? T("pay.cta.start")).lineLimit(2).minimumScaleFactor(0.5)
                }
            }
            .buttonStyle(KnopfStil())
            .disabled(tarif == nil || kauft)
            .accessibilityIdentifier("buy")
            if !gross, let tarif { bedingungen(tarif) }
            // Sehr große Schrift: Die Bedingungen rollen, Betrag und Verlängerung bleiben am Knopf.
            if gross, let tarif {
                klein(tarif.verlaengerung)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                    .accessibilityIdentifier("paywall.renewal")
            }
        }
        .padding(.horizontal, Mass.rand)
        .padding(.top, 12)
        // iPhones mit Home-Taste haben unten keinen eigenen Rand.
        .padding(.bottom, Mass.niedrig ? 8 : 0)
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
            meldung = Meldung(titel: T("pay.error.title"), text: T("pay.error.message"))
        }
    }

    private func wiederherstellen() async {
        stelltWiederHer = true
        defer { stelltWiederHer = false }
        meldung = Self.ergebnis(await core.purchases.restorePurchases())
    }

    /// Was nach „Wiederherstellen“ zu sagen ist. Ohne Netz heißt es nie „kein Abo gefunden“. `nil`: Es hat geklappt oder wurde abgebrochen.
    static func ergebnis(_ e: Purchases.RestoreOutcome) -> Meldung? {
        switch e {
        case .restored, .cancelled: return nil
        case .notFound: return Meldung(titel: T("pay.restore.none.title"), text: T("pay.restore.none.message"))
        case .unreachable: return Meldung(titel: T("pay.restore.offline.title"), text: T("pay.restore.offline.message"))
        }
    }
}
