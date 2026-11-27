import SwiftUI

/// Einstellungen für den Analyse-Ablauf einer App.
public struct ScanFlowConfig {
    public var title: String
    public var tips: [String]
    /// Texte, die während der Analyse nacheinander erscheinen ("Erkenne Zutaten …").
    public var analyzingSteps: [String]
    /// Platzhalter für ein optionales Beschreibungsfeld; `nil` = kein Feld.
    public var descriptionPrompt: String?
    /// Zusätzliche Angaben für die KI (z. B. Restkalorien des Tages).
    public var context: () -> [String: String]

    public init(
        title: String,
        tips: [String],
        analyzingSteps: [String],
        descriptionPrompt: String? = nil,
        context: @escaping () -> [String: String] = { [:] }
    ) {
        self.title = title
        self.tips = tips
        self.analyzingSteps = analyzingSteps
        self.descriptionPrompt = descriptionPrompt
        self.context = context
    }
}

/// Kompletter Ablauf: Zugang prüfen → Foto → Entdecken-Moment → Ergebnis der App.
/// `result` bekommt das Foto, das Ergebnis und eine Funktion zum Schließen.
public struct ScanFlowView<Output: Decodable, ResultContent: View>: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.theme) private var theme

    let config: ScanFlowConfig
    let onClose: () -> Void
    let result: (UIImage, Output, _ isDemo: Bool, _ close: @escaping () -> Void) -> ResultContent

    enum Phase {
        case capture
        case analyzing(UIImage)
        case result(UIImage, Output)
        case failed(UIImage, AnalysisError)
    }

    @State private var phase: Phase = .capture
    @State private var userDescription = ""
    @State private var showPaywall = false

    public init(
        config: ScanFlowConfig,
        onClose: @escaping () -> Void,
        @ViewBuilder result: @escaping (UIImage, Output, _ isDemo: Bool, _ close: @escaping () -> Void) -> ResultContent
    ) {
        self.config = config
        self.onClose = onClose
        self.result = result
    }

    public var body: some View {
        Group {
            if !core.gate.canScan {
                PaywallView(content: core.paywall, onClose: {
                    if !core.gate.canScan { onClose() }
                })
            } else {
                switch phase {
                case .capture:
                    CaptureView(
                        title: config.title,
                        tips: config.tips,
                        descriptionPrompt: config.descriptionPrompt,
                        freeScansLeft: core.purchases.hasAccess ? nil : core.gate.freeScansLeft,
                        userDescription: $userDescription,
                        onImage: { image in start(image) },
                        onClose: onClose
                    )
                    .transition(.opacity)
                case .analyzing(let image):
                    DiscoveryView(image: image, steps: config.analyzingSteps)
                        .transition(.opacity)
                case .result(let image, let output):
                    result(image, output, core.analysis.isDemo, onClose)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                case .failed(let image, let error):
                    FailureView(image: image, error: error, retry: { start(image) }, retake: {
                        withAnimation { phase = .capture }
                    }, close: onClose)
                }
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.85), value: phaseKey)
        .environment(\.theme, core.config.theme)
    }

    private var phaseKey: Int {
        switch phase {
        case .capture: return 0
        case .analyzing: return 1
        case .result: return 2
        case .failed: return 3
        }
    }

    private func start(_ image: UIImage) {
        phase = .analyzing(image)
        Task { @MainActor in
            let started = Date()
            guard let jpeg = ImagePrep.uploadJPEG(image) else {
                phase = .failed(image, .unreadable)
                return
            }
            var context = config.context()
            let trimmed = userDescription.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { context["description"] = trimmed }
            do {
                let output = try await core.analysis.analyze(Output.self, imageJPEG: jpeg, context: context)
                // Der Entdecken-Moment soll kurz spürbar sein, auch wenn die KI schnell ist.
                let elapsed = Date().timeIntervalSince(started)
                if elapsed < 2.4 { try? await Task.sleep(nanoseconds: UInt64((2.4 - elapsed) * 1_000_000_000)) }
                core.gate.recordSuccessfulScan()
                Haptics.success()
                phase = .result(image, output)
            } catch let error as AnalysisError {
                Haptics.warning()
                phase = .failed(image, error)
            } catch {
                Haptics.warning()
                phase = .failed(image, .server(retryable: true))
            }
        }
    }
}

/// Fehler verständlich erklären und den nächsten Schritt anbieten.
struct FailureView: View {
    @Environment(\.theme) private var theme
    let image: UIImage
    let error: AnalysisError
    let retry: () -> Void
    let retake: () -> Void
    let close: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 160, height: 160)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(.white, .orange)
                        .offset(x: 10, y: 10)
                }
            Text(L("failure.title")).font(theme.font(.title2, weight: .bold))
            Text(error.errorDescription ?? "")
                .font(theme.font(.body))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Text(L("failure.notCounted"))
                .font(theme.font(.footnote))
                .foregroundStyle(.secondary)
            Spacer()
            if error != .notConfigured {
                Button(L("common.retry"), action: retry).buttonStyle(.primary)
            }
            Button(L("failure.retake"), action: retake).buttonStyle(.secondary)
            Button(L("common.close"), action: close).font(.subheadline).foregroundStyle(.secondary)
        }
        .padding(28)
        .background(Color.screenBackground.ignoresSafeArea())
    }
}
