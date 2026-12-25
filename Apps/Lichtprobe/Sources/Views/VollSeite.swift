import SwiftUI
import StoreKit
import PhotoCore

/// Ein Angebot auf der Bezahlseite. Der Preis kommt immer von Apple; Beispielpreise gibt es nur auf Bildschirmfotos im Testbau.
struct Tarif: Identifiable {
    enum Art: String { case jahr, immer, monat }
    let art: Art
    /// Betrag, den Apple abbucht, fertig geschrieben.
    let preis: String
    /// Nur beim Jahr: auf einen Monat umgerechnet, zum Vergleichen.
    var jeMonat: String?
    /// Nur beim Jahr: Ersparnis gegenüber zwölf Monaten, in ganzen Prozent.
    var ersparnis: Int?
    var testTage = 0
    var produkt: Product?
    var id: Art { art }

    var name: String { T("voll.\(art.rawValue)") }
    /// „24,99 € pro Jahr“, „49,99 € einmalig“.
    var zeile: String { T("voll.\(art.rawValue).preis", preis) }

    /// Ganze Prozent, abgerundet; nil, wenn das Jahr nicht wirklich billiger ist.
    static func ersparnis(jahr: Decimal, monat: Decimal) -> Int? {
        guard monat > 0, jahr > 0 else { return nil }
        let anteil = 1 - NSDecimalNumber(decimal: jahr / (monat * 12)).doubleValue
        let prozent = Int((anteil * 100 + 0.0001).rounded(.down))
        return prozent >= 1 ? prozent : nil
    }

    /// Der eine Satz unter dem Knopf: Betrag, Verlängerung, Kündigung; mit Gratis-Tagen auch der Tag der ersten Abbuchung.
    func kleingedrucktes(heute: Date = CoreClock.now) -> String {
        if art == .immer { return T("voll.fein.immer", preis) }
        guard testTage > 0 else { return T("voll.fein.abo", zeile) }
        let tag = Calendar.current.date(byAdding: .day, value: testTage, to: heute) ?? heute
        return T("voll.fein.test", testTage, tag.local(date: .long, time: .omitted), zeile)
    }

    /// Nur für automatische Bildschirmfotos: Der Simulator bekommt von Apple keine Preise.
    static var zeigtBeispiele: Bool {
        #if DEBUG
        return UserDefaults.standard.object(forKey: "shotStage") != nil
        #else
        return false
        #endif
    }

    @MainActor
    static func alle(_ kaeufe: Purchases) -> [Tarif] {
        if zeigtBeispiele { return beispiele(kaeufe.config) }
        var liste: [Tarif] = []
        if let jahr = kaeufe.yearly {
            var tarif = Tarif(art: .jahr, preis: jahr.displayPrice, testTage: kaeufe.trialDays(for: jahr), produkt: jahr)
            tarif.jeMonat = (jahr.price / 12).formatted(jahr.priceFormatStyle)
            if let monat = kaeufe.monthly { tarif.ersparnis = ersparnis(jahr: jahr.price, monat: monat.price) }
            liste.append(tarif)
        }
        if let immer = kaeufe.lifetime { liste.append(Tarif(art: .immer, preis: immer.displayPrice, produkt: immer)) }
        if let monat = kaeufe.monthly {
            liste.append(Tarif(art: .monat, preis: monat.displayPrice, testTage: kaeufe.trialDays(for: monat), produkt: monat))
        }
        return liste
    }

    static func beispiele(_ c: SubscriptionConfig) -> [Tarif] {
        func geld(_ betrag: Double) -> String { betrag.formatted(.currency(code: "EUR").locale(AppSprache.locale)) }
        let jahr = Tarif(art: .jahr, preis: geld(c.sampleYearlyPrice), jeMonat: geld(c.sampleYearlyPrice / 12),
                         ersparnis: ersparnis(jahr: Decimal(c.sampleYearlyPrice), monat: Decimal(c.sampleMonthlyPrice)))
        return [jahr, Tarif(art: .immer, preis: geld(AppRecipe.beispielFuerImmer)), Tarif(art: .monat, preis: geld(c.sampleMonthlyPrice))]
    }
}

/// Bezahlseite: oben das zuletzt geprüfte Foto des Nutzers (sonst ein Beispiel) in fünf Streifen bis an den Rand,
/// darunter das Fünf-Balken-Zeichen, zwei Vorteile, was gratis bleibt, und die Wahl. Jahr und „Für immer“ sind gleich groß,
/// der Monat steht schlicht darunter. Ohne Antwort von Apple gibt es keinen Preis und keinen Kauf.
struct VollSeite: View {
    let eigenes: CIImage?
    let schliessen: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var schrift
    @State private var bilder: [UIImage] = []
    @State private var wahl: Tarif.Art = .jahr
    @State private var kauft = false
    @State private var meldung: String?

    private var kaeufe: Purchases { core.purchases }
    private var tarife: [Tarif] { Tarif.alle(kaeufe) }
    private var gewaehlt: Tarif? { tarife.first { $0.art == wahl } ?? tarife.first }
    /// Ab großer Schrift bleibt unten nur der Knopf fest, alles andere rollt mit.
    private var allesRollt: Bool { schrift >= .xxLarge }

    var body: some View {
        ZStack(alignment: .topLeading) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    FuenfFelder(bilder: bilder)
                        .frame(height: schrift.isAccessibilitySize ? 170 : 280)
                        .background(Farbe.flaeche)
                    VStack(alignment: .leading, spacing: 18) {
                        HStack(spacing: 14) {
                            FuenfBalken(hoehe: 34)
                            Text(T("paywall.headline"))
                                .font(Schrift.titel)
                                .foregroundStyle(Farbe.tinte)
                                .lineLimit(1)
                                .minimumScaleFactor(0.6)
                                .accessibilityAddTraits(.isHeader)
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text(T("paywall.b.befund")).font(.body.weight(.semibold)).foregroundStyle(Farbe.tinte)
                            Text(T("paywall.b.serie")).font(.body.weight(.semibold)).foregroundStyle(Farbe.tinte)
                            Text(T("paywall.free")).font(Schrift.klein).foregroundStyle(Farbe.leise)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        auswahl
                        if allesRollt { fein }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 20)
                    .padding(.bottom, 28)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .fuss {
                VStack(spacing: 8) {
                    kaufKnopf
                    if !allesRollt { fein }
                }
            }
            // Das Foto reicht bis unter die Uhr. Rollt der Text bei großer Schrift, bleibt die Uhr frei.
            .ignoresSafeArea(edges: allesRollt ? [] : .top)
            .overlay(alignment: .top) {
                if allesRollt { Color.clear.frame(height: 1).background(Farbe.grund, ignoresSafeAreaEdges: .top) }
            }
            kreuz
        }
        .laborGrund()
        .task { await kaeufe.loadProducts() }
        .task {
            guard bilder.isEmpty else { return }
            if let eigenes {
                bilder = await FuenfFelder.belichtungen(eigenes, kraeftig: true)
            } else {
                bilder = await FuenfFelder.belichtungen("brandung", kraeftig: true)
            }
        }
        .onChange(of: kaeufe.hasAccess) { _, voll in if voll { schliessen() } }
        .alert(meldung ?? "", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
            Button(T("allgemein.ok"), role: .cancel) {}
        }
    }

    private var kreuz: some View {
        Button(action: schliessen) {
            Image(systemName: "xmark")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 34, height: 34)
                .background(Color.black.opacity(0.55), in: Circle())
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.leading, 12)
        .accessibilityLabel(T("allgemein.schliessen"))
    }

    // MARK: Wahl

    @ViewBuilder
    private var auswahl: some View {
        if tarife.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                if kaeufe.isLoading {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 80)
                } else {
                    Text(T("voll.keinePreise")).font(Schrift.text).foregroundStyle(Farbe.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                    verweis(T("lade.erneut")) { Task { await kaeufe.reloadProducts() } }
                    if kaeufe.canUseDeveloperUnlock {
                        verweis(T("voll.testzugang")) { kaeufe.setDeveloperUnlock(true) }
                    }
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 4) {
                let grosse = tarife.filter { $0.art != .monat }
                let anordnung = schrift.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(alignment: .top, spacing: 10))
                anordnung { ForEach(grosse) { feld($0) } }
                    .fixedSize(horizontal: false, vertical: true)
                if let monat = tarife.first(where: { $0.art == .monat }) { monatsZeile(monat) }
            }
        }
    }

    private func feld(_ t: Tarif) -> some View {
        let an = gewaehlt?.art == t.art
        return Button { nimm(t) } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(t.name).font(Schrift.klein).foregroundStyle(an ? Farbe.cyan : Farbe.leise)
                Text(t.preis)
                    .font(.system(.title2, design: .rounded, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Farbe.tinte)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(zusatz(t)).font(.footnote).foregroundStyle(Farbe.leise)
                if let prozent = t.ersparnis {
                    Text(T("voll.ersparnis", prozent)).font(.footnote.weight(.semibold)).foregroundStyle(Farbe.cyan)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(an ? Farbe.ton : Farbe.flaeche, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(an ? Farbe.cyan : Color.clear, lineWidth: 2)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(an ? [.isButton, .isSelected] : .isButton)
    }

    private func zusatz(_ t: Tarif) -> String {
        if t.art == .immer { return T("voll.immer.zusatz") }
        return t.jeMonat.map { T("voll.jeMonat", $0) } ?? ""
    }

    private func monatsZeile(_ t: Tarif) -> some View {
        let an = gewaehlt?.art == t.art
        return Button { nimm(t) } label: {
            HStack(spacing: 8) {
                Text(T("voll.monat.oder", t.zeile))
                    .font(.callout.weight(an ? .semibold : .regular))
                    .foregroundStyle(an ? Farbe.cyan : Farbe.tinte)
                    .fixedSize(horizontal: false, vertical: true)
                if an { Image(systemName: "checkmark").font(.callout.weight(.semibold)).foregroundStyle(Farbe.cyan) }
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(an ? [.isButton, .isSelected] : .isButton)
    }

    private func nimm(_ t: Tarif) {
        if wahl != t.art { Haptics.tick() }
        wahl = t.art
    }

    // MARK: Kauf

    private var knopfText: String {
        guard let gewaehlt else { return T("voll.knopf") }
        return gewaehlt.testTage > 0 ? T("voll.knopf.test", gewaehlt.testTage) : T("voll.knopf")
    }

    @ViewBuilder
    private var kaufKnopf: some View {
        if kauft {
            ProgressView().frame(maxWidth: .infinity, minHeight: 54)
        } else {
            HauptKnopf(titel: knopfText, aktiv: gewaehlt != nil) { Task { await kaufen() } }
        }
    }

    private var fein: some View {
        VStack(spacing: 0) {
            if let gewaehlt {
                Text(gewaehlt.kleingedrucktes())
                    .font(.caption)
                    .foregroundStyle(Farbe.leise)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                if Tarif.zeigtBeispiele { Text(T("voll.beispiel")).font(.caption2).foregroundStyle(Farbe.leise) }
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 20) { verweise }
                VStack(spacing: 0) { verweise }
            }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var verweise: some View {
        verweis(T("kern.wiederherstellen")) { Task { await wiederherstellen() } }
        verweis(T("kern.bedingungen")) { openURL(core.config.legal.terms) }
        verweis(T("kern.datenschutz")) { openURL(core.config.legal.privacy) }
    }

    private func verweis(_ titel: String, aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) {
            Text(titel)
                .font(.caption.weight(.medium))
                .foregroundStyle(Farbe.leise)
                .lineLimit(1)
                .fixedSize()
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func kaufen() async {
        guard let tarif = gewaehlt, let produkt = tarif.produkt else { return }
        kauft = true
        defer { kauft = false }
        do {
            switch try await kaeufe.purchase(produkt) {
            case .active:
                Haptics.success()
                schliessen()
            case .pending: meldung = T("kern.wartet")
            case .cancelled: break
            }
        } catch {
            meldung = T("voll.fehler")
        }
    }

    private func wiederherstellen() async {
        meldung = AppRecipe.wiederhergestellt(await kaeufe.restorePurchases())
    }
}
