import SwiftUI
import VisionKit
import AVFoundation
import UIKit
import PhotoCore

/// Fahrgestellnummer mit der Kamera lesen: Strichcode (Tür, B-Säule), Schild an der Frontscheibe oder Fahrzeugschein.
/// Läuft ganz auf dem iPhone (Apple-Texterkennung), kein Foto wird gespeichert oder gesendet.
struct VinScannerView: View {
    @Environment(\.dismiss) private var dismiss
    let onFound: (VIN) -> Void

    @Environment(\.openURL) private var openURL
    @State private var access = CameraAccess.from(AVCaptureDevice.authorizationStatus(for: .video))

    /// Geräte mit Texterkennung (ab iPhone XS). Die Kamera-Erlaubnis zählt hier nicht: Sie wird erst nach dem Tippen gefragt.
    @MainActor static var isSupported: Bool { DataScannerViewController.isSupported }

    /// Darf die Kamera laufen? Reine Zuordnung (getestet).
    enum CameraAccess: Equatable {
        case ask, allowed, denied

        static func from(_ status: AVAuthorizationStatus) -> CameraAccess {
            switch status {
            case .authorized: return .allowed
            case .notDetermined: return .ask
            default: return .denied
            }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                if access == .allowed {
                    VinScannerRepresentable { vin in
                        Haptics.success()
                        onFound(vin)
                        dismiss()
                    }
                    .ignoresSafeArea()
                } else {
                    Lupe.bg.ignoresSafeArea()
                }
                if access == .denied {
                    denied
                } else {
                    Text(T("vin.scan.hint"))
                        .lupe(.body)
                        .foregroundStyle(Lupe.fg)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Lupe.bg, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .padding(Lupe.margin)
                }
            }
            .task {
                guard access == .ask else { return }
                access = await AVCaptureDevice.requestAccess(for: .video) ? .allowed : .denied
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

extension VinScannerView {
    /// Ohne Kamera: sagen, woran es liegt, und direkt zur Einstellung führen. Eintippen geht weiter.
    private var denied: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("vin.scan.denied.title")).lupe(.title).foregroundStyle(Lupe.fg)
                Text(T("vin.scan.denied.text")).font(.body).foregroundStyle(Lupe.mute)
                Button {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                } label: { Text(T("vin.scan.denied.settings")) }
                    .buttonStyle(LupeButtonStyle(kind: .accent))
                    .padding(.top, 8)
                Button { dismiss() } label: { Text(T("vin.scan.denied.type")) }.buttonStyle(QuietButtonStyle())
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(Lupe.margin)
            .frame(maxWidth: .infinity, alignment: .leading)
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
