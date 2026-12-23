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

    struct Meldung: Identifiable {
        let id = UUID()
        let titel: String
        let text: String
    }

    private let s = KassenStil.app

    var body: some View {
        let tarife = Tarif.alle(core.purchases)
        let wahl = tarife.first { $0.id == gewaehlt } ?? tarife.first
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Was man zum Entscheiden braucht, füllt die erste Seite; das Kleingedruckte beginnt darunter, nie mit halber Zeile.
                    VStack(alignment: .leading, spacing: 0) {
                        titel
                        // Bei größter Schrift stehen beide Preise vor allem anderen.
                        if !schriftgroesse.isAccessibilitySize { untertitel }
                        tarifListe(tarife, wahl: wahl).padding(.top, 20)
                        if schriftgroesse.isAccessibilitySize { untertitel.padding(.top, 20) }
                        if let wahl { hinweise(wahl).padding(.top, 16) }
                        vorteile.padding(.top, 20)
                    }
                    .padding(.top, 58)
                    .frame(minHeight: geo.size.height, alignment: .top)
                    kleingedrucktes(wahl)
                }
                // Text höchstens rund 36 pt, damit ganze Wörter in die Zeile passen.
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
                .frame(maxWidth: 640)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicatorsFlash(onAppear: true)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { fuss(wahl) }
        .overlay(alignment: .topLeading) { schliessen }
        .background(s.grund.ignoresSafeArea())
        .task { await core.purchases.loadProducts() }
        .task { zusage = await Reminders.promise() }
        .onChange(of: core.purchases.hasAccess) { _, frei in if frei { onClose() } }
        .alert(item: $meldung) { m in
            Alert(title: Text(m.titel), message: Text(m.text), dismissButton: .cancel(Text(verbatim: "OK")))
        }
    }

    private var schliessen: some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(s.tinte)
                .frame(width: 44, height: 44)
                .background(s.grund, in: Circle())
        }
        .padding(.leading, 10)
        .padding(.top, 6)
        .accessibilityLabel(T("pay.close"))
    }

    private var titel: some View {
        Text(core.paywall.headline)
            .font(s.titel)
            .foregroundStyle(s.tinte)
            .fixedSize(horizontal: false, vertical: true)
            // Höchstens 38 pt, damit beide Preise auch bei größter Schrift ohne Rollen zu sehen sind.
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder private var untertitel: some View {
        if let satz = core.paywall.subheadline {
            Text(satz).font(s.text).foregroundStyle(s.leise)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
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
            VStack(spacing: 12) {
                ForEach(tarife) { tarif in
                    Button { gewaehlt = tarif.id } label: { tarifZeile(tarif, an: tarif.id == wahl?.id) }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(tarif.id == wahl?.id ? .isSelected : [])
                }
            }
        }
    }

    /// Jeder Tarif ist eine Bordkarte: links Name und Test, hinter dem Abriss der Betrag, den Apple abbucht.
    @ViewBuilder
    private func tarifZeile(_ tarif: Tarif, an: Bool) -> some View {
        if schriftgroesse.isAccessibilitySize { tarifGross(tarif, an: an) } else { tarifKarte(tarif, an: an) }
    }

    private func tarifKarte(_ tarif: Tarif, an: Bool) -> some View {
        let form = TicketShape(stub: 128)
        return HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 1) {
                Text(tarif.titel).font(s.textStark).foregroundStyle(s.tinte)
                if tarif.testTage > 0 { Text(T("pay.trial.note", tarif.testTage)).font(s.klein).foregroundStyle(s.akzent) }
                if tarif.guenstiger, let monat = tarif.proMonat {
                    Text(T("pay.perMonthValue", monat)).font(s.klein).foregroundStyle(s.leise)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, 16).padding(.trailing, 8).padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            VStack(spacing: 0) {
                Text(tarif.preis).font(Typo.light(26, .title2)).foregroundStyle(s.tinte).lineLimit(1).minimumScaleFactor(0.6)
                Text(T("pay.per", tarif.zeitraum)).font(s.klein).foregroundStyle(s.leise).lineLimit(1).minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 8)
            .frame(width: 128)
        }
        .frame(minHeight: tarif.testTage > 0 ? 92 : 68)
        .overlay(alignment: .trailing) {
            // Lochlinie zwischen den Kerben.
            GeometryReader { geo in
                Path { p in
                    p.move(to: CGPoint(x: 0, y: 10))
                    p.addLine(to: CGPoint(x: 0, y: geo.size.height - 10))
                }
                .stroke(Palette.ghost, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            }
            .frame(width: 128)
            .allowsHitTesting(false)
        }
        .background(form.fill(s.auswahl))
        .overlay(form.stroke(an ? s.akzent : s.linie, lineWidth: an ? 2 : 1))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Größte Schrift: „19,99 € pro Jahr“ in einer Zeile, ohne Abschnitt; Test und Monatswert folgen darunter.
    private func tarifGross(_ tarif: Tarif, an: Bool) -> some View {
        let form = RoundedRectangle(cornerRadius: s.radius, style: .continuous)
        return VStack(alignment: .leading, spacing: 4) {
            Text(tarif.preis + " " + T("pay.per", tarif.zeitraum)).font(.custom("Outfit-Light", fixedSize: 28)).foregroundStyle(s.tinte)
                .lineLimit(1).minimumScaleFactor(0.7)
            if tarif.testTage > 0 {
                Text(T("pay.trial.note", tarif.testTage)).font(.custom("Onest-Regular", fixedSize: 20)).foregroundStyle(s.akzent)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(s.auswahl, in: form)
        .overlay(form.stroke(an ? s.akzent : s.linie, lineWidth: an ? 2 : 1))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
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
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Gratis gegen Plus, ohne Symbole.
    private var vorteile: some View {
        let gross = schriftgroesse.isAccessibilitySize
        return VStack(alignment: .leading, spacing: 0) {
            if !gross {
                HStack(spacing: 12) {
                    Spacer()
                    Text(T("pay.col.free")).frame(width: 60)
                    Text(verbatim: "Plus").font(Typo.text(13, .semibold, .footnote)).foregroundStyle(s.akzent).frame(width: 84)
                }
                .font(s.klein)
                .foregroundStyle(s.leise)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.bottom, 6)
            }
            ForEach(core.paywall.benefits) { b in
                Rectangle().fill(s.linie).frame(height: 1)
                if gross {
                    // Große Schrift: volle Breite für den Text, sonst brechen lange Wörter mitten durch.
                    VStack(alignment: .leading, spacing: 6) {
                        nutzen(b.text)
                        Text(T("pay.col.free") + " " + (b.freeValue ?? "–")).foregroundStyle(s.leise)
                        Text(verbatim: "Plus " + (b.premiumValue ?? "✓")).foregroundStyle(s.akzent)
                    }
                    .font(s.textStark)
                    .padding(.vertical, 14)
                    .accessibilityElement(children: .combine)
                } else {
                    HStack(spacing: 12) {
                        nutzen(b.text)
                        Spacer(minLength: 0)
                        Text(b.freeValue ?? "–").foregroundStyle(s.leise).frame(width: 60)
                        Text(b.premiumValue ?? "✓").font(Typo.text(15, .semibold)).foregroundStyle(s.akzent)
                            .multilineTextAlignment(.center).frame(width: 84)
                    }
                    .font(s.text.monospacedDigit())
                    .padding(.vertical, 4)
                    .frame(minHeight: 48)
                    .accessibilityElement(children: .combine)
                }
            }
            Rectangle().fill(s.linie).frame(height: 1)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Eine Zeile der Tabelle; nach einem Umbruch folgt klein, was dazu gehört.
    private func nutzen(_ text: String) -> some View {
        let teile = text.split(separator: "\n", maxSplits: 1).map(String.init)
        return VStack(alignment: .leading, spacing: 2) {
            Text(teile.first ?? text).font(s.text).foregroundStyle(s.tinte)
            if teile.count > 1 { Text(teile[1]).font(s.klein).foregroundStyle(s.leise) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func kleingedrucktes(_ tarif: Tarif?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if let tarif {
                Text(kleinText(tarif))
                    .font(s.klein)
                    .foregroundStyle(s.leise)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    verweise(punkte: true)
                }
                VStack(alignment: .leading, spacing: 0) {
                    verweise(punkte: false)
                }
            }
            .font(s.klein)
            .foregroundStyle(s.leise)
        }
    }

    @ViewBuilder
    private func verweise(punkte: Bool) -> some View {
        Button { Task { await wiederherstellen() } } label: { verweis(T("pay.restore")) }.disabled(stelltWiederHer)
        if punkte { Text(verbatim: "·").accessibilityHidden(true) }
        Button { openURL(core.config.legal.terms) } label: { verweis(T("pay.terms")) }
        if punkte { Text(verbatim: "·").accessibilityHidden(true) }
        Button { openURL(core.config.legal.privacy) } label: { verweis(T("pay.privacy")) }
    }

    private func verweis(_ text: String) -> some View {
        Text(text).underline().lineLimit(1).fixedSize().frame(minHeight: 44).contentShape(Rectangle())
    }

    private func kleinText(_ tarif: Tarif) -> String {
        guard tarif.testTage > 0 else { return T("pay.fine.plain", tarif.preis, tarif.zeitraum) }
        return T("pay.fine.trial", tarif.testTage, tag(tarif.ersteAbbuchung(ab: jetzt), .long), tarif.preis, tarif.zeitraum)
    }

    private func tag(_ datum: Date, _ art: Date.FormatStyle.DateStyle) -> String {
        datum.formatted(Date.FormatStyle(date: art, time: .omitted).locale(KassenStil.locale))
    }

    // MARK: Fester Fuß: Knopf und eine Preiszeile

    private func fuss(_ tarif: Tarif?) -> some View {
        VStack(spacing: 6) {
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
                .background(s.akzent, in: RoundedRectangle(cornerRadius: s.knopfRadius, style: .continuous))
            }
            .buttonStyle(.plain)
            .disabled(tarif == nil || kauft)
            if let tarif {
                Text(tarif.testTage > 0 ? T("pay.line.trial", tag(tarif.ersteAbbuchung(ab: jetzt), .numeric), tarif.preis, tarif.zeitraum)
                                        : T("pay.line", tarif.preis, tarif.zeitraum))
                    .font(s.klein)
                    .foregroundStyle(s.leise)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .frame(maxWidth: 640)
        .frame(maxWidth: .infinity)
        .background(s.grund.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(s.linie).frame(height: 1) }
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
