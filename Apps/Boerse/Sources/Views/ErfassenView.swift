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
    /// Dateien, die aus einer anderen App an Belego geteilt wurden: werden sofort gelesen.
    var geteilt: [GeteilteDatei] = []
    /// Was über eine geteilte Datei zu sagen ist, während diese Seite offen ist.
    var meldung: Binding<Eingangsmeldung?> = .constant(nil)
    /// Liegt hier etwas, das beim Schließen verloren ginge? `RootView` schließt die Seite dann nicht für eine geteilte Datei.
    var onOffen: (Bool) -> Void = { _ in }
    let onClose: () -> Void

    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query private var positionen: [Position]
    @State private var entwurf: Entwurf?
    @State private var liest = false
    /// Der Beleg, der gerade gelesen wird, nur im Speicher; `nil`, bis er geladen ist.
    @State private var blick: Leseblick.Blick?
    /// Der zuletzt gelesene Beleg und wie viele seiner Angaben schon dastehen.
    @State private var fund: Entwurf?
    @State private var fundZeilen = 0
    @Environment(\.accessibilityReduceMotion) private var ruhig
    /// Zählt die Belege eines Durchgangs, damit der Marker bei jedem oben beginnt.
    @State private var leseNummer = 0
    @State private var hinweis: String?
    /// Rot steht nur da, wenn wirklich etwas nicht zu lesen war, nicht für das aufgebrauchte Kontingent.
    @State private var hinweisIstFehler = true
    /// Das eigene Foto, das nicht zu lesen war. Nur im Speicher, bis neu fotografiert oder geschlossen wird.
    @State private var unlesbares: Unlesbar?
    @State private var zeigeKamera = false
    @State private var zeigeDatei = false
    @State private var fotoAuswahl: [PhotosPickerItem] = []
    @State private var zeigePaywall = false
    /// Weitere erkannte Dokumente, die nach dem aktuellen geprüft werden.
    @State private var warteschlange: [Entwurf] = []
    /// Gelesene Depotauszüge; sie kommen vor den einzelnen Belegen dran.
    @State private var auszuege: [Depotauszug] = []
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
    @State private var terUnlesbar = false
    @State private var geteiltGelesen = false
    @State private var nichtGesichert = false
    @State private var verwirft: Verwurf?

    /// Was nach der Rückfrage geschieht. Ein gelesener Beleg hat vielleicht eine Gratis-Auslesung gekostet: Er geht nie ohne Frage.
    private enum Verwurf { case seite, beleg, auszug }

    /// Gelesenes oder Getipptes, das noch nicht gespeichert ist.
    private var offenes: Bool { liest || zeigeKamera || !auszuege.isEmpty || !warteschlange.isEmpty || entwurf?.begonnen == true }

    var body: some View {
        NavigationStack {
            Group {
                if let auszug = auszuege.first {
                    AuszugBlatt(auszug: auszug, hinweis: bestaetigung, onSpeichern: uebernimm, onVerwerfen: { verwirft = .auszug })
                        .id(auszuege.count)
                } else if let entwurf = Binding($entwurf) {
                    EntwurfFormular(entwurf: entwurf,
                                    fortschritt: gesamt > 1 ? T("capture.progress", String(nummer), String(gesamt)) : nil,
                                    nochOffen: warteschlange.count,
                                    bestaetigung: bestaetigung,
                                    onSpeichern: speichern,
                                    onVerwerfen: { verwirft = .beleg })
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
                    SchliessenKnopf { if offenes { verwirft = .seite } else { onClose() } }
                }
            }
        }
        .fullScreenCover(isPresented: $zeigeKamera) {
            DokumentKamera(onFehler: {
                zeigeKamera = false
                unlesbares = nil
                hinweisIstFehler = true
                hinweis = T("capture.camera.failed")
                UIAccessibility.post(notification: .announcement, argument: T("capture.camera.failed"))
            }) { bilder in
                zeigeKamera = false
                guard !bilder.isEmpty else { return }
                lies([Quelle(vorschau: { bilder.first }, lies: { await DokumentLeser.lies(aus: bilder) })])
            }
            .ignoresSafeArea()
        }
        .fileImporter(isPresented: $zeigeDatei, allowedContentTypes: [.pdf, .image], allowsMultipleSelection: true) { ergebnis in
            switch ergebnis {
            case .success(let urls): if !urls.isEmpty { liesDateien(urls) }
            case .failure: meldung.wrappedValue = .unlesbar
            }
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
            if !geteilt.isEmpty, pruefeZugang() { liesGeteiltes() }
        }
        .onChange(of: offenes, initial: true) { _, neu in onOffen(neu) }
        .confirmationDialog(T("draft.ask.title"), isPresented: Binding(get: { verwirft != nil }, set: { if !$0 { verwirft = nil } }),
                            titleVisibility: .visible, presenting: verwirft) { was in
            Button(T("capture.discard"), role: .destructive) { verwerfen(was) }
            Button(T("draft.keep"), role: .cancel) {}
        } message: { _ in
            Text(T("draft.ask.text"))
        }
        .sicherungsHinweis($nichtGesichert)
        .eingangsHinweis(meldung)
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
                // Unlesbares nicht still verschlucken: Die Frage kommt mit dem Getippten wieder.
                guard Eingabe.inOrdnung(terText) else {
                    terUnlesbar = true
                    frageTER(isin)
                    return
                }
                if let ter = Eingabe.zahl(terText), ter > 0 {
                    positionen.first { $0.isin.uppercased() == isin }?.laufendeKostenProzent = ter
                    // Die Buchung ist da schon gespeichert; misslingt nur dies, sagt es `RootView`.
                    context.sichere()
                }
                if let letzterEntwurf { weiterNach(letzterEntwurf, weiter: terWeiter) }
            }
            Button(T("capture.ter.later"), role: .cancel) {
                if let letzterEntwurf { weiterNach(letzterEntwurf, weiter: terWeiter) }
            }
        } message: { _ in
            Text(T(terUnlesbar ? "capture.ter.unreadable" : "capture.ter.text"))
        }
        .fullScreenCover(isPresented: $zeigePaywall, onDismiss: { if !geteilt.isEmpty, dokumenteFrei { liesGeteiltes() } }) {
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
            fund = macheEntwurf(aus: Beispielbeleg.seite())
            fundZeilen = 3
            liest = true
        case "erfassen-unlesbar":
            // Eine Seite, auf der jeder Wert verwischt ist.
            let seite = Beispielbeleg.seite(verwischt: ["ISIN", "Schlusstag", "Stück", "Kurs", "Kurswert", "Ordergebühr", "Ausmachender Betrag"])
            unlesbares = seite.seiten.first.map { Unlesbar(blick: Leseblick.ganz($0), istFoto: true) }
        case "pruefen-vor-steuern": entwurf = macheEntwurf(aus: Beispielbeleg.zeichne(DemoDaten.vorSteuernText))
        case "pruefen-dollar-offen": entwurf = macheEntwurf(aus: Beispielbeleg.zeichne(DemoDaten.dollarOffenText))
        case "pruefen-dollar-warnung":
            // Der Dollarbetrag ist als Betrag in Euro eingetragen, sonst ist nichts mehr offen: Die Warnung steht unter dem Betrag.
            var e = macheEntwurf(aus: Beispielbeleg.zeichne(DemoDaten.dollarOffenText))
            e.setze(.betrag, 30.0.feld())
            entwurf = e
        case "pruefen-dollar": entwurf = macheEntwurf(aus: Beispielbeleg.zeichne(DemoDaten.dollarText))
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
            let tag = Beispielbeleg.datum.formatted(Date.FormatStyle(date: .numeric, time: .omitted, locale: Locale(identifier: "de_DE"), calendar: .app))
            entwurf = macheEntwurf(aus: Beispielbeleg.seite(verwischt: ["Ordergebühr"], ersetze: ["Schlusstag " + tag: "Valuta 20.11.2026"]))
        // Die Gebühr fehlt auf dem Beleg ganz, nur die Summe verrät sie.
        case "pruefen-gebuehr-fehlt":
            entwurf = macheEntwurf(aus: Beispielbeleg.zeichne(Beispielbeleg.text.replacingOccurrences(of: "\nOrdergebühr EUR 1,50", with: "")))
        // Der Beleg nennt eine Provision ohne lesbare Zahl und keinen ausmachenden Betrag.
        case "pruefen-keine": entwurf = macheEntwurf(aus: Beispielbeleg.zeichne(DemoDaten.ohneSummeText))
        case "pruefen-zwei-summen": entwurf = macheEntwurf(aus: Beispielbeleg.zeichne(DemoDaten.zweiSummenText))
        case "auszug": auszuege = [DokumentLeser.auszug(DemoDaten.auszugText)].compactMap { $0 }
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
        RollSeite {
            VStack(alignment: .leading, spacing: 0) {
                if let unlesbares, !liest {
                    unlesbar(unlesbares)
                } else {
                    Titel(T(liest ? "capture.reading" : "capture.head"))
                    if liest {
                        leseAnzeige
                    } else {
                        Text(T("capture.line")).font(stil.reihe).foregroundStyle(stil.gedaempft).padding(.top, Geraet.klein ? 4 : 7)
                        wege
                    }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .textGrenze()
            .padding(.horizontal, stil.rand)
            .padding(.bottom, 24)
        }
    }

    private struct Unlesbar {
        let blick: Leseblick.Blick
        /// Nur zu einem Foto passt der Rat, näher heranzugehen.
        let istFoto: Bool
    }

    /// Das eigene Foto im selben Rahmen, ein Satz und ein Hauptknopf; die anderen Wege bleiben darunter. Warum es nicht ging, weiß die App nicht.
    @ViewBuilder
    private func unlesbar(_ u: Unlesbar) -> some View {
        Titel(T("capture.unread.title"))
        LeseBild(blick: u.blick, breite: 236, ecken: CGSize(width: 18, height: 12), mitMarker: false).massstabKlein().frame(maxWidth: .infinity).padding(.top, Geraet.klein ? 12 : 24)
        Text(T(u.istFoto ? "capture.unread.photo" : "capture.unread.file"))
            .font(stil.reihe).foregroundStyle(stil.tinte).fixedSize(horizontal: false, vertical: true)
            .padding(.top, Geraet.klein ? 12 : 20)
        haupttaste(T(u.istFoto && kamera ? "capture.again" : kamera ? "capture.camera" : "capture.photos")).padding(.top, Geraet.klein ? 12 : 20)
        gratisRest
        andereWege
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
        haupttaste(T(kamera ? "capture.camera" : "capture.photos")).padding(.top, Geraet.klein ? 12 : 28)
        gratisRest
        andereWege
        Text(T("capture.tip3"))
            .font(stil.notiz)
            .foregroundStyle(stil.gedaempft)
            .nebenbei()
            .padding(.top, 18)
    }

    private func haupttaste(_ titel: String) -> some View {
        Group {
            if dokumenteFrei {
                hauptweg {
                    HStack(spacing: 10) {
                        if kamera { Image(systemName: "camera").font(.system(size: 19, weight: .medium)).accessibilityHidden(true) }
                        Text(titel)
                    }
                }
            } else {
                Button(T("capture.withplus")) { zeigePaywall = true }.accessibilityIdentifier("mitPlus")
            }
        }
        .buttonStyle(HauptTaste())
    }

    @ViewBuilder
    private var gratisRest: some View {
        if !Zugang.plus(core) {
            Text(dokumenteFrei ? T("capture.free.left", Anzahl.text(core.gate.freeScansLeft, "count.slips")) : T("capture.free.none"))
                .font(stil.notiz)
                .foregroundStyle(stil.gedaempft)
                .multilineTextAlignment(.center)
                .nebenbei()
                .frame(maxWidth: .infinity)
                .padding(.top, 9)
        }
    }

    private var andereWege: some View {
        VStack(spacing: 0) {
            if !dokumenteFrei { vonHand }
            if kamera || !dokumenteFrei { fotoWahl { wegInhalt(T("capture.photos")) }.buttonStyle(.plain) }
            wegZeile(T("capture.pdf")) { if pruefeZugang() { zeigeDatei = true } }
            if dokumenteFrei { vonHand }
            Linie()
        }
        .padding(.top, Geraet.klein ? 12 : 20)
    }

    private var vonHand: some View {
        Button {
            hinweis = nil
            unlesbares = nil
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

    /// Der eigene Beleg in voller Breite, darunter die Angaben, die wirklich gelesen sind. Kein Balken, der einen Fortschritt behauptet.
    private var leseAnzeige: some View {
        VStack(alignment: .leading, spacing: 0) {
            LeseBild(blick: blick, breite: Geraet.breite - 2 * stil.rand, ecken: CGSize(width: 8, height: 8)).id(leseNummer)
                .frame(maxWidth: .infinity).padding(.top, Geraet.klein ? 18 : 26)
            Text(T("capture.reading.local")).font(stil.notiz).foregroundStyle(stil.gedaempft).nebenbei()
                .frame(maxWidth: .infinity, alignment: .center).multilineTextAlignment(.center).padding(.top, 18)
            if let fund {
                VStack(spacing: 0) {
                    ForEach(Array(fund.gefunden.prefix(fundZeilen).enumerated()), id: \.offset) { i, zeile in
                        VStack(spacing: 0) {
                            if i > 0 { Linie() }
                            FlexZeile(knapp: true) {
                                Text(fund.titel(zeile.feld)).font(stil.reihe).foregroundStyle(stil.gedaempft)
                                FlexLuecke()
                                Text(zeile.wert).font(stil.reiheStark).monospacedDigit().foregroundStyle(stil.tinte)
                            }
                            .padding(.vertical, 8)
                            .frame(minHeight: 44)
                        }
                        .transition(ruhig ? .opacity : .opacity.combined(with: .offset(y: 8)))
                    }
                }
                .padding(.top, 14)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Zeigt die gelesenen Angaben nacheinander, zusammen etwa eine Sekunde; „Bewegung reduzieren“ blendet sie zusammen ein. Mit VoiceOver geht es
    /// gleich zur Prüfung.
    private func zeige(_ gelesen: Entwurf) async {
        guard !UIAccessibility.isVoiceOverRunning, !gelesen.gefunden.isEmpty else { return }
        fund = gelesen
        fundZeilen = 0
        if ruhig {
            withAnimation(.easeOut(duration: 0.2)) { fundZeilen = 3 }
        } else {
            for i in 1...gelesen.gefunden.count {
                withAnimation(.easeOut(duration: 0.2)) { fundZeilen = i }
                try? await Task.sleep(for: .milliseconds(220))
            }
        }
        try? await Task.sleep(for: .milliseconds(500))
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
        /// Erst nach dem Laden bekannt; aus der Kamera immer ein Foto.
        let istFoto: () -> Bool

        init(vorschau: @escaping () async -> UIImage?, lies: @escaping () async -> DokumentLeser.GelesenesDokument) {
            self.vorschau = vorschau
            self.lies = lies
            istFoto = { true }
        }

        /// Eine Datei, die erst noch geladen wird; geladen wird sie nur einmal.
        init(laden: @escaping () async -> GeteilteDatei?) {
            let ablage = Ablage()
            vorschau = {
                ablage.datei = await laden()
                return ablage.datei?.vorschau()
            }
            lies = { await ablage.datei?.lies() ?? .leer }
            istFoto = { ablage.datei?.istPDF == false }
        }

        private final class Ablage { var datei: GeteilteDatei? }
    }

    /// Einmal, auch wenn dafür erst Plus nötig war.
    private func liesGeteiltes() {
        guard !geteiltGelesen else { return }
        geteiltGelesen = true
        lies(geteilt.map { datei in Quelle(laden: { datei }) })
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
        unlesbares = nil
        bestaetigung = nil
        blick = nil
        fund = nil
        liest = true
        UIAccessibility.post(notification: .announcement, argument: T("capture.reading"))
        Task { @MainActor in
            var erkannte: [Entwurf] = []
            var unlesbar = 0
            var ohneZugang = 0
            var unklareAuszuege = 0
            var bestaende: [Depotauszug] = []
            var lueckenhaft = 0
            var mehrere = 0
            var sammel = 0
            var misslungen: Unlesbar?
            for quelle in quellen {
                guard core.gate.canScan else { ohneZugang += 1; continue }
                // Bis das Bild da ist, liegt ein weißes Blatt im Rahmen. Das Lesen wartet nicht auf den Zuschnitt.
                blick = nil
                fund = nil
                leseNummer += 1
                let nummer = leseNummer
                let vorschau = await quelle.vorschau()
                if let bild = vorschau {
                    Task { @MainActor in
                        let fertig = await Leseblick.blick(bild)
                        if liest, leseNummer == nummer { withAnimation(.easeOut(duration: 0.2)) { blick = fertig } }
                    }
                }
                let gelesen = await quelle.lies()
                if let auszug = DokumentLeser.auszug(in: gelesen) {
                    core.gate.recordSuccessfulScan()
                    bestaende.append(auszug)
                    continue
                }
                // Zwei Belege nacheinander gescannt oder in einem PDF: jeder wird einzeln geprüft und gespeichert.
                for beleg in DokumentLeser.belege(in: gelesen) {
                    guard core.gate.canScan else { ohneZugang += 1; continue }
                    if DokumentLeser.mehrereBelege(beleg.text) {
                        mehrere += 1
                        continue
                    }
                    if DokumentLeser.istSammelabrechnung(beleg.text) {
                        sammel += 1
                        continue
                    }
                    if DokumentLeser.istAuszug(beleg.text) {
                        unklareAuszuege += 1
                        continue
                    }
                    let entwurf = macheEntwurf(aus: beleg), erkannt = entwurf.gelesenes
                    if (erkannt?.anzahlFelder ?? 0) < 2 {
                        unlesbar += 1
                        // Bei einem einzelnen Beleg zeigt die App, was sie nicht lesen konnte.
                        if quellen.count == 1, let vorschau { misslungen = Unlesbar(blick: await Leseblick.blick(vorschau), istFoto: quelle.istFoto()) }
                        continue
                    }
                    // Nur eine brauchbare Lesung kostet eine Gratis-Auslesung; ein fremdsprachiger Beleg gibt oft nur Kennung und Name her.
                    if erkannt?.brauchbar == true { core.gate.recordSuccessfulScan() } else { lueckenhaft += 1 }
                    erkannte.append(entwurf)
                }
            }
            // Beim letzten Beleg ist zu sehen, was gelesen wurde; bei mehreren hält das den Durchgang nicht auf.
            if let letzter = erkannte.last { await zeige(letzter) }
            liest = false
            blick = nil
            fund = nil
            var meldungen: [String] = []
            if unlesbar > 0, erkannte.isEmpty, let misslungen {
                unlesbares = misslungen
            } else if unlesbar > 0 {
                meldungen.append(T("capture.failed.some", String(unlesbar)))
            }
            if lueckenhaft > 0 { meldungen.append(T("capture.partly")) }
            if mehrere > 0 { meldungen.append(T("capture.multiple")) }
            if sammel > 0 { meldungen.append(T("capture.collective")) }
            if unklareAuszuege > 0 { meldungen.append(T("capture.statement")) }
            if ohneZugang > 0 { meldungen.append(T("capture.limit.some", String(ohneZugang))) }
            auszuege = bestaende
            guard !erkannte.isEmpty else {
                if !bestaende.isEmpty {
                    bestaetigung = meldungen.isEmpty ? nil : meldungen.joined(separator: "\n")
                    return
                }
                hinweisIstFehler = unlesbar > 0 || lueckenhaft > 0 || mehrere > 0 || sammel > 0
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

    /// Geprüfte Zeilen eines Depotauszugs. Ohne Plus gilt dieselbe Grenze wie bei einzelnen Belegen; dann wird nichts gespeichert.
    private func uebernimm(_ posten: [Auszugsposten], tag: Date) {
        let eigene = Set(positionen.filter { !$0.beispiel }.map { $0.isin.uppercased() })
        let neue = posten.filter { !eigene.contains($0.isin) }.count
        guard Zugang.plus(core) || neue == 0 || eigene.count + neue <= AppRecipe.gratisPositionen else {
            zeigePaywall = true
            return
        }
        guard Verbuchung.uebernimm(posten, tag: tag, in: context) else {
            nichtGesichert = true
            return
        }
        core.notePositiveMoment()
        naechsterAuszug()
    }

    /// Nächster Auszug, dann die einzelnen Belege, sonst fertig.
    private func naechsterAuszug() {
        if !auszuege.isEmpty { auszuege.removeFirst() }
        bestaetigung = nil
        if auszuege.isEmpty, entwurf == nil { onClose() }
    }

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
            // Kurz warten: Der Hinweis darf nicht in die Nachfrage „Schon erfasst?“ fallen. Der Entwurf bleibt offen.
            if darf {
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 350_000_000)
                    nichtGesichert = true
                }
            } else {
                zeigePaywall = true
            }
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
            terUnlesbar = false
            frageTER(isin)
        } else {
            weiterNach(fertig, weiter: weiter)
        }
    }

    /// Kurz warten: Die Nachfrage darf nicht in ein noch schließendes Fenster fallen.
    private func frageTER(_ isin: String) {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 350_000_000)
            terFuer = isin
        }
    }

    private func verwerfen(_ was: Verwurf) {
        switch was {
        case .seite: onClose()
        case .beleg: verwerfen()
        case .auszug: naechsterAuszug()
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
    /// Gelesen, aber nicht bewiesen, und etwas spricht dagegen: Das Feld bleibt leer, statt einen Wert vorzuschlagen, der falsch sein kann.
    private(set) var zurueckgehalten: Set<PruefFeld> = []
    /// Was in einem zurückgehaltenen Feld auf dem Beleg steht; unter null eine gutgeschriebene Steuer. Es zählt erst, wenn der Nutzer es bestätigt.
    private var fraglicheWerte: [PruefFeld: Double] = [:]
    /// Steuern, die wieder dastehen, weil die Summe mit der eingetragenen Gebühr aufgeht.
    private var nachgetragen: Set<PruefFeld> = []
    /// Ein Tag, der auf dem Beleg steht, aber nicht sicher der gesuchte ist (Valuta, Briefdatum).
    private(set) var andererTag: Date?
    /// Eine schon gespeicherte Buchung wird korrigiert.
    private(set) var ausBuchung = false
    /// Was der Leser erkannt hat, und dasselbe aus genau den Zeilen, deren Lage auf der Seite bekannt ist (bei PDFs mit eigenem Text ist das
    /// ein zweites Lesen). Nur wo beide denselben Wert nennen, gibt es eine Fundstelle.
    private var erkannt: ErkannteAbrechnung?
    private var lage: ErkannteAbrechnung?
    /// Felder, die nur offen sind, weil die Rechnung die Summe des Belegs nicht trifft: Geht sie nach einer Eingabe auf, sind sie erledigt.
    private var vomAbgleich: Set<PruefFeld> = []
    /// Zahlen in fremder Währung, bei denen der Nutzer trotz der Warnung bleibt.
    private var trotzWarnung: Set<PruefFeld> = []
    /// Reihenfolge der Abzüge: zuerst, was auf dem Beleg eine Zeile hat. Sie ändert sich beim Tippen nicht, damit nichts springt.
    private var abzugFolge: [PruefFeld] = PruefFeld.allCases.filter(\.istAbzug)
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
        uebernimm(erkannt)
        gelesen = mitWert
        unsicher = Self.unsichereFelder(erkannt)
        vomAbgleich = Self.nurVomAbgleich(erkannt)
        halteZurueck(erkannt)
        if !zeilen.isEmpty {
            let texte = zeilen.map { $0.text.trimmingCharacters(in: .whitespaces) }
            lage = texte == DokumentLeser.rohZeilen(quelltext) ? erkannt : DokumentLeser.parse(text: texte.joined(separator: "\n"))
        }
        ordneAbzuege()
    }

    private mutating func ordneAbzuege() {
        let da = PruefFeld.allCases.filter { $0.istAbzug && (!belegStellen($0).isEmpty || !beschrifteteZeilen($0).isEmpty) }
        abzugFolge = da + PruefFeld.allCases.filter { $0.istAbzug && !da.contains($0) }
    }

    /// Bildschirm-Reihenfolge, die Abzüge am Ende nach dem Beleg.
    private func geordnet(_ felder: Set<PruefFeld>) -> [PruefFeld] {
        (PruefFeld.allCases.filter { !$0.istAbzug } + abzugFolge).filter { felder.contains($0) }
    }

    private mutating func setzeVorgabe(_ feld: PruefFeld, _ wert: Double?, _ schreibe: (Double) -> String) {
        vorgaben[feld] = nil
        guard let wert else { return schreib(feld, "") }
        let neu = schreibe(wert)
        vorgaben[feld] = Vorgabe(text: neu, wert: wert, gruppiert: neu)
        schreib(feld, neu)
    }

    /// Was einzeln bestätigt werden muss. Ein Betrag gilt nur ohne Frage, wenn er sich selbst beweist: Stück × Kurs ergibt den Kurswert, und mit
    /// Gebühren und Steuern ergibt er die Summe des Belegs. Fehlt ein Glied oder geht es nicht auf, sind alle Beträge offen, die daran hängen.
    static func unsichereFelder(_ e: ErkannteAbrechnung) -> Set<PruefFeld> {
        var felder: Set<PruefFeld> = []
        let art = e.art ?? .kauf
        if e.art == nil || e.artZweifel || e.storno { felder.insert(.art) }
        if e.datum == nil || e.datumUnsicher || e.tagInZukunft || (e.datumNebentag && (art == .kauf || art == .verkauf)) { felder.insert(.datum) }
        if e.isin == nil { felder.insert(.isin) }
        switch art {
        case .kapitalmassnahme:
            // Ein Umtausch oder Split hat keine Summe, die etwas beweist.
            felder.formUnion([.art, .stueck])
        case .bestand:
            felder.formUnion([.stueck, .kurs])
        case .gebuehr, .steuer:
            felder.insert(.betrag)
        case .kauf, .verkauf, .ausschuettung:
            felder.formUnion(offeneBetraege(e, art))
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

    /// Taugt der gelesene Wert eines offenen Felds als Vorschlag? Ein Betrag nur, wenn er in Heimatwährung dasteht und keine Summe widerspricht,
    /// ein Abzug nur, wenn die Rechnung mit ihm aufgeht oder der Beleg keine Summe nennt, Stück und Kurs nur, wenn sie zum Betrag passen. Ein unsicherer Tag nie.
    static func taugt(_ feld: PruefFeld, _ e: ErkannteAbrechnung) -> Bool {
        let art = e.art ?? .kauf
        guard feld != .datum else { return false }
        guard [.kauf, .verkauf, .ausschuettung].contains(art) else { return true }
        let probe = DokumentLeser.abgleich(e)
        switch feld {
        case .betrag: return e.summeBelegt || (e.gelesenerBetrag != nil && e.fremdwaehrung == nil && probe == nil)
        case .gebuehren, .steuern, .quellensteuer: return e.summeBelegt || probe?.passt ?? (e.kursBelegt && e.fremdwaehrung == nil && !e.storno)
        case .stueck, .kurs:
            if feld == .stueck, ohneProbe(e) { return false }
            if feld == .kurs, e.fremdwaehrung != nil, !e.summeBelegt { return false }
            if e.kursBelegt || e.nurStueckFraglich { return true }
            guard !e.stueckUnsicher else { return false }
            guard let st = e.stueck, let k = e.kurs, let b = e.gelesenerBetrag else { return feld == .stueck }
            return DokumentLeser.vertraegt(stueck: st, satz: k, betrag: b)
        default: return true
        }
    }

    /// Ohne Umrechnungskurs prüft keine Eingabe die Stückzahl. Passt sie schon in der gedruckten Währung nicht, muss sie eingetragen werden.
    private static func ohneProbe(_ e: ErkannteAbrechnung) -> Bool {
        e.art != .ausschuettung && e.fremdwaehrung != nil && e.kurs == nil && (e.stueckWiderlegt || e.stueckFragwuerdig)
    }

    private mutating func halteZurueck(_ e: ErkannteAbrechnung) {
        let neu = unsicher.filter { !bestaetigt.contains($0) && !Self.taugt($0, e) && !istLeer($0) }
        zurueckgehalten.formUnion(neu)
        for feld in neu where feld.istZahl {
            // Ein errechneter oder umgerechneter Betrag steht so nicht auf dem Beleg: Den zeigt die App nicht als gelesen.
            let gedruckt = !e.fundstelle(feld).isEmpty && !e.umgerechnet.contains(feld) && (feld != .kurs || e.fremdwaehrung == nil)
                && !(feld == .stueck && e.stueckFragwuerdig)
            fraglicheWerte[feld] = gedruckt ? vorgaben[feld].map { feld == .steuern && steuerGutgeschrieben ? -$0.wert : $0.wert } : nil
            setzeVorgabe(feld, nil) { _ in "" }
        }
        if neu.contains(.steuern) { steuerGutgeschrieben = false }
        guard neu.contains(.datum) else { return }
        andererTag = datum
        datum = nil
    }

    /// Passt ein zurückgehaltener Kurs (oder die Stückzahl) zu dem, was gerade eingetragen wurde, steht er wieder da: Jetzt ist er bewiesen.
    private mutating func holeZurueck(nach feld: PruefFeld) {
        if feld == .gebuehren { holeSteuernZurueck() }
        guard let e = erkannt, feld == .stueck || feld == .kurs, let b = zahl(.betrag), !offenePruefung.contains(.betrag) else { return }
        if feld == .stueck, zurueckgehalten.contains(.kurs), istLeer(.kurs), DokumentLeser.ergibt(stueck: zahl(.stueck), kurs: e.kurs, betrag: b, genau: !e.summeBelegt) {
            setzeVorgabe(.kurs, e.kurs) { $0.feld(2...4) }
        } else if feld == .kurs, zurueckgehalten.contains(.stueck), istLeer(.stueck), DokumentLeser.ergibt(stueck: e.stueck, kurs: zahl(.kurs), betrag: b, genau: !e.summeBelegt) {
            setzeVorgabe(.stueck, e.stueck) { $0.genau }
        }
    }

    /// Geht die Summe des Belegs mit der eingetragenen Gebühr und den gelesenen Steuern auf, sind auch die Steuern bewiesen. Passt eine andere
    /// Gebühr nicht mehr dazu, verschwinden sie wieder.
    private mutating func holeSteuernZurueck() {
        for feld in nachgetragen where !bestaetigt.contains(feld) { setzeFraglich(feld, nil) }
        nachgetragen = []
        var neu = self
        for feld in [PruefFeld.steuern, .quellensteuer] where zurueckgehalten.contains(feld) && !bestaetigt.contains(feld) && istLeer(feld) {
            guard let wert = fraglicheWerte[feld] else { return }
            neu.setzeFraglich(feld, wert)
            neu.nachgetragen.insert(feld)
        }
        if !neu.nachgetragen.isEmpty, neu.abgleich?.passt == true { self = neu }
    }

    /// Trägt einen zurückgehaltenen Wert ein oder nimmt ihn wieder heraus, bei der Steuer samt ihrer Richtung.
    private mutating func setzeFraglich(_ feld: PruefFeld, _ wert: Double?) {
        if feld == .steuern { steuerGutgeschrieben = (wert ?? 0) < 0 }
        setzeVorgabe(feld, wert.map { abs($0) }) { feld == .stueck ? $0.genau : feld == .kurs ? $0.feld(2...4) : $0.feld() }
    }

    private static func offeneBetraege(_ e: ErkannteAbrechnung, _ art: BuchungsArt) -> Set<PruefFeld> {
        var felder: Set<PruefFeld> = []
        let betrag = art == .ausschuettung ? e.bruttobetrag : e.kurswert
        // In Heimatwährung wird nachgerechnet; in fremder hat der Leser die Zahlen verglichen, wie sie dastehen.
        let kursPasst = e.kursBelegt && (e.fremdwaehrung != nil || DokumentLeser.ergibt(stueck: e.stueck, kurs: e.kurs, betrag: betrag))
        let summePasst = e.summeBelegt && DokumentLeser.abgleich(e)?.passt != false
        if betrag == nil || !(kursPasst || summePasst) || e.summeInFremder || (e.fremdwaehrung != nil && !summePasst) { felder.insert(.betrag) }
        if e.nurStueckFraglich {
            felder.insert(.stueck)
        } else if !kursPasst {
            if art != .ausschuettung || e.kurs != nil { felder.insert(.kurs) }
            // Fehlt bei Kauf und Verkauf nur der Kurs, prüft ihn die Eingabe: Ergibt er mit der Stückzahl nicht den Betrag, ist auch sie offen.
            if art == .ausschuettung ? e.stueck != nil : e.stueck == nil || e.kurs != nil || ohneProbe(e) { felder.insert(.stueck) }
        }
        if e.stueckUnsicher, !kursPasst { felder.insert(.stueck) }
        if e.fremdwaehrung != nil, !e.summeBelegt { felder.insert(.kurs) }
        if e.summeBelegt {
            if e.steuerDanach { felder.insert(.steuern) }
            return felder
        }
        felder.insert(.gebuehren)
        if art != .kauf, !e.steuerseiteBelegt { felder.insert(.steuern) }
        if art == .ausschuettung || e.quellensteuer != nil { felder.insert(.quellensteuer) }
        // Weniger bezahlt als der Kurswert, oder ein Nachlass: Dann stimmt vielleicht schon der Kurswert nicht.
        if art == .kauf, let betrag, e.nachlass || (e.ausmachenderBetrag ?? betrag) < betrag - 0.005 { felder.insert(.betrag) }
        // Eine Gebühr steht da, bezahlt wurde aber nur der Kurswert: Dann steckt sie schon in ihm.
        if art == .kauf, let betrag, let ende = e.ausmachenderBetrag, (e.gebuehren ?? 0) > 0, abs(ende - betrag) < 0.005 { felder.insert(.betrag) }
        return felder
    }

    /// Dieselben Felder, wenn die Summe aufginge: Was dann wegfällt, hängt nur an ihr.
    private static func nurVomAbgleich(_ e: ErkannteAbrechnung) -> Set<PruefFeld> {
        // Geht es schon mit den gelesenen Werten auf und gilt trotzdem nicht als bewiesen, erklärt die Summe etwas auf dem Beleg nicht.
        // Ein Betrag, der selbst aus der Summe errechnet ist, geht immer auf und beweist nichts.
        guard !e.summeBelegt, e.gelesenerBetrag != nil, let abgleich = DokumentLeser.abgleich(e), !abgleich.passt else { return [] }
        var ohne = e
        ohne.summeBelegt = true
        ohne.ausmachenderBetrag = nil
        return unsichereFelder(e).subtracting(unsichereFelder(ohne))
    }

    /// Betrag, Gebühren und Steuern, wie sie jetzt dastehen, gegen den ausmachenden Betrag des Belegs.
    var abgleich: DokumentLeser.Abgleich? {
        guard quelle == .dokument, var e = erkannt else { return nil }
        e.art = art
        // Rechnet der Beleg nur bis zu einer Summe vor Steuern, zählt die eingetragene Steuer hier nicht mit.
        return DokumentLeser.abgleich(e, betrag: zahl(.betrag), gebuehren: zahl(.gebuehren) ?? 0, steuern: e.steuerDanach ? e.steuern : eingetrageneSteuer,
                                      quellensteuer: zahl(.quellensteuer) ?? 0)
    }

    /// Welcher Satz sagt, dass es nicht aufgeht: Zählt die Steuer nicht mit, darf er sie nicht nennen, auch wenn „vor Steuern“ nicht zu lesen war.
    var abgleichSatz: String { ausZweiGutschriften ? "check.sum.two" : erkannt?.steuerDanach == true ? "check.sum.before" : "check.sum.off" }

    /// Gehen die gelesenen Abzüge, nach denen noch gefragt wird, zusammen nicht auf, steht das schon in der Rückfrage. `nil`, solange einer davon fehlt.
    func widerspruch(_ feld: PruefFeld) -> DokumentLeser.Abgleich? {
        guard feld.istAbzug, fraglich(feld) != nil else { return nil }
        var alle = self
        for offen in offenePruefung where offen.istGeld && offen != .kurs && istLeer(offen) {
            guard offen.istAbzug, let wert = fraglicheWerte[offen] else { return nil }
            alle.setzeFraglich(offen, wert)
        }
        return alle.abgleich.flatMap { $0.passt ? nil : $0 }
    }

    /// Woher ein umgerechneter Wert kommt, der noch so dasteht, wie die App ihn gerechnet hat: die Rechnung und die Zahlen, die auf dem Beleg stehen.
    /// „25,50 USD ÷ 1,1348 = 22,47 €“ zeigt, wie gerechnet wurde, ohne zu behaupten, dass der Beleg den Kurs so meint.
    func herleitung(_ feld: PruefFeld) -> (rechnung: String, original: String, kurs: String)? {
        guard let e = erkannt, let kurs = e.gerechneterKurs, wieGelesen(feld), let wert = zahl(feld), wert != 0 else { return nil }
        let fremd = { (b: DokumentLeser.Betrag) in b.waehrung == kurs.fremd }, original: String
        var links: String, ergibt: Double
        func text(_ b: DokumentLeser.Betrag) -> String { b.wert.feld(2...(feld == .kurs ? 6 : 2)) + " " + (b.waehrung ?? kurs.heim) }
        if let teile = e.originale[feld], teile.contains(where: fremd) {
            let fremde = teile.filter(fremd), eigene = teile.filter { !fremd($0) }
            links = fremde.map(text).joined(separator: " + ")
            if fremde.count > 1 { links = "(" + links + ")" }
            links += kurs.rechenweg + eigene.map { " + " + text($0) }.joined()
            original = teile.map(text).joined(separator: ", ")
            ergibt = fremde.reduce(0) { $0 + $1.wert } * kurs.wert + eigene.reduce(0) { $0 + $1.wert }
        } else if feld == .betrag, e.gelesenerBetrag == nil || e.fundstelle(.betrag).isEmpty, let satz = e.originale[.kurs]?.first, let st = e.stueck {
            // Der Betrag steht nirgends einzeln: Stück × Betrag je Stück.
            original = st.eingabe + " × " + satz.wert.feld(2...6) + " " + kurs.fremd
            links = original + kurs.rechenweg
            ergibt = st * satz.wert * kurs.wert
        } else { return nil }
        // Auf den Cent angeglichen oder anders gerechnet: dann ohne Ergebnis, nie eine Gleichung, die nicht stimmt.
        let passt = abs(abs(ergibt) - wert) <= (feld == .kurs ? 0.0051 * max(wert, 0.01) : 0.0051)
        guard passt || e.umgerechnet.contains(feld) else { return nil }
        if passt { links += (feld == .kurs ? " ≈ " + wert.kursGenau : " = " + (ergibt < 0 ? "− " : "") + wert.geldImmer) }
        return (links, original, kurs.zahl.feld(2...8))
    }

    /// Steht auf der Seite ein umgerechneter Wert?
    var zeigtUmgerechnetes: Bool { PruefFeld.allCases.contains { herleitung($0) != nil } }

    /// Eine eingetragene Zahl, die der Beleg für dieses Feld in der fremden Währung nennt: 25,50 USD sind nicht 25,50 €.
    var inFremderWaehrung: (feld: PruefFeld, wert: String, waehrung: String)? {
        guard let e = erkannt, let fremd = e.fremdwaehrung else { return nil }
        for feld in PruefFeld.allCases where feld.istGeld && moeglich.contains(feld) && !wieGelesen(feld) && !trotzWarnung.contains(feld) {
            guard let z = zahl(feld), z > 0 else { continue }
            let teile = (e.originale[feld] ?? []).filter { $0.waehrung == fremd }
            // Der Beleg nennt genau diesen Betrag auch in der Währung des Kontos, oder die Umrechnung ergibt ihn.
            let umgerechnet = e.umrechnung != nil && !umrechnungUnsicher ? e.bruttobetrag : nil
            if feld == .betrag, (Array(e.eigeneBetraege) + [umgerechnet].compactMap { $0 }).contains(where: { abs($0 - z) < 0.005 }) { continue }
            let grenze = feld == .kurs ? 0.00005 : 0.005
            var fremde = (teile.map { abs($0.wert) } + [abs(teile.reduce(0) { $0 + $1.wert })]).map { (wert: $0, spanne: grenze) }
            if feld == .betrag {
                fremde += e.fremdeBetraege.map { ($0, grenze) }
                if let satz = e.originale[.kurs]?.first?.wert, let st = e.stueck {
                    // Der Betrag je Stück ist gerundet gedruckt: Der Betrag auf dem Beleg liegt dann etwas neben Stück × Betrag je Stück.
                    let gerechnet = Rechner.runde(st * satz)
                    fremde.append((gerechnet, max(0.0201, gerechnet * 0.0005)))
                }
            }
            let verwechselt = fremde.contains { f in
                guard abs(f.wert - z) < f.spanne else { return false }
                // Ergibt die Umrechnung fast dieselbe Zahl oder liegt das Eingetragene näher an ihr, ist nichts verwechselt.
                guard let eigen = e.umrechnung.map({ f.wert * $0 }) else { return true }
                return abs(eigen - f.wert) >= f.spanne && abs(eigen - z) > max(abs(f.wert - z), grenze)
            }
            guard verwechselt else { continue }
            return (feld, z.feld(2...(feld == .kurs ? 6 : 2)), fremd)
        }
        return nil
    }

    /// Der richtige Betrag zu einer Zahl in fremder Währung, wenn der Beleg ihn sicher hergibt: Sein Kurs ist gedruckt und eindeutig, und er macht
    /// aus der eingetragenen Zahl genau den gelesenen Wert. Sonst `nil`, dann wird nichts vorgeschlagen.
    func richtigerWert(_ feld: PruefFeld) -> Double? {
        guard inFremderWaehrung?.feld == feld, let e = erkannt, let satz = e.umrechnung, e.gerechneterKurs != nil, !umrechnungUnsicher,
              !e.ohneKurs.contains(feld), let z = zahl(feld) else { return nil }
        let gelesen: Double?
        switch feld {
        case .betrag: gelesen = e.betrag
        case .kurs: gelesen = e.kurs
        case .gebuehren: gelesen = e.gebuehren
        case .steuern: gelesen = abs(e.steuern)
        case .quellensteuer: gelesen = e.quellensteuer
        default: gelesen = nil
        }
        guard let gelesen, gelesen > 0, abs(z * satz - gelesen) <= max(feld == .kurs ? 0.0051 : 0.0151, gelesen * 0.0005) else { return nil }
        return feld == .kurs ? (gelesen * 10_000).rounded() / 10_000 : Rechner.runde(gelesen)
    }

    /// „30,00 € stimmt“: Der Nutzer bleibt bei seiner Zahl. Ändert er sie danach, wird neu geprüft.
    mutating func bleibtBei(_ feld: PruefFeld) { trotzWarnung.insert(feld) }

    private var eingetrageneSteuer: Double { (zahl(.steuern) ?? 0) * (steuerGutgeschrieben && kannGutschriftSein ? -1 : 1) }

    /// Was mit der eingetragenen Steuer ankam, wenn der Beleg selbst nur die Summe davor nennt.
    var nachSteuern: Double? {
        guard let e = erkannt, e.steuerDanach, let a = abgleich, a.passt, abs(eingetrageneSteuer - e.steuern) >= 0.005 else { return nil }
        return Rechner.runde(a.beleg + e.steuern - eingetrageneSteuer)
    }

    /// Gelesen ist nur die Valuta oder ein anderer Nebentag, gebraucht wird der Handelstag.
    var tagIstNebentag: Bool { erkannt?.datumNebentag == true && (art == .kauf || art == .verkauf) && !bestaetigt.contains(.datum) }

    var gelesenes: ErkannteAbrechnung? { erkannt }

    /// Der Beleg hebt eine frühere Abrechnung auf.
    var storno: Bool { erkannt?.storno == true }

    /// Was von den unsicheren Feldern zur gewählten Art gehört: Eine Gebühr oder Steuer braucht weder Stück noch Kurs noch Kennung.
    private var zuPruefen: Set<PruefFeld> {
        var felder = Set(moeglich)
        if art == .gebuehr || art == .steuer { felder.remove(.isin) }
        return unsicher.union(stueckZweifelhaft ? [.stueck] : []).intersection(felder.union([.art]))
    }

    /// Der Kurs war nicht zu lesen, und der eingetragene ergibt mit der gelesenen Stückzahl nicht den Betrag.
    private var stueckZweifelhaft: Bool {
        guard art == .kauf || art == .verkauf, let erkannt, erkannt.kurs == nil, erkannt.stueck != nil, unsicher.contains(.kurs), !istLeer(.kurs) else { return false }
        return !kursGehtAuf
    }

    /// Ergeben Stück und Kurs, wie sie jetzt dastehen, den Betrag?
    private var kursGehtAuf: Bool {
        DokumentLeser.ergibt(stueck: zahl(.stueck), kurs: zahl(.kurs), betrag: zahl(.betrag), genau: erkannt?.summeBelegt != true)
    }

    // MARK: Was der Beleg selbst sagt

    var vorSteuern: Bool { erkannt?.vorSteuern == true }
    var nenntSteuermitteilung: Bool { erkannt?.nenntSteuermitteilung == true }
    var ausZweiGutschriften: Bool { erkannt?.ausZweiGutschriften == true }
    var gedruckterKurs: Devisenkurs? { erkannt?.gedruckterKurs }
    var nenntKurs: Bool { erkannt?.nenntKurs == true }

    /// Der Beleg nennt den Betrag dieses Felds nur in fremder Währung und keinen Umrechnungskurs.
    func ohneKurs(_ feld: PruefFeld) -> Bool { feld.istGeld && fremdwaehrung != nil && !nenntKurs && (feld == .betrag || feld == .kurs || erkannt?.ohneKurs.contains(feld) == true) }

    /// Fehlt noch ein Betrag, den erst die Umrechnung ergäbe?
    var brauchtUmrechnung: Bool { offenePruefung.contains { $0.istGeld && istLeer($0) } }

    /// Noch zu bestätigende Felder in Bildschirm-Reihenfolge.
    var offenePruefung: [PruefFeld] {
        var offen = geordnet(zuPruefen.subtracting(bestaetigt))
        // Ist die Stückzahl oder der Kurs berichtigt und ergibt jetzt beides den Betrag, ist auch das andere bewiesen.
        if fremdwaehrung == nil, !offen.contains(.betrag), !bestaetigt.isDisjoint(with: [.stueck, .kurs]), kursGehtAuf { offen.removeAll { $0 == .stueck || $0 == .kurs } }
        // Ein Abzug, der auf dem Beleg steht, aber nicht ins Feld kam, zählt nicht als null: Erst die Eingabe entscheidet.
        guard !vomAbgleich.isDisjoint(with: offen), !zurueckgehalten.contains(where: { $0.istGeld && offen.contains($0) && istLeer($0) }), abgleich?.passt == true else { return offen }
        return offen.filter { !vomAbgleich.contains($0) }
    }

    /// Immer nur eine Rückfrage steht offen: die angetippte, sonst eine Zahl in der falschen Währung, sonst die erste. Fragen allein bestätigt nichts.
    func frage(_ angetippt: PruefFeld?) -> PruefFeld? {
        let falsch = inFremderWaehrung?.feld, offen = [falsch].compactMap { $0 } + offenePruefung
        return angetippt.flatMap { offen.contains($0) ? $0 : nil } ?? offen.first
    }

    /// Ein gelesener, aber nicht bewiesener Wert, so geschrieben, wie er auf dem Beleg steht. Im Feld steht er erst nach der Bestätigung.
    func fraglich(_ feld: PruefFeld) -> String? {
        guard istLeer(feld), offenePruefung.contains(feld) else { return nil }
        if feld == .datum { return andererTag?.local(date: .numeric, time: .omitted) }
        // Ergibt sich der Wert aus der Rechnung, zählt der: Zwei verschiedene Zahlen zu einer Frage widersprechen sich.
        guard let wert = fraglicheWerte[feld], vorschlag(feld) == nil else { return nil }
        let text = feld == .stueck ? wert.eingabe : feld == .kurs ? wert.kursGenau : abs(wert).geldImmer
        return wert < 0 ? "− " + text : text
    }

    /// „Stimmt so“: übernimmt den gelesenen Wert. Was fehlt, lässt sich nicht bestätigen.
    mutating func bestaetige(_ feld: PruefFeld) {
        guard offenePruefung.contains(feld) else { return }
        if istLeer(feld) {
            if feld == .datum, let andererTag { return waehle(datum: andererTag) }
            guard let wert = fraglicheWerte[feld] else { return }
            setzeFraglich(feld, wert)
        }
        bestaetigt.insert(feld)
        holeZurueck(nach: feld)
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
        trotzWarnung.remove(feld)
        guard unsicher.contains(feld) else { return }
        if neu.trimmingCharacters(in: .whitespaces).isEmpty { bestaetigt.remove(feld) } else { bestaetigt.insert(feld) }
        holeZurueck(nach: feld)
    }

    /// „Keine Gebühren“, „Keine Steuern“: Auf dem Beleg steht keine Gebühr oder Steuer. Eingetragen wird 0. Steht dort eine in fremder Währung ohne Kurs, geht das nicht.
    func kannEntfallen(_ feld: PruefFeld) -> Bool { [.gebuehren, .steuern, .quellensteuer].contains(feld) && erkannt?.ohneKurs.contains(feld) != true }

    mutating func keine(_ feld: PruefFeld) {
        guard kannEntfallen(feld) else { return }
        // Steht die Null schon da, ist es ihre Bestätigung.
        if text(feld) == 0.0.feld() { bestaetige(feld) } else { setze(feld, 0.0.feld()) }
    }

    mutating func waehle(datum neu: Date) {
        datum = neu
        bestaetigt.insert(.datum)
    }

    /// War die Art nicht zu lesen, entscheidet erst diese Wahl, welcher Betrag des Belegs gilt und was noch zu prüfen ist.
    mutating func waehle(art neu: BuchungsArt) {
        art = neu
        bestaetigt.insert(.art)
        guard let alt = erkannt else { return }
        guard alt.art != neu else { return }
        guard alt.art == nil || alt.artZweifel || alt.storno else {
            // Als Kauf oder Verkauf berichtigt: Jetzt zählt der Handelstag, nicht mehr der gelesene Zahltag.
            if tagIstNebentag {
                unsicher.insert(.datum)
                halteZurueck(alt)
            }
            return
        }
        liesNeu(als: neu)
    }

    /// Liest den Beleg mit der gewählten Art noch einmal: Erst sie sagt, welche Beträge zählen und ob sie aufgehen. Was schon von Hand bestätigt
    /// oder eingetragen ist, bleibt.
    private mutating func liesNeu(als neu: BuchungsArt) {
        guard let alt = erkannt else { return }
        var e = DokumentLeser.parse(text: quelltext, art: neu)
        if quelltext.isEmpty { e = alt }
        e.art = neu
        if let l = lage { lage = l == alt ? e : DokumentLeser.parse(text: zeilen.map(\.text).joined(separator: "\n"), art: neu) }
        erkannt = e
        uebernimm(e, ausser: bestaetigt)
        gelesen.formUnion(mitWert)
        unsicher = Self.unsichereFelder(e).union([.art])
        vomAbgleich = Self.nurVomAbgleich(e)
        if !bestaetigt.contains(.datum) { datum = e.datum }
        andererTag = nil
        zurueckgehalten = []
        fraglicheWerte = [:]
        nachgetragen = []
        trotzWarnung = []
        halteZurueck(e)
        ordneAbzuege()
    }

    /// Trägt die gelesenen Zahlen ein.
    private mutating func uebernimm(_ e: ErkannteAbrechnung, ausser fest: Set<PruefFeld> = []) {
        func offen(_ feld: PruefFeld) -> Bool { !fest.contains(feld) }
        if offen(.stueck) { setzeVorgabe(.stueck, e.stueck) { $0.genau } }
        if offen(.kurs) { setzeVorgabe(.kurs, e.kurs.map { ($0 * 10_000).rounded() / 10_000 }) { $0.feld(2...4) } }
        if offen(.betrag) { setzeVorgabe(.betrag, e.betrag.map(Rechner.runde)) { $0.feld() } }
        if offen(.gebuehren) { setzeVorgabe(.gebuehren, e.gebuehren.map(Rechner.runde)) { $0.feld() } }
        if offen(.steuern) {
            // Fehlt für eine der Steuern der Kurs, bleibt das Feld leer statt zu klein.
            let steuer = Rechner.runde(e.steuern)
            setzeVorgabe(.steuern, steuer != 0 && !e.ohneKurs.contains(.steuern) ? abs(steuer) : nil) { $0.feld() }
            steuerGutgeschrieben = !steuern.isEmpty && steuer < 0
        }
        if offen(.quellensteuer) { setzeVorgabe(.quellensteuer, e.quellensteuer.map(Rechner.runde)) { $0.feld() } }
        fremdwaehrung = e.fremdwaehrung
        umrechnung = e.umrechnung
        umrechnungUnsicher = e.umrechnungUnsicher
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
    /// Wer eine Erstattung ansagt und dann nichts einträgt, hat nichts gesagt.
    mutating func bearbeite(_ feld: PruefFeld, an: Bool) {
        if feld == .steuern, !an, istLeer(.steuern), offenePruefung.contains(.steuern) { steuerGutgeschrieben = false }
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
    var unsichereFelder: [PruefFeld] { geordnet(zuPruefen) }

    /// Was zu dieser Art der Buchung gehört. Nur das wird auch gespeichert: Nichts zählt mit, was nicht zu sehen ist.
    private var moeglich: [PruefFeld] {
        var felder: [PruefFeld] = [.name, .isin, .datum]
        switch art {
        case .kauf, .verkauf, .kapitalmassnahme:
            felder += [.stueck, .kurs, .betrag, .gebuehren, .steuern]
            if gelesen.contains(.quellensteuer) { felder.append(.quellensteuer) }
        case .ausschuettung:
            felder += [.stueck, .kurs, .betrag, .gebuehren, .steuern, .quellensteuer]
        case .bestand:
            felder += [.stueck, .kurs]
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

    /// Alles, was sich beim Korrigieren ändern lässt, als Text: Ist er gleich, ist nichts zu verlieren.
    var fingerabdruck: [String] {
        let zahlen: [String] = PruefFeld.allCases.map { feld in feld.istZahl ? zahl(feld).map { String($0) } ?? text(feld) : text(feld) }
        let zeit = datum.map { String($0.timeIntervalSinceReferenceDate) } ?? ""
        return zahlen + [art.rawValue, papierArt.rawValue, zeit, String(steuerGutgeschrieben), String(mitUhrzeit)]
    }

    /// Gutgeschrieben wird Steuer beim Verkauf mit Verlust, bei einer Ausschüttung aus dem Verlusttopf oder als eigene Steuerbuchung.
    var kannGutschriftSein: Bool { art == .verkauf || art == .ausschuettung || art == .steuer }

    /// Rechenprobe bei Kauf/Verkauf: Stück × Kurs gegen den Betrag der Abrechnung (mit oder ohne Gebühren). Von Hand ergibt sie den Kurswert.
    var rechenprobe: (passt: Bool, text: String)? {
        guard art == .kauf || art == .verkauf, let st = zahl(.stueck), let k = zahl(.kurs), st > 0, k > 0,
              deutungen(.stueck).isEmpty, deutungen(.kurs).isEmpty else { return nil }
        let kurswert = Rechner.runde(st * k), rechnung = st.eingabe + " × " + k.kursGenau + " = " + kurswert.geldImmer
        guard let b = zahl(.betrag), b > 0 else { return quelle == .hand && istLeer(.betrag) ? (true, rechnung) : nil }
        let g = zahl(.gebuehren) ?? 0
        let passt = [b, b - g, b + g].contains { abs($0 - kurswert) <= 0.05 }
        // „Die Abrechnung nennt“ nur, was sie wirklich nennt.
        let gedruckt = quelle == .dokument && wieGelesen(.betrag) && erkannt?.gelesenerBetrag != nil && erkannt?.umgerechnet.contains(.betrag) == false
        return (passt, passt ? rechnung : T(gedruckt ? "check.math.off" : "check.math.entered", kurswert.geldImmer, b.geldImmer))
    }

    /// „630,50 € + 1,50 € = 632,00 €“: vom Kurswert bis zu der Summe, die der Beleg selbst nennt und die man vom Konto kennt. Erst wenn nichts mehr
    /// offen ist und es auf den Cent stimmt; nicht bei umgerechneten Beträgen und nicht, wenn der Beleg diese Summe gar nicht druckt.
    var summenzeile: String? {
        guard quelle == .dokument, fremdwaehrung == nil, !ausZweiGutschriften, offenePruefung.isEmpty, fehlend.isEmpty,
              let e = erkannt, let a = abgleich, a.passt else { return nil }
        let b = buchung
        // Nennt der Beleg nur die Summe vor Steuern, gehört die eingetragene Steuer nicht in diese Zeile.
        let steuern = e.steuerDanach ? e.steuern : b.steuern
        let abzuege: [Double]
        switch art {
        case .kauf: abzuege = [-b.gebuehren]
        case .verkauf: abzuege = [b.gebuehren, steuern, b.quellensteuer]
        case .ausschuettung: abzuege = [steuern, b.quellensteuer, b.gebuehren]
        case .gebuehr, .steuer, .kapitalmassnahme, .bestand: return nil
        }
        return Herkunft.kette(b.betrag, abzuege, wert: a.beleg) { $0.geldImmer }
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
        let leer = offenePruefung.filter { istLeer($0) && fraglich($0) == nil }
        let fehlt = leer + fehlend.filter { !leer.contains($0) && fraglich($0) == nil }
        // Beides offen, Fehlendes und zu Prüfendes: Der Satz nennt alles, nicht nur das Leere.
        let alles = offenePruefung + fehlt.filter { !offenePruefung.contains($0) }
        if !fehlt.isEmpty { return T(alles.count > fehlt.count ? "open.left" : "capture.needed", liste(alles.count > fehlt.count ? alles : fehlt)) }
        return offenePruefung.isEmpty ? nil : T("confirm.left", liste(offenePruefung))
    }

    /// Wie viele Angaben noch offen sind: zu bestätigen oder einzutragen.
    var offeneZahl: Int { Set(offenePruefung).union(fehlend).union([inFremderWaehrung?.feld].compactMap { $0 }).count }

    /// Vollständig, jede Rückfrage ist beantwortet, und keine Zahl steht in der falschen Währung da.
    var darfSpeichern: Bool { kannSpeichern && offenePruefung.isEmpty && inFremderWaehrung == nil }

    /// Der Wert eines Felds, wie er auf der Taste und beim Lesen dasteht; `nil`, wenn es leer ist und nichts zu bestätigen wäre.
    func wertText(_ feld: PruefFeld) -> String? {
        if let fraglich = fraglich(feld) { return fraglich }
        guard !istLeer(feld) else { return nil }
        switch feld {
        case .art: return art.titel
        case .datum: return datum?.local(date: .numeric, time: .omitted)
        case .name, .isin: return text(feld)
        case .stueck: return zahl(feld)?.eingabe ?? text(feld)
        case .kurs: return zahl(feld)?.kursGenau ?? text(feld)
        default: return zahl(feld)?.geldImmer ?? text(feld)
        }
    }

    /// Höchstens drei Angaben für den Lesemoment: nur, was so auf dem Beleg steht und nicht mehr geprüft werden muss.
    var gefunden: [(feld: PruefFeld, wert: String)] {
        guard let e = erkannt else { return [] }
        let felder: [PruefFeld] = [.stueck, .kurs, .betrag, .datum, .gebuehren, .isin]
        return Array(felder.filter { !offenePruefung.contains($0) && wieGelesen($0) && !(e.fremdwaehrung != nil && $0.istGeld) && !e.fundstelle($0).isEmpty }
            .compactMap { feld in wertText(feld).map { (feld: feld, wert: $0) } }.prefix(3))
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
            case .kauf, .verkauf, .bestand: return T("field.amount")
            }
        case .gebuehren: return T("field.fees")
        case .steuern: return T(steuerGutgeschrieben && kannGutschriftSein ? "field.taxes.credit" : "field.taxes")
        case .quellensteuer: return T("field.withholding")
        }
    }

    /// Was auf der Taste steht, die das Feld öffnet: immer mit dem Namen der Angabe.
    func eintragen(_ feld: PruefFeld) -> String {
        switch feld {
        case .art: return T("open.kind")
        case .datum: return T("open.date")
        case .name: return T("open.enter.security")
        case .isin: return T("open.enter.isin")
        case .stueck: return T("open.enter.pieces")
        case .kurs: return art == .ausschuettung ? T("open.enter.pershare") : T("open.enter.price")
        case .betrag: return art == .ausschuettung ? T("open.enter.gross") : art == .kauf || art == .verkauf ? T("open.enter.amount") : T("open.enter.sum")
        case .gebuehren: return T("open.enter.fees")
        case .steuern: return T("open.enter.taxes")
        case .quellensteuer: return T("open.enter.withholding")
        }
    }

    /// Dasselbe für eine Zahl, die schon dasteht und nicht stimmt; Kurswert und Bruttobetrag heißen hier einfach „Betrag“.
    func aendern(_ feld: PruefFeld) -> String {
        switch feld {
        case .kurs: return art == .ausschuettung ? T("open.fix.pershare") : T("open.fix.price")
        case .gebuehren: return T("open.fix.fees")
        case .steuern: return T("open.fix.taxes")
        case .quellensteuer: return T("open.fix.withholding")
        case .betrag, .art, .datum, .name, .isin, .stueck: return T("open.fix.sum")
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
            return Calendar.app.isDate(datum, inSameDayAs: tag)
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
        // Gelesen, aber nicht bewiesen: Die Zeile zeigt, wo es steht, auch wenn das Feld leer bleibt.
        let gelesen = wieGelesen(feld) || (istLeer(feld) && zurueckgehalten.contains(feld) && ([.datum, .gebuehren, .steuern, .quellensteuer].contains(feld) || fraglicheWerte[feld] != nil))
        // Eine Zahl in fremder Währung steht genau so auf dem Beleg.
        if gelesen || inFremderWaehrung?.feld == feld, !belegStellen(feld).isEmpty { return belegStellen(feld) }
        guard istLeer(feld), offenePruefung.contains(feld) else { return [] }
        return beschrifteteZeile(feld).map { [$0] } ?? []
    }

    /// Für die Lage des Ausschnitts und für den Marker eines offenen, leeren Felds: die Zeile, in der ein nicht gelesener Wert stehen müsste, wenn es genau eine gibt.
    func beschrifteteZeile(_ feld: PruefFeld) -> DokumentLeser.GeleseneZeile? {
        let treffer = beschrifteteZeilen(feld)
        return treffer.count == 1 ? treffer[0] : nil
    }

    private func beschrifteteZeilen(_ feld: PruefFeld) -> [DokumentLeser.GeleseneZeile] {
        let wort: String
        switch feld {
        case .datum: wort = "schlu(?:ss|ß)tag|handelstag|handelsdatum|ausführung(?:stag|sdatum)?\\b|zahltag"
        case .stueck: wort = "stück|stk|nominale|anzahl"
        case .kurs: wort = "(?:ausführungs)?kurs\\b"
        case .betrag: wort = art == .ausschuettung ? "brutto" : "kurswert"
        case .gebuehren: wort = "provision|\\w*gebühr|\\w*entgelt"
        case .steuern: wort = "(?:kapitalertrags?steuer|kest|kapest)\\b"
        case .quellensteuer: wort = "\\w*\\s?quellensteuer|qust"
        case .isin: wort = "isin"
        default: return []
        }
        return zeilen.filter { $0.text.trimmingCharacters(in: .whitespaces).lowercased().range(of: "^(?:" + wort + ")", options: .regularExpression) != nil }
    }

    /// Für einen Abzug, der nirgends steht: die Zeile mit der Summe, die nicht aufgeht.
    func summenStelle(_ feld: PruefFeld) -> DokumentLeser.GeleseneZeile? {
        guard [.gebuehren, .steuern, .quellensteuer].contains(feld), offenePruefung.contains(feld), let nummer = lage?.zeileAusmachend, zeilen.indices.contains(nummer) else { return nil }
        return zeilen[nummer]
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
        // Ein Depotauszug nennt keinen Kaufpreis: Der Betrag bleibt 0.
        let b = art == .bestand ? 0 : istLeer(.betrag) ? Rechner.runde(st * k) : wert(.betrag)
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
    var istAbzug: Bool { [.gebuehren, .steuern, .quellensteuer].contains(self) }
    var istGeld: Bool { [.kurs, .betrag, .gebuehren, .steuern, .quellensteuer].contains(self) }
    /// Nachkommastellen, die hier vorkommen: Geldbeträge haben zwei, Stück und Kurs bis zu acht.
    var stellen: Int { istGeld && self != .kurs ? 2 : 8 }
}

/// Apples Dokument-Kamera (erkennt Seitenränder, mehrere Seiten). Bilder bleiben auf dem Gerät.
struct DokumentKamera: UIViewControllerRepresentable {
    /// Die Kamera ging nicht auf, meist weil sie für Belego nicht erlaubt ist.
    let onFehler: () -> Void
    let onFertig: ([UIImage]) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onFehler: onFehler, onFertig: onFertig) }

    func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
        let kamera = VNDocumentCameraViewController()
        kamera.delegate = context.coordinator
        return kamera
    }

    func updateUIViewController(_ uiViewController: VNDocumentCameraViewController, context: Context) {}

    final class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
        let onFehler: () -> Void
        let onFertig: ([UIImage]) -> Void

        init(onFehler: @escaping () -> Void, onFertig: @escaping ([UIImage]) -> Void) {
            self.onFehler = onFehler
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
            onFehler()
        }
    }
}
