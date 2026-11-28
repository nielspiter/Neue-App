import AVFoundation
import SwiftUI
import UIKit

/// Steuert die Kamera (Vorschau und Foto). Läuft auf einer eigenen Warteschlange,
/// damit die Oberfläche flüssig bleibt.
final class CameraModel: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate, @unchecked Sendable {
    enum Status { case unknown, ready, denied, unavailable }

    @Published var status: Status = .unknown
    @Published var flashOn = false

    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "photocore.camera")
    private var configured = false
    private var completion: ((UIImage?) -> Void)?
    private var device: AVCaptureDevice?
    private var zoomAtGestureStart: CGFloat = 1

    func start() {
        // Bei automatischen Bildschirmfotos keine Kamera-Abfrage auslösen (sie bliebe über allen Fotos stehen).
        if UserDefaults.standard.bool(forKey: "shotScan") { return }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configureAndRun()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted {
                    self?.configureAndRun()
                } else {
                    DispatchQueue.main.async { self?.status = .denied }
                }
            }
        default:
            status = .denied
        }
    }

    func stop() {
        queue.async { [session] in
            if session.isRunning { session.stopRunning() }
        }
    }

    private func configureAndRun() {
        queue.async { [weak self] in
            guard let self else { return }
            if !self.configured {
                guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                      let input = try? AVCaptureDeviceInput(device: device) else {
                    DispatchQueue.main.async { self.status = .unavailable }
                    return
                }
                self.session.beginConfiguration()
                self.session.sessionPreset = .photo
                if self.session.canAddInput(input) { self.session.addInput(input) }
                if self.session.canAddOutput(self.output) { self.session.addOutput(self.output) }
                self.session.commitConfiguration()
                self.device = device
                self.configured = true
            }
            if !self.session.isRunning { self.session.startRunning() }
            DispatchQueue.main.async { self.status = .ready }
        }
    }

    /// Zoomen mit zwei Fingern. `scale` ist der Faktor seit Beginn der Geste.
    func zoom(scale: CGFloat, ended: Bool) {
        queue.async { [weak self] in
            guard let self, let device = self.device else { return }
            let target = min(max(self.zoomAtGestureStart * scale, 1), min(device.activeFormat.videoMaxZoomFactor, 5))
            if (try? device.lockForConfiguration()) != nil {
                device.videoZoomFactor = target
                device.unlockForConfiguration()
            }
            if ended { self.zoomAtGestureStart = target }
        }
    }

    /// Scharfstellen und belichten auf einen Punkt (0...1 im Kamerabild).
    func focus(at point: CGPoint) {
        queue.async { [weak self] in
            guard let device = self?.device, (try? device.lockForConfiguration()) != nil else { return }
            if device.isFocusPointOfInterestSupported, device.isFocusModeSupported(.autoFocus) {
                device.focusPointOfInterest = point
                device.focusMode = .autoFocus
            }
            if device.isExposurePointOfInterestSupported, device.isExposureModeSupported(.autoExpose) {
                device.exposurePointOfInterest = point
                device.exposureMode = .autoExpose
            }
            device.isSubjectAreaChangeMonitoringEnabled = true
            device.unlockForConfiguration()
        }
    }

    func capture(_ completion: @escaping (UIImage?) -> Void) {
        let flash = flashOn
        queue.async { [weak self] in
            guard let self, self.session.isRunning else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            self.completion = completion
            let settings = AVCapturePhotoSettings()
            if self.output.supportedFlashModes.contains(.on) {
                settings.flashMode = flash ? .on : .off
            }
            self.output.capturePhoto(with: settings, delegate: self)
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        let image = photo.fileDataRepresentation().flatMap(UIImage.init(data:))
        let completion = self.completion
        self.completion = nil
        DispatchQueue.main.async { completion?(image) }
    }
}

/// Live-Bild der Kamera.
struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession
    /// Tippen zum Scharfstellen: Punkt im Kamerabild (0...1).
    var onFocus: (CGPoint) -> Void = { _ in }

    func makeCoordinator() -> Coordinator { Coordinator(onFocus: onFocus) }

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        view.addGestureRecognizer(UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.tapped(_:))))
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {
        context.coordinator.onFocus = onFocus
    }

    final class Coordinator: NSObject {
        var onFocus: (CGPoint) -> Void
        init(onFocus: @escaping (CGPoint) -> Void) { self.onFocus = onFocus }

        @objc func tapped(_ recognizer: UITapGestureRecognizer) {
            guard let view = recognizer.view as? PreviewView else { return }
            let point = view.previewLayer.captureDevicePointConverted(fromLayerPoint: recognizer.location(in: view))
            onFocus(point)
        }
    }

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var previewLayer: AVCaptureVideoPreviewLayer {
            // swiftlint:disable:next force_cast
            layer as! AVCaptureVideoPreviewLayer
        }
    }
}
