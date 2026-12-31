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

    /// Kurz und fest am Kaufknopf: „danach 24,99 € pro Jahr, verlängert sich“; beim Einmalkauf nichts.
    var verlaengerung: String? {
        guard art != .immer else { return nil }
        let zeitraum: String = CoreText.current(art == .jahr ? "period.year" : "period.month")
        let betrag: String = String(format: CoreText.current(testTage > 0 ? "paywall.cta.then" : "paywall.cta.price"), preis, zeitraum)
        return T("paywall.renewsLine", betrag)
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
            liste.append(Tarif(art: .monat, preis: monat.textPrice, testTage: kaeufe.trialDays(for: monat), produkt: monat))
        }
        if let jahr = kaeufe.yearly {
            var tarif = Tarif(art: .jahr, preis: jahr.textPrice, testTage: kaeufe.trialDays(for: jahr), produkt: jahr)
            tarif.jeMonat = Money.store(jahr.price / 12, style: jahr.priceFormatStyle)
            liste.append(tarif)
        }
        if let immer = kaeufe.lifetime { liste.append(Tarif(art: .immer, preis: immer.textPrice, produkt: immer)) }
        return liste
    }

    static func beispiele(_ c: SubscriptionConfig) -> [Tarif] {
        func geld(_ betrag: Double) -> String { betrag.formatted(.currency(code: "EUR").locale(AppSprache.locale)) }
        return [Tarif(art: .monat, preis: geld(c.sampleMonthlyPrice)),
                Tarif(art: .jahr, preis: geld(c.sampleYearlyPrice), jeMonat: geld(c.sampleYearlyPrice / 12)),
                Tarif(art: .immer, preis: geld(AppRecipe.beispielFuerImmer))]
    }
}

/// Sagt unter den Beispielbildern, dass sie absichtlich abgedunkelt sind. `beispiele.hinweis` = ein Foto, `beispiele.mehrere` = Raster der Serien.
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

/// Bezahlseite: oben ein großes Foto, vorher und nachher am Streifengriff (das eigene, sonst ein Beispiel), darunter drei gleiche Zeilen mit Preis; das Jahr ist vorgewählt.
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
    @State private var kante: CGFloat = 0.5
    /// Braucht die Uhr einen Schatten, weil das Foto dahinter hell ist?
    @State private var schatten = false
    /// Kleines iPhone: weniger Foto, Hinweis zum Beispiel im Foto statt darunter.
    @State private var niedrig = false
    private static let beispiel = Bildwerk.fertigesPaar("markt")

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
                        // Bei sehr großer Schrift steht statt des großen Fotos ein kleines Paar unter dem Titel (`kleinesPaar`).
                        if !gross {
                            grossesPaar(oben: oben)
                                .frame(height: Self.fotoHoehe(ganz: ganz, breite: geo.size.width))
                                .background { UnterkanteMesser(unterkante: $unterkante) }
                        }
                        inhalt
                            .background { UnterkanteMesser(unterkante: $ende) }
                            .padding(.horizontal, 20)
                            .padding(.top, gross ? oben + 2 : FotoMass.niedrig(ganz) ? 12 : eigenes == nil ? 8 : 16)
                            .padding(.bottom, gross ? 24 : 12)
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
                .fuss(unten: allesRollt && !gross ? 8 : 0, ende: ende) {
                    VStack(spacing: 0) {
                        kaufKnopf
                        // Rollt das Kleingedruckte mit, bleiben Betrag und Verlängerung am Knopf.
                        if allesRollt { verlaengerungsZeile }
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
            .environment(\.niedrig, FotoMass.niedrig(ganz))
            .onChange(of: ganz, initial: true) { _, neu in niedrig = FotoMass.niedrig(neu) }
        }
        .grund()
        .accessibilityAction(.escape) { schliessen() }
        .task { await kaeufe.loadProducts() }
        .onChange(of: kaeufe.hasAccess) { _, voll in if voll { schliessen() } }
        .alert(meldung ?? "", isPresented: Binding(get: { meldung != nil }, set: { if !$0 { meldung = nil } })) {
            Button(T("allgemein.ok"), role: .cancel) {}
        }
    }

    private var paar: Bildwerk.Paar? { eigenes ?? Self.beispiel }

    /// Auf kleinen iPhones gibt das Foto nach: Alle drei Preise stehen über dem Knopf.
    nonisolated static func fotoHoehe(ganz: CGFloat, breite: CGFloat) -> CGFloat {
        FotoMass.niedrig(ganz) ? 140 : min(ganz * 0.36, breite * 0.75)
    }

    /// Ein Foto über die ganze Breite, Linie zum Ziehen in der Mitte. Ein Beispiel ist im Foto als Beispiel benannt.
    @ViewBuilder
    private func grossesPaar(oben: CGFloat) -> some View {
        if let paar {
            VergleichFoto(original: paar.vorher, vorschlag: paar.nachher, kante: $kante,
                          marken: (links: T("ergebnis.vorher"), rechts: T("ergebnis.nachher")), fuellt: true, nurGriff: true)
                .overlay(alignment: .top) { if schatten { UhrVerlauf(uhr: oben) } }
                .onAppear { schatten = FotoMass.oberRand([paar.vorher, paar.nachher]) != .dunkel }
                .overlay(alignment: .topLeading) {
                    if eigenes == nil {
                        FotoMarke(text: T(niedrig ? "beispiele.hinweis" : "archiv.beispiel"))
                            .padding(.leading, 12).padding(.trailing, 72).padding(.top, oben + 10).allowsHitTesting(false)
                    }
                }
        } else {
            Farbe.flaeche
        }
    }

    private var inhalt: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Direkt am Foto, nicht erst im Kleingedruckten.
            if !gross, !niedrig, eigenes == nil { BeispielZeile().padding(.bottom, 14) }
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
            }
            // Zuletzt und mit Abstand: So endet keine dieser Zeilen direkt an der Oberkante des Fußes.
            if allesRollt { verweise.padding(.top, gross ? 20 : 8) }
        }
    }

    /// Nur bei sehr großer Schrift: ein Foto vorher und nachher, flach, damit die Preise gleich darunter stehen.
    private var kleinesPaar: some View {
        HStack(spacing: 2) {
            haelfte(paar?.vorher, "ergebnis.vorher")
            haelfte(paar?.nachher, "ergebnis.nachher")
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
        } else if niedrig {
            satz.schrift(.befundKlein).lineLimit(1).minimumScaleFactor(0.7)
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

    @ViewBuilder
    private var verlaengerungsZeile: some View {
        if let zeile = gewaehlt?.verlaengerung {
            Text(zeile)
                .schrift(.fein)
                .foregroundStyle(Farbe.tinte)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .accessibilityIdentifier("paywall.renewal")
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
                if gross, eigenes == nil {
                    Text(T("beispiele.hinweis")).schrift(.fein).foregroundStyle(Farbe.leise)
                        .multilineTextAlignment(allesRollt ? .leading : .center)
                        .fixedSize(horizontal: false, vertical: true)
                }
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
    @Environment(\.niedrig) private var niedrig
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
            .frame(maxWidth: .infinity, minHeight: niedrig ? 56 : 62, alignment: .leading)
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
