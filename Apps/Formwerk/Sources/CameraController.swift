import AVFoundation
import SwiftUI
import UIKit
import PhotoCore

/// Selbstauslöser: aus, 3 oder 10 Sekunden.
enum SelfTimer: Int, CaseIterable, Identifiable {
    case off = 0, short = 3, long = 10

    static let key = "formwerk.timer"
    var id: Int { rawValue }

    var title: String {
        self == .off ? T("camera.timer.off") : T("camera.timer.s", rawValue)
    }

    /// Zahlen, die nacheinander je eine Sekunde stehen, bis das Foto kommt.
    var ticks: [Int] { rawValue == 0 ? [] : Array((1...rawValue).reversed()) }

    /// In den letzten drei Sekunden blinkt die Lampe: Wer mit dem Rücken zum Bildschirm steht, sieht sonst nichts.
    static func blinks(at tick: Int) -> Bool { tick <= 3 }
}

/// Kamera der App: Vorschau, Foto, Wechsel vorn/hinten, Lampe. Läuft auf einer eigenen Warteschlange.
/// Nichts landet in der Foto-Mediathek.
final class CameraController: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate, @unchecked Sendable {
    enum Status { case starting, ready, denied, unavailable }

    @Published var status: Status = .starting
    @Published var isFront = false

    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "formwerk.camera")
    private var device: AVCaptureDevice?
    private var completion: ((UIImage?) -> Void)?

    func start() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            run()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted { self?.run() } else { self?.publish(.denied) }
            }
        default:
            publish(.denied)
        }
    }

    func stop() {
        queue.async { [session] in
            if session.isRunning { session.stopRunning() }
        }
    }

    private func publish(_ status: Status) {
        DispatchQueue.main.async { [weak self] in self?.status = status }
    }

    private func run() {
        queue.async { [weak self] in
            guard let self else { return }
            if self.device == nil {
                guard self.use(.back) || self.use(.front) else {
                    self.publish(.unavailable)
                    return
                }
            }
            if !self.session.isRunning { self.session.startRunning() }
            self.publish(.ready)
        }
    }

    /// Kamera einsetzen (nur auf der Warteschlange aufrufen).
    private func use(_ position: AVCaptureDevice.Position) -> Bool {
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
              let input = try? AVCaptureDeviceInput(device: camera) else { return false }
        session.beginConfiguration()
        defer { session.commitConfiguration() }
        session.sessionPreset = .photo
        let old = session.inputs
        old.forEach { session.removeInput($0) }
        guard session.canAddInput(input) else {
            old.forEach { if session.canAddInput($0) { session.addInput($0) } }
            return false
        }
        session.addInput(input)
        if session.outputs.isEmpty, session.canAddOutput(output) { session.addOutput(output) }
        device = camera
        DispatchQueue.main.async { [weak self] in self?.isFront = position == .front }
        return true
    }

    func switchCamera() {
        queue.async { [weak self] in
            guard let self, let device = self.device else { return }
            _ = self.use(device.position == .front ? .back : .front)
        }
    }

    /// Kurzes Blinken der Lampe (nur Rückkamera).
    func blink() {
        queue.async { [weak self] in
            guard let device = self?.device, device.hasTorch, device.isTorchAvailable, (try? device.lockForConfiguration()) != nil else { return }
            device.torchMode = .on
            device.unlockForConfiguration()
            self?.queue.asyncAfter(deadline: .now() + 0.12) {
                guard (try? device.lockForConfiguration()) != nil else { return }
                device.torchMode = .off
                device.unlockForConfiguration()
            }
        }
    }

    func capture(_ completion: @escaping (UIImage?) -> Void) {
        queue.async { [weak self] in
            guard let self, self.session.isRunning, self.completion == nil else {
                DispatchQueue.main.async { completion(nil) }
                return
            }
            self.completion = completion
            self.output.capturePhoto(with: AVCapturePhotoSettings(), delegate: self)
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        // Neu gezeichnet: richtig gedreht und ohne Ort und Kameradaten.
        let image = photo.fileDataRepresentation().flatMap { ImagePrep.downsampled(data: $0) }
        queue.async { [weak self] in
            let done = self?.completion
            self?.completion = nil
            DispatchQueue.main.async { done?(image) }
        }
    }
}

/// Live-Bild der Kamera.
struct LivePreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.preview?.session = session
        view.preview?.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ view: PreviewView, context: Context) {}

    final class PreviewView: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var preview: AVCaptureVideoPreviewLayer? { layer as? AVCaptureVideoPreviewLayer }
    }
}
