import SwiftUI
import PhotosUI
import Vision
import PhotoCore

/// Eigener Entdecken-Ablauf dieser App (statt des Kern-Ablaufs), weil ein Kind ihn bedient:
/// 1. Vor dem Senden prüft das iPhone selbst, ob ein Mensch auf dem Foto ist. Dann wird nichts gesendet.
/// 2. Die Bezahlseite erscheint hier nie; das regelt der Hauptbereich hinter der Elternsperre.
struct DiscoverFlow: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges

    let profile: FamilyProfile
    let keepPhotos: Bool
    let onClose: (_ savedFind: Bool) -> Void

    enum Phase: Equatable {
        case intro
        case camera
        case checking(UIImage)
        case person(UIImage)
        case thinking(UIImage)
        case result(UIImage, FindAnalysis)
        case failed(UIImage, AnalysisError)

        static func == (a: Phase, b: Phase) -> Bool { a.key == b.key }
        var key: Int {
            switch self {
            case .intro: return 0
            case .camera: return 1
            case .checking: return 2
            case .person: return 3
            case .thinking: return 4
            case .result: return 5
            case .failed: return 6
            }
        }
    }

    @State private var phase: Phase = .intro
    @State private var pickerItem: PhotosPickerItem?
    @State private var task: Task<Void, Never>?

    private var isScreenshot: Bool { UserDefaults.standard.bool(forKey: "shotScan") }

    var body: some View {
        Group {
            switch phase {
            case .intro:
                intro
            case .camera:
                CameraPicker { image in
                    if let image { check(image) } else { withAnimation { phase = .intro } }
                }
                .ignoresSafeArea()
            case .checking(let image), .thinking(let image):
                ThinkingView(image: image, onCancel: {
                    task?.cancel()
                    withAnimation { phase = .intro }
                })
            case .person:
                RefusalView(
                    title: T("person.title"), message: T("person.body"), sleeping: false,
                    retake: { withAnimation { phase = .intro } }, close: { onClose(false) }
                )
            case .result(let image, let analysis):
                FindResultView(
                    image: image, analysis: analysis, profile: profile, keepPhoto: keepPhotos, isDemo: core.analysis.isDemo,
                    onAgain: { withAnimation { phase = .intro } },
                    onReask: { hint in send(image, hint: hint) },
                    onDone: { saved in onClose(saved) }
                )
            case .failed(let image, let error):
                FailedView(image: image, error: error, retry: { send(image) },
                           retake: { withAnimation { phase = .intro } }, close: { onClose(false) })
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: phase)
        .onAppear {
            if isScreenshot, case .intro = phase {
                send(DemoPhotos.image("demo-kaefer") ?? ImagePrep.placeholder(color: UIColor(theme.accentSecondary)))
            }
        }
        .onDisappear { task?.cancel() }
        .onChange(of: pickerItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self), let image = ImagePrep.downsampled(data: data) {
                    check(image)
                }
                pickerItem = nil
            }
        }
    }

    // MARK: Vor der Kamera

    private var intro: some View {
        VStack(spacing: 20) {
            HStack {
                Spacer()
                Button { onClose(false) } label: {
                    Image(systemName: "xmark.circle.fill").font(.title).foregroundStyle(.secondary)
                }
                .accessibilityLabel(T("common.close"))
            }
            Spacer(minLength: 0)
            FoxView(size: 140)
            Text(T("intro.title")).font(theme.heading(.largeTitle)).multilineTextAlignment(.center)
            VStack(alignment: .leading, spacing: 12) {
                rule("checkmark.circle.fill", T("intro.rule.things"), .green)
                rule("person.crop.circle.badge.xmark", T("intro.rule.people"), .orange)
                rule("hand.raised.fill", T("intro.rule.touch"), .orange)
            }
            .padding(18)
            .cardSurface()
            Spacer(minLength: 0)
            Button {
                withAnimation { phase = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .intro }
            } label: {
                Label(T("intro.camera"), systemImage: "camera.fill")
            }
            .buttonStyle(.primary)
            .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))
            PhotosPicker(selection: $pickerItem, matching: .images) {
                Label(T("intro.library"), systemImage: "photo.on.rectangle")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.secondary)
            if !core.purchases.hasAccess {
                Text(T("intro.left", DailyAllowance.left()))
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(24)
        .screenBackground()
    }

    private func rule(_ symbol: String, _ text: String, _ color: Color) -> some View {
        Label {
            Text(text).font(theme.font(.body, weight: .medium))
        } icon: {
            Image(systemName: symbol).foregroundStyle(color).font(.title3)
        }
    }

    // MARK: Ablauf

    /// Erst auf dem Gerät nach Menschen suchen, dann senden.
    private func check(_ image: UIImage) {
        phase = .checking(image)
        task?.cancel()
        task = Task { @MainActor in
            let hasPerson = await PersonCheck.containsPerson(image)
            guard !Task.isCancelled else { return }
            if hasPerson {
                Haptics.warning()
                withAnimation { phase = .person(image) }
            } else {
                send(image)
            }
        }
    }

    /// - Parameter hint: Hinweis der Familie nach „Das stimmt nicht“; dann zählt es nicht als neue Entdeckung.
    private func send(_ image: UIImage, hint: String? = nil) {
        // Der Kern sendet nur mit gespeicherter Zustimmung. Die Eltern-Erlaubnis liegt im selben Speicher;
        // hier wird nur die Anzeige des Kerns angeglichen (und im Bildschirmfoto-Lauf erteilt).
        if !core.hasAIConsent && (ParentConsent.isGiven || isScreenshot) { core.giveAIConsent() }
        guard core.hasAIConsent else {
            onClose(false)
            return
        }
        phase = .thinking(image)
        task?.cancel()
        task = Task { @MainActor in
            let started = Date()
            guard let jpeg = ImagePrep.uploadJPEG(image) else {
                phase = .failed(image, .unreadable)
                return
            }
            do {
                var context = profile.context
                if let hint { context["description"] = String(hint.prefix(80)) }
                let raw = try await core.analysis.analyze(FindAnalysis.self, imageJPEG: jpeg, context: context)
                let analysis = raw.cleaned
                let elapsed = Date().timeIntervalSince(started)
                if elapsed < 2.0 { try await Task.sleep(nanoseconds: UInt64((2.0 - elapsed) * 1_000_000_000)) }
                try Task.checkCancellation()
                if analysis.isUsable {
                    if !core.purchases.hasAccess && hint == nil { DailyAllowance.record() }
                    core.notePositiveMoment()
                    Haptics.success()
                }
                withAnimation { phase = .result(image, analysis) }
            } catch is CancellationError {
                return
            } catch let error as AnalysisError {
                guard !Task.isCancelled else { return }
                phase = .failed(image, error)
            } catch {
                guard !Task.isCancelled else { return }
                phase = .failed(image, .server(retryable: true))
            }
        }
    }
}

/// Sucht auf dem iPhone (ohne Internet) nach Gesichtern und Menschen.
enum PersonCheck {
    enum Verdict: Equatable {
        /// Kein Mensch gefunden: darf gesendet werden.
        case clear
        /// Mensch, Gesicht, Körper oder Hand als Hauptmotiv gefunden.
        case person
        /// Prüfung nicht möglich (Bild unlesbar, Vision-Fehler): im Zweifel nicht senden.
        case unknown
    }

    /// Was Vision gefunden hat, als einfache Zahlen. Getrennt von Vision, damit die Regeln testbar sind.
    struct Findings {
        var faceConfidences: [Float] = []
        /// Sicherheit und Bildanteil (0...1) je gefundenem Menschen.
        var humans: [(confidence: Float, area: CGFloat)] = []
        var bodyConfidences: [Float] = []
        /// Bildanteil (0...1), den jede gefundene Hand überspannt.
        var handAreas: [CGFloat] = []
    }

    /// Bewusst vorsichtig: lieber ein Foto zu viel ablehnen (auch Puppen, Plakate, Spiegelbilder).
    /// Eine Hand, die etwas hält, ist erlaubt; eine Hand als Hauptmotiv (über ein Viertel des Bildes) nicht.
    static func decide(_ f: Findings) -> Verdict {
        let found = f.faceConfidences.contains { $0 > 0.4 }
            || f.humans.contains { $0.confidence > 0.4 && $0.area > 0.02 }
            || f.bodyConfidences.contains { $0 > 0.4 }
            || f.handAreas.contains { $0 > 0.25 }
        return found ? .person : .clear
    }

    static func containsPerson(_ image: UIImage) async -> Bool {
        await verdict(for: image) != .clear
    }

    static func verdict(for image: UIImage) async -> Verdict {
        // Bilder ohne CGImage (z. B. aus CIImage) erst zeichnen; geht das nicht, wird nicht gesendet.
        let drawn: CGImage? = image.cgImage ?? (image.size.width > 0 && image.size.height > 0
            ? UIGraphicsImageRenderer(size: image.size).image { _ in image.draw(at: .zero) }.cgImage : nil)
        guard let cg = drawn, cg.width > 0, cg.height > 0 else { return .unknown }
        let orientation = image.cgImage == nil ? CGImagePropertyOrientation.up : CGImagePropertyOrientation(image.imageOrientation)
        return await Task.detached(priority: .userInitiated) { PersonCheck.verdict(for: cg, orientation: orientation) }.value
    }

    static func verdict(for cg: CGImage, orientation: CGImagePropertyOrientation = .up) -> Verdict {
        let faces = VNDetectFaceRectanglesRequest()
        let humans = VNDetectHumanRectanglesRequest()
        humans.upperBodyOnly = false
        let bodies = VNDetectHumanBodyPoseRequest()
        let hands = VNDetectHumanHandPoseRequest()
        hands.maximumHandCount = 2
        let handler = VNImageRequestHandler(cgImage: cg, orientation: orientation)
        // Gesichter und Menschen-Umrisse sind Pflicht: geht das nicht, wird nicht gesendet.
        do {
            try handler.perform([faces, humans])
        } catch {
            return .unknown
        }
        // Körperhaltung und Hände sind Zusatz: Manche Geräte (und der Simulator) haben diese Modelle nicht.
        // Fehlen sie, entscheiden Gesicht und Umriss allein, statt jedes Foto abzulehnen.
        try? handler.perform([bodies])
        try? handler.perform([hands])
        var f = Findings()
        f.faceConfidences = (faces.results ?? []).map(\.confidence)
        f.humans = (humans.results ?? []).map { (confidence: $0.confidence, area: $0.boundingBox.width * $0.boundingBox.height) }
        f.bodyConfidences = (bodies.results ?? []).map(\.confidence)
        f.handAreas = (hands.results ?? []).map { obs in
            guard let points = try? obs.recognizedPoints(.all).values.filter({ $0.confidence > 0.3 }), points.count > 5 else { return 0 }
            let xs = points.map(\.location.x), ys = points.map(\.location.y)
            return ((xs.max() ?? 0) - (xs.min() ?? 0)) * ((ys.max() ?? 0) - (ys.min() ?? 0))
        }
        return decide(f)
    }
}

extension CGImagePropertyOrientation {
    init(_ o: UIImage.Orientation) {
        switch o {
        case .up: self = .up
        case .down: self = .down
        case .left: self = .left
        case .right: self = .right
        case .upMirrored: self = .upMirrored
        case .downMirrored: self = .downMirrored
        case .leftMirrored: self = .leftMirrored
        case .rightMirrored: self = .rightMirrored
        @unknown default: self = .up
        }
    }
}

/// Kamera des iPhones (Systemkamera, ohne Bearbeiten).
struct CameraPicker: UIViewControllerRepresentable {
    let onImage: (UIImage?) -> Void

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.cameraCaptureMode = .photo
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(onImage: onImage) }

    final class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let onImage: (UIImage?) -> Void
        init(onImage: @escaping (UIImage?) -> Void) { self.onImage = onImage }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            let image = (info[.originalImage] as? UIImage).map { ImagePrep.resized($0, maxSide: 2048) }
            onImage(image)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            onImage(nil)
        }
    }
}

/// Der Fuchs denkt nach: rundes Foto mit kreisenden Ringen (Aufbau-Variante "Ringe").
struct ThinkingView: View {
    @Environment(\.theme) private var theme
    let image: UIImage
    let onCancel: () -> Void
    @State private var spin = false
    @State private var line = 0
    private let timer = Timer.publish(every: 1.6, on: .main, in: .common).autoconnect()

    private var lines: [String] { [T("think.1"), T("think.2"), T("think.3")] }

    var body: some View {
        VStack(spacing: 28) {
            Spacer()
            ZStack {
                Circle()
                    .trim(from: 0, to: 0.7)
                    .stroke(theme.gradient, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .frame(width: 250, height: 250)
                    .rotationEffect(.degrees(spin ? 360 : 0))
                Circle()
                    .trim(from: 0, to: 0.4)
                    .stroke(theme.accent.opacity(0.35), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .frame(width: 280, height: 280)
                    .rotationEffect(.degrees(spin ? -360 : 0))
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 210, height: 210)
                    .clipShape(Circle())
                FoxView(size: 86, thinking: true)
                    .offset(x: 100, y: 96)
            }
            .animation(.linear(duration: 2.4).repeatForever(autoreverses: false), value: spin)
            Text(lines[line % lines.count])
                .font(theme.heading(.title2))
                .multilineTextAlignment(.center)
                .contentTransition(.opacity)
                .id(line)
            Spacer()
            Button(T("common.cancel"), action: onCancel)
                .font(theme.font(.body))
                .foregroundStyle(.secondary)
        }
        .padding(28)
        .screenBackground()
        .onAppear { spin = true }
        .onReceive(timer) { _ in withAnimation { line += 1 } }
    }
}

/// Freundliche Ablehnung (Mensch auf dem Foto, unklares Foto, ungeeignetes Motiv, heute keine Entdeckung mehr).
struct RefusalView: View {
    @Environment(\.theme) private var theme
    let title: String
    let message: String
    var sleeping = false
    var retakeTitle: String? = nil
    let retake: (() -> Void)?
    let close: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            FoxView(size: 150, sleeping: sleeping)
            Text(title).font(theme.heading(.title)).multilineTextAlignment(.center)
            Text(message).font(theme.font(.title3)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Spacer()
            if let retake {
                Button(retakeTitle ?? T("refusal.again"), action: retake).buttonStyle(.primary)
            }
            Button(T("common.close"), action: close).buttonStyle(.secondary)
        }
        .padding(28)
        .screenBackground()
    }
}

/// Technischer Fehler: verständlich, mit nächstem Schritt. Zählt nicht als Entdeckung.
struct FailedView: View {
    @Environment(\.theme) private var theme
    let image: UIImage
    let error: AnalysisError
    let retry: () -> Void
    let retake: () -> Void
    let close: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            FoxView(size: 120, sleeping: true)
            Text(T("failed.title")).font(theme.heading(.title2))
            Text(error.errorDescription ?? "").font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("failed.notCounted")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            if error != .notConfigured {
                Button(T("common.retry"), action: retry).buttonStyle(.primary)
            }
            Button(T("refusal.again"), action: retake).buttonStyle(.secondary)
            Button(T("common.close"), action: close).font(theme.font(.subheadline)).foregroundStyle(.secondary)
        }
        .padding(28)
        .screenBackground()
    }
}
