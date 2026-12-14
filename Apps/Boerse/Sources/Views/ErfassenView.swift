import SwiftUI
import UIKit
import SwiftData
import PhotosUI
import UniformTypeIdentifiers
import VisionKit
import PhotoCore

/// Erfassen: Dokument fotografieren, aus Fotos oder als PDF wählen, oder von Hand eingeben.
/// Die erkannten Felder stehen als bearbeitbare Zeilen da; gespeichert wird erst nach Prüfung.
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
    @State private var fotoAuswahl: PhotosPickerItem?
    @State private var zeigePaywall = false

    var body: some View {
        NavigationStack {
            Group {
                if let entwurf = Binding($entwurf) {
                    EntwurfFormular(entwurf: entwurf, onSpeichern: speichern, onVerwerfen: { self.entwurf = nil })
                } else {
                    auswahl
                }
            }
            .papierGrund()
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
                lies { await DokumentLeser.text(aus: bilder) }
            }
            .ignoresSafeArea()
        }
        .fileImporter(isPresented: $zeigeDatei, allowedContentTypes: [.pdf, .image]) { ergebnis in
            if case let .success(url) = ergebnis { liesDatei(url) }
        }
        .onChange(of: fotoAuswahl) { _, neu in
            guard let neu else { return }
            fotoAuswahl = nil
            lies {
                guard let daten = try? await neu.loadTransferable(type: Data.self), let bild = UIImage(data: daten) else { return "" }
                return await DokumentLeser.text(aus: [bild])
            }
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
                        PhotosPicker(selection: $fotoAuswahl, matching: .images) {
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

    private func liesDatei(_ url: URL) {
        lies {
            let zugriff = url.startAccessingSecurityScopedResource()
            defer { if zugriff { url.stopAccessingSecurityScopedResource() } }
            if url.pathExtension.lowercased() == "pdf" {
                return await DokumentLeser.text(ausPDF: url)
            }
            guard let daten = try? Data(contentsOf: url), let bild = UIImage(data: daten) else { return "" }
            return await DokumentLeser.text(aus: [bild])
        }
    }

    private func lies(_ quelle: @escaping () async -> String) {
        hinweis = nil
        liest = true
        Task { @MainActor in
            let text = await quelle()
            let erkannt = DokumentLeser.parse(text: text)
            liest = false
            if erkannt.anzahlFelder < 2 {
                hinweis = T("capture.failed")
                return
            }
            core.gate.recordSuccessfulScan()
            entwurf = Entwurf(erkannt: erkannt)
        }
    }

    // MARK: Speichern

    private func speichern(_ fertig: Entwurf) {
        let neu = !positionen.contains { $0.isin.uppercased() == fertig.isin.uppercased() }
        let darf = Zugang.plus(core) || !neu || positionen.count < AppRecipe.gratisPositionen
        let gespeichert = Verbuchung.speichere(fertig.buchung, name: fertig.name, papierArt: fertig.papierArt, quelle: fertig.quelle,
                                              positionen: positionen, darfNeuePosition: darf, in: context)
        if gespeichert {
            core.notePositiveMoment()
            entwurf = nil
            onClose()
        } else {
            zeigePaywall = true
        }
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
        if art.bewegtStuecke { return kennung && !b.isin.isEmpty && b.stueck > 0 }
        return kennung && b.betrag > 0
    }
}

/// Erkannte Felder als Zeilen zum Prüfen und Korrigieren.
struct EntwurfFormular: View {
    @Binding var entwurf: Entwurf
    let onSpeichern: (Entwurf) -> Void
    let onVerwerfen: () -> Void

    var body: some View {
        Form {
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
                feld(T("field.pieces"), text: $entwurf.stueck, tastatur: .decimalPad)
                feld(entwurf.art == .ausschuettung ? T("field.pershare") : T("field.price"), text: $entwurf.kurs, tastatur: .decimalPad)
                feld(entwurf.art == .ausschuettung ? T("field.gross") : T("field.amount"), text: $entwurf.betrag, tastatur: .decimalPad)
                feld(T("field.fees"), text: $entwurf.gebuehren, tastatur: .decimalPad)
                feld(T("field.taxes"), text: $entwurf.steuern, tastatur: .decimalPad)
            }
            Section {
                Button(T("common.save")) { onSpeichern(entwurf) }
                    .disabled(!entwurf.kannSpeichern)
                Button(T("capture.discard"), role: .destructive, action: onVerwerfen)
            }
        }
        .scrollContentBackground(.hidden)
    }

    private func feld(_ titel: String, text: Binding<String>, tastatur: UIKeyboardType) -> some View {
        HStack {
            Text(titel).foregroundStyle(stil.gedaempft)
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
