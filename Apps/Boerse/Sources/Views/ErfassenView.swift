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
            .navigationTitle(T("capture.title"))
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
        .fullScreenCover(isPresented: $zeigePaywall) {
            PaywallView(content: core.paywall) { zeigePaywall = false }
                .environment(\.theme, core.config.theme)
                .environment(core)
        }
    }

    // MARK: Auswahl

    private var auswahl: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: stil.abstandAbschnitt) {
                Text(T("capture.intro"))
                    .font(stil.text)
                    .foregroundStyle(stil.tinte)
                if liest {
                    HStack(spacing: 12) {
                        ProgressView()
                        Text(T("capture.reading")).font(stil.text).foregroundStyle(stil.gedaempft)
                    }
                    .depotKarte()
                }
                if let hinweis {
                    Text(hinweis)
                        .font(stil.text)
                        .foregroundStyle(stil.minus)
                        .depotKarte()
                }
                VStack(spacing: 12) {
                    if VNDocumentCameraViewController.isSupported {
                        Button {
                            if pruefeZugang() { zeigeKamera = true }
                        } label: {
                            Label(T("capture.camera"), systemImage: "doc.viewfinder")
                        }
                        .buttonStyle(HauptTaste())
                    }
                    if dokumenteFrei {
                        PhotosPicker(selection: $fotoAuswahl, maxSelectionCount: 20, matching: .images) {
                            Label(T("capture.photos"), systemImage: "photo")
                        }
                        .buttonStyle(NebenTaste())
                    } else {
                        Button { zeigePaywall = true } label: {
                            Label(T("capture.photos"), systemImage: "photo")
                        }
                        .buttonStyle(NebenTaste())
                    }
                    Button {
                        if pruefeZugang() { zeigeDatei = true }
                    } label: {
                        Label(T("capture.pdf"), systemImage: "doc")
                    }
                    .buttonStyle(NebenTaste())
                    Button {
                        hinweis = nil
                        bestaetigung = nil
                        warteschlange = []
                        nummer = 1
                        gesamt = 1
                        entwurf = Entwurf(quelle: .hand)
                    } label: {
                        Label(T("capture.manual"), systemImage: "pencil")
                    }
                    .buttonStyle(NebenTaste())
                }
                .disabled(liest)
                if !core.purchases.hasAccess {
                    Text(T("capture.free.left", String(core.gate.freeScansLeft)))
                        .font(stil.notiz)
                        .foregroundStyle(stil.gedaempft)
                }
                VStack(alignment: .leading, spacing: 8) {
                    Marke(T("capture.tips"))
                    Label(T("capture.tip1"), systemImage: "sun.max")
                    Label(T("capture.tip2"), systemImage: "doc.on.doc")
                    Label(T("capture.tip3"), systemImage: "iphone")
                }
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
                .depotKarte()
            }
            .padding(stil.rand)
        }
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
            for quelle in quellen {
                guard core.gate.canScan else { ohneZugang += 1; continue }
                let gelesen = await quelle()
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
        let neu = !positionen.contains { $0.isin.uppercased() == fertig.isin.uppercased() }
        let darf = Zugang.plus(core) || !neu || positionen.count < AppRecipe.gratisPositionen
        let gespeichert = Verbuchung.speichere(fertig.buchung, name: fertig.name, papierArt: fertig.papierArt, quelle: fertig.quelle,
                                              positionen: positionen, darfNeuePosition: darf, in: context)
        guard gespeichert else {
            zeigePaywall = true
            return
        }
        core.notePositiveMoment()
        let titel = fertig.name.isEmpty ? fertig.isin : fertig.name
        bestaetigung = T("capture.saved", fertig.art.titel + " · " + titel)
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

    init(quelle: Erfassung) {
        self.quelle = quelle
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
        stueck = erkannt.stueck?.eingabe ?? ""
        kurs = erkannt.kurs?.eingabe ?? ""
        betrag = erkannt.betrag?.eingabe ?? ""
        gebuehren = erkannt.gebuehren?.eingabe ?? ""
        steuern = erkannt.steuern > 0 ? erkannt.steuern.eingabe : ""
        unsicher = Self.unsichereFelder(erkannt)
    }

    /// Unsicher: Kennung fehlt; Stück/Kurs fehlen; Betrag nur errechnet; bei Kauf/Verkauf passt Stück × Kurs nicht zum Betrag.
    static func unsichereFelder(_ e: ErkannteAbrechnung) -> Set<PruefFeld> {
        var felder: Set<PruefFeld> = []
        let art = e.art ?? .kauf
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
        return felder
    }

    /// Noch zu bestätigende Felder in Bildschirm-Reihenfolge.
    var offenePruefung: [PruefFeld] {
        PruefFeld.allCases.filter { unsicher.contains($0) && !bestaetigt.contains($0) }
    }

    func wert(_ feld: PruefFeld) -> String {
        switch feld {
        case .isin: return isin
        case .stueck: return stueck
        case .kurs: return kurs
        case .betrag: return betrag
        }
    }

    func titel(_ feld: PruefFeld) -> String {
        switch feld {
        case .isin: return T("field.isin")
        case .stueck: return art == .kapitalmassnahme ? T("field.pieces.after") : T("field.pieces")
        case .kurs: return art == .ausschuettung ? T("field.pershare") : T("field.price")
        case .betrag: return art == .ausschuettung ? T("field.gross") : T("field.amount")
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
        if feld != .isin, let zahl = DokumentLeser.zahl(inhalt), zahl > 0,
           let index = zeilen.firstIndex(where: { DokumentLeser.zahlen(in: $0).contains { abs($0 - zahl) < 0.005 } }) {
            return index
        }
        let stichworte: [String]
        switch feld {
        case .isin: stichworte = ["isin", "wkn"]
        case .stueck: stichworte = ["stück", "stk", "anteile", "nominale"]
        case .kurs: stichworte = ["kurs", "preis", "pro stück", "je stück"]
        case .betrag: stichworte = ["kurswert", "brutto", "betrag"]
        }
        return zeilen.firstIndex { zeile in stichworte.contains { zeile.lowercased().contains($0) } }
    }

    var buchung: BuchungsDaten {
        let st = DokumentLeser.zahl(stueck) ?? 0
        let k = DokumentLeser.zahl(kurs) ?? 0
        let b = DokumentLeser.zahl(betrag) ?? Rechner.runde(st * k)
        return BuchungsDaten(datum: datum, art: art, isin: isin.trimmingCharacters(in: .whitespaces).uppercased(), stueck: st, kurs: k,
                             betrag: b, gebuehren: DokumentLeser.zahl(gebuehren) ?? 0, steuern: DokumentLeser.zahl(steuern) ?? 0)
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
    case isin, stueck, kurs, betrag
}

/// Erkannte Felder als Zeilen zum Prüfen und Korrigieren.
struct EntwurfFormular: View {
    @Binding var entwurf: Entwurf
    var fortschritt: String? = nil
    var nochOffen = 0
    var bestaetigung: String? = nil
    let onSpeichern: (Entwurf, Bool) -> Void
    let onVerwerfen: () -> Void

    /// Gebühren, Steuern und Uhrzeit sind bei der Handeingabe eingeklappt; bei erkannten Werten offen.
    @State private var mehrOffen = false

    private var zusatzOffen: Binding<Bool> {
        Binding(get: { mehrOffen || (entwurf.quelle == .dokument && !(entwurf.gebuehren.isEmpty && entwurf.steuern.isEmpty)) },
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
                Picker(T("field.kind"), selection: $entwurf.art) {
                    ForEach(BuchungsArt.allCases) { art in
                        Text(art.titel).tag(art)
                    }
                }
                DatePicker(T("field.date"), selection: $entwurf.datum, displayedComponents: .date)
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
                    feld(T("field.fees"), text: $entwurf.gebuehren, tastatur: .decimalPad)
                    feld(T("field.taxes"), text: $entwurf.steuern, tastatur: .decimalPad)
                    DatePicker(T("field.time"), selection: $entwurf.datum, displayedComponents: .hourAndMinute)
                }
            } footer: {
                if massnahme { Text(T("capture.corporate.footer")) }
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
                    if entwurf.quelle == .hand {
                        Button(T("capture.save.next")) { onSpeichern(entwurf, true) }
                            .disabled(!darfSpeichern)
                    }
                }
                Button(nochOffen > 0 ? T("capture.skip") : T("capture.discard"), role: .destructive, action: onVerwerfen)
            } footer: {
                if !entwurf.offenePruefung.isEmpty {
                    Text(T("confirm.left", String(entwurf.offenePruefung.count)))
                }
            }
        }
        .scrollContentBackground(.hidden)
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
                            .lineLimit(3)
                            .padding(10)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(stil.karte, in: RoundedRectangle(cornerRadius: stil.radiusKlein, style: .continuous))
                    }
                    .accessibilityElement(children: .combine)
                }
                Text(wert.isEmpty ? T("confirm.enter") : T("confirm.hint"))
                    .font(stil.notiz)
                    .foregroundStyle(stil.gedaempft)
                    .fixedSize(horizontal: false, vertical: true)
                if !wert.isEmpty {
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
        return HStack {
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
            Spacer(minLength: 12)
            TextField(titel, text: bestaetigend(text, pruef))
                .keyboardType(tastatur)
                .multilineTextAlignment(.trailing)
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
