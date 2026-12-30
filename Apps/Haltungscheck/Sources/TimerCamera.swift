import SwiftUI
import UIKit
import AudioToolbox
import AVFoundation
import UniformTypeIdentifiers

/// Umriss der Position als durchsichtiges Bild: liegt in der Kamera über dem Bild, damit man richtig steht
/// (seitlich, ganzer Körper im Bild). Wird auf dem iPhone gezeichnet, nichts davon wird gesendet.
enum OutlineArt {
    static func image(for exercise: Exercise) -> UIImage {
        let size = DemoArt.size
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let cg = context.cgContext
            let w = size.width, h = size.height
            // Rahmen: Kopf und Füße müssen darin Platz haben.
            cg.setStrokeColor(UIColor.white.cgColor)
            cg.setLineWidth(8)
            cg.setLineDash(phase: 0, lengths: [28, 18])
            cg.stroke(CGRect(x: w * 0.05, y: h * 0.06, width: w * 0.9, height: h * 0.86))
            cg.setLineDash(phase: 0, lengths: [])
            // Figur als weißer Umriss, darunter der Boden. Dieselbe Haltung wie in der Aufbau-Hilfe.
            let area = CGRect(x: w * 0.1, y: h * 0.12, width: w * 0.8, height: h * 0.74)
            UIColor.white.setFill()
            cg.fill(CGRect(x: w * 0.08, y: area.maxY, width: w * 0.84, height: 8))
            let figure = BodyFigure.standard(exercise)
            let frame = figure.frame(in: area)
            for part in figure.parts(frame) {
                switch part.tone {
                case .skin, .hair, .shirt, .shorts, .shoe, .sole:
                    cg.addPath(part.path.cgPath)
                    cg.fillPath()
                case .plateEdge:
                    // Von der Scheibe nur der Rand, sonst verdeckte sie in der Kamera den Körper.
                    cg.addPath(part.path.cgPath)
                    cg.setLineWidth(0.022 * frame.scale)
                    cg.strokePath()
                case .back, .brow, .cast, .steel, .plateFace, .plateGroove, .plateWell:
                    break
                }
            }
        }
    }
}

/// Eigene Kamera mit Selbstauslöser: iPhone hinstellen, „Start“ tippen, in Position gehen. Ein Countdown mit Ton
/// zählt herunter, dann löst das Foto aus oder das Video läuft (höchstens 20 Sekunden). Bleibt auf dem iPhone,
/// bis man das Foto selbst zur Auswertung schickt.
struct TimerCamera: UIViewControllerRepresentable {
    enum Mode: String, Identifiable {
        case photo, video
        var id: String { rawValue }
    }
    enum Output {
        case photo(UIImage)
        case video(PickedMovie)
        /// Aufgenommen, aber nicht zu lesen (Speicher voll).
        case failed
    }

    let mode: Mode
    let exercise: Exercise
    let onFinish: (Output?) -> Void

    /// Die Kamera ist in den iPhone-Einstellungen gesperrt; das Bild bliebe sonst ohne Erklärung schwarz.
    static var isBlocked: Bool { blocks(AVCaptureDevice.authorizationStatus(for: .video)) }

    static func blocks(_ status: AVAuthorizationStatus) -> Bool { status == .denied || status == .restricted }

    static var isAvailable: Bool { UIImagePickerController.isSourceTypeAvailable(.camera) }
    /// Sekunden bis zur Aufnahme.
    static let countdown = 10
    /// Länge des Videos in Sekunden (vorher beenden geht mit „Stopp“).
    static let videoLength = 12

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        if mode == .video {
            picker.mediaTypes = [UTType.movie.identifier]
            picker.cameraCaptureMode = .video
            picker.videoMaximumDuration = 20
            picker.videoQuality = .typeMedium
        } else {
            picker.mediaTypes = [UTType.image.identifier]
            picker.cameraCaptureMode = .photo
        }
        picker.showsCameraControls = false
        picker.delegate = context.coordinator
        let model = context.coordinator.model
        model.picker = picker
        let host = UIHostingController(rootView: TimerOverlay(model: model, exercise: exercise))
        host.view.backgroundColor = .clear
        host.view.frame = UIScreen.main.bounds
        host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        context.coordinator.host = host
        picker.cameraOverlayView = host.view
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(mode: mode, onFinish: onFinish) }

    @MainActor
    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let model: TimerCameraModel
        var host: UIViewController?
        private let onFinish: (Output?) -> Void
        private var finished = false

        init(mode: Mode, onFinish: @escaping (Output?) -> Void) {
            self.model = TimerCameraModel(mode: mode)
            self.onFinish = onFinish
            super.init()
            model.onCancel = { [weak self] in self?.finish(nil) }
        }

        private func finish(_ output: Output?) {
            guard !finished else { return }
            finished = true
            onFinish(output)
        }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let image = info[.originalImage] as? UIImage {
                return finish(.photo(image))
            }
            guard let url = info[.mediaURL] as? URL else { return finish(.failed) }
            // In einen eigenen Ordner kopieren, iOS räumt die Aufnahme sonst weg.
            let copy = FileManager.default.temporaryDirectory.appendingPathComponent("haltungscheck-\(UUID().uuidString).mov")
            do {
                try FileManager.default.copyItem(at: url, to: copy)
                finish(.video(PickedMovie(url: copy)))
            } catch {
                finish(.failed)
            }
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { finish(nil) }
    }
}

/// Ablauf des Selbstauslösers (Countdown, Aufnahme, Stopp).
@MainActor
@Observable
final class TimerCameraModel {
    enum Phase: Equatable {
        case ready
        case counting(Int)
        case recording(Int)
        case done
    }

    let mode: TimerCamera.Mode
    var phase: Phase = .ready
    /// Die Aufnahme ließ sich nicht starten.
    var failed = false
    var isBlocked = false
    @ObservationIgnored weak var picker: UIImagePickerController?
    @ObservationIgnored var onCancel: () -> Void = {}
    @ObservationIgnored private var task: Task<Void, Never>?

    init(mode: TimerCamera.Mode) {
        self.mode = mode
    }

    func start() {
        guard phase == .ready else { return }
        failed = false
        task = Task { @MainActor [weak self] in
            guard let self else { return }
            for left in stride(from: TimerCamera.countdown, through: 1, by: -1) {
                self.phase = .counting(left)
                // Kurzer Ton jede Sekunde, die letzten drei deutlicher.
                AudioServicesPlaySystemSound(left <= 3 ? 1057 : 1103)
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                if Task.isCancelled { return }
            }
            switch self.mode {
            case .photo:
                self.phase = .done
                self.picker?.takePicture()
            case .video:
                guard self.picker?.startVideoCapture() == true else {
                    self.failed = true
                    self.isBlocked = TimerCamera.isBlocked
                    self.phase = .ready
                    return
                }
                for left in stride(from: TimerCamera.videoLength, through: 1, by: -1) {
                    self.phase = .recording(left)
                    try? await Task.sleep(nanoseconds: 1_000_000_000)
                    if Task.isCancelled { return }
                }
                self.phase = .done
                self.picker?.stopVideoCapture()
            }
        }
    }

    /// Video vorzeitig beenden (wird trotzdem ausgewertet).
    func stopRecording() {
        guard case .recording = phase else { return }
        task?.cancel()
        phase = .done
        picker?.stopVideoCapture()
    }

    func cancel() {
        task?.cancel()
        if case .recording = phase { picker?.stopVideoCapture() }
        phase = .done
        onCancel()
    }
}

/// Bedienung über dem Kamerabild: Umriss, Hinweis, Start, großer Countdown.
struct TimerOverlay: View {
    let model: TimerCameraModel
    let exercise: Exercise

    var body: some View {
        ZStack {
            if model.phase == .ready {
                Image(uiImage: OutlineArt.image(for: exercise))
                    .resizable()
                    .scaledToFit()
                    .opacity(0.4)
                    .padding(.horizontal, 24)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            VStack(spacing: 14) {
                HStack {
                    Button(T("common.cancel")) { model.cancel() }
                        .font(.body.weight(.semibold))
                        .padding(.horizontal, 14)
                        .frame(minHeight: 44)
                        .background(.black.opacity(0.5), in: Capsule())
                    Spacer()
                }
                Spacer()
                center
                Spacer()
                bottom
            }
            .padding(20)
        }
        .foregroundStyle(.white)
        // Die Frage nach der Kamera steht noch über dem Bild; nach der Antwort zählt der neue Stand.
        .task {
            while !Task.isCancelled {
                let now = TimerCamera.isBlocked
                if model.isBlocked != now { model.isBlocked = now }
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    /// Kamera gesperrt: was fehlt und wie es weitergeht, auch ohne Kamera.
    private var blocked: some View {
        VStack(spacing: 12) {
            Text(T("timer.blocked"))
                .font(.subheadline.weight(.semibold))
                .multilineTextAlignment(.center)
                .padding(12)
                .background(.black.opacity(0.7), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            if let url = URL(string: UIApplication.openSettingsURLString) {
                Link(destination: url) {
                    Text(T("rest.denied.open"))
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .background(.white, in: Capsule())
                        .foregroundStyle(.black)
                }
            }
        }
    }

    @ViewBuilder private var center: some View {
        switch model.phase {
        case .counting(let left):
            Text("\(left)")
                .font(.system(size: 120, weight: .heavy, design: .rounded).monospacedDigit())
                .shadow(color: .black.opacity(0.6), radius: 8)
                .contentTransition(.numericText())
                .accessibilityLabel(T("timer.left", left))
        case .recording(let left):
            Label(T("timer.recording", left), systemImage: "record.circle")
                .font(.title2.weight(.bold).monospacedDigit())
                .padding(.horizontal, 18)
                .padding(.vertical, 10)
                .background(.red.opacity(0.85), in: Capsule())
        default:
            EmptyView()
        }
    }

    @ViewBuilder private var bottom: some View {
        switch model.phase {
        case .ready where model.isBlocked:
            blocked
        case .ready:
            VStack(spacing: 12) {
                Text(model.failed ? T("timer.failed") : T("timer.hint", TimerCamera.countdown))
                    .font(.subheadline.weight(.semibold))
                    .multilineTextAlignment(.center)
                    .padding(12)
                    .background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                Button {
                    model.start()
                } label: {
                    Label(T("timer.start", TimerCamera.countdown), systemImage: "timer")
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 54)
                        .background(.white, in: Capsule())
                        .foregroundStyle(.black)
                }
            }
        case .recording:
            Button(T("timer.stop")) { model.stopRecording() }
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(.white, in: Capsule())
                .foregroundStyle(.black)
        default:
            EmptyView()
        }
    }
}
