import SwiftUI
import PhotoCore

/// Übergabe zwischen Kamera und Ergebnis: Der Kern gibt die laufende Auswertung ab (`handOff`), NotaVolta zeigt sie auf eigener Seite.
@MainActor
@Observable
final class ScanHandover {
    private(set) var pending: PendingScan<SheetMusicAnalysis>?
    /// Der Kern schließt seinen Ablauf gleich nach der Übergabe; dieses eine Schließen gilt nicht dem Nutzer.
    @ObservationIgnored private var ignoresClose = false
    @ObservationIgnored private var leftWhileRunning = false
    @ObservationIgnored private var hasResumed = false

    func take(_ scan: PendingScan<SheetMusicAnalysis>) {
        pending = scan
        ignoresClose = true
        leftWhileRunning = false
        hasResumed = false
    }

    /// `true`, wenn wirklich geschlossen werden soll.
    func closes() -> Bool {
        defer { ignoresClose = false }
        return !ignoresClose
    }

    /// Abbrechen oder neues Foto: zurück zur Kamera. Eine abgebrochene Auswertung zählt nicht.
    func drop() {
        pending?.cancel()
        pending = nil
    }

    func retry() {
        hasResumed = false
        leftWhileRunning = false
        pending?.retry()
    }

    /// Ging die App während der Auswertung nach hinten und riss dabei die Verbindung, wird einmal still wiederholt.
    func check(isActive: Bool) {
        guard let pending else { return }
        if !isActive, pending.isRunning { leftWhileRunning = true }
        guard isActive, leftWhileRunning, !hasResumed, case .failed(let error) = pending.state else { return }
        switch error {
        case .offline, .server(retryable: true):
            hasResumed = true
            pending.retry()
        default: break
        }
    }
}

/// Foto → „Deine Noten werden gelesen“ → Ergebnis. Kamera, Zustimmung und Foto-Prüfung bleiben beim Kern.
struct NotesScanFlow: View {
    @Environment(\.scenePhase) private var phase
    let onClose: () -> Void
    let onAdopted: () -> Void
    @State private var handover = ScanHandover()

    var body: some View {
        Group {
            if let scan = handover.pending, let state = ReadingPage.Stand(scan.state) {
                ReadingPage(images: scan.images, state: state) {
                    // Während gelesen wird, führt Schließen zurück zur Kamera; danach beendet es den Ablauf.
                    handover.drop()
                    if state != .running { onClose() }
                } onRetry: {
                    handover.retry()
                } onRetake: {
                    handover.drop()
                }
                .onChange(of: state) { _, _ in handover.check(isActive: phase == .active) }
            } else {
                flow(handover.pending).id(handover.pending?.id)
            }
        }
        .onChange(of: phase) { _, new in handover.check(isActive: new == .active) }
        .onDisappear { if handover.pending?.isRunning == true { handover.drop() } }
    }

    private func flow(_ done: PendingScan<SheetMusicAnalysis>?) -> some View {
        ScanFlowView<SheetMusicAnalysis, SheetResultView>(
            config: AppRecipe.scanConfig(),
            // Unbrauchbare Fotos (keine Noten erkannt) kosten keine Gratis-Auswertung.
            countsAsScan: { $0.isUsable },
            rejection: { $0.isUsable ? nil : ScanRejection(title: T("reject.title"), tip: T("reject.tip")) },
            handOff: { handover.take($0) },
            resuming: done,
            onClose: { if handover.closes() { onClose() } }
        ) { scan in
            SheetResultView(scan: scan) {
                scan.close()
                onAdopted()
            }
        }
    }
}

/// Während gelesen wird: das eigene Foto und die vier Schritte, vor dem jetzigen die Note. Kein Prozent und keine Haken, denn die App
/// kennt den Fortschritt nicht. Klappt es nicht, steht hier, warum und wie es weitergeht.
struct ReadingPage: View {
    enum Stand: Equatable {
        case running
        case rejected
        case failed(text: String, canRetry: Bool)

        /// `nil` = fertig, dann gibt es ein Ergebnis zu zeigen.
        init?(_ state: PendingScan<SheetMusicAnalysis>.State) {
            switch state {
            case .running: self = .running
            case .done: return nil
            case .rejected: self = .rejected
            case .failed(let error): self = .failed(text: error.errorDescription ?? "", canRetry: error != .notConfigured)
            }
        }

        var title: String {
            switch self {
            case .running: return T("read.title")
            case .rejected: return T("reject.title")
            case .failed: return T("fail.title")
            }
        }

        var text: String? {
            switch self {
            case .running: return nil
            case .rejected: return T("reject.tip")
            case .failed(let text, _): return text
            }
        }
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let images: [UIImage]
    let state: Stand
    let onClose: () -> Void
    let onRetry: () -> Void
    let onRetake: () -> Void
    @State private var step = UserDefaults.standard.object(forKey: "shotStage") == nil ? 0 : 1

    private var steps: [String] { [T("scan.step.1"), T("scan.step.2"), T("scan.step.3"), T("scan.step.4")] }

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                PultPage {
                    SheetHead(onClose: onClose)
                } content: {
                    VStack(alignment: .leading, spacing: 0) {
                        if let text = state.text {
                            TitleBlock(title: state.title, sub: text, subStyle: .body)
                        } else {
                            PultTitle(state.title)
                        }
                        photo(limit: min(420, max(160, geo.size.height - (Stil.isSmall ? 300 : 330)))).padding(.top, 20)
                        if state == .running {
                            list.padding(.top, 20)
                        } else {
                            Text(T("fail.notCounted")).stil(.subheadline, .regular, Stil.muted).padding(.top, 12)
                        }
                    }
                    .pultMargins()
                    .padding(.top, Stil.underHead)
                    .padding(.bottom, 16)
                }
                if state != .running { actions }
            }
        }
        .pultBackground()
        .task(id: state) { await run() }
    }

    @ViewBuilder
    private func photo(limit: CGFloat) -> some View {
        if let image = images.first {
            Color.clear
                .frame(maxWidth: .infinity)
                .frame(height: limit)
                .overlay { Image(uiImage: image).resizable().scaledToFill() }
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .accessibilityElement()
                .accessibilityLabel(T("a11y.photo"))
        }
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, text in
                HStack(spacing: 14) {
                    ZStack {
                        if index == step {
                            NoteHead(height: 26)
                        } else {
                            Capsule().fill(index < step ? Stil.ink : Stil.staff).frame(width: 18, height: 3)
                        }
                    }
                    .frame(width: 18, height: 28)
                    Text(text).stil(.body, index == step ? .medium : .regular, index <= step ? Stil.ink : Stil.muted)
                }
                .frame(minHeight: 44)
                .accessibilityElement(children: .combine)
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: step)
    }

    private var actions: some View {
        VStack(spacing: 4) {
            if case .failed(text: _, canRetry: true) = state {
                Button(T("pay.retry"), action: onRetry).buttonStyle(.pult).accessibilityIdentifier("retry")
                Button(T("result.retake"), action: onRetake).buttonStyle(.pultLink)
            } else {
                Button(T("result.retake"), action: onRetake).buttonStyle(.pult)
            }
        }
        .pultLargeLabel()
        .pultMargins()
        .padding(.top, 12)
        .padding(.bottom, Stil.isSmall ? 12 : 4)
    }

    /// Ein Schritt je Sekunde wie im Kern; der letzte bleibt stehen.
    private func run() async {
        UIAccessibility.post(notification: .screenChanged, argument: state.title)
        guard state == .running, UserDefaults.standard.object(forKey: "shotStage") == nil else { return }
        step = 0
        while step < steps.count - 1 {
            try? await Task.sleep(nanoseconds: 1_000_000_000)
            guard !Task.isCancelled else { return }
            step += 1
            UIAccessibility.post(notification: .announcement, argument: steps[step])
        }
    }
}
