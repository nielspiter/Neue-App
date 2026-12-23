import SwiftUI
import SwiftData
import VisionKit
import AVFoundation
import PhotoCore

/// Sendung hinzufügen in höchstens 3 Tipps (SOLL.md P2): ＋ → Nummer antippen (Scanner) oder Einfügen → Speichern.
/// Der Scanner liest Text und Strichcodes mit der Texterkennung des iPhones; kein Bild wird gespeichert oder übertragen.
struct AddShipmentView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(AppNav.self) private var nav
    @State private var number = ""
    @State private var carrierID: String?
    @State private var title = ""
    @State private var scanning = false
    @State private var camera = CameraAccess.unknown
    @Environment(\.openURL) private var openURL
    @FocusState private var numberFocused: Bool
    @Environment(\.scenePhase) private var phase
    /// Liegt Text in der Zwischenablage? Nur nachsehen, nicht lesen (keine Rückfrage von iOS).
    @State private var canPaste = UIPasteboard.general.hasStrings
    /// Nur für Bildschirmfotos (`-shotScan YES`): Der Simulator hat keine Kamera.
    private var showsScanForShot: Bool { !scanning && UserDefaults.standard.bool(forKey: "shotScan") }

    private var scannerAvailable: Bool {
        camera == .allowed && DataScannerViewController.isSupported && DataScannerViewController.isAvailable
    }

    private var candidates: [Carrier] { Carriers.detect(number) }
    private var chosen: Carrier? {
        if let carrierID { return Carriers.carrier(carrierID) }
        return Carriers.isCertain(number) ? candidates.first : nil
    }
    private var canSave: Bool { Carriers.normalize(number).count >= 6 && chosen != nil }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(T("add.new")).font(Typo.head(32)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    if scanning {
                        VStack(alignment: .leading, spacing: 8) {
                            LabelScanner { text in take(text) }
                                .frame(height: 240)
                                .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                            Text(T("add.scan.footer")).font(Typo.text(13, .regular)).foregroundStyle(Palette.muted)
                        }
                    }
                    numberField
                    if Carriers.normalize(number).isEmpty {
                        // Genau ein farbiger Knopf: erst Einfügen, mit einer Nummer im Feld dann Speichern.
                        // Ist nichts kopiert, gäbe es nichts einzusetzen: Dann ist Scannen der eine farbige Knopf.
                        FlexRow(spacing: 10) {
                            if canPaste { PasteBar(onText: take).frame(height: 56).accessibilityIdentifier("pasteButton") }
                            if (scannerAvailable && !scanning) || showsScanForShot { scanButton }
                        }
                        if camera == .denied && DataScannerViewController.isSupported {
                            // Kamera vorhanden, aber nicht erlaubt. Ohne Kamera steht hier nichts.
                            Text(T("add.scan.denied")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                            Button(T("add.scan.settings")) {
                                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                            }
                            .font(Typo.text(15, .semibold)).foregroundStyle(Palette.accent).frame(minHeight: 44)
                        }
                    } else {
                        carrierSection
                        ClearField(T("add.name"), text: $title)
                            .font(Typo.text(17))
                            .padding(.vertical, 12)
                            .overlay(alignment: .bottom) { Rectangle().fill(Palette.slipEdge).frame(height: 1) }
                        Button(T("action.save"), action: save)
                            .buttonStyle(PinkButtonStyle())
                            .disabled(!canSave)
                            .accessibilityIdentifier("saveButton")
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.paper)
            .task {
                // Nur für Bildschirmfotos: `-shotNumber` füllt das Feld.
                if let n = UserDefaults.standard.string(forKey: "shotNumber") { take(n) }
                // Erst fragen, dann prüfen: Ohne Erlaubnis meldet der Scanner immer „nicht verfügbar“.
                camera = DataScannerViewController.isSupported ? await CameraAccess.request() : .denied
                scanning = scannerAvailable && number.isEmpty
                // Ohne Scanner gleich tippen lassen, sonst bliebe die halbe Seite leer.
                if !scannerAvailable, number.isEmpty { numberFocused = true }
            }
            .onChange(of: phase) { _, now in if now == .active { canPaste = UIPasteboard.general.hasStrings } }
            .onReceive(NotificationCenter.default.publisher(for: UIPasteboard.changedNotification)) { _ in canPaste = UIPasteboard.general.hasStrings }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } }
            }
        }
    }

    @ViewBuilder private var scanButton: some View {
        Group {
            if canPaste {
                Button { scanning = scannerAvailable } label: {
                    Text(T("add.scanShort")).font(Typo.text(17, .semibold)).foregroundStyle(Palette.ink)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .overlay(Capsule().strokeBorder(Palette.hole, lineWidth: 1))
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
            } else {
                Button(T("add.scanShort")) { scanning = scannerAvailable }.buttonStyle(PinkButtonStyle())
            }
        }
        .accessibilityLabel(T("add.scan"))
        .accessibilityIdentifier("scanButton")
    }

    private var numberField: some View {
        ClearField(T("add.number"), text: $number)
            .font(Typo.value(22))
            .textInputAutocapitalization(.characters)
            .autocorrectionDisabled()
            .submitLabel(.done)
            .focused($numberFocused)
            .onChange(of: number) { _, _ in carrierID = nil }
            .padding(.horizontal, 16)
            .frame(minHeight: 64)
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(numberFocused ? Palette.accent : Palette.slipEdge, lineWidth: numberFocused ? 2 : 1))
            .accessibilityIdentifier("numberField")
    }

    /// Erkannt: eindeutig mit „Ändern“; mehrdeutig als Auswahl (Freigabetest: nie still falsch).
    @ViewBuilder
    private var carrierSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let c = chosen {
                FlexRow(spacing: 10) {
                    HStack(spacing: 10) {
                        Circle().fill(Palette.hex(c.hue)).frame(width: 10, height: 10)
                        Text(carrierID == nil ? T("add.detected", c.displayName) : c.displayName).font(Typo.text(17)).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    Menu(T("action.change")) { carrierMenu }.font(Typo.text(15, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                }
                .frame(minHeight: 52)
            } else {
                Text(T(candidates.isEmpty ? "add.carrier.unknown" : candidates.count == 1 ? "add.carrier.maybe" : "add.carrier.ambiguous"))
                    .font(Typo.text(17)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 6)
                ForEach(candidates.isEmpty ? Carriers.all : candidates) { c in
                    Button {
                        Haptics.tick()
                        carrierID = c.id
                    } label: {
                        HStack(spacing: 10) {
                            Circle().fill(Palette.hex(c.hue)).frame(width: 10, height: 10)
                            Text(c.displayName).font(Typo.text(17)).foregroundStyle(Palette.ink)
                            Spacer(minLength: 0)
                        }
                        .frame(minHeight: 52)
                        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                if !candidates.isEmpty {
                    Menu(T("add.carrier.other")) { carrierMenu }.font(Typo.text(15, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                }
            }
        }
    }

    private var carrierMenu: some View {
        ForEach(Carriers.all) { c in
            Button(c.displayName) { carrierID = c.id }
        }
    }

    private func take(_ text: String) {
        let found = Carriers.fieldText(from: text)
        guard !found.isEmpty else { return }
        Haptics.success()
        number = found
        carrierID = nil
        scanning = false
    }

    private func save() {
        guard let c = chosen else { return }
        let s = Shipment(number: number, carrierID: c.id, title: title.trimmingCharacters(in: .whitespaces))
        context.insert(s)
        try? context.save()
        Haptics.success()
        Task { await ReminderPlanner.askAndRefresh(context) }
        nav.tab = .shipments
        dismiss()
    }
}

/// Kamera-Erlaubnis: erst fragen, dann den Scanner öffnen.
enum CameraAccess: Equatable {
    case unknown, allowed, denied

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
            done = true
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
