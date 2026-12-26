import AVFoundation
import SwiftUI
import UIKit

/// Kamera der Aufnahme-Seite: Vorschau, Foto, Blitz, Zoom. Läuft auf einer eigenen Warteschlange, damit die Seite flüssig bleibt.
final class PlantCamera: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate, @unchecked Sendable {
    enum Status { case unknown, ready, denied, unavailable }

    @Published private(set) var status: Status = .unknown
    @Published var flashOn = false

    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "sepalio.camera")
    /// Nur auf `queue` benutzen.
    private var device: AVCaptureDevice?
    private var zoomAtStart: CGFloat = 1
    private var completion: ((UIImage?) -> Void)?

    /// Bildschirmfotos und Tests im Simulator: Beispielfoto statt Kamerabild, ohne Kamera-Frage.
    static var isPreview: Bool {
        let defaults = UserDefaults.standard
        #if DEBUG
        if defaults.bool(forKey: "qaShutter") { return true }
        #endif
        return defaults.bool(forKey: "shotCameraPreview")
    }

    /// Beispielfoto statt Aufnahme: beim Doktor (`-doctorShot YES`) die kranke Pflanze, passend zur Beispiel-Diagnose.
    static var exampleName: String { UserDefaults.standard.bool(forKey: "doctorShot") ? "doctor-0" : "demo-scan" }

    /// Schon aufgenommenes erstes Foto auf dem Bildschirmfoto der Kamera: das Blatt derselben Orchidee, die der Sucher zeigt.
    static var firstShotName: String { UserDefaults.standard.bool(forKey: "doctorShot") ? "doctor-0" : "kamera-1" }

    func start() {
        if UserDefaults.standard.string(forKey: "shotCamera") == "denied" { status = .denied; return }
        if Self.isPreview { status = .ready; return }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            run()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted { self?.run() } else { self?.report(.denied) }
            }
        default:
            status = .denied
        }
    }

    func stop() {
        queue.async { [session] in if session.isRunning { session.stopRunning() } }
    }

    private func report(_ new: Status) {
        DispatchQueue.main.async { self.status = new }
    }

    private func run() {
        queue.async { [weak self] in
            guard let self else { return }
            if self.device == nil {
                guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                      let input = try? AVCaptureDeviceInput(device: device),
                      self.session.canAddInput(input), self.session.canAddOutput(self.output) else {
                    self.report(.unavailable)
                    return
                }
                self.session.beginConfiguration()
                self.session.sessionPreset = .photo
                self.session.addInput(input)
                self.session.addOutput(self.output)
                self.session.commitConfiguration()
                self.device = device
            }
            if !self.session.isRunning { self.session.startRunning() }
            self.report(.ready)
        }
    }

    func capture(_ completion: @escaping (UIImage?) -> Void) {
        if Self.isPreview {
            completion(PhotoCache.demo(Self.exampleName))
            return
        }
        let flash = flashOn
        queue.async { [weak self] in
            guard let self, self.session.isRunning, self.completion == nil else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            self.completion = completion
            let settings = AVCapturePhotoSettings()
            if self.output.supportedFlashModes.contains(.on) { settings.flashMode = flash ? .on : .off }
            self.output.capturePhoto(with: settings, delegate: self)
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        let image = photo.fileDataRepresentation().flatMap(UIImage.init(data:))
        queue.async { [weak self] in
            let done = self?.completion
            self?.completion = nil
            DispatchQueue.main.async { done?(image) }
        }
    }

    /// Zoomen mit zwei Fingern; `scale` zählt ab Beginn der Geste.
    func zoom(_ scale: CGFloat, ended: Bool) {
        change { camera, device in
            let target = min(max(camera.zoomAtStart * scale, 1), min(device.activeFormat.videoMaxZoomFactor, 5))
            device.videoZoomFactor = target
            if ended { camera.zoomAtStart = target }
        }
    }

    /// Auf einen Punkt scharfstellen und belichten (0…1 im Kamerabild).
    func focus(_ point: CGPoint) {
        change { _, device in
            if device.isFocusPointOfInterestSupported, device.isFocusModeSupported(.autoFocus) {
                device.focusPointOfInterest = point
                device.focusMode = .autoFocus
            }
            if device.isExposurePointOfInterestSupported, device.isExposureModeSupported(.autoExpose) {
                device.exposurePointOfInterest = point
                device.exposureMode = .autoExpose
            }
        }
    }

    private func change(_ body: @escaping (PlantCamera, AVCaptureDevice) -> Void) {
        queue.async { [weak self] in
            guard let self, let device = self.device, (try? device.lockForConfiguration()) != nil else { return }
            body(self, device)
            device.unlockForConfiguration()
        }
    }
}

/// Live-Bild der Kamera; Tippen stellt scharf.
struct PlantPreview: UIViewRepresentable {
    let camera: PlantCamera

    func makeCoordinator() -> Coordinator { Coordinator(camera: camera) }

    func makeUIView(context: Context) -> LayerView {
        let view = LayerView()
        view.video.session = camera.session
        view.video.videoGravity = .resizeAspectFill
        view.addGestureRecognizer(UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.tapped(_:))))
        return view
    }

    func updateUIView(_ view: LayerView, context: Context) {}

    final class Coordinator: NSObject {
        let camera: PlantCamera
        init(camera: PlantCamera) { self.camera = camera }

        @objc func tapped(_ recognizer: UITapGestureRecognizer) {
            guard let view = recognizer.view as? LayerView else { return }
            camera.focus(view.video.captureDevicePointConverted(fromLayerPoint: recognizer.location(in: view)))
        }
    }

    final class LayerView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        // swiftlint:disable:next force_cast
        var video: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
    }
}
