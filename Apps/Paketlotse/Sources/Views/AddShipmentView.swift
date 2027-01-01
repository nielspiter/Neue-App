import SwiftUI
import SwiftData
import UIKit
import VisionKit
import AVFoundation
import PhotoCore

/// Neue Sendung in höchstens drei Tipps: Etikett antippen oder Nummer einfügen, dann speichern.
/// Der Scanner liest Text und Strichcodes mit der Texterkennung des iPhones; kein Bild wird gespeichert oder übertragen.
struct AddShipmentView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var stufe
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @Environment(AppNav.self) private var nav
    @Query private var shipments: [Shipment]
    @State private var number = ""
    @State private var carrierID: String?
    @State private var title = ""
    @State private var camera = CameraAccess.unknown
    /// Liegt Text in der Zwischenablage? Nur nachsehen, nicht lesen (keine Rückfrage von iOS).
    @State private var canPaste = UIPasteboard.general.hasStrings
    /// Eingesetzt oder angetippt, aber ohne Nummer darin: Das Feld bleibt leer, darunter steht warum.
    @State private var fehler: Herkunft?
    /// Etikett gelesen: Der Klebestreifen läuft über die Oberkante, dann erst steht die Nummer da.
    @State private var gelesen = false
    @State private var nichtGesichert = false
    /// Gespeichert, das Blatt geht zu: Die eben angelegte Sendung ist keine doppelte.
    @State private var gesichert = false
    @FocusState private var feld: Feld?

    private enum Feld { case nummer, name }

    /// Woher ein Text kommt. Findet sich darin keine Nummer, sagt die Meldung genau das.
    enum Herkunft {
        case einsetzen, antippen

        var meldung: String { T(self == .einsetzen ? "add.paste.none" : "add.notFound") }
    }

    private var scannerAvailable: Bool {
        camera == .allowed && DataScannerViewController.isSupported && DataScannerViewController.isAvailable
    }

    /// Mit Kamera leert „Neu scannen“ das Feld und führt zurück zum Scanner; das kleine Kreuz im Feld täte dasselbe und entfällt dann.
    private var neuScannenDa: Bool { !clean.isEmpty && (scannerAvailable || Foto.kamera) }

    private var clean: String { Carriers.normalize(number) }
    private var candidates: [Carrier] { Carriers.detect(number) }
    private var chosen: Carrier? {
        if let carrierID { return Carriers.carrier(carrierID) }
        return Carriers.isCertain(number) ? candidates.first : nil
    }
    /// Dieselbe Nummer steht schon offen in der Liste: ein zweites Mal hieße alles doppelt.
    private var vorhanden: Shipment? { gesichert ? nil : Ledger.schonOffen(number, in: shipments) }
    private var genug: Bool { clean.count >= 6 }
    /// Die Nummer passt zu mehreren Diensten: Man wählt auf dieser Seite, der Knopf darunter speichert.
    private var zurWahl: Bool {
        guard !Carriers.isCertain(number), !candidates.isEmpty else { return false }
        return carrierID == nil || candidates.contains { $0.id == carrierID }
    }

    var body: some View {
        VStack(spacing: 0) {
            Kopfzeile(links: .schliessen, aktion: { dismiss() }) {
                if neuScannenDa { neuScannen }
            }
            .padding(.horizontal, Mass.rand)
            GeometryReader { platz in
                ScrollView {
                    // Das Nummernfeld bleibt an derselben Stelle im Aufbau, damit es beim Tippen den Zeiger nicht verliert.
                    VStack(alignment: .leading, spacing: 0) {
                        if clean.isEmpty || vorhanden != nil { titel.padding(.bottom, Mass.eng) } else { dienst }
                        numberField
                        if clean.isEmpty { unterLeeremFeld } else if let vorhanden { schonDa(vorhanden) } else { nameUndSichern }
                    }
                    .padding(.horizontal, Mass.rand)
                    .frame(maxWidth: Mass.breiteste, alignment: .leading)
                    // Der Sucher füllt, was übrig bleibt.
                    .frame(maxWidth: .infinity, minHeight: platz.size.height, alignment: .top)
                }
                .scrollDismissesKeyboard(.interactively)
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .background(Palette.grund.ignoresSafeArea())
        .sicherHinweis($nichtGesichert)
        .task {
            // Auf dem Start eingesetzt: Die Nummer steht schon da, nach der Kamera fragt die App erst, wenn das Feld geleert wird.
            let text = nav.nimmEingesetztes()
            if let text { take(text, .einsetzen) }
            if text.map({ Carriers.fieldText(from: $0).isEmpty }) ?? true { await frageKamera() }
            if let n = Foto.nummer { take(n, .einsetzen) }
            if let d = Foto.dienst {
                // Eine neue Nummer setzt die Wahl zurück, darum erst danach wählen.
                try? await Task.sleep(for: .milliseconds(500))
                carrierID = d
            }
            // Ohne Scanner gleich tippen lassen, sonst bliebe die halbe Seite leer.
            if camera == .missing, clean.isEmpty, !Foto.kamera { feld = .nummer }
        }
        .onChange(of: clean.isEmpty) { _, leer in if leer, camera == .unknown { Task { await frageKamera() } } }
        .onChange(of: phase) { _, now in if now == .active { canPaste = UIPasteboard.general.hasStrings } }
        .onReceive(NotificationCenter.default.publisher(for: UIPasteboard.changedNotification)) { _ in canPaste = UIPasteboard.general.hasStrings }
    }

    /// Erst fragen, dann prüfen: Ohne Erlaubnis meldet der Scanner immer „nicht verfügbar“.
    private func frageKamera() async {
        camera = DataScannerViewController.isSupported ? await CameraAccess.request() : .missing
        if Foto.keineErlaubnis { camera = .denied }
    }

    // MARK: Noch keine Nummer

    private var titel: some View {
        ueberschrift(T("add.new")).padding(.top, Mass.titelUnterKopf)
    }

    /// Steht rechts im leeren Nummernfeld, bei sehr großer Schrift darunter. Liegt nichts in der Zwischenablage, gäbe es nichts
    /// einzufügen, und iOS zeigte den Knopf nur blass und gesperrt: Dann entfällt er.
    private var einfuegen: some View {
        PasteBar(onText: { take($0, .einsetzen) }).fixedSize().accessibilityIdentifier("pasteButton")
    }

    @ViewBuilder
    private var unterLeeremFeld: some View {
        if let fehler { FehlerText(text: fehler.meldung).padding(.top, Mass.eng).accessibilityIdentifier("notFound") }
        if stufe.isAccessibilitySize, canPaste { einfuegen.padding(.top, Mass.luecke) }
        if scannerAvailable || Foto.kamera {
            sucher.padding(.top, Mass.luecke)
        } else if camera == .denied {
            hinweis(T("add.scan.denied")).padding(.top, Mass.luecke)
            Button(T("add.scan.settings")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            .buttonStyle(KnopfStil())
            .accessibilityIdentifier("openSettings")
            .padding(.vertical, Mass.luecke)
        }
    }

    /// Einen Auslöser gibt es nicht: Strichcodes und eindeutige Nummern übernimmt die App von selbst, alles andere beim Antippen.
    private var sucher: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("add.scan.title")).schrift(.lage).foregroundStyle(Palette.text).accessibilityAddTraits(.isHeader)
            hinweis(T("add.scan.auto")).padding(.bottom, Mass.knopf)
            ZStack {
                Palette.einfuegen
                if scannerAvailable {
                    LabelScanner { vomEtikett($0) }.accessibilityLabel(T("add.scan"))
                    EtikettFeld(farbe: .white, gelesen: gelesen).shadow(color: .black.opacity(0.4), radius: 3, y: 1)
                } else {
                    // Kleiner als der Rahmen: Man sieht, wohin das Etikett soll.
                    if fehler == nil { Foto.Etikett().scaleEffect(0.8) }
                    EtikettFeld(farbe: Palette.text, gelesen: gelesen)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 200, maxHeight: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            Text(T("add.scan.footer")).schrift(.klein).foregroundStyle(Palette.neben).fixedSize(horizontal: false, vertical: true).padding(.top, Mass.eng)
                // Ohne Home-Balken hat der Bildschirm unten keinen eigenen Rand.
                .padding(.bottom, Mass.niedrig ? 16 : 0)
        }
    }

    private func hinweis(_ text: String) -> some View {
        Text(text).schrift(.unterzeile).foregroundStyle(Palette.neben).fixedSize(horizontal: false, vertical: true)
    }

    private func ueberschrift(_ text: String) -> some View {
        Getrennt(text).foregroundStyle(Palette.text).fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private var neuScannen: some View {
        Button {
            number = ""
            title = ""
            fehler = nil
            feld = nil
        } label: {
            Text(T("add.rescan")).schrift(.mittel).foregroundStyle(Palette.neben).frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("rescan")
    }

    // MARK: Nummer da

    /// Eindeutig erkannt: der Dienst als Titel. Sonst wählt der Nutzer (nie still falsch).
    @ViewBuilder
    private var dienst: some View {
        if let c = chosen, !zurWahl {
            let name = carrierID == nil ? T("add.detected", c.displayName) : c.displayName
            // Bei sehr großer Schrift die kurze Fassung: So bleibt „Speichern“ näher.
            let anderer = T(stufe.isAccessibilitySize ? "add.carrier.other" : "add.carrier.change")
            Kopf(titel: carrierID == nil ? name.zweizeilig : name, unterText: anderer, motiv: .paket(PaketForm(.gleich), band: 0)) {
                Menu { carrierMenu } label: { WahlWert(text: anderer, stil: .unterzeile, farbe: Palette.neben, links: true) }
                    .padding(.vertical, -11)
            }
            .accessibilityIdentifier("carrierTitle")
            .padding(.top, Mass.titelUnterKopf)
            .padding(.bottom, Mass.eng)
        } else if genug {
            ueberschrift(T("add.carrier.which")).padding(.top, Mass.titelUnterKopf)
            hinweis(T(candidates.isEmpty ? "add.carrier.unknown" : candidates.count == 1 ? "add.carrier.maybe" : "add.carrier.ambiguous"))
                .padding(.top, Mass.eng).padding(.bottom, Mass.luecke)
            if candidates.isEmpty {
                ForEach(Carriers.all) { c in
                    PfeilZeile(c.displayName) {
                        Haptics.tick()
                        carrierID = c.id
                    }
                }
            } else {
                ForEach(candidates) { kandidat($0) }
                Menu { carrierMenu } label: { PfeilInhalt(titel: T("add.carrier.other"), auswahl: true, einzug: 36) }
            }
            Linie().padding(.bottom, Mass.knopf)
        } else {
            titel.padding(.bottom, Mass.eng)
        }
    }

    /// Dienst zum Ankreuzen; weiter geht es erst mit „Speichern“.
    private func kandidat(_ c: Carrier) -> some View {
        let an = carrierID == c.id
        return Button {
            Haptics.tick()
            carrierID = c.id
        } label: {
            // Kreis 22 und Abstand 14: Bei 36 beginnt auch „Anderer Dienst“ darunter.
            HStack(spacing: 14) {
                Wahlkreis(an: an)
                Text(c.displayName).schrift(an ? .stark : .zeile).foregroundStyle(Palette.text)
                    .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.vertical, 4)
            .frame(minHeight: 52)
            .overlay(alignment: .top) { Linie() }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(an ? .isSelected : [])
        .accessibilityIdentifier("carrier-" + c.id)
    }

    private var carrierMenu: some View {
        ForEach(Carriers.all) { c in
            Button(c.displayName) { carrierID = c.id }
        }
    }

    private var numberField: some View {
        HStack(spacing: 12) {
            // Bei sehr großer Schrift in mehreren Zeilen, sonst wäre die Nummer abgeschnitten.
            ClearField(T("add.number"), text: $number, axis: stufe.isAccessibilitySize ? .vertical : .horizontal)
                .schrift(.zeile)
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .focused($feld, equals: .nummer)
                .onChange(of: number) { _, neu in
                    carrierID = nil
                    fehler = nil
                    if neu.contains("\n") { number = neu.replacingOccurrences(of: "\n", with: "") }
                }
                .accessibilityIdentifier("numberField")
            if !number.isEmpty, !neuScannenDa {
                Button { number = "" } label: {
                    Zeichen(name: "xmark", groesse: 15).foregroundStyle(Palette.neben)
                        .frame(width: 44, height: 44, alignment: .trailing).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("action.remove"))
            } else if number.isEmpty, canPaste, !stufe.isAccessibilitySize {
                einfuegen
            }
        }
        .modifier(FeldLinie(aktiv: feld == .nummer, fehler: fehler != nil))
    }

    /// Der eine Weg weiter: zur Sendung, die es schon gibt.
    private func schonDa(_ s: Shipment) -> some View {
        VStack(alignment: .leading, spacing: Mass.luecke) {
            hinweis(T("add.duplicate", s.displayTitle)).accessibilityIdentifier("duplicate")
            Button(T("start.openShipment")) {
                Haptics.tick()
                nav.tab = .shipments
                nav.path = [.sendung(s.uuid)]
                dismiss()
            }
            .buttonStyle(KnopfStil())
            .accessibilityIdentifier("openExisting")
        }
        .padding(.vertical, Mass.luecke)
    }

    @ViewBuilder
    private var nameUndSichern: some View {
        ClearField(T("add.name"), text: $title)
            .schrift(.zeile)
            .submitLabel(.done)
            .focused($feld, equals: .name)
            .accessibilityIdentifier("nameField")
            .modifier(FeldLinie(aktiv: feld == .name))
        Button(T("action.save"), action: save)
            .buttonStyle(KnopfStil())
            .disabled(!genug || chosen == nil)
            .accessibilityIdentifier("saveButton")
            .padding(.vertical, Mass.luecke)
    }

    private func vomEtikett(_ text: String) {
        guard !gelesen else { return }
        guard !ruhig, !Carriers.fieldText(from: text).isEmpty else { return take(text, .antippen) }
        withAnimation(.easeOut(duration: 0.3)) { gelesen = true }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(300))
            gelesen = false
            // Inzwischen von Hand eingetragen: Das gilt.
            if clean.isEmpty { take(text, .antippen) }
        }
    }

    private func take(_ text: String, _ herkunft: Herkunft) {
        let found = Carriers.fieldText(from: text)
        guard !found.isEmpty else {
            Haptics.warning()
            fehler = herkunft
            UIAccessibility.post(notification: .announcement, argument: herkunft.meldung)
            return
        }
        Haptics.success()
        fehler = nil
        number = Carriers.extractNumber(from: text) == nil ? found : Carriers.grouped(found)
        carrierID = nil
        // Der Dienst steht fest: Es fehlt höchstens noch der Name.
        feld = nil
        guard Carriers.isCertain(found) else { return }
        Task {
            // Das Namensfeld entsteht erst mit der Nummer; vorher ginge der Zeiger verloren.
            try? await Task.sleep(for: .milliseconds(350))
            if !clean.isEmpty, vorhanden == nil { feld = .name }
        }
    }

    private func save() {
        // Ein zweiter Tipp, während das Blatt schließt, legt nicht noch eine an.
        guard !gesichert, let c = chosen else { return }
        let s = Shipment(number: number, carrierID: c.id, title: title.trimmingCharacters(in: .whitespacesAndNewlines))
        context.insert(s)
        guard context.sichern(meldet: false) else { return nichtGesichert = true }
        gesichert = true
        Haptics.success()
        nav.angelegt(s)
        dismiss()
    }
}

/// Eingabefeld mit Linie darunter, beim Tippen in Textfarbe, bei einem Fehler rot.
private struct FeldLinie: ViewModifier {
    let aktiv: Bool
    var fehler = false
    @Environment(\.dynamicTypeSize) private var stufe

    func body(content: Content) -> some View {
        content.padding(.vertical, stufe.isAccessibilitySize ? 10 : 0).frame(minHeight: 56)
            .overlay(alignment: .bottom) {
                if fehler { FehlerLinie() } else { Rectangle().fill(aktiv ? Palette.text : Palette.linie).frame(height: 1).accessibilityHidden(true) }
            }
    }
}

/// Nur für Bildschirmfotos: Der Simulator hat keine Kamera und keine Erlaubnis dafür.
private enum Foto {
    static var kamera: Bool { UserDefaults.standard.bool(forKey: "shotScan") }
    static var keineErlaubnis: Bool { UserDefaults.standard.string(forKey: "shotCamera") == "denied" }
    static var nummer: String? { UserDefaults.standard.string(forKey: "shotNumber") }
    static var dienst: String? { UserDefaults.standard.string(forKey: "shotCarrier") }

    /// Gezeichnetes Etikett anstelle des Livebilds.
    struct Etikett: View {
        private static let balken: [CGFloat] = [2, 3, 2, 4, 3, 2, 6, 2, 2, 3, 4, 2, 3, 4, 2, 2, 6, 3, 2, 4, 2, 2, 4, 3, 2, 3, 6, 2, 3, 2, 4, 4, 2, 3, 2, 2, 6, 3, 4, 2, 3, 2, 2, 4,
                                                6, 2, 2, 3, 3, 4, 2, 2, 4, 3, 2, 6, 2, 3, 4, 2, 3, 2, 2, 4, 6, 3]

        var body: some View {
            VStack(alignment: .leading, spacing: 0) {
                Capsule().fill(Palette.dynamic(0x93A6C3, 0x93A6C3)).frame(width: 88, height: 6)
                Capsule().fill(Palette.dynamic(0xCFDFF5, 0xCFDFF5)).frame(width: 56, height: 6).padding(.top, 8)
                Canvas { ctx, groesse in
                    let mass = groesse.width / Self.balken.reduce(0, +)
                    var x: CGFloat = 0
                    for (i, breite) in Self.balken.enumerated() {
                        if i.isMultiple(of: 2) { ctx.fill(Path(CGRect(x: x, y: 0, width: breite * mass, height: groesse.height)), with: .color(tinte)) }
                        x += breite * mass
                    }
                }
                .frame(width: 184, height: 64).padding(.top, 14)
                Text(Carriers.grouped("1Z999AA10123456784")).font(.system(size: 13, weight: .medium)).foregroundStyle(tinte).fixedSize().padding(.top, 8)
            }
            .padding(.horizontal, 26).padding(.vertical, 20)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 6))
            .rotationEffect(.degrees(-4))
            .accessibilityHidden(true)
        }

        private var tinte: Color { Palette.dynamic(0x10151F, 0x10151F) }
    }
}

/// Rahmen für das Etikett: 300 mal 150, an der Oberkante mit einem Stück Klebeband.
private struct EtikettFeld: View {
    let farbe: Color
    let gelesen: Bool
    private static let breite: CGFloat = 300

    var body: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(farbe, lineWidth: 2)
            .frame(width: Self.breite, height: 150)
            .overlay(alignment: .top) {
                BandRest().fill(Palette.band).frame(width: gelesen ? Self.breite : 64, height: 16).offset(y: -7)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Kamera-Erlaubnis: erst fragen, dann den Scanner öffnen.
enum CameraAccess: Equatable {
    case unknown, allowed, denied
    /// Dieses Gerät kann keine Etiketten lesen.
    case missing

    static func request() async -> CameraAccess {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: return .allowed
        case .notDetermined: return await AVCaptureDevice.requestAccess(for: .video) ? .allowed : .denied
        default: return .denied
        }
    }
}

/// Kamera-Scanner für Etiketten (VisionKit). Tippen auf eine erkannte Zeile oder einen Strichcode übernimmt sie;
/// ohne Tippen nur Strichcodes und eindeutige Nummern (nie eine bloße Ziffernfolge wie eine Telefonnummer).
struct LabelScanner: UIViewControllerRepresentable {
    let onText: (String) -> Void

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let vc = DataScannerViewController(
            recognizedDataTypes: [.barcode(), .text()],
            qualityLevel: .balanced,
            recognizesMultipleItems: true,
            isHighFrameRateTrackingEnabled: false,
            isHighlightingEnabled: true
        )
        vc.delegate = context.coordinator
        try? vc.startScanning()
        return vc
    }

    func updateUIViewController(_ vc: DataScannerViewController, context: Context) {}

    static func dismantleUIViewController(_ vc: DataScannerViewController, coordinator: Coordinator) {
        vc.stopScanning()
    }

    func makeCoordinator() -> Coordinator { Coordinator(onText: onText) }

    @MainActor
    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let onText: (String) -> Void
        private var done = false

        init(onText: @escaping (String) -> Void) { self.onText = onText }

        private func text(of item: RecognizedItem) -> String? {
            switch item {
            case .text(let t): return t.transcript
            case .barcode(let b): return b.payloadStringValue
            @unknown default: return nil
            }
        }

        func dataScanner(_ dataScanner: DataScannerViewController, didTapOn item: RecognizedItem) {
            guard let s = text(of: item) else { return }
            // Ohne Nummer im Text geht das Lesen von selbst weiter.
            done = !Carriers.fieldText(from: s).isEmpty
            onText(s)
        }

        func dataScanner(_ dataScanner: DataScannerViewController, didAdd addedItems: [RecognizedItem], allItems: [RecognizedItem]) {
            guard !done else { return }
            for item in addedItems {
                var isBarcode = false
                if case .barcode = item { isBarcode = true }
                if let s = text(of: item), let n = Carriers.autoPick(s, isBarcode: isBarcode) {
                    done = true
                    onText(n)
                    return
                }
            }
        }
    }
}
