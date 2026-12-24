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
    @Environment(AppNav.self) private var nav
    @State private var number = ""
    @State private var carrierID: String?
    @State private var title = ""
    @State private var camera = CameraAccess.unknown
    /// Liegt Text in der Zwischenablage? Nur nachsehen, nicht lesen (keine Rückfrage von iOS).
    @State private var canPaste = UIPasteboard.general.hasStrings
    /// Eingefügt oder angetippt, aber ohne Nummer darin: Das Feld bleibt leer, darunter steht warum.
    @State private var nichtsGefunden = false
    @FocusState private var feld: Feld?

    private enum Feld { case nummer, name }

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
            ScrollView {
                // Das Nummernfeld bleibt an derselben Stelle im Aufbau, damit es beim Tippen den Zeiger nicht verliert.
                VStack(alignment: .leading, spacing: 0) {
                    if clean.isEmpty { aufnahme } else { dienst }
                    numberField
                    if clean.isEmpty { unterLeeremFeld } else { nameUndSichern }
                }
                .padding(.horizontal, Mass.rand)
                .padding(.bottom, 24)
                .frame(maxWidth: Mass.breiteste, alignment: .leading)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(Palette.grund.ignoresSafeArea())
        .task {
            // Erst fragen, dann prüfen: Ohne Erlaubnis meldet der Scanner immer „nicht verfügbar“.
            camera = DataScannerViewController.isSupported ? await CameraAccess.request() : .missing
            if Foto.keineErlaubnis { camera = .denied }
            if let n = Foto.nummer { take(n) }
            if let d = Foto.dienst {
                // Eine neue Nummer setzt die Wahl zurück, darum erst danach wählen.
                try? await Task.sleep(for: .milliseconds(500))
                carrierID = d
            }
            // Ohne Scanner gleich tippen lassen, sonst bliebe die halbe Seite leer.
            if camera == .missing, clean.isEmpty, !Foto.kamera { feld = .nummer }
        }
        .onChange(of: phase) { _, now in if now == .active { canPaste = UIPasteboard.general.hasStrings } }
        .onReceive(NotificationCenter.default.publisher(for: UIPasteboard.changedNotification)) { _ in canPaste = UIPasteboard.general.hasStrings }
    }

    // MARK: Noch keine Nummer

    @ViewBuilder
    private var aufnahme: some View {
        ueberschrift(T("add.new")).padding(.bottom, 24)
        if scannerAvailable || Foto.kamera {
            Group {
                if scannerAvailable { LabelScanner { take($0) } } else { Foto.Kamerabild() }
            }
            .frame(height: Mass.niedrig ? 180 : 240)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .accessibilityLabel(T("add.scan"))
            .padding(.bottom, 12)
            hinweis(T("add.scan.footer"))
        } else if camera == .denied {
            hinweis(T("add.scan.denied"))
            Button(T("add.scan.settings")) {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            .buttonStyle(KnopfStil())
            .accessibilityIdentifier("openSettings")
            .padding(.bottom, 32)
        }
    }

    /// Steht rechts im leeren Nummernfeld, bei sehr großer Schrift darunter. Liegt nichts in der Zwischenablage, gäbe es nichts
    /// einzufügen, und iOS zeigte den Knopf nur blass und gesperrt: Dann entfällt er.
    private var einfuegen: some View {
        PasteBar(onText: take).fixedSize().accessibilityIdentifier("pasteButton")
    }

    @ViewBuilder
    private var unterLeeremFeld: some View {
        if nichtsGefunden {
            Text(T("add.notFound")).schrift(.neben).foregroundStyle(Palette.text).fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
                .accessibilityIdentifier("notFound")
        }
        if stufe.isAccessibilitySize, canPaste { einfuegen.padding(.top, 20) }
    }

    private func hinweis(_ text: String) -> some View {
        Text(text).schrift(.neben).foregroundStyle(Palette.neben).fixedSize(horizontal: false, vertical: true).padding(.bottom, 28)
    }

    private func ueberschrift(_ text: String) -> some View {
        Getrennt(text).foregroundStyle(Palette.text).fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .padding(.top, 8)
    }

    private var neuScannen: some View {
        Button {
            number = ""
            title = ""
            feld = nil
        } label: {
            Text(T("add.rescan")).schrift(.stark).foregroundStyle(Palette.neben).frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("rescan")
    }

    // MARK: Nummer da

    /// Eindeutig erkannt: der Dienst als Titel. Sonst wählt der Nutzer (nie still falsch).
    @ViewBuilder
    private var dienst: some View {
        if let c = chosen, !zurWahl {
            if !stufe.isAccessibilitySize, !Mass.niedrig {
                PaketBild(form: PaketForm(.gleich), breite: 150, hoehe: 96, band: 0)
                    .frame(width: 150, height: 96, alignment: .bottomLeading)
                    .padding(.top, 8).padding(.bottom, 8)
            }
            ueberschrift(carrierID == nil ? T("add.detected", c.displayName) : c.displayName).accessibilityIdentifier("carrierTitle")
            Menu { carrierMenu } label: {
                // Bei sehr großer Schrift die kurze Fassung: So bleibt „Speichern“ über der Tastatur.
                WahlWert(text: T(stufe.isAccessibilitySize ? "add.carrier.other" : "add.carrier.change"), stil: .unterzeile, farbe: Palette.neben)
            }
            .padding(.vertical, stufe.isAccessibilitySize ? 0 : -4)
            .padding(.bottom, stufe.isAccessibilitySize ? 16 : 0)
        } else if genug {
            ueberschrift(T("add.carrier.which"))
            Text(T(candidates.isEmpty ? "add.carrier.unknown" : candidates.count == 1 ? "add.carrier.maybe" : "add.carrier.ambiguous"))
                .schrift(.neben).foregroundStyle(Palette.neben).fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4).padding(.bottom, 16)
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
            Linie().padding(.bottom, 12)
        } else {
            ueberschrift(T("add.new")).padding(.bottom, 16)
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
                    nichtsGefunden = false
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
        .modifier(FeldLinie(aktiv: feld == .nummer, hoehe: 56))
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
            .padding(.top, 20)
    }

    private func take(_ text: String) {
        let found = Carriers.fieldText(from: text)
        guard !found.isEmpty else {
            Haptics.warning()
            nichtsGefunden = true
            UIAccessibility.post(notification: .announcement, argument: T("add.notFound"))
            return
        }
        Haptics.success()
        number = Carriers.extractNumber(from: text) == nil ? found : Carriers.grouped(found)
        carrierID = nil
        // Der Dienst steht fest: Es fehlt höchstens noch der Name.
        feld = nil
        guard Carriers.isCertain(found) else { return }
        Task {
            // Das Namensfeld entsteht erst mit der Nummer; vorher ginge der Zeiger verloren.
            try? await Task.sleep(for: .milliseconds(350))
            if !clean.isEmpty { feld = .name }
        }
    }

    private func save() {
        guard let c = chosen else { return }
        let s = Shipment(number: number, carrierID: c.id, title: title.trimmingCharacters(in: .whitespacesAndNewlines))
        context.insert(s)
        try? context.save()
        Haptics.success()
        Task { await ReminderPlanner.askAndRefresh(context) }
        nav.angelegt(s)
        dismiss()
    }
}

/// Eingabefeld mit Linie darunter, beim Tippen in Textfarbe.
private struct FeldLinie: ViewModifier {
    let aktiv: Bool
    var hoehe: CGFloat = 52
    @Environment(\.dynamicTypeSize) private var stufe

    func body(content: Content) -> some View {
        content.padding(.vertical, stufe.isAccessibilitySize ? 10 : 0).frame(minHeight: hoehe)
            .overlay(alignment: .bottom) { Rectangle().fill(aktiv ? Palette.text : Palette.linie).frame(height: 1).accessibilityHidden(true) }
    }
}

/// Nur für Bildschirmfotos: Der Simulator hat keine Kamera und keine Erlaubnis dafür.
private enum Foto {
    static var kamera: Bool { UserDefaults.standard.bool(forKey: "shotScan") }
    static var keineErlaubnis: Bool { UserDefaults.standard.string(forKey: "shotCamera") == "denied" }
    static var nummer: String? { UserDefaults.standard.string(forKey: "shotNumber") }
    static var dienst: String? { UserDefaults.standard.string(forKey: "shotCarrier") }

    struct Kamerabild: View {
        var body: some View {
            Palette.neben.overlay { Image(systemName: "barcode.viewfinder").font(.system(size: 64)).foregroundStyle(Palette.grund) }
        }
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
