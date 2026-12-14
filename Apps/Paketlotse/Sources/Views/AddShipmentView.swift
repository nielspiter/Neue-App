import SwiftUI
import SwiftData
import VisionKit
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
    @FocusState private var numberFocused: Bool

    @MainActor static var scannerAvailable: Bool {
        DataScannerViewController.isSupported && DataScannerViewController.isAvailable
    }

    private var candidates: [Carrier] { Carriers.detect(number) }
    private var chosen: Carrier? {
        if let carrierID { return Carriers.carrier(carrierID) }
        return candidates.count == 1 ? candidates[0] : nil
    }
    private var canSave: Bool { Carriers.normalize(number).count >= 6 && chosen != nil }

    var body: some View {
        NavigationStack {
            Form {
                if scanning {
                    Section {
                        LabelScanner { text in take(text) }
                            .frame(height: 260)
                            .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                            .listRowInsets(EdgeInsets())
                    } footer: {
                        Text(T("add.scan.footer"))
                    }
                }

                Section {
                    HStack {
                        TextField(T("add.number.placeholder"), text: $number)
                            .font(Typo.value(19, .body))
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .focused($numberFocused)
                            .onChange(of: number) { _, _ in carrierID = nil }
                            .accessibilityIdentifier("numberField")
                        PasteButton(payloadType: String.self) { strings in
                            if let s = strings.first { take(s) }
                        }
                        .labelStyle(.iconOnly)
                        .buttonBorderShape(.capsule)
                    }
                    if !AddShipmentView.scannerAvailable {
                        Text(T("add.scan.unavailable")).font(.caption).foregroundStyle(Palette.muted)
                    } else if !scanning {
                        Button { scanning = true } label: { Label(T("add.scan"), systemImage: "barcode.viewfinder") }
                    }
                } header: {
                    Text(T("add.number"))
                }

                if !Carriers.normalize(number).isEmpty {
                    carrierSection
                    Section(T("add.name")) {
                        TextField(T("add.name.placeholder"), text: $title)
                    }
                }
            }
            .onAppear { scanning = AddShipmentView.scannerAvailable && number.isEmpty }
            .navigationTitle(T("add.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("action.save"), action: save).bold().disabled(!canSave)
                        .accessibilityIdentifier("saveButton")
                }
            }
        }
    }

    /// Erkannt: eindeutig mit „Ändern“; mehrdeutig als Auswahl (Freigabetest: nie still falsch).
    @ViewBuilder
    private var carrierSection: some View {
        Section {
            if let c = chosen {
                HStack(spacing: 12) {
                    CarrierBadge(carrier: c, size: 34)
                    Text(carrierID == nil ? T("add.detected", c.displayName) : c.displayName)
                        .font(Typo.text(14, .heavy, .subheadline))
                        .foregroundStyle(Palette.good)
                        .padding(.horizontal, 6).padding(.vertical, 3)
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Palette.good, lineWidth: 2))
                        .rotationEffect(.degrees(-3))
                    Spacer()
                    Menu(T("action.change")) { carrierMenu }
                }
            } else {
                Text(candidates.isEmpty ? T("add.carrier.unknown") : T("add.carrier.ambiguous"))
                    .font(.subheadline).foregroundStyle(Palette.signal)
                ForEach(candidates.isEmpty ? Carriers.all : candidates) { c in
                    Button {
                        Haptics.tick()
                        carrierID = c.id
                    } label: {
                        HStack(spacing: 12) {
                            CarrierBadge(carrier: c, size: 30)
                            Text(c.displayName).foregroundStyle(.primary)
                        }
                    }
                }
                if !candidates.isEmpty {
                    Menu(T("add.carrier.other")) { carrierMenu }
                }
            }
        } header: {
            Text(T("add.carrier"))
        }
    }

    private var carrierMenu: some View {
        ForEach(Carriers.all) { c in
            Button(c.displayName) { carrierID = c.id }
        }
    }

    private func take(_ text: String) {
        guard let found = Carriers.extractNumber(from: text) ?? Carriers.candidates(in: text).first else { return }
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
        Task { _ = await Reminders.requestPermission() }
        nav.tab = .shipments
        dismiss()
    }
}

/// Kamera-Scanner für Etiketten (VisionKit). Tippen auf eine erkannte Zeile oder einen Strichcode übernimmt sie;
/// eine eindeutige Sendungsnummer wird auch ohne Tippen übernommen.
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
                if let s = text(of: item), let n = Carriers.extractNumber(from: s), Carriers.isCertain(n) {
                    done = true
                    onText(n)
                    return
                }
            }
        }
    }
}
