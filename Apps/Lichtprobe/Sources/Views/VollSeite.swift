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

/// Eine kleine Serie: drei Fotos in ganzer Breite ihres Motivs, oben noch dunkel, darunter gerichtet.
/// Vorn steht das eigene gerichtete Foto, wenn es eines gibt; der Rest sind Beispiele.
struct SerieVorherNachher: View {
    var eigenes: Bildwerk.Paar?
    /// So viel höher ist die obere Reihe: Dort liegen Uhr und Schließen-Knopf, das Motiv bleibt darunter frei.
    private static let mehrOben: CGFloat = 28
    private static let fuge: CGFloat = 2
    /// Die senkrechten Linien beginnen erst unter der Uhr.
    private static let fugenAb: CGFloat = 58

    private var paare: [Bildwerk.Paar] {
        guard let eigenes else { return Bildwerk.fertigePaare }
        return [eigenes] + Bildwerk.fertigePaare.dropFirst()
    }

    var body: some View {
        GeometryReader { geo in
            let zahl = CGFloat(max(1, paare.count)), feld = geo.size.width / zahl
            let unten = (geo.size.height - Self.mehrOben) / 2, oben = unten + Self.mehrOben
            ZStack(alignment: .topLeading) {
                Farbe.flaeche
                ForEach(Array(paare.enumerated()), id: \.offset) { i, paar in
                    // Beide Reihen zeigen denselben Ausschnitt gleich groß; unten fehlt nur das oberste Stück.
                    stueck(paar.vorher, feld, ganz: oben, zeigt: oben).offset(x: CGFloat(i) * feld)
                    stueck(paar.nachher, feld, ganz: oben, zeigt: unten).offset(x: CGFloat(i) * feld, y: oben)
                }
                ForEach(1..<max(2, paare.count), id: \.self) { i in
                    Rectangle().fill(Farbe.grund)
                        .frame(width: Self.fuge, height: max(0, geo.size.height - Self.fugenAb))
                        .offset(x: CGFloat(i) * feld - Self.fuge / 2, y: Self.fugenAb)
                }
                Rectangle().fill(Farbe.grund).frame(height: Self.fuge).offset(y: oben - Self.fuge / 2)
                marke("streifen.original", feld, oben)
                marke("streifen.mitte", feld, geo.size.height)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
        }
        .accessibilityElement()
        .accessibilityLabel(T("vergleich.name"))
    }

    private func stueck(_ bild: UIImage, _ feld: CGFloat, ganz: CGFloat, zeigt: CGFloat) -> some View {
        let r = FotoMass.gefuellt(bild.size, in: CGSize(width: feld + 0.5, height: ganz))
        return Image(uiImage: bild).resizable()
            .frame(width: r.width, height: r.height)
            .offset(x: r.minX, y: r.minY - (ganz - zeigt))
            .frame(width: feld + 0.5, height: zeigt, alignment: .topLeading)
            .clipped()
    }

    private func marke(_ key: String, _ feld: CGFloat, _ unterkante: CGFloat) -> some View {
        FotoMarke(text: T(key))
            .frame(width: max(0, feld - 16), height: max(0, unterkante - 10), alignment: .bottomLeading)
            .offset(x: 10)
    }
}

/// Sagt unter den Beispielbildern, dass sie absichtlich abgedunkelt sind. `beispiele.hinweis` = ein Foto (Serie), sonst die drei der Bezahlseite.
struct BeispielZeile: View {
    var text = "beispiele.hinweis"

    var body: some View {
        Text(T(text))
            .schrift(.fein)
            .foregroundStyle(Farbe.leise)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Bezahlseite: oben drei Fotos einer Serie vorher und nachher, darunter drei gleiche Zeilen mit Preis; das Jahr ist vorgewählt.
/// Der Knopf nennt die Wahl, darunter stehen Betrag, Verlängerung und Kündigung. Ohne Antwort von Apple gibt es keinen Preis und keinen Kauf.
struct VollSeite: View {
    let eigenes: Bildwerk.Paar?
    let schliessen: () -> Void
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var schrift
    @State private var wahl: Tarif.Art = .jahr
    @State private var kauft = false
    @State private var meldung: String?
    @State private var unterkante: CGFloat = 1000
    @State private var ende: CGFloat = 0

    private var kaeufe: Purchases { core.purchases }
    private var tarife: [Tarif] { Tarif.alle(kaeufe) }
    private var gewaehlt: Tarif? { tarife.first { $0.art == wahl } ?? tarife.first }
    private var gross: Bool { schrift.isAccessibilitySize }
    /// Ab großer Schrift bleibt unten nur der Knopf fest (bei sehr großer auch „Wiederherstellen“), alles andere rollt mit.
    private var allesRollt: Bool { schrift >= .xxLarge }

    var body: some View {
        GeometryReader { geo in
            let oben = geo.safeAreaInsets.top, ganz = geo.size.height + oben + geo.safeAreaInsets.bottom
            // Hell nur, solange die Bilder hinter der Uhr liegen; sonst fester Grund und normale Uhr.
            let uhrImFoto = !gross && unterkante > oben + 8
            ZStack(alignment: .top) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        // Bei sehr großer Schrift steht statt der Serie ein kleines Paar unter dem Titel (`kleinesPaar`).
                        if !gross {
                            SerieVorherNachher(eigenes: eigenes)
                                .frame(height: ganz * 0.36)
                                .overlay(alignment: .top) { if eigenesHell { UhrVerlauf() } }
                                .background { UnterkanteMesser(unterkante: $unterkante) }
                        }
                        inhalt
                            .background { UnterkanteMesser(unterkante: $ende) }
                            .padding(.horizontal, 20)
                            .padding(.top, gross ? oben + 2 : 8)
                            .padding(.bottom, gross ? 24 : 12)
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
                .fuss(unten: allesRollt && !gross ? 8 : 0, ende: ende) {
                    VStack(spacing: 0) {
                        kaufKnopf
                        // Fest unter dem Knopf: So ist es immer ganz zu lesen und wird nie von der Oberkante des Fußes angeschnitten.
                        if gross { verweisWiederherstellen }
                        if !allesRollt {
                            kleingedrucktes.padding(.top, 10)
                            verweise
                        }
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
            .uhr(uhrImFoto ? .hell : .eigen)
        }
        .grund()
        .accessibilityAction(.escape) { schliessen() }
        .task { await kaeufe.loadProducts() }
        .onChange(of: kaeufe.hasAccess) { _, voll in if voll { schliessen() } }
        .alert(meldung ?? "", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
            Button(T("allgemein.ok"), role: .cancel) {}
        }
    }

    /// Die Beispiele sind oben dunkel; nur ein eigenes, helles Foto vorn braucht einen Schatten hinter der Uhr.
    private var eigenesHell: Bool { eigenes.map { FotoMass.oberRand([$0.vorher]) != .dunkel } ?? false }

    private var inhalt: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !gross { BeispielZeile(text: eigenes == nil ? "beispiele.mehrere" : "beispiele.mitEigenem").padding(.bottom, 14) }
            titel
                .foregroundStyle(Farbe.tinte)
                .accessibilityAddTraits(.isHeader)
                .padding(.trailing, gross ? 52 : 0)
            if !gross { Beitext(T("voll.text")).padding(.top, 6) }
            if gross {
                kleinesPaar.padding(.top, 8)
                Text(T("paywall.b.befund")).schrift(.neben).foregroundStyle(Farbe.leise)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
            auswahl.padding(.top, gross ? 4 : 12)
            if allesRollt { kleingedrucktes.padding(.top, gross ? 8 : 12) }
            if gross {
                Beitext(T("voll.text")).padding(.top, 16)
                if eigenes == nil { BeispielZeile().padding(.top, 12) }
            }
            // Zuletzt und mit Abstand: So endet keine dieser Zeilen direkt an der Oberkante des Fußes.
            if allesRollt { verweise.padding(.top, gross ? 20 : 8) }
        }
    }

    /// Nur bei sehr großer Schrift: ein Foto vorher und nachher, flach, damit die Preise gleich darunter stehen.
    private var kleinesPaar: some View {
        let paar = eigenes ?? Bildwerk.fertigesPaar("markt")
        return HStack(spacing: 2) {
            haelfte(paar?.vorher, "streifen.original")
            haelfte(paar?.nachher, "streifen.mitte")
        }
        .frame(height: 92)
        .overlay(alignment: .topLeading) { if eigenes == nil { FotoMarke(text: T("archiv.beispiel"), schmal: true).padding(8) } }
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement()
        .accessibilityLabel(T("vergleich.name"))
    }

    private func haelfte(_ bild: UIImage?, _ wort: String) -> some View {
        Farbe.flaeche
            .overlay { if let bild { Image(uiImage: bild).resizable().scaledToFill() } }
            .clipped()
            .overlay(alignment: .bottomLeading) { FotoMarke(text: T(wort), schmal: true).padding(8) }
    }

    /// Bei sehr großer Schrift einzeilig, wenn der Satz so neben den Schließen-Knopf passt: Der Platz gehört den Preisen.
    @ViewBuilder
    private var titel: some View {
        let satz = Text(T("voll.titel"))
        let normal = satz.schrift(.befund).fixedSize(horizontal: false, vertical: true)
        if gross {
            ViewThatFits(in: .horizontal) {
                satz.font(.system(size: 34, weight: .semibold)).lineLimit(1)
                normal
            }
        } else {
            normal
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

    private var kleingedrucktes: some View {
        VStack(alignment: allesRollt ? .leading : .center, spacing: 0) {
            if let gewaehlt {
                Text(gewaehlt.kleingedrucktes())
                    .schrift(.fein)
                    .foregroundStyle(Farbe.leise)
                    .multilineTextAlignment(allesRollt ? .leading : .center)
                    .fixedSize(horizontal: false, vertical: true)
                if Tarif.zeigtBeispiele { Text(T("voll.beispiel")).font(.system(size: 11)).foregroundStyle(Farbe.leise).padding(.top, 2) }
            }
        }
        .frame(maxWidth: .infinity, alignment: allesRollt ? .leading : .center)
    }

    private var verweise: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                if !gross {
                    verweisWiederherstellen
                    Spacer(minLength: 14)
                }
                verweis("kern.bedingungen") { openURL(core.config.legal.terms) }
                Spacer(minLength: 14)
                verweis("kern.datenschutz") { openURL(core.config.legal.privacy) }
            }
            VStack(alignment: allesRollt ? .leading : .center, spacing: 0) {
                if !gross { verweisWiederherstellen }
                verweis("kern.bedingungen") { openURL(core.config.legal.terms) }
                verweis("kern.datenschutz") { openURL(core.config.legal.privacy) }
            }
        }
        .padding(.horizontal, allesRollt ? 0 : 8)
        .frame(maxWidth: .infinity, alignment: allesRollt ? .leading : .center)
    }

    private var verweisWiederherstellen: some View {
        verweis("kern.wiederherstellen") { Task { await wiederherstellen() } }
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
/// Bei sehr großer Schrift steht der Preis in allen drei Zeilen unter dem Namen, damit die Spalte ruhig bleibt.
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
                    name
                    if gross { preis }
                    Text(tarif.zusatz).schrift(.neben).foregroundStyle(Farbe.leise).fixedSize(horizontal: false, vertical: true)
                }
                .multilineTextAlignment(.leading)
                if !gross {
                    Spacer(minLength: 8)
                    preis
                }
            }
            .padding(.vertical, gross ? 6 : 8)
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
