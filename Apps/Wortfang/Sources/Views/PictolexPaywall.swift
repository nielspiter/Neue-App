import StoreKit
import SwiftUI
import PhotoCore

/// Text aus dem Kern in der gewählten Sprache (Kauf-Meldungen, „Erneut versuchen“). Sätze mit Anrede stehen in der App:
/// Der Kern siezt auf Französisch und Portugiesisch, Pictolex duzt überall.
func kernText(_ key: String) -> String { CoreText.current(key) }

func kernText(_ key: String, _ args: CVarArg...) -> String {
    String(format: CoreText.current(key), locale: AppSprache.locale, arguments: args)
}

/// Bezahlseite: ein Abendessen mit seinen Wörtern, was Pictolex Plus bringt, beide Abos, ein Knopf und die erste Abbuchung
/// mit Tag und Betrag. Preise kommen immer von Apple; ohne Antwort steht keiner da.
struct PictolexPaywall: View {
    let onClose: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var schriftgroesse
    @State private var gewaehlt: String?
    @State private var kauft = false
    @State private var stelltHer = false
    @State private var meldung: Meldung?
    @State private var zusage: Reminders.Promise = .none

    private struct Meldung { let titel: String; let text: String }

    struct Angebot: Identifiable, Equatable {
        let id: String
        let jaehrlich: Bool
        let preis: String
        /// Preis je Monat beim Jahresabo.
        let jeMonat: String?
        let testTage: Int

        /// Erster Abbuchungstag, Betrag, Verlängerung, Kündigung. Ohne Gratis-Tage gilt der Betrag ab heute.
        func bedingungen(now: Date) -> String {
            guard testTage > 0 else { return jaehrlich ? T("paywall.plain.year", preis) : T("paywall.plain.month", preis) }
            let tag = Calendar.current.date(byAdding: .day, value: testTage, to: now) ?? now
            let text = tag.local(.dateTime.day().month(.wide)).replacingOccurrences(of: " ", with: "\u{00A0}")
            return jaehrlich ? T("paywall.terms.year", text, preis) : T("paywall.terms.month", text, preis)
        }
    }

    private var gross: Bool { schriftgroesse.isAccessibilitySize }

    /// Nur für Bildschirmfotos (Testfassung mit `-showPaywall YES`), wenn Apple keine oder fremde Preise liefert.
    private var beispiel: Bool {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "showPaywall") else { return false }
        let produkte = core.purchases.products
        return produkte.isEmpty || produkte.contains { $0.priceFormatStyle.currencyCode != "EUR" }
        #else
        return false
        #endif
    }

    private static func beispielPreis(_ wert: Double) -> String { wert.formatted(.currency(code: "EUR").locale(AppSprache.locale)) }

    private var angebote: [Angebot] {
        let kaeufe = core.purchases
        if beispiel {
            let config = kaeufe.config
            return [
                Angebot(id: config.yearlyID, jaehrlich: true, preis: Self.beispielPreis(config.sampleYearlyPrice),
                        jeMonat: Self.beispielPreis(config.sampleYearlyPrice / 12), testTage: config.trialDays),
                Angebot(id: config.monthlyID ?? "monthly", jaehrlich: false, preis: Self.beispielPreis(config.sampleMonthlyPrice),
                        jeMonat: nil, testTage: 0)
            ]
        }
        var liste: [Angebot] = []
        if let jahr = kaeufe.yearly {
            liste.append(Angebot(id: jahr.id, jaehrlich: true, preis: jahr.displayPrice,
                                 jeMonat: (jahr.price / 12).formatted(jahr.priceFormatStyle), testTage: kaeufe.trialDays(for: jahr)))
        }
        if let monat = kaeufe.monthly {
            liste.append(Angebot(id: monat.id, jaehrlich: false, preis: monat.displayPrice, jeMonat: nil,
                                 testTage: kaeufe.trialDays(for: monat)))
        }
        return liste
    }

    private var wahl: Angebot? { angebote.first { $0.id == gewaehlt } ?? angebote.first }

    var body: some View {
        GeometryReader { geo in
            let oben = geo.safeAreaInsets.top
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if gross {
                        // Größte Schrift: kein Foto, damit Preise und Knopf gleich zu sehen sind.
                        HStack {
                            Spacer()
                            schliessen(aufFoto: false)
                        }
                        .padding(.horizontal, Stil.rand)
                        .padding(.top, oben + 4)
                    } else {
                        foto(breite: geo.size.width, oben: oben)
                            // Kleine iPhones: weniger Foto, damit das Kleingedruckte nicht angeschnitten wird.
                            .frame(minHeight: geo.size.height + oben < 700 ? 140 : 210, maxHeight: .infinity)
                    }
                    inhalt
                        .padding(.horizontal, Stil.rand)
                        .padding(.top, gross ? 4 : 16)
                        .padding(.bottom, 4)
                }
                .frame(minHeight: geo.size.height + oben, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
            .ignoresSafeArea(edges: .top)
        }
        .wortGrund()
        // Das Foto reicht bis an den Rand; die Uhr wäre darauf nicht lesbar.
        .statusBarHidden(!gross)
        .task {
            await core.purchases.loadProducts()
            zusage = await Reminders.promise()
        }
        .onChange(of: core.purchases.hasAccess) { _, aktiv in if aktiv { onClose() } }
        .alert(meldung?.titel ?? "", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } }), presenting: meldung) { _ in
            Button(kernText("common.ok"), role: .cancel) {}
        } message: { Text($0.text) }
    }

    private func foto(breite: CGFloat, oben: CGFloat) -> some View {
        // In der Ecke über dem dunklen Rand des Fotos: So liegt der Knopf auf keinem Glas. Das Foto beginnt mit seiner Oberkante.
        let knopf = CGRect(x: breite - Stil.rand - 44, y: 14, width: 44, height: 44)
        return BeispielFoto(szene: "abendessen",
                            zustand: ["candeliere": .wort, "bicchiere": .wort, "burro": .wort, "cucchiaio": .wort],
                            ausschnitt: .mitte(CGPoint(x: 0.5, y: 0), zoom: 1), schrift: Schildschrift.groesse(schriftgroesse),
                            sperre: [knopf, CGRect(x: 0, y: 0, width: breite, height: oben)])
            .overlay(alignment: .topTrailing) {
                schliessen(aufFoto: true).padding(.trailing, Stil.rand).padding(.top, knopf.minY)
            }
    }

    private func schliessen(aufFoto: Bool) -> some View {
        RundKnopf(symbol: "xmark", ansage: T("common.close"), aufFoto: aufFoto) {
            Haptics.tap()
            onClose()
        }
        .accessibilityIdentifier("paywall.close")
    }

    private var inhalt: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("paywall.headline"))
                .schrift(.kopf)
                .foregroundStyle(Stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if !gross { nutzen.padding(.top, 5) }
            abos.padding(.top, 8)
            kaufen.padding(.top, 10)
            if gross && angebote.count > 1 { einzelheiten.padding(.top, 14) }
            kleingedrucktes.padding(.top, 8)
            if gross { nutzen.padding(.top, 16) }
            links.padding(.top, gross ? 12 : 2)
        }
    }

    private var nutzen: some View {
        Text(T("paywall.sub")).schrift(.notiz).foregroundStyle(Stil.leise).fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Abos

    @ViewBuilder
    private var abos: some View {
        if !angebote.isEmpty {
            VStack(spacing: 0) {
                ForEach(angebote) { angebot in
                    if angebot.id != angebote.first?.id { Haarlinie() }
                    zeile(angebot)
                }
            }
        } else if core.purchases.isLoading {
            ProgressView().frame(maxWidth: .infinity, minHeight: 112)
        } else {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("paywall.unavailable")).schrift(.text).foregroundStyle(Stil.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                Button(kernText("common.retry")) { Task { await core.purchases.reloadProducts() } }.buttonStyle(WortRandTaste())
                if core.purchases.canUseDeveloperUnlock {
                    Button(kernText("paywall.devUnlock")) { core.purchases.setDeveloperUnlock(true) }.buttonStyle(WortLinkTaste())
                }
            }
        }
    }

    private func zeile(_ angebot: Angebot) -> some View {
        let an = angebot.id == wahl?.id
        let name = angebot.jaehrlich ? T("paywall.year") : T("paywall.month")
        let test = testText(angebot)
        let neben = nebenText(angebot)
        return Button {
            Haptics.tick()
            gewaehlt = angebot.id
        } label: {
            HStack(alignment: gross ? .top : .center, spacing: 12) {
                Circle()
                    .strokeBorder(an ? Stil.tinte : Stil.rahmen, lineWidth: an ? 7 : 1.5)
                    .frame(width: 24, height: 24)
                    .padding(.top, gross ? 10 : 0)
                if gross {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(name).schrift(.textStark).foregroundStyle(Stil.tinte)
                        Text(angebot.preis).schrift(.textStark).foregroundStyle(Stil.tinte)
                        // Nur beim gewählten Abo, damit beide Preise und der Knopf zusammen zu sehen sind; das andere steht unter dem Knopf.
                        // Die Gratis-Tage des Jahresabos nennt schon der Knopf direkt darunter.
                        if an {
                            Text(angebot.jeMonat == nil ? test : neben).schrift(.notiz).foregroundStyle(Stil.leise)
                                .lineLimit(1).minimumScaleFactor(0.7)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(name).schrift(.textStark).foregroundStyle(Stil.tinte)
                        Text(test).schrift(.notiz).foregroundStyle(Stil.leise)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 4)
                    VStack(alignment: .trailing, spacing: 0) {
                        Text(angebot.preis).schrift(.textStark).foregroundStyle(Stil.tinte)
                        Text(neben).schrift(.notiz).foregroundStyle(Stil.leise)
                    }
                    .fixedSize()
                }
            }
            .multilineTextAlignment(.leading)
            .padding(.vertical, 7)
            .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(an ? [.isButton, .isSelected] : .isButton)
    }

    private func testText(_ angebot: Angebot) -> String {
        angebot.testTage > 0 ? T("paywall.trial", angebot.testTage) : T("paywall.trial.none")
    }

    private func nebenText(_ angebot: Angebot) -> String {
        angebot.jeMonat.map { T("paywall.perMonth", $0) } ?? T("paywall.monthly")
    }

    /// Größte Schrift: Preis je Monat und Gratis-Tage des nicht gewählten Abos unter dem Knopf. Das gewählte steht ganz darüber.
    private var einzelheiten: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(angebote.filter { $0.id != wahl?.id }) { angebot in
                VStack(alignment: .leading, spacing: 0) {
                    Text(angebot.jaehrlich ? T("paywall.year") : T("paywall.month")).schrift(.notizStark).foregroundStyle(Stil.tinte)
                    Text(angebot.jeMonat == nil ? angebot.preis + " " + nebenText(angebot) : nebenText(angebot))
                        .schrift(.notiz).foregroundStyle(Stil.leise)
                    Text(testText(angebot)).schrift(.notiz).foregroundStyle(Stil.leise)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var kaufen: some View {
        if let angebot = wahl {
            Button { kaufe(angebot) } label: {
                if kauft {
                    ProgressView().tint(Stil.aufTinte)
                } else {
                    Text(angebot.testTage > 0 ? T("paywall.cta.trial", angebot.testTage) : T("paywall.cta.start"))
                }
            }
            .buttonStyle(WortTaste())
            .disabled(kauft)
            .accessibilityIdentifier("paywall.buy")
        }
    }

    // MARK: Kleingedrucktes

    private var kleingedrucktes: some View {
        VStack(alignment: .leading, spacing: gross ? 10 : 4) {
            if let angebot = wahl {
                Text(angebot.bedingungen(now: CoreClock.now))
                if let hinweis = erinnerung(angebot) { Text(hinweis) }
            }
            Text(T("paywall.free"))
        }
        .schrift(gross ? .notiz : .klein)
        .foregroundStyle(Stil.leise)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Nur versprechen, was die Mitteilungen hergeben.
    private func erinnerung(_ angebot: Angebot) -> String? {
        guard angebot.testTage > 1 else { return nil }
        let tag = Reminders.trialReminderDay(trialDays: angebot.testTage)
        switch zusage {
        case .sure: return T("paywall.note.sure", tag)
        case .ifAllowed: return T("paywall.note.ask", tag)
        case .none: return nil
        }
    }

    @ViewBuilder
    private var links: some View {
        let legal = core.config.legal
        if gross {
            VStack(alignment: .leading, spacing: 0) {
                link(T("paywall.link.restore")) { stelleHer() }
                link(T("paywall.link.terms")) { openURL(legal.terms) }
                link(T("paywall.link.privacy")) { openURL(legal.privacy) }
            }
        } else {
            HStack(spacing: 8) {
                link(T("paywall.link.restore")) { stelleHer() }
                Spacer(minLength: 0)
                link(T("paywall.link.terms")) { openURL(legal.terms) }
                Spacer(minLength: 0)
                link(T("paywall.link.privacy")) { openURL(legal.privacy) }
            }
        }
    }

    private func link(_ titel: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(titel)
                .schrift(gross ? .text : .klein)
                .foregroundStyle(Stil.tinte)
                .lineLimit(gross ? nil : 1)
                .minimumScaleFactor(0.75)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(stelltHer)
    }

    // MARK: Kauf

    private func stelleHer() {
        guard !stelltHer else { return }
        stelltHer = true
        Task { @MainActor in
            let ergebnis = await core.purchases.restorePurchases()
            stelltHer = false
            switch ergebnis {
            case .restored, .cancelled: break
            case .notFound: meldung = Meldung(titel: kernText("paywall.restore.none.title"), text: kernText("paywall.restore.none.message"))
            case .unreachable: meldung = Meldung(titel: kernText("paywall.restore"), text: T("paywall.restore.unreachable"))
            }
        }
    }

    private func kaufe(_ angebot: Angebot) {
        // Beispielpreise (nur Bildschirmfotos) lassen sich nicht kaufen.
        guard !beispiel, let produkt = core.purchases.products.first(where: { $0.id == angebot.id }) else { return }
        kauft = true
        Task { @MainActor in
            defer { kauft = false }
            do {
                switch try await core.purchases.purchase(produkt) {
                case .active:
                    Haptics.success()
                    if angebot.testTage > 1, await Reminders.requestPermission() {
                        await Reminders.scheduleOnce(id: "core.trial", afterDays: Reminders.trialReminderDay(trialDays: angebot.testTage), hour: 10,
                                                     title: core.config.displayName, body: T("trial.notification"))
                    }
                    onClose()
                case .pending:
                    meldung = Meldung(titel: kernText("paywall.pending.title"), text: kernText("paywall.pending.message"))
                case .cancelled:
                    break
                }
            } catch {
                meldung = Meldung(titel: kernText("paywall.error.title"), text: error.localizedDescription)
            }
        }
    }
}
