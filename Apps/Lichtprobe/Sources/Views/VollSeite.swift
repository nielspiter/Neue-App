import SwiftUI
import CoreImage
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
    var testTage = 0
    var produkt: Product?
    var id: Art { art }

    var name: String { T("voll.\(art.rawValue)") }
    /// „24,99 € pro Jahr“, „49,99 € einmalig“.
    var zeile: String { T("voll.\(art.rawValue).preis", preis) }

    /// Was unter dem Namen steht: umgerechneter Preis, Gratis-Tage oder die Bindung.
    var zusatz: String {
        if testTage > 0 { return TZahl("voll.test", testTage) }
        switch art {
        case .monat: return T("voll.monat.zusatz")
        case .jahr: return jeMonat.map { T("voll.jeMonat", $0) } ?? T("voll.monat.zusatz")
        case .immer: return T("voll.immer.zusatz")
        }
    }

    /// Der Hauptknopf nennt die Wahl.
    var knopf: String { testTage > 0 ? TZahl("voll.knopf.test", testTage) : T("voll.knopf.\(art.rawValue)") }

    /// Der eine Satz unter dem Knopf: Betrag, Verlängerung, Kündigung; mit Gratis-Tagen auch der Tag der ersten Abbuchung.
    func kleingedrucktes(heute: Date = CoreClock.now) -> String {
        if art == .immer { return T("voll.fein.immer", preis) }
        guard testTage > 0 else { return T("voll.fein.abo", zeile) }
        let tag = Calendar.current.date(byAdding: .day, value: testTage, to: heute) ?? heute
        return T("voll.fein.test", tag.local(date: .long, time: .omitted), zeile)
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
        if let monat = kaeufe.monthly {
            liste.append(Tarif(art: .monat, preis: monat.displayPrice, testTage: kaeufe.trialDays(for: monat), produkt: monat))
        }
        if let jahr = kaeufe.yearly {
            var tarif = Tarif(art: .jahr, preis: jahr.displayPrice, testTage: kaeufe.trialDays(for: jahr), produkt: jahr)
            tarif.jeMonat = (jahr.price / 12).formatted(jahr.priceFormatStyle)
            liste.append(tarif)
        }
        if let immer = kaeufe.lifetime { liste.append(Tarif(art: .immer, preis: immer.displayPrice, produkt: immer)) }
        return liste
    }

    static func beispiele(_ c: SubscriptionConfig) -> [Tarif] {
        func geld(_ betrag: Double) -> String { betrag.formatted(.currency(code: "EUR").locale(AppSprache.locale)) }
        return [Tarif(art: .monat, preis: geld(c.sampleMonthlyPrice)),
                Tarif(art: .jahr, preis: geld(c.sampleYearlyPrice), jeMonat: geld(c.sampleYearlyPrice / 12)),
                Tarif(art: .immer, preis: geld(AppRecipe.beispielFuerImmer))]
    }
}

/// Sagt unter dem Beispielbild, dass es absichtlich abgedunkelt ist.
struct BeispielZeile: View {
    var body: some View {
        Text(T("beispiele.hinweis"))
            .schrift(.fein)
            .foregroundStyle(Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Bezahlseite: oben ein Foto in fünf Streifen vom Fehler zum Ergebnis (das eigene, sonst ein Beispiel), darunter drei gleiche Zeilen mit Preis; das Jahr ist vorgewählt.
/// Der Knopf nennt die Wahl, darunter stehen Betrag, Verlängerung und Kündigung. Ohne Antwort von Apple gibt es keinen Preis und keinen Kauf.
struct VollSeite: View {
    /// Das gerade gerichtete eigene Foto.
    struct Eigenes {
        let vorschau: CIImage
        let korrektur: Korrektur
    }

    let eigenes: Eigenes?
    let schliessen: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var schrift
    @State private var wahl: Tarif.Art = .jahr
    @State private var kauft = false
    @State private var meldung: String?
    @State private var unterkante: CGFloat = 1000
    @State private var eigeneStreifen: [UIImage] = []

    private var kaeufe: Purchases { core.purchases }
    private var tarife: [Tarif] { Tarif.alle(kaeufe) }
    private var gewaehlt: Tarif? { tarife.first { $0.art == wahl } ?? tarife.first }
    private var gross: Bool { schrift.isAccessibilitySize }
    /// Ab großer Schrift bleibt unten nur der Knopf fest, alles andere rollt mit.
    private var allesRollt: Bool { schrift >= .xxLarge }

    var body: some View {
        GeometryReader { geo in
            let oben = geo.safeAreaInsets.top, ganz = geo.size.height + oben + geo.safeAreaInsets.bottom
            // Hell nur, solange die Bilder hinter der Uhr liegen; sonst fester Grund und dunkle Uhr.
            let uhrImFoto = unterkante > oben + 8
            ZStack(alignment: .top) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        bild.frame(height: gross ? oben + 52 : ganz * 0.31)
                            .overlay(alignment: .top) { if FotoMass.obenHell([streifen.first, streifen.last]) { UhrVerlauf() } }
                            .background { UnterkanteMesser(unterkante: $unterkante) }
                        inhalt.padding(.horizontal, 20).padding(.top, gross ? 12 : 8).padding(.bottom, gross ? 24 : 12)
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
                .fuss(unten: allesRollt ? 8 : 0) {
                    VStack(spacing: 0) {
                        kaufKnopf
                        if !allesRollt { fein.padding(.top, 10) }
                    }
                }
                .ignoresSafeArea(edges: .top)
                Farbe.grund.frame(height: oben).offset(y: -oben).opacity(uhrImFoto ? 0 : 1).allowsHitTesting(false)
                HStack {
                    Spacer()
                    RundKnopf(symbol: "xmark", name: T("allgemein.schliessen"), aufFoto: uhrImFoto, aktion: schliessen)
                }
                .padding(.horizontal, 16)
                .padding(.top, 2)
            }
            .uhr(hell: uhrImFoto)
        }
        .grund()
        .accessibilityAction(.escape) { schliessen() }
        .task { await kaeufe.loadProducts() }
        .task {
            guard let eigenes, eigeneStreifen.isEmpty else { return }
            let bild = eigenes.vorschau, k = eigenes.korrektur
            eigeneStreifen = await Task.detached(priority: .userInitiated) { Bildwerk.streifen(k, von: bild) }.value
        }
        .onChange(of: kaeufe.hasAccess) { _, voll in if voll { schliessen() } }
        .alert(meldung ?? "", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
            Button(T("allgemein.ok"), role: .cancel) {}
        }
    }

    private var streifen: [UIImage] { eigenes == nil ? Bildwerk.vollStreifen : eigeneStreifen }

    /// Bei sehr großer Schrift nur ein schmales Band, damit alle Preise auf das erste Bild passen.
    private var bild: some View { FotoStreifen(bilder: streifen, ausschnitt: eigenes == nil ? 0.32 : 0.5) }

    private var inhalt: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !gross && eigenes == nil { BeispielZeile().padding(.bottom, 14) }
            Text(T("voll.titel"))
                .schrift(.befund)
                .foregroundStyle(Farbe.tinte)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if !gross { Beitext(T("voll.text")).padding(.top, 6) }
            auswahl.padding(.top, gross ? 4 : 12)
            if allesRollt { fein.padding(.top, 12) }
            if gross {
                Beitext(T("voll.text")).padding(.top, 16)
                if eigenes == nil { BeispielZeile().padding(.top, 12) }
            }
        }
    }

    // MARK: Wahl

    @ViewBuilder
    private var auswahl: some View {
        if tarife.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                if kaeufe.isLoading {
                    ProgressView().frame(maxWidth: .infinity, minHeight: 80)
                } else {
                    Text(T("voll.keinePreise")).schrift(.text).foregroundStyle(Farbe.tinte)
                        .fixedSize(horizontal: false, vertical: true)
                    Verweis(titel: T("lade.erneut")) { Task { await kaeufe.reloadProducts() } }
                    if kaeufe.canUseDeveloperUnlock {
                        Verweis(titel: T("voll.testzugang")) { kaeufe.setDeveloperUnlock(true) }
                    }
                }
            }
        } else {
            VStack(spacing: 0) {
                ForEach(Array(tarife.enumerated()), id: \.element.id) { i, t in
                    if i > 0 { Haarlinie() }
                    PreisZeile(tarif: t, an: gewaehlt?.art == t.art) { nimm(t) }
                }
            }
        }
    }

    private func nimm(_ t: Tarif) {
        if wahl != t.art { Haptics.tick() }
        wahl = t.art
    }

    // MARK: Kauf

    @ViewBuilder
    private var kaufKnopf: some View {
        if kauft {
            ProgressView().frame(maxWidth: .infinity, minHeight: 54)
        } else {
            HauptKnopf(titel: gross ? T("voll.knopf") : gewaehlt?.knopf ?? T("voll.knopf"), aktiv: gewaehlt != nil) { Task { await kaufen() } }
        }
    }

    private var fein: some View {
        VStack(alignment: allesRollt ? .leading : .center, spacing: 0) {
            if let gewaehlt {
                Text(gewaehlt.kleingedrucktes())
                    .schrift(.fein)
                    .foregroundStyle(Farbe.leise)
                    .multilineTextAlignment(allesRollt ? .leading : .center)
                    .fixedSize(horizontal: false, vertical: true)
                if Tarif.zeigtBeispiele { Text(T("voll.beispiel")).font(.system(size: 11)).foregroundStyle(Farbe.leise).padding(.top, 2) }
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 0) {
                    verweis("kern.wiederherstellen") { Task { await wiederherstellen() } }
                    Spacer(minLength: 14)
                    verweis("kern.bedingungen") { openURL(core.config.legal.terms) }
                    Spacer(minLength: 14)
                    verweis("kern.datenschutz") { openURL(core.config.legal.privacy) }
                }
                VStack(alignment: allesRollt ? .leading : .center, spacing: 0) {
                    verweis("kern.wiederherstellen") { Task { await wiederherstellen() } }
                    verweis("kern.bedingungen") { openURL(core.config.legal.terms) }
                    verweis("kern.datenschutz") { openURL(core.config.legal.privacy) }
                }
            }
            .padding(.horizontal, allesRollt ? 0 : 8)
        }
        .frame(maxWidth: .infinity, alignment: allesRollt ? .leading : .center)
    }

    private func verweis(_ key: String, aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) {
            Text(T(key))
                .schrift(.feinStark)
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

/// Eine Preiszeile: Wahlkreis, Name, Preis rechts, darunter der Zusatz (Bindung, Preis im Monat). Der Zusatz fehlt bei keiner Schriftgröße.
/// Passt der Preis bei sehr großer Schrift nicht neben den Namen, steht er darunter.
struct PreisZeile: View {
    let tarif: Tarif
    let an: Bool
    let aktion: () -> Void
    @Environment(\.dynamicTypeSize) private var schrift

    private var gross: Bool { schrift.isAccessibilitySize }

    var body: some View {
        Button(action: aktion) {
            HStack(spacing: gross ? 14 : 12) {
                kreis
                VStack(alignment: .leading, spacing: 0) {
                    if gross {
                        ViewThatFits(in: .horizontal) {
                            HStack(alignment: .firstTextBaseline, spacing: 12) {
                                name
                                Spacer(minLength: 0)
                                preis
                            }
                            VStack(alignment: .leading, spacing: 0) {
                                name
                                preis
                            }
                        }
                    } else {
                        name
                    }
                    Text(tarif.zusatz).schrift(.neben).foregroundStyle(Farbe.leise).fixedSize(horizontal: false, vertical: true)
                }
                .multilineTextAlignment(.leading)
                if !gross {
                    Spacer(minLength: 8)
                    preis
                }
            }
            .padding(.vertical, gross ? 10 : 8)
            .frame(maxWidth: .infinity, minHeight: 62, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(an ? [.isButton, .isSelected] : .isButton)
    }

    private var name: some View {
        Text(tarif.name).schrift(.textStark).foregroundStyle(Farbe.tinte).lineLimit(1).minimumScaleFactor(0.6)
    }

    private var preis: some View {
        Text(tarif.preis).schrift(.preis).monospacedDigit().foregroundStyle(Farbe.tinte).lineLimit(1).minimumScaleFactor(0.6)
    }

    private var kreis: some View {
        let mass: CGFloat = gross ? 38 : 24
        return ZStack {
            if an {
                Circle().fill(Farbe.akzent)
                Image(systemName: "checkmark").font(.system(size: mass * 0.5, weight: .bold)).foregroundStyle(Farbe.aufAkzent)
            } else {
                Circle().strokeBorder(Farbe.leise, lineWidth: 1.5)
            }
        }
        .frame(width: mass, height: mass)
        .accessibilityHidden(true)
    }
}
