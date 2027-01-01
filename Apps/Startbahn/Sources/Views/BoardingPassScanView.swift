import SwiftUI
import PhotoCore
import PhotosUI
import AVFoundation
import Vision
import VisionKit

/// Bordkarte scannen (SOLL.md, eigener Nutzen): Strichcode mit der Kamera oder aus einem Foto/Bildschirmfoto lesen.
/// Alles auf dem Gerät; das Bild wird weder gespeichert noch übertragen, der Name auf der Bordkarte wird nicht übernommen.
struct BoardingPassScanView: View {
    var onPass: (BoardingPass) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(AppNav.self) private var nav
    @State private var problem: Problem?
    @State private var photo: PhotosPickerItem?
    @State private var done = false
    @State private var camera = CameraAccess.unknown
    /// Der Fehler kam aus einem gewählten Foto, nicht aus der Kamera.
    @State private var fromPhoto = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    /// Fehler stehen an der Stelle des Satzes.
    enum Problem: String {
        case notPass = "scan.notPass", noCode = "scan.noCode"
        /// Das Foto kam gar nicht an, etwa aus iCloud ohne Netz.
        case noPhoto = "scan.noPhoto"
    }

    private var canScan: Bool { DataScannerViewController.isSupported && DataScannerViewController.isAvailable }
    /// Die Kamera hilft hier nicht: nicht erlaubt oder nicht vorhanden.
    private var isBlind: Bool { camera == .denied || (camera == .allowed && !canScan) }

    /// Neue Gestaltung: Lag es am Foto, zeigt eine eigene Seite, wie das nächste gelingt.
    /// Kam es gar nicht an, hilft kein besseres Foto.
    static func helps(_ look: LookVariant, problem: Problem?, fromPhoto: Bool) -> Bool {
        look == .bold && problem != nil && problem != .noPhoto && fromPhoto
    }
    private var helps: Bool { Self.helps(LookVariant.shown(lookRaw), problem: problem, fromPhoto: fromPhoto) }

    var body: some View {
        VStack(spacing: 0) {
            if helps, let problem {
                NoCodeHelp(problem: problem, photo: $photo, onCamera: isBlind ? nil : backToCamera,
                           onManual: { dismiss() }, onCancel: { dismiss() })
            } else {
                page
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .background(Palette.paper.ignoresSafeArea())
        .tint(Palette.accent)
        .task {
            #if DEBUG
            if let shot = UserDefaults.standard.string(forKey: "shotScan"), ShotTime.isShot { show(shot); return }
            #endif
            camera = await CameraAccess.request()
        }
        .onChange(of: photo) { _, item in
            guard let item else { return }
            Task { await read(item) }
        }
        // Ansage, weil der Satz sich ändert, ohne dass jemand tippt.
        .onChange(of: problem) { _, new in if let new { announce(new) } }
    }

    private var page: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                PageTitle(text: T("scan.title"))
                BarButton(T("action.cancel")) { dismiss() }.padding(.vertical, -5)
            }
            .titlePlace().rand()
            view.frame(height: Screen.isSmall ? 300 : 400).padding(.top, 16)
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    if let problem {
                        Text(T(problem.rawValue)).schrift(.t17b).foregroundStyle(Palette.danger).accessibilityIdentifier("scanMessage")
                    } else {
                        Text(T(isBlind ? "scan.photoOK" : "scan.hint")).schrift(.t17).foregroundStyle(Palette.ink)
                    }
                    Text(T("scan.privacy")).schrift(.t13).foregroundStyle(Palette.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .rand().padding(.top, 24).padding(.bottom, 16)
            }
            .scrollBounceBehavior(.basedOnSize)
            Foot(line: false) {
                PhotosPicker(selection: $photo, matching: .images) { Text(T("scan.fromPhoto")) }
                    .buttonStyle(BlockButtonStyle(outlined: !isBlind && problem != .noCode && problem != .noPhoto))
                    .accessibilityIdentifier("scanPhoto")
            }
        }
    }

    /// Volle Breite: der Sucher mit Rahmen, oder warum es keinen gibt.
    @ViewBuilder private var view: some View {
        if isBlind {
            VStack(spacing: 12) {
                Text(T(camera == .denied ? "scan.denied" : "scan.noCamera")).schrift(.t17).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                if camera == .denied {
                    Button(T("remind.settings")) {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                    .buttonStyle(LinkStyle())
                }
            }
            .padding(.horizontal, 40)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Palette.surface)
        } else {
            ZStack {
                Color(red: 0x1B / 255, green: 0x24 / 255, blue: 0x31 / 255)
                #if DEBUG
                if ShotTime.isShot { SamplePass() }
                #endif
                if camera == .allowed { LiveBarcodeScanner(onCode: handle) }
                ScanFrame().stroke(Color(red: 0x8E / 255, green: 0xDB / 255, blue: 0x6B / 255), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 240, height: 240).allowsHitTesting(false).accessibilityHidden(true)
            }
            .clipped()
        }
    }

    private func backToCamera() {
        problem = nil
        fromPhoto = false
    }

    private func announce(_ problem: Problem) {
        UIAccessibility.post(notification: .announcement, argument: helps ? NoCodeHelp.title(problem) : T(problem.rawValue))
    }

    #if DEBUG
    /// Nur für Bildschirmfotos: Im Simulator gibt es keine Kamera.
    private func show(_ shot: String) {
        camera = shot == "denied" ? .denied : .unknown
        fromPhoto = shot == "none"
        problem = shot == "wrong" ? .notPass : shot == "none" ? .noCode : nil
        nav.sheetSeen = true
    }

    /// Eine Karte vor der Kamera, nur gezeichnet.
    private struct SamplePass: View {
        var body: some View {
            CodeArt(color: Color(red: 0x14 / 255, green: 0x23 / 255, blue: 0x38 / 255), scans: false)
                .frame(width: 112).scaleEffect(132 / 112).frame(width: 184, height: 184)
                .background(Color(red: 0xF8 / 255, green: 0xFA / 255, blue: 0xFD / 255), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .rotationEffect(.degrees(-3))
        }
    }
    #endif

    private func handle(_ code: String) {
        guard !done else { return }
        if let pass = try? BoardingPass.parse(code) {
            done = true
            Haptics.success()
            dismiss()
            onPass(pass)
        } else {
            fromPhoto = false
            problem = .notPass
        }
    }

    private func read(_ item: PhotosPickerItem) async {
        guard let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data)?.cgImage else {
            await MainActor.run { fail(.noPhoto); photo = nil }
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
                fail(codes.isEmpty ? .noCode : .notPass)
            }
            photo = nil
        }
    }

    @MainActor
    private func fail(_ new: Problem) {
        // Auch das nächste Foto ohne Code: Auf der Hilfe-Seite ändert sich nichts, also wenigstens ansagen.
        let again = problem == new && (helps || new == .noPhoto)
        fromPhoto = true
        problem = new
        if again { announce(new) }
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

/// Vier Ecken um den Strichcode.
struct ScanFrame: Shape {
    var arm: CGFloat = 34
    var bend: CGFloat = 14

    func path(in r: CGRect) -> Path {
        let c = bend
        var p = Path()
        // Je Ecke: Arm, Bogen, Arm; gedreht um die Mitte.
        for turn in 0..<4 {
            var corner = Path()
            corner.move(to: CGPoint(x: 0, y: arm))
            corner.addLine(to: CGPoint(x: 0, y: c))
            corner.addArc(center: CGPoint(x: c, y: c), radius: c, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
            corner.addLine(to: CGPoint(x: arm, y: 0))
            let middle = CGAffineTransform(translationX: r.midX, y: r.midY).rotated(by: CGFloat(turn) * .pi / 2).translatedBy(x: -r.width / 2, y: -r.height / 2)
            p.addPath(corner, transform: middle)
        }
        return p
    }
}

/// Kamera-Erlaubnis: erst fragen, dann den Sucher öffnen. (`DataScannerViewController.isAvailable` ist ohne Erlaubnis immer falsch.)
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
