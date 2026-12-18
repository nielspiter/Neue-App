import SwiftUI
import PhotoCore
import PhotosUI
import Vision
import VisionKit

/// Bordkarte scannen (SOLL.md, eigener Nutzen): Strichcode mit der Kamera oder aus einem Foto/Bildschirmfoto lesen.
/// Alles auf dem Gerät; das Bild wird weder gespeichert noch übertragen, der Name auf der Bordkarte wird nicht übernommen.
struct BoardingPassScanView: View {
    var onPass: (BoardingPass) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var message: String?
    @State private var photo: PhotosPickerItem?
    @State private var done = false

    private var liveAvailable: Bool { DataScannerViewController.isSupported && DataScannerViewController.isAvailable }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ZStack {
                    if liveAvailable {
                        LiveBarcodeScanner(onCode: handle)
                            .ignoresSafeArea(edges: .horizontal)
                    } else {
                        VStack(spacing: 10) {
                            Image(systemName: "barcode.viewfinder").font(.system(size: 40, weight: .light))
                            Text(T("scan.noCamera")).font(Typo.text(15)).multilineTextAlignment(.center)
                        }
                        .foregroundStyle(Palette.muted)
                        .padding(24)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Palette.surface)

                VStack(alignment: .leading, spacing: 12) {
                    Text(T("scan.hint")).font(Typo.text(15)).foregroundStyle(Palette.ink)
                    if let message {
                        Text(message).font(Typo.text(14, .semibold)).foregroundStyle(Palette.signal)
                            .accessibilityIdentifier("scanMessage")
                    }
                    PhotosPicker(selection: $photo, matching: .images) {
                        Label(T("scan.fromPhoto"), systemImage: "photo")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(BlockButtonStyle(outlined: true))
                    Text(T("scan.privacy")).font(Typo.text(12, .regular, .caption)).foregroundStyle(Palette.muted)
                }
                .padding(18)
                .background(Palette.paper)
            }
            .navigationTitle(T("scan.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("action.cancel")) { dismiss() } }
            }
            .onChange(of: photo) { _, item in
                guard let item else { return }
                Task { await read(item) }
            }
        }
    }

    private func handle(_ code: String) {
        guard !done else { return }
        if let pass = try? BoardingPass.parse(code) {
            done = true
            Haptics.success()
            dismiss()
            onPass(pass)
        } else {
            message = T("scan.notPass")
        }
    }

    private func read(_ item: PhotosPickerItem) async {
        guard let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data)?.cgImage else {
            await MainActor.run { message = T("scan.noCode") }
            return
        }
        let codes = await Self.barcodes(in: image)
        await MainActor.run {
            if let pass = codes.lazy.compactMap({ try? BoardingPass.parse($0) }).first {
                done = true
                Haptics.success()
                dismiss()
                onPass(pass)
            } else {
                message = codes.isEmpty ? T("scan.noCode") : T("scan.notPass")
            }
            photo = nil
        }
    }

    /// Strichcodes (PDF417, Aztec, QR, Data Matrix) in einem Bild finden – auf dem Gerät mit Vision.
    static func barcodes(in image: CGImage) async -> [String] {
        await withCheckedContinuation { cont in
            DispatchQueue.global(qos: .userInitiated).async {
                let request = VNDetectBarcodesRequest()
                request.symbologies = [.pdf417, .aztec, .qr, .dataMatrix]
                let handler = VNImageRequestHandler(cgImage: image, options: [:])
                try? handler.perform([request])
                let found = (request.results ?? []).compactMap(\.payloadStringValue)
                cont.resume(returning: found)
            }
        }
    }
}

/// Kamera-Sucher für Strichcodes (VisionKit, iOS 16+).
private struct LiveBarcodeScanner: UIViewControllerRepresentable {
    var onCode: (String) -> Void

    func makeUIViewController(context: Context) -> DataScannerViewController {
        let vc = DataScannerViewController(
            recognizedDataTypes: [.barcode(symbologies: [.pdf417, .aztec, .qr, .dataMatrix])],
            qualityLevel: .accurate,
            recognizesMultipleItems: false,
            isHighFrameRateTrackingEnabled: false,
            isHighlightingEnabled: true)
        vc.delegate = context.coordinator
        return vc
    }

    func updateUIViewController(_ vc: DataScannerViewController, context: Context) {
        context.coordinator.onCode = onCode
        if !vc.isScanning { try? vc.startScanning() }
    }

    static func dismantleUIViewController(_ vc: DataScannerViewController, coordinator: Coordinator) {
        vc.stopScanning()
    }

    func makeCoordinator() -> Coordinator { Coordinator(onCode: onCode) }

    @MainActor
    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        var onCode: (String) -> Void
        init(onCode: @escaping (String) -> Void) { self.onCode = onCode }

        func dataScanner(_ dataScanner: DataScannerViewController, didAdd addedItems: [RecognizedItem], allItems: [RecognizedItem]) {
            for item in addedItems {
                if case .barcode(let code) = item, let text = code.payloadStringValue { onCode(text) }
            }
        }
    }
}
