import AVFoundation
import SwiftUI
import UIKit

/// Drehung eines Fotos beim Auslösen, in Grad.
enum CaptureRotation {
    /// - Parameters:
    ///   - horizon: Winkel, bei dem der Horizont im Foto waagerecht steht (`RotationCoordinator`), `nil` = unbekannt.
    ///   - usual: Winkel, mit dem die Kamera ohne Zutun aufnimmt.
    ///   - isFront: Frontkamera. Auf dem iPhone bleibt sie immer beim üblichen Winkel: Ihr Sensor sitzt je nach Modell anders, und
    ///     der gemeldete Winkel sagt deshalb nichts Sicheres darüber, wie das Gerät gehalten wird.
    ///   - keepsPortrait: Messung der Entfernung läuft mit; sie rechnet auf dem iPhone mit dem Hochformat.
    /// - Returns: Auf dem iPad immer die Lage des Geräts. Auf dem iPhone nur, wenn es quer gehalten wird; aufrecht (und auf dem Kopf)
    ///   bleibt die Aufnahme, wie sie war.
    static func angle(horizon: CGFloat?, usual: CGFloat, isPad: Bool, isFront: Bool, keepsPortrait: Bool = false) -> CGFloat {
        guard let horizon, horizon.isFinite else { return usual }
        if isPad { return horizon }
        if isFront { return usual }
        let isSideways = abs(horizon.truncatingRemainder(dividingBy: 180)) < 1
        return isSideways && !keepsPortrait ? horizon : usual
    }
}

/// Steuert die Kamera (Vorschau und Foto). Läuft auf einer eigenen Warteschlange,
/// damit die Oberfläche flüssig bleibt.
final class CameraModel: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate, @unchecked Sendable {
    enum Status { case unknown, ready, denied, unavailable }

    @Published var status: Status = .unknown
    @Published var flashOn = false
    /// `true` = Frontkamera (Selfie). Vor `start()` setzen oder später mit `switchCamera()` wechseln.
    @Published var isFront = false

    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let queue = DispatchQueue(label: "photocore.camera")
    private var configured = false
    private var completion: ((UIImage?, DepthReading?) -> Void)?
    /// Bildwinkel und Sensor der Aufnahme, die gerade läuft (für die Entfernungs-Messung).
    private var captureFieldOfView: Double = 0
    private var captureDepthSource: DepthReading.Source?
    private var device: AVCaptureDevice?
    private var zoomAtGestureStart: CGFloat = 1
    /// Nur vor dem ersten `start()` von außen setzen.
    var wantsFront = false

    // Drehung: Auf dem iPad folgen Vorschau und Foto der Lage des Geräts, sonst stünden sie im Querformat seitlich. Auf dem
    // iPhone laufen die Apps im Hochformat, die Vorschau bleibt, wie sie ist; nur ein quer aufgenommenes Foto der Rückkamera wird gedreht.
    private let followsRotation = UITraitCollection.current.userInterfaceIdiom == .pad
    private weak var previewLayer: AVCaptureVideoPreviewLayer?
    private var rotation: AVCaptureDevice.RotationCoordinator?
    private var rotationObservation: NSKeyValueObservation?
    /// Winkel, mit dem die eingerichtete Kamera ohne Zutun aufnimmt (Kamera-Warteschlange).
    private var usualAngle: CGFloat?

    /// Die Vorschau meldet ihre Ebene an (Hauptfaden), damit die Drehung zur Anzeige passt.
    func attach(previewLayer layer: AVCaptureVideoPreviewLayer) {
        previewLayer = layer
        queue.async { [weak self] in self?.updateRotation() }
    }

    /// Nach dem Einrichten und nach jedem Kamerawechsel aufrufen (Kamera-Warteschlange).
    private func updateRotation() {
        guard let device else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self, let layer = self.previewLayer else { return }
            let coordinator = AVCaptureDevice.RotationCoordinator(device: device, previewLayer: layer)
            self.rotation = coordinator
            guard self.followsRotation else { return }
            self.rotationObservation = coordinator.observe(\.videoRotationAngleForHorizonLevelPreview, options: [.initial, .new]) { [weak layer] coordinator, _ in
                let angle = coordinator.videoRotationAngleForHorizonLevelPreview
                DispatchQueue.main.async {
                    guard let connection = layer?.connection, connection.isVideoRotationAngleSupported(angle) else { return }
                    connection.videoRotationAngle = angle
                }
            }
        }
    }
    /// Entfernung mitmessen (LiDAR hinten, TrueDepth vorn), wenn das Gerät es kann. Nur vor dem ersten `start()` setzen.
    var wantsDepth = false

    /// Die passende Kamera: mit Entfernungs-Sensor, wenn gewünscht und vorhanden, sonst die normale.
    private func camera(at position: AVCaptureDevice.Position) -> AVCaptureDevice? {
        if wantsDepth {
            let type: AVCaptureDevice.DeviceType = position == .front ? .builtInTrueDepthCamera : .builtInLiDARDepthCamera
            if let device = AVCaptureDevice.default(type, for: .video, position: position) { return device }
        }
        return AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position)
    }

    /// Nach jedem Kamerawechsel neu setzen: Nicht jede Kamera liefert Entfernungen.
    private func updateDepthDelivery() {
        let wanted = wantsDepth && output.isDepthDataDeliverySupported
        if output.isDepthDataDeliveryEnabled != wanted { output.isDepthDataDeliveryEnabled = wanted }
    }

    func start() {
        // Nur für Bildschirmfotos: `-shotCamera denied` zeigt den Hinweis „Kamera verweigert", ohne iOS zu fragen.
        if UserDefaults.standard.string(forKey: "shotCamera") == "denied" {
            status = .denied
            return
        }
        // Bei automatischen Bildschirmfotos keine Kamera-Abfrage auslösen (sie bliebe über allen Fotos stehen).
        if UserDefaults.standard.bool(forKey: "shotScan") { return }
        // `-shotCameraPreview YES`: Kamera-Bildschirm mit Beispielfoto, ebenfalls ohne Abfrage.
        if UserDefaults.standard.bool(forKey: "shotCameraPreview") { return }
        // `-qaShutter YES` (nur Debug): Auslöser ohne echte Kamera bedienbar, ohne Abfrage.
        if QA.simulatedShutter {
            status = .ready
            return
        }
        #if DEBUG
        // Auch mit einem Testfoto (`-qaPhoto`) wird die Kamera nicht gebraucht.
        if let name = UserDefaults.standard.string(forKey: "qaPhoto"), !name.isEmpty { return }
        #endif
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
                // Gewünschte Kamera; wenn es sie nicht gibt (z. B. Simulator), die andere.
                let wanted: AVCaptureDevice.Position = self.wantsFront ? .front : .back
                let found = self.camera(at: wanted) ?? self.camera(at: wanted == .front ? .back : .front)
                guard let device = found,
                      let input = try? AVCaptureDeviceInput(device: device) else {
                    DispatchQueue.main.async { self.status = .unavailable }
                    return
                }
                self.session.beginConfiguration()
                self.session.sessionPreset = .photo
                if self.session.canAddInput(input) { self.session.addInput(input) }
                if self.session.canAddOutput(self.output) { self.session.addOutput(self.output) }
                self.updateDepthDelivery()
                self.session.commitConfiguration()
                self.device = device
                self.configured = true
                self.usualAngle = self.output.connection(with: .video)?.videoRotationAngle
                self.updateRotation()
                let front = device.position == .front
                DispatchQueue.main.async { self.isFront = front }
            }
            if !self.session.isRunning { self.session.startRunning() }
            DispatchQueue.main.async { self.status = .ready }
        }
    }

    /// Zwischen Rück- und Frontkamera wechseln.
    func switchCamera() {
        queue.async { [weak self] in
            guard let self, self.configured, let current = self.device else { return }
            let target: AVCaptureDevice.Position = current.position == .front ? .back : .front
            guard let device = self.camera(at: target),
                  let input = try? AVCaptureDeviceInput(device: device) else { return }
            self.session.beginConfiguration()
            let oldInputs = self.session.inputs
            // Vor dem Wechsel abschalten: Eine Kamera ohne Sensor darf nicht mit eingeschalteter Messung laufen.
            if self.output.isDepthDataDeliveryEnabled { self.output.isDepthDataDeliveryEnabled = false }
            oldInputs.forEach { self.session.removeInput($0) }
            if self.session.canAddInput(input) {
                self.session.addInput(input)
                self.device = device
            } else {
                oldInputs.forEach { if self.session.canAddInput($0) { self.session.addInput($0) } }
            }
            self.updateDepthDelivery()
            self.session.commitConfiguration()
            self.usualAngle = self.output.connection(with: .video)?.videoRotationAngle
            self.updateRotation()
            self.zoomAtGestureStart = 1
            self.wantsFront = self.device?.position == .front
            let front = self.wantsFront
            DispatchQueue.main.async {
                self.isFront = front
                if front { self.flashOn = false }
            }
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

    /// Foto aufnehmen. Die Entfernungs-Messung ist `nil`, wenn sie nicht gewünscht ist oder das Gerät keine liefert.
    func capture(_ completion: @escaping (UIImage?, DepthReading?) -> Void) {
        // `-qaShutter YES` (nur Debug): das Beispielfoto wie ein aufgenommenes Bild, ohne Entfernungs-Messung.
        if QA.simulatedShutter {
            let shot = QA.simulatedShot
            DispatchQueue.main.async { completion(shot, nil) }
            return
        }
        let flash = flashOn
        queue.async { [weak self] in
            guard let self, self.session.isRunning else {
                DispatchQueue.main.async { completion(nil, nil) }
                return
            }
            self.completion = completion
            let settings = AVCapturePhotoSettings()
            if self.output.supportedFlashModes.contains(.on) {
                settings.flashMode = flash ? .on : .off
            }
            if self.output.isDepthDataDeliveryEnabled, let device = self.device {
                settings.isDepthDataDeliveryEnabled = true
                // Die Messung kommt getrennt und wird nicht in die Foto-Datei geschrieben.
                settings.embedsDepthDataInPhoto = false
                self.captureDepthSource = device.position == .front ? .trueDepth : .lidar
                self.captureFieldOfView = DepthReading.fieldOfView(
                    base: Double(device.activeFormat.videoFieldOfView), zoom: Double(device.videoZoomFactor))
            } else {
                self.captureDepthSource = nil
            }
            // Das Foto steht aufrecht, auch wenn das Gerät quer gehalten wird.
            if let connection = self.output.connection(with: .video) {
                let angle = CaptureRotation.angle(horizon: self.rotation?.videoRotationAngleForHorizonLevelCapture,
                                                  usual: self.usualAngle ?? connection.videoRotationAngle, isPad: self.followsRotation,
                                                  isFront: self.device?.position != .back,
                                                  keepsPortrait: self.output.isDepthDataDeliveryEnabled)
                if angle != connection.videoRotationAngle, connection.isVideoRotationAngleSupported(angle) { connection.videoRotationAngle = angle }
            }
            self.output.capturePhoto(with: settings, delegate: self)
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        let image = photo.fileDataRepresentation().flatMap(UIImage.init(data:))
        var depth: DepthReading?
        if let source = captureDepthSource, let data = photo.depthData {
            depth = DepthReading.make(from: data, source: source, fieldOfView: captureFieldOfView)
        }
        let completion = self.completion
        self.completion = nil
        DispatchQueue.main.async { completion?(image, depth) }
    }
}

/// Live-Bild der Kamera.
struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession
    /// Meldet die Vorschau-Ebene, damit die Kamera sie auf dem iPad mitdrehen kann.
    var onLayer: (AVCaptureVideoPreviewLayer) -> Void = { _ in }
    /// Tippen zum Scharfstellen: Punkt im Kamerabild (0...1).
    var onFocus: (CGPoint) -> Void = { _ in }

    func makeCoordinator() -> Coordinator { Coordinator(onFocus: onFocus) }

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        onLayer(view.previewLayer)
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
