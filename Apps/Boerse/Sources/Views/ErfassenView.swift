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
    /// Der Beleg, der gerade gelesen wird, nur im Speicher; `nil`, bis er geladen ist.
    @State private var blick: Leseblick.Blick?
    /// Zählt die Belege eines Durchgangs, damit der Marker bei jedem oben beginnt.
    @State private var leseNummer = 0
    @State private var hinweis: String?
    /// Rot steht nur da, wenn wirklich etwas nicht zu lesen war, nicht für das aufgebrauchte Kontingent.
    @State private var hinweisIstFehler = true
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
                    SchliessenKnopf(aktion: onClose)
                }
            }
        }
        .fullScreenCover(isPresented: $zeigeKamera) {
            DokumentKamera { bilder in
                zeigeKamera = false
                guard !bilder.isEmpty else { return }
                lies([Quelle(vorschau: { bilder.first }, lies: { await DokumentLeser.lies(aus: bilder) })])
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
                Quelle(laden: { (try? await item.loadTransferable(type: Data.self)).map { GeteilteDatei(daten: $0, istPDF: false) } })
            })
        }
        .task {
            fotoEntwurf()
            FotoZiel.shared.wartet = false
            if let geteilt, pruefeZugang() { lies([Quelle(laden: { geteilt })]) }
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

    /// Nur für Bildschirmfotos: `-shotOpen` mit einem Ziel aus `FotoZiel.erfassen` zeigt die Prüfung mit einem Beispielbeleg oder die Handeingabe.
    private func fotoEntwurf() {
        guard Foto.an, let ziel = UserDefaults.standard.string(forKey: "shotOpen") else { return }
        switch ziel {
        case "erfassen-liest":
            let foto = Beispielbeleg.schiefesFoto()
            blick = Leseblick.blick(foto.bild, zeilen: foto.zeilen)
            liest = true
        case "erfassen-unlesbar": hinweis = T("capture.failed")
        case "pruefen-steuer": entwurf = macheEntwurf(aus: Beispielbeleg.zeichne(DemoDaten.steuerOffenText))
        case "pruefen-zwei-gebuehren":
            entwurf = macheEntwurf(aus: Beispielbeleg.zeichne(DemoDaten.zweiGebuehrenText))
            nummer = 2
            gesamt = 3
        case "pruefen": entwurf = macheEntwurf(aus: Beispielbeleg.seite())
        case "pruefen-unsicher": entwurf = macheEntwurf(aus: Beispielbeleg.seite(verwischt: ["Schlusstag", "Kurs"]))
        case "pruefen-summe": entwurf = macheEntwurf(aus: Beispielbeleg.zeichne(DemoDaten.zweiGebuehrenText))
        case "gutschrift": entwurf = macheEntwurf(aus: Beispielbeleg.zeichne(DemoDaten.gutschriftText))
        case "pruefen-nachfrage":
            // Der Beleg nennt nur die Valuta, und die Gebühr ist verwischt.
            let tag = Beispielbeleg.datum.formatted(Date.FormatStyle(date: .numeric, time: .omitted).locale(Locale(identifier: "de_DE")))
            entwurf = macheEntwurf(aus: Beispielbeleg.seite(verwischt: ["Ordergebühr"], ersetze: ["Schlusstag " + tag: "Valuta 20.11.2026"]))
        // Die Gebühr fehlt auf dem Beleg ganz, nur die Summe verrät sie.
        case "pruefen-gebuehr-fehlt":
            entwurf = macheEntwurf(aus: Beispielbeleg.zeichne(Beispielbeleg.text.replacingOccurrences(of: "\nOrdergebühr EUR 1,50", with: "")))
        // Der Beleg nennt eine Provision ohne lesbare Zahl und keinen ausmachenden Betrag.
        case "pruefen-keine": entwurf = macheEntwurf(aus: Beispielbeleg.zeichne(DemoDaten.ohneSummeText))
        case "pruefen-zwei-summen": entwurf = macheEntwurf(aus: Beispielbeleg.zeichne(DemoDaten.zweiSummenText))
        case "pruefen-ganz": entwurf = macheEntwurf(aus: Beispielbeleg.seite())
        case "hand": entwurf = Entwurf(quelle: .hand)
        case "hand-voll":
            var e = Entwurf(quelle: .hand)
            e.setze(.isin, Beispielbeleg.isin)
            e.waehle(datum: Beispielbeleg.datum)
            e.setze(.stueck, Beispielbeleg.stueck.eingabe)
            e.setze(.kurs, Beispielbeleg.kurs.feld())
            e.setze(.gebuehren, Beispielbeleg.gebuehr.feld())
            e.setze(.name, Beispielbeleg.name)
            entwurf = e
        case "hand-frage":
            var e = Entwurf(quelle: .hand)
            e.setze(.isin, Beispielbeleg.isin)
            e.waehle(datum: Beispielbeleg.datum)
            // Englische App auf einem iPhone mit deutscher Region: tausend oder eins Komma zwei?
            e.setze(.stueck, "1,234")
            entwurf = e
        default: break
        }
    }

    private func macheEntwurf(aus gelesen: DokumentLeser.GelesenesDokument) -> Entwurf {
        Entwurf(erkannt: DokumentLeser.parse(text: gelesen.text), quelltext: gelesen.text, zeilen: gelesen.zeilen, seiten: gelesen.seiten)
    }

    // MARK: Auswahl

    private var auswahl: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Titel(T("capture.head"))
                Text(T("capture.line")).font(stil.reihe).foregroundStyle(stil.gedaempft).padding(.top, Geraet.klein ? 4 : 7)
                if liest { leseAnzeige } else { wege }
            }
            .fixedSize(horizontal: false, vertical: true)
            .textGrenze()
            .padding(.horizontal, stil.rand)
            .padding(.bottom, 24)
        }
    }

    /// Hauptweg, Rest an Gratis-Belegen und die anderen Wege. Ohne Rest steht vorn, was weiter gratis geht, und jede Zeile sagt, was sie kostet.
    @ViewBuilder
    private var wege: some View {
        if let hinweis {
            Text(hinweis)
                .font(stil.text)
                .foregroundStyle(hinweisIstFehler ? stil.minus : stil.tinte)
                .padding(.top, 12)
        } else {
            SucherBild().frame(maxWidth: .infinity).padding(.top, Geraet.klein ? 12 : 24)
        }
        Group {
            if dokumenteFrei {
                hauptweg {
                    HStack(spacing: 10) {
                        if kamera { Image(systemName: "camera").font(.system(size: 19, weight: .medium)).accessibilityHidden(true) }
                        Text(kamera ? T("capture.camera") : T("capture.photos"))
                    }
                }
            } else {
                Button(T("capture.withplus")) { zeigePaywall = true }.accessibilityIdentifier("mitPlus")
            }
        }
        .buttonStyle(HauptTaste())
        .padding(.top, Geraet.klein ? 12 : 28)
        if !Zugang.plus(core) {
            Text(dokumenteFrei ? T("capture.free.left", Anzahl.text(core.gate.freeScansLeft, "count.slips")) : T("capture.free.none"))
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
                .multilineTextAlignment(.center)
                .nebenbei()
                .frame(maxWidth: .infinity)
                .padding(.top, 9)
        }
        VStack(spacing: 0) {
            if !dokumenteFrei { vonHand }
            if kamera || !dokumenteFrei { fotoWahl { wegInhalt(T("capture.photos")) }.buttonStyle(.plain) }
            wegZeile(T("capture.pdf")) { if pruefeZugang() { zeigeDatei = true } }
            if dokumenteFrei { vonHand }
            Linie()
        }
        .padding(.top, Geraet.klein ? 12 : 20)
        Text(T("capture.tip3"))
            .font(stil.notiz)
            .foregroundStyle(stil.gedaempft)
            .nebenbei()
            .padding(.top, 18)
    }

    private var vonHand: some View {
        Button {
            hinweis = nil
            bestaetigung = nil
            warteschlange = []
            nummer = 1
            gesamt = 1
            entwurf = Entwurf(quelle: .hand)
        } label: {
            wegInhalt(T("capture.manual"), zusatz: dokumenteFrei ? nil : T("capture.gratis"))
        }
        .buttonStyle(.plain)
    }

    /// Auf dem iPhone die Kamera; im Simulator gibt es keine, nur die Bildschirmfotos zeigen den Weg des echten Geräts.
    private var kamera: Bool { VNDocumentCameraViewController.isSupported || Foto.an }

    private var leseAnzeige: some View {
        VStack(spacing: 0) {
            // Genau dort, wo eben noch das Suchbild stand.
            LeseBild(blick: blick).id(leseNummer).massstabKlein().padding(.top, Geraet.klein ? 12 : 24)
            Text(T("capture.reading")).font(stil.abschnitt).foregroundStyle(stil.tinte).padding(.top, 24)
            Text(T("capture.tip3")).font(stil.notiz).foregroundStyle(stil.gedaempft).nebenbei().padding(.top, 12).padding(.horizontal, 18)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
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

    /// `zusatz`: was der Weg kostet; ohne Gratis-Rest steht es an jeder Zeile.
    private func wegInhalt(_ titel: String, zusatz: String? = nil) -> some View {
        let kostet = zusatz ?? (dokumenteFrei ? nil : T("depot.plus"))
        return VStack(spacing: 0) {
            Linie()
            HStack(spacing: 8) {
                FlexZeile(ausrichtung: .center, abstand: 0) {
                    Text(titel).font(stil.reihe).foregroundStyle(stil.tinte).multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    FlexLuecke()
                    if let kostet { Text(kostet).font(stil.zeile).foregroundStyle(stil.gedaempft).fixedSize() }
                }
                Pfeil()
            }
            .frame(minHeight: 51)
        }
        .contentShape(Rectangle())
    }

    private var dokumenteFrei: Bool { core.gate.canScan && !Foto.schalter("shotOhneRest") }

    /// Ohne Plus und ohne freie Dokumente: Bezahlseite statt Lesen.
    private func pruefeZugang() -> Bool {
        if dokumenteFrei { return true }
        zeigePaywall = true
        return false
    }

    // MARK: Lesen

    /// Ein Dokument: was davon im Lesemoment zu sehen ist und wie es gelesen wird.
    private struct Quelle {
        let vorschau: () async -> UIImage?
        let lies: () async -> DokumentLeser.GelesenesDokument

        init(vorschau: @escaping () async -> UIImage?, lies: @escaping () async -> DokumentLeser.GelesenesDokument) {
            self.vorschau = vorschau
            self.lies = lies
        }

        /// Eine Datei, die erst noch geladen wird; geladen wird sie nur einmal.
        init(laden: @escaping () async -> GeteilteDatei?) {
            let ablage = Ablage()
            vorschau = {
                ablage.datei = await laden()
                return ablage.datei?.vorschau()
            }
            lies = { await ablage.datei?.lies() ?? .leer }
        }

        private final class Ablage { var datei: GeteilteDatei? }
    }

    /// Jede Datei ist ein eigenes Dokument (PDF mit allen Seiten oder ein Bild).
    private func liesDateien(_ urls: [URL]) {
        lies(urls.map { url in
            Quelle(laden: {
                let zugriff = url.startAccessingSecurityScopedResource()
                defer { if zugriff { url.stopAccessingSecurityScopedResource() } }
                guard let daten = try? Data(contentsOf: url) else { return nil }
                return GeteilteDatei(daten: daten, istPDF: url.pathExtension.lowercased() == "pdf")
            })
        })
    }

    /// Liest alle gewählten Dokumente nacheinander; die erkannten kommen in eine Reihe zum Prüfen.
    private func lies(_ quellen: [Quelle]) {
        hinweis = nil
        bestaetigung = nil
        blick = nil
        liest = true
        UIAccessibility.post(notification: .announcement, argument: T("capture.reading"))
        Task { @MainActor in
            var erkannte: [Entwurf] = []
            var unlesbar = 0
            var ohneZugang = 0
            var auszuege = 0
            var lueckenhaft = 0
            for quelle in quellen {
                guard core.gate.canScan else { ohneZugang += 1; continue }
                // Bis das Bild da ist, liegt ein weißes Blatt im Rahmen. Das Lesen wartet nicht auf den Zuschnitt.
                blick = nil
                leseNummer += 1
                let nummer = leseNummer
                if let bild = await quelle.vorschau() {
                    Task { @MainActor in
                        let fertig = await Leseblick.blick(bild)
                        if liest, leseNummer == nummer { withAnimation(.easeOut(duration: 0.2)) { blick = fertig } }
                    }
                }
                let gelesen = await quelle.lies()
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
                erkannte.append(macheEntwurf(aus: gelesen))
            }
            liest = false
            blick = nil
            var meldungen: [String] = []
            if unlesbar > 0 {
                meldungen.append(quellen.count == 1 ? T("capture.failed") : T("capture.failed.some", String(unlesbar)))
            }
            if lueckenhaft > 0 { meldungen.append(T("capture.partly")) }
            if auszuege > 0 { meldungen.append(T("capture.statement")) }
            if ohneZugang > 0 { meldungen.append(T("capture.limit.some", String(ohneZugang))) }
            guard !erkannte.isEmpty else {
                hinweisIstFehler = unlesbar > 0 || lueckenhaft > 0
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
    static let breite: CGFloat = 305, hoehe: CGFloat = 196

    var body: some View {
        VStack(spacing: 0) {
            PapierZeile(links: T("field.pieces"), rechts: Beispielbeleg.stueck.eingabe, blass: true)
            PapierZeile(links: T("field.price"), rechts: Beispielbeleg.kurs.geldImmer, blass: true)
            PapierZeile(links: T("field.amount"), rechts: Beispielbeleg.kurswert.geldImmer, markiert: true)
        }
        .padding(.vertical, 10)
        .papier()
        .frame(width: 241)
        .rotationEffect(.degrees(-3))
        .frame(width: Self.breite, height: Self.hoehe)
        .overlay(alignment: .bottom) { BeispielWort().padding(.bottom, 4) }
        .overlay { Sucherecken().stroke(stil.akzent, style: StrokeStyle(lineWidth: 3, lineCap: .round)).padding(1.5) }
        .dynamicTypeSize(.large)
        .massstabKlein()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// „Beispiel“ an jedem gezeigten Beleg, der nicht der eigene ist.
struct BeispielWort: View {
    var body: some View { Text(T("common.example")).font(stil.notiz).foregroundStyle(stil.gedaempft).lineLimit(1).fixedSize() }
}

extension View {
    /// Der Eckrahmen beim Erfassen: auf niedrigen iPhones auf 72 % verkleinert, damit der Hauptknopf ohne Rollen zu sehen ist.
    func massstabKlein() -> some View {
        let m: CGFloat = Geraet.klein ? 0.72 : 1
        return scaleEffect(m).frame(width: SucherBild.breite * m, height: SucherBild.hoehe * m)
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
    /// `nil`, solange kein Tag gelesen oder gewählt ist. Nie das heutige Datum als Vorgabe: Das sähe aus wie gelesen.
    var datum: Date?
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
    /// Eine schon gespeicherte Buchung wird korrigiert.
    private(set) var ausBuchung = false
    /// Was der Leser erkannt hat, und dasselbe aus genau den Zeilen, deren Lage auf der Seite bekannt ist (bei PDFs mit eigenem Text ist das
    /// ein zweites Lesen). Nur wo beide denselben Wert nennen, gibt es eine Fundstelle.
    private var erkannt: ErkannteAbrechnung?
    private var lage: ErkannteAbrechnung?
    /// Felder, die nur offen sind, weil die Summe nicht zum ausmachenden Betrag passt: Geht sie nach einer Eingabe auf, sind sie erledigt.
    private var vomAbgleich: Set<PruefFeld> = []
    private var vorgaben: [PruefFeld: Vorgabe] = [:]

    /// Von der App eingesetzte Zahl. Solange niemand den Text ändert, gilt der Wert selbst und nicht, was sich aus dem Text zurücklesen lässt.
    private struct Vorgabe {
        var text: String
        let wert: Double
        /// Schreibweise mit Tausenderzeichen; beim Bearbeiten steht der Text ohne sie da.
        let gruppiert: String
    }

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
        ausBuchung = true
        art = buchung.art
        datum = buchung.datum
        mitUhrzeit = buchung.mitUhrzeit
        isin = buchung.isin
        name = buchung.name
        self.papierArt = papierArt
        setzeVorgabe(.stueck, buchung.stueck > 0 ? buchung.stueck : nil) { $0.genau }
        setzeVorgabe(.kurs, buchung.kurs > 0 ? buchung.kurs : nil) { $0.feld(2...8) }
        setzeVorgabe(.betrag, buchung.betrag != 0 ? abs(buchung.betrag) : nil) { $0.feld(2...8) }
        setzeVorgabe(.gebuehren, buchung.gebuehren > 0 ? buchung.gebuehren : nil) { $0.feld(2...8) }
        setzeVorgabe(.steuern, buchung.steuern != 0 ? abs(buchung.steuern) : nil) { $0.feld(2...8) }
        steuerGutgeschrieben = buchung.steuern < 0 || buchung.betrag < 0
        setzeVorgabe(.quellensteuer, buchung.quellensteuer > 0 ? buchung.quellensteuer : nil) { $0.feld(2...8) }
        gelesen = mitWert
    }

    init(erkannt: ErkannteAbrechnung, quelltext: String = "", zeilen: [DokumentLeser.GeleseneZeile] = [], seiten: [UIImage] = []) {
        self.quelltext = quelltext
        self.zeilen = zeilen
        self.seiten = seiten
        self.erkannt = erkannt
        quelle = .dokument
        art = erkannt.art ?? .kauf
        datum = erkannt.datum
        isin = erkannt.isin ?? ""
        name = erkannt.name ?? ""
        papierArt = erkannt.papierArt
        setzeVorgabe(.stueck, erkannt.stueck) { $0.genau }
        setzeVorgabe(.kurs, erkannt.kurs.map { ($0 * 10_000).rounded() / 10_000 }) { $0.feld(2...4) }
        setzeVorgabe(.betrag, erkannt.betrag.map(Rechner.runde)) { $0.feld() }
        setzeVorgabe(.gebuehren, erkannt.gebuehren.map(Rechner.runde)) { $0.feld() }
        // Fehlt für eine der Steuern der Kurs, bleibt das Feld leer statt zu klein.
        let steuer = Rechner.runde(erkannt.steuern)
        setzeVorgabe(.steuern, steuer != 0 && !erkannt.ohneKurs.contains(.steuern) ? abs(steuer) : nil) { $0.feld() }
        steuerGutgeschrieben = !steuern.isEmpty && steuer < 0
        setzeVorgabe(.quellensteuer, erkannt.quellensteuer.map(Rechner.runde)) { $0.feld() }
        gelesen = mitWert
        fremdwaehrung = erkannt.fremdwaehrung
        umrechnung = erkannt.umrechnung
        umrechnungUnsicher = erkannt.umrechnungUnsicher
        unsicher = Self.unsichereFelder(erkannt)
        vomAbgleich = Self.nurVomAbgleich(erkannt)
        if !zeilen.isEmpty {
            let texte = zeilen.map { $0.text.trimmingCharacters(in: .whitespaces) }
            lage = texte == DokumentLeser.rohZeilen(quelltext) ? erkannt : DokumentLeser.parse(text: texte.joined(separator: "\n"))
        }
    }

    private mutating func setzeVorgabe(_ feld: PruefFeld, _ wert: Double?, _ schreibe: (Double) -> String) {
        vorgaben[feld] = nil
        guard let wert else { return schreib(feld, "") }
        let neu = schreibe(wert)
        vorgaben[feld] = Vorgabe(text: neu, wert: wert, gruppiert: neu)
        schreib(feld, neu)
    }

    /// Unsicher: Art, Datum oder Kennung fehlt; Betrag aus fremder Währung; Stück/Kurs fehlen; Betrag nur errechnet; bei Kauf/Verkauf passt Stück × Kurs nicht zum Betrag.
    static func unsichereFelder(_ e: ErkannteAbrechnung) -> Set<PruefFeld> {
        var felder: Set<PruefFeld> = []
        let art = e.art ?? .kauf
        if e.art == nil { felder.insert(.art) }
        if e.datum == nil || e.datumUnsicher || (e.datumNebentag && (art == .kauf || art == .verkauf)) { felder.insert(.datum) }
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
        if e.stueckUnsicher { felder.insert(.stueck) }
        if e.gebuehrenUnsicher { felder.insert(.gebuehren) }
        if e.steuernUnsicher && art != .kauf { felder.insert(.steuern) }
        if e.abgleichOffen {
            // Der ausmachende Betrag passt nicht: Was dazwischen steht, wird geprüft statt geraten.
            if art != .ausschuettung || e.gebuehren != nil { felder.insert(.gebuehren) }
            if art != .kauf { felder.insert(.steuern) }
            if e.quellensteuer != nil { felder.insert(.quellensteuer) }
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

    private static func nurVomAbgleich(_ e: ErkannteAbrechnung) -> Set<PruefFeld> {
        var ohne = e
        ohne.abgleichOffen = false
        return unsichereFelder(e).subtracting(unsichereFelder(ohne))
    }

    /// Betrag, Gebühren und Steuern, wie sie jetzt dastehen, gegen den ausmachenden Betrag des Belegs.
    var abgleich: DokumentLeser.Abgleich? {
        guard quelle == .dokument, var e = erkannt else { return nil }
        e.art = art
        let steuer = (zahl(.steuern) ?? 0) * (steuerGutgeschrieben && kannGutschriftSein ? -1 : 1)
        return DokumentLeser.abgleich(e, betrag: zahl(.betrag), gebuehren: zahl(.gebuehren) ?? 0, steuern: steuer, quellensteuer: zahl(.quellensteuer) ?? 0)
    }

    /// Im Feld steht noch die Valuta oder ein anderer Nebentag, gebraucht wird der Handelstag.
    var tagIstNebentag: Bool { erkannt?.datumNebentag == true && (art == .kauf || art == .verkauf) && wieGelesen(.datum) }

    /// Was von den unsicheren Feldern zur gewählten Art gehört: Eine Gebühr oder Steuer braucht weder Stück noch Kurs noch Kennung.
    private var zuPruefen: Set<PruefFeld> {
        var felder = Set(moeglich)
        if art == .gebuehr || art == .steuer { felder.remove(.isin) }
        return unsicher.intersection(felder.union([.art]))
    }

    /// Noch zu bestätigende Felder in Bildschirm-Reihenfolge.
    var offenePruefung: [PruefFeld] {
        let offen = PruefFeld.allCases.filter { zuPruefen.contains($0) && !bestaetigt.contains($0) }
        guard !vomAbgleich.isDisjoint(with: offen), abgleich?.passt == true else { return offen }
        return offen.filter { !vomAbgleich.contains($0) }
    }

    /// Steht in diesem Feld nichts, was man bestätigen könnte?
    func istLeer(_ feld: PruefFeld) -> Bool {
        switch feld {
        case .art: return erkannt != nil && erkannt?.art == nil && !bestaetigt.contains(.art)
        case .datum: return datum == nil
        default: return text(feld).trimmingCharacters(in: .whitespaces).isEmpty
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

    private mutating func schreib(_ feld: PruefFeld, _ neu: String) {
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
    }

    /// Eine Eingabe in ein unsicheres Feld gilt als Bestätigung, ein geleertes Feld ist wieder offen.
    mutating func setze(_ feld: PruefFeld, _ neu: String) {
        guard feld != .art, feld != .datum, neu != text(feld) else { return }
        schreib(feld, neu)
        guard unsicher.contains(feld) else { return }
        if neu.trimmingCharacters(in: .whitespaces).isEmpty { bestaetigt.remove(feld) } else { bestaetigt.insert(feld) }
    }

    /// „Keine Gebühren“, „Keine Steuern“: Auf dem Beleg steht keine Gebühr oder Steuer. Eingetragen wird 0. Steht dort eine in fremder Währung ohne Kurs, geht das nicht.
    func kannEntfallen(_ feld: PruefFeld) -> Bool { [.gebuehren, .steuern, .quellensteuer].contains(feld) && erkannt?.ohneKurs.contains(feld) != true }

    mutating func keine(_ feld: PruefFeld) {
        guard kannEntfallen(feld) else { return }
        setze(feld, 0.0.feld())
    }

    mutating func waehle(datum neu: Date) {
        datum = neu
        bestaetigt.insert(.datum)
    }

    /// War die Art nicht zu lesen, entscheidet erst diese Wahl, welcher Betrag des Belegs gilt und was noch zu prüfen ist.
    mutating func waehle(art neu: BuchungsArt) {
        art = neu
        bestaetigt.insert(.art)
        guard var e = erkannt else { return }
        guard e.art == nil else {
            // Als Kauf oder Verkauf berichtigt: Jetzt zählt der Handelstag, nicht mehr der gelesene Zahltag.
            if tagIstNebentag { unsicher.insert(.datum) }
            return
        }
        e.art = neu
        e.abgleichOffen = DokumentLeser.abgleich(e)?.passt == false
        lage?.art = neu
        if !unsicher.contains(.betrag) || !bestaetigt.contains(.betrag) {
            setzeVorgabe(.betrag, e.betrag.map(Rechner.runde)) { $0.feld() }
            if e.betrag != nil { gelesen.insert(.betrag) }
        }
        unsicher = Self.unsichereFelder(e).union([.art])
        vomAbgleich = Self.nurVomAbgleich(e)
    }

    // MARK: Zahlen

    /// Zahl eines Felds. Eine unveränderte Vorgabe wird nicht neu gelesen, damit sie sich nie von selbst ändert.
    func zahl(_ feld: PruefFeld) -> Double? {
        let t = text(feld)
        if let v = vorgaben[feld], v.text == t { return v.wert }
        return Eingabe.zahl(t, stellen: feld.stellen)
    }

    /// Zwei Lesarten einer getippten Zahl, wenn Sprache der App und Tastatur sie verschieden schreiben: Dann entscheidet der Nutzer.
    func deutungen(_ feld: PruefFeld) -> [Double] {
        guard feld.istZahl, vorgaben[feld]?.text != text(feld) else { return [] }
        return Eingabe.deutungen(text(feld), stellen: feld.stellen)
    }

    /// Beim Antippen verschwinden die Tausenderzeichen, danach stehen sie wieder da. An Wert und Bestätigung ändert das nichts.
    mutating func bearbeite(_ feld: PruefFeld, an: Bool) {
        guard var v = vorgaben[feld], v.text == text(feld) else { return }
        v.text = an ? Eingabe.ungruppiert(v.gruppiert) : v.gruppiert
        vorgaben[feld] = v
        schreib(feld, v.text)
    }

    /// Kurs aus Kurswert und Stückzahl, wenn er auf dem Beleg nicht zu lesen war und die Rechnung auf den Cent aufgeht.
    var kursVorschlag: Double? {
        guard offenePruefung.contains(.kurs), istLeer(.kurs), !offenePruefung.contains(.betrag), !offenePruefung.contains(.stueck),
              let b = zahl(.betrag), let st = zahl(.stueck), b > 0, st > 0 else { return nil }
        let k = (b / st * 10_000).rounded() / 10_000
        return abs(Rechner.runde(k * st) - b) < 0.005 ? k : nil
    }

    /// Ein Wert, der sich aus den übrigen Angaben des Belegs ergibt, mit seiner Rechnung: der Kurs aus Kurswert und Stück, beim Kauf die
    /// Gebühr aus ausmachendem Betrag und Kurswert. Eingesetzt wird er nur mit einem Tipp.
    func vorschlag(_ feld: PruefFeld) -> (rechnung: String, wert: Double)? {
        switch feld {
        case .kurs:
            guard let k = kursVorschlag, let b = zahl(.betrag), let st = zahl(.stueck) else { return nil }
            return (b.geldImmer + " ÷ " + st.eingabe, k)
        case .gebuehren:
            // Bei einer Anleihe können im Rest Stückzinsen stecken: nichts vorschlagen, was keine Gebühr ist.
            guard art == .kauf, fremdwaehrung == nil, erkannt?.stueckzinsen != true, offenePruefung.contains(.gebuehren), istLeer(.gebuehren), !offenePruefung.contains(.betrag),
                  let a = abgleich, let b = zahl(.betrag) else { return nil }
            let rest = Rechner.runde(a.beleg - b)
            guard rest > 0 else { return nil }
            return (a.beleg.geldImmer + " − " + b.geldImmer, rest)
        default: return nil
        }
    }

    private var mitWert: Set<PruefFeld> { Set(PruefFeld.allCases.filter { !text($0).isEmpty }) }

    // MARK: Aufteilung der Prüfseite

    /// Zuoberst alles, was beim Lesen unsicher war. Die Zeilen bleiben auch nach dem Bestätigen dort, damit nichts springt.
    var unsichereFelder: [PruefFeld] { PruefFeld.allCases.filter { zuPruefen.contains($0) } }

    /// Was zu dieser Art der Buchung gehört. Nur das wird auch gespeichert: Nichts zählt mit, was nicht zu sehen ist.
    private var moeglich: [PruefFeld] {
        var felder: [PruefFeld] = [.name, .isin, .datum]
        switch art {
        case .kauf, .verkauf, .kapitalmassnahme:
            felder += [.stueck, .kurs, .betrag, .gebuehren, .steuern]
            if gelesen.contains(.quellensteuer) { felder.append(.quellensteuer) }
        case .ausschuettung:
            felder += [.stueck, .kurs, .betrag, .gebuehren, .steuern, .quellensteuer]
        case .gebuehr, .steuer:
            felder.append(.betrag)
            // Eine früher gespeicherte Buchung behält beim Korrigieren jede Angabe.
            if ausBuchung { felder += PruefFeld.allCases.filter { $0.istZahl && $0 != .betrag && gelesen.contains($0) } }
        }
        return felder
    }

    /// Das Blatt: bei einem Beleg das, was auf ihm steht; von Hand auch Buchung und Kennung, zuerst, was zum Speichern nötig ist.
    var hauptfelder: [PruefFeld] {
        let hand = quelle == .hand
        // Den Kurswert rechnet die App von Hand selbst aus; er steht unter dem Blatt.
        let gerechnet = hand && (art == .kauf || art == .verkauf) && !gelesen.contains(.betrag)
        let reihenfolge: [PruefFeld] = [.isin, .stueck, .datum, .kurs, .betrag, .gebuehren, .steuern, .quellensteuer, .name]
        let alle = hand ? reihenfolge.filter { moeglich.contains($0) } : moeglich
        let felder = alle.filter { feld in
            switch feld {
            case .isin: return hand
            case .betrag: return !gerechnet
            case .gebuehren: return art == .kauf || art == .verkauf || gelesen.contains(feld)
            case .steuern: return art == .verkauf || art == .ausschuettung || gelesen.contains(feld)
            case .quellensteuer: return gelesen.contains(feld)
            default: return true
            }
        }
        return ((hand ? [.art] : []) + felder).filter { !zuPruefen.contains($0) }
    }

    var weitereFelder: [PruefFeld] {
        let oben = Set(hauptfelder).union(zuPruefen)
        return ([.art] + moeglich).filter { !oben.contains($0) }
    }

    /// Von Hand: Ist schon etwas eingetragen, das sich verwerfen ließe?
    var begonnen: Bool { quelle == .dokument || datum != nil || art != .kauf || !mitWert.isEmpty }

    /// Gutgeschrieben wird Steuer beim Verkauf mit Verlust oder als eigene Steuerbuchung.
    var kannGutschriftSein: Bool { art == .verkauf || art == .steuer }

    /// Rechenprobe bei Kauf/Verkauf: Stück × Kurs gegen den Betrag der Abrechnung (mit oder ohne Gebühren). Von Hand ergibt sie den Kurswert.
    var rechenprobe: (passt: Bool, text: String)? {
        guard art == .kauf || art == .verkauf, let st = zahl(.stueck), let k = zahl(.kurs), st > 0, k > 0,
              deutungen(.stueck).isEmpty, deutungen(.kurs).isEmpty else { return nil }
        let kurswert = Rechner.runde(st * k), rechnung = st.eingabe + " × " + k.kursGenau + " = " + kurswert.geldImmer
        guard let b = zahl(.betrag), b > 0 else { return quelle == .hand && istLeer(.betrag) ? (true, rechnung) : nil }
        let g = zahl(.gebuehren) ?? 0
        let passt = [b, b - g, b + g].contains { abs($0 - kurswert) <= 0.05 }
        return (passt, passt ? rechnung : T(quelle == .hand ? "check.math.entered" : "check.math.off", kurswert.geldImmer, b.geldImmer))
    }

    /// Nicht zu lesen oder nicht eindeutig: Beides sperrt das Speichern.
    func unlesbar(_ feld: PruefFeld) -> Bool { feld.istZahl && !istLeer(feld) && (zahl(feld) == nil || !deutungen(feld).isEmpty) }

    /// Pflichtangaben, die noch fehlen, und Zahlen, die sich nicht lesen lassen.
    var fehlend: [PruefFeld] {
        let b = buchung, ohneName = name.trimmingCharacters(in: .whitespaces).isEmpty
        var felder: [PruefFeld] = []
        if art.bewegtStuecke {
            if b.isin.isEmpty { felder.append(.isin) }
            // Kapitalmaßnahme: Bestand danach darf 0 sein (Ausbuchung), muss aber eingetragen sein.
            if art == .kapitalmassnahme ? zahl(.stueck) == nil : b.stueck <= 0 { felder.append(.stueck) }
        } else {
            if b.isin.isEmpty, ohneName { felder.append(.name) }
            if b.betrag == 0 { felder.append(.betrag) }
        }
        if datum == nil { felder.append(.datum) }
        return felder + moeglich.filter { unlesbar($0) && !felder.contains($0) }
    }

    /// Satz über „Speichern“, solange es noch nicht geht: zuerst, was fehlt, dann, was nur noch zu bestätigen ist.
    var wasFehlt: String? {
        func liste(_ felder: [PruefFeld]) -> String { felder.map { titel($0) }.joined(separator: ", ") }
        let leer = offenePruefung.filter { istLeer($0) }
        let fehlt = leer + fehlend.filter { !leer.contains($0) }
        if !fehlt.isEmpty { return T("capture.needed", liste(fehlt)) }
        return offenePruefung.isEmpty ? nil : T("confirm.left", liste(offenePruefung))
    }

    func titel(_ feld: PruefFeld) -> String {
        switch feld {
        case .art: return T("field.kind")
        case .datum: return T(art == .kauf || art == .verkauf ? "field.date.trade" : art == .ausschuettung ? "field.date.pay" : "field.date")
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

    // MARK: Fundstellen

    /// Die Zeile des Dokuments, aus der ein Wert gelesen wurde.
    func originalZeile(_ feld: PruefFeld) -> String? {
        let texte = DokumentLeser.rohZeilen(quelltext)
        guard let nummer = erkannt?.fundstelle(feld).first, texte.indices.contains(nummer) else { return nil }
        return texte[nummer]
    }

    /// Bildausschnitt der Originalzeile aus dem Foto/PDF (nur im Speicher). Nil bei Handeingabe oder wenn die Zeile fehlt.
    func originalAusschnitt(_ feld: PruefFeld) -> UIImage? {
        belegStelle(feld).flatMap { DokumentLeser.ausschnitt($0, seiten: seiten) }
    }

    /// Alle Zeilen auf der Seite, aus denen der Wert dieses Felds gelesen wurde (bei Summen mehrere). Gesucht wird hier nichts: Kennt der Leser
    /// die Stelle nicht, bleibt die Liste leer, und es gibt keinen Marker.
    func belegStellen(_ feld: PruefFeld) -> [DokumentLeser.GeleseneZeile] {
        guard let erkannt, let lage, Self.gleich(feld, erkannt, lage) else { return [] }
        let nummern = lage.fundstelle(feld)
        return nummern.allSatisfy { zeilen.indices.contains($0) } ? nummern.map { zeilen[$0] } : []
    }

    func belegStelle(_ feld: PruefFeld) -> DokumentLeser.GeleseneZeile? { belegStellen(feld).first }

    private static func gleich(_ feld: PruefFeld, _ a: ErkannteAbrechnung, _ b: ErkannteAbrechnung) -> Bool {
        switch feld {
        case .art: return a.art == b.art || a.art == nil
        case .name: return a.name == b.name
        case .datum: return a.datum == b.datum
        case .isin: return a.isin == b.isin
        case .stueck: return a.stueck == b.stueck
        case .kurs: return a.kurs == b.kurs
        case .betrag:
            // War die Art nicht zu lesen, trägt `lage` schon die gewählte.
            var a = a
            a.art = a.art ?? b.art
            return a.betrag == b.betrag
        case .gebuehren: return a.gebuehren == b.gebuehren
        case .steuern: return a.steuern == b.steuern
        case .quellensteuer: return a.quellensteuer == b.quellensteuer
        }
    }

    /// Steht im Feld noch genau das, was auf dem Beleg gelesen wurde?
    func wieGelesen(_ feld: PruefFeld) -> Bool {
        guard let erkannt else { return false }
        switch feld {
        case .art: return erkannt.art == art
        case .datum:
            guard let datum, let tag = erkannt.datum else { return false }
            return Calendar.current.isDate(datum, inSameDayAs: tag)
        case .name: return !name.isEmpty && name == erkannt.name
        case .isin: return !isin.isEmpty && isin == erkannt.isin
        default:
            guard let v = vorgaben[feld], let wert = zahl(feld) else { return false }
            return wert == v.wert
        }
    }

    /// Woher das Band zum gewählten Feld kommt: die Zeilen, aus denen der Wert gelesen wurde, oder bei einem offenen, leeren Feld die Zeile, die es
    /// beschriftet und deren Wert nicht zu lesen war. Leer, wenn es keine eindeutige Stelle gibt: Dann verbindet kein Band.
    func bandStellen(_ feld: PruefFeld) -> [DokumentLeser.GeleseneZeile] {
        if wieGelesen(feld), !belegStellen(feld).isEmpty { return belegStellen(feld) }
        guard istLeer(feld), offenePruefung.contains(feld) else { return [] }
        return beschrifteteZeile(feld).map { [$0] } ?? []
    }

    /// Für die Lage des Ausschnitts und für den Marker eines offenen, leeren Felds: die Zeile, in der ein nicht gelesener Wert stehen müsste, wenn es genau eine gibt.
    func beschrifteteZeile(_ feld: PruefFeld) -> DokumentLeser.GeleseneZeile? {
        let wort: String
        switch feld {
        case .datum: wort = "schlu(?:ss|ß)tag|handelstag|handelsdatum|ausführung(?:stag|sdatum)?\\b|zahltag"
        case .stueck: wort = "stück|stk|nominale|anzahl"
        case .kurs: wort = "(?:ausführungs)?kurs\\b"
        case .betrag: wort = art == .ausschuettung ? "brutto" : "kurswert"
        case .gebuehren: wort = "provision|\\w*gebühr|\\w*entgelt"
        case .steuern: wort = "(?:kapitalertrags?steuer|kest|kapest)\\b"
        case .isin: wort = "isin"
        default: return nil
        }
        let treffer = zeilen.filter { $0.text.trimmingCharacters(in: .whitespaces).lowercased().range(of: "^(?:" + wort + ")", options: .regularExpression) != nil }
        return treffer.count == 1 ? treffer[0] : nil
    }

    /// Der Bereich, in dem die gelesenen Angaben stehen (normiert wie die Zeilen); sonst der ganze Text der Seite.
    func belegBereich(seite: Int) -> CGRect {
        let stellen = PruefFeld.allCases.flatMap { belegStellen($0) }.filter { $0.seite == seite }
        let rahmen = (stellen.isEmpty ? zeilen.filter { $0.seite == seite } : stellen).map(\.rahmen)
        return rahmen.dropFirst().reduce(rahmen.first ?? CGRect(x: 0, y: 0, width: 1, height: 1)) { $0.union($1) }
    }

    /// Was gespeichert wird. Ohne Datum lässt sich nichts speichern (`fehlend`); der Tag hier ist dann nur ein Platzhalter.
    var buchung: BuchungsDaten {
        let sichtbar = Set(moeglich)
        func wert(_ feld: PruefFeld) -> Double { sichtbar.contains(feld) ? zahl(feld) ?? 0 : 0 }
        let st = wert(.stueck), k = wert(.kurs)
        let b = istLeer(.betrag) ? Rechner.runde(st * k) : wert(.betrag)
        let vorzeichen: Double = steuerGutgeschrieben && kannGutschriftSein ? -1 : 1
        return BuchungsDaten(datum: datum ?? .distantPast, art: art, isin: isin.trimmingCharacters(in: .whitespaces).uppercased(), stueck: st, kurs: k,
                             betrag: art == .steuer ? vorzeichen * b : b, gebuehren: wert(.gebuehren),
                             steuern: (art == .steuer ? 1 : vorzeichen) * wert(.steuern),
                             quellensteuer: wert(.quellensteuer), mitUhrzeit: mitUhrzeit)
    }

    var kannSpeichern: Bool { fehlend.isEmpty }
}

/// Felder, die einzeln bestätigt werden können.
enum PruefFeld: String, CaseIterable, Hashable {
    case art, name, datum, isin, stueck, kurs, betrag, gebuehren, steuern, quellensteuer

    var istZahl: Bool { self == .stueck || istGeld }
    /// Trägt im Blatt ein Währungszeichen.
    var istGeld: Bool { [.kurs, .betrag, .gebuehren, .steuern, .quellensteuer].contains(self) }
    /// Nachkommastellen, die hier vorkommen: Geldbeträge haben zwei, Stück und Kurs bis zu acht.
    var stellen: Int { istGeld && self != .kurs ? 2 : 8 }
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
