import SwiftUI
import UIKit
import SwiftData
import PhotosUI
import UniformTypeIdentifiers
import VisionKit
import PhotoCore

/// Erfassen: Dokument fotografieren, aus Fotos oder als PDF wählen (auch mehrere auf einmal, die Bank wird nie vorher gewählt),
/// oder von Hand eingeben. Die erkannten Felder stehen als bearbeitbare Zeilen da; gespeichert wird erst nach Prüfung.
struct ErfassenView: View {
    /// Datei, die aus einer anderen App an Belego geteilt wurde: wird sofort gelesen.
    var geteilt: GeteilteDatei? = nil
    let onClose: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query private var positionen: [Position]
    @State private var entwurf: Entwurf?
    @State private var liest = false
    @State private var hinweis: String?
    @State private var zeigeKamera = false
    @State private var zeigeDatei = false
    @State private var fotoAuswahl: [PhotosPickerItem] = []
    @State private var zeigePaywall = false
    /// Weitere erkannte Dokumente, die nach dem aktuellen geprüft werden.
    @State private var warteschlange: [Entwurf] = []
    @State private var nummer = 1
    @State private var gesamt = 1
    @State private var bestaetigung: String?
    /// Beleg, der schon einmal erfasst wurde: erst nachfragen.
    @State private var dublette: (entwurf: Entwurf, weiter: Bool)?
    /// ISIN eines neuen Fonds ohne laufende Kosten: gleich danach fragen.
    @State private var terFuer: String?
    @State private var terText = ""
    @State private var terWeiter = false
    @State private var letzterEntwurf: Entwurf?

    var body: some View {
        NavigationStack {
            Group {
                if let entwurf = Binding($entwurf) {
                    EntwurfFormular(entwurf: entwurf,
                                    fortschritt: gesamt > 1 ? T("capture.progress", String(nummer), String(gesamt)) : nil,
                                    nochOffen: warteschlange.count,
                                    bestaetigung: bestaetigung,
                                    onSpeichern: speichern,
                                    onVerwerfen: verwerfen)
                        .id(nummer)
                } else {
                    auswahl
                }
            }
            .grundFlaeche()
            .navigationTitle(entwurf == nil ? "" : T("capture.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close"), action: onClose)
                }
            }
        }
        .fullScreenCover(isPresented: $zeigeKamera) {
            DokumentKamera { bilder in
                zeigeKamera = false
                guard !bilder.isEmpty else { return }
                lies([{ await DokumentLeser.lies(aus: bilder) }])
            }
            .ignoresSafeArea()
        }
        .fileImporter(isPresented: $zeigeDatei, allowedContentTypes: [.pdf, .image], allowsMultipleSelection: true) { ergebnis in
            if case let .success(urls) = ergebnis, !urls.isEmpty { liesDateien(urls) }
        }
        .onChange(of: fotoAuswahl) { _, neu in
            guard !neu.isEmpty else { return }
            fotoAuswahl = []
            lies(neu.map { item in
                { () async -> DokumentLeser.GelesenesDokument in
                    guard let daten = try? await item.loadTransferable(type: Data.self), let bild = UIImage(data: daten) else { return .leer }
                    return await DokumentLeser.lies(aus: [bild])
                }
            })
        }
        .task {
            // Nur für Bildschirmfotos: `-shotOpen pruefen` zeigt die Prüfmaske mit dem Beispielbeleg.
            if Foto.an, UserDefaults.standard.string(forKey: "shotOpen") == "pruefen" {
                entwurf = Entwurf(erkannt: DokumentLeser.parse(text: Beispielbeleg.text), quelltext: Beispielbeleg.text)
            }
            if let geteilt, pruefeZugang() { lies([{ await geteilt.lies() }]) }
        }
        .alert(T("capture.duplicate.title"), isPresented: Binding(get: { dublette != nil }, set: { if !$0 { dublette = nil } }),
               presenting: dublette) { fall in
            Button(T("capture.duplicate.save")) { buche(fall.entwurf, weiter: fall.weiter) }
            Button(T("capture.duplicate.skip"), role: .cancel) { weiterNach(fall.entwurf, weiter: fall.weiter) }
        } message: { _ in
            Text(T("capture.duplicate.text"))
        }
        .alert(T("capture.ter.title"), isPresented: Binding(get: { terFuer != nil }, set: { if !$0 { terFuer = nil } }), presenting: terFuer) { isin in
            TextField("0,20", text: $terText).keyboardType(.decimalPad)
            Button(T("common.save")) {
                if let ter = DokumentLeser.zahl(terText), ter > 0 {
                    positionen.first { $0.isin.uppercased() == isin }?.laufendeKostenProzent = ter
                    try? context.save()
                }
                if let letzterEntwurf { weiterNach(letzterEntwurf, weiter: terWeiter) }
            }
            Button(T("capture.ter.later"), role: .cancel) {
                if let letzterEntwurf { weiterNach(letzterEntwurf, weiter: terWeiter) }
            }
        } message: { _ in
            Text(T("capture.ter.text"))
        }
        .fullScreenCover(isPresented: $zeigePaywall) {
            Bezahlseite { zeigePaywall = false }
                .environment(core)
        }
    }

    // MARK: Auswahl

    private var auswahl: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("capture.head")).font(stil.kopf).foregroundStyle(stil.tinte).nebenbei().accessibilityAddTraits(.isHeader)
                Text(T("capture.line")).font(stil.reihe).foregroundStyle(stil.gedaempft).padding(.top, 4)
                if let hinweis {
                    Text(hinweis)
                        .font(stil.text)
                        .foregroundStyle(stil.minus)
                        .padding(.top, 12)
                }
                Group {
                    if liest { leseAnzeige } else { SucherBild() }
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 20)
                hauptweg {
                    HStack(spacing: 10) {
                        if kamera { Image(systemName: "camera").font(.system(size: 19, weight: .medium)).accessibilityHidden(true) }
                        Text(kamera ? T("capture.camera") : T("capture.photos"))
                    }
                }
                .buttonStyle(HauptTaste())
                .padding(.top, 28)
                if !Zugang.plus(core) {
                    Text(dokumenteFrei ? T("capture.free.left", String(core.gate.freeScansLeft)) : T("capture.free.none"))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                        .nebenbei()
                        .frame(maxWidth: .infinity)
                        .padding(.top, 8)
                }
                VStack(spacing: 0) {
                    if kamera { fotoWahl { wegInhalt(T("capture.photos")) }.buttonStyle(.plain) }
                    wegZeile(T("capture.pdf")) { if pruefeZugang() { zeigeDatei = true } }
                    wegZeile(T("capture.manual")) {
                        hinweis = nil
                        bestaetigung = nil
                        warteschlange = []
                        nummer = 1
                        gesamt = 1
                        entwurf = Entwurf(quelle: .hand)
                    }
                    Linie()
                }
                .padding(.top, 20)
                Text(T("capture.tip3"))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
                    .nebenbei()
                    .padding(.top, 16)
            }
            .fixedSize(horizontal: false, vertical: true)
            .textGrenze()
            .disabled(liest)
            .padding(.horizontal, stil.rand)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
    }

    /// Auf dem iPhone die Kamera; im Simulator gibt es keine, nur die Bildschirmfotos zeigen den Weg des echten Geräts.
    private var kamera: Bool { VNDocumentCameraViewController.isSupported || Foto.an }

    private var leseAnzeige: some View {
        VStack(spacing: 16) {
            ProgressView()
            Text(T("capture.reading")).font(stil.abschnitt).foregroundStyle(stil.tinte).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 200)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func hauptweg<Inhalt: View>(@ViewBuilder _ inhalt: @escaping () -> Inhalt) -> some View {
        if kamera {
            Button { if pruefeZugang() { zeigeKamera = true } } label: { inhalt() }
        } else {
            fotoWahl(inhalt)
        }
    }

    /// „Aus Fotos wählen“; ohne freie Auslesung führt es zur Bezahlseite.
    @ViewBuilder
    private func fotoWahl<Inhalt: View>(@ViewBuilder _ inhalt: @escaping () -> Inhalt) -> some View {
        if dokumenteFrei {
            PhotosPicker(selection: $fotoAuswahl, maxSelectionCount: 20, matching: .images) { inhalt() }
        } else {
            Button { zeigePaywall = true } label: { inhalt() }
        }
    }

    private func wegZeile(_ titel: String, aktion: @escaping () -> Void) -> some View {
        Button(action: aktion) { wegInhalt(titel) }.buttonStyle(.plain)
    }

    private func wegInhalt(_ titel: String) -> some View {
        VStack(spacing: 0) {
            Linie()
            HStack(spacing: 14) {
                Text(titel).font(stil.reihe).foregroundStyle(stil.tinte).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                Pfeil()
            }
            .frame(minHeight: 51)
        }
        .contentShape(Rectangle())
    }

    private var dokumenteFrei: Bool { core.gate.canScan }

    /// Ohne Plus und ohne freie Dokumente: Bezahlseite statt Lesen.
    private func pruefeZugang() -> Bool {
        if dokumenteFrei { return true }
        zeigePaywall = true
        return false
    }

    // MARK: Lesen

    /// Jede Datei ist ein eigenes Dokument (PDF mit allen Seiten oder ein Bild).
    private func liesDateien(_ urls: [URL]) {
        lies(urls.map { url in
            { () async -> DokumentLeser.GelesenesDokument in
                let zugriff = url.startAccessingSecurityScopedResource()
                defer { if zugriff { url.stopAccessingSecurityScopedResource() } }
                if url.pathExtension.lowercased() == "pdf" {
                    return await DokumentLeser.lies(ausPDF: url)
                }
                guard let daten = try? Data(contentsOf: url), let bild = UIImage(data: daten) else { return .leer }
                return await DokumentLeser.lies(aus: [bild])
            }
        })
    }

    /// Liest alle gewählten Dokumente nacheinander; die erkannten kommen in eine Reihe zum Prüfen.
    private func lies(_ quellen: [() async -> DokumentLeser.GelesenesDokument]) {
        hinweis = nil
        bestaetigung = nil
        liest = true
        Task { @MainActor in
            var erkannte: [Entwurf] = []
            var unlesbar = 0
            var ohneZugang = 0
            var auszuege = 0
            for quelle in quellen {
                guard core.gate.canScan else { ohneZugang += 1; continue }
                let gelesen = await quelle()
                if DokumentLeser.istAuszug(gelesen.text) {
                    auszuege += 1
                    continue
                }
                let erkannt = DokumentLeser.parse(text: gelesen.text)
                if erkannt.anzahlFelder < 2 {
                    unlesbar += 1
                    continue
                }
                core.gate.recordSuccessfulScan()
                erkannte.append(Entwurf(erkannt: erkannt, quelltext: gelesen.text, zeilen: gelesen.zeilen, seiten: gelesen.seiten))
            }
            liest = false
            var meldungen: [String] = []
            if unlesbar > 0 {
                meldungen.append(quellen.count == 1 ? T("capture.failed") : T("capture.failed.some", String(unlesbar)))
            }
            if auszuege > 0 { meldungen.append(T("capture.statement")) }
            if ohneZugang > 0 { meldungen.append(T("capture.limit.some", String(ohneZugang))) }
            guard !erkannte.isEmpty else {
                hinweis = meldungen.isEmpty ? nil : meldungen.joined(separator: "\n")
                if ohneZugang > 0 { zeigePaywall = true }
                return
            }
            bestaetigung = meldungen.isEmpty ? nil : meldungen.joined(separator: "\n")
            nummer = 1
            gesamt = erkannte.count
            entwurf = erkannte.removeFirst()
            warteschlange = erkannte
        }
    }

    // MARK: Speichern

    /// `weiter`: bei Handeingabe gleich die nächste leere Zeile öffnen („Speichern und nächste“).
    private func speichern(_ fertig: Entwurf, weiter: Bool) {
        if Verbuchung.istDublette(fertig.buchung, in: context) {
            dublette = (fertig, weiter)
        } else {
            buche(fertig, weiter: weiter)
        }
    }

    private func buche(_ fertig: Entwurf, weiter: Bool) {
        let eigene = positionen.filter { !$0.beispiel }
        let isin = fertig.buchung.isin
        let neu = !eigene.contains { $0.isin.uppercased() == isin }
        let darf = Zugang.plus(core) || !neu || eigene.count < AppRecipe.gratisPositionen
        let gespeichert = Verbuchung.speichere(fertig.buchung, name: fertig.name, papierArt: fertig.papierArt, quelle: fertig.quelle,
                                              belegZeilen: fertig.belegZeilen, darfNeuePosition: darf, in: context)
        guard gespeichert else {
            zeigePaywall = true
            return
        }
        core.notePositiveMoment()
        let titel = fertig.name.isEmpty ? fertig.isin : fertig.name
        bestaetigung = T("capture.saved", fertig.art.titel + "\u{00A0}· " + titel)
        if neu, fertig.art == .kauf, fertig.papierArt == .etf || fertig.papierArt == .fonds {
            // Laufende Kosten stehen auf keinem Beleg: gleich fragen, sonst bleibt die Kostenrechnung lückenhaft.
            letzterEntwurf = fertig
            terWeiter = weiter
            terText = ""
            // Kurz warten: Die Nachfrage darf nicht in ein noch schließendes Fenster fallen.
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 350_000_000)
                terFuer = isin
            }
        } else {
            weiterNach(fertig, weiter: weiter)
        }
    }

    /// Nächster Beleg, nächste leere Zeile oder fertig.
    private func weiterNach(_ fertig: Entwurf, weiter: Bool) {
        if !warteschlange.isEmpty {
            naechstes()
        } else if weiter {
            var leer = Entwurf(quelle: .hand)
            leer.art = fertig.art
            leer.datum = fertig.datum
            leer.papierArt = fertig.papierArt
            nummer += 1
            entwurf = leer
        } else {
            entwurf = nil
            onClose()
        }
    }

    private func verwerfen() {
        bestaetigung = nil
        if warteschlange.isEmpty {
            entwurf = nil
        } else {
            naechstes()
        }
    }

    private func naechstes() {
        nummer += 1
        entwurf = warteschlange.removeFirst()
    }
}

/// Vier Sucherecken, darin ein leicht schräg liegender Beleg. Nur ein Bild: nicht antippbar und stumm.
struct SucherBild: View {
    var body: some View {
        VStack(spacing: 0) {
            PapierZeile(links: T("field.pieces"), rechts: Beispielbeleg.stueck.eingabe, blass: true)
            PapierZeile(links: T("field.price"), rechts: Beispielbeleg.kurs.geldImmer, blass: true)
            PapierZeile(links: T("field.amount"), rechts: Beispielbeleg.kurswert.geldImmer, markiert: true)
        }
        .padding(.vertical, 14)
        .papier()
        .frame(width: 241)
        .rotationEffect(.degrees(-3))
        .frame(width: 305, height: 200)
        .overlay { Sucherecken().stroke(stil.akzent, style: StrokeStyle(lineWidth: 3, lineCap: .round)).padding(1.5) }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Ecken eines Suchers: Schenkel 24, Ecke 8.
struct Sucherecken: Shape {
    func path(in r: CGRect) -> Path {
        let schenkel: CGFloat = 24, radius: CGFloat = 8
        var p = Path()
        let ecken: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [(r.minX, r.minY, 1, 1), (r.maxX, r.minY, -1, 1),
                                                             (r.maxX, r.maxY, -1, -1), (r.minX, r.maxY, 1, -1)]
        for (x, y, dx, dy) in ecken {
            let ecke = CGPoint(x: x, y: y)
            p.move(to: CGPoint(x: x, y: y + dy * schenkel))
            p.addArc(tangent1End: ecke, tangent2End: CGPoint(x: x + dx * schenkel, y: y), radius: radius)
            p.addLine(to: CGPoint(x: x + dx * schenkel, y: y))
        }
        return p
    }
}

/// Bearbeitbare Fassung einer Buchung (Texte, damit jede Zeile frei korrigiert werden kann).
struct Entwurf {
    var art: BuchungsArt = .kauf
    var datum: Date = .now
    var isin = ""
    var name = ""
    var papierArt: PapierArt = .etf
    var stueck = ""
    var kurs = ""
    var betrag = ""
    var gebuehren = ""
    var steuern = ""
    var quellensteuer = ""
    /// Fremde Währung auf dem Beleg und ob ihr Kurs dort stand.
    var fremdwaehrung: String?
    var umrechnung: Double?
    var quelle: Erfassung = .hand
    /// Erkannter Text des Dokuments (nur auf dem Gerät), für den Originalausschnitt je Feld.
    var quelltext = ""
    /// Erkannte Zeilen mit Rahmen und verkleinerte Seitenbilder, nur für den Bildausschnitt in der Prüfmaske.
    /// Datenschutz: nur im Speicher während der Prüfung; nie gespeichert, nie übertragen.
    var zeilen: [DokumentLeser.GeleseneZeile] = []
    var seiten: [UIImage] = []
    /// Felder, deren Lesung unsicher ist (fehlt, errechnet oder Rechenprobe passt nicht). Jedes wird einzeln bestätigt.
    var unsicher: Set<PruefFeld> = []
    var bestaetigt: Set<PruefFeld> = []
    /// Uhrzeit vom Nutzer gesetzt (nur dann zählt sie für die Reihenfolge am selben Tag).
    var mitUhrzeit = false
    /// Der Umrechnungskurs passt nicht sicher zum ausmachenden Betrag.
    var umrechnungUnsicher = false

    /// Die Zeilen, die mit der Buchung gespeichert werden (ohne Name, Adresse, Konto).
    var belegZeilen: String {
        quelle == .dokument ? DokumentLeser.belegZeilen(quelltext, isin: isin.uppercased()).joined(separator: "\n") : ""
    }

    init(quelle: Erfassung) {
        self.quelle = quelle
    }

    /// Gespeicherte Buchung zum Korrigieren.
    init(buchung: Buchung, papierArt: PapierArt) {
        quelle = .hand
        art = buchung.art
        datum = buchung.datum
        mitUhrzeit = buchung.mitUhrzeit
        isin = buchung.isin
        name = buchung.name
        self.papierArt = papierArt
        stueck = buchung.stueck > 0 ? buchung.stueck.genau : ""
        kurs = buchung.kurs > 0 ? buchung.kurs.genau : ""
        betrag = buchung.betrag > 0 ? buchung.betrag.genau : ""
        gebuehren = buchung.gebuehren > 0 ? buchung.gebuehren.genau : ""
        steuern = buchung.steuern > 0 ? buchung.steuern.genau : ""
        quellensteuer = buchung.quellensteuer > 0 ? buchung.quellensteuer.genau : ""
    }

    init(erkannt: ErkannteAbrechnung, quelltext: String = "", zeilen: [DokumentLeser.GeleseneZeile] = [], seiten: [UIImage] = []) {
        self.quelltext = quelltext
        self.zeilen = zeilen
        self.seiten = seiten
        quelle = .dokument
        art = erkannt.art ?? .kauf
        datum = erkannt.datum ?? .now
        isin = erkannt.isin ?? ""
        name = erkannt.name ?? ""
        papierArt = erkannt.papierArt
        stueck = erkannt.stueck?.genau ?? ""
        kurs = erkannt.kurs?.eingabe ?? ""
        betrag = erkannt.betrag?.eingabe ?? ""
        gebuehren = erkannt.gebuehren?.eingabe ?? ""
        // Fehlt für eine der Steuern der Kurs, bleibt das Feld leer statt zu klein.
        steuern = erkannt.steuern > 0 && !erkannt.ohneKurs.contains(.steuern) ? erkannt.steuern.eingabe : ""
        quellensteuer = erkannt.quellensteuer?.eingabe ?? ""
        fremdwaehrung = erkannt.fremdwaehrung
        umrechnung = erkannt.umrechnung
        umrechnungUnsicher = erkannt.umrechnungUnsicher
        unsicher = Self.unsichereFelder(erkannt)
    }

    /// Unsicher: Art, Datum oder Kennung fehlt; Betrag aus fremder Währung; Stück/Kurs fehlen; Betrag nur errechnet; bei Kauf/Verkauf passt Stück × Kurs nicht zum Betrag.
    static func unsichereFelder(_ e: ErkannteAbrechnung) -> Set<PruefFeld> {
        var felder: Set<PruefFeld> = []
        let art = e.art ?? .kauf
        if e.art == nil { felder.insert(.art) }
        if e.datum == nil { felder.insert(.datum) }
        if e.fremdwaehrung != nil { felder.insert(.betrag) }
        if e.isin == nil { felder.insert(.isin) }
        if art.bewegtStuecke && e.stueck == nil { felder.insert(.stueck) }
        if (art == .kauf || art == .verkauf) && e.kurs == nil { felder.insert(.kurs) }
        let gelesen = art == .ausschuettung ? e.bruttobetrag : e.kurswert
        if art != .kapitalmassnahme && gelesen == nil { felder.insert(.betrag) }
        if art == .kauf || art == .verkauf, let st = e.stueck, let k = e.kurs, let b = e.betrag, st > 0, k > 0 {
            let kurswert = Rechner.runde(st * k)
            let g = e.gebuehren ?? 0
            if ![b, b - g, b + g].contains(where: { abs($0 - kurswert) <= 0.05 }) {
                felder.formUnion([.stueck, .kurs, .betrag])
            }
        }
        // Gebühren und Steuern in fremder Währung ohne Kurs: leer und gesperrt, nie ein Dollar-Betrag als Euro.
        felder.formUnion(e.ohneKurs)
        if e.umrechnungUnsicher {
            felder.formUnion([.betrag, .kurs])
            if e.gebuehren != nil { felder.insert(.gebuehren) }
            if e.steuern > 0 { felder.insert(.steuern) }
            if e.quellensteuer != nil { felder.insert(.quellensteuer) }
        }
        return felder
    }

    /// Noch zu bestätigende Felder in Bildschirm-Reihenfolge.
    var offenePruefung: [PruefFeld] {
        PruefFeld.allCases.filter { unsicher.contains($0) && !bestaetigt.contains($0) }
    }

    func wert(_ feld: PruefFeld) -> String {
        switch feld {
        case .art: return bestaetigt.contains(.art) ? art.titel : ""
        case .datum: return bestaetigt.contains(.datum) ? datum.local(date: .numeric, time: .omitted) : ""
        case .isin: return isin
        case .stueck: return stueck
        case .kurs: return kurs
        case .betrag: return betrag
        case .gebuehren: return gebuehren
        case .steuern: return steuern
        case .quellensteuer: return quellensteuer
        }
    }

    func titel(_ feld: PruefFeld) -> String {
        switch feld {
        case .art: return T("field.kind")
        case .datum: return T("field.date")
        case .isin: return T("field.isin")
        case .stueck: return art == .kapitalmassnahme ? T("field.pieces.after") : T("field.pieces")
        case .kurs: return art == .ausschuettung ? T("field.pershare") : T("field.price")
        case .betrag: return art == .ausschuettung ? T("field.gross") : T("field.amount")
        case .gebuehren: return T("field.fees")
        case .steuern: return T("field.taxes")
        case .quellensteuer: return T("field.withholding")
        }
    }

    /// Die Zeile des Dokuments, aus der ein Wert stammt (oder in der er stehen müsste).
    func originalZeile(_ feld: PruefFeld) -> String? {
        let zeilen = quelltext.split(separator: "\n").map { String($0).trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        return zeilenIndex(feld, in: zeilen).map { zeilen[$0] }
    }

    /// Bildausschnitt der Originalzeile aus dem Foto/PDF (nur im Speicher). Nil bei Handeingabe oder wenn die Zeile fehlt.
    func originalAusschnitt(_ feld: PruefFeld) -> UIImage? {
        guard !seiten.isEmpty, !zeilen.isEmpty else { return nil }
        let texte = zeilen.map { $0.text.trimmingCharacters(in: .whitespaces) }
        guard let index = zeilenIndex(feld, in: texte) else { return nil }
        return DokumentLeser.ausschnitt(zeilen[index], seiten: seiten)
    }

    /// Index der Zeile, aus der ein Wert stammt: erst der Wert selbst, sonst ein Stichwort des Feldes. Leere Zeilen passen nie.
    private func zeilenIndex(_ feld: PruefFeld, in zeilen: [String]) -> Int? {
        let inhalt = wert(feld).trimmingCharacters(in: .whitespaces)
        if feld == .isin, !inhalt.isEmpty,
           let index = zeilen.firstIndex(where: { !$0.isEmpty && $0.uppercased().contains(inhalt.uppercased()) }) {
            return index
        }
        if feld != .isin, feld != .art, feld != .datum, let zahl = DokumentLeser.zahl(inhalt), zahl > 0,
           let index = zeilen.firstIndex(where: { DokumentLeser.zahlen(in: $0).contains { abs($0 - zahl) < 0.005 } }) {
            return index
        }
        let stichworte: [String]
        switch feld {
        case .art: stichworte = ["abrechnung", "gutschrift", "kauf"]
        case .datum: stichworte = ["schlusstag", "handelstag", "zahltag", "valuta", "datum"]
        case .isin: stichworte = ["isin", "wkn"]
        case .stueck: stichworte = ["stück", "stk", "anteile", "nominale"]
        case .kurs: stichworte = ["kurs", "preis", "pro stück", "je stück"]
        case .betrag: stichworte = ["kurswert", "brutto", "betrag"]
        case .gebuehren: stichworte = ["provision", "gebühr", "entgelt", "spesen", "courtage"]
        case .steuern: stichworte = ["kapitalertrag", "kest", "solidarit", "kirchensteuer", "verrechnungssteuer"]
        case .quellensteuer: stichworte = ["quellensteuer"]
        }
        return zeilen.firstIndex { zeile in stichworte.contains { zeile.lowercased().contains($0) } }
    }

    var buchung: BuchungsDaten {
        let st = DokumentLeser.zahl(stueck) ?? 0
        let k = DokumentLeser.zahl(kurs) ?? 0
        let b = DokumentLeser.zahl(betrag) ?? Rechner.runde(st * k)
        return BuchungsDaten(datum: datum, art: art, isin: isin.trimmingCharacters(in: .whitespaces).uppercased(), stueck: st, kurs: k,
                             betrag: b, gebuehren: DokumentLeser.zahl(gebuehren) ?? 0, steuern: DokumentLeser.zahl(steuern) ?? 0,
                             quellensteuer: DokumentLeser.zahl(quellensteuer) ?? 0, mitUhrzeit: mitUhrzeit)
    }

    var kannSpeichern: Bool {
        let b = buchung
        let kennung = !b.isin.isEmpty || !name.trimmingCharacters(in: .whitespaces).isEmpty
        // Kapitalmaßnahme: Bestand danach darf 0 sein (Ausbuchung), muss aber eingetragen sein.
        if art == .kapitalmassnahme { return !b.isin.isEmpty && DokumentLeser.zahl(stueck) != nil }
        if art.bewegtStuecke { return kennung && !b.isin.isEmpty && b.stueck > 0 }
        return kennung && b.betrag > 0
    }
}

/// Felder, die einzeln bestätigt werden können.
enum PruefFeld: String, CaseIterable, Hashable {
    case art, datum, isin, stueck, kurs, betrag, gebuehren, steuern, quellensteuer
}

/// Erkannte Felder als Zeilen zum Prüfen und Korrigieren.
struct EntwurfFormular: View {
    @Binding var entwurf: Entwurf
    var fortschritt: String? = nil
    var nochOffen = 0
    var bestaetigung: String? = nil
    /// Gespeicherte Buchung wird korrigiert: nur „Speichern“ und „Abbrechen“.
    var korrektur = false
    let onSpeichern: (Entwurf, Bool) -> Void
    let onVerwerfen: () -> Void

    /// Gebühren, Steuern und Uhrzeit sind bei der Handeingabe eingeklappt; bei erkannten Werten offen.
    @State private var mehrOffen = false
    @Environment(\.dynamicTypeSize) private var schriftgroesse

    private var zusatzOffen: Binding<Bool> {
        Binding(get: { mehrOffen || !entwurf.unsicher.isDisjoint(with: [.gebuehren, .steuern, .quellensteuer])
                          || (entwurf.quelle == .dokument && !(entwurf.gebuehren.isEmpty && entwurf.steuern.isEmpty && entwurf.quellensteuer.isEmpty)) },
                set: { mehrOffen = $0 })
    }

    private var massnahme: Bool { entwurf.art == .kapitalmassnahme }

    var body: some View {
        Form {
            if fortschritt != nil || bestaetigung != nil {
                Section {
                    if let fortschritt {
                        Text(fortschritt).font(stil.textStark).foregroundStyle(stil.tinte)
                    }
                    if let bestaetigung {
                        Label(bestaetigung, systemImage: "checkmark").font(stil.notiz).foregroundStyle(stil.gedaempft)
                    }
                }
            }
            if let feld = entwurf.offenePruefung.first {
                pruefKarte(feld)
            }
            Section {
                artWahl
                datumWahl
            } header: {
                Text(entwurf.quelle == .dokument ? T("capture.check") : T("capture.manual"))
            } footer: {
                if entwurf.quelle == .dokument { Text(T("capture.check.footer")) }
            }
            Section {
                feld(T("field.isin"), text: $entwurf.isin, tastatur: .asciiCapable, pruef: .isin)
                feld(T("field.name"), text: $entwurf.name, tastatur: .default)
                Picker(T("position.type"), selection: $entwurf.papierArt) {
                    ForEach(PapierArt.allCases) { art in
                        Text(art.titel).tag(art)
                    }
                }
            }
            Section {
                if massnahme {
                    feld(T("field.pieces.after"), text: $entwurf.stueck, tastatur: .decimalPad, pruef: .stueck)
                    feld(T("field.price.optional"), text: $entwurf.kurs, tastatur: .decimalPad, pruef: .kurs)
                    feld(T("field.cost.in"), text: $entwurf.betrag, tastatur: .decimalPad, pruef: .betrag)
                } else {
                    feld(T("field.pieces"), text: $entwurf.stueck, tastatur: .decimalPad, pruef: .stueck)
                    feld(entwurf.art == .ausschuettung ? T("field.pershare") : T("field.price"), text: $entwurf.kurs, tastatur: .decimalPad, pruef: .kurs)
                    feld(entwurf.art == .ausschuettung ? T("field.gross") : T("field.amount"), text: $entwurf.betrag, tastatur: .decimalPad, pruef: .betrag)
                }
                DisclosureGroup(T("capture.more"), isExpanded: zusatzOffen) {
                    feld(T("field.fees"), text: $entwurf.gebuehren, tastatur: .decimalPad, pruef: .gebuehren)
                    feld(T("field.taxes"), text: $entwurf.steuern, tastatur: .decimalPad, pruef: .steuern)
                    if entwurf.art == .ausschuettung || entwurf.unsicher.contains(.quellensteuer) {
                        feld(T("field.withholding"), text: $entwurf.quellensteuer, tastatur: .decimalPad, pruef: .quellensteuer)
                    }
                    DatePicker(T("field.time"), selection: Binding(get: { entwurf.datum }, set: { entwurf.datum = $0; entwurf.mitUhrzeit = true }), displayedComponents: .hourAndMinute)
                }
            } footer: {
                if massnahme { Text(T("capture.corporate.footer")) }
            }
            if let fremd = entwurf.fremdwaehrung {
                Section {
                    Label(entwurf.umrechnung.map { T("capture.foreign.converted", fremd, $0.eingabe, Steuerland.aktuell.waehrung) }
                          ?? T("capture.foreign.missing", fremd, Steuerland.aktuell.waehrung), systemImage: "arrow.left.arrow.right")
                        .font(stil.notiz)
                        .foregroundStyle(entwurf.umrechnung == nil ? stil.pruefen : stil.gedaempft)
                    if entwurf.umrechnungUnsicher {
                        Text(T("capture.foreign.doubt")).font(stil.notiz).foregroundStyle(stil.pruefen)
                    }
                }
            }
            if let probe = rechenprobe {
                Section {
                    Label(probe.text, systemImage: probe.passt ? "checkmark.circle" : "exclamationmark.circle")
                        .font(stil.notiz)
                        .foregroundStyle(probe.passt ? stil.akzent : stil.pruefen)
                } header: {
                    Text(T("check.math.title"))
                }
            }
            Section {
                if nochOffen > 0 {
                    Button(T("capture.save.continue", String(nochOffen))) { onSpeichern(entwurf, true) }
                        .disabled(!darfSpeichern)
                } else {
                    Button(T("common.save")) { onSpeichern(entwurf, false) }
                        .disabled(!darfSpeichern)
                    if entwurf.quelle == .hand && !korrektur {
                        Button(T("capture.save.next")) { onSpeichern(entwurf, true) }
                            .disabled(!darfSpeichern)
                    }
                }
                if korrektur {
                    Button(T("common.cancel"), action: onVerwerfen)
                } else {
                    Button(nochOffen > 0 ? T("capture.skip") : T("capture.discard"), role: .destructive, action: onVerwerfen)
                }
            } footer: {
                if !entwurf.offenePruefung.isEmpty {
                    Text(T("confirm.left", String(entwurf.offenePruefung.count)))
                }
            }
        }
        .scrollContentBackground(.hidden)
    }

    /// Eine Auswahl gilt als Bestätigung, wie beim Tippen in ein Feld.
    private var artWahl: some View {
        Picker(T("field.kind"), selection: Binding(get: { entwurf.art }, set: { entwurf.art = $0; entwurf.bestaetigt.insert(.art) })) {
            ForEach(BuchungsArt.allCases) { art in
                Text(art.titel).tag(art)
            }
        }
    }

    private var datumWahl: some View {
        DatePicker(T("field.date"), selection: Binding(get: { entwurf.datum }, set: { entwurf.datum = $0; entwurf.bestaetigt.insert(.datum) }),
                   displayedComponents: .date)
    }

    /// Rechenprobe bei Kauf/Verkauf: Stück × Kurs gegen den Betrag der Abrechnung (mit oder ohne Gebühren).
    private var rechenprobe: (passt: Bool, text: String)? {
        guard entwurf.quelle == .dokument, entwurf.art == .kauf || entwurf.art == .verkauf,
              let st = DokumentLeser.zahl(entwurf.stueck), let k = DokumentLeser.zahl(entwurf.kurs),
              let b = DokumentLeser.zahl(entwurf.betrag), st > 0, k > 0, b > 0 else { return nil }
        let kurswert = Rechner.runde(st * k)
        let g = DokumentLeser.zahl(entwurf.gebuehren) ?? 0
        let passt = [b, b - g, b + g].contains { abs($0 - kurswert) <= 0.05 }
        return (passt, passt ? T("check.math.ok", kurswert.geld) : T("check.math.off", kurswert.geld, b.geld))
    }

    /// Speichern erst, wenn alle Pflichtangaben da sind und jedes unsichere Feld einzeln bestätigt ist.
    private var darfSpeichern: Bool { entwurf.kannSpeichern && entwurf.offenePruefung.isEmpty }

    /// Ein unsicheres Feld groß zum Bestätigen, mit der Zeile aus dem Original-Dokument.
    private func pruefKarte(_ feld: PruefFeld) -> some View {
        let wert = entwurf.wert(feld).trimmingCharacters(in: .whitespaces)
        let gesamt = entwurf.unsicher.count
        let nummer = gesamt - entwurf.offenePruefung.count + 1
        return Section {
            VStack(alignment: .leading, spacing: 12) {
                Text(entwurf.titel(feld))
                    .font(stil.textStark)
                    .foregroundStyle(stil.tinte)
                Text(wert.isEmpty ? T("confirm.missing") : wert)
                    .font(stil.gesamtwert)
                    .minimumScaleFactor(0.6)
                    .foregroundStyle(wert.isEmpty ? stil.pruefen : stil.tinte)
                if let zeile = entwurf.originalZeile(feld) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("confirm.original"))
                            .font(stil.notiz)
                            .foregroundStyle(stil.gedaempft)
                        // Ausschnitt aus dem Original-Foto/PDF (nur im Speicher, wird nie gespeichert oder übertragen).
                        if let ausschnitt = entwurf.originalAusschnitt(feld) {
                            Image(uiImage: ausschnitt)
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 70)
                                .clipShape(RoundedRectangle(cornerRadius: stil.radiusKlein, style: .continuous))
                                .overlay(RoundedRectangle(cornerRadius: stil.radiusKlein, style: .continuous)
                                    .stroke(stil.linie, lineWidth: stil.linieFein))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .accessibilityLabel(T("confirm.original"))
                        }
                        Text(zeile)
                            .font(.system(.footnote, design: .monospaced))
                            .foregroundStyle(stil.tinte)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(stil.karte, in: RoundedRectangle(cornerRadius: stil.radiusKlein, style: .continuous))
                    }
                    .accessibilityElement(children: .combine)
                }
                // Art und Datum haben immer einen Vorgabewert: hier wählen und ausdrücklich bestätigen.
                if feld == .art { artWahl }
                if feld == .datum { datumWahl }
                Text(feld == .art || feld == .datum ? T("confirm.pick") : wert.isEmpty ? T("confirm.enter") : T("confirm.hint"))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
                if !wert.isEmpty || feld == .art || feld == .datum {
                    Button {
                        entwurf.bestaetigt.insert(feld)
                    } label: {
                        Text(T("confirm.ok"))
                    }
                    .buttonStyle(HauptTaste())
                }
            }
            .padding(.vertical, 6)
        } header: {
            HStack(spacing: 6) {
                Circle().fill(stil.pruefen).frame(width: 6, height: 6)
                Text(gesamt > 1 ? T("confirm.title.n", String(nummer), String(gesamt)) : T("check.field"))
            }
            .foregroundStyle(stil.pruefen)
        }
    }

    /// Eine Eingabe in ein unsicheres Feld gilt als Bestätigung dieses Felds.
    private func bestaetigend(_ text: Binding<String>, _ pruef: PruefFeld?) -> Binding<String> {
        guard let pruef else { return text }
        return Binding(get: { text.wrappedValue }, set: { neu in
            text.wrappedValue = neu
            if entwurf.unsicher.contains(pruef) { entwurf.bestaetigt.insert(pruef) }
        })
    }

    private func feld(_ titel: String, text: Binding<String>, tastatur: UIKeyboardType, pruef: PruefFeld? = nil) -> some View {
        let offen = pruef.map { entwurf.offenePruefung.contains($0) } ?? false
        return FlexZeile(ausrichtung: .center) {
            HStack(spacing: 8) {
            Text(titel).foregroundStyle(stil.gedaempft)
            if entwurf.quelle == .dokument {
                if offen || text.wrappedValue.trimmingCharacters(in: .whitespaces).isEmpty {
                    Label(T("check.field"), systemImage: "circle.fill")
                        .labelStyle(PruefMarke())
                        .font(stil.notiz)
                        .foregroundStyle(stil.pruefen)
                } else {
                    Image(systemName: "checkmark")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(stil.akzent)
                        .accessibilityLabel(T("check.read"))
                }
            }
            }
            FlexLuecke()
            TextField(titel, text: bestaetigend(text, pruef), prompt: Text(verbatim: "–").foregroundStyle(stil.gedaempft))
                .keyboardType(tastatur)
                .multilineTextAlignment(schriftgroesse.isAccessibilitySize ? .leading : .trailing)
                .autocorrectionDisabled()
                .font(stil.zahl)
                .foregroundStyle(stil.tinte)
        }
    }
}

/// Apples Dokument-Kamera (erkennt Seitenränder, mehrere Seiten). Bilder bleiben auf dem Gerät.
struct DokumentKamera: UIViewControllerRepresentable {
    let onFertig: ([UIImage]) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onFertig: onFertig) }

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let kamera = VNDocumentCameraViewController()
        kamera.delegate = context.coordinator
        return kamera
    }

    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}

    final class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        let onFertig: ([UIImage]) -> Void

        init(onFertig: @escaping ([UIImage]) -> Void) {
            self.onFertig = onFertig
        }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
            var bilder: [UIImage] = []
            for index in 0..<scan.pageCount {
                bilder.append(scan.imageOfPage(at: index))
            }
            onFertig(bilder)
        }

        func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
            onFertig([])
        }

        func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFailWithError error: Error) {
            onFertig([])
        }
    }
}

/// „bitte prüfen“: kleiner Punkt + Wort, keine Fläche.
struct PruefMarke: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon.font(.system(size: 6))
            configuration.title
        }
    }
}
