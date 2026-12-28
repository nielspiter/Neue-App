import SwiftUI
import PhotoCore
import UIKit

/// Ein großes Video verkleinern: beginnt sofort, zeigt dann beide Größen und fragt. Bis zum Ja ist in der Mediathek nichts passiert.
struct ShrinkSheet: View {
    /// Ja zum Löschen des Originals, und die neue Fassung (ihre Kennung) ist gesichert und geprüft.
    let onReplace: (LibItem, String) -> Void
    /// Die gesicherte Fassung ließ sich nicht belegen: wieder entfernen.
    let onRemoveCopy: (String) -> Void
    @State private var job: ShrinkJob
    @State private var height: CGFloat = 300
    @Environment(\.dismiss) private var dismiss

    init(video: LibItem, onReplace: @escaping (LibItem, String) -> Void, onRemoveCopy: @escaping (String) -> Void) {
        self.onReplace = onReplace
        self.onRemoveCopy = onRemoveCopy
        _job = State(initialValue: ShrinkJob(video: video))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).lFont(.section).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(message).lFont(.body).foregroundStyle(LStyle.fg).fixedSize(horizontal: false, vertical: true).padding(.top, 8)
                content
            }
            .padding(.horizontal, LStyle.gutter)
            .padding(.top, 30)
            .padding(.bottom, 12)
            .background { HeightReader { height = $0 } }
        }
        .scrollBounceBehavior(.basedOnSize)
        .shotReady(.dialog)
        .presentationDetents([.height(height)])
        .presentationDragIndicator(.visible)
        .presentationBackground(LStyle.bg)
        .interactiveDismissDisabled(job.isBusy)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .onAppear { job.start() }
        // Dunkler Bildschirm heißt: iOS hält die App an, und das Umwandeln bricht ab.
        .onChange(of: job.isBusy, initial: true) { _, busy in UIApplication.shared.isIdleTimerDisabled = busy }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            job.stop()
        }
    }

    private var title: String {
        switch job.phase {
        case .ready, .working: return T("shrink.working")
        case .result: return T("shrink.result")
        case .saving, .saved: return T("shrink.saving")
        case .failed(.unchecked): return T("shrink.unchecked.title")
        case .failed: return T("shrink.failed")
        }
    }

    private var message: String {
        switch job.phase {
        case .ready, .working: return T("shrink.working.body")
        case .result: return T("shrink.result.body")
        case .saving, .saved: return T("shrink.saving.body")
        case .failed(let reason): return T("shrink.failed.\(reason.rawValue)")
        }
    }

    @ViewBuilder private var content: some View {
        switch job.phase {
        case .ready, .working:
            ShareBar(fraction: job.progress).padding(.top, 20)
            VStack(spacing: 10) {
                button(T("action.cancel"), .soft, "shrink.cancel") { dismiss() }
            }
            .padding(.top, 24)
        case .result(let bytes):
            VStack(spacing: 0) {
                LineRow(title: T("shrink.before"), value: Fmt.size(job.video))
                ThinRule()
                LineRow(title: T("shrink.after"), value: Fmt.bytes(bytes), strongTitle: true, strongValue: true)
            }
            .padding(.top, 14)
            ForEach(Self.losses(job.original), id: \.self) { Hint($0).padding(.top, 8) }
            VStack(spacing: 10) {
                button(T("shrink.replace"), .danger, "shrink.replace") { save(replacing: true) }
                button(T("shrink.keepBoth"), .soft, "shrink.keepBoth") { save(replacing: false) }
                button(T("shrink.discard"), .soft, "shrink.discard") { dismiss() }
            }
            .padding(.top, 24)
        case .saving, .saved:
            ProgressView().controlSize(.large).frame(maxWidth: .infinity).padding(.vertical, 28)
        case .failed(let reason):
            VStack(spacing: 10) {
                button(T("action.ok"), .filled, "shrink.ok") { dismiss() }
                if reason == .unchecked, let copy = job.savedID {
                    button(T("shrink.both.remove"), .danger, "shrink.remove") {
                        dismiss()
                        onRemoveCopy(copy)
                    }
                }
            }
            .padding(.top, 24)
        }
    }

    /// Was mit dem Original verloren ginge, vor dem Ja. nil = Beispieldaten.
    static func losses(_ original: StoredVideo?) -> [String] {
        var lines = [T(original?.seesAlbums == false ? "shrink.loss.limited" : "shrink.loss")]
        if let names = original?.closedAlbums, !names.isEmpty { lines.append(T("shrink.loss.albums", names.joined(separator: ", "))) }
        if original?.isEdited == true { lines.append(T("shrink.loss.edited")) }
        return lines
    }

    private func button(_ title: String, _ kind: LButtonStyle.Kind, _ id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Text(title).frame(maxWidth: .infinity) }
            .buttonStyle(LButtonStyle(kind: kind))
            .accessibilityIdentifier(id)
    }

    private func save(replacing: Bool) {
        Task {
            // Scheitert etwas, bleibt das Blatt offen und sagt es; das Original wird dann nie zum Löschen gegeben.
            guard let original = await job.save(), let copy = job.savedID else { return }
            dismiss()
            if replacing { onReplace(original, copy) }
        }
    }
}
