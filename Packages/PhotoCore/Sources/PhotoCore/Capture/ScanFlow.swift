import SwiftUI

/// Ein optionales Zusatzfoto nach dem Hauptfoto (z. B. Etikett, Rückseite, zweite Seite).
public struct ExtraShot: Sendable {
    /// Überschrift im Kamerabild, z. B. "Jetzt das Etikett".
    public let title: String
    /// Kurzer Hinweis darunter, z. B. "Optional: hilft beim Erkennen von Marke und Größe".
    public let hint: String

    public init(title: String, hint: String) {
        self.title = title
        self.hint = hint
    }
}

/// Einstellungen für den Analyse-Ablauf einer App.
public struct ScanFlowConfig {
    public var title: String
    public var tips: [String]
    /// Texte, die während der Analyse nacheinander erscheinen ("Erkenne Zutaten …").
    public var analyzingSteps: [String]
    /// Platzhalter für ein optionales Beschreibungsfeld; `nil` = kein Feld.
    public var descriptionPrompt: String?
    /// Optionale Zusatzfotos (höchstens drei). Der Nutzer kann jederzeit vorher auswerten lassen.
    public var extraShots: [ExtraShot]
    /// Zusätzliche Angaben für die KI (z. B. Restkalorien des Tages).
    public var context: () -> [String: String]

    public init(
        title: String,
        tips: [String],
        analyzingSteps: [String],
        descriptionPrompt: String? = nil,
        extraShots: [ExtraShot] = [],
        context: @escaping () -> [String: String] = { [:] }
    ) {
        self.title = title
        self.tips = tips
        self.analyzingSteps = analyzingSteps
        self.descriptionPrompt = descriptionPrompt
        self.extraShots = Array(extraShots.prefix(3))
        self.context = context
    }
}

/// Was die Ergebnis-Ansicht einer App bekommt.
public struct ScanResult<Output> {
    /// Alle Fotos; das erste ist das Hauptfoto.
    public let images: [UIImage]
    public let output: Output
    /// `true`, wenn ein Beispiel-Ergebnis gezeigt wird (Auswertung noch nicht eingerichtet).
    public let isDemo: Bool
    /// Ablauf schließen.
    public let close: () -> Void
    /// Zurück zur Kamera für ein neues Foto.
    public let retake: () -> Void

    public var image: UIImage { images[0] }
}

/// Kompletter Ablauf: Zugang prüfen → Foto(s) → Entdecken-Moment → Ergebnis der App.
public struct ScanFlowView<Output: Decodable, ResultContent: View>: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.theme) private var theme

    let config: ScanFlowConfig
    let countsAsScan: (Output) -> Bool
    let onClose: () -> Void
    let result: (ScanResult<Output>) -> ResultContent

    enum Phase {
        case capture
        case analyzing([UIImage])
        case result([UIImage], Output)
        case failed([UIImage], AnalysisError)
    }

    @State private var phase: Phase = .capture
    @State private var userDescription = ""
    @State private var task: Task<Void, Never>?

    /// - Parameters:
    ///   - countsAsScan: `false` zurückgeben, wenn das Ergebnis unbrauchbar ist (z. B. "kein Essen erkannt").
    ///     Dann wird keine Gratis-Analyse verbraucht.
    ///   - result: Ergebnis-Ansicht der App.
    public init(
        config: ScanFlowConfig,
        countsAsScan: @escaping (Output) -> Bool = { _ in true },
        onClose: @escaping () -> Void,
        @ViewBuilder result: @escaping (ScanResult<Output>) -> ResultContent
    ) {
        self.config = config
        self.countsAsScan = countsAsScan
        self.onClose = onClose
        self.result = result
    }

    /// Solange ein Ergebnis offen ist, bleibt es sichtbar, auch wenn damit die letzte Gratis-Analyse verbraucht wurde.
    private var needsPaywall: Bool {
        if case .result = phase { return false }
        return !core.gate.canScan
    }

    public var body: some View {
        Group {
            if needsPaywall {
                PaywallView(content: core.paywall, onClose: {
                    if !core.gate.canScan { close() }
                })
            } else {
                switch phase {
                case .capture:
                    CaptureView(
                        title: config.title,
                        tips: config.tips,
                        descriptionPrompt: config.descriptionPrompt,
                        extraShots: config.extraShots,
                        freeScansLeft: core.purchases.hasAccess ? nil : core.gate.freeScansLeft,
                        userDescription: $userDescription,
                        onImages: { images in start(images) },
                        onClose: close
                    )
                    .transition(.opacity)
                case .analyzing(let images):
                    DiscoveryView(image: images[0], steps: config.analyzingSteps, onCancel: {
                        task?.cancel()
                        withAnimation { phase = .capture }
                    })
                    .transition(.opacity)
                case .result(let images, let output):
                    result(ScanResult(
                        images: images, output: output, isDemo: core.analysis.isDemo,
                        close: close,
                        retake: { withAnimation { phase = .capture } }
                    ))
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                case .failed(let images, let error):
                    FailureView(image: images[0], error: error, retry: { start(images) }, retake: {
                        withAnimation { phase = .capture }
                    }, close: close)
                }
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.85), value: phaseKey)
        .environment(\.theme, core.config.theme)
        .onAppear {
            // Nur für automatische Bildschirmfotos (`-shotScan YES`): direkt ein Beispiel auswerten.
            if UserDefaults.standard.bool(forKey: "shotScan"), case .capture = phase {
                start([ImagePrep.placeholder(color: UIColor(core.config.theme.accent))])
            }
        }
        .onDisappear { task?.cancel() }
    }

    private var phaseKey: Int {
        switch phase {
        case .capture: return 0
        case .analyzing: return 1
        case .result: return 2
        case .failed: return 3
        }
    }

    private func close() {
        task?.cancel()
        onClose()
    }

    private func start(_ images: [UIImage]) {
        guard !images.isEmpty else { return }
        task?.cancel()
        phase = .analyzing(images)
        task = Task { @MainActor in
            let started = Date()
            let jpegs = images.compactMap { ImagePrep.uploadJPEG($0) }
            guard jpegs.count == images.count else {
                phase = .failed(images, .unreadable)
                return
            }
            var context = config.context()
            let trimmed = userDescription.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { context["description"] = trimmed }
            do {
                let output = try await core.analysis.analyze(Output.self, imagesJPEG: jpegs, context: context)
                // Der Entdecken-Moment soll kurz spürbar sein, auch wenn die KI schnell ist.
                let elapsed = Date().timeIntervalSince(started)
                if elapsed < 2.4 { try await Task.sleep(nanoseconds: UInt64((2.4 - elapsed) * 1_000_000_000)) }
                try Task.checkCancellation()
                if countsAsScan(output) {
                    core.gate.recordSuccessfulScan()
                    core.noteSuccessfulScan()
                }
                Haptics.success()
                phase = .result(images, output)
            } catch is CancellationError {
                return
            } catch let error as AnalysisError {
                guard !Task.isCancelled else { return }
                Haptics.warning()
                phase = .failed(images, error)
            } catch {
                guard !Task.isCancelled else { return }
                Haptics.warning()
                phase = .failed(images, .server(retryable: true))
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
                    Image(systemName: error == .offline ? "wifi.exclamationmark.circle.fill" : "exclamationmark.circle.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(.white, .orange)
                        .offset(x: 10, y: 10)
                }
            Text(L("failure.title")).font(theme.heading(.title2))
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
        .screenBackground()
    }
}
