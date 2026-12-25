import AVFoundation
import SwiftUI
import UIKit

/// Steuert die Kamera für das Typenschild: Vorschau, Foto, Blitz, Zoom, Scharfstellen, vorn und hinten.
/// Der Kern zeigt seine Kamera nur mit eigener Oberfläche; Zapuno braucht dafür den Fernseher als Rahmen.
/// Alles, was die Kamera anfasst, läuft auf einer eigenen Warteschlange, damit die Seite flüssig bleibt.
final class LabelCamera: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate, @unchecked Sendable {
    enum Status { case unknown, ready, denied, unavailable }

    @Published private(set) var status: Status = .unknown
    @Published var flashOn = false
    @Published private(set) var hasFlash = false

    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "zapuno.camera")
    private var configured = false
    private var device: AVCaptureDevice?
    private var zoomAtGestureStart: CGFloat = 1
    private var completion: ((UIImage?) -> Void)?

    func start() {
        let args = UserDefaults.standard
        // Bildschirmfotos: nie nach der Kamera fragen, die Frage bliebe über allen Fotos stehen.
        if args.string(forKey: "shotCamera") == "denied" { status = .denied; return }
        if args.bool(forKey: "shotCameraPreview") || args.bool(forKey: "shotScan") { return }
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: run()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted { self?.run() } else { DispatchQueue.main.async { self?.status = .denied } }
            }
        default: status = .denied
        }
    }

    func stop() {
        queue.async { [session] in if session.isRunning { session.stopRunning() } }
    }

    private static func camera(_ position: AVCaptureDevice.Position) -> AVCaptureDevice? {
        AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position)
    }

    private func run() {
        queue.async { [weak self] in
            guard let self else { return }
            if !self.configured {
                guard let device = Self.camera(.back) ?? Self.camera(.front), let input = try? AVCaptureDeviceInput(device: device) else {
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
            let flash = self.device?.hasFlash == true
            DispatchQueue.main.async { self.hasFlash = flash; self.status = .ready }
        }
    }

    /// Zwischen hinten und vorn wechseln.
    func switchCamera() {
        queue.async { [weak self] in
            guard let self, self.configured, let current = self.device else { return }
            guard let device = Self.camera(current.position == .front ? .back : .front), let input = try? AVCaptureDeviceInput(device: device) else { return }
            self.session.beginConfiguration()
            let old = self.session.inputs
            old.forEach { self.session.removeInput($0) }
            if self.session.canAddInput(input) {
                self.session.addInput(input)
                self.device = device
            } else {
                old.forEach { if self.session.canAddInput($0) { self.session.addInput($0) } }
            }
            self.session.commitConfiguration()
            self.zoomAtGestureStart = 1
            let flash = self.device?.hasFlash == true
            DispatchQueue.main.async {
                self.hasFlash = flash
                if !flash { self.flashOn = false }
            }
        }
    }

    /// Zoomen mit zwei Fingern. `scale` ist der Faktor seit Beginn der Geste.
    func zoom(_ scale: CGFloat, ended: Bool) {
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

    /// Scharfstellen und belichten auf einen Punkt (0…1 im Kamerabild).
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
            device.unlockForConfiguration()
        }
    }

    /// `nil`: Es kam kein Foto zustande.
    func capture(_ completion: @escaping (UIImage?) -> Void) {
        let flash = flashOn
        queue.async { [weak self] in
            guard let self, self.session.isRunning else {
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
        let image = photo.fileDataRepresentation().flatMap(UIImage.init(data:)), done = completion
        completion = nil
        DispatchQueue.main.async { done?(image) }
    }
}

/// Live-Bild der Kamera. Tippen stellt dort scharf.
struct LabelPreview: UIViewRepresentable {
    let session: AVCaptureSession
    let onFocus: (CGPoint) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onFocus: onFocus) }

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.preview.session = session
        view.preview.videoGravity = .resizeAspectFill
        view.addGestureRecognizer(UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.tapped(_:))))
        return view
    }

    func updateUIView(_ view: PreviewView, context: Context) { context.coordinator.onFocus = onFocus }

    @MainActor
    final class Coordinator: NSObject {
        var onFocus: (CGPoint) -> Void
        init(onFocus: @escaping (CGPoint) -> Void) { self.onFocus = onFocus }

        @objc func tapped(_ tap: UITapGestureRecognizer) {
            guard let view = tap.view as? PreviewView else { return }
            onFocus(view.preview.captureDevicePointConverted(fromLayerPoint: tap.location(in: view)))
        }
    }

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        // swiftlint:disable:next force_cast
        var preview: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
    }
}
