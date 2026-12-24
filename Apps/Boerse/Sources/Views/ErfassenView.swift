import SwiftUI
import UIKit
import SwiftData
import PhotosUI
import UniformTypeIdentifiers
import VisionKit
import PhotoCore

/// Erfassen: Dokument fotografieren, aus Fotos oder als PDF wählen (auch mehrere auf einmal, die Bank wird nie vorher gewählt),
/// oder von Hand eingeben. Die erkannten Angaben prüft `EntwurfFormular`; gespeichert wird erst danach.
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
            .navigationTitle(Text(verbatim: ""))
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
            fotoEntwurf()
            FotoZiel.shared.wartet = false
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
            TextField(0.2.feld(), text: $terText).keyboardType(.decimalPad)
            Button(T("common.save")) {
                if let ter = Eingabe.zahl(terText), ter > 0 {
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

    /// Nur für Bildschirmfotos: `-shotOpen pruefen|pruefen-unsicher|gutschrift|hand` zeigt die Prüfung mit dem Beispielbeleg oder die Handeingabe.
    private func fotoEntwurf() {
        guard Foto.an, let ziel = UserDefaults.standard.string(forKey: "shotOpen") else { return }
        switch ziel {
        case "pruefen", "pruefen-unsicher":
            let gelesen = Beispielbeleg.seite(ungelesen: ziel == "pruefen" ? [] : ["Kurs ", "Schlusstag"])
            entwurf = Entwurf(erkannt: DokumentLeser.parse(text: gelesen.text), quelltext: gelesen.text, zeilen: gelesen.zeilen, seiten: gelesen.seiten)
        case "gutschrift":
            let text = DemoDaten.gutschriftText
            entwurf = Entwurf(erkannt: DokumentLeser.parse(text: text), quelltext: text)
        case "hand": entwurf = Entwurf(quelle: .hand)
        default: break
        }
    }

    // MARK: Auswahl

    private var auswahl: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("capture.head")).font(stil.titel).foregroundStyle(stil.tinte).nebenbei().accessibilityAddTraits(.isHeader)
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
            var lueckenhaft = 0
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
                // Nur eine brauchbare Lesung kostet eine Gratis-Auslesung; ein fremdsprachiger Beleg gibt oft nur Kennung und Name her.
                if erkannt.brauchbar { core.gate.recordSuccessfulScan() } else { lueckenhaft += 1 }
                erkannte.append(Entwurf(erkannt: erkannt, quelltext: gelesen.text, zeilen: gelesen.zeilen, seiten: gelesen.seiten))
            }
            liest = false
            var meldungen: [String] = []
            if unlesbar > 0 {
                meldungen.append(quellen.count == 1 ? T("capture.failed") : T("capture.failed.some", String(unlesbar)))
            }
            if lueckenhaft > 0 { meldungen.append(T("capture.partly")) }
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
    /// Der Betrag unter „Steuern“ wurde gutgeschrieben (Verlustausgleich), nicht einbehalten.
    var steuerGutgeschrieben = false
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
    /// Felder, die beim Öffnen einen Wert hatten: Sie bleiben im Blatt stehen, auch wenn man sie gerade leert.
    var gelesen: Set<PruefFeld> = []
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
        kurs = buchung.kurs > 0 ? buchung.kurs.feld(2...8) : ""
        betrag = buchung.betrag != 0 ? abs(buchung.betrag).feld(2...8) : ""
        gebuehren = buchung.gebuehren > 0 ? buchung.gebuehren.feld(2...8) : ""
        steuern = buchung.steuern != 0 ? abs(buchung.steuern).feld(2...8) : ""
        steuerGutgeschrieben = buchung.steuern < 0 || buchung.betrag < 0
        quellensteuer = buchung.quellensteuer > 0 ? buchung.quellensteuer.feld(2...8) : ""
        gelesen = mitWert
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
        kurs = erkannt.kurs?.feld(2...4) ?? ""
        betrag = erkannt.betrag?.feld() ?? ""
        gebuehren = erkannt.gebuehren?.feld() ?? ""
        // Fehlt für eine der Steuern der Kurs, bleibt das Feld leer statt zu klein.
        steuern = erkannt.steuern != 0 && !erkannt.ohneKurs.contains(.steuern) ? abs(erkannt.steuern).feld() : ""
        steuerGutgeschrieben = !steuern.isEmpty && erkannt.steuern < 0
        quellensteuer = erkannt.quellensteuer?.feld() ?? ""
        gelesen = mitWert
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
            if e.steuern != 0 { felder.insert(.steuern) }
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
        default: return text(feld)
        }
    }

    /// Inhalt eines Textfelds.
    func text(_ feld: PruefFeld) -> String {
        switch feld {
        case .art, .datum: return ""
        case .name: return name
        case .isin: return isin
        case .stueck: return stueck
        case .kurs: return kurs
        case .betrag: return betrag
        case .gebuehren: return gebuehren
        case .steuern: return steuern
        case .quellensteuer: return quellensteuer
        }
    }

    /// Eine Eingabe in ein unsicheres Feld gilt als Bestätigung, ein geleertes Feld ist wieder offen.
    mutating func setze(_ feld: PruefFeld, _ neu: String) {
        guard neu != text(feld) else { return }
        switch feld {
        case .art, .datum: return
        case .name: name = neu
        case .isin: isin = neu
        case .stueck: stueck = neu
        case .kurs: kurs = neu
        case .betrag: betrag = neu
        case .gebuehren: gebuehren = neu
        case .steuern: steuern = neu
        case .quellensteuer: quellensteuer = neu
        }
        guard unsicher.contains(feld) else { return }
        if neu.trimmingCharacters(in: .whitespaces).isEmpty { bestaetigt.remove(feld) } else { bestaetigt.insert(feld) }
    }

    private var mitWert: Set<PruefFeld> { Set(PruefFeld.allCases.filter { !text($0).isEmpty }) }

    // MARK: Aufteilung der Prüfseite

    /// Zuoberst alles, was beim Lesen unsicher war. Die Zeilen bleiben auch nach dem Bestätigen dort, damit nichts springt.
    var unsichereFelder: [PruefFeld] { PruefFeld.allCases.filter { unsicher.contains($0) } }

    /// Was zu dieser Art der Buchung gehört.
    private var moeglich: [PruefFeld] {
        switch art {
        case .kauf, .verkauf: return [.name, .isin, .datum, .stueck, .kurs, .betrag, .gebuehren, .steuern]
        case .ausschuettung: return [.name, .isin, .datum, .stueck, .kurs, .betrag, .gebuehren, .steuern, .quellensteuer]
        case .kapitalmassnahme: return [.name, .isin, .datum, .stueck, .kurs, .betrag, .gebuehren, .steuern]
        case .gebuehr, .steuer: return [.name, .isin, .datum, .betrag]
        }
    }

    /// Das Blatt: bei einem Beleg das, was auf ihm steht; von Hand auch Buchung und Kennung, ohne die sich nichts speichern lässt.
    var hauptfelder: [PruefFeld] {
        let hand = quelle == .hand
        let felder = moeglich.filter { feld in
            switch feld {
            case .isin: return hand
            case .gebuehren: return art == .kauf || art == .verkauf || gelesen.contains(feld)
            case .steuern: return art == .verkauf || art == .ausschuettung || gelesen.contains(feld)
            case .quellensteuer: return gelesen.contains(feld)
            default: return true
            }
        }
        return ((hand ? [.art] : []) + felder).filter { !unsicher.contains($0) }
    }

    var weitereFelder: [PruefFeld] {
        let oben = Set(hauptfelder).union(unsicher)
        return ([.art] + moeglich).filter { !oben.contains($0) }
    }

    /// Gutgeschrieben wird Steuer beim Verkauf mit Verlust oder als eigene Steuerbuchung.
    var kannGutschriftSein: Bool { art == .verkauf || art == .steuer }

    /// Rechenprobe bei Kauf/Verkauf: Stück × Kurs gegen den Betrag der Abrechnung (mit oder ohne Gebühren).
    var rechenprobe: (passt: Bool, text: String)? {
        guard quelle == .dokument, art == .kauf || art == .verkauf, let st = Eingabe.zahl(stueck), let k = Eingabe.zahl(kurs),
              let b = Eingabe.zahl(betrag), st > 0, k > 0, b > 0 else { return nil }
        let kurswert = Rechner.runde(st * k), g = Eingabe.zahl(gebuehren) ?? 0
        let passt = [b, b - g, b + g].contains { abs($0 - kurswert) <= 0.05 }
        return (passt, passt ? st.eingabe + " × " + k.kursGenau + " = " + kurswert.geldImmer : T("check.math.off", kurswert.geldImmer, b.geldImmer))
    }

    func unlesbar(_ feld: PruefFeld) -> Bool { feld.istZahl && !Eingabe.inOrdnung(text(feld)) }

    /// Pflichtangaben, die noch fehlen, und Zahlen, die sich nicht lesen lassen.
    var fehlend: [PruefFeld] {
        let b = buchung, ohneName = name.trimmingCharacters(in: .whitespaces).isEmpty
        var felder: [PruefFeld] = []
        if art.bewegtStuecke {
            if b.isin.isEmpty { felder.append(.isin) }
            // Kapitalmaßnahme: Bestand danach darf 0 sein (Ausbuchung), muss aber eingetragen sein.
            if art == .kapitalmassnahme ? Eingabe.zahl(stueck) == nil : b.stueck <= 0 { felder.append(.stueck) }
        } else {
            if b.isin.isEmpty, ohneName { felder.append(.name) }
            if b.betrag == 0 { felder.append(.betrag) }
        }
        return felder + moeglich.filter { unlesbar($0) && !felder.contains($0) }
    }

    /// Satz über „Speichern“, solange es noch nicht geht.
    var wasFehlt: String? {
        let offen = offenePruefung
        if !offen.isEmpty { return T("confirm.left", offen.map { titel($0) }.joined(separator: ", ")) }
        return fehlend.isEmpty ? nil : T("capture.needed", fehlend.map { titel($0) }.joined(separator: ", "))
    }

    func titel(_ feld: PruefFeld) -> String {
        switch feld {
        case .art: return T("field.kind")
        case .datum: return T("field.date")
        case .name: return T("field.security")
        case .isin: return T("field.isin")
        case .stueck: return art == .kapitalmassnahme ? T("field.pieces.after") : T("field.pieces")
        case .kurs: return art == .ausschuettung ? T("field.pershare") : art == .kapitalmassnahme ? T("field.price.optional") : T("field.price")
        case .betrag:
            switch art {
            case .ausschuettung: return T("field.gross")
            case .kapitalmassnahme: return T("field.cost.in")
            case .gebuehr, .steuer: return T("field.sum")
            case .kauf, .verkauf: return T("field.amount")
            }
        case .gebuehren: return T("field.fees")
        case .steuern: return T(steuerGutgeschrieben && kannGutschriftSein ? "field.taxes.credit" : "field.taxes")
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

    /// Die Zeile auf der Seite, aus der ein Wert stammt. Nil bei Handeingabe, ohne Texterkennung oder wenn sie nicht gefunden wurde.
    func belegStelle(_ feld: PruefFeld) -> DokumentLeser.GeleseneZeile? {
        zeilenIndex(feld, in: zeilen.map { $0.text.trimmingCharacters(in: .whitespaces) }).map { zeilen[$0] }
    }

    /// Der Bereich, in dem die gelesenen Angaben stehen (normiert wie die Zeilen); sonst der ganze Text der Seite.
    func belegBereich(seite: Int) -> CGRect {
        let stellen = PruefFeld.allCases.compactMap { belegStelle($0) }.filter { $0.seite == seite }
        let rahmen = (stellen.isEmpty ? zeilen.filter { $0.seite == seite } : stellen).map(\.rahmen)
        return rahmen.dropFirst().reduce(rahmen.first ?? CGRect(x: 0, y: 0, width: 1, height: 1)) { $0.union($1) }
    }

    /// Index der Zeile, aus der ein Wert stammt: am liebsten Stichwort und Wert, sonst der Wert, sonst das Stichwort. Leere Zeilen passen nie.
    private func zeilenIndex(_ feld: PruefFeld, in roh: [String]) -> Int? {
        let zeilen = DokumentLeser.einheitlich(zeilen: roh)
        let inhalt = wert(feld).trimmingCharacters(in: .whitespaces)
        if feld == .isin, !inhalt.isEmpty,
           let index = zeilen.firstIndex(where: { !$0.isEmpty && $0.uppercased().contains(inhalt.uppercased()) }) {
            return index
        }
        if feld == .name {
            let anfang = inhalt.prefix(12).lowercased()
            return anfang.count < 3 ? nil : zeilen.firstIndex { $0.lowercased().contains(anfang) }
        }
        let stichwort: String
        switch feld {
        case .art: stichwort = "abrechnung|gutschrift|kauf"
        case .datum: stichwort = "schlusstag|handelstag|zahltag|valuta|datum"
        case .isin, .name: stichwort = "isin|wkn"
        case .stueck: stichwort = "stück|stk|anteile|nominale|anzahl"
        case .kurs: stichwort = "kurs\\b|preis|(?:pro|je) stück"
        case .betrag: stichwort = "kurswert|brutto|betrag"
        case .gebuehren: stichwort = "provision|gebühr|entgelt|spesen|courtage"
        case .steuern: stichwort = "kapitalertrag|kest|solidarit|kirchensteuer|verrechnungssteuer|steuer"
        case .quellensteuer: stichwort = "quellensteuer"
        }
        func passt(_ zeile: String) -> Bool { zeile.lowercased().range(of: stichwort, options: .regularExpression) != nil }
        if feld.istZahl, let zahl = Eingabe.zahl(inhalt), zahl > 0 {
            let treffer = zeilen.indices.filter { DokumentLeser.zahlen(in: zeilen[$0]).contains { abs($0 - zahl) < 0.005 } }
            if let index = treffer.first(where: { passt(zeilen[$0]) }) ?? treffer.first { return index }
        }
        return zeilen.firstIndex(where: passt)
    }

    var buchung: BuchungsDaten {
        let st = Eingabe.zahl(stueck) ?? 0
        let k = Eingabe.zahl(kurs) ?? 0
        let b = Eingabe.zahl(betrag) ?? (betrag.isEmpty ? Rechner.runde(st * k) : 0)
        let vorzeichen: Double = steuerGutgeschrieben && kannGutschriftSein ? -1 : 1
        return BuchungsDaten(datum: datum, art: art, isin: isin.trimmingCharacters(in: .whitespaces).uppercased(), stueck: st, kurs: k,
                             betrag: art == .steuer ? vorzeichen * b : b, gebuehren: Eingabe.zahl(gebuehren) ?? 0,
                             steuern: art == .steuer ? 0 : vorzeichen * (Eingabe.zahl(steuern) ?? 0),
                             quellensteuer: Eingabe.zahl(quellensteuer) ?? 0, mitUhrzeit: mitUhrzeit)
    }

    var kannSpeichern: Bool { fehlend.isEmpty }
}

/// Felder, die einzeln bestätigt werden können.
enum PruefFeld: String, CaseIterable, Hashable {
    case art, name, datum, isin, stueck, kurs, betrag, gebuehren, steuern, quellensteuer

    var istZahl: Bool { self == .stueck || istGeld }
    /// Trägt im Blatt ein Währungszeichen.
    var istGeld: Bool { [.kurs, .betrag, .gebuehren, .steuern, .quellensteuer].contains(self) }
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
