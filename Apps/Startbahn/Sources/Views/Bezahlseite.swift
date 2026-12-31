import SwiftUI
import StoreKit
import PhotoCore

/// Öffnet die Bezahlseite von überall. Eigener Schalter statt `core.isPaywallPresented`, weil diese App ihre eigene Seite zeigt.
@MainActor
@Observable
final class Kasse {
    static let shared = Kasse()
    var offen = false
    /// Warum die Seite aufgeht („OS 501 ist Ihr 4. kommender Flug …“); steht statt des Satzes unter dem Titel.
    private(set) var grund: String?

    func open(reason: String? = nil) {
        grund = reason
        offen = true
    }

    /// Was nach „Wiederherstellen“ zu sagen ist. Ohne Netz weiß niemand, ob es ein Abo gibt; wer selbst abbricht, braucht keine Meldung.
    static func meldung(_ ergebnis: Purchases.RestoreOutcome) -> String? {
        switch ergebnis {
        case .restored: return T("ich.plusActive")
        case .notFound: return T("pay.restore.none.title")
        case .unreachable: return T("pay.restore.unreachable")
        case .cancelled: return nil
        }
    }

    /// Dienste erzeugen; das Startargument `-showPaywall YES` (nur Bildschirmfotos) öffnet die eigene Seite statt der des Kerns.
    static func dienste(_ core: CoreServices) -> CoreServices {
        if core.isPaywallPresented {
            core.isPaywallPresented = false
            #if DEBUG
            shared.open(reason: ShotTime.isShot && UserDefaults.standard.bool(forKey: "shotFourth") ? T("paywall.fourth", "OS\u{00A0}501", 4, Plan.freeUpcoming) : nil)
            #endif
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

    private var big: Bool { schriftgroesse.isAccessibilitySize }
    /// Wenig Platz über dem Fuß: engere Abstände, damit keine Zeile angeschnitten ist.
    private var eng: Bool { big || Screen.isSmall }

    var body: some View {
        let tarife = Tarif.alle(core.purchases)
        let wahl = tarife.first { $0.id == gewaehlt } ?? tarife.first
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                kopf
                // Bei größter Schrift stehen beide Preise vor allem anderen.
                if !big { untertitel.padding(.top, 2) }
                tarifListe(tarife, wahl: wahl).padding(.top, eng ? 10 : 16)
                // Dort folgt gleich der Vergleich; nur warum die Seite aufging, steht noch davor.
                if big, Kasse.shared.grund != nil { untertitel.padding(.top, 8) }
                if !big, let wahl { hinweise(wahl) }
                vorteile.padding(.top, big ? 24 : eng ? 8 : 16)
                if big, Kasse.shared.grund == nil { untertitel.padding(.top, 24) }
                if big, let wahl { hinweise(wahl) }
                kleingedrucktes
            }
            // Text höchstens rund 36 pt, damit ganze Wörter in die Zeile passen.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .titlePlace().rand().padding(.bottom, Screen.isSmall ? 0 : 24)
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicatorsFlash(onAppear: true)
        .shotBottom()
        .statusGround()
        .safeAreaInset(edge: .bottom, spacing: 0) { fuss(wahl) }
        .background(Palette.paper.ignoresSafeArea())
        .task { await core.purchases.loadProducts() }
        .task { zusage = await Reminders.promise() }
        .onChange(of: core.purchases.hasAccess) { _, frei in if frei { onClose() } }
        .alert(item: $meldung) { m in
            Alert(title: Text(m.titel), message: Text(m.text), dismissButton: .cancel(Text(verbatim: "OK")))
        }
    }

    /// Titel links, Schließen rechts in derselben Zeile.
    private var kopf: some View {
        HStack(alignment: .top, spacing: 12) {
            PageTitle(text: core.paywall.headline)
            Button(action: onClose) {
                Icon(.close, size: big ? 30 : 24).foregroundStyle(Palette.ink).frame(width: 44, height: 44, alignment: .trailing).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.vertical, -5)
            .accessibilityLabel(T("pay.close"))
            .accessibilityIdentifier("closePaywall")
        }
    }

    @ViewBuilder private var untertitel: some View {
        if let satz = Kasse.shared.grund ?? core.paywall.subheadline {
            Text(satz).schrift(.t15).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Tarife

    @ViewBuilder
    private func tarifListe(_ tarife: [Tarif], wahl: Tarif?) -> some View {
        if tarife.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                if core.purchases.loadFailed {
                    Text(T("pay.unavailable")).schrift(.t17).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                    Button(T("pay.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(LinkStyle())
                    if core.purchases.canUseDeveloperUnlock {
                        Button(T("pay.dev")) { core.purchases.setDeveloperUnlock(true) }.buttonStyle(LinkStyle(schrift: .t13, color: Palette.muted))
                    }
                } else {
                    ProgressView()
                }
            }
            .frame(maxWidth: .infinity, minHeight: 120, alignment: .leading)
        } else {
            VStack(spacing: 12) {
                ForEach(tarife) { tarif in
                    let an = tarif.id == wahl?.id
                    Button { gewaehlt = tarif.id } label: {
                        if big { tarifGross(tarif, an: an) } else { tarifKarte(tarif, an: an) }
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(an ? .isSelected : [])
                }
            }
        }
    }

    private static let abriss: CGFloat = 116

    /// Jeder Tarif ist eine Bordkarte: links Name und Test, hinter dem Abriss der Betrag, den Apple abbucht.
    private func tarifKarte(_ tarif: Tarif, an: Bool) -> some View {
        let form = TicketShape(stub: Self.abriss)
        return HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text(tarif.titel).schrift(.t17b).foregroundStyle(Palette.ink)
                if tarif.testTage > 0 { Text(T("pay.trial.note", tarif.testTage)).schrift(.t13).foregroundStyle(Palette.accent) }
                if tarif.guenstiger, let monat = tarif.proMonat {
                    Text(T("pay.perMonthValue", monat)).schrift(.t13).foregroundStyle(Palette.muted)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, 16).padding(.trailing, 8).padding(.vertical, Screen.isSmall ? 8 : 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(spacing: 0) {
                Text(tarif.preis).schrift(.light(26, 32)).foregroundStyle(Palette.ink).lineLimit(1).minimumScaleFactor(0.6)
                Text(T("pay.per", tarif.zeitraum)).schrift(.t13).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 8)
            .frame(width: Self.abriss)
        }
        .frame(minHeight: (tarif.testTage > 0 ? 92 : 68) - (Screen.isSmall ? 8 : 0))
        .overlay(alignment: .trailing) {
            // Lochlinie zwischen den Kerben.
            GeometryReader { geo in
                Path { p in
                    p.move(to: CGPoint(x: 0, y: 14))
                    p.addLine(to: CGPoint(x: 0, y: geo.size.height - 12))
                }
                .stroke(Palette.ghost, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            }
            .frame(width: Self.abriss)
            .allowsHitTesting(false)
        }
        .background(form.fill(Palette.card))
        .overlay(form.stroke(an ? Palette.accent : Palette.hair, lineWidth: an ? 2 : 1))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Größte Schrift: „19,99 € pro Jahr“ in einer Zeile, ohne Abschnitt; der Test folgt darunter.
    private func tarifGross(_ tarif: Tarif, an: Bool) -> some View {
        let form = RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)
        return VStack(alignment: .leading, spacing: 0) {
            Text(tarif.preis + " " + T("pay.per", tarif.zeitraum)).font(.custom("Outfit-Light", fixedSize: 34)).foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
            if tarif.testTage > 0 {
                Text(T("pay.trial.note", tarif.testTage)).font(.custom("Onest-Regular", fixedSize: 27)).foregroundStyle(Palette.accent)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.card, in: form)
        .overlay(form.stroke(an ? Palette.accent : Palette.hair, lineWidth: an ? 2 : 1))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    // MARK: Was gilt

    /// Erinnerung nur, wenn sie auch kommen kann. Was ohne Abo frei bleibt, sagt die Tabelle und der Satz darunter.
    @ViewBuilder private func hinweise(_ tarif: Tarif) -> some View {
        if zusage != .none, let tag = tarif.erinnerungsTag { Note(text: T(zusage == .sure ? "pay.reminder" : "pay.reminder.ask", tag)) }
    }

    private static let gratisBreite: CGFloat = 52, plusBreite: CGFloat = 92

    /// Gratis gegen Plus, ohne Symbole. Striche und Haken stehen auf einer Mittellinie, auch neben zwei Zeilen Text.
    private var vorteile: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !big {
                HStack(spacing: 12) {
                    Spacer(minLength: 0)
                    Text(T("pay.col.free")).schrift(.t13).foregroundStyle(Palette.muted).lineLimit(1).fixedSize().frame(width: Self.gratisBreite)
                    Text(verbatim: "Plus").schrift(.t13b).foregroundStyle(Palette.accent).frame(width: Self.plusBreite)
                }
                .padding(.bottom, 6)
            }
            ForEach(core.paywall.benefits) { b in
                if big {
                    // Große Schrift: volle Breite für den Text, sonst brechen lange Wörter mitten durch.
                    VStack(alignment: .leading, spacing: 0) {
                        Line()
                        VStack(alignment: .leading, spacing: 0) {
                            Text(b.text).schrift(.t17b).foregroundStyle(Palette.ink)
                            Text(T("pay.col.free") + " " + (b.freeValue ?? "–")).schrift(.t17).foregroundStyle(Palette.muted)
                            Text(verbatim: "Plus " + (b.premiumValue ?? "✓")).schrift(.t17b).foregroundStyle(Palette.accent)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.vertical, 14)
                    }
                    .accessibilityElement(children: .combine)
                } else {
                    Row(tight: Screen.isSmall) { RowText(text: b.text) } value: {
                        HStack(spacing: 12) {
                            Text(b.freeValue ?? "–").schrift(.t17).foregroundStyle(Palette.muted).frame(width: Self.gratisBreite)
                            Group {
                                if let wert = b.premiumValue {
                                    Text(wert).schrift(.t15b).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                                } else { CheckMark(passed: true) }
                            }
                            .foregroundStyle(Palette.accent).frame(width: Self.plusBreite)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            Line()
        }
    }

    /// Verlängerung und Kündigung, dann die drei Verweise. Betrag, Zeitraum und Tag der Abbuchung stehen am Knopf; jede Aussage genau einmal.
    private var kleingedrucktes: some View {
        VStack(alignment: .leading, spacing: 0) {
            Note(text: T("pay.fine.short"))
            // 8 bis zum Text; die Tippfläche ragt darüber hinaus.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 20) { verweise }
                VStack(alignment: .leading, spacing: 0) { verweise }
            }
            .padding(.top, -5)
        }
    }

    @ViewBuilder private var verweise: some View {
        Button { Task { await wiederherstellen() } } label: { verweis(T("pay.restore")) }.disabled(stelltWiederHer)
        Button { openURL(core.config.legal.terms) } label: { verweis(T("pay.terms")) }
        Button { openURL(core.config.legal.privacy) } label: { verweis(T("pay.privacy")) }
    }

    private func verweis(_ text: String) -> some View {
        Text(text).underline().schrift(.t13).foregroundStyle(Palette.muted).lineLimit(1).fixedSize().frame(minHeight: 44).contentShape(Rectangle())
    }

    // MARK: Fester Fuß: Knopf und eine Preiszeile

    private func fuss(_ tarif: Tarif?) -> some View {
        Foot {
            Button { Task { await kaufe(tarif) } } label: {
                if kauft { ProgressView().tint(Palette.onAccent) } else {
                    Text((tarif?.testTage ?? 0) > 0 ? T("pay.cta.trial", tarif?.testTage ?? 0) : T("pay.cta.start"))
                }
            }
            .buttonStyle(BlockButtonStyle())
            .disabled(tarif == nil || kauft)
            .accessibilityIdentifier("buy")
            if let tarif {
                let betrag: String = tarif.testTage > 0 ? T("pay.line.trial", tarif.ersteAbbuchung(ab: jetzt).dayMonthYear(), tarif.preis, tarif.zeitraum)
                    : T("pay.line", tarif.preis, tarif.zeitraum)
                Text(T("paywall.renewsLine", betrag))
                    .schrift(.t13).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
        }
        // Der Fuß bleibt flach, damit bei größter Schrift beide Preise darüber Platz haben.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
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
        case .restored, .cancelled: break
        case .notFound: meldung = Meldung(titel: T("pay.restore.none.title"), text: T("pay.restore.none.message"))
        case .unreachable: meldung = Meldung(titel: T("pay.restore"), text: T("pay.restore.unreachable"))
        }
    }
}
