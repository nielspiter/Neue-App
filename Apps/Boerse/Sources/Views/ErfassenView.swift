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
                lies([{ await DokumentLeser.text(aus: bilder) }])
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
                { () async -> String in
                    guard let daten = try? await item.loadTransferable(type: Data.self), let bild = UIImage(data: daten) else { return "" }
                    return await DokumentLeser.text(aus: [bild])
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
            { () async -> String in
                let zugriff = url.startAccessingSecurityScopedResource()
                defer { if zugriff { url.stopAccessingSecurityScopedResource() } }
                if url.pathExtension.lowercased() == "pdf" {
                    return await DokumentLeser.text(ausPDF: url)
                }
                guard let daten = try? Data(contentsOf: url), let bild = UIImage(data: daten) else { return "" }
                return await DokumentLeser.text(aus: [bild])
            }
        })
    }

    /// Liest alle gewählten Dokumente nacheinander; die erkannten kommen in eine Reihe zum Prüfen.
    private func lies(_ quellen: [() async -> String]) {
        hinweis = nil
        bestaetigung = nil
        liest = true
        Task { @MainActor in
            var erkannte: [Entwurf] = []
            var unlesbar = 0
            var ohneZugang = 0
            for quelle in quellen {
                guard core.gate.canScan else { ohneZugang += 1; continue }
                let erkannt = DokumentLeser.parse(text: await quelle())
                if erkannt.anzahlFelder < 2 {
                    unlesbar += 1
                    continue
                }
                core.gate.recordSuccessfulScan()
                erkannte.append(Entwurf(erkannt: erkannt))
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

    init(quelle: Erfassung) {
        self.quelle = quelle
    }

    init(erkannt: ErkannteAbrechnung) {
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
                feld(T("field.isin"), text: $entwurf.isin, tastatur: .asciiCapable)
                feld(T("field.name"), text: $entwurf.name, tastatur: .default)
                Picker(T("position.type"), selection: $entwurf.papierArt) {
                    ForEach(PapierArt.allCases) { art in
                        Text(art.titel).tag(art)
                    }
                }
            }
            Section {
                if massnahme {
                    feld(T("field.pieces.after"), text: $entwurf.stueck, tastatur: .decimalPad)
                    feld(T("field.price.optional"), text: $entwurf.kurs, tastatur: .decimalPad)
                    feld(T("field.cost.in"), text: $entwurf.betrag, tastatur: .decimalPad)
                } else {
                    feld(T("field.pieces"), text: $entwurf.stueck, tastatur: .decimalPad)
                    feld(entwurf.art == .ausschuettung ? T("field.pershare") : T("field.price"), text: $entwurf.kurs, tastatur: .decimalPad)
                    feld(entwurf.art == .ausschuettung ? T("field.gross") : T("field.amount"), text: $entwurf.betrag, tastatur: .decimalPad)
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
                        .disabled(!entwurf.kannSpeichern)
                } else {
                    Button(T("common.save")) { onSpeichern(entwurf, false) }
                        .disabled(!entwurf.kannSpeichern)
                    if entwurf.quelle == .hand {
                        Button(T("capture.save.next")) { onSpeichern(entwurf, true) }
                            .disabled(!entwurf.kannSpeichern)
                    }
                }
                Button(nochOffen > 0 ? T("capture.skip") : T("capture.discard"), role: .destructive, action: onVerwerfen)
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

    private func feld(_ titel: String, text: Binding<String>, tastatur: UIKeyboardType) -> some View {
        HStack {
            Text(titel).foregroundStyle(stil.gedaempft)
            if entwurf.quelle == .dokument {
                if text.wrappedValue.trimmingCharacters(in: .whitespaces).isEmpty {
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
            TextField(titel, text: text)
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
