import AVFoundation
import Foundation

/// Lichtmesser (Soll P7): schätzt die Helligkeit am Standort aus der Belichtung der Rückkamera. Läuft ganz auf dem Gerät, kein Bild wird gespeichert.
enum LightMath {
    /// Lux-Schätzung aus Blende, Belichtungszeit (Sekunden) und ISO der automatischen Belichtung.
    /// EV100 = log2(N²/t) + log2(100/ISO); Beleuchtungsstärke ≈ 2,5 · 2^EV100. Das gilt für eine Fläche, die etwa ein Fünftel des
    /// Lichts zurückwirft. Darum zeigt die Kamera auf Pflanze und Erde (nicht ins Fenster, sonst wird der Wert viel zu hoch).
    static func lux(aperture: Double, seconds: Double, iso: Double) -> Double {
        guard aperture > 0, seconds > 0, iso > 0 else { return 0 }
        let ev100 = log2(aperture * aperture / seconds) + log2(100 / iso)
        return max(0, 2.5 * pow(2, ev100))
    }

    /// Stufe für Pflanzen, dieselbe Skala wie `light_level` der KI: 0 dunkel, 1 Schatten, 2 hell ohne direkte Sonne,
    /// 3 etwas direkte Sonne, 4 volle Sonne.
    static func level(lux: Double) -> Int {
        switch lux {
        case ..<300: return 0
        case ..<1_500: return 1
        case ..<5_000: return 2
        case ..<20_000: return 3
        default: return 4
        }
    }

    /// Passt der Platz zur Pflanze? (Blattkunde-P8) Bedarf 0–4 von der KI; eine Stufe heller ist noch gut.
    /// -1 = zu dunkel, 0 = passt, 1 = zu hell, nil = Bedarf unbekannt.
    static func fits(level: Int, target: Int) -> Int? {
        guard (0...4).contains(target) else { return nil }
        if level < target { return -1 }
        if level > target + 1 { return 1 }
        return 0
    }

    /// Gerundet für die Anzeige (keine Scheingenauigkeit).
    static func rounded(_ lux: Double) -> Int {
        switch lux {
        case ..<100: return Int((lux / 10).rounded()) * 10
        case ..<1_000: return Int((lux / 50).rounded()) * 50
        case ..<10_000: return Int((lux / 100).rounded()) * 100
        default: return Int((lux / 1_000).rounded()) * 1_000
        }
    }
}

/// Liest die Belichtungswerte der Rückkamera und glättet die Lux-Schätzung.
final class LightMeter: NSObject, ObservableObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {
    @Published private(set) var lux: Double = 0
    @Published private(set) var running = false
    @Published private(set) var denied = false

    private let session = AVCaptureSession()
    private let queue = DispatchQueue(label: "pflanzen.lightmeter")
    private var device: AVCaptureDevice?
    private var lastUpdate = Date.distantPast
    private var smoothed: Double = 0

    func start() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configureAndRun()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted { self?.configureAndRun() } else { DispatchQueue.main.async { self?.denied = true } }
            }
        default:
            denied = true
        }
    }

    func stop() {
        queue.async { [weak self] in
            guard let self, self.session.isRunning else { return }
            self.session.stopRunning()
            DispatchQueue.main.async { self.running = false }
        }
    }

    private func configureAndRun() {
        queue.async { [weak self] in
            guard let self else { return }
            if self.session.inputs.isEmpty {
                guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
                      let input = try? AVCaptureDeviceInput(device: device) else {
                    DispatchQueue.main.async { self.denied = true }
                    return
                }
                self.session.beginConfiguration()
                self.session.sessionPreset = .low
                if self.session.canAddInput(input) { self.session.addInput(input) }
                let output = AVCaptureVideoDataOutput()
                output.alwaysDiscardsLateVideoFrames = true
                output.setSampleBufferDelegate(self, queue: self.queue)
                if self.session.canAddOutput(output) { self.session.addOutput(output) }
                self.session.commitConfiguration()
                self.device = device
            }
            if !self.session.isRunning { self.session.startRunning() }
            DispatchQueue.main.async { self.running = true }
        }
    }

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let device, Date().timeIntervalSince(lastUpdate) > 0.25 else { return }
        lastUpdate = Date()
        let value = LightMath.lux(aperture: Double(device.lensAperture),
                                  seconds: CMTimeGetSeconds(device.exposureDuration),
                                  iso: Double(device.iso))
        smoothed = smoothed == 0 ? value : smoothed * 0.7 + value * 0.3
        let shown = smoothed
        DispatchQueue.main.async { self.lux = shown }
    }
}
