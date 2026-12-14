import SwiftUI
import VisionKit
import PhotoCore

/// Fahrgestellnummer mit der Kamera lesen: Strichcode (Tür, B-Säule), Schild an der Frontscheibe oder Fahrzeugschein.
/// Läuft ganz auf dem iPhone (Apple-Texterkennung), kein Foto wird gespeichert oder gesendet.
struct VinScannerView: View {
    @Environment(\.dismiss) private var dismiss
    let onFound: (VIN) -> Void

    /// Nur auf Geräten mit Texterkennung (ab iPhone XS) und erlaubter Kamera.
    @MainActor static var isAvailable: Bool {
        DataScannerViewController.isSupported && DataScannerViewController.isAvailable
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                VinScannerRepresentable { vin in
                    Haptics.success()
                    onFound(vin)
                    dismiss()
                }
                .ignoresSafeArea()
                Text(T("vin.scan.hint"))
                    .lupe(.body)
                    .foregroundStyle(Lupe.fg)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lupeBox()
                    .padding(Lupe.margin)
            }
            .navigationTitle(T("vin.scan.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
        }
    }
}

private struct VinScannerRepresentable: UIViewControllerRepresentable {
    let onFound: (VIN) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onFound: onFound) }

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let scanner = DataScannerViewController(
            recognizedDataTypes: [.barcode(symbologies: [.code39, .code128, .dataMatrix, .qr]), .text()],
            qualityLevel: .accurate,
            recognizesMultipleItems: true,
            isHighFrameRateTrackingEnabled: false,
            isHighlightingEnabled: true
        )
        scanner.delegate = context.coordinator
        return scanner
    }

    func updateUIViewController(_ scanner: DataScannerViewController, context: Context) {
        if !scanner.isScanning { try? scanner.startScanning() }
    }

    static func dismantleUIViewController(_ scanner: DataScannerViewController, coordinator: Coordinator) {
        scanner.stopScanning()
    }

    @MainActor
    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let onFound: (VIN) -> Void
        private var done = false

        init(onFound: @escaping (VIN) -> Void) { self.onFound = onFound }

        func dataScanner(_ dataScanner: DataScannerViewController, didAdd addedItems: [RecognizedItem],
                         allItems: [RecognizedItem]) {
            check(allItems)
        }

        func dataScanner(_ dataScanner: DataScannerViewController, didUpdate updatedItems: [RecognizedItem],
                         allItems: [RecognizedItem]) {
            check(allItems)
        }

        func dataScanner(_ dataScanner: DataScannerViewController, didTapOn item: RecognizedItem) {
            check([item])
        }

        private func check(_ items: [RecognizedItem]) {
            guard !done else { return }
            let lines: [String] = items.compactMap { item in
                switch item {
                case .barcode(let code): return code.payloadStringValue
                case .text(let text): return text.transcript
                @unknown default: return nil
                }
            }
            guard let vin = VIN.bestCandidate(in: lines) else { return }
            done = true
            onFound(vin)
        }
    }
}
