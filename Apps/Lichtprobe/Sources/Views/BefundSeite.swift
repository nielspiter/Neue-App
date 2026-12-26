import SwiftUI
import SwiftData
import PhotoCore

/// Das geprüfte Foto: erst der Befund mit Original gegen Vorschlag, nach dem Richten das Ergebnis. Eigene Seite ohne Menüleiste.
struct BefundSeite: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @Environment(\.dynamicTypeSize) private var schrift
    @Bindable var pruefung: Pruefung
    let onWaehlen: () -> Void

    @State private var kante: CGFloat = 0.5
    /// Linien, Griff und Marken sind ausgeblendet (nach dem Richten).
    @State private var still = false
    @State private var zeigeOriginal = false
    @State private var streifen: BefundArt?
    @State private var teilen: TeilenZiel?
    @State private var bereitetVor = false
    @State private var rechnet = false
    @State private var meldung: String?
    @State private var oberRand = FotoMass.OberRand.dunkel
    /// Fünf Fassungen, wenn es nur eine Sache zu richten gibt; 2 = Vorschlag.
    @State private var stufen: [UIImage] = []
    @State private var stufe = 2

    private var arten: [BefundArt] { pruefung.befunde.map(\.art) }
    private var fertig: Bool { pruefung.gerichtet != nil }
    /// Richtet der Hauptknopf etwas? (Farbe zählt nicht, sie ist Geschmack.)
    private var richtbar: Bool { !BefundText.richtbar(pruefung.befunde).isEmpty }

    var body: some View {
        Group {
            if let art = streifen, let vorschau = pruefung.vorschau {
                StreifenSeite(vorschau: vorschau, befunde: pruefung.befunde, punkte: punkte, mitGesicht: pruefung.messung?.gesicht != nil,
                              korrektur: pruefung.korrektur, art: art, abbrechen: { streifen = nil }) { k in
                    streifen = nil
                    stufe = 2
                    richten(k)
                }
            } else {
                seite
            }
        }
        .sheet(item: $teilen) { TeilenBlatt(datei: $0.datei).presentationDetents([.medium, .large]) }
        .onAppear {
            if fertig { still = true; kante = 0 } else { kante = startKante }
        }
        // Foto und Vorschlag kommen oft erst nach der Seite: Die Farbe der Uhr richtet sich nach dem, was dann dort liegt.
        .onChange(of: [pruefung.vorschauBild, pruefung.gerichtet ?? pruefung.vorschlagBild], initial: true) { _, bilder in
            oberRand = FotoMass.oberRand(bilder)
        }
        .task {
            await stufenRechnen()
            bildschirmfotoSchalter()
        }
    }

    // MARK: Stufen unter dem Befund

    /// Die einzige Sache, die der Hauptknopf richtet: Ihre fünf Stufen stehen gleich unter dem Befund.
    private var einzige: Befund? {
        let liste = BefundText.richtbar(pruefung.befunde)
        return liste.count == 1 ? liste[0] : nil
    }

    private func vorschlag(_ art: BefundArt) -> Double { StreifenSeite.vorschlag(art, pruefung.befunde) }

    private func stufenRechnen() async {
        guard let art = einzige?.art, let bild = pruefung.vorschau, stufen.isEmpty else { return }
        let fassungen = Korrektur.probestreifen(art, vorschlag: vorschlag(art))
        let gerechnet = await Task.detached(priority: .userInitiated) { Bildwerk.fassungen(fassungen, von: bild, kante: 1200) }.value
        guard !Task.isCancelled, gerechnet.count == 5 else { return }
        stufen = gerechnet
    }

    /// Rechts von der Linie: die gewählte Stufe, sonst der Vorschlag.
    private var rechtesBild: UIImage? {
        if let fertiges = pruefung.gerichtet { return fertiges }
        return stufe != 2 && stufen.count == 5 ? stufen[stufe] : pruefung.vorschlagBild
    }

    private var rechteMarke: String {
        guard let art = einzige?.art, stufe != 2 else { return T("streifen.mitte") }
        return BefundText.streifen(stufe, art: art, vorschlag: vorschlag(art))
    }

    private var seite: some View {
        FotoSeite(bild: pruefung.vorschauBild?.size ?? CGSize(width: 3, height: 4), oberRand: oberRand,
                  zurueck: zurueck, markeOben: markeOben, horizont: gezeigterHorizont) { platz in
            foto(unterUhr: platz.randlos)
        } inhalt: {
            VStack(alignment: .leading, spacing: 0) {
                if schrift.isAccessibilitySize && vergleicht {
                    WortPaar(links: T("streifen.original"), rechts: rechteMarke).padding(.top, -8).padding(.bottom, 10)
                }
                if schrift.isAccessibilitySize, let markeOben { Beitext(markeOben).padding(.bottom, 8) }
                if fertig { ergebnis } else { befund }
            }
        } fuss: {
            if fertig { ergebnisFuss } else { befundFuss }
        }
    }

    // MARK: Foto

    /// Gibt es überhaupt einen Vorschlag zu vergleichen?
    private var vergleicht: Bool { !fertig && pruefung.vorschlagBild != nil }

    /// Nur, wenn er ein Befund ist.
    private var gezeigterHorizont: Horizont? { arten.contains(.horizont) ? pruefung.messung?.horizont : nil }

    @ViewBuilder
    private func foto(unterUhr: Bool) -> some View {
        if let original = pruefung.vorschauBild {
            VergleichFoto(original: original, vorschlag: rechtesBild ?? original, kante: $kante,
                          horizont: gezeigterHorizont,
                          gesicht: arten.contains(.gesichtImSchatten) ? pruefung.messung?.gesicht?.rahmen : nil,
                          ruhig: still || pruefung.vorschlagBild == nil, unterUhr: unterUhr,
                          marken: (links: T("streifen.original"), rechts: rechteMarke),
                          beschreibung: T(fertig ? "ergebnis.bild" : "streifen.original"))
                .overlay {
                    // Erst nach dem Richten: Vorher gehört jeder Finger der Linie.
                    if fertig {
                        Color.clear
                            .contentShape(Rectangle())
                            .onLongPressGesture(minimumDuration: 0.05, maximumDistance: 40, perform: {}, onPressingChanged: halten)
                            .accessibilityHidden(true)
                    }
                }
        }
    }

    private var startKante: CGFloat { FotoMass.startKante(gesicht: pruefung.messung?.gesicht?.rahmen) }

    private var markeOben: String? {
        guard fertig, pruefung.korrektur != Korrektur() else { return nil }
        return T(zeigeOriginal ? "streifen.original" : "ergebnis.halten")
    }

    /// Solange der Finger liegt, steht das Original da.
    private func halten(_ an: Bool) {
        guard fertig, still else { return }
        zeigeOriginal = an
        kante = an ? 1 : 0
    }

    private func zurueck() {
        if fertig && !pruefung.gesichert {
            meldung = nil
            pruefung.zumBefund()
            withAnimation(ruhig ? nil : .easeInOut(duration: 0.3)) {
                still = false
                kante = startKante
            }
        } else {
            pruefung.schliessen()
        }
    }

    // MARK: Befund

    /// Nur Farbe oder nur Unschärfe: Titel, Text und Knopf sagen schon alles, eine Zeile würde es wiederholen.
    private var zeilen: [Befund] {
        // Was schon als Stufen dasteht, braucht keine Zeile.
        let alle = pruefung.befunde.filter { $0.art != einzige?.art }
        if einzige == nil, alle.count == 1, alle[0].art.istFarbe || !alle[0].reparierbar { return [] }
        return alle
    }

    @ViewBuilder
    private var befund: some View {
        Satz(befundSatz)
        if let einzige {
            StufenReihe(art: einzige.art, vorschlag: vorschlag(einzige.art), bilder: stufen, gesicht: pruefung.messung?.gesicht?.rahmen, gewaehlt: $stufe)
                .padding(.top, 14)
            if let grenze = BefundText.grenze(einzige) { Beitext(grenze).padding(.top, 8) }
        }
        if let m = pruefung.messung, arten.isEmpty { PruefListe(messung: m, knapp: hochformat && !schrift.isAccessibilitySize).padding(.top, 8) }
        if let text = beitext { Beitext(text).padding(.top, einzige == nil ? 6 : 10) }
        VStack(spacing: 0) {
            ForEach(Array(zeilen.enumerated()), id: \.element.id) { i, b in
                if i > 0 { Haarlinie() }
                BefundZeile(befund: b, allein: zeilen.count == 1) { streifen = b.art }
            }
        }
        .padding(.top, 6)
    }

    /// Hohe Fotos füllen die Seite, darunter passen die Prüfpunkte nur in Kurzform.
    private var hochformat: Bool { pruefung.vorschauBild.map { $0.size.height >= $0.size.width } ?? true }

    /// „Alles gut“ nur, wenn sich wirklich alles beurteilen ließ; sonst steht darunter ein Punkt, der offen blieb.
    private var befundSatz: String {
        guard arten.isEmpty, let m = pruefung.messung else { return BefundText.satz(arten) }
        return BefundText.satzOhneBefund(m)
    }

    /// Nur, wenn darunter Platz ist: Bei mehreren Punkten sprechen die Zeilen für sich.
    private var beitext: String? {
        if arten == [.unscharf] { return T("serie.grund.unscharf") }
        if arten == [.horizont] { return T("befund.rand") }
        return arten.count == 1 && arten[0].istFarbe ? T("befund.geschmack") : nil
    }

    @ViewBuilder
    private var befundFuss: some View {
        if richtbar {
            HauptKnopf(titel: BefundText.knopf(pruefung.befunde), aktiv: !rechnet && (einzige == nil || stufe != 0)) { allesRichten() }
        } else if let farbe = pruefung.befunde.first(where: \.reparierbar) {
            // Nur ein Farbton: Geschmackssache, also nicht „richten“, sondern ansehen.
            HauptKnopf(titel: T("befund.farbeAnsehen")) { streifen = farbe.art }
        } else {
            VStack(spacing: 6) {
                NebenKnopf(titel: T("befund.anderes"), farbe: Farbe.akzent, aktion: onWaehlen)
                if pruefung.befunde.isEmpty { Verweis(titel: T("befund.selbst")) { streifen = .dunkel } }
            }
        }
    }

    /// Der Hauptknopf nimmt den Vorschlag oder die angetippte Stufe. Farbe bleibt, wie sie ist, nie ungefragt.
    private func allesRichten() {
        guard let art = einzige?.art else { return richten(Korrektur.vorschlag(fuer: pruefung.befunde, mitFarbe: false)) }
        richten(Korrektur().mit(art, Korrektur.stufenWerte(art, vorschlag: vorschlag(art))[stufe]))
    }

    /// Richtet das Foto und legt einen Archiv-Eintrag an. Die Linie läuft dabei nach links hinaus.
    private func richten(_ k: Korrektur) {
        guard !rechnet else { return }
        pruefung.korrektur = k
        pruefung.gesichert = false
        rechnet = true
        meldung = nil
        Task { @MainActor in
            let zeit = pruefung.zeit
            await pruefung.richten()
            rechnet = false
            guard pruefung.zeit == zeit else { return }
            withAnimation(ruhig ? nil : .easeInOut(duration: 0.5)) {
                kante = 0
                still = true
            }
            await archivieren(zeit)
            Bildwerk.fotoBereit()
        }
    }

    /// Eine nachgestellte Fassung ersetzt den Eintrag desselben Fotos. Unverändertes kommt nicht ins Archiv.
    private func archivieren(_ zeit: Date?) async {
        guard !pruefung.istBeispiel else { return }
        let neu = pruefung.korrektur == Korrektur() ? nil : await pruefung.abzug()
        guard pruefung.zeit == zeit else { return }
        if let alt = pruefung.eintrag, alt.modelContext != nil { context.delete(alt) }
        if let neu { context.insert(neu) }
        pruefung.eintrag = neu
    }

    // MARK: Ergebnis

    @ViewBuilder
    private var ergebnis: some View {
        Satz(pruefung.gesichert ? T("ergebnis.gesichert") : BefundText.ergebnisSatz(pruefung.befunde, korrektur: pruefung.korrektur))
        Beitext(meldung ?? hinweis).padding(.top, 8)
    }

    /// Vor dem Sichern: Es wird eine Kopie, und was diese Kopie nicht mehr kann.
    private var hinweis: String {
        ([T("ergebnis.original")] + pruefung.verluste.map { T("verlust.\($0.rawValue)") }).joined(separator: " ")
    }

    private var ergebnisFuss: some View {
        VStack(spacing: 6) {
            HStack(spacing: 12) {
                if pruefung.gesichert {
                    HauptKnopf(titel: T("ergebnis.naechstes")) { onWaehlen() }
                } else {
                    HauptKnopf(titel: T("ergebnis.sichern"), aktiv: !rechnet) { sichern() }
                }
                teilenKnopf
            }
            Verweis(titel: T(arten.contains(.horizont) && arten.contains(pruefung.lichtArt) ? "ergebnis.aendern.beides" : "ergebnis.aendern")) {
                streifen = punkte.first ?? .dunkel
            }
        }
    }

    /// Umschalter der Streifen: die gefundenen Punkte. Nach dem Richten lässt sich die Helligkeit auch ohne Befund ändern.
    private var punkte: [BefundArt] {
        var liste = pruefung.befunde.filter(\.reparierbar).map(\.art)
        // Licht zuerst, Farbe zuletzt.
        liste.sort { Self.reihe($0) < Self.reihe($1) }
        if fertig || liste.isEmpty, !liste.contains(pruefung.lichtArt) { liste.insert(.dunkel, at: 0) }
        return liste
    }

    private static func reihe(_ art: BefundArt) -> Int {
        switch art {
        case .dunkel, .hell: return 0
        case .gesichtImSchatten: return 1
        case .horizont: return 2
        case .zuBlau, .zuWarm: return 3
        case .unscharf: return 4
        }
    }

    /// Die Datei zum Teilen entsteht erst beim Tippen (volle Größe, ohne Aufnahmeort) und wird danach gelöscht.
    private var teilenKnopf: some View {
        Button {
            bereitetVor = true
            Task { @MainActor in
                if let url = await pruefung.teilDatei() { teilen = TeilenZiel(datei: url) } else { meldung = T("ergebnis.fehler") }
                bereitetVor = false
            }
        } label: {
            Group {
                if bereitetVor {
                    ProgressView()
                } else {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 21, weight: .regular))
                        .foregroundStyle(Farbe.akzent)
                        .offset(y: -1)
                }
            }
            .frame(width: 54, height: 54)
            .overlay(Circle().strokeBorder(Farbe.feld, lineWidth: 1.5))
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(bereitetVor || rechnet)
        .accessibilityLabel(T("ergebnis.teilen"))
        .accessibilityHint(T("ergebnis.teilen.ohneOrt"))
    }

    private func sichern() {
        rechnet = true
        meldung = nil
        Task { @MainActor in
            defer { rechnet = false }
            let zeit = pruefung.zeit
            guard let datei = await pruefung.datei() else { meldung = T("ergebnis.fehler"); return }
            let ausgang = await Bildwerk.inFotosSichern(datei)
            guard pruefung.zeit == zeit else { return }
            switch ausgang {
            case .gesichert:
                pruefung.gesichert = true
                Haptics.success()
                core.notePositiveMoment()
            case .keinRecht: meldung = T("ergebnis.keinRecht")
            case .fehler: meldung = T("ergebnis.fehler")
            }
        }
    }

    /// Nur für Bildschirmfotos (`-seedDemo YES`): `-openStreifen YES`, `-openStreifenArt horizont` oder `-shotRichten YES`.
    private func bildschirmfotoSchalter() {
        let d = UserDefaults.standard
        guard d.bool(forKey: "seedDemo"), !fertig else { return }
        if d.bool(forKey: "openStreifen") {
            streifen = punkte.first
        } else if let art = d.string(forKey: "openStreifenArt").flatMap(BefundArt.init(rawValue:)) {
            streifen = art
        } else if d.bool(forKey: "shotRichten") {
            allesRichten()
        } else {
            Bildwerk.fotoBereit()
        }
    }
}

extension Pruefung {
    /// Der Licht-Befund (auch „Person im Schatten“), sonst die Helligkeit.
    var lichtArt: BefundArt { befunde.first { [.dunkel, .hell, .gesichtImSchatten].contains($0.art) }?.art ?? .dunkel }
}

/// Eine Zeile: was Gradino tut und um wie viel. Tipp öffnet die Streifen dieser Sache.
struct BefundZeile: View {
    let befund: Befund
    /// Einzige Zeile: Der Knopf sagt schon, was passiert („Gerade drehen“), also nennt die Zeile die Sache („Horizont“).
    var allein = false
    let aktion: () -> Void
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        if befund.reparierbar {
            Button(action: aktion) { zeile.contentShape(Rectangle()) }
                .buttonStyle(.plain)
                .accessibilityHint(T("befund.hinweis"))
        } else {
            zeile.accessibilityElement(children: .combine)
        }
    }

    private var gross: Bool { schrift.isAccessibilitySize }

    private var zeile: some View {
        HStack(spacing: 14) {
            // Bei sehr großer Schrift gehört die Breite dem Text: So stehen Wort und Wert in einer Zeile, bündig untereinander.
            if !gross { zeichen.frame(width: 28) }
            VStack(alignment: .leading, spacing: 1) {
                if gross {
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            name
                            Spacer(minLength: 0)
                            wert
                        }
                        VStack(alignment: .leading, spacing: 1) {
                            name
                            wert
                        }
                    }
                } else {
                    name
                }
                if let grenze = BefundText.grenze(befund) {
                    Text(grenze).schrift(.neben).foregroundStyle(Farbe.leise).fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: gross ? .infinity : nil, alignment: .leading) // auch umgebrochen bündig, Pfeile untereinander
            if !gross {
                Spacer(minLength: 8)
                wert
            }
            if befund.reparierbar { Pfeil() }
        }
        .padding(.vertical, gross ? 10 : 6)
        .frame(minHeight: 52)
    }

    private var name: some View {
        Text(allein ? T("punkt.\(befund.art.rawValue)") : BefundText.handlung(befund.art))
            .schrift(.text)
            .foregroundStyle(Farbe.tinte)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var wert: some View {
        let text = BefundText.wert(befund)
        if !text.isEmpty {
            Text(text).schrift(befund.art.istFarbe ? .text : .wert).monospacedDigit()
                .foregroundStyle(befund.art.istFarbe ? Farbe.akzent : Farbe.tinte)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }

    @ViewBuilder
    private var zeichen: some View {
        switch befund.art {
        case .dunkel, .hell, .gesichtImSchatten: FuenfBalken(hoehe: 20)
        case .horizont: HorizontZeichen()
        case .zuBlau, .zuWarm: Image(systemName: "thermometer.medium").font(.system(size: 19)).foregroundStyle(Farbe.akzent)
        case .unscharf: Image(systemName: "camera").font(.system(size: 18)).foregroundStyle(Farbe.akzent)
        }
    }
}

/// Unter „Alles gut“: was geprüft wurde, je Punkt eine Zeile, knapp zwei Punkte je Zeile. Was nicht zu beurteilen war, steht offen da.
struct PruefListe: View {
    let messung: Messung
    var knapp = false

    private typealias Punkt = BefundRegeln.Pruefpunkt
    private var offen: [Punkt] { BefundRegeln.nichtBeurteilt(messung) }

    var body: some View {
        Group {
            if knapp { kurz } else { liste }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(BefundText.unauffaellig(messung))
    }

    private var liste: some View {
        VStack(spacing: 0) {
            ForEach(Array(Punkt.allCases.enumerated()), id: \.element) { i, punkt in
                if i > 0 { Haarlinie() }
                zeile(punkt, gut: !offen.contains(punkt))
            }
        }
    }

    private var kurz: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 12) { feld(.horizont); feld(.licht) }
            HStack(spacing: 12) { feld(.farbe); feld(.schaerfe) }
            if let satz = BefundText.offenSatz(messung) {
                Text(satz).schrift(.neben).foregroundStyle(Farbe.leise).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func feld(_ punkt: Punkt) -> some View {
        let gut = !offen.contains(punkt)
        return HStack(spacing: 8) {
            Image(systemName: gut ? "checkmark" : "minus").schrift(.feinStark).foregroundStyle(gut ? Farbe.akzent : Farbe.leise)
                .frame(width: 18)
            Text(name(punkt)).schrift(.text).foregroundStyle(gut ? Farbe.tinte : Farbe.leise).lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func name(_ punkt: Punkt) -> String {
        let wort = T("messung.\(punkt.rawValue)")
        return wort.prefix(1).uppercased() + wort.dropFirst()
    }

    private func zeile(_ punkt: BefundRegeln.Pruefpunkt, gut: Bool) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                Text(name(punkt)).foregroundStyle(Farbe.tinte)
                Spacer(minLength: 12)
                wert(gut)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(name(punkt)).foregroundStyle(Farbe.tinte)
                wert(gut)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .schrift(.text)
        .padding(.vertical, 6)
        .frame(minHeight: 46)
    }

    private func wert(_ gut: Bool) -> some View {
        HStack(spacing: 8) {
            Text(T(gut ? "messung.gut" : "messung.offen")).foregroundStyle(Farbe.leise)
            Image(systemName: gut ? "checkmark" : "minus").schrift(.feinStark).foregroundStyle(gut ? Farbe.akzent : Farbe.leise)
        }
    }
}
