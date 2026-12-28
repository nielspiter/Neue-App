import SwiftUI
import PhotoCore

/// Eine Datei auf dem Weg in die App (für `.sheet(item:)`).
struct ImportItem: Identifiable {
    let id = UUID()
    let url: URL
}

/// „Tonaufnahme wird übernommen“: Fortschritt, Abbrechen, und wenn es nicht geht, der Grund.
struct ImportSheet: View {
    let item: ImportItem
    /// `nil`: abgebrochen oder nach einem Fehler geschlossen.
    let onFinish: (ImportJob.Done?) -> Void
    @State private var job = UserDefaults.standard.bool(forKey: "shotImport") ? ImportJob.demo() : ImportJob()
    @State private var task: Task<Void, Never>?
    @Environment(\.dynamicTypeSize) private var typeSize
    private typealias P = AppRecipe.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text(failure == nil ? T("import.title") : T("import.failed.title"))
                        .typo(28, .semibold, relativeTo: .title).foregroundStyle(P.ink)
                        .bigTitle()
                    Text(failure.map { Self.reason($0) } ?? T("import.body")).font(.body).foregroundStyle(P.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
                    if failure == nil { progress.padding(.top, 28) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, AppRecipe.margin)
                .padding(.top, 38)
                .padding(.bottom, 16)
            }
            .scrollBounceBehavior(.basedOnSize)
            Button(failure == nil ? T("common.cancel") : T("rec.close"), action: close)
                .buttonStyle(PillButtonStyle(isOutline: true))
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .accessibilityIdentifier("import.close")
                .padding(.horizontal, AppRecipe.margin)
                .padding(.top, 8)
                .padding(.bottom, 12)
        }
        .pageText()
        .background(P.paper.ignoresSafeArea())
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.medium])
        .presentationCornerRadius(36)
        .presentationBackground(P.paper)
        .interactiveDismissDisabled()
        .onAppear(perform: start)
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    private var failure: AudioImport.Failure? {
        if case .failed(let failure) = job.phase { return failure }
        return nil
    }

    private var progress: some View {
        let share: Double
        let label: String
        switch job.phase {
        case .reading(let value): share = value; label = T("import.reading", Int((value * 100).rounded()))
        case .writing(let value): share = value; label = T("transcript.redo.working", Int((value * 100).rounded()))
        case .failed: share = 0; label = ""
        }
        return VStack(alignment: .leading, spacing: 8) {
            Text(label).font(.subheadline).monospacedDigit().foregroundStyle(P.ink)
                .fixedSize(horizontal: false, vertical: true)
            ProgressView(value: share).tint(P.ink)
        }
    }

    static func reason(_ failure: AudioImport.Failure) -> String {
        switch failure {
        case .unreadable: return T("import.failed.unreadable")
        case .short: return T("import.failed.short")
        case .space: return T("import.failed.space")
        }
    }

    private func start() {
        UIApplication.shared.isIdleTimerDisabled = true
        guard task == nil, !UserDefaults.standard.bool(forKey: "shotImport") else { return }
        let job = job
        let url = item.url
        task = Task { @MainActor in
            // Ein fertiges Ergebnis wird immer gesichert, auch wenn gleichzeitig „Abbrechen“ getippt wurde.
            if let done = await job.run(url, languageCode: Recorder.preferredLanguage) { onFinish(done) }
        }
    }

    private func close() {
        task?.cancel()
        onFinish(nil)
    }
}
